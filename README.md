# Non-Invasive Pre-Incubation Chick Egg Sexing

Source code, hardware control firmware, and research manuscripts for non-invasive pre-incubation avian sex determination using egg morphometry, deep transfer learning (Inception-v3), and automated electro-mechanical sorting.

Author: **Muja Kayadan**

## Repository Structure

```text
egg-sexing/
├── src/
│   ├── morphology_matlab/   # MATLAB / GNU Octave morphometric feature extraction & classifiers
│   ├── cnn_python/          # TensorFlow Inception-v3 transfer learning, K-Means & serial bridge
│   └── arduino/             # Arduino firmware for automated conveyor / diverter sorting
├── papers/
│   ├── paper1/              # Scientific Reports (2023) manuscript: Egg Shape Index study
│   └── paper2/              # Comparative CNN + Morphology + Automated Sorter manuscript
├── LICENSE                  # All Rights Reserved (Proprietary)
└── README.md
```

## Components

### 1. Morphometric Feature Extraction & Classical ML (`src/morphology_matlab/`)
- **MATLAB Classification (`trainClassifier60eggs.m`)**: Decision tree (`Fine_Tree`) / ensemble training pipeline on 60-egg morphometric features (major axis, minor axis, eccentricity, shape index, mass) for pre-incubation sex classification.
- **GNU Octave Pipeline (`Run.m`, `get_bw_image.m`, `get_regionprops_stats.m`, `add_shapeindexbb.m`, `drawEllipse.m`, `write_regionprops_stats.m`, `concat.m`, `functional.m`)**: Automated batch image segmentation, bounding-box and ellipse fitting, shape index computation, and Excel/CSV feature export, bundled with `natsort/` for deterministic file ordering.

### 2. Deep Learning & Image Processing (`src/cnn_python/`)
- **Inception-v3 Transfer Learning (`retrain.py`, `test.py`)**: TensorFlow bottleneck feature extraction and final-layer retraining on egg image datasets.
- **Unsupervised & Preprocessing Utilities (`findThreshold.py`, `K Means Python.py`, `PhotoSeperatingAutomation.py`, `randomfileselect.py`)**: Thresholding, clustering, and dataset split helpers.
- **Hardware Serial Bridge (`seri_deneme.py`)**: Real-time serial communication between Python inference and the Arduino sorter controller.

### 3. Automated Sorting Hardware (`src/arduino/`)
- **`Python-Communication.ino`**: Arduino sketch receiving classification decisions over serial and actuating the sorting mechanism.

## Manuscripts (`papers/`)

- **`papers/paper1/`**: *High Accuracy Gender Determination Using the Egg Shape Index* — Muja Kayadan and Yunus Uzun (published in *Scientific Reports* (2023) 13:504, DOI: `10.1038/s41598-023-27772-4`).
- **`papers/paper2/`**: Comparative study combining GNU Octave morphometry, TensorFlow Inception-v3 transfer learning, and an automated SolidWorks/Arduino egg sorting prototype — Muja Kayadan.

## Datasets & Large Artifacts

Raw egg image datasets, pre-trained `.pb` / `.tgz` TensorFlow graphs, bottleneck feature caches, and TensorBoard event logs are excluded from version control via `.gitignore`. Configure local dataset paths in the respective scripts before running.

## License

Copyright (c) 2023–2026 Muja Kayadan. All Rights Reserved.

The source code, scripts, firmware, and unpublished materials in this repository are proprietary and may not be used, copied, modified, merged, published, distributed, sublicensed, or sold without explicit prior written permission from the copyright holder. The published *Scientific Reports* (2023) article at DOI `10.1038/s41598-023-27772-4` remains governed by its publisher's CC BY 4.0 terms. See [LICENSE](LICENSE) for details.
