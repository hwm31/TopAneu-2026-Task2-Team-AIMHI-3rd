# TopAneu-26 Task 2 — Team AIMHI — self-contained inference container (re-packaged October 2026)
# = the submitted Task 2 algorithm: sblee front end + assigner, jslee hallucination filter,
#   minimum candidate size 12 voxels, proportional runner-up piece (35 %). All weights are inside the image.
#
# Base image is pinned to torch 2.5.1+cu121, NOT the GC template's 2.9.1/cu12.6: the detector and
# vessel checkpoints were validated at 2.5.1 and upstream inference differs subtly across versions.
FROM --platform=linux/amd64 pytorch/pytorch:2.5.1-cuda12.1-cudnn9-runtime

ENV PYTHONUNBUFFERED=1
RUN groupadd -r user && useradd -m --no-log-init -r -g user user

WORKDIR /opt/app
COPY --chown=user:user requirements.txt /opt/app/
RUN python -m pip install --no-cache-dir --requirement /opt/app/requirements.txt

# sblee's bundle: pipeline scripts, the vendored nnU-Net fork, dataset_split.json (class names)
# and the GT-learned vessel post-processing parameters.
COPY --chown=user:user topaneu/ /opt/app/topaneu/
# orchestrator, GC entry point, and the two jslee modules the patch filter needs
COPY --chown=user:user app/ /opt/app/
# Weights inside the image, at the path the Grand Challenge runtime used for the model tarball
# (detector folds 0-2, vessel model, patch filter). /opt/app/topaneu/models links here.
COPY --chown=user:user model/ /opt/ml/model/
COPY --chown=user:user WEIGHTS.md /opt/app/

ENV TOPANEU_BUNDLE=/opt/app/topaneu
ENV nnUNet_raw=/opt/app/topaneu/nnunet/nnUNet_raw \
    nnUNet_preprocessed=/opt/app/topaneu/nnunet/nnUNet_preprocessed \
    nnUNet_results=/opt/app/models
# Runtime/accuracy dial. 5 folds is the validated configuration but measures ~426 s/case on a T4
# against a 420 s limit; lower it if the sanity check says the budget is exceeded.
# 3 folds, not 5: measured 0.4492 vs 0.4348 at the assigner -- more accurate AND ~55 s faster.
# The 5-fold probability average was blurring the detector rather than stabilising it.
ENV TOPANEU_DET_FOLDS=0,1,2
ENV TOPANEU_TIMING=1
# submitted configuration
ENV TOPANEU_MIN_VOX=12
ENV TOPANEU_TOPK_FRAC=0.35

USER user
ENTRYPOINT ["python", "main.py"]
