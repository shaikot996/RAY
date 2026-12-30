#!/usr/bin/env bash
# Run from a source checkout with Mathics3, NumPy and SymPy installed.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
python Tests/check_wl_structure.py
python Tests/check_standalone_consistency.py
for target in RAY.wl Kernel/RAY.wl; do
  { printf 'Get["%s"];\n' "$target"; cat Tests/RAY_Dynamic_Tests.wl; } > "$work/check.wl"
  mathics -q -f "$work/check.wl" > "$work/output"
  grep '^CHECKS ' "$work/output"
  grep '^JET ' "$work/output" > "$work/current"
  if [[ -f "$work/first" ]]; then cmp "$work/first" "$work/current"; else cp "$work/current" "$work/first"; fi
done
python Tests/check_dynamic.py < "$work/output"
