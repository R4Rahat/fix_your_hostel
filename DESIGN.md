# Design System Specification: Campus Governance & Grievance Suite

> **Source Project:** Stitch Admin Dashboard (`projects/4676577026690967110`)  
> **Aesthetic Archetype:** Executive Dark Mode &bull; High-Density Institutional Utility &bull; Glassmorphic Depth  
> **Platform Targets:** Flutter Mobile (`client/`) & Next.js/Tailwind Web (`client-web/`)  
> **Design Philosophy:** Calm, deep midnight-slate continuum preventing eye fatigue during shifts, punctuated by authoritative semantic beacons (Electric Indigo, Crisp Emerald, Deep Amber, and Vivid Rose) for instant operational clarity.

---

## 1. Design Overview & Foundations

This design system establishes an executive operational environment for campus administrators, resident wardens, and student representatives managing collegiate hostel operations. The UI discards monochromatic dark modes in favor of an intentional indigo-tinted slate palette, crisp hairline borders, elevated metric cards, and tactile feedback states.

```
+--------------------------------------------------------------------------------+
|  Top App Bar: Fixed 64px, Glassmorphic Blur, Status Dot, Admin Profile        |
+--------------------------------------------------------------------------------+
|  Greeting & Block Filter: "Campus Ops Active" • Chief Warden • [Block B v]   |
+--------------------------------------------------------------------------------+
|  Recessed Search Bar: Ticket #, student name, room search with filter icon     |
+--------------------------------------------------------------------------------+
|  2x2 KPI Metric Grid: Total Issues (11) | In Progress (2) | Resolved | Pending  |
+--------------------------------------------------------------------------------+
|  Priority Grievances Feed: Urgency Dots, Location Chips, Upvotes, Reporter Info|
+--------------------------------------------------------------------------------+
|  Quick Admin Actions: View All Complaints • Student Approvals • Broadcast CTA  |
+--------------------------------------------------------------------------------+
|  Emergency Duty Banner: Shift Lead Hotline & On-call Warden                    |
+--------------------------------------------------------------------------------+
|  Bottom Navigation Dock: Frosted Glass, 4-Tab Safe Area Inset Dock            |
+--------------------------------------------------------------------------------+
```

---

## 2. Color Palette & Tokens

### 2.1 Foundational Surfaces & Backgrounds
The surface continuum uses dark indigo/slate values to ensure high contrast without OLED glare.

| Token | Hex Value | Role / Usage |
| :--- | :--- | :--- |
| `surface-canvas` | `#070A11` | Deepest root background / canvas base |
| `surface` / `background` | `#0F131D` | Standard page background & scaffold surface |
| `surface-dim` | `#0F131D` | Dimmed baseline surface |
| `surface-bright` | `#353944` | Highlighted surfaces, focused borders, hover fills |
| `surface-container-lowest` | `#0A0E18` | Recessed containers, backdrop scrims |
| `surface-container-low` | `#171B26` | Recessed search inputs, emergency notice card |
| `surface-container` | `#1C1F2A` | Primary card background (KPI tiles, feed cards) |
| `surface-container-high` | `#262A35` | Hovered card state, block selector pill, icon boxes |
| `surface-container-highest` | `#313540` | Chips, metadata pills, avatar backgrounds |

### 2.2 Content & Typography Contrast (`on-*`)
High-legibility text tokens meeting WCAG AAA contrast standards against dark surfaces.

| Token | Hex Value | Role / Usage |
| :--- | :--- | :--- |
| `on-surface` | `#DFE2F1` | High-contrast text, primary headers, active tab icons |
| `on-surface-variant` | `#C7C4D7` | Secondary body text, timestamps, subtitles, inactive nav |
| `outline` | `#908FA0` | Input placeholder text, student roll numbers, icons |
| `outline-variant` | `#464554` | Hairline dividers, card borders (`0.5px` to `1px`) |
| `inverse-surface` | `#DFE2F1` | Light inverted surfaces |
| `inverse-on-surface` | `#2C303B` | Text placed on inverted light surfaces |

