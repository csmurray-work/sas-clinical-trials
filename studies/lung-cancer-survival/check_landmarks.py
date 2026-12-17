"""Check aggregate SAS output against independent fixed reference values."""
import csv
import math
import sys

# (arm, day): (pre-event risk set, post-event Kaplan-Meier survival)
REFERENCE = {
    (1, 30): (50, .7241), (1, 90): (37, .5467),
    (1, 180): (13, .2124), (1, 365): (4, .0708),
    (2, 30): (47, .6765), (2, 90): (25, .3802),
    (2, 180): (14, .2329), (2, 365): (6, .1098),
}


def check(stream):
    rows = csv.DictReader(stream)
    names = [name.lower() for name in rows.fieldnames or []]
    if sorted(names) != ["arm", "at_risk", "day", "estimate"]:
        raise ValueError("Unexpected export columns")
    rows.fieldnames = names
    seen = set()
    for row in rows:
        key = int(row["arm"]), int(row["day"])
        if key in seen or key not in REFERENCE:
            raise ValueError(f"Duplicate or unexpected landmark {key}")
        seen.add(key)
        risk, survival = REFERENCE[key]
        if int(row["at_risk"]) != risk or not math.isclose(
                float(row["estimate"]), survival, abs_tol=0.00005001):
            raise ValueError(f"Check risk set and survival at {key}")
    if seen != set(REFERENCE):
        raise ValueError(f"Missing landmarks: {set(REFERENCE) - seen}")


if __name__ == "__main__":
    with open(sys.argv[1], encoding="utf-8-sig", newline="") as source:
        check(source)
    print("All eight landmark rows match the rounded reference values.")
