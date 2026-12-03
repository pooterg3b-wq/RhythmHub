# AnimeHub V10 — Cloudflare vision (authorized practice)

## Upgrade from V9
1. Remain on Cloudflare Workers Free. The daily allowance is 10,000 Neurons; paid Workers plans may charge for overages. See https://developers.cloudflare.com/workers-ai/platform/pricing/.
2. Open your existing Worker in https://dash.cloudflare.com/. In Edit code, replace all code with this folder's vision-worker.js and deploy.
3. Keep the Workers AI binding named AI and the existing ANIMEHUB_TOKEN secret (minimum 24 characters). No OpenAI key or new service is needed.
4. Reload AnimeHub.lua using the existing loader in an authorized practice environment. Verify the header is V10. Connect in Settings using the existing Worker origin and private token. Never share your token.
5. Test a known image and note the returned character, anime, certainty, and timing. In Cloudflare Observability, look for the structured log with stage "vision", result, width, height, encodeMs, aiMs, and finish. For candidate results it includes character and anime. No token, request headers or image body are intentionally logged by this new diagnostic message. Built-in request logs may still contain identifying headers; redact before sharing.

## Changes
- Same Cloudflare-hosted Gemma 4 model, with documented enable_thinking:false, concise prompt, and 100 completion tokens instead of 350. https://developers.cloudflare.com/workers-ai/get-started/workers-wrangler/
- Portrait input reduced to a maximum side of 256 pixels from 384 pixels, reducing the RGB payload by about 56% at the same aspect ratio; smaller images may reduce recognition accuracy.
- Two independent bounded image workers instead of one; per-card queue, reading, encoding, waiting and elapsed-time status. Slow requests are marked after 30 seconds, not silently duplicated. A stuck underlying HTTP call can still occupy its slot until the host returns.
- Diagnostic logs distinguish parsed candidate, uncertainty, unusable output and provider errors. HTTP 200 alone does not establish recognition correctness.
- In-session recognition cache and manual Retry unknowns; no persistent confirmed-match database yet.
- V10 client rejects older relays. No paid provider fallback or extra service. Quota or plan errors pause online requests.

## Limits
- Actual AI accuracy, timing and host compatibility require live testing. Code changes are not benchmark results. The model is unchanged; no speed guarantee.
- Only permitted EditableImage pixels are transmitted. No permission bypass or answer submission.
- 100 requests/session, 12 requests/minute per Worker isolate. Account-wide free quota is enforced by Cloudflare, not by a code-level hard spending cap. Stay on Free.
- GitHub does not deploy the Worker for you. Additional providers, multi-image inference, persistent confirmed-match storage, and forced cancellation of stalled host HTTP requests are not implemented.
- Anime Offline Database (cedya77/manami-project), ODbL 1.0 / DbCL 1.0: https://github.com/cedya77/anime-offline-database. Catalog is not a verified game roster.
