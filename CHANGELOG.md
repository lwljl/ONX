# Changelog

All notable changes to ONX Frost Glass are documented here.

## 1.0.15 - 2026-12-11

- Centered the minimize, maximize, and close SVGs inside the 26px window-control buttons; all three were left-aligned by 6px.
- Hid the repeated Settings popout title text and reserved a 30px window-control band, so the three window buttons no longer cover the search field or settings cards. The duplicate popout modal close is hidden; the window close button remains the close affordance.
- Fixed the popout window buttons inheriting 16px horizontal padding, which collapsed their 14px SVGs to zero width. All three buttons are now 26px and fit inside the 86px capsule.
- Gave the Settings popout a 16px rounded surface flush with the window frame, replacing the inset card gutter.

## 1.0.14 - 2026-12-10

- Let the Community theme browser search use up to 640px on wide modals instead of the upstream 500px cap.
- Made bold text neutral and softened body text to #cedaea (about 12.8:1), leaving the frost blue for links, inline code, and interaction; removed negative heading tracking for CJK.
- Added a prefers-reduced-transparency fallback: frame surfaces, menus, prompts, settings, and the status bar switch to solid unblurred surfaces.

## 1.0.13 - 2026-12-10

- Unified the desktop Settings and Community search fields at one 12px radius (Settings was 14px) and replaced the hard 3px focus halo with a soft glow behind the single border.
- Hid the command palette clear button while the input is empty, and made it a dimmed ghost that reaches full opacity on hover when there is text to clear.
- Added a README recommended-font section for 霞鹜文楷等宽 (LXGW WenKai Mono), which is used in the preview screenshot but is not bundled with the theme.
- Localized the ONX Motion plugin description for the Chinese settings UI.

## 1.0.12 - 2026-12-09

- Let the 3px heading accent bar span wrapped H1-H6 blocks in reading view and live preview; wrapped lines keep the 9px heading indent.
- Tightened sidebar tab strips with six or more tabs so the active tab is no longer clipped by the window-control reserve; five tabs keep the original 32px rhythm.
- Rebalanced the glass material into three tiers: reading surfaces stay opaque; frame surfaces use 0.74-0.76 tint with no backdrop blur; menus, command palette, and settings keep 0.90-0.94 tint with a 24px blur.
- Removed the status bar backdrop blur and strengthened the frame hairlines/sheen at the lower tint. The ribbon remains a transparent ambient rail.
- Frame faint text stays at WCAG AA (5.34:1 at the brightest ambient); body text remains at 15.58:1.

## 1.0.11 - 2026-12-06

- Reduced desktop Settings and Community search fields from 48px to a compact 36px control height, with tighter surrounding padding and icon alignment.
- Kept the larger mobile touch target and the single high-confidence focus ring introduced in 1.0.10.

## 1.0.10 - 2026-12-06

- Removed the inner input outline that produced two concentric blue borders when a Settings or Community search field received focus.
- Kept one high-contrast frost-blue focus ring on the search surface, including mouse and keyboard focus.
- Restored a persistent, clearly bounded close button in Settings and Community dialogs with a larger hit target and a dedicated keyboard focus ring.
- Restored Obsidian's native close icon and retained a local glyph fallback for builds that do not provide an SVG.

## 1.0.9 - 2026-12-05

- Removed the extra workspace-wide outline that appeared as a second disconnected line around the ribbon, center editor, and right sidebar.
- Kept each glass panel on its own single frost-blue hairline and ambient shadow so the gutters remain clean without losing panel boundaries.
- Verified the single-boundary layout at 1920, 1320, 1024, and 860 pixel widths with no horizontal overflow.
- Refreshed the README preview from the isolated test vault to show the corrected panel seams.

## 1.0.8 - 2026-12-05

