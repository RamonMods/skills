# Mapa de origens — skills em `C:\Users\ramon\.config\opencode\skills`

Levantamento: 2026-12-05. 133 diretórios, 133 `SKILL.md`.
Método: frontmatter (`name`, `description`, `metadata.origin`, `author`, `license`), URLs e créditos dentro do `SKILL.md`/`README.md`, comparação de nome e descrição com as árvores públicas dos repositórios candidatos.

## Resumo

| Origem | URL | Qtd |
|---|---|---:|
| affaan-m/ECC (antigo `everything-claude-code`) | https://github.com/affaan-m/ECC | 82 |
| mattpocock/skills | https://github.com/mattpocock/skills | 28 |
| vercel-labs/agent-skills | https://github.com/vercel-labs/agent-skills | 4 |
| vercel-labs/skills | https://github.com/vercel-labs/skills | 1 |
| vercel-labs/agent-browser | https://github.com/vercel-labs/agent-browser | 1 |
| anthropics/skills | https://github.com/anthropics/skills | 3 |
| obra/superpowers | https://github.com/obra/superpowers | 3 |
| JuliusBrussee/caveman | https://github.com/JuliusBrussee/caveman | 3 |
| addyosmani/agent-skills | https://github.com/addyosmani/agent-skills | 1 |
| nextlevelbuilder/ui-ux-pro-max-skill | https://github.com/nextlevelbuilder/ui-ux-pro-max-skill | 1 |
| currents-dev/playwright-best-practices-skill | https://github.com/currents-dev/playwright-best-practices-skill | 1 |
| wshobson/agents | https://github.com/wshobson/agents | 1 |
| morluto/rea | https://github.com/morluto/rea | 1 |
| Criação local do Ramon | — | 3 |
| **Total** | | **133** |

## Origem → skills

### affaan-m/ECC — https://github.com/affaan-m/ECC — 82

Repo renomeado: `https://github.com/affaan-m/everything-claude-code` redireciona para `affaan-m/ECC`. 78 skills carregam `metadata.origin: ECC`; as 4 restantes (`agent-architecture-audit`, `conventional-commit-review`, `docker-patterns`, `santa-method`) têm `SKILL.md` idêntico ao do repo, com metadados próprios (`oh-my-agent-check`, `personal`, ausente, crédito Ronald Skelton).

accessibility, agent-architecture-audit, agent-harness-construction, agent-introspection-debugging, agent-security-hardening, agent-self-evaluation, agent-sort, agentic-engineering, ai-regression-testing, android-clean-architecture, api-design, architecture-decision-records, backend-patterns, benchmark, brownfield-retrospective, browser-qa, bun-runtime, click-path-audit, code-tour, codebase-onboarding, codehealth-mcp, coding-standards, compose-multiplatform-patterns, config-gc, context-budget, continuous-learning-v2, contract-first, conventional-commit-review, council, database-migrations, delivery-gate, deployment-patterns, design-system, dev-team, dmux-workflows, docker-patterns, e2e-testing, error-handling, eval-harness, frontend-a11y, frontend-design-direction, frontend-patterns, frontend-slides, git-workflow, github-ops, i18n-sync, iterative-retrieval, kotlin-coroutines-flows, kotlin-exposed-patterns, kotlin-ktor-patterns, kotlin-patterns, kotlin-testing, make-interfaces-feel-better, mcp-dependency-review, mcp-server-patterns, motion-foundations, motion-patterns, nextjs-turbopack, plankton-code-quality, postgres-patterns, prisma-patterns, product-lens, production-audit, prompt-optimizer, python-patterns, python-testing, react-patterns, react-performance, react-testing, redis-patterns, repo-scan, santa-method, security-review, security-scan, seo, strategic-compact, tdd-workflow, team-agent-orchestration, typescript-patterns, verification-loop, vite-patterns, windows-desktop-e2e

### mattpocock/skills — https://github.com/mattpocock/skills — 28

Confirmado pela árvore do repo: `skills/engineering` (21), `skills/productivity` (8) e `skills/in-progress` (`setup-ts-deep-modules`). O `ask-matt` local é o router do repo, com a mesma lista de flows.

ask-matt, code-review, codebase-design, diagnosing-bugs, domain-modeling, grill-me, grill-with-docs, grilling, handoff, implement, implement-spec, improve-codebase-architecture, pr, prototype, research, retro, setup-matt-pocock-skills, setup-ts-deep-modules, tdd, teach, to-questionnaire, to-spec, to-tickets, triage, wait-what, wayfinder, wizard, writing-for-agents

### vercel-labs/agent-skills — https://github.com/vercel-labs/agent-skills — 4

deploy-to-vercel, vercel-composition-patterns, vercel-react-best-practices, web-design-guidelines

### vercel-labs/skills — https://github.com/vercel-labs/skills — 1

find-skills (o `SKILL.md` local é idêntico ao `skills/find-skills/SKILL.md` do repo)

### vercel-labs/agent-browser — https://github.com/vercel-labs/agent-browser — 1

agent-browser

### anthropics/skills — https://github.com/anthropics/skills — 3

frontend-design, skill-creator, webapp-testing

### obra/superpowers — https://github.com/obra/superpowers — 3

finishing-a-development-branch, verification-before-completion, writing-plans

### JuliusBrussee/caveman — https://github.com/JuliusBrussee/caveman — 3

caveman, megacave, ultracave. READMEs locais citam `evals/snapshots/results.json` e a versão `3.1.0`, iguais ao repo.

### addyosmani/agent-skills — https://github.com/addyosmani/agent-skills — 1

api-and-interface-design

### nextlevelbuilder/ui-ux-pro-max-skill — https://github.com/nextlevelbuilder/ui-ux-pro-max-skill — 1

