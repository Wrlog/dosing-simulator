# Dosing Simulator

An R Shiny app for simulating intravenous dosing regimens from a population
pharmacokinetic model. You set the patient population, the regimen and the
drug's PK parameters, and it simulates concentration-time profiles, target
attainment and trough statistics.

It isn't tied to one drug. Typical clearance and volumes, covariate effects and
variability are all inputs, so it works for any compound that two-compartment
linear kinetics describes adequately.

This is for research and teaching only. The defaults are round illustrative
numbers, not a real compound, and nothing here is validated for clinical use or
should be used to guide a patient's treatment. There's no patient data in the
repo: the app runs from the structural model and the parameters you enter, and
doesn't need any individual-level records, NONMEM datasets or output tables.

## Versions

- **v2.0** (this branch, `main`): the general simulator described below.
- **piperacillin-v1** (branch `piperacillin`): the original app, tied to the free
  piperacillin model of Tan et al. (*Antimicrob Agents Chemother* 2025), with three
  sliders and an mrgsolve model. It is the version described in Chapter 2, Section 2.5,
  of the author's doctoral dissertation (University of Cincinnati); its README lists
  the values to check it against.

## Model

Two compartments with first-order elimination from the central compartment,
plus:

- allometric scaling of clearance and volume on body weight (the usual 0.75
  and 1.0 exponents, can be switched off)
- a power function of a renal function marker on clearance. An exponent of 0
  removes the effect and 1 makes clearance proportional to the marker
- log-normal between-subject variability on clearance and central volume
- between-occasion variability on clearance, for two-occasion designs

Parameters go in the way they'd appear in a published report: typical values
at a stated reference weight and renal function, and variability as a
coefficient of variation, which is converted to a log-scale variance.

Units aren't enforced. The app assumes mg, L, L/h and h, which gives
concentrations in mg/L, but any consistent set works.

## Output

Each run simulates a population of virtual subjects, with weight and renal
function drawn across the ranges you set. You get:

- the median concentration-time profile with 50% and 90% prediction
  intervals, the two targets and the assessment window
- target attainment: the proportion of subjects whose trough over the final
  dosing interval stays above each of the two targets
- time above target: the share of the final dosing interval spent above the
  lower target
- trough median, mean, 5th and 95th percentiles and range, plus the median peak

Attainment is assessed over the final complete dosing interval rather than a
fixed window, so it moves with the regimen. Give the simulation enough doses to
get near steady state before reading the numbers.

## Interface

The sidebar has what you'd change during a session: population, regimen and
targets. The Model setup tab has what stays fixed for a compound: disposition
parameters, the covariate model, variability and simulation settings.

| Input | Notes |
|---|---|
| Body weight, renal function | Ranges; subjects are drawn uniformly across them |
| Dose | Per kg or as a flat dose |
| Infusion duration | 0 gives a bolus; must be shorter than the dosing interval |
| Simulation duration | Must cover at least one dosing interval |
| Targets | Two concentration thresholds, in the same units as the model |

## Running it

There's a browser version at <https://wrlog.github.io/dosing-simulator/>. It's
the same app exported to WebAssembly with shinylive, so nothing needs
installing.

To run it locally:

```r
install.packages(c("shiny", "shinydashboard", "DT", "dplyr", "tidyr",
                   "tibble", "ggplot2", "scales"))
shiny::runApp("app.R")
```

The model is linear, so `R/pk_engine.R` solves it in closed form instead of
integrating ODEs. That's what lets it run in the browser, and there's no C++
toolchain to set up. `Rscript tests/test_pk_engine.R` checks the engine against
RK4 integration of the same equations (base R only), and the Pages workflow
runs that check before every deploy.

## Files

- `app.R`: the Shiny app (UI, plotting, summaries)
- `R/pk_engine.R`: the closed-form two-compartment solver and population
  simulation
- `R/theme.R`: styling
- `tests/test_pk_engine.R`: the engine check
- `models/TwoCompartment.cpp`: the original mrgsolve model the engine
  reproduces, kept as a reference
- `examples/piperacillin_example.R`: the piperacillin example below, without the app

## Using real estimates

Enter the compound's estimates on the Model setup tab: typical CL, V1, Q and
V2, the reference weight and renal function they were normalised to, the renal
exponent and the between-subject variability. The defaults are placeholders,
so replace all of them.

Or from the console, without the app:

```r
source("R/pk_engine.R")

sim <- simulate_population(
  n_subjects = 500, wt_range = c(50, 100), renal_range = c(60, 140),
  dose = 1000, dose_per_kg = FALSE, inf_dur = 0.5,
  interval = 8, n_doses = 6, duration = 48, delta = 0.1,
  tvcl = 8.0, tvv1 = 20.0, tvq = 2.5, tvv2 = 30.0,
  wt_ref = 70, renal_ref = 120, renal_exp_cl = 0.45, allometric = TRUE,
  iiv_cl_var = 0.09, iiv_v1_var = 0.06, iov_cl_var = 0  # log-scale variances
)
```

This returns one row per subject per time point (`ID`, `TIME`, `IPRED` and the
individual parameters).

## Example: the piperacillin model

The free piperacillin model of the original app (dissertation Table 2.4) can be entered
here. `Rscript examples/piperacillin_example.R` runs it without the app.

| Setting | Value |
|---|---|
| CL, V1, Q, V2 | 8.95 L/h, 22.4 L, 2.51 L/h, 4.48 L |
| Reference weight, renal function | 70 kg, 120 mL/min/1.73m² |
| Renal exponent on CL | 0.457 |
| Allometric scaling | on |
| Between-subject CV on CL, V1 | 27.6%, 38.9% |
| Between-occasion CV on CL | 0 |
| Body weight, renal function | 20–29 kg, 140–150 mL/min/1.73m² |
| Regimen | mg/kg, 0.5 h infusions every 2 h, 24 h simulation |
| Targets | 8 and 32 mg/L |
| Virtual subjects, seed, time step | 1000, 123, 0.1 h (the defaults) |

The CVs are not the 27.1% and 37.5% printed in Table 2.4. The table reports the model's
variances (ω² 0.0733 and 0.141) as √ω², while the app converts a CV with log(1 + CV²); 27.6%
and 38.9% give back the model's variances. The occasion term is 0 because the original app
simulates the intraoperative occasion, the model's reference.

With these inputs the app shows, at 15 mg/kg, trough above 8 mg/L in 98.1% and above
32 mg/L in 30.1% of subjects (median trough 25.2 mg/L); at 55 mg/kg, 100.0% and 96.9%
(92.3 mg/L). The original app reports 98.5% and 32.7%, and 100.0% and 98.1%, for the same
doses. The small differences are expected: the original draws renal function over 140–149
rather than 140–150, uses different random numbers, and takes the lowest concentration
after hour 20 rather than over the final dosing interval (22–24 h).

## License

MIT (see LICENSE).
