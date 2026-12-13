---
tags: [tcc, avaliacao, acessibilidade, acc-mobilecheck, radinho]
data: 2026-11-24
status: aplicado
---

# Checklist Acc-MobileCheck aplicado ao Radinho de Pilha

> Atividade 11 do Capítulo 4. Os 47 enunciados são os de BATISTA-2018 (p. 91 e 92), copiados
> sem alteração; o detalhamento de cada item (contexto, exemplo, motivação) está no Apêndice A da
> dissertação, a partir da p. 123. A coluna "Onde olhar" é só um lembrete de onde o item aparece no
> app, e não uma resposta.
>
> **Respostas propostas em 24/11** a partir do código, da inspeção
> e da auditoria, para Igor confirmar. "iPhone" marca os itens
> que só se respondem com o aparelho na mão.

## Como aplicar

- Responda cada item com **S** (sim), **P** (parcialmente), **N** (não) ou **NA** (não se aplica),
  a escala do método.
- Em P ou N, escreva numa frase **onde** aconteceu. Um print ajuda.
- Faça uma passada com o VoiceOver ligado e outra com o texto no maior tamanho.
- Deixe uma partida simulada rodando (Modos, Simular partida ao vivo) para ver a tela de narração
  com lances.
- NA só quando o recurso não existe no app (por exemplo, não há busca). Se o recurso existe e é
  ruim, a resposta é N.

## Compreensão (C)

| Item | Enunciado | Onde olhar | Resposta | Observação |
|---|---|---|---|---|
| C1 | Existe uma descrição textual sucinta para todos os elementos clicáveis? | Botões só com ícone (repetir, ajustes, abas): o que o VoiceOver diz | S | Todos os botões têm rótulo para o VoiceOver, inclusive os só com ícone (Pré-jogo, Resumo). |
| C2 | Existe descrição para todos os elementos não textuais que possibilite leitura por T.A.? | Escudos, ícones dos lances, placar | S | Ícones decorativos e escudos escondidos do leitor de tela; placar lido numa frase só. |
| C3 | São fornecidos rótulos e títulos de seção descritivos em todas as telas da aplicação? | Título de cada tela e das seções de Ajustes | S | Cada tela tem título, e os grupos de Ajustes também (Igor, no iPhone). |
| C4 | As telas com o mesmo tipo de conteúdo possuem o mesmo título? | Narração ao vivo e narração da simulação | S | A narração da simulação usa o mesmo título da narração ao vivo (Igor, no iPhone). |
| C5 | A linguagem utilizada nos elementos textuais é legível e compreensível? | Textos dos ajustes, nomes dos estilos de narrador | S | Português comum, sem jargão técnico. |
| C6 | Existem descrições de fácil acesso para todas as abreviaturas utilizadas? | Siglas de times, "1T", "2T", minutos | P | "45+2'" aparece sem explicação; apelidos dos clubes aparecem na narração (Igor, no iPhone). |
| C7 | O idioma utilizado na aplicação é o mesmo em todo seu conteúdo? | Algum texto em inglês, inclusive na fala | P | Nomes de vozes trazem "Enhanced", que vem do próprio sistema; o resto está em português (Igor, no iPhone). |
| C8 | As mensagens de erro ao usuário são claras? | Sem internet, sem jogo do dia, API fora | P | Dizem o que aconteceu ("Não foi possível continuar acompanhando a partida"), mas não por quê. |
| C9 | É fornecida uma alternativa de correção com as etapas e ações necessárias para o usuário corrigir o erro? | Mesmas mensagens: dizem o que fazer? | P | O dia de jogo oferece "Tentar de novo"; a tela de erro da narração não oferece ação nem instrução. |
| C10 | As mensagens da aplicação são compreensíveis para o usuário? | Avisos falados e escritos durante a partida | S | Avisos falados curtos: "Perdi o contato com os dados da partida. Continuo tentando." |
| C11 | Existe ajuda ou documentação sobre como utilizar a aplicação? | "Aprender os sinais" e explicações dos ajustes | P | "Aprender os sinais" ensina sons e vibrações; não há ajuda sobre os gestos do placar além da dica do VoiceOver. |
| C12 | Na primeira interação do usuário ou com o surgimento de atualização nas funcionalidades, a aplicação oferece instruções básicas de uso? | Primeira abertura do app | N | Não há instruções na primeira abertura. |
| C13 | Quando um usuário invoca uma ação importante, é questionado se ele deseja realmente prosseguir com a ação? | Parar a narração, sair da simulação | NA | O app não tem ação destrutiva; parar a narração pode ser desfeito tocando de novo. |
| C14 | São fornecidas sugestões para o texto inserido em uma busca? | O app tem busca? | NA | Não há busca. |
| C15 | Em resposta à inserção de um texto para busca, o texto é novamente apresentado além do resultado da busca? | O app tem busca? | NA | Não há busca. |
| C16 | Os elementos não-textuais clicáveis da aplicação são compreensíveis para o usuário? | Ícones clicáveis: dá para saber o que fazem sem rótulo? | P | Pré-jogo e Resumo aparecem só como ícone para quem usa a visão residual (inspeção, item 2). |

