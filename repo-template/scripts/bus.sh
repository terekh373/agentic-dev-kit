#!/usr/bin/env bash
# Шина: агенты и чаты передают работу друг другу через GitHub Issues, без владельца.
#   scripts/bus.sh send <architect|часть|owner> "<заголовок>" [файл с текстом]
#   scripts/bus.sh inbox <architect|часть|owner>     — открытые сообщения, старые первыми
#   scripts/bus.sh take <номер>                      — взять в работу (код 3 — занято, 4 — дневной предел)
#   scripts/bus.sh done <номер> "<итог>"             — закрыть с итогом
#   scripts/bus.sh handoff "<заголовок>" [файл]      — закрыть взятое и передать следующий шаг своей части
# Читаются только сообщения авторов из BUS_AUTHORS: чужой issue не должен стать командой агенту.
# Только REST (gh api): GraphQL в облачных сессиях может быть закрыт.
set -uo pipefail
ROOT="$(git rev-parse --show-toplevel)"
# shellcheck source=/dev/null
. "$ROOT/.claude/harness/config.sh"
API="repos/$BUS_REPO/issues"
CUR="$ROOT/.verify/bus-current"

label() { case "$1" in owner) echo "owner-action" ;; *) echo "to:$1" ;; esac; }
# Сообщения от разрешённых авторов: без PR, отсортированы от старых к новым.
list() { gh api --method GET "$API" -f labels="$1" -f state="$2" -f per_page=100 -f sort=created -f direction=asc "${@:3}" \
  | jq --arg a "$BUS_AUTHORS" '[.[] | select(.pull_request == null) | select(.user.login as $l | $a | split(" ") | index($l))]'; }
# send_as <метка> <заголовок> [файл]
send_as() {
  local body=""
  if [ -n "${3:-}" ]; then body="$(cat "$3")" || exit 1; fi
  gh api --method POST "$API" -f title="$2" -f body="$body" -f "labels[]=$1" --jq '.html_url'
}
close() { gh api --method POST "$API/$1/comments" -f body="сделано: $2" --silent \
  && gh api --method PATCH "$API/$1" -f state=closed --silent; }

case "${1:-}" in
  send)  send_as "$(label "${2:?кому}")" "${3:?заголовок}" "${4:-}" ;;
  inbox) list "$(label "${2:?кому}")" open | jq -r '.[] | "#\(.number) \(.title)"' ;;
  take)
    n="${2:?номер}"
    author="$(gh api "$API/$n" --jq '.user.login')" || exit 1
    case " $BUS_AUTHORS " in *" $author "*) ;; *) echo "#$n: автор $author не в BUS_AUTHORS — не беру" >&2; exit 5 ;; esac
    # Занято: другое взятое сообщение, обновлённое за последние 4 часа. Старше — сессия упала, замок не держит.
    busy="$(list "taken,$BUS_LABEL" open | jq -r --argjson n "$n" \
      '.[] | select(.number != $n) | select((now - (.updated_at | fromdateiso8601)) < 14400) | .number' | head -1)" || exit 1
    [ -z "$busy" ] || { echo "занято: #$busy" >&2; exit 3; }
    today="$(list taken all -f since="$(date -u +%Y-%m-%dT00:00:00Z)" | jq length)" || exit 1
    [ "${today:-0}" -lt "$MAX_RUNS_PER_DAY" ] || { echo "дневной предел запусков: $MAX_RUNS_PER_DAY" >&2; exit 4; }
    gh api --method POST "$API/$n/labels" -f "labels[]=taken" --silent || exit 1
    mkdir -p "$ROOT/.verify"; echo "$n" > "$CUR"
    ;;
  done)  close "${2:?номер}" "${3:?итог}" && rm -f "$CUR" ;;
  handoff)
    title="${2:?заголовок}"
    # Сначала закрыть своё: новое сообщение сразу запускает сессию, и замок уже должен быть снят.
    if [ -f "$CUR" ]; then close "$(cat "$CUR")" "дальше — $title" || exit 1; rm -f "$CUR"; fi
    send_as "$BUS_LABEL" "$title" "${3:-}"
    ;;
  *) sed -n '2,8p' "$0"; exit 64 ;;
esac
