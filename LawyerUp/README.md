# Lawyer Up — V0.3 Experimental

A standalone Roblox client-side assistant prototype for the **Lawyer Up** experience. V0.3 is based on the uploaded V0.2 source and preserves its GUI, history, settings, extension hooks, and existing case-question workflow.

## Install

Paste the contents of [Loader.lua](./Loader.lua) into Chimera. The loader downloads the current script from:

```text
https://raw.githubusercontent.com/pooterg3b-wq/RhythmHub/main/LawyerUp/LawyerUp.lua
```

## V0.3 changes

- Detects trial-style screens using judge/courtroom labels and trial prompt wording.
- Recognizes judge dialogue prompts that end with a colon (for example, "Mid-trial ... You:") rather than a question mark.
- Shows the detected mode as CASE or TRIAL.
- Gives more weight to terms in the active prompt and rarer, case-specific facts.
- Adds cautious trial reasoning for correcting a known-wrong argument rather than defending or concealing it.
- Adds evidence-oriented cues that favor verifiable records and discount speculation.
- Requires a detected prompt, a meaningful lead, and supporting signals before Auto Answer can act.
- Auto Answer remains OFF by default; minimum support and lead defaults are stricter.

## Preserved V0.2 features

- Draggable charcoal/cyan GUI with Dashboard, Case Reader, History, and Settings.
- Ranked answer choices with explanations.
- Answer history, right/wrong marking, and accuracy tally.
- Adjustable scan interval, hotkeys, pointer, Auto Answer confidence and lead.
- Extension hooks.

## Limitations and testing

- This remains a client-side heuristic, not a language model or guaranteed legal-reasoning engine. A displayed support score is not a calibrated probability.
- It reads visible Roblox TextLabel, TextButton, and TextBox objects in PlayerGui. It does not OCR text baked into images, textures, or rendered video.
- A custom game layout may still prevent question or answer detection.
- Automatic selection requires a detected clickable GuiButton and executor support for firesignal.
- Chimera/live-game execution has not been verified in this build. Test with Auto Answer disabled first.

## Controls

- **Right Shift** — show/hide the panel.
- **Home** — scan now.
- **End** — toggle Auto Answer.
- **Auto Answer** — OFF by default.