## Percepção (P)

| Item | Enunciado | Onde olhar | Resposta | Observação |
|---|---|---|---|---|
| P1 | As notificações de atualização são perceptíveis? | Chegada de lance novo: voz, som, vibração | S | Lance novo chega por voz, som e vibração. |
| P2 | As mensagens da aplicação são perceptíveis ao usuário? | Avisos de conexão e de estado da partida | P | A queda de conexão é falada, mas P1 achou que o app tinha travado (questionário, R2). |
| P3 | Os elementos ficam perceptíveis em diferentes orientações de tela do aparelho móvel? | Girar o iPhone (destravar a rotação) | N | Na horizontal a lista de lances some; voz, sons e vibrações continuam (Igor, no iPhone). |
| P4 | Quando todos os elementos a serem exibidos não cabem na tela da aplicação, é perceptível ao usuário que existem outros elementos a serem exibidos? | Lista de lances, Ajustes com texto grande | S | Com texto grande, dá para perceber que há mais conteúdo abaixo (Igor, no iPhone). |
| P5 | O contraste entre as cores do plano de fundo com elementos textuais e não textuais possibilita a percepção e visualização desses elementos? | Tela de narração: campeonato, situação, "Narrar ao vivo" | P | Contraste falhou na tela de narração: campeonato, situação da partida e "Narrar ao vivo" (auditoria, A1 a A4). |
| P6 | O tamanho da fonte dos elementos textuais e o tamanho dos elementos não textuais possibilitam a percepção e visualização desses elementos? | Placar, lista de lances, ícones | P | Texto cortado na narração nos tamanhos maiores (auditoria, A5 e A6). |
| P7 | A aplicação fornece alternativas acessíveis para elementos não textuais? | Sons e vibrações têm equivalente em texto ou fala? | S | Sons e vibrações sempre acompanham a fala; elementos visuais têm rótulo. |
| P8 | Existe feedback visual ao usuário quando um elemento clicável é selecionado? | Tocar nos botões | S | Botões do sistema escurecem ao toque. |
| P9 | Existe feedback tátil ou sonoro ao usuário quando um elemento clicável é selecionado? | Tocar nos botões | P | Sem vibração ao tocar nos botões; o som de toque só existe com VoiceOver. |
| P10 | É informado ao usuário o número de itens selecionados no momento atual? | Há seleção múltipla no app? | NA | Não há seleção de vários itens. |
| P11 | O usuário é avisado quando o áudio da inserção por voz não é compreendido? | Há comando de voz no app? | NA | Não há entrada por voz. |
| P12 | É fornecido feedback perceptível da existência de sugestões de busca ao usuário durante a utilização T.A.? | O app tem busca? | NA | Não há busca. |

## Adaptação (A)

