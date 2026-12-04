-- JobFlow AI core database schema
-- Run this in Supabase SQL Editor.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  headline text,
  location text,
  phone text,
  summary text,
  skills text[] not null default '{}',
  avatar_url text,
  cv_language text not null default 'es' check (cv_language in ('es', 'en')),
  availability text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.jobs (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users(id) on delete set null,
  title text not null,
  company text not null,
  location text,
  modality text check (modality in ('remote', 'hybrid', 'onsite')),
  employment_type text,
  salary_min integer,
  salary_max integer,
  currency text default 'USD',
  description text not null,
  requirements text[] not null default '{}',
  skills text[] not null default '{}',
  url text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.applications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  job_id uuid references public.jobs(id) on delete set null,
  position text not null,
  company text not null,
  job_url text,
  status text not null default 'saved' check (status in ('saved', 'applied', 'interview', 'offer', 'rejected')),
  notes text,
  applied_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.saved_searches (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  query text,
  location text,
  modality text,
  employment_type text,
  created_at timestamptz not null default now()
);

create table if not exists public.interviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  role text,
  language text not null default 'es' check (language in ('es', 'en')),
  question text not null,
  answer text,
  feedback text,
  score integer check (score between 0 and 100),
  created_at timestamptz not null default now()
);

create table if not exists public.cv_backups (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default 'Currículum principal',
  content jsonb not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists jobs_active_created_idx on public.jobs(is_active, created_at desc);
create index if not exists jobs_title_company_idx on public.jobs(title, company);
create index if not exists applications_user_status_idx on public.applications(user_id, status);
create index if not exists saved_searches_user_idx on public.saved_searches(user_id);

alter table public.profiles enable row level security;
alter table public.jobs enable row level security;
alter table public.applications enable row level security;
alter table public.saved_searches enable row level security;
alter table public.interviews enable row level security;
alter table public.cv_backups enable row level security;

create policy "Profiles are readable by owner" on public.profiles for select using (auth.uid() = id);
create policy "Profiles can be inserted by owner" on public.profiles for insert with check (auth.uid() = id);
create policy "Profiles can be updated by owner" on public.profiles for update using (auth.uid() = id);

create policy "Active jobs are public" on public.jobs for select using (is_active = true);
create policy "Owners can manage jobs" on public.jobs for all using (auth.uid() = owner_id);

create policy "Applications are private" on public.applications for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Saved searches are private" on public.saved_searches for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Interviews are private" on public.interviews for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "CV backups are private" on public.cv_backups for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles(id, full_name, avatar_url)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name', ''), new.raw_user_meta_data->>'avatar_url')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true), ('documents', 'documents', false)
on conflict (id) do update set public = excluded.public;

create policy "Avatar images are public" on storage.objects for select using (bucket_id = 'avatars');
create policy "Users can upload their avatar" on storage.objects for insert with check (bucket_id = 'avatars' and auth.uid()::text = (storage.foldername(name))[1]);
create policy "Users can update their avatar" on storage.objects for update using (bucket_id = 'avatars' and auth.uid()::text = (storage.foldername(name))[1]);
create policy "Users can delete their avatar" on storage.objects for delete using (bucket_id = 'avatars' and auth.uid()::text = (storage.foldername(name))[1]);

create policy "Users can read their documents" on storage.objects for select using (bucket_id = 'documents' and auth.uid()::text = (storage.foldername(name))[1]);
create policy "Users can upload their documents" on storage.objects for insert with check (bucket_id = 'documents' and auth.uid()::text = (storage.foldername(name))[1]);
create policy "Users can update their documents" on storage.objects for update using (bucket_id = 'documents' and auth.uid()::text = (storage.foldername(name))[1]);
create policy "Users can delete their documents" on storage.objects for delete using (bucket_id = 'documents' and auth.uid()::text = (storage.foldername(name))[1]);
