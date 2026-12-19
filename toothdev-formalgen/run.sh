#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
lean -o MechCore.olean MechCore.lean
LEAN_PATH=. lean -o ToothDev.olean ToothDev.lean
LEAN_PATH=. lean Theorems.lean
echo "All tooth development theorems verified."
