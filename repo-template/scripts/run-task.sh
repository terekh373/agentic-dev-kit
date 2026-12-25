#!/usr/bin/env bash
# Одна команда вместо двух вставленных строк: реализация и ворота в двух чистых сессиях подряд.
#   scripts/run-task.sh <ID>          — в .devcontainer/ или облачной сессии
#   scripts/run-task.sh <ID> --here   — на обычном ПК, только когда владелец рядом (08 «Изоляция и секреты»)
# Итог решает статус контракта, а не слова агента. Коды: 0 DONE, 10 ЭСКАЛАЦИЯ, 1 не завершено.
set -u
ROOT="$(git rev-parse --show-toplevel)"; cd "$ROOT" || exit 1
# shellcheck source=/dev/null
. .claude/harness/config.sh
id="${1:?ID}"
if [ "${AGENT_ISOLATED:-}" != 1 ] && [ "${CLAUDE_CODE_REMOTE:-}" != true ] && [ "${2:-}" != --here ]; then
  echo "Среда не изолирована. Запусти в .devcontainer/ или добавь --here, если ты рядом." >&2; exit 64
fi
mkdir -p .verify
status() { cat tasks/"$id"-*.md 2>/dev/null | grep -Em1 '^(Статус|Status):' | awk '{print $2}'; }
[ -n "$(status)" ] || { echo "нет контракта tasks/$id-*.md" >&2; exit 1; }

# phase <скилл> <нужный статус>: свежая сессия; остановилась раньше — один раз продолжить её же.
phase() {
  local skill="$1" want="$2" log=".verify/run-$id-$1.json" sid
  echo "== $skill $id"
  claude -p "/$skill $id" --model "$RUN_MODEL" --permission-mode auto --permission-prompts none \
    --output-format json > "$log" </dev/null
  if [ "$(status)" != "$want" ] && [ "$(status)" != ESCALATION ]; then
    sid="$(jq -r '.session_id // empty' "$log" 2>/dev/null)"
    [ -n "$sid" ] && claude -p "Статус контракта ещё не $want. Доведи до него или оформи ЭСКАЛАЦИЮ." --resume "$sid" \
      --model "$RUN_MODEL" --permission-mode auto --permission-prompts none --output-format json > "$log" </dev/null
  fi
  case "$(status)" in
    "$want") return 0 ;;
    ESCALATION) echo "ЭСКАЛАЦИЯ: $(ls tasks/"$id"-*.md)"; exit 10 ;;
    *) echo "Не завершено: статус $(status), нужен $want. Ответ сессии:" >&2; jq -r '.result // empty' "$log" >&2; exit 1 ;;
  esac
}

case "$(status)" in
  TODO) phase "$PRJ-task" REVIEW; phase "$PRJ-ship" DONE ;;
  REVIEW) phase "$PRJ-ship" DONE ;;
  DONE) echo "уже DONE"; exit 0 ;;
  *) echo "статус $(status) — сначала разобрать" >&2; exit 1 ;;
esac
echo "Готово: $id DONE. Проверить руками:"
# awk с флагом: раздел до следующего заголовка.
awk '/^## (Владельцу руками|For the owner, by hand)/{p=1;next} /^## /{p=0} p&&NF' tasks/"$id"-*.md
