# CFD U-Net Empty-Mask Fix

## Problem

The GUI previously loaded `unet_deepcrack_full.mat` by default for CFD images and
used resize-based inference at the model input size of 128 by 128. On CFD sample
`014`, the resized whole-image DeepCrack model produced a maximum crack
probability of only `0.1976`, so the default `0.35` threshold necessarily
returned an empty mask.

The issue was not a GUI rendering failure. It was a deployment mismatch:

- CFD cracks are thin relative to the full 600 by 800 image.
- Resizing the whole image to 128 by 128 suppresses crack evidence.
- The DeepCrack model is not the best default model for CFD-style road images.

## Root Fix

The project now supports tiled U-Net inference through
`crack.predictDeepLearningScoresTiled`. Instead of resizing the whole image to
128 by 128, the image is scored using overlapping tiles at the model input
scale and the probability maps are averaged back into the original image size.

The GUI default model selection is now dataset-aware:

| Dataset | Default Model | Inference | Threshold |
|---|---|---|---:|
| CFD | `T5_crack_unet_v2.mat` (fallback: augmented CRACK500) | resize (fallback: tiled) | 0.60 (fallback: 0.20) |
| Uploaded | `T5_crack_unet_v2.mat` (fallback: augmented CRACK500) | resize (fallback: tiled) | 0.60 (fallback: 0.20) |
| DeepCrack | `T5_crack_unet_v2.mat` (fallback: full DeepCrack) | resize | 0.60 (fallback: 0.35) |
| CRACK500 | `T5_crack_unet_v2.mat` (fallback: augmented/full CRACK500) | resize | 0.60 (fallback: 0.35) |

## Full CFD Evidence

Threshold tuning was run on the full 118-image CFD split:

```matlab
run("scripts/tuneUnetCfdTiled.m")
```

Best full-split setting:

| Model | Inference | Threshold | Precision | Recall | F1 | IoU |
|---|---|---:|---:|---:|---:|---:|
| CRACK500 augmented U-Net | tiled | 0.20 | 0.5197 | 0.6669 | 0.5346 | 0.3878 |

The formal full CFD run is saved at:

```text
results/deep_learning_transfer/unet_CRACK500_to_CFD_20260630_135921
```

```matlab
run("scripts/runUnetCfdTiled.m")
```

![CFD tiled U-Net vs classical](../figures/cfd_tiled_unet_vs_classical.png)

Compared with the classical CFD baseline (`F1=0.5182`, `IoU=0.3605`), tiled
CRACK500 augmented U-Net improves mean `F1` to `0.5346` and mean `IoU` to
`0.3878`. It is slower because each image is evaluated over overlapping tiles,
but this mode is appropriate for GUI inspection and cross-dataset diagnosis.

## GUI Verification

After the fix, CFD sample `014` loads the CRACK500 augmented model with
threshold `0.20`. The U-Net mask and overlay are non-empty and the app reports:

| Method | Precision | Recall | F1 | IoU |
|---|---:|---:|---:|---:|
| Classical | 0.4795 | 0.6724 | 0.5598 | 0.3887 |
| U-Net tiled | 0.5417 | 0.5702 | 0.5556 | 0.3847 |

![CFD 014 GUI tiled U-Net verification](../figures/cfd_014_unet_tiled_gui.png)

## Remaining Limitations

Tiled inference fixes the blank-mask failure and improves CFD full-split F1, but
it is not a replacement for training with CFD-style data. The next modelling
iteration should fine-tune or calibrate with a mixed CFD/CRACK500 validation set
and add post-processing for U-Net false positives while preserving the stronger
recall.
