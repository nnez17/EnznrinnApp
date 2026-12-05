# DESIGN.md — EnznrinnApp Design System

## 1. Design Identity

EnznrinnApp uses a modern iOS-inspired design language.

The interface should feel:

- Elegant.
- Minimal.
- Soft.
- Friendly.
- Personal.
- Premium.
- Comfortable to use.

The design should not look like a default Flutter Material application.

Use custom components and carefully selected Cupertino-inspired interactions to create a consistent identity.

---

## 2. Visual Styles

There are three independent appearance styles.

### A. Modern iOS

**Purpose:** Primary application interface.

Visual characteristics:

- Solid or subtly tinted backgrounds.
- Rounded containers.
- Clean typography.
- Subtle shadows.
- Thin separators.
- Native-style controls.
- Minimal decoration.

Recommended usage:

- Dashboard.
- Transaction history.
- Wishlist.
- Diary.
- Period tracker.
- Most application content.

### B. Liquid Glass / Frosted Glass

**Purpose:** Advanced translucent interface.

Visual characteristics:

- Translucent material.
- Background blur.
- Layered surfaces.
- Soft edge highlights.
- Subtle reflective gradients.
- Light diffusion.
- Dynamic visual depth.

Liquid Glass should look like a translucent material floating above the application background.

It should not simply look like a transparent white card.

Recommended usage:

- Floating tab navigation.
- Floating controls.
- Settings appearance previews.
- Selected settings panels.
- Contextual overlays.
- Important floating elements.

Implementation suggestions:

- `BackdropFilter`
- `ImageFilter.blur`
- `ClipRRect`
- `DecoratedBox`
- Layered gradients.
- Translucent borders.
- Subtle highlights.

Do not apply expensive blur to every widget.

### C. Regular Glass

**Purpose:** Conventional glassmorphism.

Visual characteristics:

- Semi-transparent background.
- Consistent blur.
- Thin border.
- Soft shadow.
- Subtle gradient.
- Static glass appearance.

Recommended usage:

- Secondary panels.
- Settings sections.
- Information surfaces.
- Optional dashboard cards.
- Dialogs.

Regular Glass must be simpler than Liquid Glass.

Avoid excessive reflections, dynamic highlights, and complicated layered materials.

---

## 3. Design Tokens

### 3.1 Typography

Primary font: SF Pro Rounded.

Use the existing font assets.

| Weight   | Usage                         |
| -------- | ----------------------------- |
| Regular  | Body text                     |
| Medium   | Labels and secondary headings |
| Semibold | Section headings              |
| Bold     | Important values and titles   |

Typography scale:

| Token       | Size |
| ----------- | ---: |
| Display     |   34 |
| Large Title |   30 |
| Title 1     |   26 |
| Title 2     |   22 |
| Title 3     |   20 |
| Headline    |   17 |
| Body        |   16 |
| Callout     |   15 |
| Subheadline |   14 |
| Footnote    |   12 |
| Caption     |   11 |

Use appropriate line heights and avoid excessive font weights.

### 3.2 Color System

Preserve the existing EnznrinnApp themes.

#### Light

| Token            | Value     |
| ---------------- | --------- |
| Background       | `#F2F2F7` |
| Surface          | `#F2F2F7` |
| Elevated Surface | `#FFFFFF` |
| Primary          | `#007AFF` |
| Secondary        | `#5856D6` |
| Success          | `#34C759` |
| Warning          | `#FF9F0A` |
| Error            | `#FF3B30` |
| Primary Text     | `#000000` |
| Secondary Text   | `#8E8E93` |
| Border           | `#E5E5EA` |

#### Dark

| Token            | Value     |
| ---------------- | --------- |
| Background       | `#000000` |
| Surface          | `#1C1C1E` |
| Elevated Surface | `#2C2C2E` |
| Primary          | `#0A84FF` |
| Secondary        | `#5E5CE6` |
| Success          | `#30D158` |
| Warning          | `#FF9F0A` |
| Error            | `#FF453A` |
| Primary Text     | `#FFFFFF` |
| Secondary Text   | `#8E8E93` |
| Border           | `#38383A` |

#### Kharin

