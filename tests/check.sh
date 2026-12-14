#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash tests/install.sh
bash tests/apps.sh
python3 -B tests/measure.py
