# ADR-0024: MVVM do guia oficial do Flutter, com Cubit no papel de ViewModel

- Status: aceito
- Data: 18/11/2026
- Altera: ADR-0003 (camadas e regra do use case), `CLAUDE.md` (seção 6), constitution
  (princípio III, só a redação)

## Contexto

O dono pediu para a arquitetura seguir o MVVM, a recomendação oficial do Flutter
(guia "App architecture", docs.flutter.dev). O ADR-0003 já separava tela, Cubit, use
case, repositório e datasource, que correspondem quase um a um às peças do guia. As
diferenças eram duas:

- os nomes não eram os do guia;
- um use case era obrigatório para toda ação, mesmo quando só repassava a chamada ao
  repositório. O guia deixa o use case opcional.

Com as 60 telas da spec 002 pela frente, esse repasse viraria muito código repetido sem
ganho de teste.

## Decisão

**As camadas, com os nomes do guia oficial:**

| Camada | Peça | O que faz | Onde fica na feature |
|---|---|---|---|
| UI | **View** | página e widgets; só desenha o estado e repassa ações ao ViewModel | `ui/views/`, `ui/widgets/` |
| UI | **ViewModel** | estado da tela (selado, `freezed`) e ações; implementado como `Cubit` (`flutter_bloc`) | `ui/view_models/` |
| Domínio | **Entidade** | modelo em Dart puro, usado por todas as camadas | `domain/entities/` |
| Domínio (opcional) | **Use case** | regra de negócio, combinação de repositórios ou lógica reaproveitada por mais de um ViewModel | `domain/use_cases/` |
| Domínio | **Interface do repositório** | o contrato que a UI conhece | `domain/repositories/` |
| Dados | **Repository** | fonte única de um tipo de dado; junta serviços, faz cache e mapeia DTO para entidade; nunca lança exceção (`Result`) | `data/repositories/` |
| Dados | **Service** | só embrulha uma fonte externa (Supabase, API, armazenamento local, plataforma), sem regra | `data/services/` |
| Dados | **Model e mapper** | DTO (`freezed`) e conversão para a entidade | `data/models/`, `data/mappers/` |

**Regra do use case.** O ViewModel chama o repositório direto em leituras e ações
simples. O use case entra quando há regra de negócio (por exemplo, decidir para onde a
splash vai), quando junta mais de um repositório ou quando mais de um ViewModel usa a
mesma lógica. Na dúvida, começa sem; o use case nasce quando a segunda tela precisar
da mesma lógica.

**Fica igual:**
- `flutter_bloc` (o Cubit é o ViewModel);
- `get_it` com `<feature>_di.dart`;
- rotas tipadas;
- `Result` e `AppFailure`;
- `domain` em Dart puro;
- a regra de extração para `packages/`.

**Nomes.** Cada tela tem `XView`, `XViewModel` (que estende `Cubit<XState>`) e
`XState`. Os repositórios e serviços se chamam `XRepository` e `XService`.

## Alternativas

- **Manter o use case obrigatório:** mais arquivos que só repassam chamadas; o dono
  escolheu o opcional.
- **ViewModel com `ChangeNotifier` e o padrão Command, como nos exemplos do guia:**
  trocaria uma biblioteca já decidida e testada (`bloc_test`) sem ganho para o produto.
  O guia aceita outras implementações de ViewModel.
- **Só renomear as pastas, sem mudar a regra:** não tiraria o código repetido.

## Consequências

- `tools/create_feature.sh` gera `ui/views`, `ui/view_models`, `ui/widgets`,
  `domain/use_cases` e `data/services`.
- O limite de cobertura de 80% vale para `domain/` e `ui/`.
- A splash, a única feature até aqui, passa a ter `SplashView` e `SplashViewModel`, e
  mantém o use case `GetStartDestination`, que tem regra (e vai juntar onboarding e
  sessão).
- Os testes de ViewModel continuam com `bloc_test`, em todos os estados.
