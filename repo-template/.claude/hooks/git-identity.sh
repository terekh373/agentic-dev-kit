#!/usr/bin/env bash
# SessionStart: коммиты — от имени владельца. Облачная сессия по умолчанию коммитит как Claude <noreply@anthropic.com>;
# настройка attribution убирает только подписи, но не автора. Имя пишем в настройки этого репозитория.
set -u
HOOK_INPUT="$(cat)"; export HOOK_INPUT
# shellcheck source=_lib.sh
. "$(dirname "$0")/_lib.sh"
cd "$ROOT" || exit 0
case "${GIT_USER_NAME:-<}${GIT_USER_EMAIL:-<}" in
  *"<"*) echo "Автор коммитов не задан: GIT_USER_NAME и GIT_USER_EMAIL в .claude/harness/config.sh. До этого не коммить."; exit 0 ;;
esac
git config user.name "$GIT_USER_NAME" && git config user.email "$GIT_USER_EMAIL"
exit 0
