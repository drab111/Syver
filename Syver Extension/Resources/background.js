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
                    });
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
                    });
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
    
    if (message.action === "STORE_SERVER_RESPONSE") {
      // Wywołujemy natywną metodę (Safari macOS) przekazując wiadomość do Swift
      browser.runtime.sendNativeMessage(
        "com.drab.syver.Extension",
        { storeResponse: message.data },
        (responseFromNative) => {
          console.log("Native message response: ", responseFromNative);
          sendResponse({ received: true });
        }
      );
        
      return true;
    }
    
    if (message.action === "GET_CURRENT_SETTINGS") {
        browser.runtime.sendNativeMessage(
            "com.drab.syver.Extension",
            { action: "GET_CURRENT_SETTINGS" },
            (responseFromNative) => {
                console.log("Received current settings:", responseFromNative);
                // Odesłanie do popupu
                sendResponse(responseFromNative);
            }
        );
        return true;
    }
    
    if (message.action === "UPDATE_ADBLOCK_SETTING") {
        // Wywołujemy natywną metodę (Safari macOS) przekazując wiadomość do Swift
        browser.runtime.sendNativeMessage(
            "com.drab.syver.Extension",
            {
                updateAdBlock: {
                    adBlockEnabled: message.data.adBlockEnabled
                }
            },
            (responseFromNative) => {
                console.log("Native message (adBlock update) response: ", responseFromNative);
                sendResponse({ received: true });
            }
        );
        
        return true;
    }
    
    if (message.action === "UPDATE_AUTOCOOKIES_SETTING") {
        // Wywołujemy natywną metodę (Safari macOS) przekazując wiadomość do Swift
        browser.runtime.sendNativeMessage(
            "com.drab.syver.Extension",
            {
                updateAutoCookies: {
                    autoCookiesEnabled: message.data.autoCookiesEnabled
                }
            },
            (responseFromNative) => {
                console.log("Native message (autoCookies update) response: ", responseFromNative);
                sendResponse({ received: true });
            }
        );
        
        return true;
    }
    
    if (message.action === "UPDATE_SCROLL_SPEED") {
        browser.runtime.sendNativeMessage(
            "com.drab.syver.Extension",
            {
                updateScrollSpeed: {
                    scrollSpeed: message.data.scrollSpeed
                }
            },
            (responseFromNative) => {
                console.log("Native message (scrollSpeed update) response: ", responseFromNative);
                sendResponse({ received: true });
            }
        );

        return true;
    }
    
    if (message.action === "UPDATE_AUTO_COOKIES_CLICKS") {
        browser.runtime.sendNativeMessage(
            "com.drab.syver.Extension",
            {
                updateAutoCookiesClicks: {
                    clickCount: message.data.clickCount
                }
            },
            (responseFromNative) => {
                console.log("Native message (autoCookiesClicks update) response: ", responseFromNative);
                sendResponse({ received: true });
            }
        );

        return true;
    }
    
    if (message.action === "PARSE_AND_SUMMARIZE") {
        // Zwróć nową Promise, aby await w popup.js poczekał na jej rozwiązanie
        return new Promise((resolve, reject) => {
            browser.runtime.sendNativeMessage(
                "com.drab.syver.Extension",
                {
                    parseAndSummarize: {
                        url: message.data.url,
                        html: message.data.html,
                        apiKey: message.data.apiKey,
                        lang: message.data.lang
                    }
                },
                (responseFromNative) => {
                    // Sprawdzamy czy przeglądarka nie zgłosiła błędu (np. błąd komunikacji z natywną aplikacją)
                    if (browser.runtime.lastError) {
                        console.error("Native communication error:", browser.runtime.lastError.message);
                        return reject(new Error(browser.runtime.lastError.message));
                    }

                    const summaryText =
                        responseFromNative?.summary ??
                        responseFromNative?.message?.summary ??
                        responseFromNative?.["NSExtensionJavaScriptFinalizeArgumentKey"]?.summary ??
                        null;

                    // Rozwiąż Promise, przekazując ostateczny wynik do popup.js
                    resolve({ summary: summaryText });
                }
            );
        });
    }
});
