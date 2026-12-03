# AnimeHub V14.3 — AnimeTrace recognition and English names (authorized practice)

## Upgrade
1. Keep Cloudflare Workers and your Gemini API project on their free tiers, with Google billing disabled. The relay cannot verify billing or guarantee that a provider will remain free.
2. In your existing Cloudflare Worker editor, replace all code with vision-worker.js from this directory and deploy. Keep ANIMEHUB_TOKEN and GEMINI_API_KEY as production secrets. The previous Workers AI binding is no longer used; it can remain configured.
3. Run the same AnimeHub.lua loader and connect using your existing HTTPS Worker origin and private ANIMEHUB_TOKEN. The GUI should say V14.3; the health check requires relay protocol 14, revision 1.
4. In an authorized practice environment, choose **Identify cards** for the currently visible portraits. This explicit personal query sends up to four readable crops to AnimeTrace (two simultaneous upstream requests maximum). It never submits answers. New images are not sent automatically.
5. Gemini receives only the returned character and work name pairs in a single text request (up to 12 uncached pairs). Click a portrait to inspect original names and up to three ranked alternatives. The translated names are model estimates; official English names are not guaranteed. If translation fails, the originals stay visible; press Identify cards again to retry missing translations without rerunning successful recognition. Clear current matches only when you want a fresh lookup.

## Recognition and caching
- AnimeTrace is the sole external recognition provider. Uses documented JSON Base64 POST /v1/search and dynamically checks the enabled default recognition model using /v1/model/list. No hard-coded model ID. Low-confidence and multiple detections are marked uncertain. No automatic retries, scraping or hidden data access.
- Gemini 3.5 Flash-Lite only translates names, never receives portraits, and is prompted to preserve the original identities. Translation responses are validated and paired by input index; this cannot guarantee that translations are semantically correct.
- English translations are cached in Worker memory and, where the authorized client host supports local files, in AnimeHub_English_V14.json. No credentials or image data are written to that file. Existing confirmed references in AnimeHub_Confirmed_V12.json are preserved. No model recognition is automatically confirmed.
- User-initiated queries are bounded to 8 portraits per minute per Worker isolate and 100 per client session, with up to 6 translation requests per minute per isolate. These are local safeguards, not provider quota guarantees. Stop on provider rate limits; no quota bypass.
- AnimeTrace requests have a 10-second deadline each, model list a 4-second deadline, Gemini a 6.5-second deadline. Overall latency can be longer; no live provider latency benchmark has been performed.
- API docs: https://ai.animedb.cn/en/api-docs/
- Terms: https://ai.animedb.cn/copyright/ (personal API queries permitted; systematic or large-scale automated access requires written permission).
- Gemini pricing: https://ai.google.dev/gemini-api/docs/pricing (Gemini 3.5 Flash-Lite lists free-tier input and output).
- Source tests cover response parsing, uncertainty, quota errors, and translation ID validation. Neither live authenticated service requests nor client execution have been tested for this release.

Anime Offline Database (cedya77/manami-project), ODbL 1.0 / DbCL 1.0: https://github.com/cedya77/anime-offline-database.

## V14.1 diagnostics and convenience
- Connecting checks upstream model-list reachability separately from Worker authentication. It does not prove a successful image recognition or translation. Error stages and recognition/translation timings appear in the UI; failed recognition no longer reports success. Click a portrait to read its full error. Redirects are reported, not followed. No automatic retries on service limits.
- Existing confirmed and session-cached matches display automatically. Clicking Identify cards before portraits appear arms a single query for the next visible group; clicking again before portraits appear cancels it. Pausing or disconnecting disarms it. New groups are not continuously uploaded, consistent with the service's restriction on systematic automated access.
- Worker syntax and simulated recognition success, empty results, invalid pixels, network failure, redirects, HTTP errors and quota handling were checked. Actual Cloudflare-to-AnimeTrace connectivity, PNG decoding by the upstream provider, and client execution remain unverified.

## V14.2 faster English display and authorized auto mode
- Common titles use exact local Chinese/Japanese aliases. Previously translated titles are reused for different characters, unless learned translations conflict. Latin-script labels can be romanized rather than official English. Only first-ranked missing name pairs (up to four) go to Gemini; alternatives retain their originals. Titles can appear before character translation finishes. 
- Up to 250 recent successful personal queries may be stored locally when file access is available. Saved labels remain unverified and display automatically; clearing the current matches removes their saved records. No image pixels or credentials are saved. Confirmed references remain separate.
- F6 triggers a query without clicking. Automatic new-image queries are off by default and require provider authorization: the optional Worker supports the administrator's authorization flag ANIMETRACE_AUTOMATION_ALLOWED=true only after written authorization where required. It refuses auto requests without that setting; the client reads the permission from /health. The Auto toggle must be explicitly enabled, honors existing relay/session limits, attempts each image key at most once automatically per loaded session, and stops on recognition errors. No hidden-data access or automatic answer submission. Existing V14.1 Workers remain compatible for speed and cached/manual lookups; they do not advertise authorization for automatic requests.
- The live speed and client execution of this update have not been benchmarked. Worker syntax and source consistency checks passed; actual provider authorization and free limits remain external conditions.

## V14.3 hands-free personal test
- Deploy the V14.3 Worker, load the client, connect, and turn Test ON once. Stable visible portraits are recognized automatically without clicking for each group. The test stops at eight submitted images per client session and eight per Worker isolate; neither counter is a durable global quota. Existing rate limits and duplicate suppression remain. Errors stop the test, and F6 is still available. Continuous automated use beyond the bounded test remains authorization-gated. AnimeTrace permits personal API use but restricts systematic/large-scale automation; the test is not an assertion of provider approval.
- Verified Worker syntax and matching protocol source. Actual live runtime is not tested.
