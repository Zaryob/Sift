<div align="center">

<img src="docs/icons/Sift.iconset/icon_128x128@2x.png" width="128" height="128" alt="Sift app icon">

# Sift

**A calm, native RSS reader for macOS and iOS that filters the noise and briefs you on what matters — entirely on-device.**
**macOS ve iOS için, gürültüyü filtreleyip önemli olanı özetleyen — tamamen cihaz üzerinde çalışan, sakin ve yerel bir RSS okuyucu.**

[![macOS](https://img.shields.io/badge/macOS-26.6%2B-000000?logo=apple&logoColor=white)](#requirements)
[![iOS](https://img.shields.io/badge/iOS%20%2F%20iPadOS-26.6%2B-000000?logo=apple&logoColor=white)](#requirements)
[![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-0A84FF?logo=swift&logoColor=white)](https://developer.apple.com/xcode/swiftui/)
[![SwiftData](https://img.shields.io/badge/Persistence-SwiftData-34C759)](https://developer.apple.com/xcode/swiftdata/)
[![Apple Intelligence](https://img.shields.io/badge/AI-On--device%20Foundation%20Models-AF52DE)](https://developer.apple.com/documentation/foundationmodels)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

### 🌐 Language / Dil

**[🇬🇧 English](#-english)** · **[🇹🇷 Türkçe](#-türkçe)**

<br>

<img src="docs/screenshots/reader.png" alt="Sift on macOS: library sidebar, curated SIFT Feed and reader" width="880">

</div>

---

## 🇬🇧 English

[Features](#features) · [Screenshots](#screenshots) · [Getting started](#getting-started) · [Architecture](#architecture) · [Privacy](#privacy) · [Localization](#localization) · [Roadmap](#roadmap) · [Contributing](#contributing) · [License](#license)

### Why Sift?

Most RSS readers hand you an unread counter that only grows. Sift takes the opposite stance:

- **Curate, don't hoard.** The **SIFT Feed** ranks your subscriptions, collapses near-duplicate stories, balances sources and hides low-signal posts — so you read the 50 stories that matter instead of the 1,800 that arrived.
- **Brief, don't scroll.** A **Daily Briefing** written by Apple's on-device language model summarizes your top unread stories, and can read them aloud.
- **Native, private, local.** SwiftUI and SwiftData on Apple platforms, no account, no server, no analytics. Every model request stays on your device.

### Features

#### Reading
| | |
|---|---|
| **Adaptive layout** | Three-column window on macOS that collapses to two or one column as the window narrows; navigation stack on iPhone. |
| **SIFT Feed** | A curated view that scores articles, removes duplicates and near-duplicates, balances sources and favors fresh stories. Mark any feed as **VIP** to always boost it. |
| **Smart library** | SIFT Feed, All Articles, Today, Unread and Starred — each with live counts — plus feeds grouped into collapsible folders. |
| **Reader & Web modes** | A distraction-free reader with full-text extraction, reading progress and estimated reading time, or the original page in an embedded web view. |
| **Reader appearance** | Themes (System, Paper, Sepia, Night), fonts (System, Serif, Monospace), 12–28 pt text, line spacing, column width and list density. |
| **Image lightbox** | Tap any article image to view it full size. |
| **Filters & search** | Search across articles and feeds; filter by unread, starred, today, media or VIP feeds, or exclude individual feeds. |
| **Bulk actions with undo** | Mark everything as read with a confirmation and a 5-second undo. |

#### On-device intelligence
| | |
|---|---|
| **Article summaries** | Per-article summary, key points and topics generated with Apple's [Foundation Models](https://developer.apple.com/documentation/foundationmodels) framework and cached locally. Falls back to an extractive summary when Apple Intelligence is unavailable. |
| **Daily Briefing** | A spoken-style briefing of your top unread stories with **Listen**, **Copy** and **Regenerate**. |
| **Listen to articles** | Built-in text-to-speech for any article or the briefing. |
| **On-device translation** | Foreign-language titles and articles are translated with Apple's Translation framework while keeping the original. |
| **Stories** *(preview)* | Experimental clustering that groups coverage of the same event across sources. |

#### Feeds & data
| | |
|---|---|
| **Feed discovery** | Paste any website address — Sift finds its RSS/Atom feeds, lets you pick one, and shows a live preview of recent articles before you subscribe. |
| **Starter packs** | Onboarding with curated packs: Tech & Engineering, Apple & Swift, Design & UX, Science & Space. |
| **OPML import & export** | Bring subscriptions from NetNewsWire, Reeder or Feedly; open `.opml` files directly from Finder. |
| **Background refresh** | Configurable refresh interval (5–60 min or manual) using native scheduling on macOS and `BGAppRefreshTask` on iOS. Optional launch at login. |
| **Retention** | Choose how long read articles are kept, or clean up on demand. |

#### System integration
| | |
|---|---|
| **Widgets** | "Recent Articles" widget in small, medium, large and extra-large sizes with deep links into the app, plus an **Open Sift** control. |
| **Siri & Shortcuts** | *"Read my Sift briefing"*, *"What's new in Sift?"*, *"Summarize latest article in Sift"*, and a **Summarize Article** action for Shortcuts. |
| **Menu bar extra** (macOS) | Unread count and the latest unread headlines one click away. |
| **Notifications** | Optional alerts for new high-signal articles; click to jump straight to the story. |
| **Dock badge** | Unread count on the app icon. |
| **Deep links** | `sift://` and `rssreader://` URLs for feeds and articles. |

#### Keyboard shortcuts (macOS)

| Key | Action |
|---|---|
| <kbd>J</kbd> / <kbd>K</kbd> | Next / previous article |
| <kbd>M</kbd> | Toggle read |
| <kbd>S</kbd> | Toggle star |
| <kbd>O</kbd> | Open the original article in the browser |
| <kbd>⌘</kbd><kbd>R</kbd> | Refresh all feeds |
| <kbd>⇧</kbd><kbd>⌘</kbd><kbd>R</kbd> | Mark all as read |
| <kbd>⌘</kbd><kbd>,</kbd> | Settings |
| <kbd>Esc</kbd> | Close the image lightbox |

### Screenshots

#### macOS

<table>
  <tr>
    <td width="50%"><img src="docs/screenshots/daily-briefing.png" alt="Daily Briefing generated on-device"></td>
    <td width="50%"><img src="docs/screenshots/add-feed.png" alt="Add Feed with automatic discovery and live preview"></td>
  </tr>
  <tr>
    <td align="center"><b>Daily Briefing</b> — written on-device by Apple Intelligence</td>
    <td align="center"><b>Add Feed</b> — paste a site, get a live preview</td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/ai-summary.png" alt="Inline article summary card"></td>
    <td width="50%"><img src="docs/screenshots/settings-reading.png" alt="Reading settings"></td>
  </tr>
  <tr>
    <td align="center"><b>Article summary</b> — inline, cached, private</td>
    <td align="center"><b>Reading settings</b> — themes, fonts, density</td>
  </tr>
</table>

#### iPhone

<table>
  <tr>
    <td width="25%"><img src="docs/screenshots/ios-onboarding.png" alt="Onboarding with starter packs"></td>
    <td width="25%"><img src="docs/screenshots/ios-library.png" alt="Library and folders"></td>
    <td width="25%"><img src="docs/screenshots/ios-feed.png" alt="SIFT Feed on iPhone"></td>
    <td width="25%"><img src="docs/screenshots/ios-reader.png" alt="Reader on iPhone"></td>
  </tr>
  <tr>
    <td align="center"><b>Onboarding</b></td>
    <td align="center"><b>Library</b></td>
    <td align="center"><b>SIFT Feed</b></td>
    <td align="center"><b>Reader</b></td>
  </tr>
</table>

### Getting started

#### Requirements

| | Minimum |
|---|---|
| macOS | 26.6 |
| iOS / iPadOS | 26.6 |
| Xcode | 26 |
| Apple Intelligence | Optional — needed for generated summaries and briefings; Sift falls back to extractive summaries without it |

#### Build & run

```bash
git clone https://github.com/Zaryob/Sift.git
cd Sift
open Sift.xcodeproj
```

1. Select the **Sift** scheme and a destination (**My Mac** or an iOS simulator).
2. In *Signing & Capabilities*, choose your development team for Sift and its widget, share and Safari extension targets. If you sign with a different team, update the bundle identifiers and the `group.io.github.zaryob.sift` App Group in the project and source.
3. Press <kbd>⌘</kbd><kbd>R</kbd>.

From the command line:

```bash
xcodebuild -project Sift.xcodeproj -scheme Sift -destination 'platform=macOS' -allowProvisioningUpdates build
```

#### Running the tests

```bash
xcodebuild -project Sift.xcodeproj -scheme Sift -destination 'platform=macOS' -allowProvisioningUpdates test
```

The `SiftTests` target covers the feed parser, OPML service, feed discovery, refresh service, SmartFeedFilter ranking, data pruning, deep-link routing, favicons and story clustering. Tests use in-memory SwiftData stores and mocked HTTP responses.

### Architecture

```
Sift/
├── SiftApp.swift              App entry, scenes (main window, Settings, menu bar extra)
├── ContentView.swift          Adaptive split view and onboarding gate
├── AppViewModel.swift         App-level coordination: navigation, subscriptions, deep links
├── Features/                  SwiftUI feature modules
│   ├── ArticleList/           Article list, filters, Stories preview
│   ├── ArticleDetail/         Reader, web view, speaker, image lightbox
│   ├── Briefing/              Daily Briefing sheet
│   ├── FeedList/              Sidebar, Add Feed sheet, menu bar extra
│   ├── Onboarding/            Starter packs and OPML onboarding
│   └── Settings/              General · Reading · Subscriptions
├── FeedEngine/                FeedRefreshService (actor): fetch → parse → merge → notify
├── Networking/                Conditional-GET HTTP client, feed auto-discovery
├── Parsing/                   XMLParser-based RSS 2.0 / Atom / RDF parser
├── Persistence/               SwiftData container and retention/pruning
├── Background/                Background refresh, notifications, login item
├── Clustering/                Experimental multi-source story clustering
├── Models/                    Feed, FeedItem, IntelligenceResult (@Model)
└── Shared/                    Intelligence, extraction, OPML, ranking, widgets, intents
SiftWidget/                    WidgetKit extension and Control widget
SiftTests/                     XCTest suite
tools/                         Research tooling for story-clustering evaluation
docs/                          Architecture, data flow and research notes
```

**Data flow.** `FeedRefreshService` fetches feeds concurrently with conditional GET (`ETag` / `Last-Modified`), parses them with `FeedParser`, merges new items into SwiftData, then updates notifications, the Dock badge and the widget snapshot. `ArticleEnrichmentQueue` extracts full text and generates on-device digests in the background; `SmartFeedFilter` ranks the SIFT Feed from those signals.

| Layer | Technology |
|---|---|
| UI | SwiftUI, AppKit / UIKit bridges, WebKit |
| State | Observation (`@Observable`), Combine |
| Persistence | SwiftData, App Group container |
| Networking | `URLSession` with conditional requests |
| Intelligence | FoundationModels, NaturalLanguage, Translation, AVFoundation (speech) |
| System | WidgetKit, AppIntents, UserNotifications, BackgroundTasks, ServiceManagement |

More detail: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) · [`docs/DATA_FLOW.md`](docs/DATA_FLOW.md) · [`docs/STORY_CLUSTERING_ARCHITECTURE.md`](docs/STORY_CLUSTERING_ARCHITECTURE.md)

### Privacy

- **No accounts, no servers, no analytics, no third-party SDKs.**
- All AI features run on-device through Apple's Foundation Models framework. Sift never uses Private Cloud Compute or any remote model.
- Sift contacts feeds, publishers and image hosts to discover feeds, fetch articles and display websites.
- Your library lives in a local SwiftData store. The widget reads a snapshot from a local App Group container.

[Privacy Policy](docs/PRIVACY.md) · [Support](docs/SUPPORT.md)

### Localization

Sift uses String Catalogs. English is the source language; **Turkish**, **German** and **French** translations are in progress.

| Language | Coverage |
|---|---|
| English | 100% |
| Deutsch | ~19% |
| Français | ~19% |
| Türkçe | ~15% |

Contributions to translations are very welcome — edit `Sift/Localizable.xcstrings` in Xcode.

### Roadmap

The project is under active development. A detailed engineering review with prioritized fixes lives in [`docs/CRITIQUE.md`](docs/CRITIQUE.md); product direction is in [`docs/SIFT_PRODUCT_ROADMAP.md`](docs/SIFT_PRODUCT_ROADMAP.md).

**Next up**
- [ ] Attach the test suite to the test target and run it in CI
- [ ] Parser: namespaced elements (`content:encoded`, `dc:*`, `media:*`), HTML entities, relative URLs
- [ ] Non-destructive promotional filtering and a typed settings store
- [ ] Unique constraints, tombstones and a single refresh coordinator to prevent duplicates
- [ ] Swift 6 language mode with database work on `@ModelActor`
- [ ] Full macOS menu commands (File, View, Article) and feed inspector
- [ ] Complete Turkish, German and French translations

### Contributing

Issues and pull requests are welcome. Before opening a PR:

1. Build both the **Sift** and **SiftWidgetExtension** targets for macOS and iOS.
2. Run the test suite and add tests for parser, ranking or persistence changes.
3. Keep user-facing strings in `Localizable.xcstrings`.
4. Write commit messages in English, in the imperative mood (*"Fix duplicate items on concurrent refresh"*).

### License

Sift is released under the [MIT License](LICENSE).

**[⬆ Back to language picker](#-language--dil)**

---

## 🇹🇷 Türkçe

[Özellikler](#özellikler) · [Ekran görüntüleri](#ekran-görüntüleri) · [Başlarken](#başlarken) · [Mimari](#mimari) · [Gizlilik](#gizlilik) · [Yerelleştirme](#yerelleştirme) · [Yol haritası](#yol-haritası) · [Katkıda bulunma](#katkıda-bulunma) · [Lisans](#lisans)

### Neden Sift?

Çoğu RSS okuyucu size sadece büyümeye devam eden bir "okunmadı" sayacı verir. Sift tam tersi bir duruş sergiler:

- **Biriktirmek yerine süz.** **SIFT Akışı**, aboneliklerinizi puanlar, birbirine çok benzeyen haberleri birleştirir, kaynakları dengeler ve düşük sinyalli gönderileri gizler — böylece gelen 1.800 haber yerine önemli olan 50 haberi okursunuz.
- **Kaydırmak yerine özetle.** Apple'ın cihaz üzerinde çalışan dil modeli tarafından yazılan **Günlük Özet**, en önemli okunmamış haberlerinizi özetler ve isterseniz sesli okur.
- **Yerel, özel, cihaz üzerinde.** Apple platformlarında SwiftUI ve SwiftData; hesap yok, sunucu yok, analitik yok. Her model isteği cihazınızda kalır.

### Özellikler

#### Okuma
| | |
|---|---|
| **Uyarlanabilir düzen** | macOS'ta pencere daraldıkça üç sütundan iki/tek sütuna geçen düzen; iPhone'da gezinme yığını. |
| **SIFT Akışı** | Makaleleri puanlayan, kopya/benzer haberleri kaldıran, kaynakları dengeleyen ve taze haberleri önceliklendiren özel bir görünüm. Herhangi bir akışı **VIP** olarak işaretleyerek her zaman öne çıkarabilirsiniz. |
| **Akıllı kütüphane** | SIFT Akışı, Tüm Makaleler, Bugün, Okunmamış ve Yıldızlı — her biri canlı sayaçlarıyla — ayrıca katlanabilir klasörlere gruplanmış akışlar. |
| **Okuyucu & Web modları** | Tam metin çıkarımı, okuma ilerlemesi ve tahmini okuma süresiyle dikkat dağıtmayan bir okuyucu, ya da gömülü bir web görünümünde orijinal sayfa. |
| **Okuyucu görünümü** | Temalar (Sistem, Kağıt, Sepya, Gece), yazı tipleri (Sistem, Serif, Monospace), 12–28 pt metin boyutu, satır aralığı, sütun genişliği ve liste yoğunluğu. |
| **Görsel ışık kutusu** | Herhangi bir makale görseline dokunarak tam boy görüntüleyin. |
| **Filtreler & arama** | Makaleler ve akışlar arasında arama; okunmamış, yıldızlı, bugün, medya veya VIP akışlarına göre filtreleme, ya da tek tek akışları hariç tutma. |
| **Geri alınabilir toplu işlemler** | Onay ve 5 saniyelik geri alma seçeneğiyle her şeyi okundu olarak işaretleyin. |

#### Cihaz üzerinde zeka
| | |
|---|---|
| **Makale özetleri** | Apple'ın [Foundation Models](https://developer.apple.com/documentation/foundationmodels) çerçevesiyle üretilen ve yerel olarak önbelleğe alınan makale başına özet, ana noktalar ve konular. Apple Intelligence kullanılamadığında çıkarımsal bir özete düşer. |
| **Günlük Özet** | En önemli okunmamış haberlerinizin **Dinle**, **Kopyala** ve **Yeniden Oluştur** seçenekleriyle sunulan, konuşma tarzında bir özeti. |
| **Makaleleri dinle** | Herhangi bir makale veya özet için yerleşik metinden sese dönüştürme. |
| **Cihaz üzerinde çeviri** | Yabancı dildeki başlıklar ve makaleler, orijinali korunarak Apple'ın Translation çerçevesiyle çevrilir. |
| **Hikayeler** *(önizleme)* | Aynı olayın farklı kaynaklardaki haberlerini gruplayan deneysel kümeleme. |

#### Akışlar & veri
| | |
|---|---|
| **Akış bulma** | Herhangi bir web sitesi adresini yapıştırın — Sift RSS/Atom akışlarını bulur, birini seçmenizi sağlar ve abone olmadan önce son makalelerin canlı önizlemesini gösterir. |
| **Başlangıç paketleri** | Küratörlü paketlerle onboarding: Teknoloji & Mühendislik, Apple & Swift, Tasarım & UX, Bilim & Uzay. |
| **OPML içe/dışa aktarma** | NetNewsWire, Reeder veya Feedly'den abonelikleri taşıyın; `.opml` dosyalarını doğrudan Finder'dan açın. |
| **Arka plan yenileme** | macOS'ta yerel zamanlama, iOS'ta `BGAppRefreshTask` kullanarak yapılandırılabilir yenileme aralığı (5–60 dk veya manuel). İsteğe bağlı olarak girişte başlatma. |
| **Saklama süresi** | Okunmuş makalelerin ne kadar süre tutulacağını seçin veya istediğiniz zaman temizleyin. |

#### Sistem entegrasyonu
| | |
|---|---|
| **Widget'lar** | Uygulamaya derin bağlantılarla küçük, orta, büyük ve ekstra büyük boyutlarda "Son Makaleler" widget'ı, ayrıca bir **Sift'i Aç** kontrolü. |
| **Siri & Kısayollar** | *"Sift özetimi oku"*, *"Sift'te yeni ne var?"*, *"Sift'teki son makaleyi özetle"* ve Kısayollar için bir **Makaleyi Özetle** eylemi. |
| **Menü çubuğu eklentisi** (macOS) | Okunmamış sayısı ve son okunmamış başlıklar tek tıkla uzakta. |
| **Bildirimler** | Yeni, yüksek sinyalli makaleler için isteğe bağlı uyarılar; tıklayınca doğrudan haberin üzerine gider. |
| **Dock rozeti** | Uygulama simgesinde okunmamış sayısı. |
| **Derin bağlantılar** | Akışlar ve makaleler için `sift://` ve `rssreader://` URL'leri. |

#### Klavye kısayolları (macOS)

| Tuş | Eylem |
|---|---|
| <kbd>J</kbd> / <kbd>K</kbd> | Sonraki / önceki makale |
| <kbd>M</kbd> | Okundu durumunu değiştir |
| <kbd>S</kbd> | Yıldızı değiştir |
| <kbd>O</kbd> | Orijinal makaleyi tarayıcıda aç |
| <kbd>⌘</kbd><kbd>R</kbd> | Tüm akışları yenile |
| <kbd>⇧</kbd><kbd>⌘</kbd><kbd>R</kbd> | Tümünü okundu işaretle |
| <kbd>⌘</kbd><kbd>,</kbd> | Ayarlar |
| <kbd>Esc</kbd> | Görsel ışık kutusunu kapat |

### Ekran görüntüleri

#### macOS

<table>
  <tr>
    <td width="50%"><img src="docs/screenshots/daily-briefing.png" alt="Cihaz üzerinde oluşturulan Günlük Özet"></td>
    <td width="50%"><img src="docs/screenshots/add-feed.png" alt="Otomatik bulma ve canlı önizlemeyle Akış Ekle"></td>
  </tr>
  <tr>
    <td align="center"><b>Günlük Özet</b> — Apple Intelligence tarafından cihaz üzerinde yazılır</td>
    <td align="center"><b>Akış Ekle</b> — bir site yapıştırın, canlı önizleme alın</td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/ai-summary.png" alt="Satır içi makale özet kartı"></td>
    <td width="50%"><img src="docs/screenshots/settings-reading.png" alt="Okuma ayarları"></td>
  </tr>
  <tr>
    <td align="center"><b>Makale özeti</b> — satır içi, önbelleğe alınmış, özel</td>
    <td align="center"><b>Okuma ayarları</b> — temalar, yazı tipleri, yoğunluk</td>
  </tr>
</table>

#### iPhone

<table>
  <tr>
    <td width="25%"><img src="docs/screenshots/ios-onboarding.png" alt="Başlangıç paketleriyle onboarding"></td>
    <td width="25%"><img src="docs/screenshots/ios-library.png" alt="Kütüphane ve klasörler"></td>
    <td width="25%"><img src="docs/screenshots/ios-feed.png" alt="iPhone'da SIFT Akışı"></td>
    <td width="25%"><img src="docs/screenshots/ios-reader.png" alt="iPhone'da okuyucu"></td>
  </tr>
  <tr>
    <td align="center"><b>Onboarding</b></td>
    <td align="center"><b>Kütüphane</b></td>
    <td align="center"><b>SIFT Akışı</b></td>
    <td align="center"><b>Okuyucu</b></td>
  </tr>
</table>

### Başlarken

#### Gereksinimler

| | Minimum |
|---|---|
| macOS | 26.6 |
| iOS / iPadOS | 26.6 |
| Xcode | 26 |
| Apple Intelligence | İsteğe bağlı — üretilen özetler ve günlük özet için gerekli; Apple Intelligence olmadan Sift çıkarımsal özete düşer |

#### Derleme & çalıştırma

```bash
git clone https://github.com/Zaryob/Sift.git
cd Sift
open Sift.xcodeproj
```

1. **Sift** şemasını ve bir hedef seçin (**My Mac** veya bir iOS simülatörü).
2. *Signing & Capabilities* altında Sift, widget, paylaşım ve Safari uzantısı hedefleri için geliştirme ekibinizi seçin. Farklı bir ekiple imzalıyorsanız bundle identifier’ları ve `group.io.github.zaryob.sift` App Group’unu projede ve kaynak kodda güncelleyin.
3. <kbd>⌘</kbd><kbd>R</kbd>'ye basın.

Komut satırından:

```bash
xcodebuild -project Sift.xcodeproj -scheme Sift -destination 'platform=macOS' -allowProvisioningUpdates build
```

#### Testleri çalıştırma

```bash
xcodebuild -project Sift.xcodeproj -scheme Sift -destination 'platform=macOS' -allowProvisioningUpdates test
```

`SiftTests` hedefi akış ayrıştırmayı, OPML servisini, akış bulmayı, yenileme servisini, SmartFeedFilter sıralamasını, veri budamayı, derin bağlantı yönlendirmesini, favicon’ları ve hikâye kümelemeyi kapsar. Testler bellek içi SwiftData depoları ve sahte HTTP yanıtları kullanır.

### Mimari

```
Sift/
├── SiftApp.swift              Uygulama girişi, sahneler (ana pencere, Ayarlar, menü çubuğu eklentisi)
├── ContentView.swift          Uyarlanabilir split view ve onboarding kapısı
├── AppViewModel.swift         Uygulama düzeyi koordinasyon: gezinme, abonelikler, derin bağlantılar
├── Features/                  SwiftUI özellik modülleri
│   ├── ArticleList/           Makale listesi, filtreler, Hikayeler önizlemesi
│   ├── ArticleDetail/         Okuyucu, web görünümü, konuşmacı, görsel ışık kutusu
│   ├── Briefing/               Günlük Özet sayfası
│   ├── FeedList/               Kenar çubuğu, Akış Ekle sayfası, menü çubuğu eklentisi
│   ├── Onboarding/             Başlangıç paketleri ve OPML onboarding
│   └── Settings/               Genel · Okuma · Abonelikler
├── FeedEngine/                 FeedRefreshService (actor): getir → ayrıştır → birleştir → bildir
├── Networking/                 Koşullu-GET HTTP istemcisi, akış otomatik bulma
├── Parsing/                    XMLParser tabanlı RSS 2.0 / Atom / RDF ayrıştırıcı
├── Persistence/                SwiftData container ve saklama/budama
├── Background/                 Arka plan yenileme, bildirimler, giriş öğesi
├── Clustering/                 Deneysel çok kaynaklı hikaye kümeleme
├── Models/                     Feed, FeedItem, IntelligenceResult (@Model)
└── Shared/                     Zeka, çıkarım, OPML, sıralama, widget'lar, intent'ler
SiftWidget/                     WidgetKit uzantısı ve Control widget'ı
SiftTests/                      XCTest paketi
tools/                          Hikaye kümeleme değerlendirmesi için araştırma araçları
docs/                           Mimari, veri akışı ve araştırma notları
```

**Veri akışı.** `FeedRefreshService`, akışları koşullu GET (`ETag` / `Last-Modified`) ile eşzamanlı olarak getirir, `FeedParser` ile ayrıştırır, yeni öğeleri SwiftData'ya birleştirir, ardından bildirimleri, Dock rozetini ve widget anlık görüntüsünü günceller. `ArticleEnrichmentQueue` arka planda tam metni çıkarır ve cihaz üzerinde özetler üretir; `SmartFeedFilter` bu sinyallerden SIFT Akışı'nı sıralar.

| Katman | Teknoloji |
|---|---|
| UI | SwiftUI, AppKit / UIKit köprüleri, WebKit |
| Durum | Observation (`@Observable`), Combine |
| Kalıcılık | SwiftData, App Group container |
| Ağ | Koşullu isteklerle `URLSession` |
| Zeka | FoundationModels, NaturalLanguage, Translation, AVFoundation (konuşma) |
| Sistem | WidgetKit, AppIntents, UserNotifications, BackgroundTasks, ServiceManagement |

Daha fazla detay: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) · [`docs/DATA_FLOW.md`](docs/DATA_FLOW.md) · [`docs/STORY_CLUSTERING_ARCHITECTURE.md`](docs/STORY_CLUSTERING_ARCHITECTURE.md)

### Gizlilik

- **Hesap yok, sunucu yok, analitik yok, üçüncü taraf SDK yok.**
- Tüm yapay zeka özellikleri Apple'ın Foundation Models çerçevesi üzerinden cihaz üzerinde çalışır. Sift, Private Cloud Compute veya herhangi bir uzak model kullanmaz.
- Sift akış keşfetmek, makale indirmek ve siteleri göstermek için beslemelere, yayıncılara ve görsel sunucularına bağlanır.
- Kütüphaneniz cihazdaki SwiftData deposunda saklanır. Widget, yerel App Group konteynerindeki bir veri kopyasını okur.

[Gizlilik Politikası](docs/PRIVACY.md) · [Destek](docs/SUPPORT.md)

### Yerelleştirme

Sift, String Catalog kullanır. Kaynak dil İngilizcedir; **Türkçe**, **Almanca** ve **Fransızca** çeviriler sürmektedir.

| Dil | Kapsam |
|---|---|
| English | %100 |
| Deutsch | ~%19 |
| Français | ~%19 |
| Türkçe | ~%15 |

Çeviri katkıları çok memnuniyetle karşılanır — Xcode'da `Sift/Localizable.xcstrings` dosyasını düzenleyin.

### Yol haritası

Proje aktif geliştirme altındadır. Önceliklendirilmiş düzeltmeleri içeren ayrıntılı bir mühendislik incelemesi [`docs/CRITIQUE.md`](docs/CRITIQUE.md)'de; ürün yönü ise [`docs/SIFT_PRODUCT_ROADMAP.md`](docs/SIFT_PRODUCT_ROADMAP.md)'de yer alıyor.

**Sırada**
- [ ] Test paketini test hedefine ekleyip CI'da çalıştırma
- [ ] Ayrıştırıcı: ad alanlı öğeler (`content:encoded`, `dc:*`, `media:*`), HTML varlıkları, bağıl URL'ler
- [ ] Yıkıcı olmayan promosyon filtreleme ve tipli bir ayarlar deposu
- [ ] Yinelenenleri önlemek için benzersiz kısıtlamalar, tombstone'lar ve tek bir yenileme koordinatörü
- [ ] `@ModelActor` ile veritabanı çalışmasını içeren Swift 6 dil modu
- [ ] Tam macOS menü komutları (File, View, Article) ve akış denetleyicisi
- [ ] Türkçe, Almanca ve Fransızca çevirilerin tamamlanması

### Katkıda bulunma

Issue ve pull request'ler memnuniyetle karşılanır. Bir PR açmadan önce:

1. **Sift** ve **SiftWidgetExtension** hedeflerini macOS ve iOS için derleyin.
2. Test paketini çalıştırın ve ayrıştırıcı, sıralama veya kalıcılık değişiklikleri için test ekleyin.
3. Kullanıcıya görünen metinleri `Localizable.xcstrings` içinde tutun.
4. Commit mesajlarını İngilizce ve emir kipinde yazın (*"Fix duplicate items on concurrent refresh"*).

### Lisans

Sift, [MIT Lisansı](LICENSE) altında yayınlanmıştır.

**[⬆ Dil seçimine dön](#-language--dil)**
