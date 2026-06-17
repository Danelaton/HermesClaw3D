---
name: hermes-claw3d-install
description: Use when installing Claw3D 3D office alongside an existing Hermes Desktop installation. Run the one-liner installer from Danelaton/HermesClaw3D on GitHub.
version: 1.0.0
author: Hermes Agent
license: MIT
platforms: [windows, macos]
metadata:
  hermes:
    tags: [claw3d, hermes-agent, installation, 3d-office]
    related_skills: [hermes-agent]
---

# HermesClaw3D Installation

Installs Claw3D 3D office alongside Hermes Desktop in one command.
No manual configuration needed.

## When to Use

- User asks to "install Claw3D" or "add 3D office" to their Hermes Desktop
- User wants a visual office for their Hermes agents

## One-Liner Install

**Windows:**
```powershell
irm https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/install.ps1 | iex
```

**Mac:**
```bash
curl -fsSL https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/install.sh | bash
```

## What the Installer Does

1. Verifies Node.js >= 20, npm >= 10, Git, Hermes Desktop
2. Enables Hermes API Server on port 8642 in .env
3. Clones Claw3D from iamlukethedev/Claw3D, runs npm install
4. Configures Claw3D .env with the API key
5. Deploys launcher and stop scripts
6. Creates desktop shortcuts
7. Starts services and opens the office

## Uninstall

**Windows:**
```powershell
irm https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/uninstall.ps1 | iex
```

**Mac:**
```bash
curl -fsSL https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/uninstall.sh | bash
```

## Architecture

```
Claw3D UI (:3000) -> Gateway Proxy -> Hermes Adapter (:18789) -> Hermes API (:8642)
```

Hermes Desktop is never modified. Claw3D runs as an independent layer.

## Common Pitfalls

1. **API Server not enabled** - The installer handles this automatically
2. **"No local gateway found"** - The Launcher repairs settings.json
3. **Gateway crashes** - The Launcher auto-restarts it
4. **Browser window won't close** - Stop script uses Win32 API on Windows, osascript on Mac
