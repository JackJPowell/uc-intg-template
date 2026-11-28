# Licenses

To generate the license overview file for remote-ui, [pip-licenses](https://pypi.org/project/pip-licenses/) is used
to extract the license information in JSON format. The output JSON is then transformed in a Markdown file with a
custom script.

Use the committed dependency baseline and the packaging-only license tool:

```shell
uv sync --no-dev --group build
uv run --no-dev --group build pip-licenses --python .venv/bin/python \
  --with-description --with-urls \
  --with-license-file --no-license-path \
  --with-notice-file \
  --ignore-packages pip-licenses prettytable pyinstaller pyinstaller-hooks-contrib packaging altgraph setuptools pefile pywin32-ctypes \
  --format=json > licenses.json
```

The exclusions omit packaging tools from the runtime license overview. Restore the
default development environment afterwards with `uv sync`.

Transform:
```shell
cd tools
node transform-pip-licenses.js ../licenses.json licenses.md
```
