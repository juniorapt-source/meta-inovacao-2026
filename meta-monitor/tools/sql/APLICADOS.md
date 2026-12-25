# `tools/sql/` — o que já rodou em produção

Índice, não migration tooling: uma linha por script, o que ele faz, quando José rodou (ou
devia rodar) no SQL Editor do Supabase, e o estado atual. Fonte: `CHANGELOG.md` (histórico
em prosa) e os planos de execução em `docs/`. Onde a prosa não deixava 100% claro que o
script rodou de fato (em vez de só ter sido gerado/instruído), está marcado abaixo.

Ordem: cronológica, mais antigo primeiro. "Estado atual" é sobre **hoje** — um script pode
ter sido aplicado e depois revertido ou substituído por outro.

| Script | Data (rodado ou instruído) | Estado atual | Nota |
|---|---|---|---|
| `2026-08_nucleos.sql` | — | ✅ aplicado | Golden record 0.1 — tabela + RLS + trigger + seed dos 5 núcleos. |
| `2026-08_coletivos.sql` | — | ✅ aplicado | Golden record 0.2 — seed Comitê/URC/Coordenadores/Gestores/Soluções. |
| `2026-08_canais.sql` | — | ✅ aplicado | Golden record 0.3 — unifica `data/canais.js` + `CANAIS_URC`, preserva slug. |
| `2026-08_pessoas_golden.sql` | — | ✅ aplicado | Golden record 1.3 (junto com `coletivos_gerencia_ui.sql`) — `ALTER meta_inovacao_pessoas` + `CREATE meta_inovacao_pessoa_papeis`. |
| `2026-08_coletivos_gerencia_ui.sql` | — | ✅ aplicado | Golden record 1.3, ver acima. |
| `2026-08_projetos_nucleo_id.sql` | — | ✅ aplicado | Camada 2, item 2.1 — 28/28 conferido. |
| `2026-08_projeto_representantes.sql` | — | ✅ aplicado | Camada 2, item 2.2 — 34/35 (1 placeholder sem par, documentado). |
| `2026-08_urc_lideranca_pessoa_id.sql` | — | ✅ aplicado | Camada 2, item 2.3 — 3/3. |
| `2026-08_urc_canais_fk.sql` | — | ✅ aplicado | Camada 2, item 2.4 — 11/11 nos dois FKs. |
| `2026-08_plano_responsaveis.sql` | — | ✅ aplicado | Camada 2, item 2.6 — 61/61. |
| `2026-08_corsario_status_fk.sql` | — | ✅ aplicado | Camada 2, item 2.7 — 27/27, zero órfãos. |
| `2026-08_plano.sql` | v0.19.0 (2026-08-13), gerado; instruções de ativação em v0.20.0 | ✅ aplicado | `CHANGELOG.md` gera o script "não executado" e depois instrui a ordem de rodar (plano → agenda → proteção de escrita → auditoria). A migração seguinte (`migracao_modo_edicao.sql`) já assume essas 4 rodadas — sem elas o site não teria saído do fallback local. |
| `2026-08_agenda.sql` | v0.19.0 (2026-08-13), gerado; ativação em v0.20.0 | ✅ aplicado | Mesma cadeia do item acima (roda junto com `plano.sql`, não depende de ordem entre os dois). |
| `2026-08_protecao_escrita.sql` | v0.19.0 (2026-08-13), gerado; ativação em v0.20.0 | ⚠️ aplicado, depois substituído | Modelo original de token compartilhado (role `anon` + header `x-cc-token`). Substituído pelo modelo `authenticated + cc_eh_editor()` na v0.29.0 e revertido para o mesmo formato (token novo) por `2026-08_reverte_para_token_compartilhado.sql` na v0.30.0 — hoje o modelo é token compartilhado de novo, mas não literalmente este script (o token mudou). |
| `2026-08_auditoria.sql` | v0.19.0 (2026-08-13), gerado; ativação em v0.20.0 | ✅ aplicado (diagnóstico) | Cria a auditoria (`meta_inovacao_audit_log`/`cc_audit()`) que as migrações seguintes (`migracao_modo_edicao.sql` e adiante) já assumem existir. |
| `2026-08_migracao_modo_edicao.sql` | v0.20.0 (2026-08-13) | ✅ aplicado | Cria `meta_inovacao_pessoas`, `meta_inovacao_projetos`, `meta_inovacao_urc_lideranca`, `meta_inovacao_urc_canais_responsaveis`. `editor.html`/`participantes.html`/`projetos.html` já leem/gravam essas tabelas em produção desde então. |
| `2026-08_remover_salas_empreendedor.sql` | — | ✅ aplicado | `corsario_status` — iniciativa fora do portfólio removida. |
| `2026-08_corsario_edicao.sql` | 2026-08-18 (v0.28.0, e antes) | ✅ aplicado | Libera SELECT/INSERT/UPDATE de `corsario_status` (não libera DELETE — pendência conhecida, ver `2026-08_corrige_escrita_corsario.sql`). |
| `2026-08_corrige_escrita_projetos.sql` | 2026-08-18 | ✅ aplicado | Corrige `GRANT`/policy de `meta_inovacao_projetos` que tinham divergido em produção (causa do "Sem permissão de escrita" ao criar projeto). |
| `2026-08_corrige_escrita_corsario.sql` | 2026-08-18 (v0.28.0) | ✅ aplicado | Mesma correção, espelhada pra `corsario_status` (causa do 406 ao editar o Corsário). |
| `2026-08_corrige_escrita_select_autenticado.sql` | — | ✅ aplicado | `docs/PLANO_CANVA_OFICINAS.md` cita como precedente já ocorrido ("já aconteceu neste projeto de a policy de SELECT faltar e a tela quebrar em produção") — corrige policy de SELECT ausente sob o modelo autenticado. |
| `2026-08_auth_escrita.sql` | Fase 1 da migração de auth, rodado "há um tempo" antes da v0.29.0 (2026-08-19) | ⚠️ aplicado, depois revertido | Cria a allowlist `meta_inovacao_editores` + `cc_eh_editor()` e migra as policies de escrita pro modelo `authenticated`. Revertido por `2026-08_reverte_para_token_compartilhado.sql` (v0.30.0, 2026-08-20). |
| `2026-08_auth_escrita_cadastro_editor.sql` | v0.29.0 (2026-08-19) | ✅ aplicado (efeito revertido) | Cadastra o primeiro editor (JR.) na allowlist. A allowlist continua no banco (vazia de uso) depois da reversão — não foi desfeito, só ficou sem função. |
| `2026-08_auth_escrita_completa.sql` | v0.29.0 (2026-08-19) | ⚠️ aplicado, depois revertido | Fecha as 4 tabelas que a Fase 1 tinha deixado de fora (`corsario_status`, `meta_inovacao_projetos`, `meta_inovacao_matriz_demandas`, `plano_acao_atividades`) pro modelo `authenticated`. Revertido junto com `auth_escrita.sql` na v0.30.0. |
| `2026-08_reverte_para_token_compartilhado.sql` | v0.30.0, 2026-08-20 | ✅ aplicado — **modelo atual** | Volta as 9 tabelas do esquema pro token compartilhado (`cc_token_*`, role `anon`), com token novo (o anterior tinha vazado em capturas/Git). É o modelo de escrita em produção hoje. |
| `2026-08_canva_leitura_aberta.sql` | 2026-08-21 | ✅ aplicado | Troca a policy de SELECT autenticado do Canva por leitura aberta. |
| `2026-08_canva_demandas.sql` | — (antes de 21/08) | ✅ aplicado | Cria `meta_inovacao_canva_demandas` — tabela, índices, RLS, funções de gravação. |
| `2026-08_canva_demandas_fk.sql` | 23/08/2026 | ✅ aplicado | Golden record 2.5 — adiciona as 4 FKs (núcleo, canal, facilitador, responsável) e popula. |
| `2026-08_matriz_celulas.sql` | — | ✅ aplicado | Golden record 3.1 — `CREATE meta_inovacao_matriz_celulas`, 32/32 células migradas. |
| `2026-08_corsario_status_nucleo_id_recuperacao.sql` | — | ✅ aplicado | Camada 5, item 5.8 — recuperação de `nucleo_id` de `corsario_status`. |
| `2026-08_canva_grupo_local.sql` | 28/08/2026 | ✅ aplicado | Melhorias de navegação, item 3.14 — conferido em produção (`coluna=1, funcao=1, indice=1`), ensaiado contra PostgreSQL 16 real antes de rodar. |
| `2026-08_auditoria_fk_final.sql` | roda sob demanda | — (diagnóstico) | Só leitura — não é migração. É o script do guardrail de FK (Camada 5, D1 deste débito técnico) rodado manualmente por José no SQL Editor a cada auditoria. |
| `2026-08_matriz_celulas_diagnostico.sql` | roda sob demanda | — (diagnóstico) | Só leitura — 17 checagens de schema/RLS/realtime da Matriz. Não é migração. |
| `2026-10_fluxo_dados.sql` | 16/10/2026 (projeto `wdygbfrmewlaffjsfyoi`) | ✅ aplicado | Frente Fluxo de dados (Projeto Corso, v0.31.0): 5 tabelas `fluxo_dados_*` (sistemas, rotas, paineis, painel_rotas, encaminhamentos) + 3 views (matriz, rotas_lacunas, paineis_prontidao). Policies deste script eram ABERTAS; o patch2 as substitui. **Desvio do padrão — ver nota abaixo.** |
| `2026-10_fluxo_dados_patch1.sql` | 16/10/2026 (projeto `wdygbfrmewlaffjsfyoi`) | ✅ aplicado | Só troca a view `fluxo_dados_rotas_lacunas`: "indefinido" (dois `a_definir` ou dois vazios) passa a contar como lacuna. Sem mexer em tabela ou dado. |
| `2026-10_fluxo_dados_patch2.sql` | 16/10/2026 (projeto `wdygbfrmewlaffjsfyoi`) | ✅ aplicado | Endurece as policies das 5 tabelas pro padrão do repo: leitura pública (`cc_select_publico`), escrita só com `x-cc-token` (`cc_token_insert/update`); `cc_token_delete` só em `fluxo_dados_painel_rotas` (desvincular). Token lido de uma policy existente — não está no arquivo. Ordem: principal, patch1, patch2. |
| `2026-10_fluxo_dados_patch3.sql` | 16/10/2026 (projeto `wdygbfrmewlaffjsfyoi`) | ✅ aplicado | `fluxo_dados_rotas.outras_fontes` (text[]), tabela `fluxo_dados_rota_destinos` (vários destinos por rota e momento; policies: SELECT público, INSERT/DELETE com `x-cc-token`, sem UPDATE) e view `fluxo_dados_rotas_lacunas` lendo os destinos da tabela nova (lacuna por conjuntos). `existe_outra_fonte` e `sistema_destino_*_id` ficam, deprecadas. Ordem: depois do patch2. |
| `2026-10_fluxo_dados_patch4.sql` | 16/10/2026 (projeto `wdygbfrmewlaffjsfyoi`) | ✅ aplicado | `fluxo_dados_paineis.link_painel` (text, opcional, check `http(s)://`). Ordem: depois do patch3. |
| `2026-11_fluxo_dados_patch5.sql` | 05/11/2026 (projeto `wdygbfrmewlaffjsfyoi`) | ✅ aplicado | Cadastra o sistema "Sistema próprio" (`sistema_proprio`, tipo `outro`, id fixo igual ao do snapshot). A tela só o oferece em "Destino hoje". Ordem: depois do patch4. Idempotente. |
| `2026-11_iniciativa_links.sql` | 05/11/2026 (projeto `wdygbfrmewlaffjsfyoi`) | ✅ aplicado | Conferido: 3 policies (`cc_select_publico`, `cc_token_insert`, `cc_token_update`). Páginas Painéis e Sites (v0.33.0): cria `meta_inovacao_iniciativa_links` (uma linha por iniciativa e tipo `site`/`painel`), RLS padrão (SELECT público, INSERT/UPDATE com `x-cc-token`, token lido de policy existente), `updated_at` e `cc_audit`. Sem ele as duas páginas abrem com a edição desligada. |
| `2026-11_projetos_visibilidade.sql` | 05/11/2026 (projeto `wdygbfrmewlaffjsfyoi`) | ✅ aplicado | Conferido: `corsario_sem_projeto` = 0. Cadastro de projetos como fonte única: 7 colunas `exibir_*` em `meta_inovacao_projetos` (Corsário, Sites, Painéis, Fluxo de dados, Atividades, Matriz, Canva); na 1ª vez, `exibir_corsario` = false para quem não estava no Corsário; iniciativas só do Corsário viram projetos; `corsario_status.projeto_id` preenchido pelo nome. Ensaiado em PostgreSQL 16 local. |
| `2026-11_projeto_id_ligacao.sql` | 25/12/2026 (projeto `wdygbfrmewlaffjsfyoi`) | ✅ aplicado | Ligação por `projeto_id` nas tabelas que guardavam o projeto só pelo nome: cria a coluna (FK) em `plano_acao_atividades`, `fluxo_dados_rotas` e `fluxo_dados_paineis`, e a FK em `meta_inovacao_iniciativa_links.projeto_id`; preenche pelo nome; gatilho `cc_resolver_projeto_id` (gravação sem id ganha o id pelo nome) e gatilho `cc_propagar_nome_projeto` (renomear projeto leva o nome novo às 4 tabelas e a `meta_inovacao_canva_demandas.projeto`; `SECURITY DEFINER`, porque o site não tem UPDATE no Canva). Conferência 5b lista nomes órfãos (deve dar 0). Ensaiado em PostgreSQL 16 local (rename, insert só com nome, 2ª rodada, colisão de nome desfaz o rename). Ordem: depois de `2026-11_projetos_visibilidade.sql`. Sem ele, as telas casam pelo nome como antes.. **Conferido em 25/12/2026:** 5c devolveu os 5 gatilhos esperados (`cc_resolver_projeto_id` nas 4 tabelas + `cc_propagar_nome_projeto` em `meta_inovacao_projetos`). A 5b devolveu 10 linhas em 3 nomes órfãos, tratadas por `2026-12_projeto_id_orfaos.sql`. Demorou alguns minutos por fila de lock no `ALTER TABLE`, não por volume. |
| `2026-10_fluxo_dados_limpeza_zz_teste.sql` | 16/10/2026 (projeto `wdygbfrmewlaffjsfyoi`) | ✅ aplicado | Remove o resíduo do teste de escrita da v0.32.0 (3 linhas `zz_teste`, já desativadas). |
| `2026-11_iniciativa_links_paineis_multiplos.sql` | 05/11/2026 (projeto `wdygbfrmewlaffjsfyoi`) | ✅ aplicado | Conferido: coluna `descricao` existe e a restrição `meta_inovacao_iniciativa_links_tipo_iniciativa_uq` sumiu (0 linhas). Painéis v0.34.0: coluna `descricao` + troca a restrição única `(tipo, iniciativa)` por índice único parcial só em `tipo = 'site'` (painel passa a aceitar várias linhas por iniciativa). Sem policy/GRANT novo. Ordem: depois de `2026-11_iniciativa_links.sql`. |
| `2026-11_iniciativa_links_portal_sebrae.sql` | 06/11/2026 | ✅ aplicado | Conferido: coluna `portal_sebrae` existe. Sites v0.40.0 — nova coluna de check "Está no Portal Sebrae", ao lado de "Formulário de captura de lead" (`alter table ... add column`, `boolean not null default false`). Sem policy/GRANT novo. Ordem: depois de `2026-11_iniciativa_links.sql`. |
| `2026-11_iniciativa_links_origem_foco.sql` | 12/11/2026 | ✅ aplicado | Conferido: coluna `origem_foco` existe. Painéis v0.41.0 — nova coluna de texto livre `origem_foco` ("Origem no Foco"), ao lado de "Responsável pela manutenção" (`alter table ... add column`, `text`, sem default). Sem policy/GRANT novo. O script base (`2026-11_iniciativa_links.sql`) já cria a coluna direto, pra quem está montando o banco do zero. Ordem: depois de `2026-11_iniciativa_links.sql`. |
| `2026-11_iniciativa_links_migracao_powerbi.sql` | 12/11/2026 | ✅ aplicado | Conferido: índice `meta_inovacao_iniciativa_links_prioridade_migracao_uq` existe. Painéis v0.42.0 — 3 colunas novas sobre a migração pro Power BI: `prioridade_migracao` (inteiro, com índice único parcial — dois painéis não podem dividir a mesma ordem), `responsavel_migracao_pessoa_id`/`responsavel_migracao` (outra pessoa, convive com o responsável pela manutenção) e `link_novo_powerbi` (link, mesmo CHECK de `link`). Sem policy/GRANT novo. O script base (`2026-11_iniciativa_links.sql`) já cria as colunas e o índice direto, pra quem está montando o banco do zero. Ordem: depois de `2026-11_iniciativa_links.sql`. |
| `2026-11_iniciativa_links_id.sql` | 12/11/2026 | ✅ aplicado | Painéis v0.43.0 — nova coluna de texto livre `identificador` ("ID"), entre "Origem no Foco" e "Prioridade de migração" (`alter table ... add column`, `text`, sem default). Sem policy/GRANT novo. O script base (`2026-11_iniciativa_links.sql`) já cria a coluna direto, pra quem está montando o banco do zero. Ordem: depois de `2026-11_iniciativa_links.sql`. |
| `2026-09_remover_dxp_agenda.sql` | 09/09/2026 (data do commit — confirmar com José) | ✅ aplicado | Soft-delete dos encontros da DXP (`canal = 'dxp'`, Ciclos 1 e 2) em `meta_inovacao_agenda_encontros`: a oficina "Estratégia DXP" saiu da agenda por decisão do José (set/2026). O mesmo commit removeu `c1-dxp`/`c2-dxp` de `data/agenda.js`. O canal DXP em si não é tocado. Indexado retroativamente em 25/12/2026 (tinha escapado do índice). |
| `2026-09_corsario_status_delete.sql` | 30/09/2026 (data do commit — confirmar com José) | ✅ aplicado | `GRANT DELETE ON corsario_status TO anon, authenticated` — remover um projeto no editor faz soft-delete em `meta_inovacao_projetos`, mas `corsario.html` monta a lista a partir de `corsario_status` (sem `deleted_at`), então `js/db-corsario.js#removerIniciativa` precisa apagar de verdade. A trigger `cc_audit_corsario_status` registra o DELETE. Indexado retroativamente em 25/12/2026. |
| `2026-11_iniciativa_links_sites_multiplos.sql` | 06/11/2026 (data do commit — confirmar com José) | ✅ aplicado | Sites v0.39.0 — derruba o índice único parcial que limitava `tipo = 'site'` a uma linha por iniciativa; os dois tipos passam a aceitar vários links. Remover = soft delete pela policy de UPDATE existente. Nenhuma policy/GRANT muda. Indexado retroativamente em 25/12/2026. |
| `2026-12_projeto_id_orfaos.sql` | 25/12/2026 (projeto `wdygbfrmewlaffjsfyoi`) | ✅ aplicado | Liga ao cadastro os 3 nomes que a conferência 5b de `2026-11_projeto_id_ligacao.sql` deixou com `projeto_id` nulo. José conferiu o cadastro e decidiu: "Prêmio Startups" → **Prêmio Sebrae Startups** (rename, 3 linhas), "MEI + Inovador" → **MEI Inova Mais** (rename, 3 linhas), "ALI Academy" → **saiu do portfólio, fica nulo** (4 linhas, resposta correta e não pendência). Nas duas tabelas do Fluxo o `projeto_id` é sempre ligado e o texto só reescrito onde não colide com a restrição única.. **Conferido em 25/12/2026:** a conferência final devolveu uma única linha — `plano_acao_atividades | ALI Academy | 4` —, exatamente o esperado: os 6 vínculos dos dois renames entraram e só o órfão por decisão permanece. |

