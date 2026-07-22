# Deep Learning Module

## Current Implementation

The deep learning path uses modern R2026a APIs:

- `unet` for a dlnetwork U-Net architecture
- `pixelLabelDatastore` for mask labels
- `trainnet` with cross-entropy loss
- `semanticseg` for inference

The default configuration lives in `crack.defaultConfig().DeepLearning`.

## Smoke Run

The smoke run trains a tiny U-Net with:

- 4 training images
- 2 validation images
- 2 test images
- 1 epoch
- 64 by 64 input size

Artifacts:

```text
models/unet_smoke.mat
results/deep_learning/unet_DeepCrack_20260629_224844
```

![U-Net smoke review](../figures/unet_smoke_deepcrack_review.png)

The smoke model is not intended as a final model. It proves that the complete train-save-load-infer-evaluate loop works.

## Medium Baseline Run

The medium baseline trains on a small but meaningful DeepCrack subset:

- 80 training images
- 20 validation images
- 40 test images
- 6 epochs
- 128 by 128 input size
- CPU execution for reproducibility

Artifacts:

```text
models/unet_deepcrack_medium.mat
results/deep_learning/unet_DeepCrack_20260629_225643
```

| Metric | Mean |
|---|---:|
| Accuracy | 0.9709 |
| Precision | 0.8546 |
| Recall | 0.6475 |
| F1 | 0.7021 |
| IoU | 0.5690 |

![U-Net medium review](../figures/unet_medium_deepcrack_review.png)

![U-Net medium summary](../figures/unet_medium_summary_metrics.png)

Compared with the classical baseline on the same 40 test images, the medium U-Net improves mean F1 from 0.6259 to 0.7021 and mean IoU from 0.4663 to 0.5690.

## Threshold-Tuned U-Net

The medium U-Net outputs crack probabilities through `semanticseg`. Instead of hard-coding the default argmax mask, the project now tunes a crack probability threshold on the validation split only, then evaluates the selected threshold on the held-out test split.

Validation search selected:

| Parameter | Value |
|---|---:|
| Crack probability threshold | 0.30 |

Held-out 40-image test result:

| Metric | Mean |
|---|---:|
| Accuracy | 0.9715 |
| Precision | 0.7495 |
| Recall | 0.7938 |
| F1 | 0.7411 |
| IoU | 0.6062 |

Artifacts:

```text
results/deep_learning_thresholds/unet_medium_thresholds_20260629_230627.csv
results/deep_learning/unet_DeepCrack_20260629_230627
```

![U-Net threshold search](../figures/unet_threshold_search.png)

![Thresholded U-Net review](../figures/unet_thresholded_deepcrack_review.png)

## Full DeepCrack U-Net

The full model trains on the complete DeepCrack training split after reserving validation data:

- 240 training images
- 60 validation images
- 237 held-out test images
- 10 epochs
- 128 by 128 input size

Validation search selected:

| Parameter | Value |
|---|---:|
| Crack probability threshold | 0.35 |

Full 237-image test result:

| Metric | Mean |
|---|---:|
| Accuracy | 0.9844 |
| Precision | 0.8161 |
| Recall | 0.7725 |
| F1 | 0.7657 |
| IoU | 0.6442 |

Artifacts:

```text
models/unet_deepcrack_full.mat
results/deep_learning_thresholds/unet_deepcrack_full_thresholds_20260629_234755.csv
results/deep_learning/unet_DeepCrack_20260629_235213
```

![Full U-Net threshold search](../figures/unet_full_threshold_search.png)

![Full U-Net review](../figures/deepcrack_full_unet_trained_111212-1_review.png)

## Full CRACK500 U-Net

The CRACK500 model trains on the official CRACK500 split:

- 1896 training images
- 348 validation images
- 1124 held-out test images
- 8 epochs
- 128 by 128 input size

Validation search selected:

| Parameter | Value |
|---|---:|
| Crack probability threshold | 0.35 |

Full 1124-image test result:

| Metric | Mean |
|---|---:|
| Accuracy | 0.9627 |
| Precision | 0.6350 |
| Recall | 0.6988 |
| F1 | 0.6149 |
| IoU | 0.4743 |

Artifacts:

```text
models/unet_crack500_full.mat
results/deep_learning_thresholds/unet_crack500_full_thresholds_20260630_001026.csv
results/deep_learning/unet_CRACK500_20260630_001207
```

![CRACK500 U-Net threshold search](../figures/unet_crack500_threshold_search.png)

![CRACK500 U-Net review](../figures/crack500_full_unet_20160222_080933_361_1_review.png)

## Augmented CRACK500 U-Net

The augmented CRACK500 model uses synchronized image and mask transforms for random flips, 90-degree rotations, brightness/contrast/gamma jitter, and low-variance Gaussian noise. Augmentation is enabled only by the augmented training script, so the baseline model remains reproducible.

Artifacts:

```text
models/unet_crack500_augmented.mat
results/deep_learning_thresholds/unet_crack500_augmented_thresholds_20260630_082851.csv
results/deep_learning/unet_CRACK500_20260630_082852
```

Validation search selected:

| Parameter | Value |
|---|---:|
| Crack probability threshold | 0.35 |

Full 1124-image CRACK500 test result:

| Metric | Mean |
|---|---:|
| Accuracy | 0.9650 |
| Precision | 0.6404 |
| Recall | 0.7016 |
| F1 | 0.6369 |
| IoU | 0.4922 |

![CRACK500 augmented comparison](../figures/crack500_augmented_vs_baseline.png)

![CRACK500 augmented review](../figures/crack500_augmented_unet_20160222_080933_361_1_review.png)

## Zero-Shot Transfer

The CRACK500-trained models were evaluated on all 237 DeepCrack test images without fine-tuning.

| Method | Precision | Recall | F1 | IoU |
|---|---:|---:|---:|---:|
| CRACK500 U-Net transfer | 0.6328 | 0.7588 | 0.6091 | 0.4831 |
| Augmented CRACK500 U-Net transfer | 0.5397 | 0.8794 | 0.6156 | 0.4820 |

Artifacts:

```text
results/deep_learning_transfer/unet_CRACK500_to_DeepCrack_20260630_081449
results/deep_learning_transfer/unet_CRACK500_to_DeepCrack_20260630_083127
```

![CRACK500 to DeepCrack transfer](../figures/crack500_to_deepcrack_transfer.png)

## Reproduce Training Runs

Full DeepCrack:

```matlab
run("scripts/trainUnetDeepCrack.m")
run("scripts/tuneUnetThresholdDeepCrackFull.m")
run("scripts/runUnetDeepCrackFull.m")
```

Full CRACK500:

```matlab
run("scripts/trainUnetCrack500.m")
run("scripts/tuneUnetThresholdCrack500Full.m")
run("scripts/runUnetCrack500Full.m")
```

Augmented CRACK500 and transfer:

```matlab
run("scripts/trainUnetCrack500Augmented.m")
run("scripts/tuneUnetThresholdCrack500Augmented.m")
run("scripts/runUnetCrack500AugmentedFull.m")
run("scripts/runUnetCrack500ToDeepCrackFull.m")
run("scripts/runUnetCrack500AugmentedToDeepCrackFull.m")
```

The medium and smoke scripts remain useful for fast debugging before launching full runs.
