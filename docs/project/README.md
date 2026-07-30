# Project Notes

This folder records implementation decisions, dataset observations, visual review artifacts, and run results for the MATLAB crack segmentation project.

## Current State

- MATLAB toolboxes are installed and verified.
- The classical segmentation pipeline runs on all 118 CFD masks with official Image Processing Toolbox functions.
- U-Net training runs with `unet`, `trainnet`, `pixelLabelDatastore`, and `semanticseg`.
- DeepCrack full U-Net reaches mean F1 0.7657 and mean IoU 0.6442 on all 237 test images.
- CRACK500 full U-Net reaches mean F1 0.6149 and mean IoU 0.4743 on all 1124 test images.
- Augmented CRACK500 U-Net reaches mean F1 0.6369 and mean IoU 0.4922 on all 1124 test images.
- CRACK500 to DeepCrack zero-shot transfer reaches mean F1 0.6091 and mean IoU 0.4831 on all 237 DeepCrack test images.
- Augmented CRACK500 to DeepCrack zero-shot transfer reaches mean F1 0.6156 and mean IoU 0.4820 on all 237 DeepCrack test images.
- CRACK500 classical baseline reaches mean F1 0.3828 and mean IoU 0.2550 on all 1124 test images.
- Classical processing uses scale normalization at `[480 640]` before restoring masks to original size for evaluation.
- Batch experiments now export elapsed time and crack geometry metrics, including skeleton length, mean width, branch points, endpoints, and dominant orientation.
- A programmatic GUI launches, auto-loads selected CFD/DeepCrack/CRACK500 samples, supports single-image and folder batch upload, and uses dataset-aware U-Net defaults.
- Unit tests pass in a fresh MATLAB batch process.

## Key Visuals

![Classical CFD review](../figures/classical_cfd_001_review.png)

![Classical CFD summary metrics](../figures/classical_cfd_summary_metrics.png)

![U-Net smoke review](../figures/unet_smoke_deepcrack_review.png)

![U-Net medium review](../figures/unet_medium_deepcrack_review.png)

![U-Net threshold search](../figures/unet_threshold_search.png)

![DeepCrack full comparison](../figures/deepcrack_full_classical_vs_unet.png)

![CRACK500 full comparison](../figures/crack500_full_classical_vs_unet.png)

![CRACK500 augmented comparison](../figures/crack500_augmented_vs_baseline.png)

![CRACK500 to DeepCrack transfer](../figures/crack500_to_deepcrack_transfer.png)

## Main Entry Points

| Script | Purpose |
|---|---|
| `scripts/runClassicalBaseline.m` | Run tuned classical baseline on CFD. |
| `scripts/tuneClassicalBaseline.m` | Search a compact CFD parameter grid. |
| `scripts/compareClassicalMethodsCfd.m` | Compare Sauvola, Canny, and global Otsu on the full CFD split. |
| `scripts/trainUnetSmoke.m` | Validate the U-Net training and inference path quickly. |
| `scripts/trainUnetMedium.m` | Train and evaluate the current medium DeepCrack U-Net baseline. |
| `scripts/trainUnetDeepCrack.m` | Train the full DeepCrack U-Net model. |
| `scripts/runUnetDeepCrackFull.m` | Evaluate the full DeepCrack U-Net on all test images. |
| `scripts/trainUnetCrack500.m` | Train the full CRACK500 U-Net model. |
| `scripts/runUnetCrack500Full.m` | Evaluate the full CRACK500 U-Net on all test images. |
| `scripts/trainUnetCrack500Augmented.m` | Train the augmented CRACK500 U-Net model. |
| `scripts/tuneUnetThresholdCrack500Augmented.m` | Tune and evaluate the augmented CRACK500 U-Net. |
| `scripts/runUnetCrack500ToDeepCrackFull.m` | Evaluate CRACK500 U-Net on all DeepCrack test images without fine-tuning. |
| `scripts/runUnetCrack500AugmentedToDeepCrackFull.m` | Evaluate augmented CRACK500 U-Net on all DeepCrack test images without fine-tuning. |
| `scripts/runClassicalDeepCrackFull.m` | Evaluate the classical baseline on all DeepCrack test images. |
| `scripts/runClassicalCrack500Full.m` | Evaluate the tuned classical baseline on all CRACK500 test images. |
| `scripts/runApp.m` | Launch the interactive comparison app. |
| `scripts/runTests.m` | Run unit tests. |

## Comparison

Full split results for DeepCrack and CRACK500 are summarized in [comparison.md](comparison.md). The quick subset runs remain documented as iteration checkpoints only.
Inspection geometry metrics are described in [inspection_metrics.md](inspection_metrics.md).
Classical resizing behavior is described in [scale_normalization.md](scale_normalization.md).
Augmentation and zero-shot transfer results are described in [generalization.md](generalization.md).
Dashboard controls and upload workflows are described in [dashboard.md](dashboard.md).
The implementation completion audit is recorded in [completion_audit.md](completion_audit.md).
