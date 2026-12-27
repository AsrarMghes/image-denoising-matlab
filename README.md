# Image Denoising: Classical Filters vs. Haar Wavelets

## Project Overview

Removing noise can also erase edges and fine texture. This academic engineering project compares nine denoising configurations in MATLAB to answer two questions. Which methods recover pixel values most accurately, and which best preserve image structure?

**On the five test images, the 3×3 median filter led both metrics at every salt-and-pepper density.** For Gaussian noise, the answer depended on the metric. The Gaussian filter had the highest average PSNR, while the 5×5 median filter had the highest average SSIM.

![Best PSNR and SSIM methods overall and at each of six noise strengths](docs/figures/best_methods_summary.png)

[Results](#results-and-visualizations) · [Getting started](#requirements-and-getting-started) · [Tests](#automated-testing) · [Reproducibility](#reproducibility) · [Limitations](#limitations-and-future-work)

## Key Features

- **Nine methods implemented from scratch** as five spatial filter configurations and four Haar thresholding configurations.
- **270 evaluations** across five images, two noise models, three strengths per model and nine methods. Every output is scored with PSNR and SSIM.
- **22/22 automated MATLAB tests passed** using deterministic synthetic inputs.
- Modular source code with [centralized configuration](src/experiments/experimentConfig.m) and a separate CSV visualization workflow.
- A full isolated regression run reproduced all four original CSV files byte for byte.

## Project Architecture

[main.m](main.m) coordinates the experiment. The classical and Haar methods share the same noisy samples. The portfolio charts can also be generated directly from saved tables.

```mermaid
flowchart TD
    A["main.m"] --> B["Configuration and image preprocessing"]
    B --> C["Seeded noise generation"]
    C --> D["Classical filters"]
    D --> E["Median reference and Haar reconstruction checks"]
    E --> F["Haar denoising"]
    C --> F
    B -->|Clean references| G["PSNR and SSIM"]
    D --> G
    F --> G
    G --> H["Grouped analysis and experiment export"]
    H --> I["CSV tables"]
    H --> J["Comparison charts and local galleries"]
    I --> K["Independent portfolio figure script"]
    K --> L["docs/figures"]
```

### Repository layout

```text
.
├── README.md
├── .gitignore
├── main.m
├── src/
│   ├── experiments/
│   ├── filters/
│   ├── haar/
│   ├── metrics/
│   └── visualization/
├── tests/
├── images/
│   └── README.md
├── results/
│   ├── AllResults.csv
│   ├── AverageResults.csv
│   ├── NoiseLevelResults.csv
│   ├── Comparison.png
│   └── NoiseLevelComparison.png
└── docs/
    ├── figures/
    ├── image-attribution.md
    └── regression-report.md
```

This layout shows the publication set. The input images, local galleries, duplicate detailed CSV and legacy figures are excluded by [.gitignore](.gitignore).

| Module | Responsibility |
| --- | --- |
| [Experiments](src/experiments/) | Configure the run, prepare inputs, generate noise, apply methods, verify outputs and aggregate scores. |
| [Filters](src/filters/) | Compute spatial filters using symmetric boundary padding. |
| [Haar](src/haar/) | Implement forward and inverse transforms, multilevel decomposition, threshold estimation and denoising. |
| [Metrics](src/metrics/CalculateMetrics.m) | Convert inputs to double precision and call MATLAB’s `psnr` and `ssim` functions. |
| [Visualization](src/visualization/) | Export experiment reports and galleries, or generate the four portfolio figures from CSV data. |

## Algorithms and Mathematical Background

### Spatial filters

For each pixel, the mean filter averages its $k \times k$ neighborhood. The median filter sorts the same neighborhood and selects the middle value, making it less sensitive to isolated extreme pixels. Both use $k=3$ and $k=5$.

The Gaussian filter weights nearby pixels more heavily. It normalizes the discrete weights $w(x,y) = \exp(-(x^2+y^2)/(2\sigma_f^2))$ to sum to one. The radius is $\lceil 3\sigma_f\rceil$, giving a 7×7 kernel for $\sigma_f=1$ pixel.

### Orthonormal Haar transform

Each adjacent pair $(a,b)$ becomes an approximation $s$ and a detail $d$.

$$
s = \frac{a+b}{\sqrt{2}}, \qquad d = \frac{a-b}{\sqrt{2}}
$$

Applying this operation along rows and then columns produces one low-frequency approximation (LL) and three detail subbands. Only LL is decomposed further. Reconstruction proceeds from the deepest level outward, reversing the column and row operations.

### Thresholding

The first-level diagonal detail coefficients $HH_1$ estimate the noise scale. For an image with $N$ pixels, the universal threshold is

$$
\hat{\sigma} = \frac{\operatorname{median}(\lvert HH_1\rvert)}{0.6745},
\qquad T = \hat{\sigma}\sqrt{2\ln N}.
$$

**Hard thresholding** sets coefficients with $|d| < T$ to zero and keeps the rest. **Soft thresholding** returns $\operatorname{sign}(d)\max(|d|-T,0)$. Both preserve the deepest LL coefficients. The inverse transform reconstructs the image, which is clipped to $[0,1]$.

### Quality metrics

- **Peak signal-to-noise ratio (PSNR)** measures pixel fidelity. For normalized images, $\mathrm{PSNR}=10\log_{10}(1/\mathrm{MSE})$ dB, where MSE is the mean squared error against the clean image. Perfect reconstruction gives infinite PSNR.
- **Structural similarity (SSIM)** compares local luminance, contrast and structure. A score of 1 indicates identical images in the reference test.

Higher scores are better for both metrics.

## Experimental Methodology

| Stage | Configuration |
| --- | --- |
| Inputs, in processing order | `cameraman.tif`, `moon.tif`, `liftingbody.png`, `rice.png`, `peppers.png` |
| Preprocessing | Convert RGB to grayscale, normalize with `im2double` and crop bottom and right edges to multiples of eight. Only `moon.tif` changes size, from 537×358 to 536×352 pixels (height × width). |
| Gaussian noise | Zero mean, σ of 10, 20 or 30 on the 8-bit scale. Normalized variance is $(\sigma/255)^2$. |
| Salt-and-pepper noise | Impulse densities of 2%, 5% and 10%. |
| Spatial methods | Mean and median at 3×3 and 5×5, plus Gaussian smoothing with σ of 1 pixel. |
| Haar methods | Hard and soft thresholding at depths 2 and 3, with one threshold estimate per noisy sample. |

[Noise generation](src/experiments/generateExperimentNoise.m) calls `rng(1)` once. For each image, it draws all three Gaussian samples before the three impulse samples. Reusing each noisy image across all nine methods keeps the comparison paired. Each strength-specific mean covers five images. Each overall mean covers 15 image-strength combinations per method and noise model.

## Results and Visualizations

The [overall averages](results/AverageResults.csv) below are rounded to four decimal places. The [270 detailed observations](results/AllResults.csv) and [54 strength-specific summaries](results/NoiseLevelResults.csv) retain the exported precision.

| Noise model | Highest mean PSNR (dB) | Highest mean SSIM |
| --- | --- | --- |
| Gaussian | Gaussian filter · 29.3613 | Median 5×5 · 0.7353 |
| Salt and pepper | Median 3×3 · 34.7763 | Median 3×3 · 0.9112 |

### Gaussian noise

The PSNR leader changed with noise strength. Median 3×3 led at σ = 10, Gaussian smoothing at σ = 20 and median 5×5 at σ = 30. The overall winner alone misses this pattern.

![Average Gaussian-noise PSNR and SSIM for five classical and four Haar configurations](docs/figures/gaussian_noise_comparison.png)

### Salt-and-pepper noise

Median 3×3 led both metrics at all three densities. This result is consistent with the median’s resistance to extreme pixel values. The tested Haar configurations used a Gaussian noise estimator even for impulse noise.

![Median 3×3 leads both metrics under salt-and-pepper noise](docs/figures/salt_pepper_noise_comparison.png)

### Performance by strength

Each row traces one method. Gold markers identify the highest mean at each strength and metric. These comparisons apply to the selected images and parameter settings.

![PSNR and SSIM trends across Gaussian standard deviations and impulse densities](docs/figures/noise_level_performance.png)

## Requirements and Getting Started

The verified environment was **MATLAB R2026b Update 1** (26.2.0.3433840) on Windows with **Image Processing Toolbox 26.2**. The toolbox supplies noise generation, padding, reference filtering and quality metrics. Wavelet Toolbox is unnecessary because the project implements Haar operations directly.

Set MATLAB’s current folder to the repository root. You can [run the tests](#automated-testing) or [regenerate the portfolio charts](#reproducibility) without obtaining the five images.

### Run the full experiment

1. Review the [input requirements](images/README.md) and [image attribution notes](docs/image-attribution.md). Obtain the original samples from a source authorized for your intended use. Use `which('cameraman.tif', '-all')` in MATLAB to locate candidate copies and repeat for each filename.
2. Place the five unchanged files directly in `images/`. Matching filenames and dimensions alone do not guarantee identical pixel data.
3. Use a separate working copy if you need to preserve the supplied results.

> [!WARNING]
> Running `main.m` clears the workspace, closes figures and **creates or overwrites local CSV files and PNGs** in `results/` and `results/AllImages/`. Save your work first. Run one MATLAB session at a time.

```matlab
main
```

## Automated Testing

From the repository root, run the MATLAB Unit Testing Framework suite with deterministic synthetic inputs.

```matlab
results = runtests('tests');
disp(table(results));
assertSuccess(results);
```

| Suite | Checks | Passed |
| --- | --- | ---: |
| [Classical filters](tests/TestClassicalFilters.m) | Reference filters, symmetric boundaries, constant images and dimensions | 6/6 |
| [Haar transform](tests/TestHaarTransform.m) | Known coefficients, reconstruction at levels 1–3 and energy preservation | 5/5 |
| [Thresholding](tests/TestThresholding.m) | Hard and soft examples, zero threshold, LL preservation, universal threshold and output bounds | 9/9 |
| [Metrics](tests/TestMetrics.m) | Identical inputs, known PSNR values and increasing distortion | 2/2 |

The last recorded run passed **22 of 22 tests**, with zero failures and zero incomplete tests. These counts describe executed tests. Code coverage was not measured.

## Reproducibility

One isolated full run reproduced **all four CSVs byte for byte** against the protected pre-refactoring references. SHA-256 hashes matched for `AllResults.csv`, `DenoisingResults.csv`, `AverageResults.csv` and `NoiseLevelResults.csv`. The second detailed file duplicates the first and stays local.

All 270 experiment identifiers matched in order. Maximum and mean absolute differences in serialized PSNR and SSIM values were exactly zero. All 42 current experiment PNGs were generated, although some gallery renders differed slightly. See the [regression report](docs/regression-report.md) for the checks and graphics caveat.

### Regenerate the portfolio figures

```matlab
run('src/visualization/generatePortfolioFigures.m')
```

The [standalone script](src/visualization/generatePortfolioFigures.m) reads the three published CSVs, checks 144 means against the detailed data within $10^{-10}$ and verifies 16 winner selections. It writes four PNGs to [docs/figures/](docs/figures/) without loading input images or running the denoising experiment.

## Engineering Highlights

- **Modular design.** The entry point coordinates independent stages. Algorithm implementations, experiment configuration and reporting live in separate modules.
- **Reference checks.** The [experiment assertions](src/experiments/verifyExperiment.m) compare the 3×3 median filter with `medfilt2` and bound the maximum Haar reconstruction error below $10^{-10}$.
- **Deterministic regression testing.** A fixed draw order and shared samples support row-level comparison with saved reference results after refactoring.
- **Data visualization.** Separating chart generation from image processing lets reviewers inspect the findings without redistributing source images.

## Limitations and Future Work

- The universal threshold estimator assumes Gaussian noise. Evaluate impulse-specific estimators separately.
- Five images and one noise realization per image and strength limit generalization. A larger dataset and repeated seeds would allow uncertainty estimates.
- The tables omit noisy-input PSNR and SSIM. Adding this baseline would quantify improvement over the unfiltered input.
- A concurrent MATLAB retry stalled after five Haar verification exports and was manually stopped. The cause remains unresolved. The successful isolated run and later standalone chart export do not establish reliable concurrent gallery generation.

## Authors and Attribution

- Asrar Mghes
- Raeda Khoury

Both author spellings require confirmation before publication. Software ownership and publication permissions remain unconfirmed. No software license has been added.

The [image attribution record](docs/image-attribution.md) documents third-party metadata and unresolved redistribution permissions. Keep the original images and image-containing galleries local pending confirmation.
