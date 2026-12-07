#!/bin/bash
# Automated headless smoke + save/load verification suite for toten-eisenritter-tc.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
python3 -I "$root/tools/build.py" -test >/dev/null
fail=0
for m in "0" "8"; do
  out=$("$root/tools/headless.sh" 25 +g_dynamiclights 1 +toten_eisenritter_startmap "$m" +map Level +wolfmod_test smoke 2>&1 || true)
  if echo "$out" | grep -q "WOLFMODTEST smoke PASS"; then
    echo "PASS [$m]: $(echo "$out" | grep -m1 "WOLFMODTEST smoke PASS")"
  else
    echo "FAIL [$m]"
    fail=1
  fi
done
"$root/tools/headless.sh" 25 +toten_eisenritter_startmap "0" +map Level -cmdat "35=save featuretest" >/dev/null 2>&1 || true
out=$("$root/tools/headless.sh" 25 +toten_eisenritter_startmap "0" +map Level +wolfmod_test smoke -cmdat "10=load featuretest" 2>&1 || true)
if echo "$out" | grep -q "WOLFMODTEST smoke PASS"; then
  echo "PASS [save/load]: roundtrip verified"
else
  echo "FAIL [save/load]"
  fail=1
fi
python3 -I "$root/tools/check_ter.py" || fail=1
exit $fail