### Desvio do padrão de tabela (frente Fluxo de dados)

As tabelas `fluxo_dados_*` **não seguem** dois itens de `PADRAO_TABELA.md`, por decisão
tomada no desenho do módulo (não é esquecimento):

- **Prefixo:** `fluxo_dados_`, e não `meta_inovacao_`.
- **Desativação:** coluna `ativo boolean` (desativar = `ativo = false`), e não `deleted_at`
  (soft delete por timestamp). Por isso também não têm `updated_by`, e `js/db-fluxo.js` não
  usa a fábrica `DB_BASE.criarWrapper` (que assume `deleted_at`/`updated_by`).
- Efeito no GRANT/DELETE: sem DELETE nas 4 tabelas principais; só `fluxo_dados_painel_rotas`
  tem DELETE (desvincular painel × rota). Triggers de auditoria (`cc_audit()`) ficaram
  adiados.

### `projeto_id` nulo que é resposta, não pendência

`plano_acao_atividades`: as 4 linhas de **"ALI Academy"** ficam com `projeto_id` nulo de
propósito — a iniciativa saiu do portfólio e não há projeto ativo a que pendurá-las
(decisão do José, 25/12/2026). As atividades continuam existindo e visíveis pelo texto.
Uma auditoria futura que rodar a conferência 5b de `2026-11_projeto_id_ligacao.sql` vai
reencontrar essas 4 linhas: é o esperado, não regressão.

## Como manter isto atualizado

Todo novo script em `tools/sql/` ganha uma linha aqui quando José confirmar que rodou (ou
que decidiu não rodar). Não precisa ser na mesma sessão que criou o script — só não deixar
acumular de novo o hábito de só documentar em prosa no `CHANGELOG.md`.
