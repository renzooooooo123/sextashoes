# Sexta Shoes

Tienda online de calzado con catálogo, carrito, checkout con **Mercado Pago Checkout Pro** y panel de administración para gestionar productos, fotos, precios, stock, textos, envíos y pedidos.

- **Tienda:** http://localhost:3000
- **Panel de administración:** http://localhost:3000/admin
- **Contraseña inicial del panel:** `sexta2026` (cambiala antes de publicar la tienda)

---

## 1. Inicio rápido (Windows)

1. Hacé doble clic en **`iniciar-tienda.cmd`**.
2. La primera vez instala las dependencias, compila la tienda y abre el navegador. Puede tardar uno o dos minutos.
3. Dejá la ventana negra abierta mientras usás la tienda. Para apagarla, cerrá esa ventana o presioná `Ctrl+C`.

El script usa el Node.js instalado en `%LOCALAPPDATA%\Programs\nodejs` (probado con Node 26.15.1) y, si no lo encuentra, el que esté instalado en el sistema. Se recomienda **Node 24 o superior**.

> **Sin credenciales de Mercado Pago cargadas** podés navegar el catálogo, usar el carrito y entrar al panel, pero el checkout va a responder que los pagos online no están configurados. Es el estado actual de la tienda hasta que agregues tu Access Token.

---

## 2. Configurar Mercado Pago para cobrar en tu cuenta

El dinero de cada venta se acredita **directamente en la cuenta de Mercado Pago dueña del Access Token**. La tienda no guarda datos de tarjetas: el cliente paga dentro del checkout seguro de Mercado Pago.

### Paso 1 — Access Token de producción

1. Entrá a <https://www.mercadopago.com.ar/developers/panel/app> con tu cuenta de Mercado Pago.
2. Creá una aplicación (o usá una existente).
3. Abrí **Credenciales de producción** y copiá el **Access Token** (empieza con `APP_USR-`).
4. Pegalo en el archivo `.env.local` de la carpeta del proyecto:

   ```env
   MP_ACCESS_TOKEN=APP_USR-tu-token-aqui
   ```

> No uses el *Public Key* ni el *Client Secret*: la tienda solo necesita el **Access Token**.
> Nunca compartas este archivo ni el token. No se carga desde el panel web a propósito, para que las credenciales no queden accesibles desde el navegador.

### Paso 2 — URL pública con HTTPS

Mercado Pago necesita una dirección pública para devolver al cliente a la tienda y enviar las notificaciones de pago.

1. Publicá la tienda con un dominio propio y HTTPS (ver sección 6).
2. En `.env.local` configurá:

   ```env
   APP_URL=https://tu-dominio.com
   ```

   Sin barra `/` al final.

En `http://localhost:3000` la tienda funciona para probar, pero no se envía `auto_return` ni `notification_url` a Mercado Pago (Mercado Pago no acepta URLs locales para webhooks).

### Paso 3 — Webhook y firma secreta

1. En el panel de desarrolladores de Mercado Pago, entrá a tu aplicación → **Webhooks / Notificaciones**.
2. Configurá la URL de notificación:

   ```text
   https://tu-dominio.com/api/webhooks/mercadopago
   ```

3. Seleccioná el evento **Pagos**.
4. Copiá la **Firma secreta** que muestra Mercado Pago y pegala en `.env.local`:

   ```env
   MP_WEBHOOK_SECRET=tu-firma-secreta
   ```

5. Reiniciá la tienda (cerrá la ventana de `iniciar-tienda.cmd` y volvé a abrirla).

La tienda valida la firma `x-signature` de cada notificación. Si `MP_WEBHOOK_SECRET` está vacío, las notificaciones se aceptan sin verificar su autenticidad; configuralo siempre antes de publicar.

### Paso 4 — Verificar en el panel

Entrá a **Panel → Configuración → Mercado Pago**. Los tres pasos tienen que figurar en verde:

1. Access Token de Mercado Pago cargado.
2. URL pública HTTPS configurada.
3. Firma secreta del webhook configurada.

Después hacé una compra real de prueba (por ejemplo, el producto más barato) y comprobá que:

