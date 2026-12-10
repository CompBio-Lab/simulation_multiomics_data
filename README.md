# Simulation of multiomics data

48 settings × 3 replicates = 144 datasets, with unique seeds 30001–30144.

Use this to simulate bulk multiomics format that follows this format:

Given $J$ matrix of $n x p_j$ for $j$ in $1$ to $J$

Where rows are samples/individuals, columns are measurement of omics data

## Datasets used in the MESSI benchmark

`runners/generate_fullgrid_3rep.R` generates the 144 simulated datasets: four scenarios
(S0 linear, S1 nonlinear, S2 batch effect, S3 modality noise) × class shift δ = 0, 1, 2, 3 ×
between-view correlation ρ = 0, 0.5, 1 × three replicates, with n = 500 samples, p = 3000
features per view and three views. Each dataset is generated with its own seed (30001–30144,
in the order scenario, δ, ρ, replicate) by calling `sim_data()` from `R/simulation.R`.

```sh
# from the repository root
Rscript runners/generate_fullgrid_3rep.R OUT_DIR            # all 144 datasets
Rscript runners/generate_fullgrid_3rep.R OUT_DIR 1,37,108   # selected rows only
```

Each dataset is written to `OUT_DIR/<dataset_id>/data.rds` (views `X`, labels `Y` and the
simulation truth), and `OUT_DIR/generation_manifest.csv` lists the parameters and seed of every
dataset.
