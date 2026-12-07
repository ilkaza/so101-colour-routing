# SO-101 Colour Routing

Colour-routing robotic manipulation with ACT, Diffusion Policy, and SmolVLA using [LeRobot](https://github.com/huggingface/lerobot).

The [SO-101 robot](https://huggingface.co/docs/lerobot/main/en/so101) must pick up a transparent glass containing a coloured object and tip the object into the correct bowl:

- **Orange object → yellow bowl**
- **Yellow object → blue bowl**

This repository contains the data-collection, training, and deployment scripts used, together with an action-filter modification used for smoother SmolVLA deployment.

## Project video

[![SO-101 Robot Learning](https://img.youtube.com/vi/A2FqYgL3VR4/maxresdefault.jpg)](https://youtu.be/A2FqYgL3VR4)

Watch the [project video on YouTube](https://youtu.be/A2FqYgL3VR4).

## Resources

- **Dataset:** [ilkaza/so101-colour-routing](https://huggingface.co/datasets/ilkaza/so101-colour-routing)
- **ACT:** [ilkaza/so101-colour-routing-act](https://huggingface.co/ilkaza/so101-colour-routing-act)
- **Diffusion Policy:** [ilkaza/so101-colour-routing-diffusion](https://huggingface.co/ilkaza/so101-colour-routing-diffusion)
- **SmolVLA:** [ilkaza/so101-colour-routing-smolvla](https://huggingface.co/ilkaza/so101-colour-routing-smolvla)
- **Hugging Face Collection:** [SO-101 Colour Routing](https://huggingface.co/collections/ilkaza/so-101-colour-routing)

## Dataset

The dataset contains **80 teleoperated demonstrations**:

- 40 with an orange object
- 40 with a yellow object
- 71,681 frames
- 30 FPS
- maximum episode duration: 30 s
- reset period: 20 s
- overview RGB camera, 640 × 480
- wrist RGB camera, 640 × 480

Demonstrations were collected using an SO-101 leader arm and SO-101 follower arm.

The glass was initialised at random positions within a small region beside a book, which helped prevent the lightweight glass from sliding away during grasping.

See the Hugging Face dataset card for the complete dataset description and interactive episode visualisation.

## Training

Training used **LeRobot v0.6.0** and a single **NVIDIA A100 80 GB GPU**.

### ACT

- 5,000 optimisation steps
- batch size 64
- selected checkpoint: 1,500 steps

The selected checkpoint is available on Hugging Face.

### Diffusion Policy

- approximately 8 epochs
- 8,961 optimisation steps
- batch size 64
- selected checkpoint: 6,723 steps, approximately 6 epochs

Behaviour after approximately 6 epochs was already very similar to the final 8-epoch model, so the 6-epoch checkpoint was used for evaluation.

### SmolVLA

- fine-tuned from [`lerobot/smolvla_base`](https://huggingface.co/lerobot/smolvla_base)
- approximately 6 epochs
- 6,720 optimisation steps
- batch size 64
- selected checkpoint: 6,720 steps

## Evaluation summary

All three selected policies achieved **10/10 successful trials** on the in-distribution colour-routing setup. When the glass is moved far outside the demonstrated region, or when the lighting changes significantly and creates strong shadows, all three methods fail. Under a more moderate lighting shift, ACT and Diffusion Policy still fail, while SmolVLA shows considerably better robustness. For qualitative results, and deployment behaviour see the [project video on YouTube](https://youtu.be/A2FqYgL3VR4).

Deployment locally on the test laptop (**NVIDIA Quadro M2000M 4 GB**) showed substantially different inference rates:

- **ACT:** approximately 7.2 Hz
- **Diffusion Policy:** approximately 1.5 Hz
- **SmolVLA:** approximately 0.8–1 Hz in synchronous deployment

ACT remained responsive, but its motion was slightly less smooth and more abrupt. Diffusion Policy produced smoother motion but showed noticeable stop-start behaviour due to its slower inference rate. Standard synchronous SmolVLA showed long pauses and visible vibration.

## SmolVLA deployment modes

`scripts/rollout_smolvla.sh` supports four deployment modes:

```bash
./scripts/rollout_smolvla.sh sync
./scripts/rollout_smolvla.sh filter
./scripts/rollout_smolvla.sh rtc
./scripts/rollout_smolvla.sh rtc-filter
```

- `sync` — standard synchronous SmolVLA
- `filter` — synchronous SmolVLA with action filtering
- `rtc` — SmolVLA with [Real-Time Chunking (RTC)](https://huggingface.co/docs/lerobot/v0.6.0/en/rtc)
- `rtc-filter` — RTC together with action filtering

### Real-Time Chunking

[Real-Time Chunking (RTC)](https://huggingface.co/docs/lerobot/v0.6.0/en/rtc) allows the policy to generate the next action chunk while the robot continues executing the current one, reducing pauses caused by slow policy inference and encouraging smoother transitions between successive action chunks.

The final RTC configuration used:

```text
execution horizon: 10
maximum guidance weight: 10
prefix attention schedule: EXP
action-loop frequency: 20 Hz
```

RTC removes most of the long pauses, but some visible vibration remains.

### Action filtering

To address the remaining vibration, a simple low-pass filter is applied to the outgoing arm-joint commands, suppressing high-frequency variations while leaving the gripper unfiltered.

The final filtering configuration used:

```text
EMA alpha: 0.08
deadband: 0.25
gripper: unfiltered
```

The exponential moving average (EMA) smooths each new joint command toward the previous filtered command. With `alpha = 0.08`, each update moves 8% of the way toward the new command, providing relatively strong smoothing.

The deadband suppresses small command changes: differences smaller than `0.25` are held at the previous value rather than being sent as new motor commands.

The filter implementation is provided in:

```text
patches/action_filter.patch
```

With both RTC and filtering enabled, the motion became much smoother and nearly continuous, with the large pauses and visible vibration largely removed.

## Usage

### Data collection

To record a dataset:

```bash
./scripts/record_dataset.sh
```

The script defaults to the settings used for this project but allows paths, ports, camera indices, and episode count to be overridden through environment variables.

### Training

Set `DATASET_ROOT` to the local LeRobot dataset directory and run the corresponding script.

ACT:

```bash
DATASET_ROOT="/path/to/dataset" \
./scripts/train_act.sh
```

Diffusion Policy:

```bash
DATASET_ROOT="/path/to/dataset" \
./scripts/train_diffusion.sh
```

SmolVLA:

```bash
DATASET_ROOT="/path/to/dataset" \
SMOLVLA_BASE="/path/to/smolvla_base" \
./scripts/train_smolvla.sh
```

### Deployment

ACT:

```bash
POLICY_PATH="ilkaza/so101-colour-routing-act" \
./scripts/rollout_act.sh
```

Diffusion Policy:

```bash
POLICY_PATH="ilkaza/so101-colour-routing-diffusion" \
./scripts/rollout_diffusion.sh
```

SmolVLA:

```bash
POLICY_PATH="ilkaza/so101-colour-routing-smolvla" \
./scripts/rollout_smolvla.sh sync
```

The robot port and camera indices can be overridden through environment variables if they differ from the hardware configuration used in this project.

## LeRobot

The experiments, robot setup, calibration, and SO-101 configuration follow [**LeRobot v0.6.0**](https://huggingface.co/docs/lerobot/v0.6.0/index).

## License

This repository is licensed under the [Apache License 2.0](LICENSE).

> **AI assistance note:** Parts of the README and code were AI-assisted, then reviewed and verified by the author.


