# Blacksmith Shelves (`frumplethrall/Blacksmith.shelves`)

[![Latest Release](https://img.shields.io/github/v/release/frumplethrall/Blacksmith.shelves?display_name=tag&label=Release)](https://github.com/frumplethrall/Blacksmith.shelves/releases/latest)

**Blacksmith Shelves** are declarative prefix recipes that configure optional framework runtimes and storefront bridges inside a Windows game prefix before launch—without bundling third-party binaries into Blacksmith or relying on ad-hoc shell scripts.

- **Shelves vs. Patrons:** A **Patron** is a compiled macOS plugin bundle (`MH_BUNDLE`) that extends Blacksmith Forge at runtime (graphics APIs, display, overlays, upscalers). A **Shelf** (`shelf.conf`) is a lightweight declarative recipe evaluated by Blacksmith's pre-launch runner to provision frameworks, storefront hooks, registry state, and compatibility rules inside a prefix.
- **License:** [MIT License](LICENSE)

---

## How It Works

```mermaid
flowchart LR
    App["Blacksmith.app\n(Shelves Manager)"]
    GH["GitHub Releases\nfrumplethrall/Blacksmith.shelves"]
    AppSup["~/Library/Application Support/\nBlacksmith/Shelves/"]
    Runner["Shopkeep Runner\n(Pre-Launch Staging)"]
    Prefix["Windows Game Prefix\n(Wine + FEX-Emu)"]

    App -->|"Verify manifest &\ndownload release"| GH
    GH -->|"SHA-256 verify &\nextract recipes"| AppSup
    AppSup -->|"Load shelf.conf &\nvalidate requirements"| Runner
    Runner -->|"Stage runtime or\nstorefront hooks"| Prefix
```

---

## Included Shelves

| Shelf | Kind | Family | Role |
| :--- | :--- | :--- | :--- |
| **`shelf_mono`** | Runtime | `dotnet` | Provisions a pure x86/x86_64 Wine-Mono `.NET` runtime inside the prefix for C#/.NET titles and launchers, automatically yielding if a per-prefix Microsoft `.NET` shelf is selected. |
| **`shelf_steam`** | Storefront | `steam` | Configures the Steamworks storefront bridge so Steam titles communicate cleanly with macOS Steam's native client layer. |

---

## Installation & Verification

- **Blacksmith App:** Install and update Shelves from the **Shelves** tab in [Blacksmith.app](https://github.com/frumplethrall/Blacksmith). Blacksmith verifies every archive against the release [`blacksmith-source.json`](blacksmith-source.json) SHA-256 digest before extracting to `~/Library/Application Support/Blacksmith/Shelves/`.
- **Building from Source:**
  ```sh
  make audit release
  make install
  ```

---

## Licensing

- **Blacksmith Shelves (`frumplethrall/Blacksmith.shelves`):** [MIT License](LICENSE) — covers the declarative Shelf recipes and repository tooling. Upstream runtimes referenced by a Shelf are fetched directly from their official releases under their respective upstream licenses.
