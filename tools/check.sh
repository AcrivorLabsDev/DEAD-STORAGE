#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
: "${GODOT:?Set GODOT to the path of the Godot 4.8 executable}"
if [[ "$GODOT" == */* && "$GODOT" != /* ]]; then
    GODOT="$OLDPWD/$GODOT"
fi

engine_errors='SCRIPT ERROR|Parse Error|ERROR:|WARNING:'

run_godot() {
    local title=$1 output status=0
    shift
    output=$("$GODOT" --headless --path "$PWD" "$@" 2>&1) || status=$?
    if (( status != 0 )) || [[ "$output" =~ $engine_errors ]]; then
        printf '%s failed\n%s\n' "$title" "$output" >&2
        return 1
    fi
    if [[ "$title" != "Headless import" ]]; then
        printf '%s\n' "$output"
    fi
}

while IFS= read -r -d '' path; do
    if [[ $(< "$path") == *'"""'* ]]; then
        printf '%s: Python-style docstring in GDScript\n' "$path" >&2
        exit 1
    fi
done < <(find src tests tools -type f -name '*.gd' -print0)

run_godot "Headless import" --editor --import --lsp-port 0 --dap-port 0
printf 'Headless import passed.\n'
printf 'Docstring check passed.\n'
run_godot "Parse check" --script res://tools/parse_scripts.gd
run_godot "Data validation" --script res://tools/validate_data.gd
run_godot "Unit tests" --script res://tests/run_tests.gd
printf 'All checks passed.\n'
