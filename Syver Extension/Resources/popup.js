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

// Funkcje pomocnicze do ograniczania zapytań na serwer
function getTodayKey() {
    const now = new Date();
    return now.toISOString().split("T")[0];
}

async function checkDailyLimit() {
    let { dailyUsage } = await getStorage(["dailyUsage"]);
    // Jeśli nie ma w storage nic – tworzymy nowy obiekt
    if (!dailyUsage) {
        dailyUsage = { date: getTodayKey(), count: 0 };
    }
    // Jeśli data się zmieniła w stosunku do ostatniego użycia, resetujemy liczbę
    if (dailyUsage.date !== getTodayKey()) {
        dailyUsage.date = getTodayKey();
        dailyUsage.count = 0;
    }
    // Sprawdzamy, czy osiągnięto limit
    if (dailyUsage.count >= 30) {
        return false;
    }
    // Jeśli nie, zwiększamy i zapisujemy
    dailyUsage.count += 1;
    await setStorage({ dailyUsage });
    return true;
}

document.addEventListener("DOMContentLoaded", async () => {
    // CheckBoxy w Privacy & Security
    const adblockToggle = document.getElementById("adblockToggle");
    const hideCookiesToggle = document.getElementById("hideCookiesToggle");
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
        await setStorage({ scrollSpeed: e.target.value });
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
    
    // ----- [POBIERAMY ADBLOCK, HIDECOOKIES, AUTOCOOKIES] -----
    let hostSettings;
    try {
        hostSettings = await fetchSettingsFromBackground();
        console.log("hostSettings:", hostSettings);
    } catch (e) {
        console.error("Failed to fetch settings from host app:", e);
        // Fallback
        hostSettings = {
            adBlockEnabled: false,
            hideCookiesEnabled: false,
            autoCookiesEnabled: false
        };
    }
    
    // Ustawiamy przełączniki w UI (tylko pamiętane w host app)
    adblockToggle.checked = !!hostSettings.adBlockEnabled;
    hideCookiesToggle.checked = !!hostSettings.hideCookiesEnabled;
    autoCookiesToggle.checked = !!hostSettings.autoCookiesEnabled;
    
    // --- Obsługa clicków: wysyłamy do background -> Swift
    adblockToggle.addEventListener("change", () => {
        browser.runtime.sendMessage({
            action: "UPDATE_ADBLOCK_SETTING",
            data: { adBlockEnabled: adblockToggle.checked }
        });
    });
    
    hideCookiesToggle.addEventListener("change", () => {
        browser.runtime.sendMessage({
            action: "UPDATE_HIDECOOKIES_SETTING",
            data: { hideCookiesEnabled: hideCookiesToggle.checked }
        });
    });
    
    autoCookiesToggle.addEventListener("change", () => {
        browser.runtime.sendMessage({
            action: "UPDATE_AUTOCOOKIES_SETTING",
            data: { autoCookiesEnabled: autoCookiesToggle.checked }
        });
    });
    
    // Wysyłanie zapytania na serwer Vapor
    const sendUrlBtn = document.getElementById("sendUrlBtn");
    const serverResponseDiv = document.getElementById("serverResponse");
    
    sendUrlBtn.addEventListener("click", async () => {
        // Najpierw sprawdzamy limit dzienny
        const limitWarning = document.getElementById("limitWarning");
        const allowed = await checkDailyLimit();
        if (!allowed) {
            limitWarning.style.display = "block";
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
            const response = await fetch(`https://backendsyver-production.up.railway.app/summarize?url=${encodeURIComponent(pageUrl)}&lang=${encodeURIComponent(userLang)}`);
            
            // Odczytujemy odpowiedź jako tekst
            const summaryText = await response.text();
            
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
