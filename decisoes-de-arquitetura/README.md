# Decisões de arquitetura

Registros de decisão de arquitetura (ADR, do inglês *Architecture Decision Record*) citados no TCC.

- [ADR-001: Fonte de dados trocável](ADR-001-fonte-de-dados-trocavel.md). O domínio do aplicativo não depende de nenhum fornecedor: o acesso a dados é um contrato, e cada fornecedor tem o seu adaptador.
- [ADR-002: Narração em ordem cronológica](ADR-002-narracao-em-ordem-cronologica.md). A fila de fala segue a ordem do jogo; só um pedido do ouvinte interrompe a fala.

Os textos são os registros como foram escritos na época da decisão. A estrutura de pastas proposta no ADR-001 mudou depois; a atual está em [`../app/`](../app/).
