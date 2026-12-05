# Design study — opencode.ai aplicado ao catálogo de skills

**Data:** 2026-12-05  
**Alvo:** site estático (HTML + CSS + JS puro) de catálogo de skills em PT-BR.  
**Fontes lidas:** `https://opencode.ai/` (HTML), `https://opencode.ai/_build/assets/shell-BViupvPd.css`, `https://opencode.ai/_build/assets/home-C2pC7g17.css`, `https://raw.githubusercontent.com/karanb192/awesome-claude-skills/main/README.md` e o dataset local `data/skills-g*.json`.  
**Regra de honestidade:** todo hex abaixo veio do CSS/HTML do opencode.ai ou do README. O que é adaptação para o catálogo está marcado **[proposta]**. Nada de hex inventado.

---

## 0. TL;DR

- O opencode.ai é **monocromático com um único azul de ação**: fundo `#fbfbfb`, texto `#161616`, link/foco `#3b5cf6` no claro e `#4f8bff` no escuro.
- A personalidade vem do **mono**: OpenMono nos títulos, nav, labels, stats e metadados; Inter só no corpo.
- Quase tudo tem **raio 0**. Bordas de 1px, sem glassmorphism, sem sombra grande, sem gradiente decorativo.
- O hero é **só tipografia**: headline gigante (36–64px), peso 400, `line-height: 1.05`, `letter-spacing: -0.03em`, subtítulo de 18px em cinza.
- O layout é uma grade de 4 colunas com **label na coluna 1 e conteúdo da 2 à 4**, separada por linhas de 1px e blocos de 72px.
- O dark mode é uma paleta própria (`#0c0c0c`, `#161616`, `#fafafa`), não uma inversão automática.
- Movimento é curto: 150–300ms, `cubic-bezier(.23,1,.32,1)`. As animações de assinatura (dither, odômetro, morph) são caras e não devem ser copiadas em massa.
- O awesome-claude-skills tem **12 categorias**, ~260 skills nas categorias e nenhum card/busca JS: tabelas Markdown e `Ctrl+F`. O catálogo novo deve manter o "comece por aqui" e trocar tabela por card + busca.
- O dataset local tem **133 skills**, 56 destaques e 2 com MCP, mas as categorias estão inconsistentes (`qualidade`, `Qualidade e verificação`, `qualidade de código`, etc.). Normalizar antes de renderizar filtros.

---

## 1. Diagnóstico visual do opencode.ai

### 1.1 O que o site faz bem

1. **Hierarquia sem cor.** A diferença entre h1, h2, corpo e metadado é feita por fonte, tamanho, peso e espaço — não por caixas coloridas.
2. **Mono como voz de marca.** Títulos, navegação, números e labels usam a mesma família mono. Isso dá cara de ferramenta técnica, não de landing page genérica.
3. **Cantos retos.** Botões, cards, inputs e imagens têm raio 0. O visual é de terminal/documentação impressa.
4. **Divisórias de 1px.** As seções são separadas por `border-top: 1px solid var(--border)`, sem sombra ou fundo alternado.
5. **Assimetria controlada.** A coluna da esquerda recebe o label; o conteúdo ocupa as outras três. Não é um grid centralizado de marketing.
6. **Dark mode coerente.** O escuro não é “preto puro”: é `#0c0c0c` com superfícies `#161616`/`#1a1a1a` e texto `#fafafa`.
7. **Pouca cor de estado.** Verde, âmbar e vermelho só aparecem em status; o resto é neutro + azul de link.

### 1.2 O que evitar

1. **Carrossel horizontal com vídeo em hover.** Bonito em 4 produtos; hostil em 133 skills.
2. **Efeitos de logo com máscara dither/scanline/glitch.** Custo de implementação e de GPU alto; vira ruído.
3. **Footer de 72vh com wordmark gigante.** Assinatura do opencode, mas empurra conteúdo e links em um catálogo denso.
4. **Hero sem CTA.** No opencode o hero é só headline + subtítulo; no catálogo, a busca precisa estar ali ou logo abaixo.
5. **Copiar o logo/wordmark do OpenCode.** Use um mark próprio; a referência é o tratamento tipográfico, não a marca.

---

## 2. Tokens CSS prontos

### 2.1 Cores extraídas (claro / escuro)

| Token | Claro | Escuro | Uso |
|---|---|---|---|
| `--bg` | `#fbfbfb` | `#0c0c0c` | fundo da página |
| `--bg-weak` | `#f5f5f5` | `#1a1a1a` | faixas, campos, hover de linha |
| `--bg-weaker` | `#eee` | `#242424` | botão neutro, chip |
| `--bg-strong` | `#161616` | `#fafafa` | botão primário |
| `--bg-strong-hover` | `#3a3a3a` | `#dbdbdb` | hover do primário |
| `--text-strong` | `#161616` | `#fafafa` | títulos e texto principal |
| `--text` | `#5c5c5c` | `#aeaeae` | corpo |
| `--text-weak` | `#6b6b6b` | `#8f8f8f` | secundário, descrição de card |
| `--text-faint` | `#888` | `#6a6a6a` | metadado grande, placeholder, ícone |
| `--text-disabled` | `#888` | `#6a6a6a` | desabilitado |
| `--text-inverted` | `#fff` | `#0c0c0c` | texto sobre `--bg-strong` |
| `--border` | `#e0e0e0` | `#2e2e2e` | divisória de 1px |
| `--border-strong` | `#d2d2d2` | `#4b4b4b` | contorno, underline de link |
| `--link` | `#3b5cf6` | `#4f8bff` | link, foco, seleção |
| `--link-visited` | `#6a4fd6` | `#4f8bff` | link visitado |
| `--on-accent` | `#fff` | `#0c0c0c` | texto sobre azul (corrigido no dark; original é `#fff` fixo) |
| `--ok` | `#239f50` | `#54d483` | status operacional |
| `--warn` | `#eb980a` | `#f4b434` | status degradado |
| `--danger` | `#db2424` | `#ed5a5a` | status fora |
| `--review` | `#da620b` | `#f5993d` | status em revisão |
| `--card-media` | `#161616` | `#161616` | fundo da mídia do card |
| `--fixed-white` | `#fff` | `#fff` | badge sobre mídia escura |
| `--fixed-ink` | `#161616` | `#161616` | texto do badge |

**Escala neutra completa (para referência):**

| Token | Claro | Escuro |
|---|---|---|
| `--grey-1` | `#fbfbfb` | `#0c0c0c` |
| `--grey-2` | `#fff` | `#161616` |
| `--grey-3` | `#f5f5f5` | `#1a1a1a` |
| `--grey-4` | `#eee` | `#242424` |
| `--grey-5` | `#e0e0e0` | `#2e2e2e` |
| `--grey-6` | `#d2d2d2` | `#4b4b4b` |
| `--grey-7` | `#888` | `#6a6a6a` |
| `--grey-8` | `#6b6b6b` | `#8f8f8f` |
| `--grey-9` | `#5c5c5c` | `#aeaeae` |
| `--grey-10` | `#3a3a3a` | `#dbdbdb` |
| `--grey-11` | `#161616` | `#fafafa` |

