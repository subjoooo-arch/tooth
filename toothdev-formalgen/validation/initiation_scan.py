"""Initiation order of the four quadrant cusps for every 4-cusp crown from search.py.
Each crown is rerun at 1000-iteration steps; a cusp's initiation time is the first
step where a knot lies within 3 units of its final position.
"""
import json, math, os, random, sys
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sweep import base_params, run
from search import RANGES
HERE = os.path.dirname(os.path.abspath(__file__))


def params_for(seed):
    rnd = random.Random(seed)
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


def job(seed):
    p, iters = params_for(seed)
    final = label(run(p, iters)["knots"])
    init = {}
    for it in range(1000, iters + 1, 1000):
        o = run(p, it)
        if not o:
            continue
        for lab, k in final.items():
            if lab not in init and any(math.hypot(k["x"] - q["x"], k["y"] - q["y"]) < 3.0 for q in o["knots"]):
                init[lab] = it
    return {"seed": seed, "area": {l: final[l]["area"] for l in final}, "init": init}


def main():
    seeds = [r["seed"] for r in json.load(open(os.path.join(HERE, "quad_results.json")))]
    with ProcessPoolExecutor(2) as ex:
        res = list(ex.map(job, seeds))
    json.dump(res, open(os.path.join(HERE, "initiation_results.json"), "w"), indent=1)
    print(len(res), "crowns")


if __name__ == "__main__":
    main()
