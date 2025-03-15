// Sprawdzamy czy skrypt już był wczytany w tym samym dokumencie
if (window.cookieScriptLoaded) {
    console.log("[Cookies] Skrypt już był uruchomiony – pomijam dalsze ładowanie.");
} else {
    window.cookieScriptLoaded = true;
    
    window.addEventListener("load", () => {
        
        // Małe opóźnienie aby DOM zdążył się zbudować
        setTimeout(async () => {
            try {
                const { cookiesEnabled = false } = await browser.storage.local.get("cookiesEnabled");
                console.log(`[Cookies] cookiesEnabled: ${cookiesEnabled}`);
                
                if (cookiesEnabled) {
                    // Najpierw próbujemy odrzucić
                    const rejected = findAndClickButton(REJECT_KEYWORDS);
                    if (!rejected) {
                        // Jeśli nie udało się odrzucić to akceptujemy
                        findAndClickButton(ACCEPT_KEYWORDS);
                    }
                }
            } catch (err) {
                console.error("[Cookies] Błąd pobierania cookiesEnabled z storage:", err);
            }
        }, 500);
    });
}

const REJECT_KEYWORDS = [
    "decline", "reject", "odrzuć", "nie zgadzam", "nie zgadzam się", "nie wyrażam zgody", "brak zgody",
    "nie akceptuj", "odrzuć wszystko", "odrzuć wszystkie", "odmowa", "disagree", "deny", "block",
    "refuse", "not allow", "do not accept", "do not agree", "reject all", "essential cookies only",
    "odrzucam", "odrzucam wszystko", "odrzucić", "nie zezwalam", "blokuj", "nie akceptuję", "odrzucenie",
    "odmowa", "anuluj", "zamknij", "essential cookies", "only essential cookies", "odrzucenie wszystkich",
    "i decline", "i reject", "reject additional cookies", "reject cookies", "decline cookies",
    "odrzuć opcjonalne pliki cookie", "odrzuć niewymagane", "odrzuć wszystkie poza niezbędnymi"
];

const ACCEPT_KEYWORDS = [
    "accept", "agree", "allow", "consent", "approve", "understand", "permit", "confirm",
    "akceptuj", "zgadzam się", "zezwól", "potwierdzam", "zatwierdź", "przyjmuję", "rozumiem", "akceptuję",
    "zgadzam", "zaakceptuj wszystko", "akceptuj wszystkie", "zaakceptuj wszystkie", "wchodzę do serwisu",
    "accept all", "zezwól na wszystkie", "akceptuj wszystko", "zezwól na wszystko", "przejdź do serwisu",
    "i agree", "i accept", "accept additional cookies", "accept cookies", "zezwól na wszystkie lokalizacje",
    "akceptuję i przechodzę do serwisu", "przejdź", "przechodzę do serwisu", "wchodzę", "zgoda", "zgodę"
];

const COOKIE_BANNERS = [
    "cookie", "cookies", "zgoda", "ciasteczka", "ciasteczek", "cookie,", "cookies,", "cookies:",
    "prywatność", "zgodę", "zgode", "prywatność:", "ciasteczek,", "ciasteczka,", "cookie:"
];

let alreadyClicked = false;

function findAndClickButton(keywords) {
    if (alreadyClicked) return false;

    const allElements = document.querySelectorAll("button, input[type='button'], a, [role='button']");

    for (const el of allElements) {
        const textContent = (el.textContent || "").toLowerCase().trim();
        const ariaLabel   = (el.getAttribute("aria-label") || "").toLowerCase().trim();

        // Czy element jest wewnątrz "cookie banner"?
        let parent = el;
        let isCookieBanner = false;
        let temp = el;
        for (let i = 0; i < 5 && temp; i++) {
            if (COOKIE_BANNERS.some(banner => (temp.textContent || "").toLowerCase().includes(banner))) {
                isCookieBanner = true;
                break;
            }
            temp = temp.parentElement;
        }
        if (!isCookieBanner) continue;

        // Sprawdzamy czy dany element pasuje do słowa kluczowego
        const found = keywords.some(keyword =>
            textContent.includes(keyword) || ariaLabel.includes(keyword)
        );

        // Dodatkowe ograniczenie długości tekstu
        if (found && textContent.length < 35) {
            console.log(`[Cookies] Klikam w element: "${el.textContent}"`);
            el.click();
            alreadyClicked = true;
            return true; // Udało się kliknąć
        }
    }
    return false; // Nie znaleźliśmy przycisku
}