> **Atenção:** o CSS também carrega um conjunto legado (`--color-accent: #007aff`, `--color-bg: #fff` e, no dark, `--color-bg: #0c0c0e`). A home **não** usa esse conjunto; usa `--grey-*` e `--link`. Não use `#007aff` nem `#0c0c0e` como base do catálogo. O `theme-color` real é `#fbfbfb` / `#0c0c0c`.

### 2.2 Bloco `tokens.css` (copiar)

```css
:root {
  color-scheme: light dark;

  /* neutros opencode.ai */
  --grey-1:  light-dark(#fbfbfb, #0c0c0c);
  --grey-2:  light-dark(#fff, #161616);
  --grey-3:  light-dark(#f5f5f5, #1a1a1a);
  --grey-4:  light-dark(#eee, #242424);
  --grey-5:  light-dark(#e0e0e0, #2e2e2e);
  --grey-6:  light-dark(#d2d2d2, #4b4b4b);
  --grey-7:  light-dark(#888, #6a6a6a);
  --grey-8:  light-dark(#6b6b6b, #8f8f8f);
  --grey-9:  light-dark(#5c5c5c, #aeaeae);
  --grey-10: light-dark(#3a3a3a, #dbdbdb);
  --grey-11: light-dark(#161616, #fafafa);

  /* superfícies */
  --bg: var(--grey-1);
  --bg-weak: var(--grey-3);
  --bg-weaker: var(--grey-4);
  --bg-strong: var(--grey-11);
  --bg-strong-hover: var(--grey-10);

  /* texto */
  --text-strong: var(--grey-11);
  --text: var(--grey-9);
  --text-weak: var(--grey-8);
  --text-faint: var(--grey-7);
  --text-disabled: var(--grey-7);
  --text-inverted: light-dark(#fff, #0c0c0c);

  /* linhas */
  --border: var(--grey-5);
  --border-strong: var(--grey-6);

  /* ação */
  --link: light-dark(#3b5cf6, #4f8bff);
  --link-visited: light-dark(#6a4fd6, #4f8bff);
  --on-accent: light-dark(#fff, #0c0c0c); /* original: #fff fixo */

  /* status */
  --ok: light-dark(#239f50, #54d483);
  --warn: light-dark(#eb980a, #f4b434);
  --danger: light-dark(#db2424, #ed5a5a);
  --review: light-dark(#da620b, #f5993d);

  /* mídia escura (mesma nos dois temas) */
  --card-media: #161616;
  --fixed-white: #fff;
  --fixed-ink: #161616;

  /* seleção: correção de contraste no dark (ver 8.1) */
  --selection-bg: var(--link);
  --selection-fg: light-dark(#fff, #0c0c0c);

  /* tipografia */
  --font-sans: "Inter", ui-sans-serif, system-ui, -apple-system,
    BlinkMacSystemFont, "Segoe UI", sans-serif;
  --font-mono: "OpenMono", ui-monospace, SFMono-Regular, Menlo, Monaco,
    Consolas, "Liberation Mono", "Courier New", monospace;

  --fs-micro: 0.75rem;    /* 12px */
  --fs-meta: 0.8125rem;   /* 13px */
  --fs-small: 0.875rem;   /* 14px */
  --fs-ui: 0.9375rem;     /* 15px */
  --fs-body: 0.9375rem;   /* 15px */
  --fs-read: 1rem;        /* 16px */
  --fs-title: 1.0625rem;  /* 17px */
  --fs-lead: 1.125rem;    /* 18px */
  --fs-entry: 1.625rem;   /* 26px */
  --fs-display: clamp(2.25rem, 4.4vw, 4rem);       /* 36–64px, hero */
  --fs-h1: clamp(1.75rem, 1.5625rem + 0.5vw, 2rem); /* 28–32px, interna */
  --fs-display-max: 4rem;

  --lh-none: 1;
  --lh-tight: 1.05;
  --lh-title: 1.3;
  --lh-ui: 1.25;
  --lh-lead: 1.4;
  --lh-body: 1.6;

  /* espaço (escala real, subconjunto útil) */
  --space-1: 0.25rem;
  --space-2: 0.5rem;
  --space-3: 0.75rem;
  --space-4: 1rem;
  --space-5: 1.25rem;
  --space-6: 1.5rem;
  --space-7: 1.75rem;
  --space-8: 2rem;
  --space-9: 2.25rem;
  --space-10: 2.5rem;
  --space-11: 2.75rem;
  --space-12: 3rem;
  --space-14: 3.5rem;
  --space-16: 4rem;
  --space-18: 4.5rem;
  --space-20: 5rem;
  --space-24: 6rem;

  /* layout */
  --page-max: 1728px;
  --gutter: 1rem;
  --edge: 1.5rem;
  --sidebar: 14.75rem;   /* 236px */
  --topbar: 3.5rem;      /* 56px, mobile */
  --block: 4.5rem;       /* 72px entre seções no desktop */
  --hero-max: 52rem;     /* 832px */
  --lead-max: 34rem;     /* 544px */
  --measure: 33em;

  /* raio: a regra é 0 */
  --radius-0: 0;
  --radius-sm: 0.1875rem; /* 3px, legado */
  --radius-md: 0.3125rem; /* 5px, legado */
  --radius-lg: 0.5rem;    /* 8px, legado */
  --radius-pill: 999px;   /* só avatar/GitHub */

  /* sombras discretas */
  --shadow-popover:
    0 0 0 1px light-dark(rgba(0, 0, 0, 0.10), rgba(255, 255, 255, 0.10)),
    0 1px 1px light-dark(rgba(0, 0, 0, 0.04), rgba(0, 0, 0, 0.30)),
    0 2px 4px -1px light-dark(rgba(0, 0, 0, 0.06), rgba(0, 0, 0, 0.35)),
    0 6px 12px -4px light-dark(rgba(0, 0, 0, 0.08), rgba(0, 0, 0, 0.45));
  --shadow-fan:
    0 0 0 1px light-dark(rgba(0, 0, 0, 0.08), rgba(255, 255, 255, 0.10)),
    0 1px 2px light-dark(rgba(0, 0, 0, 0.10), rgba(0, 0, 0, 0.40)),
    0 2px 5px -2px light-dark(rgba(0, 0, 0, 0.10), rgba(0, 0, 0, 0.40));
  --shadow-fan-lifted:
    0 0 0 1px light-dark(rgba(0, 0, 0, 0.08), rgba(255, 255, 255, 0.10)),
    0 2px 4px light-dark(rgba(0, 0, 0, 0.08), rgba(0, 0, 0, 0.40)),
    0 4px 8px -4px light-dark(rgba(0, 0, 0, 0.14), rgba(0, 0, 0, 0.50));

  /* movimento */
  --ease-out: cubic-bezier(0.23, 1, 0.32, 1);
  --ease-morph: cubic-bezier(0.32, 0.72, 0, 1);
  --dur-fast: 150ms;
  --dur-base: 200ms;
  --dur-slow: 300ms;
  --dur-morph: 360ms;   /* padrão do view transition de card */
}

:root[data-theme="light"] { color-scheme: light; }
:root[data-theme="dark"]  { color-scheme: dark; }

::selection {
  background: var(--selection-bg);
  color: var(--selection-fg);
}
```

