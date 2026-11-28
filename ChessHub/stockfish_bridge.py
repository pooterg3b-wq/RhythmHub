"""ChessHub local practice/review analysis service.
Start: python stockfish_bridge.py --stockfish "C:\path\stockfish.exe"
Requires python-chess. Only listens on loopback. No screen or game integration.
"""
import argparse
import io
import json
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs
import chess
import chess.engine
import chess.pgn

LEVELS = {
    "Beginner": (10, 2), "Intermediate": (12, 3), "Club": (14, 4),
    "Advanced": (15, 5), "Expert": (16, 6), "Master": (18, 8),
    "Maximum": (20, 10),
}
VALUES = {chess.PAWN: 1, chess.KNIGHT: 3, chess.BISHOP: 3,
          chess.ROOK: 5, chess.QUEEN: 9, chess.KING: 0}
OPENINGS = [
    ("e2e4 c7c5", "Sicilian Defense"), ("e2e4 e7e6", "French Defense"),
    ("e2e4 c7c6", "Caro-Kann Defense"), ("e2e4 e7e5 g1f3 b8c6 f1c4", "Italian Game"),
    ("e2e4 e7e5 g1f3 b8c6 f1b5", "Ruy Lopez"), ("d2d4 d7d5 c2c4", "Queen's Gambit"),
    ("d2d4 g8f6 c2c4 g7g6", "King's Indian / Grunfeld family"),
    ("e2e4 d7d5", "Scandinavian Defense"), ("c2c4", "English Opening"),
]
ENGINE = None
LOCK = threading.Lock()

def material(board, color):
    return sum(v * len(board.pieces(p, color)) for p, v in VALUES.items())

def score_text(score, color):
    s = score.pov(color)
    if s.is_mate():
        return "Mate " + str(s.mate())
    return "%+.2f" % (s.score() / 100)

def score_cp(info, color):
    return info["score"].pov(color).score(mate_score=100000)

def variation(board, pv, length):
    b = board.copy()
    moves = []
    for m in pv[:length]:
        if m not in b.legal_moves:
            break
        moves.append(b.san(m))
        b.push(m)
    return " ".join(moves)

def explain(board, move, pv, level):
    piece = board.piece_at(move.from_square)
    side = board.turn
    reasons = []
    if board.is_check():
        reasons.append("Gets your king out of check.")
    if board.is_castling(move):
        reasons.append("Castles, moving the king toward safety and activating a rook.")
    if board.is_capture(move):
        victim = board.piece_at(move.to_square)
        reasons.append("Captures " + (chess.piece_name(victim.piece_type) if victim else "a pawn en passant") + ".")
    if board.gives_check(move):
        reasons.append("Gives check and forces the opponent to respond.")
    if move.promotion:
        reasons.append("Promotes a pawn to a " + chess.piece_name(move.promotion) + ".")
    if piece and piece.piece_type in (chess.KNIGHT, chess.BISHOP) and chess.square_rank(move.from_square) == (0 if side else 7):
        reasons.append("Develops a minor piece off its starting rank.")
    if move.to_square in (chess.D4, chess.E4, chess.D5, chess.E5):
        reasons.append("Occupies an important central square.")
    b = board.copy()
    b.push(move)
    attacks = []
    for sq in b.attacks(move.to_square):
        p = b.piece_at(sq)
        if p and p.color != side and p.piece_type in (chess.KING, chess.QUEEN, chess.ROOK, chess.BISHOP, chess.KNIGHT):
            attacks.append(chess.piece_name(p.piece_type) + " on " + chess.square_name(sq))
    if len(attacks) >= 2:
        reasons.append("Attacks several enemy pieces: " + ", ".join(attacks[:3]) + ". Check the reply before assuming a winning fork.")
    if not reasons:
        reasons.append("Stockfish prefers this continuation based on its searched position evaluation; no simple tactical motif was identified.")
    if len(pv) > 1 and pv[1] in b.legal_moves:
        reasons.append("Engine reply: " + b.san(pv[1]) + ".")
    return " ".join(reasons[:(2 if level == "Beginner" else 5)])

def parse_position(fen, pgn):
    if pgn.strip():
        game = chess.pgn.read_game(io.StringIO(pgn))
        if not game or game.errors:
            raise ValueError("PGN could not be parsed without errors.")
        b = game.board()
        for m in game.mainline_moves():
            b.push(m)
        return b
    return chess.Board(fen.strip() or chess.STARTING_FEN)

