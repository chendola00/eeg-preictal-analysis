
# Time–Frequency and Phase-Clustering Analysis of Pre-ictal EEG Activity in Pediatric Epilepsy

![MATLAB](https://img.shields.io/badge/MATLAB-Signal%20Processing-orange)
![Domain](https://img.shields.io/badge/Domain-Biomedical%20Engineering-blue)
![Dataset](https://img.shields.io/badge/Dataset-CHB--MIT-green)
![Study](https://img.shields.io/badge/Study-Exploratory%20Case%20Study-lightgrey)

## Project Overview

This project investigates changes in EEG oscillatory activity and phase synchronization before seizure onset in pediatric epilepsy.

Using EEG recordings from the CHB-MIT Scalp EEG Database, the analysis compares a baseline period with a pre-ictal period through complex Morlet wavelet convolution, power spectral density (PSD), and inter-site phase clustering (ISPC).

The project was originally developed as a final project for BME 235 – Analysis of Neural Time Series Data. It was subsequently refactored into a modular and reproducible MATLAB analysis pipeline, with synthetic signal validation, multiple-comparison correction, and automated result generation.

## Motivation

Epileptic seizures are often unpredictable, making the identification of pre-seizure neural activity an important research topic in biomedical engineering.

Changes in oscillatory power and phase synchronization may provide insights into the transition from an inter-ictal state to an ictal state.

This project explores whether such changes can be observed in scalp EEG recordings immediately before seizure onset. The objective is to investigate frequency-specific neural dynamics rather than develop a clinically validated seizure prediction system.

## Research Question

How do EEG oscillatory power and inter-site phase synchronization differ between baseline and pre-ictal periods?

### Hypotheses

- High-beta oscillatory power (20–30 Hz) increases during the pre-ictal period.
- Phase synchronization between selected EEG channels changes before seizure onset, with an expected increase in specific frequency bands.

## Dataset

The EEG recordings used in this project are obtained from the publicly available [CHB-MIT Scalp EEG Database](https://physionet.org/content/chbmit/1.0.0/) hosted on PhysioNet.

The database contains continuous scalp EEG recordings from pediatric subjects with intractable epilepsy, together with annotated seizure onset and offset times.

| Parameter | Description |
|---|---|
| Dataset | CHB-MIT Scalp EEG Database |
| Subject | chb01 |
| Recording | chb01_03.edf |
| Data format | European Data Format (EDF) |
| Sampling frequency | 256 Hz |
| Recorded channels | 23 |
| Selected channels | FP1–F7 and T7–P7 |
| Annotated seizure onset | 2996 s |
| Baseline window | 500–510 s |
| Pre-ictal window | 2986–2996 s |
| Samples per window | 2560 |
| Study design | Single-subject, single-seizure case study |

Raw EEG recordings are not distributed in this repository. Instructions for obtaining the original data are provided in [data/README.md](data/README.md).

## Technologies and Methods

| Category | Tools and Methods |
|---|---|
| Programming | MATLAB |
| Data loading | EDF reading and channel extraction |
| Signal processing | Fast Fourier Transform (FFT), Welch's PSD estimation |
| Time-frequency analysis | Complex Morlet wavelet convolution |
| Functional connectivity | Inter-site phase clustering (ISPC) |
| Statistical analysis | Welch's two-sample t-test, SEM |
| Multiple comparisons | Benjamini–Hochberg FDR correction |
| Validation | Synthetic signal testing |
| Visualization | MATLAB figures and automated PNG export |

## Analysis Pipeline

```mermaid
flowchart TD
    A[CHB-MIT EEG Recording] --> B[EDF Loading and Channel Verification]
    B --> C[EEG Window Extraction]
    C --> D[Baseline Window]
    C --> E[Pre-ictal Window]
    D --> F[Morlet Wavelet Convolution]
    E --> F
    F --> G[Oscillatory Power]
    F --> H[Phase Extraction]
    H --> I[Inter-site Phase Clustering]
    G --> J[Epoch-based Comparison]
    I --> J
    J --> K[Exploratory Statistical Analysis]
    K --> L[FDR Correction]
    L --> M[Figures and CSV Results]
    N[Synthetic Signal Validation] -.-> F
    N -.-> I
```

## Methodology

### 1. EEG Signal Extraction

Two bipolar EEG channels, FP1–F7 and T7–P7, were selected from the recording.

Two 10-second EEG windows were extracted:

- Baseline: 500–510 seconds
- Pre-ictal: 2986–2996 seconds

The pre-ictal window ends immediately before the annotated seizure onset.

Each window contains 2560 samples per channel.

![EEG signal windows](results/reanalysis/01_eeg_windows.png)

### 2. Power Spectral Density

Power spectral density was estimated using Welch's method to examine the frequency distribution of EEG activity during the baseline and pre-ictal periods.

The PSD comparison provides an overview of spectral differences before time-frequency decomposition.

![Power spectral density](results/reanalysis/02_psd.png)

### 3. Complex Morlet Wavelet Convolution

Complex Morlet wavelets were used to extract time-varying oscillatory power and phase information from EEG signals.

The wavelet is defined as:

$$
w_f(t)=e^{i2\pi ft}e^{-\frac{t^2}{2\sigma_f^2}}
$$

where the Gaussian width is determined by:

$$
\sigma_f=\frac{n_c}{2\pi f}
$$

The analysis uses the following parameters:

| Parameter | Value |
|---|---|
| Frequency range | 2–60 Hz |
| Frequency step | 2 Hz |
| Number of frequencies | 30 |
| Wavelet cycles | 6 |
| Convolution method | FFT-based convolution |

Oscillatory power is obtained from the squared magnitude of the complex convolution result, while instantaneous phase is extracted from its complex angle.

Frequency-dependent edge regions are excluded to reduce the influence of convolution boundary effects.

The baseline and pre-ictal windows are processed separately to avoid incorporating post-onset EEG activity into the pre-ictal analysis.

### 4. Inter-site Phase Clustering

Inter-site phase clustering (ISPC) was used to quantify the consistency of phase differences between FP1–F7 and T7–P7.

$$
ISPC(f)=\left|\frac{1}{N}\sum_{t=1}^{N}e^{i(\phi_1(f,t)-\phi_2(f,t))}\right|
$$

ISPC ranges from 0 to 1:

- Values near 0 indicate inconsistent phase differences.
- Values near 1 indicate highly consistent phase differences.

ISPC measures phase consistency and does not establish causal interactions between brain regions.

Both full-window and epoch-based ISPC analyses were performed.

### 5. Statistical Analysis

Each 10-second EEG window was divided into five non-overlapping 2-second epochs.

Frequency-specific power and ISPC values were calculated from the available valid samples within each epoch.

The exploratory statistical analysis includes:

- Mean and standard error of the mean (SEM)
- Welch's two-sample t-test
- Benjamini–Hochberg false discovery rate (FDR) correction

FDR correction was applied separately to the 30 frequency comparisons for ISPC and wavelet power.

The significance threshold was set to 0.05.

Because the epochs originate from the same recording and may be temporally dependent, the statistical results are treated as exploratory rather than confirmatory.

## Algorithm Validation

Synthetic signals were used to verify the numerical implementation before analyzing the EEG recording.

| Validation Test | Expected Result | Observed Result |
|---|---|---|
| Frequency detection | Peak at 20 Hz | 20 Hz |
| Fixed phase difference | ISPC close to 1 | 1.0000 |
| Uniform phase differences | ISPC close to 0 | Passed |
| ISPC numerical range | Values between 0 and 1 | Passed |

All implemented synthetic signal tests passed.

![Synthetic 20 Hz wavelet validation](results/reanalysis/00_wavelet_validation.png)

The wavelet decomposition successfully identified the expected 20 Hz oscillation.

White regions near the signal boundaries represent excluded samples affected by wavelet edge effects.

These tests verify selected numerical properties of the implementation, rather than its clinical validity.

## Results

### Time-Frequency Power

The time-frequency analysis revealed differences in oscillatory activity between the baseline and pre-ictal windows.

Both conditions showed relatively strong low-frequency activity, while frequency-dependent changes were observed at higher frequencies.

![Time-frequency power comparison](results/reanalysis/03_wavelet_power.png)

### High-Beta Oscillatory Power

Wavelet power was higher during the pre-ictal period at all six analyzed frequencies between 20 and 30 Hz.

| Frequency | Baseline Power | Pre-ictal Power | Relative Change |
|---|---:|---:|---:|
| 20 Hz | 10.28 | 12.54 | +22.0% |
| 22 Hz | 6.19 | 8.89 | +43.7% |
| 24 Hz | 4.75 | 7.41 | +55.9% |
| 26 Hz | 4.97 | 7.05 | +41.9% |
| 28 Hz | 7.39 | 8.90 | +20.5% |
| 30 Hz | 10.33 | 11.53 | +11.6% |

Power values are expressed in squared microvolts.

These descriptive observations are consistent with the original high-beta power hypothesis. However, none of these individual frequency comparisons reached statistical significance.

![Epoch-based wavelet power](results/reanalysis/06_epoch_power.png)

### Phase Synchronization

The full-window ISPC analysis revealed frequency-dependent changes rather than a uniform increase in phase synchronization.

Pre-ictal ISPC was higher at selected frequencies, including approximately 22–26 Hz, while lower values were observed across several other frequencies.

![Full-window ISPC comparison](results/reanalysis/04_full_window_ispc.png)

### Epoch-Based ISPC Comparison

The epoch-based analysis provides additional information about variability within each condition.

At 24 Hz, mean ISPC increased from approximately 0.175 during baseline to 0.274 during the pre-ictal period.

This comparison had an uncorrected p-value of 0.0346 but did not remain significant after FDR correction.

![Epoch-based ISPC comparison](results/reanalysis/05_epoch_ispc.png)

### Statistical Summary

| Analysis | Frequencies Tested | Uncorrected p < 0.05 | FDR-adjusted q < 0.05 |
|---|---:|---:|---:|
| ISPC | 30 | 2 | 0 |
| Wavelet power | 30 | 1 | 0 |

No frequency-specific comparisons remained statistically significant after FDR correction.

The complete statistical results are available in:

- [ISPC statistics](results/reanalysis/ispc_statistics.csv)
- [Wavelet power statistics](results/reanalysis/power_statistics.csv)

## Discussion

The analysis identified frequency-dependent differences in EEG power and phase synchronization during the pre-ictal period.

The increase in high-beta power was descriptively consistent with the original hypothesis. However, phase synchronization showed both increases and decreases across frequencies, suggesting that pre-ictal dynamics in this recording cannot be characterized by a uniform increase in synchronization.

Although selected comparisons produced uncorrected p-values below 0.05, none remained significant after multiple-comparison correction.

These findings should therefore be interpreted as preliminary observations from an individual seizure event rather than evidence of a generalizable pre-ictal biomarker.

## Repository Structure

```text
eeg-preictal-analysis/
├── data/
│   └── README.md
├── src/
│   ├── main.m
│   ├── config.m
│   ├── load_eeg.m
│   ├── wavelet_transform.m
│   ├── compute_ispc.m
│   ├── statistical_analysis.m
│   └── plot_results.m
├── tests/
│   └── run_tests.m
├── results/
│   └── reanalysis/
│       ├── 00_wavelet_validation.png
│       ├── 01_eeg_windows.png
│       ├── 02_psd.png
│       ├── 03_wavelet_power.png
│       ├── 04_full_window_ispc.png
│       ├── 05_epoch_ispc.png
│       ├── 06_epoch_power.png
│       ├── ispc_statistics.csv
│       └── power_statistics.csv
├── .gitignore
└── README.md
```

### Source Code

| File | Description |
|---|---|
| `main.m` | Main analysis pipeline |
| `config.m` | Centralized analysis parameters |
| `load_eeg.m` | EDF loading and channel verification |
| `wavelet_transform.m` | Complex Morlet wavelet convolution |
| `compute_ispc.m` | Phase synchronization calculation |
| `statistical_analysis.m` | Statistical comparisons and FDR correction |
| `plot_results.m` | Visualization and automated figure export |
| `run_tests.m` | Synthetic signal validation |

## Getting Started

### Requirements

- MATLAB (R2021a or later recommended)
- Signal Processing Toolbox
- Statistics and Machine Learning Toolbox

Wavelet Toolbox is not required because the Morlet wavelet convolution is implemented directly.

### 1. Clone the Repository

```bash
git clone https://github.com/chendola00/eeg-preictal-analysis.git
cd eeg-preictal-analysis
```

### 2. Download the EEG Data

Download `chb01_03.edf` from the [CHB-MIT Scalp EEG Database](https://physionet.org/content/chbmit/1.0.0/chb01/).

Place the recording inside the `data/` directory.

Additional dataset information and annotation files are described in [data/README.md](data/README.md).

### 3. Configure MATLAB

Open MATLAB and set the current working directory to the project root.

Run the following commands in the MATLAB Command Window:

```matlab
addpath('src');
addpath('tests');
```

### 4. Run Algorithm Validation

```matlab
run_tests
```

Expected output:

```text
All synthetic tests passed.
Peak: 20 Hz; ISPC: 1.0000
```

### 5. Run the EEG Analysis

```matlab
main
```

The analysis automatically generates figures and statistical tables in:

```text
results/reanalysis/
```

Analysis parameters can be modified in `src/config.m`.

## Limitations

- The analysis includes only one subject and one seizure event.
- Only two bipolar EEG channels were investigated.
- The selected baseline window may not represent the full variability of inter-ictal EEG activity.
- The 10-second analysis windows provide limited temporal coverage.
- Adjacent epochs are not necessarily statistically independent.
- Wavelet boundary masking reduces the available samples at lower frequencies.
- ISPC may be influenced by volume conduction and other sources of common signal activity.
- High-frequency EEG activity may be affected by muscle artifacts and electrical interference, particularly near 60 Hz.
- No frequency-specific comparisons remained significant after FDR correction.

The findings cannot be generalized to the wider epilepsy population or used directly for clinical seizure prediction.

## Future Work

Potential extensions of this project include:

- Analyzing additional subjects and seizure events.
- Comparing multiple baseline and pre-ictal windows.
- Investigating sensitivity to window selection and wavelet parameters.
- Incorporating artifact detection and line-noise assessment.
- Extending functional connectivity analysis to additional EEG channels.
- Exploring alternative connectivity measures, such as weighted phase lag index (wPLI).
- Applying statistical methods that account for temporal dependence and subject-level variability.

## Reproducibility

The original coursework implementation was refactored to improve reproducibility and maintainability.

The current implementation includes:

- Modular MATLAB functions
- Centralized analysis parameters
- Channel and sampling frequency verification
- Synthetic signal validation
- Frequency-dependent wavelet edge masking
- Automated figure and CSV export
- Multiple-comparison correction

The results presented in this repository correspond to the refactored analysis rather than the original coursework implementation.

## References

1. Shoeb, A. H. (2009). *Application of machine learning to epileptic seizure onset detection and treatment*. Doctoral dissertation, Massachusetts Institute of Technology.

2. Goldberger, A. L., et al. (2000). PhysioBank, PhysioToolkit, and PhysioNet: Components of a new research resource for complex physiologic signals. *Circulation, 101*(23), e215–e220. https://doi.org/10.1161/01.CIR.101.23.e215

3. Cohen, M. X. (2014). *Analyzing neural time series data: Theory and practice*. MIT Press.

4. Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery rate: A practical and powerful approach to multiple testing. *Journal of the Royal Statistical Society: Series B, 57*(1), 289–300.

5. PhysioNet. CHB-MIT Scalp EEG Database. https://physionet.org/content/chbmit/1.0.0/

## Data Availability

The EEG data are publicly available through PhysioNet and remain subject to the original dataset's license and usage terms.

Raw EEG files are not included in this repository.

## Acknowledgments

This project was originally developed as part of BME 235 – Analysis of Neural Time Series Data.

The CHB-MIT Scalp EEG Database and PhysioNet are acknowledged for providing access to the EEG recordings used in this analysis.

This repository is intended for educational and research purposes and is not a clinical diagnostic or seizure prediction tool.
