// Nom du cache : on change le numéro (v2, v3...) quand on modifie les fichiers
const CACHE = 'kafoden-v1';

// Seuls fichiers gardés en cache (jamais de pages personnelles)
const FICHIERS = ['/offline.html', '/icons/icon1.png'];

// 1) Installation : on enregistre la page hors-ligne dans le cache
self.addEventListener('install', (event) => {
    event.waitUntil(
        caches.open(CACHE).then((cache) => cache.addAll(FICHIERS))
    );
});

// 2) Chaque requête : réseau d'abord, page hors-ligne si échec
self.addEventListener('fetch', (event) => {
    // On ne traite que les navigations (changement de page)
    if (event.request.mode === 'navigate') {
        event.respondWith(
            fetch(event.request).catch(() => caches.match('/offline.html'))
        );
    }
    // Autres requêtes (CSS, images, API) : on laisse le navigateur faire
});