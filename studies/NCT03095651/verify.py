"""Reconcile the eight aggregate groups with posted NCT03095651 outcomes."""
from pathlib import Path
import csv
import json
import sys

from extract import extract as endpoint_rows

TITLES = (
    "Number of Participants Experiencing an Adverse Event (AE)",
    "Number of Participants Discontinuing Study Drug Due to an AE",
    "Maximal Glucose Infusion Rate",
)


def measures(record):
    if record["protocolSection"]["identificationModule"]["nctId"] != "NCT03095651":
        raise ValueError("Wrong registry study")
    outcomes = record["resultsSection"]["outcomeMeasuresModule"]["outcomeMeasures"]
    for title in TITLES[:2]:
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
    ae, disc = measures(record)
    endpoint = list(endpoint_rows(record))
    gir = {row[1]: (row[2], row[3]) for row in endpoint}
    if len(endpoint) != len(gir):
        raise ValueError("Duplicate endpoint group label")
    if not (ae.keys() == disc.keys() == gir.keys() and len(ae) == 8):
        raise ValueError("Group labels differ across endpoints")
    for label, (n, event) in ae.items():
        n2, stopped = disc[label]
        eligible, mean = gir[label]
        if (n != n2 or not 0 <= int(stopped) <= int(event) <= int(n)
                or not 0 <= int(eligible) <= int(n) or bool(int(eligible)) != bool(mean)):
            raise ValueError(f"Review denominators for {label}")
        yield [label, n, event, stopped, eligible, mean]


def check_csv(name, header, rows):
    with Path(__file__).with_name(name).open(newline="", encoding="utf-8") as stream:
        reader = csv.reader(stream)
        if next(reader, None) != header or list(reader) != list(rows):
            raise ValueError(f"{name} differs from the registry or expected schema")


if __name__ == "__main__":
    record = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    check_csv("outcomes.csv", ["arm", "exposed", "any_ae", "ae_stop", "gir_n", "gir_mean"],
              extract(record))
    check_csv("gir.csv", ["id", "group", "participants", "mean", "lower", "upper"],
              endpoint_rows(record))
    print("Both CSVs match the three registry outcomes across eight groups.")
