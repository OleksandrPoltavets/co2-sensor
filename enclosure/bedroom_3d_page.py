"""Put the bedroom box's real shapes into its 3D page (docs/bedroom-sensor-options-3d.html).

Renders the hood, the tray and the roof where they sit in the box, and dumps the
model's part boxes (the boards), the cables' paths and the XIAO carrier's header pins, then writes
them as JSON between the page's MESH-DATA markers. It stops if a header pin's XIAO pin does not
match the firmware (co2/common.yaml, bedroom.yaml).
Run after any change to enclosure/bedroom-compact.scad:  python3 enclosure/bedroom_3d_page.py
Plain Python and openscad. Scratch files go in build/check/3d-page/."""
import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "build", "check", "3d-page")
PAGE = os.path.join(ROOT, "docs", "bedroom-sensor-options-3d.html")
MODEL = os.path.join(ROOT, "enclosure", "bedroom-compact.scad")

# Each mesh: what to call in the model's own coordinates.
MESHES = {
    "hood": "hood();",
    "tray": "tray();",
    "roof": "roof();",
}


def scad(name, body):
    path = os.path.join(OUT, name + ".scad")
    with open(path, "w") as f:
        f.write(f"include <{MODEL}>\n{body}\n")
    return path


def run(args):
    r = subprocess.run(["openscad", "--hardwarnings", "-D", 'part="none"'] + args, capture_output=True, text=True)
    if r.returncode != 0 or "WARNING" in r.stderr or "ERROR" in r.stderr:
        sys.exit(f"openscad failed: {' '.join(args)}\n{r.stderr[-2000:]}")
    return r.stderr


def mesh(name, body):
    stl = os.path.join(OUT, name + ".stl")
    run(["-o", stl, scad(name, body)])
    index, verts, faces, tri = {}, [], [], []
    for line in open(stl):
        t = line.split()
        if t and t[0] == "vertex":
            key = tuple(round(float(v) * 100) for v in t[1:4])   # 0.01 mm
            if key not in index:
                index[key] = len(verts)
                verts.append(key)
            tri.append(index[key])
            if len(tri) == 3:
                if len(set(tri)) == 3:
                    faces.append(tri)
                tri = []
    return {"v": [c for v in verts for c in v], "f": [i for f in faces for i in f]}


def boards():
    echo = os.path.join(OUT, "parts.echo")
    run(["-o", echo, scad("parts", "echo(PARTS = parts());")])
    text = open(echo).read()
    m = re.search(r"ECHO: PARTS = (\[.*\])\s*$", text, re.M)
    if not m:
        sys.exit("no PARTS echo")
    parts = json.loads(m.group(1))
    return [[p[0], [round(c, 2) for c in p[1] + p[2]], p[3], p[4]] for p in parts if p[3] == "board"]


def facts():
    echo = os.path.join(OUT, "facts.echo")
    run(["-o", echo, scad("facts", "echo(FACTS = [W_all, D, H_all, m_all, tip * 100, bb_w]);")])
    m = re.search(r"ECHO: FACTS = (\[.*\])", open(echo).read())
    return [round(x, 2) for x in json.loads(m.group(1))]


# XIAO ESP32-C6: board pin -> GPIO (Seeed's pinout).
XIAO_GPIO = {"D1": "GPIO1", "D2": "GPIO2", "D4": "GPIO22", "D5": "GPIO23"}
# Where the firmware sets each signal's GPIO: file, regex.
FIRMWARE = {
    "SDA": ("co2/common.yaml", r"^\s*sda:\s*(GPIO\d+)"),
    "SCL": ("co2/common.yaml", r"^\s*scl:\s*(GPIO\d+)"),
    "A": ("bedroom.yaml", r"id: page_button\n(?:.*\n)*?.*number:\s*(GPIO\d+)"),
    "B": ("bedroom.yaml", r"id: screen_button\n(?:.*\n)*?.*number:\s*(GPIO\d+)"),
}


def wiring():
    echo = os.path.join(OUT, "wiring.echo")
    run(["-o", echo, scad("wiring", "echo(WIRING = [header, xiao_pin, [for (c = cable) [c[0], c[1], concat(c[2], c[3]), c[4]]]]);")])
    m = re.search(r"ECHO: WIRING = (\[.*\])", open(echo).read())
    header, xiao_pin, cables = json.loads(m.group(1))
    pins = dict(xiao_pin)
    for sig, (f, rx) in FIRMWARE.items():
        g = re.search(rx, open(os.path.join(ROOT, f)).read(), re.M)
        if not g or XIAO_GPIO[pins[sig]] != g.group(1):
            sys.exit(f"{sig}: the model says XIAO {pins[sig]} ({XIAO_GPIO[pins[sig]]}), {f} says {g and g.group(1)}")
    r2 = lambda pts: [[round(c, 2) for c in q] for q in pts]
    return {"header": [h + [pins[h[2]]] for h in header],
            "cables": [[n, r2(tray), r2(hood), wire] for n, tray, hood, wire in cables]}


def main():
    os.makedirs(OUT, exist_ok=True)
    data = {"meshes": {n: mesh(n, b) for n, b in MESHES.items()}, "boards": boards(), "facts": facts(), "wiring": wiring()}
    blob = json.dumps(data, separators=(",", ":"))
    page = open(PAGE).read()
    a, b = "<script type=\"application/json\" id=\"mesh-data\">", "</script><!-- /MESH-DATA -->"
    i, j = page.index(a) + len(a), page.index(b)
    with open(PAGE, "w") as f:
        f.write(page[:i] + blob + page[j:])
    print(f"{PAGE}: {len(blob) // 1024} KB of mesh data; facts {data['facts']}")


main()
