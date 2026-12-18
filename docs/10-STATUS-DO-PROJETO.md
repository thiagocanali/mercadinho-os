# 10 — Status atual do projeto

**Snapshot documental: 2026-12-17.** Este bloco é a referência atual consolidada. Os registros abaixo dele são checkpoints históricos datados; seus resultados descrevem o estado observado em cada momento e não devem ser interpretados como validações atuais.

## Estado do repositório e da PR #3

- **Repositório:** `thiagocanali/mercadinho-os`.
- **Branch da PR:** `docs/professional-presentation-20261204`.
- **HEAD verificado:** `cfe611ff3800e2baac42d9d8b0ad6494e102de62`.
- **`main` verificada:** `7ebbb5da99d05782fa4b9713918721c0a78fd29a`.
- **Comparação explícita `main...docs/professional-presentation-20261204`:** 15 commits à frente, 0 atrás; merge-base igual ao SHA atual da `main`.
- **PR #3:** aberta, em draft, não mesclada; o GitHub reporta `mergeable=true`.
- **CI do HEAD:** workflow **CI validation**, execução **#115** (run ID `49561466896`), evento `pull_request`, concluída com sucesso no SHA acima. Os jobs `validate` e `postgres-smoke` foram concluídos com sucesso.
- **Diff da comparação atual com `main`:** seis arquivos: `.github/workflows/docs.yml`, `PROJECT-CONTEXT.md`, `README.md`, `docs/10-STATUS-DO-PROJETO.md`, `nuxt.config.ts` e `package-lock.json`.

### Divergência de metadados da PR — não reconciliada nesta etapa

O endpoint de metadados da PR ainda informa `base_sha=0c5ff132d79d889baed30f170ac5958770144ebc`, 160 commits e 25 arquivos alterados. A comparação explícita da branch com a `main` atual retorna base/merge-base `7ebbb5da99d05782fa4b9713918721c0a78fd29a`, 15 commits à frente, 0 atrás e seis arquivos no diff. Portanto, os metadados apresentados pela PR estão defasados em relação à comparação atual. **Nenhuma atualização da base/metadados foi feita nesta etapa**; a reconciliação permanece pendente de autorização separada.

### O que a CI comprova — e o que não comprova

A execução #115 comprova os checks automatizados do commit indicado: validação documental, instalação e validações Node/Nuxt (incluindo testes, typecheck e build), além dos testes em PostgreSQL 16 efêmero para migrations, movimentações de estoque, concorrência, RLS multi-tenant e papel restrito. Isso é evidência de CI em ambiente descartável, não homologação de banco hospedado, identidade, credenciais ou operação real.

O repositório contém uma fundação técnica de domínio monetário/estoque, serviços server-only, adapters PostgreSQL, migrations, FORCE RLS e função transacional de escrita com papel dedicado. Esses componentes e seus testes **não equivalem a um produto operacional**, nem comprovam PDV em uso, estabelecimento piloto, autenticação completa ou homologação de ponta a ponta.

### Pendências funcionais e de segurança

- **Emissor de sessão/identidade:** não há fluxo completo de cadastro/login nem emissor confiável integrado. O verificador JWT HS256 existente valida tokens recebidos; não os emite.
- **Sessões:** recuperação, revogação, rotação e ciclo de vida de sessão ainda precisam ser implementados e validados.
- **API autenticada:** faltam endpoints de produto/estoque integrados a uma identidade confiável e aos controles de segurança necessários.
- **Grants e role de backend:** a role restrita e seus privilégios precisam de revisão independente e homologação isolada antes de qualquer ativação. Não reutilizar grants de teste em produção sem revisão de privilégio mínimo.
- **RLS:** há migrations e testes automatizados em PostgreSQL efêmero. Isso não comprova RLS configurada/validada em banco hospedado; `app.tenant_id` não autentica o usuário e deve ser definido apenas por backend confiável.
- **Banco e migrations:** não houve aplicação de migrations em banco de produção nesta etapa. Qualquer integração futura exige ambiente isolado, credenciais e permissões revisadas.
- **Piloto/MVP:** descoberta do estabelecimento, critérios de aceite, operação real do PDV/estoque, requisitos fiscais de SC, treinamento e piloto continuam pendentes. Não declarar o produto pronto ou homologado antes dessas evidências.

### Registro consolidado de 15/12/2026

