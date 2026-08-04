# Pavement Crack Segmentation in MATLAB

A reproducible MATLAB project for detecting, segmenting, and measuring pavement cracks with both classical image processing and U-Net models. It includes dataset adapters for CFD, DeepCrack, and CRACK500; training and full-split evaluation scripts; tiled inference for thin cracks; quantitative metrics; unit tests; and an interactive comparison app.

![Crack segmentation dashboard](docs/figures/cfd_014_unet_tiled_gui.png)

## Highlights

- Classical baseline using orientation-preserving scale normalisation, Gaussian smoothing, CLAHE, adaptive thresholding, morphology, skeletonisation, and pruning.
- U-Net training, inference, threshold tuning, and cross-dataset evaluation.
- Synchronous geometric and photometric augmentation for image/mask pairs.
- Tiled inference for high-resolution CFD and uploaded images, avoiding thin-crack loss caused by whole-image resizing.
- Precision, recall, F1, IoU, crack geometry, topology, and elapsed-time reporting.
- MATLAB desktop app for browsing datasets, importing images or folders, comparing methods, tuning thresholds, and exporting review figures.

## Requirements

The project was developed with **MATLAB R2026a**. The core workflow uses:

- Image Processing Toolbox
- Deep Learning Toolbox (required for U-Net training and inference)
- Computer Vision Toolbox
- Statistics and Machine Learning Toolbox

A supported GPU is optional but strongly recommended for training and full-dataset inference. The classical pipeline can run on CPU.

## Repository Layout

| Path | Purpose |
|---|---|
| `ELEC9773CrackSegmentation.prj` | MATLAB project file and recommended project entry point. |
| `apps/CrackSegmentationApp.m` | Programmatic desktop app. |
| `scripts/runApp.m` | Main interactive entry point. |
| `scripts/runTests.m` | Full MATLAB test-suite entry point. |
| `scripts/train*.m` | Reproducible U-Net training entry points. |
| `scripts/run*.m` | Classical, U-Net, and transfer-evaluation entry points. |
| `scripts/tune*.m` | Classical-parameter and U-Net-threshold tuning entry points. |
| `src/+crack/` | Reusable `crack` package: data loading, segmentation, training, evaluation, and visualisation. |
| `tests/` | Unit and desktop integration tests. |
| `docs/project/` | Design notes, evaluation policy, usage details, and experiment documentation. |
| `docs/figures/` | Selected figures retained as documentation. |
| `datasets/` | Local-only datasets; intentionally not tracked. |
| `models/` | Local-only trained model files; intentionally not tracked. |
| `results/` | Generated metrics, predictions, and exports; intentionally not tracked. |

`Attempt one` is now the repository root. There is no additional wrapper directory, and the obsolete `Attempt two` implementation is not part of this project.

## Setup

1. Clone the repository and enter its root directory.

   ```bash
   git clone https://github.com/RomanticD/ELEC9773-crack-segmentation.git
   cd ELEC9773-crack-segmentation
   ```

2. Obtain the separately distributed model/data bundle from the maintainer. Extract it into the repository root without changing the directory names. The result must contain `models/` and `datasets/` as described below.

3. Open `ELEC9773CrackSegmentation.prj` in MATLAB. Alternatively, start MATLAB in the repository root and load the project programmatically:

   ```matlab
   openProject("ELEC9773CrackSegmentation.prj")
   ```

4. Launch the app or run the tests:

   ```matlab
   run("scripts/runApp.m")
   run("scripts/runTests.m")
   ```

The scripts derive the project root from their own location, so they do not require machine-specific absolute paths.

## Files Distributed Separately

Large datasets, trained weights, generated results, and source course documents are excluded from Git. A clone contains the code and documentation but **does not contain the following model files**. Place each file directly under `models/`:

| Required path | Purpose | Approximate size |
|---|---|---:|
| `models/T5_crack_unet_v2.mat` | Default U-Net for all built-in datasets and custom-model integration reference; the app falls back to the smaller bundled models when absent. | 65.6 MiB |
| `models/unet_crack500_augmented.mat` | Augmented CRACK500 U-Net; default for CFD/uploaded tiled inference. | 2.5 MiB |
| `models/unet_crack500_full.mat` | Full CRACK500 U-Net baseline. | 2.5 MiB |
| `models/unet_deepcrack_full.mat` | Full DeepCrack U-Net; default for DeepCrack inference. | 2.5 MiB |
| `models/unet_deepcrack_medium.mat` | Medium DeepCrack baseline. | 2.5 MiB |
| `models/unet_smoke.mat` | Small smoke-test network. | 0.7 MiB |

