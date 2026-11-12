# Design da Horélia: do prompt ao Flutter

Como as telas saem das ferramentas de IA, viram a fonte da verdade no Figma e chegam ao
app sem perder fidelidade.

## 1. O caminho

```mermaid
flowchart LR
  P["Prompts<br/>prompts-telas-cliente.md"] --> G["Stitch e Claude Design<br/>geram as telas"]
  G --> E["Dono escolhe<br/>a melhor versão de cada tela"]
  E --> F["Figma<br/>um arquivo, fonte da verdade"]
  F --> T["Tokens em horelia_ui<br/>cores, tipos, espaços, raios"]
  F --> C["Componentes H*<br/>com golden tests"]
  T --> A["Telas no Flutter"]
  C --> A
  A --> V["Comparação visual<br/>tela do app x frame do Figma"]
```

1. **Gerar.** Cole os prompts de [`prompts-telas-cliente.md`](prompts-telas-cliente.md)
   no Stitch e no Claude Design. Um fluxo por vez.
2. **Escolher.** Para cada tela, fique com uma versão. Misturar ferramentas é normal: o
   que unifica é o design system.
3. **Consolidar no Figma.** Um único arquivo, com as páginas abaixo. É ele que vale.
4. **Implementar.** O Claude Code lê cada frame pelo conector do Figma (medidas, cores,
   textos, imagem do frame) e implementa com os tokens e componentes de `horelia_ui`.
5. **Conferir.** Cada componente tem golden test. Cada tela pronta é comparada com o
   frame do Figma antes de fechar a história.

## 2. Regras que garantem a fidelidade

- **Tokens têm o mesmo nome no Figma e no código.** Variável `color/raspberry` no Figma
  é `HoreliaColors.raspberry` no Flutter. Mudou no Figma, muda no token, nunca na tela.
- **Nenhum valor solto.** Se um frame usa uma cor ou um espaço fora dos tokens, o frame
  é corrigido antes de implementar.
- **Um frame por tela e por estado**, em 390 × 844, com o código no nome:
  `CLI-31 Data e horário`, `CLI-31 Data e horário / vazio`.
- **Componentes do Figma com o nome do widget:** `HButton`, `HTextField`, `HChip`,
  `HPlaceCard`, `HServiceCard`, `HAppointmentCard`, `HStatusBadge`, `HBottomSheet`,
  `HEmptyState`.
- **Ferramenta de IA erra a paleta.** Sempre confira cor e fonte contra o prompt base.
  Os códigos de cor deste repositório é que valem.
- **O que não está no Figma não é inventado no código:** vira pergunta ou tela nova.

## 3. Organização do arquivo no Figma

| Página | Conteúdo |
|---|---|
| `00 Fundamentos` | variáveis (cores, tipos, espaços, raios, sombras), ícones, logo |
| `01 Componentes` | os componentes `H*` com suas variações e estados |
| `A Entrada` | CLI-01 a CLI-06 |
| `B Início e descoberta` | CLI-10 a CLI-15 |
| `C Estabelecimento` | CLI-20 a CLI-25 |
| `D Agendar` | CLI-30 a CLI-37 |
| `E Agendamentos` | CLI-40 a CLI-45 |
| `F Favoritos e perfil` | CLI-50, CLI-51, CLI-60 a CLI-64 |

## 4. Inventário de telas do app Cliente

Prioridade provisória, a confirmar na matriz P0/P1/P2.

| Código | Tela | Estados e variações | Prioridade |
|---|---|---|---|
| CLI-01 | Splash | animação da flor e do ponteiro | P0 |
| CLI-02 | Boas-vindas | 3 páginas | P0 |
| CLI-03 | Entrar | celular, Google, Apple, e-mail | P0 |
| CLI-04 | Código de verificação | erro, reenvio | P0 |
| CLI-05 | Completar cadastro | erro de CPF | P0 |
| CLI-06 | Permissões | localização, notificações | P0 |
| CLI-10 | Início | carregando | P0 |
| CLI-11 | Início para convidada | | P0 |
| CLI-12 | Descobrir | | P0 |
| CLI-13 | Filtros | | P0 |
| CLI-14 | Busca com sugestões | | P0 |
| CLI-15 | Estados da busca | carregando, vazio, sem internet, erro | P0 |
| CLI-20 | Perfil do lugar: Serviços | com e sem seleção | P0 |
| CLI-21 | Detalhe do serviço | variações, adicionais, sinal | P0 |
| CLI-22 | Equipe | | P0 |
| CLI-23 | Perfil da profissional | | P0 |
| CLI-24 | Avaliações | vazio | P0 |
| CLI-25 | Sobre | | P0 |
| CLI-30 | Profissional | um ou vários serviços | P0 |
| CLI-31 | Data e horário | carregando | P0 |
| CLI-32 | Dia sem horários | | P0 |
| CLI-33 | Revisão | com e sem sinal | P0 |
| CLI-34 | Pagamento por Pix | cartão, tempo esgotado | P0 |
| CLI-35 | Horário marcado | pedido enviado (aguardando aprovação) | P0 |
| CLI-36 | Lista de espera | | P0 |
| CLI-37 | Horário indisponível | | P0 |
| CLI-40 | Agendamentos | próximos, anteriores | P0 |
| CLI-41 | Detalhe do agendamento | por status | P0 |
| CLI-42 | Cancelar | dentro e fora do prazo | P0 |
| CLI-43 | Remarcar | | P0 |
| CLI-44 | Avaliar atendimento | | P0 |
| CLI-45 | Sem agendamentos | | P0 |
| CLI-50 | Favoritos | vazio | P0 |
| CLI-51 | Notificações | vazio | P0 |
| CLI-60 | Perfil | convidada | P0 |
| CLI-61 | Meus dados | | P0 |
| CLI-62 | Preferências de notificação | | P0 |
| CLI-63 | Privacidade | | P0 |
| CLI-64 | Excluir conta | | P0 |

Telas de P1 que ainda não têm prompt: mapa na busca, perfil de beleza, formas de
entrar, endereços, cartões salvos, pagamento do restante, pacotes.

O app Negócios terá o próprio inventário (`NEG-xx`) quando a fase dele começar.