Os dois blocos de atualização de 15/12 que apareciam no início deste arquivo repetiam informações e divergiam sobre a reconciliação da branch e o estado da CI. Foram substituídos por este snapshot verificável. Permanecem como contexto histórico: a integração da PR #2 na `main` `7ebbb5d`, a atualização da branch documental e a validação posterior do HEAD `cfe611f` pela CI #115. O checkpoint de 15/12 não substitui os SHAs, a comparação e os resultados atuais registrados acima.

---

## Histórico e checkpoints anteriores

Os registros seguintes foram preservados como histórico. Datas, SHAs, resultados de CI, estados de branch e filas refletem as consultas e decisões documentadas na época. Quando um checkpoint diz “pendente”, “em execução” ou “não confirmado”, isso não deve ser reinterpretado retroativamente à luz de execuções posteriores.

### Registro legado: status e fila de execução

**Atualizado:** 2026-11-15. **DEFINIDO:** documentação e diretrizes. **PLANEJADO:** implementação do produto. **A VALIDAR:** necessidades do piloto, fiscal e compatibilidade da stack.

## Estado verificado
- Documentação oficial existe no repositório.
- Nenhuma funcionalidade de PDV, estoque ou autenticação foi comprovada implementada nesta revisão documental.
- Branch de trabalho: `chore/agent-execution-workflow`.

## Fila priorizada
| Prioridade | Tarefa | Estado | Dependência |
|---|---|---|---|
| P0 | Formalizar execução autônoma, limites e retomada | Validada | Arquivos e PR #1; CI no commit 493863e: sucesso |
| P1 | Auditar árvore de código, scripts, dependências e CI | Em andamento | Repositório documental; package.json criado para testes Node, Nuxt ainda não configurado |
| P1 | Estabelecer CI mínimo de documentação/código conforme stack existente | Validada | Workflow #25 (43751117701) success: testes Python/Node, typecheck e build Nuxt |
| P1 | Validar arquitetura Cloudflare + Neon + ORM com prova técnica | Em andamento | Nuxt build validado no workflow #16; Cloudflare/Neon pendentes |
| P1 | Levantar processos e equipamentos do mercadinho | Bloqueada externamente | Entrevista/visita |
| P1 | Avaliar obrigações fiscais de SC | Bloqueada externamente | Especialista fiscal |
| P2 | Definir escopo de MVP com critérios de aceite | A validar | Descoberta |
| P2 | Implementar fundação multiempresa e autenticação | Em andamento | Migrations e RBAC puro criados; autenticação server-side ainda pendente |

## Regras de atualização
Registrar para cada tarefa: data, branch, commit, testes realmente executados, CI, riscos, pendências e próxima ação. Não declarar fases concluídas por mera documentação. Consultar `05-ROADMAP.md`.

## Riscos
Isolamento entre estabelecimentos, consistência offline, requisitos fiscais, custos de provedores e conectividade do piloto.

## Evidências da sessão
- Branch `chore/agent-execution-workflow`: adicionado `scripts/check_docs.py` e `.github/workflows/docs.yml`.
- Consulta ao HEAD `9ddefb6180ba7c357fdb9153b12802dcb889dfdb`: nenhuma execução de workflow e nenhum status de commit retornados; **não considerar CI aprovada**.
- Nenhum deploy ou alteração em produção.
- Próxima ação: verificar execução do workflow no GitHub e corrigir eventuais falhas; depois auditar demais arquivos e definir a fundação técnica conforme decisões pendentes.

## Retomada — 2026-11-15
- **Validado no GitHub:** execução Actions `43750265278`, job `validate` concluído com sucesso para o commit `493863e`.
- **Commits adicionais:** `711fce2` (testes unitários do validador) e `27843e5` (workflow executa testes).
- **CI do HEAD `27843e5`:** consulta inicial não retornou execução; **não afirmar testes aprovados nesse HEAD**.
- **Auditoria inicial:** `package.json` e `src/app.vue` não encontrados na branch principal; não presumir aplicação pronta. Issues abertas: nenhuma retornada na busca.
- **Próxima tarefa:** conferir execução dos novos testes no HEAD, corrigir falhas, completar inventário do repositório e preparar prova técnica da fundação.