### 2.3 Brand & Semantic Tokens

#### Primary Brand & Accents &mdash; Electric Indigo
Primary system actions, selected tab indicators, focused inputs, and critical CTA highlights.

| Token | Hex Value | Role / Usage |
| :--- | :--- | :--- |
| `primary-accent` | `#6366F1` | Core brand indigo (buttons, focus rings) |
| `primary` | `#C0C1FF` | High-contrast indigo for icons, header text, links |
| `on-primary` | `#1000A9` | Text/icons placed over primary fill |
| `primary-container` | `#8083FF` | Elevated primary button / container fill |
| `on-primary-container` | `#0D0096` | High-contrast text on primary containers |
| `primary-fixed` | `#E1E0FF` | Fixed light indigo tint |
| `primary-fixed-dim` | `#C0C1FF` | Secondary indigo accent for stats & review tags |
| `surface-tint` | `#C0C1FF` | Subtle elevation tint overlay |

#### Secondary Semantic &mdash; Crisp Emerald (Resolved / Approvals / Active)
Positive verification, completed SLAs, approval actions, and active status pips.

| Token | Hex Value | Role / Usage |
| :--- | :--- | :--- |
| `secondary-accent` | `#10B981` | Core emerald for success banners & approve CTAs |
| `secondary` | `#4EDEA3` | High-contrast vibrant mint for numbers, tags, pulse dots |
| `on-secondary` | `#003824` | Text on secondary fill |
| `secondary-container` | `#00A572` | Container fill for positive badges |
| `on-secondary-container` | `#00311F` | Deep text on secondary container |
| `secondary-fixed` | `#6FFBBE` | Light mint tint |
| `secondary-fixed-dim` | `#4EDEA3` | Secondary chip text |

#### Tertiary Semantic &mdash; Deep Amber (Urgent / Pending / Triage)
Medium escalation tiers, unreviewed grievances, attention-required alerts.

| Token | Hex Value | Role / Usage |
| :--- | :--- | :--- |
| `tertiary-accent` | `#F59E0B` | Core warm amber |
| `tertiary` | `#FFB95F` | Vibrant amber for pending counts, urgent pips |
| `on-tertiary` | `#472A00` | Text on tertiary fill |
| `tertiary-container` | `#CA8100` | Amber badge backgrounds |
| `on-tertiary-container` | `#3E2400` | High-contrast dark amber text |
| `tertiary-fixed` | `#FFDDB8` | Fixed amber tint |
| `tertiary-fixed-dim` | `#FFB95F` | Amber indicator dimming |

#### Error Semantic &mdash; Vivid Rose (Life-Safety Hazard / Reject / Badges)
Critical emergencies, overdue alerts, reject actions, unread notification badges.

| Token | Hex Value | Role / Usage |
| :--- | :--- | :--- |
| `error-accent` | `#F43F5E` | Core rose red for destructive actions |
| `error` | `#FFB4AB` | High-visibility warning text, notification dot |
| `on-error` | `#690005` | Text placed on error fill |
| `error-container` | `#93000A` | Urgent grievance count badge background |
| `on-error-container` | `#FFDAD6` | Text inside error counter pills |

---

## 3. Typography Specification

### 3.1 Font Family & Fonts
- **Primary Typography:** `Plus Jakarta Sans` (Google Fonts &bull; Weights: 400, 500, 600, 700)
- **System Iconography:** `Material Symbols Outlined` (Font optical size 20..48, weight 100..700)

### 3.2 Typography Scale & Hierarchy

