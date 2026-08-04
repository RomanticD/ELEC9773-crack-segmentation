# Scale Normalization

## Why It Exists

The datasets have different image sizes and sampling characteristics, so fixed classical parameters can behave differently across sources. The classical pipeline now runs at a common working resolution and restores the predicted mask to the original image size before metric evaluation.

## Current Configuration

The default settings live in `crack.defaultConfig().Classical`:

| Parameter | Value |
|---|---|
| `ScaleNormalization` | `true` |
| `WorkingSize` | `[480 640]` |
| `PreserveOrientation` | `true` |
| `PreserveAspectRatio` | `false` |
| `ResizeMethod` | `bilinear` |
| `MaskResizeMethod` | `nearest` |

Images are resized to `[height width] = [480 640]` before grayscale conversion, Gaussian smoothing, CLAHE, thresholding, morphology, and skeleton extraction. Binary masks and skeletons are then resized back to the original image size with nearest-neighbour interpolation before comparison with ground truth.

`PreserveAspectRatio=true` is available for experiments and treats
`WorkingSize` as a bounding box, but it is disabled in the validated profiles:
changing geometry also changes the effective window, area, and component-length
thresholds and therefore requires separate validation.

## Recorded Metadata

Classical `metrics.csv` files include:

| Column | Meaning |
|---|---|
| `ScaleNormalization` | Whether the image was processed at the common working size. |
| `PreserveAspectRatio` | Whether uniform rather than independent row/column scaling was used. |
| `MinMajorAxisLength` | Minimum component major-axis length in working pixels. |
| `OriginalHeight`, `OriginalWidth` | Original image dimensions. |
| `WorkingHeight`, `WorkingWidth` | Classical processing dimensions. |

## Verification Run

The scale-normalized CFD smoke run at:

```text
results/classical/CFD_sauvola_20260630_074944
```

confirmed that masks are restored to original size while the internal working mask uses `[480 640]`.
