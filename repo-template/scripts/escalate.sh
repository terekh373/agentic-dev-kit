#!/usr/bin/env bash
# Уведомление об эскалации в шину. Источник правды — блок «## ЭСКАЛАЦИЯ» в контракте; issue — только сигнал.
#   scripts/escalate.sh <ID> "<одна строка: что нужно решить>"
set -u
ROOT="$(git rev-parse --show-toplevel)"
# shellcheck source=/dev/null
. "$ROOT/.claude/harness/config.sh"
id="${1:?ID}"; ask="${2:?что нужно решить}"
contract="$(ls "$ROOT"/tasks/"$id"-*.md 2>/dev/null | head -1)"
[ -n "$contract" ] || { echo "нет контракта tasks/$id-*.md" >&2; exit 1; }
grep -Eq '^## (ЭСКАЛАЦИЯ|ESCALATION)' "$contract" || { echo "в контракте нет блока ## ЭСКАЛАЦИЯ — сначала он" >&2; exit 1; }
branch="$(git rev-parse --abbrev-ref HEAD)"
rel="${contract#"$ROOT"/}"

body="Задача: $id
Ветка: \`$branch\` (коммит $(git rev-parse --short HEAD))
Контракт: https://github.com/$BUS_REPO/blob/$branch/$rel

Нужно решить: $ask

Подробности, варианты и рекомендация — в блоке «ЭСКАЛАЦИЯ» контракта."

# Сначала — оператору части: он решает сам всё, на что есть дефолт, ADR или план. Владельца зовёт только он.
tmp="$(mktemp)"; trap 'rm -f "$tmp"' EXIT
printf '%s\n' "$body" > "$tmp"
"$ROOT/scripts/bus.sh" handoff "ЭСКАЛАЦИЯ $id: $ask" "$tmp"
