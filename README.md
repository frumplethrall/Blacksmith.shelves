# Blacksmith Shelves (`frumplethrall/Blacksmith.shelves`)

**Shelves** are small, declarative `.conf` recipes that tell Blacksmith's pre-launch runner how to configure optional **framework runtimes** (like Wine-Mono for `.NET` games) and **storefront bridges** (like Steamworks `lsteamclient.dll`) inside a Windows game prefix—without bundling third-party binaries into Blacksmith or writing ad-hoc shell scripts.

> **Shelves vs. Patrons:** A **Patron** (`<name>.patron`) is a compiled macOS plugin bundle (`MH_BUNDLE`) that talks directly to Blacksmith Forge (Vulkan, DXVK, VKD3D-Proton, D3D8, Display, GDI, Overlay, DLSS, FSR, XeSS). A **Shelf** (`shelf_*/shelf.conf`) is a lightweight declarative recipe read by Shopkeep Runner before a game launches to stage runtime frameworks, storefront hooks, registry entries, or ABI-checked environment rules.

---

## How Shelves Work

```mermaid
flowchart LR
    App["Blacksmith.app<br/>(05 SHELVES tab)"]
    GH["GitHub Releases<br/>frumplethrall/Blacksmith.shelves"]
    AppSup["~/Library/Application Support/<br/>Blacksmith/Shelves/"]
    Runner["Shopkeep Runner<br/>(bs_shopkeep_shelf)"]
    Prefix["Windows Game Prefix<br/>(Wine 11.23 + FEX-Emu)"]

    App -->|"1. Check blacksmith-source.json<br/>& download verified .zip"| GH
    GH -->|"2. SHA-256 verify & unpack<br/>shelf_mono / shelf_steam"| AppSup
    AppSup -->|"3. Load shelf.conf & check<br/>x86/x64/guest_window ABI"| Runner
    Runner -->|"4. Stage framework / storefront<br/>hooks before game starts"| Prefix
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