> `light-dark()` é o mesmo mecanismo que o opencode.ai usa. Baseline moderno (Chrome 123+, Safari 17.5+, Firefox 120+). Se precisar de navegador antigo, duplique os valores em `@media (prefers-color-scheme: dark)` e `[data-theme="dark"]`; a tabela 2.1 tem todos.

### 2.3 Tipografia

| Token | Valor | Uso |
|---|---|---|
| `--font-sans` | Inter (variável 100–900) | corpo, botões, UI |
| `--font-mono` | OpenMono (400/700, itálico) | h1–h3, nav, labels, stats, badges, código |
| `--fs-display` | `clamp(2.25rem, 4.4vw, 4rem)` | h1 do hero |
| `--fs-h1` | `clamp(1.75rem, 1.5625rem + 0.5vw, 2rem)` | h1 de página interna |
| `--fs-entry` | `1.625rem` / 26px | título de card grande |
| `--fs-lead` | `1.125rem` / 18px | subtítulo do hero, lead de seção |
| `--fs-title` | `1.0625rem` / 17px | h3, label de seção, título de card |
| `--fs-body` | `0.9375rem` / 15px | corpo |
| `--fs-ui` | `0.9375rem` / 15px | UI, descrição de card |
| `--fs-small` | `0.875rem` / 14px | botão |
| `--fs-meta` | `0.8125rem` / 13px | metadado mono, linha de comando |
| `--fs-micro` | `0.75rem` / 12px | badge, copyright |

**Pesos:** 400 no h1–h3 e labels; 500 em botões e ênfase; 700 só em badge/strong.  
**Line-height:** 1.05 no hero; 1.3 em títulos; 1.4 em lead; 1.6 no corpo; 1.25 em UI.  
**Letter-spacing:** `-0.03em` em h1/h2; `-0.02em` em título de card; `0.06em` em badge maiúsculo; `0.08em` em eyebrow.  
**Detalhe:** o site aplica `-webkit-text-stroke: 0.2px currentColor` em labels de seção e títulos de card. É sutil, mas dá o “peso de impressão”. Use com parcimônia.

**Mobile (≤640px):** o opencode aumenta o corpo para 17px e o lead para 20px; `--fs-display-max` cai para 48px. Não reduza o corpo para 14px no celular.

**Fonte:** OpenMono é uma fonte customizada do site. **Verifique a licença antes de redistribuir o woff2.** Alternativas livres com métrica parecida: JetBrains Mono, IBM Plex Mono, Geist Mono. Inter é OFL e pode ser self-hosted.

---

## 3. Layout, espaçamento e grid

### 3.1 Números exatos

| Item | Valor |
|---|---|
| largura máxima da página | `1728px` |
| sidebar desktop | `14.75rem` (236px) |
| gutter | `1rem` (16px) |
| edge | `1.5rem` (24px) |
| topbar mobile | `3.5rem` (56px) |
| conteúdo começa em | `84px` (`24 + 28 + 32`; `--logo-gap = 24 + 8`) |
| bloco entre seções | `4.5rem` (72px) desktop |
| bloco ≤960px (tablet e mobile) | `3rem` (48px) |
| gap do hero | `2.5rem` (40px) desktop / `1.75rem` (28px) mobile |
| gap do grid | `1rem` (16px) |
| hero (h1/lead) | `52rem` (832px) |
| lead máximo | `34rem` (544px) |
| medida de leitura | `33em` |

### 3.2 Grade de seção (a assinatura do opencode)

```css
.section {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  column-gap: var(--gutter);
  margin-block-start: var(--block);
  padding-block-start: var(--block);
  border-block-start: 1px solid var(--border);
}

.section__label {
  grid-column: 1;
  padding-inline-end: var(--space-4);
  font: 400 var(--fs-title) / 1.3 var(--font-mono);
  letter-spacing: -0.02em;
  color: var(--text-strong);
  -webkit-text-stroke: 0.2px currentColor;
}

.section__body {
  grid-column: 2 / -1;
  display: flex;
  flex-direction: column;
  gap: var(--space-10);
  max-width: var(--hero-max);
}

.section__lead {
  max-width: var(--lead-max);
  font-size: var(--fs-lead);
  line-height: var(--lh-lead);
  color: var(--text);
  text-wrap: pretty;
}

.section__lead strong {
  font-weight: 400;
  color: var(--text-strong);
}
```

**Regra de ouro:** não centralize o conteúdo. O label fica à esquerda, o texto à direita. No mobile, vira uma coluna só, com `gap: 0.5rem`.

### 3.3 Cards e “visible”

O opencode calcula a largura do card assim:

```css
--card: calc((100cqw - var(--gaps) * var(--gutter)) / var(--visible));
```

| Viewport | `--visible` | `--gaps` |
|---|---|---|
| ≤640px | 1.1 | 1 |
| 641–1280px | 2.5 | 2 |
| >1280px | 4 | 3 |

Para um **grid** de catálogo (não carrossel), use colunas inteiras:

| Viewport | Colunas |
|---|---|
| ≤640px | 1 |
| 641–960px | 2 |
| 961–1279px | 2 |
| 1280–1599px | 3 |
| ≥1600px | 4 |

**Por que 2 colunas em 961–1279?** Com a sidebar de 236px, sobram ~700px em 1024px; 3 colunas ficariam com ~220px, apertadas para título mono de 17px.

---

## 4. Componentes

### 4.1 Nav

**Desktop (≥961px):**

- Sidebar fixa de 236px, fundo `--bg`, `padding-block-start: 24px`.
- Logo: mark geométrico de 24×30px (o opencode usa um quadrado com quadrado interno; **não copie o logo**, use um mark próprio).
- Itens em mono 15px/20px, `gap: 1.3rem`, com índice `[01]`, `[02]`… em `--text-faint`; item ativo em `--text-strong`.
- Hover: texto vai de `--text-weak` para `--text-strong` em 150ms.
- Setinha de link externo aparece no hover/focus, com translate de 2px.
- GitHub icon no canto superior direito do conteúdo, 40px, circular.

**Mobile (≤960px):**

- Topbar sticky de 56px, fundo `--bg`, logo + GitHub + hambúrguer de 44px.
- Linha de 1px embaixo aparece ao rolar (`opacity 0 → 1` em 1.5rem de scroll). Fallback: sempre visível.
- Menu em sheet de tela cheia abaixo da topbar, backdrop `--bg`, linhas de no mínimo 52px, stagger de 25ms por item.
- Com `prefers-reduced-motion: reduce`, o stagger e o translate somem.

