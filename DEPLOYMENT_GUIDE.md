# OpenClaw Deployment Guide
# VPS + Docker + Tailscale (Secure, Private Access)

**Architecture:**
- Hostinger VPS running Ubuntu 24.04 LTS
- Tailscale installed on the HOST (not in Docker)
- OpenClaw running in Docker using the official pre-built image
- `tailscale serve` exposes the gateway privately to your tailnet only
- No public ports open. No Caddy needed.

**Time to complete: ~30 minutes**

---

## Before You Start — Have These Ready

1. **Fresh VPS** — Ubuntu 24.04 LTS on Hostinger (reinstalled clean)
2. **Tailscale account** — https://tailscale.com (free)
3. **A Tailscale auth key** — generated at https://login.tailscale.com/admin/settings/keys
   - Click **Generate auth key**
   - Check **Reusable** and **No expiry** (for production)
   - Copy it — starts with `tskey-auth-...`
4. **An LLM API key** — Anthropic, OpenAI, or OpenRouter
   - Do NOT paste your API key into this chat or any shared screen

---

## STEP 1 — Connect to Your Fresh VPS

**If you previously connected to this IP and rebuilt the VPS**, clear the old SSH key first:

```powershell
ssh-keygen -R YOUR.VPS.IP
```

Then connect:

```bash
ssh root@YOUR.VPS.IP
```

Type `yes` when asked to confirm the fingerprint.

You'll see: `root@yourserver:~#`

---

## STEP 2 — Update the System

```bash
apt update && apt upgrade -y
```

Wait 1-2 minutes. If it asks about restarting services, press Enter to accept defaults.

---

## STEP 3 — Set Persistent Environment Variables

These are required for Docker Compose to work correctly. Set them now and add them to `.bashrc` so they survive reboots and reconnects:

```bash
export OPENCLAW_IMAGE="ghcr.io/openclaw/openclaw:latest"
export OPENCLAW_CONFIG_DIR="$HOME/.openclaw"
export OPENCLAW_WORKSPACE_DIR="$HOME/.openclaw/workspace"

echo 'export OPENCLAW_IMAGE="ghcr.io/openclaw/openclaw:latest"' >> ~/.bashrc
echo 'export OPENCLAW_CONFIG_DIR="$HOME/.openclaw"' >> ~/.bashrc
echo 'export OPENCLAW_WORKSPACE_DIR="$HOME/.openclaw/workspace"' >> ~/.bashrc

mkdir -p "$HOME/.openclaw" "$HOME/.openclaw/workspace"
```

---

## STEP 4 — Install Tailscale on the Host

```bash
curl -fsSL https://tailscale.com/install.sh | sh
```

Connect to your tailnet:

```bash
tailscale up --authkey=tskey-auth-REPLACE_WITH_YOUR_KEY
```

Verify it worked:

```bash
tailscale status
```

You should see your VPS listed with a `100.x.x.x` IP address. If it says "Logged out", the `tailscale up` command above wasn't run — run it again.

---

## STEP 5 — Install Docker

```bash
curl -fsSL https://get.docker.com | sh
```

Verify:

```bash
docker --version
docker compose version
```

---

## STEP 6 — Clone the OpenClaw Repo

```bash
cd /opt
git clone https://github.com/openclaw/openclaw.git
cd openclaw
```

---

## STEP 7 — Fix Config Directory Permissions

The config directory must be writable by the Docker container's `node` user (uid 1000).
If you skip this step, onboarding will fail with a permission error.

```bash
chown -R 1000:1000 /root/.openclaw
```

---

## STEP 8 — Run OpenClaw Onboarding

```bash
docker compose run --rm openclaw-cli onboard
```

The wizard will ask you to:
- Choose your LLM provider (Anthropic, OpenAI, OpenRouter, etc.)
- Paste your API key — **do not share this key in any chat or screenshot**
- Configure gateway settings (accept defaults for everything)

When complete, config is saved to `/root/.openclaw/openclaw.json`.

---

## STEP 9 — Add allowedOrigins to Config

This is required because you're accessing the gateway via a Tailscale hostname (not localhost).
Without it the gateway will refuse connections with a "non-loopback" error.

First, get your Tailscale hostname:

```bash
tailscale serve status
```

Note your hostname — looks like `https://your-machine.tail6fdf5d.ts.net`

Then edit the config:

