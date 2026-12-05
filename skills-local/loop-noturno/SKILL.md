---
name: loop-noturno
description: Trabalho autonomo em loop com fila de tarefas e subagentes em background, para o Ramon dormir e o agente continuar produzindo. Use sempre que o pedido for "trabalha em loop", "fica trabalhando ate eu acordar", "nao para", "continua sozinho", "modo noturno", "vai trabalhando e procurando mais coisas pra fazer", ou quando a tarefa for longa e o usuario disser que vai sair/dormir. Tambem use quando o usuario perguntar como deixar o agente trabalhando sozinho.
---

# Loop noturno

Objetivo: manter o trabalho andando por horas sem o usuario presente, sem inventar progresso e sem travar quando a cota do modelo estoura.

## Como o loop funciona de verdade (entenda antes de prometer)

O agente nao tem relogio proprio. Cada turno termina e ele so e acordado quando:

- um subagente em background termina (com sucesso ou erro);
- um comando de shell em background termina;
- o usuario manda mensagem.

Logo, o loop e uma **corrente de jobs em background**: nunca termine um turno sem pelo menos um job rodando. Quando a notificacao chega, processe o resultado, marque a fila, commite e dispare o proximo job. Se a fila esvaziar, encerre com relatorio — nao fique girando sem trabalho real.

Deixe isso claro para o usuario em uma frase curta quando ele perguntar se "e possivel". Nao prometa vigilia que nao existe; prometa a corrente.

## Passo 1 — abrir a fila

Crie (ou atualize) um arquivo de fila no projeto, versionado se o projeto for git:

```
FILA-NOITE.md
```

Formato:

```markdown
# Fila da noite — <data>

## Em andamento
- [ ] #12 Mapear repos X (subagente ses_..., iniciado 02:40)

## Proximas
- [ ] #13 Corrigir CI
- [ ] #14 Escrever modulo Y

## Feitas
- [x] #11 Corrigir bug Z — commit abc1234
```

Regras da fila:

- Uma tarefa por linha, com numero, verbo no infinitivo e alvo concreto.
- Sempre que concluir: mover para "Feitas" com commit/evidencia.
- Sempre que descobrir trabalho novo: acrescentar em "Proximas" (isso e o que mantem o loop vivo de madrugada).
- Tarefas que dependem de decisao do usuario vao para uma secao `## Precisa do Ramon` e NAO travam o resto.

## Passo 2 — disparar em paralelo

- Dispare de 2 a 6 subagentes independentes ao mesmo tempo (uma frente por area: codigo, pesquisa, CI, docs).
- Cada subagente recebe: caminho absoluto do projeto, objetivo unico, o que NAO tocar, onde gravar o resultado e limite de linhas.
- Nunca dois subagentes no mesmo arquivo.
- Prefira frentes que terminam sozinhas (mapear, pesquisar, corrigir um arquivo) a frentes abertas ("melhore o projeto").
- Enquanto um roda, o agente principal trabalha em algo que nao colide.

## Passo 3 — sobreviver a cota e a restart

- Se um subagente morrer por limite de cota, rate limit, rede ou timeout: reenvie o mesmo trabalho ao mesmo `sessionID` (ou abra um novo), **sem esperar o usuario**. Ate 20 tentativas por frente.
- Enquanto tenta de novo, siga em outra frente.
- Se 20 falharem: quebre a tarefa em pedacos menores e recomece o ciclo com subagentes novos.
- Se o servidor reiniciar: releia `FILA-NOITE.md` e `git log`, confirme o que esta no disco, e retome do primeiro item nao concluido. Nao refaca o que ja esta commitado.
- Nunca marque como feito o que nao tem evidencia (arquivo no disco, commit, build verde, HTTP 200).

## Passo 4 — ritmo de entrega

A cada tarefa concluida:

1. Verifique (compilar, rodar teste, `curl` no endpoint, ler o arquivo final).
2. Commite com mensagem em portugues, escopo curto.
3. `git push` (limpar proxy e recarregar PATH antes).
4. Atualize a fila.
5. Dispare o proximo job.

Commits pequenos e frequentes: se a noite for interrompida, o que ja subiu esta salvo.

## Passo 5 — quando a fila esvaziar

Nao pare no primeiro "acabou". Amplie nesta ordem:

1. **Divida com o usuario**: o que ele pediu e ficou pela metade?
2. **Qualidade**: build quebrado, warning relevante, teste faltando, README desatualizado, link morto.
3. **Cobertura**: novas extensoes/provedores/fontes para o mesmo projeto; funcionalidades que o app ainda nao tem.
4. **Robustez**: retry, cache, timeout, tratamento de erro, dedupe.

Para cada ideia nova, entre na fila com criterio de aceite claro. Se a ideia depender de gosto do usuario (nome, visual, escopo grande), va para `## Precisa do Ramon`.

So encerre quando: fila vazia, nenhuma ideia de valor restante, e tudo verificado. Entao escreva o relatorio final.

## Relatorio final (quando o usuario voltar)

- O que foi feito, por commit.
- O que falhou e por que (com numero de tentativas).
- O que ficou em `## Precisa do Ramon`.
- Estado atual: build/CI, links, proximo passo.

## Anti-padroes

- Dormir/pollar em vez de disparar trabalho.
- Terminar o turno sem job em background (o loop morre ali).
- Declarar "pronto" sem build/teste/HTTP.
- Abrir subagente para tarefa que o agente principal resolve em um comando.
- Refazer trabalho que ja esta no git.
- Inventar resultado de ferramenta que nao rodou.