### 4.2 Hero

- Alinhamento à esquerda; sem centralização, sem imagem de fundo.
- `h1` com `max-width: 52rem`, `font: 400 clamp(2.25rem, 4.4vw, 4rem)/1.05 var(--font-mono)`, `letter-spacing: -0.03em`, `text-wrap: balance`.
- `p` com `max-width: 34rem` (ou 3 cards), `font-size: 1.125rem`, `line-height: 1.4`, `color: var(--text-weak)`.
- `gap: 2.5rem` entre h1 e p.
- No opencode o hero **não tem botão**. No catálogo, coloque a busca como ação principal e, no máximo, um link secundário “Como instalar”. **[proposta]**

### 4.3 Botões

| Variante | Fundo | Texto | Borda | Hover | Foco |
|---|---|---|---|---|---|
| primário | `--bg-strong` | `--text-inverted` | transparente | `--bg-strong-hover` + outline `--link` 1px | outline `--link` 2px, offset 2 |
| neutro | `--bg-weaker` | `--text-strong` | transparente | `--border` | outline `--link` 2px |
| outline | transparente | `--text-strong` | inset 1px `--border-strong` | `--bg-weaker` | outline `--link` 2px |
| link | transparente | `--text-strong` | — | underline atual | outline `--link` 2px |

```css
.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: var(--space-2);
  height: 2.25rem;              /* 36px; 44px no mobile */
  padding-inline: var(--space-4);
  border: 1px solid transparent;
  border-radius: 0;
  font: 500 var(--fs-small) / var(--lh-ui) var(--font-sans);
  cursor: pointer;
  transition:
    background-color var(--dur-fast) ease,
    outline-color var(--dur-fast) ease,
    transform 160ms var(--ease-out);
}

.btn--primary {
  background: var(--bg-strong);
  color: var(--text-inverted);
}

.btn--primary:hover {
  background: var(--bg-strong-hover);
  outline: 1px solid var(--link);
}

.btn:active { transform: scale(0.985); }

.btn:focus-visible {
  outline: 2px solid var(--link);
  outline-offset: 2px;
}

@media (max-width: 60rem) {
  .btn { height: 2.75rem; font-size: var(--fs-ui); }
}
```

### 4.4 Busca e filtros

- Input de 36px (44px no mobile), `border: 1px solid var(--border)`, `border-radius: 0`, fundo `--bg`, fonte mono 13px.
- Placeholder em `--text-faint`; atalho `⌘K` / `Ctrl K` em mono 12px dentro do campo.
- Foco: `border-color: var(--link)` + `outline: 2px solid var(--link)`, offset 2.
- No mobile, `font-size: 16px` para o iOS não dar zoom.
- Chips de categoria: altura 32px, borda 1px, sem raio, `aria-pressed="true"` com fundo `--bg-strong` e texto invertido.
- Contador de resultados em `aria-live="polite"`: “133 skills encontradas”.
- Filtros ativos em URL (`?q=pdf&cat=documentos&tipo=skill`) para link compartilhável.
- Empty state: título mono, uma frase, botão “Limpar filtros”.

### 4.5 Card de skill

O card do opencode é **mídia 4/5 escura + texto embaixo**, sem borda e sem raio. Para o catálogo, troque a mídia por uma **capa tipográfica** (categoria em mono gigante sobre `#161616`) — mais leve, consistente e sem inventar hex. **[proposta]**

```css
.skill-card {
  display: flex;
  flex-direction: column;
  min-width: 0;
  scroll-snap-align: start;
}

.skill-card__media {
  position: relative;
  display: grid;
  place-items: center;
  aspect-ratio: 4 / 5;
  overflow: hidden;
  background: var(--card-media);
  color: color-mix(in srgb, #fff 14%, transparent);
}

.skill-card__glyph {
  font: 400 clamp(2rem, 5vw, 4rem) / 1 var(--font-mono);
  letter-spacing: -0.04em;
  user-select: none;
}

.skill-card__badge {
  position: absolute;
  inset-block-start: var(--space-3);
  inset-inline-start: var(--space-3);
  z-index: 1;
  padding: 2px 8px;
  background: var(--fixed-white);
  color: var(--fixed-ink);
  font: 400 var(--fs-micro) / 1.5 var(--font-mono);
  text-transform: uppercase;
  letter-spacing: 0.06em;
}

.skill-card__title {
  margin-block-start: var(--space-4);
  font: 400 var(--fs-title) / 1.3 var(--font-mono);
  letter-spacing: -0.02em;
  color: var(--text-strong);
}

.skill-card__title a { text-decoration: none; }

.skill-card__desc {
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 3;
  overflow: hidden;
  margin-block-start: var(--space-1);
  color: var(--text-weak);
  font-size: var(--fs-ui);
  line-height: 1.45;
}

.skill-card__meta {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: var(--space-2);
  margin-block-start: var(--space-4);
  color: var(--text-weak);
  font: 400 var(--fs-micro) / 1.5 var(--font-mono);
}

@media (hover: hover) and (pointer: fine) {
  .skill-card__media > * {
    transition: scale var(--dur-slow) var(--ease-out);
  }
  .skill-card:hover .skill-card__media > * { scale: 1.02; }
}
```

**Regras do card:**
- Sem `border-radius`, sem sombra, sem fundo no bloco de texto.
- Título é o único link principal; botão de copiar é separado (não aninhe interativos).
- Descrição com no máximo 3 linhas; o resto fica na página de detalhe.
- Badges: no máximo 2 visíveis (categoria + tipo). Licença e “com MCP” vão para o rodapé do card.
- Foco visível no link e no botão de copiar, com outline de 2px.

### 4.6 Stats

- 3 colunas no desktop, 1 no mobile.
- Número em mono, `font-size: min(var(--fs-display), 4rem)`, `letter-spacing: -0.03em`, `line-height: 1.2`.
- Label em 15px `--text-weak`.
- Use `font-variant-numeric: tabular-nums`.
- Se animar contagem, rode uma vez ao entrar na viewport e desligue com reduced motion. Melhor: número estático.

### 4.7 Footer

**O opencode usa:** grid `236px 1fr`, `min-height: 72vh` em páginas internas, wordmark gigante, nav secundária mono 15px, status com 4 barras, copyright 12px.

**Para o catálogo [proposta]:** footer compacto, 4 colunas, `padding-block: 72px 24px`, sem 72vh:
- coluna 1: mark + frase curta + status “Todos os sistemas normais”;
- coluna 2: Catálogo (Skills, MCPs, Agentes, Comandos, Plugins);
- coluna 3: Recursos (Docs, Coleções, GitHub, Licença);
- coluna 4: Comunidade (Discord, X, Contribuir);
- linha final: copyright 12px mono, tema, “voltar ao topo”.

---

## 5. Estrutura de seções proposta

