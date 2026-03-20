# Datasets

Manage training datasets for fine-tuning.

## Dataset Sources

| Source | Description |
|--------|-------------|
| `huggingface` | Load from HuggingFace Hub |
| `local` | Upload from local files |

## Dataset Formats

| Format | Columns | Use Case |
|--------|---------|----------|
| `auto` | Auto-detected | Let Unsloth detect |
| `alpaca` | `instruction`, `input`, `output` | Instruction tuning |
| `chatml` | `messages` array | OpenAI-style |
| `sharegpt` | ShareGPT format | Multi-turn conversations |

## List Datasets

```bash
curl -s http://localhost:8888/api/datasets/ \
  -H "Authorization: Bearer $UNSLOTH_STUDIO_TOKEN" | jq
```

## HuggingFace Datasets

### Basic

```json
"dataset": {
  "source": "huggingface",
  "name": "mlabonne/FineTome-Alpaca-100k",
  "format": "alpaca"
}
```

### With Subset and Splits

```json
"dataset": {
  "source": "huggingface",
  "name": "openassistant/oasst1",
  "subset": "default",
  "train_split": "train",
  "eval_split": "validation",
  "format": "chatml"
}
```

### With Slice

```json
"dataset": {
  "source": "huggingface",
  "name": "mlabonne/FineTome-Alpaca-100k",
  "format": "alpaca",
  "slice": {"start": 0, "end": 1000}
}
```

## Local Datasets

### Upload

```bash
curl -X POST http://localhost:8888/api/datasets/upload \
  -H "Authorization: Bearer $UNSLOTH_STUDIO_TOKEN" \
  -F "file=@my_dataset.jsonl"
```

### Supported Formats

| Format | Extension |
|--------|-----------|
| JSONL | `.jsonl` |
| JSON | `.json` |
| CSV | `.csv` |
| Parquet | `.parquet` |
| PDF | `.pdf` (Data Recipes) |
| DOCX | `.docx` (Data Recipes) |

### Use Uploaded

```json
"dataset": {
  "source": "local",
  "name": "my_dataset.jsonl",
  "format": "alpaca"
}
```

## Format Examples

### Alpaca

```jsonl
{"instruction": "Translate to French", "input": "Hello", "output": "Bonjour"}
{"instruction": "Summarize", "input": "Long text...", "output": "Summary..."}
```

### ChatML

```jsonl
{
  "messages": [
    {"role": "system", "content": "You are helpful."},
    {"role": "user", "content": "Hello"},
    {"role": "assistant", "content": "Hi there!"}
  ]
}
```

### ShareGPT

```jsonl
{
  "conversations": [
    {"from": "human", "value": "What is AI?"},
    {"from": "gpt", "value": "AI is..."}
  ]
}
```

## Column Mapping

```json
"dataset": {
  "source": "huggingface",
  "name": "my_dataset",
  "format": "alpaca",
  "column_mapping": {
    "instruction": "prompt",
    "input": "context",
    "output": "response"
  }
}
```

## Vision Datasets

```jsonl
{
  "image": "path/to/image.jpg",
  "conversations": [
    {"role": "user", "content": "<image>\nDescribe this"},
    {"role": "assistant", "content": "This image shows..."}
  ]
}
```

## Create Dataset (Python)

```python
import json

data = [
    {"instruction": "Explain AI", "output": "AI is..."},
    {"instruction": "What is ML?", "output": "ML is..."}
]

with open('dataset.jsonl', 'w') as f:
    for item in data:
        f.write(json.dumps(item) + '\n')
```

## Delete Dataset

```bash
curl -X DELETE "http://localhost:8888/api/datasets/my_dataset.jsonl" \
  -H "Authorization: Bearer $UNSLOTH_STUDIO_TOKEN"
```