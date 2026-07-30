# Classical Baseline

## Pipeline

1. Convert RGB input to grayscale.
2. Smooth with `imgaussfilt`.
3. Apply local contrast normalization with `adapthisteq`.
4. Segment dark cracks using adaptive thresholding through `adaptthresh` and `imbinarize`.
5. Remove small components with `bwareaopen`.
6. Close small gaps with `imclose`.
7. Extract and prune skeletons using `bwmorph`.
8. Evaluate mask predictions against expert labels.

The tuned default parameters are stored in `crack.defaultConfig`:

| Parameter | Value |
|---|---:|
| Gaussian sigma | 1.2 |
| CLAHE tiles | 8 by 8 |
| Adaptive sensitivity | 0.25 |
| Scale normalization | enabled |
| Working size | 480 by 640 |
| Preserve portrait/landscape orientation | enabled |
| Adaptive window | 25 |
| Minimum area | 120 |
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

## CRACK500 Primary Full-Image Benchmark

The original project description defines CRACK500 as the primary benchmark and
requires scale normalisation of the original high-resolution images. Earlier
runs used the 1124 training/evaluation crops from `test.txt`; those patch-level
results remain useful for the U-Net training workflow but are not the primary
classical benchmark.

The classical benchmark now loads all 50 original validation images from
`valdata/valdata` and all 200 held-out original test images from
`testdata/testdata`. Portrait inputs use a 640-by-480 working array and
landscape inputs use 480-by-640, avoiding the former orientation distortion.

Parameters selected on the complete validation set:

| Parameter | Selected value |
|---|---:|
| Adaptive sensitivity | 0.05 |
| Adaptive window | 51 |
| Minimum area | 300 |
| Close radius | 4 |

Held-out full-image test result:

| Configuration | Images | Precision | Recall | F1 | IoU | FPS |
|---|---:|---:|---:|---:|---:|---:|
| Legacy defaults | 200 | 0.2336 | 0.7323 | 0.3230 | 0.2044 | 16.59 |
| Validation-selected, orientation-preserving | 200 | 0.5021 | 0.6372 | 0.5262 | 0.3714 | 13.65 |

The optimized pipeline improves mean F1 by 0.2032 absolute (62.9% relative)
and mean IoU by 0.1669 absolute. The final reproducible run is
`results/classical/CRACK500_sauvola_full_20260730_202954`.
Generated results remain local by policy; the compact tracked metric record is
in `classical_crack500_full_image_metrics.csv`.

## Classical Method Comparison

The project implements Sauvola, Canny, and global Otsu segmentation in `crack.segmentClassical`. The full CFD split was used to compare their behaviour under the same preprocessing, scale normalization, morphology, and skeletonization stages.

Artifacts:

```text
results/classical_method_comparison/cfd_methods_20260630_091939.csv
results/classical/CFD_sauvola_20260630_091838
results/classical/CFD_canny_20260630_091904
results/classical/CFD_otsu_20260630_091922
```

| Method | Precision | Recall | F1 | IoU | FPS |
|---|---:|---:|---:|---:|---:|
| Sauvola | 0.4448 | 0.6726 | 0.5182 | 0.3605 | 20.21 |
| Canny | 0.0142 | 0.0674 | 0.0221 | 0.0112 | 17.83 |
| Global Otsu | 0.0396 | 0.9289 | 0.0740 | 0.0394 | 19.31 |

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
