#!/usr/bin/env bash
# Runs MoneyTrail from source on macOS or Linux.
# Works offline: dependencies are only installed if they are actually missing.
cd "$(dirname "$0")"
if ! python3 -c "import pandas, numpy, openpyxl" >/dev/null 2>&1; then
  echo "First run: installing dependencies. This needs internet ONCE."
  python3 -m pip install pandas numpy openpyxl xlrd pdfplumber pywebview || exit 1
fi
exec python3 MoneyTrail.py "$@"
