# Training

Start, monitor, and manage LLM fine-tuning jobs.

## List Models

```bash
curl -s http://localhost:8888/api/models/ \
  -H "Authorization: Bearer $UNSLOTH_STUDIO_TOKEN" | jq
```

## Model Types

| Type | Use Case |
|------|----------|
| `text` | Chat, instruction following, completion |
| `vision` | Image + text (VLMs) |
| `audio` | Speech / audio understanding |
| `embeddings` | Sentence embeddings, retrieval |

## Training Methods

| Method | VRAM (7B) | Description |
|--------|-----------|-------------|
| `qlora` | ~4GB | 4-bit quantized + LoRA |
| `lora` | ~16GB | Full precision + LoRA |
| `full` | ~28GB | All weights trained |

## Start Training

### Basic

```bash
curl -X POST http://localhost:8888/api/train/start \
  -H "Authorization: Bearer $UNSLOTH_STUDIO_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model_name": "unsloth/llama-3.2-3b-instruct-bnb-4bit",
    "model_type": "text",
    "training_method": "qlora",
    "dataset": {
      "source": "huggingface",
      "name": "mlabonne/FineTome-Alpaca-100k",
      "format": "alpaca"
    },
    "hyperparameters": {
      "num_train_epochs": 3,
      "per_device_train_batch_size": 4,
      "gradient_accumulation_steps": 8,
      "learning_rate": 2e-4,
      "max_seq_length": 2048
    },
    "lora": {
      "r": 16,
      "lora_alpha": 32,
      "lora_dropout": 0.05,
      "target_modules": ["q_proj", "k_proj", "v_proj", "o_proj"]
    }
  }'
```

### With Dataset Slice (Quick Test)

```json
"dataset": {
  "source": "huggingface",
  "name": "mlabonne/FineTome-Alpaca-100k",
  "format": "alpaca",
  "slice": {"start": 0, "end": 1000}
}
```

### With Eval Split

```json
"dataset": {
  "source": "huggingface",
  "name": "dataset_name",
  "train_split": "train",
  "eval_split": "validation"
}
```

## Hyperparameters

| Parameter | Default | Range |
|-----------|---------|-------|
| `max_steps` | 0 | 0 = use epochs |
| `num_train_epochs` | 3 | 1-100+ |
| `per_device_train_batch_size` | 4 | 1-64 |
| `gradient_accumulation_steps` | 8 | 1-128 |
| `learning_rate` | 2e-4 | 1e-5 to 1e-3 |
| `max_seq_length` | 2048 | 512-32768 |

## LoRA Settings

| Parameter | Default | Range |
|-----------|---------|-------|
| `r` (rank) | 16 | 4-128 |
| `lora_alpha` | 32 | 4-256 |
| `lora_dropout` | 0.05 | 0.0-0.5 |
| `lora_variant` | `lora` | `lora`, `rs-lora`, `loftq` |

## Target Modules

```json
["q_proj", "k_proj", "v_proj", "o_proj", "gate_proj", "up_proj", "down_proj"]
```

## Monitor Training

### Status

```bash
curl -s http://localhost:8888/api/train/status \
  -H "Authorization: Bearer $UNSLOTH_STUDIO_TOKEN" | jq
```

**Status values:** `idle`, `loading`, `training`, `completed`, `error`

### Stream Progress (SSE)

```bash
curl -N http://localhost:8888/api/train/stream \
  -H "Authorization: Bearer $UNSLOTH_STUDIO_TOKEN"
```

**Events:** `status`, `metrics` (loss, LR, grad_norm), `gpu`, `complete`, `error`

### Metrics

```bash
curl -s http://localhost:8888/api/train/metrics \
  -H "Authorization: Bearer $UNSLOTH_STUDIO_TOKEN" | jq
```

## Stop Training

```bash
# Save checkpoint
curl -X POST http://localhost:8888/api/train/stop \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"save_checkpoint": true}'

# Stop without saving
curl -X POST http://localhost:8888/api/train/stop \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"save_checkpoint": false}'
```

## Reset

```bash
curl -X POST http://localhost:8888/api/train/reset \
  -H "Authorization: Bearer $UNSLOTH_STUDIO_TOKEN"
```

## YAML Config

```yaml
training:
  num_train_epochs: 3
  per_device_train_batch_size: 4
  gradient_accumulation_steps: 8
  learning_rate: 2e-4
  max_seq_length: 2048

lora:
  r: 16
  lora_alpha: 32
  lora_dropout: 0.05
  target_modules:
    - q_proj
    - k_proj
    - v_proj
    - o_proj
```

## VRAM Estimates

| Model | QLoRA | LoRA | Full |
|-------|-------|------|------|
| 3B | 4GB | 8GB | 12GB |
| 7B | 4GB | 16GB | 28GB |
| 14B | 8GB | 32GB | 56GB |
| 70B | 24GB | 80GB+ | 160GB+ |

## Errors

| Error | Solution |
|-------|----------|
| CUDA OOM | Reduce batch size, use QLoRA, reduce seq_length |
| Model not found | Check HuggingFace path |
| Training diverged | Reduce learning_rate |