- Mercado Pago te redirige y podés pagar.
- Al volver a la tienda el pedido aparece como **Pagado**.
- El pedido aparece en **Panel → Pedidos** y podés avanzar su etapa de preparación.
- El dinero figura en tu cuenta de Mercado Pago.

### Modo de prueba (opcional)

Para probar sin mover dinero real, creá una aplicación de prueba en Mercado Pago, usá un Access Token que empiece con `TEST-` y un usuario comprador de prueba. La tienda usa automáticamente el entorno de pruebas (`sandbox_init_point`). En ese caso el dinero no se acredita en tu cuenta real.

### Variables de entorno

Archivo `.env.local` (hay una plantilla en `.env.example`):

| Variable | Para qué sirve |
| --- | --- |
| `APP_URL` | URL pública de la tienda. En local: `http://localhost:3000`. En producción: `https://tu-dominio.com` (sin barra final). |
| `MP_ACCESS_TOKEN` | Access Token de Mercado Pago (`APP_USR-...` en producción, `TEST-...` en pruebas). |
| `MP_WEBHOOK_SECRET` | Firma secreta de Webhooks de Mercado Pago. |
| `ADMIN_PASSWORD` | Contraseña del panel `/admin`. |
| `ADMIN_SESSION_SECRET` | Cadena larga y aleatoria para firmar la sesión del administrador. |

Después de cambiar cualquier variable, **reiniciá la tienda**.

Para generar un nuevo `ADMIN_SESSION_SECRET`:

```bash
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"
```

---

## 3. Panel de administración

Entrá a <http://localhost:3000/admin> e ingresá con la contraseña de `ADMIN_PASSWORD`.

### Panel

Resumen de ventas acreditadas, pedidos pendientes, productos activos y productos con bajo stock, más accesos rápidos.

### Productos

- Crear, editar, ocultar y eliminar productos.
- Precio de venta y precio anterior opcional (muestra el descuento tachado).
- Stock y talle(s). Si el producto es de talle único, dejá el campo de talles vacío.
- Categoría (se usa para los filtros del catálogo; podés escribir una nueva).
- **Fotos:** subí imágenes desde tu dispositivo (JPG, PNG, WEBP, GIF o AVIF, hasta 8 MB cada una) o pegá una URL. Podés reordenar las fotos con las flechas; la primera es la principal. Las fotos subidas se guardan en `data/uploads/` y se sirven desde `/uploads/...`.
- Visibilidad en la tienda y producto destacado en la portada.
- Dirección web (slug) opcional; si queda vacía o repetida se genera automáticamente.

### Pedidos

- Buscar por número de pedido, cliente, email o teléfono, y filtrar por pendientes, pagados o cancelados.
- Ver el detalle: productos, total, datos del cliente, dirección o retiro, notas, estado del pago en Mercado Pago y notas internas.
- **Sincronizar con Mercado Pago:** consulta el pago del pedido (útil si el cliente pagó pero el webhook demoró).
- **Avanzar la etapa** de un pedido pagado: `Pagado` → `En preparación` → `Enviado` → `Entregado`.
- **Cancelar** un pedido impago: libera el stock reservado. Un pedido ya pagado no se puede cancelar desde el panel; se reembolsa desde Mercado Pago.
- Si Mercado Pago informa un **reembolso**, el pedido pasa a `Reembolsado`, se repone el stock y se agrega una nota interna.

### Configuración

- Textos de la portada: anuncio, título, texto de presentación, textos de secciones, etc.
- Imágenes principales de portada y banner (subir o pegar URL).
- Costo de envío y monto a partir del cual el envío es gratis (`0` desactiva el envío gratis).
- Retiro en showroom: activar/desactivar y dirección de retiro.
- Datos de contacto y redes (si quedan vacíos, no se muestran en la tienda).
- Estado de la conexión con Mercado Pago.

Los cambios de configuración y productos se reflejan en la tienda apenas se guardan.

---

## 4. Cómo funciona el pago

