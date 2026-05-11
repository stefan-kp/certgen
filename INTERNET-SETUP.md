# certgen on a Public VPS — from zero to HTTPS

This guide is for **`MODE=internet`** — you have a server with a public IP
that you want to serve real HTTPS subdomains from.

The certgen setup itself is almost identical to the home-network setup. The
extra work is **getting the VPS into a reasonable state first** — that's most
of this document. If you already have a hardened server with Docker installed,
skip to **[Part B: certgen setup](#part-b-certgen-setup)**.

> ⚠️ **Be honest with yourself.** A public-facing server is a target. The
> steps below are a *reasonable baseline*, not a complete security program.
> See [Security Considerations](#security-considerations) at the bottom.

---

## Part A: VPS bootstrap (the first 15–30 minutes)

You just bought a VPS at Hetzner / Strato / Netcup / DigitalOcean / Vultr /
… and have the root password (or an SSH key uploaded). What now?

### A1. First login

```bash
ssh root@<your-vps-ip>
```

If the provider gave you a root password, change it now:

```bash
passwd
```

### A2. Update the system

```bash
# Debian/Ubuntu
apt update && apt upgrade -y && apt autoremove -y

# Reboot if the kernel was updated
[ -f /var/run/reboot-required ] && reboot
```

### A3. Create a non-root user

Running everything as root is a habit worth losing.

```bash
adduser stefan            # use your own name
usermod -aG sudo stefan
```

### A4. Move your SSH key to the new user

From your **local machine**:

```bash
ssh-copy-id stefan@<your-vps-ip>
# Or if you don't have an SSH key yet:
ssh-keygen -t ed25519 -C "you@example.com"
ssh-copy-id stefan@<your-vps-ip>
```

Test that key-only login works:

```bash
ssh stefan@<your-vps-ip>
```

### A5. Lock down SSH

As `stefan`:

```bash
sudo nano /etc/ssh/sshd_config.d/hardening.conf
```

Paste:

```
PermitRootLogin no
PasswordAuthentication no
ChallengeResponseAuthentication no
UsePAM yes
```

Reload:

```bash
sudo systemctl reload sshd
```

**Test from a second terminal before closing the first one** — try logging
in as `stefan` with your key. If something is broken you still have the first
session to fix it.

### A6. Firewall

```bash
sudo apt install -y ufw
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow OpenSSH        # don't lock yourself out!
sudo ufw allow 80/tcp         # HTTP (for redirect to HTTPS)
sudo ufw allow 443/tcp        # HTTPS
sudo ufw enable
sudo ufw status verbose
```

### A7. Fail2ban (optional but recommended)

```bash
sudo apt install -y fail2ban
sudo systemctl enable --now fail2ban
```

Default config bans IPs after 5 failed SSH attempts. Good enough as a start.

### A8. Install Docker

```bash
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER
# Log out and back in so the group takes effect:
exit
ssh stefan@<your-vps-ip>
docker run --rm hello-world
```

### A9. Install nginx

```bash
sudo apt install -y nginx python3-yaml
sudo systemctl enable --now nginx
```

Visit `http://<your-vps-ip>` — you should see the nginx default page.

### A10. Set the hostname (optional but tidy)

```bash
sudo hostnamectl set-hostname myserver
```

---

## Part B: certgen setup

### B1. Clone the repo

```bash
sudo mkdir -p /opt/certgen
sudo chown $USER:$USER /opt/certgen
git clone https://github.com/stefan-kp/certgen.git /opt/certgen
cd /opt/certgen
```

### B2. Configure `.env`

```bash
cp .env.example .env
nano .env
```

Fill in:

```bash
CLOUDFLARE_TOKEN=cfut_...your-token...
DOMAIN=yourdomain.com
LETSENCRYPT_EMAIL=you@yourdomain.com
MODE=internet
# PI_IP is unused in internet mode, leave it as-is or remove it
LE_STAGING=1           # ← keep at 1 for the first run!
```

> 💡 **Why `LE_STAGING=1` first?** If your DNS is misconfigured or the token
> permissions are wrong, you'll burn through Let's Encrypt's strict
> production rate limit (5 failures per hour per account). Staging has no
> such limit — verify it works there first, then flip to production.

### B3. Create the Cloudflare token

1. Sign in at <https://dash.cloudflare.com/>
2. Profile (top right) → **My Profile** → **API Tokens**
3. **Create Token**
4. Choose template **"Edit zone DNS"**
5. Under **Zone Resources**, select **Include — Specific zone —
   `yourdomain.com`**
6. **Continue → Create Token** → copy the token immediately (only shown once)
7. Paste it into `.env` as `CLOUDFLARE_TOKEN`

### B4. Point DNS at your server

In the Cloudflare dashboard, **DNS** for your zone:

```
Type   Name           Content                     Proxy status
─────  ─────────────  ──────────────────────────  ─────────────
A      yourdomain.com <your-vps-public-ip>        DNS only (grey cloud)
A      *              <your-vps-public-ip>        DNS only (grey cloud)
```

**Proxy status MUST be "DNS only" (grey cloud)**, not "Proxied" (orange
cloud). Otherwise Cloudflare terminates HTTPS for you (defeating the point
of having your own cert) and the wildcard `*` record sometimes interacts
poorly with the proxy.

Verify from anywhere:

```bash
dig +short yourdomain.com
dig +short anything.yourdomain.com
# Both should return your VPS public IP within a minute or two.
```

### B5. Get a staging certificate

```bash
./scripts/cert-issue.sh
```

You should see:

```
[certgen] MODE=internet → DNS-01 challenge via Cloudflare (wildcard *.yourdomain.com)
…
Successfully received certificate.
…
[certgen] ✅ Certificate stored at: …/letsencrypt/live/yourdomain.com/fullchain.pem
```

### B6. Switch to production and reissue

```bash
sed -i 's/LE_STAGING=1/LE_STAGING=0/' .env

# Throw away the staging cert and account state for this domain:
sudo rm -rf letsencrypt/live/yourdomain.com \
           letsencrypt/archive/yourdomain.com \
           letsencrypt/renewal/yourdomain.com.conf

./scripts/cert-issue.sh
```

Verify it's a production cert (issuer is `Let's Encrypt`, not
`(STAGING) Let's Encrypt`):

```bash
echo | openssl s_client -connect 127.0.0.1:443 -servername yourdomain.com 2>/dev/null \
  | openssl x509 -noout -issuer -dates
```

### B7. Define your services

```bash
cp services.example.yaml services.yaml
nano services.yaml
```

Replace the example services with whatever you actually run.

### B8. Apply

```bash
./scripts/apply-config.sh
```

This script auto-detects `MODE=internet` and skips dnsmasq. It writes:

- `/etc/nginx/sites-available/yourdomain.com.conf`
- `/var/www/html/yourdomain.com/index.html` (the dashboard)

Then reloads nginx.

### B9. Test from outside

From any device that is **not** on your VPS:

```bash
curl -I https://yourdomain.com/
curl -I https://something.yourdomain.com/
```

Browser: visit `https://yourdomain.com/`. You should see the dashboard with
a green padlock and links to every enabled service.

### B10. Enable auto-renewal

Edit `systemd/certgen-renew.service` and set the paths/user:

```ini
User=stefan
WorkingDirectory=/opt/certgen
ExecStart=/opt/certgen/scripts/cert-renew.sh
StandardOutput=append:/opt/certgen/logs/renew.systemd.log
StandardError=append:/opt/certgen/logs/renew.systemd.log
```

If `sudo systemctl reload nginx` requires a password for `stefan`, either:

- Set `User=root` in the unit (simplest), or
- Add a sudoers line:
  `stefan ALL=(root) NOPASSWD: /bin/systemctl reload nginx`

Then install:

```bash
sudo ./systemd/install.sh
systemctl list-timers certgen-renew.timer
```

---

## Security Considerations

What this setup **does**:

- Real, browser-trusted HTTPS certificates with automatic renewal
- A clean per-subdomain reverse proxy
- A 404 catch-all so typo'd subdomains don't accidentally route to other
  services
- HTTP-to-HTTPS redirects on every subdomain

What this setup **does not do**:

- **It does not authenticate your services.** Whatever you proxy is reachable
  by anyone on the internet that knows the subdomain. If a service has no
  built-in auth, anyone can use it. Solutions: put an auth proxy in front
  (Authelia, Authentik, oauth2-proxy), restrict by IP, or expose only via VPN.
- **It does not rate-limit.** Add `limit_req_zone` to nginx for public APIs.
- **It does not isolate services from each other.** If one container is
  compromised and your Docker setup is default, the attacker can usually
  reach all other containers and the host's Docker socket. Mitigate with
  user namespacing, dropping capabilities, or rootless Docker.
- **It does not encrypt traffic *between* nginx and your containers.** That's
  usually fine on the same host, but if you proxy to another machine over an
  untrusted network, consider TLS on that hop too.
- **It does not back up your certificates** or your `services.yaml`. Losing
  `letsencrypt/account/` is fine (it gets recreated), losing the live keys
  before renewal isn't. Snapshot or rsync the directory if you care.
- **It does not monitor anything.** A service can be down for weeks without
  certgen noticing. Use Uptime Kuma or similar.

What you should think about before going public:

1. **What lives behind those subdomains?** "I have a chat UI" sounds harmless
   until someone finds your Ollama instance, ramps up the GPU, and you pay
   the bill.
2. **What's in your VPS provider's terms?** Some prohibit certain workloads.
3. **What's your incident plan?** If `yourdomain.com` gets compromised, do
   you know how to take it offline fast? Set `apex_dashboard: false` in
   `services.yaml`, `./scripts/apply-config.sh` — that hides the index, but
   subdomains stay. To kill everything: `sudo systemctl stop nginx`.
4. **Are you logging?** nginx writes access logs to
   `/var/log/nginx/<subdomain>.access.log` per the template. Rotate them
   (`/etc/logrotate.d/nginx` is usually fine by default).

This is a **starter kit**, not a security audit. If your services handle
money, PII, or anything you'd hate to leak, treat this as the *baseline*
above which you add your own measures.

---

## If you don't have a Cloudflare-hosted domain

certgen's DNS-01 path is wired to Cloudflare's API. If your registrar is
different (Namecheap, Hetzner DNS, …), you have two options:

1. **Move the domain's nameservers to Cloudflare** (free, takes ~24h to
   propagate, recommended). Then come back to step B3.
2. **Use a different certbot DNS plugin.** Certbot has plugins for Route 53,
   Google Cloud DNS, Hetzner DNS, etc. You'd need to:
   - Change the certbot image in `docker-compose.yml`
   - Adjust `scripts/cert-issue.sh` to use the right plugin flags
   - Provide credentials in the format that plugin expects

   This isn't built into certgen out of the box. Sorry — Cloudflare is just
   the most common case for this kind of homelab/small-VPS setup.

3. **Fall back to HTTP-01.** Possible, but requires extra nginx config to
   serve `/.well-known/acme-challenge/` from a webroot, and breaks the
   wildcard (each subdomain needs to be listed explicitly). Open an issue
   if you want this added.