## Execução adicional — domínio e CI
- CI `43750381101` no HEAD `0f45214`: **success**.
- Iniciado código de domínio em `src/domain/money.mjs`: centavos inteiros, multiplicação com BigInt e verificação de overflow; **não é PDV funcional**.
- Adicionados testes Node em `tests/money.test.mjs` e `package.json` mínimo sem dependências de terceiros; CI passou a executar `npm test`.
- **A VALIDAR:** política comercial de descontos, quantidades fracionárias/pesáveis, tributos e arredondamento. O módulo atual suporta apenas quantidades inteiras positivas.
- **Próxima ação:** confirmar CI do novo HEAD, corrigir falhas e iniciar a prova técnica do scaffold Nuxt/Cloudflare/Neon sem provisionamento de produção.

## Validação da fundação — evidência
- Workflow `43750516460` no commit `5d2d6aa`: **completed/success**; incluiu testes do validador, checagem documental e testes de domínio Node.
- A implementação monetária é isolada e ainda não está integrada a Nuxt, banco ou PDV. Regras fiscais e produtos por peso continuam **A VALIDAR**.
- Próxima prioridade: scaffold de aplicação, prova técnica Cloudflare/Neon e testes de autorização multiempresa, sem deploy de produção.

## Execução — scaffold Nuxt 4
- Criados `nuxt.config.ts`, `app/app.vue`, `app/pages/index.vue`, `app/assets/css/main.css`, `.gitignore` e `.env.example`.
- `package.json` atualizado para Nuxt 4.6.4, TypeScript e Vue TypeScript; Node >=22.21.0.
- Workflow configurado para instalar dependências e executar `npm run build` em CI, sem deploy.
- **Não validado:** instalação, build e compatibilidade Cloudflare/Neon; a página é apenas institucional, sem login, PDV ou armazenamento.
- **Próxima ação:** confirmar GitHub Actions do HEAD, corrigir erros de instalação/build e definir adapter Cloudflare após prova técnica.

## Retomada — CI Nuxt e guardas multiempresa
- GitHub Actions `43750712456` no commit `a6384c9`: **success**; testes Python, Node e build Nuxt aprovados.
- Implementado módulo de domínio `src/domain/tenant.mjs`, testes `tests/tenant.test.mjs` e documentação `docs/19-FUNDACAO-MULTITENANT.md`.
- CI passa a executar `npm run typecheck` antes de `npm run build`. **Ainda sem evidência de aprovação do novo HEAD**.
- **Limitação crítica:** guardas de domínio não são autenticação nem RLS; não disponibilizar endpoints multiempresa com dados reais.
- Próxima tarefa: confirmar typecheck e testes no novo HEAD; corrigir falhas; avançar para persistência e autorização server-side em ambiente de desenvolvimento.

## Ciclo em lote — 2026-11-15
- Auditoria: workflow #20 (`43750901624`) **failure** exclusivamente na etapa `Typecheck Nuxt`; testes Python, validação documental, instalação e testes Node passaram; build foi pulado.
- Correção: criado `tsconfig.json` e comando `nuxt prepare && nuxt typecheck`.
- Implementado domínio de estoque em `src/domain/inventory.mjs` com testes para entrada, saída, isolamento multiempresa, saldo insuficiente, overflow e dados inválidos.
- Criados `docs/20-ESTOQUE-DOMINIO.md` e `docs/21-PROVA-TECNICA-INFRA.md` para critérios e limitações.
- **Pendente:** confirmar testes, typecheck e build do HEAD atualizado; nenhuma migração, integração Neon, Cloudflare ou deploy.
- **Próximas 5 tarefas:** (1) validar CI do HEAD e corrigir erros; (2) verificar typecheck e build Nuxt; (3) estruturar esquema SQL multiempresa com constraints; (4) criar camada de repositório server-side com escopo derivado da sessão; (5) testar concorrência e idempotência de movimentos em banco de desenvolvimento.

## Fechamento de validação do lote
- Workflow #25 (`43751117701`) no commit `81cd5fa`: **completed/success**. Correção do typecheck confirmada no GitHub Actions.
- Nenhuma implantação ou alteração em produção. Próxima etapa permanece persistência transacional e autorização server-side; não confundir guardas puras com isolamento no banco.

