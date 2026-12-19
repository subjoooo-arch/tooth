"""Mechanism library spec.

Each entry: (lean_name, input, output, sign, origin, cond_lean, source)
  origin "core": already defined in OrthoMech.lean (hand-written / proved)
  origin "ext" : emitted into OrthoExt.lean as an assumed mechanism (axiom)
  origin "proved": emitted with a concrete function (PROVED_EXPR) and a Lean proof
  origin "int" : intervention mechanism (also emitted, flagged for reporting)
cond_lean is a Lean predicate on the input's `.val`, or None for "always".
Signs are qualitative literature claims, not quantitative fits.
"""

MECHS = [
    # ── core (OrthoMech.lean) ──
    ("stressOfForce",          "Force",       "PDLStress",  "+", "core", None, ""),
    ("perfusionOfStress",      "PDLStress",   "Perfusion",  "-", "core", None, ""),
    ("hyalinOfPerfusion",      "Perfusion",   "Hyalin",     "-", "core", None, ""),
    ("tensionOfForce",         "Force",       "Tension",    "+", "core", None, ""),
    ("velocityOfResorption",   "Resorption",  "Velocity",   "+", "core", None, ""),
    ("ranklOfStress",          "PDLStress",   "RANKLRatio", "+", "core", None, ""),
    ("osteoclastOfRankl",      "RANKLRatio",  "Osteoclast", "+", "core", None, ""),
    ("resorptionOfOsteoclast", "Osteoclast",  "Resorption", "+", "core", None, ""),
    ("velocityOfHyalin",       "Hyalin",      "Velocity",   "-", "core", None, ""),
    ("rootResOfStress",        "PDLStress",   "RootResorp", "+", "core", None, ""),
    ("rootResOfHyalin",        "Hyalin",      "RootResorp", "+", "core", None, ""),
    ("osteoblastOfTension",    "Tension",     "Osteoblast", "+", "core", None, ""),
    ("depositionOfOsteoblast", "Osteoblast",  "Deposition", "+", "core", None, ""),
    ("peakStressOfMF",         "MFRatio",     "PDLStress",  "-", "core", None, ""),
    ("ranklOfPerforation",     "Perforation", "RANKLRatio", "+", "core", None, ""),

    # ── inflammatory mediators ──
    ("pge2OfStress",   "PDLStress", "PGE2",       "+", "ext", "v ≤ 20",
     "compression ↑ COX-2/PGE2 in PDL cells (Yamasaki 1980; Kanzaki 2002)"),
    ("ranklOfPge2",    "PGE2",      "RANKLRatio", "+", "ext", None,
     "PGE2 ↑ RANKL in PDL/osteoblasts"),
    ("il1OfStress",    "PDLStress", "IL1",        "+", "ext", "v ≤ 20",
     "compression ↑ IL-1β in GCF (Davidovitch 1988; Uematsu 1996)"),
    ("ranklOfIl1",     "IL1",       "RANKLRatio", "+", "ext", None,
     "IL-1β ↑ RANKL, osteoclastogenesis"),
    ("painOfPge2",     "PGE2",      "Pain",       "+", "ext", None,
     "PGE2 sensitises nociceptors"),
    ("painOfIl1",      "IL1",       "Pain",       "+", "ext", None,
     "IL-1β hyperalgesia"),

    # ── hypoxia / angiogenesis ──
    ("hypoxiaOfPerfusion", "Perfusion", "Hypoxia",    "-", "proved", None,
     "oxygen deficit = 30 − perfusion"),
    ("hifOfHypoxia",       "Hypoxia",   "HIF1a",      "+", "ext", "v ≤ 20",
     "moderate hypoxia stabilises HIF-1α; severe hypoxia → necrosis, not signalling"),
    ("vegfOfHif",          "HIF1a",     "VEGF",       "+", "ext", None,
     "HIF-1α → VEGF"),
    ("osteoclastOfVegf",   "VEGF",      "Osteoclast", "+", "ext", None,
     "VEGF recruits osteoclasts in tooth movement (Kaku 2001)"),
    ("perfusionOfVegf",    "VEGF",      "Perfusion",  "+", "ext", None,
     "angiogenesis restores perfusion"),

    # ── osteocyte / tension side ──
    ("sclerostinOfTension",   "Tension",    "Sclerostin", "-", "ext", "v ≤ 40",
     "stretch ↓ osteocyte sclerostin (Nishiyama 2015)"),
    ("osteoblastOfSclerostin","Sclerostin", "Osteoblast", "-", "ext", None,
     "sclerostin inhibits Wnt/osteoblasts"),

    # ── host factors ──
    ("osteoclastOfAge",  "Age",         "Osteoclast", "-", "ext", None,
     "slower osteoclast recruitment in adults (Ren 2003)"),
    ("densityOfAge",     "Age",         "BoneDensity","+", "ext", None,
     "denser alveolar bone in adults"),
    ("resorptionOfDensity","BoneDensity","Resorption", "-", "ext", None,
     "dense bone resorbs more slowly"),

    # ── interventions ──
    ("pge2OfNsaid",      "NSAID",       "PGE2",       "-", "int", None,
     "COX inhibition ↓ PGE2 (Walker & Buring 2001)"),
    ("osteoclastOfPbm",  "Photobiomod", "Osteoclast", "+", "int", None,
     "LLLT ↑ RANKL/osteoclasts (evidence mixed; assumed)"),
]

# Concrete functions for origin "proved" entries (v = input value)
PROVED_EXPR = {"hypoxiaOfPerfusion": "30 - v"}

# Clinical outcomes and whether more is better
OUTCOMES = {"Velocity": "good", "Deposition": "good", "RootResorp": "bad", "Pain": "bad"}
INPUTS = ["Force", "MFRatio", "Perforation", "NSAID", "Photobiomod", "Age"]
