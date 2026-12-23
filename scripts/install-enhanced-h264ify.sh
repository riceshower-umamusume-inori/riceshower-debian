#!/usr/bin/env bash
set -Eeuo pipefail

EXTENSION_ID='{9a41dee2-b924-4161-a971-7fb35c053a4a}'
FIREFOX_URL='https://addons.mozilla.org/firefox/downloads/latest/enhanced-h264ify/latest.xpi'
CHROMIUM_ID='omkfmpieigblcllmkgbflkikinpkodlk'
CHROMIUM_UPDATE_URL='https://clients2.google.com/service/update2/crx'
installed=0

has_command() {
  command -v "$1" >/dev/null 2>&1
}

write_chromium_policy() {
  local policy_dir=$1
  local policy_file="$policy_dir/riceshower-enhanced-h264ify.json"
  local temporary
  temporary=$(mktemp)
  printf '{"ExtensionInstallForcelist":["%s;%s"]}\n' "$CHROMIUM_ID" "$CHROMIUM_UPDATE_URL" > "$temporary"
  sudo install -D -m 0644 "$temporary" "$policy_file"
  rm -f "$temporary"
  printf 'enhanced-h264ify: managed Chromium policy installed at %s\n' "$policy_file"
}

write_firefox_policy() {
  local policy_file=/etc/firefox/policies/policies.json
  local temporary
  temporary=$(mktemp)
  printf '{}\n' > "$temporary"
  sudo python3 - "$temporary" "$policy_file" "$EXTENSION_ID" "$FIREFOX_URL" <<'PY'
import json
import os
import sys
import tempfile

temporary, target, extension_id, install_url = sys.argv[1:]
data = {}
if os.path.isfile(target):
    with open(target, encoding="utf-8") as source:
        data = json.load(source)
policies = data.setdefault("policies", {})
settings = policies.setdefault("ExtensionSettings", {})
settings[extension_id] = {
    "installation_mode": "force_installed",
    "install_url": install_url,
}
directory = os.path.dirname(target)
os.makedirs(directory, exist_ok=True)
fd, staged = tempfile.mkstemp(prefix=".policies-", dir=directory, text=True)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as output:
        json.dump(data, output, indent=2)
        output.write("\n")
    os.replace(staged, target)
finally:
    if os.path.exists(staged):
        os.unlink(staged)
PY
  rm -f "$temporary"
  printf 'enhanced-h264ify: managed Firefox policy installed at %s\n' "$policy_file"
}

if has_command firefox || has_command firefox-esr || has_command firefox-nightly; then
  write_firefox_policy
  installed=1
fi

if has_command chromium || has_command chromium-browser; then
  write_chromium_policy /etc/chromium/policies/managed
  installed=1
fi

if has_command google-chrome || has_command google-chrome-stable; then
  write_chromium_policy /etc/opt/chrome/policies/managed
  installed=1
fi

if has_command brave-browser || has_command brave; then
  write_chromium_policy /etc/brave/policies/managed
  installed=1
fi

if [[ $installed -eq 0 ]]; then
  printf 'enhanced-h264ify: no supported browser found; skipped\n'
fi
