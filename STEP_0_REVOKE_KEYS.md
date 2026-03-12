# STEP 0 — Revoke Your Exposed Credentials (Do This First)

Your previous `.env` file was read during troubleshooting and contained live secrets.
Revoke all of them now before doing anything else.

---

## 1. Hostinger API Token

1. Go to: https://hpanel.hostinger.com/api
2. Find the token ending in `...Gfb55d99a`
3. Click **Delete** or **Revoke**
4. Generate a new one only when you need it

---

## 2. OpenRouter API Key

1. Go to: https://openrouter.ai/keys
2. Find the key starting with `sk-or-v1-19577...`
3. Click **Delete**
4. Create a new key after your fresh deployment is ready

---

## 3. Tailscale Auth Key

1. Go to: https://login.tailscale.com/admin/settings/keys
2. Find the key starting with `tskey-auth-kFPdHfg6...`
3. Click **Revoke**
4. You'll generate a fresh one in Step 3 of the deployment below

---

## 4. Change Your Gateway Password

The password `OpenClaw_Sec7Kj9mX2pQ8nLw5vR3` is compromised.
You'll set a new one during deployment. Do not reuse it.

---

## 5. Wipe Your Old VPS (Recommended)

Since the VPS IP `31.220.20.111` was also exposed, rebuild it:

1. Log into Hostinger: https://hpanel.hostinger.com
2. Go to your VPS → **Manage**
3. Click **Reinstall OS** → Choose **Ubuntu 24.04 LTS**
4. This wipes everything and gives you a clean slate

---

Once all keys are revoked and the VPS is rebuilt, proceed to `DEPLOYMENT_GUIDE.md`.
