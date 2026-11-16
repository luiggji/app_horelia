# ADR-0015: Workspace Flutter: versões fixadas e regras de lint

- Status: aceito
- Data: 16/11/2026
- Detalha: ADR-0001 (monorepo com pub workspaces e Melos)

## Contexto

O bloco 2 do Sprint 0 monta o workspace Flutter. Faltava decidir a versão do Flutter, a
forma de configurar o Melos e o pacote de regras de lint, que é dependência nova e
estava marcado no ROADMAP como escolha do dono.

## Decisão

| Item | Escolha | Por quê |
|---|---|---|
| Flutter | 3.47.9 (Dart 3.13.7), em `.fvmrc` | última correção da linha 3.47. A 3.50.0 saiu em 11/11/2026; esperamos as primeiras correções dela antes de subir |
| Melos | 8.10.1, como `dev_dependency` da raiz | o Melos 8 é configurado no `pubspec.yaml` da raiz (não existe mais `melos.yaml`) e traz `melos analyze`, `melos format` e `melos test` prontos |
| Lint | `very_good_analysis` 11.0.0, escolha do dono | regras rígidas (cerca de 200), do mesmo time do `flutter_bloc`; pega mais bug e deixa o código uniforme |

- Um `analysis_options.yaml` na raiz vale para todo o workspace e inclui o arquivo
  versionado do pacote (`analysis_options.11.0.0.yaml`), para que uma atualização do
  pacote não mude as regras sem querer. O `melos analyze` falha em info e em warning.
- Os pacotes cobram documentação em todo membro público. Os apps vão incluir o arquivo
  da raiz e desligar só `public_member_api_docs`.
- Uma regra fica desligada: `unnecessary_type_name_in_constructor`, que pede a sintaxe
  nova de construtor do Dart 3.13 (`new nome(...)` no lugar de `Classe.nome(...)`). O
  freezed e o json_serializable leem os construtores das nossas classes, e ainda não
  há garantia de que entendam a sintaxe nova. Ela volta quando eles suportarem.
- Classe com igualdade própria leva `@immutable`, do pacote `meta` (do time do Dart),
  que a regra `avoid_equals_and_hash_code_on_mutable_classes` exige.
- Scripts do Melos: `format:check`, `test:coverage`, `gen` e `gen:check`. Nenhum chama o
  `melos` por dentro com `run:`, para funcionar sem o Melos instalado globalmente.
- O limite de cobertura é conferido por `tools/quality/check_coverage.dart`, em Dart puro
  e sem dependências: 80% de linhas em `domain/` e `presentation/` de cada pacote ou app,
  e no `lib/` inteiro do `horelia_core`. Pacote com `test/` e sem relatório de cobertura
  também falha.
- Pacotes em Dart puro geram cobertura com `coverage:test_with_coverage` (o pacote
  `coverage` entra como `dev_dependency` junto com o primeiro teste). Pacotes Flutter
  usam `flutter test --coverage`.

## Alternativas

- **Flutter 3.50.0:** mais novo, mas com cinco dias de lançamento quando o workspace foi
  criado.
- **`flutter_lints`:** oficial e leve (cerca de 50 regras), mas deixa passar mais coisa.
- **`lints` com uma lista nossa por cima:** mais controle, mas é mais uma lista para manter.
- **`very_good_cli test --min-coverage` para o limite de cobertura:** mais uma ferramenta
  global na máquina, e a regra de pastas (`domain/`, `presentation/`) ficaria de fora.

## Consequências

- Na máquina de quem desenvolve: FVM, `fvm install` na raiz (lê o `.fvmrc`), e os
  comandos do Melos com o Dart do projeto (`fvm dart run melos <comando>`, ou `melos`
  instalado com `dart pub global activate melos`, que usa a versão do `pubspec.yaml`).
- O hook de `pre-push` roda `melos analyze` e os testes dos pacotes alterados.
- Subir o Flutter, o Melos ou o `very_good_analysis` é mudança de versão neste ADR, num
  commit próprio, com o `analyze` limpo.
