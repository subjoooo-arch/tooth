"""Random search near mouse_2014 for 4-cusp crowns arranged 2 buccal + 2 lingual
(the upper-molar-like quadrant layout: mesio/disto x bucco/lingual).
Convention after the B1 swap: +x distal (posterior), +y lingual.
"""
import json, math, os, random, sys
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, os.path.dirname(__file__))
from sweep import base_params, run

RANGES = {p: (0.75, 1.3) for p in ["Act", "Inh", "Da", "Di", "Egr", "Sec", "Int", "Set", "Deg", "Abi", "Pbi"]}
RANGES.update({"Lbi": (0.6, 1.05), "Bbi": (0.6, 1.05)})
N = int(sys.argv[1]) if len(sys.argv) > 1 else 400


def quadrant(knots):
    if len(knots) != 4:
        return None
    ks = sorted(knots, key=lambda k: k["x"])
    mes, dis = ks[:2], ks[2:]
    if not all((a["y"] > 0) != (b["y"] > 0) for a, b in (mes, dis)):
        return None
    lab = {}
    for pair, side in ((mes, "mesio"), (dis, "disto")):
        for k in pair:
            lab[side + ("lingual" if k["y"] > 0 else "buccal")] = k
    return lab


def job(seed):
    rnd = random.Random(seed)
    p, iters = base_params()
    scale = {k: math.exp(rnd.uniform(math.log(lo), math.log(hi))) for k, (lo, hi) in RANGES.items()}
    for k, s in scale.items():
        p[k] *= s
    out = run(p, iters)
    q = quadrant(out["knots"]) if out else None
    return {"seed": seed, "scale": scale, "n": len(out["knots"]) if out else None,
            "quad": q is not None, "knots": out["knots"] if out else None}


def main():
    os.makedirs("/tmp/tmruns", exist_ok=True)
    res = []
    with ProcessPoolExecutor(max_workers=2) as ex:
        for r in ex.map(job, range(N)):
            res.append(r)
    json.dump(res, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "search_results.json"), "w"), indent=1)
    from collections import Counter
    print("knot count distribution:", sorted(Counter(r["n"] for r in res).items(), key=lambda t: (t[0] is None, t[0] or 0)))
    print("quadrant 4-cusp crowns:", sum(r["quad"] for r in res))


if __name__ == "__main__":
    main()
