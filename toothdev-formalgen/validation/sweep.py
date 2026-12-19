"""ToothMaker (humppa_cpp) parameter sweeps for the toothdev-formalgen claims.

* Each parameter is scaled from 0.5x to 1.5x of the mouse_2014 wild type (21 values).
* Abi/Pbi and Lbi/Bbi are swapped in the input so the run matches the ToothMaker GUI
  (known issue B1 of the name-based reader).
* Enamel knots = connected clusters of knot cells in the .dad output.
* Also runs the wild type at increasing iteration counts to get the knot initiation order.
"""
import json, os, re, subprocess, sys, tempfile
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, os.path.dirname(__file__))
from dad_knots import clusters, territories

BIN = os.environ.get("HUMPPA", "humppa_cpp_64bit")  # build: jernvall-lab/ToothMaker, models/tribosphenic, make cpp
BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "mouse_2014.txt")
SWAP = {"Abi": "Pbi", "Pbi": "Abi", "Lbi": "Bbi", "Bbi": "Lbi"}
PARAMS = ["Act", "Inh", "Di", "Da", "Egr", "Lbi", "Bbi"]
SCALES = [round(0.5 + 0.05 * k, 2) for k in range(21)]


def base_params():
    p, iters = {}, 14000
    for line in open(BASE):
        m = re.match(r"^(\w+)==(.+)$", line.strip())
        if not m:
            continue
        k, v = m.groups()
        if k == "iter":
            iters = int(v)
        elif k not in ("model", "viewthresh", "viewmode"):
            p[k] = float(v)
    return p, iters


def run(params, iters):
    d = tempfile.mkdtemp(dir="/tmp/tmruns")
    with open(f"{d}/p.txt", "w") as f:
        f.write("model==Tribosphenic tooth\n")
        for k, v in params.items():
            f.write(f"{SWAP.get(k, k)}=={v}\n")
    r = subprocess.run([BIN, "p.txt", "o", str(iters), "1"], cwd=d,
                       capture_output=True, text=True, timeout=600)
    dad = f"{d}/{iters}_o_.dad"
    if r.returncode != 0 or not os.path.exists(dad):
        return None
    n, ks = territories(dad)
    return {"cells": n, "knots": ks}


def job(args):
    name, s, iters = args
    p, _ = base_params()
    if name:
        p[name] = p[name] * s
    out = run(p, iters)
    return name, s, iters, out


def main():
    os.makedirs("/tmp/tmruns", exist_ok=True)
    p, iters = base_params()
    jobs = [(name, s, iters) for name in PARAMS for s in SCALES]
    jobs += [(None, 1.0, it) for it in range(1000, iters + 1, 500)]
    results = []
    with ProcessPoolExecutor(max_workers=2) as ex:
        for name, s, it, out in ex.map(job, jobs):
            results.append({"param": name, "scale": s, "iter": it, "result": out})
            k = len(out["knots"]) if out else None
            print(f"{name or 'time'} {s} {it} knots={k}", flush=True)
    json.dump({"base": p, "iters": iters, "results": results},
              open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "sweep_results.json"), "w"), indent=1)


if __name__ == "__main__":
    main()