| Token | Font Size | Line Height | Weight | Letter Spacing | Primary Usage |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `headline-xl` | 32px (`2.0rem`) | 40px | 700 Bold | `-0.02em` | KPI primary numerical counters (e.g. `11`, `2`, `7`) |
| `headline-lg` | 24px (`1.5rem`) | 32px | 700 Bold | `-0.01em` | Major page and modal titles |
| `headline-lg-mobile`| 22px (`1.375rem`)| 28px | 700 Bold | `normal` | Screen banner greeting ("Welcome, Chief Warden") |
| `headline-md` | 18px (`1.125rem`)| 24px | 600 Semi-Bold | `normal` | Section titles ("Priority Grievances"), Card titles |
| `body-lg` | 16px (`1.0rem`) | 24px | 400 Regular | `normal` | Extended report bodies, warden notes |
| `body-md` | 14px (`0.875rem`)| 22px | 400 Regular | `normal` | Standard descriptive copy, modals |
| `body-sm` | 13px (`0.8125rem`)| 18px | 400 Regular | `normal` | Grievance card description preview (clamp-2) |
| `label-lg` | 14px (`0.875rem`)| 20px | 600 Semi-Bold | `normal` | Primary button text, action tile headers |
| `label-md` | 12px (`0.75rem`) | 16px | 600 Semi-Bold | `normal` | KPI card headers, block selector text |
| `label-sm` | 11px (`0.6875rem`)| 14px | 600 Semi-Bold | `+0.05em` | Status chips, timestamps, roll numbers, nav labels |

---

## 4. Spacing, Borders & Depth System

### 4.1 Spacing Tokens (8pt Grid System)
All layout rhythm conforms to an 8pt base grid with a 4pt micro-increment.

| Token | Rem | Pixels | Usage Context |
| :--- | :--- | :--- | :--- |
| `space-xs` | `0.25rem` | 4px | Micro spacing between icon & badge label, dot margins |
| `space-sm` | `0.5rem` | 8px | Button inner gaps, tight vertical clusters, header gap |
| `space-md` | `0.75rem` | 12px | Grid spacing between KPI cards, card content padding |
| `space-lg` | `1.0rem` | 16px | Section vertical spacing, standard card padding |
| `space-xl` | `1.5rem` | 24px | Major block spacing, hero section padding |
| `margin` | `1.0rem` | 16px | Screen horizontal margins (mobile safe viewport) |
| `gutter` | `1.0rem` | 16px | 2-column KPI tile gutter |

### 4.2 Border Radius Hierarchy

| Token | Value | Applied To |
| :--- | :--- | :--- |
| `rounded-sm` | `4px` (`0.25rem`) | Micro indicators, small checkboxes |
| `rounded-md` | `6px` - `8px` (`0.5rem`) | Status chips, segmented control tabs |
| `rounded-xl` | `12px` (`0.75rem`) | Search inputs, action icon boxes, metric cards |
| `rounded-2xl` | `16px` (`1.0rem`) | Major container cards, modal dialog sheets |
| `rounded-full` | `9999px` | Avatars, notification dots, block filter pill, pills |

### 4.3 Elevation & Layering System
Instead of heavy muddy drop shadows, depth is achieved through luminous layer stepping and subtle ambient diffusion:

- **Level 0 (Base Canvas):** Background `#070A11` / `#0F131D`.
- **Level 1 (Card & KPI Surface):** Background `#1C1F2A` with `1px solid rgba(255, 255, 255, 0.05)`, soft ambient shadow `0 4px 20px -2px rgba(0, 0, 0, 0.45)`.
- **Level 2 (Interactive Floating & Top Bar):** Background `rgba(15, 19, 29, 0.80)` with `backdrop-filter: blur(16px)` and subtle hairline divider `border-b: 1px solid rgba(255, 255, 255, 0.06)`.
- **Level 3 (Bottom Navigation Dock):** Background `rgba(15, 19, 29, 0.90)` with `backdrop-filter: blur(20px)` and shadow `0 -4px 20px rgba(0, 0, 0, 0.35)`.
- **Card Corner Ambient Glows:** Top-right corner 64x64px radial blurred gradient (`bg-primary/10 blur-xl`, `bg-secondary/10 blur-xl`, `bg-tertiary/10 blur-xl`).

