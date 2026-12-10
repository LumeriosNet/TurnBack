"""Tiny SVG helpers used to draw the diagrams of the project documents.

No third-party dependency: the documents are built with `python3 docs/tools/build_docs.py`.
"""

FONT = "font-family='Helvetica,Arial,sans-serif'"
INK = "#1d2a1b"
GREEN = "#2E5A27"
PALE = "#E8F0E4"
CREAM = "#F5F7F2"
AMBER = "#FFF3CD"
RED = "#FDECEA"


def svg(width, height, body):
    return (
        f"<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 {width} {height}' "
        f"width='100%' style='max-width:{width}px'>"
        "<defs><marker id='arr' viewBox='0 0 10 10' refX='9' refY='5' markerWidth='7' "
        "markerHeight='7' orient='auto-start-reverse'><path d='M0,0 L10,5 L0,10 z' "
        f"fill='{INK}'/></marker></defs>{body}</svg>"
    )


def text(x, y, s, size=12, anchor="middle", weight="normal", fill=INK):
    lines = s.split("\n")
    out = []
    y0 = y - (len(lines) - 1) * size * 0.6
    for i, line in enumerate(lines):
        out.append(
            f"<text x='{x}' y='{y0 + i * size * 1.2}' {FONT} font-size='{size}' "
            f"text-anchor='{anchor}' font-weight='{weight}' fill='{fill}' "
            f"dominant-baseline='middle'>{line}</text>"
        )
    return "".join(out)


def box(x, y, w, h, label, fill=PALE, size=12, weight="normal", rx=8, stroke=GREEN):
    return (
        f"<rect x='{x}' y='{y}' width='{w}' height='{h}' rx='{rx}' fill='{fill}' "
        f"stroke='{stroke}' stroke-width='1.3'/>" + text(x + w / 2, y + h / 2, label, size, weight=weight)
    )


def ellipse(cx, cy, rx, ry, label, size=11):
    return (
        f"<ellipse cx='{cx}' cy='{cy}' rx='{rx}' ry='{ry}' fill='white' stroke='{GREEN}' "
        f"stroke-width='1.3'/>" + text(cx, cy, label, size)
    )


def line(x1, y1, x2, y2, arrow=True, dash=False, label=None, size=10, dy=-7):
    d = " stroke-dasharray='5 4'" if dash else ""
    m = " marker-end='url(#arr)'" if arrow else ""
    out = f"<line x1='{x1}' y1='{y1}' x2='{x2}' y2='{y2}' stroke='{INK}' stroke-width='1.2'{d}{m}/>"
    if label:
        out += text((x1 + x2) / 2, (y1 + y2) / 2 + dy, label, size)
    return out


def actor(x, y, label):
    return (
        f"<circle cx='{x}' cy='{y}' r='9' fill='white' stroke='{INK}' stroke-width='1.3'/>"
        f"<line x1='{x}' y1='{y + 9}' x2='{x}' y2='{y + 34}' stroke='{INK}' stroke-width='1.3'/>"
        f"<line x1='{x - 14}' y1='{y + 18}' x2='{x + 14}' y2='{y + 18}' stroke='{INK}' stroke-width='1.3'/>"
        f"<line x1='{x}' y1='{y + 34}' x2='{x - 11}' y2='{y + 52}' stroke='{INK}' stroke-width='1.3'/>"
        f"<line x1='{x}' y1='{y + 34}' x2='{x + 11}' y2='{y + 52}' stroke='{INK}' stroke-width='1.3'/>"
        + text(x, y + 68, label, 11, weight="bold")
    )


def sequence(participants, messages, width=760, col_gap=None):
    """participants: list of names. messages: (from_idx, to_idx, label, dashed) or ('note', label)."""
    n = len(participants)
    gap = col_gap or (width - 120) / (n - 1)
    xs = [60 + i * gap for i in range(n)]
    height = 70 + len(messages) * 34 + 20
    out = []
    for x, name in zip(xs, participants):
        out.append(box(x - 58, 8, 116, 34, name, size=11, weight="bold"))
        out.append(f"<line x1='{x}' y1='42' x2='{x}' y2='{height - 10}' stroke='#8a9a86' stroke-dasharray='4 4'/>")
    y = 72
    for m in messages:
        if m[0] == "note":
            out.append(
                f"<rect x='{xs[0] - 50}' y='{y - 12}' width='{xs[-1] - xs[0] + 100}' height='24' rx='4' "
                f"fill='{AMBER}' stroke='#B26A00'/>" + text((xs[0] + xs[-1]) / 2, y, m[1], 11, weight="bold")
            )
        else:
            a, b, label, dashed = m
            if a == b:
                x = xs[a]
                out.append(
                    f"<path d='M{x},{y - 6} h34 v14 h-30' fill='none' stroke='{INK}' stroke-width='1.2' marker-end='url(#arr)'/>"
                )
                out.append(text(x + 42, y + 1, label, 10, anchor="start"))
            else:
                out.append(line(xs[a], y, xs[b], y, dash=dashed, label=label))
        y += 34
    return svg(width, height, "".join(out))


def table_entity(x, y, w, name, fields):
    h = 26 + 17 * len(fields) + 8
    out = [
        f"<rect x='{x}' y='{y}' width='{w}' height='{h}' rx='6' fill='white' stroke='{GREEN}' stroke-width='1.3'/>",
        f"<rect x='{x}' y='{y}' width='{w}' height='26' rx='6' fill='{GREEN}'/>",
        text(x + w / 2, y + 13, name, 12, weight="bold", fill="white"),
    ]
    for i, f in enumerate(fields):
        out.append(text(x + 10, y + 26 + 13 + 17 * i, f, 10.5, anchor="start"))
    return "".join(out), h