| Item | Enunciado | Onde olhar | Resposta | Observação |
|---|---|---|---|---|
| A1 | É possível a personalização das funcionalidades para acesso mais rápido? | Ajustes: o que dá para ligar, desligar, encurtar | P | Ajustes de narrador, voz, velocidade, sons, vibrações e tamanho do texto; não há atalhos. |
| A2 | É possível alterar tamanho e fonte dos elementos textuais da interface? | Texto no maior tamanho e Bold Text do iPhone | P | Segue o Dynamic Type e tem ajuste próprio, mas "Máximo" pode reduzir o texto de quem já usa o maior tamanho do sistema (inspeção, item 5). |
| A3 | A aplicação suporta ambas as orientações? | Girar o iPhone | P | A tela gira, mas na horizontal a lista de lances some (Igor, no iPhone). |
| A4 | O design dos elementos se ajusta aos diferentes tamanhos de tela do aparelho móvel? | Texto grande; outro iPhone, se tiver | P | Texto cortado e placar empilhado nos tamanhos maiores (auditoria, A4 e A5). |

## Operação (O)

| Item | Enunciado | Onde olhar | Resposta | Observação |
|---|---|---|---|---|
| O1 | A aplicação permite realizar atividades básicas utilizando interação por Gestos? | Gestos na tela de narração, com e sem VoiceOver | S | Toque, toque duplo e deslizes no placar, com ações equivalentes no VoiceOver. |
| O2 | A reprodução de sons ocorre somente quando configurada pelo usuário? | Sons e voz começam sozinhos? | P | Sons e vibrações podem ser desligados; a voz começa sozinha no apito inicial se o usuário estiver no dia de jogo, o que é o comportamento pedido. |
| O3 | O usuário pode sair do aplicação e retornar do ponto onde parou? | Sair durante a narração e voltar | N | Ao sair, a narração para; ao voltar, a lista continua crescendo mas o narrador não fala mais (Igor, no iPhone). |
| O4 | O usuário pode cancelar uma ação (um processamento) em progresso? | Parar a narração, sair da simulação | S | "Parar" interrompe a narração. |
| O5 | O usuário pode desfazer uma ação? | Desfazer um ajuste, retomar a narração | S | Ajustes podem ser revertidos; a narração pode ser retomada. |
| O6 | É possível fazer alterações importantes, como modificação das configurações da aplicação, via comando de voz? | Siri, Atalhos, Controle por Voz | N | Não há comando de voz, Siri nem Atalhos. |
| O7 | Existe feedback visual ao usuário acerca do status atual da tarefa? | Tela mostra que está narrando, carregando, sem conexão | S | Botão muda para "Parar", selo AO VIVO, indicador de carregamento. |
| O8 | Existe feedback tátil ou sonoro ao usuário acerca do status atual da tarefa? | Mesmos estados, sem olhar a tela | P | Há fala ao começar; ao parar, a voz só é interrompida, sem som nem aviso (Igor, no iPhone). |
| O9 | A ajuda é de fácil acesso? | Quantos toques até "Aprender os sinais" | S | Dois toques e cerca de dois deslizes para rolar até "Aprender os sinais" (Igor, no iPhone). |
| O10 | A troca de idioma é de fácil acesso? | O app tem outro idioma? | NA | O app só existe em português. |
| O11 | É possibilitada a utilização de todas as funcionalidades da aplicação por T.A.? | Fazer tudo só com VoiceOver | P | Tudo tem rótulo e ações, mas a voz do app e o VoiceOver falam ao mesmo tempo (inspeção, item 1). |
| O12 | É possibilitado o preenchimento dos campos de inserção pelo usuário com entradas de voz? | O app tem campo de texto? | NA | Não há campo de texto. |
| O13 | A área clicável de todos os elementos clicáveis ocupa toda e apenas a extensão dos mesmos? | Botões pequenos, linhas da lista de lances | P | Uma linha da lista de lances teve área de toque pequena (auditoria, A9). |
| O14 | A aplicação possui a função de busca por voz? | O app tem busca? | NA | Não há busca. |
| O15 | As funcionalidades mais comumente utilizadas estão disponibilizadas para acesso mais rápido? | Narrar e repetir lance logo na primeira tela | S | Narrar e Resumo ficam na primeira tela da partida. |
