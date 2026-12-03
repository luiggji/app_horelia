# ADR-0035: Fotos das avaliações e quadro da loja no app da cliente

- Status: aceito
- Data: 02/12/2026
- Origem: plano da spec 007 (favoritos e avaliações), aprovado pelo dono em 01/12/2026;
  research R11 e R14; rascunho em `specs/007-favoritos-e-avaliacoes/research.md`
- Pacotes novos, no app da cliente: `image_picker` 1.2.4 e `in_app_review` 2.0.12; o `image`
  4.13.1, que já está no workspace pela ferramenta de catálogo, passa a ser dependência do app
  também (versões e datas na seção "Regra das versões")

## Contexto

A spec 007 pede fotos nas avaliações, escolhidas da galeria ou tiradas com a câmera (US-073),
e o quadro de avaliação da loja do próprio sistema depois de uma boa avaliação (US-077,
FR-037 e FR-038). O Flutter não tem nenhum dos dois sem pacote, e a constitution (VIII e IX)
pede ADR para cada dependência nova.

As fotos seguem o caminho das fotos do salão (spec 004, ADR-0028): duas versões, 2048 px e
800 px, com nome sorteado no Storage. O plano gratuito do Supabase não transforma imagem no
servidor, então as duas versões saem do aparelho.

## Decisão

**`image_picker` para galeria e câmera (R11).** Mantido pela equipe do Flutter. O app pede a
foto com `maxWidth` e `maxHeight` 2048 e qualidade 82, e o próprio `image_picker` já devolve
a versão grande reduzida em JPEG. Origem acima de 15 MB ou fora de JPEG, PNG e WebP é recusada
antes de reduzir.

**`image` para a versão de 800 px.** Feita num isolate, para não travar a tela. É o mesmo
pacote e a mesma versão que a ferramenta de catálogo já usa, sem versão nova no lockfile.

**`in_app_review` para o quadro da loja (R14).** Chamado só no Android e só com
`STORE_REVIEW_ENABLED` ligado no `config/<flavor>.json`. Quem decide se é a vez é o banco
(`claim_store_review_prompt`, por conta, no máximo uma vez a cada 3 meses); o app só pede o
quadro ao sistema. Na web, no iPhone e com a chave desligada, o app usa um repositório que
nunca chama nada.

**`CAMERA` no manifesto.** Pedida só no toque em "Tirar foto". No Android 13 ou mais novo, a
escolha de fotos do sistema dispensa a permissão de leitura de arquivos. A checagem do
manifesto final da spec 006 (`tools/quality/check_android_permissions.sh`, ADR-0033) ganha
`CAMERA` na lista permitida; qualquer outra permissão que um dos pacotes some faz o build
`stg` falhar.

## Regra das versões

Decisão do orquestrador de 01/12/2026, a mesma do ADR-0034 para as Edge Functions, agora
também para o app: **pacote novo entra com versão exata** (sem faixa) no `pubspec.yaml`,
**publicada no pub.dev há pelo menos 14 dias** no dia em que entra no repositório. O
`pubspec.lock` fixa o resto. Um pacote comprometido roda dentro do app com a sessão da
cliente, e os 14 dias dão tempo de a comunidade achar uma versão ruim antes de ela chegar
aqui.

Versões conferidas no pub.dev em 02/12/2026, contra o Flutter 3.47.9 e o Dart 3 do `.fvmrc`:

| Pacote | Versão | Publicada em | Dias em 02/12/2026 | Pede |
|---|---|---|---|---|
| `image_picker` | 1.2.4 | 06/10/2026 | 57 | Dart `^3.11.0`, Flutter `>=3.41.0` |
| `in_app_review` | 2.0.12 | 15/05/2026 | 201 | Dart `>=2.12.0 <4.0.0` |
| `image` (já no workspace) | 4.13.1 | 14/11/2026 | 18 | Dart `^3.0.0` |

