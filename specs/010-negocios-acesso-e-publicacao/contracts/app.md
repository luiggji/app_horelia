# Contrato: apps, telas e testes

## Horélia Negócios (`apps/negocios`)

### Features (MVVM, ADR-0024)

| Feature | Novo ou muda | Repositórios (domínio Dart puro) | Telas |
|---|---|---|---|
| `access` | muda | `EstablishmentsRepository` ganha `getAccess`, `markSharedDevice`; `InvitationsRepository` novo (`get`, `getByToken`, `accept`, `acceptLink`) | NGW-01, NGW-02 ajustadas; NGW-30 |
| `security` | nova | `SecondFactorRepository` (`enroll`, `verify`, `recover`, `createRecoveryCodes`, `factors`); `SessionRepository` (`signOutEverywhere`, `switchPerson`) | NGW-31, NGW-39 |
| `onboarding` | nova | `OnboardingRepository` (`state`, `skip`, `submit`); `TermsRepository` (`acceptEstablishmentTerms`, `acceptAccountTerms`) | NGW-32, NGW-33 |
| `registration` | nova | `RegistrationRepository` (`get`, `save`, `setListed`) | NGW-34 |
| `team_access` | nova | `TeamAccessRepository` (`list`, `invite`, `resend`, `cancel`, `confirm`, `decline`, `changeRole`, `deactivate`, `reactivate`, `leave`) | NGW-35 e o bloco "Acesso ao Negócios" na ficha da profissional da spec 009 |
| `summary` | nova | `SummaryRepository` (`get(month)`) | NGW-36 |
| `web_notifications` | nova | `WebPushRepository` (`state`, `enable`, `disable`) sobre um `WebPushService` (`dart:js_interop`) | NGW-37 |
| `shell` (em `app/`) | muda | `AccessWatch` (a conferência de 5 minutos e ao voltar para a aba, tirada da agenda e posta no topo do app), `VersionWatch`, `InstallPrompt`; usa o `UnsavedChangesGuard` da 009 | NGW-38 (faixas e menu) |

`horelia_auth` ganha: `requestEmailCode(email, {captchaToken})`, `signOut({everywhere})`, e os
métodos de MFA do Supabase atrás de uma interface (`MfaService`), para os dois apps e testes.
`horelia_data` ganha `BrowserSessionStorage` (o `sessionStorage` do computador do salão) e o
cabeçalho `x-horelia-build` nas chamadas do Negócios.

### Rotas (tipadas, `go_router_builder`)

| Rota | Tela | Regra 15 e 16 |
|---|---|---|
| `/invite/:invitationId` | NGW-30 | sem sessão: entrada com o e-mail preenchido (o e-mail vem do convite mascarado só para mostrar; a pessoa digita) e volta pela `from`, sem telas de entrada na pilha |
| `/join?token=` | NGW-30 (link) | o mesmo; o token nunca vai para log nem para a medição |
| `/second-step` e `/second-step/enroll` | NGW-31 | `from` volta ao salão |
| `/e/:id/terms` | NGW-32 | aberta pela porta quando `terms = accept` |
| `/e/:id/start` | NGW-33 | dona; outros veem a mensagem do FR-013 |
| `/e/:id/registration` | NGW-34 | dona edita; gerência lê; profissional "só da dona" |
| `/e/:id/team` | NGW-35 | dona; outros "só da dona" |
| `/e/:id/summary?month=YYYY-MM` | NGW-36 | dona; mês inválido vira o mês atual no fuso do salão |
| `/e/:id/notifications` | NGW-37 | qualquer papel |
| `/account/security` | NGW-39 | conta logada |

A porta da rota (`redirect`) lê `get_my_access` e manda, nesta ordem: `session = ended` para a
entrada com o aviso; `client = outdated` para o recarregamento; `second_step = enroll | verify`
para NGW-31; `terms = accept` para NGW-32; salão em rascunho e papel dona para NGW-33 como tela
inicial; o resto para a agenda. O banco recusa do mesmo jeito se a tela errar (FR-017).

### Medição (PostHog, ADR-0023; desligado na web hoje)