---

## 5. Component Style Guide & Specs

### 5.1 Fixed Top App Bar
- **Dimensions:** Height `64px`, fixed at `top-0`, full width, safe area padding `pt-safe`.
- **Backdrop:** `#0F131D` at `80%` opacity + `backdrop-blur-xl`.
- **Left Group:**
  - App Logo Box: `36x36px`, `rounded-xl`, background `#1C1F2A`, primary icon `apartment` (`20px`).
  - Title: `Dashboard` in `headline-md font-semibold text-on-surface`.
  - Subtitle: Pulsing green live indicator (`w-2 h-2 rounded-full bg-secondary animate-pulse`) + `HostelHQ Admin` (`label-sm text-on-surface-variant`).
- **Right Controls:**
  - Notification Button: `44x44px rounded-full`, icon `notifications` (`22px`), unread indicator `8x8px rounded-full bg-error` at top-right.
  - Warden Profile Pill: `32x32px rounded-full bg-primary`, center icon `person` (`18px`) in `text-on-primary`.

### 5.2 Hero Header & Block Selector
- **Eyebrow:** `font-label-sm uppercase tracking-wider text-secondary` ("Campus Ops Active").
- **Headline:** `font-headline-lg-mobile text-on-surface font-bold` ("Welcome, Chief Warden").
- **Block Switcher Pill:**
  - Container: `rounded-full bg-surface-container-high px-3 py-1.5`.
  - Leading icon: `domain` (`16px`, `text-primary`).
  - Label: `Block B` (`label-md font-semibold text-on-surface`).
  - Trailing icon: `expand_more` (`14px`, `text-on-surface-variant`).
  - Interaction: Cycles across blocks (Block B &rarr; Block A &rarr; All Blocks).

### 5.3 Recessed Search Input
- **Container:** Full width, `relative`.
- **Input Field:**
  - Background: `#171B26` (`surface-container-low`).
  - Height: `44px`, padding `pl-11 pr-11 py-2.5`.
  - Border Radius: `rounded-xl` (`12px`).
  - Typography: `body-sm text-on-surface`, placeholder in `text-outline` ("Search ticket #, room, student...").
  - Focus State: Background `#1C1F2A`, border `1px solid #6366F1`, ring `0 0 0 3px rgba(99, 102, 241, 0.2)`.
- **Icons:**
  - Leading: `search` (`20px`, `text-on-surface-variant`).
  - Trailing Filter Trigger: `28x28px rounded-lg bg-surface-container` with `tune` icon (`16px`).

### 5.4 Metric KPI Cards (2x2 Grid)
- **Container:** `bg-surface-container p-3.5 rounded-xl shadow-md flex flex-col justify-between relative overflow-hidden`.
- **Top Row:** Title in `label-md text-on-surface-variant` + Icon container (`28x28px rounded-lg bg-[accent]/20 text-[accent]`).
- **Middle Row:** Large metric in `headline-xl font-bold tracking-tight`, accompanied by a trend badge (`+3 wk` in `label-sm`) or live pulsing dot (`animate-ping`).
- **Bottom Row:** Operational context in `body-sm text-on-surface-variant` ("Campus wide", "Active resolution", "Closed on-time", "Action needed").
- **Corner Glow:** Ambient `64x64px rounded-full blur-xl` matched to tile semantic color.

### 5.5 Grievance Feed Cards
- **Card Container:** `bg-surface-container p-4 rounded-xl shadow-md hover:bg-surface-container-high transition-all flex flex-col gap-3 relative overflow-hidden`.
- **Header Line:**
  - Urgency Pip: `w-2.5 h-2.5 rounded-full animate-pulse` (Amber for urgent, Primary for under review).
  - Grievance Headline: `font-headline-md font-semibold text-on-surface tracking-tight`.
  - Trailing Action: `chevron_right` in `text-on-surface-variant`.
