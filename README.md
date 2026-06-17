# HermesClaw3D

**1 command = 3D office for your Hermes agents.**

Automatically integrates [Hermes Desktop](https://hermes-agent.nousresearch.com) + [Claw3D](https://github.com/iamlukethedev/Claw3D). No manual config, no editing files, no hunting for ports.

---

## Install

### Windows (PowerShell as Administrator)

```powershell
irm https://raw.githubusercontent.com/Danelaton/HermesClaw3D/master/install.ps1 | iex
```

### Mac / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/Danelaton/HermesClaw3D/master/install.sh | bash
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
irm https://raw.githubusercontent.com/Danelaton/HermesClaw3D/master/uninstall.ps1 | iex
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

```mermaid
graph LR
    A[Browser<br/>:3000] -->|WebSocket| B[Gateway Proxy<br/>:3000/api/gateway/ws]
    B -->|WebSocket| C[Hermes Adapter<br/>:18789]
    C -->|HTTP OpenAI| D[Hermes API<br/>:8642]

    style A fill:#8b5cf6,color:#fff
    style B fill:#3b82f6,color:#fff
    style C fill:#f59e0b,color:#000
    style D fill:#22c55e,color:#000
```

Hermes Desktop is never modified. Claw3D runs as an independent layer.

### Hermes + Claw3D interaction

```mermaid
graph TB
    U[User] -->|chat| HD[Hermes Desktop<br/>GUI App]
    U -->|sees agents| C3D[Claw3D<br/>3D Office :3000]

    HD -->|controls| API[Hermes API Server<br/>:8642]
    C3D -->|WebSocket| ADPT[Hermes Adapter<br/>:18789]
    ADPT -->|HTTP| API

    API -->|spawns| AGT[AI Agents]
    AGT -->|appear in| C3D

    API -->|connects| GW[Gateway<br/>Telegram / Discord]
    GW -->|remote access| U

    style U fill:#8b5cf6,color:#fff
    style HD fill:#3b82f6,color:#fff
    style C3D fill:#f59e0b,color:#000
    style API fill:#22c55e,color:#000
    style ADPT fill:#ef4444,color:#fff
    style AGT fill:#06b6d4,color:#000
    style GW fill:#84cc16,color:#000
```

### Install flow

```mermaid
graph TD
    A[1 command] --> B[Check Node.js<br/>Git + Hermes]
    B --> C[Enable API Server<br/>port 8642]
    C --> D[Clone Claw3D<br/>npm install]
    D --> E[Configure<br/>.env]
    E --> F[Deploy scripts<br/>+ shortcuts]
    F --> G[Start services<br/>+ open office]

    style A fill:#8b5cf6,color:#fff
    style G fill:#22c55e,color:#000
```

### Daily use

```mermaid
graph LR
    L[Launch] -->|starts| O[Office 3D]
    O -->|work| W[Agents working]
    W -->|done| S[Stop]
    S -->|cleans| L

    style L fill:#22c55e,color:#000
    style O fill:#8b5cf6,color:#fff
    style S fill:#ef4444,color:#fff
```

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
