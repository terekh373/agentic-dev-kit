# Бэкап проекта: что здесь и как восстановить

Положить рядом с `backup-github.ps1` в папку бэкапа. Папку синхронизирует облако. Каждый день (или при следующем
включении ПК) скрипт обновляет её. Проверка: `github\LAST_OK.txt` — дата последнего успешного прогона; если в корне
лежит `BACKUP-FAILED.txt`, прогон сломался (причина внутри и в `github\backup.log`).

| Что | Где | Как пополняется |
|---|---|---|
| Репозиторий с ПК: код, история, ветки, метки | `<repo>.git` | при каждом `git push` (второй `pushurl` у origin) |
| Репозиторий облачных сессий: код, история, ветки, головы PR | `<repo>.git` (зеркало) | скрипт раз в день |
| Issues (шина), комментарии, PR, ревью, метки, релизы, workflow, названия секретов, переменные Actions | `github\<repo>\*.jsonl` | скрипт раз в день |

Не в бэкапе: значения секретов (менеджер паролей), настройки хостинга (`docs/DEPLOY.md`), коды 2FA GitHub и ключ
восстановления облака (хранить вне ПК и не в облаке), файлы вне git.

## Восстановить рабочую папку
```powershell
git clone <папка бэкапа>\<repo>.git C:\work\<repo>
```

## Откатить force push или удалённую ветку
Во всех `*.git` включён журнал ссылок без очистки:
```powershell
git -C <папка бэкапа>\<repo>.git reflog show <ветка>
git -C <папка бэкапа>\<repo>.git branch restore/<ветка> <ветка>@{1}
```

## GitHub недоступен или аккаунт потерян — переезд
1. Создать пустые приватные репозитории на новом хостинге.
2. `git -C <папка бэкапа>\<repo>.git push --mirror <новый адрес>` (зеркало с `refs/pull/*` может быть отклонено —
   тогда `push --all` и `push --tags`).
3. В рабочих папках: `git remote set-url origin <новый адрес>` и перенастроить `pushurl`
   (`git config --get-regexp remote.origin`).
4. Шина и решения: `github\<repo>\issues.jsonl` + `issue-comments.jsonl`.
5. Секреты — заново из менеджера паролей по списку `actions-secret-names.jsonl`; хостинг — подключить к новому
   репозиторию.

## Управление задачей Планировщика
```powershell
Get-ScheduledTask -TaskName '<Project> GitHub backup' | Get-ScheduledTaskInfo
Start-ScheduledTask -TaskName '<Project> GitHub backup'
```