As três passam. As implementações por plataforma que o `image_picker` 1.2.4 puxa também
seguem a regra no lockfile. Na mesma data:

| Pacote (transitivo) | Mais nova | Publicada em | Passa? |
|---|---|---|---|
| `image_picker_android` | 0.8.13+25 | 02/10/2026 | sim |
| `image_picker_platform_interface` | 2.11.2 | 06/10/2026 | sim |
| `image_picker_for_web` | 3.1.1 | 18/11/2025 | sim |
| `image_picker_ios` | 0.8.13+16 | 19/11/2026 | **não** (13 dias); a 0.8.13+15, de 05/11/2026, passa |
| `image_picker_linux`, `image_picker_macos`, `image_picker_windows` | 0.2.2, 0.2.2+1, 0.2.2 | 2025 | sim |
| `in_app_review_platform_interface` | 2.0.5 | 17/10/2023 | sim |

Se a frente do app somar os pacotes antes de 03/12/2026, o `pubspec.lock` fica com o
`image_picker_ios` 0.8.13+15 (o iPhone não entra no beta, mas o lockfile é um só). Quem soma
o pacote confere as datas de novo no dia e anota no commit.

## Alternativas consideradas

- **`file_picker`:** escolhe arquivos, mas não abre a câmera.
- **Redimensionar numa Edge Function:** mais um caminho de erro, e o runtime do Supabase não
  tem biblioteca de imagem estável no Deno.
- **Bucket privado com endereço assinado:** cada leitura pública pediria assinatura, e o
  cache do celular perderia a foto a cada hora.
- **Canal de plataforma próprio com a biblioteca de avaliação do Play:** soma a mesma
  dependência no Gradle e ainda código Kotlin para manter.
- **Guardar a última vez do quadro no `shared_preferences`:** valeria só no aparelho; o
  FR-037 pede por conta.

## Consequências

- A frente do app soma `image_picker: 1.2.4` e `in_app_review: 2.0.12` em
  `apps/cliente/pubspec.yaml`, com versão exata, como o `geolocator`, e o `image: 4.13.1`.
- O manifesto do app declara `CAMERA`; a checagem do CI aceita `CAMERA` e continua recusando
  alarme exato e o id de anúncio.
- Web: o `image_picker` funciona na prévia; o `in_app_review` não é chamado.
- iPhone: entra com a conta da Apple; o `in_app_review` só depois de o app estar na App Store.
- O quadro da loja só aparece com o app instalado pela loja (o teste interno do Google Play
  serve). Instalado por fora, o Android não mostra, e o Android nunca diz se mostrou: a spec
  conta como feito (US-077, cenário 4).
- `STORE_REVIEW_ENABLED` não é segredo: liga só no `stg` até o app estar publicado
  (`docs/engineering/chaves-e-segredos.md`).
- Atualizar qualquer um dos três pacotes segue a regra das versões e passa pela checagem do
  manifesto no CI.

## Nota: resultado da prova da fase 0

Pendente. A prova curta (T006 e T007 da spec 007) confere num Android de verdade que a
galeria com PNG e com WebP volta em JPEG, que a versão de 800 px sai em menos de 1 s num
Android de entrada e que, no Android 13 ou mais novo, a escolha de fotos não pede permissão
de arquivos. Se der certo, vale o que está acima. Se falhar no formato ou no tempo, vale a
saída do R11: a versão grande também é convertida com o `image`, no mesmo isolate. Quando a
prova sair, esta nota diz qual caminho valeu e em que celular foi provado.

## Nota: na web vale o ADR-0037

A prova da spec 009 (03/12/2026) mostrou que, no navegador, o `image_picker` reduz mas
devolve PNG e WebP no formato de origem, sem converter para JPEG. Para o Negócios na web, as
duas versões saem pelo `canvas` do navegador (ADR-0037). Esta decisão continua valendo para
o app da cliente no Android.
