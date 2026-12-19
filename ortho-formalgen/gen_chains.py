"""FormalGen-style chain enumerator for orthodontic tooth movement.

Enumerates every well-typed chain of 2–5 mechanisms, emits a Lean file in which
each chain is certified by `Mech.comp` (no new proof search), and reports pairs
of chains with the same endpoints but opposite signs (competing pathways).
"""
import itertools, json, sys
from collections import defaultdict

# (lean name, input type, output type, sign, is_extension)
MECHS = [
    ("stressOfForce",          "Force",       "PDLStress",  "+", False),
    ("perfusionOfStress",      "PDLStress",   "Perfusion",  "-", False),
    ("hyalinOfPerfusion",      "Perfusion",   "Hyalin",     "-", False),
    ("tensionOfForce",         "Force",       "Tension",    "+", False),
    ("velocityOfResorption",   "Resorption",  "Velocity",   "+", False),
    ("ranklOfStress",          "PDLStress",   "RANKLRatio", "+", False),
    ("osteoclastOfRankl",      "RANKLRatio",  "Osteoclast", "+", False),
    ("resorptionOfOsteoclast", "Osteoclast",  "Resorption", "+", False),
    ("velocityOfHyalin",       "Hyalin",      "Velocity",   "-", False),
    ("rootResOfStress",        "PDLStress",   "RootResorp", "+", False),
    ("rootResOfHyalin",        "Hyalin",      "RootResorp", "+", False),
    ("osteoblastOfTension",    "Tension",     "Osteoblast", "+", False),
    ("depositionOfOsteoblast", "Osteoblast",  "Deposition", "+", False),
    ("peakStressOfMF",         "MFRatio",     "PDLStress",  "-", False),
    ("ranklOfPerforation",     "Perforation", "RANKLRatio", "+", True),
]


def chains(lib, lo=2, hi=5):
    out = []
    def extend(path):
        if lo <= len(path):
            out.append(list(path))
        if len(path) == hi:
            return
        last = path[-1]
        seen = {lib[i][1] for i in path} | {lib[path[-1]][2]}
        for j, m in enumerate(lib):
            if m[1] == lib[last][2] and m[2] not in seen:
                extend(path + [j])
    for i in range(len(lib)):
        extend([i])
    return out


def sign(lib, path):
    s = 1
    for i in path:
        s *= 1 if lib[i][3] == "+" else -1
    return "+" if s > 0 else "-"


def main():
    base = [m for m in MECHS if not m[4]]
    full = MECHS
    base_chains, full_chains = chains(base), chains(full)

    lines = ["import OrthoMech", "namespace Ortho", "open Ortho", ""]
    report = []
    for k, path in enumerate(full_chains):
        names = [full[i][0] for i in path]
        s = sign(full, path)
        lean_s = ".pos" if s == "+" else ".neg"
        expr = " ≫ ".join(names)
        lines += [
            f"def chain{k} := {expr}",
            f"theorem chain{k}_sign : chain{k}.sign = {lean_s} := rfl",
            f"theorem chain{k}_ok : Behaves {lean_s} chain{k}.cond chain{k}.f := chain{k}.behaves",
            "",
        ]
        report.append({
            "id": k,
            "from": full[path[0]][1],
            "to": full[path[-1]][2],
            "sign": s,
            "length": len(path),
            "mechanisms": names,
            "uses_extension": any(full[i][4] for i in path),
        })
    lines.append("end Ortho")
    open("Chains.lean", "w").write("\n".join(lines) + "\n")

    by_ends = defaultdict(list)
    for r in report:
        by_ends[(r["from"], r["to"])].append(r)
    conflicts = []
    for (a, b), rs in sorted(by_ends.items()):
        pos = [r for r in rs if r["sign"] == "+"]
        neg = [r for r in rs if r["sign"] == "-"]
        for p, n in itertools.product(pos, neg):
            conflicts.append({"from": a, "to": b,
                              "increasing": p["mechanisms"], "decreasing": n["mechanisms"]})

    summary = {
        "mechanisms_base": len(base),
        "mechanisms_with_extension": len(full),
        "chains_base": len(base_chains),
        "chains_with_extension": len(full_chains),
        "competing_pathway_pairs": len(conflicts),
    }
    json.dump({"summary": summary, "chains": report, "conflicts": conflicts},
              open("chains_report.json", "w"), ensure_ascii=False, indent=2)
    print(json.dumps(summary, indent=2))
    for c in conflicts:
        print(f"\n[{c['from']} → {c['to']}]")
        print("  ↑ via", " → ".join(c["increasing"]))
        print("  ↓ via", " → ".join(c["decreasing"]))


if __name__ == "__main__":
    main()