| # | Seção | Papel | Padrão visual | Conteúdo |
|---|---|---|---|---|
| 0 | Nav | orientação | sidebar 236px / topbar 56px | `[01] Catálogo`, `[02] MCPs`, `[03] Agentes`, `[04] Comandos`, `[05] Plugins`, `[06] Como usar` |
| 1 | Hero | promessa + ação | h1 mono 36–64px, subtítulo 18px, busca | headline, subhead, campo de busca, link “Como instalar” |
| 2 | Compatibilidade | reduzir atrito | wordmarks em 30% de opacidade | Claude Code, Codex, Cursor, OpenCode, Gemini CLI |
| 3 | Stats | prova rápida | 3 números mono grandes | 133 skills, 12 categorias, 56 destaques (dinâmico) |
| 4 | Busca/filtros | encontrar | barra sticky, chips, selects | texto, categoria, tipo, licença, “com MCP”, ordenar |
| 5 | Grid de skills | núcleo | cards 4/3/2/1 colunas | 24 por página, “carregar mais”, empty state |
| 6 | MCPs | ferramentas | grid outline de 1px, badges | nome, transporte (local/remoto), auth, comando de config |
| 7 | Agentes | especialização | cards com modelo/ferramentas | nome, descrição, modelo, permissões, arquivo |
| 8 | Comandos | produtividade | tabela/lista com `/` | comando, descrição, copiar |
| 9 | Plugins | extensão | cards com hooks | nome, eventos, versão, install |
| 10 | Como usar | onboarding | 4 passos + terminal | instalar, escolher, rodar, verificar; bloco de código copiável |
| 11 | Links | saída | lista mono com setas | coleções, docs, comunidade, licença |
| 12 | Footer | fechamento | 4 colunas compactas | navegação, status, tema, copyright |

### 5.1 Hero (copy de referência)

- **Eyebrow:** `[CATÁLOGO ABERTO]`
- **H1:** “Skills que fazem o agente trabalhar”
- **Sub:** “Catálogo aberto de skills, MCPs, agentes, comandos e plugins para Claude Code, Codex, Cursor e OpenCode. Busque pelo problema, não pelo nome.”
- **Busca:** placeholder “O que você quer fazer? Ex.: extrair tabelas de um PDF”
- **Ação secundária:** “Como instalar →”
- **Nota:** “133 skills · 12 categorias · open source”

### 5.2 Busca/filtros (comportamento)

1. Busca por nome, descrição, tags e categoria; normalize acentos e caixa (`NFD`, remover diacríticos).
2. Debounce de 80ms; filtre no cliente; não recrie o DOM inteiro a cada tecla.
3. Chips de categoria em scroll horizontal no mobile, com `scroll-snap`.
4. Selects nativos estilizados (melhor acessibilidade e mobile) para tipo, licença e ordenação.
5. Contador em `aria-live="polite"`.
6. Estado na URL; botão “copiar link dos filtros”.
7. “Limpar” sempre visível quando houver filtro ativo.
8. Empty state com 3 sugestões clicáveis (“PDF”, “testes”, “SEO”).

### 5.3 Grid de skills

- 24 cards por página; “Carregar mais” em vez de paginação numerada (mantém o scroll).
- Ordem padrão: destaques primeiro, depois nome A–Z. Alternativas: A–Z e “mais recentes” (se houver data).
- Cada card: capa tipográfica da categoria, badge de tipo, título, descrição de 3 linhas, tags (máx. 3), rodapé com origem + licença + “copiar”.
- Não use imagem por skill; use o padrão CSS por categoria. Se houver imagem, `loading="lazy"`, `decoding="async"`, `width`/`height` e `alt=""` quando decorativa.
- 133 cards é pouco para virtualizar; 24 por vez já resolve.

### 5.4 MCPs

- Grid “outline” **[proposta]**: `border-top` + `border-left` no container, `border-right` + `border-bottom` em cada célula, `gap: 0`.
- Badge “local” / “remoto”; badge “auth” quando exigir chave.
- Linha de config copiável em mono 13px.
- Se houver menos de 3 MCPs, mostre os existentes + um card “Ver todos” (não deixe buraco).

### 5.5 Agentes

- Card com nome, descrição, modelo padrão, ferramentas permitidas e um trecho de `AGENTS.md`.
- Badge de permissão: “read-only”, “com approvals”, “full access”. Use texto, não só cor.
- Link para o arquivo fonte.

### 5.6 Comandos

- Lista/tabela com 3 colunas: `/comando`, “o que faz”, “copiar”.
- Linhas de 48px, divisória de 1px, hover `--bg-weak`.
- No mobile, vira card empilhado; o comando fica em mono e o botão de copiar tem 44px.

### 5.7 Plugins

- Card com nome, eventos (`tool.execute.before`, `session.created` etc.), versão e install.
- Badge “oficial” / “comunidade”.
- Link para docs de hooks.

### 5.8 Como usar

1. **Instale** — bloco de terminal com o comando do plugin/mercado.
2. **Escolha** — busca ou categoria; leia a descrição e a licença.
3. **Rode** — invoque a skill ou o comando; copie o exemplo.
4. **Verifique** — link para “como testar” e para a fonte.

Use uma lista numerada em mono, com `2.5rem` de coluna para o número e linha de 1px entre passos (padrão `getStarted` do opencode).

### 5.9 Links

- 4–6 links, não 20. Cada um com uma frase de destino.
- Formato: `[→] Coleções`, `[→] Documentação`, `[→] GitHub`, `[→] Comunidade`.
- Underline em `--border-strong`, hover em `--link`.

### 5.10 Footer

- Compacto (ver 4.7).
- Status com 4 barras verdes + label “Normal” (não só cor).
- Toggle de tema com 3 estados (sistema/claro/escuro) ou botão de ciclo com `aria-label` dinâmico.
- “Voltar ao topo” em mono 13px.

---

## 6. O que o awesome-claude-skills ensina

### 6.1 Estrutura real do README

- **Header:** `assets/header.svg` (wordmark), sem shields/badges.
- **Intro:** uma frase + 3 links (Browse, Install, Collections, Contribute).
- **“Pick a starting point”:** tabela de 5 linhas “Your next task → Try this”. É o melhor padrão do repo: entrada por **intenção**, não por nome.
- **“Browse skills”:** grade 3×4 de categorias (Code, Create, Work) com âncoras.
- **12 categorias:** Document & File Processing; Testing & Quality; Debugging & Troubleshooting; Collaboration & Workflow; Development & Architecture; Security & Performance; Documentation & Automation; Media & Content Creation; Data & Analysis; Finance & Tax; Writing & Research; Meta Skills.
- **Cada categoria:** tabela `Skill | Use it to`, em ordem alfabética, com link para o repositório de origem.
- **Depois:** “Back to categories”, Skill Collections (tabela), Quick Start (bloco bash), FAQ em `<details>`, Skill ideas, Resources, Contributing, License.
- **Busca:** não existe busca JS; o README instrui `Cmd+F` / `Ctrl+F`.
- **Volume:** ~260 skills nas 12 categorias; 294 linhas de tabela com link no README inteiro (contagem por regex, inclui coleções e atalhos).
- **Licença:** MIT para o diretório; cada skill tem a própria licença.

