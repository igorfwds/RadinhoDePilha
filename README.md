# Radinho de Pilha

Aplicativo iOS que narra em português, por voz, sons e vibrações, uma partida de futebol ao vivo a partir dos dados estruturados de um fornecedor esportivo. Foi feito para torcedores com deficiência visual e é o artefato do Trabalho de Conclusão de Curso de Igor Felipe Wanderley da Silva, em Ciência da Computação na CESAR School.

## O que há em cada pasta

| Pasta | Conteúdo |
|---|---|
| [`app/`](app/) | O projeto Xcode: código do aplicativo, testes de unidade, testes de interface, configuração e scripts de gravação de partidas. Em [`app/open-issues.md`](app/open-issues.md) estão as limitações conhecidas. |
| [`como-executar/`](como-executar/) | Como rodar o aplicativo pela primeira vez, com ou sem chave de API. |
| [`testes-de-acessibilidade/`](testes-de-acessibilidade/) | Como rodar os testes e a auditoria de acessibilidade, e os resultados obtidos no TCC. |
| [`avaliacao-com-usuarios/`](avaliacao-com-usuarios/) | Os materiais da avaliação com usuários e as respostas anonimizadas do questionário. |
| [`decisoes-de-arquitetura/`](decisoes-de-arquitetura/) | Os registros de decisão de arquitetura (ADR) citados no TCC. |

## Começo rápido

1. Abra `app/RadinhoDePilha.xcodeproj` no Xcode.
2. Escolha um simulador de iPhone e rode (Cmd+R).

Sem nenhuma chave, o aplicativo reproduz uma partida gravada (Náutico 3x3 Operário). Os detalhes estão em [`como-executar/`](como-executar/).
