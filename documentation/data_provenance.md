# Data provenance

Pages below were read on 2026-12-08. "CDC page" quotes are from the URLs shown. The license, citation and weight-unit sources were found and added on 2026-12-20.

| Field | Value | Supporting source |
|---|---|---|
| Source and publisher | CDC / National Center for Health Statistics (NCHS), National Health and Nutrition Examination Survey (NHANES), August 2021-August 2023 cycle (file suffix _L). | Cycle page header "August 2021-August 2023 Questionnaire Data - Continuous NHANES" and content credit "CDC/National Center for Health Statistics" on https://wwwn.cdc.gov/nchs/nhanes/search/datapage.aspx?Component=Questionnaire&Cycle=2021-2023 |
| Address and date | Landing page: https://wwwn.cdc.gov/nchs/nhanes/continuousnhanes/default.aspx?Cycle=2021-2023 (no "last updated" date shown). Component lists: https://wwwn.cdc.gov/nchs/nhanes/search/datapage.aspx?Component=Demographics&Cycle=2021-2023 (also Questionnaire, Laboratory, Examination). Files published: September 2024. Data URLs: https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/<NAME>_L.xpt (documentation: same path, .htm). | Component list pages show "Date Published: September 2024" for DEMO_L, DIQ_L, GHB_L, BMX_L, HIQ_L, HUQ_L, MCQ_L. Each codebook shows "First Published: September 2024" and "Last Revised: NA" (e.g. https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/DEMO_L.htm). Overview page: "First published: September 20, 2024" (https://wwwn.cdc.gov/nchs/nhanes/continuousnhanes/overviewbrief.aspx?Cycle=2021-2023). |
| Version | No version number. All seven codebooks: "Last Revised: NA". Release notes describe an initial release. | Release notes https://wwwn.cdc.gov/nchs/nhanes/continuousnhanes/releasenotes.aspx?Cycle=2021-2023: "This is an initial release" (paraphrase of the page; page lists no version number). |
| License and citation | License: public domain, subject to the NCHS Data User Agreement. Citation in CDC's suggested form: Centers for Disease Control and Prevention (CDC). National Center for Health Statistics (NCHS). National Health and Nutrition Examination Survey Data. Hyattsville, MD: U.S. Department of Health and Human Services, Centers for Disease Control and Prevention, 2021-2023, https://wwwn.cdc.gov/nchs/nhanes/continuousnhanes/default.aspx?Cycle=2021-2023. | License: "Generally, data and materials produced by Federal agencies are in the public domain and may be reproduced without permission." and the citation form, both on https://wwwn.cdc.gov/nchs/nhanes/NhanesCitation.aspx (read 2026-12-20). Use terms, https://www.cdc.gov/nchs/policy/data-user-agreement.html (page date shown: September 17, 2024): "Researchers who use NCHS public-use data files can only use the information for statistical analysis or reporting purposes." and "Make no attempt to learn the identity of any person or establishment included in these data." |
| How obtained | Direct HTTPS download of each .xpt and .htm by `scripts/01_download.R` (no login, no click-through) on 2026-12-08 (PST). Saved unchanged in `data/raw/`, SHA-256 recorded in `documentation/raw_checksums.csv` and below. | `scripts/01_download.R`; URLs verified with HTTP 200 for all 14 files. |
| File facts (name, size, checksum, rows, columns) | See per-file table below (written by `scripts/01_download.R`). | `documentation/raw_checksums.csv`; rows/columns read with `haven::read_xpt`. |
| What it covers | NHANES August 2021-August 2023: "nationally representative data" ... "U.S. civilian noninstitutionalized population". Files used: DEMO_L (demographics, weights, design variables), DIQ_L (diabetes questionnaire), GHB_L (glycohemoglobin), BMX_L (body measures), HIQ_L (health insurance), HUQ_L (hospital utilization and access to care), MCQ_L (medical conditions). One row per person (SEQN). | DEMO_L.htm component description: "The August 2021-August 2023 nationally representative data are based on an updated sample design" and Analytic Notes: "a multi-year, stratified, clustered four-stage sample of the U.S. civilian noninstitutionalized population" (https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/DEMO_L.htm). DIQ_L.htm: "The diabetes questionnaire (DIQ_L) data file provides personal interview data on diabetes, prediabetes, and use of insulin and/or oral hypoglycemic medications." |
| Known limits | (1) Complex design: DEMO_L.htm: "The 2-year sample weights (WTINT2YR, WTMEC2YR, depending on the analysis) should be used for all NHANES August 2021-August 2023 analyses." and "Each stratum has 2 PSUs." (masked PSUs/strata, SDMVPSU/SDMVSTRA). (2) GHB_L.htm: "The phlebotomy weight should be used for analyses that use variables derived from blood analytes" (WTPH2YR). (3) DEMO_L.htm: design changes "including no person-level oversampling by race and Hispanic origin and income. As a result, the number of participants for certain demographic subgroups are noticeably lower than in previous cycles". (4) DEMO_L.htm: "there is a 15-month gap between it and the previous dataset (2017-March 2020)" and users "urged to proceed with caution before combining" with earlier cycles. (5) Family-history variable MCQ300C was dropped: MCQ_L.htm Analytic Notes list "MCQ300A, MCQ300B, MCQ300C" among questions "not included in this data file". (6) Files do not all cover the same people: see `documentation/data_inspection.md` (GHB_L 7,199 rows and BMX_L 8,860 rows vs DEMO_L 11,933). | Pages: https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/DEMO_L.htm, GHB_L.htm, MCQ_L.htm (same folder). Overview page https://wwwn.cdc.gov/nchs/nhanes/continuousnhanes/overviewbrief.aspx?Cycle=2021-2023 also states "NHANES survey weights adjust for the probability of selection, nonresponse bias, and coverage bias." |

