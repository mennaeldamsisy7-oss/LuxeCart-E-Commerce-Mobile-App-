---
name: "LuxeCart — Mobile Luxury Commerce"
description: "An editorial, touch-friendly mobile design system pairing deep navy, warm cream, and champagne gold for a refined Flutter e-commerce experience."
---

## Overview

LuxeCart is a curated multi-category mobile shopping application spanning fashion, accessories, electronics, beauty, and lifestyle. The design system balances editorial luxury with effortless thumb-friendly mobile utility: warm cream surfaces give product photography room to breathe, deep navy anchors primary actions and brand authority, and champagne gold highlights seasonal offers, ratings, and VIP membership moments.

Designed specifically for native Android and iOS portrait viewports (9:16), every component maps cleanly to reusable Flutter widgets (`AppBar`, `SearchBar`, `CarouselView`, `Card`, `NavigationBar`) with generous touch targets, crisp hierarchy, and restrained elevation.

## Colors

The palette pairs a deep **Midnight Navy** (`#10203A`) primary with **Warm Cream** (`#FDF9F3`) surfaces and **Champagne Gold** (`#C8A24A`) accents. Light mode is the default experience, evoking a sunlit boutique showroom; dark mode shifts to warm charcoal-obsidian (`#141310`) with soft gold and pale sapphire highlights.

- **Primary (Navy):** Anchors brand headers, primary CTAs ("Add to Cart"), and active navigation states.
- **Secondary (Gold):** Reserved for promotional badges, star ratings, and featured highlights.
- **Surface (Warm Cream):** Provides a soft, gallery-like backdrop that makes product photography pop without stark clinical glare.

```yaml
colors:
  gold: "#C8A24A"
  gold-soft: "#FFEFD3"
  navy: "#10203A"
  cream: "#FDF9F3"
  success: "#1B6B45"
  on-success: "#FFFFFF"
  light:
    primary: "#00081B"
    on-primary: "#FFFFFF"
    primary-container: "#10203A"
    on-primary-container: "#D7E3FF"
    secondary: "#785A00"
    on-secondary: "#FFFFFF"
    secondary-container: "#FFD577"
    on-secondary-container: "#251A00"
    tertiary: "#5D411F"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#FFEEDF"
    on-tertiary-container: "#2B1700"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FDF9F3"
    on-background: "#1C1C18"
    surface: "#FDF9F3"
    surface-dim: "#DDDAD4"
    surface-bright: "#FDF9F3"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F7F3ED"
    surface-container: "#F1EDE7"
    surface-container-high: "#EBE8E2"
    surface-container-highest: "#E6E2DC"
    on-surface: "#1C1C18"
    surface-variant: "#E1E2EA"
    on-surface-variant: "#44474D"
    outline: "#75777E"
    outline-variant: "#C5C6CE"
    inverse-surface: "#31302D"
    inverse-on-surface: "#F4F0EA"
    inverse-primary: "#B7C7E9"
  dark:
    primary: "#B7C7E9"
    on-primary: "#21304B"
    primary-container: "#10203A"
    on-primary-container: "#D7E3FF"
    secondary: "#EAC166"
    on-secondary: "#3F2E00"
    secondary-container: "#785A00"
    on-secondary-container: "#FDD376"
    tertiary: "#E8BF93"
    on-tertiary: "#442B0B"
    tertiary-container: "#311B00"
    on-tertiary-container: "#FFEEDF"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#141310"
    on-background: "#E6E2DC"
    surface: "#141310"
    surface-dim: "#141310"
    surface-bright: "#3A3935"
    surface-container-lowest: "#0F0E0B"
    surface-container-low: "#1C1C18"
    surface-container: "#20201C"
    surface-container-high: "#2B2A26"
    surface-container-highest: "#363531"
    on-surface: "#E6E2DC"
    surface-variant: "#44474D"
    on-surface-variant: "#C5C6CE"
    outline: "#8F9098"
    outline-variant: "#44474D"
    inverse-surface: "#E6E2DC"
    inverse-on-surface: "#31302D"
    inverse-primary: "#505F7C"
```

## Typography

LuxeCart uses a high-contrast editorial pairing: **Playfair** for brand titles, promotional headlines, and section headers, paired with **Afacad Flux** for clean, geometric mobile UI copy, prices, and navigation labels. **Source Code Pro** is reserved for promo codes and SKU references.

```yaml
typography:
  display-lg:
    fontFamily: "Playfair"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 42px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Playfair"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Playfair"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Playfair"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-md:
    fontFamily: "Afacad Flux"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  title-sm:
    fontFamily: "Afacad Flux"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  body-md:
    fontFamily: "Afacad Flux"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Afacad Flux"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Afacad Flux"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Afacad Flux"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Afacad Flux"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.2px
  mono-sm:
    fontFamily: "Source Code Pro"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.4px
```

## Layout & Spacing

Designed exclusively for 9:16 portrait mobile screens (`390px` baseline width, scalable via Flutter `MediaQuery` and `LayoutBuilder`). A strict `4px` base grid with `16px` horizontal screen margins and `12px`–`16px` card gutters keeps touch targets at or above `44px × 44px` and leaves comfortable breathing room above the fixed `68px` bottom navigation bar.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

LuxeCart relies primarily on **tonal surface layering** (`surface` → `surface-container-lowest` white product cards → `surface-container-low` category pills) paired with subtle `1px` `outline-variant` hairlines. The fixed bottom navigation bar and floating quick-add buttons use a soft, warm-tinted ambient shadow (`0 4px 16px rgba(16, 32, 58, 0.08)`) so they separate cleanly from scrolling product grids without heavy drop shadows.

## Shapes

Soft, tactile corner radii reinforce a welcoming, modern luxury feel. Product cards use `16px` (`lg`), promotional hero banners use `20px` (`xl`), search inputs and action buttons use `9999px` (`full`) pill shapes, and inner product thumbnails step down to `12px` (`md`).

```yaml
rounded:
  sm: 6px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 20px
  full: 9999px
```

## Motion & Micro-interaction

Interactions feel immediate and tactile, matching native iOS/Android spring physics. Tap states (favorite heart toggle, add-to-cart press) respond within `120ms`, while category chip selection and bottom navigation tab transitions settle in `220ms` with a decelerating curve. Nothing loops decoratively.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 160ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone:** Warm, refined, and concise—like a knowledgeable personal stylist. Avoid hype or exclamation-heavy copy.
- **Capitalisation:** Title case for section headings and navigation labels (`Featured Products`, `Best Sellers`); sentence case for welcome greetings and search placeholders (`Search watches, bags, skincare...`).
- **Action Labels:** Short verb-first labels (`Add to Cart`, `Shop Now`, `See All`).
- **Numbers & Prices:** Tabular numerals with currency symbol and two decimals only when cents are non-zero (`$240`, `$89.50`), and ratings formatted to one decimal (`4.9`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Searchbar** → `@components/searchbar.html` — `searchbar-standard`, `searchbar-with-suggestions`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
