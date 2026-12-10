#requires -Version 5.1
<#
.SYNOPSIS
    Instala e configura os MCPs do catalogo no OpenCode para Windows.

.DESCRIPTION
    Idempotente: verifica o que ja existe antes de instalar. Pode ser executado
    varias vezes sem duplicar pacotes nem quebrar a configuracao.

    Etapas:
      1. Node.js portatil (se nao houver node.exe)
      2. Pacotes npm dos MCPs (so os que faltam)
      3. Visual C++ Redistributable x64 (exigido pelo gitnexus)
      4. Caminhos reais no opencode.json, com backup
      5. Handshake JSON-RPC de cada MCP

.PARAMETER NodeDir
    Pasta do Node portatil. Padrao: %USERPROFILE%\tools\node

.PARAMETER ConfigPath
    Caminho do opencode.json. Padrao: %USERPROFILE%\.config\opencode\opencode.json

.PARAMETER SkipSystemDeps
    Nao tenta instalar o Visual C++ Redistributable via winget.

.PARAMETER SkipHandshake
    Nao testa os MCPs no final.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install-mcps.ps1
#>
[CmdletBinding()]
param(
    [string]$NodeDir = (Join-Path $env:USERPROFILE "tools\node"),
    [string]$ConfigPath = (Join-Path $env:USERPROFILE ".config\opencode\opencode.json"),
    [switch]$SkipSystemDeps,
    [switch]$SkipHandshake
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Packages      = @("rea-agents", "chrome-devtools-mcp", "mythos-router", "gitnexus", "claude-mem")
$GlobalPrefix  = Join-Path $NodeDir "global"
$NodeModules   = Join-Path $GlobalPrefix "node_modules"
$NpmCli        = Join-Path $NodeDir "node_modules\npm\bin\npm-cli.js"
$NodeExe       = $null
$Problems      = 0
$BackupPath    = $null

function Write-Step($Message) {
    Write-Host ""
    Write-Host ("== " + $Message) -ForegroundColor Cyan
}

function Write-Ok($Message) {
    Write-Host ("  OK   " + $Message) -ForegroundColor Green
}

function Write-Skip($Message) {
    Write-Host ("  --   " + $Message) -ForegroundColor DarkGray
}

function Write-Warn($Message) {
    Write-Host ("  AVISO " + $Message) -ForegroundColor Yellow
}

function Write-Fail($Message) {
    Write-Host ("  FALHA " + $Message) -ForegroundColor Red
    $script:Problems++
}

function Find-Node {
    $candidates = @(
        (Join-Path $NodeDir "node.exe"),
        "$env:ProgramFiles\nodejs\node.exe",
        "$env:LOCALAPPDATA\Programs\nodejs\node.exe",
        "$env:APPDATA\npm\node.exe"
    )
    $onPath = Get-Command node.exe -ErrorAction SilentlyContinue
    if ($onPath) { $candidates += $onPath.Source }
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }
    return $null
}

function Test-NodeWorks($Path) {
    try {
        $version = & $Path --version 2>$null
        return ($LASTEXITCODE -eq 0 -and $version -match '^v\d+\.')
    } catch {
        return $false
    }
}

function Install-Node {
    $arch = if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { "arm64" } else { "x64" }
    Write-Host "  Baixando indice oficial do Node.js..." -ForegroundColor DarkGray
    $index = Invoke-RestMethod -Uri "https://nodejs.org/dist/index.json" -UseBasicParsing
    $lts = $index | Where-Object { $_.lts } | Select-Object -First 1
    if (-not $lts) { throw "Nao foi possivel descobrir a versao LTS do Node.js." }

    $version = $lts.version
    $zipName = "node-$version-win-$arch.zip"
    $zipPath = Join-Path $env:TEMP $zipName
    $extract = Join-Path $env:TEMP ("node-extract-" + [Guid]::NewGuid().ToString("N"))

    Write-Host ("  Baixando Node.js " + $version + " (" + $arch + ")...") -ForegroundColor DarkGray
    Invoke-WebRequest -Uri ("https://nodejs.org/dist/" + $version + "/" + $zipName) -OutFile $zipPath -UseBasicParsing

    Expand-Archive -LiteralPath $zipPath -DestinationPath $extract -Force
    $inner = Get-ChildItem -LiteralPath $extract -Directory | Select-Object -First 1
    if (-not $inner) { throw "Zip do Node.js sem pasta interna." }

    if (Test-Path -LiteralPath $NodeDir) {
        Remove-Item -LiteralPath $NodeDir -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $NodeDir) | Out-Null
    Move-Item -LiteralPath $inner.FullName -Destination $NodeDir

    Remove-Item -LiteralPath $extract -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $zipPath -Force -ErrorAction SilentlyContinue
    Write-Ok ("Node.js " + $version + " instalado em " + $NodeDir)
}

