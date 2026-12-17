"""Recalculate reference values from the input blocks, without running SAS."""
from pathlib import Path
from statistics import mean, stdev


def inputs(name):
    text = Path(__file__).with_name(name).read_text(encoding="utf-8")
    block = text.split("datalines;\n", 1)[1].split("\n;", 1)[0]
    return [line.split() for line in block.splitlines()]


subjects = inputs("01_disposition.sas")
visits = inputs("02_endpoint.sas")
events = inputs("03_safety.sas")
ids = {row[0] for row in subjects}
assert len(ids) == len(subjects) == 24
assert all(row[0] in ids for row in visits + events)
scores = {(pid, int(day)): int(value) for pid, day, value in visits}
assert len(scores) == len(visits)
assert all(0 <= x <= 50 for x in scores.values())

# Manual expectations in the order Any event, Dizziness, Headache, Nausea.
# Pairs are (episodes, participants).
expected = {
    "Active": (11, 9, 9, -37, [(7, 5), (1, 1), (3, 2), (3, 3)]),
    "Control": (12, 11, 11, -15, [(5, 4), (0, 0), (4, 3), (1, 1)]),
}
for group in expected:
    arm = {p for p, a, _, _ in subjects if a == group}
    exposed = {p for p, _, dose, _ in subjects if p in arm and dose == "1"}
    completed = sum(p in arm and status == "Completed" for p, _, _, status in subjects)
    changes = {}
    for pid in sorted(arm):
        days = [d for d in range(25, 32) if (pid, d) in scores]
        if days:
            chosen = min(days, key=lambda d: (abs(d - 28), d))
            changes[pid] = scores[pid, chosen] - scores[pid, 0]
    if group == "Active":
        assert changes["A02"] == -4 and "A12" in changes
        assert arm - changes.keys() == {"A04", "A05", "A06"}
    else:
        assert arm - changes.keys() == {"C06"}
    delta = list(changes.values())
    print(group, "n, mean, SD, zero-change scenario",
          len(delta), mean(delta), stdev(delta), sum(delta) / len(arm))
    included = [(p, term) for p, day, term in events
                if p in exposed and 1 <= int(day) <= 35]
    counts = []
    for label in [None, "Dizziness", "Headache", "Nausea"]:
        people = [p for p, term in included if label is None or label == term]
        counts.append((len(people), len(set(people))))
        print(label or "Any event", counts[-1], f"{len(set(people))/len(exposed):.1%}")
    assert len(arm) == 12
    assert (len(exposed), completed, len(delta), sum(delta), counts) == expected[group]
print("Reference checks passed")
