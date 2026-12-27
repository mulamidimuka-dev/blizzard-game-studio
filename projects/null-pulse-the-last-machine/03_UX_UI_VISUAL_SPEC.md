# 03 — UX/UI and Visual Interface Bible

## 1. Visual direction

Create a bespoke interface language called **PULSE//VECTOR**: an industrial signal-analysis interface built from layered instrument panels, machined bevels, precision typography, waveform-like separators and controlled luminous accents. It must feel engineered, tactile and premium, not like a generic neon dashboard.

T3 Arena is a benchmark for visual finish, information hierarchy, touch usability and animation responsiveness only. Do not reproduce its layouts, icons, shapes, typography, characters or color identity.

### 1.1 Core palette

| Token | Hex | Usage |
|---|---|---|
| `PULSE_VOID` | `#080C11` | Main background |
| `PANEL_DEEP` | `#101820` | Main panels |
| `PANEL_RAISED` | `#18232D` | Elevated cards |
| `PANEL_EDGE` | `#2B3B48` | Borders and separators |
| `TEXT_PRIMARY` | `#E8F0F4` | Main text |
| `TEXT_SECONDARY` | `#9BAEBB` | Supporting text |
| `TEXT_MUTED` | `#617582` | Disabled/tertiary text |
| `PULSE_CYAN` | `#49E3D1` | Active signal / selection |
| `SIGNAL_BLUE` | `#579BFF` | Navigation / data |
| `ALERT_AMBER` | `#FFB454` | Warning / caution |
| `DANGER_CORAL` | `#FF5D68` | Damage / critical / destructive |
| `ANOMALY_VIOLET` | `#A78BFA` | Unknown/anomalous state |
| `SUCCESS_MINT` | `#78D9A6` | Confirmed success |
| `PURE_WHITE` | `#FFFFFF` | High-contrast focus only |

Color is never the sole state indicator. Pair color with labels, icons, shape and animation.

### 1.2 Surface construction

- Main panels: dark graphite, slight blue undertone, 1 px edge, 6–10 px inner bevel, subtle grain/noise texture at 3–5% opacity.
- Selected panels: cyan edge light on one side, not a full neon glow.
- Critical panels: coral top-edge marker and explicit warning label.
- Data cards: inset center, raised header strip and fine divider.
- Avoid excessive glass blur. Use opaque surfaces for readability and performance.
- Corners: predominantly 6 px or 10 px radius; use clipped/angular corners for hero panels. Avoid generic pill UI everywhere.
- Use bespoke SVG icons or authored vector paths. Do not substitute emoji, Unicode glyphs or circles with letters for final icons.

### 1.3 Typography

Use a licensed, bundled, highly legible sans family for UI and a condensed technical display family for headings/numbers. Suggested open-font candidates: IBM Plex Sans + Rajdhani, subject to licence verification and final visual test.

- Display title: 28–36 sp, semibold, slight tracking.
- Screen title: 22–26 sp, semibold.
- Section title: 15–18 sp, semibold, uppercase only for short labels.
- Body: 14–16 sp, regular.
- Secondary: 12–13 sp.
- Micro labels: 10–11 sp only for nonessential metadata.
- Critical alerts: 14–16 sp, semibold.
- Numeric HUD: 16–24 sp, tabular numerals.
- Never render essential instructions below 12 sp on the 360 dp reference width.

## 2. Layout grid and scaling

Reference viewport: **360 × 800 logical dp**, corresponding to 720 × 1600 physical pixels at DPR 2.

- Safe horizontal margin: 16 dp.
- Main content width: 328 dp.
- Standard spacing scale: 4 / 8 / 12 / 16 / 20 / 24 / 32 dp.
- Standard card padding: 12–16 dp.
- Bottom safe-area reserve: at least 20 dp plus system inset.
- Top safe-area reserve: at least 12 dp plus system inset.
- Minimum interactive target: 48 × 48 dp; preferred primary action: 52–56 dp high.
- Adjacent touch targets: 8 dp minimum separation.
- Landscape layouts must reflow, not merely crop.
- At widths below 340 dp, collapse secondary metadata before shrinking essential controls.
- On tall screens, expand art and spacing, not the size of every control.

