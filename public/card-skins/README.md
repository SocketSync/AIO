# FinWise Luxury Card Artwork Skins (`public/card-skins/`)

Drop real bank card artwork PNGs (recommended aspect ratio **1.586:1**, e.g. `856×540` or `1000×630`, such as cards from [arklab.top/en/cards](https://arklab.top/en/cards/)) into this directory using the exact filenames below.

`FinWiseCardWallet.CARD_SKIN_CATALOG` automatically loads each matching file full-bleed (`object-cover`). When a local PNG is not yet present, FinWise gracefully renders a matching **100% opaque luxury procedural metallic/matte finish** (Obsidian Matte Black, Brushed Titanium, Brushed Gold Foil, Midnight Carbon, Pearl Silver, Bordeaux Velvet, Sapphire Reserve, or Palladium Gunmetal) with zero broken image icons.

## Pre-Configured Catalog Filenames

### Malaysia Luxury
| Skin ID | Filename (`public/card-skins/...`) | Card Name | Procedural Fallback |
|---|---|---|---|
| `maybank-world-elite` | `maybank-world-elite.png` | Maybank World Elite Mastercard | Obsidian Matte Black |
| `cimb-preferred-world` | `cimb-preferred-world.png` | CIMB Preferred World Debit | Bordeaux Velvet |
| `hsbc-premier` | `hsbc-premier.png` | HSBC Premier World | Palladium Gunmetal |
| `public-bank-infinite` | `public-bank-infinite.png` | Public Bank Visa Infinite | Midnight Carbon |
| `uob-privimiles-elite` | `uob-privimiles-elite.png` | UOB PRVI Miles Elite | Sapphire Reserve |

### Global Prestige
| Skin ID | Filename (`public/card-skins/...`) | Card Name | Procedural Fallback |
|---|---|---|---|
| `amex-centurion` | `amex-centurion.png` | Amex Centurion Black | Obsidian Matte Black |
| `amex-platinum` | `amex-platinum.png` | Amex Platinum | Brushed Titanium |
| `amex-gold` | `amex-gold.png` | Amex Gold | Brushed Gold Foil |
| `chase-sapphire-reserve` | `chase-sapphire-reserve.png` | Chase Sapphire Reserve | Sapphire Reserve |
| `revolut-ultra` | `revolut-ultra.png` | Revolut Ultra Platinum | Pearl Silver |
| `jp-morgan-reserve` | `jp-morgan-reserve.png` | J.P. Morgan Reserve | Palladium Gunmetal |
| `ubs-visa-platinum` | `ubs-visa-platinum.png` | UBS Visa Platinum | Midnight Carbon |

> **Tip:** Users can also upload any card image directly in the app under **Card Wallet → Change Skin → Upload Custom** and toggle **Show Artwork Only (Minimal)** to hide FinWise's chip/logo overlay.
