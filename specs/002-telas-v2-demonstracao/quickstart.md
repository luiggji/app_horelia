# Quickstart: validar as telas V2 em modo demonstração

## Rodar

Na pasta `apps/cliente`, com o `config/dev.json` criado a partir do exemplo:

```bash
fvm flutter run -d chrome -t lib/main_dev.dart --dart-define-from-file=config/dev.json
```

No celular Android:

```bash
fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json
```

## Roteiro de validação (por fluxo entregue)

| Fluxo | Passos | Esperado |
|---|---|---|
| A | abrir o app → passar as boas-vindas → Entrar → código `111111` → código `123456` → cadastro com nome e celular → permitir localização e notificações | erro no primeiro código (CLI-04 erro); depois chega ao Início (CLI-10). Recomeçar pelo painel e escolher "continuar como convidada": Início de convidada (CLI-11) |
| B | rolar o Início → Descobrir → busca → filtros → mapa; no painel, cada cenário | CLI-10 a CLI-16, inclusive 15a a 15d pelos cenários |
| C | abrir cada salão → abas Serviços, Equipe, Avaliações, Sobre → foto do portfólio → "Agendar este serviço" | CLI-20 a CLI-25, cor do salão só nos detalhes |
| D | agendar no Studio Bela Flor e no Espaço Dália; escolher um dia lotado; cenário "horário indisponível" | horário marcado, pedido enviado, CLI-32, CLI-36, CLI-37 |
| E | aba Agendamentos → detalhe → cancelar (dentro e fora do prazo) → remarcar → avaliar | CLI-40 a CLI-46 |
| F | Favoritos, Notificações, Perfil com conta e como convidada → meus dados → preferências → privacidade → excluir conta | CLI-50 a CLI-64; excluir conta para na confirmação |

Em cada tela também:

- aumentar a fonte do aparelho (ou o zoom do Chrome para 200%) e conferir que nada
  impede o uso;
- ligar o leitor de tela (TalkBack) nas telas principais.

## Testes

Na raiz do repositório:

```bash
fvm dart run melos run test:coverage
```

Os goldens de página ficam em `apps/cliente/test/**/goldens/linux/`. Para comparar uma
tela com a V2:

```bash
node tools/design/render_v2.cjs V2-CLI-10
```

O PNG sai em `build/design/v2/`.

## Pronto quando

- O fluxo passa no roteiro acima, no Chrome e no celular.
- Os goldens de página batem com o render da V2 (só conteúdo dinâmico diferente).
- `melos analyze`, `format:check` e `test:coverage` passam, e o CI fica verde.
