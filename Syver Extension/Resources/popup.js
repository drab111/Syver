// popup.js

async function fetchSettingsFromBackground() {
    return new Promise((resolve, reject) => {
        browser.runtime.sendMessage({ action: "GET_SETTINGS" }, (response) => {
                if (browser.runtime.lastError) { return reject(browser.runtime.lastError); }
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
    
    // Summaries
    const invalidKeyWarning = document.getElementById("invalidKeyWarning");
    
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
    
    async function refreshUI() {
        // ----- [POBIERAMY ADBLOCK, AUTOCOOKIES, AUTOSCROLL, SCROLLSPEED] -----
        try {
            const hostSettings = await fetchSettingsFromBackground();
            
            const {
                autoScrollEnabled = false,
                scrollSpeed: storedSpeed = 0.6
            } = {
                ...(await getStorage(["autoScrollEnabled", "scrollSpeed"])),
                ...hostSettings
            };
            
            // --------- AUTO SCROLL ----------
            autoScrollToggle.checked = autoScrollEnabled;
            scrollSpeed.value = storedSpeed;
            // slider widoczny tylko gdy checkbox ON
            if (autoScrollEnabled) {
                scrollSpeedGroup.classList.add("visible");
            } else { scrollSpeedGroup.classList.remove("visible"); }
            
            // Ustawiamy przełączniki w UI
            adblockToggle.checked = !!hostSettings.contentBlockerEnabled;
            autoCookiesToggle.checked = !!hostSettings.cookieClickerEnabled;
            
        } catch (err) { console.error("Failed to refresh UI:", err); }
    }
    

    await refreshUI();
    
    // --- Obsługa clicków: wysyłamy do background -> Swift
    autoScrollToggle.addEventListener("change", async () => {
        const enabled = autoScrollToggle.checked;
        await setStorage({ autoScrollEnabled: enabled });
        if (enabled) {
            scrollSpeedGroup.classList.add("visible");
        } else { scrollSpeedGroup.classList.remove("visible"); }
        
        browser.runtime.sendMessage({
            action: "UPDATE_AUTO_SCROLL",
            data: { autoScrollEnabled: enabled }
        });
    });
    
    adblockToggle.addEventListener("change", () => {
        browser.runtime.sendMessage({
            action: "UPDATE_CONTENT_BLOCKER",
            data: { contentBlockerEnabled: adblockToggle.checked }
        });
    });
    
    autoCookiesToggle.addEventListener("change", () => {
        browser.runtime.sendMessage({
            action: "UPDATE_COOKIE_CLICKER",
            data: { cookieClickerEnabled: autoCookiesToggle.checked }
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
        try {
            const hostSettings = await fetchSettingsFromBackground();
            const apiKey = hostSettings?.openRouterAPIKey || "";
            
            apiKeyStatus.textContent = "";
            await new Promise(resolve => setTimeout(resolve, 125));
            if (apiKey && apiKey.length > 10 && apiKey.startsWith("sk-")) {
                apiKeyStatus.textContent = "✓ API key saved";
                apiKeyStatus.style.color = "#28a745";
                apiKeyInput.value = apiKey;
            } else {
                apiKeyStatus.textContent = "⚠ No API key set";
                apiKeyStatus.style.color = "#dc3545";
                apiKeyInput.value = "";
            }
        } catch (err) {
            console.error("Failed to refresh API key status:", err);
            apiKeyStatus.textContent = "✕ Error";
            apiKeyStatus.style.color = "#dc3545";
        }
    }

    saveApiKeyBtn.addEventListener("click", async () => {
        const key = apiKeyInput.value.trim();
        if (key.length > 20 && key.startsWith("sk-")) {
            browser.runtime.sendMessage({
                action: "UPDATE_OPENROUTER_API_KEY",
                data: { openRouterAPIKey: key }
            }, async () => {
                await refreshApiKeyStatus();
            });
        } else {
            apiKeyStatus.textContent = "";
            await new Promise(resolve => setTimeout(resolve, 125));
            apiKeyStatus.textContent = "✕ Invalid key";
            apiKeyStatus.style.color = "#dc3545";
        }
    });

    clearApiKeyBtn.addEventListener("click", async () => {
        browser.runtime.sendMessage({
            action: "UPDATE_OPENROUTER_API_KEY",
            data: { openRouterAPIKey: "" }
        }, async () => {
            await refreshApiKeyStatus();
        });
    });

    await refreshApiKeyStatus();
    
    // Streszczanie zawartości strony
    const sendUrlBtn = document.getElementById("sendUrlBtn");
    const serverResponseDiv = document.getElementById("serverResponse");
    
    sendUrlBtn.addEventListener("click", async () => {
        document.getElementById("summaryDivider").style.display = "block";
        invalidKeyWarning.style.display = "none";
        
        const settings = await fetchSettingsFromBackground();
        const apiKey = settings?.openRouterAPIKey;
        // Walidujemy klucz
        if (!apiKey || !apiKey.startsWith("sk-") || apiKey.length <= 20) {
            invalidKeyWarning.style.display = "block";
            sendUrlBtn.textContent = "Summarize Page";
            invalidKeyWarning.classList.remove("fade-in");
            void invalidKeyWarning.offsetWidth;
            invalidKeyWarning.classList.add("fade-in");
            serverResponseDiv.textContent = "";
            document.getElementById("summaryDivider").style.display = "none";
            return;
        }
        
        // Ukrywamy przycisk do wysyłania zapytania do czasu otrzymania odpowiedzi
        sendUrlBtn.style.display = "none";
        serverResponseDiv.textContent = "Summarizing page...";
        
        try {
            // Pobieramy aktywną kartę, URL oraz język użytkownika
            const [currentTab] = await browser.tabs.query({ active: true, currentWindow: true });
            const pageUrl = currentTab.url;
            const userLang = navigator.language || navigator.userLanguage;
            
            // Wydobywamy zawartość strony
            const response = await browser.tabs.sendMessage(currentTab.id, { type: "EXTRACT_PAGE_TEXT" });
            const textContent = response?.finalText;
            if (!textContent) {
                throw new Error("Could not connect to the page. Try reloading it.");
            }
            
            // Pobieramy preferowany model
            const settings = await fetchSettingsFromBackground();
            const selectedModelID = settings.selectedModelID || "—";
            
            // Budujemy prompty do modelu
            const systemPrompt = "You are a helpful AI for summarizing articles in the language requested by the user"
            const prompt = `The user language code is '${userLang}'.
            The following is a raw text extracted from a web page, and it may contain unrelated items such as menus, footers, legal notes, or code snippets.
            Ignore everything that is not part of the main article or core written content.
            Summarize only the actual article in this language in 3–5 sentences:\n\n${textContent}`;
            
            const messages = [
                { role: "user", content: `${systemPrompt}\n\n${prompt}` }
            ];
            
            const completion = await fetch("https://openrouter.ai/api/v1/chat/completions", {
                method: "POST",
                headers: {
                    "Authorization": `Bearer ${apiKey}`,
                    "Content-Type": "application/json"
                },
                body: JSON.stringify({
                    model: selectedModelID,
                    max_tokens: 2000,
                    messages
                })
            });
            
            const result = await completion.json();
            let summary;
            
            if (result?.choices?.[0]?.message?.content) {
                summary = result.choices[0].message.content.trim();
            } else if (result?.error) {
                const error = result.error;
                const provider = error?.metadata?.provider_name || "provider";
                const raw = error?.metadata?.raw || "";
                const code = error?.code || "";
                const msg = error?.message || "";
                let userMessage = "";
                console.error("OpenRouter Detailed Error:", error);
                
                // 1. Rate limit upstream
                if (raw.includes("rate-limited")) {
                    userMessage = `${provider} model is temporarily overloaded. Please try again in a moment or select a different model.`;
                }
                
                // 2. Model does not support system instructions
                else if (raw.includes("developer instruction")) {
                    userMessage = `${provider} model does not support system prompts. Please choose a different model in the app settings.`;
                }
                
                // 3. Invalid API Key
                else if (msg.toLowerCase().includes("user not found")) {
                    userMessage = "Your API key appears to be invalid. Please double-check it in the settings.";
                }
                
                // 4. Model not found / unsupported
                else if (msg.toLowerCase().includes("model") && msg.toLowerCase().includes("not")) {
                    userMessage = "The selected AI model is not available. Please pick another one in the settings.";
                }
                
                // Others
                else { userMessage = `The ${provider} AI model returned an error (${code}). Please try again or choose a different model.`; }
                
                invalidKeyWarning.style.backgroundColor = "";
                invalidKeyWarning.textContent = userMessage;
                invalidKeyWarning.style.display = "block";
                sendUrlBtn.textContent = "Summarize Page";
                invalidKeyWarning.classList.remove("fade-in");
                void invalidKeyWarning.offsetWidth;
                invalidKeyWarning.classList.add("fade-in");
                serverResponseDiv.textContent = "";
                document.getElementById("summaryDivider").style.display = "none";
                return;
            } else {
                summary = "OpenRouterError: Unrecognized response format";
                invalidKeyWarning.style.backgroundColor = "red";
                invalidKeyWarning.textContent = summary;
                invalidKeyWarning.style.display = "block";
                sendUrlBtn.textContent = "Summarize Page";
                invalidKeyWarning.classList.remove("fade-in");
                void invalidKeyWarning.offsetWidth;
                invalidKeyWarning.classList.add("fade-in");
                serverResponseDiv.textContent = "";
                document.getElementById("summaryDivider").style.display = "none";
                return;
            }
            
            // Wyświetlamy w popupie
            serverResponseDiv.textContent = summary;
            
            // restart animacji (żeby za każdym razem działała)
            serverResponseDiv.classList.remove("fade-in");
            void serverResponseDiv.offsetWidth;  // force reflow
            serverResponseDiv.classList.add("fade-in");
            
            // zmieniamy label przycisku do streszczania
            sendUrlBtn.textContent = "Summarize Again";
            
            const summaryData = {
                url: pageUrl,
                summary: summary
            };
            
            // pokazujemy panel zapisu
            const savePanel = document.getElementById("saveSummaryPanel");
            const saveBtn = document.getElementById("saveSummaryBtn");
            const dontSaveBtn = document.getElementById("dontSaveBtn");
            const saveStatus = document.getElementById("saveSummaryStatus");
            
            let pendingSummaryData = summaryData;
            
            saveStatus.style.display = "none";
            savePanel.style.display = "block";
            // animacja pojawienia
            savePanel.classList.remove("fade-in");
            void savePanel.offsetWidth;
            savePanel.classList.add("fade-in");
            
            
            // obsługa kliknięcia: SAVE
            saveBtn.onclick = () => {
                if (!pendingSummaryData) return;
                // UI: blokujemy przycisk i dajemy info
                saveBtn.classList.add("saving");
                saveBtn.textContent = "Saving...";
                saveStatus.style.display = "none";
                invalidKeyWarning.style.display = "none";
                
                // wysyłamy do background -> native -> CloudKit
                browser.runtime.sendMessage({
                    action: "STORE_RESPONSE",
                    data: pendingSummaryData
                }, (resp) => {
                    // obsługujemy błędy
                    if (browser.runtime.lastError) {
                        console.error("Error sending STORE_RESPONSE:", browser.runtime.lastError);
                        saveStatus.textContent = "Failed to save: extension error";
                        saveStatus.className = "disclaimer error";
                        saveStatus.style.display = "block";
                        saveBtn.classList.remove("saving");
                        saveBtn.textContent = "Save to App";
                        return;
                    }
                    
                    // background zwrócił odpowiedź {received:true} - dajemy feedback użytkownikowi
                    saveBtn.classList.remove("saving");
                    saveBtn.classList.add("saved");
                    saveBtn.textContent = "Saved";
                    saveStatus.textContent = "Saved to App";
                    saveStatus.className = "disclaimer ok";
                    saveStatus.style.display = "block";
                    
                    // schowaj panel po chwili
                    setTimeout(() => {
                        savePanel.style.display = "none";
                        saveBtn.classList.remove("saved");
                        saveBtn.textContent = "Save to App";
                    }, 1500);
                    
                    // wyczyść pending
                    pendingSummaryData = null;
                });
            };
            
            // obsługa kliknięcia: DON'T SAVE
            dontSaveBtn.onclick = () => {
                pendingSummaryData = null;
                savePanel.style.display = "none";
                saveStatus.style.display = "none";
            };
        } catch (error) {
            console.error("Error sending URL:", error);
            s
            let userMessage = "";

            // Brak internetu
            if (!navigator.onLine) { userMessage = "No internet connection. Please check your network."; }
            // Fallback
            else { userMessage = "Something went wrong. Please try again."; }

            // Pokazujemy panel błędów
            invalidKeyWarning.style.display = "block";
            invalidKeyWarning.textContent = userMessage;

            // animacja wejścia
            invalidKeyWarning.classList.remove("fade-in");
            void invalidKeyWarning.offsetWidth;
            invalidKeyWarning.classList.add("fade-in");

            // Czyścimy wynik
            serverResponseDiv.textContent = "";

            // Przywracamy przycisk streszczania
            sendUrlBtn.style.display = "block";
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
