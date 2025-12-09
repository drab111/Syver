// background.js

// Obiekt przechowujący informację: { [tabId]: true/false }
const tabResetMap = {};

// Nasłuchujemy zmian w storage (czyli np. zmiana autoScrollEnabled lub scrollSpeed)
browser.storage.onChanged.addListener((changes, areaName) => {
    if (areaName === "local") {
        // Sprawdzamy, czy user włączył/wyłączył auto-scroll
        if (changes.autoScrollEnabled) {
            const isEnabled = changes.autoScrollEnabled.newValue;
            // Wysyłamy komunikat do wszystkich otwartych kart
            browser.tabs.query({})
            .then(tabs => {
                tabs.forEach(tab => {
                    browser.tabs.sendMessage(tab.id, {
                        type: "AUTO_SCROLL_ENABLED_CHANGED",
                        payload: isEnabled
                    }).catch(() => {});
                });
            });
        }
        
        // Sprawdzamy, czy user zmienił prędkość scrolla
        if (changes.scrollSpeed) {
            const newSpeed = changes.scrollSpeed.newValue;
            // Wysyłamy komunikat do wszystkich otwartych kart
            browser.tabs.query({})
            .then(tabs => {
                tabs.forEach(tab => {
                    browser.tabs.sendMessage(tab.id, {
                        type: "SCROLL_SPEED_CHANGED",
                        payload: newSpeed
                    }).catch(() => {});
                });
            });
        }
    }
});

// Nasłuch komunikatów z content scriptów lub z popup
browser.runtime.onMessage.addListener((message, sender, sendResponse) => {
    if (message.type === "SHOULD_RESET_AUTO_SCROLL") {
        // Identyfikator karty, z której przyszła wiadomość
        const tabId = sender.tab.id;
        
        // Sprawdzamy czy w tej karcie już było resetowane auto-scroll
        if (!tabResetMap[tabId]) {
            // Pierwszy content script w tym tabie -> ustawiamy flagę i zwracamy "shouldReset = true"
            tabResetMap[tabId] = true;
            sendResponse({ shouldReset: true });
        } else {
            // Ktoś już to zrobił -> "shouldReset = false"
            sendResponse({ shouldReset: false });
        }
        
        return true;
    }
    
    if (message.action === "GET_SETTINGS") {
        browser.runtime.sendNativeMessage(
            "com.drab.syver.Extension",
            { action: "GET_SETTINGS" },
            (responseFromNative) => {
                console.log("Received current settings:", responseFromNative);
                // Odesłanie do popupu
                sendResponse(responseFromNative);
            }
        );
        return true;
    }
    
    if (message.action === "UPDATE_AUTO_SCROLL") {
        browser.runtime.sendNativeMessage(
            "com.drab.syver.Extension",
            {
                action: "UPDATE_AUTO_SCROLL",
                data: { autoScrollEnabled: message.data.autoScrollEnabled }
            },
            (response) => {
                console.log("Native response (Update Auto Scroll):", response);
                sendResponse({ received: true });
            }
        );
        return true;
    }
    
    if (message.action === "UPDATE_CONTENT_BLOCKER") {
            browser.runtime.sendNativeMessage(
                "com.drab.syver.Extension",
                {
                    action: "UPDATE_CONTENT_BLOCKER",
                    data: { contentBlockerEnabled: message.data.contentBlockerEnabled }
                },
                (response) => {
                    console.log("Native response (Update Content Blocker):", response);
                    sendResponse({ received: true });
                }
            );
            return true;
    }
    
    if (message.action === "UPDATE_COOKIE_CLICKER") {
            browser.runtime.sendNativeMessage(
                "com.drab.syver.Extension",
                {
                    action: "UPDATE_COOKIE_CLICKER",
                    data: { cookieClickerEnabled: message.data.cookieClickerEnabled }
                },
                (response) => {
                    console.log("Native response (Update Cookie Clicker):", response);
                    sendResponse({ received: true });
                }
            );
            return true;
    }
    
    if (message.action === "UPDATE_SCROLL_SPEED") {
            browser.runtime.sendNativeMessage(
                "com.drab.syver.Extension",
                {
                    action: "UPDATE_SCROLL_SPEED",
                    data: { scrollSpeed: message.data.scrollSpeed }
                },
                (response) => {
                    sendResponse({ received: true });
                    console.log("Native response (Update Scroll Speed):", response);
                }
            );
            return true;
    }
    
    if (message.action === "UPDATE_CLICK_COUNTER") {
            browser.runtime.sendNativeMessage(
                "com.drab.syver.Extension",
                {
                    action: "UPDATE_CLICK_COUNTER",
                    data: { cookieClickerCounter: message.data.cookieClickerCounter }
                },
                (response) => {
                    console.log("Native response (Update Click Counter):", response);
                    sendResponse({ received: true });
                }
            );
            return true;
    }
    
    if (message.action === "UPDATE_OPENROUTER_API_KEY") {
        browser.runtime.sendNativeMessage(
            "com.drab.syver.Extension",
            {
                action: "UPDATE_OPENROUTER_API_KEY",
                data: { openRouterAPIKey: message.data.openRouterAPIKey }
            },
            (response) => {
                console.log("Native response (Update API Key):", response);
                sendResponse({ received: true });
            }
        );
        return true;
    }
    
    if (message.action === "STORE_RESPONSE") {
            browser.runtime.sendNativeMessage(
                "com.drab.syver.Extension",
                {
                    action: "STORE_RESPONSE",
                    data: message.data
                },
                (response) => {
                    console.log("Native response (Store):", response);
                    sendResponse({ received: true });
                }
            );
            return true;
    }
});
