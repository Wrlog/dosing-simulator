# Piperacillin Dosing Simulator (version piperacillin-v1)

An R Shiny application for simulating free piperacillin exposure in critically ill
children undergoing surgery, built on the published population pharmacokinetic model
(Tan et al., *Antimicrob Agents Chemother* 2025; supplementary Table S2). This is the
version described in Chapter 2, Section 2.5, of the author's doctoral dissertation
(University of Cincinnati). The code is unchanged from the first commit (87ee420);
only this README and the LICENSE file were added.

A later, drug-agnostic version of the app, which also runs in a web browser, is on the
`main` branch (version v2.0): <https://github.com/Wrlog/dosing-simulator>.

This is a research and teaching tool. It has not been used or evaluated in patient care
and must not be used to guide treatment.

## Model

`models/Piperacillin.cpp` (mrgsolve) is the final free piperacillin model:

- two compartments; CL 8.95 L/h, V1 22.4 L, Q 2.51 L/h, V2 4.48 L for a 70 kg child
  with creatinine clearance (CrCL) 120 mL/min/1.73 m²
- allometric scaling on body weight (exponents 0.75 for CL and Q, 1 for V1 and V2, fixed)
- CrCL on clearance, exponent 0.457
- between-subject variability on CL and V1 (ω² 0.0733 and 0.141)
- between-occasion variability on CL before and after surgery (ω² 0.257 and 0.197);
  the app simulates the intraoperative occasion, the model's reference, so this term
  is zero in every simulation
- residual error switched off, so the output is the true concentration rather than a
  simulated measurement

## What the app does

Three sliders: CrCL (10–140 mL/min/1.73 m²), body weight (10–100 kg) and dose
(5–100 mg/kg). The regimen is fixed: 13 doses as 30-minute infusions every 2 hours
over 24 hours.

The app simulates 1,000 virtual patients (random seed 123) whose weight and CrCL are
drawn uniformly from the chosen value to 9 units above it. It shows the median
concentration-time profile with 50% and 90% prediction intervals and the 8 and
32 mg/L targets, and reports the probability of target attainment (PTA): the share of
virtual patients whose lowest concentration after hour 20 stays above the target.

## Checking it

With CrCL 140, weight 20 kg and dose 15 mg/kg the app reports PTA 98.5% (8 mg/L) and
32.7% (32 mg/L); at 55 mg/kg, 100.0% and 98.1%. These are the values in Figure 2.4 of
the dissertation.

## Running it

```r
install.packages(c("shiny", "shinydashboard", "DT", "tidyverse", "mrgsolve", "haven", "knitr"))
shiny::runApp("app.R")
```

`mrgsolve` compiles the model on first run, so a C++ toolchain is required (Rtools on
Windows, Xcode command line tools on macOS). `haven` and `knitr` are loaded by `app.R`
but not used.

## Data

This repository contains no patient data. The app runs from the structural model and
the published population estimates in `models/Piperacillin.cpp`; no individual-level
records, NONMEM datasets or output tables are included or needed.

## Reference

Tan WR, Irie K, McIntire C, Torres JL, Jones R, Gibson A, Mizuno T, Tang Girdwood S.
Model-informed dose optimization for prophylactic piperacillin-tazobactam in
perioperative pediatric critically ill patients. *Antimicrob Agents Chemother*.
2025;69(3):e0122724. doi:[10.1128/aac.01227-24](https://doi.org/10.1128/aac.01227-24)

## License

MIT (see LICENSE).
