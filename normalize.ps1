# Normaliza categorias e origens dos metadados
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$data = Join-Path $root "data"

function Sem-Acento([string]$s) {
    if (-not $s) { return "" }
    return $s.Normalize([Text.NormalizationForm]::FormD) -replace '\p{Mn}', '' -replace 'ç','c' -replace 'Ç','C'
}

function Mapear-Categoria([string]$c) {
    $n = (Sem-Acento $c).ToLowerInvariant()
    if ($n -match 'segur') { return 'seguranca' }
    if ($n -match 'mobile|android|kotlin|ios|compose') { return 'mobile' }
    if ($n -match 'banco|dados|postgres|sql|prisma|redis') { return 'dados' }
    if ($n -match 'devops|infra|docker|deploy|ci|cd|container') { return 'devops' }
    if ($n -match 'teste|qualidade|revis|debug|verifica|diagnos|benchmark|performance') { return 'qualidade' }
    if ($n -match 'frontend|design|interface|ui|ux|css|react|acessib|motion|animac') { return 'frontend' }
    if ($n -match 'backend|api|contrato|servidor') { return 'backend' }
    if ($n -match 'ia|agente|llm|prompt|mcp|contexto de agente') { return 'ia' }
    if ($n -match 'produto|marketing|seo|estrat|pesquisa') { return 'produto' }
    return 'meta'
}

function Mapear-Origem([string]$o, [string]$slug) {
    if ($slug -eq 'reverse-engineer-anything') { return 'REA' }
    if ($o -eq 'REA') { return 'desconhecido' }
    $n = (Sem-Acento $o).ToLowerInvariant()
    if ($n -match 'ecc|everything-claude-code|affaan') { return 'ECC' }
    if ($n -match 'matt') { return 'Matt Pocock' }
    if ($n -match 'vercel') { return 'Vercel Labs' }
    if ($n -match 'anthropic') { return 'Anthropic' }
    if ($n -match '^local$|criacao|ramon') { return 'local' }
    if ($n -match '^rea$|morluto') { return 'REA' }
    if ($n -match 'repo-scan') { return 'repo-scan' }
    if ($n -match 'agent-browser') { return 'agent-browser' }
    if ($n -match 'gitnexus') { return 'GitNexus' }
    if ($n -match 'thedotmack|claude-mem') { return 'thedotmack' }
    return 'desconhecido'
}

$mcpOrigem = @{
    'rea' = 'REA'; 'github' = 'GitHub'; 'chrome-devtools' = 'Google'
    'mythos-router' = 'desconhecido'; 'gitnexus' = 'GitNexus'; 'claude-mem' = 'thedotmack'
}

$arquivos = Get-ChildItem -LiteralPath $data -Filter "*.json" | Where-Object { $_.Name -ne "catalog.json" }
foreach ($arq in $arquivos) {
    $j = Get-Content -LiteralPath $arq.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($it in @($j.itens)) {
        if ($it.PSObject.Properties.Name -contains 'categoria') {
            $it.categoria = Mapear-Categoria $it.categoria
        }
        if ($it.PSObject.Properties.Name -contains 'origem') {
            $it.origem = Mapear-Origem $it.origem $it.slug
        } elseif ($it.PSObject.Properties.Name -contains 'slug') {
            $orig = $mcpOrigem[$it.slug]
            if (-not $orig) { $orig = 'desconhecido' }
            $it | Add-Member -NotePropertyName origem -NotePropertyValue $orig -Force
        }
        if ($it.PSObject.Properties.Name -contains 'descricao_curta' -and $it.descricao_curta.Length -gt 140) {
            $corte = $it.descricao_curta.Substring(0, 137)
            $corte = $corte -replace '\s+\S*$', ''
            $it.descricao_curta = "$corte..."
        }
    }
    $j | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $arq.FullName -Encoding UTF8
    Write-Host "normalizado $($arq.Name)"
}
Write-Host "OK"
