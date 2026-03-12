# Troubleshooting

## "Connection refused" when visiting the Tailscale URL

**Check the gateway is running:**
```bash
docker compose -f /opt/openclaw/docker-compose.yml ps
```
All containers should show `Up`. If not:
```bash
docker compose -f /opt/openclaw/docker-compose.yml up -d
```

**Check Tailscale serve is still active:**
```bash
tailscale serve status
```
If it shows nothing, re-run:
```bash
tailscale serve --bg http://localhost:18789
```

---

## "This site can't be reached" in browser

Make sure Tailscale is running on your personal computer and you're signed in to the same account as the VPS.

```bash
# On your computer
tailscale status
# You should see your VPS listed
```

---

## Gateway starts but logs show errors

Check logs in detail:
```bash
docker compose -f /opt/openclaw/docker-compose.yml logs --tail=50 openclaw-gateway
```

Common causes:
- Bad API key — re-run onboarding: `docker compose run --rm openclaw-cli onboard`
- Port already in use — check: `ss -tulnp | grep 18789`

---

## Tailscale says "not logged in" after reboot

The `tailscale up` command needs to be re-run if Tailscale lost its state:
```bash
tailscale up --authkey=tskey-auth-YOUR_KEY
tailscale serve --bg http://localhost:18789
```

To avoid this, generate a non-expiring auth key in the Tailscale admin console.

---

## How to check your Tailscale URL

```bash
tailscale serve status
```
Or:
```bash
tailscale status | head -5
```

Your machine name and tailnet domain are shown there.

---

## Reinstall / Start Over

```bash
# Stop everything
docker compose -f /opt/openclaw/docker-compose.yml down

# Remove OpenClaw config (forces fresh onboarding)
rm -rf ~/.openclaw

# Re-run onboarding
cd /opt/openclaw
export OPENCLAW_IMAGE="ghcr.io/openclaw/openclaw:latest"
docker compose run --rm openclaw-cli onboard

# Start fresh
docker compose up -d openclaw-gateway
tailscale serve --bg http://localhost:18789
```
