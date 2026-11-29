#!/usr/bin/env python3
# Turns results/E*.csv into median and min-max tables for the report.
#   python3 scripts/summarize.py            (all experiments found in results/)
#   python3 scripts/summarize.py E2 E5      (only these)
import csv
import glob
import os
import statistics
import sys

# the columns we report, with the name used in the table heading
COLUMNS = [
    ("throughput_ops_s", "dishes/s"),
    ("fairness", "fairness"),
    ("avg_wait_ms", "avg wait ms"),
    ("max_wait_ms", "max wait ms"),
    ("sem_ops_per_dish", "sem ops/dish"),
]


def fmt(values):
    # "median (min-max)"
    return "%.3g (%.3g-%.3g)" % (statistics.median(values), min(values), max(values))


def load(path):
    with open(path, newline="") as f:
        return list(csv.DictReader(f))


def num_key(s):
    try:
        return (0, float(s))
    except ValueError:
        return (1, s)


def summarize_e1(rows):
    print("%-10s %-5s %-10s %s" % ("reach ms", "runs", "deadlocked", "time to deadlock s: median (min-max)"))
    for reach in sorted({r["param_value"] for r in rows}, key=num_key):
        group = [r for r in rows if r["param_value"] == reach]
        times = [float(r["deadlock_after_s"]) for r in group if r["deadlocked"] == "1"]
        shown = fmt(times) if times else "none within T"
        print("%-10s %-5d %-10d %s" % (reach, len(group), len(times), shown))


def summarize_general(rows):
    # one row per (parameter value, mode); violations must be 0 in correct modes
    head = "%-8s %-8s %-4s" % ("param", "mode", "runs")
    for _, title in COLUMNS:
        head += "  %-24s" % title
    head += "  viol"
    print(head)
    values = sorted({r["param_value"] for r in rows}, key=num_key)
    for value in values:
        for mode in ["ordered", "room", "sysv", "monitor"]:
            group = [r for r in rows if r["param_value"] == value and r["mode"] == mode]
            if not group:
                continue
            line = "%-8s %-8s %-4d" % (value, mode, len(group))
            for col, _ in COLUMNS:
                line += "  %-24s" % fmt([float(r[col]) for r in group])
            line += "  %d" % sum(int(r["violations"]) for r in group)
            print(line)


def main():
    wanted = sys.argv[1:]
    for path in sorted(glob.glob("results/E*.csv")):
        name = os.path.basename(path)[:-4]
        if wanted and name not in wanted:
            continue
        rows = load(path)
        print("\n== %s (%d rows)" % (name, len(rows)))
        if name == "E1":
            summarize_e1(rows)
        else:
            summarize_general(rows)


main()
