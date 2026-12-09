---
name: "Dayflow — Productivity Design System"
description: "An architectural, high-craft task management design system built for bilingual (English LTR & Arabic RTL) productivity across mobile, tablet, and desktop in Light and Dark modes."
---

## Overview

**Dayflow** is a personal task management and daily planning application designed for focused, calm productivity. Inspired by the precision of Linear, the tactile clarity of Things 3, and the structured flow of Sunsama, Dayflow prioritizes typographic hierarchy, intentional whitespace, and subtle tonal layering over decorative chrome.

- **Audience:** Knowledge workers, designers, engineers, and students managing daily execution, multi-level nested subtasks, and weekly schedules across mobile, tablet, desktop, and web.
- **Design Style:** Architectural Minimalism — crisp 1px hairline borders, tonal surface stepping, restrained Deep Crimson (`#BE123C`) primary actions, and semantic category color coding.
- **Strict Restraint:** Zero decorative gradients, zero glassmorphism or backdrop blur, zero heavy drop shadows, and zero oversized rounded cards. Hierarchy is communicated through typography, spacing, and subtle surface contrast.
- **Bilingual Native:** Engineered from the ground up for both English (`LTR`, `Inter`) and Arabic (`RTL`, `Cairo`) with mirrored navigation, directional icons, and localized date/number formatting.

## Colors

Dayflow's color architecture separates neutral structural surfaces from purposeful semantic accents. Light Mode uses a cool mist canvas (`#F4F6F8`) with crisp white elevated cards (`#FFFFFF`) and deep slate ink (`#0F172A`). Dark Mode is a dedicated, low-glare midnight ink experience (`#0E1116` canvas, `#161B22` and `#1C2128` elevated surfaces, `#F0F6FC` primary text) — never pure black and never an inverted light theme.

- **Primary (`#95002A` light / `#FFB2B7` dark, container `#BE123C`):** Reserved strictly for primary calls to action, active navigation indicators, and key focus states.
- **Secondary (`#006399` light / `#94CCFF` dark):** Used for informational highlights, keyboard shortcut badges, and secondary interactive accents.
- **Task Categories:** Five distinct, recognizable semantic hues across both themes, always paired with a label or icon (never color alone):
  - **Work:** Blue (`#2563EB` light / `#60A5FA` dark)
  - **Home:** Amber (`#D97706` light / `#FBBF24` dark)
  - **Study:** Violet (`#7C3AED` light / `#A78BFA` dark)
  - **Health:** Green (`#16A34A` light / `#4ADE80` dark)
  - **General:** Neutral Gray (`#475569` light / `#94A3B8` dark)
- **Task States:** Completed/Success (`#15803D` / `#4ADE80`), Overdue/Error (`#BA1A1A` / `#FFB4AB`), Postponed (`#B45309` / `#FBBF24`).

