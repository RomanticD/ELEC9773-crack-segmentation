# Implementation Plan

## Completed

- Install and verify MATLAB toolboxes.
- Build reusable package structure under `src/+crack`.
- Discover CFD and DeepCrack image/mask pairs.
- Implement official-toolbox classical preprocessing and segmentation.
- Tune the classical CFD baseline.
- Implement quantitative metrics and batch experiment output.
- Implement U-Net train/infer/evaluate loop.
- Train and evaluate a medium DeepCrack U-Net baseline.
- Compare classical and U-Net baselines on the same DeepCrack test subset.
- Tune U-Net crack probability threshold on validation data and evaluate it on held-out test data.
- Implement programmatic MATLAB GUI.
- Add dashboard single-image and folder batch upload with no-ground-truth prediction/export support.
- Add unit tests.
- Add markdown documentation and visual artifacts.
- Train and evaluate full DeepCrack and CRACK500 U-Net models.
- Add full split classical and U-Net evaluation scripts.
- Add elapsed-time and crack geometry metrics for skeleton length, width, branch points, endpoints, and component orientation.
- Add classical scale normalization at `[480 640]` and rerun full classical benchmarks.
- Add synchronized deep learning data augmentation and train a full augmented CRACK500 U-Net.
- Add CRACK500 to DeepCrack zero-shot transfer evaluation for baseline and augmented U-Net models.
- Add full CFD classical method comparison for Sauvola, Canny, and global Otsu.
- Add completion audit tying project requirements to implementation evidence.

## Next Iterations

1. Package final Assignment report once the project behavior is stable.
