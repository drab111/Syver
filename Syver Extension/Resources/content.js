// content.js

// MARK: - Class responsible for automatically clicking cookie-related buttons
class AutoCookies {
    constructor() {
        // Keywords for reject buttons
        this.REJECT_KEYWORDS = [
            "decline", "reject", "odrzuć", "nie zgadzam", "nie zgadzam się", "nie wyrażam zgody", "brak zgody",
            "nie akceptuj", "odrzuć wszystko", "odrzuć wszystkie", "odmowa", "disagree", "deny", "block",
            "refuse", "not allow", "do not accept", "do not agree", "reject all", "essential cookies only",
            "odrzucam", "odrzucam wszystko", "odrzucić", "nie zezwalam", "blokuj", "nie akceptuję", "odrzucenie",
            "odmowa", "essential cookies", "only essential cookies", "odrzucenie wszystkich",
            "i decline", "i reject", "reject additional cookies", "reject cookies", "decline cookies", "no, thank you",
            "odrzuć opcjonalne pliki cookie", "odrzuć niewymagane", "odrzuć wszystkie poza niezbędnymi"
        ];

        // Keywords for accept buttons
        this.ACCEPT_KEYWORDS = [
            "accept", "agree", "allow", "consent", "approve", "understand", "permit", "confirm", "tylko niezbędne",
            "akceptuj", "zgadzam się", "zezwól", "potwierdzam", "zatwierdź", "przyjmuję", "rozumiem", "akceptuję",
            "zgadzam", "zaakceptuj wszystko", "akceptuj wszystkie", "zaakceptuj wszystkie", "wchodzę do serwisu",
            "accept all", "zezwól na wszystkie", "akceptuj wszystko", "zezwól na wszystko", "przejdź do serwisu",
            "i agree", "i accept", "accept additional cookies", "accept cookies", "zezwól na wszystkie lokalizacje",
            "akceptuję i przechodzę do serwisu", "przechodzę do serwisu", "wchodzę", "zgoda", "zgodę",
            "potwierdzam wybrane", "potwierdzam wszystkie", "tak, zgadzam się", "continue"
        ];

        // Identifiers of cookie banners
        this.COOKIE_BANNERS = [
            "cookie", "cookies", "ciasteczka", "ciasteczek", "cookie,", "cookies,", "cookies:", "privacy",
            "prywatność", "prywatność:", "ciasteczek,", "ciasteczka,", "cookie:", "preferences", "prywatności"
        ];

        this.alreadyClicked = false;
        this._cookieClickerEnabled = false;
        this.actionsOrder = [];
        this.autoCookiesClicks = -1;
    }

    setEnabledState(isEnabled, actionsOrder = [], autoCookiesClicks = -1) {
        this._cookieClickerEnabled = isEnabled;
        this.actionsOrder = actionsOrder;
        this.autoCookiesClicks = autoCookiesClicks
    }

    init() {
        window.addEventListener("load", () => {
            // After the window loads, we start with several clicking attempts
            const attempts = [500, 1500, 2500, 4000];

            attempts.forEach((delay) => {
                setTimeout(() => {
                    if (this._cookieClickerEnabled && !this.alreadyClicked) {
                        for (const action of this.actionsOrder) {
                            if (action === "reject") {
                                const clicked = this.findAndClickButton(this.REJECT_KEYWORDS);
                                if (clicked) {
                                    if (this.autoCookiesClicks !== -1) {
                                        this.autoCookiesClicks++;
                                        browser.runtime.sendMessage({
                                            action: "UPDATE_CLICK_COUNTER",
                                            data: {
                                                cookieClickerCounter: this.autoCookiesClicks
                                            }
                                        });
                                    }
                                    break;
                                }
                            } else if (action === "accept") {
                                const clicked = this.findAndClickButton(this.ACCEPT_KEYWORDS);
                                if (clicked) {
                                    if (this.autoCookiesClicks !== -1) {
                                        this.autoCookiesClicks++;
                                        browser.runtime.sendMessage({
                                            action: "UPDATE_CLICK_COUNTER",
                                            data: {
                                                cookieClickerCounter: this.autoCookiesClicks
                                            }
                                        });
                                    }
                                    break;
                                }
                            }
                        }
                    }
                }, delay);
            });
        });
    }