Eventos sem dado pessoal, preparados para quando o PostHog for ligado na web:
`invitation_accepted` (`role`), `onboarding_submitted`, `second_factor_enrolled`,
`web_push_enabled` (`platform`), `pwa_installed`, `new_version_reloaded`. Nada de e-mail,
token, código ou id de convite.

## Telas novas e ajustadas (NGW-30 a NGW-39)

Faixa NGW-30 a NGW-39 para não cruzar com as specs 008 e 009. Todas em 390 de largura no
celular e no computador com a agenda (padrão das NGW-01 a 04), com carregando, vazio quando
couber, sem internet e erro, teclado (ordem de foco, foco visível, Enter e Esc), leitor de tela,
zoom de 200% e toque de 48.

| Tela | Para quê | Estados que precisa mostrar | Prancha antes do código? |
|---|---|---|---|
| **NGW-30 Convite** | abrir o convite (e-mail ou link) e aceitar | válido (salão, papel em palavras simples, quem convidou, validade); aceitando (travado); vencido, cancelado, já usado (com "Ir para o salão" se já é da equipe), de outro e-mail (mascarado, "Sair e entrar com outro e-mail"), salão encerrado; aguardando a confirmação da dona (link); não encontrado | **sim** |
| **NGW-31 Segundo passo** | criar (por quê em uma frase, QR, chave para digitar, código para confirmar, 10 códigos para guardar com "Copiar" e "Baixar") e pedir (código do app, "Usar um código de recuperação", trava com a hora) | criando, confirmando, código errado, travado, recuperação usada (dona e gerência criam de novo; profissional volta), sem internet | **sim** |
| **NGW-32 Termos do estabelecimento** | aceitar os termos e a privacidade da versão em vigor; a equipe aceita os termos da conta | primeira vez; versão nova com o resumo do que mudou; aceitando; versão mudou no meio | **sim** |
| **NGW-33 Primeiros passos** | o que falta, o progresso, os recomendados, enviar para análise | rascunho com itens; tudo pronto (botão ligado); enviando; recusado com o que o banco disse; em análise (prazo); devolvido (motivo no alto); aprovado uma vez ("está no ar" e "Aparecer na busca"); visão de quem não é dona; sem spec 009 no ar ("A Horélia preenche para você") | **sim** |
| **NGW-34 Dados do salão** | ver e editar nome, tipo, CPF ou CNPJ, endereço e ponto, WhatsApp, e-mail de contato, fuso, endereço na web; "Aparecer na busca" | dona editando; salvando; campo recusado com o motivo; gerência só leitura (sem documento e e-mail); atendimento em domicílio (explicação do bairro); mapa desligado (escolha P1) | **sim** |
| **NGW-35 Acesso da equipe** | pessoas com acesso, convites, quem aceitou por link; convidar (e-mail ou link), mandar de novo, cancelar, confirmar, recusar, mudar papel, tirar e devolver, sair do salão | lista com as quatro situações do FR-062; convite com "E-mail não enviado" e "Copiar link"; limite do plano com o plano seguinte; última dona (recusa explicada); salão suspenso (convites recusados) | **sim** |
| **NGW-36 Resumo** | teste ou plano, profissionais ativas, números do mês | teste com dias; teste acabando; teste acabado; plano ativado; acima do limite; mês sem atendimento; trocando o mês | **sim** |
| **NGW-37 Avisos no navegador** | ligar e desligar neste navegador, explicar onde funciona | ainda não respondeu (convite com "Ligar" e "Agora não"); ligado; negado (como reativar); iPhone no Safari (instalar primeiro); navegador sem suporte; chave desligada (tela some do menu) | sim (pode ir com a NGW-38) |
| **NGW-38 Faixas e menu do painel** (ajuste da NGW-06, a casca `SalonShell` da 009, que é a dona da casca e do menu) | os itens da 010 no menu por papel (Agenda, Primeiros passos, Resumo, Equipe, Dados do salão, Avaliações, e os itens das specs 008 e 009); as faixas: versão nova, atualizando, sem internet, salão suspenso, salão encerrado, teste acabando ou acabado, "Trocar de pessoa"; a sugestão de instalar (Chrome e Edge) e o passo a passo do iPhone | cada faixa sozinha e duas ao mesmo tempo (ordem: sem internet, atualizando, suspenso, teste) | **sim** (o menu é compartilhado com as specs 008 e 009) |
| **NGW-39 Conta e segurança** | segundo fator (ligar, códigos novos), "Sair de todos os lugares", e o aviso do computador do salão | com e sem segundo fator; profissional (opcional); confirmando a saída de todos | não: ajuste no padrão das outras, revisado pelo orquestrador |

