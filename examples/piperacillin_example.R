# Example: the free piperacillin model of Tan et al. (Antimicrob Agents Chemother 2025;
# supplementary Table S2; Table 2.4 of the author's dissertation) in the general simulator.
#
# Prints the same numbers the app shows for these inputs (README, "Example: the piperacillin
# model"). Run from the repository folder:  Rscript examples/piperacillin_example.R
source("R/pk_engine.R")

# The app takes variability as a CV and converts it with log(1 + CV^2). Table 2.4 reports the
# model's variances (omega^2 0.0733 on CL, 0.141 on V1) as sqrt(omega^2), so the CVs that give
# back the model's variances are sqrt(exp(omega^2) - 1): 27.6% and 38.9%.
cv_to_var <- function(cv_percent) log(1 + (cv_percent / 100)^2)

for (dose in c(15, 55)) {
  sim <- simulate_population(
    n_subjects = 1000, wt_range = c(20, 29), renal_range = c(140, 150),
    dose = dose, dose_per_kg = TRUE, inf_dur = 0.5,
    interval = 2, n_doses = 12, duration = 24, delta = 0.1,
    tvcl = 8.95, tvv1 = 22.4, tvq = 2.51, tvv2 = 4.48,
    wt_ref = 70, renal_ref = 120, renal_exp_cl = 0.457, allometric = TRUE,
    iiv_cl_var = cv_to_var(27.6), iiv_v1_var = cv_to_var(38.9),
    iov_cl_var = 0,  # intraoperative occasion, the model's reference: no occasion effect
    seed = 123
  )
  final <- sim[sim$TIME >= 22 & sim$TIME <= 24, ]          # the final dosing interval
  trough <- tapply(final$IPRED, final$ID, min)
  cat(sprintf("%2d mg/kg every 2 h: trough > 8 mg/L in %.1f%%, > 32 mg/L in %.1f%%; median trough %.1f mg/L\n",
              dose, 100 * mean(trough > 8), 100 * mean(trough > 32), median(trough)))
}
