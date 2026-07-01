# Project Memory

Corrections and learned facts that persist across sessions.
When a mistake is corrected, append a `[LEARN:category]` entry below.

---

## Workflow Patterns

[LEARN:workflow] Diagnosing `0 (non-NA) cases` in regressions requires stepping back from the model and auditing the data pipeline. When `lm.fit` fails, immediately print `nrow()` for each intermediate dataframe before the `left_join` to isolate the exact filter causing data loss.

[LEARN:workflow] Cloud-synced folders (like OneDrive) break implicit working directories. Relying on RStudio's default `getwd()` or `here()` without an explicit project anchor causes fatal path errors. Resolution: Always instantiate a `.Rproj` file at the root to force absolute path consistency across machines.

## Documentation Standards

[LEARN:documentation] Methodological assumptions must be explicitly documented in the code comments. When transforming `NA` to `0` in the ANATEL dataset, the code must state the economic assumption: "Absence from the dataset implies zero installed fiber optic backhaul capacity."

[LEARN:documentation] Econometric transformations require justification. Document in the script why `log(pib)` is used instead of `pib` (to correct infinitesimal coefficients like `-0.000` caused by large monetary scales).

## Design Philosophy

[LEARN:design] Root-driven execution > Scattered scripts. The `_master.R` file acts as the project's orchestrator and must reside at the repository root, not inside subfolders. It defines global paths once and delegates execution to isolated modules using `source()`.

[LEARN:design] Defensive data merging: Never assume public datasets (like IDEB or IBGE Directories) have a strict 1-to-1 municipal mapping. Always enforce uniqueness using `distinct()` or `group_by() %>% summarise()` before performing a `left_join` to prevent combinatorial explosions (row duplication).

## File Organization

[LEARN:files] Strict directory architecture prevents pathing chaos. The root dictates the environment (`.Rproj`, `_master.R`), `input/` holds immutable raw `.csv.gz` files, `code/` holds execution modules (`01_prepara_dados.R`, `02_regressoes.R`), `tmp/` stores binary checkpoints (`.rds`), and `output/` stores compiled artifacts (`.tex`).

## Constitutional Governance

[LEARN:governance] The "Robust SE" Mandate: Municipal aggregate datasets inherently suffer from heteroskedasticity. All OLS models (`lm`) in this project must implement robust covariance matrices (White/HC1 via `sandwich::vcovHC`) by default to prevent falsely inflated t-statistics.

[LEARN:governance] The Pipeline Integrity Rule: The entire workflow—from reading raw compressed CSVs to outputting the final LaTeX table—must execute sequentially from `_master.R` without any manual user intervention or partial script runs.

## Skill Creation

[LEARN:skills] R Syntax precision: The argument to ignore missing values in base R and dplyr is `na.rm = TRUE` (with a dot). Using a hyphen (`na-rm`) causes the interpreter to attempt an arithmetic subtraction, silently failing or throwing unexpected syntax errors inside `summarise()`.

[LEARN:skills] IDEB Data Wrangling: The `anos_escolares` column in INEP data is volatile and non-standardized across years. To prevent filtering datasets down to zero rows, use the broader category `ensino == "fundamental"` and aggregate the scores at the municipal level using `mean()`.

## Memory System

[LEARN:memory] Selection bias vs. Data retention: Default `left_join` behavior with sparse infrastructure data (ANATEL) assigns `NA` to unmatched municipalities, triggering Listwise Deletion in regression models and shrinking the sample to ~100 rows. Transforming `NA` to `0` preserves the N=5546 universe and restores statistical power.

## Meta-Governance

[LEARN:meta] Dogfooding principles: We must adhere to the established `.Rproj` structure rather than writing complex API workarounds (`rstudioapi::getActiveDocumentContext`) to guess file paths. Keep the infrastructure generic so any user who forks the repo can run it seamlessly.