## Ciclo de persistência — 2026-11-15
- Workflow #26 estava em execução na consulta inicial; conclusão não confirmada neste registro.
- Migrations `0001_initial.sql` e `0002_stock_posting.sql` criadas: entidades multiempresa, integridade referencial, função transacional de estoque com idempotência.
- Política RBAC pura e testes adicionados (`authorization.mjs`, `authorization.test.mjs`).
- Smoke SQL em `tests/postgres_smoke.sql` e job CI com PostgreSQL 16 efêmero: **job postgres-smoke aprovado no workflow #38**.
- Segurança: a função SQL não autentica o ator. NÃO expor execução a clientes; requer sessão verificada no servidor, privilégio mínimo e revisão de RLS.
- Próximas cinco tarefas: (1) corrigir CI PostgreSQL e typecheck se falharem; (2) adicionar testes de concorrência SQL; (3) implementar sessão e autorização server-side; (4) testar RLS/grants de menor privilégio; (5) integrar serviço de estoque ao banco de desenvolvimento, sem deploy.

## Verificação SQL — lote atual
- Workflow #37 falhou no smoke PostgreSQL por fechamento incorreto do bloco `DO $$` em arquivo de testes; correção enviada no commit `c774809`.
- Workflow #38: job `postgres-smoke` **success** em PostgreSQL 16 efêmero. Job de validação Nuxt ainda estava em execução na consulta; não declarar workflow integralmente aprovado antecipadamente.
- Não há Neon provisionado, autenticação real, RLS nem deploy. Próximo foco: concorrência e segurança de execução SQL.

## Ciclo de segurança e concorrência — 2026-11-16
- CI #40 (`43751598930`) do commit `ac31eb4`: **completed/success**.
- Migration `0003_lockdown.sql`: revoga execução da função de estoque do papel PUBLIC, exigindo grants explícitos em futura integração.
- Testes `postgres_security.sql` e `postgres_concurrency.sh`: verificação de ACL e 20 lançamentos paralelos em PostgreSQL efêmero, aguardando CI do novo HEAD.
- `src/server/stock-service.mjs`: contrato server-only que exige contexto de sessão verificado, RBAC e evita confiar em tenant/usuário enviados pelo cliente; testes adicionados. **Não é um endpoint nem autenticação funcional.**
- **Pendências:** CI do novo HEAD, revisão de segurança de grants/RLS, testes de replay concorrente, adapter Postgres parametrizado, autenticação real e integração Nuxt.
- **Próximas 5 tarefas:** (1) validar/corrigir CI PostgreSQL; (2) endurecer RLS e grants; (3) criar adapter parametrizado; (4) adicionar testes concorrentes de replay e saldo insuficiente; (5) implementar autenticação server-side com testes.

## Complemento do lote — replay concorrente
- CI #46: job PostgreSQL **success** (ACL e 20 entradas paralelas), testes Node e typecheck Nuxt **success**; build e conclusão global ainda em execução na última consulta.
- Teste de replay simultâneo com 10 requisições de mesma chave acrescentado em `tests/postgres_concurrency.sh`; **CI do novo HEAD pendente**.
- Próxima ação imediata: validar replay simultâneo na CI e corrigir eventual corrida. Depois, implementar adapter SQL e sessão real.

## Lote de continuidade — 2026-11-16 (adapter e contexto)
- Workflow #49 no commit `5ba90ca`: **completed/success**, incluindo smoke PostgreSQL e replay concorrente.
- `src/server/postgres-stock-adapter.mjs`: adaptador com parâmetros SQL `$1..$6`, validação de retorno e testes unitários. Não cria conexão nem expõe endpoint.
- `src/server/verified-context.mjs`: composição de contexto usando resolvedor de sessão e repositório de associação fornecidos pelo servidor, com testes de negação por padrão.
- Workflow de push em `main` ampliado para código, testes e migrations. Sem deploy.
- **Pendente:** CI do HEAD, provedor real de autenticação, implementação concreta dos adaptadores de sessão/associação, privilégios SQL mínimos, RLS e testes ponta a ponta.
- **Próximas 5 tarefas:** (1) confirmar CI do HEAD e corrigir falhas; (2) adicionar adapter de associação com consulta parametrizada; (3) implementar e testar autenticação criptográfica server-side; (4) aplicar política RLS com testes de isolamento; (5) expor API autenticada de estoque apenas após revisão de permissões.

- Complemento: `src/server/postgres-membership-adapter.mjs` consulta associação por `tenant_id` e `user_id` usando parâmetros SQL e rejeita respostas inconsistentes; testes Node adicionados. **Ainda sem autenticação real ou permissões DB de produção.**
- CI #54 para HEAD anterior `47533f4`: em execução na consulta. O commit mais recente do adaptador de associação aguarda CI.

