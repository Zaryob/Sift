function makeSubscribeHref(url) {
  return `sift://subscribe?url=${encodeURIComponent(url)}`;
}

function render(payload) {
  const content = document.getElementById("content");
  const badge = document.getElementById("status-badge");
  content.innerHTML = "";

  const feeds = payload && Array.isArray(payload.feeds) ? payload.feeds : [];
  const pageUrl = payload && payload.pageUrl ? payload.pageUrl : "";

  if (feeds.length > 0) {
    badge.textContent = feeds.length === 1 ? "1 feed found" : `${feeds.length} feeds found`;
    const list = document.createElement("div");
    list.className = "feed-list";

    for (const feed of feeds) {
      const card = document.createElement("div");
      card.className = "feed-card";

      const meta = document.createElement("div");
      meta.className = "feed-meta";

      const title = document.createElement("div");
      title.className = "feed-title";
      title.textContent = feed.title || "Feed";

      const urlEl = document.createElement("div");
      urlEl.className = "feed-url";
      urlEl.textContent = `${feed.kind || "RSS"} · ${feed.url}`;

      meta.appendChild(title);
      meta.appendChild(urlEl);

      const link = document.createElement("a");
      link.className = "add-btn";
      link.textContent = "Add";
      link.href = makeSubscribeHref(feed.url);
      link.addEventListener("click", () => {
        setTimeout(() => window.close(), 150);
      });

      card.appendChild(meta);
      card.appendChild(link);
      list.appendChild(card);
    }

    content.appendChild(list);
    return;
  }

  badge.textContent = "No tag found";
  const note = document.createElement("p");
  note.className = "muted";
  note.textContent = "No RSS link tag was advertised on this page, but Sift can still scan the site for feeds.";
  content.appendChild(note);

  if (pageUrl && (pageUrl.startsWith("http://") || pageUrl.startsWith("https://"))) {
    const btn = document.createElement("a");
    btn.className = "fallback-btn";
    btn.textContent = "Discover Feeds in Sift";
    btn.href = makeSubscribeHref(pageUrl);
    btn.addEventListener("click", () => {
      setTimeout(() => window.close(), 150);
    });
    content.appendChild(btn);
  }
}

async function init() {
  try {
    const tabs = await browser.tabs.query({ active: true, currentWindow: true });
    const tab = tabs && tabs[0];
    if (!tab || typeof tab.id !== "number") {
      render(null);
      return;
    }

    try {
      const live = await browser.tabs.sendMessage(tab.id, { type: "SIFT_GET_FEEDS" });
      if (live) {
        render(live);
        return;
      }
    } catch (_) {}

    const cached = await browser.runtime.sendMessage({
      type: "SIFT_QUERY_TAB_FEEDS",
      tabId: tab.id
    });
    render(cached || { pageUrl: tab.url || "", feeds: [] });
  } catch (_) {
    render(null);
  }
}

init();