### 6.2 O que adaptar para o catálogo

| No awesome | No catálogo |
|---|---|
| Tabela `Skill / Use it to` | Card com título, descrição, tags, licença e tipo |
| `Ctrl+F` | Busca instantânea + filtros + URL state |
| 12 categorias em 3 grupos | Chips de categoria + contagem por categoria |
| “Pick a starting point” | 5 cards/chips “Comece por aqui” acima do grid |
| Sem badges | Badges de tipo, licença, host e “com MCP” |
| Ordem alfabética | Destaques primeiro + A–Z |
| Links para o source | Link “ver fonte” + “copiar install” |
| Header SVG | Wordmark textual/mono (mais leve e acessível) |

### 6.3 Dataset local (importante)

- `data/skills-g*.json` tem **133 itens**, 56 com `destaque: true` e 2 com `tem_mcp: true`.
- O schema já serve: `slug`, `nome`, `nome_original`, `descricao_curta`, `descricao`, `categoria`, `tags`, `quando_usar`, `origem`, `upstream_url`, `destaque`, `tem_mcp`, `arquivos`, `linhas`.
- **Problema:** as categorias não estão normalizadas. Existem `qualidade`, `Qualidade e verificação`, `qualidade de código`, `Qualidade e verificação`, `Testes e Qualidade`, `testes`, `seguranca` e `Segurança`; há também `Design` e `design`. Crie um mapa canônico antes de gerar chips/filtros.
- **Recomendação:** um `build` simples que lê os `skills-g*.json`, normaliza categoria/tags, gera `data/skills.json` e um índice de busca (`search-index.json`) com texto já sem acento e em minúsculas. O site estático só consome esses dois arquivos.

---

## 7. Responsividade

### 7.1 Breakpoints (faixas do opencode + corte de 1600px proposto)

| Faixa | Layout | Nav | Grid | Tipografia |
|---|---|---|---|---|
| ≤640px | 1 coluna, `edge` 24px | topbar 56px + sheet | 1 card | h1 36px, corpo 17px, lead 20px |
| 641–960px | 2 colunas | topbar 56px + sheet | 2 cards | h1 36–42px, corpo 17px |
| 961–1279px | sidebar + conteúdo | sidebar 236px | 2 cards | h1 42–56px, corpo 15px |
| 1280–1599px | sidebar + conteúdo | sidebar 236px | 3 cards | h1 56–64px |
| ≥1600px | página max 1728px | sidebar 236px | 4 cards | h1 64px |

Breakpoints exatos do CSS: `40rem` (640), `40.0625rem` (641), `60rem` (960), `60.0625rem` (961), `78.0625rem` (1249), `80rem` (1280). O corte de **1600px** é convenção de teste/proposta do catálogo, **não** existe como breakpoint no CSS do opencode.

### 7.2 Regras de layout

- `html, body { overflow-x: clip; }` — evita scroll horizontal sem quebrar `position: sticky`.
- Use `min-width: 0` em grids e flex items para o texto não estourar.
- `text-wrap: balance` em títulos; `text-wrap: pretty` em parágrafos.
- No mobile, a busca fica full width e os filtros em scroll horizontal com `scroll-snap-type: x mandatory`.
- Não use hover como única affordance; no touch, o card precisa ter link/ação visível.
- `@media (hover: hover) and (pointer: fine)` para efeitos de hover; no touch, desligue scale.
- Formulários: `font-size: 16px` em `input`/`select` no mobile.
- Imagens: `aspect-ratio` fixo + `width`/`height` para evitar CLS.
- A sidebar só existe a partir de 961px; abaixo disso, a topbar é a navegação.

### 7.3 Testes de tela

- 360×800 (Android pequeno)
- 390×844 (iPhone)
- 768×1024 (tablet)
- 1024×768 (tablet paisagem / notebook pequeno)
- 1280×800
- 1440×900
- 1600×900
- 1920×1080

Em cada um: sem scroll horizontal, h1 sem corte, grid sem card esmagado, busca alcançável com o polegar, footer sem sobreposição.

---

## 8. Acessibilidade

### 8.1 Contraste (calculado, não estimado)

| Par | Ratio | Uso permitido |
|---|---|---|
| `#161616` em `#fbfbfb` | **17.49:1** | qualquer texto |
| `#5c5c5c` em `#fbfbfb` | **6.46:1** | corpo, AA/AAA normal |
| `#6b6b6b` em `#fbfbfb` | **5.15:1** | texto secundário normal (AA) |
| `#888` em `#fbfbfb` | **3.43:1** | só texto grande (≥24px ou ≥18.66px bold) e UI; **não** use em metadado pequeno |
| `#3b5cf6` em `#fbfbfb` | **5.01:1** | link normal (AA) |
| `#fff` em `#3b5cf6` | **5.19:1** | texto sobre azul claro (AA) |
| `#fafafa` em `#0c0c0c` | **18.74:1** | qualquer texto |
| `#aeaeae` em `#0c0c0c` | **8.82:1** | corpo no dark |
| `#8f8f8f` em `#0c0c0c` | **6.05:1** | secundário no dark (AA) |
| `#6a6a6a` em `#0c0c0c` | **3.62:1** | só texto grande/desabilitado |
| `#4f8bff` em `#0c0c0c` | **6.03:1** | link no dark (AA) |
| `#fff` em `#4f8bff` | **3.25:1** | **reprova** para texto normal; use `#0c0c0c` (6.03:1) |

**Decisões:**
- Use `--text-weak` (`#6b6b6b`) para metadados pequenos no claro; não use `--text-faint` (`#888`) para isso.
- No dark, `--text-weak` (`#8f8f8f`) é seguro; `--text-faint` (`#6a6a6a`) só em texto grande/desabilitado.
- O opencode usa `::selection { background: var(--link); color: #fff; }`. No dark, isso dá 3.25:1. **Corrija** para `#0c0c0c` sobre `#4f8bff` (6.03:1), como no token `--selection-fg`.
- Borda de input `#e0e0e0` em `#fbfbfb` tem contraste ~1.2:1; para o contorno do campo atingir 3:1 (non-text contrast), use `#888` (3.43:1). `--border-strong` (`#d2d2d2`) sozinho **não** atinge 3:1; combine com foco de 2px e outro indicador. Não confie só na borda clara.
- Status nunca só por cor: sempre texto (“Normal”, “Degradado”, “Fora”) + barras.

### 8.2 Foco e teclado

- `:focus-visible { outline: 2px solid var(--link); outline-offset: 2px; }` em todo interativo.
- Nunca `outline: none` sem substituto.
- Skip link no topo: “Pular para o catálogo”.
- Ordem de foco: skip → logo → nav → busca → filtros → grid → footer.
- Busca: `/` foca o campo; `Esc` limpa; `Ctrl/Cmd+K` abre a busca (se houver palette).
- Chips usam `<button aria-pressed>`; selects usam `<select>` nativo; accordions usam `<button aria-expanded aria-controls>`.
- Cards: um link principal no título; botão de copiar separado; não aninhe `<a>` dentro de `<a>`.
- Ao filtrar, mantenha o foco no campo e anuncie o resultado via `aria-live="polite"`.

