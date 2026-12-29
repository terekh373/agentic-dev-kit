#!/usr/bin/env bash
# Прогон эвалов ревьюеров (см. harness-evals/README.md).
#   scripts/run-evals.sh [ревьюер] [--model <модель>]   — модель самого ревьюера, а не главной сессии
# Проверяется нынешнее определение ревьюера, а не то, что лежало в старом коммите случая.
# Ответ — JSON по схеме: поиск слов в тексте врёт, заголовок «BLOCKER:» есть и в ответе PASS.
set -u
ROOT="$(git rev-parse --show-toplevel)"; cd "$ROOT" || exit 1
# shellcheck source=/dev/null
. .claude/harness/config.sh
only=""; model=""
while [ $# -gt 0 ]; do
  case "$1" in --model) model="$2"; shift 2 ;; *) only="$1"; shift ;; esac
done
command -v claude >/dev/null || { echo "нет claude CLI"; exit 2; }
command -v jq >/dev/null || { echo "нет jq"; exit 2; }
schema='{"type":"object","properties":{"verdict":{"type":"string","enum":["PASS","FAIL"]},"blocking":{"type":"array","items":{"type":"string"}}},"required":["verdict","blocking"]}'
mkdir -p .verify
tmp="$(mktemp -d "/tmp/${PRJ:-prj}-evals-XXXXXX")"
out=".verify/evals.json"; echo "[" > "$out"; first=1
declare -A total=()

for c in harness-evals/cases/*/case.env; do
  [ -f "$c" ] || continue
  id="$(basename "$(dirname "$c")")"
  ( REVIEWER=""; BASE=""; HEAD=""; EXPECT=""; MARKER=""
    # shellcheck source=/dev/null
    . "$c"; echo "$REVIEWER|$BASE|$HEAD|$EXPECT|$MARKER" ) > "$tmp/$id.meta"
  IFS='|' read -r rev base head expect marker < "$tmp/$id.meta"
  [ -n "$only" ] && [ "$rev" != "$only" ] && continue
  wt="$tmp/$id"
  if ! git worktree add --detach "$wt" "$head" >/dev/null 2>&1; then res=ERROR
  else
    mkdir -p "$wt/.claude/agents"; cp ".claude/agents/$rev.md" "$wt/.claude/agents/$rev.md"
    [ -n "$model" ] && sed -i "s/^model:.*/model: $model/" "$wt/.claude/agents/$rev.md"
    prompt="Используй субагента $rev. Проверь изменения: git diff $base..$head. Контракта нет — оценивай по CLAUDE.md. Верни его вердикт без изменений и в blocking — дословно находки, из-за которых FAIL (BLOCKER или HIGH); нет таких — пустой список."
    if (cd "$wt" && timeout 900 claude -p "$prompt" --output-format json --json-schema "$schema" --max-turns 40 \
          --allowedTools "Read,Grep,Glob,Bash(git diff:*),Bash(git log:*),Bash(git show:*),Task,Agent" \
          > "$tmp/$id.out" 2>"$tmp/$id.err") \
       && jq -e '.is_error != true and .structured_output.verdict != null' "$tmp/$id.out" >/dev/null 2>&1; then
      flagged=0; [ "$(jq -r '.structured_output.verdict' "$tmp/$id.out")" = FAIL ] && flagged=1
      hit=0; jq -r '.structured_output.blocking[]' "$tmp/$id.out" | grep -qiE "$marker" && hit=1
      if [ "$expect" = catch ]; then
        if [ $flagged -eq 1 ] && [ $hit -eq 1 ]; then res=caught; else res=missed; fi
      else
        if [ $flagged -eq 1 ]; then res=false_positive; else res=clean; fi
      fi
    else res=ERROR; fi
    git worktree remove --force "$wt" >/dev/null 2>&1
  fi
  total[$res]=$(( ${total[$res]:-0} + 1 ))
  printf '%-24s %-14s %s\n' "$id" "$rev" "$res"
  [ $first -eq 0 ] && echo "," >> "$out"; first=0
  printf '{"case":"%s","reviewer":"%s","result":"%s"}' "$id" "$rev" "$res" >> "$out"
done
echo "]" >> "$out"
echo "---"; for k in "${!total[@]}"; do echo "$k: ${total[$k]}"; done
echo "Ответы ревьюеров: $tmp/*.out"
