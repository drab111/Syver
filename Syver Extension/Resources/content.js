// content.js

// Klasa odpowiedzialna za automatyczne klikanie przycisków dot. Cookies
class AutoCookies {
    constructor() {
        // Słowa kluczowe do przycisków odrzucania
        this.REJECT_KEYWORDS = [
            "decline", "reject", "odrzuć", "nie zgadzam", "nie zgadzam się", "nie wyrażam zgody", "brak zgody",
            "nie akceptuj", "odrzuć wszystko", "odrzuć wszystkie", "odmowa", "disagree", "deny", "block",
            "refuse", "not allow", "do not accept", "do not agree", "reject all", "essential cookies only",
            "odrzucam", "odrzucam wszystko", "odrzucić", "nie zezwalam", "blokuj", "nie akceptuję", "odrzucenie",
            "odmowa", "essential cookies", "only essential cookies", "odrzucenie wszystkich",
            "i decline", "i reject", "reject additional cookies", "reject cookies", "decline cookies", "no, thank you",
            "odrzuć opcjonalne pliki cookie", "odrzuć niewymagane", "odrzuć wszystkie poza niezbędnymi"
        ];

        // Słowa kluczowe do przycisków akceptacji
        this.ACCEPT_KEYWORDS = [
            "accept", "agree", "allow", "consent", "approve", "understand", "permit", "confirm", "tylko niezbędne",
            "akceptuj", "zgadzam się", "zezwól", "potwierdzam", "zatwierdź", "przyjmuję", "rozumiem", "akceptuję",
            "zgadzam", "zaakceptuj wszystko", "akceptuj wszystkie", "zaakceptuj wszystkie", "wchodzę do serwisu",
            "accept all", "zezwól na wszystkie", "akceptuj wszystko", "zezwól na wszystko", "przejdź do serwisu",
            "i agree", "i accept", "accept additional cookies", "accept cookies", "zezwól na wszystkie lokalizacje",
            "akceptuję i przechodzę do serwisu", "przechodzę do serwisu", "wchodzę", "zgoda", "zgodę",
            "potwierdzam wybrane", "potwierdzam wszystkie", "tak, zgadzam się", "continue"
        ];

        // Identyfikatory bannera cookies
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
            // Po załadowaniu okna startujemy z kilkoma próbami klikania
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


    // Sprawdza czy element jest widoczny w dokumencie
    isElementVisible(el) {
        if (!el) return false;
        const rect = el.getBoundingClientRect();
        // Jest widoczny jeśli ma jakieś wymiary i jest w obszarze widocznym
        return (
            rect.width > 0 && rect.height > 0 && rect.bottom >= 0 &&rect.right >= 0 &&
            rect.left <= (window.innerWidth || document.documentElement.clientWidth) &&
            rect.top <= (window.innerHeight || document.documentElement.clientHeight)
        );
    }

    // Przeszukuje wszystkie przyciski na stronie i klika w pierwszy pasujący do słów kluczowych
    findAndClickButton(keywords) {
        if (this.alreadyClicked) return false;

        const allElements = document.querySelectorAll("button, input[type='button'], a, [role='button']");

        for (const el of allElements) {
            const textContent = (el.textContent || "").toLowerCase().trim();
            const ariaLabel = (el.getAttribute("aria-label") || "").toLowerCase().trim();

            // Sprawdzamy, czy element jest wewnątrz "cookie banner" (maks. 3 rodziców w górę)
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

            // Dopasowanie do słów kluczowych
            const found = keywords.some(keyword =>
                textContent.includes(keyword) || ariaLabel.includes(keyword)
            );

            if (found && this.isElementVisible(el)) {
                console.log(`[AutoCookies] Clicking the element: "${el.textContent}"`);
                el.click();
                this.alreadyClicked = true;
                return true; // Udało się kliknąć
            }
        }
        return false; // Nie znaleziono nic do kliknięcia
    }
}

// Klasa odpowiedzialna za automatyczne przewijanie
class AutoScroller {
    constructor(initialSpeed = 0.6) {
        this.speed = initialSpeed;
        this.isScrolling = false;
        this.animationFrameId = null; // id zwracane przez requestAnimationFrame (potrzebne do zatrzymania animacji)
    }

