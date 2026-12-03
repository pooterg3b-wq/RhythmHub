# AnimeHub V9 — Cloudflare vision (authorized practice)

The V9 client requires the V9 Cloudflare-only relay. It rejects the earlier OpenAI relay during the health check. No OpenAI API call or paid-provider fallback exists in the V9 worker.

## Update your existing Worker
1. Confirm your Cloudflare Workers plan is **Free**. Cloudflare provides 10,000 Neurons/day; the Paid plan can charge for overages. Do not upgrade to Paid. See https://developers.cloudflare.com/workers-ai/platform/pricing/.
2. Open your existing Worker at https://dash.cloudflare.com/ and go to Edit code. Replace the entire code with vision-worker.js from this folder and deploy.
3. In the Worker overview/Bindings section, add a **Workers AI** binding named exactly **AI**. This is not a text environment variable. Save/deploy the binding to production.
4. Keep the secret ANIMEHUB_TOKEN (at least 24 characters). Remove the obsolete OPENAI_API_KEY and VISION_MODEL variables. Revoke any old exposed API keys.
5. Run AnimeHub.lua in authorized practice. In Settings enter your existing Worker HTTPS origin and your existing ANIMEHUB_TOKEN. Select Connect AI vision. The health check requires provider=cloudflare and version=9; it checks binding presence, not actual model execution.
6. Return to Auto to test readable clue images. Existing per-session cache reduces duplicate requests. On a detected Cloudflare quota/plan error, the client pauses online recognition. Reconnect after quota resets. No automatic paid fallback. Do not share your token.

## Model and limitations
- Model: @cf/google/gemma-4-26b-a4b-it (Cloudflare-hosted, vision-capable, listed as available on Workers Free). https://developers.cloudflare.com/workers-ai/models/gemma-4-26b-a4b-it/
- The binding uses multimodal messages with a PNG data URI; live Cloudflare model response has not been tested. Results can be inaccurate or unavailable.
- Free quota is shared with account AI workloads, resets daily at 00:00 UTC. Only the actual Free plan prevents Workers AI overage charges; code cannot verify the account plan. No hard global spending cap is implemented in code.
- Only permitted EditableImage pixels are transmitted. Pixel permissions and compatible transport are required; no bypass. No answer submission.
- 100 requests/session, relay throttle 12/minute per isolate; not a global quota. Session cache only. Persistent confirmed-image cache and additional providers are not yet implemented.
- GitHub updates do not deploy the existing Worker. You must update code and binding in your dashboard.
- Anime Offline Database (cedya77/manami-project): https://github.com/cedya77/anime-offline-database — ODbL 1.0 / DbCL 1.0. Catalog not a verified game roster.
