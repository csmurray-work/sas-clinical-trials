"""Extract the posted Day 12 endpoint without imputing empty groups."""
import csv
import json
import sys
from pathlib import Path


def index(rows):
    by_id = {r["groupId"]: r for r in rows}
    if len(by_id) != len(rows):
        raise ValueError("Duplicate group")
    return by_id


def extract(record):
    if record["protocolSection"]["identificationModule"]["nctId"] != "NCT03095651":
        raise ValueError("Wrong study")
    measures = record["resultsSection"]["outcomeMeasuresModule"]["outcomeMeasures"]
    endpoint, = [m for m in measures if m["title"] == "Maximal Glucose Infusion Rate"]
    if (endpoint["paramType"], endpoint["unitOfMeasure"], endpoint["timeFrame"]) != (
            "MEAN", "mg/kg/min", "Up to 24 hours post-dose on Day 12"):
        raise ValueError("Endpoint definition changed")
    denom, = endpoint["denoms"]
    if denom["units"] != "Participants":
        raise ValueError("Unexpected denominator")
    counts = index(denom["counts"])
    block, = endpoint["classes"]
    category, = block["categories"]
    values = index(category["measurements"])
    ids = [g["id"] for g in endpoint["groups"]]
    if len(ids) != len(set(ids)) or set(ids) != set(counts) or set(values) - set(ids):
        raise ValueError("Check group identifiers")
    for group in endpoint["groups"]:
        key = group["id"]
        n = counts[key]["value"]
        if (int(n) > 0) != (key in values):
            raise ValueError("Review denominator and missing results")
        result = values.get(key)
        fields = [result[k] for k in ("value", "lowerLimit", "upperLimit")] if result else [""] * 3
        yield [key, group["title"], n, *fields]


if __name__ == "__main__":
    rows = list(extract(json.loads(Path(sys.argv[1]).read_text())))
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(["id", "group", "participants", "mean", "lower", "upper"])
    writer.writerows(rows)
