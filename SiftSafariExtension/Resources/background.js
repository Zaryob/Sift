const feedsByTab = new Map();

function updateBadge(tabId, feeds) {
  if (typeof tabId !== "number") return;
  const count = Array.isArray(feeds) ? feeds.length : 0;
  browser.action.setBadgeText({
    tabId,
    text: count > 0 ? String(count) : ""
  });
  if (count > 0) {
    browser.action.setBadgeBackgroundColor({
      tabId,
      color: "#FF6B00"
    });
  }
}

browser.runtime.onMessage.addListener((message, sender, sendResponse) => {
  if (!message) return;

  if (message.type === "SIFT_FEEDS_DISCOVERED" && sender.tab && typeof sender.tab.id === "number") {
    const payload = {
      pageUrl: message.pageUrl || sender.tab.url || "",
      pageTitle: message.pageTitle || sender.tab.title || "",
      feeds: Array.isArray(message.feeds) ? message.feeds : []
    };
    feedsByTab.set(sender.tab.id, payload);
    updateBadge(sender.tab.id, payload.feeds);
    return;
  }

  if (message.type === "SIFT_QUERY_TAB_FEEDS" && typeof message.tabId === "number") {
    sendResponse(feedsByTab.get(message.tabId) || null);
    return true;
  }
});

browser.tabs.onRemoved.addListener((tabId) => {
  feedsByTab.delete(tabId);
});
