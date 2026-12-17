"""Reconcile the fixed SYN-MOTOR-001 teaching export using participant IDs."""
import csv
from pathlib import Path
from statistics import mean

def read(name):
    with Path(__file__).with_name(name + ".csv").open() as stream:
        return list(csv.DictReader(stream))

def summarize(subjects, visits, events):
    ids = {s["USUBJID"]: s for s in subjects}
    if len(ids) != len(subjects) or "" in ids:
        raise ValueError("Duplicate or empty subject ID")
    scores = {}
    affected = set()
    for v in visits:
        key = v["USUBJID"]
        s = ids[key]
        if v["PARAMCD"] == "MOTSCORE" and v["AVISITN"] == "12" and s["FASFL"] == "Y" and v["AVAL"]:
            if key in scores:
                raise ValueError("Repeated Week 12 score")
            scores[key] = float(v["AVAL"]) - float(s["BASE"])
            if abs(scores[key] - float(v["CHG"])) > 1e-6:
                raise ValueError("Change mismatch")
    for e in events:
        key = e["USUBJID"]
        if ids[key]["SAFFL"] == "Y" and e["TRTEMFL"] == "Y":
            affected.add(key)
    for arm in ("Active", "Placebo"):
        planned = {k for k,s in ids.items() if s["TRT01P"] == arm and s["ITTFL"] == "Y"}
        safety = {k for k,s in ids.items() if s["TRT01A"] == arm and s["SAFFL"] == "Y"}
        changes = [scores[k] for k in planned & scores.keys()]
        yield arm, len(planned), len(changes), round(mean(changes), 6), len(safety), len(safety & affected)

if __name__ == "__main__":
    for row in summarize(read("adsl"), read("adeff"), read("adae")):
        print(*row)
