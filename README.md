# An R Data Parser for the gPhone Gravity Meter

[![super-linter](../../actions/workflows/super-linter.yml/badge.svg)](../../actions/workflows/super-linter.yml)

This repository holds digital resources associated with the article "An R data
parser for the gPhone gravity meter" [[1](#references)]. That article describes
an R script designed to parse and import gPhone gravity meter data in RStudio.
Users may then inspect and analyse the data further using RStudio's Data Viewer
or R scripting.

---

<figure>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/gphone-gravimetry-data-in-rstudio-dark-mode.png">
    <img src="assets/gphone-gravimetry-data-in-rstudio-light-mode.png" loading="lazy" alt="gPhone gravity meter data, shown in RStudio's Data Viewer, with columns such as Date-Time, Gravity, Tide and more." width="1920">
  </picture>
  <br>
  <figcaption>
    Figure 1. Example gPhone 74 gravity meter data parsed into an R dataframe.</figcaption>
</figure>

---

## Table of Contents

- [Key Files](#key-files)
- [Software Requirements](#software-requirements)
- [Getting Started](#getting-started)
- [Quality Assurance](#quality-assurance)
- [Acknowledgements](#acknowledgements)
- [References](#references)
- [Citation](#citation)
- [License](#license)

## Key Files

| File                  | Notes     |
| :-------------------- | :-------- |
| `src/gphone-import.R` | R script. |

## Software Requirements

| Software | Notes                                                                                        |
| :------- | :------------------------------------------------------------------------------------------- |
| R        | [Available here](https://www.r-project.org/). Free.                                          |
| RStudio  | [Available here](https://posit.co/products/open-source/rstudio). Free and fee-based options. |

### R Configuration

Please ensure the R environment has the following packages installed.

- dplyr
- lubridate
- readr
- rstudioapi
- stringi

Please ensure their dependencies are also installed.

<details>
<summary>Dependencies</summary>

- bit
- bit64
- cli
- clipr
- cpp11
- crayon
- generics
- glue
- hms
- lifecycle
- magrittr
- pillar
- pkgconfig
- prettyunits
- progress
- R6
- rlang
- tibble
- tidyselect
- timechange
- tzdb
- utf8
- vctrs
- vroom
- withr

</details>

## Getting Started

The file `gphone-import.R` should be run interactively from RStudio.

The R script parses gPhone gravimetry data in time series format (TSF). Parsed
data are imported into an R dataframe.

The parser was originally designed for use with the gPhone 74, but has been
confirmed compatible with some other models (see the
[Quality Assurance](#quality-assurance) section).

### Run

The R script may be run interactively by selecting **Source** from the source
pane in RStudio.

### Import Data

When run, the R script prompts users to select a TSF file to import.

Example gPhone 116 time series data are available from Zenodo
[[2](#references)] to test the parser.

### Time Series Format

The parser assumes that input TSF files are formatted according to the
structure defined in the TSoft Manual [[3](#references)]. TSF `UNDETVAL`
declarations are recognised, with corresponding undefined measurements imported
as `NA` values.

## Quality Assurance

The data parser has been tested in the following computing environment.

<details>
<summary>Windows Test Environment</summary>

<br>

| Type      | Component        | Version                                 |
| :-------- | :--------------- | :-------------------------------------- |
| Platform  | Operating system | Windows 11, 26H2 (OS Build 26300.10253) |
| Software  | R                | 4.6.2                                   |
| &quot;    | RStudio          | 2026.11.0 (Build 203)                   |
| R package | dplyr            | 1.2.1                                   |
| &quot;    | lubridate        | 1.9.5                                   |
| &quot;    | readr            | 2.2.0                                   |
| &quot;    | rstudioapi       | 0.19.0                                  |
| &quot;    | stringi          | 1.8.9                                   |

</details>

The data parser has been confirmed as compatible with the following gPhone
models and data acquisition software.

<details>
<summary>Compatible gPhone Systems</summary>

<br>

| gPhone | Acquisition Software | Version |
| :----- | :------------------- | :------ |
| 074    | gMonitor             | 1.0     |
| 116    | gMonitor             | 2.0     |

</details>

## Acknowledgements

This work was supported by the Australian Research Council Training Centre in
Data Analytics for Resources and Environments (project ICI9010031).

Microsoft Copilot [[4](#references)] was used as a software engineering aid.

## References

1. T. Stenborg and S. Legge, "An R data parser for the gPhone gravity meter",
   _Preview_, no. 234, p. 30, Feb. 2025, doi: 10.63929/14432471.2025-234-19.\
   [View PDF](https://www.aseg.org.au/public/200/files/digital-library-files/pv234.pdf)
   &nbsp; [EarthDoc](https://doi.org/10.63929/14432471.2025-234-19)

2. A. Fedele, T. Pivetta, G. Ricciardi, S. Carlino and U. Riccardi, "Raw
   continuous gravimetric dataset (2023&ndash;2024) recorded at the Campi
   Flegrei caldera". Zenodo, 22 Oct. 2025. doi: [10.5281/zenodo.17397866](https://doi.org/10.5281/zenodo.17397865).

3. P. Vauterin and M. Van Camp. _TSoft Manual_, version 2.2.4. (2015).
   Accessed: 31 Dec 2026. [Online]. Available:
   [TSoft Manual](https://seismologie.be/en/downloads/tsoft.pdf).

4. _Microsoft Copilot_. (2026). Microsoft. Accessed: 29&ndash;31 Dec 2026.
   [AI model output, Microsoft Copilot application (cloud-based service)]
   Available:
   [Download the Microsoft Copilot app](https://www.microsoft.com/en-us/copilot/download-copilot-app).

## Citation

Citation details are available by clicking **Cite this repository** in the
GitHub sidebar.

## License

This repository is licensed under the BSD-3-Clause license. Details are
available in the [LICENSE](./LICENSE) file.
