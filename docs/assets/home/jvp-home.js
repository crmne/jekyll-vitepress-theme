(function () {
  'use strict';

  document.querySelectorAll('.jvp [data-copy]').forEach(function (button) {
    button.addEventListener('click', function () {
      var box = button.closest('.jvp-install');
      var text = box && box.querySelector('[data-copy-text]');
      if (!text || !navigator.clipboard) return;
      navigator.clipboard.writeText(text.textContent.trim()).then(function () {
        button.textContent = 'Copied';
        setTimeout(function () { button.textContent = 'Copy'; }, 1600);
      }, function () {
        button.textContent = 'Press Ctrl+C';
      });
    });
  });
})();
