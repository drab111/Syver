async function fetchSettingsFromBackground() {
    return new Promise((resolve, reject) => {
        browser.runtime.sendMessage(
            { action: "GET_CURRENT_SETTINGS" },
            (response) => {
                if (browser.runtime.lastError) {
                    return reject(browser.runtime.lastError);
                }
                resolve(response);
            }
        );
    });
}

async function getStorage(keys) {
    return await browser.storage.local.get(keys);
}

async function setStorage(obj) {
    return await browser.storage.local.set(obj);
}

document.addEventListener("DOMContentLoaded", async () => {
    // CheckBoxy w Privacy & Security
    const adblockToggle = document.getElementById("adblockToggle");
    const autoCookiesToggle = document.getElementById("autoCookiesToggle");
    
    // Auto Scroll
    const autoScrollToggle = document.getElementById("autoScrollToggle");
    const scrollSpeed = document.getElementById("scrollSpeed");
    const scrollSpeedGroup = document.getElementById("scrollSpeedGroup");
    
    const {
        autoScrollEnabled = false,
        scrollSpeed: storedSpeed = 0.6
    } = await getStorage([
        "autoScrollEnabled",
        "scrollSpeed"
    ]);
    
    // --------- AUTO SCROLL ----------
    autoScrollToggle.checked = autoScrollEnabled;
    scrollSpeed.value = storedSpeed;
    scrollSpeedGroup.style.display = autoScrollToggle.checked ? "block" : "none";
    
    autoScrollToggle.addEventListener("change", async () => {
        await setStorage({ autoScrollEnabled: autoScrollToggle.checked });
        scrollSpeedGroup.style.display = autoScrollToggle.checked ? "block" : "none";
    });
    
    scrollSpeed.addEventListener("input", async (e) => {
        await setStorage({ scrollSpeed: parseFloat(e.target.value) });
    });
    
    // Obserwujemy zmiany w storage
    browser.storage.onChanged.addListener((changes, area) => {
        if (area === "local") {
            if (changes.autoScrollEnabled) {
                const newValue = changes.autoScrollEnabled.newValue;
                autoScrollToggle.checked = newValue;
                scrollSpeedGroup.style.display = newValue ? "block" : "none";
            }
            if (changes.scrollSpeed) {
                scrollSpeed.value = changes.scrollSpeed.newValue;
            }
        }
    });
    
    // ----- [POBIERAMY ADBLOCK, AUTOCOOKIES] -----
    let hostSettings;
    try {
        hostSettings = await fetchSettingsFromBackground();
        console.log("hostSettings:", hostSettings);
    } catch (e) {
        console.error("Failed to fetch settings from host app:", e);
        // Fallback
        hostSettings = {
            adBlockEnabled: false,
            autoCookiesEnabled: false
        };
    }
    
    // Ustawiamy przełączniki w UI (tylko pamiętane w host app)
    adblockToggle.checked = !!hostSettings.adBlockEnabled;
    autoCookiesToggle.checked = !!hostSettings.autoCookiesEnabled;
    
    // --- Obsługa clicków: wysyłamy do background -> Swift
    adblockToggle.addEventListener("change", () => {
        browser.runtime.sendMessage({
            action: "UPDATE_ADBLOCK_SETTING",
            data: { adBlockEnabled: adblockToggle.checked }
        });
    });
    
    autoCookiesToggle.addEventListener("change", () => {
        browser.runtime.sendMessage({
            action: "UPDATE_AUTOCOOKIES_SETTING",
            data: { autoCookiesEnabled: autoCookiesToggle.checked }
        });
    });
    
    // API Key Panel
    const apiKeyInput = document.getElementById("apiKeyInput");
    const saveApiKeyBtn = document.getElementById("saveApiKeyBtn");
    const clearApiKeyBtn = document.getElementById("clearApiKeyBtn");
    const apiKeyStatus = document.getElementById("apiKeyStatus");

    async function refreshApiKeyStatus() {
        const { apiKey } = await getStorage(["apiKey"]);
        apiKeyStatus.textContent = "";
        await new Promise(resolve => setTimeout(resolve, 125));
        if (apiKey && apiKey.length > 10 && apiKey.startsWith("sk-")) {
            apiKeyStatus.textContent = "✅ API key saved";
            apiKeyStatus.style.color = "#28a745";
            apiKeyInput.value = apiKey;
        } else {
            apiKeyStatus.textContent = "⚠️ No API key set";
            apiKeyStatus.style.color = "#dc3545";
            apiKeyInput.value = "";
        }
    }

    saveApiKeyBtn.addEventListener("click", async () => {
        const key = apiKeyInput.value.trim();
        if (key.length > 10 && key.startsWith("sk-")) {
            await setStorage({ apiKey: key });
            await refreshApiKeyStatus();
        } else {
            apiKeyStatus.textContent = "";
            await new Promise(resolve => setTimeout(resolve, 125));
            apiKeyStatus.textContent = "❌ Invalid key";
            apiKeyStatus.style.color = "#dc3545";
        }
    });

    clearApiKeyBtn.addEventListener("click", async () => {
        await setStorage({ apiKey: "" });
        await refreshApiKeyStatus();
    });

    await refreshApiKeyStatus();
    
    // Wysyłanie zapytania na serwer Vapor
    const sendUrlBtn = document.getElementById("sendUrlBtn");
    const serverResponseDiv = document.getElementById("serverResponse");
    
    sendUrlBtn.addEventListener("click", async () => {
        invalidKeyWarning.style.display = "none";
        // Pobieramy API key z localStorage
        const { apiKey } = await getStorage(["apiKey"]);
        // Walidujemy API key
        if (!apiKey || !apiKey.startsWith("sk-") || apiKey.length <= 10) {
            invalidKeyWarning.style.display = "block";
            serverResponseDiv.textContent = "";
            return;
        }
        
        // Ukrywamy przycisk do wysyłania zapytania do czasu otrzymania odpowiedzi
        sendUrlBtn.style.display = "none";
        serverResponseDiv.textContent = "Summarizing page...";
        
        try {
            // Pobieramy aktywną kartę
            const [currentTab] = await browser.tabs.query({ active: true, currentWindow: true });
            
            // Wyciągamy URL oraz język użytkownika
            const pageUrl = currentTab.url;
            const userLang = navigator.language || navigator.userLanguage;
            
            // Wywołujemy endpoint Vapor
            const response = await fetch(`https://backendsyver-production.up.railway.app/summarize?url=${encodeURIComponent(pageUrl)}&lang=${encodeURIComponent(userLang)}&apiKey=${encodeURIComponent(apiKey)}`);
            
            // Odczytujemy odpowiedź jako tekst
            const summaryText = await response.text();
            
            // Sprawdzamy, czy odpowiedź zawiera typowy komunikat błędu związany z nieprawidłowym API key
            if (summaryText.includes("No such key 'id'")) {
                invalidKeyWarning.style.display = "block";
                serverResponseDiv.textContent = "";
                return;
            }
            
            // Wyświetlamy w popupie
            serverResponseDiv.textContent = `${summaryText}`;
            
            const summaryData = {
                url: pageUrl,
                summary: summaryText
            };
            
            // Powiadamiamy background.js, że trzeba zapisać te dane
            browser.runtime.sendMessage({
                action: "STORE_SERVER_RESPONSE",
                data: summaryData
            });
            
        } catch (error) {
            console.error("Error sending URL:", error);
            serverResponseDiv.textContent = `Error: ${error}`;
        } finally {
            // Przywracamy przycisk, aby można było ponownie wywołać akcję
            sendUrlBtn.style.display = "block";
        }
    });
});
