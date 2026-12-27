# Input images

The experiment reads five local files from this directory. Obtain the original samples from an authorized source, such as a MATLAB installation that provides them and permits your intended use. In MATLAB, use `which('cameraman.tif', '-all')` to locate candidate copies. Repeat for each filename and check the source before using a match.

| Required filename | Original height × width (pixels) |
| --- | --- |
| `cameraman.tif` | 256 × 256 |
| `moon.tif` | 537 × 358 |
| `liftingbody.png` | 512 × 512 |
| `rice.png` | 256 × 256 |
| `peppers.png` | 384 × 512 |

Place authorized copies directly alongside this README using the exact filenames above. Preserve the original pixel data and format. Matching dimensions alone cannot establish that two copies contain identical pixels. Substituting another version can change the published metrics.

`main.m` converts RGB inputs to grayscale, normalizes pixel values and crops dimensions to multiples of eight. Leave these steps to the script. Only `moon.tif` needs cropping in the reference set, to 536 × 352 pixels.

The input files and image galleries are excluded from Git by default. Keep them local until redistribution permissions are confirmed. See [image attribution](../docs/image-attribution.md) for the recorded metadata and outstanding checks.
