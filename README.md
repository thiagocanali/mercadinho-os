# Mercadinho OS

> **Classificações:** **DEFINIDO** = decisão explicitamente estabelecida; **PLANEJADO** = intenção ainda não implementada; **A VALIDAR** = depende de levantamento, prova técnica ou avaliação especializada.
> **Estado:** fundação técnica integrada; produto operacional ainda não concluído.

Sistema de gestão **PLANEJADO** para mercadinhos de bairro: produtos, estoque, frente de caixa (PDV), operadores, relatórios e evolução para SaaS multiempresa. Primeiro alvo: um estabelecimento piloto próximo ao idealizador; requisitos ainda não validados com o responsável.

## O que existe na main

- Scaffold Nuxt e página institucional.
- Domínio monetário com centavos inteiros e verificação de overflow.
- Regras de estoque e autorização multiempresa.
- Serviço server-only e adapters PostgreSQL parametrizados, com contratos de sessão e associação.
- Migrations de persistência e função transacional de estoque, acompanhadas de testes.

**Essas peças não constituem PDV, API autenticada ou sistema homologado para o estabelecimento.** O contexto confiável precisa ser fornecido por autenticação real no servidor; guardas de domínio não substituem sessão, RLS ou grants adequados.

Para revisão: [serviço de estoque](src/server/stock-service.mjs), [adapter SQL](src/server/postgres-stock-adapter.mjs), [testes do serviço](tests/stock-service.test.mjs) e [persistência](docs/22-PERSISTENCIA-TRANSACIONAL.md).

A [PR #2](https://github.com/thiagocanali/mercadinho-os/pull/2) foi integrada à `main` em 11/12/2026. Ela acrescenta políticas FORCE RLS e uma função transacional de escrita de estoque com papel dedicado. A integração não comprova autenticação real, configuração de grants, RLS hospedada ou homologação com dados do piloto.

## Diretrizes
- **DEFINIDO:** cloud first, sem depender do computador doméstico; segurança e separação entre estabelecimentos desde a fundação.
- **PLANEJADO:** Nuxt/Vue 3/TypeScript/Tailwind, Cloudflare Workers e Pages, Neon PostgreSQL, PWA, GitHub Actions e R2 se necessário.
- **A VALIDAR:** ORM (Prisma/Drizzle), versões, viabilidade gratuita, hardware, leitor, impressora, conectividade, processos e obrigações fiscais.

## Documentação
- `AGENTS.md`: regras do Codex.
- `CODEX-WORKFLOW.md`: ciclo de trabalho.
- `PROJECT-CONTEXT.md`: resumo vivo.
- `docs/01` a `docs/18`: produto, requisitos, arquitetura, dados, roadmap, negócio, segurança, infraestrutura, decisões, status, testes, operação, fluxos, UX, auditoria, recuperação, integrações e comercial.

## Começar
1. Levantar necessidades reais do estabelecimento (ver `docs/02-REQUISITOS.md`).
2. Validar obrigações fiscais com especialistas.
3. Fazer prova de compatibilidade técnica e custos.
4. Só então aprovar escopo de MVP e iniciar implementação.

A fundação técnica acima está presente no código integrado. Validação do piloto, autenticação operacional, integração hospedada e requisitos fiscais permanecem pendentes.
