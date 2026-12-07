# ADR-0038: Segundo fator e sessão do painel do salão

- Status: aceito
- Data: 07/12/2026
- Origem: plano da spec 010 (Horélia Negócios: acesso, primeiros passos e publicação),
  aprovado pelo dono em 03/12/2026 com P1-A e P2-A; research R3, R4 e R5; prova curta T006,
  itens (a) e (c)
- Completa: ADR-0011 (login por código de e-mail, sem segundo fator) e ADR-0031 (sessão do
  Negócios no `localStorage`)
- Nenhum pacote novo: o TOTP é do Supabase Auth, e a sessão do computador do salão usa o
  `dart:js_interop` do próprio SDK

## Contexto

A spec 010 abre o painel do salão a donas, gerência e recepção de salões de verdade. Uma
conta de dona alcança a agenda, as clientes e os dados de cadastro do salão; entrar só com o
código do e-mail deixa o salão inteiro atrás da caixa de e-mail da dona. A spec pede:

- segundo fator para dona e gerência, conferido a cada navegador novo e a cada 30 dias
  (FR-023 a FR-027), com códigos de recuperação e cinco erros que travam por quinze minutos;
- "Este é o computador do salão": a sessão termina ao fechar o navegador e em 8 horas
  (FR-028);
- "Sair de todos os lugares" valendo na consulta seguinte no Negócios (FR-029).

O Supabase Auth tem o TOTP (aplicativo autenticador), mas não tem códigos de recuperação,
nem trava por pessoa, e o tempo de sessão configurável é recurso pago que vale para o projeto
inteiro.

## Decisão

**O fator é o TOTP do Supabase Auth** (`[auth.mfa.totp] enroll_enabled` e `verify_enabled`).
Criar: `mfa.enroll(totp)` devolve o QR e a chave para digitar; `challenge` e `verify` levam a
sessão a `aal2`. O banco confere, em `private.second_step_ok()`, o `aal2` do token e a idade
da entrada `totp` do `amr` (30 dias). Os 10 códigos de recuperação são do banco
(`private.second_factor_recovery_codes`, `crypt` com `bf`), mostrados uma vez; usar um é
"recomeçar o meu segundo fator" pela function `second-step`, que apaga os fatores da pessoa
pelo Auth admin.

**Cinco erros, quinze minutos** ficam na function `second-step` (`POST /verify`), que conta
em `private.second_factor_attempts` e chama o `verify` do Auth com o token da própria pessoa.
Quem chamar o Auth direto, sem a function, esbarra no limite por IP do Auth
(`token_verifications`) e precisa já ter o código do e-mail: **risco aceito** no beta (o gancho
de MFA do Auth que fecharia isso é dos planos Team e Enterprise).

**O QR** vem do Supabase como SVG. O `gotrue` do Dart (2.27.3, no lockfile) já o devolve como
endereço `data:image/svg+xml;utf-8,<svg…>`, e o Negócios mostra num `<img>`; por isso a CSP
ganha `img-src data:` (imagem não roda código; ADR-0031). A chave para digitar aparece sempre
ao lado.

**A porta do salão** (`private.require_salon_member`, `establishment_ids_for`, `has_role`)
confere a cada chamada: a sessão do token ainda existe em `auth.sessions`; se for de
computador do salão, não passou de 8 horas (`private.shared_device_sessions`); o painel não é
mais velho que o `min_build`; e o segundo passo, para dona e gerência. "Sair de todos os
lugares" é `signOut(scope: global)`, que apaga as linhas de `auth.sessions`: a próxima
chamada de qualquer sessão no Negócios é recusada (`session_ended`).

**Computador do salão (P2-A, aprovada):** nesse modo o Negócios guarda a sessão no
`sessionStorage` da aba, por um `LocalStorage` próprio do `supabase_flutter`, em vez do
`localStorage` do ADR-0031. Fechar a aba encerra a sessão; outra aba pede a entrada de novo.

## Resultado da prova curta (T006, 07/12/2026)

