#requires -Version 5.1
<#
.SYNOPSIS
    Faz o deploy do site no Cloudflare Pages lendo as chaves do cloudflare.env.

.DESCRIPTION
    O OpenCode nao tem campo no opencode.json para credenciais de terceiros.
    As chaves ficam em %USERPROFILE%\.config\opencode\cloudflare.env e este
    script as carrega apenas no processo do wrangler, sem gravar nada.

.PARAMETER EnvFile
    Arquivo com CLOUDFLARE_API_TOKEN e CLOUDFLARE_ACCOUNT_ID.

.PARAMETER SiteDir
    Pasta publicada. Padrao: site, ao lado deste script.

.PARAMETER Check
    So valida o arquivo e os comandos. Nao faz deploy.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\deploy.ps1
#>
[CmdletBinding()]
param(
    [string]$EnvFile,
    [string]$SiteDir,
    [string]$Project = "skillscode",
    [string]$Branch = "main",
    [switch]$Check
)

$ErrorActionPreference = "Stop"

if (-not $EnvFile) { $EnvFile = Join-Path $env:USERPROFILE ".config\opencode\cloudflare.env" }
if (-not $SiteDir) { $SiteDir = Join-Path $PSScriptRoot "site" }

if (-not (Test-Path -LiteralPath $EnvFile)) {
    throw "Arquivo de chaves nao encontrado: $EnvFile"
}
if (-not (Test-Path -LiteralPath (Join-Path $SiteDir "index.html"))) {
    throw "Pasta do site invalida: $SiteDir"
}

Get-Content -LiteralPath $EnvFile | ForEach-Object {
    $line = $_.Trim()
    if (-not $line -or $line.StartsWith("#")) { return }
    $parts = $line -split "=", 2
    if ($parts.Count -ne 2) { return }
    $name = $parts[0].Trim()
    $value = $parts[1].Trim()
    if ($name -and $value) {
        Set-Item -Path ("Env:" + $name) -Value $value
    }
}

if (-not $env:CLOUDFLARE_API_TOKEN) { throw "CLOUDFLARE_API_TOKEN ausente em $EnvFile" }
if (-not $env:CLOUDFLARE_ACCOUNT_ID) { throw "CLOUDFLARE_ACCOUNT_ID ausente em $EnvFile" }

$nodePath = $null
$cmd = Get-Command node.exe -ErrorAction SilentlyContinue
if ($cmd) { $nodePath = $cmd.Source }
if (-not $nodePath) {
    $portable = Join-Path $env:USERPROFILE "tools\node\node.exe"
    if (Test-Path -LiteralPath $portable) {
        $nodePath = $portable
        $env:PATH = (Split-Path -Parent $portable) + ";" + $env:PATH
    }
}
if (-not $nodePath) { throw "node.exe nao encontrado. Instale o Node.js." }

$npx = Join-Path (Split-Path -Parent $nodePath) "npx.cmd"
if (-not (Test-Path -LiteralPath $npx)) { throw "npx.cmd nao encontrado ao lado do node.exe" }

Write-Host ("Chaves carregadas de " + $EnvFile) -ForegroundColor Green
Write-Host ("Token: " + $env:CLOUDFLARE_API_TOKEN.Substring(0, 8) + "... | conta: " + $env:CLOUDFLARE_ACCOUNT_ID.Substring(0, 6) + "...") -ForegroundColor DarkGray
Write-Host ("Site: " + $SiteDir + " | projeto: " + $Project + " | branch: " + $Branch) -ForegroundColor DarkGray

if ($Check) {
    Write-Host "Check ok. Nenhum deploy foi feito." -ForegroundColor Green
    exit 0
}

$env:WRANGLER_SEND_METRICS = "false"
& $npx --yes wrangler pages deploy $SiteDir --project-name=$Project --branch=$Branch
exit $LASTEXITCODE
