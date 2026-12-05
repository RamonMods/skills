---
name: gitnexus
description: Grafo de conhecimento do código (símbolos, chamadas, impacto, rotas de API) via MCP do GitNexus. Use when you need to know who calls a symbol, what breaks if a function changes, execution flows, or architectural/code-graph questions in a repo. Requires the repo to be indexed with `gitnexus analyze`.
---

# GitNexus (grafo de código via MCP)

Ferramenta instalada nesta máquina: CLI global `gitnexus` + servidor MCP já registrado em
`~/.config/opencode/opencode.json` (entrada `mcp.servers.gitnexus`).
Binário: `$env:USERPROFILE\Downloads\node-v24.22.3-win-x64\node_modules\gitnexus\dist\cli\index.js`.

## Quando usar

- "quem chama essa função?", "o que quebra se eu mudar X?" → `impact`
- "me dá o contexto completo do símbolo Y" → `context`
- "onde está o fluxo de autenticação / pagamento / X?" → `query`
- "quais rotas de API usam esse handler?" → `api_impact`
- antes de refatorar algo central, para medir raio de explosão.

Não use para: leitura de arquivo simples (use `read`), busca textual (use `grep`/`glob`),
projeto sem índice.

## Pré-requisito: indexar o repositório

O MCP só responde sobre repositórios indexados. Antes da primeira pergunta, no repositório alvo:

```powershell
$env:Path = "$env:USERPROFILE\Downloads\node-v24.22.3-win-x64;" + $env:Path
gitnexus analyze .          # cria .gitnexus/ e registra o repo
gitnexus list               # confirma o que está indexado
gitnexus status             # estado do índice atual
```

- `analyze` precisa de um repositório Git (pasta com `.git`).
- Reindexe depois de mudanças grandes: `gitnexus analyze .`
- Remover índice de um repo: `gitnexus clean` (dentro dele).
- Índices ficam em `.gitnexus/` (não versione; já é ignorado pelo próprio time).
- `gitnexus analyze --watch` mantém atualizado enquanto os arquivos mudam.

## Ferramentas principais (MCP)

| Tool | Para quê | Argumentos úteis |
|---|---|---|
| `query` | busca semântica por fluxo/conceito | `search_query` |
| `context` | visão 360° de um símbolo (callers, callees, processos) | `name` ou `uid`, `file_path`, `include_content` |
| `impact` | raio de impacto de mudar um símbolo | `target`, `file_path` |
| `api_impact` | impacto em rota HTTP | `route` ou `file`, `method` |
| `check` | checagens estruturais (ciclos de import etc.) | `cycles` |

Se houver mais de um repositório indexado, passe `repo` (nome ou caminho).

## Limites e cuidados

- Resultados vêm do **índice**, não do código ao vivo: índice velho = resposta velha. Se o
  resultado citar linhas que não batem com o arquivo, rode `gitnexus analyze .` e repita.
- Instalação global instalada com `--allow-scripts` (precisa dos builds nativos de tree-sitter).
- Embeddings locais são opcionais (`gitnexus embeddings install`); sem eles a busca semântica
  usa o grafo, não vetores. Não instale sem necessidade (baixa ~centenas de MB).
- Licença do GitNexus: PolyForm Noncommercial 1.0.0 — uso pessoal/não comercial.
- Não rode `gitnexus setup`: o MCP já está configurado manualmente aqui (o setup reescreveria
  o `opencode.json` e instalaria plugin/hooks próprios, que não são necessários).
