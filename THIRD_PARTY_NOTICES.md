# Third-party notices

The MIT licence in `LICENSE` covers our own code. The parts below are the work of others and stay under the
Apache License 2.0; the full text is in `topaneu/vendor/Skeleton-Recall/LICENSE`.

## Skeleton Recall (nnU-Net v2 fork)

* Path: `topaneu/vendor/Skeleton-Recall/`
* Source: https://github.com/MIC-DKFZ/Skeleton-Recall, compared against commit `bbd958f`
* It contains [nnU-Net](https://github.com/MIC-DKFZ/nnUNet), also Apache 2.0.

Changes relative to that commit:

| File (under `nnunetv2/`) | Change |
|---|---|
| `inference/predict_from_raw_data.py` | modified |
| `inference/export_prediction.py` | modified |
| `run/load_pretrained_weights.py` | modified |
| `preprocessing/normalization/topaneu_norm.py` | added |
| `training/nnUNetTrainer/nnUNetTrainerSkeletonRecallNoMirroring_{250ep,500ep,1000ep}.py` | added |
| `training/nnUNetTrainer/nnUNetTrainerSkeletonRecallNoMirroringClassWeighted_500ep.py` | added |
| `training/nnUNetTrainer/nnUNetTrainerSkeletonRecallNoMirroringClassWeightedV2_500ep.py` | added |

The upstream `documentation/` folder was removed.

Please cite:

* Kirchhoff et al., "Skeleton Recall Loss for Connectivity Conserving and Resource Efficient Segmentation of
  Thin Tubular Structures", ECCV 2024. https://arxiv.org/abs/2404.03010
* Isensee et al., "nnU-Net: a self-configuring method for deep learning-based biomedical image segmentation",
  Nature Methods 18, 203-211 (2021).

## TopAneu-26 submission template

* Path: `app/main.py`, unmodified. `app/inference.py` and the `Dockerfile` follow the same template.
* Source: https://github.com/Bangulli/TopAneu-26
