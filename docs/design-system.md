# مشكاة design system

The design system for مشكاة الأحاديث. The canvas with the audit, foundations,
components and redesigned screens lives at
https://claude.ai/artifact/4Ztp7XvZqjM3DQV84gvw4Z (private until shared).

## Principles

1. **The text is the hero.** Hadith and Quran text gets Amiri, the largest
   size and 1.85 leading. Chrome recedes: hairline borders, soft surfaces,
   no photography behind sacred text.
2. **Trust is visible.** Grade and source are always shown, never truncated.
   Grades are told apart by word + icon + lightness (`GradeBadge`).
3. **One accent per job.** The brand violet from the store listing acts
   (buttons, links, the active tab): `#5527CD` in light, `#6B4FD8` with
   lavender `#B8A8F2` links in dark. A deep royal violet draws the header
   (`#3F2796` light, `#2B2163` dark). Gold, the lamp's brass and the
   mushaf's illumination, means Quran (Mushaf, wird, ayah markers, the
   lamp) and stays off buttons (light: `#8F620F` as text, `#E3C27A` on the
   header, `#F5ECD6` as a tint; dark: `#D9B465`). Grade colours appear only
   inside a grade badge. Everything else is a step on a warm surface ramp:
   in light a parchment page `#F8F3E8`, cream cards `#FFFCF5` and brown ink
   `#2A2118`; in dark a lamp-lit brown-black night, page `#13110E`, cards
   `#1C1915`, cream ink `#ECE4D3`.
4. **RTL first.** `EdgeInsetsDirectional`, `AlignmentDirectional`,
   `PositionedDirectional`; Eastern Arabic numerals with their counted noun.

## Where the tokens live

| What | File | Access |
| --- | --- | --- |
| Colours (light رَقّ / dark ليل) | `lib/core/theming/app_palette.dart` | `AppPaletteOverride.of(context)` (preferred) or `ColorsManager.x` |
| Type families, spacing, radii, sizes, motion, shadows, surfaces | `lib/core/theming/mishkat_tokens.dart` | `AppFonts`, `AppSpacing`, `AppRadius`, `AppSizes`, `AppMotion`, `AppShadows`, `AppSurfaces` |
| Text styles | `lib/core/theming/styles.dart` | `TextStyles.x` |
| Material component themes | `lib/core/theming/app_theme.dart` | automatic |

### Colour roles (AppPalette field → token)

| Field | Token | Use |
| --- | --- | --- |
| `secondaryBackground` | surface-50 | page |
| `cardBackground` | surface-100 | cards, fields, bottom bar |
| `elevatedSurface` | — | sheets, dialogs, menus |
| `lightGray` | surface-200 | sunken chips, tracks, skeletons |
| `border` / `mediumGray` | border | hairlines, dividers |
| `primaryText` | ink | text, matn |
| `secondaryText` | ink-muted | narrators, subtitles, icons in rows |
| `gray` | ink-subtle | counts, timestamps, placeholders (never lighter) |
| `primaryPurple` | primary (fill, violet) | buttons, switches, selected pills; white text on it |
| `purpleText` | primary (ink) | links, inline actions, active tab |
| `primarySoft` | primary-soft | icon tiles, selected chips, nav indicator |
| `heroBackground` | header | the hadith of the day, featured header cards |
| `onHeader` / `onHeaderMuted` | on-header | text on the header surface |
| `primaryGold` / `goldSoft` / `goldInk` | accent (gold) | Quran, the lamp |
| `gradeAccent(g)` / `gradeSoft(g)` | grade-* | grade badges only |
| `error` / `errorSoft`, `success` / `successSoft` | — | status |
| `focus` | focus | 2px focus ring |
| `scrim` | scrim | behind sheets and the drawer |

### Type

