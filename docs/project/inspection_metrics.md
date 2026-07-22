# Inspection Metrics

## Purpose

The project now reports both pixel-level segmentation quality and infrastructure inspection-style crack geometry. Pixel-level metrics answer whether the predicted mask overlaps expert annotations. Geometry metrics answer what the predicted crack network looks like after skeleton extraction.

## Implementation

`crack.quantifyCracks` computes geometry from a binary mask:

- skeleton extraction with `bwmorph(mask, "skel", Inf)`
- spur pruning with `bwmorph(skeleton, "spur", PruneIterations)`
- branch-point detection from 8-neighbour skeleton degree
- connected-component analysis on the pruned skeleton
- width estimation from `2 * bwdist(~mask)` sampled along skeleton pixels
- component orientation from `regionprops(componentMask, "Orientation")`

The batch experiment runners write these outputs:

| Artifact | Contents |
|---|---|
| `metrics.csv` | Per-image segmentation, throughput, and aggregate geometry metrics. |
| `summary.csv` | Mean, standard deviation, and median for each metric. |
| `geometry_components.csv` | Per-component length, width, orientation, branch-point count, and endpoint count. |

## Metrics

| Metric | Meaning |
|---|---|
| `FramesPerSecond` | Per-image processing throughput, computed as `1 / ElapsedSeconds`. |
| `CrackAreaPixels` | Number of foreground pixels in the predicted mask. |
| `CrackDensity` | Fraction of image pixels predicted as crack. |
| `SkeletonLengthPixels` | Number of pixels in the pruned skeleton. |
| `BranchPointCount` | Skeleton pixels with at least three 8-connected neighbours. |
| `EndPointCount` | Skeleton pixels with exactly one 8-connected neighbour. |
| `ComponentCount` | Number of retained skeleton components after minimum-length filtering. |
| `MeanCrackWidthPixels` | Mean distance-transform width sampled along the skeleton. |
| `TotalSegmentLengthPixels` | Total length of retained skeleton components. |
| `DominantOrientationDegrees` | Orientation of the longest retained skeleton component. |

`PixelSize` defaults to `1`, so physical fields currently equal pixel units. If a dataset-specific pixel-to-mm calibration is available, set `cfg.Geometry.PixelSize` before running an experiment to obtain physical length and width estimates.

## Verification Runs

Two-image smoke runs confirmed that geometry artifacts are produced by both tracks:

| Track | Run Folder |
|---|---|
| Classical CFD | `results/classical/CFD_sauvola_20260630_074121` |
| DeepCrack U-Net | `results/deep_learning/unet_DeepCrack_20260630_074133` |

Representative component rows include component length, mean width, orientation, branch points, and endpoints:

```text
Dataset,Id,Split,Method,ComponentId,LengthPixels,MeanWidthPixels,OrientationDegrees,BranchPointCount,EndPointCount
CFD,001,test,Classical,1,324,4.651115,7.634311,12,2
DeepCrack,111212-1,test,U-Net,1,576,10.58973,52.762119,54,6
```