Ajustes em telas que já existem:

| Tela | Ajuste | Prancha? |
|---|---|---|
| **NGW-01 Entrar** | a verificação do Turnstile (invisível quase sempre; o desafio aparece no lugar do botão); "Este é o computador do salão"; "O Horélia Negócios é só para convidados no beta" com o contato da Horélia; e-mail preenchido ao vir do convite; "Não conseguimos confirmar agora" | **sim** (ajuste) |
| **NGW-02 Escolher o salão** | convite de dona; rascunho, suspenso e encerrado na lista; "segundo passo" ao lado do salão que pede | sim (ajuste pequeno) |
| **NGW-03 e NGW-04 Agenda** | as faixas da NGW-38; abrir o detalhe pelo aviso | não |
| **Ficha da profissional (spec 009)** | bloco "Acesso ao Negócios" com a situação e "Dar acesso", "Tirar acesso", "Devolver" | sim, junto da prancha da 009 |

## App da cliente (`apps/cliente`)

| Onde | Mudança | Prancha? |
|---|---|---|
| `features/auth` (entrar por e-mail) | o token do Turnstile pelo `TurnstileService` (WebView invisível com a `turnstile.html` de `TURNSTILE_PAGE_URL`); estados "Conferindo…" e "Não conseguimos confirmar agora. Tente de novo em instantes."; chave vazia desliga | não (o desafio, quando aparece, é do Turnstile, em folha) |
| Perfil, Meus dados | "Sair de todos os lugares", com confirmação | ajuste pequeno, levado pelo orquestrador |

## Ferramenta do admin (`tools/catalog_import`)

`login` (código do e-mail, token do Turnstile colado a partir da página de `TURNSTILE_PAGE_URL`, código do app autenticador); `mfa enroll`;
`mfa reset --email --reason`; `salon create --name --kind --owner-email`;
`salon invite-owner --slug --email`; `salon set-location --slug --lat --lng --reason`;
`plan activate --slug --plan`; `trial extend --slug --days --reason`;
`terms publish --kind --version --summary`. O `import --submit` sai, com a mensagem de que o envio
é da dona.

## Testes por nível

| Nível | O que prova |
|---|---|
| pgTAP `180` a `189` | ver [data-model.md](../data-model.md#arquivos-pgtap-faixa-180-a-189); SC-003, SC-005, SC-006, SC-012, SC-013 |
| contrato | respostas de exemplo de cada função e recusa, lidas pelos mappers |
| functions | `second-step` (trava, recuperação, reset, Auth falso); `dispatch-notifications` (moldes novos, Web Push com os vetores da RFC 8291, 404 e 410, audiências `invitee` e `platform`) |
| unitário | mappers; `AccessGate` (a ordem da porta); `VersionWatch` com relógio de teste e a consulta ao `UnsavedChangesGuard` da 009; a montagem do texto do aviso |
| ViewModel e widget | NGW-30 a NGW-39 e os ajustes em todos os estados; regra 13; teclado; leitor de tela; zoom |
| E2E (Negócios no Chrome) | E70 convite de dona até o envio para análise; E71 convite da equipe por e-mail e por link, papel e tirar acesso com a outra aba aberta; E72 segundo passo, código de recuperação e computador do salão; E73 versão nova com texto digitado; E74 aviso no navegador no Chromium com o serviço de push falso |
| E2E (Patrol) | E75 entrar no app da cliente com a chave de teste do Turnstile |
| aparelho de verdade | roteiro do [quickstart.md](../quickstart.md#7-aparelhos-de-verdade) |