## Lote de continuidade — 2026-11-19 (RLS e transações)
- CI #56 no commit `aeb9497`: **completed/success**.
- Migration `0004_tenant_rls.sql`: habilita e força RLS em associações, produtos, saldos e movimentos; política por `app.tenant_id`.
- `tests/postgres_rls.sql`: valida negação sem contexto e leitura isolada para duas empresas em role não proprietária. CI executa após os testes de concorrência.
- `src/server/tenant-transaction.mjs`: contexto tenant configurado por `set_config(..., true)` em conexão dedicada e transação, com rollback/release e testes.
- **Limitação de segurança:** a variável PostgreSQL `app.tenant_id` é modificável por clientes SQL; RLS não autentica o usuário. Somente backend confiável pode conectar. Grants para role restrita, provedor real de sessão e integração de endpoints permanecem pendentes.
- **CI do HEAD atual:** ainda não confirmada; testes SQL novos dependem de GitHub Actions.
- **Próximas cinco tarefas:** (1) validar e corrigir CI RLS; (2) testar escrita cross-tenant e grants mínimos; (3) conectar autenticação real server-side; (4) implementar integração transacional entre adapters e banco; (5) criar endpoints de produtos/estoque apenas com autorização verificada.

## Continuidade — 2026-11-19 (composição e segurança)
- Corrigido o delimitador do bloco PL/pgSQL em `tests/postgres_rls.sql` (commit `c0fb302`).
- Corrigida liberação de conexão inválida em `src/server/tenant-transaction.mjs`; adicionados testes de rollback em falha de commit.
- Implementado `src/server/stock-application.mjs`: composição de sessão verificada, consulta de associação e lançamento de estoque em uma única transação com contexto tenant; testes unitários adicionados.
- **Não há autenticação real nem endpoint HTTP**. A composição depende de um resolvedor externo confiável, e o banco ainda não tem grants de aplicação configurados.
- Na consulta, o GitHub não retornou workflow PR para o HEAD recente; **nenhum teste SQL novo foi confirmado em CI**. Próxima ação: executar CI na branch de trabalho e corrigir falhas.
- **Próximas cinco tarefas:** (1) executar/corrigir CI PostgreSQL e Node; (2) testar privilégios mínimos com role restrita; (3) integrar um provedor de autenticação confiável; (4) criar rotas de API autenticadas com proteção CSRF e validação; (5) validar integração com banco efêmero antes de provisionar desenvolvimento.

## Retomada operacional — 2026-11-19
- Busca de PRs confirmou que a PR #1 está **mesclada**. Aberta a PR **#2** como rascunho para validar mudanças posteriores; não executar novo merge sem aprovação.
- Novo fluxo de CI aceita push na branch `chore/agent-execution-workflow` e pull requests. O conector de runs PR ainda não retornou execução para o HEAD `18f5a2e` na consulta; **não presumir CI verde**.
- Próxima ação objetiva: consultar checks da PR #2; corrigir SQL/RLS ou testes Node se falharem. Se não houver execução, verificar GitHub Actions manualmente antes de habilitar integração real.

## Ciclo de 2026-11-19 — endurecimento de RLS
- PR #2 criada como rascunho após confirmação de que a PR #1 foi mesclada anteriormente.
- `tests/postgres_rls.sql` agora verifica que a falha de escrita entre empresas vem **especificamente da política RLS**, em vez de aceitar qualquer erro de permissão. Grants de teste são explícitos e revogados ao final.
- `src/server/stock-application.mjs` combina sessão verificada, associação e lançamento de estoque na mesma transação, sem endpoint HTTP.
- O conector GitHub não retornou execução CI para o HEAD desta rodada; **sem validação SQL concluída**. Não realizar merge até validar a PR #2.
- **Próximas cinco tarefas:** (1) obter execução CI e corrigir SQL; (2) testar RLS de memberships, saldos e movimentos; (3) implementar provedor de sessão seguro; (4) criar papel de DB com grants mínimos e teste de integração; (5) criar API somente após autenticação e CSRF.