function Install-NpmPackage($Package) {
    $installed = Test-Path -LiteralPath (Join-Path $NodeModules ($Package + "\package.json"))
    if ($installed) {
        Write-Skip ($Package + " ja instalado")
        return
    }
    Write-Host ("  Instalando " + $Package + "...") -ForegroundColor DarkGray
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    & $NodeExe $NpmCli install -g --prefix $GlobalPrefix $Package 2>&1 | ForEach-Object {
        $line = [string]$_
        if ($line -match 'npm (ERR|error)') { Write-Host ("    " + $line) -ForegroundColor DarkYellow }
    }
    $code = $LASTEXITCODE
    $ErrorActionPreference = $previous
    if ($code -ne 0) {
        Write-Fail ($Package + " falhou no npm install (codigo " + $code + ")")
        return
    }
    if (Test-Path -LiteralPath (Join-Path $NodeModules ($Package + "\package.json"))) {
        Write-Ok ($Package + " instalado")
    } else {
        Write-Fail ($Package + " nao apareceu em " + $NodeModules)
    }
}

function Get-PackageEntry($Package, $Preferred) {
    $root = Join-Path $NodeModules $Package
    if ($Preferred) {
        $preferredPath = Join-Path $root $Preferred
        if (Test-Path -LiteralPath $preferredPath) { return $preferredPath }
    }
    $manifest = Join-Path $root "package.json"
    if (-not (Test-Path -LiteralPath $manifest)) { return $null }
    $json = Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json
    if (-not $json.bin) { return $null }
    if ($json.bin -is [string]) { return (Join-Path $root $json.bin) }
    $names = $json.bin.PSObject.Properties.Name
    $preferredName = if ($names -contains $Package) { $Package } else { $names[0] }
    return (Join-Path $root $json.bin.$preferredName)
}

function Find-Browser {
    $candidates = @(
        "$env:ProgramFiles\BraveSoftware\Brave-Browser\Application\brave.exe",
        "${env:ProgramFiles(x86)}\BraveSoftware\Brave-Browser\Application\brave.exe",
        "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
        "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe",
        "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
        "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
    )
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) { return $candidate }
    }
    return $null
}

function Get-McpContainer($Config) {
    if ($Config.mcp -and $Config.mcp.PSObject.Properties["servers"]) {
        return $Config.mcp.servers
    }
    return $Config.mcp
}

function Set-McpCommand($Container, $Name, [string[]]$Command) {
    if ($Container.PSObject.Properties[$Name]) {
        $server = $Container.$Name
        $server | Add-Member -NotePropertyName command -NotePropertyValue $Command -Force
        $server | Add-Member -NotePropertyName enabled -NotePropertyValue $true -Force
        if (-not $server.type) {
            $server | Add-Member -NotePropertyName type -NotePropertyValue "local" -Force
        }
    } else {
        $server = [pscustomobject]@{
            type    = "local"
            command = $Command
            enabled = $true
        }
        $Container | Add-Member -NotePropertyName $Name -NotePropertyValue $server -Force
    }
}

# ---------------------------------------------------------------- Node.js
Write-Step "Node.js"
$NodeExe = Find-Node
if ($NodeExe -and (Test-NodeWorks $NodeExe)) {
    Write-Ok ("Node.js " + (& $NodeExe --version) + " em " + $NodeExe)
} else {
    Install-Node
    $NodeExe = Find-Node
    if (-not $NodeExe -or -not (Test-NodeWorks $NodeExe)) {
        Write-Fail "Node.js nao ficou utilizavel em $NodeDir"
        exit 1
    }
    Write-Ok ("Node.js " + (& $NodeExe --version) + " em " + $NodeExe)
}

if (-not (Test-Path -LiteralPath $NpmCli)) {
    Write-Fail ("npm nao encontrado em " + $NpmCli)
    exit 1
}

# --------------------------------------------------------------- pacotes
Write-Step "Pacotes npm dos MCPs"
New-Item -ItemType Directory -Force -Path $GlobalPrefix | Out-Null
foreach ($package in $Packages) { Install-NpmPackage $package }

