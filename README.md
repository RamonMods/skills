# Skills — catálogo em português

Catálogo em português de **skills**, **agentes**, **comandos**, **MCPs** e **plugins** para agentes de código.

Em vez de copiar arquivos que envelhecem, o catálogo aponta para o projeto original de cada item. O link leva sempre à versão mais recente.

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
| meta | 56 |
| qualidade | 39 |
| frontend | 28 |
| ia | 12 |
| devops | 8 |
| mobile | 8 |
| backend | 8 |
| segurança | 7 |
| dados | 5 |
| produto | 4 |

### Origens

| Origem | Itens | Repositório |
|---|---:|---|
| ECC | 116 | https://github.com/affaan-m/ECC |
| Matt Pocock | 28 | https://github.com/mattpocock/skills |
| Vercel Labs | 6 | https://github.com/vercel-labs |
| Superpowers | 3 | https://github.com/obra/superpowers |
| Anthropic | 3 | https://github.com/anthropics/skills |
| Caveman | 3 | https://github.com/JuliusBrussee/caveman |
| local (Ramon) | 3 | `skills-local/` neste repo |
| REA | 2 | https://github.com/morluto/rea |
| thedotmack | 2 | https://github.com/thedotmack/claude-mem |
| Addy Osmani | 1 | https://github.com/addyosmani/agent-skills |
| Chrome DevTools | 1 | https://github.com/ChromeDevTools/chrome-devtools-mcp |
| Currents | 1 | https://github.com/currents-dev/playwright-best-practices-skill |
| GitNexus | 1 | https://github.com/abhigyanpatwari/GitNexus |
| GitHub | 1 | https://github.com/github/github-mcp-server |
| Mythos | 1 | https://github.com/thewaltero/mythos-router |
| PRPs | 1 | https://github.com/Wirasm/PRPs-agentic-eng |
| UI UX Pro Max | 1 | https://github.com/nextlevelbuilder/ui-ux-pro-max-skill |
| Wshobson | 1 | https://github.com/wshobson/agents |

## Site

O catálogo navegável é uma página estática em [`site/index.html`](site/index.html), com busca, filtros por tipo e categoria, tema claro/escuro e links diretos.

Para rodar localmente:

```powershell
powershell -ExecutionPolicy Bypass -File serve.ps1
```

Abrir `http://127.0.0.1:8765/`. O site precisa de um servidor HTTP porque carrega `site/data/catalog.json`; abrir por `file://` não funciona.

### Publicar

- **GitHub Pages** — Settings → Pages → branch `main`, pasta `/site`. Em repositório privado, o Pages exige um plano que o inclua.
- **Cloudflare Pages** ou **Netlify** — conectar o repositório e publicar a pasta `site`.
- **Qualquer host estático** — subir o conteúdo de `site/` mantendo a estrutura de pastas.

## Estrutura

```
site/                 página estática
  index.html
  assets/             CSS e JS do catálogo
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
skills-local/         skills sem upstream público, mantidas neste repo
build-catalog.ps1     consolida os JSONs em data/catalog.json
normalize.ps1         normaliza categorias e tags
apply-origens.ps1     aplica origem e upstream_url
serve.ps1             servidor HTTP local
```

## Como usar

1. Abra o site e busque por nome, tag, origem ou descrição.
2. Filtre por tipo e categoria.
3. Clique no item para abrir o repositório de origem.
4. Copie a pasta da skill para o seu agente, por exemplo `~/.config/opencode/skills/`.
5. Para MCPs, copie o bloco de configuração do repositório e ajuste os caminhos da sua máquina.

O catálogo não instala nada e não executa código dos repositórios de origem.

## Regras do catálogo

- Metadados apenas: nome, descrição, categoria, tags, origem e URL.
- Nenhum token, chave ou credencial é versionado.
- Item sem upstream público fica em `skills-local/`.
- Cada item aponta para o repositório de origem; o catálogo não duplica o conteúdo.

## Contribuir

Abra uma issue ou pull request com:

- nome do item
- URL do upstream
- categoria e tags
- uma frase dizendo quando usar

## Créditos e licenças

- **Catálogo e site:** MIT — ver [`LICENSE`](LICENSE).
- **CSS e estrutura visual:** derivados do site do [opencode](https://github.com/anomalyco/opencode), MIT. A marca e o logo são próprios; o catálogo não usa a marca do opencode.
- **Fontes:** Inter e OpenMono, SIL Open Font License 1.1.
- **Skills, agentes, comandos, MCPs e plugins:** cada item pertence ao projeto de origem e segue a licença dele.

O material bruto usado no estudo visual (HTML, CSS e capturas do site do opencode) não é versionado.
