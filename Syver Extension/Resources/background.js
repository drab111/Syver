console.log("Background script loaded (non-persistent).");

// Nietrwały background w Safari iOS
// Tutaj możesz ewentualnie obsługiwać inne zdarzenia
// (onInstalled, onMessage, alarms, itd.)
browser.runtime.onInstalled.addListener(() => {
  console.log("Syver Extension installed/updated");
});