### 8.3 Semântica

- `<html lang="pt-BR">`.
- Um `<h1>` por página; `<h2>` por seção; `<h3>` por card.
- `<nav aria-label="Principal">`, `<main id="conteudo">`, `<section aria-labelledby="...">`.
- Ícones decorativos: `aria-hidden="true"`; ícones com ação: `aria-label`.
- Imagens de capa decorativas: `alt=""`; se a capa carregar informação, `alt` descritivo.
- Badges são texto, não imagem.
- Use `<time datetime>` para “atualizado em”.

### 8.4 Movimento

- `@media (prefers-reduced-motion: no-preference)` envolve animações de entrada; o padrão é estático.
- Com `reduce`: sem `translate`, sem `scale`, sem parallax, sem autoplay; transições de opacidade ≤150ms ou nenhuma.
- Não use `scroll-behavior: smooth` sem respeitar `reduce`.
- Vídeos: `muted`, `playsinline`, `preload="none"`, sem autoplay; no catálogo, prefira capa CSS.

```css
@media (prefers-reduced-motion: reduce) {
  html { scroll-behavior: auto; }
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
  }
  .skill-card:hover .skill-card__media > * { scale: none; }
}
```

### 8.5 Tema

- `color-scheme: light dark` no `:root`.
- `meta name="theme-color"` com `#fbfbfb` (light) e `#0c0c0c` (dark).
- Script inline **antes** do CSS/primeiro paint para ler `localStorage` e setar `data-theme`; evita flash.
- Toggle com nome acessível: “Tema: sistema. Mudar para claro.”; `aria-pressed` se for segmented.
- Persistir a escolha; se “sistema”, ouvir `matchMedia('(prefers-color-scheme: dark)')`.

### 8.6 Formulários e botões de copiar

- `<label>` visível ou `.sr-only` para a busca; `aria-describedby` com a dica.
- `type="search"`, `autocomplete="off"`, `spellcheck="false"`.
- Botão de copiar: 44×44px no mobile, `aria-live="polite"` “Copiado”; fallback se `navigator.clipboard` falhar.
- Não use `title` como única explicação.

---

## 9. Movimento e microinterações

| Interação | Duração | Easing | Efeito |
|---|---|---|---|
| hover de link/nav | 150ms | ease | cor |
| hover de botão | 150ms | ease | fundo + outline |
| active de botão | 160ms | `--ease-out` | `scale(.985)` |
| hover de mídia | 300ms | `--ease-out` | `scale(1.02)` |
| entrada de página | 220ms | `--ease-out` | opacidade + `translateY(6px)` |
| abertura de menu | 200ms | `--ease-out` | opacidade + translate |
| FAQ | 180–220ms | `--ease-out` | altura/opacidade |
| morph de card | 360ms | `--ease-morph` | view transition (opcional) |
| odômetro de stats | 2s | `cubic-bezier(.16,1,.3,1)` | uma vez; desligar no reduce |
| dither de logo | 280ms + 90ms stagger | linear | **não copiar** |

**Regra:** o catálogo precisa de 3 movimentos, no máximo: hover de card, feedback de copiar e abertura de filtros/menu. O resto é estático.

---

## 10. 3 referências que valem copiar

### 10.1 Hero tipográfico do opencode.ai

**O que copiar:** headline mono 400, `clamp(2.25rem, 4.4vw, 4rem)`, `line-height: 1.05`, `letter-spacing: -0.03em`, `max-width: 52rem`; subtítulo 18px em `--text-weak`, `max-width: 34rem`.  
**Por quê:** a hierarquia é toda tipográfica; não depende de ilustração, gradiente ou card. Funciona em qualquer densidade de catálogo e carrega rápido.  
**Como adaptar:** mantenha o hero só com headline + subhead + busca. Não coloque 3 cards de feature antes do grid.

### 10.2 Grade de seção com label na coluna 1

**O que copiar:** `grid-template-columns: repeat(4, minmax(0, 1fr))`, label na coluna 1, conteúdo da 2 à 4, `border-top: 1px`, `margin/padding` de 72px e medida de leitura de ~832px (o hero usa `52rem`).  
**Por quê:** cria ritmo de documentação técnica, separa seções sem caixas e mantém a leitura em uma medida confortável. É o “esqueleto” do site.  
**Como adaptar:** use o mesmo grid para “Como usar”, “MCPs” e “Links”; no mobile, vira uma coluna com `gap: 8px`.

### 10.3 “Pick a starting point” do awesome-claude-skills

**O que copiar:** a tabela de 5 linhas “Your next task → Try this”, logo no topo.  
**Por quê:** o usuário chega com um problema (“extrair tabelas de um PDF”), não com o nome da skill. Isso reduz o tempo até o primeiro valor e é melhor que uma lista alfabética de 133 itens.  
**Como adaptar:** transforme em 5 chips/cards acima do grid: “Extrair tabelas de PDF → pdf”, “Debugar teste que falha → systematic-debugging”, “Feature com testes → test-driven-development”, “Criar DOCX → docx”, “Criar uma skill → skill-creator”. Mantenha a busca logo ao lado.

---

## 11. 3 referências que NÃO valem copiar

### 11.1 Carrossel de produtos com vídeo em hover

**Por que não:** em 4 produtos funciona; em 133 skills, esconde itens, exige swipe e coloca vídeo no caminho crítico. O card 4/5 com vídeo é pesado e o hover não existe no touch.  
**O que fazer:** grid responsivo 4/3/2/1, “carregar mais” e capa CSS por categoria. Se quiser mídia, use um poster estático AVIF/WebP, `loading="lazy"`.

### 11.2 Dither/pixel/scanline/glitch e odômetro

**Por que não:** as animações de logo usam máscaras de 15 níveis, `steps()`, `clip-path` e `will-change`; o odômetro anima 2s com delays por dígito. É caro, distrai e não escala para uma lista.  
**O que fazer:** entrada de 200ms com opacidade + `translateY(6px)`; números estáticos; no máximo um count-up curto, uma vez, desligado no `reduce`.

### 11.3 Footer de 72vh com wordmark gigante

**Por que não:** o footer do opencode em páginas internas ocupa 72vh e coloca um wordmark enorme antes dos links. Em um catálogo com filtros, o usuário quer voltar ao topo e navegar, não atravessar um letreiro.  
**O que fazer:** footer compacto de 4 colunas, 72px de padding, wordmark de 48–96px (não 300px), status e copyright em mono 12px.

---

## 12. Checklist de implementação

