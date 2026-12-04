# JobFlow AI

Plataforma gratuita para organizar la búsqueda de empleo, crear un currículum y practicar entrevistas. Aplicación estática compatible con GitHub Pages.

## Funciones actuales

- Página principal bilingüe (español/inglés), adaptable a móvil e instalable como PWA.
- Seguimiento de solicitudes y creador de CV con almacenamiento local.
- **Cuenta y sincronización con Supabase:** abre [`account.html`](./account.html) para iniciar sesión, sincronizar el perfil, buscar vacantes, guardar búsquedas y gestionar solicitudes y respaldos de CV en la nube.
- Configuración de esquema, políticas RLS y Storage en [`supabase/schema.sql`](./supabase/schema.sql), con instrucciones en [`supabase/README.md`](./supabase/README.md).

## Activar sincronización

1. Crea un proyecto Supabase y ejecuta `supabase/schema.sql` en SQL Editor.
2. En Supabase > Authentication > URL Configuration, agrega la URL publicada de `account.html` a las URLs permitidas.
3. Activa los proveedores de acceso que quieras usar en Authentication > Providers.
4. Publica el sitio y abre `account.html`. Introduce la URL del proyecto y la clave **pública** `anon`/`publishable`.
5. No uses `service_role` en el navegador. La configuración que introduces se guarda en el almacenamiento local de ese dispositivo.

GitHub Pages sirve los archivos estáticos; Supabase proporciona autenticación, base de datos y Storage. Las alertas automáticas por correo y la generación de IA en servidor requieren configuración adicional de Supabase Edge Functions/proveedor externo.
