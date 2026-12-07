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
OUTPUT_DIR="${OUTPUT_DIR:-outputs/train/diffusion_colour_routing_bs64_8epochs}"
JOB_NAME="${JOB_NAME:-diffusion_colour_routing_bs64_8epochs}"

lerobot-train \
  --dataset.repo_id="$DATASET_REPO_ID" \
  --dataset.root="$DATASET_ROOT" \
  --policy.type=diffusion \
  --policy.device=cuda \
  --policy.push_to_hub=false \
  --policy.resize_shape='[240,320]' \
  --policy.crop_ratio=1.0 \
  --policy.down_dims='[256,512,1024]' \
  --policy.num_inference_steps=10 \
  --output_dir="$OUTPUT_DIR" \
  --job_name="$JOB_NAME" \
  --steps=8961 \
  --batch_size=64 \
  --num_workers=8 \
  --log_freq=100 \
  --save_freq=2241 \
  --seed=1000 \
  --wandb.enable=false
