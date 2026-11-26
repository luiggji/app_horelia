# Constitution da Horélia

Versão 0.1.5 · ratificação pendente · última alteração 26/11/2026

Estes princípios valem para toda spec, plano, tarefa e linha de código. Uma spec ou um
plano que contradiga um princípio é rejeitado no `/speckit-analyze`. Mudar um princípio
exige ADR e nova versão desta constitution.

## I. Isolamento por estabelecimento (inegociável)

Toda tabela de negócio tem `establishment_id`, RLS habilitada, políticas e GRANT explícito
na mesma migration, e um teste pgTAP provando que um estabelecimento não lê nem escreve
dados de outro. Sem esse teste, a tarefa não está pronta.

## II. Regra crítica no banco

Agendar, remarcar, cancelar, calcular horários livres, mudar status e reter sinal são
feitos por RPC no Postgres. Nenhum app, function ou painel grava direto nessas tabelas.
Conflito de horário é impedido por exclusion constraint, não por checagem no app.

## III. Teste junto com o código

Nenhuma história é entregue sem testes no nível certo (unitário, ViewModel, widget,
golden, pgTAP, function, E2E). Cobertura mínima de 80% em domain, ui e regras do banco.
Bug corrigido ganha teste que falhava antes.

## IV. Spec antes do código

Toda funcionalidade nasce de `spec.md` aprovada pelo dono, com critérios Dado/Quando/Então
e casos de borda, seguida de `plan.md` aprovado. Mudou o comportamento, a spec muda no
mesmo PR. Ambiguidade se resolve com `/speckit-clarify`, nunca com suposição silenciosa.

## V. Dinheiro, tempo e idioma

Dinheiro em centavos inteiros. Datas em `timestamptz` (UTC) interpretadas no fuso IANA do
estabelecimento. Código, banco, commits e PRs em inglês; specs e textos da interface em
português (pt-BR), estes sempre por arquivo de tradução.

## VI. Experiência completa e acessível

Toda tela tem estados de carregando, vazio e erro, funciona com fonte ampliada e leitor
de tela, tem área de toque mínima de 48 × 48 (ADR-0018) e contraste WCAG AA. Só tokens do design
system da Horélia: nenhuma cor, fonte ou espaçamento solto.

## VII. Segurança e privacidade por padrão

Nenhum segredo no código ou no app. O app conhece só a chave pública do Supabase.
Dado pessoal mínimo, consentimento por finalidade, dado sensível (saúde, documentos,
fotos de rosto) em tabelas restritas com registro de acesso. Foto publicada com autorização
declarada é pública por finalidade, e toda foto publicada (galeria, capa, serviço, logo,
profissional e portfólio) pede essa declaração (dono, 26/11/2026); foto de rosto sem essa
autorização segue a regra restrita (ADR-0028, plano da spec 004). Agendamentos, pagamentos,
políticas e permissões são auditados.

## VIII. Mudança controlada

O banco só muda por migration versionada. Dependência nova só com ADR. Trunk-based com
Conventional Commits; a `main` sempre gera build. Recurso incompleto entra desligado
por feature flag.

## IX. Simplicidade

A solução mais simples que atende à spec e a estes princípios vence. Nada de abstração
"para o futuro" sem caso de uso no backlog. Novos serviços de infraestrutura (API própria,
motor de busca, fila externa) só com evidência registrada em ADR.

## Governança

- O dono do produto aprova specs e planos; o agente executa e reporta o que verificou.
- Esta constitution prevalece sobre qualquer spec, plano ou instrução de tarefa.
- Versionamento: MAJOR remove ou redefine princípio; MINOR adiciona princípio; PATCH
  ajusta redação.
