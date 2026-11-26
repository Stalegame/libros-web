# libros-web

Frontend del Catálogo de Libros. **Vue 3 + Vite + TypeScript + Vue Router**.

| Ruta | Vista | Endpoint |
| --- | --- | --- |
| `/` | ListaView | `GET /api/libros` |
| `/libros/:id` | DetalleView | `GET /api/libros/:id` |
| `/nuevo` | NuevoView | `POST /api/libros` |

La URL del backend **nunca** está escrita en el código: se lee de
`VITE_API_URL` (`.env.development` en local, `.env.production` en la VM).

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

## Producción (VM lab-front)

```bash
git clone <URL_REPO_WEB> && cd libros-web
chmod +x deploy-front.sh
./deploy-front.sh <IP_BACK>
```

El script fija `VITE_API_URL=http://<IP_BACK>:3000/api` en `.env.production`,
compila, copia `dist/` a `/var/www/libros` y configura Nginx con `try_files`.

### Manual

```bash
echo "VITE_API_URL=http://<IP_BACK>:3000/api" > .env.production
npm ci && npm run build
sudo mkdir -p /var/www/libros && sudo cp -r dist/* /var/www/libros/
```

Configuración de Nginx (`/etc/nginx/sites-available/default`):

```
server {
    listen 80;
    root /var/www/libros;
    index index.html;
    location / { try_files $uri $uri/ /index.html; }
}
```

Luego `sudo nginx -t && sudo systemctl restart nginx`.

> `try_files` evita el 404 al recargar `/nuevo` o `/libros/1`.
> Si cambia la IP del backend, hay que **recompilar** (`VITE_API_URL` se fija en
> tiempo de build).
