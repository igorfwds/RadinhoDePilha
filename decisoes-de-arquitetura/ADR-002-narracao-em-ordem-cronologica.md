---
tags: [tcc, desenvolvimento, ios, arquitetura, adr, radinho, narracao]
status: Decidido
data_decisao: 2026-09-16
---

# ADR-002: Narração em Ordem Cronológica

> Registra uma hipótese de projeto que **não sobreviveu ao teste de escuta**. O objetivo
> específico OE1 compromete uma fila de prioridade; esta decisão redefine o papel dela.

---

## Contexto

O desenho original ordenava a fala por importância: um gol (`critical`) era enunciado antes de uma
substituição (`normal`) quando ambos estavam na fila. A intuição era razoável: se o canal é único e
serial, o que mais importa deve chegar primeiro.

A escuta refutou a hipótese duas vezes.

Na primeira, ao iniciar a narração, a partida inteira era enfileirada de uma vez e ordenada por
prioridade. O ouvinte ouvia todos os gols primeiro e "Começa o jogo" por último. Como cada oração
carrega o placar corrente, a sequência anunciava 2 a 1 e em seguida 0 a 1. Para quem não vê a
tela, isso é desinformação sem meio de verificação.

A correção inicial manteve a prioridade dentro de cada ciclo de consulta, supondo que eventos
chegados juntos deveriam sair por importância. A escuta seguinte mostrou o mesmo defeito em escala
menor: o placar voltava a parecer retroceder.

---

## Decisão

**A fila de fala é estritamente cronológica para eventos de partida.** A prioridade não reordena a
linha do tempo.

A prioridade permanece com duas funções, para as quais é de fato adequada: decidir o que pode ser
descartado quando a fila transborda, e distinguir o que o ouvinte pediu (que sempre interrompe) do
que a partida produziu (que nunca interrompe outro evento).

Ao retomar depois de uma interrupção, apenas o evento mais recente da fila é mantido: o ouvinte
quer saber onde o jogo está, não um resumo dos segundos que perdeu.

---

## Alternativas Consideradas

- **Prioridade global** (desenho original): refutada pela escuta; faz o placar retroceder.
- **Prioridade só dentro do ciclo de consulta**: refutada pela escuta; mesmo defeito, menor escala.
- **Cronológica, com prioridade para descarte e interrupção** (escolhida).

---

## Consequências

- **Positivas:** a narração é uma narrativa, e o placar nunca retrocede. A distinção entre pedido do
  ouvinte e evento da partida tornou os controles responsivos.
- **Negativas:** um gol chegado logo após uma substituição espera o fim da frase anterior.
- **Para o TCC:** a fila de prioridade prometida no OE1 existe, testada, mas com função diferente
  da prevista. A mudança é resultado de pesquisa, e a razão dela é o argumento a apresentar à
  banca: a verificação automatizada aprovava o comportamento incorreto; apenas a escuta o revelou.
