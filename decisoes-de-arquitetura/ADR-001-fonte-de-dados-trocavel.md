---
tags: [tcc, desenvolvimento, ios, arquitetura, adr, radinho]
status: Decidido
data_decisao: 2026-08-19
---

# ADR-001: Fonte de Dados Trocável

> **ADR (Architecture Decision Record)** da camada de dados do app Radinho de Pilha.

---

## Contexto

O app depende de uma fonte externa de dados de partidas. A escolha registrada em
Stack Tecnica é a API-Football (RapidAPI), justificada pela cobertura da Série B
brasileira e pelo plano gratuito de cem requisições diárias, suficiente para o escopo
do TCC.

Essa escolha, porém, carrega três riscos de prazo longo. O plano gratuito pode se tornar
insuficiente na fase de avaliação com usuários, que exige sessões de partida completas.
Existe alternativa concorrente já comparada (TheSports, ver `Comparacao-APIs.html` na pasta
do projeto). E, sobretudo, a contribuição central do trabalho é a camada de tradução
semântica, não a integração com um fornecedor específico: se o app só funciona com a
API-Football, a generalidade da contribuição fica frágil diante da banca.

O risco técnico concreto é o acoplamento por vazamento de modelo. Quando o tipo decodificado
do JSON é usado diretamente como modelo de domínio, os nomes de campo do fornecedor se
espalham pelas telas, pelos ViewModels e pelo motor de narração. Trocar de fornecedor passa
a significar reescrever o app.

---

## Decisão

**Separar em três camadas: domínio puro, contrato de acesso e adaptador por provedor.**

O domínio (`Match`, `MatchEvent`, `Team`, `League`) é modelado segundo os conceitos do app,
sem conformidade com `Codable` e sem nome de campo herdado de fornecedor. O contrato é um
protocolo (`MatchDataProvider`) que declara as operações necessárias sem revelar a origem
dos dados. O adaptador é o conjunto de DTOs `Codable` que espelham o JSON de um fornecedor
específico, acompanhado do código de mapeamento para o domínio.

Os DTOs são a única parte do sistema que conhece a existência da API-Football.

---

## Alternativas Consideradas

### Opção A: modelos de domínio conformes a `Codable`

Um único conjunto de tipos que serve simultaneamente para decodificar o JSON e alimentar as
telas, com `CodingKeys` mapeando os nomes do fornecedor.

- **Prós:** menos tipos, menos código de mapeamento, mais rápido de escrever
- **Contras:**
  - A estrutura do domínio passa a ser ditada pelo formato do fornecedor, incluindo
    aninhamentos e campos opcionais que só existem por razões da API
  - Troca de fornecedor exige alterar os mesmos tipos que as telas e o `NarrationEngine`
    consomem, propagando mudança por todo o app
  - Testar o `NarrationEngine` exige construir objetos com forma de JSON, não com forma de
    partida de futebol, o que prejudica a legibilidade dos testes

**Veredito:** economiza horas agora e cobra semanas depois. Incompatível com o objetivo de
sustentar a independência da camada de tradução semântica.

### Opção B: protocolo genérico com tipos associados por provedor

Um protocolo com `associatedtype` para os tipos de resposta, deixando cada provedor expor
seus próprios modelos.

- **Prós:** flexível, evita mapeamento em alguns casos
- **Contras:**
  - Genéricos com tipos associados contaminam as assinaturas de quem consome o protocolo,
    obrigando ViewModels a também serem genéricos
  - O ganho é ilusório: o consumidor ainda precisa de um tipo concreto comum para exibir
    dados, então o mapeamento reaparece disfarçado
  - Complexidade desproporcional para um app com um único provedor ativo

**Veredito:** abstração pela abstração. Custo de compreensão alto sem benefício real.

### Opção C: domínio puro + protocolo + adaptador (ESCOLHIDA)

- **Prós:**
  - Trocar de fornecedor significa escrever um novo adaptador e alterar uma linha de
    composição, sem tocar em domínio, motor de narração, telas ou testes
  - Permite um provedor de fixtures que lê JSON de arquivo, o que torna os testes
    determinísticos e o desenvolvimento independente de rede e de cota de requisições
  - O `NarrationEngine` passa a ser testável com partidas construídas à mão, expressas em
    vocabulário de futebol
  - Sustenta na defesa a afirmação de que a tradução semântica é independente da fonte
- **Contras:**
  - Código de mapeamento a escrever e manter
  - Dois conjuntos de tipos para conceitos próximos, o que exige disciplina para não
    deixar o domínio virar cópia do DTO

---

## Arquitetura Proposta

```
RadinhoDePilha/
├── Domain/                          ← conceitos do app, sem Codable
│   ├── Team.swift
│   ├── League.swift
│   ├── Match.swift
│   └── MatchEvent.swift
│
├── DataAccess/
│   ├── MatchDataProvider.swift      ← o contrato
│   │
│   ├── APIFootball/                 ← adaptador do fornecedor atual
│   │   ├── APIFootballProvider.swift
│   │   ├── DTO/                     ← espelham o JSON, únicos que conhecem a API
│   │   └── Mapping/                 ← DTO → Domain
│   │
│   └── Fixtures/                    ← adaptador de arquivos locais
│       ├── FixtureMatchDataProvider.swift
│       └── Resources/*.json         ← respostas reais salvas
│
├── Narration/
│   ├── NarrationEngine.swift        ← consome apenas Domain
│   ├── SpeechService.swift
│   └── HapticsService.swift
│
└── Presentation/
    ├── ViewModels/                  ← recebem MatchDataProvider por injeção
    └── Views/
```

A regra de dependência é unidirecional: `Presentation` e `Narration` dependem de `Domain`;
`DataAccess` depende de `Domain`; `Domain` não depende de ninguém.

---

## Plano de Execução

1. Modelar o domínio (`Team`, `League`, `Match`, `MatchEvent`)
2. Declarar `MatchDataProvider`
3. Capturar respostas reais da API-Football e salvar como fixtures
4. Implementar `FixtureMatchDataProvider`
5. Escrever os DTOs e o mapeamento a partir das fixtures capturadas
6. Implementar `APIFootballProvider` com URLSession e async/await
7. Configurar a escolha do provedor em um único ponto de composição

A ordem coloca as fixtures antes do provedor de rede de propósito: com respostas reais
salvas, os DTOs são escritos contra dados verdadeiros em vez de contra a documentação, e
todo o restante do app pode ser desenvolvido e testado sem consumir cota de requisições.

---

## Riscos e Mitigações

| Risco | Impacto | Mitigação |
|-------|---------|-----------|
| Domínio virar cópia dos DTOs por comodidade | Alto, anula a decisão | Modelar o domínio antes de ver os DTOs, na etapa 1, quando o JSON ainda não está em vista |
| Mapeamento silencioso com dados faltantes | Médio | Mapeamento que falha explicitamente em campo obrigatório ausente, com teste por tipo de evento |
| Cota gratuita esgotar durante a avaliação | Médio | Fixtures cobrem desenvolvimento e testes; rede só no uso real e nas sessões com usuários |
| Fornecedor mudar o formato do JSON | Médio | Fixtures viram teste de regressão do mapeamento |

---

## Consequências

- **Positivas:** troca de fornecedor isolada em um diretório; testes determinísticos sem
  rede; `NarrationEngine` testável em vocabulário de futebol; argumento de generalidade
  disponível para a defesa
- **Negativas:** mais tipos e código de mapeamento; exige disciplina para manter o domínio
  independente
