# HermesClaw3D

**1 command = 3D office for your Hermes agents.**

Automatically integrates [Hermes Desktop](https://hermes-agent.nousresearch.com) + [Claw3D](https://github.com/iamlukethedev/Claw3D). No manual config, no editing files, no hunting for ports.

---

## Install

### Windows (PowerShell as Administrator)

```powershell
irm https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/install.ps1 | iex
```

### Mac / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/install.sh | bash
```

### What the installer does

1. ✅ Verifies **Node.js >= 20**, **npm >= 10**, and **Hermes Desktop**
2. ✅ Enables Hermes **API Server** on `localhost:8642`
3. ✅ Clones **Claw3D** and installs dependencies
4. ✅ Configures the adapter to talk to Hermes
5. ✅ Creates desktop shortcuts: **Launch** and **Stop**
6. ✅ Opens the office in your browser

---

## Uninstall

```powershell
irm https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/uninstall.ps1 | iex
```

Removes Claw3D, its state files, and desktop shortcuts. Hermes Desktop is left untouched.

---

## Daily use

| Shortcut | What it does |
|---|---|
| **Claw3D-Launcher** | Starts everything and opens the office in your browser |
| **Claw3D-Stop** | Closes the office, stops services. Hermes keeps running |

---

## Requirements

- [Hermes Desktop](https://hermes-agent.nousresearch.com) installed and working
- Node.js >= 20
- npm >= 10
- Git
- Windows 10+ or macOS

---

## Architecture

```
Claw3D UI (:3000) → Gateway Proxy → Hermes Adapter (:18789) → Hermes API (:8642)
```

Hermes Desktop is never modified. Claw3D runs as an independent layer.

---

## For Hermes agents

If you're a Hermes agent and need to install Claw3D, load the skill:

```
skill_view(name='hermes-claw3d-install')
```

Or just run the installer above.

---

## Repo

https://github.com/Danelaton/HermesClaw3D

---

[Español](README.es.md)
