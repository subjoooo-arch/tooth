"""Wider search for human-like upper molar crowns.

1. Random search (log-uniform, wider ranges than search.py) around mouse_2014.
2. For every 4-cusp quadrant crown with protocone (ML) area > paracone (MB) area,
   find the initiation order at 1000-iteration steps.
Output: search2_results.json
"""
import json, math, os, random, sys
from concurrent.futures import ProcessPoolExecutor
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from sweep import base_params, run

RANGES = {p: (0.6, 1.6) for p in ["Act", "Inh", "Da", "Di", "Egr", "Sec", "Int", "Set", "Deg", "Abi", "Pbi"]}
RANGES.update({"Lbi": (0.6, 1.2), "Bbi": (0.6, 1.2)})
SEED0 = 1000
N = int(sys.argv[1]) if len(sys.argv) > 1 else 1000


def params_for(seed):
    rnd = random.Random(seed)
    p, iters = base_params()
    scale = {k: math.exp(rnd.uniform(math.log(lo), math.log(hi))) for k, (lo, hi) in RANGES.items()}
    for k, s in scale.items():
        p[k] *= s
    return p, iters, scale


def label(ks):
    if len(ks) != 4:
        return None
    ks = sorted(ks, key=lambda k: k["x"])
    mes, dis = ks[:2], ks[2:]
    if not all((a["y"] > 0) != (b["y"] > 0) for a, b in (mes, dis)):
        return None
    out = {}
    for pair, side in ((mes, "M"), (dis, "D")):
        for k in pair:
            out[side + ("L" if k["y"] > 0 else "B")] = k
    return out


def stage1(seed):
    p, iters, scale = params_for(seed)
    o = run(p, iters)
    lab = label(o["knots"]) if o else None
    return {"seed": seed, "scale": scale, "n": len(o["knots"]) if o else None,
            "area": {l: k["area"] for l, k in lab.items()} if lab else None,
            "pos": {l: (k["x"], k["y"]) for l, k in lab.items()} if lab else None}


def stage2(r):
    p, iters, _ = params_for(r["seed"])
    init = {}
    for it in range(1000, iters + 1, 1000):
        o = run(p, it)
        if not o:
            continue
        for l, (x, y) in r["pos"].items():
            if l not in init and any(math.hypot(x - q["x"], y - q["y"]) < 3.0 for q in o["knots"]):
                init[l] = it
    r = dict(r); r["init"] = init
    return r


def main():
    os.makedirs("/tmp/tmruns", exist_ok=True)
    with ProcessPoolExecutor(2) as ex:
        res = list(ex.map(stage1, range(SEED0, SEED0 + N)))
    quad = [r for r in res if r["area"]]
    big_pro = [r for r in quad if r["area"]["ML"] > r["area"]["MB"]]
    print(f"stage1: {N} runs, {len(quad)} quadrant crowns, {len(big_pro)} with protocone>paracone", flush=True)
    with ProcessPoolExecutor(2) as ex:
        timed = list(ex.map(stage2, big_pro))
    tmap = {r["seed"]: r for r in timed}
    res = [tmap.get(r["seed"], r) for r in res]
    json.dump(res, open(os.path.join(HERE, "search2_results.json"), "w"), indent=1)
    print("done", flush=True)


if __name__ == "__main__":
    main()
