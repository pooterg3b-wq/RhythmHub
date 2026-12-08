# Lawyer Up — V0.1 Experimental

A standalone Roblox client-side assistant prototype for the **Lawyer Up** experience.

## Install

Paste the contents of [Loader.lua](./Loader.lua) into Chimera. It checks the HTTP download, `loadstring` availability, compilation, and script startup, and reports the failing stage instead of producing an unexplained nil-call error.

The loader downloads the current script from:

```text
https://raw.githubusercontent.com/pooterg3b-wq/RhythmHub/main/LawyerUp/LawyerUp.lua
```

## V0.1 features

- Dark charcoal and cyan draggable GUI.
- Dashboard, Case Reader, and Settings tabs.
- Reads visible `TextLabel`, `TextButton`, and `TextBox` text under the local player's `PlayerGui`.
- Tries to identify A–F answer choices in common Roblox GUI layouts.
- Uses a lightweight keyword/context heuristic to rank detected choices.
- Shows a best-answer pointer when a target UI object can be located.
- Automatic scanning every two seconds (can be disabled).
- Auto Answer toggle is **OFF by default**.
- Auto Answer only attempts to activate a detected `GuiButton` when the heuristic score and score margin pass a threshold.

## Known limitations

- This is an experimental heuristic, not a language model or guaranteed legal-reasoning engine. The displayed percentage is a heuristic match indicator, not a calibrated probability.
- It reads Roblox text objects in `PlayerGui`; it does not OCR text baked into images, textures, or rendered video.
- The game may use a custom layout that the current choice detector does not recognize.
- Automatic selection requires a detected clickable `GuiButton`. If the experience uses a different interaction mechanism, Auto Answer will not select anything.
- Chimera compatibility and live-game behavior have not yet been verified. Test with Auto Answer disabled first.

## Controls

- **Right Shift** — show/hide the panel.
- **Scan Current Case** — manually run a scan.
- **Automatic scanning** — ON by default; scans every two seconds.
- **Best-answer pointer** — ON by default.
- **Auto Answer** — OFF by default.

## Version history

### V0.1
- Initial standalone interface, visible-UI text scanner, heuristic answer ranking, pointer, and guarded optional button activation.