Pilha local do Supabase (Auth `v2.198.0`, CLI 3.2.0) e o Chromium do Playwright; nada da
prova foi para o repositório.

**(a) TOTP: provado.**

- Depois do código do e-mail, o token traz `aal1` e `amr = [otp]`.
- `enroll` devolveu um SVG cru (`<?xml …><svg …>`) e a chave em base32 (32 caracteres); o
  `gotrue` do Dart prefixa `data:image/svg+xml;utf-8,` (conferido no código do pacote, não
  num navegador com o QR).
- `challenge` + `verify` com o código certo: `aal2` e `amr = [otp, totp]`, **na mesma
  sessão** (`session_id` igual).
- Um segundo `verify` 31 s depois, na mesma sessão: o `timestamp` da entrada `totp` andou
  31 s, e o da `otp` ficou igual. **A ordem do `amr` muda** (o `totp` passou para o começo):
  o banco procura pelo `method`, nunca pela posição.
- `refresh` do token: continua `aal2`, com o mesmo `timestamp` do `totp`. Os 30 dias contam
  do último `verify`, não do último `refresh`.
- Código errado: `422 mfa_verification_failed`.
- Entrada nova (outro código do e-mail) com o fator já criado: sessão nova, `aal1`,
  `amr = [otp]`; o fator continua `verified`. "Navegador novo" nasce `aal1`, como o plano
  supõe.

**(c) Sessão na aba: provado** com um app Flutter web de rascunho, `supabase_flutter` 2.18.3
e um `LocalStorage` sobre `window.sessionStorage` (`dart:js_interop`):

- entrou: a sessão foi para o `sessionStorage` (`horelia.supabase.session`) e o
  `localStorage` ficou **vazio**;
- recarregar a aba: continua com a sessão;
- aba nova digitando o endereço: **sem sessão**;
- fechar a aba e abrir outra, ou fechar o navegador (contexto novo): sem sessão;
- **exceção:** uma aba aberta por `window.open` a partir da aba com sessão nasce **com** a
  sessão, porque o navegador copia o `sessionStorage` para a aba aberta assim (regra do HTML).
  O Negócios não abre o painel em outra aba; um link com `target=_blank` levaria a sessão
  junto. Não muda a escolha, mas o app não deve abrir o próprio painel em aba nova.
- Não provado aqui: navegadores que reabrem as abas ao abrir de novo ("continuar de onde
  parou") e devolvem o `sessionStorage`. As 8 horas do banco seguram esse caso.

Não provado nesta prova: o limite `token_verifications` do Auth contra muitos `verify` (não
foi exercitado) e o QR desenhado num navegador.

## Alternativas

- **TOTP próprio no banco:** segredo a cifrar, relógio, janela de tempo, tudo a manter.
- **Dois fatores TOTP como "recuperação":** a pessoa perde os dois junto com o celular.
- **Código por e-mail como segundo fator:** é o mesmo canal do primeiro.
- **WebAuthn (chave de acesso):** o Supabase Auth ainda não oferece como segundo fator.
- **Tempo de sessão do Supabase (`timebox`, `inactivity_timeout`):** plano pago e vale para o
  projeto inteiro, prendendo o celular da dona em 8 horas também.
- **Sessão do computador do salão em todas as abas (P2-B):** mais código para passar a sessão
  entre abas e o mesmo problema dos navegadores que reabrem as abas.

## Consequências

- Dona, gerência e admin precisam de um app autenticador; a profissional pode criar e vê a
  sugestão.
- `[auth.mfa.totp]` ligado no projeto da nuvem pelo dono (`supabase/README.md`).
- Toda consulta do salão passa a ler `auth.sessions` e o segundo passo: uma leitura a mais
  por chamada, a medir na frente do banco.
- No app da cliente, as leituras não passam pela porta do salão: "Sair de todos os lugares"
  vale lá em até 1 hora (o token). Essa diferença com o FR-029 **espera a resposta do dono**
  (T008 da spec 010) e não está decidida aqui.
