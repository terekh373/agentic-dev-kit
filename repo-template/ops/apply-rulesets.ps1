# Серверная защита веток и меток GitHub (rulesets). Запускает ВЛАДЕЛЕЦ, один раз на репозиторий и после правки JSON.
# Это единственный слой, который не зависит от агента: даже если хук и deny обойдены, GitHub отклонит force push,
# удаление интеграционной/релизной ветки и меток ok/*, а в релизную ветку пустит только через PR с зелёным CI.
#
#   pwsh ops/apply-rulesets.ps1 -Repo <owner>/<repo> [-Integration develop] [-Release main] [-WhatIf]
#
# Нужно: gh (вход под владельцем с правом admin на репозиторий). Rulesets доступны в публичных репозиториях на
# бесплатном тарифе и в приватных — на GitHub Pro / Team / Enterprise. На бесплатном тарифе с приватным репозиторием
# GitHub ответит 403: тогда защита — только бэкап с журналом ссылок (08 «Бэкап»), и это нужно знать.
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Repo,
    [string]$Integration = 'develop',
    [string]$Release = 'main'
)
$ErrorActionPreference = 'Stop'
$dir = Join-Path $PSScriptRoot 'rulesets'

# Ветка одна (интеграционная = релизная): правила релизной включают и защиту от force push и удаления.
$files = @('release-branch.json', 'ok-tags.json')
if ($Integration -ne $Release) { $files += 'integration-branch.json' }

$existing = gh api "repos/$Repo/rulesets" --paginate | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw "gh api rulesets: нет доступа (нужен admin; приватный репозиторий на Free — rulesets недоступны)" }

foreach ($f in $files) {
    $json = Get-Content (Join-Path $dir $f) -Raw
    $json = $json.Replace('refs/heads/main', "refs/heads/$Release").Replace('refs/heads/develop', "refs/heads/$Integration")
    $name = ($json | ConvertFrom-Json).name
    $tmp = New-TemporaryFile
    try {
        Set-Content -Path $tmp -Value $json -Encoding utf8NoBOM
        $found = $existing | Where-Object { $_.name -eq $name } | Select-Object -First 1
        if ($found) {
            if ($PSCmdlet.ShouldProcess("$Repo ruleset '$name' (#$($found.id))", 'update')) {
                gh api --method PUT "repos/$Repo/rulesets/$($found.id)" --input $tmp | Out-Null
            }
        } else {
            if ($PSCmdlet.ShouldProcess("$Repo ruleset '$name'", 'create')) {
                gh api --method POST "repos/$Repo/rulesets" --input $tmp | Out-Null
            }
        }
        if ($LASTEXITCODE -ne 0) { throw "ruleset '$name': gh api вернул ошибку" }
    } finally { Remove-Item $tmp -ErrorAction SilentlyContinue }
}

Write-Host "Готово. Проверка: gh api repos/$Repo/rulesets --jq '.[].name'"
Write-Host "Проверь руками один раз: git push --force в $Integration должен быть отклонён сервером."
