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

function withTimeout(promise, ms, message) {
    return new Promise((resolve, reject) => {
        const timer = setTimeout(() => {
            reject(new Error(message || `Timeout after ${ms} ms`));
        }, ms);

        promise
            .then((value) => {
                clearTimeout(timer);
                resolve(value);
            })
            .catch((error) => {
                clearTimeout(timer);
                reject(error);
            });
    });
}

document.addEventListener("DOMContentLoaded", async () => {
    // Checkboxes in Extension Features
    const adblockToggle = document.getElementById("adblockToggle");
    const autoCookiesToggle = document.getElementById("autoCookiesToggle");
    const autoScrollToggle = document.getElementById("autoScrollToggle");
    const scrollSpeed = document.getElementById("scrollSpeed"); // Auto Scroll slider
    const scrollSpeedGroup = document.getElementById("scrollSpeedGroup");
    
    // Summaries
    const invalidKeyWarning = document.getElementById("invalidKeyWarning");
    
    // Observe changes in storage
    browser.storage.onChanged.addListener((changes, area) => {
        if (area === "local") {
            if (changes.autoScrollEnabled) {
                const newValue = changes.autoScrollEnabled.newValue;
                autoScrollToggle.checked = newValue;
                if (newValue) {
                    scrollSpeedGroup.classList.add("visible");
                } else { scrollSpeedGroup.classList.remove("visible"); }
            }
            if (changes.scrollSpeed) {
                scrollSpeed.value = changes.scrollSpeed.newValue;
            }
        }
    });
    
    async function refreshUI() {
        // ----- [FETCH CONTENTBLOCKER, COOKIECLICKER, AUTOSCROLL, SCROLLSPEED] -----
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
            // slider visible only when checkbox is ON
            if (autoScrollEnabled) {
                scrollSpeedGroup.classList.add("visible");
            } else { scrollSpeedGroup.classList.remove("visible"); }
            
            // Setting switches in the UI
            adblockToggle.checked = !!hostSettings.contentBlockerEnabled;
            autoCookiesToggle.checked = !!hostSettings.cookieClickerEnabled;
            
        } catch (err) { console.error("Failed to refresh UI:", err); }
    }
    

    await refreshUI();
    
    // Handling clicks: sending to background -> Swift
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
    
    // Summarizing the page content
    const sendUrlBtn = document.getElementById("sendUrlBtn");
    const serverResponseDiv = document.getElementById("serverResponse");
    
    sendUrlBtn.addEventListener("click", async () => {
        document.getElementById("summaryDivider").style.display = "block";
        invalidKeyWarning.style.display = "none";
        
        const settings = await fetchSettingsFromBackground();
        const apiKey = settings?.openRouterAPIKey;
        // Validate the key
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
        
        // Hide the button while waiting for the response
        sendUrlBtn.style.display = "none";
        serverResponseDiv.textContent = "Summarizing page...";
        
        try {
            // Fetching the active tab, URL, and user language
            const [currentTab] = await browser.tabs.query({ active: true, currentWindow: true });
            const pageUrl = currentTab.url;
            const userLang = navigator.language || navigator.userLanguage;
            
            // Extracting page content
            const response = await browser.tabs.sendMessage(currentTab.id, { type: "EXTRACT_PAGE_TEXT" });
            const textContent = response?.finalText;
            if (!textContent) {
                throw new Error("Could not connect to the page. Try reloading it.");
            }
            
            // Fetch preferred model
            const settings = await fetchSettingsFromBackground();
            const selectedModelID = settings.selectedModelID || "—";
            
            // Build prompts for the model
            const systemPrompt = `You are a professional summarizer. 
            Your task is to provide a concise summary of the provided text in the language: ${userLang}.
            STRICT RULES:
            1. Respond ONLY with the summary content.
            2. DO NOT include any introductory phrases like "Sure, here is the summary" or "In this article".
            3. DO NOT use conversational filler.
            4. Start directly with the first sentence of the summary.`;
            
            const prompt = `Language: ${userLang}
            Task: Summarize the main article below in 3–5 sentences. 
            Constraint: Ignore all menus, footers, and noise.

            Text to summarize:
            ---
            ${textContent}
            ---`;
            
            const messages = [
                { role: "user", content: `${systemPrompt}\n\n${prompt}` }
            ];
            
            const completion = await withTimeout(
                fetch("https://openrouter.ai/api/v1/chat/completions", {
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
                }),
                60000,
                "Summarization request timed out"
            );
            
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
            
            // Display in popup
            serverResponseDiv.textContent = summary;
            
            // restart animation (so it plays every time)
            serverResponseDiv.classList.remove("fade-in");
            void serverResponseDiv.offsetWidth;  // force reflow
            serverResponseDiv.classList.add("fade-in");
            
            // change the summarize button label
            sendUrlBtn.textContent = "Summarize Again";
            
            const summaryData = {
                url: pageUrl,
                summary: summary
            };
            
            // show the save panel
            const savePanel = document.getElementById("saveSummaryPanel");
            const saveBtn = document.getElementById("saveSummaryBtn");
            const dontSaveBtn = document.getElementById("dontSaveBtn");
            const saveStatus = document.getElementById("saveSummaryStatus");
            
            let pendingSummaryData = summaryData;
            
            saveStatus.style.display = "none";
            savePanel.style.display = "block";
            // animation for showing the panel
            savePanel.classList.remove("fade-in");
            void savePanel.offsetWidth;
            savePanel.classList.add("fade-in");
            
            
            // handling click: SAVE
            saveBtn.onclick = () => {
                if (!pendingSummaryData) return;
                
                // UI: lock the button and show info
                saveBtn.classList.add("saving");
                saveBtn.textContent = "Saving...";
                saveStatus.style.display = "none";
                invalidKeyWarning.style.display = "none";
                
                // handle possible timeout
                let responded = false;
                const timeoutMs = 15000;
                const timeoutId = setTimeout(() => {
                    if (responded) return;
                    responded = true;
                    console.error("STORE_RESPONSE timed out");
                    saveBtn.classList.remove("saving");
                    saveBtn.textContent = "Save to Syver";
                    saveStatus.textContent = "Failed to save: timeout";
                    saveStatus.className = "disclaimer error";
                    saveStatus.style.display = "block";
                }, timeoutMs);
                
                // send to background -> native -> CloudKit
                browser.runtime.sendMessage({
                    action: "STORE_RESPONSE",
                    data: pendingSummaryData
                }, (resp) => {
                    if (responded) return;
                    responded = true;
                    clearTimeout(timeoutId);
                    
                    // handle errors
                    if (browser.runtime.lastError) {
                        console.error("Error sending STORE_RESPONSE:", browser.runtime.lastError);
                        saveStatus.textContent = "Failed to save: extension error";
                        saveStatus.className = "disclaimer error";
                        saveStatus.style.display = "block";
                        saveBtn.classList.remove("saving");
                        saveBtn.textContent = "Save to Syver";
                        return;
                    }
                    
                    // check the native response
                    if (!resp || resp.received !== true) {
                        console.error("STORE_RESPONSE failed, native response:", resp);
                        saveStatus.textContent = "Failed to save";
                        saveStatus.className = "disclaimer error";
                        saveStatus.style.display = "block";
                        saveBtn.classList.remove("saving");
                        saveBtn.textContent = "Save to Syver";
                        return;
                    }
                    
                    // background returned {received:true} – show user feedback
                    saveBtn.classList.remove("saving");
                    saveBtn.classList.add("saved");
                    saveBtn.textContent = "Saved";
                    saveStatus.textContent = "Saved to Syver";
                    saveStatus.className = "disclaimer ok";
                    saveStatus.style.display = "block";
                    
                    // hide the panel after a moment
                    setTimeout(() => {
                        savePanel.style.display = "none";
                        saveBtn.classList.remove("saved");
                        saveBtn.textContent = "Save to Syver";
                    }, 2000);
                    
                    // clear pending data
                    pendingSummaryData = null;
                });
            };
            
            // handling click: DON'T SAVE
            dontSaveBtn.onclick = () => {
                pendingSummaryData = null;
                savePanel.style.display = "none";
                saveStatus.style.display = "none";
            };
        } catch (error) {
            console.error("Error sending URL:", error);
            let userMessage = "";
            
            if (error?.message && error.message.includes("Summarization request timed out")) {
                userMessage = "The AI took too long to respond. Please try again in a moment.";
            } else if (!navigator.onLine) {
                userMessage = "No internet connection. Please check your network.";
            } else { userMessage = "Something went wrong. Please try again."; }
            
            // Show error panel
            invalidKeyWarning.style.display = "block";
            invalidKeyWarning.textContent = userMessage;
            
            // Animation
            invalidKeyWarning.classList.remove("fade-in");
            void invalidKeyWarning.offsetWidth;
            invalidKeyWarning.classList.add("fade-in");
            
            // Clear summary result
            serverResponseDiv.textContent = "";
            
            // Restore summarize button
            sendUrlBtn.style.display = "block";
        } finally { sendUrlBtn.style.display = "block"; }
    });
    
    window.addEventListener("focus", async () => {
        await refreshUI();
    });
    
    document.addEventListener("visibilitychange", async () => {
        if (document.visibilityState === "visible") {
            await refreshUI();
        }
    });
});
