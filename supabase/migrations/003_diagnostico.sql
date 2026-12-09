-- JobFlow AI — Diagnóstico previo a la migración 003 (PR #5)
-- Correr en Supabase > SQL Editor ANTES de 003_audit_hardening.sql.
-- Solo lectura: no modifica nada.

-- A) ¿Existe la tabla donations y tiene RLS activado?
select relname, relrowsecurity as rls_enabled
from pg_class
where relnamespace = 'public'::regnamespace and relname = 'donations';

-- B) TODAS las políticas actuales de donations (comando, roles, condición).
--    Revisar cualquier INSERT/UPDATE/DELETE/ALL para anon o authenticated:
--    la migración 003 las elimina todas y deja solo SELECT público.
select policyname, cmd, roles, qual, with_check
from pg_policies
where schemaname = 'public' and tablename = 'donations'
order by cmd, policyname;

-- C) Filas existentes (la migración NO las borra).
select count(*) as total_donaciones, coalesce(sum(amount), 0) as suma
from public.donations;

select id, name, amount, created_at
from public.donations
order by created_at desc
limit 20;

-- D) Políticas de jobs (detectar políticas permisivas abiertas que se
--    sumarían a "Owners can manage jobs").
select policyname, cmd, roles, qual, with_check
from pg_policies
where schemaname = 'public' and tablename = 'jobs'
order by cmd, policyname;

-- E) Tipo actual de las columnas de salario (debe pasar a numeric(10,2)).
select column_name, data_type, numeric_precision, numeric_scale
from information_schema.columns
where table_schema = 'public' and table_name = 'jobs'
  and column_name in ('salary_min', 'salary_max');

-- F) Vacantes que violarían las nuevas constraints (revisar antes de correr).
select id, title, salary_min, salary_max, url
from public.jobs
where char_length(title) > 160
   or char_length(company) > 160
   or char_length(description) > 4000
   or (salary_min is not null and salary_min not between 0 and 1000000)
   or (salary_max is not null and salary_max not between 0 and 1000000)
   or (salary_min is not null and salary_max is not null and salary_max < salary_min)
   or (url is not null and url !~* '^(https://|http://|mailto:|tel:)');

-- G) Duplicados que impedirían el índice único de cv_backups.
select user_id, title, count(*) as copias
from public.cv_backups
group by user_id, title
having count(*) > 1;