- **Badges Row:**
  - Status Chip: `px-2 py-0.5 rounded-md font-label-sm font-semibold`
    - Urgent/Pending: `bg-tertiary/15 text-tertiary`
    - Under Review: `bg-primary/15 text-primary-fixed-dim`
    - Resolved: `bg-secondary/15 text-secondary`
  - Location Chip: `px-2 py-0.5 rounded-md bg-surface-container-highest text-on-surface-variant font-label-sm` with icon (`location_on` or `restaurant`).
- **Description:** `font-body-sm text-on-surface-variant line-clamp-2`.
- **Footer Row:**
  - Reporter Pill: Circular student photo (`w-7 h-7 rounded-full object-cover`), student name (`label-sm text-on-surface`), roll number (`label-sm text-outline`).
  - Upvote Count: `thumb_up` icon (`16px`) + `N votes` (`label-sm font-semibold text-[accent]`).
  - Relative Timestamp: `label-sm text-outline` ("2h ago", "4h ago").

### 5.6 Segmented Filter Switcher
- **Container:** `bg-surface-container-low p-1 rounded-lg flex gap-1`.
- **Active Tab:** `bg-surface-container text-primary font-semibold shadow-xs`.
- **Inactive Tab:** `text-on-surface-variant hover:text-on-surface`.
- **Typography:** `label-sm` (`11px` / `600`).

### 5.7 Quick Action List Tiles
- **Container:** `p-3.5 bg-surface-container rounded-xl shadow-sm hover:bg-surface-container-high transition-colors flex items-center justify-between`.
- **Left Group:**
  - Square Icon Box: `40x40px rounded-lg bg-surface-container-high flex items-center justify-center text-[accent]`.
  - Text Stack: Action Title in `label-lg text-on-surface`, description in `body-sm text-on-surface-variant`.
- **Right Trailing:** Counter Badge (`px-2 py-0.5 rounded-full font-label-sm font-semibold`) + `chevron_right` (`20px`).

### 5.8 Primary Broadcast CTA Button
- **Structure:** Full width `button.w-full py-3 px-4 rounded-xl bg-primary hover:bg-primary-container text-on-primary font-label-lg font-bold shadow-md active:scale-[0.99] transition-all`.
- **Content:** Icon `campaign` (`20px`) + label `Broadcast Maintenance Notice`.
- **Interactive State:** Transitions on click to spinner (`sync animate-spin`) &rarr; confirmation (`check_circle Notice Console Opened`).

### 5.9 Emergency Duty Notice Banner
- **Container:** `bg-surface-container-low p-4 rounded-xl flex items-center gap-3`.
- **Badge:** `40x40px rounded-full bg-secondary-container/20 text-secondary` with `health_and_safety` icon (`22px`).
- **Text:** `Emergency Warden Duty` (`label-md text-on-surface`) | `Shift Lead: Prof. H. Verma • Ext: 4108` (`body-sm text-on-surface-variant`).

### 5.10 Fixed Bottom Navigation Dock
- **Container:** `fixed bottom-0 w-full z-50 pb-safe bg-surface/90 backdrop-blur-xl shadow-[0_-4px_20px_rgba(0,0,0,0.35)]`.
- **Height:** `64px` + bottom safe area.
- **Items (4 Tabs):**
  1. `Dashboard` (`dashboard` icon &bull; Active: `text-primary`)
  2. `Complaints` (`assignment_late` icon &bull; Inactive: `text-on-surface-variant`)
  3. `Approvals` (`verified_user` icon &bull; Inactive: `text-on-surface-variant`)
  4. `Settings` (`tune` icon &bull; Inactive: `text-on-surface-variant`)
- **Item Touch Target:** Minimum `56x44px`, icon `24px`, label `label-sm`.

---

## 6. Implementation Code Recipes

### 6.1 Flutter Architecture (`client/`)

