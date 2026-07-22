# Augmentation and Generalization

## Data Augmentation

The deep learning training pipeline supports synchronized image and mask augmentation through `crack.preprocessUnetBatch`. Augmentation is disabled for baseline scripts and explicitly enabled by `scripts/trainUnetCrack500Augmented.m`, so baseline and augmented experiments remain separately reproducible.

Current augmentation settings:

| Transform | Setting |
|---|---:|
| Horizontal flip probability | 0.50 |
| Vertical flip probability | 0.20 |
| 90-degree rotation probability | 0.50 |
| Brightness jitter | 0.15 |
| Contrast jitter | 0.20 |
| Gamma range | 0.80 to 1.25 |
| Gaussian noise probability | 0.35 |
| Gaussian noise variance | 0.0015 |

These augmentations target lighting, contrast, surface texture, and camera orientation variation while applying identical geometric transforms to the crack mask.

## Augmented CRACK500 U-Net

The augmented model was trained on the full CRACK500 training split:

| Item | Value |
|---|---:|
| Training images | 1896 |
| Validation images | 348 |
| Test images | 1124 |
| Epochs | 8 |
| Input size | 128 by 128 |
| Best validation threshold | 0.35 |

Artifacts:

```text
models/unet_crack500_augmented.mat
results/deep_learning_thresholds/unet_crack500_augmented_thresholds_20260630_082851.csv
results/deep_learning/unet_CRACK500_20260630_082852
```

Full CRACK500 test result:

| Method | Precision | Recall | F1 | IoU |
|---|---:|---:|---:|---:|
| Baseline CRACK500 U-Net | 0.6350 | 0.6988 | 0.6149 | 0.4743 |
| Augmented CRACK500 U-Net | 0.6404 | 0.7016 | 0.6369 | 0.4922 |

![CRACK500 augmented comparison](../figures/crack500_augmented_vs_baseline.png)

![Augmented CRACK500 review](../figures/crack500_augmented_unet_20160222_080933_361_1_review.png)

## Cross-Dataset Transfer

The CRACK500-trained models were evaluated on all 237 DeepCrack test images without fine-tuning.

| Method | Precision | Recall | F1 | IoU | Run Folder |
|---|---:|---:|---:|---:|---|
| DeepCrack full U-Net | 0.8161 | 0.7725 | 0.7657 | 0.6442 | `results/deep_learning/unet_DeepCrack_20260629_235213` |
| CRACK500 U-Net transfer | 0.6328 | 0.7588 | 0.6091 | 0.4831 | `results/deep_learning_transfer/unet_CRACK500_to_DeepCrack_20260630_081449` |
| Augmented CRACK500 U-Net transfer | 0.5397 | 0.8794 | 0.6156 | 0.4820 | `results/deep_learning_transfer/unet_CRACK500_to_DeepCrack_20260630_083127` |

![CRACK500 to DeepCrack transfer](../figures/crack500_to_deepcrack_transfer.png)

Baseline transfer review:

![CRACK500 to DeepCrack review](../figures/crack500_to_deepcrack_111212-1_review.png)

Augmented transfer review:

![Augmented CRACK500 to DeepCrack review](../figures/crack500_augmented_to_deepcrack_111212-1_review.png)

## Interpretation

The DeepCrack-trained full U-Net remains strongest on DeepCrack, which is expected for in-domain evaluation. The CRACK500 transfer model still gives a useful zero-shot result, showing that the learned crack representation transfers across pavement datasets.

The augmented CRACK500 model increases DeepCrack transfer recall from 0.7588 to 0.8794, but precision drops from 0.6328 to 0.5397. This suggests the augmentation policy made the model more sensitive to thin cracks and low-contrast structures, at the cost of more false positives on DeepCrack texture. The result is valuable for inspection workflows where missed cracks are expensive, but it should be balanced with threshold tuning or false-positive filtering if precision is prioritized.

## Reproduce

```matlab
run("scripts/trainUnetCrack500Augmented.m")
run("scripts/tuneUnetThresholdCrack500Augmented.m")
run("scripts/runUnetCrack500AugmentedFull.m")
run("scripts/runUnetCrack500ToDeepCrackFull.m")
run("scripts/runUnetCrack500AugmentedToDeepCrackFull.m")
```