```yaml
colors:
  success: "#15803D"
  warning: "#B45309"
  info: "#0369A1"
  cat-work: "#2563EB"
  cat-home: "#D97706"
  cat-study: "#7C3AED"
  cat-health: "#16A34A"
  cat-general: "#64748B"
  light:
    primary: "#95002A"
    on-primary: "#FFFFFF"
    primary-container: "#BE123C"
    on-primary-container: "#FFFFFF"
    secondary: "#006399"
    on-secondary: "#FFFFFF"
    secondary-container: "#E0F2FE"
    on-secondary-container: "#004B74"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#F4F6F8"
    on-background: "#0F172A"
    surface: "#F4F6F8"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F8FAFC"
    surface-container: "#EEF2F6"
    surface-container-high: "#E2E8F0"
    surface-container-highest: "#CBD5E1"
    on-surface: "#0F172A"
    on-surface-variant: "#475569"
    outline: "#94A3B8"
    outline-variant: "#E2E8F0"
    cat-work-bg: "#EFF6FF"
    cat-work-fg: "#1D4ED8"
    cat-home-bg: "#FFFBEB"
    cat-home-fg: "#B45309"
    cat-study-bg: "#F5F3FF"
    cat-study-fg: "#6D28D9"
    cat-health-bg: "#F0FDF4"
    cat-health-fg: "#15803D"
    cat-general-bg: "#F1F5F9"
    cat-general-fg: "#334155"
    postponed-bg: "#FEF3C7"
    postponed-fg: "#92400E"
  dark:
    primary: "#FFB2B7"
    on-primary: "#67001B"
    primary-container: "#BE123C"
    on-primary-container: "#FFFFFF"
    secondary: "#94CCFF"
    on-secondary: "#003352"
    secondary-container: "#0C4A6E"
    on-secondary-container: "#E0F2FE"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#0E1116"
    on-background: "#F0F6FC"
    surface: "#0E1116"
    surface-container-lowest: "#090C10"
    surface-container-low: "#161B22"
    surface-container: "#1C2128"
    surface-container-high: "#22272E"
    surface-container-highest: "#2D333B"
    on-surface: "#F0F6FC"
    on-surface-variant: "#8B949E"
    outline: "#6E7681"
    outline-variant: "#30363D"
    cat-work-bg: "#172554"
    cat-work-fg: "#93C5FD"
    cat-home-bg: "#451A03"
    cat-home-fg: "#FCD34D"
    cat-study-bg: "#2E1065"
    cat-study-fg: "#C4B5FD"
    cat-health-bg: "#052E16"
    cat-health-fg: "#86EFAC"
    cat-general-bg: "#1E293B"
    cat-general-fg: "#CBD5E1"
    postponed-bg: "#451A03"
    postponed-fg: "#FDE68A"
```

## Typography

Dayflow pairs **Inter** for English (`LTR`) with **Cairo** for Arabic (`RTL`), supported by **JetBrains Mono** for keyboard shortcut hints and technical timestamps. All numeric metrics, task counts, dates, and times use `tabular-nums` (`font-variant-numeric: tabular-nums`) to keep columns and counters aligned.

- **Display & Page Titles:** Tight tracking (`-0.025em`) for authority and editorial poise. Every level above `32px` defines a `-mobile` counterpart.
- **Task Titles & Body:** Generous line-height (`1.4`–`1.5`) for effortless scanning of multi-line task descriptions and nested subtasks.
- **Bilingual Parity:** On `dir="rtl"` screens, switch `font-body` / `font-headline` to `Cairo` so Arabic ligatures, diacritics, and mixed Arabic-English strings render crisply.

```yaml
typography:
  display-lg:
    fontFamily: "Inter"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.9px
  display-lg-mobile:
    fontFamily: "Inter"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.5px
  headline-lg:
    fontFamily: "Inter"
    fontSize: 26px
    fontWeight: 600
    lineHeight: 34px
    letterSpacing: -0.5px
  headline-sm:
    fontFamily: "Inter"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: -0.25px
  title-md:
    fontFamily: "Inter"
    fontSize: 15px
    fontWeight: 500
    lineHeight: 22px
    letterSpacing: -0.1px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 21px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 19px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0px
  label-md:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Inter"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.2px
  mono-sm:
    fontFamily: "JetBrains Mono"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
  arabic-headline:
    fontFamily: "Cairo"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: 0px
  arabic-body:
    fontFamily: "Cairo"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
```

## Layout & Spacing

Dayflow uses a strict **4px base grid** with primary layout steps on an **8px rhythm**.

- **Compact (`< 600px`):** Single-column layout, 16px horizontal page margins, bottom navigation bar (`64px` height), bottom sheets for Quick Add and Filters, full-page Task Details.
- **Medium (`600px – 839px`):** Narrow `NavigationRail` (`72px`), centered main content (`max-width: 720px`), dialog-based secondary interactions.
- **Expanded (`840px – 1199px`):** Collapsible sidebar, flexible main content, sliding `360px` Task Details side panel.
- **Large (`1200px – 1599px`):** Three-column workspace: `240px` fixed left sidebar, flexible central workspace (`max-width: 760px` reading column), and `380px` right Task Details inspector panel.
- **Extra Large (`>= 1600px`):** Same three-column architecture with balanced outer margins and optional 7-column weekly calendar grid in Upcoming.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 32px
  page-margin: 20px
