# PRD — EnznrinnApp Modern iOS Flutter UI

## 1. Project Overview

**Project:** EnznrinnApp  
**Platform:** Android & iOS  
**Framework:** Flutter / Dart  
**Design Direction:** Modern iOS Design  
**Backend:** Existing Go REST API (unchanged)

### Objective

Deliver the Enznrinn application in Flutter while preserving its existing functionality and developing a more polished, modern iOS-inspired visual experience. The repository is Flutter + Go only.

The new interface should feel native, elegant, lightweight, and consistent across all application screens.

The design must support three distinct visual styles:

1. Modern iOS — primary application design.
2. Liquid Glass — advanced translucent and frosted glass surfaces.
3. Regular Glass — conventional glassmorphism surfaces.

These styles must be treated as separate visual variants and must not be mixed indiscriminately.

---

## 2. Design Goals

- Create a modern iOS-inspired interface.
- Preserve the original EnznrinnApp identity and functionality.
- Use consistent spacing, typography, colors, and component behavior.
- Provide smooth, subtle animations.
- Support light mode, dark mode, and Kharin theme.
- Make Liquid Glass and Regular Glass independently configurable.
- Maintain good performance on mid-range Android and iOS devices.
- Ensure accessibility and readable contrast.

### Design Principles

- Minimalism over decoration.
- Content-first layouts.
- Consistent rounded geometry.
- Subtle depth and elevation.
- Smooth and meaningful motion.
- Avoid excessive cards and unnecessary containers.
- Avoid excessive gradients and hover effects.
- Prefer native-feeling interactions.

---

## 3. Technology Stack

| Category          | Technology                                    |
| ----------------- | --------------------------------------------- |
| Framework         | Flutter                                       |
| Language          | Dart                                          |
| State Management  | Riverpod                                      |
| Navigation        | go_router                                     |
| HTTP Client       | Dio                                           |
| Local Preferences | shared_preferences                            |
| Secure Storage    | flutter_secure_storage                        |
| Animations        | Flutter AnimationController / flutter_animate |
| Icons             | Cupertino icons or Lucide Flutter             |
| Fonts             | SF Pro Rounded                                |
| UI                | Custom Flutter Widgets                        |
| Backend           | Existing Go REST API                          |

UI libraries are optional. The application should primarily use Flutter's foundational widgets and custom components to achieve visual consistency.

---

## 4. Application Features

All existing features must remain available.

### 4.1 Savings

- Savings dashboard.
- Total balance.
- Income and expense summary.
- Recent transactions.
- Savings targets.
- Target progress.
- Add, edit, and delete transactions.

### 4.2 Transaction History

- Transaction list.
- Income and expense indicators.
- Transaction details.
- Filtering and sorting.
- Empty and loading states.

### 4.3 Savings Targets

- Create savings targets.
- Edit target information.
- Display target progress.
- Display remaining amount.
- Display deadline.
- Delete targets.

### 4.4 Wishlist

- Wishlist items.
- Priority levels.
- Optional price.
- Add, edit, and delete items.
- Completion status.

### 4.5 Diary

- Daily diary entries.
- Mood selection.
- Date-based entries.
- Edit existing entries.
- Mood history.

### 4.6 Period Tracker

- Menstrual cycle calendar.
- Cycle information.
- Period duration.
- Cycle predictions.
- Countdown information.
- Phase details.
- Onboarding configuration.

### 4.7 Settings

- Theme selection.
- Appearance configuration.
- Account information.
- Application information.
- Update information.
- Other existing settings.

---

## 5. Visual Design Modes

The application must implement three distinct visual modes.

### 5.1 Modern iOS

This is the default application design.

Characteristics:

- Clean backgrounds.
- Rounded surfaces.
- Native-feeling navigation.
- Clear typography hierarchy.
- Subtle shadows.
- Comfortable spacing.
- Native-style bottom sheets and dialogs.

Use this style for the majority of the application screens.

### 5.2 Liquid Glass / Frosted Glass

An advanced glass appearance inspired by modern Apple interface design.

Characteristics:

- Translucent surfaces.
- Background blur.
- Light refraction-inspired highlights.
- Subtle edge reflections.
- Layered depth.
- Dynamic transparency.
- Smooth transitions between surfaces.

Use Liquid Glass selectively for:

- Floating navigation elements.
- Selected settings surfaces.
- Floating action controls.
- Important overlays.
- Contextual panels.

Do not make every screen or component glass-based.

On platforms without native Liquid Glass rendering, reproduce the appearance using Flutter compositing, blur, gradients, and translucent layers.

