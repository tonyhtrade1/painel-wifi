// Cinemídia app: funciona mesmo com internet ruim (abre a última versão salva)
var CACHE = "cinemidia-app-v1";
var BASE = ["/app/", "/painel.html", "/local.html", "/manifest.webmanifest", "/img/logo.svg", "/img/tv.svg", "/img/icone-192.png", "/img/favicon.png"];
self.addEventListener("install", function (e) { e.waitUntil(caches.open(CACHE).then(function (c) { return c.addAll(BASE); }).catch(function () { })); self.skipWaiting(); });
self.addEventListener("activate", function (e) { e.waitUntil(caches.keys().then(function (ks) { return Promise.all(ks.filter(function (k) { return k.indexOf("cinemidia-app-") === 0 && k !== CACHE; }).map(function (k) { return caches.delete(k); })); }).then(function () { return self.clients.claim(); })); });
self.addEventListener("fetch", function (e) {
  var r = e.request, u = new URL(r.url);
  if (r.method !== "GET" || u.origin !== location.origin || u.pathname.indexOf("/tv/") === 0 || u.pathname.indexOf("/portal/") === 0) return;
  // sempre tenta a internet primeiro (pega a versão nova); sem internet, usa a cópia salva
  e.respondWith(fetch(r).then(function (resp) {
    if (resp.ok) { var cp = resp.clone(); caches.open(CACHE).then(function (c) { c.put(u.pathname === "/app/index.html" ? "/app/" : r, cp); }); }
    return resp;
  }).catch(function () { return caches.match(r, { ignoreSearch: true }).then(function (m) { return m || caches.match("/app/"); }); }));
});
