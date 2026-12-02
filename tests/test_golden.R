library(amat)

gold_path <- system.file("extdata", "golden_clifton.rds", package = "amat")
if (!nzchar(gold_path)) {
  gold_path <- "inst/extdata/golden_clifton.rds"
}
gold <- readRDS(gold_path)

res <- amat_run()

tol <- 1e-4

stopifnot(abs(res$summary["BCR"] - gold$bcr) < tol)
stopifnot(abs(res$summary["PVB"] - gold$pvb) < tol)
stopifnot(abs(res$summary["PVC"] - gold$pvc) < tol)

vals <- setNames(res$results$Value, res$results$Category)

stopifnot(abs(vals["Economy: Congestion"] - gold$congestion) < tol)
stopifnot(abs(vals["Economy: Infrastructure maintenance"] - gold$infra_maint) < tol)
stopifnot(abs(vals["Economy: Accidents"] - gold$accident) < tol)
stopifnot(abs(vals["Environment: Air Quality"] - gold$air_quality) < tol)
stopifnot(abs(vals["Environment: Noise"] - gold$noise) < tol)
stopifnot(abs(vals["Environment: Greenhouse Gases"] - gold$greenhouse_gas) < tol)
stopifnot(abs(vals["Economy: Indirect Taxation"] - gold$indirect_tax) < tol)
stopifnot(abs(vals["Economy: Absenteeism"] - gold$absenteeism) < tol)
stopifnot(abs(vals["Journey Ambience"] - gold$journey_ambience) < tol)
stopifnot(abs(vals["Health: Premature Death"] - gold$premature_death) < tol)
stopifnot(abs(vals["Costs: Investment (PVC)"] - gold$investment_costs) < tol)
stopifnot(abs(vals["Costs: Operating (PVC)"] - gold$operating_costs) < tol)

# Verify 3-way decomposition: rerouted trips increase Journey Ambience (Rule of a Half)
# without inflating Health: Premature Death or Economy: Congestion
res_rerouted <- amat_run(cycle_trips_rerouted = 100)
vals_r <- setNames(res_rerouted$results$Value, res_rerouted$results$Category)
stopifnot(vals_r["Journey Ambience"] > vals["Journey Ambience"])
stopifnot(abs(vals_r["Health: Premature Death"] - vals["Health: Premature Death"]) < tol)
stopifnot(abs(vals_r["Economy: Congestion"] - vals["Economy: Congestion"]) < tol)

# Verify ramp_profile = NULL parity and amat_bass_ramp() monotonicity
res_null_ramp <- amat_run(ramp_profile = NULL)
stopifnot(max(abs(res_null_ramp$summary - res$summary)) < 1e-12)

ramp40 <- amat_bass_ramp(40)
stopifnot(length(ramp40) == 40)
stopifnot(all(is.finite(ramp40)) && all(ramp40 > 0) && all(ramp40 <= 1))
stopifnot(all(diff(ramp40) >= 0) && all(diff(ramp40[1:30]) > 0))
p_def <- 0.14
q_def <- 0.85
stopifnot(abs(ramp40[1] - ((1 - exp(-(p_def + q_def))) / (1 + (q_def / p_def) * exp(-(p_def + q_def))))) < 1e-12)

ramp20 <- amat_bass_ramp(20)
res_bass <- amat_run(ramp_profile = ramp20)
vals_bass <- setNames(res_bass$results$Value, res_bass$results$Category)
stopifnot(res_bass$summary["PVB"] < res$summary["PVB"])
stopifnot(vals_bass["Economy: Congestion"] < vals["Economy: Congestion"])
stopifnot(vals_bass["Health: Premature Death"] < vals["Health: Premature Death"])

# Baseline and rerouted Ambience stay un-ramped; only new-user Ambience ramps
res_base <- amat_run(cycle_trips_without = 200, cycle_trips_with = 200, cycle_trips_rerouted = 50)
res_base_zero <- amat_run(cycle_trips_without = 200, cycle_trips_with = 200, cycle_trips_rerouted = 50, ramp_profile = rep(0, 20))
res_base_bass <- amat_run(cycle_trips_without = 200, cycle_trips_with = 200, cycle_trips_rerouted = 50, ramp_profile = ramp20)
vals_base <- setNames(res_base$results$Value, res_base$results$Category)
vals_base_zero <- setNames(res_base_zero$results$Value, res_base_zero$results$Category)
vals_base_bass <- setNames(res_base_bass$results$Value, res_base_bass$results$Category)
stopifnot(abs(vals_base["Journey Ambience"] - vals_base_zero["Journey Ambience"]) < 1e-10)
stopifnot(abs(vals_base["Journey Ambience"] - vals_base_bass["Journey Ambience"]) < 1e-10)

res_zero_new <- amat_run(ramp_profile = rep(0, 20))
vals_zero_new <- setNames(res_zero_new$results$Value, res_zero_new$results$Category)
stopifnot(abs(vals_zero_new["Economy: Congestion"]) < 1e-12)
stopifnot(abs(vals_zero_new["Economy: Absenteeism"]) < 1e-12)
stopifnot(abs(vals_zero_new["Health: Premature Death"]) < 1e-12)
res_only_baseline <- amat_run(cycle_trips_without = 200, cycle_trips_with = 200)
vals_only_baseline <- setNames(res_only_baseline$results$Value, res_only_baseline$results$Category)
stopifnot(abs(vals_zero_new["Journey Ambience"] - vals_only_baseline["Journey Ambience"]) < 1e-10)
stopifnot(vals_bass["Journey Ambience"] > vals_only_baseline["Journey Ambience"])
stopifnot(vals_bass["Journey Ambience"] < vals["Journey Ambience"])

