#!/usr/bin/env bash
# Параллельные задачи: у каждой свой git worktree, своя ветка и свой замок проверки.
#   scripts/worktree.sh new <ID> <slug>   — создать ../<repo>-wt/<ID> на ветке agent/<ID>-<slug>
#   scripts/worktree.sh list              — что открыто и в каком статусе контракт
#   scripts/worktree.sh done <ID>         — убрать worktree после ворот (нужны метка ok/<ID> и влитая ветка)
# Не больше 2–3 параллельных задач на одного владельца: узкое место — чтение diff и ручные проверки.
set -u
ROOT="$(git rev-parse --show-toplevel)"
# shellcheck source=/dev/null
. "$ROOT/.claude/harness/config.sh"
WT_BASE="$(dirname "$ROOT")/$(basename "$ROOT")-wt"
INT="${INTEGRATION_BRANCH:-develop}"

case "${1:-}" in
  new)
    id="${2:?ID}"; slug="${3:?slug}"; dir="$WT_BASE/$id"
    [ -e "$dir" ] && { echo "уже есть: $dir"; exit 1; }
    # Пересечение по файлам: контракты в работе с теми же путями в «Можно менять» — риск конфликта.
    git -C "$ROOT" fetch origin "$INT" --quiet
    git -C "$ROOT" worktree add -b "agent/$id-$slug" "$dir" "origin/$INT"
    echo
    echo "Готово. Открыть Claude Code в: $dir"
    echo "/goal Задача $id реализована по скиллу ${PRJ}-task: в tasks/$id-*.md статус REVIEW и ветка запушена, либо последнее сообщение начинается со слова ЭСКАЛАЦИЯ"
    ;;
  list)
    git -C "$ROOT" worktree list
    for d in "$WT_BASE"/*/; do
      [ -d "$d" ] || continue
      id="$(basename "$d")"
      st="$(grep -Em1 '^(Статус|Status):' "$d"tasks/"$id"-*.md 2>/dev/null | awk '{print $2}')"
      echo "  $id: ${st:-нет контракта}"
    done
    ;;
  done)
    id="${2:?ID}"; dir="$WT_BASE/$id"
    br="$(git -C "$dir" rev-parse --abbrev-ref HEAD)"
    git -C "$ROOT" fetch origin "$INT" --tags --quiet
    # Готовность = метка ok/<ID> от ворот и ветка внутри интеграционной (пустая новая ветка тоже «внутри» — поэтому метка).
    git -C "$ROOT" rev-parse -q --verify "refs/tags/ok/$id" >/dev/null || { echo "нет метки ok/$id — задача не прошла ворота, не убираю"; exit 1; }
    git -C "$ROOT" merge-base --is-ancestor "$br" "origin/$INT" || { echo "$br ещё не влита в $INT — не убираю"; exit 1; }
    git -C "$ROOT" worktree remove "$dir"
    git -C "$ROOT" branch -d "$br"
    ;;
  *) sed -n '2,6p' "$0"; exit 64 ;;
esac
