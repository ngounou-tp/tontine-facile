{{flutter_js}}
{{flutter_build_config}}

// Les fichiers de Flutter (police d'icônes, FontManifest…) n'ont pas d'empreinte dans leur nom : un
// navigateur qui les a gardés en cache montrerait des icônes vides après une mise à jour. En ligne, on les
// sert donc sous une adresse propre à chaque version (/v/<version>/assets/…, réécrite par vercel.json).
(function () {
  var hote = window.location.hostname;
  var local = hote === 'localhost' || hote === '127.0.0.1' || hote === '[::1]';
  // Le jeton devient une chaîne suivie d'un commentaire : une expression à part entière.
  var version = {{flutter_service_worker_version}};
  var config = local ? {} : { assetBase: '/v/' + version + '/' };
  _flutter.loader.load({ config: config });
})();
