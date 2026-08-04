# Classical Baseline

## Pipeline

1. Convert RGB input to grayscale.
2. Smooth with `imgaussfilt`.
3. Apply local contrast normalization with `adapthisteq`.
4. Segment dark cracks using adaptive thresholding through `adaptthresh` and `imbinarize`.
5. Remove components below the configured area and optional major-axis length.
6. Close small gaps with `imclose`.
7. Extract and prune skeletons using `bwmorph`.
8. Evaluate mask predictions against expert labels.

The generic baseline parameters are stored in `crack.defaultConfig`.
Dataset-specific profiles may override them without changing the defaults used
by the other datasets:

| Parameter | Value |
|---|---:|
| Gaussian sigma | 1.2 |
| Enhancement blend | 0.85 |
| CLAHE tiles | 8 by 8 |
| Adaptive sensitivity | 0.25 |
| Scale normalization | enabled |
| Working size | 480 by 640 |
| Preserve portrait/landscape orientation | enabled |
| Adaptive window | 25 |
| Minimum area | 120 |
| Minimum major-axis length | 0 (disabled) |
| Close radius | 1 |
| Skeleton spur pruning | 6 |

## Full CFD Run

Run folder:

```text
results/classical/CFD_sauvola_20260630_075053
```

| Metric | Mean |
|---|---:|
| Accuracy | 0.9811 |
| Precision | 0.4448 |
| Recall | 0.6726 |
| F1 | 0.5182 |
| IoU | 0.3605 |

![Review figure](../figures/classical_cfd_001_review.png)

![Summary metrics](../figures/classical_cfd_summary_metrics.png)

## Notes

The baseline deliberately favors crack continuity over very high precision. It captures the dominant crack centerline well but can still pick up road-edge artifacts or strong texture. Full DeepCrack and CRACK500 comparisons against trained U-Net models are recorded in `comparison.md`.

Batch runs now also write skeleton geometry to `geometry_components.csv`, including component length, mean width, orientation, branch points, and endpoints. The aggregate geometry fields are included in `summary.csv`.

## CRACK500 Dataset-Specific Profiles

CRACK500 is exposed in two representations: the 1124 derived held-out test
crops listed by the crop split and the 200 original held-out test images. They
have different image statistics and component scales, so the classical method
uses a separately selected profile for each representation. Crop and
original-image metrics are **not directly comparable** and must not be placed in
a table that implies a head-to-head method comparison.

Both profiles preserve input orientation during scale normalisation. The crop
profile reduces aggregate-texture enhancement before thresholding. The
full-image profile retains the default preprocessing and adds a minimum
major-axis filter after area filtering and before closing, which suppresses
compact road texture while retaining elongated crack components.

| Parameter | `crack500-crops-v2` | `crack500-full-v2` |
|---|---:|---:|
| Gaussian sigma | 2.0 | 1.2 (default) |
| Enhancement blend | 0.50 | 0.85 (default) |
| Adaptive sensitivity (`SauvolaK`) | 0.20 | 0.05 |
| Adaptive window | 125 | 51 |
| Minimum area | 1500 | 100 |
| Minimum major-axis length | 0 (disabled) | 60 |
| Close radius | 4 | 4 |

Parameters were selected using ground truth from the complete validation split
only. The held-out test split was then evaluated once with the fixed profile.
All values below are macro means over images.

Validation records used for profile selection:

| Representation | Images | Precision | Recall | F1 | IoU |
|---|---:|---:|---:|---:|---:|
| Derived crops | 348 | 0.591503 | 0.530447 | 0.523032 | 0.381490 |
| Original full images | 50 | 0.622218 | 0.667164 | 0.612952 | 0.460663 |

Held-out crop test result (1124 crops):

| Configuration | Precision | Recall | F1 | IoU |
|---|---:|---:|---:|---:|
| Previous crop profile | 0.447867 | 0.400207 | 0.382847 | 0.255043 |
| `crack500-crops-v2` | 0.464446 | 0.477671 | 0.432386 | 0.295678 |

Held-out original-image test result (200 images):

| Configuration | Precision | Recall | F1 | IoU |
|---|---:|---:|---:|---:|
| Previous full-image profile | 0.502095 | 0.637155 | 0.526170 | 0.371356 |
| `crack500-full-v2` | 0.573215 | 0.603210 | 0.555324 | 0.401188 |

On the screenshot's training crop, the crop profile changes F1 from 0.2635 to
0.7564 and IoU from 0.1518 to 0.6082. This is a useful qualitative regression
check for the texture false-positive failure mode, but it is a **training-sample
diagnostic, not validation or test evidence**, and must not be reported as
held-out performance.

Generated results remain local by policy. The compact tracked record, including
profile parameters, validation selection results, held-out test results, and the
non-reportable diagnostic row, is in
`classical_crack500_full_image_metrics.csv`.

## Classical Method Comparison

The project implements Sauvola, Canny, and global Otsu segmentation in `crack.segmentClassical`. The full CFD split was used to compare their behaviour under the same preprocessing, scale normalization, morphology, and skeletonization stages.

Artifacts:

```text
results/classical_method_comparison/cfd_methods_20260630_091939.csv
results/classical/CFD_sauvola_20260630_091838
results/classical/CFD_canny_20260630_091904
results/classical/CFD_otsu_20260630_091922
```

| Method | Precision | Recall | F1 | IoU |
|---|---:|---:|---:|---:|
| Sauvola | 0.4448 | 0.6726 | 0.5182 | 0.3605 |
| Canny | 0.0142 | 0.0674 | 0.0221 | 0.0112 |
| Global Otsu | 0.0396 | 0.9289 | 0.0740 | 0.0394 |

![Classical method comparison](../figures/classical_cfd_method_comparison.png)

Sauvola remains the selected baseline because its local thresholding handles spatial illumination and asphalt texture better than the alternatives. Canny produces sparse edge fragments that do not form a stable crack mask after morphology. Global Otsu shows the expected failure mode: recall is high, but precision collapses because the single image-wide threshold treats much of the pavement aggregate texture as crack.

Sauvola review:

![Sauvola review](../figures/classical_cfd_001_review.png)

Canny review:

![Canny review](../figures/classical_cfd_canny_001_review.png)

Global Otsu review:

![Otsu review](../figures/classical_cfd_otsu_001_review.png)

## DeepCrack Test Subset

On the same 40-image DeepCrack test subset used by the medium U-Net baseline:

| Metric | Mean |
|---|---:|
| Precision | 0.6062 |
| Recall | 0.7649 |
| F1 | 0.6259 |
| IoU | 0.4663 |

This gives a direct comparison point for the U-Net model in `comparison.md`.