## Ciclo de continuidade — 2026-11-19 (ampliação de testes)
- Expandido `tests/postgres_rls.sql` com fixtures e verificações de **quatro tabelas**: `products`, `tenant_memberships`, `stock_balances`, `stock_movements`. Os cenários cobrem ausência de contexto e seleção isolada de duas empresas.
- Expandido `tests/stock-application.test.mjs` para rejeitar associação de outra empresa, quantidade inválida e falha na resolução da sessão, sem executar a função SQL.
- **CI:** buscas de workflows e status do HEAD não retornaram execuções/checks. Esses novos testes ainda não foram confirmados por runner; PR #2 permanece rascunho.
- **Próximas cinco tarefas:** (1) investigar execução de Actions na PR #2; (2) validar scripts PostgreSQL 16 e corrigir falhas; (3) implementar role backend com privilégios mínimos e teste de integração; (4) conectar autenticação criptográfica real; (5) implementar endpoints autenticados após controles CSRF/rate limit.

## Ciclo de autenticação — 2026-11-19
- Implementado verificador de sessão Bearer JWT HS256 em `src/server/hmac-session.mjs` com HMAC e comparação segura, claims obrigatórias e TTL máximo de 1h. **É um verificador, não um sistema de login**.
- Testes de assinatura inválida, expiração, claims malformadas e integração do token assinado com a composição de estoque.
- `docs/23-AUTENTICACAO-SERVER.md` documenta limites: emissor confiável, revogação, role SQL restrita e validação de CI ainda pendentes.
- RLS de quatro tabelas e testes de estoque de ciclos anteriores seguem sem confirmação por PostgreSQL runner. Consultas de workflow do HEAD não retornaram execuções.
- **Próximas cinco tarefas:** (1) obter CI Node/PostgreSQL no GitHub Actions; (2) configurar role restrita em banco efêmero e testar grants; (3) integrar emissor de sessão com rotação/revogação; (4) adicionar rate limit e API autenticada; (5) validar UX e fluxos completos sem deploy de produção.

## Lote de segurança PostgreSQL — 2026-11-19
- Adicionado `tests/postgres_restricted_role.sql`, executado após `postgres_rls.sql`, com papel temporário `NOBYPASSRLS` e grants explícitos.
- Casos cobertos: lançamento autorizado no tenant A, replay idempotente e rejeição de lançamento para tenant B sob contexto A.
- Workflow PostgreSQL passa a incluir a etapa `Test restricted backend role stock posting`.
- **Não é configuração de produção:** role e grants existem apenas no banco efêmero de CI; nenhum banco Neon foi alterado.
- **Validação pendente:** ainda é necessário observar uma execução do workflow que inclua o novo teste; não considerar aprovado sem evidência.
- Próximas prioridades: (1) verificar execução e corrigir falhas SQL; (2) revisar limites e grants do papel backend; (3) integrar provedor real de identidade; (4) preparar rotas autenticadas e proteções HTTP; (5) validar fluxo completo em ambiente isolado.

## Ciclo de endurecimento — 2026-11-19 (UUID, JWT e contexto transacional)
- `withTenantTransaction` passa a exigir UUID PostgreSQL válido **antes** de adquirir uma conexão. Testes atualizados para UUID real e rejeição de identificadores opacos.
- O verificador HS256 rejeita tokens cuja expiração não seja posterior à emissão e cabeçalhos JWT que não sejam objetos. Testes de regressão adicionados.
- O teste SQL de role restrita verifica que o contexto `app.tenant_id` configurado via `set_config(..., true)` **não vaza após COMMIT**.
- Alterações commitadas na branch da PR #2. Sem alteração de produção.
- A consulta de workflows associada ao HEAD anterior continuou sem resultados; **a CI nova ainda precisa de validação real**.
- Próximas cinco tarefas: (1) confirmar workflow na PR #2; (2) corrigir qualquer falha Node/PostgreSQL; (3) revisar role backend e grants; (4) integrar emissor confiável com revogação; (5) criar API autenticada e proteções HTTP.

## Revisão de validação de entradas — 2026-11-19
- `src/server/stock-service.mjs` valida `productId` como UUID PostgreSQL e exige chave de idempotência sem espaços nas extremidades. Entradas inválidas são rejeitadas antes da chamada ao adaptador SQL.
- Fixtures de `tests/stock-service.test.mjs` migradas para UUID válido; novos cenários rejeitam produto inválido e chave não canônica.
- Teste JWT ajustado para adulteração determinística.
- **CI continua sem runs/status retornados pelo conector para HEAD consultado**; não presumir sucesso. PR #2 segue rascunho, sem merge nem deploy.
- Próximas tarefas: (1) executar Actions e analisar logs; (2) testar role SQL restrita no PostgreSQL 16; (3) selecionar emissor confiável com revogação; (4) adicionar endpoint autenticado após threat review; (5) implementar testes ponta a ponta em ambiente isolado.

