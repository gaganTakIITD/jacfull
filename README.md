# LegalForge AI -- Multi-Agent Contract Intelligence Platform

> Six Jac walker-agents swarm through any contract -- parsing clauses, detecting contradictions, checking compliance, scoring risk, negotiating better terms, and generating audit reports. The runtime is **Jac Cloud (`jac serve`)** -- the walkers themselves are the live REST API.

Built for **JacHacks Spring 2026** (May 15-19, virtual). Track: **Agentic AI**.

**Runs locally only** -- no cloud deploy required. Clone the repo, run `install.ps1`, then `start-demo.ps1`. API keys stay in `backend/.env` (gitignored); demo mode works without keys.

The entire stack is now **pure Jac** -- the backend (`service.jac`, `agents/*.jac`) AND the UI (`legalforge-jac-ui/*.cl.jac`). No JSX, no React source, no `npm run dev`.

---

## Clone & run locally

```powershell
git clone https://github.com/<your-github-username>/LegalForge-AI.git
cd LegalForge-AI
.\install.ps1            # provisions .venv-jac (backend) + .venv-client (UI compiler)
.\start-demo.ps1         # backend on :8000 + jac-client UI on :3000, opens the browser
```

Open <http://localhost:3000> -- login `analyst` / `analyst123` or hit **Run a live NDA demo**.

### Manual two-terminal launch

```powershell
# Terminal 1 -- Jac backend (walker runtime)
.\start-jac.ps1
# Terminal 2 -- pure-Jac UI (jac-client compiler)
cd legalforge-jac-ui
..\.venv-client\Scripts\jac.exe start
```

The legacy `frontend-ui/` React app is retained as a reference for the visual design; it is not required and is not part of the demo.

---

## Architecture

```
+--------------------------------+      +------------------------------+
|  legalforge-jac-ui (.cl.jac)   | ---> |  Jac Cloud  (`jac serve`)    |
|  jac-client compiles to React  |      |  service.jac on  :8000       |
+--------------------------------+      +------------------------------+
                                    |  walker login
                                    |  walker get_sample / list_samples
                                    |  walker analyze   (orchestrator)
                                    |  walker health
                                    v
                          +------------------------------+
                          |  Jac walkers (agents/*.jac)  |
                          |  spawn on Contract + Clause  |
                          |  edges: contains, references,  |
                          |  modifies, contradicts,      |
                          |  governed_by + by llm()      |
                          +------------------------------+
```

- **Native language: Jac.** Analysis runs through `agents/*.jac` walkers
  spawned on the OSP graph (`Contract` → `Clause` nodes, mesh edges).
- **`service.jac`** orchestrates: `ParserAgent` → `MeshEnrichmentWalker` →
  `ContradictionWalker` → `ComplianceWalker` → `RiskScorerWalker` →
  `NegotiationWalker` → `ReportGeneratorWalker` → `GraphExportWalker`.
- **Structural rules** live in `tools/structural_rules.jac` (liability cap vs
  uncapped indemnity, ownership conflicts).
- **Jac-native auth + sample contracts** in `security/auth_gate.jac` and
  `jac_data/samples.jac`.
- **No Python agent mirror** — `backend/` holds only optional API keys (`.env`).

---

## Quick start (Windows)

### 1. Install everything
```powershell
.\install.ps1
```

This:
1. Installs Python 3.12 via winget if missing (Jac runtime requires 3.12+).
2. Provisions `.venv-jac` with `jaclang==0.9.*` + `jac-cloud` (backend walker runtime).
3. Provisions `.venv-client` with `jaclang>=0.15` + `jac-client` (UI compiler).
4. Creates `backend\.env` from the template -- add a Gemini key there if you want full LLM mode.

### 2. One-command demo
```powershell
.\start-demo.ps1
```
Frees ports 3000/8000, boots the backend, waits for health, boots the pure-Jac UI,
opens the browser, and tails both processes. Ctrl+C stops both cleanly.

### Manual two-terminal launch
```powershell
# Terminal 1
.\start-jac.ps1
# Terminal 2
cd legalforge-jac-ui
..\.venv-client\Scripts\jac.exe start
```
Open <http://localhost:3000>. Login `analyst / analyst123` and click any sample contract -> **Dispatch walker swarm**.

