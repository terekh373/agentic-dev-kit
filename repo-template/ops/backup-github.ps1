<#
  Ежедневный бэкап проекта с GitHub в папку, которую синхронизирует облако (MEGA, OneDrive и т. п.).
  Положить этот файл в папку бэкапа (например, C:\Users\<user>\<Project>Backup) и заполнить настройки ниже.

  Что делает:
   1. Репозитории, которые пушат облачные сессии (Mirror = $true): зеркало <имя>.git со всеми ветками, метками и
      головами PR; обновляется без --prune — удалённое на GitHub в бэкапе остаётся.
   2. Репозитории, которые пушатся с этого ПК в два места (Mirror = $false): только сверка, что каждая ветка и метка
      GitHub есть в локальном bare-бэкапе с тем же коммитом (иначе — предупреждение).
   3. Все *.git в папке: журнал всех изменений ссылок навсегда и без авто-очистки — откат force push и удаления ветки.
   4. Для каждого репозитория — выгрузка того, чего нет в git: issues (шина), комментарии, PR, ревью, метки, вехи,
      релизы, workflow, названия секретов и переменные Actions, окружения, вебхуки, настройки репозитория.
      Папка github\<репозиторий>\*.jsonl (одна запись — одна строка JSON).

  Итог: github\backup.log; при успехе github\LAST_OK.txt, при сбое BACKUP-FAILED.txt в корне папки.
  Нужно: PowerShell 7 (pwsh), git, gh (вход: gh auth login).
  Регистрация в Планировщике Windows (один раз, сразу делает первый прогон):
    pwsh -NoProfile -ExecutionPolicy Bypass -File <путь>\backup-github.ps1 -Register
  Ручной запуск:
    pwsh -NoProfile -ExecutionPolicy Bypass -File <путь>\backup-github.ps1
#>
param([switch]$Register)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)

$Root  = $PSScriptRoot
$Owner = '<github-login>'   # аккаунт GitHub, под которым вошёл gh

# Name — репозиторий на GitHub; Bare — папка бэкапа кода; Mirror — забирать код с GitHub (для репозиториев,
# которые пушат облачные сессии). Для репозиториев с бэкапом при push — Mirror = $false.
$Repos = @(
    @{ Name = '<repo-app>';  Bare = '<repo-app>.git';  Mirror = $false }
    @{ Name = '<repo-site>'; Bare = '<repo-site>.git'; Mirror = $true  }
)

$TaskName = '<Project> GitHub backup'
$GhDir    = Join-Path $Root 'github'
$Log      = Join-Path $GhDir 'backup.log'
$Failed   = Join-Path $Root 'BACKUP-FAILED.txt'

if ($Register) {
    $pwsh     = (Get-Command pwsh).Source
    $action   = New-ScheduledTaskAction -Execute $pwsh `
                -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$PSCommandPath`""
    $trigger  = New-ScheduledTaskTrigger -Daily -At '12:30'
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries `
                -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 30)
    Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings `
        -Description 'Бэкап проекта с GitHub в папку облака' -Force | Out-Null
    Write-Host "Задача «$TaskName» зарегистрирована: каждый день в 12:30, пропущенный запуск — при включении ПК."
    Write-Host 'Первый прогон…'
    & pwsh -NoProfile -ExecutionPolicy Bypass -File $PSCommandPath
    if ($LASTEXITCODE -eq 0) { Write-Host "Готово. Итог: $Log" } else { Write-Host "Сбой — см. $Failed и $Log" }
    exit $LASTEXITCODE
}

New-Item -ItemType Directory -Force -Path $GhDir | Out-Null
$warnings = [System.Collections.Generic.List[string]]::new()

function Write-Log([string]$Text) {
    $line = '{0:yyyy-MM-dd HH:mm:ss}  {1}' -f (Get-Date), $Text
    Add-Content -Path $Log -Value $line -Encoding utf8
}

function Invoke-Native([string]$What, [scriptblock]$Cmd) {
    $out = & $Cmd 2>&1
    if ($LASTEXITCODE -ne 0) { throw "$What — код $LASTEXITCODE`: $(($out | Select-Object -Last 3) -join ' | ')" }
    return $out
}

function Protect-Bare([string]$Git) {
    # Журнал всех изменений ссылок навсегда и без авто-очистки: откат force push / удаления ветки.
    git -C $Git config core.logAllRefUpdates always
    git -C $Git config gc.auto 0
    git -C $Git config gc.reflogExpire never
    git -C $Git config gc.reflogExpireUnreachable never
}

function Export-Api([string]$Dir, [string]$File, [string]$Path, [string]$Jq = '.[]', [switch]$Optional) {
    $target = Join-Path $Dir "$File.jsonl"
    $tmp    = "$target.tmp"
    $err    = & gh api --paginate $Path --jq $Jq 2>&1 > $tmp
    if ($LASTEXITCODE -ne 0) {
        Remove-Item $tmp -ErrorAction SilentlyContinue
        $msg = "$File ($Path): $(($err | Select-Object -Last 1))"
        if ($Optional) { Write-Log "  пропущено: $msg"; return }
        throw "gh api — $msg"
    }
    Move-Item $tmp $target -Force
    $n = (Get-Content $target | Measure-Object -Line).Lines
    Write-Log "  $File`: $n"
}

