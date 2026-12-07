# web_push

O gerador do par VAPID dos avisos do Horélia Negócios no navegador (spec 010, T096;
[ADR-0040](../../docs/architecture/adr/0040-avisos-no-navegador-e-versao-nova.md);
[contrato](../../specs/010-negocios-acesso-e-publicacao/contracts/web-e-avisos.md)).

```bash
deno run tools/web_push/generate_vapid_keys.ts
```

Roda sem rede e sem nenhuma permissão (só a WebCrypto do Deno) e não grava arquivo: as
duas chaves aparecem só na tela.

| Chave | Formato | Onde vai |
|---|---|---|
| `WEB_PUSH_VAPID_PUBLIC_KEY` | ponto não comprimido de 65 bytes (`0x04`, x, y), base64url | `config/<flavor>.json` do Negócios e a variável do Environment `staging` |
| `WEB_PUSH_VAPID_PRIVATE_KEY` | escalar P-256 de 32 bytes, base64url | só nos segredos das Edge Functions (Supabase Secrets), com o `WEB_PUSH_SUBJECT` |

A privada nunca vai para o repositório, o chat ou um arquivo. Trocar o par depois faz os
navegadores inscritos pararem de receber até ligarem os avisos de novo.

Testes (Deno 2.5.6, o do CI), dentro desta pasta:

```bash
deno fmt --check && deno lint && deno test
```