# Validate ramp_profile error handling
err_len <- tryCatch({ amat_run(ramp_profile = c(0.5, 1.0)); FALSE }, error = function(e) TRUE)
err_na <- tryCatch({ amat_run(ramp_profile = c(NA_real_, rep(1, 19))); FALSE }, error = function(e) TRUE)
err_rng <- tryCatch({ amat_run(ramp_profile = c(1.2, rep(1, 19))); FALSE }, error = function(e) TRUE)
stopifnot(err_len, err_na, err_rng)

# Verify walk_car_divert / walk_taxi_divert affect walking new trips only
res_walk_def <- amat_run(
  cycle_trips_without = 0, cycle_trips_with = 0,
  walk_trips_without = 100, walk_trips_with = 200,
  taxi_divert = 0
)
res_walk_exp <- amat_run(
  cycle_trips_without = 0, cycle_trips_with = 0,
  walk_trips_without = 100, walk_trips_with = 200,
  taxi_divert = 0,
  walk_car_divert = 0.24, walk_taxi_divert = 0
)
stopifnot(max(abs(res_walk_def$summary - res_walk_exp$summary)) < 1e-12)

res_walk_2x <- amat_run(
  cycle_trips_without = 0, cycle_trips_with = 0,
  walk_trips_without = 100, walk_trips_with = 200,
  taxi_divert = 0,
  walk_car_divert = 0.48, walk_taxi_divert = 0
)
vals_w_1x <- setNames(res_walk_def$results$Value, res_walk_def$results$Category)
vals_w_2x <- setNames(res_walk_2x$results$Value, res_walk_2x$results$Category)
stopifnot(abs(vals_w_2x["Economy: Congestion"] - 2 * vals_w_1x["Economy: Congestion"]) < 1e-10)

res_mix_1x <- amat_run(
  cycle_trips_without = 200, cycle_trips_with = 260,
  walk_trips_without = 100, walk_trips_with = 200,
  car_divert = 0.24, taxi_divert = 0,
  walk_car_divert = 0.24, walk_taxi_divert = 0
)
res_mix_2x <- amat_run(
  cycle_trips_without = 200, cycle_trips_with = 260,
  walk_trips_without = 100, walk_trips_with = 200,
  car_divert = 0.24, taxi_divert = 0,
  walk_car_divert = 0.48, walk_taxi_divert = 0
)
vals_mix_1x <- setNames(res_mix_1x$results$Value, res_mix_1x$results$Category)
vals_mix_2x <- setNames(res_mix_2x$results$Value, res_mix_2x$results$Category)
walk_cong_delta <- vals_w_2x["Economy: Congestion"] - vals_w_1x["Economy: Congestion"]
mix_cong_delta <- vals_mix_2x["Economy: Congestion"] - vals_mix_1x["Economy: Congestion"]
stopifnot(abs(mix_cong_delta - walk_cong_delta) < 1e-10)

# Verify amat_nellthorp_sensitivity() columns and exact arithmetic
sens_1 <- amat_nellthorp_sensitivity(res)
stopifnot(identical(names(sens_1), c("Scenario", "PVB", "PVC", "NPV", "BCR")))
stopifnot(identical(sens_1$Scenario, c("Standard_TAG", "Non_Overlapping_HEAT_Decong_Only")))
exp_pvb_no <- unname(res$summary["PVB"] - vals["Journey Ambience"] - vals["Economy: Absenteeism"])
exp_pvc <- unname(res$summary["PVC"])
stopifnot(abs(sens_1$PVB[1] - res$summary["PVB"]) < 1e-10)
stopifnot(abs(sens_1$PVB[2] - exp_pvb_no) < 1e-10)
stopifnot(abs(sens_1$PVC[2] - exp_pvc) < 1e-10)
stopifnot(abs(sens_1$NPV[2] - (exp_pvb_no - exp_pvc)) < 1e-10)
stopifnot(abs(sens_1$BCR[2] - (exp_pvb_no / exp_pvc)) < 1e-10)

sens_2 <- amat_nellthorp_sensitivity(res, res_bass)
stopifnot(identical(names(sens_2), c("Scenario", "PVB", "PVC", "NPV", "BCR")))
stopifnot(identical(sens_2$Scenario, c(
  "Standard_TAG",
  "Non_Overlapping_HEAT_Decong_Only",
  "Bass_Lagged_Standard_TAG",
  "Combined_Bass_Non_Overlapping"
)))
exp_bass_pvb_no <- unname(res_bass$summary["PVB"] - vals_bass["Journey Ambience"] - vals_bass["Economy: Absenteeism"])
exp_bass_pvc <- unname(res_bass$summary["PVC"])
stopifnot(abs(sens_2$PVB[3] - res_bass$summary["PVB"]) < 1e-10)
stopifnot(abs(sens_2$PVB[4] - exp_bass_pvb_no) < 1e-10)
stopifnot(abs(sens_2$PVC[4] - exp_bass_pvc) < 1e-10)
stopifnot(abs(sens_2$NPV[4] - (exp_bass_pvb_no - exp_bass_pvc)) < 1e-10)
stopifnot(abs(sens_2$BCR[4] - (exp_bass_pvb_no / exp_bass_pvc)) < 1e-10)

cat("All golden benchmark tests passed successfully!\n")
