'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"assets/AssetManifest.bin": "08139eb97f87bcf467beafdf85a7a62e",
"assets/AssetManifest.bin.json": "231f293d7d453c0945d0f77289c4b5c5",
"assets/assets/benar.aac": "ce124655c4578342351167a42163e37d",
"assets/assets/bgm1.mp3": "0497368b3ab32079b8e35c12b1a6f233",
"assets/assets/bgm2.mp3": "af899d09d05bd858627fa630433a16f7",
"assets/assets/bgm3.mp3": "9fe35e80c89c82c2e4781cf296115b34",
"assets/assets/kulit.png": "bbd115e39183df374928dd21b80916f3",
"assets/assets/lukabakar.png": "c4bb09e04d0eeeca57753aace78f8ff8",
"assets/assets/lukaberdarah.png": "9368a64792f9fdc2236eb6f0d27d4132",
"assets/assets/lukakilir.png": "c804d8fcecbc06093db9bd288b70d893",
"assets/assets/lukakotor.png": "d2f05f22032c0257dbbf192e9ca59cd7",
"assets/assets/lukamata.png": "c11d279c7b0a44e31495c2bc2d55d100",
"assets/assets/lukamemar.png": "ad9765f98e5a2543ee25ffc8a22a36e2",
"assets/assets/lukapatah.png": "278d8f5023184b9a0fb8f45af86e233a",
"assets/assets/lukasobek.png": "521cc4ff5bc3df987e6a53b2459d1ef7",
"assets/assets/maskot1.png": "d046c0274dc26e5347edf3e9f9b5e77a",
"assets/assets/maskot2.png": "c36a5344ff2b352ba7a8702f4d4bcd72",
"assets/assets/mulai.aac": "8042324aa0516a51f0d94741a69cd067",
"assets/assets/orangjatoh.png": "fa7a4a905b0195412392915e6bc1020f",
"assets/assets/orangmimis.png": "7d2a2784cea59b1d6dbb46dd108c8b85",
"assets/assets/orangp3k.png": "292aeb86e359253491bfc4e75e1c61db",
"assets/assets/orangpingsan.png": "e80736e8492eec2d5dfe06042a012bbf",
"assets/assets/orangsedih.png": "e2ff4b5616e7080b06173e453935013d",
"assets/assets/salah.aac": "b038e051d89453705e9eaa3268c36f49",
"assets/assets/sealesai.aac": "f17532a7446b83e27e8d6ca932172b5f",
"assets/assets/toolair.png": "4b4f8b01e7b1e60d45f9a2b230125ffa",
"assets/assets/toolambulans.png": "764944b0ed754fa02f0262de6024c3bc",
"assets/assets/toolbidai.png": "401152bc44c6af5487cee04190207816",
"assets/assets/toolkasa.png": "94a8388f8d4a9bcc00f927a6293de86f",
"assets/assets/toolkompres.png": "b9cdcdf916f69a989321b2d679afd964",
"assets/assets/toolplester.png": "411efcb6c5304da477bbf21b89f2cc46",
"assets/assets/toolsabun.png": "50adae13965c7245bf5d5e66b0b948f9",
"assets/assets/toolsartang.png": "29f0ae0ce5345611b14f9742c2e160f5",
"assets/assets/wassap.aac": "24f19e2383295e83b8b86c730b3b6013",
"assets/FontManifest.json": "dc3d03800ccca4601324923c0b1d6d57",
"assets/fonts/MaterialIcons-Regular.otf": "6b772d7c55732a019af7f1f3bb282343",
"assets/NOTICES": "7362880dfa8108c8fc7b90a6e021f4c3",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "33b7d9392238c04c131b6ce224e13711",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"assets/shaders/stretch_effect.frag": "40d68efbbf360632f614c731219e95f0",
"canvaskit/canvaskit.js": "8331fe38e66b3a898c4f37648aaf7ee2",
"canvaskit/canvaskit.js.symbols": "a3c9f77715b642d0437d9c275caba91e",
"canvaskit/canvaskit.wasm": "9b6a7830bf26959b200594729d73538e",
"canvaskit/chromium/canvaskit.js": "a80c765aaa8af8645c9fb1aae53f9abf",
"canvaskit/chromium/canvaskit.js.symbols": "e2d09f0e434bc118bf67dae526737d07",
"canvaskit/chromium/canvaskit.wasm": "a726e3f75a84fcdf495a15817c63a35d",
"canvaskit/skwasm.js": "8060d46e9a4901ca9991edd3a26be4f0",
"canvaskit/skwasm.js.symbols": "3a4aadf4e8141f284bd524976b1d6bdc",
"canvaskit/skwasm.wasm": "7e5f3afdd3b0747a1fd4517cea239898",
"canvaskit/skwasm_heavy.js": "740d43a6b8240ef9e23eed8c48840da4",
"canvaskit/skwasm_heavy.js.symbols": "0755b4fb399918388d71b59ad390b055",
"canvaskit/skwasm_heavy.wasm": "b0be7910760d205ea4e011458df6ee01",
"favicon.png": "5dcef449791fa27946b3d35ad8803796",
"flutter.js": "24bc71911b75b5f8135c949e27a2984e",
"flutter_bootstrap.js": "708e87af1ec87613be7c9985bf8ce33e",
"icons/Icon-192.png": "ac9a721a12bbc803b44f645561ecb1e1",
"icons/Icon-512.png": "96e752610906ba2a93c65f8abe1645f1",
"icons/Icon-maskable-192.png": "c457ef57daa1d16f64b27b786ec2ea3c",
"icons/Icon-maskable-512.png": "301a7604d45b3e739efc881eb04896ea",
"index.html": "9caa0dfa72216be99ecfb39123a72d97",
"/": "9caa0dfa72216be99ecfb39123a72d97",
"main.dart.js": "34f7c8dd23fff9c2b5d09782d2695e21",
"manifest.json": "10531760b99c2f39098b94958b8ae2a1",
"version.json": "584ae47b2d16c45a6db1c8f7fda82cd2"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
