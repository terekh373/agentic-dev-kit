#!/usr/bin/env bash
# Уведомление об эскалации в шину. Источник правды — блок «## ЭСКАЛАЦИЯ» в контракте; issue — только сигнал.
#   scripts/escalate.sh <ID> "<одна строка: что нужно от владельца>"
# Только REST (gh api): GraphQL в облачных сессиях может быть закрыт.
set -u
ROOT="$(git rev-parse --show-toplevel)"
# shellcheck source=/dev/null
. "$ROOT/.claude/harness/config.sh"
id="${1:?ID}"; ask="${2:?что нужно от владельца}"
contract="$(ls "$ROOT"/tasks/"$id"-*.md 2>/dev/null | head -1)"
[ -n "$contract" ] || { echo "нет контракта tasks/$id-*.md" >&2; exit 1; }
grep -q '^## ЭСКАЛАЦИЯ' "$contract" || { echo "в контракте нет блока ## ЭСКАЛАЦИЯ — сначала он" >&2; exit 1; }
branch="$(git rev-parse --abbrev-ref HEAD)"
rel="${contract#"$ROOT"/}"
"$ROOT/scripts/metrics.sh" event "$id" escalation 2>/dev/null || true

body="Задача: $id
Ветка: \`$branch\` (коммит $(git rev-parse --short HEAD))
Контракт: https://github.com/$BUS_REPO/blob/$branch/$rel#эскалация

Нужно от владельца: $ask

Подробности, варианты и рекомендация — в блоке «ЭСКАЛАЦИЯ» контракта."

gh api --method POST "repos/$BUS_REPO/issues" \
  -f title="ЭСКАЛАЦИЯ $id: $ask" -f body="$body" \
  -f "labels[]=$BUS_LABEL" -f "labels[]=owner-action" --jq '.html_url'
