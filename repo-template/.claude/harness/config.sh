# shellcheck shell=bash disable=SC2034
# Настройки харнесса. Защищённый файл: меняется только патчем владельца (harness-patches/).
PRJ="<prj>"                    # короткое имя проекта: префикс скиллов, временных папок, меток
INTEGRATION_BRANCH="develop"   # куда вливают ворота
RELEASE_BRANCH="main"          # только владелец. Ветка одна (main)? Тогда ворота не вливают сами, а открывают PR
BUS_REPO="<owner>/<repo>"      # репозиторий шины (GitHub Issues)
BUS_LABEL="to:<часть>"         # метка эскалаций этого репозитория
MAX_GATE_ROUNDS=3              # кругов ворот до ЭСКАЛАЦИИ (в облаке — 2)
