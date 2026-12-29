#!/usr/bin/env bash
# PreToolUse(Bash): опасные git-операции, удаление, чтение секретов, правка харнесса в обход Edit.
# Regex хранятся в переменных: bash не принимает ; & | ( ) прямо внутри [[ =~ ]].
set -u
HOOK_INPUT="$(cat)"; export HOOK_INPUT
# shellcheck source=_lib.sh
. "$(dirname "$0")/_lib.sh"

cmd="$(json_get tool_input.command)"
[ -z "$cmd" ] && exit 0
c=" $(printf '%s' "$cmd" | tr '\n' ' ') "   # пробелы по краям упрощают границы слов
S='[[:space:]]'
SEP='[;&|()]'
rb="${RELEASE_BRANCH:-main}"
tmp_prefix="/tmp/${PRJ:-prj}-"

# --- git push ---
# «git … push» в одной части команды: ловит и git -C . push, git -c k=v push, /usr/bin/git push, bash -c '…'.
re_push="(^|[^[:alnum:]_-])git([[:space:]][^;&|]*)?${S}push(${S}|$)"
if [[ "$c" =~ $re_push ]]; then
  re='(--force|'"$S"'-[a-zA-Z]*f[a-zA-Z]*'"$S"'|'"$S"'\+[^[:space:]])'
  [[ "$c" =~ $re ]] && block "force push"
  re='(--delete|'"$S"'-d'"$S"'|'"$S"':[^[:space:]])'
  [[ "$c" =~ $re ]] && block "удаление ветки или метки на сервере"
  re='(--all|--mirror|--tags)'
  [[ "$c" =~ $re ]] && block "массовый push (--all/--mirror/--tags); push — по одной ветке или метке"
  re="(${S}|:|refs/heads/)${rb}(${S}|[\"']|$)"
  [[ "$c" =~ $re ]] && block "push в релизную ветку $rb — только владелец"
  re="git${S}+push${S}*(${SEP}|$)"
  [[ "$c" =~ $re ]] && block "push без явной цели: пиши git push origin <ветка>"
  re="git${S}+push${S}+[^[:space:]]+${S}*(${SEP}|$)"
  [[ "$c" =~ $re ]] && block "push без явной ветки: пиши git push origin <ветка>"
fi

# --- влитие PR — решение владельца ---
re="gh${S}+(pr${S}+merge|api${S}[^;&|]*pulls/[0-9]+/merge)"
[[ "$c" =~ $re ]] && block "влитие PR — только владелец"

# --- подпись ИИ в коммите, PR, issue ---
re="(git${S}([^;&|]*${S})?commit|gh${S}+(pr|issue|release|api))${S}"
re2='(@anthropic\.com|Claude-Session:|Generated with \[?Claude)'
[[ "$c" =~ $re ]] && [[ "$c" =~ $re2 ]] && block "подпись Claude: коммиты и PR — от имени владельца, без соавторства и ссылок на сессию"

# --- прочий git ---
re="${S}--no-verify"
[[ "$c" =~ $re ]] && block "--no-verify (обход проверок git)"
re="git${S}+(reset${S}+--hard${S}+origin|clean${S}+-[a-zA-Z]*[fdx][a-zA-Z]*)"
[[ "$c" =~ $re ]] && block "необратимая очистка рабочей копии"
re="git${S}+tag${S}+(-d|--delete)"
[[ "$c" =~ $re ]] && block "удаление метки"
re="git${S}+branch${S}+(-D|-d|--delete)${S}+([^[:space:];&|]+)"
if [[ "$c" =~ $re ]]; then
  br="${BASH_REMATCH[2]}"
  [[ "$br" == agent/* ]] || block "удаление ветки $br — можно только свои agent/*"
fi
re="git${S}+config"
re2='(core\.hooksPath|credential|insteadOf)'
[[ "$c" =~ $re ]] && [[ "$c" =~ $re2 ]] && block "смена настроек git, влияющих на проверки или учётные данные"

# --- удаление ---
re="(${S}|${SEP}|[\"'/])(rm|rmdir|unlink)${S}"
if [[ "$c" =~ $re ]]; then
  re2='(\*|\?|~|\$|`|\.\.)'
  [[ "$c" =~ $re2 ]] && block "удаление с глобом, переменной, подстановкой, ~ или .. — только один явный путь"
  # Абсолютные пути — только своя временная папка.
  for w in $cmd; do
    case "$w" in
      */rm|*/rmdir|*/unlink) ;;   # сам /bin/rm — не цель удаления
      /*) [[ "$w" == "$tmp_prefix"* ]] || block "удаление по абсолютному пути $w вне ${tmp_prefix}*" ;;
    esac
  done
fi
re="find${S}[^;&|]*(-delete|-exec${S}+rm)"
[[ "$c" =~ $re ]] && block "массовое удаление через find"
re="xargs${S}+(-[^[:space:]]+${S}+)*rm"
[[ "$c" =~ $re ]] && block "массовое удаление через xargs"

# --- секреты и сеть ---
re="(cat|less|more|head|tail|grep|sed|awk|cp|base64|xxd|strings)${S}[^;&|]*(\.env(${S}|\.)|id_rsa|id_ed25519|\.pem${S}|\.key${S}|credentials)"
[[ "$c" =~ $re ]] && block "чтение файла с секретами"
re="(${S}|${SEP})(printenv|env|set)${S}*(${SEP}|$)"
[[ "$c" =~ $re ]] && block "вывод переменных окружения"
re="gh${S}+auth${S}+(token|status${S}+(-t|--show-token))"
[[ "$c" =~ $re ]] && block "вывод токена gh"
re="(curl|wget)${S}[^|]*\|${S}*(sudo${S}+)?(ba|z|da)?sh"
[[ "$c" =~ $re ]] && block "выполнение скрипта из сети (curl | sh)"

# --- харнесс в обход Edit/Write ---
# Каждую часть команды (между ; && || |) проверяем отдельно. Запись разрешена, если её место назначения —
# своя временная папка или harness-patches/ (подготовка патча); чтение харнесса как источника — можно.
re_w="(>|tee${S}|sed${S}+-i|perl${S}+-[a-z]*i|mv${S}|cp${S}|chmod${S}|truncate${S}|ln${S})"
re_h='(\.claude/|CLAUDE\.md|AGENTS\.md|\.mcp\.json|\.github/|\.devcontainer/|scripts/verify\.sh|scripts/bus\.sh|scripts/apply-harness-patch\.sh|harness-evals/cases/|tests/harness/)'
re_redir=">>?${S}*([^[:space:]]+)"
while IFS= read -r seg; do
  [[ "$seg" =~ $re_w ]] && [[ "$seg" =~ $re_h ]] || continue
  if [[ "$seg" =~ $re_redir ]]; then
    dest="${BASH_REMATCH[1]}"
  else
    dest="$(printf '%s' "$seg" | awk '{print $NF}')"
  fi
  [[ "$dest" == harness-patches/* || "$dest" == ./harness-patches/* || "$dest" == "$tmp_prefix"* || "$dest" == /dev/null || "$dest" == \&* ]] && continue
  block "правка харнесса командой shell — только патчем harness-patches/<ID>/"
done < <(printf '%s\n' "$c" | sed -E 's/(&&|\|\||;|\|)/\n/g')

exit 0