    // Checks whether an element is visible in the document
    isElementVisible(el) {
        if (!el) return false;
        const rect = el.getBoundingClientRect();
        // It is visible if it has some dimensions and is within the visible area
        return (
            rect.width > 0 && rect.height > 0 && rect.bottom >= 0 &&rect.right >= 0 &&
            rect.left <= (window.innerWidth || document.documentElement.clientWidth) &&
            rect.top <= (window.innerHeight || document.documentElement.clientHeight)
        );
    }

    // Searches all buttons on the page and clicks the first one matching the keywords
    findAndClickButton(keywords) {
        if (this.alreadyClicked) return false;

        const allElements = document.querySelectorAll("button, input[type='button'], a, [role='button']");

        for (const el of allElements) {
            const textContent = (el.textContent || "").toLowerCase().trim();
            const ariaLabel = (el.getAttribute("aria-label") || "").toLowerCase().trim();

            // We check whether the element is inside a "cookie banner" (up to 3 parent levels up)
            let temp = el;
            let isCookieBanner = false;
            for (let i = 0; i < 3 && temp; i++) {
                const combinedParentText = (temp.textContent || "").toLowerCase();
                if (this.COOKIE_BANNERS.some(banner => combinedParentText.includes(banner))) {
                    isCookieBanner = true;
                    break;
                }
                temp = temp.parentElement;
            }
            if (!isCookieBanner) continue;

            // Match against keywords
            const found = keywords.some(keyword =>
                textContent.includes(keyword) || ariaLabel.includes(keyword)
            );

            if (found && this.isElementVisible(el)) {
                console.log(`[AutoCookies] Clicking the element: "${el.textContent}"`);
                el.click();
                this.alreadyClicked = true;
                return true; // Click succeeded
            }
        }
        return false; // Nothing was found to click
    }
}

// MARK: - Class responsible for automatic scrolling
class AutoScroller {
    constructor(initialSpeed = 0.6) {
        this.speed = initialSpeed;
        this.isScrolling = false;
        this.animationFrameId = null; // id returned by requestAnimationFrame (needed to stop the animation)
    }

    start() {
        if (this.isScrolling) return;
        this.isScrolling = true;

        // We disable smooth scroll so automatic scrolling works correctly
        document.documentElement.style.scrollBehavior = "auto";

        let lastTimestamp = null;
        const scrollStep = (timestamp) => {
            if (!this.isScrolling) return;
            if (lastTimestamp === null) {
                lastTimestamp = timestamp;
            }
            
            // Scroll amount depends on the actual time passed
            const delta = timestamp - lastTimestamp;
            lastTimestamp = timestamp;
            const pixelsToScroll = this.speed * (delta / 15); // Max 1px per frame

            window.scrollBy(0, pixelsToScroll);
            this.animationFrameId = requestAnimationFrame(scrollStep);
        };

        this.animationFrameId = requestAnimationFrame(scrollStep);
    }

    stop() {
        if (!this.isScrolling) return;
        this.isScrolling = false;

        if (this.animationFrameId !== null) {
            cancelAnimationFrame(this.animationFrameId);
            this.animationFrameId = null;
        }
    }

    setSpeed(newSpeed) {
        this.speed = parseFloat(newSpeed);
        if (this.isScrolling) {
            this.stop();
            this.start();
        }
    }
}

