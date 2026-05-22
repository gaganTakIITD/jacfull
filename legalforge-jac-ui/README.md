# LegalForge Jac UI

Pure **`.cl.jac`** client — same screens and CSS as `../frontend-ui/`, served by **jac-client** (no `react-src`).

## Layout

| Path | Role |
|------|------|
| `main.jac` | App entry (`landing` / `login` / `app`) |
| `components/**/*.cl.jac` | UI (ported from React) |
| `lib/*.cl.jac` | API, constants, analysis helpers |
| `styles/` | `index.css` + `app.css` (copied from `frontend-ui/src`) |

Backend walkers live in `../service.jac` (Jac 0.9, port **8000**). This UI uses Jac 0.15+ client venv.

## Run

**Terminal 1 — backend**

```powershell
cd D:\JacHACS
.\start-jac.ps1
```

**Terminal 2 — UI**

```powershell
cd D:\JacHACS\legalforge-jac-ui
.\start-ui.ps1
```

`start-ui.ps1` runs `jac start --dev` so `/walker` requests proxy to the backend on port 8000 (required for Judge demo / login).

Open http://localhost:3000

- **Judge demo** — one-click NDA sample + guided coach
- **Login** — `analyst` / `analyst123` (requires backend on :8000)

## Build

```powershell
cd D:\JacHACS\legalforge-jac-ui
..\.venv-client\Scripts\jac.exe build main.jac
```

## Sync styles from React app

```powershell
Copy-Item ..\frontend-ui\src\index.css .\styles\index.css -Force
Copy-Item ..\frontend-ui\src\App.css .\styles\app.css -Force
```

Component logic must be updated manually in `.cl.jac` when `frontend-ui` changes.
