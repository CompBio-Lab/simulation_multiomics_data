# Generate the 144 simulated datasets used in the MESSI benchmark (minor revision, 2026-12):
# 4 scenarios x class shift dt 0-3 x between-view correlation rho 0/0.5/1 x 3 replicates,
# n = 500 samples, p = 3000 features per view, 3 views. Each dataset has its own seed
# (30001-30144, in the order scenario, dt, rho, replicate).
#
# Usage (from the repository root):
#   Rscript runners/generate_fullgrid_3rep.R OUT_DIR          # all 144 datasets
#   Rscript runners/generate_fullgrid_3rep.R OUT_DIR 1,37,108 # selected rows only
source("R/simulation.R")  # provides sim_data()

scenarios <- list(
  S0_linear    = list(effect = "linear",    noise_sd = c(1, 1, 1), n_batches = 0L, batch_sd = 0),
  S1_nonlinear = list(effect = "two_sided", noise_sd = c(1, 1, 1), n_batches = 0L, batch_sd = 0),
  S2_batch     = list(effect = "linear",    noise_sd = c(1, 1, 1), n_batches = 2L, batch_sd = 1),
  S3_noise     = list(effect = "linear",    noise_sd = c(1, 1, 3), n_batches = 0L, batch_sd = 0)
)

grid <- expand.grid(rep = 1:3, rho = c(0, 0.5, 1), dt = 0:3, scenario = names(scenarios),
                    stringsAsFactors = FALSE)[, c("scenario", "dt", "rho", "rep")]
grid$seed <- 30000L + seq_len(nrow(grid))
grid$dataset_id <- sprintf("%s_n-500_p-3000_dt-%d_rho-%s_rep-%02d_gseed-%d", grid$scenario,
                           grid$dt, sub(".", "p", as.character(grid$rho), fixed = TRUE),
                           grid$rep, grid$seed)

args <- commandArgs(trailingOnly = TRUE)
out_dir <- if (length(args) >= 1) args[1] else "simulated_fullgrid_3rep"
rows <- if (length(args) >= 2) as.integer(strsplit(args[2], ",")[[1]]) else seq_len(nrow(grid))
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
write.csv(grid, file.path(out_dir, "generation_manifest.csv"), row.names = FALSE)

for (i in rows) {
  g <- grid[i, ]
  s <- scenarios[[g$scenario]]
  set.seed(g$seed)
  d <- sim_data(n = 500L, p = 3000L, j = 3L, dt = g$dt, rho = g$rho, pc_mu = 0,
                weight_sampler = "efficient", effect = s$effect, noise_sd = s$noise_sd,
                n_batches = s$n_batches, batch_sd = s$batch_sd, return_truth = TRUE)
  dir.create(file.path(out_dir, g$dataset_id), showWarnings = FALSE)
  saveRDS(d, file.path(out_dir, g$dataset_id, "data.rds"))
  message(sprintf("[%d/%d] %s", i, nrow(grid), g$dataset_id))
}
