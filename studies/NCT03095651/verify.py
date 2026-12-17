"""Reconcile the eight aggregate groups with posted NCT03095651 outcomes."""
from pathlib import Path
import csv
import json
import sys

TITLES = (
    "Number of Participants Experiencing an Adverse Event (AE)",
    "Number of Participants Discontinuing Study Drug Due to an AE",
    "Maximal Glucose Infusion Rate",
)


def measures(record):
    if record["protocolSection"]["identificationModule"]["nctId"] != "NCT03095651":
        raise ValueError("Wrong registry study")
    outcomes = record["resultsSection"]["outcomeMeasuresModule"]["outcomeMeasures"]
    for title in TITLES:
        outcome, = [m for m in outcomes if m["title"] == title]
        group = {g["id"]: g["title"] for g in outcome["groups"]}
        denom, = outcome["denoms"]
        block, = outcome["classes"]
        category, = block["categories"]
        values = category["measurements"]
        counts = {r["groupId"]: r["value"] for r in denom["counts"]}
        results = {r["groupId"]: r["value"] for r in values}
        if (len(group) != len(outcome["groups"]) or len(results) != len(values)
                or len(counts) != len(denom["counts"]) or counts.keys() != group.keys()
                or not results.keys() <= group.keys() or denom["units"] != "Participants"):
            raise ValueError("Review outcome group IDs and denominators")
        yield {label: (counts[k], results.get(k, "")) for k, label in group.items()}


def extract(record):
    ae, disc, gir = measures(record)
    if not (ae.keys() == disc.keys() == gir.keys() and len(ae) == 8):
        raise ValueError("Group labels differ across endpoints")
    for label, (n, event) in ae.items():
        n2, stopped = disc[label]
        eligible, mean = gir[label]
        if (n != n2 or not 0 <= int(stopped) <= int(event) <= int(n)
                or not 0 <= int(eligible) <= int(n) or bool(int(eligible)) != bool(mean)):
            raise ValueError(f"Review denominators for {label}")
        yield [label, n, event, stopped, eligible, mean]


if __name__ == "__main__":
    rows = list(extract(json.loads(Path(sys.argv[1]).read_text())))
    with Path(__file__).with_name("outcomes.csv").open(newline="") as f:
        reader = csv.reader(f)
        next(reader)
        if list(reader) != rows:
            raise ValueError("CSV differs from the posted source")
    print("All eight groups match the three registry outcomes.")
