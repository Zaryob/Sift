(() => {
  if (window.top !== window) return;

  const FEED_TYPES = new Set([
    "application/rss+xml",
    "application/atom+xml",
    "application/feed+json",
    "application/rdf+xml",
    "text/rss+xml"
  ]);

  const DISMISS_KEY = `sift_banner_dismissed:${window.location.hostname}`;

  function discoverFeeds() {
    const seen = new Set();
    const feeds = [];

    const links = document.querySelectorAll('link[rel~="alternate"][href]');
    for (const link of links) {
      const type = (link.getAttribute("type") || "").toLowerCase().split(";")[0].trim();
      if (!FEED_TYPES.has(type)) continue;

      const rawHref = link.getAttribute("href");
      if (!rawHref) continue;

      try {
        const absolute = new URL(rawHref, document.baseURI).href;
        if (!absolute.startsWith("http://") && !absolute.startsWith("https://")) continue;
        if (seen.has(absolute)) continue;
        seen.add(absolute);

        const title = (link.getAttribute("title") || document.title || new URL(absolute).hostname).trim();
        const kind = type.includes("atom") ? "Atom" : type.includes("json") ? "JSON" : "RSS";
        feeds.push({ title, url: absolute, kind });
      } catch (_) {}
    }

    return feeds;
  }

  function showAutoBanner(feeds) {
    if (!feeds.length) return;
    if (document.getElementById("sift-rss-banner-host")) return;
    try {
      if (sessionStorage.getItem(DISMISS_KEY) === "1") return;
    } catch (_) {}

    const primaryFeed = feeds[0];
    const subscribeHref = `sift://subscribe?url=${encodeURIComponent(primaryFeed.url)}`;

    const host = document.createElement("div");
    host.id = "sift-rss-banner-host";
    host.style.cssText = "all:initial;position:fixed;left:16px;right:16px;bottom:calc(16px + env(safe-area-inset-bottom, 0px));z-index:2147483647;display:flex;justify-content:center;pointer-events:none;";

    const shadow = host.attachShadow({ mode: "open" });

    const style = document.createElement("style");
    style.textContent = `
      :host { color-scheme: light dark; }
      .pill {
        pointer-events: auto;
        display: flex;
        align-items: center;
        gap: 10px;
        max-width: 360px;
        width: 100%;
        padding: 10px 12px 10px 14px;
        border-radius: 16px;
        background: rgba(255, 255, 255, 0.92);
        color: #1d1d1f;
        border: 1px solid rgba(0, 0, 0, 0.08);
        box-shadow: 0 10px 30px rgba(0, 0, 0, 0.16);
        backdrop-filter: blur(18px);
        -webkit-backdrop-filter: blur(18px);
        font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", sans-serif;
        animation: siftSlideUp 0.28s cubic-bezier(0.22, 1, 0.36, 1);
      }
      @media (prefers-color-scheme: dark) {
        .pill {
          background: rgba(28, 28, 30, 0.92);
          color: #f5f5f7;
          border-color: rgba(255, 255, 255, 0.14);
          box-shadow: 0 10px 30px rgba(0, 0, 0, 0.45);
        }
        .sub { color: #98989d; }
        .close { color: #98989d; background: rgba(255,255,255,0.08); }
      }
      .dot {
        width: 10px;
        height: 10px;
        border-radius: 50%;
        background: #ff6b00;
        flex-shrink: 0;
      }
      .meta {
        min-width: 0;
        flex: 1;
      }
      .title {
        font-size: 13px;
        font-weight: 600;
        line-height: 1.25;
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
      }
      .sub {
        font-size: 11px;
        color: #6e6e73;
        line-height: 1.25;
        margin-top: 1px;
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
      }
      .cta {
        flex-shrink: 0;
        background: #ff6b00;
        color: #ffffff;
        text-decoration: none;
        font-size: 12px;
        font-weight: 600;
        padding: 7px 12px;
        border-radius: 10px;
      }
      .close {
        flex-shrink: 0;
        border: none;
        width: 24px;
        height: 24px;
        border-radius: 50%;
        background: rgba(0, 0, 0, 0.06);
        color: #6e6e73;
        font-size: 14px;
        line-height: 1;
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
      }
      @keyframes siftSlideUp {
        from { opacity: 0; transform: translateY(14px); }
        to { opacity: 1; transform: translateY(0); }
      }
    `;

    const pill = document.createElement("div");
    pill.className = "pill";

    const dot = document.createElement("span");
    dot.className = "dot";

    const meta = document.createElement("div");
    meta.className = "meta";

    const title = document.createElement("div");
    title.className = "title";
    title.textContent = feeds.length === 1 ? primaryFeed.title : `${feeds.length} feeds available`;

    const sub = document.createElement("div");
    sub.className = "sub";
    sub.textContent = `${primaryFeed.kind} · Sift`;

    meta.appendChild(title);
    meta.appendChild(sub);

    const cta = document.createElement("a");
    cta.className = "cta";
    cta.href = subscribeHref;
    cta.textContent = "Add to Sift";
    cta.addEventListener("click", () => {
      host.remove();
    });

    const closeBtn = document.createElement("button");
    closeBtn.className = "close";
    closeBtn.type = "button";
    closeBtn.setAttribute("aria-label", "Dismiss");
    closeBtn.textContent = "×";
    closeBtn.addEventListener("click", () => {
      try { sessionStorage.setItem(DISMISS_KEY, "1"); } catch (_) {}
      host.remove();
    });

    pill.appendChild(dot);
    pill.appendChild(meta);
    pill.appendChild(cta);
    pill.appendChild(closeBtn);

    shadow.appendChild(style);
    shadow.appendChild(pill);
    document.documentElement.appendChild(host);
  }

  function reportFeeds() {
    const feeds = discoverFeeds();
    try {
      browser.runtime.sendMessage({
        type: "SIFT_FEEDS_DISCOVERED",
        pageUrl: window.location.href,
        pageTitle: document.title || window.location.hostname,
        feeds
      });
    } catch (_) {}

    if (feeds.length > 0) {
      showAutoBanner(feeds);
    }
  }

  browser.runtime.onMessage.addListener((message, _sender, sendResponse) => {
    if (message && message.type === "SIFT_GET_FEEDS") {
      sendResponse({
        pageUrl: window.location.href,
        pageTitle: document.title || window.location.hostname,
        feeds: discoverFeeds()
      });
      return true;
    }
  });

  reportFeeds();
})();
