#!/usr/bin/env bash
set -e

# Path to the fine-tuned Diffusion Policy model.
if [ -z "$POLICY_PATH" ]; then
    echo "Please set POLICY_PATH to the Diffusion Policy pretrained_model directory."
    exit 1
fi

# Hardware defaults used in this project.
ROBOT_PORT="${ROBOT_PORT:-/dev/ttyACM0}"
OVERVIEW_CAMERA="${OVERVIEW_CAMERA:-2}"
WRIST_CAMERA="${WRIST_CAMERA:-4}"

lerobot-rollout \
  --strategy.type=base \
  --inference.type=sync \
  --policy.path="$POLICY_PATH" \
  --policy.device=cuda \
  --robot.type=so101_follower \
  --robot.port="$ROBOT_PORT" \
  --robot.id=so101_follower_white \
  --robot.cameras="{overview: {type: opencv, index_or_path: $OVERVIEW_CAMERA, width: 640, height: 480, fps: 30, fourcc: MJPG}, wrist: {type: opencv, index_or_path: $WRIST_CAMERA, width: 640, height: 480, fps: 30, fourcc: MJPG}}" \
  --task="Pick up the transparent glass containing the coloured piece, move it above the correct bowl, and tip the piece out of the glass: place the orange piece in the yellow bowl and the yellow piece in the blue bowl." \
  --duration=120 \
  --display_data=false
