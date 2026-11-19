#!/bin/zsh
# 회화 Grok 재작성 회차(PC 크롬 9249, 「빠른」 모드 — 2026-11-18 uk 원칙). 방 하나에 N편 — 첫 메시지만 규칙 첨부, 이후 파일 이름 한 줄.
# Gemini 검수 파일(data/review/gemini/<id>.md)이 있으면 같이 첨부하고 그 지적을 반영해 다시 쓰게 한다(Claude 는 대사 안 고침).
#   zsh tools/grok/grok_rewrite_run.sh <편id>...      결과 data/review/grok/out/<id>.md, 로그 data/review/grok/run.log
cd "$(dirname "$0")/../.."
export GROK_CDP_PORT=9249
chat=""
for id in "$@"; do
  out=data/review/grok/out/$id.md
  [[ -s $out ]] && { echo "skip $id"; continue; }
  gem=data/review/gemini/$id.md
  att=(data/review/grok/src/$id.txt); ask="모든 줄 새로(그대로 금지), 화자 A·B 바꾸지 말 것, es_f 유지"
  [[ -s $gem ]] && { att+=($gem); ask="$id.txt 는 지난 답. 첨부한 ${id}.md(Gemini 검수) 지적을 반영해 모든 줄 다시 써(반전 유지, 화자 A·B 그대로, es_f 유지)"; }
  if [[ -z $chat ]]; then
    print -r -- "첨부한 rewrite_grok_pl.md 가 이 방의 규칙이다. 앞으로는 파일 이름 한 줄만 보낸다. 첫 편: $id.txt — $ask" > data/review/grok/first.txt
    r=$(python3 tools/grok/grok_text.py data/review/grok/first.txt $out tools/prompts/rewrite_grok_pl.md $att 2>&1)
  else
    r=$(python3 tools/grok/grok_text.py -m "$id.txt — $ask" $out $att --chat "$chat" 2>&1)
  fi
  rc=$?
  echo "$(date +%H:%M) $id rc=$rc $(echo $r | grep -E '저장|LIMIT|모델|TIMEOUT|빠른' | tr '\n' ' ')"
  [[ $rc -eq 3 ]] && { echo "LIMIT — 멈춤"; exit 3; }
  c=$(echo $r | grep '^CHAT ' | awk '{print $2}' | sed 's/?.*//'); [[ -n $c ]] && chat=$c
  sleep 20
done
echo "끝 $chat"
