-- Migration 002: support one named CV backup per account.
-- Required for account.html upsert(onConflict: 'user_id,title').
-- Resolve any existing duplicate titles for a user before applying if data exists.
create unique index if not exists cv_backups_user_title_uidx
  on public.cv_backups(user_id, title);
