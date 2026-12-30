"""Screen-region case reader. Run with Python 3.10+ and Pillow."""
import ctypes
import io
import json
import os
from pathlib import Path
import re
import shutil
import string
import subprocess
import sys
import threading
import tkinter as tk
from tkinter import ttk
import urllib.error
import urllib.request

from PIL import Image, ImageGrab, ImageOps, ImageTk


def capture():
    return ImageGrab.grab(all_screens=True) if sys.platform == "win32" else ImageGrab.grab()


def tesseract_path():
    binary = shutil.which("tesseract")
    if binary:
        return binary
    for folder in ("ProgramFiles", "LOCALAPPDATA"):
        directory = os.environ.get(folder)
        if directory:
            candidate = Path(directory) / "Tesseract-OCR" / "tesseract.exe"
            if candidate.is_file():
                return str(candidate)
    raise ValueError("Install Tesseract OCR with English support, then reopen the reader.")


def read_region(image, box, binary):
    crop = ImageOps.autocontrast(ImageOps.grayscale(image.crop(box)))
    crop = crop.resize((crop.width * 2, crop.height * 2), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    crop.save(buf, format="PNG")
    proc = subprocess.run([binary, "stdin", "stdout", "-l", "eng", "--psm", "6"],
                          input=buf.getvalue(), capture_output=True, timeout=20,
                          creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    if proc.returncode:
        raise ValueError("OCR failed. Check that the English language data is installed.")
    return " ".join(proc.stdout.decode("utf-8").split())


STOP = set("about after also and are ask been before could did does establish first from had has have her him his how its should that the their them there they this was were what when whether which who why with would you your".split())


def words(text):
    return {w.rstrip("s") for w in re.findall(r"[a-z]{3,}", text.lower()) if w not in STOP}


def local_result(prompt, evidence, choices):
    question, facts = words(prompt), words(evidence)
    if "pickup" in question:
        question.update(("collect", "collected", "pickup"))
    scores = {letter: 2 * len(words(text) & question) + len(words(text) & facts)
              for letter, text in choices.items()}
    best = max(scores, key=scores.get)
    if scores[best] == 0 or list(scores.values()).count(scores[best]) > 1:
        return "Local review · No clear wording match."
    return f"Local wording match · {best} — {choices[best]}"


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None


def ask_worker(url, token, prompt, evidence, choices, mode):
    if not url.startswith("https://") or not token:
        raise ValueError("Enter the HTTPS Worker URL and its access token.")
    payload = {"mode": mode, "prompt": prompt, "context": evidence,
               "options": [{"letter": k, "text": v} for k, v in choices.items()]}
    req = urllib.request.Request(url.rstrip("/") + "/analyze", data=json.dumps(payload).encode(),
                                 headers={"Authorization": "Bearer " + token, "Content-Type": "application/json"})
    with urllib.request.build_opener(NoRedirect).open(req, timeout=25) as response:
        body = json.load(response)
    result = body.get("result", {})
    pick = result.get("bestLetter")
    if body.get("ok") is not True or pick not in choices:
        raise ValueError("The Worker returned an unrecognized answer.")
    review = " · manual review" if result.get("needsManualReview", True) else ""
    return f"Gemini{review} · {pick} — {choices[pick]}\n{result.get('rationale', '')}"


def select_regions(root, image, fields, done):
    view = tk.Toplevel(root)
    view.title("Select case text")
    factor = min((root.winfo_screenwidth() - 100) / image.width,
                 (root.winfo_screenheight() - 170) / image.height, 1)
    width, height = int(image.width * factor), int(image.height * factor)
    note = ttk.Label(view, padding=8)
    note.pack()
    canvas = tk.Canvas(view, width=width, height=height, highlightthickness=0, cursor="crosshair")
    canvas.pack()
    preview = ImageTk.PhotoImage(image.resize((width, height), Image.Resampling.LANCZOS))
    canvas.create_image(0, 0, image=preview, anchor="nw")
    canvas.image = preview
    boxes = {}
    start = None
    rect = None

    def instruct():
        note.configure(text=f"Drag around {fields[len(boxes)]}. For answers, select the words beside the letter. Esc cancels.")

    def point(event):
        return max(0, min(width, event.x)), max(0, min(height, event.y))

    def begin(event):
        nonlocal start, rect
        start = point(event)
        rect = canvas.create_rectangle(*start, *start, outline="#008080", width=2)

    def move(event):
        if start is not None:
            canvas.coords(rect, *start, *point(event))

    def finish(event):
        nonlocal start
        if start is None:
            return
        x, y = point(event)
        left, right = sorted((x, start[0]))
        top, bottom = sorted((y, start[1]))
        start = None
        if right-left < 8 or bottom-top < 4:
            canvas.delete(rect)
            return
        boxes[fields[len(boxes)]] = (round(left*image.width/width), round(top*image.height/height),
                                     round(right*image.width/width), round(bottom*image.height/height))
        if len(boxes) == len(fields):
            view.destroy()
            done(boxes)
        else:
            instruct()

    def cancel(*_):
        view.destroy()
        done(None)

    instruct()
    canvas.bind("<ButtonPress-1>", begin)
    canvas.bind("<B1-Motion>", move)
    canvas.bind("<ButtonRelease-1>", finish)
    view.bind("<Escape>", cancel)
    view.protocol("WM_DELETE_WINDOW", cancel)


class Reader:
    def __init__(self, root):
        self.root = root
        self.boxes = {}
        self.size = None
        self.last = None
        self.busy = False
        root.title("Lawyer Up · Screen reader")
        panel = ttk.Frame(root, padding=14)
        panel.pack(fill="both", expand=True)
        bar = ttk.Frame(panel)
        bar.pack(fill="x")
        ttk.Label(bar, text="Choices").pack(side="left")
        self.count = tk.StringVar(value="3")
        ttk.Combobox(bar, textvariable=self.count, values=list(range(2, 9)), width=3,
                     state="readonly").pack(side="left", padx=4)
        ttk.Button(bar, text="Select regions", command=lambda: self.start(True)).pack(side="left")
        ttk.Button(bar, text="Read question", command=lambda: self.start(False)).pack(side="left", padx=4)
        self.status = tk.StringVar(value="Open the case in the game, then select its text regions.")
        ttk.Label(panel, textvariable=self.status, wraplength=485).pack(anchor="w", pady=8)
        self.text = tk.Text(panel, width=62, height=13, wrap="word", state="disabled")
        self.text.pack(fill="both", expand=True)
        remote = ttk.LabelFrame(panel, text="Optional Gemini recommendation", padding=8)
        remote.pack(fill="x", pady=8)
        self.url, self.token = tk.StringVar(), tk.StringVar()
        for i, (name, var) in enumerate((("Worker URL", self.url), ("Access token", self.token))):
            ttk.Label(remote, text=name).grid(row=i, column=0, sticky="w")
            ttk.Entry(remote, textvariable=var, show="*" if i else "").grid(row=i, column=1, sticky="ew")
        remote.columnconfigure(1, weight=1)
        self.mode = tk.StringVar(value="CASE")
        ttk.Combobox(remote, textvariable=self.mode, values=("CASE", "TRIAL"), width=7,
                     state="readonly").grid(row=2, column=0)
        ttk.Button(remote, text="Send displayed text to Gemini", command=self.analyze).grid(row=2, column=1, sticky="e")
        self.result = tk.StringVar()
        ttk.Label(panel, textvariable=self.result, wraplength=490).pack(anchor="w")

    def display(self, value):
        self.text.configure(state="normal")
        self.text.delete("1.0", "end")
        self.text.insert("1.0", value)
        self.text.configure(state="disabled")

    def work(self, fn, done):
        def run():
            try:
                value = fn()
            except Exception as exc:
                self.root.after(0, self.fail, str(exc))
            else:
                self.root.after(0, done, value)
        threading.Thread(target=run, daemon=True).start()

    def fail(self, message):
        self.busy = False
        self.root.deiconify()
        self.status.set(message)

    def start(self, select):
        if self.busy:
            return
        count = int(self.count.get())
        if not select and len(self.boxes) != count + 2:
            self.status.set("Select regions for this number of choices first.")
            return
        self.busy = True
        self.last = None
        self.result.set("")
        self.display("")
        self.root.withdraw()
        self.root.after(650, lambda: self.work(capture, lambda image: self.snapshot(image, count, select)))

    def snapshot(self, image, count, select):
        if select:
            fields = ["case facts and evidence", "question"] + list(string.ascii_uppercase[:count])
            def selected(boxes):
                if not boxes:
                    self.fail("Selection canceled.")
                    return
                self.boxes, self.size = boxes, image.size
                self.read(image)
            select_regions(self.root, image, fields, selected)
        elif image.size != self.size:
            self.fail("Display dimensions changed. Select regions again.")
        else:
            self.read(image)

    def read(self, image):
        self.root.deiconify()
        self.status.set("Reading selected regions…")
        def scan():
            binary = tesseract_path()
            return {name: read_region(image, box, binary) for name, box in self.boxes.items()}
        self.work(scan, self.show)

    def show(self, data):
        self.busy = False
        evidence = data.pop("case facts and evidence")
        prompt = data.pop("question")
        self.display(f"{prompt}\n\n" + "\n".join(f"{k}. {v}" for k,v in data.items()) + "\n\nEvidence\n" + evidence)
        if not prompt or not all(data.values()):
            self.status.set("A question or answer region was empty. Select regions again.")
            return
        self.last = (prompt, evidence, data)
        self.result.set(local_result(*self.last))
        self.status.set("Check the text below. Select regions again if the page layout moved.")

    def analyze(self):
        if self.busy or not self.last:
            return
        args = (self.url.get().strip(), self.token.get().strip(), *self.last, self.mode.get())
        self.busy = True
        self.status.set("Waiting for Gemini…")
        def done(value):
            self.busy = False
            self.result.set(value)
            self.status.set("Recommendation ready.")
        self.work(lambda: ask_worker(*args), done)


if __name__ == "__main__":
    if sys.platform == "win32":
        ctypes.windll.user32.SetProcessDPIAware()
    window = tk.Tk()
    Reader(window)
    window.mainloop()