```bash
nano /root/.openclaw/openclaw.json
```

Find the `"gateway"` section and add a `"controlUi"` block:

```json
"gateway": {
    "port": 18789,
    "mode": "local",
    "bind": "loopback",
    "controlUi": {
      "allowedOrigins": ["https://YOUR-MACHINE.tail6fdf5d.ts.net"]
    },
    "auth": {
```

Replace `YOUR-MACHINE.tail6fdf5d.ts.net` with your actual hostname from above.

Save: `Ctrl+X` → `Y` → `Enter`

---

## STEP 10 — Start the Gateway

```bash
docker compose up -d openclaw-gateway
```

Verify it started cleanly:

```bash
docker compose logs --tail=20 openclaw-gateway
```

You should see:
```
[gateway] listening on ws://0.0.0.0:18789
```

The `OPENCLAW_GATEWAY_TOKEN` warnings are normal — ignore them.

---

## STEP 11 — Expose via Tailscale Serve

```bash
tailscale serve --bg http://localhost:18789
```

Verify:

```bash
tailscale serve status
```

You'll see:
```
https://your-machine.tail6fdf5d.ts.net (tailnet only)
|-- / proxy http://localhost:18789
```

That URL is your OpenClaw dashboard.

---

## STEP 12 — Access the Dashboard

On your personal computer:

1. Install Tailscale: https://tailscale.com/download
2. Sign in with the **same Tailscale account** as the VPS
3. Open a browser and go to: `https://your-machine.tail6fdf5d.ts.net`
4. You'll see **"pairing required"** — this is normal for first access

**Approve your browser (one-time only):**

On the VPS, list pending pairing requests:

```bash
docker compose run --rm openclaw-cli devices list
```

You'll see a table with a Request ID. Approve it:

```bash
docker compose run --rm openclaw-cli devices approve FULL-REQUEST-ID
```

Use the full UUID from the **Pending** section of the table (e.g. `bb562fa6-6c2d-413e-944b-1f120ece3465`).

Refresh your browser — you're in.

---

## STEP 13 — Pair Your Telegram Account (if using Telegram)

Message your bot in Telegram. It will reply with a pairing code like:
```
openclaw pairing approve telegram L9FJFGNT
```

Run that command on the VPS:

```bash
docker compose run --rm openclaw-cli pairing approve telegram YOUR-CODE
```

Your Telegram account is now paired and can chat with the bot.

---

## STEP 14 — Your Gateway Token

Your gateway token is stored in `/root/.openclaw/openclaw.json` under `gateway.auth.token`.
To retrieve it any time:

```bash
cat /root/.openclaw/openclaw.json | grep '"token"'
```

---

## STEP 15 — Make It Persistent Across Reboots

```bash
cat > /etc/systemd/system/openclaw.service << 'EOF'
[Unit]
Description=OpenClaw Gateway
After=docker.service tailscaled.service
Requires=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/openclaw
EnvironmentFile=/root/.bashrc
ExecStart=/usr/bin/docker compose up -d openclaw-gateway
ExecStop=/usr/bin/docker compose down
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable openclaw
```

Also make Tailscale serve persist:

```bash
tailscale serve --bg http://localhost:18789
```

Tailscale serve config is saved automatically and survives reboots.

---

## Management Commands (Run on VPS from /opt/openclaw)

```bash
# Check status
docker compose ps

# View logs
docker compose logs -f openclaw-gateway

# Restart gateway
docker compose restart openclaw-gateway

# Full restart
docker compose down && docker compose up -d openclaw-gateway

# List paired devices
docker compose run --rm openclaw-cli devices list

# Update to latest version
git pull && docker compose pull && docker compose up -d openclaw-gateway
```

---

## When You Log Back Into the VPS

If env vars are missing (you'll see `invalid spec: :/home/node/.openclaw` errors), reload them:

```bash
source ~/.bashrc
cd /opt/openclaw
```

---

## Security Summary

| What | Status |
|------|--------|
| Public ports (80/443) open | No |
| VPS accessible from internet | SSH only |
| OpenClaw dashboard | Tailscale tailnet only |
| API keys stored | In `/root/.openclaw/` (root-only) |
| Traffic encryption | Tailscale WireGuard |
| Auto-restart on crash | Yes (`restart: unless-stopped`) |
| Auto-start on reboot | Yes (systemd + Tailscale serve) |
