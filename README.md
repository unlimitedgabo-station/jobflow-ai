# JobFlow AI

Plataforma gratuita para organizar la búsqueda de empleo, crear un currículum y practicar entrevistas. Aplicación estática compatible con GitHub Pages.

## Funciones

- Página principal bilingüe (español/inglés), adaptable a móvil e instalable como PWA.
- Seguimiento de solicitudes y creador de CV con almacenamiento local.
- [`account.html`](./account.html): autenticación Supabase, perfil sincronizado, búsqueda de vacantes, búsquedas guardadas, solicitudes y respaldos de CV.
- [`interview.html`](./interview.html): preguntas de práctica en español e inglés, guía local basada en la estructura de respuesta e historial privado sincronizado.
- Esquema, RLS y Storage: [`supabase/schema.sql`](./supabase/schema.sql). Instrucciones: [`supabase/README.md`](./supabase/README.md).

## Activar sincronización

1. Crea un proyecto Supabase y ejecuta `supabase/schema.sql` en SQL Editor.
2. Ejecuta las migraciones en orden, incluida `supabase/migrations/002_cv_backup_unique.sql`.
3. En Supabase > Authentication > URL Configuration, agrega las URLs publicadas de `account.html` e `interview.html`.
4. Activa los proveedores que quieras usar en Authentication > Providers.
5. Publica el sitio. Abre `account.html`, introduce la URL del proyecto y la clave **pública** `anon`/`publishable`, y crea una cuenta o inicia sesión.
6. No uses `service_role` en el navegador. La configuración de Supabase se guarda solo en el almacenamiento local de ese dispositivo.

GitHub Pages sirve los archivos estáticos; Supabase proporciona autenticación y datos. Las alertas automáticas por correo y la generación de IA en servidor requieren configurar una Edge Function y un proveedor externo; no están habilitadas por esta app. El entrenador de entrevistas funciona con criterios locales transparentes y no evalúa probabilidades de contratación.