try {
    Write-Log '=== старт ==='
    $who = Invoke-Native 'gh api user' { gh api user --jq .login }
    if ("$who".Trim() -ne $Owner) { throw "gh вошёл как '$who', нужен '$Owner' (gh auth switch / gh auth login)" }

    foreach ($r in $Repos) {
        $name = $r.Name
        $url  = "https://github.com/$Owner/$name.git"
        $git  = Join-Path $Root $r.Bare
        Write-Log "[$name]"

        # --- код ---
        if ($r.Mirror) {
            if (-not (Test-Path $git)) {
                Invoke-Native "git clone --mirror $name" { git clone --mirror $url $git } | Out-Null
                Write-Log '  зеркало создано'
            }
            Protect-Bare $git
            # Без --prune: удалённое на GitHub в бэкапе остаётся.
            Invoke-Native "git fetch $name" { git -C $git fetch origin } | Out-Null
            Write-Log '  код обновлён'
        }
        elseif (Test-Path $git) {
            Protect-Bare $git
            # Сверка: каждая ветка и метка GitHub должна быть в бэкапе с тем же коммитом.
            $remote = Invoke-Native "git ls-remote $name" { git ls-remote --heads --tags $url }
            $missing = @()
            foreach ($line in $remote) {
                $sha, $ref = "$line" -split "`t"
                if ($ref -like '*^{}') { continue }
                $local = git -C $git rev-parse --verify --quiet $ref 2>$null
                if ("$local".Trim() -ne $sha) { $missing += $ref }
            }
            if ($missing.Count) {
                $w = "$name`: в бэкапе $($r.Bare) нет или устарели $($missing.Count) ссылок: $(($missing | Select-Object -First 5) -join ', ')"
                $warnings.Add($w); Write-Log "  ВНИМАНИЕ: $w"
            } else { Write-Log '  бэкап при push совпадает с GitHub' }
        }
        else {
            $w = "$name`: папки $($r.Bare) нет — код этого репозитория не бэкапится"
            $warnings.Add($w); Write-Log "  ВНИМАНИЕ: $w"
        }

        # --- то, чего нет в git ---
        $dir = Join-Path $GhDir $name
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $api = "repos/$Owner/$name"
        Export-Api $dir 'repo'                 $api '.'
        Export-Api $dir 'issues'               "$api/issues?state=all&per_page=100"
        Export-Api $dir 'issue-comments'       "$api/issues/comments?per_page=100"
        Export-Api $dir 'pulls'                "$api/pulls?state=all&per_page=100"
        Export-Api $dir 'pull-review-comments' "$api/pulls/comments?per_page=100"
        Export-Api $dir 'labels'               "$api/labels?per_page=100"
        Export-Api $dir 'milestones'           "$api/milestones?state=all&per_page=100"
        Export-Api $dir 'releases'             "$api/releases?per_page=100"
        Export-Api $dir 'workflows'            "$api/actions/workflows?per_page=100" '.workflows[]'
        Export-Api $dir 'actions-secret-names' "$api/actions/secrets?per_page=100"   '.secrets[]'   -Optional
        Export-Api $dir 'actions-variables'    "$api/actions/variables?per_page=100" '.variables[]' -Optional
        Export-Api $dir 'environments'         "$api/environments?per_page=100"      '.environments[]' -Optional
        Export-Api $dir 'webhooks'             "$api/hooks?per_page=100"             '.[]' -Optional

        # Ревью по каждому PR (итоги ревью «одобрено / нужны правки» и их текст).
        $reviews = Join-Path $dir 'pull-reviews.jsonl'
        $tmp = "$reviews.tmp"
        Set-Content -Path $tmp -Value $null -Encoding utf8
        $numbers = Get-Content (Join-Path $dir 'pulls.jsonl') | ForEach-Object { ($_ | ConvertFrom-Json).number }
        foreach ($n in $numbers) {
            $out = & gh api --paginate "$api/pulls/$n/reviews?per_page=100" --jq ".[] | . + {pull_number: $n}" 2>&1
            if ($LASTEXITCODE -ne 0) { throw "gh api ревью PR #$n`: $(($out | Select-Object -Last 1))" }
            if ($out) { Add-Content -Path $tmp -Value $out -Encoding utf8 }
        }
        Move-Item $tmp $reviews -Force
        Write-Log "  pull-reviews: PR $(@($numbers).Count)"
    }

    $stamp = '{0:yyyy-MM-dd HH:mm}' -f (Get-Date)
    $text  = "Последний успешный бэкап: $stamp"
    if ($warnings.Count) { $text += "`nВНИМАНИЕ:`n- " + ($warnings -join "`n- ") }
    Set-Content -Path (Join-Path $GhDir 'LAST_OK.txt') -Value $text -Encoding utf8
    Remove-Item $Failed -ErrorAction SilentlyContinue
    Write-Log "=== успех$(if ($warnings.Count) { ", предупреждений: $($warnings.Count)" }) ==="
    exit 0
}
catch {
    $msg = "$($_.Exception.Message)"
    Write-Log "=== СБОЙ: $msg ==="
    Set-Content -Path $Failed -Encoding utf8 -Value @(
        "Бэкап GitHub не прошёл: $('{0:yyyy-MM-dd HH:mm}' -f (Get-Date))"
        $msg
        "Журнал: $Log"
    )
    exit 1
}
finally {
    # Журнал не больше 2000 строк.
    if (Test-Path $Log) {
        $lines = Get-Content $Log
        if ($lines.Count -gt 2000) { $lines | Select-Object -Last 2000 | Set-Content $Log -Encoding utf8 }
    }
}
