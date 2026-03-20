# Export

Export trained models to various formats.

## Export Formats

| Format | Description | Use Case |
|--------|-------------|----------|
| `merged` | 16-bit model with LoRA merged | Full deployment |
| `lora` | Only adapter weights | Share adapters |
| `gguf` | GGUF for llama.cpp | Local inference |

## List Checkpoints

```bash
curl -s http://localhost:8888/api/export/checkpoints \
  -H "Authorization: Bearer $UNSLOTH_STUDIO_TOKEN" | jq
```

## Export to Local

### Merged Model

```bash
curl -X POST http://localhost:8888/api/export \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "checkpoint_id": "checkpoint-1000",
    "export_type": "merged",
    "output_path": "./exported/model"
  }'
```

### LoRA Only

```bash
curl -X POST http://localhost:8888/api/export \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "checkpoint_id": "checkpoint-1000",
    "export_type": "lora",
    "output_path": "./exported/adapter"
  }'
```

### GGUF

```bash
curl -X POST http://localhost:8888/api/export \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "checkpoint_id": "checkpoint-1000",
    "export_type": "gguf",
    "output_path": "./exported/model.gguf",
    "quantization": "q4_k_m"
  }'
```

## GGUF Quantization

| Quant | Size (7B) | Quality |
|-------|-----------|---------|
| `q4_k_m` | ~4GB | Good |
| `q5_k_m` | ~5GB | Better |
| `q6_k` | ~6GB | Best |
| `q8_0` | ~8GB | Near-original |
| `f16` | ~14GB | Full precision |

## Push to HuggingFace Hub

```bash
curl -X POST http://localhost:8888/api/export/hub \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "checkpoint_id": "checkpoint-1000",
    "export_type": "merged",
    "repo_name": "username/model-name",
    "hf_token": "hf_xxx",
    "private": false
  }'
```

## Using Exported Models

### llama.cpp

```bash
./llama-cli -m model.gguf -p "Hello"
./llama-server -m model.gguf --port 8080
```

### Ollama

```bash
cat > Modelfile << EOF
FROM ./model.gguf
EOF
ollama create mymodel -f Modelfile
ollama run mymodel
```

### Python (transformers)

```python
from transformers import AutoModelForCausalLM, AutoTokenizer

# Merged model
model = AutoModelForCausalLM.from_pretrained("./exported/model")
tokenizer = AutoTokenizer.from_pretrained("./exported/model")

# With LoRA adapter
from peft import PeftModel
base = AutoModelForCausalLM.from_pretrained("base_model")
model = PeftModel.from_pretrained(base, "./exported/adapter")
```

### vLLM

```bash
python -m vllm.entrypoints.openai.api_server \
  --model ./exported/model --port 8000
```

## Decision Matrix

| Goal | Format |
|------|--------|
| Local CPU inference | GGUF (q4_k_m) |
| Local GPU inference | Merged or GGUF (f16) |
| Production API | Merged + vLLM |
| Sharing adapters | LoRA only |
| HuggingFace Hub | Merged or GGUF |
| Ollama/LM Studio | GGUF |