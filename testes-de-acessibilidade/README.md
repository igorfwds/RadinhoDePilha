# Testes de acessibilidade

A acessibilidade do aplicativo foi verificada de três formas no TCC: uma auditoria automatizada com o Accessibility Inspector, o checklist Acc-MobileCheck e a avaliação com usuários (em [`../avaliacao-com-usuarios/`](../avaliacao-com-usuarios/)). Esta pasta explica como repetir as duas primeiras e guarda os resultados.

## 1. Auditoria automatizada, em todas as configurações de acessibilidade

O teste de interface `AccessibilitySettingsMatrixUITests` (em `app/RadinhoDePilhaUITests/`) faz sozinho o que seria feito à mão no Accessibility Inspector:

- liga e desliga, pelo app Ajustes do aparelho, seis configurações: padrão; texto no maior tamanho; Aumentar Contraste; Reduzir Transparência; Texto em Negrito; e as quatro juntas;
- em cada configuração, abre o aplicativo, percorre as telas e chama a auditoria do Accessibility Inspector (`performAccessibilityAudit`);
- registra cada achado no log, sem falhar o teste, e no fim devolve o aparelho às configurações padrão.

### Antes de rodar

- O teste procura os textos do app Ajustes **em inglês**. O aparelho ou simulador precisa estar com o idioma em inglês; o aplicativo continua em português.
- Ative o Não Perturbe no aparelho: uma notificação sobre a tela atrapalha a medição de contraste.
- No TCC, o teste rodou num iPhone. Num simulador, o caminho pelo app Ajustes pode ser diferente.

### Como rodar

No Xcode, abra `AccessibilitySettingsMatrixUITests.swift` e clique no losango ao lado do nome da classe. Pela linha de comando, dentro de `app/`, com o nome do seu aparelho ou simulador:

```
xcodebuild test -project RadinhoDePilha.xcodeproj -scheme RadinhoDePilha \
  -destination 'platform=iOS,name=<nome do iPhone>' \
  -only-testing:RadinhoDePilhaUITests/AccessibilitySettingsMatrixUITests \
  TEST_RUNNER_APPEARANCE=light | tee auditoria-claro.log

grep '^AUDIT' auditoria-claro.log
```

Troque `light` por `dark` para medir o modo escuro: as cores, e portanto o contraste, mudam entre os dois.

Cada achado sai numa linha `AUDIT|<configuração>|<tela>|<tipo>|<elemento>|<descrição>`.

### Resultados do TCC

Em [`resultados/`](resultados/):

- `auditoria-acessibilidade-2026-11-24.txt`: a primeira rodada, a que o TCC analisa.
- `auditoria-rodada2-*.txt` e `auditoria-rodada3-*.txt`: as rodadas depois das correções, no modo claro e no escuro.
- `auditoria-accessibility-inspector.md`: a análise da primeira rodada, com os achados por elemento e a severidade de cada um.

## 2. Checklist Acc-MobileCheck

O Acc-MobileCheck (Batista, 2018) é um checklist de 47 itens para avaliar a acessibilidade de aplicativos móveis. Para aplicar:

- responda cada item com S (sim), P (parcialmente), N (não) ou NA (não se aplica);
- em P ou N, anote onde aconteceu;
- faça uma passada com o VoiceOver ligado e outra com o texto no maior tamanho;
- deixe uma partida simulada rodando (aba **Modos**, **Simular partida ao vivo**) para ver a tela de narração com lances.

As respostas dadas no TCC estão em [`resultados/checklist-acc-mobilecheck.md`](resultados/checklist-acc-mobilecheck.md).

## 3. Testes de unidade ligados à acessibilidade

Alguns testes de unidade cobrem comportamentos de acessibilidade, como as camadas de informação do placar (`ProgressiveDisclosureTests`), a fala (`SpeechTests`) e os sinais sonoros e táteis (`SignalTests`). Eles rodam com os outros testes de unidade; veja [`../como-executar/`](../como-executar/).