1. El cliente arma el carrito y completa sus datos en `/checkout`.
2. La tienda valida stock y datos, crea el pedido como **Pendiente**, reserva el stock y crea la preferencia en Mercado Pago.
3. El cliente es redirigido a **Mercado Pago Checkout Pro** para pagar.
4. El pago se confirma por alguna de estas vías:
   - **Webhook** de Mercado Pago (con firma verificada).
   - La **página de resultado** al volver del checkout (`/pago/exito/...`, `/pago/pendiente/...`, `/pago/error/...`), que consulta el pago.
   - El botón **Sincronizar** del panel.
5. Según el resultado:
   - **Aprobado:** el pedido pasa a **Pagado** y el stock queda descontado. Si el monto pagado es menor al total del pedido, no se marca como pagado y se deja una nota interna para revisar.
   - **Rechazado:** el pedido queda **Rechazado**, se libera el stock y el cliente puede reintentar el pago desde la página de resultado. Al reintentar se vuelve a reservar stock.
   - **Pendiente / en proceso:** el pedido sigue **Pendiente** y el stock continúa reservado hasta que Mercado Pago informe el resultado.
   - **Cancelado:** se libera el stock. Si el cliente igual completa el pago después, la tienda lo acredita como pagado (revisando stock disponible).
   - **Reembolsado:** se repone el stock una sola vez.
6. Si falla la creación de la preferencia en Mercado Pago (credenciales incorrectas, error del servicio), el pedido queda rechazado, se libera el stock y se muestra el error al cliente.

---

## 5. Datos, copias de seguridad y reinicio

| Ruta | Contenido |
| --- | --- |
| `data/sexta.sqlite` | Base SQLite con productos, configuración y pedidos. Se crea sola con el catálogo de ejemplo la primera vez. |
| `data/uploads/` | Fotos subidas desde el panel. |
| `.env.local` | Credenciales y configuración sensible. No se comparte ni se sube a repositorios. |
| `public/products/seed/` | Fotos de ejemplo del catálogo inicial. |

### Copia de seguridad

Con la tienda detenida, copiá la carpeta `data/` completa y tu `.env.local` a un lugar seguro. Para restaurar, reemplazá ambos por la copia.

### Reiniciar a los datos de ejemplo

Con la tienda detenida, borrá `data/sexta.sqlite` (y sus archivos `-wal` / `-shm` si existen) y la carpeta `data/uploads/`. Al iniciar de nuevo se crea la base con los 10 productos de ejemplo y la configuración original. **Se pierden todos los pedidos, productos y fotos subidas.**

### Fotos y derechos

Las fotos y los nombres de marca del catálogo inicial son de demostración (imágenes de Unsplash). Antes de vender, reemplazalos desde el panel por fotos propias o autorizadas y usá las marcas que tengas derecho a comercializar.

---

## 6. Publicar la tienda en internet

### Camino recomendado: Render (sin manejar servidores)

El proyecto ya incluye `render.yaml`, una receta que crea el servicio con su disco persistente de 1 GB y la versión de Node adecuada (`.node-version`).

1. Subí el proyecto a un repositorio de GitHub (podés usar GitHub Desktop; el archivo `.gitignore` deja afuera `node_modules`, `.next`, `data/` y `.env.local`).
2. Creá una cuenta en <https://render.com> y entrá a **New → Blueprint**.
3. Conectá tu GitHub, elegí el repositorio de la tienda y aplicá el Blueprint. Render pide una contraseña para `ADMIN_PASSWORD` (usá una nueva y fuerte) y genera solo `ADMIN_SESSION_SECRET`. Requiere tarjeta: el plan web de 0.5 CPU cuesta US$7/mes más US$0.25/mes por el disco de 1 GB.
4. Cuando termine el deploy, copiá la URL pública que muestra Render (por ejemplo `https://sexta-shoes.onrender.com`). La tienda y el panel (`/admin`) ya funcionan ahí con HTTPS.
5. En el servicio → **Environment**, agregá `APP_URL` con esa URL (sin barra final), `MP_ACCESS_TOKEN` con tu Access Token de producción y `MP_WEBHOOK_SECRET` con la firma secreta que configures en Mercado Pago (sección 2).
6. Volvé a **Panel → Configuración → Mercado Pago** y verificá que los tres pasos figuren en verde.

