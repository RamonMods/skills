# Skills — catálogo em português

Catálogo em português de **skills**, **agentes**, **comandos**, **MCPs** e **plugins** para agentes de código.

Em vez de copiar arquivos que envelhecem, o catálogo aponta para o projeto original de cada item.

**175 itens · 18 origens · 10 categorias**

## Números

| Tipo | Quantidade | O que é |
|---|---:|---|
| Skills | 133 | Fluxos de trabalho que o agente carrega sob demanda (`SKILL.md`) |
| Agentes | 16 | Subagentes com escopo, modelo e ferramentas definidos |
| Comandos | 19 | Atalhos `/nome` para tarefas recorrentes |
| MCPs | 6 | Servidores de ferramentas via Model Context Protocol |
| Plugins | 1 | Extensão carregada pelo runtime |
| **Total** | **175** | |

### Categorias

| Categoria | Itens |
|---|---:|
| meta | 55 |
| qualidade | 41 |
| frontend | 26 |
| ia | 11 |
| mobile | 10 |
| backend | 8 |
| devops | 7 |
| segurança | 7 |
| produto | 5 |
| dados | 5 |

### Origens

| Origem | Itens | Repositório |
|---|---:|---|
| ECC | 116 | https://github.com/affaan-m/ECC |
| Matt Pocock | 28 | https://github.com/mattpocock/skills |
| Vercel Labs | 6 | 3 repositórios: [agent-skills](https://github.com/vercel-labs/agent-skills) (4), [agent-browser](https://github.com/vercel-labs/agent-browser) (1), [skills](https://github.com/vercel-labs/skills) (1) |
| Superpowers | 3 | https://github.com/obra/superpowers |
| Anthropic | 3 | https://github.com/anthropics/skills |
| Caveman | 3 | https://github.com/JuliusBrussee/caveman |
| local | 3 | `skills-local/` neste repositório |
| REA | 2 | https://github.com/morluto/rea |
| thedotmack | 2 | https://github.com/thedotmack/claude-mem |
| Addy Osmani | 1 | https://github.com/addyosmani/agent-skills |
| Chrome DevTools | 1 | https://github.com/ChromeDevTools/chrome-devtools-mcp |
| Currents | 1 | https://github.com/currents-dev/playwright-best-practices-skill |
| GitNexus | 1 | https://github.com/abhigyanpatwari/GitNexus |
| GitHub | 1 | https://github.com/github/github-mcp-server |
| Mythos | 1 | https://github.com/thewaltero/mythos-router |
| PRPs | 1 | https://github.com/Wirasm/prp |
| UI UX Pro Max | 1 | https://github.com/nextlevelbuilder/ui-ux-pro-max-skill |
| Wshobson | 1 | https://github.com/wshobson/agents |

## Site

O catálogo navegável é uma página estática em [`site/index.html`](site/index.html), com busca, filtros por tipo e categoria, tema claro/escuro e links diretos.

O repositório é público. Os links para `github.com/RamonMods/skills` (skills locais e CTAs) abrem para qualquer pessoa. O site publicado fica em `https://skillscode.pages.dev/`.

### Requisitos

- Node.js 22.12+ (para `npx wrangler`)
- PowerShell 5.1+
- Conta no Cloudflare com o projeto `skillscode` e um API token com permissão `Cloudflare Pages:Edit`

Para rodar localmente:

```powershell
powershell -ExecutionPolicy Bypass -File serve.ps1
```

Abrir `http://127.0.0.1:8765/`. O site precisa de um servidor HTTP porque carrega `site/data/catalog.json`; abrir por `file://` não funciona.

### Requisitos dos MCPs

Skills são apenas Markdown: copiar a pasta para `~/.config/opencode/skills/` (OpenCode) ou `~/.claude/skills/` (Claude Code) basta. MCPs são processos e precisam de runtime.

| MCP | Precisa de | Instalação |
|---|---|---|
| GitHub | Token OAuth | Nada na máquina |
| chrome-devtools | Node.js, `chrome-devtools-mcp` e Chrome ou Brave | `npm install -g chrome-devtools-mcp` |
| claude-mem | Node.js e `claude-mem` | `npm install -g claude-mem` |
| mythos-router | Node.js e `mythos-router` | `npm install -g mythos-router` |
| gitnexus | Node.js, `gitnexus` e Visual C++ Redistributable x64 | `npm install -g gitnexus` + `winget install Microsoft.VCRedist.2015+.x64` |
| rea | Node.js e `rea-agents`; análise nativa/mobile também usa JDK, Ghidra, platform-tools, apktool, JADX e WABT | `npm install -g rea-agents` |

O Visual C++ Redistributable é obrigatório para o `gitnexus`: o binário nativo `lbugjs.node`, do LadybugDB, não carrega sem `VCRUNTIME140.dll` e `MSVCP140.dll`.

No Windows x64, a instalação completa usada como referência:

```powershell
winget install Microsoft.VCRedist.2015+.x64
npm install -g rea-agents chrome-devtools-mcp mythos-router gitnexus claude-mem
```

O Node.js LTS pode ser instalado pelo zip oficial, sem admin. A referência usou Node v26.15.0 em `C:\Users\ramon\tools\node`, com pacotes em `C:\Users\ramon\tools\node\global\node_modules`. Em `opencode.json`, o `command` de cada MCP aponta para o `node.exe` e o arquivo de entrada reais do pacote; caminhos de outra máquina precisam ser trocados.

#### Instalação automática (Windows)

O script [`install-mcps.ps1`](install-mcps.ps1) faz as etapas acima e é idempotente: verifica antes de instalar, faz backup temporário do `opencode.json` e apaga o backup se tudo passar. No final, testa o handshake de cada MCP.

```powershell
powershell -ExecutionPolicy Bypass -File .\install-mcps.ps1
```

Opções:

- `-NodeDir` — pasta do Node portátil (padrão: `%USERPROFILE%\tools\node`)
- `-ConfigPath` — caminho do `opencode.json` (padrão: `%USERPROFILE%\.config\opencode\opencode.json`)
- `-SkipSystemDeps` — não tenta instalar o Visual C++ via winget
- `-SkipHandshake` — não testa os MCPs no final

O script não instala JDK, Ghidra, adb, apktool, JADX nem WABT. Essas ferramentas do `rea` continuam manuais e não são necessárias para o servidor subir.

### Domínio

O site está publicado em `https://skillscode.pages.dev/`. Esse domínio aparece no `canonical`, no `og:url`, nas tags de imagem, no JSON-LD, no `robots.txt` e no `sitemap.xml`. Se trocar de domínio, atualize esses arquivos e rode o deploy de novo.

### Publicar

O projeto **skillscode** já existe no Cloudflare Pages. O deploy atual foi feito por Direct Upload. O caminho mais rápido é o script da raiz, que lê as chaves salvas na máquina:

```powershell
powershell -ExecutionPolicy Bypass -File .\deploy.ps1
```

Para só validar as chaves e os caminhos, sem publicar:

```powershell
powershell -ExecutionPolicy Bypass -File .\deploy.ps1 -Check
```

O `deploy.ps1` lê `%USERPROFILE%\.config\opencode\cloudflare.env` (ou o caminho passado em `-EnvFile`), exporta `CLOUDFLARE_API_TOKEN` e `CLOUDFLARE_ACCOUNT_ID` só para o processo do `wrangler` e publica `site/` no projeto `skillscode`, branch `main`. Nada é gravado no `opencode.json`; ele não tem campo para credencial de terceiros.

Equivalente manual:

```powershell
npx wrangler pages deploy site --project-name=skillscode --branch=main
```

O comando usa `CLOUDFLARE_API_TOKEN` e `CLOUDFLARE_ACCOUNT_ID` no ambiente. O token expira; gere outro no dashboard em **My Profile → API Tokens** e atualize o `cloudflare.env`.

Direct Upload e Git integration são caminhos separados: conectar o repositório no dashboard cria outro projeto. Para deploy automático a cada push, conecte `RamonMods/skills` no dashboard com branch `main`, framework `None`, build command vazio e output `site`.

Alternativas:

- **Netlify** — conectar o repositório e publicar a pasta `site` (sem build).
- **Vercel** — importar o repositório e definir `site` como output directory.
- **Qualquer host estático** — subir o conteúdo de `site/` mantendo a estrutura de pastas.
- **GitHub Pages** — funciona agora que o repositório é público, mas o site oficial é o Cloudflare Pages em `https://skillscode.pages.dev/`.

A coluna **Itens** da tabela de origens conta todos os tipos (skills, agentes, comandos, MCPs e plugins). O `data/origens.md` mapeia apenas as 133 skills.

Headers de segurança e cache ficam em [`site/_headers`](site/_headers). O Cloudflare Pages lê o arquivo no deploy; em outro host estático, replique os mesmos valores no painel.

```http
Content-Security-Policy: default-src 'none'; script-src 'self' 'sha256-yEz2ols4FybGQUQux0zG2xTuXtSxsJ4jFe3VuQ0WpRg='; style-src 'self' 'unsafe-inline'; img-src 'self' data:; font-src 'self'; connect-src 'self'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'; object-src 'none'
X-Content-Type-Options: nosniff
Referrer-Policy: strict-origin-when-cross-origin
Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=(), usb=(), browsing-topics=()
X-Frame-Options: DENY
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Resource-Policy: same-origin
Strict-Transport-Security: max-age=31536000
Vary: Accept-Encoding
```

O hash da CSP é do único `<script>` executável inline (bootstrap de tema). O JSON-LD não conta. Se o bootstrap mudar, o hash muda.

## Estrutura

```
site/                 página estática
  index.html
  _headers            headers e cache do Cloudflare Pages
  robots.txt
  sitemap.xml         16 URLs: home, 10 categorias e 5 tipos
  categorias/         10 páginas estáticas, uma por categoria
  tipos/              5 páginas estáticas, uma por tipo
  assets/             CSS, JS, fontes e imagens de compartilhamento
    opencode/         CSS do site do opencode (MIT)
    fonts/            Inter e OpenMono (SIL OFL)
  data/catalog.json   catálogo consolidado usado pela página
data/                 fontes do catálogo
  catalog.json        catálogo consolidado
  skills-g*.json      metadados por grupo
  agents-*.json
  commands-*.json
  mcp-*.json
  plugin-*.json
  origens.md          mapa de origem das 133 skills
  design-study.md     tokens e medidas extraídos do site do opencode
  qa/                 relatórios internos de QA (fora do publish e do git)
  replica/            material bruto de pesquisa (fora do publish e do git)
skills-local/         skills sem upstream público, mantidas neste repositório
build-catalog.ps1     consolida os JSONs em data/catalog.json (caminho reproduzível)
install-mcps.ps1      instala Node e os 6 MCPs, com handshake no final
deploy.ps1            publica site/ no Cloudflare Pages lendo cloudflare.env
normalize.ps1         legado: normaliza categorias/origens e pode reduzir o catálogo; não use no consolidado
apply-origens.ps1     legado: reaplica origem/upstream_url; use apenas em lote novo
serve.ps1             servidor HTTP local
# publish.ps1, cdp.ps1, shot.ps1 e debug-origens.ps1 sao ferramentas locais, fora do publish
```

## Como usar

1. Abra o site e busque por nome, tag, origem ou descrição.
2. Filtre por tipo e categoria.
3. Clique no item para abrir o repositório de origem.
4. Copie a pasta da skill para o seu agente, por exemplo `~/.config/opencode/skills/`.
5. Para MCPs, copie o bloco de configuração do repositório e ajuste os caminhos da sua máquina.

O catálogo não instala nada e não executa código dos repositórios de origem.

## Regras do catálogo

- Metadados apenas: nome, descrição, quando usar, categoria, tags, origem e URL.
- Nenhum token, chave ou credencial é publicado. O material bruto de pesquisa em `data/replica/` fica fora do publish e do git.
- Item sem upstream público fica em `skills-local/`.
- Cada item com upstream aponta para o repositório de origem; as 3 skills locais ficam em `skills-local/`. O catálogo não duplica o conteúdo das skills.

## Contribuir

Abra uma issue ou pull request com:

- nome do item
- URL do upstream
- categoria e tags
- uma frase dizendo quando usar

## Créditos e licenças

- **Catálogo e site:** MIT — ver [`LICENSE`](LICENSE).
- **CSS e estrutura visual:** derivados do site do [opencode](https://github.com/anomalyco/opencode), MIT. A marca e o logo são próprios; o catálogo não usa a marca do opencode.
- **Fontes:** Inter e OpenMono, SIL Open Font License 1.1 — texto em [`site/assets/fonts/OFL.txt`](site/assets/fonts/OFL.txt).
- **Licenças de terceiros:** [`THIRD-PARTY-LICENSES.md`](THIRD-PARTY-LICENSES.md).
- **Skills, agentes, comandos, MCPs e plugins:** cada item pertence ao projeto de origem e segue a licença dele.

O material bruto usado no estudo visual (HTML, CSS, capturas e perfis de navegador) fica em `data/replica/`, fora do publish e do git.
