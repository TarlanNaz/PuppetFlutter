const cachePrefix = 'puppet-shell-';
const cacheName = cachePrefix + 'v1';
const indexUrl = new URL('index.html', self.registration.scope).href;

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    await cache.add(new Request(indexUrl, { cache: 'reload' }));
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys
      .filter((key) => key.startsWith(cachePrefix) && key !== cacheName)
      .map((key) => caches.delete(key)));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  const url = new URL(request.url);
  if (request.method !== 'GET' || url.origin !== self.location.origin ||
      !url.href.startsWith(self.registration.scope)) return;

  if (request.mode === 'navigate') {
    event.respondWith(fromNetworkOrCache(event, indexUrl));
    return;
  }
  event.respondWith(fromNetworkOrCache(event, request));
});

async function fromNetworkOrCache(event, key) {
  try {
    const response = await fetch(event.request);
    if (response.ok && response.status !== 206) {
      const copy = response.clone();
      event.waitUntil(caches.open(cacheName)
        .then((cache) => cache.put(key, copy))
        .catch(() => {}));
    }
    return response;
  } catch (error) {
    const cache = await caches.open(cacheName);
    const saved = await cache.match(key);
    if (saved) return saved;
    throw error;
  }
}
