# Evaluation Policy

## Iteration vs Final Metrics

Fast iteration scripts may limit the number of images to keep debugging and parameter search practical. These runs are useful for checking data flow, comparing candidate settings, and catching obvious failures, but they are not final reportable metrics.

Final metrics must evaluate every image in the target split:

| Dataset | Final Split | Expected Count | Full Script |
|---|---:|---:|---|
| CFD | test | 118 | `scripts/runClassicalBaseline.m` |
| DeepCrack classical | test | 237 | `scripts/runClassicalDeepCrackFull.m` |
| DeepCrack medium U-Net | test | 237 | `scripts/runUnetMediumDeepCrackFull.m` |
| DeepCrack full U-Net | test | 237 | `scripts/runUnetDeepCrackFull.m` |
| CRACK500 classical, original images | test | 200 | `scripts/runClassicalCrack500Full.m` |
| CRACK500 full U-Net, crops | test | 1124 | `scripts/runUnetCrack500Full.m` |
| CRACK500 augmented U-Net, crops | test | 1124 | `scripts/runUnetCrack500AugmentedFull.m` |
| CRACK500 to DeepCrack transfer | test | 237 | `scripts/runUnetCrack500ToDeepCrackFull.m` |
| Augmented CRACK500 to DeepCrack transfer | test | 237 | `scripts/runUnetCrack500AugmentedToDeepCrackFull.m` |
| Augmented CRACK500 to CFD tiled transfer | test | 118 | `scripts/runUnetCfdTiled.m` |

## Current Quick Runs

The current DeepCrack comparison in `docs/project/comparison.md` uses 40 held-out test images. It is an iteration checkpoint, not the final result table.

The CRACK500 classical tuning script now searches all 50 original validation
images and evaluates the selected setting on all 200 original test images. Its
selected parameters are `Sensitivity=0.05`, `WindowSize=51`, `MinArea=300`,
and `CloseRadius=4`.

## Completed Full Runs

| Dataset | Method | Count | Mean F1 | Mean IoU | Run Folder |
|---|---|---:|---:|---:|---|
| DeepCrack | Classical Sauvola | 237 | 0.5162 | 0.3685 | `results/classical/DeepCrack_sauvola_20260630_075151` |
| DeepCrack | Threshold-tuned medium U-Net | 237 | 0.6764 | 0.5425 | `results/deep_learning/unet_DeepCrack_20260629_232615` |
| DeepCrack | Full U-Net | 237 | 0.7657 | 0.6442 | `results/deep_learning/unet_DeepCrack_20260629_235213` |
| CRACK500 | Classical Sauvola, original images | 200 | 0.5262 | 0.3714 | `results/classical/CRACK500_sauvola_full_20260730_202954` |
| CRACK500 | Legacy classical Sauvola, crops | 1124 | 0.3828 | 0.2550 | `results/classical/CRACK500_sauvola_20260630_080305` |
| CRACK500 | Full U-Net | 1124 | 0.6149 | 0.4743 | `results/deep_learning/unet_CRACK500_20260630_001207` |
| CRACK500 | Augmented full U-Net | 1124 | 0.6369 | 0.4922 | `results/deep_learning/unet_CRACK500_20260630_082852` |
| DeepCrack | CRACK500 U-Net transfer | 237 | 0.6091 | 0.4831 | `results/deep_learning_transfer/unet_CRACK500_to_DeepCrack_20260630_081449` |
| DeepCrack | Augmented CRACK500 U-Net transfer | 237 | 0.6156 | 0.4820 | `results/deep_learning_transfer/unet_CRACK500_to_DeepCrack_20260630_083127` |
| CFD | Augmented CRACK500 U-Net tiled transfer | 118 | 0.5346 | 0.3878 | `results/deep_learning_transfer/unet_CRACK500_to_CFD_20260630_135921` |

## Reporting Rule

When preparing final project results, cite only run folders whose script
evaluates the complete split. State whether CRACK500 results use the 200
original test images or the 1124 derived test crops; do not place the two
representations in the same direct comparison table. Keep quick-run CSVs and
review figures in the documentation as engineering notes, not as final claims.
