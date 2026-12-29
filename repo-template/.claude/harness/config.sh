# shellcheck shell=bash disable=SC2034
# Настройки харнесса. Защищённый файл: меняется только патчем владельца (harness-patches/).
PRJ="<prj>"                    # короткое имя проекта: префикс скиллов, временных папок, меток
GIT_USER_NAME="<Имя Фамилия>"  # автор всех коммитов — владелец, без подписи ИИ
GIT_USER_EMAIL="<id>+<логин>@users.noreply.github.com" # скрытый адрес: GitHub → Settings → Emails
INTEGRATION_BRANCH="develop"   # куда вливают ворота
RELEASE_BRANCH="main"          # только владелец. Ветка одна (main)? Тогда ворота не вливают сами, а открывают PR
BUS_REPO="<owner>/<repo>"      # репозиторий шины (GitHub Issues)
BUS_LABEL="to:<часть>"         # метка эскалаций этого репозитория
BUS_AUTHORS="<логин владельца>" # чьи issues агент исполняет, через пробел; остальные игнорирует
MAX_RUNS_PER_DAY=6             # запусков дежурного в день: предохранитель лимита и от зацикливания
MAX_WAITING_OWNER=3            # столько дел ждёт владельца — новые задачи не начинать
RUN_MODEL="sonnet"             # модель для scripts/run-task.sh
MAX_GATE_ROUNDS=3              # кругов ворот до ЭСКАЛАЦИИ (в облаке — 2)