## 3. Shared component specification

### 3.1 Primary action button
- Height: 54 dp; width: content-driven, minimum 144 dp.
- Fill: `PULSE_CYAN` with dark text for enabled primary action.
- Border: 1 dp lighter cyan top edge, dark lower edge.
- Label: 14 sp semibold, uppercase optional.
- Icon: 18 dp custom vector, 10 dp gap.
- Press: scale 0.98 over 70 ms, edge brightens, click sound.
- Disabled: panel-raised fill, muted text, no glow, explanatory reason if relevant.

### 3.2 Secondary action
- Height: 50 dp.
- Fill: `PANEL_RAISED`.
- Border: 1 dp `PANEL_EDGE`.
- Text: `TEXT_PRIMARY`, 14 sp medium.
- Selected: cyan left rail 3 dp and selected icon.

### 3.3 Destructive action
- Height: 50 dp.
- Fill: dark graphite.
- Border: coral 1 dp.
- Label and icon: coral.
- Always requires a confirmation step when it deletes or overwrites user data.

### 3.4 Navigation tab
- Height: 58 dp plus safe area.
- Icon: 22 dp.
- Label: 10–11 sp.
- Active: cyan icon, short 2 dp underline and clear text label.
- Inactive: secondary text and neutral icon.
- No icon-only essential navigation without accessible label.

### 3.5 Data card
- Min height: 72 dp.
- Header strip: 24 dp.
- Body padding: 12 dp.
- Border: 1 dp.
- Use image thumbnails, status markers and meaningful text hierarchy; no bare placeholder rectangles.

### 3.6 Toggle
- Track: 44 × 24 dp.
- Thumb: 18 dp.
- Off: neutral slate.
- On: cyan track with dark thumb.
- Include visible state label for important options.

### 3.7 Slider
- Track: 4 dp.
- Thumb: 20 dp.
- Value label: 12 sp.
- Minimum touch area: 48 dp height.
- Include numeric value for audio and sensitivity settings.

## 4. Screen-by-screen specification

### 4.1 Boot / studio identity
- Full-screen background: `PULSE_VOID`.
- Central emblem: custom NULL//PULSE mark, vector or high-resolution transparent artwork, width 156 dp, height 156 dp.
- Subtle signal scan animation: 1.2 s, one pass; no flashing strobe.
- Studio credit: small, bottom-center, 11 sp.
- Loading indicator: custom segmented signal bar, 180 × 4 dp, below logo.
- Transition: 350 ms opacity + slight depth shift.
- Do not show a default spinner as the final branded loading treatment.

### 4.2 Title screen
- Background: full-bleed cinematic scene or authored key art, darkened behind text.
- Logo: top-left safe region, 160–190 dp wide.
- Main title: 30–34 sp, display face, two-line maximum.
- Main menu stack: bottom-left on landscape; centered lower third on portrait.
- Continue button: 56 dp high, full content width.
- New Game / other approved actions: 50 dp high, 10 dp vertical gap.
- Bottom strip: version, accessibility shortcut, credits, 11 sp.
- Animated background motion must remain subtle and pause under reduced-motion setting.

### 4.3 Main navigation / hub
- Header: 64 dp high; title left, profile/status right.
- Main content: 2-column feature cards where space permits; 1-column on narrow portrait.
- Feature card: min 128 dp high, 12 dp gap, 16 dp padding.
- Each card uses unique approved artwork or authored icon, title, concise state and one-line description.
- Primary continuation action remains visually dominant.
- No unapproved social store, loot or monetization tabs.

