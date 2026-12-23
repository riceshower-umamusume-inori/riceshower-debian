#!/usr/bin/env bash
set -Eeuo pipefail

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
installer="$root/scripts/install-enhanced-h264ify.sh"

test -f "$installer"
bash -n "$installer"
grep -Fq "omkfmpieigblcllmkgbflkikinpkodlk" "$installer"
grep -Fq "9a41dee2-b924-4161-a971-7fb35c053a4a" "$installer"
grep -Fq "force_installed" "$installer"
grep -Fq "latest.xpi" "$installer"
grep -Fq "riceshower-enhanced-h264ify.json" "$installer"
grep -Fq "install-enhanced-h264ify.sh" "$root/install.sh"

printf 'enhanced-h264ify browser policy checks passed\n'