// MARK: - Main class responsible for initialization and managing logic (AutoCookies, AutoScroller, event listeners and messages)
class Content {
    constructor() {
        this.autoCookies = new AutoCookies();
        this.autoScroller = new AutoScroller();
        this.handleUserScroll = this.handleUserScroll.bind(this);

        // Listener for messages (enable/disable toggle, speed change) from background/popup
        browser.runtime.onMessage.addListener((message) => {
            switch (message.type) {
                case "SCROLL_SPEED_CHANGED": {
                    const newSpeed = message.payload;
                    this.autoScroller.setSpeed(newSpeed);
                    break;
                }
                case "AUTO_SCROLL_ENABLED_CHANGED": {
                    const enabled = !!message.payload;
                    if (!enabled) { this.autoScroller.stop(); }
                    break;
                }
                default:
                    break;
            }
        });

        // Listener for a message requesting page content
        browser.runtime.onMessage.addListener((request, sender, sendResponse) => {
            // Stop execution if we are inside a frame
            if (window.self !== window.top) {
                return false;
            }
            
            if (request.type === "GET_PAGE_CONTENT") {
                const text = document.body.innerText || "";
                sendResponse({ text });
                return true;
            }
            
            if (request.type === "EXTRACT_PAGE_TEXT") {
                const selectors = ["article", "main", ".content", ".post", "#main", "body"];
                let collectedText = [];

                for (const selector of selectors) {
                    const elements = document.querySelectorAll(selector);
                    elements.forEach(el => {
                        const text = el.innerText?.trim();
                        if (text && text.length > 200) {
                            collectedText.push(text);
                        }
                    });
                }

                let textContent = collectedText.join("\n\n").trim();

                if (!textContent) {
                    textContent = document.body?.innerText?.trim() || "**[No content found]**";
                }

                const finalText = textContent.slice(0, 20000);
                sendResponse({ finalText });
                return true;
            }
        });
    }
    
    addGestureScrollTrigger() {
        let touchStartX = 0;
        let touchStartY = 0;
        let touchStartTime = 0;
        
        // Get the starting touch point
        window.addEventListener("touchstart", (e) => {
            const touch = e.touches[0];
            touchStartX = touch.clientX;
            touchStartY = touch.clientY;
            touchStartTime = Date.now();
        }, { passive: true }); // passive: true improves scroll performance
        
        // Analyze the movement after the finger is lifted
        window.addEventListener("touchend", async (e) => {
            const touch = e.changedTouches[0];
            const touchEndX = touch.clientX;
            const touchEndY = touch.clientY;
            const touchDuration = Date.now() - touchStartTime;
            
            // Calculate the offsets
            const diffX = touchStartX - touchEndX; // Positive = swipe left, Negative = swipe right
            const diffY = touchStartY - touchEndY; // Used to detect whether it wasn’t a vertical scroll
            
            // Sensitivity configuration
            const minSwipeDistance = 80; // Minimum horizontal swipe distance (px)
            const maxVerticalDeviation = 60; // Maximum vertical deviation (px) – to avoid triggering during normal page scrolling
            const maxDuration = 500; // Maximum gesture duration (ms)
            
            // Conditions for detecting a valid gesture
            const isHorizontalSwipe =
            touchDuration < maxDuration && // The gesture was fast enough
            Math.abs(diffX) > minSwipeDistance && // Horizontal movement is large enough
            Math.abs(diffY) < maxVerticalDeviation; // Vertical movement is small (this is not a page scroll down)
            
            if (!isHorizontalSwipe) return;
            
            try {
                const hostSettings = await this.fetchCurrentSettingsFromHost();
                const autoScrollEnabledFromHost = !!hostSettings.autoScrollEnabled;
                
                if (!autoScrollEnabledFromHost) {
                    console.log("[AutoScroll] Gesture ignored – feature disabled in host app.");
                    return;
                }
                
                if (this.autoScroller.isScrolling) return;
                
                // Set the speed: first from the host, then from local storage, and finally default
                if (hostSettings?.scrollSpeed !== undefined) {
                    this.autoScroller.setSpeed(hostSettings.scrollSpeed);
                } else {
                    const { scrollSpeed = 0.6 } = await browser.storage.local.get("scrollSpeed");
                    this.autoScroller.setSpeed(scrollSpeed);
                }
                
                this.autoScroller.start();
                await browser.storage.local.set({ autoScrollEnabled: true });
                console.log("[AutoScroll] AutoScroll triggered by horizontal swipe");
            } catch (err) { console.error("[AutoScroll] Failed to fetch host settings:", err); }
        }, { passive: true });
    }


