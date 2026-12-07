#!/usr/bin/env bash
set -euo pipefail

# Dataset.
DATASET_REPO_ID="${DATASET_REPO_ID:-local/so101_colour_routing}"
DATASET_ROOT="${DATASET_ROOT:-}"

if [ -z "$DATASET_ROOT" ]; then
    echo "Please set DATASET_ROOT to the colour-routing dataset directory."
    exit 1
fi

# Training output.
OUTPUT_DIR="${OUTPUT_DIR:-outputs/train/act_colour_routing_bs64_5000}"
JOB_NAME="${JOB_NAME:-act_colour_routing_bs64_5000}"

lerobot-train \
  --dataset.repo_id="$DATASET_REPO_ID" \
  --dataset.root="$DATASET_ROOT" \
  --policy.type=act \
  --policy.device=cuda \
  --policy.push_to_hub=false \
  --output_dir="$OUTPUT_DIR" \
  --job_name="$JOB_NAME" \
  --steps=5000 \
  --batch_size=64 \
  --num_workers=4 \
  --log_freq=50 \
  --save_freq=500 \
  --seed=1000 \
  --wandb.enable=false
