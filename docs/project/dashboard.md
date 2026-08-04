# Inspection Dashboard

## Launch

```matlab
run("scripts/runApp.m")
```

The dashboard opens `apps/CrackSegmentationApp.m`, a programmatic MATLAB app built with `uifigure` and `uigridlayout`.

## Data Sources

The dashboard supports two workflows:

| Workflow | Control | Ground truth | Metrics |
|---|---|---|---|
| Built-in datasets | `Dataset`, `Sample` | Available for CFD, DeepCrack, and CRACK500 samples | Precision, recall, F1, and IoU are shown after segmentation |
| User images | `Image` or `Folder` | Optional, not required | Metrics are blank when no expert mask is available |

`CRACK500` exposes the derived crops; `CRACK500 Full` exposes the original
validation/test images. Each selection applies its separately validated
classical profile. Changing the selected sample immediately loads that image
and its mask, so a separate load step is not required.
`Image` loads a single pavement image. `Folder` recursively loads a batch of supported image files (`jpg`, `jpeg`, `png`, `tif`, `tiff`, `bmp`) into the sample dropdown so each frame can be inspected with the same algorithms.

## Segmentation Controls

| Control | Purpose |
|---|---|
| `Classical` | Runs the dataset-aware, scale-normalized adaptive-threshold/morphology pipeline directly; no model is required. |
| `Built-in U-Net` | Runs the dataset-aware model bundled with the project. |
| `Load Custom...` | Selects a trained custom U-Net `.mat` model; loading does not run inference. |
| `Run Custom` | Appears only after a custom model loads successfully and runs that model independently of the built-in U-Net. |
| `Evaluate Active` | Becomes available after a prediction exists, changes to `Eval Classical`, `Eval Built-in`, or `Eval Custom`, and evaluates only that active method. |
| `Preview θ` | Controls only the displayed U-Net preview. Evaluation performs its own threshold sweep. |
| `Export` | Saves review figures under `results/app_exports`. |

The app selects a dataset-aware default U-Net when the model file exists: DeepCrack uses the full DeepCrack model with threshold `0.35`; CRACK500 uses `T5_crack_unet_v2.mat` with its saved threshold `0.60` and falls back to the augmented/full CRACK500 models when T5 is absent; CFD and uploaded images use the augmented CRACK500 model with tiled inference and threshold `0.20`.

Inference also matches the network's learned input normalization domain. Project
models trained from `[0,1]` single images remain in that domain, while models such
as T5 whose z-score statistics were learned from `[0,255]` images receive byte-scale
intensities. The image retained for review/export stays display-normalized.

The Classical control also selects a dataset-aware profile. The status text and
mask title identify `crack500-crops-v2` or `crack500-full-v2`, preventing crop
parameters from being applied accidentally to original images.

## Output Views

The dashboard displays:

- input image
- ground truth mask when available
- classical predicted mask
- U-Net predicted mask
- overlay for the most recently run method
- per-image segmentation metrics when a ground truth mask exists

The three method paths stay independent: Classical runs directly, Built-in U-Net
always uses the dataset-aware project model, and a loaded custom model is run only
with `Run Custom`. Replacing a custom model does not silently change the built-in
U-Net.

For both built-in and custom U-Nets, `Evaluate Active` reuses only the active
method's probability map and uses the same adaptive threshold candidates. The
candidate set combines stable reference thresholds with percentiles of the
current score map, so a model whose probabilities fall below `0.20` is not
mistaken for an all-empty prediction. It replaces
that method's rows without recalculating or modifying the other method's saved
result, so run order cannot mix the two predictions. To compare methods, run and
evaluate each one in turn. The highest-F1 row is marked `Best current*`, pinned
near the top, and used to refresh the displayed mask. If every threshold fails,
the selected row instead says `No prediction` or `No overlap` rather than
claiming to be a useful best result.

The asterisk matters: this is a diagnostic choice made with the current sample's
ground truth, not a held-out validation estimate. A threshold that produces no
positive pixels reports zero precision/recall/F1/IoU and is labelled
`No prediction`. Non-applicable table values, such as the Classical method's
threshold, are displayed as `N/A`; the UI does not expose raw `NaN` values.

When a custom model contains a `thresholdTable`, loading the model immediately
adds its saved validation rows to the same table. These model-level numbers are
fixed across images, so they are explicitly marked `Model file (fixed)` and
`Saved—not current`. Current results remain separate through the `Scope` and
`Selection` columns. Flexible
columns consume the available width, and the table scrolls vertically when the
current sweeps plus saved validation rows exceed the visible area.

Changing the sample clears the entire visible metrics table, including saved
validation rows, because the table is treated as the current image's review
workspace. Loaded custom network weights remain available, so `Run Custom` does
not require loading the MAT file again. Per-sample best thresholds are not
carried into the next image: the preview returns to the model's saved/default
threshold, and the custom inference mode is recalculated for the active dataset
unless the MAT metadata explicitly specifies `resize` or `tiled`.

Exported review figures use the same visualization format as batch experiments. For uploaded images without masks, the ground-truth panel is marked as unavailable while prediction and overlay panels are still exported.
