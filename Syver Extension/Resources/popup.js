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
    const autoScrollDisabledInfo = document.getElementById("autoScrollDisabledInfo");
    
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
    
    let currentAutoScrollHardDisabled = false;
    const autoScrollSettingGroup = document.getElementById("autoScrollSettingGroup");
    
    async function refreshUI() {
        // ----- [POBIERAMY ADBLOCK, AUTOCOOKIES, AUTOSCROLL, SCROLLSPEED] -----
        try {
            const hostSettings = await fetchSettingsFromBackground();
            
            const {
                autoScrollEnabled = false,
                scrollSpeed: storedSpeed = 0.6,
                autoScrollHardDisabled = false
            } = {
                ...(await getStorage(["autoScrollEnabled", "scrollSpeed"])),
                ...hostSettings
            };
            
            // --------- AUTO SCROLL ----------
            autoScrollToggle.checked = autoScrollEnabled;
            autoScrollToggle.disabled = autoScrollHardDisabled;
            currentAutoScrollHardDisabled = autoScrollHardDisabled;
            scrollSpeed.value = storedSpeed;
            
            if (autoScrollHardDisabled) {
                autoScrollDisabledInfo.style.display = "block";
                autoScrollSettingGroup.style.display = "none";
                scrollSpeedGroup.style.display = "none";
            } else {
                autoScrollDisabledInfo.style.display = "none";
                autoScrollSettingGroup.style.display = "none"; // Tymczasowo wyłączamy całkiem przycisk Start Scrolling
                scrollSpeedGroup.style.display = "block";
            }
            
            // Ustawiamy przełączniki w UI
            adblockToggle.checked = !!hostSettings.adBlockEnabled;
            autoCookiesToggle.checked = !!hostSettings.autoCookiesEnabled;
            
        } catch (err) {
            console.error("Failed to refresh UI:", err);
        }
    }
    

    await refreshUI();
    
    autoScrollToggle.addEventListener("change", async () => {
        if (currentAutoScrollHardDisabled) return;
        await setStorage({ autoScrollEnabled: autoScrollToggle.checked });
        scrollSpeedGroup.style.display = "block";
    });

    scrollSpeed.addEventListener("input", async (e) => {
        await setStorage({ scrollSpeed: parseFloat(e.target.value) || 0.6 });
    });
    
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
    
    scrollSpeed.addEventListener("input", async (e) => {
        const speed = parseFloat(e.target.value);
        await setStorage({ scrollSpeed: speed });

        browser.runtime.sendMessage({
            action: "UPDATE_SCROLL_SPEED",
            data: { scrollSpeed: speed }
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
            
            
            // Wysyłka do background.js
            const handlerResponse = await browser.runtime.sendMessage({
                action: "PARSE_AND_SUMMARIZE",
                data: {
                    url: pageUrl,
                    apiKey: apiKey,
                    lang: userLang
                }
            });
            
            const summaryText = handlerResponse?.summary || "OpenRouterAPIError";
            
            // Sprawdzamy, czy odpowiedź zawiera typowy komunikat błędu związany z nieprawidłowym API key
            if (summaryText.includes("NoAuthCredentialsFound")) {
                invalidKeyWarning.style.backgroundColor = "";
                invalidKeyWarning.textContent = "Invalid API key. Please provide a correct key. You can find a guide on how to do this in the hosting application.";
                invalidKeyWarning.style.display = "block";
                serverResponseDiv.textContent = "";
                return;
            }
            
            // Sprawdzamy, czy odpowiedź zawiera błąd serwera OpenRouter
            if (summaryText.includes("OpenRouterAPIError")) {
                invalidKeyWarning.style.backgroundColor = "red";
                invalidKeyWarning.textContent = summaryText;
                invalidKeyWarning.style.display = "block";
                serverResponseDiv.textContent = "";
                return;
            }
            
            // Wyświetlamy w popupie
            serverResponseDiv.textContent = summaryText;
            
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
    
    document.addEventListener("visibilitychange", async () => {
        if (document.visibilityState === "visible") {
            await refreshUI();
        }
    });
});
