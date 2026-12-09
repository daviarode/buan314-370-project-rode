# Data audit (raw data, before cleaning)

Written by `scripts/02_audit.R`. Report only: nothing was fixed, dropped, recoded or saved. No interpretation or recommendations.

- Joined file: DEMO_L left-joined with DIQ_L, GHB_L, BMX_L, HIQ_L, HUQ_L, MCQ_L by SEQN, in memory: 11933 rows x 107 columns.
- Analysis frame ("frame"): adults with RIDAGEYR >= 20 and non-missing LBXGH: N = 5767.
- Code meanings, labels and target populations are quoted from the CDC .htm codebooks in `data/raw`; UNDOCUMENTED = not in the codebook.
- "Missing" = NA (blank in the XPT), including people with no row in the variable's source file. Refused/don't know codes are counted as values, not as missing.

## 1. Project variables: summary

Missing_full is out of 11933 rows; Missing_frame is out of 5767 rows. Distinct = distinct non-missing values.

| Variable | File | Stored_as | Whole_numbers_only | Missing_full | Missing_frame | Distinct_full | Distinct_frame |
|---|---|---|---|---|---|---|---|
| SEQN | DEMO_L | numeric/double | yes | 0 (0.0%) | 0 (0.0%) | 11933 | 5767 |
| RIAGENDR | DEMO_L | numeric/double | yes | 0 (0.0%) | 0 (0.0%) | 2 | 2 |
| RIDAGEYR | DEMO_L | numeric/double | yes | 0 (0.0%) | 0 (0.0%) | 81 | 61 |
| RIDRETH3 | DEMO_L | numeric/double | yes | 0 (0.0%) | 0 (0.0%) | 6 | 6 |
| DMDEDUC2 | DEMO_L | numeric/double | yes | 4139 (34.7%) | 0 (0.0%) | 6 | 6 |
| INDFMPIR | DEMO_L | numeric/double | no | 2041 (17.1%) | 738 (12.8%) | 471 | 462 |
| WTMEC2YR | DEMO_L | numeric/double | no | 0 (0.0%) | 0 (0.0%) | 8138 | 5484 |
| WTPH2YR | GHB_L | numeric/double | no | 4734 (39.7%) | 0 (0.0%) | 6600 | 5690 |
| SDMVPSU | DEMO_L | numeric/double | yes | 0 (0.0%) | 0 (0.0%) | 2 | 2 |
| SDMVSTRA | DEMO_L | numeric/double | yes | 0 (0.0%) | 0 (0.0%) | 15 | 15 |
| DIQ010 | DIQ_L | numeric/double | yes | 193 (1.6%) | 0 (0.0%) | 4 | 3 |
| DIQ160 | DIQ_L | numeric/double | yes | 3911 (32.8%) | 1034 (17.9%) | 3 | 3 |
| DIQ050 | DIQ_L | numeric/double | yes | 10852 (90.9%) | 4948 (85.8%) | 2 | 2 |
| DIQ070 | DIQ_L | numeric/double | yes | 9652 (80.9%) | 4044 (70.1%) | 3 | 3 |
| LBXGH | GHB_L | numeric/double | no | 5218 (43.7%) | 0 (0.0%) | 101 | 100 |
| BMXBMI | BMX_L | numeric/double | no | 3462 (29.0%) | 81 (1.4%) | 451 | 408 |
| HIQ011 | HIQ_L | numeric/double | yes | 23 (0.2%) | 0 (0.0%) | 4 | 4 |
| HUQ030 | HUQ_L | numeric/double | yes | 0 (0.0%) | 0 (0.0%) | 5 | 4 |

## 2. Project variables: detail

### SEQN

- CDC label: Respondent sequence number
- CDC file: DEMO_L
- CDC target population: "Both males and females 0 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 0 of 11933 (0.0%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 11933; frame 5767

| Set | min | median | mean | max |
|---|---|---|---|---|
| full (n non-missing = 11933) | 130378 | 136344 | 136344 | 142310 |
| frame (n non-missing = 5767) | 130378 | 136377 | 136332.4 | 142310 |

### RIAGENDR

- CDC label: Gender
- CDC file: DEMO_L
- CDC target population: "Both males and females 0 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 0 of 11933 (0.0%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 2; frame 2

Every code (CDC_count = count printed by CDC; Count_full = joined file, 11,933 rows; Count_frame = the 20+ with HbA1c frame):

| Code | CDC_meaning | CDC_count | Count_full | Count_frame |
|---|---|---|---|---|
| 1 | Male | 5575 | 5575 | 2586 |
| 2 | Female | 6358 | 6358 | 3181 |
| NA | Missing | 0 | 0 | 0 |

### RIDAGEYR

- CDC label: Age in years at screening
- CDC file: DEMO_L
- CDC target population: "Both males and females 0 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 0 of 11933 (0.0%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 81; frame 61

| Set | min | median | mean | max |
|---|---|---|---|---|
| full (n non-missing = 11933) | 0 | 37 | 38.318 | 80 |
| frame (n non-missing = 5767) | 20 | 57 | 54.002 | 80 |