#### Color Tokens (`client/lib/theme/app_colors.dart`)
```dart
import 'package:flutter/material.dart';

class AppColors {
  // Foundational Surfaces
  static const Color surfaceCanvas = Color(0xFF070A11);
  static const Color surface = Color(0xFF0F131D);
  static const Color surfaceContainerLowest = Color(0xFF0A0E18);
  static const Color surfaceContainerLow = Color(0xFF171B26);
  static const Color surfaceContainer = Color(0xFF1C1F2A);
  static const Color surfaceContainerHigh = Color(0xFF262A35);
  static const Color surfaceContainerHighest = Color(0xFF313540);
  static const Color surfaceBright = Color(0xFF353944);

  // Content Contrast
  static const Color onSurface = Color(0xFFDFE2F1);
  static const Color onSurfaceVariant = Color(0xFFC7C4D7);
  static const Color outline = Color(0xFF908FA0);
  static const Color outlineVariant = Color(0xFF464554);

  // Brand Accents
  static const Color primary = Color(0xFFC0C1FF);
  static const Color primaryAccent = Color(0xFF6366F1);
  static const Color onPrimary = Color(0xFF1000A9);
  static const Color primaryContainer = Color(0xFF8083FF);
  static const Color onPrimaryContainer = Color(0xFF0D0096);

  // Semantic Accents
  static const Color secondary = Color(0xFF4EDEA3); // Success / Mint
  static const Color secondaryAccent = Color(0xFF10B981);
  static const Color tertiary = Color(0xFFFFB95F); // Amber / Urgent
  static const Color error = Color(0xFFFFB4AB); // Vivid Rose / Hazard
  static const Color errorContainer = Color(0xFF93000A);
}
```

#### Flutter Dark Theme (`client/lib/theme/app_theme.dart`)
```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

ThemeData buildCampusAdminTheme() {
  final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.surface,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.secondary,
      onSecondary: Color(0xFF003824),
      secondaryContainer: Color(0xFF00A572),
      onSecondaryContainer: Color(0xFF00311F),
      tertiary: AppColors.tertiary,
      onTertiary: Color(0xFF472A00),
      error: AppColors.error,
      onError: Color(0xFF690005),
      errorContainer: AppColors.errorContainer,
      onErrorContainer: Color(0xFFFFDAD6),
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      surfaceContainerLowest: AppColors.surfaceContainerLowest,
      surfaceContainerLow: AppColors.surfaceContainerLow,
      surfaceContainer: AppColors.surfaceContainer,
      surfaceContainerHigh: AppColors.surfaceContainerHigh,
      surfaceContainerHighest: AppColors.surfaceContainerHighest,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
    ),
    textTheme: baseTextTheme.copyWith(
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.02,
        color: AppColors.onSurface,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.33,
        color: AppColors.onSurface,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.onSurface,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.57,
        color: AppColors.onSurfaceVariant,
      ),
      bodySmall: baseTextTheme.bodySmall?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.38,
        color: AppColors.onSurfaceVariant,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.42,
        color: AppColors.onSurface,
      ),
      labelMedium: baseTextTheme.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.33,
        color: AppColors.onSurfaceVariant,
      ),
      labelSmall: baseTextTheme.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.27,
        letterSpacing: 0.05,
        color: AppColors.outline,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surfaceContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.outlineVariant, width: 0.5),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.onSurfaceVariant,
      type: BottomNavigationBarType.fixed,
    ),
  );
}
```

---

### 6.2 Web / Tailwind CSS Configuration (`client-web/tailwind.config.mjs`)

