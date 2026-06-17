# HermesClaw3D

**1 comando = oficina 3D para tus agentes Hermes.**

Integra [Hermes Desktop](https://hermes-agent.nousresearch.com) + [Claw3D](https://github.com/iamlukethedev/Claw3D) automáticamente. Sin configuraciones manuales, sin editar archivos, sin buscar puertos.

---

## Instalación

### Windows (PowerShell como Administrador)

```powershell
irm https://raw.githubusercontent.com/Danelaton/HermesClaw3D/master/install.ps1 | iex
```

### Mac / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/Danelaton/HermesClaw3D/master/install.sh | bash
```

### Qué hace el installer

1. ✅ Verifica que tengas **Node.js >= 20**, **npm >= 10** y **Hermes Desktop**
2. ✅ Activa el **API Server** de Hermes en `localhost:8642`
3. ✅ Clona **Claw3D** e instala dependencias
4. ✅ Configura el adapter para que hable con Hermes
5. ✅ Crea accesos directos en tu escritorio: **Launch** y **Stop**
6. ✅ Abre la oficina en tu navegador

---

## Desinstalación

```powershell
irm https://raw.githubusercontent.com/Danelaton/HermesClaw3D/master/uninstall.ps1 | iex
```

Elimina Claw3D, sus archivos de estado y los accesos directos. Hermes Desktop queda intacto.

---

## Uso diario

| Acceso directo | Función |
|---|---|
| **Claw3D-Launcher** | Inicia todo y abre la oficina en tu navegador |
| **Claw3D-Stop** | Cierra la oficina, apaga servicios. Hermes sigue funcionando |

---

## Requisitos

- [Hermes Desktop](https://hermes-agent.nousresearch.com) instalado y funcionando
- Node.js >= 20
- npm >= 10
- Git
- Windows 10+ o macOS

---

## Arquitectura

```mermaid
graph LR
    A[Navegador<br/>:3000] -->|WebSocket| B[Gateway Proxy<br/>:3000/api/gateway/ws]
    B -->|WebSocket| C[Hermes Adapter<br/>:18789]
    C -->|HTTP OpenAI| D[Hermes API<br/>:8642]

    style A fill:#8b5cf6,color:#fff
    style B fill:#3b82f6,color:#fff
    style C fill:#f59e0b,color:#000
    style D fill:#22c55e,color:#000
```

Hermes Desktop no se modifica. Claw3D corre como capa independiente.

### Interacción Hermes + Claw3D

```mermaid
graph TB
    U[Usuario] -->|chatea| HD[Hermes Desktop<br/>App GUI]
    U -->|ve agentes| C3D[Claw3D<br/>Oficina 3D :3000]

    HD -->|controla| API[Hermes API Server<br/>:8642]
    C3D -->|WebSocket| ADPT[Hermes Adapter<br/>:18789]
    ADPT -->|HTTP| API

    API -->|genera| AGT[Agentes IA]
    AGT -->|aparecen en| C3D

    API -->|conecta| GW[Gateway<br/>Telegram / Discord]
    GW -->|acceso remoto| U

    style U fill:#8b5cf6,color:#fff
    style HD fill:#3b82f6,color:#fff
    style C3D fill:#f59e0b,color:#000
    style API fill:#22c55e,color:#000
    style ADPT fill:#ef4444,color:#fff
    style AGT fill:#06b6d4,color:#000
    style GW fill:#84cc16,color:#000
```

### Flujo de instalación

```mermaid
graph TD
    A[1 comando] --> B[Verifica Node.js<br/>Git + Hermes]
    B --> C[Activa API Server<br/>puerto 8642]
    C --> D[Clona Claw3D<br/>npm install]
    D --> E[Configura<br/>.env]
    E --> F[Despliega scripts<br/>+ accesos directos]
    F --> G[Inicia servicios<br/>+ abre oficina]

    style A fill:#8b5cf6,color:#fff
    style G fill:#22c55e,color:#000
```

### Uso diario

```mermaid
graph LR
    L[Launch] -->|inicia| O[Oficina 3D]
    O -->|trabajan| W[Agentes]
    W -->|terminan| S[Stop]
    S -->|limpia| L

    style L fill:#22c55e,color:#000
    style O fill:#8b5cf6,color:#fff
    style S fill:#ef4444,color:#fff
```

---

## Para agentes Hermes

Si sos un agente Hermes y necesitás instalar Claw3D, cargá la skill:

```
skill_view(name='hermes-claw3d-install')
```

O simplemente ejecutá el installer de arriba.

---

## Repo

https://github.com/Danelaton/HermesClaw3D

---

[English](README.md)
