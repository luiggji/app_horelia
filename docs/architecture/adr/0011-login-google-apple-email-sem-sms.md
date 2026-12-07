# ADR-0011: Login com Google, Apple e código por e-mail, sem SMS na primeira versão

- Status: aceito (13/11/2026, decisão do dono na aprovação da V2 do fluxo A)
- Data: 13/11/2026
- Substitui: "celular + código por SMS" como método principal de login

## Contexto

O plano inicial era entrar com o celular e um código enviado por SMS. Cada SMS tem
custo, e o custo cresce junto com os cadastros, justamente no beta, quando a Horélia
ainda não tem receita. O dono pediu um login sem esse custo e com mais de uma opção.

O app de referência (AppBarber: Cliente, versão 6.2.0) oferece Apple, Google, Facebook
(marcado como "será descontinuado"), e-mail ou telefone e "código de acesso".

Não existe um provedor de login próprio do mundo da beleza, como o GitHub é para
tecnologia. As redes que esse público mais usa (Instagram, TikTok, Pinterest) não estão
entre os provedores prontos do Supabase Auth.

## Decisão

A cliente entra de três formas, todas pelo Supabase Auth:

1. **Google**, com o fluxo nativo do aparelho (`signInWithIdToken`).
2. **Apple**, com o fluxo nativo. O botão aparece **só no iPhone**: a Apple exige uma
   opção equivalente quando o app oferece login de terceiros.
3. **Código de 6 dígitos por e-mail** (`signInWithOtp`), enviado pelo Resend como SMTP
   do Supabase Auth. Sem senha: o código serve para entrar e para criar a conta.

Outras regras:

- **Sem SMS** e sem senha na primeira versão.
- O **celular** continua sendo pedido no cadastro (campo "Celular com WhatsApp"), mas
  **não é conferido** por código. Ele serve para o salão falar com a cliente e para os
  lembretes. A conferência do número pode entrar depois, por WhatsApp.
- A tela de entrar mostra o selo "Último acesso" no método usado da última vez.
- Vincular e desvincular métodos fica na tela "Formas de entrar", no perfil (P1).

## Alternativas

- **SMS como método principal:** é o mais familiar, mas tem custo por mensagem e depende
  de um provedor de SMS.
- **Código por WhatsApp:** também tem custo por mensagem e depende da aprovação do
  modelo na Meta. Fica como evolução.
- **E-mail e senha:** cria a rotina de "esqueci a senha" e não acrescenta nada ao código.
- **Facebook:** uso em queda e o próprio app de referência está tirando. Pode entrar
  depois, se as clientes pedirem.
- **Instagram, TikTok ou Pinterest:** não são provedores prontos do Supabase. Dá para
  estudar depois como provedor OAuth personalizado, se fizer sentido para a marca.

## Consequências

- Custo de login perto de zero no beta: Google e Apple não cobram, e o e-mail usa o
  plano gratuito do Resend.
- O plano gratuito do Resend tem **limite diário de envios** (100 por dia na consulta de
  13/11/2026). O código de login divide esse limite com os outros e-mails. Subir de
  plano quando os envios chegarem perto disso.
- É preciso configurar o SMTP próprio no Supabase Auth: o envio interno dele é limitado a
  poucos e-mails por hora. Ajustar também o limite de e-mails por hora do Auth.
- O modelo de e-mail do código precisa mostrar o código (`{{ .Token }}`), e não o link
  mágico.
- Dependências novas no app: `google_sign_in` e `sign_in_with_apple`.
- O login com Apple exige a conta do Apple Developer Program, que já é necessária para
  publicar na App Store.
- `profiles.phone_e164` deixa de ser a identidade da conta. A ligação entre a ficha da
  cliente no salão (`clients`) e a conta (`profiles`) pelo telefone não pode ser
  automática enquanto o número não for conferido: senão alguém digita o celular de outra
  pessoa e vê o histórico dela. Como essa ligação é feita fica para a spec de autenticação.
- Risco: código de e-mail cair no spam. A tela do código avisa para conferir o spam, e o
  domínio de envio precisa de SPF, DKIM e DMARC configurados no Resend.
- Sai do desenho da arquitetura o provedor de SMS.

## Nota: completado pela spec 010 (07/12/2026)

- **Segundo fator** para dona, gerência e admin no painel do salão, pelo TOTP do Supabase Auth,
  com códigos de recuperação próprios e a sessão do computador do salão (ADR-0038). A cliente
  continua entrando só com o código do e-mail (ou Google e Apple).
- **Verificação de entrada** (Turnstile) no pedido do código, para os três clientes do Auth: o
  Negócios, o app da cliente e a ferramenta do admin (ADR-0039). Pela prova da spec 010, só o
  pedido do código passa pelo CAPTCHA; conferir o código e renovar a sessão, não. Se o login
  pelo Google passa, fica para conferir quando o provedor for ligado.

