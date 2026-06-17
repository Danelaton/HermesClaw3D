# HermesClaw3D

**1 comando = oficina 3D para tus agentes Hermes.**

Integra [Hermes Desktop](https://hermes-agent.nousresearch.com) + [Claw3D](https://github.com/iamlukethedev/Claw3D) automáticamente. Sin configuraciones manuales, sin editar archivos, sin buscar puertos.

---

## Instalación

### Windows (PowerShell como Administrador)

```powershell
irm https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/install.ps1 | iex
```

### Mac / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/install.sh | bash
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
irm https://raw.githubusercontent.com/Danelaton/HermesClaw3D/main/uninstall.ps1 | iex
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

```
Claw3D UI (:3000) → Gateway Proxy → Hermes Adapter (:18789) → Hermes API (:8642)
```

Hermes Desktop no se modifica. Claw3D corre como capa independiente.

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
