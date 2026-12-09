#!/bin/bash
here=$(cd "$(dirname "$0")" && pwd)
echo "== process chain (innermost first)"
p=$$; n=0
while [ -n "$p" ] && [ "$p" -ge 1 ] && [ $n -lt 12 ]; do
  printf 'pid=%s comm=%s argv0=%s\n' "$p" "$(ps -o comm= -p "$p" 2>/dev/null)" "$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | head -1)"
  [ "$p" -eq 1 ] && break
  p=$(ps -o ppid= -p "$p" 2>/dev/null | tr -d ' '); n=$((n+1))
done
for v in target base; do
  echo "== $v"
  echo "fm-harness.sh verdict: $(bash "$here/$v/bin/fm-harness.sh" 2>&1)"
  echo "session-lock walk pids: $( . "$here/$v/bin/fm-session-lock-lib.sh"; fm_harness_ancestry_pids 2>&1 | tr '\n' ' ')"
done
