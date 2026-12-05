# PruneIt | Native macOS Precision Storage Cleaner

[![macOS](https://img.shields.io/badge/macOS-13.0+-black?style=flat-square&logo=apple)](https://apple.com/macos)
[![Swift](https://img.shields.io/badge/Swift-5_mode-FA7343?style=flat-square&logo=swift)](https://swift.org/)
[![Xcode](https://img.shields.io/badge/Xcode-26+-blue?style=flat-square&logo=xcode)](https://developer.apple.com/xcode/)
[![Architecture](https://img.shields.io/badge/Architecture-Apple_Silicon_(arm64)-purple?style=flat-square)](https://apple.com)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)
[![Distribution](https://img.shields.io/badge/Distribution-Build_from_source-orange?style=flat-square)](#-installation--setup)

> Built with purpose by Pahul.

**PruneIt** is a native macOS precision storage cleaner built for all Mac users — from everyday users and creators to power users and developers. It discovers unnecessary application and system caches, orphaned leftovers, large forgotten files, simulator runtimes, and developer build artifacts — and safely moves them to the Trash (or removes system artifacts permanently via native system APIs).

PruneIt runs **100% on-device** with zero subscriptions, zero tracking, and zero telemetry. It makes no network requests of its own; the Sparkle updater is bundled but stays off until you configure a feed.

---

## 🖼️ Product Showcase

<div align="center">
  <img src="./Assets/screenshots/overview.png" alt="PruneIt Overview: storage breakdown, scanned categories and guarded system allocations" width="900" />
  <p><em>Overview: where your space goes, and what PruneIt may safely reclaim.</em></p>
</div>

<table>
  <tr>
    <td width="50%"><img src="./Assets/screenshots/app-caches.png" alt="App Caches with Safe to Clean and Check First labels" /><br /><sub><b>App Caches</b>: every item explained, labelled Safe to Clean or Check First.</sub></td>
    <td width="50%"><img src="./Assets/screenshots/dev-tools.png" alt="Dev Tools listing Xcode, npm, Gradle and Homebrew caches" /><br /><sub><b>Dev Tools</b>: Xcode, npm, Gradle, Homebrew and more.</sub></td>
  </tr>
  <tr>
    <td colspan="2" align="center"><img src="./Assets/screenshots/settings.png" alt="Settings with startup, Finder, deleted apps and appearance options" width="50%" /><br /><sub><b>Settings</b>: menu bar, Finder integration, appearance and scheduled cleaning.</sub></td>
  </tr>
</table>

---

## 🌟 Vision & Value Proposition

Traditional storage cleaners are bloated, aggressive, subscription-gated black boxes that treat your personal files and caches like generic junk. **PruneIt** is built from the ground up as a **precision storage cleaner for everyone**:

- **🔒 Strict Inviolable Safety**: A central `DeletionSafetyPolicy` refuses system roots, Keychains, Mail and Messages, and the top-level user folders, and every scanner has its own narrower allowlist on top. Projects edited recently are held back for review.
- **🗑️ Trash-First Philosophy**: Moves reclaimable items to the Trash by default so you can inspect and restore anything before permanently emptying.
- **⚡ Smart Comprehensive Scanners**: First-class detection for everyday app caches, system leftovers, large forgotten files, as well as developer toolchains (`node_modules`, `DerivedData`, `.gradle`, Cargo, Docker, etc.).
- **🤖 Local AI & Modern Runtimes**: Specialized, guarded cleanup for Ollama, LM Studio, Hugging Face model stores, and Apple Intelligence assets, each listed as its own row so a model is never swept up with ordinary caches.
- **🎨 Precision Modern Design**: Architectural three-tier storage breakdown (`Living System`, `Prunable Debris`, `Available Capacity`) with dark mode, a native sidebar, and keyboard shortcuts for the main tabs.

---

## 🏛️ System Architecture & Storage Strata

```mermaid
graph TD
    A[Total Volume Capacity] --> B[Living System & Personal Files]
    A --> C[Prunable Debris]
    A --> D[Available Free Capacity]
    
    C --> E[App & System Caches]
    C --> F[Developer Toolchains: DerivedData, node_modules]
    C --> G["Large Forgotten Files (size threshold is yours to set)"]
    C --> H[Orphaned App Leftovers]
    
    E --> I{Safety Tier Evaluation}
    F --> I
    I -->|Safe Tier| J[1-Click Clean to Trash]
    I -->|Medium / Review Tier| K[User Manual Confirmation]
    I -->|Never Delete Blacklist| L[Strictly Guarded & Blocked]
```

---

## ⚡ Core Features

| Feature | Description | Safety Level |
| :--- | :--- | :---: |
| **Storage Strata (The Prune Horizon)** | 3-tier architectural capacity breakdown (`Living System`, `Prunable Debris`, `Available Capacity`) replacing generic rainbow bars. | 🟢 Safe |
| **App Caches** | Rebuildable caches from everyday apps and browsers, with a plain-language explanation and safety level for each item. | 🟢 Safe |
| **Developer Cache Cleaner** | Reclaims space from Xcode `DerivedData`, `node_modules`, Gradle, Rust/Cargo, Flutter, and Homebrew caches. Projects you worked on recently are marked Check First. | 🟢 Safe / 🟡 Review First |
| **App Uninstaller & Leftover Hunter** | Complete app bundle removal and detection of orphaned support files (`Application Support`, `Containers`, `Preferences`). | 🟡 Review First |
| **Large Files Inspector** | Multi-threaded scanner for forgotten disk hogs, with thumbnails, search, duplicate detection and iCloud-sync warnings. | 🟡 Review First |
| **Runtime & Model Management** | Safe removal of Xcode Simulator runtimes and local AI models (Ollama, LM Studio, Hugging Face). | 🟡 Review First |
| **Guarded System Allocations** | Guarded visibility and management for Time Machine local snapshots (`tmutil`) and system structures. | 🔒 Guarded |
| **Scheduled Cleaning & History** | Optional recurring clean of Safe items only, plus a log of every cleanup. Review First items are never part of a scheduled clean. | 🟢 Safe |
| **Removed-App Watcher** | Optional background agent that offers to clear leftovers when you drag an app to the Trash. | 🟡 Review First |
| **Menu Bar Mode** | Lightweight, high-performance status bar companion for background health and fast scans. | 🟢 Safe |

---

## 📥 Installation & Setup

PruneIt runs on macOS 13 or later, but building it needs Xcode 26 (see [Building From Source](#️-building-from-source)). PruneIt is distributed as source. It is not signed with an Apple Developer ID or notarized, so you build it yourself; a locally built app is not quarantined, so Gatekeeper does not block it.

### 1. Build and install

```bash
git clone https://github.com/RoyalLit/PruneIt.git
cd PruneIt
xcodebuild -project PruneIt.xcodeproj -scheme PruneIt -configuration Release \
  -derivedDataPath build CODE_SIGN_IDENTITY="-" CODE_SIGNING_ALLOWED=YES
cp -R build/Build/Products/Release/PruneIt.app /Applications/
open /Applications/PruneIt.app
```

This builds an ad-hoc signed, Apple Silicon app. Rebuilding after an update changes the signature, so macOS may ask you to grant Full Disk Access again.

If macOS says the app is damaged or from an unidentified developer (only happens to a copy you downloaded rather than built), run `xattr -dr com.apple.quarantine /Applications/PruneIt.app` once.

### 2. Grant Full Disk Access (recommended)

PruneIt works out of the box for user caches. To scan `~/Library/Application Support`, `Containers` and other protected places: **System Settings ▸ Privacy & Security ▸ Full Disk Access**, add **PruneIt**, then relaunch it.

### 3. Background features (optional)

Scheduled cleaning and the removed-app watcher register as login items. Approve them in **System Settings ▸ General ▸ Login Items & Extensions** when PruneIt asks.

### Known limit: protected apps

Removing apps installed by an administrator needs a root helper. The helper only trusts an app signed by the project's Apple team, so a build from source cannot use it. PruneIt tells you when this applies; drag those apps to the Trash in Finder and enter your password. Auto-update (Sparkle) is likewise off until a feed URL and key are set in `Info.plist`.

---

## 🛠️ Building From Source

### Prerequisites
- A Mac that can run Xcode 26 (the source uses macOS 26 APIs behind availability checks; the built app still runs on macOS 13+)
- Xcode 26+ with Command Line Tools (`xcode-select --install`)
- Node.js 18+ (for token and lint scripts)

### Build Commands

```bash
# From the repository root. Verify design tokens & localization tables
node scripts/lint-design-tokens.mjs
python3 scripts/check-localization.py

# Build unsigned debug binary
xcodebuild -project PruneIt.xcodeproj -scheme PruneIt -configuration Debug build CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO

# Run unit test suite
xcodebuild test -project PruneIt.xcodeproj -scheme PruneIt CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO

# Package a DMG (for your own distribution; the output is not notarized)
bash scripts/make-dmg.sh
```

---

## 📖 Documentation Ecosystem

| Resource | Description |
| :--- | :--- |
| [**Architecture Specification**](./docs/ARCHITECTURE.md) | In-depth technical breakdown of state machines, scanners, and helper daemons. |
| [**Design System**](./docs/design-system.md) | Typography scales, warm graphite palette, and component design tokens. |
| [**Safety Notes**](./docs/safety-notes.md) | A log of every time PruneIt removed, or could have removed, something it should not have, with the fix and the test that now covers it. |
| [**Contributing**](./CONTRIBUTING.md) | PR rules, and the safety-critical files that need extra care. |
| [**Security Policy**](./SECURITY.md) | How to report a vulnerability or an unsafe deletion path privately. |

---

## 🛡️ Safety Invariants

- **Trash by Default**: Items are moved to the Trash with `FileManager.trashItem`, so you can put them back. A few things cannot go to the Trash and are removed for good after a confirmation: Xcode Simulator runtimes and devices, and Time Machine local snapshots. The confirmation says so.
- **System Protection**: `/System`, `/usr`, `/bin`, `/sbin`, `/etc`, `~/Library/Keychains`, `~/Library/Mail`, `~/Library/Messages`, `~/Library/Safari` and iCloud Drive storage are refused outright. The top-level folders themselves (`/Applications`, `/Library`, `~/Library`, Documents, Desktop, Downloads, Pictures and so on) cannot be removed whole; individual files you pick inside your own folders can be, through Large Files.
- **Git Safety**: Before cleaning a project folder PruneIt checks for uncommitted changes and a missing lockfile, and asks you to confirm instead of proceeding silently.
- **Review First means review**: Review First items are never ticked by default and never part of Clean Safe Items or a scheduled clean.

---

## 👤 Author

**Pahul** ([@RoyalLit](https://github.com/RoyalLit))  
*Built with purpose for all macOS users.*

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).
