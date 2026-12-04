# Code Style

- Code line length: 120
- Use double quotes by default.
- Ruff, mypy, and pytest settings live in `pyproject.toml` and follow uc-intg-demo.
- Tool checks target Python 3.11, the minimum supported version; development and builds use Python 3.14.

## Tooling

Install the default development environment, including test, lint, typing, and build tools:

```shell
uv sync
```

### Verify

Run the code checks on a local developer machine:

> **Note:** Replace `intg-template` with your integration folder name.

```shell
uv run ruff check intg-template
uv run mypy
uv run pytest
```

When renaming the integration folder, update its paths in `pyproject.toml` too.
Add tests under `tests/`; pytest adds the integration folder to its import path.
The template does not yet include a test suite.

Mypy checks function annotations and bodies, including source from the pinned UC
libraries that lack `py.typed` markers. Annotate new integration code accordingly.

### Format Code
```shell
uv run ruff format intg-template
```

Configure your editor to use Ruff for formatting and import sorting.

### Sort Imports

```shell
uv run ruff check --select I --fix intg-template
```
