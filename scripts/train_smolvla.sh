#!/usr/bin/env bash
set -euo pipefail

# Dataset.
DATASET_REPO_ID="${DATASET_REPO_ID:-local/so101_colour_routing}"
DATASET_ROOT="${DATASET_ROOT:-}"

if [ -z "$DATASET_ROOT" ]; then
    echo "Please set DATASET_ROOT to the colour-routing dataset directory."
    exit 1
fi

# SmolVLA base model.
SMOLVLA_BASE="${SMOLVLA_BASE:-}"

if [ -z "$SMOLVLA_BASE" ]; then
    echo "Please set SMOLVLA_BASE to the SmolVLA base model directory or model path."
    exit 1
fi

# Training output.
OUTPUT_DIR="${OUTPUT_DIR:-outputs/train/smolvla_colour_routing_bs64_6epochs}"
JOB_NAME="${JOB_NAME:-smolvla_colour_routing_bs64_6epochs}"

lerobot-train \
  --policy.path="$SMOLVLA_BASE" \
  --policy.device=cuda \
  --policy.push_to_hub=false \
  --dataset.repo_id="$DATASET_REPO_ID" \
  --dataset.root="$DATASET_ROOT" \
  --rename_map='{"observation.images.overview": "observation.images.camera1", "observation.images.wrist": "observation.images.camera2"}' \
  --output_dir="$OUTPUT_DIR" \
  --job_name="$JOB_NAME" \
  --steps=6720 \
  --batch_size=64 \
  --num_workers=8 \
  --log_freq=100 \
  --save_freq=2240 \
  --seed=1000 \
  --wandb.enable=false