- [ ] `tokens.css` com os valores da seção 2.2; `color-scheme: light dark`.
- [ ] Shell: `max-width: 1728px`, sidebar 236px (≥961px), topbar 56px (≤960px), gutter 16, edge 24.
- [ ] Tipografia: Inter no corpo, mono nos títulos/nav/labels/stats; h1 400, `-0.03em`, 1.05.
- [ ] Hero sem imagem, com busca e um link secundário.
- [ ] Seções com label na coluna 1 e conteúdo na 2–4; `border-top: 1px`; 72px de bloco no desktop e 48px em ≤960px.
- [ ] Cards sem raio/sombra; capa 4/5 `#161616`; hover `scale(1.02)` só em ponteiro fino.
- [ ] Botões 36px/44px, raio 0, foco 2px `#3b5cf6`, active `.985`.
- [ ] Busca com debounce, normalização de acentos, URL state e `aria-live`.
- [ ] Grid 4/3/2/1; 24 por página; “carregar mais”; empty state.
- [ ] Badges de tipo, licença, host e “com MCP” (texto + cor).
- [ ] MCPs/agentes/comandos/plugins com seções próprias e dados reais.
- [ ] “Como usar” em 4 passos + bloco de terminal copiável.
- [ ] Footer compacto, status com label, toggle de tema persistido.
- [ ] Contraste: `#6b6b6b` para metadado pequeno no claro; `#8f8f8f` no dark; `#888` só grande.
- [ ] `:focus-visible` em tudo; skip link; `aria-expanded`/`aria-pressed` corretos.
- [ ] `prefers-reduced-motion` desliga transforms, autoplay e smooth scroll.
- [ ] Testar 360, 390, 768, 1024, 1280, 1440, 1600 e 1920.
- [ ] Normalizar categorias do dataset local antes de gerar chips/filtros.
- [ ] Não copiar logo, wordmark ou arquivo de fonte do OpenCode sem licença.

---

## 13. Rastreabilidade dos tokens

| Token do estudo | Origem no CSS do opencode.ai |
|---|---|
| `--bg` | `--grey-1` (`#fbfbfb` / `#0c0c0c`) |
| `--bg-weak` | `--grey-3` (`#f5f5f5` / `#1a1a1a`) |
| `--bg-weaker` | `--grey-4` (`#eee` / `#242424`) |
| `--bg-strong` | `--grey-11` (`#161616` / `#fafafa`) |
| `--text` | `--grey-9` (`#5c5c5c` / `#aeaeae`) |
| `--text-weak` | `--grey-8` (`#6b6b6b` / `#8f8f8f`) |
| `--text-faint` | `--grey-7` (`#888` / `#6a6a6a`) |
| `--border` | `--grey-5` (`#e0e0e0` / `#2e2e2e`) |
| `--border-strong` | `--grey-6` (`#d2d2d2` / `#4b4b4b`) |
| `--link` | `--link` (`#3b5cf6` / `#4f8bff`) |
| `--link-visited` | `--link-visited` (`#6a4fd6` / `#4f8bff`) |
| `--ok` | `--status-ok` (`#239f50` / `#54d483`) |
| `--warn` | `--status-degraded` (`#eb980a` / `#f4b434`) |
| `--danger` | `--status-outage` (`#db2424` / `#ed5a5a`) |
| `--review` | regra `[data-status=review]` (`#da620b` / `#f5993d`) |
| `--card-media` | `--card-media-bg` / `--fixed-dark-raised` (`#161616`) |
| `--shadow-popover` | `--popover-shadow` |
| `--shadow-fan` | `--fan-shadow` |
| `--shadow-fan-lifted` | `--fan-shadow-lifted` |
| `--fs-display` | `clamp(2.25rem, 4.4vw, 4rem)` do hero |
| `--fs-title` | `--fs-title` (17px) |
| `--fs-lead` | `--fs-lead` (18px) |
| `--gutter` | `--gutter` (1rem) |
| `--edge` | `--edge` (1.5rem) |
| `--sidebar` | `--sidebar-width` (14.75rem) |
| `--block` | `--block-space` (4.5rem) |
| `--ease-out` | `--ease-out` (`cubic-bezier(.23,1,.32,1)`) |
| `--ease-morph` | `cubic-bezier(.32,.72,0,1)` do card morph |

### 13.1 O que é exato e o que é proposta

**Exato (extraído):**
- Todos os hex da seção 2.1 e da escala `--grey-*`.
- Font stacks, tamanhos, line-heights, letter-spacing, pesos.
- Espaçamentos `--space-*`, `--gutter`, `--edge`, `--block`, `--page-max`, `--sidebar`.
- Breakpoints 640/641/960/961/1249/1280.
- Raio 3/5/8px (legado) e a regra de raio 0 nos componentes da home.
- Sombras `--popover-shadow`, `--fan-shadow`, `--fan-shadow-lifted`.
- Card 4/5, `#161616`, hover 1.02, active .98, título 17px mono 400, descrição 15px.
- Botão 36px/44px, padding 16px, fonte 14px/500, active .985, foco 2px.
- Durações 150/160/200/300/360/380ms e easings.
- Footer 236px + 72vh (inner), wordmark gigante, nav mono 15px.
- `::selection` com `--link` + `--on-accent` (e o problema de contraste no dark).

**Proposta (não está no opencode):**
- Ordem das seções do catálogo (hero → stats → busca → grid → MCPs → agentes → comandos → plugins → como usar → links → footer).
- Capa tipográfica por categoria em vez de vídeo/imagem.
- Footer compacto de 4 colunas.
- Busca com URL state, chips e empty state.
- Badges de licença/host/tipo.
- Cards de skills com tags e botão de copiar.
- Números de stats do catálogo (133/12/56) e copy em PT-BR.
- `--selection-fg` e `--on-accent` corrigidos no dark (`#0c0c0c` sobre `#4f8bff`).
- `--radius-0` como token explícito (o CSS original usa `border-radius: 0` direto).

**Aproximado / não extraído:**
- Posições pixel-perfect de cada elemento na tela; não houve screenshot.
- Aparência renderizada das fontes OpenMono/Inter em cada SO.
- Licença de redistribuição da fonte OpenMono; verificar antes de usar o woff2.
- Comportamento exato do scroll-driven border da topbar em navegadores sem `animation-timeline`.
- Contagem de skills do awesome (regex: 294 links em tabelas; ~260 nas 12 categorias). Use a contagem do seu dataset como verdade.

---

## 14. Referências

- opencode.ai — home e CSS: `https://opencode.ai/`, `/_build/assets/shell-BViupvPd.css`, `/_build/assets/home-C2pC7g17.css`.
- awesome-claude-skills — `https://github.com/karanb192/awesome-claude-skills`.
- Dataset local — `C:\Users\ramon\Downloads\skills-repo\data\skills-g*.json`.
- WCAG 2.2 — critérios 1.4.3 (contraste), 1.4.11 (non-text), 2.4.7 (foco), 2.4.11 (foco não obscurecido), 2.5.8 (target size), 2.3.3 (motion).
- `prefers-reduced-motion`, `prefers-color-scheme`, `light-dark()` — MDN.

---

**Fim do estudo.** Este arquivo é a única alteração feita nesta pesquisa.
