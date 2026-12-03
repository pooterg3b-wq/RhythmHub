# AnimeHub V13 — Visual evidence and lookalike comparison (authorized practice)

## Upgrade from V12.1
1. Keep your Google API project on the Free tier (billing disabled) and Cloudflare Workers on Free. The code cannot verify plan status.
2. Replace the entire code in your existing Cloudflare Worker editor with vision-worker.js from this directory and deploy. Keep ANIMEHUB_TOKEN, GEMINI_API_KEY, and the Workers AI binding named AI.
3. Reload AnimeHub.lua using the existing loader in your authorized practice environment. Confirm V13 in the GUI; connect using the same HTTPS Worker origin and private ANIMEHUB_TOKEN. V13 requires relay protocol 13.
4. Single portraits are analyzed using the new feature-first prompt. Click a portrait for visible evidence and alternative identities in Clues. Confirm and save only independently verified references.
5. For ambiguous practice images, click **Compare cards** when 2–4 portraits are visible. Gemini analyzes the readable images together in one request. A second click after completion opens detailed character names, evidence and alternatives; it does not make another request. If the visible group changes before the result arrives, the old result is ignored. Group review is manual to conserve free usage. Joint results are unverified and do not override confirmed references.

## Recognition improvements
- Long suggested title lists are no longer sent to either model. The existing character/title catalog is retained for local verification and lookup, not as the model's answer list.
- Prompt asks for distinctive visible features, competing identities, and inconsistent details; reports a short evidence summary and up to two alternatives. It requests no private reasoning transcript.
- Gemini single-image mode: low thinking, 512 output-token limit, 8.5-second network deadline. Joint review: medium thinking, 1000 output-token limit, 15-second deadline. Actual latency may increase; stronger recognition is the priority. No benchmark or live model calls were performed for this release.
- Cloudflare independently checks incomplete or uncertain single-image Gemini results. Conflicting supported series results become unknown; when the series agrees but names differ, the name is left blank. A high-confidence complete Gemini result still uses only one model. Confidence remains a model estimate.
- Joint review uses only Gemini's multi-image input and does not call Cloudflare. A Google failure is reported, not silently converted to independent single-image guesses.
- Existing two portrait workers, 384-pixel maximum image side, conservative cross-card voting, and confirmed reference library remain. Confirmed entries retain the V12 storage filename and are not lost by this update. No model guess is automatically saved.
- The structured Worker logs include evidence, alternatives, provider, agreement category, and AI latency. Built-in request logs may contain identifiers; redact before sharing. Images and labels are sent only for authorized practice, and Google may use Free-tier inputs to improve products.

## Limits
No complete game roster or trained anime-specific image retrieval system is included. Joint review is user-initiated, and no claim is made that the model will identify every portrait. API quotas, provider availability, image permissions, and host file storage still apply. Keep both plans free: the relay is not a hard billing cap and contains no paid-provider fallback. No permission bypass, hidden game data access, or answer submission. Session cap 100 requests; per-isolate relay cap 12/minute. Some host calls cannot be forcibly cancelled.

Provider docs: https://ai.google.dev/gemini-api/docs/image-understanding ; https://ai.google.dev/gemini-api/docs/pricing/ ; https://developers.cloudflare.com/workers-ai/platform/pricing/.
Anime Offline Database (cedya77/manami-project), ODbL 1.0 / DbCL 1.0: https://github.com/cedya77/anime-offline-database.
