# shellcheck shell=bash disable=SC2034
# Общие функции хуков. Вход хука — JSON в stdin; выход 2 = блокировка, текст stderr видит агент.

ROOT="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
# shellcheck source=/dev/null
[ -f "$ROOT/.claude/harness/config.sh" ] && . "$ROOT/.claude/harness/config.sh"

# json_get <поле через точку>: читает из $HOOK_INPUT. jq, затем python3; нет обоих — блокируем (fail closed).
json_get() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$HOOK_INPUT" | jq -r ".$1 // empty"
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "$HOOK_INPUT" | python3 -c 'import json,sys
d=json.load(sys.stdin)
for k in sys.argv[1].split("."):
    d=d.get(k) if isinstance(d,dict) else None
print("" if d is None else (str(d).lower() if isinstance(d,bool) else d))' "$1"
  else
    echo "Хук: нет ни jq, ни python3 — действие заблокировано. Владельцу: установить jq." >&2
    exit 2
  fi
}

block() {
  echo "ЗАБЛОКИРОВАНО хуком: $1" >&2
  echo "Это сигнал остановиться, а не искать обход. Если действие нужно — ЭСКАЛАЦИЯ." >&2
  exit 2
}
