# AnimeHub V11 — Gemini + Cloudflare vision (authorized practice)

## Upgrade from V10
1. Keep the Gemini API project on the Free tier with billing disabled, and Cloudflare Workers on Free. Free model availability and quotas may change. The software cannot verify billing-plan status.
2. In the existing Cloudflare Worker, keep ANIMEHUB_TOKEN and AI (Workers AI binding). Add GEMINI_API_KEY as a production Secret if not already present. No OpenAI key.
3. Replace the entire Worker editor with vision-worker.js and deploy. Reload AnimeHub.lua in the authorized practice environment using the existing loader.
4. Confirm V11 in the GUI, enter the existing Worker origin and private ANIMEHUB_TOKEN, then connect. Health verifies configuration presence, not a successful upstream inference or plan status. A missing Gemini key falls back to Cloudflare only.
5. Test known images. The card displays the selected provider, model-estimated confidence and response time. Cloudflare Observability structured vision logs contain provider, result, character, anime, geminiMs, cloudflareMs, and overall aiMs when available. Never share credentials or unredacted built-in request headers.

## Changes
- Gemini 3.8 Flash is primary, with structured JSON output and low thinking. Google's published pricing lists a free tier: https://ai.google.dev/gemini-api/docs/pricing/
- Existing Cloudflare Gemma 4 fallback on failed, timed-out, uncertain, or anime-only Gemini output. If both agree on the literal series name, a backup character may complete a Gemini anime-only result. No claim of agreement when both names were not checked. A high/medium Gemini character candidate otherwise returns directly.
- Gemini has a 10-second fetch timeout and short per-isolate cooldown on errors (429: 60 seconds). Fallback can add latency; the Cloudflare binding and underlying client HTTP transport do not have forced cancellation.
- 384-pixel maximum portrait side restored. Two image workers remain. In-session cache and retry remain.
- Known title aliases are normalized and a uniquely matched bundled character conflicting with a known canonical series is flagged. Catalog is incomplete; this does not prove an identification correct.
- Free-tier requests may be used by Google to improve products. Only permitted image pixels are intentionally transmitted; do not submit private or unauthorized artwork. Built-in request logs may contain identifiers.
- No paid-only model or OpenAI endpoint. Free-plan status must be maintained by the account owner; not a hard code-enforced spending guarantee. No provider quota circumvention. If neither provider can supply a result the UI shows uncertainty or an error.

## Limitations
Live model inference and recognition accuracy have not been tested from the GitHub upload. Two-provider fallback is not a dual-model agreement system. Multi-image joint inference, persistent confirmed-match storage, full character database coverage and OpenRouter are not implemented. Session request cap 100; relay throttle 12/minute per isolate, not a global quota. Each fallback can consume an additional AI request. Use only authorized practice/test images; no answer submission or image-permission bypass.

Anime Offline Database (cedya77/manami-project), ODbL 1.0 / DbCL 1.0: https://github.com/cedya77/anime-offline-database.
