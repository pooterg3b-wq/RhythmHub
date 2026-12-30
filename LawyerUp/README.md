# Lawyer Up — V0.4 Gemini AI

Lawyer Up is a Roblox client-side case and trial answer assistant. V0.4 is built from the uploaded V0.2 source and preserves its scanner, option parser, GUI, history, settings, hotkeys, and extension hooks. It adds an optional Gemini reasoning backend through a separate Cloudflare Worker.

## What changed in V0.4

- Uses Gemini directly for case and trial reasoning. AnimeTrace is not used by Lawyer Up.
- Sends the detected prompt, surrounding case text, and all detected answer options to the Worker.
- Asks Gemini to compare every choice against the facts, identify supporting facts, explain weaker alternatives, and flag ambiguity.
- Uses structured JSON output and validates that Gemini's selected letter is one of the detected choices.
- Caches recommendations by prompt, choices, and case context so repeated automatic scans do not repeatedly call the API for the same question.
- Keeps the local heuristic ranking as a fallback when the Worker is not configured or unavailable.
- Auto Answer remains OFF by default. When enabled, it will only act on a Gemini result that clears the configured threshold and is not marked for manual review; heuristic-only results never auto-click.
- The Gemini API key stays in a Cloudflare Worker secret and is never included in the Lua script or GitHub.

## 1. Deploy the Gemini Worker

Create a **new Cloudflare Worker** for Lawyer Up. Do not replace or edit the existing AnimeHub Worker.

Paste the complete contents of [`ai-worker.js`](./ai-worker.js) into the new Worker and deploy it.

In the Worker's **Settings → Variables and Secrets**, add these secrets:

| Name | Type | Value |
|---|---|---|
| `GEMINI_API_KEY` | Secret | Your Google AI Studio Gemini API key |
| `LAWYERUP_TOKEN` | Secret | A separate random token at least 24 characters long |

Optional variable:

| Name | Type | Value |
|---|---|---|
| `GEMINI_MODEL` | Text variable | `gemini-3.8-flash` |

The Worker defaults to `gemini-3.8-flash` when `GEMINI_MODEL` is not set. Use the same Gemini API key you already use for AnimeHub only by adding it separately as a secret on this new Worker. Cloudflare secrets are configured for each Worker; the existing AnimeHub Worker does not expose its secret to Lawyer Up.

The Worker has two authenticated endpoints:

- `GET /health` — checks that the Worker and Gemini secret are configured.
- `POST /analyze` — validates a case payload and asks Gemini to rank the answer choices.

The Worker uses a bounded request body, an 18-second upstream timeout, a per-isolate request limit, Bearer-token authentication, and structured response validation. It does not log the submitted case text or API key.

## 2. Connect the Roblox script

1. Run [`Loader.lua`](./Loader.lua) in Chimera as usual.
2. Open Lawyer Up and select the **Gemini AI** tab.
3. Enter the deployed Worker's base URL, for example `https://your-worker-name.workers.dev`.
4. Enter the value you configured as `LAWYERUP_TOKEN`.
5. Press **TEST GEMINI CONNECTION**. The page shows `CONNECTED` and the configured model when the Worker confirms a Gemini key is configured. Changing the Worker URL clears the session token, so enter the token after setting the URL.

The access token is kept in the script session only. It is not saved to disk or committed to GitHub. The provider's `GEMINI_API_KEY` is never entered into Roblox.

## 3. Usage and safety

The scanner reads visible labels and buttons within a case or trial panel. It skips editable text boxes. Automatic detection recognizes Case or Trial alone or followed by Gui, Panel, Frame, UI, or Screen (case-insensitive). If the game uses a different name or shows multiple matching panels, enter the exact name of the dedicated case container in **Settings → Case panel name**. The scanner waits when it cannot identify a single panel with choices. When a new prompt/context/choice combination is found, the script sends one analysis request to the Worker and then caches that result. Automatic scanning retries temporary failures up to twice for the current question. A rate limit triggers a 60-second wait. The local suggestion remains visible during recovery.

Auto Answer is OFF by default. Turn it on only after checking the recommendations in actual gameplay. Even a high model confidence score is only an estimate, not a guarantee of the game's intended answer. Auto Answer requires Gemini to be enabled, a result with supporting facts that clears manual review, and confidence at or above the selected threshold (85–100%). Turning off AI discards pending results.

The free Gemini API tier has usage and model limits. Google states that content submitted through the free tier may be used to improve its products; avoid sending personal, private, or confidential information. The Lawyer Up payload is intended for the fictional game's scenario text only.

## Testing status

- `ai-worker.js` passes `node --check` and local mocked request tests for health, unauthorized access, input validation, structured request creation, and response parsing.
- The Lua source has been statically inspected, but a Luau runtime and Chimera executor are not available in this environment. The new executor HTTP bridge and live in-game answer recognition still need testing in Chimera.