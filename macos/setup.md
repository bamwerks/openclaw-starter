# macOS Setup Guide — OpenClaw as a System Service

This guide walks through setting up OpenClaw to run as a persistent system daemon on macOS, using a dedicated service user. Estimated time: 20–30 minutes.

## Prerequisites

- macOS 12 (Monterey) or later
- OpenClaw installed: `npm install -g openclaw`
- `sudo` access
- Your OpenClaw API keys and configuration ready

---

## Step 1 — Create the Dedicated Service User

Create a system user account for OpenClaw. This user will own all agent files and run the daemon.

```bash
# Choose a username (this guide uses "openclaw")
OPENCLAW_USER="openclaw"
OPENCLAW_HOME="/opt/openclaw"

# Find an available UID (use something in 400-499 range for system services)
# Check what's in use:
dscl . -list /Users UniqueID | sort -k2 -n | tail -20

# Create the user (replace 450 with an available UID)
sudo dscl . -create /Users/$OPENCLAW_USER
sudo dscl . -create /Users/$OPENCLAW_USER UserShell /usr/bin/false
sudo dscl . -create /Users/$OPENCLAW_USER RealName "OpenClaw Service"
sudo dscl . -create /Users/$OPENCLAW_USER UniqueID 450
sudo dscl . -create /Users/$OPENCLAW_USER PrimaryGroupID 20
sudo dscl . -create /Users/$OPENCLAW_USER NFSHomeDirectory $OPENCLAW_HOME

# Create the home directory
sudo mkdir -p $OPENCLAW_HOME
sudo chown $OPENCLAW_USER:staff $OPENCLAW_HOME
sudo chmod 755 $OPENCLAW_HOME

# Verify:
id $OPENCLAW_USER
```

---

## Step 2 — Install OpenClaw Under the Service User

```bash
# Create the OpenClaw config directory
sudo mkdir -p $OPENCLAW_HOME/.openclaw/workspace
sudo chown -R $OPENCLAW_USER:staff $OPENCLAW_HOME/.openclaw

# Copy your existing openclaw.json config (if you have one):
sudo cp ~/.openclaw/openclaw.json $OPENCLAW_HOME/.openclaw/openclaw.json
sudo chown $OPENCLAW_USER:staff $OPENCLAW_HOME/.openclaw/openclaw.json
sudo chmod 640 $OPENCLAW_HOME/.openclaw/openclaw.json

# Or configure from scratch as the service user:
sudo -u $OPENCLAW_USER HOME=$OPENCLAW_HOME openclaw configure
```

---

## Step 3 — Create the Projects Directory

If you want agents to have a workspace for project files:

```bash
sudo mkdir -p $OPENCLAW_HOME/projects
sudo chown $OPENCLAW_USER:staff $OPENCLAW_HOME/projects

# Optional: allow your personal user to also read/write (via group)
sudo dscl . -append /Groups/staff GroupMembership $OPENCLAW_USER
sudo chmod -R g+rw $OPENCLAW_HOME/projects
```

---

## Step 4 — Install the LaunchDaemon

```bash
# Copy and edit the plist template:
cp macos/openclaw.gateway.plist /tmp/ai.openclaw.gateway.plist

# Edit the placeholders (use your preferred editor):
nano /tmp/ai.openclaw.gateway.plist
# Replace:
#   {USERNAME}       → openclaw
#   {OPENCLAW_PORT}  → 3000  (or your preferred port)
#   {HOME_DIR}       → /opt/openclaw
#   {NODE_PATH}      → $(which node)
#   {OPENCLAW_PATH}  → $(which openclaw)

# Install the plist:
sudo cp /tmp/ai.openclaw.gateway.plist /Library/LaunchDaemons/ai.openclaw.gateway.plist
sudo chown root:wheel /Library/LaunchDaemons/ai.openclaw.gateway.plist
sudo chmod 644 /Library/LaunchDaemons/ai.openclaw.gateway.plist
```

---

## Step 5 — Create Log Files

```bash
sudo touch /var/log/openclaw-gateway.log
sudo touch /var/log/openclaw-gateway-error.log
sudo chown $OPENCLAW_USER:staff /var/log/openclaw-gateway.log
sudo chown $OPENCLAW_USER:staff /var/log/openclaw-gateway-error.log
```

---

## Step 6 — Load and Start the Daemon

```bash
# Load the daemon (makes it known to launchd):
sudo launchctl load /Library/LaunchDaemons/ai.openclaw.gateway.plist

# Verify it loaded:
sudo launchctl list | grep openclaw

# Check status:
sudo launchctl print system/ai.openclaw.gateway

# View logs:
tail -20 /var/log/openclaw-gateway.log
tail -20 /var/log/openclaw-gateway-error.log
```

---

## Step 7 — Verify from Your Personal Account

From your normal user account, test that the gateway is accessible:

```bash
# Test the gateway endpoint (replace 3000 with your port):
curl http://localhost:3000/health

# Or use the OpenClaw CLI:
openclaw status
```

---

## Management Commands

```bash
# Start:
sudo launchctl start ai.openclaw.gateway

# Stop:
sudo launchctl stop ai.openclaw.gateway

# Restart:
sudo launchctl kickstart -k system/ai.openclaw.gateway

# Unload (disables auto-start):
sudo launchctl unload /Library/LaunchDaemons/ai.openclaw.gateway.plist

# Reload after config changes:
sudo launchctl unload /Library/LaunchDaemons/ai.openclaw.gateway.plist
sudo launchctl load /Library/LaunchDaemons/ai.openclaw.gateway.plist
```

---

## Troubleshooting

### Daemon won't start
```bash
# Check error log:
cat /var/log/openclaw-gateway-error.log

# Check launchd errors:
sudo launchctl print system/ai.openclaw.gateway
```

### "Operation not permitted" errors
The service user may not have access to required directories. Check:
```bash
sudo -u openclaw ls -la /opt/openclaw/.openclaw/
```

### Port already in use
```bash
lsof -i :3000  # or your configured port
# Kill the conflicting process or change the port in the plist
```

### OpenClaw binary not found
The PATH in the plist may not include your OpenClaw installation:
```bash
which openclaw  # get the full path
# Update {OPENCLAW_PATH} in the plist with this full path
```

---

## Security Notes

- The `openclaw` user has `/usr/bin/false` as its shell — it cannot log in interactively
- API keys should be stored via OpenClaw's secrets manager, not in the plist
- The plist environment section is visible to all admins — never put secrets there
- Rotate credentials if the machine is accessed by others