### 4.4 Region / mission selection
- Background: region artwork or 3D scene preview.
- Left/upper content: region name and concise approved description.
- Mission cards: 92–116 dp high, with status, mission title, progress and lock reason.
- Selected card: 2 dp cyan edge + 4 dp side marker + expanded metadata.
- Map view: use authored map illustration/3D render, not a blank grid.
- Mission start button: fixed bottom action area, 56 dp high.
- Locked mission must explain prerequisite.

### 4.5 Character / loadout / preparation screen
Only include the equipment/loadout controls supported by approved gameplay.
- Character render: 45–55% of available panel width, full-body or intended canonical framing.
- Detail panel: name, role, approved attributes and action description.
- Stat bars: 6 dp height with numeric values; never communicate stats by color alone.
- Item cards: 72–88 dp high.
- Selection: cyan frame and focus marker.
- No fabricated weapons, skill trees, rarity tiers or cosmetics.

### 4.6 In-game HUD
Reference 360 × 800 dp portrait layout; adapt to approved camera orientation.

- **Top-left status panel:** x=12, y=12, width=148 dp, height=56 dp. Contains player identity/health or the exact approved primary status. Main value 18 sp; label 10 sp. Use a segmented bar with 6 dp height, not a plain circle.
- **Top-center objective panel:** width up to 180 dp, height 48 dp, centered. Contains objective icon 18 dp, title 12 sp, progress 11 sp. Collapse to one line when combat is active.
- **Top-right utility stack:** x=right 12 dp, y=12; buttons 44 × 44 dp with 8 dp gap. Pause/settings map to 48 dp minimum.
- **Left movement zone:** 116 × 116 dp interactive region, anchored 18 dp from left and 24 dp above bottom safe area, with a custom mechanical directional pad or analog control matched to approved input.
- **Right action zone:** primary action button 64 × 64 dp; secondary action buttons 52 × 52 dp; 10 dp gaps. Use custom icon plates and clear cooldown arcs/bars. No bare circles with text.
- **Bottom-center status strip:** 160 × 36 dp maximum; display approved resource/ammo/action state.
- **Interaction prompt:** 240 × 52 dp maximum, centered above action zone; icon + action + short object label.
- **Boss/major enemy bar:** top-center, width 78% viewport, 8 dp bar, name 13 sp, phase marker 10 dp. Phase transition receives an animated 500 ms frame.
- **Damage feedback:** directional edge indicator with opacity and sound; never cover objective text.
- **Crosshair/aim marker:** only if the approved gameplay requires aiming; custom shape with hit-state animation.

HUD rules:
- Keep critical gameplay content within safe areas.
- Allow opacity, scale and position customization for touch controls.
- Controls must not overlap objective, subtitles or interaction prompt.
- Cooldown is represented by fill depletion plus numeric countdown when short.
- Critical states use icon + text + color, never color alone.
- Hide irrelevant HUD elements contextually.

### 4.7 Pause screen
- Gameplay remains frozen or follows approved pause behavior.
- Dark overlay: 72% opacity.
- Panel: width 312 dp max, centered, 16 dp padding.
- Title: 22 sp.
- Buttons: 50 dp high, 10 dp gap.
- Resume is primary; settings, controls, restart and exit only where approved.
- Restart/exit requiring loss of unsaved progress must show confirmation with exact consequence.

### 4.8 Settings
- Header 64 dp.
- Category navigation: 44 dp row height.
- Setting rows: min 60 dp; label 14 sp, description 12 sp.
- Categories: Display, Graphics, Audio, Controls, Accessibility, Language, Data/Privacy, About, as applicable.
- Graphics: quality preset, resolution scale, shadows, effects, frame limit, motion blur if used.
- Audio: master/music/SFX/ambience/dialogue sliders with live numeric percentage.
- Controls: sensitivity, inversion, layout edit, reset with confirmation.
- Accessibility: text size, subtitle size/background, high contrast, color assistance, reduced motion, camera shake, hold/toggle alternatives.
- Save/apply state must be visible; include reset-to-defaults action.

