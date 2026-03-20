# Docker Setup

Deploy and manage Unsloth Studio via Docker.

## Discovery Protocol

### Step 1: Search for Existing Setup

```bash
# Find Dockerfiles with unsloth image
find . -name "Dockerfile" -type f -exec grep -l "unsloth" {} \; 2>/dev/null

# Find docker-compose files with unsloth
find . -name "docker-compose.yml" -o -name "docker-compose.yaml" | \
  xargs grep -l "unsloth" 2>/dev/null

# Check for workspace directories
ls -la ./workspace/ 2>/dev/null
find . -type d -name ".unsloth" 2>/dev/null
```

### Step 2: Fallback - Fetch from GitHub

If not found locally:

```bash
# Clone the Docker setup
git clone https://github.com/mkurman/unsloth-studio-docker.git
cd unsloth-studio-docker
docker-compose up -d
```

Or download individual files:

```bash
mkdir -p unsloth-studio && cd unsloth-studio
curl -fsSL -o Dockerfile \
  https://raw.githubusercontent.com/mkurman/unsloth-studio-docker/master/Dockerfile
curl -fsSL -o docker-compose.yml \
  https://raw.githubusercontent.com/mkurman/unsloth-studio-docker/master/docker-compose.yml
curl -fsSL -o entrypoint.sh \
  https://raw.githubusercontent.com/mkurman/unsloth-studio-docker/master/entrypoint.sh
chmod +x entrypoint.sh
mkdir -p workspace
docker-compose up -d
```

## Quick Start

```bash
# Official Docker image
docker run -d \
  -e JUPYTER_PASSWORD="mypassword" \
  -p 8888:8888 -p 8000:8000 \
  -v $(pwd)/workspace:/workspace \
  --gpus all \
  unsloth/unsloth

# Via docker-compose
docker-compose up -d
```

## Reference Files

### Dockerfile

```dockerfile
FROM unsloth/unsloth:latest

USER root
WORKDIR /workspace
RUN mkdir -p /workspace && chmod 777 /workspace

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
```

### docker-compose.yml

```yaml
services:
  unsloth-studio:
    build: .
    container_name: unsloth-studio
    ports:
      - "8888:8888"
    volumes:
      - ./workspace:/workspace
    environment:
      - PYTHONUNBUFFERED=1
    restart: unless-stopped
    stdin_open: true
    tty: true
    deploy:
      resources:
        reservations:
          devices:
            - driver: nvidia
              count: all
              capabilities: [gpu]
```

### entrypoint.sh

```bash
#!/bin/bash
DEFAULT_PASSWORD="unslothroot"
echo "root:$DEFAULT_PASSWORD" | chpasswd
unsloth studio setup

# Build llama-server with CUDA if GPU detected
if command -v nvidia-smi &>/dev/null && nvidia-smi &>/dev/null; then
    UNSLOTH_HOME="$HOME/.unsloth"
    LLAMA_CPP_DIR="$UNSLOTH_HOME/llama.cpp"
    git clone --depth 1 https://github.com/ggml-org/llama.cpp.git "$LLAMA_CPP_DIR"
    cmake -S "$LLAMA_CPP_DIR" -B "$LLAMA_CPP_DIR/build" \
        -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=OFF \
        -DLLAMA_BUILD_SERVER=ON -DGGML_NATIVE=ON -DGGML_CUDA=ON
    cmake --build "$LLAMA_CPP_DIR/build" --config Release --target llama-server -j2
    cmake --build "$LLAMA_CPP_DIR/build" --config Release --target llama-quantize -j2
fi

echo "Access at: http://localhost:8888"
unsloth studio -H 0.0.0.0 -p 8888
```

## Container Commands

| Action | Command |
|--------|---------|
| Start | `docker-compose up -d` |
| Stop | `docker-compose down` |
| Logs | `docker logs -f unsloth-studio` |
| Shell | `docker exec -it unsloth-studio bash` |
| GPU check | `docker exec unsloth-studio nvidia-smi` |

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `JUPYTER_PASSWORD` | Jupyter password | None |
| `PYTHONUNBUFFERED` | Python output buffering | 1 |
| `HF_TOKEN` | HuggingFace token | None |

## Troubleshooting

```bash
# Container won't start
docker logs unsloth-studio

# GPU not detected
docker run --rm --gpus all nvidia/cuda:11.8-base nvidia-smi

# Permission issues
chmod -R 777 ./workspace

# Reset everything
docker-compose down -v
docker rmi unsloth/unsloth
docker-compose build --no-cache
docker-compose up -d
```

## Discovery Checklist

- [ ] Search for `Dockerfile` with unsloth
- [ ] Search for `docker-compose.yml` with unsloth
- [ ] Check for `workspace/` directories
- [ ] If not found, clone from GitHub
- [ ] Verify GPU availability
- [ ] Start and verify health endpoint