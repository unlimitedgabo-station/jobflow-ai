# JobFlow AI

Plataforma gratuita para organizar la búsqueda de empleo, crear un currículum y practicar entrevistas. Aplicación estática compatible con GitHub Pages.

## Funciones

- Página principal bilingüe (español/inglés), adaptable a móvil e instalable como PWA.
- Seguimiento de solicitudes y creador de CV con almacenamiento local.
- [`resume-import.html`](./resume-import.html): importa PDF, DOCX, TXT o una foto del currículum (OCR en el navegador, también para PDF escaneados); extrae datos, rellena un borrador editable, lo guarda en el dispositivo o en tu cuenta (bucket privado `documents` + respaldo en `cv_backups`) y lo exporta para CV Studio. Se llega desde el botón «Subir mi currículum» de la sección Currículum.
- [`account.html`](./account.html): autenticación Supabase, perfil sincronizado, búsqueda de vacantes, búsquedas guardadas, solicitudes y respaldos de CV.
- [`interview.html`](./interview.html): preguntas de práctica en español e inglés, guía local basada en la estructura de respuesta e historial privado sincronizado.
- Esquema, RLS y Storage: [`supabase/schema.sql`](./supabase/schema.sql). Instrucciones: [`supabase/README.md`](./supabase/README.md).

## Importar un currículum

1. Abre `resume-import.html` desde el sitio publicado.
2. Selecciona un PDF con texto seleccionable, DOCX o TXT (máximo 10 MB). El procesamiento se realiza en el navegador; el archivo no se sube.
3. Revisa y corrige los campos extraídos; la estructura del documento puede afectar el resultado.
4. Guarda el borrador local y abre CV Studio para cargarlo, o descarga el respaldo JSON compatible.

Los PDF escaneados como imagen no se procesan con OCR en esta versión. Los lectores de PDF/DOCX se descargan desde CDN cuando se utilizan; TXT funciona sin esas bibliotecas.

## Activar sincronización

1. Crea un proyecto Supabase y ejecuta `supabase/schema.sql` en SQL Editor.
2. Ejecuta las migraciones en orden, incluida `supabase/migrations/002_cv_backup_unique.sql`.
3. En Supabase > Authentication > URL Configuration, agrega las URLs publicadas de `account.html` e `interview.html`.
4. Activa los proveedores que quieras usar en Authentication > Providers.
5. Publica el sitio. Abre `account.html`, introduce la URL del proyecto y la clave **pública** `anon`/`publishable`, y crea una cuenta o inicia sesión.
6. No uses `service_role` en el navegador. La configuración de Supabase se guarda solo en el almacenamiento local de ese dispositivo.

GitHub Pages sirve los archivos estáticos; Supabase proporciona autenticación y datos. Las alertas automáticas por correo y la generación de IA en servidor requieren configurar una Edge Function y un proveedor externo; no están habilitadas por esta app. El entrenador de entrevistas funciona con criterios locales transparentes y no evalúa probabilidades de contratación.