# --------------------------------------------------------- Visual C++ x64
Write-Step "Visual C++ Redistributable x64"
$vcRuntime = Join-Path $env:SystemRoot "System32\VCRUNTIME140.dll"
$vcStd     = Join-Path $env:SystemRoot "System32\MSVCP140.dll"
if ((Test-Path -LiteralPath $vcRuntime) -and (Test-Path -LiteralPath $vcStd)) {
    Write-Ok "runtime C++ ja instalado"
} elseif ($SkipSystemDeps) {
    Write-Warn "runtime ausente; -SkipSystemDeps impede a instalacao"
} else {
    $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
    if (-not $winget) {
        Write-Fail "winget nao encontrado. Instale manualmente: https://aka.ms/vs/17/release/vc_redist.x64.exe"
    } else {
        Write-Host "  Instalando Microsoft.VCRedist.2015+.x64 (pode pedir UAC)..." -ForegroundColor DarkGray
        $previous = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        & $winget.Source install --id Microsoft.VCRedist.2015+.x64 --accept-package-agreements --accept-source-agreements --silent --disable-interactivity 2>&1 | Out-Null
        $code = $LASTEXITCODE
        $ErrorActionPreference = $previous
        if ((Test-Path -LiteralPath $vcRuntime) -and (Test-Path -LiteralPath $vcStd)) {
            Write-Ok "runtime C++ instalado"
        } else {
            Write-Fail ("winget terminou com codigo " + $code + " e o runtime continua ausente")
        }
    }
}

# -------------------------------------------------------------- gitnexus
Write-Step "Binario nativo do gitnexus (LadybugDB)"
$ladybugDir = Join-Path $NodeModules "gitnexus\node_modules\@ladybugdb\core"
$ladybugBin = Join-Path $ladybugDir "lbugjs.node"
$ladybugInstall = Join-Path $ladybugDir "install.js"
if (-not (Test-Path -LiteralPath $ladybugBin)) {
    Write-Skip "binario nao encontrado; gitnexus pode nao estar instalado"
} else {
    & $NodeExe -e "try{require(process.argv[1]);process.exit(0)}catch(e){process.exit(1)}" $ladybugBin 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Ok "binario carrega"
    } elseif (Test-Path -LiteralPath $ladybugInstall) {
        Write-Host "  Reparando binario pre-compilado..." -ForegroundColor DarkGray
        & $NodeExe $ladybugInstall | Out-Null
        & $NodeExe -e "try{require(process.argv[1]);process.exit(0)}catch(e){process.exit(1)}" $ladybugBin 2>$null
        if ($LASTEXITCODE -eq 0) { Write-Ok "binario reparado" }
        else { Write-Fail "binario continua sem carregar; veja o VC++ acima" }
    } else {
        Write-Fail "binario nao carrega e install.js nao existe"
    }
}

