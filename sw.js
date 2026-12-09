// JobFlow AI - Service Worker
// Cuando cambies archivos de la app, sube el número de versión (v1 -> v2)
// para que los teléfonos descarguen la versión nueva.
var CACHE = "jobflow-v39";

var SHELL = [
  "./",
  "./index.html",
  "./cv-studio.html",
  "./resume-import.html",
  "./account.html",
  "./interview.html",
  "./publicar.html",
  "./perfil.html",
  "./derechos.html",
  "./ingles.html",
  "./donar.html",
  "./manifest.json",
  "./icon-192.png",
  "./icon-512.png",
  "./apple-touch-icon.png"
];

// 1) Instalación: guarda los archivos básicos para usarlos sin internet.
self.addEventListener("install", function (event) {
  event.waitUntil(
    caches.open(CACHE)
      .then(function (cache) { return cache.addAll(SHELL); })
      .then(function () { return self.skipWaiting(); })
  );
});

// 2) Activación: borra cachés de versiones anteriores.
self.addEventListener("activate", function (event) {
  event.waitUntil(
    caches.keys()
      .then(function (keys) {
        return Promise.all(
          keys.filter(function (k) { return k !== CACHE; })
              .map(function (k) { return caches.delete(k); })
        );
      })
      .then(function () { return self.clients.claim(); })
  );
});

// 3) Peticiones: primero internet (para ver siempre lo más nuevo);
//    si no hay conexión, usa lo guardado.
self.addEventListener("fetch", function (event) {
  var req = event.request;
  if (req.method !== "GET") { return; }

  var url = new URL(req.url);
  if (url.origin !== self.location.origin) { return; } // solo archivos de nuestra app

  event.respondWith(
    fetch(req)
      .then(function (res) {
        if (res && res.ok) {
          var copy = res.clone();
          caches.open(CACHE).then(function (cache) { cache.put(req, copy); });
        }
        return res;
      })
      .catch(function () {
        return caches.match(req).then(function (cached) {
          return cached || caches.match("./index.html");
        });
      })
  );
});