| Style | Spec | Use |
| --- | --- | --- |
| `TextStyles.screenTitle` | Plex 28/1.3 700 | one page title per screen |
| `TextStyles.sectionTitle` | Plex 20/1.4 700 | section titles |
| `TextStyles.titleLarge` | Plex 17/1.5 600 | card titles, app bar titles, book names |
| `TextStyles.bodyLarge` / `bodyMedium` | Plex 16 / 14, 1.6 | UI copy |
| `TextStyles.explanationBody` | Plex 15/1.85 | explanations read end to end |
| `TextStyles.chipLabel` | Plex 13 600 | badges, pills |
| `TextStyles.caption` | Plex 12 500 ink-subtle | counts, sources, meta. Never below 12 |
| `TextStyles.readingLarge` | Amiri 24/1.85 | hadith detail, hadith of the day |
| `TextStyles.readingMedium` / `hadithPreview` | Amiri 20/1.9 | hadith text in lists |
| `TextStyles.matnChapter` | Amiri 16 700 | chapter (باب) label |
| `TextStyles.arabicTitle` | Amiri 20 700 | Quranic and chapter titles |

Weights stop at 700. Letter spacing on Arabic is always 0. No italics.

### Spacing, radius, size

- 4pt scale: `AppSpacing.s1`…`s8` = 4, 8, 12, 16, 20, 24, 32. Screen gutter 16,
  card padding 16 (hadith cards 20), 24 between sections.
- Radii: `AppRadius.sm` 8 (badges, source chips), `md` 14 (fields, buttons,
  icon tiles, tab tracks), `lg` 20 (cards, sheets, dialogs), `pill`.
  Nested radius = outer − padding (segment inside a 14 track with 4 padding = 10).
- Touch targets ≥ 44. Buttons 48, fields 52, pills 36, badges 28, icons 22.

### Elevation and motion

- Cards: `AppSurfaces.card(palette)` — surface-100, hairline, soft shadow in
  light, no shadow in dark. Raised (`AppShadows.raised`) only for the bottom
  bar, sheets and the hadith of the day.
- No hue gradients, glows, coloured shadows or photographs behind text.
  `HeroSurface` is a solid header surface.
- Motion: `AppMotion.fast` (120ms) for press and colour, `AppMotion.base`
  (220ms) for sheets and content, curve `AppMotion.curve` (easeOutCubic).
  Nothing loops except a live progress indicator.

## Components (lib/core/widgets)

| Component | Use |
| --- | --- |
| `DetailHeader` | header of every pushed screen (back, title, subtitle, actions, optional bottom) |
| `ScreenTitleHeader` | large title of top-level screens and tabs |
| `UmmahScreen` | scaffold + `DetailHeader` for the UmmahAPI screens |
| `AppIconButton` | icon actions; `plain` (default, headers), `outlined`, `tonal`, `filled`, `ghost`, `glass` (on the header surface) |
| `SectionHeader` | section title + optional "عرض الكل" |
| `SearchBarWidget` | every search field |
| `FilterPill` | single-choice filters; selected = violet fill |
| `SegmentedTabs` | in-screen tabs |
| `AppBadge` / `GradeBadge` | small labels; grades always via `GradeBadge` |
| `HeroSurface` | header-surface card; `showArch` only for "light from the niche" moments |
| `MishkatArch` | the lamp-niche motif: hadith of the day, empty states, splash. Nowhere else |
| `StateMessage` | every empty / no-results / error view (`.error`, `.empty`, tones) |
| `SettingsGroup` / `SettingsTile` / `AppSwitch` | settings lists |
| `showErrorSnackbar` / `showInfoSnackbar` / `showBookmarkSnackbar` | all feedback (no toasts) |
| `loadingProgressIndicator()` | blocking waits; lists use skeletons on `shimmerBase` |

## Rules for screens

- Never hardcode `Color(0x…)` or `Colors.<hue>` in features; use palette
  roles. `Colors.transparent` and `ColorsManager.white` on violet/header fills
  are fine.
- Never set `fontFamily` in features; the theme supplies Plex and
  `TextStyles.reading*` supply Amiri.
- Never draw a new header, search field, empty state or grade chip: use the
  component above.
- Counts carry their noun (`arabicCount`), in Eastern Arabic digits.
