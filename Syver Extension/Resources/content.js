// Sprawdzamy czy to jest normalny URL http(s)
const currentUrl = window.location.href;
if (!currentUrl.startsWith("http") && !currentUrl.startsWith("https")) {
  // Jeśli nie, to znaczy że jest to wewnętrzna strona Safari i ją pomijamy
  return;
}

// Natychmiastowe ustawienie ciemnego filtra na cały dokument
document.documentElement.style.filter = "invert(1) hue-rotate(180deg)";

(async () => {
  const { darkMode, cookies, adBlock } = await browser.storage.local.get({
    darkMode: 'system',
    cookies: 'none',
    adBlock: false
  });

  if (darkMode === 'dark') {
    // Poprawiamy obrazki z opóźnieniem:
    applyDoubleInvertToImages();
  } else if (darkMode === 'light') {
    disableDarkMode();
  } else {
    // Motyw systemowy
    if (window.matchMedia('(prefers-color-scheme: dark)').matches) {
      applyDoubleInvertToImages();
    } else {
      disableDarkMode();
    }
    window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', e => {
      if (e.matches) {
        enableDarkMode();
      } else {
        disableDarkMode();
      }
    });
      
    document.addEventListener('visibilitychange', () => {
        if (!document.hidden) {
          if (window.matchMedia('(prefers-color-scheme: dark)').matches) {
            enableDarkMode();
          } else {
            disableDarkMode();
          }
        }
    });
  }

  // Obsługa cookies
  if (cookies === 'accept') acceptCookies();
  else if (cookies === 'reject') rejectCookies();

  // Obsługa adBlock
  if (adBlock) removeAds();

  // Nasłuchujemy zmian w storage, by reagować w locie
  browser.storage.onChanged.addListener(async (changes, area) => {
    if (area === 'local') {
      const updated = await browser.storage.local.get({
        darkMode: 'system',
        cookies: 'none',
        adBlock: false
      });
      applySettings(updated);
    }
  });
})();

function enableDarkMode() {
  document.documentElement.style.filter = "invert(1) hue-rotate(180deg)";
  applyDoubleInvertToImages();
}

function disableDarkMode() {
  document.documentElement.style.filter = "";
  revertImages();
}

function applyDoubleInvertToImages() {
  // Minimalne opóźnienie, by filtr na <html> został zastosowany.
  requestAnimationFrame(() => {
    document.querySelectorAll("img, video, picture, svg, canvas, iframe, embed, object").forEach(media => {
      // Double invert => obrazki wracają do normalnych kolorów
      media.style.filter = "invert(1) hue-rotate(180deg)";
    });
  });
}

function revertImages() {
  document.querySelectorAll("img, video, picture, svg, canvas, iframe, embed, object").forEach(media => {
    media.style.filter = "";
  });
}

function acceptCookies() {
  document.querySelectorAll(".cookie-banner").forEach(banner => banner.remove());
}

function rejectCookies() {
  document.querySelectorAll(".cookie-banner").forEach(banner => banner.remove());
}

function removeAds() {
  document.querySelectorAll(".ad, .ads, .sponsored").forEach(ad => ad.remove());
}

function applySettings({ darkMode, cookies, adBlock }) {
  if (darkMode === 'dark') {
    enableDarkMode();
  } else if (darkMode === 'light') {
    disableDarkMode();
  } else {
    // system
    if (window.matchMedia('(prefers-color-scheme: dark)').matches) {
      enableDarkMode();
    } else {
      disableDarkMode();
    }
  }
  if (cookies === 'accept') acceptCookies();
  else if (cookies === 'reject') rejectCookies();

  if (adBlock) removeAds();
}
