# AnimeHub V8 — Online Vision (authorized practice)

V8 retains the existing automatic four-card display, bundled names, open catalog and reference matching. Its new optional vision client reads only image pixels available through Roblox's permitted EditableImage API, resizes the image to at most 384 pixels per side, and sends RGB image data to your private HTTPS relay. The relay encodes PNG and calls the OpenAI Responses API for a character name, anime title, and qualitative certainty. It does not use the filename as the AI input. Low/unknown certainty is not treated as a reliable result.

## One-time setup (no Python or desktop model installation)
1. Create an API project and key at https://platform.openai.com/api-keys. API usage is billed separately from ChatGPT. Set appropriate project limits and billing alerts; alerts are not hard spending caps.
2. Open https://dash.cloudflare.com/ and create a Worker (Workers & Pages). Replace its editor code with vision-worker.js from this folder and deploy it.
3. In the Worker's Settings > Variables and Secrets, add **secret** OPENAI_API_KEY (your OpenAI key) and **secret** ANIMEHUB_TOKEN (your own long random private token, minimum 24 characters). Optionally add VISION_MODEL as a variable; default gpt-5.4-mini.
4. Deploy the Worker with the secrets available. Copy its HTTPS origin, e.g. https://YOUR-WORKER.YOUR-SUBDOMAIN.workers.dev (example, not a live endpoint).
5. Run AnimeHub.lua in an authorized practice environment. Open Settings, enter the Worker origin and private relay token, and select Connect AI vision. The health check verifies relay authentication/configuration, not the provider's billing or model access.
6. Return to Auto. Once connected, each newly visible readable image is sent once per session and the result is cached, including uncertain results. Retry metadata also retries unsuccessful vision results. Disconnect AI stops new requests. The token is session-only and must be entered again after restarting the script. Never enter your OpenAI key into Roblox, commit secrets, or share your relay token. Only connect to a relay you control.

## Limitations
- Online inference is opt-in and requires permitted image pixels and a compatible HTTP transport. Roblox may deny EditableImage access; there is no bypass.
- The relay is not deployed by the GitHub upload. No API key or hosted endpoint is included. Runtime and real provider calls have not been tested.
- Vision results can be wrong; certainty labels are model estimates, not calibrated probabilities. The script does not submit answers.
- Session request limit: 100. Worker throttle: 12 requests per minute per isolate, not a global quota or spending cap. Do not make your token public. Configure provider-side safeguards.
- Four visible clues are processed by the existing single visual worker; network/model latency can exceed a short quiz timer.
- Image pixels are transmitted to your Worker and OpenAI after opting in; no game UI/player information is intentionally sent. The relay sets store:false, which is not a guarantee of zero retention.

## Sources and attribution
- OpenAI vision docs: https://developers.openai.com/api/docs/guides/images-vision
- Cloudflare secrets: https://developers.cloudflare.com/workers/configuration/secrets/
- Anime Offline Database (cedya77/manami-project): https://github.com/cedya77/anime-offline-database — ODbL 1.0 / DbCL 1.0.
- Upstream catalog URL: https://github.com/cedya77/anime-offline-database/releases/download/latest/anime-offline-database-minified.json
- 255 bundled candidate titles and 11 image references; the large catalog is not a confirmed game roster.

Use only in authorized practice/test environments.