# ----------------------------------------------------------- opencode.json
Write-Step "Configuracao do OpenCode"
if (-not (Test-Path -LiteralPath $ConfigPath)) {
    Write-Fail ("config nao encontrada em " + $ConfigPath)
    Write-Host "  Crie o arquivo ou passe -ConfigPath. Nada foi alterado." -ForegroundColor DarkGray
} else {
    $backup = Join-Path $env:TEMP ("opencode-json-backup-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".json")
    Copy-Item -LiteralPath $ConfigPath -Destination $backup -Force
    $script:BackupPath = $backup
    Write-Skip ("backup temporario em " + $backup)

    $config = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json
    if (-not $config.mcp) {
        $config | Add-Member -NotePropertyName mcp -NotePropertyValue ([pscustomobject]@{}) -Force
    }
    $container = Get-McpContainer $config

    $node = $NodeExe
    $rea = Get-PackageEntry "rea-agents" "scripts\rea.mjs"
    $chrome = Get-PackageEntry "chrome-devtools-mcp" "out\Default\gen\src\bin\chrome-devtools-mcp.js"
    $mythos = Get-PackageEntry "mythos-router" "dist\cli.js"
    $gitnexus = Get-PackageEntry "gitnexus" "dist\cli\index.js"
    $claudeMem = Get-PackageEntry "claude-mem" "plugin\scripts\mcp-server.cjs"
    $browser = Find-Browser

    if ($rea) { Set-McpCommand $container "rea" @($node, $rea, "mcp"); Write-Ok "rea -> $rea" }
    else { Write-Fail "entry point do rea-agents nao encontrado" }

    if ($chrome) {
        $args = @($node, $chrome)
        if ($browser) { $args += @("--executablePath", $browser) }
        $args += @("--headless", "--isolated", "--no-usage-statistics")
        Set-McpCommand $container "chrome-devtools" $args
        if ($browser) { Write-Ok "chrome-devtools -> $chrome (navegador: $browser)" }
        else { Write-Warn "chrome-devtools -> $chrome (sem navegador detectado)" }
    } else { Write-Fail "entry point do chrome-devtools-mcp nao encontrado" }

    if ($mythos) { Set-McpCommand $container "mythos-router" @($node, $mythos, "mcp"); Write-Ok "mythos-router -> $mythos" }
    else { Write-Fail "entry point do mythos-router nao encontrado" }

    if ($gitnexus) { Set-McpCommand $container "gitnexus" @($node, $gitnexus, "mcp"); Write-Ok "gitnexus -> $gitnexus" }
    else { Write-Fail "entry point do gitnexus nao encontrado" }

    if ($claudeMem) { Set-McpCommand $container "claude-mem" @($node, $claudeMem); Write-Ok "claude-mem -> $claudeMem" }
    else { Write-Fail "entry point do claude-mem nao encontrado" }

    $json = $config | ConvertTo-Json -Depth 20
    [System.IO.File]::WriteAllText($ConfigPath, $json, (New-Object System.Text.UTF8Encoding($false)))
    Write-Ok ("config gravada em " + $ConfigPath)
}

# --------------------------------------------------------------- handshake
if (-not $SkipHandshake) {
    Write-Step "Handshake dos MCPs"
    $probe = Join-Path $env:TEMP ("opencode-mcp-probe-" + [Guid]::NewGuid().ToString("N") + ".js")
    $probeJs = @'
const { spawn } = require("child_process");
const fs = require("fs");

const configPath = process.argv[2];
const names = process.argv.slice(3);
const config = JSON.parse(fs.readFileSync(configPath, "utf8"));
const container = (config.mcp && config.mcp.servers) ? config.mcp.servers : (config.mcp || {});

const init = JSON.stringify({
  jsonrpc: "2.0",
  id: 1,
  method: "initialize",
  params: {
    protocolVersion: "2024-11-05",
    capabilities: {},
    clientInfo: { name: "install-mcps", version: "1.0.0" }
  }
}) + "\n";

function probe(name, server) {
  return new Promise((resolve) => {
    if (!server || !Array.isArray(server.command) || !server.command.length) {
      return resolve({ name, ok: false, detail: "sem command local" });
    }
    const [exe, ...args] = server.command;
    let settled = false;
    const finish = (ok, detail) => {
      if (settled) return;
      settled = true;
      try { child.kill(); } catch (error) {}
      resolve({ name, ok, detail: String(detail).replace(/\s+/g, " ").slice(0, 240) });
    };
    let child;
    try {
      child = spawn(exe, args, { stdio: ["pipe", "pipe", "pipe"], windowsHide: true });
    } catch (error) {
      return resolve({ name, ok: false, detail: "spawn: " + error.message });
    }
    let out = "";
    let err = "";
    const timer = setTimeout(() => finish(false, "timeout; stderr: " + err), 30000);
    child.stdout.on("data", (chunk) => {
      out += chunk.toString();
      if (out.includes('"jsonrpc"') && out.includes('"result"')) {
        clearTimeout(timer);
        finish(true, "handshake ok");
      }
    });
    child.stderr.on("data", (chunk) => { err += chunk.toString(); });
    child.on("error", (error) => { clearTimeout(timer); finish(false, "spawn: " + error.message); });
    child.on("exit", (code) => { clearTimeout(timer); finish(false, "exit " + code + "; " + err); });
    child.stdin.write(init);
  });
}

(async () => {
  const results = [];
  for (const name of names) {
    if (!container[name]) {
      results.push({ name, ok: false, detail: "nao existe na config" });
      continue;
    }
    results.push(await probe(name, container[name]));
  }
  process.stdout.write(JSON.stringify(results));
})();
'@
    [System.IO.File]::WriteAllText($probe, $probeJs, (New-Object System.Text.UTF8Encoding($false)))
    try {
        $names = @("rea", "chrome-devtools", "mythos-router", "gitnexus", "claude-mem")
        $raw = & $NodeExe $probe $ConfigPath @names 2>$null
        $results = $null
        try { $results = $raw | ConvertFrom-Json } catch { }
        if (-not $results) {
            Write-Fail "o teste nao devolveu JSON valido"
        } else {
            foreach ($result in $results) {
                if ($result.ok) { Write-Ok ($result.name + " - " + $result.detail) }
                else { Write-Fail ($result.name + " - " + $result.detail) }
            }
        }
    } finally {
        Remove-Item -LiteralPath $probe -Force -ErrorAction SilentlyContinue
    }
}

Write-Step "Resumo"
if ($Problems -eq 0) {
    if ($BackupPath -and (Test-Path -LiteralPath $BackupPath)) {
        Remove-Item -LiteralPath $BackupPath -Force -ErrorAction SilentlyContinue
    }
    Write-Host "  Tudo certo. Nenhum backup ficou na maquina." -ForegroundColor Green
    exit 0
} else {
    Write-Host ("  " + $Problems + " problema(s). Veja as linhas FALHA acima.") -ForegroundColor Red
    if ($BackupPath -and (Test-Path -LiteralPath $BackupPath)) {
        Write-Host ("  Backup mantido em " + $BackupPath) -ForegroundColor Yellow
    }
    exit 1
}
