-- JobFlow AI — Migración 004 (BORRADOR, no ejecutar sin revisión)
-- Seguimiento inteligente: la empresa dueña de la vacante actualiza el
-- estado de las solicitudes ligadas a su vacante. Sin inventar revisiones:
-- "seen" solo cuando la empresa abre el currículum desde su panel.
alter table public.applications
  add column if not exists job_id uuid references public.jobs(id) on delete set null,
  add column if not exists employer_status text
    check (employer_status is null or employer_status in
      ('received','seen','review','interview','offer','rejected')),
  add column if not exists employer_updated_at timestamptz;

create table if not exists public.application_messages (
  id uuid primary key default gen_random_uuid(),
  application_id uuid not null references public.applications(id) on delete cascade,
  sender_id uuid not null,
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);
alter table public.application_messages enable row level security;
-- Políticas a revisar con diagnóstico antes de ejecutar:
-- candidato y empresa dueña de la vacante leen/escriben sus mensajes;
-- empresa actualiza solo employer_status de solicitudes de sus vacantes.

-- RLS: empresa dueña lee solicitudes de sus vacantes y actualiza
-- SOLO employer_status/employer_updated_at (verificar con diagnóstico
-- que no existan políticas permisivas previas en applications).
drop policy if exists "Employers read applications of own jobs" on public.applications;
create policy "Employers read applications of own jobs" on public.applications
  for select using (exists (select 1 from public.jobs j
    where j.id = applications.job_id and j.owner_id = auth.uid()));
drop policy if exists "Employers update status of own job applications" on public.applications;
create policy "Employers update status of own job applications" on public.applications
  for update using (exists (select 1 from public.jobs j
    where j.id = applications.job_id and j.owner_id = auth.uid()))
  with check (exists (select 1 from public.jobs j
    where j.id = applications.job_id and j.owner_id = auth.uid()));

-- Mensajes: candidato dueño de la solicitud o empresa dueña de la vacante.
drop policy if exists "Application participants read messages" on public.application_messages;
create policy "Application participants read messages" on public.application_messages
  for select using (exists (select 1 from public.applications a
    left join public.jobs j on j.id = a.job_id
    where a.id = application_messages.application_id
      and (a.user_id = auth.uid() or j.owner_id = auth.uid())));
drop policy if exists "Application participants send messages" on public.application_messages;
create policy "Application participants send messages" on public.application_messages
  for insert with check (sender_id = auth.uid() and exists (
    select 1 from public.applications a
    left join public.jobs j on j.id = a.job_id
    where a.id = application_messages.application_id
      and (a.user_id = auth.uid() or j.owner_id = auth.uid())));
