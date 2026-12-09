# Lawyer Up screen reader for Windows

This companion reads English text from selected parts of the visible game window. It displays the scanned question, choices and evidence. The local suggestion uses word overlap and can miss the intended answer. The optional Gemini button sends the displayed text to your LawyerUp Worker for a recommendation.

## Set up once

Install Python 3.10 or newer with Tk support and Tesseract OCR with English language data. The standard Windows Python installer includes Tk. Tesseract can be installed from a terminal with the following command.

```powershell
winget install --id UB-Mannheim.TesseractOCR -e
```

Download `reader.py` into a folder, open a terminal in that folder, then run these commands.

```powershell
py -m pip install Pillow
py reader.py
```

## Read a case

1. Open the book in the game and keep both pages visible. Windowed mode lets you switch to the reader.
2. Choose the number of answers and click **Select regions**. The companion hides itself and takes one screenshot.
3. On the frozen screenshot, drag a box around the facts and evidence on the left. Next, box the question on the right. Finally, box each answer's text in A/B/C order, leaving the circled letters outside each box. Press Esc to cancel and start over.
4. Check the recognized text and recommendation. Click **Read question** when the page changes. Use **Select regions** again if the window, prompt or answer rows move.
5. For Gemini, enter your HTTPS LawyerUp Worker URL and its Worker access token, select Case or Trial, then click **Send displayed text to Gemini**. The credentials stay in memory until the companion closes.

Blanks usually mean a crop missed its text. If a word is clipped, select a slightly larger rectangle. Screenshots stay in memory on your computer.
