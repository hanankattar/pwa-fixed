const CACHE = 'guardiannet-v2';
const FILES = ['./', './index.html', './manifest.json', './icons/icon-192.png', './icons/icon-512.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES)));
  self.skipWaiting();
});

self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(keys =>
    Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k)))
  ));
  self.clients.claim();
});

self.addEventListener('fetch', e => {
  e.respondWith(
    caches.match(e.request).then(cached =>
      cached || fetch(e.request).then(res => {
        if (res.ok) caches.open(CACHE).then(c => c.put(e.request, res.clone()));
        return res;
      }).catch(() => caches.match('./index.html'))
    )
  );
});

self.addEventListener('push', e => {
  const d = e.data ? e.data.json() : { title: 'GuardianNet Alert', body: 'New safety alert nearby.' };
  e.waitUntil(self.registration.showNotification(d.title, {
    body: d.body, icon: './icons/icon-192.png',
    vibrate: [200, 100, 200]
  }));
});

self.addEventListener('sync', e => {
  if (e.tag === 'sync-reports') e.waitUntil(syncReports());
});

async function syncReports() {
  const queue = JSON.parse(localStorage.getItem('offline_reports') || '[]');
  for (const r of queue) {
    try {
      await fetch('./api/submit_report.php', {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(r)
      });
    } catch {}
  }
  localStorage.removeItem('offline_reports');
}
