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