---

## Jac surface area (what judges see)

| File | What it shows |
|------|---------------|
| `service.jac` | Live runtime. `walker analyze` spawns Jac agent walkers on the graph. |
| `main.jac` | `walker AnalyzeContract` orchestrator (same spawn chain as service). |
| `agents/*.jac` | 7 walkers: parser, mesh, contradiction, compliance, risk, negotiation, export. |
| `tools/structural_rules.jac` | Deterministic cross-clause legal patterns (mesh-first). |
| `tools/clause_classifier.jac` | Shared clause taxonomy for all walkers. |
| `graph/nodes.jac` | 7 node types + 8 edge types (Object-Spatial Programming schema). |
| `tools/legal_tools.jac` | Tool functions (statute lookup, penalty calc, benchmarks). |
| `security/auth_gate.jac` | RBAC walker pattern. |

### Walker endpoints exposed by `jac serve service.jac`

| Endpoint | Walker | Purpose |
|----------|--------|---------|
| `POST /walker/login` | `login` | Auth, returns JWT |
| `POST /walker/list_samples` | `list_samples` | List demo contracts |
| `POST /walker/get_sample` | `get_sample` | Fetch sample text |
| `POST /walker/analyze` | `analyze` | Full 6-agent pipeline + UI payload |
| `POST /walker/health` | `health` | Runtime + graph stats |

Try them live at <http://localhost:8000/docs>.

---

## Demo accounts

| Username | Password    | Role    | Permissions                                |
|----------|-------------|---------|--------------------------------------------|
| admin    | admin123    | Admin   | Full access                                |
| analyst  | analyst123  | Analyst | Read + Analyze + Negotiate                 |
| viewer   | viewer123   | Viewer  | Read only                                  |

## Sample contracts

1. **Mutual NDA** -- Acme Corp & TechStart Inc (liability cap contradiction)
2. **SaaS Agreement** -- CloudForge & MegaCorp (GDPR violations)
3. **M&A Letter of Intent** -- $50M deal (unconscionable non-compete)

---

## Stack

- **Jac** + **Jac Cloud** (`jac-cloud`) -- live runtime, walkers as REST
- **jac-client** -- UI authored in `.cl.jac`, compiles to a React bundle
- **byllm** -- `by llm()` ability declarations (in `agents/*.jac`)
- **Python 3.12** -- Jac runtime host
- **Gemini via byllm/litellm** (configurable)
- **Framer Motion + lucide-react** -- swarm visualisation, imported directly from Jac

---

## Project layout

```
JacHACS/
|-- service.jac                  # *** Jac Cloud entry: jac serve service.jac
|-- _bootstrap.py                # legacy bootstrap helper (not required in runtime path)
|-- jac.toml                     # Jac project config (byllm + serve)
|-- main.jac                     # AnalyzeContract orchestrator (Jac spec)
|-- agents/*.jac                 # 6 walker-agents (by llm())
|-- graph/nodes.jac              # OSP schema
|-- tools/legal_tools.jac        # tool functions
|-- security/auth_gate.jac       # RBAC walker
|-- jac_data/samples.jac         # Jac-native demo contracts
|-- security/auth_gate.jac       # Jac-native auth + RBAC helpers
|-- legalforge-jac-ui/           # *** Pure-Jac UI (.cl.jac via jac-client) -- the demo runs here
|-- frontend-ui/                 # Legacy React reference (kept for visual parity comparison)
|-- start-demo.ps1               # One-command launcher (backend + UI + browser)
|-- start-jac.ps1                # Backend only (port 8000)
|-- install.ps1 / install.sh
`-- README.md
```

---

## Deployment

Today: localhost only (`jac serve` + `jac start` for the client bundle).
Hosting any Jac Cloud instance follows the same two-process model --
expose `:8000` for the walker API and serve the built
`legalforge-jac-ui/.jac/client/dist` from any static host (or
reverse-proxy alongside `jac serve`).

---

*Built for JacHacks Spring 2026 -- May 15-19, 2026.*