CDC value table (as printed; Count = CDC's count in its own file):

| code | desc | n | skip |
|---|---|---|---|
| 0 to 79 | Range of Values | 11408 |  |
| 80 | 80 years of age and over | 525 |  |
| . | Missing | 0 |  |

### RIDRETH3

- CDC label: Race/Hispanic origin w/ NH Asian
- CDC file: DEMO_L
- CDC target population: "Both males and females 0 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 0 of 11933 (0.0%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 6; frame 6

Every code (CDC_count = count printed by CDC; Count_full = joined file, 11,933 rows; Count_frame = the 20+ with HbA1c frame):

| Code | CDC_meaning | CDC_count | Count_full | Count_frame |
|---|---|---|---|---|
| 1 | Mexican American | 1117 | 1117 | 389 |
| 2 | Other Hispanic | 1373 | 1373 | 588 |
| 3 | Non-Hispanic White | 6217 | 6217 | 3427 |
| 4 | Non-Hispanic Black | 1597 | 1597 | 683 |
| 6 | Non-Hispanic Asian | 681 | 681 | 315 |
| 7 | Other Race - Including Multi-Racial | 948 | 948 | 365 |
| NA | Missing | 0 | 0 | 0 |

### DMDEDUC2

- CDC label: Education level - Adults 20+
- CDC file: DEMO_L
- CDC target population: "Both males and females 20 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 4139 of 11933 (34.7%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 6; frame 6

Every code (CDC_count = count printed by CDC; Count_full = joined file, 11,933 rows; Count_frame = the 20+ with HbA1c frame):

| Code | CDC_meaning | CDC_count | Count_full | Count_frame |
|---|---|---|---|---|
| 1 | Less than 9th grade | 373 | 373 | 274 |
| 2 | 9-11th grade (Includes 12th grade with no diploma) | 666 | 666 | 446 |
| 3 | High school graduate/GED or equivalent | 1749 | 1749 | 1206 |
| 4 | Some college or AA degree | 2370 | 2370 | 1762 |
| 5 | College graduate or above | 2625 | 2625 | 2077 |
| 7 | Refused | 0 | 0 | 0 |
| 9 | Don't know | 11 | 11 | 2 |
| NA | Missing | 4139 | 4139 | 0 |

### INDFMPIR

- CDC label: Ratio of family income to poverty
- CDC file: DEMO_L
- CDC target population: "Both males and females 0 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 2041 of 11933 (17.1%); frame 738 of 5767 (12.8%)
- Distinct non-missing values: full 471; frame 462

| Set | min | median | mean | max |
|---|---|---|---|---|
| full (n non-missing = 9892) | 0 | 2.5 | 2.708 | 5 |
| frame (n non-missing = 5029) | 0 | 2.86 | 2.948 | 5 |

CDC value table (as printed; Count = CDC's count in its own file):

| code | desc | n | skip |
|---|---|---|---|
| 0 to 4.99 | Range of Values | 7743 |  |
| 5 | Value greater than or equal to 5.00 | 2149 |  |
| . | Missing | 2041 |  |

### WTMEC2YR

- CDC label: Full sample 2-year MEC exam weight
- CDC file: DEMO_L
- CDC target population: "Both males and females 0 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 0 of 11933 (0.0%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 8138; frame 5484

| Set | min | median | mean | max |
|---|---|---|---|---|
| full (n non-missing = 11933) | 0 | 21717.85 | 27404.14 | 227108.3 |
| frame (n non-missing = 5767) | 4581.595 | 31890.7 | 40408.58 | 227108.3 |

CDC value table (as printed; Count = CDC's count in its own file):

| code | desc | n | skip |
|---|---|---|---|
| 4581.595095 to 227108.296958 | Range of Values | 8860 |  |
| 0 | Not MEC Examined | 3073 |  |
| . | Missing | 0 |  |

### WTPH2YR

- CDC label: Phlebotomy 2 Year Weight
- CDC file: GHB_L
- CDC target population: "Both males and females 12 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 4734 of 11933 (39.7%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 6600; frame 5690

| Set | min | median | mean | max |
|---|---|---|---|---|
| full (n non-missing = 7199) | 0 | 31031.85 | 38893.26 | 241728.9 |
| frame (n non-missing = 5767) | 4391.822 | 33351.36 | 42331.58 | 241728.9 |

CDC value table (as printed; Count = CDC's count in its own file):

| code | desc | n | skip |
|---|---|---|---|
| 4391.8220579 to 241728.85724 | Range of Values | 6750 |  |
| 0 | No blood sample provided | 449 |  |
| . | Missing | 0 |  |

### SDMVPSU

- CDC label: Masked variance pseudo-PSU
- CDC file: DEMO_L
- CDC target population: "Both males and females 0 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 0 of 11933 (0.0%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 2; frame 2

Every code (CDC_count = count printed by CDC; Count_full = joined file, 11,933 rows; Count_frame = the 20+ with HbA1c frame):

| Code | CDC_meaning | CDC_count | Count_full | Count_frame |
|---|---|---|---|---|
| 1 | (within CDC row "1 to 2 Range of Values") | - | 6065 | 2952 |
| 2 | (within CDC row "1 to 2 Range of Values") | - | 5868 | 2815 |
| NA | Missing | 0 | 0 | 0 |

### SDMVSTRA

- CDC label: Masked variance pseudo-stratum
- CDC file: DEMO_L
- CDC target population: "Both males and females 0 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 0 of 11933 (0.0%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 15; frame 15

| Set | min | median | mean | max |
|---|---|---|---|---|
| full (n non-missing = 11933) | 173 | 180 | 179.918 | 187 |
| frame (n non-missing = 5767) | 173 | 180 | 179.686 | 187 |

CDC value table (as printed; Count = CDC's count in its own file):

| code | desc | n | skip |
|---|---|---|---|
| 173 to 187 | Range of Values | 11933 |  |
| . | Missing | 0 |  |

### DIQ010

- CDC label: Doctor told you have diabetes
- CDC file: DIQ_L
- CDC target population: "Both males and females 1 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 193 of 11933 (1.6%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 4; frame 3

Every code (CDC_count = count printed by CDC; Count_full = joined file, 11,933 rows; Count_frame = the 20+ with HbA1c frame):

| Code | CDC_meaning | CDC_count | Count_full | Count_frame |
|---|---|---|---|---|
| 1 | Yes | 1081 | 1081 | 819 |
| 2 | No | 10371 | 10371 | 4735 |
| 3 | Borderline | 284 | 284 | 213 |
| 7 | Refused | 0 | 0 | 0 |
| 9 | Don't know | 4 | 4 | 0 |
| NA | Missing | 4 | 193 | 0 |

### DIQ160

- CDC label: Ever told you have prediabetes
- CDC file: DIQ_L
- CDC target population: "Both males and females 12 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 3911 of 11933 (32.8%); frame 1034 of 5767 (17.9%)
- Distinct non-missing values: full 3; frame 3

Every code (CDC_count = count printed by CDC; Count_full = joined file, 11,933 rows; Count_frame = the 20+ with HbA1c frame):

| Code | CDC_meaning | CDC_count | Count_full | Count_frame |
|---|---|---|---|---|
| 1 | Yes | 918 | 918 | 691 |
| 2 | No | 7089 | 7089 | 4034 |
| 7 | Refused | 0 | 0 | 0 |
| 9 | Don't know | 15 | 15 | 8 |
| NA | Missing | 3722 | 3911 | 1034 |

### DIQ050

- CDC label: Taking insulin now
- CDC file: DIQ_L
- CDC target population: "Both males and females 1 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 10852 of 11933 (90.9%); frame 4948 of 5767 (85.8%)
- Distinct non-missing values: full 2; frame 2

Every code (CDC_count = count printed by CDC; Count_full = joined file, 11,933 rows; Count_frame = the 20+ with HbA1c frame):

| Code | CDC_meaning | CDC_count | Count_full | Count_frame |
|---|---|---|---|---|
| 1 | Yes | 344 | 344 | 262 |
| 2 | No | 737 | 737 | 557 |
| 7 | Refused | 0 | 0 | 0 |
| 9 | Don't know | 0 | 0 | 0 |
| NA | Missing | 10663 | 10852 | 4948 |

### DIQ070

- CDC label: Take diabetic pills to lower blood sugar
- CDC file: DIQ_L
- CDC target population: "Both males and females 1 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 9652 of 11933 (80.9%); frame 4044 of 5767 (70.1%)
- Distinct non-missing values: full 3; frame 3

Every code (CDC_count = count printed by CDC; Count_full = joined file, 11,933 rows; Count_frame = the 20+ with HbA1c frame):

| Code | CDC_meaning | CDC_count | Count_full | Count_frame |
|---|---|---|---|---|
| 1 | Yes | 885 | 885 | 677 |
| 2 | No | 1389 | 1389 | 1042 |
| 7 | Refused | 0 | 0 | 0 |
| 9 | Don't know | 7 | 7 | 4 |
| NA | Missing | 9463 | 9652 | 4044 |

### LBXGH

- CDC label: Glycohemoglobin (%)
- CDC file: GHB_L
- CDC target population: "Both males and females 12 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 5218 of 11933 (43.7%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 101; frame 100

| Set | min | median | mean | max |
|---|---|---|---|---|
| full (n non-missing = 6715) | 3.2 | 5.5 | 5.709 | 17.1 |
| frame (n non-missing = 5767) | 3.2 | 5.5 | 5.788 | 17.1 |

CDC value table (as printed; Count = CDC's count in its own file):

| code | desc | n | skip |
|---|---|---|---|
| 3.2 to 17.1 | Range of Values | 6715 |  |
| 0 | No Lab Result | 0 |  |
| . | Missing | 484 |  |

### BMXBMI

- CDC label: Body Mass Index (kg/m**2)
- CDC file: BMX_L
- CDC target population: "Both males and females 2 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 3462 of 11933 (29.0%); frame 81 of 5767 (1.4%)
- Distinct non-missing values: full 451; frame 408

| Set | min | median | mean | max |
|---|---|---|---|---|
| full (n non-missing = 8471) | 11.1 | 26.4 | 27.247 | 74.8 |
| frame (n non-missing = 5686) | 11.1 | 28.5 | 29.82 | 74.8 |

CDC value table (as printed; Count = CDC's count in its own file):

| code | desc | n | skip |
|---|---|---|---|
| 11.1 to 74.8 | Range of Values | 8471 |  |
| . | Missing | 389 |  |

### HIQ011

- CDC label: Covered by health insurance
- CDC file: HIQ_L
- CDC target population: "Both males and females 0 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 23 of 11933 (0.2%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 4; frame 4

Every code (CDC_count = count printed by CDC; Count_full = joined file, 11,933 rows; Count_frame = the 20+ with HbA1c frame):

| Code | CDC_meaning | CDC_count | Count_full | Count_frame |
|---|---|---|---|---|
| 1 | Yes | 11007 | 11007 | 5283 |
| 2 | No | 864 | 864 | 475 |
| 7 | Refused | 10 | 10 | 2 |
| 9 | Don't know | 29 | 29 | 7 |
| NA | Missing | 23 | 23 | 0 |

### HUQ030

- CDC label: Routine place to go for healthcare
- CDC file: HUQ_L
- CDC target population: "Both males and females 0 YEARS - 150 YEARS"
- Stored as: numeric (double)
- Missing: full 0 of 11933 (0.0%); frame 0 of 5767 (0.0%)
- Distinct non-missing values: full 5; frame 4

Every code (CDC_count = count printed by CDC; Count_full = joined file, 11,933 rows; Count_frame = the 20+ with HbA1c frame):

| Code | CDC_meaning | CDC_count | Count_full | Count_frame |
|---|---|---|---|---|
| 1 | Yes | 10645 | 10645 | 5094 |
| 2 | There is no place | 1221 | 1221 | 638 |
| 3 | There is more than one place | 57 | 57 | 34 |
| 7 | Refused | 4 | 4 | 1 |
| 9 | Don't know | 6 | 6 | 0 |
| NA | Missing | 0 | 0 | 0 |

## 3. Every other column in the seven files

89 columns besides the 18 project variables (share missing is out of 11933 joined rows; includes people with no row in the source file).

| Column | File | Stored_as | Label_in_XPT | In_CDC_codebook | Missing_full_n | Missing_full_pct |
|---|---|---|---|---|---|---|
| SDDSRVYR | DEMO_L | numeric | Data release cycle | yes | 0 | 0.0 |
| RIDSTATR | DEMO_L | numeric | Interview/Examination status | yes | 0 | 0.0 |
| RIDAGEMN | DEMO_L | numeric | Age in months at screening - 0 to 24 mos | yes | 11556 | 96.8 |
| RIDRETH1 | DEMO_L | numeric | Race/Hispanic origin | yes | 0 | 0.0 |
| RIDEXMON | DEMO_L | numeric | Six-month time period | yes | 3073 | 25.8 |
| RIDEXAGM | DEMO_L | numeric | Age in months at exam - 0 to 19 years | yes | 9146 | 76.6 |
| DMQMILIZ | DEMO_L | numeric | Served active duty in US Armed Forces | yes | 3632 | 30.4 |
| DMDBORN4 | DEMO_L | numeric | Country of birth | yes | 19 | 0.2 |
| DMDYRUSR | DEMO_L | numeric | Length of time in US | yes | 10058 | 84.3 |
| DMDMARTZ | DEMO_L | numeric | Marital status | yes | 4141 | 34.7 |
| RIDEXPRG | DEMO_L | numeric | Pregnancy status at exam | yes | 10430 | 87.4 |
| DMDHHSIZ | DEMO_L | numeric | Total number of people in the Household | yes | 0 | 0.0 |
| DMDHRGND | DEMO_L | numeric | HH ref person’s gender | yes | 7818 | 65.5 |
| DMDHRAGZ | DEMO_L | numeric | HH ref person’s age in years | yes | 7809 | 65.4 |
| DMDHREDZ | DEMO_L | numeric | HH ref person’s education level | yes | 8187 | 68.6 |
| DMDHRMAZ | DEMO_L | numeric | HH ref person’s marital status | yes | 7913 | 66.3 |
| DMDHSEDZ | DEMO_L | numeric | HH ref person’s spouse’s education level | yes | 9806 | 82.2 |
| WTINT2YR | DEMO_L | numeric | Full sample 2-year interview weight | yes | 0 | 0.0 |
| DID040 | DIQ_L | numeric | Age when first told you had diabetes | yes | 10852 | 90.9 |
| DIQ180 | DIQ_L | numeric | Had blood tested past three years | yes | 3629 | 30.4 |
| DID060 | DIQ_L | numeric | How long taking insulin | yes | 11590 | 97.1 |
| DIQ060U | DIQ_L | numeric | Unit of measure (month/year) | yes | 11601 | 97.2 |
| BMDSTATS | BMX_L | numeric | Body Measures Component Status Code | yes | 3073 | 25.8 |
| BMXWT | BMX_L | numeric | Weight (kg) | yes | 3179 | 26.6 |
| BMIWT | BMX_L | numeric | Weight Comment | yes | 11588 | 97.1 |
| BMXRECUM | BMX_L | numeric | Recumbent Length (cm) | yes | 11479 | 96.2 |
| BMIRECUM | BMX_L | numeric | Recumbent Length Comment | yes | 11915 | 99.8 |
| BMXHEAD | BMX_L | numeric | Head Circumference (cm) | yes | 11863 | 99.4 |
| BMIHEAD | BMX_L | numeric | Head Circumference Comment | yes | 11933 | 100.0 |
| BMXHT | BMX_L | numeric | Standing Height (cm) | yes | 3434 | 28.8 |
| BMIHT | BMX_L | numeric | Standing Height Comment | yes | 11799 | 98.9 |
| BMDBMIC | BMX_L | numeric | BMI Category - Children/Youth | yes | 9441 | 79.1 |
| BMXLEG | BMX_L | numeric | Upper Leg Length (cm) | yes | 4598 | 38.5 |
| BMILEG | BMX_L | numeric | Upper Leg Length Comment | yes | 11537 | 96.7 |
| BMXARML | BMX_L | numeric | Upper Arm Length (cm) | yes | 3365 | 28.2 |
| BMIARML | BMX_L | numeric | Upper Arm Length Comment | yes | 11733 | 98.3 |
| BMXARMC | BMX_L | numeric | Arm Circumference (cm) | yes | 3371 | 28.2 |
| BMIARMC | BMX_L | numeric | Arm Circumference Comment | yes | 11728 | 98.3 |
| BMXWAIST | BMX_L | numeric | Waist Circumference (cm) | yes | 3743 | 31.4 |
| BMIWAIST | BMX_L | numeric | Waist Circumference Comment | yes | 11586 | 97.1 |
| BMXHIP | BMX_L | numeric | Hip Circumference (cm) | yes | 5157 | 43.2 |
| BMIHIP | BMX_L | numeric | Hip Circumference Comment | yes | 11572 | 97.0 |
| HIQ032A | HIQ_L | numeric | Covered by private insurance | yes | 5986 | 50.2 |
| HIQ032B | HIQ_L | numeric | Covered by Medicare | yes | 9157 | 76.7 |
| HIQ032C | HIQ_L | numeric | Covered by Medi-Gap | yes | 11732 | 98.3 |
| HIQ032D | HIQ_L | numeric | Covered by Medicaid | yes | 9368 | 78.5 |
| HIQ032E | HIQ_L | numeric | Covered by CHIP | yes | 11839 | 99.2 |
| HIQ032F | HIQ_L | numeric | Covered by military health care | yes | 11563 | 96.9 |
| HIQ032H | HIQ_L | numeric | Covered by state-sponsored health plan | yes | 10813 | 90.6 |
| HIQ032I | HIQ_L | numeric | Covered by other government insurance | yes | 11482 | 96.2 |
| HIQ210 | HIQ_L | numeric | Time when no insurance in past year? | yes | 928 | 7.8 |
| HUQ010 | HUQ_L | numeric | General health condition | yes | 0 | 0.0 |
| HUQ042 | HUQ_L | numeric | Type place most often go for healthcare | yes | 1231 | 10.3 |
| HUQ055 | HUQ_L | numeric | Past 12 months had video conf w/Dr? | yes | 0 | 0.0 |
| HUQ090 | HUQ_L | numeric | Seen mental health professional/past yr | yes | 764 | 6.4 |
| MCQ010 | MCQ_L | numeric | Ever been told you have asthma | yes | 190 | 1.6 |
| MCQ035 | MCQ_L | numeric | Still have asthma | yes | 9987 | 83.7 |
| MCQ040 | MCQ_L | numeric | Had asthma attack in past year | yes | 10714 | 89.8 |
| MCQ050 | MCQ_L | numeric | Emergency care visit for asthma/past yr | yes | 10714 | 89.8 |
| AGQ030 | MCQ_L | numeric | Did SP have episode of hay fever/past yr | yes | 190 | 1.6 |
| MCQ053 | MCQ_L | numeric | Taking treatment for anemia/past 3 mos | yes | 192 | 1.6 |
| MCQ149 | MCQ_L | numeric | Menstrual periods started yet? | yes | 11499 | 96.4 |
| MCQ160A | MCQ_L | numeric | Doctor ever said you had arthritis | UNDOCUMENTED | 4126 | 34.6 |
| MCQ195 | MCQ_L | numeric | Which type of arthritis was it? | yes | 9401 | 78.8 |
| MCQ160B | MCQ_L | numeric | Ever told had congestive heart failure | UNDOCUMENTED | 4125 | 34.6 |
| MCQ160C | MCQ_L | numeric | Ever told you had coronary heart disease | UNDOCUMENTED | 4126 | 34.6 |
| MCQ160D | MCQ_L | numeric | Ever told you had angina/angina pectoris | UNDOCUMENTED | 4125 | 34.6 |
| MCQ160E | MCQ_L | numeric | Ever told you had heart attack | UNDOCUMENTED | 4126 | 34.6 |
| MCQ160F | MCQ_L | numeric | Ever told you had a stroke | UNDOCUMENTED | 4127 | 34.6 |
| MCQ160M | MCQ_L | numeric | Ever told you had thyroid problem | UNDOCUMENTED | 4127 | 34.6 |
| MCQ170M | MCQ_L | numeric | Do you still have thyroid problem | UNDOCUMENTED | 10880 | 91.2 |
| MCQ160P | MCQ_L | numeric | Ever told you had COPD, emphysema, ChB | UNDOCUMENTED | 4126 | 34.6 |
| MCQ160L | MCQ_L | numeric | Ever told you had any liver condition | UNDOCUMENTED | 4126 | 34.6 |
| MCQ170L | MCQ_L | numeric | Do you still have a liver condition | UNDOCUMENTED | 11508 | 96.4 |
| MCQ500 | MCQ_L | numeric | Ever told you had any liver condition | yes | 10355 | 86.8 |
| MCQ510A | MCQ_L | numeric | Liver condition: Fatty liver | UNDOCUMENTED | 11673 | 97.8 |
| MCQ510B | MCQ_L | numeric | Liver condition: Liver fibrosis | UNDOCUMENTED | 11929 | 100.0 |
| MCQ510C | MCQ_L | numeric | Liver condition: Liver cirrhosis | UNDOCUMENTED | 11886 | 99.6 |
| MCQ510D | MCQ_L | numeric | Liver condition: Viral hepatitis | UNDOCUMENTED | 11871 | 99.5 |
| MCQ510E | MCQ_L | numeric | Liver condition: Autoimmune hepatitis | UNDOCUMENTED | 11917 | 99.9 |
| MCQ510F | MCQ_L | numeric | Liver condition: Other liver disease | UNDOCUMENTED | 11854 | 99.3 |
| MCQ550 | MCQ_L | numeric | Has DR ever said you have gallstones | yes | 4126 | 34.6 |
| MCQ560 | MCQ_L | numeric | Ever had gallbladder surgery? | yes | 4126 | 34.6 |
| MCQ220 | MCQ_L | numeric | Ever told you had cancer or malignancy | yes | 4126 | 34.6 |
| MCQ230A | MCQ_L | numeric | 1st cancer - what kind was it? | UNDOCUMENTED | 10764 | 90.2 |
| MCQ230B | MCQ_L | numeric | 2nd cancer - what kind was it? | UNDOCUMENTED | 11774 | 98.7 |
| MCQ230C | MCQ_L | numeric | 3rd cancer - what kind was it? | UNDOCUMENTED | 11907 | 99.8 |
| MCQ230D | MCQ_L | numeric | More than 3 kinds of cancer | UNDOCUMENTED | 11931 | 100.0 |
| OSQ230 | MCQ_L | numeric | Any metal objects inside your body? | yes | 6210 | 52.0 |

## 4. Problems found

Counts are on the frame (adults 20+ with non-missing LBXGH, N = 5767) unless the line says otherwise. Examples are the first three matching rows by file order (SEQN with the relevant columns); NA = blank in the data.

Refused/don't-know definitions per categorical variable (from the CDC codebook):

- RIAGENDR: CDC refused/don't-know codes = none listed
- RIDRETH3: CDC refused/don't-know codes = none listed; code 7 here is the CDC category "Other Race - Including Multi-Racial", not a refusal
- DMDEDUC2: CDC refused/don't-know codes = 7/9
- DIQ010: CDC refused/don't-know codes = 7/9
- DIQ050: CDC refused/don't-know codes = 7/9
- DIQ070: CDC refused/don't-know codes = 7/9
- DIQ160: CDC refused/don't-know codes = 7/9
- HIQ011: CDC refused/don't-know codes = 7/9
- HUQ030: CDC refused/don't-know codes = 7/9
- SDMVPSU: CDC refused/don't-know codes = none listed

### Summary

| No | Problem | Count_on_frame |
|---|---|---|
| 1 | Duplicated SEQN (rows of the frame whose SEQN appears more than once in the joined file) | 0 |
| 2 | LBXGH (HbA1c) outside 3-20 | 0 |
| 3 | BMXBMI outside 12-80 (non-missing values only) | 1 |
| 4 | RIDAGEYR = 80 (top-coded: CDC "80 years of age and over") | 321 |
| 5 | INDFMPIR = 5.0 (top-coded: CDC "Value greater than or equal to 5.00") | 1288 |
| 6 | INDFMPIR = 0 exactly (informational) | 47 |
| 7 | WTMEC2YR = 0 (CDC: "Not MEC Examined") or missing | 0 |
| 8 | WTPH2YR missing or 0 | 0 |
| 9 | SDMVPSU outside 1-2 or SDMVSTRA missing | 0 |
| 10 | RIAGENDR refused / don't know codes (7/9/77/99/777/999) | 0 |
| 11 | RIDRETH3 refused / don't know codes (9/77/99/777/999) | 0 |
| 12 | DMDEDUC2 refused / don't know codes (7/9/77/99/777/999) | 2 |
| 13 | DIQ010 refused / don't know codes (7/9/77/99/777/999) | 0 |
| 14 | DIQ050 refused / don't know codes (7/9/77/99/777/999) | 0 |
| 15 | DIQ070 refused / don't know codes (7/9/77/99/777/999) | 4 |
| 16 | DIQ160 refused / don't know codes (7/9/77/99/777/999) | 8 |
| 17 | HIQ011 refused / don't know codes (7/9/77/99/777/999) | 9 |
| 18 | HUQ030 refused / don't know codes (7/9/77/99/777/999) | 1 |
| 19 | SDMVPSU refused / don't know codes (7/9/77/99/777/999) | 0 |
| 20 | DIQ010 = 3 (CDC: "Borderline") | 213 |
| 21 | DIQ010 missing (person has no row in DIQ_L) | 0 |
| 22 | DIQ050 answered (not NA) although DIQ010 is not 1 (Yes) | 0 |
| 23 | DIQ050 missing (NA) although DIQ010 = 1 (Yes) | 0 |
| 24 | DIQ070 answered (not NA) although DIQ010 is not 1 (Yes) | 904 |
| 25 | DIQ070 missing (NA) although DIQ010 = 1 (Yes) | 0 |
| 26 | DIQ160 answered (not NA) although DIQ010 is not 1 (Yes) | 4733 |
| 27 | DIQ160 missing (NA) although DIQ010 = 1 (Yes) | 819 |
| 28 | DIQ160 missing (NA) although DIQ010 = 2 (No) or 3 (Borderline) | 215 |
| 29 | DIQ070 missing (NA) although DIQ010 = 3 (Borderline) | 0 |
| 30 | DIQ070 answered (not NA) while DIQ050 = 1 (Yes insulin) | 262 |
| 31 | DIQ070 missing (NA) while DIQ050 = 2 (No insulin) | 0 |
| 32 | HUQ030 = 3 (CDC: "There is more than one place") | 34 |
| 33 | HIQ011 missing (NA) | 0 |
| 34 | INDFMPIR missing (NA) | 738 |
| 35 | BMXBMI missing (NA) | 81 |
| 36 | DMDEDUC2 missing (NA) in the 20+ frame (CDC target: 20 years and over) | 0 |
| 37 | Categorical project variables stored as numeric doubles (count = number of variables, not rows) | 9 |
| 38 | Columns in the seven files with no entry in the CDC codebooks (count = columns, not rows) | 21 |
| 39 | Observed codes absent from the CDC value table, and codes whose CDC count differs from the joined-file count (full file) | 4 |

### Detail

#### 1. Duplicated SEQN (rows of the frame whose SEQN appears more than once in the joined file)

- Count on frame: 0 of 5767 (0.0%)
- Duplicated SEQN rows per raw file: DEMO_L 0, DIQ_L 0, GHB_L 0, BMX_L 0, HIQ_L 0, HUQ_L 0, MCQ_L 0; in joined file: 0; missing SEQN in joined file: 0.

Examples: none (count is zero or not row-based).

#### 2. LBXGH (HbA1c) outside 3-20

- Count on frame: 0 of 5767 (0.0%)
- Frame LBXGH range: 3.2 to 17.1.

Examples: none (count is zero or not row-based).

#### 3. BMXBMI outside 12-80 (non-missing values only)

- Count on frame: 1 of 5767 (0.0%)
- Frame BMXBMI range: 11.1 to 74.8.

Examples (up to three rows):

| SEQN | BMXBMI |
|---|---|
| 141941 | 11.1 |

#### 4. RIDAGEYR = 80 (top-coded: CDC "80 years of age and over")

- Count on frame: 321 of 5767 (5.6%)
- Frame RIDAGEYR range: 20 to 80.

Examples (up to three rows):

| SEQN | RIDAGEYR |
|---|---|
| 130408 | 80 |
| 130431 | 80 |
| 130533 | 80 |

#### 5. INDFMPIR = 5.0 (top-coded: CDC "Value greater than or equal to 5.00")

- Count on frame: 1288 of 5767 (22.3%)
- Frame rows with INDFMPIR > 5: 0.

Examples (up to three rows):

| SEQN | INDFMPIR |
|---|---|
| 130378 | 5 |
| 130379 | 5 |
| 130389 | 5 |

#### 6. INDFMPIR = 0 exactly (informational)

- Count on frame: 47 of 5767 (0.8%)

Examples (up to three rows):

| SEQN | INDFMPIR |
|---|---|
| 130754 | 0 |
| 130777 | 0 |
| 130828 | 0 |

#### 7. WTMEC2YR = 0 (CDC: "Not MEC Examined") or missing

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 8. WTPH2YR missing or 0

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 9. SDMVPSU outside 1-2 or SDMVSTRA missing

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 10. RIAGENDR refused / don't know codes (7/9/77/99/777/999)

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 11. RIDRETH3 refused / don't know codes (9/77/99/777/999)

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 12. DMDEDUC2 refused / don't know codes (7/9/77/99/777/999)

- Count on frame: 2 of 5767 (0.0%)

Examples (up to three rows):

| SEQN | DMDEDUC2 |
|---|---|
| 131639 | 9 |
| 138757 | 9 |

#### 13. DIQ010 refused / don't know codes (7/9/77/99/777/999)

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 14. DIQ050 refused / don't know codes (7/9/77/99/777/999)

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 15. DIQ070 refused / don't know codes (7/9/77/99/777/999)

- Count on frame: 4 of 5767 (0.1%)

Examples (up to three rows):

| SEQN | DIQ070 |
|---|---|
| 135977 | 9 |
| 139368 | 9 |
| 139413 | 9 |

#### 16. DIQ160 refused / don't know codes (7/9/77/99/777/999)

- Count on frame: 8 of 5767 (0.1%)

Examples (up to three rows):

| SEQN | DIQ160 |
|---|---|
| 131215 | 9 |
| 131244 | 9 |
| 133686 | 9 |

#### 17. HIQ011 refused / don't know codes (7/9/77/99/777/999)

- Count on frame: 9 of 5767 (0.2%)

Examples (up to three rows):

| SEQN | HIQ011 |
|---|---|
| 132957 | 9 |
| 133969 | 9 |
| 134314 | 9 |

#### 18. HUQ030 refused / don't know codes (7/9/77/99/777/999)

- Count on frame: 1 of 5767 (0.0%)

Examples (up to three rows):

| SEQN | HUQ030 |
|---|---|
| 134262 | 7 |

#### 19. SDMVPSU refused / don't know codes (7/9/77/99/777/999)

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 20. DIQ010 = 3 (CDC: "Borderline")

- Count on frame: 213 of 5767 (3.7%)

Examples (up to three rows):

| SEQN | DIQ010 |
|---|---|
| 130450 | 3 |
| 130562 | 3 |
| 130593 | 3 |

#### 21. DIQ010 missing (person has no row in DIQ_L)

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 22. DIQ050 answered (not NA) although DIQ010 is not 1 (Yes)

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 23. DIQ050 missing (NA) although DIQ010 = 1 (Yes)

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 24. DIQ070 answered (not NA) although DIQ010 is not 1 (Yes)

- Count on frame: 904 of 5767 (15.7%)

Examples (up to three rows):

| SEQN | DIQ010 | DIQ070 |
|---|---|---|
| 130389 | 2 | 2 |
| 130397 | 2 | 2 |
| 130422 | 2 | 2 |

#### 25. DIQ070 missing (NA) although DIQ010 = 1 (Yes)

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 26. DIQ160 answered (not NA) although DIQ010 is not 1 (Yes)

- Count on frame: 4733 of 5767 (82.1%)

Examples (up to three rows):

| SEQN | DIQ010 | DIQ160 |
|---|---|---|
| 130378 | 2 | 2 |
| 130379 | 2 | 2 |
| 130386 | 2 | 2 |

#### 27. DIQ160 missing (NA) although DIQ010 = 1 (Yes)

- Count on frame: 819 of 5767 (14.2%)

Examples (up to three rows):

| SEQN | DIQ010 | DIQ160 |
|---|---|---|
| 130380 | 1 | NA |
| 130415 | 1 | NA |
| 130431 | 1 | NA |

#### 28. DIQ160 missing (NA) although DIQ010 = 2 (No) or 3 (Borderline)

- Count on frame: 215 of 5767 (3.7%)

Examples (up to three rows):

| SEQN | DIQ010 | DIQ160 |
|---|---|---|
| 130450 | 3 | NA |
| 130562 | 3 | NA |
| 130593 | 3 | NA |

#### 29. DIQ070 missing (NA) although DIQ010 = 3 (Borderline)

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 30. DIQ070 answered (not NA) while DIQ050 = 1 (Yes insulin)

- Count on frame: 262 of 5767 (4.5%)

Examples (up to three rows):

| SEQN | DIQ010 | DIQ050 | DIQ070 |
|---|---|---|---|
| 130415 | 1 | 1 | 1 |
| 130434 | 1 | 1 | 1 |
| 130475 | 1 | 1 | 2 |

#### 31. DIQ070 missing (NA) while DIQ050 = 2 (No insulin)

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 32. HUQ030 = 3 (CDC: "There is more than one place")

- Count on frame: 34 of 5767 (0.6%)

Examples (up to three rows):

| SEQN | HUQ030 |
|---|---|
| 131312 | 3 |
| 131681 | 3 |
| 131804 | 3 |

#### 33. HIQ011 missing (NA)

- Count on frame: 0 of 5767 (0.0%)

Examples: none (count is zero or not row-based).

#### 34. INDFMPIR missing (NA)

- Count on frame: 738 of 5767 (12.8%)

Examples (up to three rows):

| SEQN | INDFMPIR | RIDAGEYR |
|---|---|---|
| 130416 | NA | 59 |
| 130466 | NA | 69 |
| 130478 | NA | 69 |

#### 35. BMXBMI missing (NA)

- Count on frame: 81 of 5767 (1.4%)

Examples (up to three rows):

| SEQN | BMXBMI | WTMEC2YR |
|---|---|---|
| 130402 | NA | 42359.330353 |
| 130664 | NA | 50118.126101 |
| 130914 | NA | 17222.089844 |

#### 36. DMDEDUC2 missing (NA) in the 20+ frame (CDC target: 20 years and over)

- Count on frame: 0 of 5767 (0.0%)
- In the full joined file: DMDEDUC2 non-missing among RIDAGEYR < 20: 0; missing among RIDAGEYR >= 20: 15; missing among RIDAGEYR < 20: 4124 of 4124.

Examples: none (count is zero or not row-based).

#### 37. Categorical project variables stored as numeric doubles (count = number of variables, not rows)

- Count on frame: 9 of 5767 (0.2%)
- Stored as double (class numeric): RIAGENDR, RIDRETH3, DMDEDUC2, DIQ010, DIQ160, DIQ050, DIQ070, HIQ011, HUQ030. Also numeric: SDMVPSU (design identifier), SDMVSTRA (design identifier), SEQN (identifier). Character columns in the joined file: none. Sample rows below show the stored values.

Examples (up to three rows):

| SEQN | RIAGENDR | RIDRETH3 | DMDEDUC2 | DIQ010 | DIQ160 | DIQ050 |
|---|---|---|---|---|---|---|
| 130378 | 1 | 6 | 5 | 2 | 2 | NA |
| 130379 | 1 | 3 | 5 | 2 | 2 | NA |
| 130380 | 2 | 2 | 3 | 1 | NA | 2 |

#### 38. Columns in the seven files with no entry in the CDC codebooks (count = columns, not rows)

- Count on frame: 21 of 5767 (0.4%)
- Project variables with no codebook entry: none. All columns without entry: MCQ160A, MCQ160B, MCQ160C, MCQ160D, MCQ160E, MCQ160F, MCQ160M, MCQ170M, MCQ160P, MCQ160L, MCQ170L, MCQ510A, MCQ510B, MCQ510C, MCQ510D, MCQ510E, MCQ510F, MCQ230A, MCQ230B, MCQ230C, MCQ230D.

Examples: none (count is zero or not row-based).

#### 39. Observed codes absent from the CDC value table, and codes whose CDC count differs from the joined-file count (full file)

- Count on frame: 4 of 5767 (0.1%)
- Count = number of variables with at least one such code. Table shows every categorical project variable (blank = none). "NA" in the last column means the CDC "Missing" row count differs from the joined-file NA count (the joined file adds people with no row in the source file, e.g. 189 people absent from DIQ_L).

Examples (up to three rows):

| Variable | Observed_codes_not_in_CDC_table | Codes_where_CDC_count_differs_from_joined_count |
|---|---|---|
| RIAGENDR |  |  |
| RIDRETH3 |  |  |
| DMDEDUC2 |  |  |
| DIQ010 |  | NA |
| DIQ160 |  | NA |
| DIQ050 |  | NA |
| DIQ070 |  | NA |
| HIQ011 |  |  |
| HUQ030 |  |  |

### Skip-pattern structure (codebook and observed)

The CDC codebooks give a target population (age range) and a "Skip to Item" column for each variable; they do not state in words which earlier answer routes a person to DIQ050, DIQ070 or DIQ160. Quoted as printed:

**DIQ010** (Doctor told you have diabetes)
- CDC target population: "Both males and females 1 YEARS - 150 YEARS"
- CDC value table with the Skip to Item column as printed:

| code | desc | n | skip |
|---|---|---|---|
| 1 | Yes | 1081 |  |
| 2 | No | 10371 | DIQ159 |
| 3 | Borderline | 284 | DIQ159 |
| 7 | Refused | 0 | DIQ159 |
| 9 | Don't know | 4 | DIQ159 |
| . | Missing | 4 |  |

**DIQ050** (Taking insulin now)
- CDC target population: "Both males and females 1 YEARS - 150 YEARS"
- CDC value table with the Skip to Item column as printed:

| code | desc | n | skip |
|---|---|---|---|
| 1 | Yes | 344 |  |
| 2 | No | 737 | DIQ065 |
| 7 | Refused | 0 | DIQ065 |
| 9 | Don't know | 0 | DIQ065 |
| . | Missing | 10663 |  |

**DIQ070** (Take diabetic pills to lower blood sugar)
- CDC target population: "Both males and females 1 YEARS - 150 YEARS"
- CDC value table with the Skip to Item column as printed:

| code | desc | n | skip |
|---|---|---|---|
| 1 | Yes | 885 |  |
| 2 | No | 1389 |  |
| 7 | Refused | 0 |  |
| 9 | Don't know | 7 |  |
| . | Missing | 9463 |  |

**DIQ160** (Ever told you have prediabetes)
- CDC target population: "Both males and females 12 YEARS - 150 YEARS"
- CDC value table with the Skip to Item column as printed:

| code | desc | n | skip |
|---|---|---|---|
| 1 | Yes | 918 |  |
| 2 | No | 7089 |  |
| 7 | Refused | 0 |  |
| 9 | Don't know | 15 |  |
| . | Missing | 3722 |  |

**DMDEDUC2** (Education level - Adults 20+)
- CDC target population: "Both males and females 20 YEARS - 150 YEARS"
- CDC value table with the Skip to Item column as printed:

| code | desc | n | skip |
|---|---|---|---|
| 1 | Less than 9th grade | 373 |  |
| 2 | 9-11th grade (Includes 12th grade with no diploma) | 666 |  |
| 3 | High school graduate/GED or equivalent | 1749 |  |
| 4 | Some college or AA degree | 2370 |  |
| 5 | College graduate or above | 2625 |  |
| 7 | Refused | 0 |  |
| 9 | Don't know | 11 |  |
| . | Missing | 4139 |  |

Observed cross-tabs on the frame (rows = DIQ010 code, NA = blank):

| DIQ010 (rows) | DIQ050=1 | DIQ050=2 | DIQ050=NA |
|---|---|---|---|
| 1 | 262 | 557 | 0 |
| 2 | 0 | 0 | 4735 |
| 3 | 0 | 0 | 213 |

| DIQ010 (rows) | DIQ070=1 | DIQ070=2 | DIQ070=9 | DIQ070=NA |
|---|---|---|---|---|
| 1 | 592 | 224 | 3 | 0 |
| 2 | 41 | 650 | 0 | 4044 |
| 3 | 44 | 168 | 1 | 0 |

| DIQ010 (rows) | DIQ160=1 | DIQ160=2 | DIQ160=9 | DIQ160=NA |
|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 819 |
| 2 | 691 | 4034 | 8 | 2 |
| 3 | 0 | 0 | 0 | 213 |

DIQ050 by DIQ070 on the frame:

| DIQ050 (rows) | DIQ070=1 | DIQ070=2 | DIQ070=9 | DIQ070=NA |
|---|---|---|---|---|
| 1 | 160 | 101 | 1 | 0 |
| 2 | 432 | 123 | 2 | 0 |
| NA | 85 | 818 | 1 | 4044 |

Observed in the full joined file (all ages), non-NA counts by age group:

| Variable | Age_under_12 | Age_12_to_19 | Age_20_plus |
|---|---|---|---|
| DIQ050 | 2 | 9 | 1070 |
| DIQ070 | 2 | 62 | 2217 |
| DIQ160 | 0 | 1557 | 6465 |
| DMDEDUC2 | 0 | 0 | 7794 |

## 5. Complete-case loss on the frame

Complete case on: RIDAGEYR, RIAGENDR, RIDRETH3, INDFMPIR, BMXBMI, HIQ011, HUQ030, DIQ010 (yes/no). "Strict" treats a row as incomplete if the value is NA or is not a substantive yes/no category (HIQ011, HUQ030, DIQ010 must be 1 or 2; RIAGENDR 1 or 2). "NA-only" counts only blanks (all coded values kept).

| Variable | Lost_alone_total | Of_which_NA | Of_which_special_code | Share_of_frame | Special_codes_counted |
|---|---|---|---|---|---|
| RIDAGEYR | 0 | 0 | 0 | 0.0% | - |
| RIAGENDR | 0 | 0 | 0 | 0.0% | any value not 1/2 |
| RIDRETH3 | 0 | 0 | 0 | 0.0% | - |
| INDFMPIR | 738 | 738 | 0 | 12.8% | - |
| BMXBMI | 81 | 81 | 0 | 1.4% | - |
| HIQ011 | 9 | 0 | 9 | 0.2% | 7, 9 (any value not 1/2) |
| HUQ030 | 35 | 0 | 35 | 0.6% | 3, 7, 9 (any value not 1/2) |
| DIQ010 | 213 | 0 | 213 | 3.7% | 3, 7, 9 (any value not 1/2) |

- Rows lost by the combined strict filter: 1030 of 5767 (17.9%); rows kept: 4737.
- Rows lost by the combined NA-only filter: 807 of 5767 (14.0%); rows kept: 4960.
- Rows kept/lost by the combined strict filter, by DIQ010 code: 

| DIQ010 | lost_strict | Freq |
|---|---|---|
| 1 | kept | 688 |
| 2 | kept | 4049 |
| 3 | kept | 0 |
| 1 | lost | 131 |
| 2 | lost | 686 |
| 3 | lost | 213 |

Three example lost rows (strict filter):

| SEQN | RIDAGEYR | RIAGENDR | RIDRETH3 | INDFMPIR | BMXBMI | HIQ011 | HUQ030 | DIQ010 |
|---|---|---|---|---|---|---|---|---|
| 130402 | 26 | 2 | 3 | 5 | NA | 1 | 1 | 2 |
| 130416 | 59 | 2 | 2 | NA | 32.9 | 1 | 1 | 2 |
| 130450 | 54 | 1 | 3 | 1.65 | 36.3 | 1 | 1 | 3 |

