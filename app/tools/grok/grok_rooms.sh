#!/bin/zsh
# 방당 3편씩(3분 제한 안에 끝나도록) 차례로. LIMIT(3) 이면 멈춤.
#   zsh tools/grok/grok_rooms.sh <편id>...
cd "$(dirname "$0")/../.."
ids=("$@")
for ((k=1; k<=${#ids}; k+=3)); do
  zsh tools/grok/grok_rewrite_run.sh ${ids[k,k+2]}; rc=$?
  [[ $rc -eq 3 ]] && { echo "LIMIT — 전체 멈춤"; exit 3; }
done
for i in $ids; do [[ -s data/review/grok/out/$i.md ]] && python3 tools/grok/pl_grok_io.py check $i || echo "$i 없음"; done
