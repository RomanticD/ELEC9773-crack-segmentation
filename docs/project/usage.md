# Usage Guide

## Run the Classical Baseline

```matlab
run("scripts/runClassicalBaseline.m")
```

Outputs are written to `results/classical/<run-name>`. This is a full CFD evaluation over all 118 test images.

## Tune the Classical Baseline

```matlab
run("scripts/tuneClassicalBaseline.m")
```

The tuning script evaluates a compact grid on the first 25 CFD samples and writes a CSV table to `results/tuning`.

## Compare Classical Methods

```matlab
run("scripts/compareClassicalMethodsCfd.m")
```

This evaluates Sauvola, Canny, and global Otsu on all 118 CFD images and writes a comparison CSV to `results/classical_method_comparison`.

## Tune CRACK500 Full-Image Classical Parameters

```matlab
run("scripts/tuneClassicalCrack500.m")
```

This searches all 50 original validation images, including the area and
major-axis component filters, then evaluates the selected setting on the full
200-image test split.

## Run Full Classical Evaluations

```matlab
run("scripts/runClassicalDeepCrackFull.m")
run("scripts/runClassicalCrack500Crops.m")
run("scripts/runClassicalCrack500Full.m")
```

These scripts evaluate every image in the selected test split and are suitable
for final metrics. The CRACK500 crop and original-image profiles are selected
and reported separately.

## Train U-Net Smoke Model

```matlab
run("scripts/trainUnetSmoke.m")
```

This validates the deep learning data path quickly and writes `models/unet_smoke.mat`.

## Train Medium U-Net Baseline

```matlab
run("scripts/trainUnetMedium.m")
```

This trains an 80-image DeepCrack baseline and evaluates it on 40 held-out test images.

## Train Full DeepCrack U-Net

```matlab
run("scripts/trainUnetDeepCrack.m")
run("scripts/tuneUnetThresholdDeepCrackFull.m")
run("scripts/runUnetDeepCrackFull.m")
```

The first script trains `models/unet_deepcrack_full.mat`; the second tunes the crack threshold on the validation split and evaluates all 237 DeepCrack test images; the third reruns the full test evaluation with the selected threshold.

## Train Full CRACK500 U-Net

```matlab
run("scripts/trainUnetCrack500.m")
run("scripts/tuneUnetThresholdCrack500Full.m")
run("scripts/runUnetCrack500Full.m")
```

The first script trains `models/unet_crack500_full.mat`; the second tunes the crack threshold on the validation split and evaluates all 1124 CRACK500 test images; the third reruns the full test evaluation with the selected threshold.

## Train Augmented CRACK500 U-Net

```matlab
run("scripts/trainUnetCrack500Augmented.m")
run("scripts/tuneUnetThresholdCrack500Augmented.m")
run("scripts/runUnetCrack500AugmentedFull.m")
```

The first script trains `models/unet_crack500_augmented.mat` with synchronized geometric and lighting augmentation; the second tunes the crack threshold and evaluates all 1124 CRACK500 test images; the third reruns the full test evaluation at the selected threshold.

## Run CRACK500 to DeepCrack Transfer

```matlab
run("scripts/runUnetCrack500ToDeepCrackFull.m")
run("scripts/runUnetCrack500AugmentedToDeepCrackFull.m")
```

These scripts evaluate CRACK500-trained models on all 237 DeepCrack test images without fine-tuning.

## Tune Medium U-Net Threshold

```matlab
run("scripts/tuneUnetThresholdMedium.m")
```

This selects a crack probability threshold on the validation split and evaluates the selected threshold on the held-out test split.

## Run Full Medium U-Net Evaluation

```matlab
run("scripts/runUnetMediumDeepCrackFull.m")
```

This reuses `models/unet_deepcrack_medium.mat` and evaluates all 237 DeepCrack test images with the validated crack threshold.

## Launch GUI

```matlab
run("scripts/runApp.m")
```

Use the controls to choose a dataset/sample, upload a single image, upload a folder of images, run the classical model, load a trained U-Net model, run U-Net inference, and export a review figure. `CRACK500` selects derived crops and `CRACK500 Full` selects original validation/test images; each uses its matching classical profile. Changing the selected sample loads it immediately.

The U-Net threshold field controls the crack probability cutoff used to convert the model score map into a binary mask.
The app selects a dataset-aware default model and threshold when a trained model file exists. CFD and uploaded images default to tiled augmented CRACK500 inference at threshold `0.20`; DeepCrack defaults to the full DeepCrack model at threshold `0.35`; CRACK500 defaults to T5 at its saved threshold `0.60`, with the augmented/full CRACK500 models retained as fallbacks when T5 is unavailable.
Uploaded images do not need expert masks. In that case the app leaves the metrics table blank and still shows predicted masks and overlays.

## Run Tests

```matlab
run("scripts/runTests.m")
```

The current tests cover dataset pairing, metric calculation, dataset-specific
classical profiles, component-shape filtering, CRACK500 regression, and the App
workflow.

See `docs/project/evaluation_policy.md` for the quick-iteration versus full-evaluation rule.
See `docs/project/inspection_metrics.md` for crack length, width, skeleton topology, and elapsed-time outputs.
See `docs/project/scale_normalization.md` for the classical common-working-resolution settings.
See `docs/project/generalization.md` for data augmentation and zero-shot transfer results.
See `docs/project/dashboard.md` for GUI controls and upload workflows.
