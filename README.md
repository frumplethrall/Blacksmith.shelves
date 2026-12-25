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

| Shelf ID | Kind | Family | Version | What It Does |
| :--- | :--- | :--- | :--- | :--- |
| **`shelf_mono`** | `runtime` | `dotnet` | `11.3.0` | Configures the pure x86/x86_64 Wine-Mono `.NET` Framework runtime (`wine-mono-11.3.0-x86.msi`, SHA-256 verified) so C#/.NET games and launchers run cleanly under FEX-Emu without ARM64EC `x18` faults. Automatically yields if a per-prefix Microsoft `.NET` shelf (`family = dotnet`) is selected. |
| **`shelf_steam`** | `storefront` | `steam` | `1.0.0.0` | Configures the Steamworks storefront bridge (`x86_64-windows` and `i386-windows` `lsteamclient.dll` + `steam.exe`) and enforces `requires_abi = guest_window` so Steam games wire cleanly to macOS Steam's native `steamclient.dylib`. |

---

## Installing Shelves

- **Recommended (1-Click):** Open **Blacksmith.app → `05 SHELVES`** and click **Install / Update**. Blacksmith downloads the release `.zip`, verifies its SHA-256 digest against `blacksmith-source.json`, and extracts it into `~/Library/Application Support/Blacksmith/Shelves/`.
- **Manual / Developer Build:**
  ```sh
  make audit release
  make install
  ```

---

## Repository Metadata & Verification

Every release publishes:
- `shelf_mono.zip`
- `shelf_steam.zip`
- `blacksmith-source.json` (`schema: blacksmith.source.v1`, `kind: shelf_catalog`) stamped with exact SHA-256 checksums and byte sizes.

Blacksmith validates every Shelf source repository via `bs-source-audit` and refuses any release whose manifest schema, `https://` release URLs, or SHA-256 digests do not match.