The local data bundle must preserve these dataset roots:

```text
datasets/
├── DeepCrack/dataset/
│   ├── train_img/
│   ├── train_lab/
│   ├── test_img/
│   └── test_lab/
└── pavement crack datasets/
    ├── CFD/
    │   ├── cfd_image/
    │   └── cfd_gt/
    └── CRACK500/
        ├── valdata/
        ├── testdata/
        ├── traincrop/
        ├── valcrop/
        └── testcrop/
```

The repository never auto-downloads these assets. This is deliberate: the files are large, the trained weights are distributed separately, and each third-party dataset remains subject to its own licence and usage terms. Do not commit a received asset bundle; the root `.gitignore` keeps these paths untracked.

## Main Entry Points

### Interactive app

```matlab
run("scripts/runApp.m")
```

The app supports dataset/sample selection, single-image and folder import, classical segmentation, bundled or custom U-Net loading, score-threshold adjustment, ground-truth metrics when masks are available, and figure export. Uploaded images can be processed without masks; metric fields remain empty in that case.

### Tests

```matlab
run("scripts/runTests.m")
```

The full suite includes dataset-discovery and desktop integration tests, so the external datasets and `models/T5_crack_unet_v2.mat` must be installed first. Tests create temporary model data where appropriate and do not write trained models into Git.

### Classical baselines

```matlab
run("scripts/runClassicalBaseline.m")          % full CFD evaluation
run("scripts/compareClassicalMethodsCfd.m")   % Sauvola, Canny, and Otsu
run("scripts/runClassicalDeepCrackFull.m")
run("scripts/tuneClassicalCrack500.m")       % 50 full validation images
run("scripts/runClassicalCrack500Crops.m")   % 1124 held-out test crops
run("scripts/runClassicalCrack500Full.m")    % 200 full test images
```

CRACK500 crops and original full images use separate validation-selected
classical profiles; their metrics are not directly comparable.

### U-Net training and evaluation

```matlab
run("scripts/trainUnetDeepCrack.m")
run("scripts/trainUnetCrack500.m")
run("scripts/trainUnetCrack500Augmented.m")

run("scripts/tuneUnetThresholdDeepCrackFull.m")
run("scripts/tuneUnetThresholdCrack500Full.m")
run("scripts/tuneUnetThresholdCrack500Augmented.m")

run("scripts/runUnetDeepCrackFull.m")
run("scripts/runUnetCrack500Full.m")
run("scripts/runUnetCrack500AugmentedFull.m")
run("scripts/runUnetCrack500ToDeepCrackFull.m")
run("scripts/runUnetCrack500AugmentedToDeepCrackFull.m")
run("scripts/runUnetCfdTiled.m")
```

Training scripts write `.mat` weights to `models/`; evaluation and tuning scripts write timestamped outputs to `results/`. Both locations are ignored by Git.

## Reproducibility and Evaluation Policy

- Use tuning/quick scripts only for iteration; do not report their subset metrics as final results.
- Select thresholds on the validation split, then evaluate once on the held-out full test split.
- Keep image/mask augmentation synchronised.
- Keep separately supplied models and datasets unchanged, and record any local replacement in experiment notes.
- Do not commit generated results or local data. Promote only selected, documented figures to `docs/figures/` when they are needed to explain a result.

See [`docs/project/usage.md`](docs/project/usage.md) for the complete run guide and [`docs/project/evaluation_policy.md`](docs/project/evaluation_policy.md) for the quick-versus-full evaluation rules.

## Notes on Third-Party Data

CFD/CrackForest, DeepCrack, and CRACK500 are not relicensed by this repository. Anyone receiving the data bundle is responsible for complying with the original dataset terms, attribution requirements, and any restriction to research or educational use.

## Citation

If this repository supports academic work, cite the original dataset and method papers listed in the dataset documentation and project notes. This repository contains an educational implementation and does not replace those citations.
