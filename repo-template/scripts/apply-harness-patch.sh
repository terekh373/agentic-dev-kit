#!/usr/bin/env bash
# Применение патча харнесса. Запускает ВЛАДЕЛЕЦ, не агент.
#   scripts/apply-harness-patch.sh <ID>          — показать, что изменится (по умолчанию)
#   scripts/apply-harness-patch.sh <ID> --apply  — применить, проверить, закоммитить
#
# Формат патча (готовит агент):
#   harness-patches/<ID>/README.md      — зачем, какой сбой закрывает, как проверено
#   harness-patches/<ID>/manifest.txt   — строки «<sha256 текущего файла или NEW или DELETE>  <путь>»
#   harness-patches/<ID>/files/<путь>   — новые версии файлов
# Хеш в манифесте защищает от применения к уже изменённому файлу. Откат — git revert.
set -eu
ROOT="$(git rev-parse --show-toplevel)"; cd "$ROOT"
id="${1:?ID}"; mode="${2:-}"
P="harness-patches/$id"; M="$P/manifest.txt"
[ -f "$M" ] || { echo "нет $M"; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "рабочая копия не чистая — сначала закоммить или убери изменения"; exit 1; }

ok=1
while read -r want path; do
  [ -z "${want:-}" ] && continue; case "$want" in \#*) continue;; esac
  case "$path" in *..*|/*) echo "плохой путь: $path"; exit 1;; esac
  if [ "$want" = NEW ]; then
    [ -e "$path" ] && { echo "КОНФЛИКТ: $path уже существует"; ok=0; }
    echo "=== новый: $path"; sed 's/^/+ /' "$P/files/$path" | head -40
  elif [ "$want" = DELETE ]; then
    [ -e "$path" ] || { echo "КОНФЛИКТ: удаляемого $path нет"; ok=0; }
    echo "=== удаляется: $path"
  else
    have="$(sha256sum "$path" 2>/dev/null | cut -d' ' -f1)"
    [ "$have" = "$want" ] || { echo "КОНФЛИКТ: $path изменился после подготовки патча"; ok=0; continue; }
    if [ "$want" != DELETE ] && [ -f "$P/files/$path" ]; then
      echo "=== изменён: $path"; diff -u "$path" "$P/files/$path" || true
    fi
  fi
done < "$M"
[ $ok -eq 1 ] || { echo "Патч не применим. Агент должен пересобрать его на текущих файлах."; exit 1; }

[ "$mode" = "--apply" ] || { echo; echo "Это просмотр. Применить: $0 $id --apply"; exit 0; }

while read -r want path; do
  [ -z "${want:-}" ] && continue; case "$want" in \#*) continue;; esac
  if [ "$want" = DELETE ]; then git rm -q -- "$path"; continue; fi
  mkdir -p "$(dirname "$path")"; cp "$P/files/$path" "$path"; git add -- "$path"
done < "$M"
scripts/verify.sh quick || { echo "Проверка красная — откатываю"; git reset -q --hard HEAD; exit 1; }
git commit -q -m "Харнесс: патч $id" -m "$(head -n 20 "$P/README.md" 2>/dev/null)"
echo "Закоммичено. Push — вручную: git push origin $(git rev-parse --abbrev-ref HEAD)"
