// background.js

// Object storing information: { [tabId]: true/false }
const tabResetMap = {};

// Listening for storage changes (e.g., autoScrollEnabled or scrollSpeed updates)
browser.storage.onChanged.addListener((changes, areaName) => {
    if (areaName === "local") {
        // Check whether the user enabled/disabled auto-scroll
        if (changes.autoScrollEnabled) {
            const isEnabled = changes.autoScrollEnabled.newValue;
            // Send a message to all open tabs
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
        
        // Check whether the user changed the scroll speed
        if (changes.scrollSpeed) {
            const newSpeed = changes.scrollSpeed.newValue;
            // Send a message to all open tabs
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

// Listener for messages from content scripts or popup
browser.runtime.onMessage.addListener((message, sender, sendResponse) => {
    if (message.type === "SHOULD_RESET_AUTO_SCROLL") {
        // Identifier of the tab from which the message came
        const tabId = sender.tab.id;
        
        // Check whether auto-scroll has already been reset for this tab
        if (!tabResetMap[tabId]) {
            // First content script in this tab → set the flag and return "shouldReset = true"
            tabResetMap[tabId] = true;
            sendResponse({ shouldReset: true });
        } else {
            // Someone already did this → "shouldReset = false"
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
                // Sending back to the popup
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
                if (response && typeof response.received !== "undefined") {
                    sendResponse(response);
                } else { sendResponse({ received: false, error: "No response from native" }); }
            }
        );
        return true;
    }
});