```javascript
/** @type {import('tailwindcss').Config} */
export default {
  darkMode: "class",
  content: [
    "./app/**/*.{js,ts,jsx,tsx,mdx}",
    "./components/**/*.{js,ts,jsx,tsx,mdx}",
    "./modules/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        surface: "#0f131d",
        "surface-canvas": "#070a11",
        "surface-dim": "#0f131d",
        "surface-bright": "#353944",
        "surface-container-lowest": "#0a0e18",
        "surface-container-low": "#171b26",
        "surface-container": "#1c1f2a",
        "surface-container-high": "#262a35",
        "surface-container-highest": "#313540",
        "on-surface": "#dfe2f1",
        "on-surface-variant": "#c7c4d7",
        outline: "#908fa0",
        "outline-variant": "#464554",
        primary: "#c0c1ff",
        "primary-accent": "#6366f1",
        "primary-container": "#8083ff",
        "on-primary": "#1000a9",
        "on-primary-container": "#0d0096",
        "primary-fixed-dim": "#c0c1ff",
        secondary: "#4edea3",
        "secondary-accent": "#10b981",
        "secondary-container": "#00a572",
        "on-secondary": "#003824",
        "on-secondary-container": "#00311f",
        tertiary: "#ffb95f",
        "tertiary-accent": "#f59e0b",
        "tertiary-container": "#ca8100",
        "on-tertiary": "#472a00",
        "on-tertiary-container": "#3e2400",
        error: "#ffb4ab",
        "error-accent": "#f43f5e",
        "error-container": "#93000a",
        "on-error": "#690005",
        "on-error-container": "#ffdad6",
      },
      fontFamily: {
        sans: ["'Plus Jakarta Sans'", "sans-serif"],
      },
      borderRadius: {
        DEFAULT: "0.25rem",
        md: "0.5rem",
        xl: "0.75rem",
        "2xl": "1.0rem",
        full: "9999px",
      },
      spacing: {
        "space-xs": "0.25rem",
        "space-sm": "0.5rem",
        "space-md": "0.75rem",
        "space-lg": "1.0rem",
        "space-xl": "1.5rem",
        margin: "1.0rem",
        gutter: "1.0rem",
      },
      fontSize: {
        "headline-xl": ["32px", { lineHeight: "40px", fontWeight: "700" }],
        "headline-lg": ["24px", { lineHeight: "32px", fontWeight: "700" }],
        "headline-lg-mobile": ["22px", { lineHeight: "28px", fontWeight: "700" }],
        "headline-md": ["18px", { lineHeight: "24px", fontWeight: "600" }],
        "body-lg": ["16px", { lineHeight: "24px", fontWeight: "400" }],
        "body-md": ["14px", { lineHeight: "22px", fontWeight: "400" }],
        "body-sm": ["13px", { lineHeight: "18px", fontWeight: "400" }],
        "label-lg": ["14px", { lineHeight: "20px", fontWeight: "600" }],
        "label-md": ["12px", { lineHeight: "16px", fontWeight: "600" }],
        "label-sm": ["11px", { lineHeight: "14px", fontWeight: "600" }],
      },
    },
  },
  plugins: [],
};
```

---

## 7. Stitch Resource References

- **Stitch Project ID:** `4676577026690967110`
- **Full Project Resource:** `projects/4676577026690967110`
- **Core Screen Resources:**
  - `Admin Dashboard`: `projects/4676577026690967110/screens/6585e879cc3547e6b05fc167eae684f5`
  - `Public Complaint Details`: `projects/4676577026690967110/screens/6006418d86f64e2da5f028039ece99db`
  - `Private Complaint Details`: `projects/4676577026690967110/screens/69f2fe0f09fb4107a70cc78e24c049d0`
  - `Approve Requests`: `projects/4676577026690967110/screens/8c449d849e1c43209c2c1f66cb6b94ec`
- **Origin Reference Screens:**
  - `admin_home.jpeg`: `projects/4676577026690967110/screens/11712186621779368753`
  - `admin_approval.jpeg`: `projects/4676577026690967110/screens/11712186621779367179`
  - `admin_public_complaint_details.jpeg`: `projects/4676577026690967110/screens/11712186621779366863`
  - `admin_private_complaint_details.jpeg`: `projects/4676577026690967110/screens/11712186621779369069`

