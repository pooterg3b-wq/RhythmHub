# AnimeHub V12 — Confirmed reference library and evidence-based recognition (authorized practice)

## Upgrade from V11
1. Keep your Google API project on its Free tier (billing disabled) and Cloudflare Workers on Free. Neither plan can be verified by this script.
2. In your existing Cloudflare Worker, replace the entire editor with this folder's vision-worker.js and deploy. Keep the existing ANIMEHUB_TOKEN and GEMINI_API_KEY production secrets and Workers AI binding AI.
3. Reload AnimeHub.lua with the existing loadstring in an authorized practice environment. Confirm V12 in the header and connect with the existing Worker URL and private ANIMEHUB_TOKEN. Health checks configuration, not successful inference.
4. Use Easy hints ON when practicing Easy difficulty. These are plausible popular series, NOT the game's confirmed 57-title roster. Turn hints OFF for other difficulties.
5. Click a visible portrait in Auto to select its exact image key and open Clues. Once the answer has been independently verified, enter the anime title and optional character, then click Confirm & save. Never confirm an AI guess merely because it sounds plausible. Remove an incorrect entry using Clues > Remove.

## Recognition improvements
- Confirmed references are checked first and do not require an AI request. Exact image asset and sprite crop keys distinguish images; a different rendition of the character is not guaranteed to match.
- User-confirmed references persist in AnimeHub_Confirmed_V12.json if the host permits local file storage. Otherwise they remain session-only, as indicated by the UI. No keys, passwords, images or AI guesses are intentionally written to that file.
- Candidate title hints include up to 45 confirmed and/or curated plausible titles. They are optional hints, not a hard allowlist, because the game roster is incomplete. More cast entries and aliases were added for Beastars, Jujutsu Kaisen, Demon Slayer, Kuroko's Basketball and Komi Can't Communicate.
- Distinct visible cards vote on canonical anime titles, with manually confirmed references prioritized. A single model guess stays Unverified. A supported result needs a confirmed image or two supporting cards including at least one uniquely matched known character/title pair, and no equal-support conflict. Supported is not proof of correctness.
- Gemini 3.8 Flash remains primary, with a shorter 5.5-second HTTP deadline and up to 256 output tokens; Cloudflare Gemma 4 remains backup. The shorter deadline and token cap can cause truncated or uncertain output; no actual speed benchmark was run. Existing two-worker processing and 384-pixel maximum input remain.
- The Worker logs provider, candidate/uncertain result and timings. No user-supplied secret, image or request headers are intentionally logged by the structured recognition log. Built-in request logs may contain identifying headers; redact them before sharing.

## Limits
No complete locked roster or external trained anime image classifier is included. Multi-card evidence aggregation is not joint multi-image model inference. No automatic collection from hidden game data, answer submission, or image-permission bypass. Local file persistence depends on the host. The code is not a hard spending cap: keep both services free; quotas and model availability can change. No paid provider fallback. Free-tier Google inputs may be used to improve products. Live runtime, accuracy and latency are not verified by GitHub uploads.

Models and plans: https://ai.google.dev/gemini-api/docs/pricing/ and https://developers.cloudflare.com/workers-ai/platform/pricing/.
Anime Offline Database (cedya77/manami-project), ODbL 1.0 / DbCL 1.0: https://github.com/cedya77/anime-offline-database.