```

## Elevation & Depth

Dayflow uses **tonal surface stepping paired with 1px hairline borders** (`outline-variant`).

- **No heavy drop shadows:** Cards and panels sit cleanly on the canvas with `1px solid` borders and subtle tonal contrast (`surface` → `surface-container-lowest` in Light Mode; `surface` → `surface-container-low` → `surface-container` in Dark Mode).
- **Floating overlays:** Only the Quick Add Floating Action Button, floating dialogs, and context menus use a restrained, low-opacity ambient shadow (`0 4px 16px rgba(15, 23, 42, 0.08)` in Light Mode; `0 8px 24px rgba(0, 0, 0, 0.45)` in Dark Mode) paired with a crisp `1px` border.
- **Zero glassmorphism:** Do not apply `backdrop-blur` or translucent frosted effects.

## Shapes

Dayflow's shape language is **Tactile Precision**: structured, crisp corners that feel engineered rather than bubbly.

- **Cards & Task Rows:** `10px` (`md`) or `8px` (`DEFAULT`) — never oversized `20px+` cards.
- **Buttons, Inputs & Dropdowns:** `8px` (`DEFAULT`) for standard controls, `6px` (`sm`) for compact chips, badges, and keyboard shortcut pills.
- **Modals & Bottom Sheets:** `12px` (`lg`) on desktop dialogs; `16px` (`xl`) top corners on mobile bottom sheets.
- **Avatars & Completion Checkboxes:** `9999px` (`full`) for avatars and circular task completion checkboxes; `4px` (`xs`) for subtask checkboxes to visually distinguish hierarchy.

```yaml
rounded:
  xs: 4px
  sm: 6px
  DEFAULT: 8px
  md: 10px
  lg: 12px
  xl: 16px
  full: 9999px
```

## Motion & Micro-interaction

Motion in Dayflow is **restrained, purposeful, and informative**. Every transition communicates a state change without delaying the user.

- **Interactive Feedback (`150ms`):** Checkbox completion, hover highlights, filter chip toggles, and button presses respond immediately.
- **Surface Transitions (`250ms`):** Bottom sheets, side panels, collapsible postponed/subtask sections, and dialogs enter with a crisp deceleration curve.
- **Dismissal & Undo (`400ms`):** Task completion strike-through, swipe-to-delete row collapse, and the 5-second Undo toast.
- **Restraint:** Animate only `transform`, `opacity`, and color. Honor `prefers-reduced-motion`.

```yaml
motion:
  fast:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  standard:
    duration: 250ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  slow:
    duration: 400ms
    delay: 0ms
    timingFunction: cubic-bezier(0.22, 1, 0.36, 1)
```

## Voice & Content Strategy

Dayflow speaks with **calm, concise clarity**.

- **Tone:** Direct, supportive, and uncluttered. Never uses exclamation-heavy cheerleading or corporate buzzwords ("Elevate", "Seamlessly", "Supercharge").
- **Capitalisation:** Sentence case for task titles, descriptions, helper copy, and settings explanations; Title Case only for primary page headings (`Today`, `Upcoming`) and category names (`Work`, `Home`, `Study`, `Health`, `General`).
- **Action Labels:** Verb-first, concrete outcomes (`Add Task`, `Get Started`, `Show 8 Tasks`, `Reset Filters`, `Move to Tomorrow`). Never generic `OK` or `Submit`.
- **Dates & Counts:** Always use `tabular-nums`. Format times cleanly (`09:30 AM` / `09:30 ص`), dates concisely (`Thu, Nov 26` / `الخميس، ٢٦ نوفمبر`), and subtask progress as `2/5` alongside a subtle progress bar.
- **Empty States:** Honest and actionable — e.g., `"No tasks scheduled for Saturday"` paired with a lightweight `Add Task` button.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Modal** → `@components/modal.html` — `modal-standard`, `modal-alert`, `modal-drawer`
