/* Service worker de la Bitácora:
   1. Caché de estáticos (stale-while-revalidate) para ahorrar egress de Supabase.
   2. Notificaciones al celular (Web Push). */

const CACHE = "bitacora-v1";
const ESTATICOS = [
  "/index.html", "/config.publico.js", "/campos-entrada.js", "/campos-cancion.js",
  "/agenda-reglas.js", "/trivia.js", "/migraciones.js", "/sw.js",
  "/favicon.png", "/apple-touch-icon.png", "/icono-512.png", "/manifest.webmanifest",
  "/entrada/index.html", "/cancion/index.html", "/agenda/index.html", "/registro/index.html",
];
const CDN = [
  "fonts.googleapis.com", "fonts.gstatic.com",
  "cdn.jsdelivr.net", "unpkg.com",
];

function esEstatico(url) {
  if (url.origin === self.location.origin) return ESTATICOS.some(p => url.pathname === p || url.pathname === "/app" + p);
  return CDN.some(h => url.hostname === h || url.hostname.endsWith("." + h));
}

self.addEventListener("install", () => self.skipWaiting());
self.addEventListener("activate", (e) => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});

self.addEventListener("fetch", (e) => {
  const url = new URL(e.request.url);
  if (e.request.method !== "GET") return;
  if (!esEstatico(url)) return;
  e.respondWith(
    caches.open(CACHE).then(c =>
      c.match(e.request).then(cached => {
        const net = fetch(e.request).then(r => { if (r.ok) c.put(e.request, r.clone()); return r; }).catch(() => cached);
        return cached || net;
      })
    )
  );
});

/* ---------- Push ---------- */
self.addEventListener("push", (e) => {
  let d = {};
  try { d = e.data ? e.data.json() : {}; } catch (_) { d = { body: e.data ? e.data.text() : "" }; }
  e.waitUntil(self.registration.showNotification(d.title || "Bitácora Tiempo de Dios", {
    body: d.body || "", icon: "/icono-512.png", badge: "/favicon.png", tag: d.tag || undefined, data: { url: d.url || "/" },
  }));
});
self.addEventListener("notificationclick", (e) => {
  e.notification.close();
  const url = (e.notification.data || {}).url || "/";
  e.waitUntil(self.clients.matchAll({ type: "window", includeUncontrolled: true }).then((ws) => {
    for (const w of ws) if ("focus" in w) { if ("navigate" in w) w.navigate(url); return w.focus(); }
    return self.clients.openWindow(url);
  }));
});
