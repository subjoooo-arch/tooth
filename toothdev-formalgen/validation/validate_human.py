"""Validate on an upper-molar-like ToothMaker baseline (a random-search crown with
4 cusps in quadrants and size order ML > MB > DB > DL).

1. Time course: initiation order of the four cusps.
2. Perturbation sweeps (0.8x–1.2x, 21 values): when the crown drops to 3 cusps,
   which quadrant is lost, and is it the latest-initiated cusp?
"""
import json, math, os, sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sweep import base_params, run
from search import RANGES

SEED = int(sys.argv[1]) if len(sys.argv) > 1 else 111
PARAMS = ["Act", "Inh", "Di", "Da", "Egr", "Sec", "Lbi", "Bbi"]
SCALES = [round(0.8 + 0.02 * k, 2) for k in range(21)]
HERE = os.path.dirname(os.path.abspath(__file__))


def human_base():
    import random
    rnd = random.Random(SEED)
    p, iters = base_params()
    for k, (lo, hi) in RANGES.items():
        p[k] *= math.exp(rnd.uniform(math.log(lo), math.log(hi)))
    return p, iters


def label(ks):
    ks = sorted(ks, key=lambda k: k["x"])
    out = {}
    for pair, side in ((ks[:2], "M"), (ks[2:], "D")):
        for k in pair:
            out[side + ("L" if k["y"] > 0 else "B")] = k
    return out


def job(a):
    name, s, it = a
    p, _ = human_base()
    if name:
        p[name] *= s
    return name, s, it, run(p, it)


def main():
    os.makedirs("/tmp/tmruns", exist_ok=True)
    p, iters = human_base()
    jobs = [(None, 1.0, it) for it in range(1000, iters + 1, 250)]
    jobs += [(n, s, iters) for n in PARAMS for s in SCALES]
    with ProcessPoolExecutor(2) as ex:
        res = list(ex.map(job, jobs))

    full = next(o for n, s, it, o in res if n is None and it == iters)
    ref = label(full["knots"])
    near = lambda k, ks: any(math.hypot(k["x"] - q["x"], k["y"] - q["y"]) < 3.0 for q in ks)
    init = {}
    for n, s, it, o in sorted((r for r in res if r[0] is None), key=lambda r: r[2]):
        for lab, k in ref.items():
            if lab not in init and o and near(k, o["knots"]):
                init[lab] = it
    order = sorted(ref, key=lambda l: (init.get(l, 1e9), -ref[l]["area"]))

    lost = Counter(); n3 = 0; counts = {}
    for n, s, it, o in res:
        if n is None:
            continue
        k = len(o["knots"]) if o else None
        counts.setdefault(n, []).append((s, k))
        if k == 3:
            n3 += 1
            for lab, kk in ref.items():
                if not near(kk, o["knots"]):
                    lost[lab] += 1
    summary = {"seed": SEED, "areas": {l: ref[l]["area"] for l in ref},
               "initiation_iter": init, "initiation_order": order,
               "runs_with_3_cusps": n3, "lost_cusp_counts": dict(lost), "counts": counts}
    json.dump({"summary": summary, "params": p}, open(os.path.join(HERE, f"human_validation_{SEED}.json"), "w"), indent=1)
    print(json.dumps({k: v for k, v in summary.items() if k != "counts"}, indent=1))
    for n, v in counts.items():
        print(n, " ".join(f"{s}:{k}" for s, k in v))


if __name__ == "__main__":
    main()