| Token            | Value     |
| ---------------- | --------- |
| Background       | `#F2F2F7` |
| Surface          | `#F2F2F7` |
| Elevated Surface | `#FFFFFF` |
| Primary          | `#FC809F` |
| Secondary        | `#E88BA5` |
| Success          | `#CFE1B9` |
| Warning          | `#FFD699` |
| Error            | `#D47A7A` |
| Primary Text     | `#000000` |
| Secondary Text   | `#8E8E93` |
| Border           | `#E5E5EA` |

Do not hardcode theme colors inside individual feature widgets.

### 3.3 Spacing

Use a consistent 4-point spacing system.

| Token | Value |
| ----- | ----: |
| xs    |     4 |
| sm    |     8 |
| md    |    12 |
| base  |    16 |
| lg    |    20 |
| xl    |    24 |
| 2xl   |    32 |
| 3xl   |    40 |
| 4xl   |    48 |

Recommended screen horizontal padding: 20–24.

### 3.4 Corner Radius

| Token       | Value |
| ----------- | ----: |
| Small       |    10 |
| Medium      |    14 |
| Large       |    18 |
| Extra Large |    24 |
| Floating    |    28 |
| Pill        |   999 |

Use consistent corner radii across related components.

---

## 4. Glass Material Tokens

Glass materials must be theme-aware.

### Liquid Glass

Create a dedicated material component with:

- Background tint.
- Blur intensity.
- Edge highlight.
- Border opacity.
- Shadow.
- Optional reflective gradient.

Suggested starting values:

| Property       | Light     | Dark      |
| -------------- | --------- | --------- |
| Tint opacity   | 0.55–0.72 | 0.20–0.38 |
| Border opacity | 0.35–0.55 | 0.18–0.32 |
| Blur sigma     | 18–28     | 18–28     |
| Shadow opacity | 0.08–0.14 | 0.15–0.24 |

These are initial design values, not fixed platform requirements.

### Regular Glass

Create a separate component with:

| Property           | Suggested value  |
| ------------------ | ---------------- |
| Background opacity | 0.45–0.65        |
| Border opacity     | 0.20–0.35        |
| Blur sigma         | 10–16            |
| Shadow opacity     | 0.06–0.12        |
| Gradient           | Optional, subtle |

The Regular Glass component must not inherit Liquid Glass reflections or dynamic highlights.

### Important

Both materials must preserve text readability.

When blur is unavailable or disabled, use a sufficiently opaque fallback surface.

---

## 5. Navigation

Use a modern floating bottom navigation.

Existing navigation order:

1. Savings.
2. Wishlist.
3. Diary.
4. Period Tracker.
5. Settings.

Design direction:

- Rounded floating container.
- Five evenly spaced destinations.
- Icon-focused navigation.
- Animated selected indicator.
- Smooth transitions.
- Safe-area aware positioning.

Appearance behavior:

**Modern iOS:** solid or elevated navigation surface.

**Liquid Glass:** translucent floating navigation with blur and subtle edge highlights.

**Regular Glass:** translucent navigation with a simple blurred background and thin border.

Avoid oversized navigation bars and unnecessary labels.

---

## 6. Component Guidelines

### Buttons

- Rounded geometry.
- Clear hierarchy.
- Comfortable touch targets.
- Subtle press feedback.
- Avoid excessive gradients.

Button variants:

- Primary.
- Secondary.
- Tertiary.
- Destructive.
- Glass.

### Cards

Use cards only when they establish meaningful content grouping.

Avoid wrapping every section in a card.

Card variants:

- Elevated Surface.
- Flat Surface.
- Liquid Glass.
- Regular Glass.

### Bottom Sheets

Use native-feeling bottom sheets.

Requirements:

- Rounded top corners.
- Smooth presentation and dismissal.
- Dimmed background where appropriate.
- Clear drag handle.
- Scrollable content.
- Safe-area support.

### Dialogs

- Compact layout.
- Clear title and message.
- Limited actions.
- Consistent button hierarchy.
- Smooth appearance transition.

### Input Fields

- Clear labels.
- Subtle backgrounds.
- Rounded corners.
- Visible focus state.
- Validation feedback.
- Consistent spacing.

### Icons

Use one icon family consistently.

Prefer Cupertino-inspired or Lucide icons.

Avoid mixing multiple icon styles.

---

## 7. Settings Design

Settings are the primary location for configuring appearance.

### Appearance Selector

