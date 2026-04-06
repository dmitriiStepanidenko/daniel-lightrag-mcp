# TEST SUITE KNOWLEDGE BASE

## OVERVIEW
Centralized pytest suite for the whole repository.
Tests live only in `tests/`; there are no colocated tests under `src/`.

## FILE MAP
| File | Role |
|------|------|
| `conftest.py` | Shared fixtures, mock responses, event loop setup |
| `test_server.py` | MCP server/tool registration and handler behavior |
| `test_client.py` | LightRAG client HTTP behavior, error mapping, streaming |
| `test_models.py` | Pydantic model validation and serialization |
| `test_integration.py` | Mock-backed end-to-end workflows and concurrency |
| `test_runner.py` | Repo-specific runner for grouped suites and coverage |
| `README.md` | Human-oriented test suite guide |

## DISCOVERY RULES
Driven by `../pytest.ini`:
- `testpaths = tests`
- files: `test_*.py`
- classes: `Test*`
- functions: `test_*`
- `asyncio_mode = auto`
- strict markers/config enabled

## REAL ORGANIZATION
- Test grouping is primarily by file name and concern.
- `test_runner.py` categories are the real suite splitter:
  - `all`
  - `unit`
  - `integration`
  - `models`
  - `server`
  - `client`
- Declared pytest markers (`unit`, `integration`, `slow`) exist, but actual suite organization relies more on files than marker usage.

## COMMANDS
```bash
pytest
python3 tests/test_runner.py all --verbose
python3 tests/test_runner.py all --coverage
pytest tests/test_server.py
```

## TESTING STYLE
- Mock-first: no live LightRAG server required for normal test runs.
- Async-heavy for server/client/integration tests.
- Model tests are mostly synchronous.
- Use shared fixtures from `conftest.py` instead of rebuilding mock payloads ad hoc.
- Prefer `AsyncMock`, reusable mock responses, and explicit assertion of request/response shapes.

## WHEN YOU CHANGE CODE
- `server.py` change -> update `test_server.py`; add `test_integration.py` coverage if workflow behavior changes.
- `client.py` change -> update `test_client.py`.
- `models.py` change -> update `test_models.py`.
- Cross-layer behavior change -> likely touch both focused tests and integration coverage.

## LOCAL CONVENTIONS
- Integration tests are still mock-backed, not live-service tests.
- Concurrency behavior is covered in `test_integration.py`; preserve async semantics when changing runtime code.
- Keep naming descriptive: `test_<behavior>_<outcome>` is the established pattern.
- Prefer focused assertions over broad snapshot-style checks.

## AVOID
- Adding colocated tests under `src/`; current repo convention is centralized tests.
- Requiring external services for standard test runs.
- Creating new pytest markers casually; `pytest.ini` is strict.
- Encoding suite grouping assumptions that conflict with `test_runner.py`.
