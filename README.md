# Hematology Reference Interval Analysis

An R methods demonstration for sex-stratified bone marrow morphology reference intervals using independently simulated data. The fixed CSV contains 500 fictional records and ten cell measurements. Broad distribution shapes and missingness were chosen for illustration; no original records, hospital identifiers or original workbook sheets are included. Measurements are simulated percentage-like values, not a validated differential count or clinical reference population. Group codes are abstract.

## Workflow

```mermaid
flowchart TD
 A[Synthetic data] --> B[Age 18 to under 60 and observed marker]
 B --> C[Separate marker and group partitions]
 C --> D[Seeded allocation order]
 D --> E[120 establishment records]
 E --> F[Dixon endpoint review and replacement]
 F --> G[Nonparametric 95% reference interval]
 G --> H[5000 bootstrap resamples: 90% limit CIs]
 D --> I[All remaining eligible records]
 G --> J[Evaluate fixed limits]
 I --> J
 J --> K[Primary unfiltered coverage]
 J --> L[Dixon-filtered sensitivity analysis]
```

For each marker and group, randomly order eligible records and retain 120 establishment observations after iterative endpoint exclusions and replacement. The gap/range threshold is at least one third. Removed establishment records are not recycled into verification. Reference limits are the third and 118th ordered observations. Percentile bootstrap intervals use 5,000 resamples of the retained establishment sample. All remaining observed eligible records form the primary same-source verification set; values equal to either limit are inside. Report counts, coverage and exact binomial 95% coverage intervals. The inherited descriptive rule is at least 20 observations and at most 10% outside. A separate sensitivity analysis repeats the Dixon rule on verification records without changing the reference limits.

## Run

From the repository root in R:

```r
source('install_packages.R')
Sys.setenv(SMOKE_TEST='1')
source('run.R')
```

For full analysis set `SMOKE_TEST` to `0` and source `run.R` again. Smoke mode uses 100 bootstrap replicates, full mode 5,000. Outputs include sample flow, reference limits, verification coverage, allocation and exclusion audit, establishment frequencies, two figures and session information. The optional Python generator requires NumPy; it is not needed to run the fixed CSV analysis.

## Limitations

The endpoint rule and 120-record design are inherited illustrative choices, not a claim of universal guideline compliance. Repeated endpoint removal may distort zero-inflated or discrete distributions. Bootstrap intervals condition on the retained establishment sample and do not incorporate allocation or exclusion uncertainty. Exact binomial coverage intervals condition on the estimated limits. The 10% rule is descriptive, not a formal equivalence test or a complete clinical verification protocol. Same-source holdout verification is not external validation. Group partitioning is prespecified rather than empirically justified. Missing marker values are excluded separately; no imputation is performed. Simulated measurements are not constrained to sum to 100. The original multi-column workbook cleaning and linkage cannot be reproduced from these independent fictional records. No clinical conclusions are intended.

## Confidentiality and execution status

Confirm permission to distribute the adapted code before publication. No original clinical data or internal paths are supplied. No redistribution license is asserted. The full analysis was executed in Posit Cloud using R 4.5.3 and 5,000 bootstrap replicates per partition. The supplied figures and aggregate tables are unchanged outputs of that run. The session record includes packages already loaded in the working session; the analysis itself uses base R.

## Example results

All 20 marker-by-group partitions retained 120 establishment observations. The primary verification sets contained 62–103 observations per partition, with 0–9.80% outside the fixed limits. All 20 met the inherited descriptive rule. Two establishment observations were excluded by the endpoint rule across partitions. The verification sensitivity analysis excluded three marker-specific observations, two of which were outside the fixed limits. These are synthetic-data results, not evidence of clinical validity. Counts across markers are not counts of unique people.

### Reference intervals

![Reference intervals and limit confidence intervals](figures/reference_intervals.png)

### Verification coverage

![Primary verification coverage](figures/verification_coverage.png)

Selected aggregate results and the session record are in `example_results/`. Row-level allocation and Dixon audit files are omitted from the repository but recreated by `run.R`.
