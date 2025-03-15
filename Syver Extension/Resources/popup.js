async function getStorage(keys) {
  return await browser.storage.local.get(keys);
}

async function setStorage(obj) {
  return await browser.storage.local.set(obj);
}

document.addEventListener("DOMContentLoaded", async () => {
  // Elementy sekcji "User account"
  const userAccountContainer = document.getElementById("user-account");
  
  // CheckBoxy w Privacy & Security
  const autoCookiesToggle = document.getElementById("autoCookiesToggle");
  const adblockToggle     = document.getElementById("adblockToggle");
  const popupToggle       = document.getElementById("popupToggle");

  // Auto Scroll
  const autoScrollToggle  = document.getElementById("autoScrollToggle");
  const scrollSpeed       = document.getElementById("scrollSpeed");
  const scrollSpeedGroup  = document.getElementById("scrollSpeedGroup");
  
  // Odczytujemy aktualne wartości z browser.storage.local
  const {
    isSignedIn = false,
    cookiesEnabled = false,
    adBlockEnabled = false,
    popupBlockerEnabled = false,
    autoScrollEnabled = false,
    scrollSpeed: storedSpeed = 0.5
  } = await getStorage([
    "isSignedIn",
    "cookiesEnabled",
    "adBlockEnabled",
    "popupBlockerEnabled",
    "autoScrollEnabled",
    "scrollSpeed"
  ]);

  // --------- USER ACCOUNT ----------
  function renderUserAccountSection(signedIn) {
    userAccountContainer.innerHTML = "";
    
    if (signedIn) {
      // Zalogowany
      const userInfoDiv = document.createElement("div");
      userInfoDiv.className = "user-info";
      userInfoDiv.textContent = "Signed in as: John Appleseed";
      
      const signOutBtn = document.createElement("button");
      signOutBtn.className = "sign-out-button";
      signOutBtn.textContent = "Sign Out";
      signOutBtn.addEventListener("click", async () => {
        await setStorage({ isSignedIn: false });
        renderUserAccountSection(false);
      });
      
      userAccountContainer.appendChild(userInfoDiv);
      userAccountContainer.appendChild(signOutBtn);
    } else {
      // Wylogowany
      const signInBtn = document.createElement("button");
      signInBtn.className = "apple-button";
      
      const appleLogoSpan = document.createElement("span");
      appleLogoSpan.className = "apple-logo";
      appleLogoSpan.textContent = "";
      
      const labelSpan = document.createElement("span");
      labelSpan.textContent = "Sign in with Apple";
      
      signInBtn.appendChild(appleLogoSpan);
      signInBtn.appendChild(labelSpan);
      
      signInBtn.addEventListener("click", async () => {
        // Tutaj normalnie wywołanie logiki Apple Sign In
        await setStorage({ isSignedIn: true });
        renderUserAccountSection(true);
      });
      
      userAccountContainer.appendChild(signInBtn);
    }
  }

  // Inicjalnie renderujemy user account:
  renderUserAccountSection(isSignedIn);

  // --------- TOGGLE: Automatic Cookies ----------
  autoCookiesToggle.checked = cookiesEnabled;
  autoCookiesToggle.addEventListener("change", async () => {
    await setStorage({ cookiesEnabled: autoCookiesToggle.checked });
  });

  // --------- TOGGLE: AdBlock ----------
  adblockToggle.checked = adBlockEnabled;
  adblockToggle.addEventListener("change", async () => {
    await setStorage({ adBlockEnabled: adblockToggle.checked });
  });

  // --------- TOGGLE: Block Pop-ups ----------
  popupToggle.checked = popupBlockerEnabled;
  popupToggle.addEventListener("change", async () => {
    await setStorage({ popupBlockerEnabled: popupToggle.checked });
  });

  // --------- AUTO SCROLL ----------
  autoScrollToggle.checked = autoScrollEnabled;
  scrollSpeed.value = storedSpeed;
  scrollSpeedGroup.style.display = autoScrollToggle.checked ? "block" : "none";

  autoScrollToggle.addEventListener("change", async () => {
    await setStorage({ autoScrollEnabled: autoScrollToggle.checked });
    scrollSpeedGroup.style.display = autoScrollToggle.checked ? "block" : "none";
  });

  scrollSpeed.addEventListener("input", async (e) => {
    await setStorage({ scrollSpeed: e.target.value });
  });
});
