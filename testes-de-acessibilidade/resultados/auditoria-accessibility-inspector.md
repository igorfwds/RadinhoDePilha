---
tags: [tcc, avaliacao, acessibilidade, accessibility-inspector, radinho]
data: 2026-11-24
versao_analisada: "feat/sinais-e-revelacao-progressiva, commit 71d3704; teste na branch test/auditoria-acessibilidade, commit 4b840a6"
status: registro
---

# Auditoria automatizada com o Accessibility Inspector

> Atividade 10 do Capítulo 4. Executada em 24/11/2026 no iPhone do pesquisador (iOS 27.2, em
> inglês; aplicativo em português), com Xcode 27.2, pelo teste de interface
> `AccessibilitySettingsMatrixUITests`. O teste chama as mesmas auditorias do Accessibility Inspector
> (`performAccessibilityAudit`) e registra todos os achados sem corrigir nada. Resultados brutos:
> `docs/avaliacao/auditoria-acessibilidade-2026-11-24.txt` no repositório do app.

---

## Como foi feita

- **Seis telas**, na ordem de uso: dia de jogo, Ajustes, Aprender os sinais, Modos de teste,
  Simulação (preparo) e Narração com a partida simulada (gravação de Náutico x Operário,
  oito segundos depois do início).
- **Seis configurações do iPhone**, ligadas e desligadas pelo próprio teste no app Ajustes, cada
  uma partindo do padrão: padrão; texto no maior tamanho de acessibilidade; Increase Contrast;
  Reduce Transparency; Bold Text; e as quatro juntas. No fim, o aparelho volta ao padrão.
- **Não Perturbe ligado.** Uma rodada manual anterior foi descartada porque uma notificação cobriu
  o placar no momento da medição de contraste.
- **Tipos de auditoria que apareceram:** contraste, texto cortado nos tamanhos maiores, suporte
  parcial ao Dynamic Type e área de toque. A ferramenta distingue "contraste falhou" de "contraste
  quase passou" (passaria com fonte maior).

## Resultado por configuração

| Configuração | Contraste falhou | Contraste quase passou | Texto cortado | Dynamic Type parcial | Total |
|---|---|---|---|---|---|
| Padrão | 11 | 28 | 4 | 2 | 45 |
| Texto no maior tamanho | 5 | 0 | 3 | 0 | 8 |
| Increase Contrast | 8 | 12 | 4 | 2 | 26 |
| Reduce Transparency | 8 | 29 | 4 | 2 | 43 |
| Bold Text | 7 | 30 | 5 | 2 | 44 |
| As quatro juntas | 3 | 0 | 4 | 0 | 7 |

**Cuidado ao comparar os totais:** a auditoria examina só o que está na tela. Com o texto no maior
tamanho, cabe bem menos conteúdo em cada tela, e por isso os totais dessas duas linhas caem.

## Achados por elemento

| # | Severidade | Tela | Elemento | Achado | Configurações |
|---|---|---|---|---|---|
| A1 | Média | Narração | "Narrar ao vivo" (botão principal) | Contraste falhou | Padrão, Increase Contrast |
| A2 | Média | Narração | Nome do campeonato | Contraste falhou | Padrão, texto maior, Bold Text; quase passou com Reduce Transparency; passou com Increase Contrast |
| A3 | Média | Narração | Situação da partida ("Primeiro tempo, 0 minutos") | Contraste falhou | Padrão, texto maior, Bold Text; quase passou com Reduce Transparency; passou com Increase Contrast |
| A4 | Média | Narração | Número do placar | Contraste falhou | Só no texto maior, quando o placar aparece empilhado |
| A5 | Média | Narração | Campeonato, situação, "Narrar ao vivo" e, com Bold Text, o nome do visitante | Texto pode ser cortado nos tamanhos maiores | Todas |
| A6 | Baixa | Simulação | "Começar a simulação" | Texto cortado e Dynamic Type parcial | Todas, menos texto maior e as quatro juntas |
| A7 | Baixa | Ajustes | Descrição dos estilos de narrador | Dynamic Type parcial; contraste quase passou | Todas, menos texto maior e as quatro juntas |
| A8 | Baixa | Ajustes, Aprender os sinais, Modos | Textos sem rótulo (cabeçalhos e rodapés das listas) | Contraste falhou ou quase passou | Todas; são os textos secundários das listas do sistema |
| A9 | Baixa | Narração | Linha de lance "Começa o primeiro tempo." | Área de toque pequena | Só nas rodadas manuais; não se repetiu na matriz |

Severidade pela escala definida para o trabalho: alta (pode impedir a tarefa), média (dificulta),
baixa (não afeta a tarefa, mas contraria a diretriz). Nada foi classificado como alto: nenhum achado
impede começar a narração, ouvir o placar ou mudar os ajustes.

## Leitura

- **O contraste da tela de narração é o principal problema**, justamente na tela mais usada e nos
  textos que dizem o estado da partida. Confirma o item 6 da
  inspeção do código (textos secundários sobre vidro).
- **A adaptação ao Increase Contrast funciona em parte:** o campeonato e a situação da partida
  passam, porque o app troca o vidro por uma superfície opaca. O botão "Narrar ao vivo" continua
  falhando.
- **Reduce Transparency melhora pouco:** os mesmos textos passam de "falhou" para "quase passou".
- **Os textos cortados na narração aparecem em todas as configurações**, e o placar empilhado tem
  contraste insuficiente no maior tamanho. Confirma os itens 3 e 4 da inspeção, sobre layout nos
  tamanhos grandes.
- **A tela de dia de jogo não teve nenhum achado** em nenhuma configuração.
- **A8 é em boa parte do sistema:** são cabeçalhos e rodapés de listas padrão do iOS, cujas cores o
  app não define. Registrar sem atribuir ao app.

## Limitações

- A auditoria examina só o que está visível na tela no momento, e não a tela inteira com rolagem.
- Não avalia a experiência com VoiceOver, a fala do app nem as vibrações.
- O achado A9 variou entre execuções, provavelmente pelo momento exato em que a lista foi medida.
- Uma única versão do app, sem correções, e um único aparelho.
