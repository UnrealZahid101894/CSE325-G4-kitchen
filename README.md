# CSE325-G4-kitchen

### Members

| Name | ID | GitHub |
|---|---|---|
| Jahidul Islam | 2025-1-60-196 | UnrealZahid101894 |
| Taskin Billah Tamim | 2025-1-60-050 | Taskintamim |
| Md. Sadman Khan | 2025-1-60-012 | Sadmanqq77 |
| Tawsif Islam | 2025-1-60-194 | isabit617-wq |

## Restaurant Kitchen: Chefs and Shared Equipment

### Build

To compile the project, run:

```bash
make
```

The project must compile using GCC with the following flags:

```bash
-Wall -Wextra -O0 -g
```

The build must complete without warnings.

To remove compiled files and leftover IPC objects:

```bash
make clean
```

### Run

Run the default demonstration:

```bash
make run
```

Run the automated tests:

```bash
make test
```

Run a specific synchronization mode:

```bash
./kitchen --mode=ordered
```

Available synchronization modes:

| Mode | Description |
|---|---|
| `nosync` | Runs without synchronization (baseline). |
| `naive` | Acquires the left item first, followed by the right item. |
| `ordered` | Acquires the lower-numbered item first. |
| `room` | Allows at most N − 1 chefs to compete for equipment simultaneously. |
| `sysv` | Acquires both items atomically using System V semaphores. |
| `monitor` | Uses the dining philosophers monitor implemented with semaphores. |

### Command-Line Options

| Option | Description | Default |
|---|---|---|
| `--mode=NAME` | Selects the synchronization mode. | ordered |
| `--seconds=T` | Runs the simulation for T seconds. | 5 |
| `--items=N` | Runs until N work items are completed. | — |
| `--seed=S` | Sets the random seed. | 325 |
| `--csv=FILE` | Appends one result row to the specified CSV file. | — |
| `--verbose` | Prints every simulation event. | Off |
| `--chefs=N` | Sets the number of chefs and equipment items. | 5 |
| `--reach-ms=X` | Sets the delay between acquiring the first and second equipment items. | 1 ms |
| `--items-per-dish=K` | Sets the number of equipment items required per dish (2 or 3). | 2 |
| `--experiment=NAME` | Experiment label written to the CSV row (E1 to E5). | manual |
| `--param-name=NAME` | Name of the parameter being varied, written to the CSV row. | none |
| `--param-value=V` | Value of that parameter, written to the CSV row. | 0 |
| `--run=R` | Run number of the repetition, written to the CSV row. | 1 |

### Experiments

Run all five experiments (E1 to E5); this takes about 19 minutes and writes `results/E1.csv` to `results/E5.csv` and `results/machine.txt`:

```bash
scripts/run_experiments.sh
```

Run only some experiments, or a quick test with short runs:

```bash
scripts/run_experiments.sh E1 E3
T=1 T1=2 RUNS=2 RUNS1=2 scripts/run_experiments.sh
```

Print the median and the min-max range of every configuration:

```bash
python3 scripts/summarize.py
```

### Example Commands

Run the ordered mode with 5 chefs for 10 seconds:

```bash
./kitchen --mode=ordered --chefs=5 --seconds=10
```

Run the monitor mode with verbose output:

```bash
./kitchen --mode=monitor --verbose
```

Run the System V mode and save results to a CSV file:

```bash
./kitchen --mode=sysv --seconds=10 --csv=results/test.csv
```

Run the monitor mode with 3 equipment items per dish:

```bash
./kitchen --mode=monitor --items-per-dish=3
```

### Sample Output

`./kitchen --mode=monitor --seconds=2`

```text
kitchen: mode=monitor chefs=5 items=5 per-dish=2 reach=1ms seed=325
chef   dishes  avg_wait_ms  max_wait_ms
   0      377        2.058        3.802
   1      377        2.044        3.880
   2      376        2.084        3.944
   3      377        2.123        3.868
   4      377        2.081        3.865
total=1884 dishes in 2.000 s, throughput=941.9 dishes/s
fairness=0.997 (min=376, max=377), avg_wait=2.078 ms, max_wait=3.944 ms
CHECK exclusive: PASS
CHECK no_deadlock: PASS
CHECK all_ate: PASS
CHECK counts: PASS
```

---

**CSE325 | Operating Systems | Group 4**
**East West University | Fall 2026**
