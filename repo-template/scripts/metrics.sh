#!/usr/bin/env bash
# Метрики задач — данные для храповика и ретро раз в 5 задач.
#   scripts/metrics.sh event <ID> <событие> [ключ=значение ...]
#     события: impl_start | review | gate_round | gate_pass | escalation | done
#     ключи:   round=2 finding=code-reviewer:BLOCKER:threading tokens=123000 cost_usd=1.8 model=sonnet
#   scripts/metrics.sh report [N]   — сводка по последним N задачам (по умолчанию 10)
# Файл docs/metrics/tasks.jsonl коммитится вместе с задачей: переживает сессии и worktree.
set -u
ROOT="$(git rev-parse --show-toplevel)"; F="$ROOT/docs/metrics/tasks.jsonl"
mkdir -p "$(dirname "$F")"

case "${1:-}" in
  event)
    id="${2:?ID}"; ev="${3:?событие}"; shift 3
    extra=""
    for kv in "$@"; do
      k="${kv%%=*}"; v="${kv#*=}"
      [[ "$k" =~ ^[a-z_]+$ ]] || { echo "плохой ключ: $k" >&2; exit 64; }
      v="${v//\\/\\\\}"; v="${v//\"/\\\"}"
      if [[ "$v" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then extra="$extra,\"$k\":$v"; else extra="$extra,\"$k\":\"$v\""; fi
    done
    printf '{"ts":"%s","id":"%s","event":"%s","branch":"%s","commit":"%s"%s}\n' \
      "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$id" "$ev" "$(git rev-parse --abbrev-ref HEAD)" "$(git rev-parse --short HEAD)" "$extra" >> "$F"
    ;;
  report)
    command -v python3 >/dev/null || { echo "report требует python3" >&2; exit 2; }
    python3 - "$F" "${2:-10}" <<'PY'
import json, sys, collections, datetime as dt
path, n = sys.argv[1], int(sys.argv[2])
try: rows = [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]
except FileNotFoundError: print("метрик пока нет"); sys.exit(0)
by = collections.OrderedDict()
for r in rows: by.setdefault(r["id"], []).append(r)
ids = [i for i, ev in by.items() if any(e["event"] in ("done", "escalation") for e in ev)][-n:]
ts = lambda s: dt.datetime.strptime(s, "%Y-%m-%dT%H:%M:%SZ")
first_pass = esc = 0; rounds = []; lead = []; cost = 0.0; finds = collections.Counter()
for i in ids:
    ev = by[i]
    gr = [e for e in ev if e["event"] == "gate_round"]
    rounds.append(len(gr) or 1)
    if any(e["event"] == "gate_pass" for e in ev) and len(gr) <= 1: first_pass += 1
    if any(e["event"] == "escalation" for e in ev): esc += 1
    st = [e for e in ev if e["event"] == "impl_start"]; dn = [e for e in ev if e["event"] == "done"]
    if st and dn: lead.append((ts(dn[-1]["ts"]) - ts(st[0]["ts"])).total_seconds() / 3600)
    cost += sum(float(e.get("cost_usd", 0)) for e in ev)
    finds.update(e["finding"] for e in ev if "finding" in e)
k = len(ids) or 1
print(f"Задач: {len(ids)}")
print(f"Ворота с первого круга: {first_pass}/{len(ids)} ({100*first_pass//k}%)")
print(f"Кругов ворот в среднем: {sum(rounds)/k:.1f}")
print(f"Эскалаций: {esc}")
if lead: print(f"Время задачи, медиана: {sorted(lead)[len(lead)//2]:.1f} ч")
if cost: print(f"Расход: ${cost:.2f} (в среднем ${cost/k:.2f} на задачу)")
if finds:
    print("Повторяющиеся находки (кандидаты в храповик):")
    for f, c in finds.most_common(8):
        if c > 1: print(f"  {c}× {f}")
PY
    ;;
  *) sed -n '2,8p' "$0"; exit 64 ;;
esac
