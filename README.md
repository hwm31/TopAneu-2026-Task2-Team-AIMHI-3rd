# TopAneu-2026-Task2-Team-AIMHI-3rd

Inference code and model weights of **Team AIMHI**, 3rd place in **Task 2** (multiclass aneurysm location
segmentation) of the [TopAneu-26 challenge](https://topaneu-26.grand-challenge.org/).

Given one head CTA or MRA volume, the container writes a mask in which every detected intracranial aneurysm
carries one of 52 anatomical location labels.

**Looking for Task 1 (aneurysm location classification)?** See
[TopAneu-2026-Task1-Team-AIMHI-3rd](https://github.com/hwm31/TopAneu-2026-Task1-Team-AIMHI-3rd).

## Award

Team AIMHI received **third place in Task 2, Vessel-Specific Segmentation**, of the MICCAI 2026 TopAneu challenge
(Strasbourg, 27 September 2026).

<p align="center">
  <img src="assets/certificate.jpg" alt="MICCAI 2026 TopAneu certificate, third place, Task 2 Vessel-Specific Segmentation, team AIMHI" width="640">
</p>

## Results

Hidden-test leaderboard result of this configuration:

| Dice | VolSim | HD95 | Precision | Recall | F1 | MCC |
|---|---|---|---|---|---|---|
| 0.1936 | 0.2156 | 211.6 | 0.3839 | 0.5031 | 0.3750 | 0.4624 |

This repository covers **inference only**. Training code is not included.

## Method

<p align="center">
  <img src="assets/architecture.png" alt="Pipeline: a CTA or MRA volume feeds an aneurysm detector and a vessel segmentation model; candidates are filtered, described by anatomical features, classified by a random forest, assembled into a location map and checked by a patch CNN" width="100%">
</p>

1. **Normalisation**: robust z-score over the foreground, with a separate foreground rule for CT and MR.
2. **Aneurysm detection**: nnU-Net v2 `3d_fullres`, 3 classes (background / vessel / aneurysm), average of 3 folds.
3. **Vessel segmentation**: 36 classes, nnU-Net v2 ResEnc-M trained with the Skeleton Recall loss and class
   weights, followed by rule-based post-processing.
4. **Branch-point graph** extracted from the vessel map.
5. **Candidate filter**: keep candidates of at least 12 voxels that lie within 1 mm of a vessel.
6. **Location assignment**: a random forest on 112 anatomical features. When the best class is on the ICA and
   the second class is close (probability ratio above 0.7), the central 35 % of the candidate's voxels are
   given the second class. The challenge metrics score presence per class, so this hedges close calls.
7. **False-positive filter**: a 3D patch CNN removes candidates that score below a fixed threshold.

## Usage

Requirements: Linux, Docker with the NVIDIA container toolkit, and a GPU. The weights need 1.6 GB of disk space
and the image about 9 GB. CPU also works but is much slower.

```bash
git clone https://github.com/hwm31/TopAneu-2026-Task2-Team-AIMHI-3rd.git
cd TopAneu-2026-Task2-Team-AIMHI-3rd
./download_weights.sh                # 1.63 GB from the v1.0 release, checksums verified
docker build --platform linux/amd64 -t topaneu-26-task2-aimhi .
docker run --rm --gpus all --network none \
  -v /path/to/case:/input:ro -v /path/to/output:/output \
  topaneu-26-task2-aimhi
```

`/path/to/output` must be writable by the container's non-root user. Input and output follow the Grand
Challenge interface, one case per run:

```
/input/inputs.json                               see below
/input/images/head-ct-angio/<case>.mha           for a CTA
/input/images/head-mr-angio/<case>.mha           for an MRA
/output/images/aneurysm-segmentation/output.mha  uint8, same geometry as the input, 0 = background
```

`inputs.json` tells the container the modality; the file name is never used for that:

```json
[{"socket": {"slug": "head-ct-angiography"}}]
```

Use `head-mr-angiography` for an MRA. Label numbers and names are in
`topaneu/dataset/TopAneu/dataset_split.json`.

The submitted settings are fixed in the `Dockerfile` (`TOPANEU_DET_FOLDS=0,1,2`, `TOPANEU_MIN_VOX=12`,
`TOPANEU_TOPK_FRAC=0.35`). Keep them to reproduce the submission.

## Repository layout

| Path | Content |
|---|---|
| `app/` | Container entry point, pipeline orchestration, false-positive filter |
| `topaneu/code/sblee/nnunet/scripts/` | Detection, vessel post-processing, branch points, location assignment. `pipeline_case.py` runs one case |
| `topaneu/vendor/Skeleton-Recall/` | Modified nnU-Net fork, needed to load the vessel model |
| `topaneu/dataset/`, `topaneu/nnunet/`, `topaneu/experiments/` | Label names and vessel post-processing parameters |
| `model/` | Network weights, created by `download_weights.sh` |
| `assets/` | Architecture figure and award certificate |
| `WEIGHTS.md`, `weights.md5` | Description and checksums of the weights |

Folder names such as `sblee` and `Dataset722_TopAneuPjh3cls417` are internal names that the code and the
checkpoints refer to, so they are kept as submitted. Many code comments are in Korean.

## Differences from the submitted container

The inference code and weights are the submitted ones. Files that inference does not use were removed, and
`dataset_split.json` was reduced to the list of location names.

## Data

All models were trained only on the TopAneu-26 training release, without external data or external pre-trained
weights. The data are not redistributed here. They come from the TopAneu 2026 challenge
(https://topaneu-26.grand-challenge.org/); the owners are the contributing institutions, including Lausanne
University Hospital (CHUV), Geneva University Hospitals (HUG), University Medical Center Utrecht (UMCU) and
Mie Chuo Medical Center. The data terms allow non-commercial use with attribution; commercial use needs
permission from the data owners.

This software is for research only and is not a medical device.

## License

Our code is released under the [MIT License](LICENSE). Third-party parts keep their own licences, see
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
