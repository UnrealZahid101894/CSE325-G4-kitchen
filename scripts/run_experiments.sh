#!/bin/bash
# Runs experiments E1-E5 from the project brief and writes results/E1.csv ... E5.csv.
#
#   scripts/run_experiments.sh          run everything
#   scripts/run_experiments.sh E1 E3    run only the listed experiments
#
# Settings can be overridden from the environment, e.g. a quick smoke test:
#   T=1 T1=2 RUNS=2 RUNS1=2 scripts/run_experiments.sh
#
# Note: no "set -e" on purpose. The program exits with status 2 when the
# watchdog finds a deadlock (that is expected for naive) and with 1 when a CHECK
# fails, and the script must keep going after both.

T=${T:-5}          # seconds per run in E2-E5
T1=${T1:-10}       # seconds per run in E1 (longer, so a late deadlock is still caught)
RUNS=${RUNS:-5}    # repetitions per configuration in E2-E5
RUNS1=${RUNS1:-10} # repetitions per configuration in E1
HEAVY_N=${HEAVY_N:-16}   # the "heaviest load" used in E5

cd "$(dirname "$0")/.." || exit 1
BIN=./kitchen
OUT=results

[ -x "$BIN" ] || make || exit 1
mkdir -p "$OUT"

# run EXP PARAM_NAME PARAM_VALUE RUN [kitchen options...]
# One run, one CSV row. The seed is the run number: runs differ, but a
# given run can be repeated exactly. Output is thrown away (no --verbose).
run() {
    local exp=$1 pname=$2 pval=$3 r=$4
    shift 4
    "$BIN" --experiment="$exp" --param-name="$pname" --param-value="$pval" \
           --run="$r" --seed="$r" --csv="$OUT/$exp.csv" "$@" > /dev/null
}

# start EXP EXPECTED_ROWS: remove the old CSV so reruns do not append to it
start() {
    EXP=$1
    EXPECTED=$2
    rm -f "$OUT/$EXP.csv"
    echo "== $EXP ($EXPECTED runs)"
}

# finish: compare the rows that were written with the rows expected
finish() {
    local got=0
    [ -f "$OUT/$EXP.csv" ] && got=$(( $(wc -l < "$OUT/$EXP.csv") - 1 ))
    if [ "$got" -eq "$EXPECTED" ]; then
        echo "   $EXP done: $got rows"
    else
        echo "   WARNING: $EXP has $got rows, expected $EXPECTED" >&2
    fi
}

want() {   # true if experiment $1 was asked for (or nothing was asked)
    [ $# -eq 0 ] && return 0
    local e=$1; shift
    [ $# -eq 0 ] && return 0
    for x in "$@"; do [ "$x" = "$e" ] && return 0; done
    return 1
}

save_machine() {
    {
        echo "date: $(date)"
        echo "--- lscpu";  lscpu
        echo "--- nproc";  nproc
        echo "--- memory"; free -h
        echo "--- kernel"; uname -r
        echo "--- os";     grep PRETTY_NAME /etc/os-release
        echo "--- gcc";    gcc --version | head -1
        echo "--- wsl";    grep -qi microsoft /proc/version && echo "WSL2: yes" || echo "WSL2: no"
    } > "$OUT/machine.txt" 2>&1
}

save_machine

# E1: the naive freeze. Four REACH values, 10 runs each.
if want E1 "$@"; then
    start E1 $((4 * RUNS1))
    for reach in 0 0.1 1 5; do
        for r in $(seq 1 "$RUNS1"); do
            echo "   naive reach=${reach}ms run $r/$RUNS1"
            run E1 reach_ms "$reach" "$r" --mode=naive --reach-ms="$reach" --seconds="$T1"
        done
    done
    finish
fi

# E2: the four correct solutions at N = 5.
if want E2 "$@"; then
    start E2 $((4 * RUNS))
    for mode in ordered room sysv monitor; do
        for r in $(seq 1 "$RUNS"); do
            echo "   $mode N=5 run $r/$RUNS"
            run E2 chefs 5 "$r" --mode="$mode" --chefs=5 --seconds="$T"
        done
    done
    finish
fi

# E3: scaling the kitchen, N = 3, 5, 8, 12, 16, same four modes.
if want E3 "$@"; then
    start E3 $((5 * 4 * RUNS))
    for n in 3 5 8 12 16; do
        for mode in ordered room sysv monitor; do
            for r in $(seq 1 "$RUNS"); do
                echo "   $mode N=$n run $r/$RUNS"
                run E3 chefs "$n" "$r" --mode="$mode" --chefs="$n" --seconds="$T"
            done
        done
    done
    finish
fi

# E4: three items per dish (M = 2N items), ordered vs sysv vs monitor.
if want E4 "$@"; then
    start E4 $((3 * RUNS))
    for mode in ordered sysv monitor; do
        for r in $(seq 1 "$RUNS"); do
            echo "   $mode k=3 run $r/$RUNS"
            run E4 items_per_dish 3 "$r" --mode="$mode" --items-per-dish=3 --seconds="$T"
        done
    done
    finish
fi

# E5: semaphores vs monitor, at the default load and at the heavy load.
if want E5 "$@"; then
    start E5 $((2 * 4 * RUNS))
    for mode in ordered room sysv monitor; do
        for r in $(seq 1 "$RUNS"); do
            echo "   $mode default run $r/$RUNS"
            run E5 load default "$r" --mode="$mode" --seconds="$T"
        done
        for r in $(seq 1 "$RUNS"); do
            echo "   $mode N=$HEAVY_N run $r/$RUNS"
            run E5 load "N$HEAVY_N" "$r" --mode="$mode" --chefs="$HEAVY_N" --seconds="$T"
        done
    done
    finish
fi

echo "All requested experiments finished. CSV files are in $OUT/"
