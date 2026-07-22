# Data Inventory

## Available Datasets

| Dataset | Location | Current Use |
|---|---|---|
| CFD / CrackForest | `datasets/pavement crack datasets/CFD` | Default classical evaluation dataset. |
| CrackForest clone | `datasets/CrackForest-dataset` | Alternative CFD source with `.mat` and `.seg` masks. |
| DeepCrack | `datasets/DeepCrack/dataset` | Default U-Net training and smoke evaluation dataset. |
| CRACK500 | `datasets/pavement crack datasets/CRACK500` | Larger train/validation/test source for robustness checks. |
| GAPS384, AEL, cracktree200 | `datasets/pavement crack datasets/...` | Future cross-dataset testing sources. |

## Verified Pair Counts

| Dataset | Split | Image/Mask Pairs |
|---|---:|---:|
| CFD | test | 118 |
| DeepCrack | train | 300 |
| DeepCrack | test | 237 |
| CRACK500 | train | 1896 |
| CRACK500 | val | 348 |
| CRACK500 | test | 1124 |

## Mask Conventions

| Dataset | Background | Crack |
|---|---:|---:|
| CFD | 0 | 1 |
| DeepCrack | 0 | 255 |
| CRACK500 | 0 | 1 |

The package normalizes masks through `crack.readMask` and `crack.createPixelLabelDatastore`.
