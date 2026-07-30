# Classical vs U-Net Comparison

## DeepCrack Full Test Split

Both methods were evaluated on all 237 DeepCrack test images.

| Method | Precision | Recall | F1 | IoU | Run Folder |
|---|---:|---:|---:|---:|---|
| Classical Sauvola baseline | 0.5106 | 0.7187 | 0.5162 | 0.3685 | `results/classical/DeepCrack_sauvola_20260630_075151` |
| Threshold-tuned medium U-Net | 0.7499 | 0.7154 | 0.6764 | 0.5425 | `results/deep_learning/unet_DeepCrack_20260629_232615` |
| Full U-Net | 0.8161 | 0.7725 | 0.7657 | 0.6442 | `results/deep_learning/unet_DeepCrack_20260629_235213` |

![DeepCrack full comparison](../figures/deepcrack_full_classical_vs_unet.png)

Full split review example:

![Full classical review](../figures/deepcrack_full_classical_111212-1_review.png)

![Full U-Net review](../figures/deepcrack_full_unet_trained_111212-1_review.png)

## CRACK500 Primary Full-Image Classical Benchmark

The project description names the original CRACK500 images as the primary
benchmark. Classical parameters were selected on all 50 original validation
images and evaluated once on all 200 original held-out test images.

| Classical configuration | Images | Precision | Recall | F1 | IoU |
|---|---:|---:|---:|---:|---:|
| Legacy defaults | 200 | 0.2336 | 0.7323 | 0.3230 | 0.2044 |
| Validation-selected, orientation-preserving | 200 | 0.5021 | 0.6372 | 0.5262 | 0.3714 |

The optimized classical method gains 0.2032 absolute F1 and 0.1669 absolute
IoU on the same held-out images. Its run folder is
`results/classical/CRACK500_sauvola_full_20260730_202954`.

## CRACK500 Crop-Level U-Net Checkpoint

The existing U-Net runs use the 1124 derived test crops listed in `test.txt`.
These values are retained as a separate checkpoint and are not directly mixed
with the original-image classical table above.

| Method | Precision | Recall | F1 | IoU | Run Folder |
|---|---:|---:|---:|---:|---|
| Legacy crop-level classical | 0.4479 | 0.4002 | 0.3828 | 0.2550 | `results/classical/CRACK500_sauvola_20260630_080305` |
| Full U-Net, crops | 0.6350 | 0.6988 | 0.6149 | 0.4743 | `results/deep_learning/unet_CRACK500_20260630_001207` |
| Augmented full U-Net, crops | 0.6404 | 0.7016 | 0.6369 | 0.4922 | `results/deep_learning/unet_CRACK500_20260630_082852` |

![CRACK500 full comparison](../figures/crack500_full_classical_vs_unet.png)

![CRACK500 augmented comparison](../figures/crack500_augmented_vs_baseline.png)

![CRACK500 full classical review](../figures/crack500_full_classical_20160222_080933_361_1_review.png)

![CRACK500 full U-Net review](../figures/crack500_full_unet_20160222_080933_361_1_review.png)

![CRACK500 augmented U-Net review](../figures/crack500_augmented_unet_20160222_080933_361_1_review.png)

## Cross-Dataset DeepCrack Transfer

The CRACK500-trained models were evaluated on all 237 DeepCrack test images without fine-tuning.

| Method | Precision | Recall | F1 | IoU | Run Folder |
|---|---:|---:|---:|---:|---|
| DeepCrack full U-Net | 0.8161 | 0.7725 | 0.7657 | 0.6442 | `results/deep_learning/unet_DeepCrack_20260629_235213` |
| CRACK500 U-Net transfer | 0.6328 | 0.7588 | 0.6091 | 0.4831 | `results/deep_learning_transfer/unet_CRACK500_to_DeepCrack_20260630_081449` |
| Augmented CRACK500 U-Net transfer | 0.5397 | 0.8794 | 0.6156 | 0.4820 | `results/deep_learning_transfer/unet_CRACK500_to_DeepCrack_20260630_083127` |

![CRACK500 to DeepCrack transfer](../figures/crack500_to_deepcrack_transfer.png)

## DeepCrack Test Subset

Both methods were evaluated on the same 40 DeepCrack test images. This is an iteration checkpoint for model selection, not the final reportable metric set.

| Method | Precision | Recall | F1 | IoU |
|---|---:|---:|---:|---:|
| Classical Sauvola baseline | 0.6062 | 0.7649 | 0.6259 | 0.4663 |
| Medium U-Net baseline | 0.8546 | 0.6475 | 0.7021 | 0.5690 |
| Threshold-tuned U-Net | 0.7495 | 0.7938 | 0.7411 | 0.6062 |

![Classical vs U-Net](../figures/deepcrack_classical_vs_unet.png)

![Classical vs thresholded U-Net](../figures/deepcrack_classical_vs_thresholded_unet.png)

## Interpretation

On the full DeepCrack test split, the full U-Net is now the strongest method across precision, recall, F1, and IoU. The classical baseline remains useful as an interpretable comparison point, but it admits more pavement texture and edge artifacts. The 40-image subset remains useful as an iteration checkpoint, while the full-split table above is the source to cite for final claims.

On the primary CRACK500 full-image classical benchmark, validation-selected
parameters and orientation-preserving scale normalisation increase F1 from
0.3230 to 0.5262. On the separate crop-level checkpoint, the augmented U-Net
improves the U-Net baseline from F1 0.6149 to 0.6369 and from IoU 0.4743 to
0.4922. In cross-dataset DeepCrack transfer, augmentation increases recall
from 0.7588 to 0.8794, but lowers precision from 0.6328 to 0.5397, indicating
a more sensitive detector with more false positives.

## Review Examples

Classical:

![Classical DeepCrack review](../figures/classical_deepcrack_111212_review.png)

U-Net:

![U-Net medium review](../figures/unet_medium_deepcrack_review.png)

Threshold-tuned U-Net:

![Thresholded U-Net review](../figures/unet_thresholded_deepcrack_review.png)

## Reproduce Full Evaluations

Run these to regenerate the current full results:

```matlab
run("scripts/runClassicalDeepCrackFull.m")
run("scripts/runUnetDeepCrackFull.m")
run("scripts/runUnetMediumDeepCrackFull.m")
run("scripts/runClassicalCrack500Full.m")
run("scripts/runUnetCrack500Full.m")
run("scripts/runUnetCrack500AugmentedFull.m")
run("scripts/runUnetCrack500ToDeepCrackFull.m")
run("scripts/runUnetCrack500AugmentedToDeepCrackFull.m")
```
