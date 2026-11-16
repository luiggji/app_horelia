# ADR-0001: Monorepo com Dart pub workspaces e Melos

- Status: aceito (12/11/2026; versões e configuração do Melos 8 no ADR-0015)
- Data: 12/11/2026

## Contexto

Teremos dois apps Flutter (Cliente e Negócios), pacotes compartilhados (UI, core, data),
o projeto Supabase (migrations, functions, testes) e as specs do Spec Kit. Com SDD, o
agente precisa ver spec, banco e código no mesmo lugar para manter tudo consistente.

## Decisão

Um único repositório Git (`horelia`) com Dart pub workspaces (Dart 3.6+) para resolver
dependências uma vez só, e Melos para scripts (`analyze`, `test`, `gen`, `format`) e
filtros por pacote alterado.

## Alternativas

- Repositórios separados (como no BIG-Z): mais isolamento, mas specs e mudanças de
  ponta a ponta ficam espalhadas, e o agente perde contexto.
- Melos sem workspaces: funciona, mas duplica resolução de dependências.

## Consequências

- Um PR pode mudar banco + app + spec de uma vez (fatia vertical).
- CI precisa de path filters para não rodar tudo em cada mudança.
- Versão do Flutter fixada em `.fvmrc` vale para todo o repositório.
