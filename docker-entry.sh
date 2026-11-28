#!/bin/bash
set -e
# TODO: Update the path if you rename the intg-template folder.
cd /app
exec python -u intg-template/driver.py
