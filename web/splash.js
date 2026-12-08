window.addEventListener('flutter-first-frame', function () {
  var splash = document.getElementById('akar-splash');
  if (!splash) return;
  splash.classList.add('akar-splash-hidden');
  window.setTimeout(function () {
    if (splash.parentNode) {
      splash.parentNode.removeChild(splash);
    }
  }, 240);
});