Provide three distinct preview options:

1. Modern iOS.
2. Liquid Glass.
3. Regular Glass.

Each option must have:

- A visual preview.
- A title.
- A short description.
- Selected state.
- Smooth selection animation.

The preview must accurately represent the actual material used throughout the application.

### Theme Selector

Provide:

- Light.
- Dark.
- Kharin.

Theme selection must remain independent of appearance selection.

### Settings Layout

Suggested structure:

```text
Settings
├── Profile
├── Appearance
│   ├── Visual Style
│   │   ├── Modern iOS
│   │   ├── Liquid Glass
│   │   └── Regular Glass
│   └── Theme
│       ├── Light
│       ├── Dark
│       └── Kharin
├── Preferences
├── Application
└── About
```

Use clear section hierarchy without excessive card nesting.

---

## 8. Motion and Animation

Animations should feel natural and restrained.

Recommended durations:

| Interaction      |   Duration |
| ---------------- | ---------: |
| Button press     | 120–180 ms |
| Selection        | 180–240 ms |
| Page transition  | 250–350 ms |
| Bottom sheet     | 280–400 ms |
| Glass transition | 250–400 ms |

Recommended curves:

- `easeOutCubic`
- `easeInOutCubic`
- `fastOutSlowIn`

Use motion to communicate state changes, not merely as decoration.

Avoid constant floating animations and unnecessary parallax.

---

## 9. Accessibility

- Maintain readable text contrast.
- Support dynamic text scaling where practical.
- Provide semantic labels for icon-only buttons.
- Maintain sufficiently large touch targets.
- Respect system reduced-motion preferences.
- Do not communicate status using color alone.
- Provide non-blurred fallbacks.

---

## 10. Responsive Layout

Support:

- Small Android phones.
- Large Android phones.
- iPhones with different safe-area configurations.
- Tablets where appropriate.

Use responsive constraints instead of fixed screen dimensions.

Respect:

- Status bar.
- Navigation area.
- Keyboard insets.
- Safe areas.
- Display cutouts.

---

## 11. Flutter Implementation Guidelines

Create a centralized design system.

Suggested structure:

```text
core/design/
├── tokens/
│   ├── app_colors.dart
│   ├── app_spacing.dart
│   ├── app_radius.dart
│   ├── app_typography.dart
│   └── glass_tokens.dart
├── styles/
│   ├── app_theme.dart
│   ├── modern_ios_theme.dart
│   ├── liquid_glass_theme.dart
│   └── regular_glass_theme.dart
├── effects/
│   ├── liquid_glass_surface.dart
│   ├── regular_glass_surface.dart
│   └── blur_effect.dart
└── widgets/
    ├── app_button.dart
    ├── app_card.dart
    ├── app_bottom_sheet.dart
    └── app_navigation_bar.dart
```

Create separate widgets for Liquid Glass and Regular Glass.

Do not implement both styles using a single widget with many conditional branches that make the components difficult to maintain.

Use an appearance configuration model to select the correct component implementation.

Suggested enum:

```dart
enum AppAppearance {
  modernIOS,
  liquidGlass,
  regularGlass,
}
```

Persist the selected appearance locally.

The active theme and appearance should be provided through the application's state management layer.

---

## 12. Design Quality Checklist

- [ ] Modern iOS visual identity.
- [ ] Consistent typography.
- [ ] Consistent spacing.
- [ ] Consistent corner radius.
- [ ] Light theme.
- [ ] Dark theme.
- [ ] Kharin theme.
- [ ] Modern iOS appearance.
- [ ] Liquid Glass appearance.
- [ ] Regular Glass appearance.
- [ ] Separate glass components.
- [ ] Readable translucent surfaces.
- [ ] Smooth animations.
- [ ] Responsive layouts.
- [ ] Accessible controls.
- [ ] Safe-area support.
- [ ] No unnecessary cards.
- [ ] No excessive decoration.
- [ ] No default Material-looking screens.

## Final Design Direction

Modern iOS is the foundation of EnznrinnApp.

Liquid Glass should be used as a premium translucent material, while Regular Glass should remain a simpler glassmorphism alternative.

Both glass styles must be independently implemented, configurable, and visually distinguishable.

The result should feel like a carefully designed native application rather than a generic Flutter UI template.
