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
| CRACK500 classical, crops | test | 1124 | `scripts/runClassicalCrack500Crops.m` |
| CRACK500 full U-Net, crops | test | 1124 | `scripts/runUnetCrack500Full.m` |
| CRACK500 augmented U-Net, crops | test | 1124 | `scripts/runUnetCrack500AugmentedFull.m` |
| CRACK500 to DeepCrack transfer | test | 237 | `scripts/runUnetCrack500ToDeepCrackFull.m` |
| Augmented CRACK500 to DeepCrack transfer | test | 237 | `scripts/runUnetCrack500AugmentedToDeepCrackFull.m` |
| Augmented CRACK500 to CFD tiled transfer | test | 118 | `scripts/runUnetCfdTiled.m` |

## Current Quick Runs

The current DeepCrack comparison in `docs/project/comparison.md` uses 40 held-out test images. It is an iteration checkpoint, not the final result table.

CRACK500 classical tuning treats derived crops and original full images as
separate representations. `crack500-crops-v2` was selected using all 348
validation crops; its overrides are `GaussianSigma=2`,
`EnhancementBlend=0.5`, `SauvolaK=0.20`, `WindowSize=125`, `MinArea=1500`,
`MinMajorAxisLength=0`, and `CloseRadius=4`. `crack500-full-v2` was selected
using all 50 original validation images; it retains the default preprocessing
and uses `SauvolaK=0.05`, `WindowSize=51`, `MinArea=100`,
`MinMajorAxisLength=60`, and `CloseRadius=4`.

The corresponding validation macro means are:

| Representation | Count | Precision | Recall | F1 | IoU |
|---|---:|---:|---:|---:|---:|
| CRACK500 crops | 348 | 0.591503 | 0.530447 | 0.523032 | 0.381490 |
| CRACK500 original images | 50 | 0.622218 | 0.667164 | 0.612952 | 0.460663 |

These validation values are parameter-selection records, not held-out test
claims.

## Completed Full Runs

| Dataset | Method | Count | Mean F1 | Mean IoU | Evidence |
|---|---|---:|---:|---:|---|
| DeepCrack | Classical Sauvola | 237 | 0.5162 | 0.3685 | `results/classical/DeepCrack_sauvola_20260630_075151` |
| DeepCrack | Threshold-tuned medium U-Net | 237 | 0.6764 | 0.5425 | `results/deep_learning/unet_DeepCrack_20260629_232615` |
| DeepCrack | Full U-Net | 237 | 0.7657 | 0.6442 | `results/deep_learning/unet_DeepCrack_20260629_235213` |
| CRACK500 | Previous classical profile, original images | 200 | 0.526170 | 0.371356 | `results/classical/CRACK500_sauvola_full_20260730_202954` |
| CRACK500 | `crack500-full-v2`, original images | 200 | 0.555324 | 0.401188 | `classical_crack500_full_image_metrics.csv` |
| CRACK500 | Previous classical crop profile | 1124 | 0.382847 | 0.255043 | `results/classical/CRACK500_sauvola_20260630_080305` |
| CRACK500 | `crack500-crops-v2`, crops | 1124 | 0.432386 | 0.295678 | `classical_crack500_full_image_metrics.csv` |
| CRACK500 | Full U-Net | 1124 | 0.6149 | 0.4743 | `results/deep_learning/unet_CRACK500_20260630_001207` |
| CRACK500 | Augmented full U-Net | 1124 | 0.6369 | 0.4922 | `results/deep_learning/unet_CRACK500_20260630_082852` |
| DeepCrack | CRACK500 U-Net transfer | 237 | 0.6091 | 0.4831 | `results/deep_learning_transfer/unet_CRACK500_to_DeepCrack_20260630_081449` |
| DeepCrack | Augmented CRACK500 U-Net transfer | 237 | 0.6156 | 0.4820 | `results/deep_learning_transfer/unet_CRACK500_to_DeepCrack_20260630_083127` |
| CFD | Augmented CRACK500 U-Net tiled transfer | 118 | 0.5346 | 0.3878 | `results/deep_learning_transfer/unet_CRACK500_to_CFD_20260630_135921` |

## Reporting Rule

Select every classical parameter using only the matching validation
representation: 348 crops for the crop profile or 50 original images for the
full-image profile. Freeze the selected profile before test evaluation, then
evaluate the complete held-out test split once. Do not use test metrics to
revise a profile.

When preparing final project results, cite only records whose script evaluates
the complete split. State whether CRACK500 results use the 200 original test
images or the 1124 derived test crops; do not directly compare metrics across
those two representations. The screenshot sample belongs to the training split:
its F1 change from 0.2635 to 0.7564 and IoU change from 0.1518 to 0.6082 are
diagnostic only and must never be presented as validation or test performance.
Keep quick-run CSVs and review figures in the documentation as engineering
notes, not as final claims.
