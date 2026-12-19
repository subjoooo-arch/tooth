#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
lean -o OrthoCore.olean OrthoCore.lean
LEAN_PATH=. lean -o OrthoMech.olean OrthoMech.lean
python3 gen_chains.py
LEAN_PATH=. lean -o OrthoExt.olean OrthoExt.lean
LEAN_PATH=. lean Chains.lean
LEAN_PATH=. lean Discovery.lean
python3 gen_regimes.py
LEAN_PATH=. lean -o Regimes.olean Regimes.lean
echo "All chains and theorems verified."
echo "── Assumptions used by each theorem ──"
LEAN_PATH=. lean Audit.lean
