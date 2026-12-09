-- JobFlow AI — Migración 003 (auditoría 2026-12-08)
-- Ejecutar en Supabase > SQL Editor. Revisar antes de correr en producción.
-- No contiene claves secretas.

-- 1) Donaciones: tabla del contador público (antes solo existía por SQL manual).
--    Lectura pública; NADIE puede insertar desde la app (ni usuarios registrados):
--    las donaciones se registran solo desde el SQL Editor / panel de Supabase.
--    Esto evita que cualquier cuenta infle el contador.
create table if not exists public.donations (
  id uuid primary key default gen_random_uuid(),
  name text check (name is null or char_length(name) <= 80),
  amount numeric not null check (amount > 0 and amount <= 100000),
  created_at timestamptz not null default now()
);
alter table public.donations enable row level security;
drop policy if exists "donations public read" on public.donations;
create policy "donations public read" on public.donations for select using (true);
drop policy if exists "donations insert authenticated" on public.donations;
-- (sin política de insert/update/delete: solo service_role / SQL Editor puede escribir)

-- 2) Vacantes: límites anti-abuso y URL segura.
alter table public.jobs
  add constraint jobs_title_len check (char_length(title) between 1 and 160),
  add constraint jobs_company_len check (char_length(company) between 1 and 160),
  add constraint jobs_description_len check (char_length(description) between 1 and 4000),
  add constraint jobs_salary_sane check (
    (salary_min is null or salary_min between 0 and 1000000) and
    (salary_max is null or salary_max between 0 and 1000000)),
  add constraint jobs_url_scheme check (
    url is null or url ~* '^(https://|http://|mailto:|tel:)');

-- 3) Respaldo de CV: índice único que el upsert (user_id,title) necesita.
--    (Equivale a la migración 002; idempotente.)
create unique index if not exists cv_backups_user_title_uidx
  on public.cv_backups (user_id, title);

-- 4) Perfil: impedir cambiar el id en un update.
drop policy if exists "Profiles can be updated by owner" on public.profiles;
create policy "Profiles can be updated by owner" on public.profiles
  for update using (auth.uid() = id) with check (auth.uid() = id);

-- 5) Vacantes: dueño explícito también en WITH CHECK (insert/update).
drop policy if exists "Owners can manage jobs" on public.jobs;
create policy "Owners can manage jobs" on public.jobs
  for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
