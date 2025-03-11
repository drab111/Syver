document.addEventListener('DOMContentLoaded', async () => {
  const darkModeSelect = document.getElementById('darkMode');
  const cookiesSelect = document.getElementById('cookies');
  const adBlockCheckbox = document.getElementById('adBlock');

  // Odczyt z storage
  const { darkMode, cookies, adBlock } = await browser.storage.local.get({
    darkMode: 'system',
    cookies: 'none',
    adBlock: false
  });

  darkModeSelect.value = darkMode;
  cookiesSelect.value = cookies;
  adBlockCheckbox.checked = adBlock;

  // Obsługa zmiany Dark Mode
  darkModeSelect.addEventListener('change', async () => {
    await browser.storage.local.set({ darkMode: darkModeSelect.value });
    refreshCurrentTab();
  });

  // Obsługa zmiany Cookies
  cookiesSelect.addEventListener('change', async () => {
    await browser.storage.local.set({ cookies: cookiesSelect.value });
    refreshCurrentTab();
  });

  // Obsługa zmiany AdBlock
  adBlockCheckbox.addEventListener('change', async () => {
    await browser.storage.local.set({ adBlock: adBlockCheckbox.checked });
    refreshCurrentTab();
  });
});

// Odświeża bieżącą kartę
async function refreshCurrentTab() {
  try {
    const tabs = await browser.tabs.query({ active: true, currentWindow: true });
    if (tabs[0]) {
      await browser.tabs.reload(tabs[0].id);
    }
  } catch (err) {
    console.error("Could not refresh tab:", err);
  }
}
