# Data Recipes

Create datasets using visual graph-node workflow. Powered by NVIDIA NeMo DataDesigner.

## Workflow

```
1. Create/Open Recipe
2. Add Seed Data
3. Add LLM/Expression Blocks
4. Connect in Graph
5. Validate
6. Preview
7. Run Full Build
8. Use in Training
```

## Block Types

### Seed Blocks

| Source | Description |
|--------|-------------|
| HuggingFace Dataset | Load from Hub |
| Local File | Upload PDF, CSV, JSON |
| Manual Entry | Type data |

### LLM Blocks

| Block | Output | Use Case |
|-------|--------|----------|
| LLM Text | Free-form text | Instructions, descriptions |
| LLM Structured | JSON | Fixed schema |
| LLM Code | Code | Python, SQL, TypeScript |
| LLM Judge | Scores | Evaluation/grading |

### Expression Blocks

Jinja2 transformations without LLM:

```jinja2
{{ customer.first_name }} {{ customer.last_name }}

{% if condition %}
  Output A
{% else %}
  Output B
{% endif %}
```

### Validators

| Validator | Language |
|-----------|----------|
| Python Linter | Python |
| SQL Linter | SQL |
| JS/TS Linter | JavaScript/TypeScript |

## Model Configuration

```yaml
provider:
  type: openai
  api_key: ${OPENAI_API_KEY}

model:
  name: gpt-4
  temperature: 0.7
  max_tokens: 1024
```

## References

Reference earlier block outputs:

```jinja2
{{ block_name }}
{{ seed_data.user.name }}
{{ input.question }} -> {{ llm_output.answer }}
```

## Validate

```bash
curl -X POST http://localhost:8888/api/recipes/validate \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"recipe_id": "my_recipe"}'
```

## Preview

```bash
curl -X POST http://localhost:8888/api/recipes/preview \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "recipe_id": "my_recipe",
    "num_samples": 5
  }'
```

## Run Build

```bash
curl -X POST http://localhost:8888/api/recipes/run \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "recipe_id": "my_recipe",
    "output_name": "my_dataset",
    "num_rows": 1000
  }'
```

## Check Status

```bash
curl -s http://localhost:8888/api/recipes/executions \
  -H "Authorization: Bearer $TOKEN" | jq
```

## Export/Import Recipe

```bash
# Export
curl -X GET http://localhost:8888/api/recipes/{id}/export \
  -H "Authorization: Bearer $TOKEN" -o recipe.json

# Import
curl -X POST http://localhost:8888/api/recipes/import \
  -H "Authorization: Bearer $TOKEN" \
  -F "file=@recipe.json"
```

## Use Generated Dataset

After building, dataset appears in local dataset picker:

```json
"dataset": {
  "source": "local",
  "name": "my_dataset",
  "format": "auto"
}
```

## Publish to HuggingFace

```bash
curl -X POST http://localhost:8888/api/recipes/publish \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "recipe_id": "my_recipe",
    "dataset_name": "my_dataset",
    "repo_name": "username/dataset-name",
    "hf_token": "hf_xxx"
  }'
```

## Example: Product Descriptions

```yaml
recipe:
  name: product_descriptions
  
  blocks:
    - id: products
      type: seed
      source: local
      file: products.csv
      
    - id: descriptions
      type: llm_text
      model_config: gpt4
      prompt: |
        Write a product description for:
        Product: {{ products.name }}
        Category: {{ products.category }}
        
    - id: validated
      type: validator
      input: descriptions
      rules:
        - min_length: 50
        - max_length: 500
```