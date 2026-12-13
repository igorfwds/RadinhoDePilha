# Como executar o Radinho de Pilha

## Requisitos

- Um Mac com Xcode que tenha o SDK do iOS 26 ou mais recente. O alvo mínimo do projeto é o iOS 26.0.
- Um simulador de iPhone ou um iPhone com iOS 26 ou mais recente.

## Primeira execução, sem chave de API

1. Clone o repositório e abra `app/RadinhoDePilha.xcodeproj` no Xcode.
2. Escolha o esquema `RadinhoDePilha` e um simulador de iPhone.
3. Rode com Product > Run (Cmd+R).

Sem credencial configurada, o aplicativo não consulta nenhum fornecedor e usa uma partida gravada, Náutico 3x3 Operário. Para ouvir a narração:

1. Abra a aba **Modos**.
2. Toque em **Simular partida ao vivo**, depois em **Começar a simulação**.

A partida gravada é liberada aos poucos, como se estivesse acontecendo agora, e a narração começa na tela de narração.

## Rodar num iPhone

Em Signing & Capabilities, troque o Team pelo seu e, se o Xcode pedir, o Bundle Identifier por um seu. O resto é igual ao simulador.

## Dados ao vivo, com chave de API

O aplicativo aceita dois fornecedores. Com as duas chaves preenchidas, ele usa a Sportmonks.

1. Dentro de `app/`, copie o modelo de credenciais:

   ```
   cd app
   cp Config/Secrets.example.xcconfig Config/Secrets.xcconfig
   ```

2. Preencha em `Config/Secrets.xcconfig` uma das chaves:
   - `SPORTMONKS_TOKEN`, obtido em https://my.sportmonks.com
   - `API_FOOTBALL_KEY`, obtida em https://dashboard.api-football.com (a chave da API-Sports, não a da RapidAPI)
3. Rode de novo. Na aba **Modos**, a opção **Ao vivo de verdade** procura uma partida do Náutico pela Série B acontecendo agora.

O arquivo `Secrets.xcconfig` está no `.gitignore` e nunca deve ser versionado.

## Rodar os testes

No Xcode, Product > Test (Cmd+U) roda os testes de unidade e os de interface. Os testes de unidade usam respostas reais gravadas dos fornecedores, em `app/RadinhoDePilhaTests/Fixtures`, e não precisam de rede nem de chave.

Pela linha de comando, dentro de `app/`, troque o nome do simulador por um que exista no seu Mac:

```
xcodebuild test -project RadinhoDePilha.xcodeproj -scheme RadinhoDePilha \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -only-testing:RadinhoDePilhaTests
```

Os testes de acessibilidade estão explicados em [`../testes-de-acessibilidade/`](../testes-de-acessibilidade/).
