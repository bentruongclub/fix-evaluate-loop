#!/usr/bin/env bash
# Checks for install.sh:
#   1. --help prints exactly the header comment block (every "#" line after the
#      shebang, up to the first line that is not a comment). install.sh prints
#      help with a hand-counted line range in the sibling skills' installers,
#      and that range drifted in plugin-load-check (its PR #2 and PR #3).
#   2. --target with no value prints an error instead of exiting silently.
# Runs install.sh with bash, so it does not depend on the executable bit.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

status=0
expected="$(awk 'NR == 1 { next } /^#/ { sub(/^# ?/, ""); print; next } { exit }' install.sh)"
actual="$(bash install.sh --help)"
code=$?
if [[ "$code" -ne 0 ]]; then
  echo "FAIL  install.sh --help exited $code, want 0"; status=1
elif [[ "$actual" != "$expected" ]]; then
  echo "FAIL  install.sh --help does not match its header comment block:"
  diff <(printf '%s\n' "$expected") <(printf '%s\n' "$actual") | sed 's/^/      /'
  status=1
else
  echo "PASS  install.sh --help"
fi

err="$(bash install.sh --target 2>&1 >/dev/null)"; code=$?
if [[ "$code" -eq 0 ]]; then
  echo "FAIL  install.sh --target exited 0, want non-zero"; status=1
elif [[ -z "$err" ]]; then
  echo "FAIL  install.sh --target exited $code with no error message"; status=1
else
  echo "PASS  install.sh --target reports: $err"
fi
exit "$status"
