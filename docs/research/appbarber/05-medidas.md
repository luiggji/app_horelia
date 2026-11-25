# Medidas: AppBarber Cliente × Horélia

- Fonte: árvores de interface (`uiautomator`) do AppBarber Cliente 6.2.0 no BlueStacks,
  em 25/11/2026. Capturas em `research-artifacts/appbarber/android/r2/` (fora do git).
- Conversão: `dp = pixels × 160 ÷ 240` (densidade 240). Fonte do sistema em 1,0.
- A tela do emulador tem 600 dp de largura (perfil de tablet pequeno), maior que os 360 a
  412 dp de um celular comum. Alturas e áreas de toque não dependem da largura; larguras
  de botão sim, por isso ficam de fora.
- Tamanho de fonte é **inferido**: a árvore dá a altura da linha de texto, e no Roboto a
  linha tem cerca de 1,17 × o tamanho da fonte. Os demais números são **observados**.
- Referência da Horélia: ADR-0018 e `docs/design/design-system.md`.

## 1. Comparação

| Medida | AppBarber (dp) | Onde (captura) | Horélia (ADR-0018) | Leitura |
|---|---|---|---|---|
| Botão principal | **45** de altura | Confirmar agendamento, Adicionar ao carrinho, Agendar no checkout, botões de login, Pesquisar, Lista de espera (02, 62, 63) | 52 (compacto 44) | Horélia mais alta |
| Campo de texto | **56** | busca, login, cadastro (04, 19, 21) | 52 | AppBarber um pouco mais alto (padrão do Material) |
| Chip de horário | 158 × **45** | grade de horários (55) | 44 + margem até 48 | equivalentes |
| Chip de filtro | 95 a 120 × **44** | Nome, Cidade, Próximas (04) | 40 + margem até 48 | equivalentes |
| Barra de baixo | itens de **45**, barra de 55 com o respiro | 01 | 64 | Horélia mais alta |
| Ícones do topo (lista de espera, notícias) | **25 × 26** | 01 | 48 mínimo | AppBarber bem abaixo de qualquer diretriz |
| Voltar | 40 × 40 | 09, 17 | 48 mínimo | AppBarber abaixo |
| Dia na faixa da semana | **32 × 32** | 17 | 48 mínimo | AppBarber abaixo |
| Abas do perfil | 30 de altura | 09 | 48 mínimo | AppBarber abaixo |
| "Agendar" na linha do serviço | 75 × 33 (a linha inteira, 600 × 61, também é tocável) | 09 | 48 mínimo | botão abaixo; a linha compensa |
| "Alterar serviço" na folha | 123 × **19** | 62 | 48 mínimo | AppBarber muito abaixo |
| Botões de diálogo (SIM, NÃO) | 64 × 54 | 58, 88 | 48 mínimo | ok (diálogo nativo do Android) |
| Linha de estabelecimento | 88 a 104 de altura | 01 | n/a | n/a |
| Texto de leitura (endereço, descrição) | linha de 19 → **cerca de 16** | 01, 10 | 14 | AppBarber maior |
| Título de linha (nome do serviço, da profissional) | linha de 22 → cerca de 19 | 09, 11 | 16 a 18 | AppBarber maior |
| Legenda (nota, "A partir de", rótulo da barra de baixo) | linha de 13 a 15 → **11 a 13** | 01, 09 | 12 | equivalentes |
| Título de tela e de seção | linha de 29 → cerca de 24 | 01, 36 | 18 a 32 | dentro da faixa |
| Rótulo de aba do perfil | linha de 19 → cerca de 16, em caixa alta | 09 | n/a | n/a |

## 2. O que isso diz

- O AppBarber usa alvos de toque pequenos em quase tudo que não é botão grande: ícones do
  topo, voltar, dias da semana, abas e links como "Alterar serviço". A regra de 48 da
  Horélia (ADR-0018) está certa e é um diferencial de uso real, não só de diretriz.
- Botões e barras da Horélia são mais altos que os do AppBarber, dentro do que as
  diretrizes permitem. Não há motivo para mudar.
- O texto de leitura do AppBarber (cerca de 16) é maior que o da Horélia (14). Fica como
  ponto para a revisão de legibilidade: o público inclui pessoas mais velhas, e 14 é o
  mínimo do Material. Nenhuma mudança decidida aqui; vale testar com usuárias no beta.
