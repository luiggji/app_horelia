# horelia_core

Peças em Dart puro usadas por todos os apps da Horélia. Não depende de Flutter nem de
Supabase, e tem 100% de cobertura de testes.

| Peça | Para quê |
|---|---|
| `Result<T>` (`Success`, `Failure`) | retorno de repositório e use case, no lugar de exceção |
| `AppFailure` | erro tipado: rede, sessão, permissão, não encontrado, conflito, validação, servidor, inesperado |
| `Money` | dinheiro em centavos; `format()` dá `R$ 1.234,56` |
| `Clock`, `SystemClock`, `FixedClock` | hora atual em UTC, fixável nos testes |
| `EstablishmentTimeZone`, `ZonedDateTime` | instante lido no fuso do estabelecimento (ADR-0016) |
| `PersonName`, `BrazilianMobilePhone`, `ForeignPhone` (outro país, só E.164), `EmailAddress`, `Cpf`, `Cnpj` | validadores; devolvem `Result` com `ValidationFailure` e o motivo (`ValidationReason`) |

```dart
switch (BrazilianMobilePhone.parse('(43) 99999-8888')) {
  case Success(:final value):
    save(value.e164); // +5543999998888
  case Failure(:final failure):
    showError(failure); // a tela traduz o motivo pelo AppLocalizations
}
```

Os textos que a pessoa vê não ficam aqui: cada `ValidationReason` vira mensagem no ARB do
app. O `toString` dos validadores esconde o valor, para dado pessoal nunca ir para log.