## Source verification (Prompt 4.1)

All seven expected components exist for this cycle under the expected names; none needed a substitute.

| Component | Data file URL | Documentation URL | Date Published (CDC list page) | Size on CDC list page |
|---|---|---|---|---|
| DEMO_L | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/DEMO_L.xpt | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/DEMO_L.htm | September 2024 | 2.5 MB |
| DIQ_L | .../DIQ_L.xpt | .../DIQ_L.htm | September 2024 | 827.7 KB |
| GHB_L | .../GHB_L.xpt | .../GHB_L.htm | September 2024 | 169.9 KB |
| BMX_L | .../BMX_L.xpt | .../BMX_L.htm | September 2024 | 1.5 MB |
| HIQ_L | .../HIQ_L.xpt | .../HIQ_L.htm | September 2024 | 445.2 KB |
| HUQ_L | .../HUQ_L.xpt | .../HUQ_L.htm | September 2024 | 269.6 KB |
| MCQ_L | .../MCQ_L.xpt | .../MCQ_L.htm | September 2024 | 3.1 MB |

(`...` = https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles). Component list pages: Demographics, Questionnaire, Laboratory, Examination at https://wwwn.cdc.gov/nchs/nhanes/search/datapage.aspx?Component=<Component>&Cycle=2021-2023.

## Per-file facts

<!-- FILE_FACTS_START -->

| File | URL | Downloaded (date-time, zone) | Size (bytes) | SHA-256 | Rows | Columns |
|---|---|---|---|---|---|---|
| DEMO_L.xpt | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/DEMO_L.xpt | 2026-12-08 22:33:38 PST | 2582160 | ca4374a158b493b8b0163e1388da21d57a18d1b9cecff2aa4e2fa2bec494fe23 | 11933 | 27 |
| DIQ_L.xpt | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/DIQ_L.xpt | 2026-12-08 22:33:38 PST | 847600 | 9535a023673ae869afae19d842d8679e06f6a464606ac15900686b41ef05090f | 11744 | 9 |
| GHB_L.xpt | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/GHB_L.xpt | 2026-12-08 22:33:39 PST | 174000 | 67aee0353160e2392dc0a33bece99b90764a630c76d82415ac4639105ad9dd03 | 7199 | 3 |
| BMX_L.xpt | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/BMX_L.xpt | 2026-12-08 22:33:39 PST | 1563200 | 44440c416d9ad709e8b1708a5975378ab4d5b18edc39eb5015c2ae7186500170 | 8860 | 22 |
| HIQ_L.xpt | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/HIQ_L.xpt | 2026-12-08 22:33:40 PST | 455840 | dc380a8c8f36b3261998fa6df44267978818912bfd9518e9426156de9ee0d59f | 11933 | 11 |
| HUQ_L.xpt | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/HUQ_L.xpt | 2026-12-08 22:33:40 PST | 276080 | 55af27d92bfb1397a2a8b68a380a456ef4bd0d9c947cd2d8c2ef5a46863c61f4 | 11933 | 6 |
| MCQ_L.xpt | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/MCQ_L.xpt | 2026-12-08 22:33:41 PST | 3294000 | 0889bb3eaa5adedf1a11c4af2d4776fc4c4c3cfdeea24fcedb77c4636b478f61 | 11744 | 35 |
| DEMO_L.htm | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/DEMO_L.htm | 2026-12-08 22:33:41 PST | 88008 | d85d99207a3f03345f1f16223537005bc85b9ea3a67e84c8f0543aaf89d43975 | n/a (htm) | n/a (htm) |
| DIQ_L.htm | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/DIQ_L.htm | 2026-12-08 22:33:41 PST | 32437 | cfc823723f5e37039b39108a614513d6c1f210f30f885a45d6a4ea07a718896a | n/a (htm) | n/a (htm) |
| GHB_L.htm | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/GHB_L.htm | 2026-12-08 22:33:42 PST | 20158 | c65e1cec9596ff6b6db9719278400b82e25f30416653adc54ecf2c5cf96ccd53 | n/a (htm) | n/a (htm) |
| BMX_L.htm | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/BMX_L.htm | 2026-12-08 22:33:42 PST | 53617 | 1d10934773f995bf994cca2f3e1de1e7bd2901f79c519b3faa88c1e3d4eaa18c | n/a (htm) | n/a (htm) |
| HIQ_L.htm | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/HIQ_L.htm | 2026-12-08 22:33:42 PST | 26651 | 3f707204065ad619af60a54bcf91344b9375c0aa047fa7cfbf664d918fcd233b | n/a (htm) | n/a (htm) |
| HUQ_L.htm | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/HUQ_L.htm | 2026-12-08 22:33:42 PST | 24308 | 92ddff4b8671b9bb430d5ba83683a6b96a6e46574ce521669c371a49a58d3fdd | n/a (htm) | n/a (htm) |
| MCQ_L.htm | https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/MCQ_L.htm | 2026-12-08 22:33:43 PST | 131685 | d302acc7a487e005139b5b792e7afd9f8a454538cae565259cdf72ea78d209ae | n/a (htm) | n/a (htm) |
<!-- FILE_FACTS_END -->