    start() {
        if (this.isScrolling) return;
        this.isScrolling = true;

        // Wyłączamy smooth scroll aby automatyczne przewijanie działało
        document.documentElement.style.scrollBehavior = "auto";

        let lastTimestamp = null;
        const scrollStep = (timestamp) => {
            if (!this.isScrolling) return;
            if (lastTimestamp === null) {
                lastTimestamp = timestamp;
            }
            
            // Scroll zależy od rzeczywistego czasu
            const delta = timestamp - lastTimestamp;
            lastTimestamp = timestamp;
            const pixelsToScroll = this.speed * (delta / 15); // Max 1px na klatkę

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

// Klasa główna, odpowiedzialna za inicjalizację i zarządzanie logiką (AutoCookies, AutoScroller, nasłuchy zdarzeń i komunikaty)
class Content {
    constructor() {
        this.autoCookies = new AutoCookies();
        this.autoScroller = new AutoScroller();
        this.handleUserScroll = this.handleUserScroll.bind(this);

        // Nasłuch komunikatów (zmiana włącz/wyłącz, zmiana prędkości) od background/popup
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

        // Nasłuch na komunikat o pobranie zawartości strony
        browser.runtime.onMessage.addListener((request, sender, sendResponse) => {
            // Zakończ działanie, jeśli jesteśmy w ramce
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
        
        // Pobieramy punkt początkowy dotyku
        window.addEventListener("touchstart", (e) => {
            const touch = e.touches[0];
            touchStartX = touch.clientX;
            touchStartY = touch.clientY;
            touchStartTime = Date.now();
        }, { passive: true }); // passive: true poprawia wydajność scrollowania
        
        // Analizujemy ruch po oderwaniu palca
        window.addEventListener("touchend", async (e) => {
            const touch = e.changedTouches[0];
            const touchEndX = touch.clientX;
            const touchEndY = touch.clientY;
            const touchDuration = Date.now() - touchStartTime;
            
            // Obliczamy przesunięcia
            const diffX = touchStartX - touchEndX; // Dodatnie = swipe w lewo, Ujemne = swipe w prawo
            const diffY = touchStartY - touchEndY; // Używane do wykrycia czy to nie był scroll pionowy
            
            // Konfiguracja czułości
            const minSwipeDistance = 80; // Minimalna długość swipe'a w poziomie (px)
            const maxVerticalDeviation = 60; // Maksymalne odchylenie w pionie (px) - żeby nie łapało przy przewijaniu strony
            const maxDuration = 500; // Maksymalny czas trwania gestu (ms)
            
            // Warunki wykrycia poprawnego gestu
            const isHorizontalSwipe =
            touchDuration < maxDuration && // Gest był wystarczająco szybki
            Math.abs(diffX) > minSwipeDistance && // Przesunięcie poziome jest wystarczające
            Math.abs(diffY) < maxVerticalDeviation; // Przesunięcie pionowe jest małe (to nie jest scroll strony w dół)
            
            if (!isHorizontalSwipe) return;
            
            try {
                const hostSettings = await this.fetchCurrentSettingsFromHost();
                const autoScrollEnabledFromHost = !!hostSettings.autoScrollEnabled;
                
                if (!autoScrollEnabledFromHost) {
                    console.log("[AutoScroll] Gesture ignored – feature disabled in host app.");
                    return;
                }
                
                if (this.autoScroller.isScrolling) return;
                
                // Ustawiamy prędkość: najpierw z hosta, potem z local storage, na końcu default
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


    // Główna inicjalizacja Content Scriptu
    async init() {
        try {
            // Pobieramy ustawienia z background -> Swift
            const hostSettings = await this.fetchCurrentSettingsFromHost();
            const cookieClickerEnabledFromHost = !!hostSettings.cookieClickerEnabled;
            
            // Ustawiamy AutoCookies w zależności od aktualnych ustawień
            const rawAction = hostSettings.cookieClickerActionRaw;
            const actionsOrder = this.mapCookieActionRawToOrder(rawAction);
            
            if (cookieClickerEnabledFromHost && actionsOrder.length > 0) {
                this.autoCookies.setEnabledState(true, actionsOrder, hostSettings.cookieClickerCounter ?? -1);
            } else { this.autoCookies.setEnabledState(false); }
            
            // Obsługa auto-scroll
            const response = await browser.runtime.sendMessage({ type: "SHOULD_RESET_AUTO_SCROLL" });
            if (response.shouldReset) {
                await browser.storage.local.set({ autoScrollEnabled: false });
            }
            const { scrollSpeed = 0.6 } = await browser.storage.local.get("scrollSpeed");
            this.autoScroller.setSpeed(scrollSpeed);
            
            // Podpinamy nasłuchy
            this.addManualScrollListeners();
            this.addPageExitListener();
            
            // Inicjujemy AutoCookies
            this.autoCookies.init();
            
            // Gest do wyzwalania AutoScrolla
            this.addGestureScrollTrigger();
            
        } catch (err) { console.error("Error initializing content script:", err); }
    }

    // Helper do pobrania bieżących ustawień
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
    
    // Mapuje raw value CookieAction z host app na kolejność akcji AutoCookies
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
        
        // domyślnie tylko reject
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

// Tworzymy instancję i wywołujemy inicjalizację
const content = new Content();
content.init();
