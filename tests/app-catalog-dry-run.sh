#!/bin/sh
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
binary=${1:-"$root/target/release/riceshower"}
if [ ! -x "$binary" ]; then
    printf '%s\n' "RiceShower CLI binary is not executable: $binary" >&2
    exit 1
fi
for manifest in "$root"/apps/*.toml; do
    app_id=$(python3 - "$manifest" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as stream:
    print(tomllib.load(stream)["id"])
PY
)
    printf '\n%s\n' "Dry-run app: $app_id"
    "$binary" install-app "$app_id" --dry-run
done
