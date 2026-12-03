# AnimeHub V5 — Reference Edition

Standalone Luau reference/practice helper. No additional software installations.

- 255 bundled anime candidates, 820 character-name entries.
- Automatically displays up to four visible clue cards.
- Public asset metadata matching, aliases and cross-clue ranking.
- Asynchronously imports a much larger title/synonym catalog, when HTTP and JSON decoding succeed; Settings displays the actual loaded entry count. The upstream catalog reports 38,137 entries in week 36 of 2026. That figure is not a verified game roster or a character image count.
- Six spatial RGB reference signatures derived from the supplied Naruto Shippuden and Pokémon screenshots. Experimental matching requires permitted access through Roblox's EditableImage API, and rejects uncertain comparisons. No permission bypass, visual neural network, or automatic answer submission.
- Lookup, manual clue labeling, independent practice quiz, draggable GUI, minimize/restore/close, configurable key.

## Open catalog attribution

Anime Offline Database, by cedya77 and manami-project:
https://github.com/cedya77/anime-offline-database
https://github.com/manami-project/anime-offline-database

Source catalog loaded at runtime:
https://github.com/cedya77/anime-offline-database/releases/download/latest/anime-offline-database-minified.json

Database ODbL 1.0; contents DbCL 1.0. See the upstream license and attribution requirements:
https://opendatacommons.org/licenses/odbl/1-0/
https://opendatacommons.org/licenses/dbcl/1-0/

## Limitations

Generic metadata may contain no recognizable name. A title catalog is not an image recognition model. The pixel API may deny access to third-party assets, and six screenshot references only cover a few specific images. No complete game question roster is available. Roblox runtime and catalog download compatibility remain untested; the bundled database remains available if the catalog fails. Use for authorized practice/test environments.
