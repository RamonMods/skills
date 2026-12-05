# Consolida os JSONs parciais em data/catalog.json
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$data = Join-Path $root "data"

function Read-Json($path) {
    Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
}

$catalog = [ordered]@{
    gerado_em = (Get-Date -Format "yyyy-MM-dd")
    versao    = "1.0.0"
    skills    = @()
    agents    = @()
    commands  = @()
    mcps      = @()
    plugins   = @()
}

# Skills
Get-ChildItem -LiteralPath $data -Filter "skills-g*.json" | Sort-Object Name | ForEach-Object {
    $j = Read-Json $_.FullName
    $catalog.skills += @($j.itens)
}

# Agentes
Get-ChildItem -LiteralPath $data -Filter "agents-a*.json" | Sort-Object Name | ForEach-Object {
    $j = Read-Json $_.FullName
    $catalog.agents += @($j.itens)
}

# Comandos
Get-ChildItem -LiteralPath $data -Filter "commands-c*.json" | Sort-Object Name | ForEach-Object {
    $j = Read-Json $_.FullName
    $catalog.commands += @($j.itens)
}

# MCPs
Get-ChildItem -LiteralPath $data -Filter "mcp-m*.json" | Sort-Object Name | ForEach-Object {
    $j = Read-Json $_.FullName
    $catalog.mcps += @($j.itens)
}

# Plugins
Get-ChildItem -LiteralPath $data -Filter "plugin-p*.json" | Sort-Object Name | ForEach-Object {
    $j = Read-Json $_.FullName
    $catalog.plugins += @($j.itens)
}

$catalog.skills   = @($catalog.skills   | Sort-Object slug)
$catalog.agents   = @($catalog.agents   | Sort-Object slug)
$catalog.commands = @($catalog.commands | Sort-Object slug)
$catalog.mcps     = @($catalog.mcps     | Sort-Object slug)
$catalog.plugins  = @($catalog.plugins  | Sort-Object slug)

$catalog.totais = [ordered]@{
    skills   = $catalog.skills.Count
    agents   = $catalog.agents.Count
    commands = $catalog.commands.Count
    mcps     = $catalog.mcps.Count
    plugins  = $catalog.plugins.Count
    total    = $catalog.skills.Count + $catalog.agents.Count + $catalog.commands.Count + $catalog.mcps.Count + $catalog.plugins.Count
}

$todas = @($catalog.skills) + @($catalog.agents) + @($catalog.commands) + @($catalog.mcps) + @($catalog.plugins)
$catalog.categorias = @(
    $todas | Group-Object categoria | Sort-Object Count -Descending |
        ForEach-Object { [ordered]@{ nome = $_.Name; total = $_.Count } }
)

$out = Join-Path $data "catalog.json"
$json = $catalog | ConvertTo-Json -Depth 12
[System.IO.File]::WriteAllText($out, $json, (New-Object System.Text.UTF8Encoding($false)))

# Copia para o site (fetch relativo funciona em qualquer host estatico)
$siteData = Join-Path $root "site\data"
New-Item -ItemType Directory -Force -Path $siteData | Out-Null
Copy-Item -LiteralPath $out -Destination (Join-Path $siteData "catalog.json") -Force

# Os totais de site/index.html sao hardcoded; atualize-os manualmente apos o build.
Write-Host "Atualize os totais de site/index.html manualmente."

"catalog.json gerado: {0}" -f $out
$catalog.totais | Format-List
