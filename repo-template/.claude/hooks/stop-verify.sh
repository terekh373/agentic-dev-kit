#!/usr/bin/env bash
# Stop: на ветке задачи с изменениями — быстрая проверка. Красная — агенту нельзя закончить ход (exit 2).
# Не мешает: повторной остановке (без петли), эскалации (красное там законно) и неизменённому дереву —
# проверка уже была зелёной на этом же состоянии файлов (07: Stop-хук на каждой остановке съедал минуты).
set -u
HOOK_INPUT="$(cat)"; export HOOK_INPUT
# shellcheck source=_lib.sh
. "$(dirname "$0")/_lib.sh"

[ "$(json_get stop_hook_active)" = "true" ] && exit 0
cd "$ROOT" || exit 0
branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)"
[[ "$branch" == agent/* ]] || exit 0

# Проверяем, только если есть что проверять.
base="origin/${INTEGRATION_BRANCH:-develop}"
if [ -z "$(git status --porcelain)" ] && [ -z "$(git log --oneline "$base"..HEAD 2>/dev/null | head -1)" ]; then
  exit 0
fi
[ -x scripts/verify.sh ] || exit 0

# Эскалация оформлена — конец хода с красной проверкой законен.
id="${branch#agent/}"; id="${id%%-*}"
grep -Eqs '^(Статус|Status): *ESCALATION' tasks/"$id"-*.md && exit 0

# Отпечаток состояния файлов: HEAD + незакоммиченные изменения + новые файлы.
state="$( { git rev-parse HEAD; git diff HEAD; git ls-files --others --exclude-standard; } | git hash-object --stdin)"
if [ -f .verify/stop-state ] && [ "$(cat .verify/stop-state)" = "$state" ]; then exit 0; fi

out="$(scripts/verify.sh quick 2>&1)"; code=$?
[ $code -eq 0 ] && { mkdir -p .verify; printf '%s' "$state" > .verify/stop-state; exit 0; }
[ $code -eq 3 ] && exit 0   # проверка уже идёт в этой копии (замок) — не мешаем
{
  echo "Быстрая проверка красная — ход не закончен. Хвост вывода:"
  printf '%s\n' "$out" | tail -n 30
  echo "Почини или оформи ЭСКАЛАЦИЮ (после ${MAX_GATE_ROUNDS:-3} попыток)."
} >&2
exit 2