Los productos, pedidos y fotos que cargues en la tienda publicada viven en Render; no se copian solos desde tu PC. Para actualizar el código, subí los cambios a GitHub y Render vuelve a desplegar conservando el disco.

### Alternativa: servidor propio o VPS

La tienda necesita un servidor con **Node.js y disco persistente**, por ejemplo un VPS, o un servicio como Railway, o Fly.io con un volumen persistente montado en la carpeta `data/`.

**No la publiques en plataformas serverless (como Vercel o Netlify Functions):** la base SQLite y las fotos subidas se guardan en disco y se perderían o no serían compartidas entre instancias.

Pasos generales:

1. Copiá el proyecto al servidor (sin `node_modules/`, `.next/` ni `data/`).
2. Instalá dependencias y compilá:

   ```bash
   npm install
   npm run build
   ```

3. Configurá las variables de entorno en el servidor (o en `.env.local`): `APP_URL`, `MP_ACCESS_TOKEN`, `MP_WEBHOOK_SECRET`, `ADMIN_PASSWORD`, `ADMIN_SESSION_SECRET`.
4. Iniciá la tienda con `npm start` (por defecto en el puerto `3000`). Mantené una sola instancia.
5. Poné un proxy inverso con HTTPS delante (Caddy, Nginx, el proxy del proveedor) apuntando al puerto 3000.
6. Configurá el webhook en Mercado Pago con `https://tu-dominio.com/api/webhooks/mercadopago`.
7. Comprobá que `data/` esté en un volumen persistente y programá copias de seguridad.

### Scripts disponibles

| Comando | Descripción |
| --- | --- |
| `npm run dev` | Modo desarrollo con recarga automática. |
| `npm run build` | Compila la tienda para producción. |
| `npm start` | Inicia la tienda compilada. |
| `npm run typecheck` | Verifica los tipos de TypeScript. |

---

## 7. Problemas frecuentes

| Síntoma | Causa probable y solución |
| --- | --- |
| «Los pagos online no están configurados» | Falta `MP_ACCESS_TOKEN` en `.env.local` o no reiniciaste la tienda después de cargarlo. |
| El checkout devuelve error 502 al crear el pago | El Access Token es incorrecto, venció o no corresponde al entorno (producción vs. prueba). Revisá el token y reiniciá. |
| El pago se aprueba en Mercado Pago pero el pedido sigue pendiente | El webhook no llegó. Verificá `APP_URL` con HTTPS público, la URL del webhook, el evento «Pagos» y `MP_WEBHOOK_SECRET`. Mientras tanto, entrá al pedido y usá **Sincronizar**. |
| El webhook responde 401 | La firma no coincide: `MP_WEBHOOK_SECRET` no es la firma secreta correcta o cambió. Copiala de nuevo y reiniciá la tienda. |
| No aparecen fotos subidas después de publicar | El servidor no tiene disco persistente o se reinició sin volumen en `data/`. Montá un volumen persistente en `data/`. |
| No puedo entrar al panel | La contraseña es la de `ADMIN_PASSWORD` en `.env.local` (inicial: `sexta2026`). Si la cambiaste, reiniciá la tienda. |
| El puerto 3000 está ocupado | Ya hay otra tienda abierta. Cerrá la otra ventana o reiniciá la PC y volvé a ejecutar `iniciar-tienda.cmd`. |
| Quiero aplicar cambios de código | Detené la tienda y ejecutá `npm install` (si cambió `package.json`) y `npm run build`; después `iniciar-tienda.cmd`. |

---

## 8. Estructura del proyecto

```text
iniciar-tienda.cmd        Inicio rápido para Windows
.env.example              Plantilla de variables de entorno
data/                     Base SQLite y fotos subidas (se crea en tiempo de ejecución)
public/products/seed/     Fotos de ejemplo del catálogo inicial
src/app/(store)/          Tienda: inicio, catálogo, producto, checkout, resultado de pago
src/app/admin/            Panel de administración
src/app/api/              API: checkout, pedidos, webhooks, panel y uploads
src/app/uploads/          Entrega de las fotos subidas desde el panel
src/components/           Componentes de tienda y panel
src/lib/                  Base de datos, pedidos, Mercado Pago y utilidades
```
