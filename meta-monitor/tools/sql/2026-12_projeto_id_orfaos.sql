-- =====================================================================
-- 2026-12_projeto_id_orfaos.sql
-- Liga ao cadastro os 3 nomes que ficaram com projeto_id nulo depois de
-- 2026-11_projeto_id_ligacao.sql (conferência 5b daquele script).
--
-- ORDEM: depois de 2026-11_projeto_id_ligacao.sql (precisa da coluna projeto_id).
--
-- Contexto: o script da ligação preenche projeto_id casando pelo NOME e, por
-- desenho, não chuta — nome que não casa com projeto ativo fica nulo. A 5b
-- devolveu 10 linhas em 3 nomes. José conferiu o cadastro em 25/12/2026 e
-- decidiu caso a caso:
--
--   "Prêmio Startups"  → renomeado para "Prêmio Sebrae Startups"  → liga (3 linhas)
--   "MEI + Inovador"   → renomeado para "MEI Inova Mais"          → liga (3 linhas)
--   "ALI Academy"      → SAIU do portfólio                        → FICA NULO (4 linhas)
--
-- Sobre o ALI Academy: projeto_id nulo é a resposta certa, não pendência. As 4
-- atividades continuam existindo e visíveis pelo texto; não há projeto ativo a
-- que pendurá-las, e forçar o vínculo num projeto parecido falsearia o dado.
-- Se um dia a iniciativa voltar ao cadastro, o gatilho cc_resolver_projeto_id
-- NÃO repreenche linha antiga sozinho (ele age na gravação) — seria um update
-- no mesmo modelo dos de baixo.
--
-- As duas tabelas do Fluxo têm restrição única que inclui `iniciativa`:
-- fluxo_dados_rotas unique (iniciativa, tipo_dado, descricao) e
-- fluxo_dados_paineis unique (nome, iniciativa). Reescrever o texto pode colidir
-- com uma linha já gravada sob o nome novo. Por isso, nas duas, o projeto_id é
-- SEMPRE ligado e o texto só é reescrito onde não há colisão — o vínculo (que é
-- o que as telas passam a usar) nunca fica para trás por causa do texto.
--
-- Idempotente (só mexe em linha com projeto_id nulo e nome antigo). Atômico.
-- =====================================================================

begin;

-- 1) Prêmio Startups → Prêmio Sebrae Startups -------------------------
-- 1a) rotas: liga o id sempre
update public.fluxo_dados_rotas r
   set projeto_id = p.id
  from public.meta_inovacao_projetos p
 where p.deleted_at is null
   and p.iniciativa = 'Prêmio Sebrae Startups'
   and r.projeto_id is null
   and r.iniciativa = 'Prêmio Startups';

-- 1b) rotas: reescreve o texto só onde não colide com a unique
update public.fluxo_dados_rotas r
   set iniciativa = p.iniciativa
  from public.meta_inovacao_projetos p
 where p.id = r.projeto_id
   and p.iniciativa = 'Prêmio Sebrae Startups'
   and r.iniciativa = 'Prêmio Startups'
   and not exists (
     select 1 from public.fluxo_dados_rotas o
      where o.iniciativa = p.iniciativa
        and o.tipo_dado is not distinct from r.tipo_dado
        and o.descricao is not distinct from r.descricao
        and o.id <> r.id
   );

-- 1c) painéis: liga o id sempre (fluxo_dados_paineis tem unique (nome, iniciativa))
update public.fluxo_dados_paineis f
   set projeto_id = p.id
  from public.meta_inovacao_projetos p
 where p.deleted_at is null
   and p.iniciativa = 'Prêmio Sebrae Startups'
   and f.projeto_id is null
   and f.iniciativa = 'Prêmio Startups';

-- 1d) painéis: reescreve o texto só onde não colide com a unique (nome, iniciativa)
update public.fluxo_dados_paineis f
   set iniciativa = p.iniciativa
  from public.meta_inovacao_projetos p
 where p.id = f.projeto_id
   and p.iniciativa = 'Prêmio Sebrae Startups'
   and f.iniciativa = 'Prêmio Startups'
   and not exists (
     select 1 from public.fluxo_dados_paineis o
      where o.iniciativa = p.iniciativa
        and o.nome is not distinct from f.nome
        and o.id <> f.id
   );

-- 2) MEI + Inovador → MEI Inova Mais ----------------------------------
update public.plano_acao_atividades a
   set projeto_id = p.id, iniciativa = p.iniciativa
  from public.meta_inovacao_projetos p
 where p.deleted_at is null
   and p.iniciativa = 'MEI Inova Mais'
   and a.projeto_id is null
   and a.iniciativa = 'MEI + Inovador';

-- 3) ALI Academy: nada a fazer — ver cabeçalho.

commit;

-- ---------------------------------------------------------------------
-- Conferência (deve sobrar só ALI Academy, 4 linhas em plano_acao_atividades)
-- ---------------------------------------------------------------------
select 'plano_acao_atividades' as tabela, x.iniciativa, count(*) as linhas
  from public.plano_acao_atividades x
 where x.projeto_id is null and coalesce(x.iniciativa,'') <> ''
 group by 2
union all
select 'meta_inovacao_iniciativa_links', x.iniciativa, count(*)
  from public.meta_inovacao_iniciativa_links x
 where x.projeto_id is null and coalesce(x.iniciativa,'') <> ''
 group by 2
union all
select 'fluxo_dados_rotas', x.iniciativa, count(*)
  from public.fluxo_dados_rotas x
 where x.projeto_id is null and coalesce(x.iniciativa,'') <> ''
 group by 2
union all
select 'fluxo_dados_paineis', x.iniciativa, count(*)
  from public.fluxo_dados_paineis x
 where x.projeto_id is null and coalesce(x.iniciativa,'') <> ''
 group by 2;
