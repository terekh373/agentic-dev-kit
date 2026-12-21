# shellcheck shell=bash disable=SC2034
# Шаги проверки — заполнить по стеку. Каждый шаг: функция step_<имя>, код 0 PASS / 1 FAIL / 2 ENV (нет инструмента).
# Новая проверка сначала должна упасть на старом коде (см. 04 «Правила проверок»).

QUICK_STEPS=(protected build unit)
FULL_STEPS=(harness features tests)

need() { command -v "$1" >/dev/null 2>&1 || { echo "нет инструмента: $1"; return 2; }; }

# Защищённая зона: отпечаток не изменился. Создаёт и обновляет только владелец (файл защищён хуком):
#   git ls-files -z 'src/<зона>/' | xargs -0 sha256sum > .claude/harness/protected.sha256
step_protected() {
  local fp=".claude/harness/protected.sha256"
  [ -f "$fp" ] || { echo "нет $fp — защищённая зона не задана"; return 0; }
  sha256sum --check --quiet "$fp"
}

step_build() {
  # need dotnet || return 2; dotnet build -warnaserror --nologo
  # need npm || return 2; npm run build
  echo "TODO: команда сборки"; return 0
}

step_unit() {
  # Только затронутые тесты; полный набор — FULL_STEPS / CI.
  echo "TODO: быстрые тесты"; return 0
}

# Карта функций: все пути из docs/features/*.md существуют.
step_features() {
  local bad=0 f p
  for f in docs/features/*.md; do
    [ -f "$f" ] || continue
    while IFS= read -r p; do
      [ -e "$p" ] || { echo "$f: нет пути $p"; bad=1; }
    done < <(grep -oE '`(src|app|web|lib|tests?)/[^`]+`' "$f" | tr -d '`')
  done
  return $bad
}

# Регрессия хуков харнесса (tests/harness/test-hooks.sh).
step_harness() {
  need python3 || return 2
  bash tests/harness/test-hooks.sh
}

step_tests() {
  echo "TODO: полный набор тестов"; return 0
}

# Версии инструментов в итоговый JSON: "имя":"версия",...
tool_versions() {
  printf '"git":"%s"' "$(git --version | awk '{print $3}')"
  # printf ',"dotnet":"%s"' "$(dotnet --version 2>/dev/null)"
}
