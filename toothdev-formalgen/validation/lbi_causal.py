"""Causal test: in each fully human-like crown, vary only Lbi or only Bbi (0.8x–1.2x)
and record the protocone/paracone (ML/MB) area ratio and whether the crown keeps
its 4-cusp quadrant layout.
"""
import json, os, sys
from concurrent.futures import ProcessPoolExecutor
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from sweep import run
import initiation_scan, search2

CROWNS = [(1, 281), (2, 1408), (2, 1630), (2, 1741)]
SCALES = [round(0.8 + 0.04 * k, 2) for k in range(11)]


def params(src, seed):
    if src == 1:
        return initiation_scan.params_for(seed)
    p, it, _ = search2.params_for(seed)
    return p, it


def job(a):
    src, seed, name, s = a
    p, it = params(src, seed)
    p[name] *= s
    o = run(p, it)
    lab = search2.label(o["knots"]) if o else None
    return {"seed": seed, "param": name, "scale": s, "n": len(o["knots"]) if o else None,
            "ratio": lab["ML"]["area"] / lab["MB"]["area"] if lab else None}


def main():
    jobs = [(src, seed, name, s) for src, seed in CROWNS for name in ("Lbi", "Bbi") for s in SCALES]
    with ProcessPoolExecutor(2) as ex:
        res = list(ex.map(job, jobs))
    json.dump(res, open(os.path.join(HERE, "lbi_causal.json"), "w"), indent=1)
    for seed in [c[1] for c in CROWNS]:
        for name in ("Lbi", "Bbi"):
            v = [r for r in res if r["seed"] == seed and r["param"] == name]
            print(seed, name, " ".join(f"{r['scale']}:{r['ratio']:.2f}" if r["ratio"] else f"{r['scale']}:n{r['n']}" for r in v))


if __name__ == "__main__":
    main()
