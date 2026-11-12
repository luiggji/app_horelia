# ADR-0004: Supabase como backend, regras críticas no banco, sem NestJS no MVP

- Status: aceito (12/11/2026; substitui a recomendação Supabase + NestJS do questionário)
- Data: 12/11/2026

## Contexto

O MVP precisa sair rápido com um time pequeno. O Supabase já entrega Postgres, Auth,
Storage, Realtime, RPC, Edge Functions, `pg_cron` e filas (`pgmq`). As integrações do
MVP (gateway, WhatsApp, e-mail, push, OTP) são chamadas HTTP e webhooks curtos.

## Decisão

- Postgres guarda as regras críticas (RLS, RPCs de agenda, transições de status,
  exclusão de conflito). Nenhum canal consegue burlar essas regras.
- Edge Functions (Deno/TS) fazem integrações e webhooks.
- `pg_cron` + `pgmq` fazem tarefas agendadas e filas (lembretes, expiração de holds).
- Painel admin em Flutter Web no mesmo workspace. Página pública em Next.js só depois do MVP.
- API NestJS fica de fora do MVP. Entra quando aparecer pelo menos um destes sinais:
  processamento longo (acima do limite das functions), integração com SDK que não roda
  em Deno, volume que exija workers dedicados, ou necessidade de API pública para terceiros.

## Alternativas

- Supabase + NestJS desde o início: mais flexível, mas é mais um serviço para hospedar,
  monitorar, testar e fazer deploy, com uma segunda linguagem de backend.
- Tudo pela API (Supabase só como banco): perde RLS, Realtime e Auth integrados ao app.

## Consequências

- Lógica em SQL/plpgsql exige testes pgTAP fortes.
- Edge Functions em TypeScript: o time mantém Dart + SQL + TS.
- A migração para uma API própria, se vier, troca só a camada `data` dos apps.
