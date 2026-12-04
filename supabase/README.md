# JobFlow AI — Supabase setup

Este esquema crea las tablas principales de JobFlow AI con RLS y almacenamiento privado/público.

## 1. Crear proyecto

1. Crea un proyecto en Supabase.
2. Abre **SQL Editor**.
3. Ejecuta `supabase/schema.sql`.
4. Activa **Email** y los proveedores OAuth deseados en Authentication > Providers.

## 2. OAuth

Añade estas URLs a Supabase > Authentication > URL Configuration:

- Site URL: la URL final de GitHub Pages.
- Redirect URLs: `https://TU-USUARIO.github.io/jobflow-ai/`

Para Google/GitHub, registra los Redirect URIs configurados por Supabase.

## 3. Configuración del navegador

Define las variables al desplegar mediante un endpoint seguro o reemplázalas mediante configuración de build. Nunca publiques `service_role`, claves privadas ni secretos.

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

## 4. Tablas

- `profiles`: datos profesionales del usuario
- `jobs`: vacantes
- `applications`: solicitudes
- `saved_searches`: búsquedas guardadas
- `interviews`: práctica de entrevistas
- `cv_backups`: respaldos del currículum

Todas las tablas privadas usan Row Level Security.

## 5. Storage

- `avatars`: público
- `documents`: privado, organizado por `/{user_id}/...`