    // Main initialization of the content script
    async init() {
        try {
            // Fetch settings from background -> Swift
            const hostSettings = await this.fetchCurrentSettingsFromHost();
            const cookieClickerEnabledFromHost = !!hostSettings.cookieClickerEnabled;
            
            // Configure AutoCookies based on current settings
            const rawAction = hostSettings.cookieClickerActionRaw;
            const actionsOrder = this.mapCookieActionRawToOrder(rawAction);
            
            if (cookieClickerEnabledFromHost && actionsOrder.length > 0) {
                this.autoCookies.setEnabledState(true, actionsOrder, hostSettings.cookieClickerCounter ?? -1);
            } else { this.autoCookies.setEnabledState(false); }
            
            // Auto-scroll handling
            const response = await browser.runtime.sendMessage({ type: "SHOULD_RESET_AUTO_SCROLL" });
            if (response.shouldReset) {
                await browser.storage.local.set({ autoScrollEnabled: false });
            }
            const { scrollSpeed = 0.6 } = await browser.storage.local.get("scrollSpeed");
            this.autoScroller.setSpeed(scrollSpeed);
            
            // Attach listeners
            this.addManualScrollListeners();
            this.addPageExitListener();
            
            // Initialize AutoCookies
            this.autoCookies.init();
            
            // Gesture for triggering AutoScroll
            this.addGestureScrollTrigger();
            
        } catch (err) { console.error("Error initializing content script:", err); }
    }

    // Helper for fetching current settings
    fetchCurrentSettingsFromHost() {
        return new Promise((resolve, reject) => {
            browser.runtime.sendMessage({ action: "GET_SETTINGS" }, (response) => {
                if (browser.runtime.lastError) {
                    reject(browser.runtime.lastError);
                    return;
                }
                if (!response) {
                    reject("No response from GET_SETTINGS");
                    return;
                }
                resolve(response);
            });
        });
    }

    addManualScrollListeners() {
        window.addEventListener("wheel", this.handleUserScroll, { passive: true });
        window.addEventListener("touchstart", this.handleUserScroll, { passive: true });
        window.addEventListener("keydown", this.handleUserScroll, { passive: true });
    }
    
    // Maps CookieAction raw value from the host app to the AutoCookies actions order
    mapCookieActionRawToOrder(raw) {
        if (!raw || typeof raw !== "string") return [];
        
        const value = raw.trim().toLowerCase();
        
        // CookieAction.rawValue w Swift:
        // case priorityAccept = "Accept, then Reject"
        // case priorityReject = "Reject, then Accept"
        // case onlyAccept = "Only Accept"
        // case onlyReject = "Only Reject"
        
        if (value === "accept, then reject") {
            return ["accept", "reject"];
        }
        
        if (value === "reject, then accept") {
            return ["reject", "accept"];
        }
        
        if (value === "only accept") {
            return ["accept"];
        }
        
        if (value === "only reject") {
            return ["reject"];
        }
        
        // by default: only reject
        return ["reject"];
    }

    async handleUserScroll() {
        if (this.autoScroller.isScrolling) {
            this.autoScroller.stop();
            await browser.storage.local.set({ autoScrollEnabled: false });
        }
    }

    addPageExitListener() {
        window.addEventListener("pagehide", async () => {
            if (this.autoScroller.isScrolling) {
                this.autoScroller.stop();
                await browser.storage.local.set({ autoScrollEnabled: false });
            }
        });
        
        window.addEventListener("beforeunload", () => {
            if (this.autoScroller.isScrolling) {
                this.autoScroller.stop();
                browser.storage.local.set({ autoScrollEnabled: false });
            }
        });
    }
}

// Create an instance and run initialization
const content = new Content();
content.init();
