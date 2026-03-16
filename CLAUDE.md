# Generic Code Standards

Python 3.14 async backend conventions. Async throughout (asyncpg, httpx).

## Code Style

- Use async/await for all I/O — never use sync database calls.
- Pydantic v2 for all request/response schemas. Use `field_validator` for custom validation.
- All endpoints return structured error JSON: `{"error": {"code": "...", "message": "..."}, "request_id": "..."}`.
- Webhook URLs must pass SSRF validation (DNS resolution + private IP blocking).
- Use `hmac.compare_digest()` for any secret/token comparison.
- **NEVER use `print`** — use `logging` instead.
- **NEVER access environment variables directly** — always use a centralised Pydantic Settings config.
- **NEVER use raw string literals as identifiers or discriminators** — use `StrEnum` for any group of related string values (statuses, types, roles, sources), or a `SCREAMING_SNAKE_CASE` module-level constant for one-off fixed strings. Bare strings like `"pending"`, `"webhook"`, or `"internal"` scattered in logic are forbidden.
- **No magic values** — numeric literals, timeout seconds, retry counts, threshold values, etc. must be named constants or config settings, never inlined. If a value has meaning beyond its literal, give it a name.
- **Prefer classes over loose functions** — group related functionality into classes rather than scattering free functions across a module. A service, client, or handler should be a class with a clear responsibility. Standalone utility functions are fine only when they are truly stateless and independent of each other.

### Type Hints (strictly enforced)

- Every function **must** have type hints on all parameters and the return type.
- Functions that return nothing must be annotated `-> None`.
- **Never** use `List`, `Dict`, `Tuple`, or `Optional` — use `list`, `dict`, `tuple`, and `X | None`.
- **Never** use bare `list`, `dict`, or `tuple` — always supply a specific element type (e.g. `list[str]`).
- `*args` and `**kwargs` must be typed: `*args: SomeType` / `**kwargs: dict[str, SomeType]`.
- Avoid `dict[str, Any]` when key names are known — use a Pydantic `BaseModel` instead.
- **Never** declare empty collections without a type: use `elements: list[Element] = []`, not `elements = []`.

### Docstrings

- Every function **must** have a docstring. Use **reST / Sphinx** format.

## Architecture

- **Layered architecture**: repository → service → router. Never put SQL or business logic in routers.
- **Dependency injection** via `dependency-injector` with a single declarative `Container` class. All services are wired through it — **never instantiate services directly** in routers or other services. Use `Singleton` for stateful/IO-bound providers, `Factory` for stateless ones. Dependencies are constructor-injected via provider references.
- **Pure domain logic** lives in a `domain/` layer with no I/O.

## Testing

### With the DI container
- **Integration tests**: Use `container.<provider>.override(providers.Object(mock))` to inject mocks. Call `container.reset_singletons()` after overrides so dependent singletons are re-created with new mocks.
- **Unit tests**: Don't use the container — instantiate services directly with mocked collaborators passed to the constructor.

### Test conventions
- Hardcode expected values — never derive them from the code under test.
- Write 2+ negative cases per happy path.
- Prefer integration tests over unit tests.
- Use realistic fixtures.

## Workflow

- Run `ruff check .` and `ruff format --check .` before committing.
- **After ANY code change**, run `ruff` and `mypy` to verify quality requirements are met.
- When a **C901** (complexity) violation is raised, **refactor** the function — never suppress it with `# noqa: C901`.
- **NEVER run `python` directly** — always use `uv run python`.

## Security

- **NEVER ask for, log, or expose API keys, tokens, or secrets in conversation.** Secrets go in `.env` files or environment variables only.
- When writing test `.http` files, reference secrets via `{{$dotenv VARIABLE}}` from a gitignored `.env`.
- Never hardcode credentials in source files, test files, or commit messages.
