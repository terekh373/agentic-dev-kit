#!/usr/bin/env bash
# PreToolUse(Edit|Write|MultiEdit|NotebookEdit): запрет правки путей из .claude/harness/protected-paths.txt.
set -u
HOOK_INPUT="$(cat)"; export HOOK_INPUT
# shellcheck source=_lib.sh
. "$(dirname "$0")/_lib.sh"

path="$(json_get tool_input.file_path)"
[ -z "$path" ] && path="$(json_get tool_input.notebook_path)"
[ -z "$path" ] && exit 0

# Путь относительно корня репозитория; Windows-разделители → /.
path="${path//\\//}"
root="${ROOT//\\//}"
rel="${path#"$root"/}"

# Файл вне репозитория: разрешаем только свою временную папку.
if [[ "$rel" == /* || "$rel" =~ ^[A-Za-z]:/ ]]; then
  [[ "$rel" == /tmp/${PRJ:-prj}-* ]] && exit 0
  block "запись вне репозитория ($path)"
fi
[[ "$rel" == *..* ]] && block "путь с .. ($rel)"

list="$ROOT/.claude/harness/protected-paths.txt"
[ -f "$list" ] || exit 0
while IFS= read -r glob || [ -n "$glob" ]; do
  glob="${glob%%#*}"; glob="${glob%"${glob##*[![:space:]]}"}"
  [ -z "$glob" ] && continue
  # shellcheck disable=SC2053
  if [[ "$rel" == $glob ]]; then
    block "защищённый путь $rel (правило: $glob). Нужна правка — патч в harness-patches/<ID>/ или ЭСКАЛАЦИЯ"
  fi
done < "$list"
exit 0