### 4.9 Dialogue / subtitle overlay
- Subtitle safe zone: bottom 15–22% of screen.
- Panel opacity: 84–92%, with 12 dp padding.
- Speaker label: 12 sp semibold, optional accent.
- Dialogue: 16–18 sp, maximum 3 lines at reference width.
- Optional portrait: 44 × 44 dp if an approved portrait asset exists.
- Advance prompt: 11 sp, bottom-right.
- Speaker changes animate in 120–180 ms; no forced typewriter effect unless skippable.

### 4.10 Mission briefing
- Full-bleed region artwork.
- Header with act/mission identifier.
- Objective card: 2–3 bullets maximum, each 14 sp.
- Optional intel/faction/boss panel from approved data.
- Start action 56 dp.
- Back action 48 dp.
- Show estimated mission length only if reliable and useful.

### 4.11 Mission results
- Header: outcome and mission title.
- Main reward/progression panel: 160–220 dp depending on content.
- Show completed objectives, unlocked content and next action.
- Use distinct success/failure states.
- Continue button 56 dp.
- Replay/return options only where approved.
- Never use manipulative reward animations or obscure the result.

### 4.12 Codex / archive / records
Optional additive system, only if compatible with canon:
- Search field 48 dp high.
- Category tabs 42 dp.
- Entry list rows 76 dp.
- Detail page with artwork, title, body, unlock status and source.
- Locked entries show a neutral silhouette or blurred abstract pattern, not invented lore.
- All text localization-ready.

### 4.13 Loading / transition
- Full-screen art crop from the destination region.
- Loading text: one useful gameplay hint, 13 sp.
- Progress bar: 220 × 4 dp.
- Avoid false progress; use indeterminate animation until measurable progress exists.
- Preload only necessary next-scene assets.
- If loading exceeds threshold, show a useful status rather than freezing.

### 4.14 Error / recovery
- Clear title, concise explanation and safe next action.
- Error panel width 312 dp max.
- Primary action: retry or continue safely.
- Secondary: return to menu.
- Technical details only in expandable diagnostics.
- Never expose file paths, tokens or private system information to players.

## 5. Motion language

- Micro-interaction: 80–140 ms.
- Panel entrance: 180–240 ms.
- Major transition: 280–420 ms.
- Focus/selection: 100–160 ms.
- Reward reveal: 300–600 ms, skippable.
- Easing: quick ease-out for input response, smooth ease-in-out for screen transitions.
- Reduced-motion mode removes parallax, large scale changes and repeated ambient pulses.
- No rapid high-contrast flashing.

## 6. UI audio

Each key action gets a short authored sound family:
- Focus / hover.
- Confirm.
- Back.
- Disabled.
- Warning.
- Error.
- Mission start.
- Mission complete.
- Critical gameplay alert.

Avoid harsh high-frequency clicks. UI sound volume must respect the UI/SFX setting.

## 7. Accessibility and localization

- Full keyboard/controller/touch navigation according to supported platforms.
- Visible focus state.
- Screen-reader labels for menus and buttons where platform supports it.
- Adjustable subtitle size and background.
- Color-safe indicators and patterns.
- Reduced motion and camera shake options.
- String externalization; no text baked into buttons or textures.
- Layout expansion for longer translations.
- Support Unicode and text shaping for target languages.

## 8. UI asset production checklist

Final UI must include:
- Logo and emblem in vector + transparent raster exports.
- Panel textures and 9-slice surfaces.
- Primary/secondary/destructive button states.
- Custom icon family with light/dark/disabled variants.
- HUD frame pieces and status bars.
- Mission card artwork and region thumbnails.
- Typography files with licence records.
- Loading/transition artwork.
- Dialogue and subtitle panels.
- Input glyphs for each supported control type.
- UI sound pack.
- Motion/transition definitions.

**No final screen may consist solely of circles, plain rectangles, default browser controls, emoji or generic CSS gradients.** CSS/vector shapes may support layout, but the finished interface must use authored visual assets, material treatments, custom iconography and carefully composed typography.
