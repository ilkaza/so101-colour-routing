#!/usr/bin/env bash
set -e

# First argument selects the SmolVLA deployment mode.
MODE="${1:-}"

if [ -z "$MODE" ]; then
    echo "Usage: $0 {sync|filter|rtc|rtc-filter}"
    exit 1
fi

# Path to the fine-tuned SmolVLA model.
if [ -z "$POLICY_PATH" ]; then
    echo "Please set POLICY_PATH to the SmolVLA pretrained_model directory."
    exit 1
fi

# Hardware defaults used in this project.
ROBOT_PORT="${ROBOT_PORT:-/dev/ttyACM0}"
OVERVIEW_CAMERA="${OVERVIEW_CAMERA:-2}"
WRIST_CAMERA="${WRIST_CAMERA:-4}"

# Common rollout arguments shared by all four modes.
COMMON_ARGS=(
    --strategy.type=base
    --policy.path="$POLICY_PATH"
    --policy.device=cuda
    --robot.type=so101_follower
    --robot.port="$ROBOT_PORT"
    --robot.id=so101_follower_white
    --robot.cameras="{overview: {type: opencv, index_or_path: $OVERVIEW_CAMERA, width: 640, height: 480, fps: 30, fourcc: MJPG}, wrist: {type: opencv, index_or_path: $WRIST_CAMERA, width: 640, height: 480, fps: 30, fourcc: MJPG}}"
    --rename_map='{"observation.images.overview": "observation.images.camera1", "observation.images.wrist": "observation.images.camera2"}'
    --task="Pick up the transparent glass containing the coloured piece and tip the piece into the correct bowl: tip the orange piece into the yellow bowl and tip the yellow piece into the blue bowl."
    --duration=120
    --display_data=false
)

case "$MODE" in
    sync)
        lerobot-rollout \
            --inference.type=sync \
            "${COMMON_ARGS[@]}"
        ;;

    filter)
        LEROBOT_ACTION_EMA_ALPHA=0.08 \
        LEROBOT_ACTION_DEADBAND=0.25 \
        lerobot-rollout \
            --inference.type=sync \
            "${COMMON_ARGS[@]}"
        ;;

    rtc)
        lerobot-rollout \
            --inference.type=rtc \
            --inference.rtc.execution_horizon=10 \
            --inference.rtc.max_guidance_weight=10.0 \
            --inference.rtc.prefix_attention_schedule=EXP \
            --fps=20 \
            "${COMMON_ARGS[@]}"
        ;;

    rtc-filter)
        LEROBOT_ACTION_EMA_ALPHA=0.08 \
        LEROBOT_ACTION_DEADBAND=0.25 \
        lerobot-rollout \
            --inference.type=rtc \
            --inference.rtc.execution_horizon=10 \
            --inference.rtc.max_guidance_weight=10.0 \
            --inference.rtc.prefix_attention_schedule=EXP \
            --fps=20 \
            "${COMMON_ARGS[@]}"
        ;;

    *)
        echo "Unknown mode: $MODE"
        echo "Usage: $0 {sync|filter|rtc|rtc-filter}"
        exit 1
        ;;
esac
