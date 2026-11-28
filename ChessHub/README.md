# ChessHub V1 — Study Edition

A Roblox GUI for manually entered chess study positions and completed-game review, backed by a local Stockfish process. This is independent of Rhythm.lua.

## Windows setup
1. Install Python 3 and download/extract Stockfish from https://stockfishchess.org/download/.
2. Save stockfish_bridge.py from this folder to your PC.
3. In PowerShell, run:
   ```powershell
   py -m pip install python-chess
   py stockfish_bridge.py --stockfish "C:\path\to\stockfish.exe"
   ```
   Replace the path with the actual executable. Leave the PowerShell window open.
4. Run ChessHub.lua in an authorized private test environment. Use Diagnostics > Check companion. The Roblox host must support HTTP requests to localhost; this is not guaranteed.
5. Paste a FEN or completed game PGN in Position and choose Analyse. Right Shift toggles the panel.

## Features
MultiPV (1–5 choices), evaluations, principal variations, rule-based descriptions, simple tactical warnings, hypothetical opponent move, preferred response, material counts, basic opening identification from move history, last-move evaluation-loss estimate, seven study levels, configurable menu key, and hover tips.

Study levels control search depth and explanation detail, not calibrated playing Elo. The engine time limit can stop searches before their requested depth. Threat analysis is heuristic, not exhaustive. Opening detection covers only a small set of openings. Completed PGNs ending in checkmate or other terminal positions do not have candidate moves. The service listens only on 127.0.0.1; it does not read the screen or automate play. Do not use engine advice in matches where outside assistance is prohibited.

V1 does not include automatic RoChess board capture, a full opening database, a separate playing bot, or a complete move-by-move game review. Runtime compatibility with Chimera and its localhost HTTP support have not been verified.
