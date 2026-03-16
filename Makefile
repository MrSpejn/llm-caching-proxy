.PHONY: lint typecheck check test test-unit test-integration install-precommit

lint:
	uv run ruff check .
	uv run ruff format --check .

typecheck:
	uv run mypy .

check: lint typecheck

test:
	uv run pytest

test-unit:
	uv run pytest -m unit

test-integration:
	uv run pytest -m integration

install-precommit:
	uv sync --group dev
	uv run pre-commit install
