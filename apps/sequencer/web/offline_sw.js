'use strict';

// Keeps the app usable with no network. Every file is fetched from the
// network first, so a deployed update is seen at once, and the copy kept here
// is used only when the network fails. Nothing from other sites is kept, and
// nothing but GET requests is touched, so calendar and map calls are never
// answered from here.
const CACHE = 'sequencer-offline-v1';

const skip = (url) =>
  url.startsWith('canvaskit/') || url.endsWith('.dart') || url.endsWith('.log');

async function precache() {
  const cache = await caches.open(CACHE);
  const urls = ['./', 'index.html', 'sqlite3.wasm', 'drift_worker.js'];
  try {
    const r = await fetch('precache_manifest.json', { cache: 'reload' });
    if (r.ok) {
      const manifest = await r.json();
      for (const e of manifest.entries || []) if (!skip(e.url)) urls.push(e.url);
    }
  } catch (_) {
    // Without the manifest the files are kept as the page loads them.
  }
  await Promise.allSettled(urls.map((u) => cache.add(new Request(u, { cache: 'reload' }))));
}

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(precache());
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      for (const k of await caches.keys()) if (k !== CACHE) await caches.delete(k);
      await self.clients.claim();
    })(),
  );
});

// The page lists what it has loaded, which is what this browser needs, such
// as the CanvasKit build it picked.
self.addEventListener('message', (event) => {
  if (!event.data || event.data.type !== 'cache-loaded') return;
  event.waitUntil(
    (async () => {
      const cache = await caches.open(CACHE);
      const mine = (u) => new URL(u, self.location.href).origin === self.location.origin;
      await Promise.allSettled(
        (event.data.urls || []).filter(mine).map((u) => cache.add(u)),
      );
    })(),
  );
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET' || request.headers.has('range')) return;
  if (new URL(request.url).origin !== self.location.origin) return;
  event.respondWith(
    (async () => {
      try {
        const response = await fetch(request);
        if (response.ok) {
          const cache = await caches.open(CACHE);
          cache.put(request, response.clone());
        }
        return response;
      } catch (error) {
        const hit = await caches.match(request, { ignoreSearch: request.mode === 'navigate' });
        if (hit) return hit;
        if (request.mode === 'navigate') {
          const page = (await caches.match('index.html')) || (await caches.match('./'));
          if (page) return page;
        }
        throw error;
      }
    })(),
  );
});