- Unified the Settings and Community themes dialogs on the same cold frost-blue surface, border, and shadow system.
- Restored a visible 30×30 Settings close button with a dedicated keyboard focus ring and native click behavior.
- Kept the Settings search field at 48px with clear icon, text, and focus spacing.
- Fixed narrow-window dropdown and settings action-button overflow, and restored the compact language-picker control without clipping.
- Made Community theme cards responsive from four columns down to one without horizontal cropping.
- Added a safe inset active-tab edge that remains inside the 32px tab tile and cannot protrude into adjacent chrome.
- Removed the remaining warm UI fallbacks and added a final visual parity layer for settings, community cards, and active tabs.
- Refreshed the README preview from an isolated demo vault so no personal folders or private paths are exposed.

## 1.0.7 - 2026-12-04

- Restored the two active-tab decoration rules that were accidentally omitted from the Border 1.13.9 base, bringing the upstream selector baseline back to complete coverage.
- Added the previously missing ONX Motion companion plugin source, manifest, and styles to the repository.
- Replaced ONX Motion's warm highlight palette with the frost-blue system used by the theme.
- Fixed the plugin's tab-origin and tab-target selectors so the moving overlay does not sit on top of a duplicate active surface.
- Preserved reduced-motion behavior and added window-resize cleanup for interrupted or out-of-bounds animations.
- Added theme-only, companion-plugin, and complete-product build artifacts, plus an optional one-click companion plugin installation path.
- Clarified the separation between `theme.css` and the optional executable plugin in the installation documentation.

## 1.0.6 - 2026-11-29

- Fixed the left, center, and right active tabs appearing to protrude past the 40px workspace headers.
- Locked the main tab strip and sidebar toggles to a shared 40px control rhythm with 32px tab tiles.
- Replaced the remaining warm active-tab and menu highlights with the frost-blue surface system.
- Made the editor-to-sidebar gaps symmetrical when the outline pane is open or closed.
- Removed the doubled inset around the file tree and restored a calm 6px content rhythm in narrow windows.

## 1.0.5 - 2026-11-29

- Added a Windows installer helper that builds the theme, activates it when Obsidian is closed, and creates direct-to-vault desktop and Start menu shortcuts.
- Added an ONX launcher icon and documented why the pre-vault Obsidian chooser cannot be styled by a community theme.
- Restored the settings popout close button in Obsidian 1.15 while keeping its native click and keyboard behavior.

## 1.0.4 - 2026-11-29

- Restored the missing frost-blue hairline between the left sidebar tabs and file explorer.
- Kept the divider at one precise pixel so it clarifies the hierarchy without boxing in the glass surface.
- Replaced the low-resolution README preview with a current 1920×1032 interface screenshot.

## 1.0.3 - 2026-11-29

- Turned the left ribbon into a quiet navigation rail instead of a long glass panel nested inside the sidebar.
- Restored the file explorer as one complete rounded glass surface.
- Increased ribbon icon spacing and separated the sidebar toggle from the action stack.
- Kept the rail equally clean when the left sidebar is collapsed.

## 1.0.2 - 2026-11-29

- Removed the overlap between the primary sidebar toggle and the first ribbon action in Obsidian 1.15.
- Aligned the editor and right sidebar bottoms with the ribbon and left sidebar.
- Removed the doubled right-sidebar rim and kept one consistent glass hairline.

## 1.0.1 - 2026-11-29

- Removed the remaining warm Border fallback from blockquotes.
- Unified blockquote surfaces and markers with the frost-blue accent system.
- Rebuilt the Community Themes screenshot so the preview content is no longer clipped.
- Joined the left ribbon and sidebar into one aligned glass surface, removing the stray notch and the mismatched color band in current Obsidian versions.

## 1.0.0 - 2026-11-29

- Prepared the first standalone ONX Frost Glass theme package for release.
- Merged the former CSS snippet into the installable `theme.css`.
- Added a 48px settings search field with clearer icon and text spacing.
- Normalized the interface accent palette to a cold frost-blue system.
- Unified the command palette, settings, tabs, and status bar on the same cold glass surface system.
- Removed runtime dependencies on vault files, third-party plugins, or a separate snippet.
- Added reproducible builds, local installation support, and tag-driven GitHub releases.
