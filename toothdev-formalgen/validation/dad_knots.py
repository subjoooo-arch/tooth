"""Parse a humppa .dad file and count enamel knots (connected clusters of knot cells).

Returns knots as a list of dicts with centroid (x, y, z) and cell count.
Convention (ToothMaker GUI, right lower tooth): +x posterior, +y lingual.
"""
import re, sys


def parse(path):
    L = open(path).read().splitlines()
    pat = re.compile(r"^\s*(\d+)\s+(\d+)\s*$")
    # neighbours section: first "timestep numCells" line after the parameter header
    i = next(k for k, s in enumerate(L) if k > 3 and pat.match(s)
             and int(pat.match(s).group(1)) > 100)
    ts, n = map(int, L[i].split()); i += 1
    nb = []
    for _ in range(n):
        cnt = int(L[i]); ids = list(map(int, L[i + 1].split()))[:cnt]; i += 2
        nb.append(ids)
    # margins
    i += 1
    for _ in range(n):
        k = int(L[i].split()[0]); i += 1 + k
    # knots
    i += 1
    kc = int(L[i]); i += 1
    knot = set(int(L[i + j]) - 1 for j in range(kc)); i += kc
    # morphology
    i += 1
    pos = [tuple(map(float, L[i + j].split())) for j in range(n)]
    return n, nb, knot, pos


def clusters(path):
    n, nb, knot, pos = parse(path)
    seen, out = set(), []
    for c in sorted(knot):
        if c in seen:
            continue
        stack, comp = [c], []
        seen.add(c)
        while stack:
            u = stack.pop(); comp.append(u)
            for v in nb[u]:
                v -= 1
                if v < n and v in knot and v not in seen:
                    seen.add(v); stack.append(v)
        cx = sum(pos[u][0] for u in comp) / len(comp)
        cy = sum(pos[u][1] for u in comp) / len(comp)
        cz = sum(pos[u][2] for u in comp) / len(comp)
        out.append({"x": cx, "y": cy, "z": cz, "cells": len(comp)})
    return n, out


if __name__ == "__main__":
    n, ks = clusters(sys.argv[1])
    print(f"cells={n} knots={len(ks)}")
    for k in ks:
        print(f"  x={k['x']:+.2f} y={k['y']:+.2f} z={k['z']:+.2f} cells={k['cells']}")


def territories(path):
    """Cusp size proxy: number of cells whose nearest knot (in the occlusal x–y plane) is that knot."""
    n, nb, knot, pos = parse(path)
    _, ks = clusters(path)
    sizes = [0] * len(ks)
    for i in range(n):
        j = min(range(len(ks)), key=lambda a: (pos[i][0] - ks[a]["x"]) ** 2 + (pos[i][1] - ks[a]["y"]) ** 2)
        sizes[j] += 1
    for k, s in zip(ks, sizes):
        k["area"] = s
    return n, ks
