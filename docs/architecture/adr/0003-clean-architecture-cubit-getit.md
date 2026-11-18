# ADR-0003: Clean Architecture por feature com Cubit e get_it

- Status: aceito (12/11/2026; padrão herdado do BIG-Z). Camadas e regra do use case alteradas pelo ADR-0024 (MVVM do guia oficial do Flutter, 18/11/2026)
- Data: 12/11/2026

## Contexto

O código será escrito em grande parte por agente. Uma estrutura previsível e repetida em
todas as features reduz erro, facilita revisão e permite gerar esqueleto por script.

## Decisão

- Pastas `domain/`, `data/`, `presentation/` por feature, com `domain` em Dart puro.
- Estado com `flutter_bloc` (Cubit); estados `sealed` gerados com `freezed`.
- Injeção com `get_it`, registro explícito em `<feature>_di.dart`.
- Use case obrigatório entre Cubit e repositório (uma ação, um `call()`).
- Erros como valor: `Result<T>` com `AppFailure`; repositório não lança exceção.
- `go_router` com rotas tipadas; `freezed` + `json_serializable` nos DTOs.
- `tools/create_feature.sh <app> <feature>` gera o esqueleto e os testes vazios.

## Alternativas

- Riverpod: menos boilerplate e DI embutida, mas muda o padrão já conhecido do BIG-Z e
  mistura estado com injeção, o que deixa as fronteiras de camada menos explícitas.
- Use case opcional: menos arquivos, mas abre espaço para o agente decidir caso a caso, e
  isso gera inconsistência.

## Consequências

- Mais arquivos por feature (compensado pelo gerador).
- Testes simples por camada: use case com repositório falso, Cubit com `bloc_test`.
- `injectable` fica de fora até o registro manual virar problema.
