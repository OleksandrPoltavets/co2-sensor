"""Check printable STLs the way a slicer would, before Bambu Studio sees them:
- non-manifold edges: an edge not shared by exactly two triangles (two parts that only
  touch face to face leave one);
- floating pieces: cut the part into layers, fill each layer on a pixel grid, and report
  every connected piece of a layer that touches nothing in the layer below.
The part must be in print orientation (as the render step writes it), as an ASCII STL.
Usage: python3 enclosure/check-stl.py build/office-body.stl [more.stl ...]
Exit code 1 if any file has a problem. Plain Python, no libraries."""
import collections
import sys

LH = 0.2    # layer height
PX = 0.25   # pixel size


def load(path):
    tris, cur = [], []
    for line in open(path):
        t = line.split()
        if t and t[0] == "vertex":
            cur.append(tuple(float(v) for v in t[1:4]))
            if len(cur) == 3:
                tris.append(cur)
                cur = []
    return tris


def bad_edges(tris):
    e = collections.Counter()
    for a, b, c in tris:
        for u, v in ((a, b), (b, c), (c, a)):
            e[tuple(sorted((tuple(round(x, 4) for x in u), tuple(round(x, 4) for x in v))))] += 1
    return [k for k, n in e.items() if n != 2]


def floating(tris):
    xs = [v[0] for t in tris for v in t]
    ys = [v[1] for t in tris for v in t]
    zs = [v[2] for t in tris for v in t]
    x0, y0, z0, z1 = min(xs), min(ys), min(zs), max(zs)

    def layer(z):
        """Filled pixels of the cut at height z (even-odd fill along each pixel row)."""
        segs = []
        for t in tris:
            pts = []
            for i in range(3):
                a, b = t[i], t[(i + 1) % 3]
                if (a[2] - z) * (b[2] - z) < 0:
                    k = (z - a[2]) / (b[2] - a[2])
                    pts.append((a[0] + k * (b[0] - a[0]), a[1] + k * (b[1] - a[1])))
            if len(pts) == 2:
                segs.append(pts)
        rows = {}
        for (ax, ay), (bx, by) in segs:
            if ay == by:
                continue
            lo, hi = sorted((ay, by))
            j0 = int((lo - y0) / PX + 0.5)
            j1 = int((hi - y0) / PX + 0.5)
            for j in range(j0, j1 + 1):
                yc = y0 + j * PX
                if lo <= yc < hi:
                    rows.setdefault(j, []).append(ax + (yc - ay) * (bx - ax) / (by - ay))
        filled = set()
        for j, cross in rows.items():
            cross.sort()
            for i in range(0, len(cross) - 1, 2):
                for k in range(int((cross[i] - x0) / PX + 0.5), int((cross[i + 1] - x0) / PX + 0.5) + 1):
                    filled.add((k, j))
        return filled

    def pieces(cells):
        left, out = set(cells), []
        while left:
            seed = left.pop()
            comp, todo = [seed], [seed]
            while todo:
                i, j = todo.pop()
                for n in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
                    if n in left:
                        left.remove(n)
                        comp.append(n)
                        todo.append(n)
            out.append(comp)
        return out

    prev = None
    found = 0
    z = z0 + LH / 2
    while z < z1:
        cur = layer(z)
        if prev is not None:
            for comp in pieces(cur):
                if not any(c in prev for c in comp):
                    found += 1
                    ci = sum(c[0] for c in comp) / len(comp)
                    cj = sum(c[1] for c in comp) / len(comp)
                    print(f"  floating: z {z:.2f}, {len(comp)} px, near x {x0 + ci * PX:.1f} y {y0 + cj * PX:.1f}")
        prev = cur
        z += LH
    return found


bad = False
for path in sys.argv[1:]:
    tris = load(path)
    edges = bad_edges(tris)
    print(f"{path}: {len(tris)} triangles, {len(edges)} non-manifold edges")
    for k in edges[:3]:
        print(f"  non-manifold edge: {k}")
    n = floating(tris)
    print(f"{path}: {n} floating pieces")
    bad = bad or bool(edges) or n > 0
sys.exit(1 if bad else 0)