ui-ux-pro-max. Local traz o conjunto completo de CSV/scripts de catálogo do repo.

### currents-dev/playwright-best-practices-skill — https://github.com/currents-dev/playwright-best-practices-skill — 1

playwright-best-practices

### wshobson/agents — https://github.com/wshobson/agents — 1

tailwind-design-system. Caminho no repo: `plugins/frontend-mobile-development/skills/tailwind-design-system`.

### morluto/rea — https://github.com/morluto/rea — 1

reverse-engineer-anything. Metadados locais `version: "63"`, `tool_count: 263` e dezenas de links `docs/...` apontam para esse repo.

### Criação local do Ramon — 3

explicar-em-catalogo, gitnexus, loop-noturno.

## Skill → origem (ambíguas e locais)

| Skill | Origem instalada | Evidência | Confiança |
|---|---|---|---|
| agent-architecture-audit | affaan-m/ECC | `origin: oh-my-agent-check`; arquivo idêntico ao ECC; repo `oh-my-agent-check` não localizado | média |
| conventional-commit-review | affaan-m/ECC | `origin: personal` no ECC e no local; autoria original declarada como pessoal | média |
| docker-patterns | affaan-m/ECC | `SKILL.md` idêntico ao do ECC, sem `origin` no frontmatter | alta |
| santa-method | affaan-m/ECC | crédito `Ronald Skelton - Founder, RapportScore.ai`; sem repo público do autor localizado; ECC é a cópia publicada | média |
| pr | mattpocock/skills | pasta `skills/engineering/pr`; crédito interno a `show-me` / Dex Horthy (Humanlayer) | alta |
| setup-ts-deep-modules | mattpocock/skills | pasta `skills/in-progress/setup-ts-deep-modules` | alta |
| tdd | mattpocock/skills | mesmo texto-base do `skills/engineering/tdd` (GLOSSARY/ADR, seams, tests.md, mocking.md) | alta |
| motion-foundations | affaan-m/ECC | `author: jeff`; pasta existe no ECC; autoria upstream não localizada | média |
| motion-patterns | affaan-m/ECC | `author: jeff`; pasta existe no ECC; autoria upstream não localizada | média |
| repo-scan | affaan-m/ECC | pointer do ECC que instala `haibindev/repo-scan` em commit fixo | alta (ECC), média (upstream) |
| codehealth-mcp | affaan-m/ECC | integração ECC com `codescene-oss/codescene-mcp-server` | alta |
| i18n-sync | affaan-m/ECC | skill ECC; cita `berkayyalcin7/locakit` como ferramenta | alta |
| frontend-design-direction | affaan-m/ECC | skill ECC; cita `uizze/uizze` como referência anti-slop | alta |
| plankton-code-quality | affaan-m/ECC | skill ECC; crédito a `@alxfazio` | alta |
| prompt-optimizer | affaan-m/ECC | `author: YannJY02`; pasta existe no ECC | média |
| dev-team | affaan-m/ECC | `inspired-by: bmad-method`; pasta existe no ECC | alta |
| caveman | JuliusBrussee/caveman | README e texto 3.1.0 idênticos | alta |
| megacave | JuliusBrussee/caveman | idem | alta |
| ultracave | JuliusBrussee/caveman | idem | alta |
| explicar-em-catalogo | local (Ramon) | português, regras pessoais do Ramon, sem equivalente público | alta |
| loop-noturno | local (Ramon) | português, fluxo pessoal de fila/subagentes do Ramon | alta |
| gitnexus | local (Ramon) | documenta instalação local (`C:\Users\ramon\...`); ferramenta é `abhigyanpatwari/GitNexus` | alta |

## Skills sem origem identificada

Nenhuma. Todas as 133 foram associadas a um repo público ou à criação local.

Atribuições secundárias citadas dentro das skills, sem repo próprio confirmado:
`oh-my-agent-check`, Ronald Skelton (RapportScore.ai), Jeff (motion), YannJY02, `@alxfazio`, `uizze/uizze`, `berkayyalcin7/locakit`, `codescene-oss/codescene-mcp-server`, `haibindev/repo-scan`, `show-me` / Dex Horthy (Humanlayer).

## Confiança

| Origem | Confiança | Motivo |
|---|---|---|
| affaan-m/ECC | alta | 78 skills com `origin: ECC`; amostra comparada byte a byte (agent-architecture-audit, docker-patterns, conventional-commit-review) |
| mattpocock/skills | alta | nomes e descrições batem com `skills/engineering`, `skills/productivity`, `skills/in-progress`; `ask-matt` é o router do repo |
| vercel-labs/agent-skills | alta | 4 skills com `author: vercel` ou descrição idêntica |
| vercel-labs/skills | alta | `find-skills` idêntico ao repo |
| vercel-labs/agent-browser | alta | repo contém `skills/agent-browser` |
| anthropics/skills | alta | `frontend-design`, `skill-creator`, `webapp-testing` existem no repo com os mesmos arquivos auxiliares |
| obra/superpowers | alta | descrições e texto com referências `superpowers:*` e `docs/superpowers/plans` |
| JuliusBrussee/caveman | alta | README 3.1.0 e estrutura de três skills irmãs |
| addyosmani/agent-skills | alta | descrição idêntica ao `skills/api-and-interface-design` |
| nextlevelbuilder/ui-ux-pro-max-skill | alta | catálogo CSV/scripts idêntico |
| currents-dev/playwright-best-practices-skill | alta | descrição e estrutura de referências idênticas |
| wshobson/agents | média | descrição idêntica, mas a skill circula em vários forks; repo do autor é o candidato mais provável |
| morluto/rea | alta | metadados de versão/tool_count e links de docs |
| local (Ramon) | alta | conteúdo pessoal em português e caminhos da máquina |
