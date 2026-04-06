# PROJECT KNOWLEDGE BASE

## OVERVIEW
Python `src/`-layout MCP server that fronts the LightRAG API.
Main active code lives in `src/daniel_lightrag_mcp/`; tests are centralized in `tests/`; `archive/` is historical reference material.

## STRUCTURE
```text
./
├── src/daniel_lightrag_mcp/   # active package: server, client, models, CLI
├── tests/                     # centralized pytest suite + custom runner
├── archive/                   # historical scripts/docs/reports; not primary implementation
├── pyproject.toml             # packaging, formatting, typing rules, console script
├── pytest.ini                 # pytest discovery + strict settings
├── README.md                  # user-facing overview and runtime usage
├── CONTRIBUTING.md            # contributor workflow and expectations
├── CONFIGURATION_GUIDE.md     # runtime/security configuration guidance
└── IMPLEMENTATION_GUIDE.md    # historical implementation fixes and gotchas
```

## CHILD GUIDES
- `src/daniel_lightrag_mcp/AGENTS.md` — source-package guidance.
- `tests/AGENTS.md` — test-suite guidance.

## WHERE TO LOOK
| Task | Location | Notes |
|------|----------|-------|
| Runtime startup | `src/daniel_lightrag_mcp/server.py` | Real async MCP stdio bootstrap |
| CLI entry | `pyproject.toml`, `src/daniel_lightrag_mcp/cli.py`, `src/daniel_lightrag_mcp/__main__.py` | Installed command + `python -m` path |
| Upstream API integration | `src/daniel_lightrag_mcp/client.py` | HTTP calls, status mapping, transport behavior |
| Request/response shapes | `src/daniel_lightrag_mcp/models.py` | Pydantic schema source of truth |
| Tool behavior tests | `tests/test_server.py` | MCP tool registration and dispatch |
| Client tests | `tests/test_client.py` | httpx behavior, error mapping, streaming |
| Model tests | `tests/test_models.py` | validation and serialization |
| Workflow coverage | `tests/test_integration.py` | mock-backed end-to-end paths |
| Repo workflow | `CONTRIBUTING.md` | formatting, typing, PR expectations |
| Security/runtime config | `CONFIGURATION_GUIDE.md` | env vars, key handling, exposure warnings |

## COMMANDS
```bash
pip install -e .
pip install -e ".[dev]"
daniel-lightrag-mcp
python -m daniel_lightrag_mcp
pytest
python3 tests/test_runner.py all --verbose
black src/ tests/
isort src/ tests/
mypy src/
```

## CONVENTIONS
- Python 3.8+ target.
- `src/` layout; only active package is `src/daniel_lightrag_mcp`.
- Black line length 88.
- isort uses Black profile.
- mypy has `disallow_untyped_defs = true`.
- Tests are centralized under `tests/`, not colocated under `src/`.
- pytest runs with strict markers/config and `asyncio_mode = auto`.
- Public functions should be typed; public functions/classes should have docstrings.
- Prefer checked-in config (`pyproject.toml`, `pytest.ini`) over prose docs when they differ.

## ANTI-PATTERNS / CONSTRAINTS
- Always provide `file_source` for text insertion flows; omission previously caused database corruption.
- Preserve backward compatibility unless the change is intentionally breaking.
- Do not store API keys in config files; use environment variables.
- Do not expose LightRAG to untrusted networks.
- Treat debug logging as potentially sensitive.
- Do not assume CI workflows, Docker setup, JS/TS tooling, or package-manager scripts exist here.
- Do not treat `archive/` as active implementation space.

## REPO-SPECIFIC NOTES
- No GitHub Actions, Makefile, Dockerfile, or Node tooling were found.
- `tests/test_runner.py` is the main repo-specific automation helper beyond plain `pytest`.
- `archive/` has many scripts/docs, but they are retained history, not the primary code path.
- `.gitignore` contains a contradictory note around `archive/`; trust current tracked file layout over that comment.
