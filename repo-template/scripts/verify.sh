#!/usr/bin/env bash
# Единственная правда о «готово».
#   scripts/verify.sh quick   — после каждого шага (секунды–минута)
#   scripts/verify.sh full    — ворота и CI
# Итог: .verify/last.json + строка в .verify/history.jsonl. Код выхода: 0 PASS (ENV-шаги видны, но не красные), 1 FAIL, 3 занято.
# Шаги описаны в scripts/verify.steps.sh (заполнить по стеку). Шаг возвращает 0 PASS, 1 FAIL, 2 ENV.
set -u
MODE="${1:-quick}"
case "$MODE" in quick|full) ;; *) echo "usage: $0 quick|full" >&2; exit 64 ;; esac

ROOT="$(git rev-parse --show-toplevel)"; cd "$ROOT" || exit 1
mkdir -p .verify

# Замок: один прогон за раз в рабочей копии (в каждом worktree — свой).
LOCK=".verify/lock"
if ! mkdir "$LOCK" 2>/dev/null; then
  echo "verify: уже идёт прогон в этой копии ($LOCK). Подожди его, не запускай второй." >&2
  exit 3
fi
trap 'rmdir "$LOCK" 2>/dev/null' EXIT

# shellcheck source=/dev/null
. "$ROOT/.claude/harness/config.sh"
# shellcheck source=verify.steps.sh
. "$ROOT/scripts/verify.steps.sh"

started=$(date +%s)
results=""; overall=0; any_env=0
run_step() {   # run_step <имя> <функция>
  local name="$1" fn="$2" t0 code log
  t0=$(date +%s); log=".verify/$name.log"
  "$fn" >"$log" 2>&1; code=$?
  case $code in
    0) st=PASS ;;
    2) st=ENV; any_env=1 ;;
    *) st=FAIL; overall=1 ;;
  esac
  printf '%-14s %-4s %3ss  %s\n' "$name" "$st" "$(( $(date +%s) - t0 ))" "$log"
  [ "$st" = FAIL ] && tail -n 15 "$log" | sed 's/^/    | /'
  results="$results{\"step\":\"$name\",\"status\":\"$st\",\"sec\":$(( $(date +%s) - t0 ))},"
}

for s in "${QUICK_STEPS[@]}"; do run_step "$s" "step_$s"; done
if [ "$MODE" = full ]; then
  for s in "${FULL_STEPS[@]}"; do run_step "$s" "step_$s"; done
fi

status=PASS; [ $overall -ne 0 ] && status=FAIL
json=$(printf '{"ts":"%s","mode":"%s","branch":"%s","commit":"%s","status":"%s","env_steps":%s,"sec":%s,"steps":[%s],"tools":{%s}}' \
  "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$MODE" "$(git rev-parse --abbrev-ref HEAD)" "$(git rev-parse --short HEAD)" \
  "$status" "$any_env" "$(( $(date +%s) - started ))" "${results%,}" "$(tool_versions 2>/dev/null)")
printf '%s\n' "$json" > .verify/last.json
printf '%s\n' "$json" >> .verify/history.jsonl
echo "verify $MODE: $status$([ $any_env -eq 1 ] && echo " (есть ENV-шаги — см. выше)")"
[ $overall -ne 0 ] && exit 1
exit 0
