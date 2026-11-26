# libros-web

Frontend del Catálogo de Libros. **Vue 3 + Vite + TypeScript + Vue Router**.

| Ruta | Vista | Endpoint |
| --- | --- | --- |
| `/` | ListaView | `GET /api/libros` |
| `/libros/:id` | DetalleView | `GET /api/libros/:id` |
| `/nuevo` | NuevoView | `POST /api/libros` |

La URL del backend **nunca** está escrita en el código: se lee de
`VITE_API_URL` (`.env.development` en local, variable de entorno en producción).

## Requisitos

- Node.js 22 LTS y npm

## Desarrollo local (Consola 2)

Con el backend corriendo en el puerto 3000:

```bash
npm install
npm run dev        # http://localhost:5173
```

`.env.development` contiene:

```
VITE_API_URL=http://localhost:3000/api
```

## Scripts

| Comando | Qué hace |
| --- | --- |
| `npm run dev` | Servidor de desarrollo Vite en el puerto 5173 |
| `npm run build` | Verifica tipos (`vue-tsc`) y compila a `dist/` |
| `npm run preview` | Sirve `dist/` localmente para probar el build |

## Build de producción + Nginx

```bash
# 1. Fijar la URL del backend para el build
echo "VITE_API_URL=http://localhost:3000/api" > .env.production

# 2. Compilar
npm install
npm run build        # genera dist/

# 3. Servir dist/ con Nginx (puerto 80)
#    Copiar dist/ al root de Nginx y usar try_files para el router:
#    location / { try_files $uri $uri/ /index.html; }
```

> `try_files` evita el 404 al recargar `/nuevo` o `/libros/1`.
> `VITE_API_URL` se fija en tiempo de build: si cambia la IP/URL del backend,
> hay que volver a compilar.

## Despliegue gratis en Render (Static Site)

1. En <https://render.com> → **New → Static Site** → conecta este repositorio.
2. **Build Command:** `npm install && npm run build`
3. **Publish Directory:** `dist`
4. **Environment → Add Environment Variable:**
   - `VITE_API_URL` = URL del backend + `/api` (ej. `https://libros-api.onrender.com/api`)
5. **Create Static Site**.

El archivo `public/_redirects` (`/* /index.html 200`) hace que las rutas de
Vue Router funcionen al recargar o entrar directo a `/nuevo` o `/libros/1`.

## Despliegue en una VM Linux (opcional)

```bash
git clone <URL_REPO_WEB> && cd libros-web
chmod +x deploy-front.sh
./deploy-front.sh <IP_BACK>
```
