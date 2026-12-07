# web_push

O gerador do par VAPID dos avisos do Horélia Negócios no navegador (spec 010, T096;
[ADR-0040](../../docs/architecture/adr/0040-avisos-no-navegador-e-versao-nova.md);
[contrato](../../specs/010-negocios-acesso-e-publicacao/contracts/web-e-avisos.md)).

```bash
deno run --allow-write tools/web_push/generate_vapid_keys.ts                # arquivo novo na pasta temporária
deno run --allow-write tools/web_push/generate_vapid_keys.ts --out <arquivo> # arquivo novo nesse caminho
```

Roda sem rede (só a WebCrypto do Deno). A chave privada **nunca aparece na tela**: vai para
um arquivo novo, que só o dono lê (permissão 0600; no Windows, a pasta temporária do
usuário), e o `--out` nunca sobrescreve um arquivo que já existe. Na tela saem só a chave
pública e o caminho desse arquivo. O dono roda o gerador na máquina dele, nunca numa sessão
de agente na nuvem, e apaga o arquivo depois de copiar a chave para os segredos.

| Chave | Formato | Onde vai |
|---|---|---|
| `WEB_PUSH_VAPID_PUBLIC_KEY` | ponto não comprimido de 65 bytes (`0x04`, x, y), base64url | `config/<flavor>.json` do Negócios e a variável do Environment `staging` |
| `WEB_PUSH_VAPID_PRIVATE_KEY` | escalar P-256 de 32 bytes, base64url | só nos segredos das Edge Functions (Supabase Secrets), com o `WEB_PUSH_SUBJECT` |

A privada nunca vai para o repositório, o chat ou a tela. Trocar o par depois faz os
navegadores inscritos pararem de receber até ligarem os avisos de novo.

Testes (Deno 2.5.6, o do CI), dentro desta pasta:

```bash
deno fmt --check && deno lint && deno test                  # como o CI, sem permissão
deno test --allow-read --allow-write                        # também o arquivo de verdade (0600)
```
