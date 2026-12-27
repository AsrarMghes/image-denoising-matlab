# Real-image regression verification

**27 December 2026 · Numerical regression passed.** One full isolated run reproduced all four saved CSVs byte for byte. A concurrent retry stalled during gallery generation, so repeatability of unattended graphics export remains open.

## Environment and execution

MATLAB R2026b Update 1 (26.2.0.3433840) on Windows with Image Processing Toolbox 26.2. The Haar implementation uses project code. The working copy contained the refactored source, tests and five original images, with no results directory. Startup checks confirmed the temporary working directory and local resolution of `main.m`.

- All 78 protected files matched the pre-refactoring SHA-256 manifest before and after execution. All 55 original result files and five input images still matched the references.
- The full script took **184.698406 seconds** measured by MATLAB, excluding startup and tests. It opened 10 figures and exited with the test suite at process code **0**. No MATLAB warnings or runtime errors appeared in the successful run log.
- After restoring the default path, `runtests('tests')` passed 22 of 22 tests, with 0 failed and 0 incomplete.
- A slow initial startup prompted a separate retry. Both runs overlapped, so timing is not a standalone benchmark. The retry matched the detailed DenoisingResults table and numerical checks, then stopped advancing after five Haar verification exports. It was manually terminated (exit −1) without a diagnostic explaining the stall.

## Numerical verification

The 3×3 median reference check passed at less than 1e-12. MATLAB printed 0.000000000000 at the script's display precision. Maximum absolute reconstruction errors were 6.661338147750939e-16 (L1), 1.110223024625157e-15 (L2) and 1.554312234475219e-15 (L3), all below 1e-10.

Each CSV matched its protected counterpart by SHA-256. Headers, row order, identifiers and group counts matched. Absolute differences below are exact for the serialized values, with acceptance tolerance 1e-10.

| CSV | Rows | PSNR max | PSNR mean | SSIM max | SSIM mean |
| --- | ---: | ---: | ---: | ---: | ---: |
| AllResults.csv | 270 | 0 | 0 | 0 | 0 |
| DenoisingResults.csv | 270 | 0 | 0 | 0 | 0 |
| AverageResults.csv | 18 | 0 | 0 | 0 | 0 |
| NoiseLevelResults.csv | 54 | 0 | 0 | 0 | 0 |

Each detailed table had 270 unique image, noise type, strength and method combinations. Overall groups contained 15 observations each and level groups contained 5. All winning methods matched.

| Noise | Best PSNR | Best SSIM |
| --- | --- | --- |
| Gaussian overall | Gaussian | Median 5×5 |
| Gaussian σ 10 | Median 3×3 | Gaussian |
| Gaussian σ 20 | Gaussian | Median 5×5 |
| Gaussian σ 30 | Median 5×5 | Mean 5×5 |
| Salt and pepper overall and at 2%, 5%, 10% | Median 3×3 | Median 3×3 |

## Figures

All 42 expected current PNGs decoded successfully and contained nonuniform image data. The nine legacy figures were excluded. No PNG matched byte for byte. Both summary charts and four galleries had identical decoded pixels, indicating differences outside the pixel data. The remaining 36 galleries had rendering differences, with dimensions differing by at most one pixel horizontally and two vertically.

Side-by-side review of both charts, HaarVerification_1 and BlockyArtifacts_1 found consistent panel order, labels, trends, reconstruction and zoomed artifacts. No scientific discrepancy was observed in this sample. The remaining galleries received automated checks only. No image assets are included in this report.