## Auditoria GitHub/CI e política de autonomia — 2026-11-19
- Encontrada uma PR aberta da frente (`#2`), mantida como rascunho. Não criar PR duplicada.
- `AGENTS.md` e `CODEX-WORKFLOW.md` atualizados para lotes de 5–10 tarefas, commits coesos, reutilização de PR, squash/auto-merge condicionado a autorização, CI e revisões.
- Workflow `.github/workflows/docs.yml`: executa em **toda PR** (sem filtro de paths), push na `main` e disparo manual; cancela runs de PR obsoletos por concorrência e mantém validações de `main` sem cancelamento.
- O filtro de paths anterior poderia deixar checks obrigatórios pendentes em PRs que não correspondessem aos caminhos.
- Não foram modificados branch protection, rulesets, reviewers, deploys ou configurações Vercel.
- **Pendente:** confirmar nomes dos checks exigidos e as regras reais da `main`; o conector disponível não oferece leitura direta dessas proteções. A consulta de runs do HEAD não prova ausência de Actions porque filtra execuções por evento PR.
- **Bloqueio de integração:** PR #2 contém mudanças de autenticação e banco, exige CI verificável e revisão adicional; não marcar pronta ou mesclar até validação.

## Continuidade da auditoria de CI — 2026-11-19
- Implementado `tests/test_workflow_policy.py` (descoberto pelo `python -m unittest discover`) para garantir checks em toda PR, push somente na `main`, cancelamento apenas de PR, permissões mínimas e presença dos jobs/testes críticos.
- Criado `docs/24-AUDITORIA-GITHUB-CI.md` com checklist para rulesets, branch protection, checks obrigatórios, diagnóstico de Actions e custos de CI/Vercel.
- O repositório **não possui `package-lock.json`** no branch auditado; o workflow usa `npm install`. Para builds reprodutíveis, gerar lockfile válido e trocar para `npm ci` em lote posterior, após testar a instalação.
- Consulta de runs do HEAD anterior retornou vazio; a API do conector cobre apenas runs de PR, portanto o resultado **não comprova** ausência de CI.
- **Pendente:** obter logs e checks reais, validar a nova suíte, ler regras efetivas da `main` com permissão adequada, revisar alterações de autenticação/banco antes de merge. PR #2 segue rascunho.

## Instalação reprodutível na CI — 2026-11-23

- Na PR #2, o `package-lock.json` foi gerado com `npm install --package-lock-only` e versionado. A CI usa `npm ci` e a etapa temporária de upload do lockfile foi removida.

## Segurança transacional — 2026-11-29
- Execução 44961599033 confirmada: jobs validate e postgres-smoke concluídos com sucesso no lote anterior.
- Conexões com BEGIN ou ROLLBACK malsucedido são descartadas via release(true), conforme contrato node-postgres. Três testes unitários adicionais cobrem descarte e reutilização segura.
- Teste SQL verifica ausência de privilégios de escrita excessivos em produtos, memberships e histórico de movimentos.
- Nova CI pendente de confirmação; PR #2 permanece draft. Próximo: validar novo HEAD, revisar provisionamento de role backend e integração de identidade/revogação. Nenhuma alteração de produção.

## Correção da CI e privilégios — 2026-11-29
- Run 46301632176: validate aprovado (testes, typecheck, build); postgres-smoke falhou exclusivamente no novo bloco de permissões por delimitador SQL incorreto. Migrações, concorrência e RLS passaram.
- Corrigidos delimitadores de abertura e fechamento; ampliada verificação de atributos da role, TRUNCATE/TRIGGER e acesso às tabelas de identidade/estabelecimentos. Nenhuma permissão de produção alterada.
- Aguardando nova execução PostgreSQL; não considerar correção validada até resultado positivo. Próximo: provisionamento seguro e integração de identidade após CI.

## Escrita de estoque com privilégio mínimo

A PR #2 versiona a migração 0005 com proprietário de função sem login e sujeito a FORCE RLS. O cenário restrito valida escrita pela função, replay idempotente, negação de escrita SQL direta, negação para caixa e acesso cruzado. Provisionamento da identidade do backend, emissor de sessão, revisão de segurança e homologação permanecem pendentes.
