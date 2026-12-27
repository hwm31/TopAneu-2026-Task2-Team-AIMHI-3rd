# TopAneu-26 Task 2 — Team AIMHI — model weights in this image

All weights are inside the image. The network weights live in `/opt/ml/model` (the path the Grand Challenge
runtime used for our separately uploaded model tarball; `/opt/app/topaneu/models` links there), and the
location classifier is in the code tree. `python main.py` runs inference with no mount and no download.

| Component | File(s) | Training data |
|---|---|---|
| Aneurysm detector — nnU-Net v2 3d_fullres PlainConvUNet, 3 classes (background / vessel / aneurysm), 250 epochs, folds 0–2 of 5 (softmax average) | `models/detector/Dataset722_TopAneuPjh3cls417/.../fold_{0,1,2}/checkpoint_best.pth` | TopAneu-26 training release, training split (5-fold CV) |
| 36-class vessel segmentation — nnU-Net v2 ResEnc-M, Skeleton-Recall loss, class-weighted, no mirroring, 500 epochs, fold 0 | `models/vessel/Dataset800_TopAneuVessel417/.../fold_0/checkpoint_best.pth` | TopAneu-26 training release, training split, organizer-provided vessel masks as targets |
| Location classifier — random forest (500 trees) on 112 anatomical features, prior-corrected | `/opt/app/topaneu/code/sblee/nnunet/analysis/final_rf_seed3.pkl` | TopAneu-26 training release, training split |
| False-positive (hallucination) filter — 3D patch CNN, 4-channel 64³ patches | `patchclf/headA.pt`, `patchclf/meta.json` | TopAneu-26 training release, training split |

**Set A — trained only on the TopAneu challenge training data: this package.**
**Set B — trained with additional external data: not applicable.** No external imaging data, no external
pre-trained weights and no synthetic data were used.

Submitted configuration (set as ENV in the image): `TOPANEU_DET_FOLDS=0,1,2` · `TOPANEU_MIN_VOX=12` ·
`TOPANEU_TOPK_FRAC=0.35`. Leaderboard (hidden test, Task 2): Dice 0.1936 · VolSim 0.2156 · HD95 211.6 ·
P 0.3839 · R 0.5031 · F1 0.3750 · MCC 0.4624.

## File hashes (MD5)

| Path in image | Bytes | MD5 |
|---|---|---|
| `/opt/ml/model/models/detector/Dataset722_TopAneuPjh3cls417/nnUNetTrainer_250epochs__nnUNetPlans__3d_fullres/dataset.json` | 413 | `b800434ac147b1dbe02800fa7c59be38` |
| `/opt/ml/model/models/detector/Dataset722_TopAneuPjh3cls417/nnUNetTrainer_250epochs__nnUNetPlans__3d_fullres/fold_0/checkpoint_best.pth` | 246,513,954 | `8ce281d35dda23b8967c7b5e56a3ae09` |
| `/opt/ml/model/models/detector/Dataset722_TopAneuPjh3cls417/nnUNetTrainer_250epochs__nnUNetPlans__3d_fullres/fold_1/checkpoint_best.pth` | 246,509,282 | `2d9e1dade636881c0e7abbf97b119033` |
| `/opt/ml/model/models/detector/Dataset722_TopAneuPjh3cls417/nnUNetTrainer_250epochs__nnUNetPlans__3d_fullres/fold_2/checkpoint_best.pth` | 246,511,202 | `2fc5d472cb5c9edf4e57dd04164734db` |
| `/opt/ml/model/models/detector/Dataset722_TopAneuPjh3cls417/nnUNetTrainer_250epochs__nnUNetPlans__3d_fullres/plans.json` | 16,080 | `59572b3944c8dca63a708941311a36be` |
| `/opt/ml/model/models/vessel/Dataset800_TopAneuVessel417/nnUNetTrainerSkeletonRecallNoMirroringClassWeightedV2_500ep__nnUNetResEncUNetMPlans__3d_fullres/dataset.json` | 1,080 | `e6b296f1f4671ab3ce08f279b56a1a5f` |
| `/opt/ml/model/models/vessel/Dataset800_TopAneuVessel417/nnUNetTrainerSkeletonRecallNoMirroringClassWeightedV2_500ep__nnUNetResEncUNetMPlans__3d_fullres/fold_0/checkpoint_best.pth` | 816,957,554 | `30798985793d01bd3e5b363bfb29b607` |
| `/opt/ml/model/models/vessel/Dataset800_TopAneuVessel417/nnUNetTrainerSkeletonRecallNoMirroringClassWeightedV2_500ep__nnUNetResEncUNetMPlans__3d_fullres/plans.json` | 16,164 | `93e72636d24cb22334e040a0dca15211` |
| `/opt/ml/model/patchclf/headA.pt` | 3,556,872 | `13ce5ea91f3f4eff51dc811150623d63` |
| `/opt/ml/model/patchclf/meta.json` | 291 | `283e15fc746af3fd1629c349a610dc17` |
| `/opt/app/topaneu/code/sblee/nnunet/analysis/final_rf_seed3.pkl` | 70,470,617 | `9b280d7c2499210a1e510d23a20a305a` |

Verify inside the container, e.g. `docker run --rm --entrypoint md5sum <image> /opt/ml/model/patchclf/headA.pt`.
