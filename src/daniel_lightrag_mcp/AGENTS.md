# PACKAGE KNOWLEDGE BASE

## OVERVIEW
Active Python package for the LightRAG MCP server.
Single-package `src/` layout; runtime logic is centralized rather than split into subpackages.

## KEY FILES
| File | Role | When to edit |
|------|------|--------------|
| `server.py` | MCP server, tool definitions, tool dispatch, stdio bootstrap | Add/change MCP tools, request validation, response shaping |
| `client.py` | Async HTTP client for LightRAG API | Add/change upstream API calls, transport behavior, error mapping |
| `models.py` | Pydantic request/response schemas | Add/change typed request or response payloads |
| `cli.py` | Console-script wrapper | Change installed CLI startup behavior |
| `__main__.py` | `python -m daniel_lightrag_mcp` entry | Change module execution path |
| `__init__.py` | Public package exports | Update exported API surface |

## RUNTIME SHAPE
- MCP stdio server, not a conventional HTTP app.
- Real runtime bootstrap is `server.py:main()`.
- Installed command `daniel-lightrag-mcp` goes through `cli.py`.
- `python -m daniel_lightrag_mcp` goes through `__main__.py`.
- Global `lightrag_client` is shared from `server.py`; be careful with lifecycle changes.

## CHANGE MAP
### Adding a new MCP tool
1. Define/list the tool in `server.py` list-tools handling.
2. Add call handling in `server.py` tool dispatch.
3. Add/update request/response models in `models.py` if needed.
4. Add/update upstream API method in `client.py`.
5. Update tests in `/tests`:
   - `test_server.py`
   - `test_client.py`
   - `test_models.py`
   - `test_integration.py` when workflow coverage is needed.

### Changing API behavior
- Prefer changing `client.py` and `models.py` first.
- Keep `server.py` orchestration thin when possible.
- Reuse the existing `LightRAGError` hierarchy instead of inventing parallel error types.

## PACKAGE CONVENTIONS
- Keep public functions typed; repo mypy config disallows untyped defs.
- Reuse the existing LightRAG error hierarchy from `client.py`.
- Keep request/response schemas in `models.py`; do not bury payload shapes inside handlers.
- Preserve compatibility aliases in `models.py` (`entities` / `relations`) unless intentionally breaking compatibility.
- Respect existing validation constraints and allowed query modes.
- Prefer minimal edits in `server.py`; it is large and highly centralized.
- Follow existing async style for runtime-facing code.

## CONSTRAINTS
- Always provide `file_source` for text insertion flows; omission previously caused database corruption.
- Preserve backward compatibility unless the change is explicitly breaking.
- Be careful with debug logging; request/response details may expose sensitive data.
- Do not move runtime code into archive-style experimental scripts; `archive/` is historical, not active source.

## WHERE TO LOOK
- Tool registration/dispatch issue -> `server.py`
- HTTP transport or status-code mapping -> `client.py`
- Pydantic validation / schema mismatch -> `models.py`
- CLI startup mismatch -> `cli.py`, `__main__.py`, `pyproject.toml`
- Public import/API surface -> `__init__.py`

## AVOID
- Inventing subpackages or architecture layers that do not exist.
- Treating this as a web server app with routes/controllers.
- Duplicating schema definitions across `server.py` and `models.py`.
- Silent behavior changes that break existing tool names or response fields.
