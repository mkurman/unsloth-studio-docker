# CLI Commands

Command-line interface for Unsloth Studio.

## Installation

### Linux / WSL / MacOS

```bash
curl -fsSL https://raw.githubusercontent.com/unslothai/unsloth/main/install.sh | sh
```

### Windows PowerShell

```powershell
irm https://raw.githubusercontent.com/unslothai/unsloth/main/install.ps1 | iex
```

## Studio Commands

```bash
# Launch studio
unsloth studio

# With host and port
unsloth studio -H 0.0.0.0 -p 8888

# First-time setup
unsloth studio setup
```

## Training

```bash
# Train from config
unsloth train --config training_config.yaml

# With overrides
unsloth train --config config.yaml \
  --model unsloth/llama-3.2-3b-instruct-bnb-4bit \
  --epochs 3 \
  --lr 2e-4
```

| Flag | Description | Default |
|------|-------------|---------|
| `--config` | YAML config file | Required |
| `--model` | Model name/path | From config |
| `--dataset` | Dataset name | From config |
| `--epochs` | Number of epochs | 3 |
| `--lr` | Learning rate | 2e-4 |
| `--batch-size` | Batch size | 4 |
| `--output` | Output directory | ./outputs |

## Inference

```bash
# Interactive chat
unsloth inference --model ./model.gguf

# Single prompt
unsloth inference --model ./model.gguf \
  --prompt "Hello" \
  --temperature 0.7 \
  --max-tokens 512
```

| Flag | Description | Default |
|------|-------------|---------|
| `--model` | Model path | Required |
| `--prompt` | Input prompt | Interactive |
| `--temperature` | Sampling temp | 1.0 |
| `--max-tokens` | Max output | 512 |
| `--system` | System prompt | None |

## Export

```bash
# Export to GGUF
unsloth export --checkpoint ./checkpoint --format gguf

# Export merged
unsloth export --checkpoint ./checkpoint \
  --format merged \
  --output ./model

# Export LoRA only
unsloth export --checkpoint ./checkpoint \
  --format lora \
  --output ./adapter

# With quantization
unsloth export --checkpoint ./checkpoint \
  --format gguf \
  --quantization q4_k_m \
  --output model.gguf

# Push to HuggingFace
unsloth export --checkpoint ./checkpoint \
  --format merged \
  --push-to-hub \
  --repo-name username/model-name
```

| Flag | Description |
|------|-------------|
| `--checkpoint` | Checkpoint path |
| `--format` | Output format (merged/lora/gguf) |
| `--output` | Output path |
| `--quantization` | GGUF quant type |
| `--push-to-hub` | Push to HF Hub |
| `--repo-name` | HF repo name |

## Checkpoints

```bash
# List checkpoints
unsloth list-checkpoints

# JSON output
unsloth list-checkpoints --json
```

## Models

```bash
# Download model
unsloth download unsloth/llama-3.2-3b-instruct-bnb-4bit

# List cached
unsloth list-models
```

## Utilities

```bash
# Version
unsloth --version

# Help
unsloth --help
unsloth train --help

# System info
unsloth info
unsloth info --cuda
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `UNSLOTH_STUDIO_URL` | Studio URL | http://localhost:8888 |
| `UNSLOTH_STUDIO_TOKEN` | Auth token | None |
| `UNSLOTH_HOME` | Data directory | ~/.unsloth |
| `HF_TOKEN` | HuggingFace token | None |
| `WANDB_API_KEY` | W&B key | None |

## Complete Example

```bash
# Setup
unsloth studio setup
unsloth studio -H 0.0.0.0 -p 8888 &

# Create config
cat > config.yaml << EOF
training:
  num_train_epochs: 3
  learning_rate: 2e-4
model: unsloth/llama-3.2-3b-instruct-bnb-4bit
dataset: mlabonne/FineTome-Alpaca-100k
EOF

# Train
unsloth train --config config.yaml --output ./my_model

# Export
unsloth export --checkpoint ./my_model/checkpoint-last \
  --format gguf --output ./model.gguf

# Test
unsloth inference --model ./model.gguf --prompt "Hello!"
```