# Despliegue de JobFlow AI en GitHub Pages

Sitio: https://unlimitedgabo-station.github.io/jobflow-ai/

## Qué hace el despliegue
El archivo `.github/workflows/pages.yml` publica el sitio con GitHub Actions:
1. Copia los archivos de la app (sin `.git`, `.github` ni `.md`).
2. Crea `supabase-config.js` con la URL y la clave **pública** de Supabase.
3. Sube y publica el resultado en GitHub Pages.

Se ejecuta al actualizar `main` o a mano (Actions → *Deploy JobFlow AI to GitHub Pages* → Run workflow).
Si faltan las variables de Supabase, el sitio se publica igual con la configuración vacía y la app usa su alternativa local.

### Cómo se conectan las páginas
- `account.html` e `interview.html` cargan `supabase-config.js`.
- **Con variables definidas:** el archivo deja la configuración pública lista y ambas páginas se conectan solas. Esa configuración reemplaza la que alguien haya escrito a mano en su navegador.
- **Sin variables:** nada cambia; `account.html` sigue mostrando el formulario para escribir la URL y la clave pública.
- La carpeta `supabase/` (SQL) y `pages.yml` no se publican en el sitio.

## Seguridad (léelo antes de configurar)
- **Solo** se usa la URL del proyecto y la clave **pública** (`anon` / `publishable`).
- **NUNCA** uses `service_role` ni claves que empiecen con `sb_secret_`. El despliegue se detiene con un error si detecta una.
- La clave pública se ve en el navegador de cualquiera: es normal, pero **solo es segura si activaste Row Level Security (RLS)** en tus tablas de Supabase.
- Si una clave secreta se expuso alguna vez, regenérala en Supabase.
- No pegues claves en este repositorio, en issues ni en chats.

## Configuración (en este orden)
1. **GitHub → Settings → Secrets and variables → Actions → pestaña Variables → New repository variable**
   - `SUPABASE_URL` = `https://TU-PROYECTO.supabase.co`
   - `SUPABASE_ANON_KEY` = tu clave pública
2. **Supabase → Authentication → URL Configuration**
   - Site URL: `https://unlimitedgabo-station.github.io/jobflow-ai/`
   - Redirect URLs: `https://unlimitedgabo-station.github.io/jobflow-ai/account.html`,
     `https://unlimitedgabo-station.github.io/jobflow-ai/interview.html`
     (o con comodín: `https://unlimitedgabo-station.github.io/jobflow-ai/**`)
3. Fusiona el Pull Request a `main` (solo cuando lo hayas revisado).
4. **GitHub → Settings → Pages → Source → GitHub Actions.** Hazlo después de fusionar.
5. Actions → Run workflow, y revisa que termine en verde.

## Probar
- Abre el sitio, instala/actualiza la PWA y entra a `account.html`.
- Si el sitio se ve viejo, cierra la app por completo y ábrela otra vez.

## Volver atrás
Settings → Pages → Source → *Deploy from a branch* → `main` / `(root)`.

## Texto para agregar al final de README.md
```
## Despliegue
Ver [DEPLOYMENT.md](DEPLOYMENT.md) para publicar en GitHub Pages y configurar Supabase (solo claves públicas).
```
