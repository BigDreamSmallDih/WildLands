#!/usr/bin/env bash
# Menjalankan seluruh test WILDLANDS dengan Godot headless.
# Pemakaian, dari mana saja: bash tests/run_tests.sh [filter]
# Variabel lingkungan: GODOT=/path/ke/godot (default: godot)
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT:-godot}"
FILTER="${1:-}"

if ! command -v "$GODOT_BIN" >/dev/null 2>&1; then
  echo "Godot tidak ditemukan: $GODOT_BIN (set variabel GODOT)" >&2
  exit 127
fi

args=(--headless --path "$REPO_ROOT" -s res://tests/run_tests.gd)
if [ -n "$FILTER" ]; then
  args+=("--" "--filter=$FILTER")
fi

log="$(mktemp)"
trap 'rm -f "$log"' EXIT

"$GODOT_BIN" "${args[@]}" 2>&1 | tee "$log"
status=${PIPESTATUS[0]}

if [ "$status" -ne 0 ]; then
  exit "$status"
fi
# Error runtime GDScript bisa menghentikan satu test tanpa menggagalkan hitungan
# assertion; anggap SCRIPT ERROR sebagai kegagalan.
if grep -q "SCRIPT ERROR" "$log"; then
  echo "SCRIPT ERROR terdeteksi saat test; dihitung gagal." >&2
  exit 1
fi
exit 0
