# Exemplo: comparação de hospedagem

Pergunta real: *"e o netlify e o bronxy host e o render, me diz deles resumo direto e curto, dizendo todos os aspetos em forma de catalogo e o qual compensa"*

---

# Catálogo

## Netlify

| | |
|---|---|
| **O que é** | hospedagem estática + funções JS |
| **Grátis** | 300 créditos/mês (conta nova, desde set/2025) |
| **Limite real** | ~15 GB de tráfego **ou** 20 publicações — os dois saem do mesmo bolo |
| **Roda Python?** | ❌ (só JS) |
| **Pago** | US$ 9/mês |
| **Bom** | arrasta e solta, domínio + SSL grátis, preview de cada versão |
| **Ruim** | **estourou os 300 créditos = seu site PAUSA** até o mês seguinte |

## Bronxys Host

| | |
|---|---|
| **O que é** | hospedagem brasileira paga (`bronxyshost.com`) |
| **Grátis** | ❌ **não existe** |
| **Preço** | R$ 14,99 a R$ 63,50/mês |
| **Entrega** | 1–5 núcleos, 1–5 GB RAM, 1–5 GB disco |
| **Roda Python?** | ✅ (é VPS) |
| **Bom** | suporte em português, paga em real |
| **Ruim** | empresa pequena, sem SLA publicado, e **1 GB de disco é pouco** |

## Render

| | |
|---|---|
| **O que é** | plataforma de aplicação (PaaS) |
| **Grátis** | site estático com 100 GB/mês · **API 512 MB RAM** |
| **Limite real** | a API **dorme após 15 min** — acorda em 30–60 s |
| **Roda Python?** | ✅ **sim, o melhor dos três** |
| **Pago** | US$ 7/mês (aí não dorme) |
| **Bom** | deploy direto do GitHub, Python/FastAPI/Flask funcionando |
| **Ruim** | cold start estraga app na Play Store |

---

# Qual compensa

| Seu caso | Escolha |
|---|---|
| **Site/PWA estático** | **Netlify** serve — mas **Cloudflare é melhor** (tráfego ilimitado vs ~15 GB) |
| **API em Python** | **Render** — é o único grátis decente |
| **Python sempre acordado** | Render pago (US$ 7) ou Cloud Run |
| **Bronxys** | **não compensa** |

## Por que Bronxys não compensa

Você paga R$ 15 e leva **1 GB de RAM e 1 GB de disco** — menos que o grátis do Render e muito menos que a Oracle (24 GB grátis). É hospedagem de bot/game server, não de app. Para site, é caro pelo que entrega.

---

# Veredito curto

```
Netlify   → bom, mas perdeu o grátis generoso. Use Cloudflare no lugar.
Render    → o único que roda Python de graça. Dorme, mas funciona.
Bronxys   → paga e leva pouco. Só se precisar de suporte em português.
```

**Combinação recomendada:** site no **GitHub Pages** (grátis, nunca dorme) + Python no **Render** (grátis, dorme só a API).

---

## O que faz este exemplo funcionar

1. Cada item tem a mesma ficha — dá pra comparar na vertical
2. "Ruim" preenchido em todos, inclusive nos que foram elogiados
3. O veredito aparece **duas vezes**: no julgamento e no bloco final
4. A recomendação final é uma combinação, não uma escolha solta
5. Zero adjetivo de marketing