### 5.3 Regular Glass

A conventional glassmorphism appearance.

Characteristics:

- Semi-transparent backgrounds.
- Background blur.
- Thin translucent borders.
- Soft shadows.
- Static gradients when necessary.
- Consistent corner radius.

Use Regular Glass for:

- Secondary information panels.
- Decorative settings sections.
- Optional dashboard surfaces.
- Dialogs and overlays where appropriate.

Regular Glass must remain visually distinct from Liquid Glass.

---

## 6. Settings Design Requirements

Settings must provide separate appearance options.

### Appearance Options

- Modern iOS
- Liquid Glass / Frosted Glass
- Regular Glass

The selected appearance must be saved locally and restored when the application starts.

Changing appearance must update the UI without requiring an application restart.

### Theme Options

- Light
- Dark
- Kharin

Appearance and theme are separate settings.

For example:

- Modern iOS + Light
- Modern iOS + Dark
- Liquid Glass + Light
- Liquid Glass + Dark
- Regular Glass + Kharin

The appearance system must not overwrite existing theme colors.

### Settings UI

Include:

- Appearance preview.
- Appearance selection.
- Theme selection.
- Animated selection feedback.
- Clear selected state.
- Consistent settings rows.
- Native-style navigation and modal interactions.

---

## 7. Architecture

Use feature-first architecture.

```text
apps/mobile/
├── assets/
│   ├── fonts/
│   ├── images/
│   └── icons/
├── lib/
│   ├── app/
│   │   ├── app.dart
│   │   ├── router.dart
│   │   └── providers.dart
│   ├── core/
│   │   ├── config/
│   │   ├── constants/
│   │   ├── errors/
│   │   ├── network/
│   │   ├── storage/
│   │   ├── theme/
│   │   ├── design/
│   │   │   ├── tokens/
│   │   │   ├── styles/
│   │   │   └── effects/
│   │   ├── animations/
│   │   └── widgets/
│   ├── features/
│   │   ├── savings/
│   │   ├── wishlist/
│   │   ├── diary/
│   │   ├── period_tracker/
│   │   └── settings/
│   └── main.dart
└── test/
```

Each feature should separate:

- data
- domain
- presentation

Design components should be reusable and independent of feature-specific business logic.

The repository is a Turborepo monorepo: `apps/api` (Go), `apps/mobile`
(Flutter), `packages/database` (Drizzle). Business logic lives in the API.

---

## 8. Backend Compatibility

The existing Go backend must remain unchanged.

API base path:

`/api/v1`

Preserve all existing endpoints, request payloads, response structures, validation rules, and authentication behavior.

Do not:

- Rewrite the backend.
- Modify database schemas.
- Change API response contracts.
- Introduce mock data as a replacement for real API data.
- Move business logic into presentation widgets.

---

## 9. Performance Requirements

- Avoid unnecessary widget rebuilds.
- Use selective blur rather than applying expensive blur to large areas.
- Keep animations smooth.
- Use lazy lists for long collections.
- Dispose animation controllers correctly.
- Avoid excessive opacity and compositing layers.
- Respect reduced-motion preferences where possible.
- Provide a non-blurred fallback for low-performance devices.

---

## 10. Testing Requirements

### Functional Testing

- All existing screens work.
- All CRUD operations work.
- Existing API integration works.
- Theme preferences persist.
- Appearance preferences persist.
- Navigation works correctly.

### UI Testing

- Modern iOS appearance.
- Liquid Glass appearance.
- Regular Glass appearance.
- Light, Dark, and Kharin themes.
- Loading, error, empty, and success states.
- Android and iOS safe areas.
- Small and large screen sizes.

### Quality Checks

- `flutter analyze`
- Unit tests.
- Widget tests.
- Repository tests.
- API integration tests.
- Screenshot comparison tests.
- Android build.
- iOS build.

---

## 11. Definition of Done

The migration is complete when:

- All existing features are available.
- The Go backend works without modification.
- All three appearance styles are implemented.
- Settings can switch appearance dynamically.
- All three themes remain functional.
- UI components follow DESIGN.md.
- Animations and blur effects perform well.
- No major layout regressions exist.
- Android and iOS builds succeed.
- Tests and static analysis pass.

## 12. Implementation Priority

1. Design tokens and typography.
2. Theme and appearance architecture.
3. Navigation and shared components.
4. Savings dashboard.
5. Transaction history and targets.
6. Wishlist and diary.
7. Period tracker.
8. Settings and appearance selector.
9. Animation and visual polish.
10. Testing and performance optimization.