def analyse(fen, pgn, level, count):
    if level not in LEVELS:
        raise ValueError("Unknown study level.")
    b = parse_position(fen, pgn)
    if not b.is_valid():
        raise ValueError("Invalid position: check kings, side to move and castling rights.")
    side = b.turn
    depth, plies = LEVELS[level]
    result = {"fen": b.fen(), "side": "White" if side else "Black",
              "material": material(b, chess.WHITE)-material(b, chess.BLACK),
              "opening": "Unknown / no complete move history", "moves": [], "threats": [],
              "review": "Paste a completed PGN to review its last move."}
    uci = " ".join(m.uci() for m in b.move_stack)
    for prefix, name in sorted(OPENINGS, key=lambda x: len(x[0]), reverse=True):
        if uci == prefix or uci.startswith(prefix + " "):
            result["opening"] = name
            break
    if b.is_game_over():
        result["status"] = "Game over: " + b.result()
    else:
        result["status"] = "Study position"
        infos = ENGINE.analyse(b, chess.engine.Limit(depth=depth, time=2.0), multipv=min(count, b.legal_moves.count()))
        for i in infos:
            pv = i.get("pv", [])
            if not pv:
                continue
            result["moves"].append({"move": b.san(pv[0]), "evaluation": score_text(i["score"], side),
                "line": variation(b, pv, plies), "reason": explain(b, pv[0], pv, level)})
        if infos:
            result["evaluation"] = score_text(infos[0]["score"], chess.WHITE)
            result["depth"] = infos[0].get("depth", 0)
        if b.is_check():
            result["threats"].append("Your king is in check. Candidate moves are legal ways to respond.")
        # A null move is a hypothetical pass, not a legal suggested chess move.
        # It is used only as a study illustration, and is not valid in check.
        elif not b.is_game_over():
            other = b.copy()
            other.push(chess.Move.null())
            if other.is_valid() and not other.is_game_over():
                threat = ENGINE.analyse(other, chess.engine.Limit(depth=min(depth, 12), time=0.6))
                pv = threat.get("pv", [])
                if pv:
                    m = pv[0]
                    result["threats"].append("If the side to move could pass, the opponent's engine choice would be " + other.san(m) + ". " + explain(other, m, pv, level))
                    if threat["score"].pov(other.turn).is_mate() and threat["score"].pov(other.turn).mate() > 0:
                        result["threats"].append("Potential forced mate after a hypothetical pass. Verify against actual legal responses.")
        for sq, piece in b.piece_map().items():
            if piece.color == side and piece.piece_type != chess.KING:
                if b.attackers(not side, sq) and not b.attackers(side, sq):
                    result["threats"].append("Undefended and attacked: " + chess.piece_name(piece.piece_type) + " on " + chess.square_name(sq) + ".")
            if piece.color == side and piece.piece_type != chess.KING and b.is_pinned(side, sq):
                result["threats"].append("Pinned to king: " + chess.piece_name(piece.piece_type) + " on " + chess.square_name(sq) + ".")
        if result["moves"]:
            result["counter"] = result["moves"][0]["move"] + ": " + result["moves"][0]["reason"] + " Compare its line with the alternatives; the hypothetical threat is not guaranteed."
    if b.move_stack:
        prev = b.copy()
        actual = prev.pop()
        if not prev.is_game_over() and not b.is_game_over():
            before = ENGINE.analyse(prev, chess.engine.Limit(depth=min(depth, 13), time=0.8))
            after = ENGINE.analyse(prev, chess.engine.Limit(depth=min(depth, 13), time=0.8), root_moves=[actual])
            loss = max(0, score_cp(before, prev.turn)-score_cp(after, prev.turn))
            result["review"] = "Last move " + prev.san(actual) + ": approximate evaluation loss " + ("mate-score change" if loss > 10000 else "%.2f pawns" % (loss / 100)) + ". Best alternative: " + (prev.san(before["pv"][0]) if before.get("pv") else "unknown") + ". Different search depths may affect the estimate."
    return result

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        try:
            if len(self.path) > 24000:
                raise ValueError("Position input is too long.")
            url = urlparse(self.path)
            if url.path == "/health":
                return self.reply(200, {"ok": True, "engine": ENGINE.id.get("name", "Stockfish")})
            if url.path != "/analyse":
                return self.reply(404, {"error": "Unknown route."})
            q = parse_qs(url.query)
            def get(name, default=""):
                return q.get(name, [default])[0]
            count = max(1, min(5, int(get("count", "3"))))
            if not LOCK.acquire(blocking=False):
                return self.reply(429, {"error": "Engine busy. Try again."})
            try:
                result = analyse(get("fen"), get("pgn"), get("level", "Beginner"), count)
            finally:
                LOCK.release()
            self.reply(200, result)
        except Exception as e:
            self.reply(400, {"error": str(e)})
    def reply(self, status, value):
        data = json.dumps(value).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

def main():
    global ENGINE
    parser = argparse.ArgumentParser()
    parser.add_argument("--stockfish", required=True)
    parser.add_argument("--port", type=int, default=8765)
    args = parser.parse_args()
    ENGINE = chess.engine.SimpleEngine.popen_uci(args.stockfish, timeout=10)
    try:
        if "Threads" in ENGINE.options:
            ENGINE.configure({"Threads": 1})
        server = ThreadingHTTPServer(("127.0.0.1", args.port), Handler)
        print("ChessHub study service at http://127.0.0.1:%d" % args.port, flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
        finally:
            server.server_close()
    finally:
        ENGINE.quit()

if __name__ == "__main__":
    main()
