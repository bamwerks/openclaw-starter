# Running OpenClaw as a macOS System Service

By default, OpenClaw runs as a user-level LaunchAgent — it starts when you log in and stops when you log out. For production deployments, you want a system-level LaunchDaemon that:

- Starts at boot (before login)
- Runs as a dedicated service user (not your personal account)
- Survives log out and user switching
- Restarts automatically on crash

This directory contains everything you need to set that up.

## Files

| File | Purpose |
|---|---|
| `openclaw.gateway.plist` | LaunchDaemon template (edit placeholders, install to `/Library/LaunchDaemons/`) |
| `setup.md` | Step-by-step setup guide |

## Quick Overview

1. Create a dedicated `openclaw` system user
2. Install OpenClaw under that user's home directory
3. Configure `openclaw.json` with your settings
4. Install the LaunchDaemon plist to `/Library/LaunchDaemons/`
5. Load and start the daemon

Full instructions in `setup.md`.

## Why a Dedicated User?

Running as a dedicated user:
- Limits blast radius if an agent is compromised
- Keeps agent files separate from your personal account
- Makes it easier to audit agent activity
- Allows you to revoke access by disabling the user account
- Follows the principle of least privilege

## Requirements

- macOS 12+ (Monterey or later recommended)
- OpenClaw installed via npm (`npm install -g openclaw`)
- `sudo` access to create system users and install LaunchDaemons
- A configured `openclaw.json` with your API keys and settings

## Verifying the Service

```bash
# Check if the daemon is loaded:
sudo launchctl list | grep openclaw

# Check its status:
sudo launchctl print system/ai.openclaw.gateway

# View logs:
tail -f /var/log/openclaw-gateway.log
tail -f /var/log/openclaw-gateway-error.log

# Restart the service:
sudo launchctl kickstart -k system/ai.openclaw.gateway
```
