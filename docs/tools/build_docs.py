#!/usr/bin/env python3
"""Builds the project documents (HTML, then PDF through a headless Chromium browser).

Usage:  python3 docs/tools/build_docs.py
Output: docs/build/*.html and docs/*.pdf
"""

import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
DOCS = os.path.dirname(HERE)
sys.path.insert(0, HERE)

import a01_content  # noqa: E402
import a02_content  # noqa: E402

CSS = """
@page { size: A4; margin: 16mm 15mm 16mm 15mm; }
* { box-sizing: border-box; }
body { font-family: Helvetica, Arial, sans-serif; font-size: 10.2pt; line-height: 1.42; color: #1d2a1b; margin: 0; }
h1 { font-size: 40pt; margin: 0; color: #2E5A27; letter-spacing: -1px; }
h2 { font-size: 15pt; color: #2E5A27; border-bottom: 2px solid #2E5A27; padding-bottom: 3px; margin: 22px 0 10px; break-after: avoid; }
h3 { font-size: 11.5pt; margin: 16px 0 6px; break-after: avoid; }
p { margin: 6px 0; } ul, ol { margin: 6px 0; padding-left: 20px; } li { margin: 2px 0; }
code { font-family: 'DejaVu Sans Mono', monospace; font-size: 8.8pt; background: #eef2ea; padding: 0 3px; border-radius: 3px; }
pre { font-family: 'DejaVu Sans Mono', monospace; font-size: 8pt; background: #f1f4ee; border: 1px solid #cfd8c9; border-radius: 6px; padding: 8px 10px; white-space: pre-wrap; break-inside: avoid; }
table { width: 100%; border-collapse: collapse; margin: 8px 0 10px; font-size: 8.9pt; table-layout: fixed; }
th { background: #2E5A27; color: white; text-align: left; padding: 5px 6px; font-weight: 600; }
td { border: 1px solid #cfd8c9; padding: 4px 6px; vertical-align: top; overflow-wrap: anywhere; }
tr { break-inside: avoid; } tbody tr:nth-child(even) td { background: #f7f9f5; }
.cover { height: 250mm; display: flex; flex-direction: column; justify-content: center; break-after: page; }
.kicker { text-transform: uppercase; letter-spacing: 1.5px; font-size: 9.5pt; color: #5d6b5a; }
.subtitle { font-size: 16pt; margin: 4px 0 0; } .subtitle2 { font-size: 12.5pt; color: #5d6b5a; margin: 2px 0 28px; }
table.meta { width: 70%; font-size: 10pt; } table.meta td { border: none; border-bottom: 1px solid #cfd8c9; padding: 6px 4px; background: none !important; }
table.meta td:first-child { color: #5d6b5a; width: 28%; }
.note { margin-top: 26px; font-size: 9pt; background: #f1f4ee; border-left: 4px solid #2E5A27; padding: 8px 12px; }
.small { font-size: 8.9pt; color: #44523f; } .caption { font-size: 8.6pt; color: #5d6b5a; text-align: center; margin: 2px 0 12px; }
.persona, .story, .formula { background: #f1f4ee; border: 1px solid #cfd8c9; border-radius: 8px; padding: 8px 12px; margin: 8px 0; break-inside: avoid; }
.formula { font-family: 'DejaVu Sans Mono', monospace; font-size: 9pt; line-height: 1.7; }
.tag { display: inline-block; padding: 0 6px; border-radius: 9px; font-size: 8pt; font-weight: 700; color: white; }
.must { background: #2E5A27; } .should { background: #9A5B00; } .could { background: #6b7a67; }
.ok { color: #2E5A27; font-weight: 700; } .ko { color: #C62828; font-weight: 700; } .part { color: #9A5B00; font-weight: 700; }
svg { display: block; margin: 8px auto 2px; break-inside: avoid; }
.shots { display: flex; gap: 10px; justify-content: space-between; margin: 10px 0; break-inside: avoid; }
figure { margin: 0; text-align: center; } figure img { border: 1px solid #cfd8c9; border-radius: 10px; }
figcaption { font-size: 8.4pt; color: #5d6b5a; margin-top: 3px; }
"""

BROWSERS = ["brave-browser", "chromium", "chromium-browser", "google-chrome", "vivaldi"]


def render(name, title, body):
    build = os.path.join(DOCS, "build")
    os.makedirs(build, exist_ok=True)
    html_path = os.path.join(build, name + ".html")
    with open(html_path, "w", encoding="utf-8") as f:
        f.write(f"<!DOCTYPE html><html lang='en'><head><meta charset='utf-8'><title>{title}</title>"
                f"<style>{CSS}</style></head><body>{body}</body></html>")
    browser = next((b for b in BROWSERS if shutil.which(b)), None)
    if not browser:
        print(f"{html_path} written (no Chromium-based browser found: open it and print to PDF)")
        return
    pdf_path = os.path.join(DOCS, name + ".pdf")
    subprocess.run([browser, "--headless", "--disable-gpu", "--no-pdf-header-footer",
                    f"--print-to-pdf={pdf_path}", "file://" + html_path],
                   check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print(pdf_path)


if __name__ == "__main__":
    render("A01-Specification", a01_content.TITLE, a01_content.build())
    render("A02-Implementation-Report", a02_content.TITLE, a02_content.build())
