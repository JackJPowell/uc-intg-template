#!/bin/bash
set -e
# TODO: Update the path if you rename the intg-template folder.
cd /app
exec /opt/venv/bin/python -u intg-template/driver.py "$@"
