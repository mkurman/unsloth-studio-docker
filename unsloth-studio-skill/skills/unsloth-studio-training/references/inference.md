# Inference

Run chat inference with models through Unsloth Studio.

## Basic Chat

```bash
curl -X POST http://localhost:8888/api/inference/chat \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama-3.2-3b-instruct",
    "messages": [
      {"role": "system", "content": "You are helpful."},
      {"role": "user", "content": "Explain quantum computing"}
    ]
  }'
```

## Multi-turn Conversation

```bash
curl -X POST http://localhost:8888/api/inference/chat \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama-3.2-3b-instruct",
    "messages": [
      {"role": "user", "content": "What is Python?"},
      {"role": "assistant", "content": "Python is a language..."},
      {"role": "user", "content": "What are its features?"}
    ]
  }'
```

## Generation Parameters

```bash
curl -X POST http://localhost:8888/api/inference/chat \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama-3.2-3b-instruct",
    "messages": [{"role": "user", "content": "Write a poem"}],
    "temperature": 0.7,
    "top_p": 0.9,
    "top_k": 40,
    "max_tokens": 512,
    "stop": ["\n\n"]
  }'
```

| Parameter | Default | Range | Effect |
|-----------|---------|-------|--------|
| `temperature` | 1.0 | 0.0-2.0 | Higher = more creative |
| `top_p` | 1.0 | 0.0-1.0 | Nucleus sampling |
| `top_k` | 40 | 1-100 | Top-K sampling |
| `max_tokens` | 512 | - | Max output length |
| `repeat_penalty` | 1.1 | 1.0-2.0 | Repetition penalty |

## Streaming Response

```bash
curl -N http://localhost:8888/api/inference/chat/stream \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama-3.2-3b-instruct",
    "messages": [{"role": "user", "content": "Tell a story"}]
  }'
```

## Model Arena (Compare)

```bash
curl -X POST http://localhost:8888/api/inference/arena \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model_1": "base_model.gguf",
    "model_2": "finetuned_model.gguf",
    "messages": [{"role": "user", "content": "Explain AI"}]
  }'
```

## List Models

```bash
curl -s http://localhost:8888/api/models/ \
  -H "Authorization: Bearer $TOKEN" | jq
```

## Load Model

```bash
curl -X POST http://localhost:8888/api/models/load \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model_path": "./models/model.gguf",
    "model_type": "gguf"
  }'
```

## Tool Calling

```bash
curl -X POST http://localhost:8888/api/inference/chat \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama-3.2-3b-instruct",
    "messages": [{"role": "user", "content": "Weather in Tokyo?"}],
    "tools": [{
      "type": "function",
      "function": {
        "name": "get_weather",
        "parameters": {"type": "object", "properties": {"location": {"type": "string"}}}
      }
    }]
  }'
```

## Using Trained Models

```bash
# GGUF export
curl -X POST http://localhost:8888/api/inference/chat \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "./exported/my_model.gguf",
    "messages": [{"role": "user", "content": "Hello!"}]
  }'

# With LoRA adapter
curl -X POST http://localhost:8888/api/inference/chat \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "unsloth/llama-3.2-3b-instruct-bnb-4bit",
    "lora_adapter": "./exported/adapter",
    "messages": [{"role": "user", "content": "Hello!"}]
  }'
```

## Temperature Guide

| Range | Use Case |
|-------|----------|
| 0.0-0.3 | Factual, deterministic |
| 0.5-0.7 | Balanced |
| 0.8-1.0 | Creative, varied |