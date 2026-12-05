# Aplica o mapa de origens (data/origens.md) ao catalogo.
# Script em ASCII puro: PowerShell 5.1 le .ps1 sem BOM como ANSI.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$data = Join-Path $root "data"
$md = Get-Content -LiteralPath (Join-Path $data "origens.md") -Raw -Encoding UTF8

$rotulos = @{
    'affaan-m/ECC'                                 = 'ECC'
    'mattpocock/skills'                            = 'Matt Pocock'
    'vercel-labs/agent-skills'                     = 'Vercel Labs'
    'vercel-labs/skills'                           = 'Vercel Labs'
    'vercel-labs/agent-browser'                    = 'Vercel Labs'
    'anthropics/skills'                            = 'Anthropic'
    'obra/superpowers'                             = 'Superpowers'
    'JuliusBrussee/caveman'                        = 'Caveman'
    'addyosmani/agent-skills'                      = 'Addy Osmani'
    'nextlevelbuilder/ui-ux-pro-max-skill'         = 'UI UX Pro Max'
    'currents-dev/playwright-best-practices-skill' = 'Currents'
    'wshobson/agents'                              = 'Wshobson'
    'morluto/rea'                                  = 'REA'
}

$mapa = @{}

function Add-Lista([string]$lista, [string]$origem, [string]$url) {
    foreach ($slug in ($lista -split ',\s*')) {
        $s = $slug.Trim()
        if ($s -and $s -match '^[a-z0-9][a-z0-9-]*$') {
            $script:mapa[$s] = @{ origem = $origem; url = $url }
        }
    }
}

$blocos = $md -split '(?m)^### '
foreach ($bloco in $blocos) {
    $linhas = $bloco -split "\r?\n"
    $titulo = $linhas[0]

    $origem = $null
    $url = $null
    $dash = [char]0x2014
    $pattern = '^(.+?)\s+' + $dash + '\s+(https://\S+)\s+' + $dash + '\s+\d+'
    if ($titulo -match $pattern) {
        $nome = $Matches[1].Trim()
        $url = $Matches[2].Trim()
        $origem = $rotulos[$nome]
    } elseif ($titulo -match '^Cria') {
        $origem = 'local'
    }
    if (-not $origem) { continue }

    $lista = $null
    foreach ($l in $linhas) {
        if ($l -match '^\s*\|') { continue }
        if ($l -match '^\s*[a-z0-9][a-z0-9-]*(, [a-z0-9][a-z0-9-]*){2,}\s*$') { $lista = $l.Trim(); break }
        if ($l -match '^\s*([a-z0-9][a-z0-9-]*)\s*$') {
            $cand = $Matches[1]
            $skillsRoot = Join-Path $env:USERPROFILE ".config\opencode\skills"
            if (Test-Path (Join-Path $skillsRoot $cand)) { $lista = $cand; break }
        }
    }
    if (-not $lista) { continue }

    Add-Lista $lista $origem $url
}

# Fallback manual para secoes de 1 item e locais
$fixos = @{
    'agent-browser'              = @('Vercel Labs', 'https://github.com/vercel-labs/agent-browser')
    'api-and-interface-design'   = @('Addy Osmani', 'https://github.com/addyosmani/agent-skills')
    'caveman'                    = @('Caveman', 'https://github.com/JuliusBrussee/caveman')
    'megacave'                   = @('Caveman', 'https://github.com/JuliusBrussee/caveman')
    'ultracave'                  = @('Caveman', 'https://github.com/JuliusBrussee/caveman')
    'find-skills'                = @('Vercel Labs', 'https://github.com/vercel-labs/skills')
    'playwright-best-practices'  = @('Currents', 'https://github.com/currents-dev/playwright-best-practices-skill')
    'tailwind-design-system'     = @('Wshobson', 'https://github.com/wshobson/agents')
    'ui-ux-pro-max'              = @('UI UX Pro Max', 'https://github.com/nextlevelbuilder/ui-ux-pro-max-skill')
    'reverse-engineer-anything'  = @('REA', 'https://github.com/morluto/rea')
}
foreach ($k in $fixos.Keys) {
    $mapa[$k] = @{ origem = $fixos[$k][0]; url = $fixos[$k][1] }
}

# Locais: link para a copia no proprio repo
foreach ($slug in @('explicar-em-catalogo','gitnexus','loop-noturno')) {
    $mapa[$slug] = @{
        origem = 'local'
        url = "https://github.com/RamonMods/skills/tree/main/skills-local/$slug"
    }
}

$total = 0
$semMapa = @()
$arquivos = Get-ChildItem -LiteralPath $data -Filter "skills-g*.json"
foreach ($arq in $arquivos) {
    $j = Get-Content -LiteralPath $arq.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($it in @($j.itens)) {
        if ($mapa.ContainsKey($it.slug)) {
            $it.origem = $mapa[$it.slug].origem
            $it.upstream_url = $mapa[$it.slug].url
            $total++
        } else {
            $semMapa += $it.slug
        }
    }
    $j | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $arq.FullName -Encoding UTF8
}

"mapeadas: $total"
if ($semMapa.Count) { "sem mapa: " + ($semMapa -join ', ') } else { "sem mapa: nenhuma" }
"slugs no mapa: " + $mapa.Count
