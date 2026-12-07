#!/usr/bin/env bash
set -e

# Dataset collection settings.
DATASET_REPO_ID="${DATASET_REPO_ID:-local/so101_colour_routing}"
NUM_EPISODES="${NUM_EPISODES:-80}"
EPISODE_TIME_S="${EPISODE_TIME_S:-30}"
RESET_TIME_S="${RESET_TIME_S:-20}"
FPS="${FPS:-30}"

# Hardware defaults used in this project.
ROBOT_PORT="${ROBOT_PORT:-/dev/ttyACM0}"
LEADER_PORT="${LEADER_PORT:-/dev/ttyACM1}"
OVERVIEW_CAMERA="${OVERVIEW_CAMERA:-2}"
WRIST_CAMERA="${WRIST_CAMERA:-4}"

lerobot-record \
  --robot.type=so101_follower \
  --robot.port="$ROBOT_PORT" \
  --robot.id=so101_follower_white \
  --robot.cameras="{overview: {type: opencv, index_or_path: $OVERVIEW_CAMERA, width: 640, height: 480, fps: 30, fourcc: MJPG}, wrist: {type: opencv, index_or_path: $WRIST_CAMERA, width: 640, height: 480, fps: 30, fourcc: MJPG}}" \
  --teleop.type=so101_leader \
  --teleop.port="$LEADER_PORT" \
  --teleop.id=so101_leader_black \
  --dataset.repo_id="$DATASET_REPO_ID" \
  --dataset.single_task="Pick up the transparent glass containing the coloured piece and tip the piece into the correct bowl: tip the orange piece into the yellow bowl and tip the yellow piece into the blue bowl." \
  --dataset.num_episodes="$NUM_EPISODES" \
  --dataset.episode_time_s="$EPISODE_TIME_S" \
  --dataset.reset_time_s="$RESET_TIME_S" \
  --dataset.fps="$FPS" \
  --dataset.push_to_hub=false \
  --display_data=true
