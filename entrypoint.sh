#!/bin/bash

# Default root password
DEFAULT_PASSWORD="unslothroot"
echo "Installing dependencies..."

# Set root password
echo "root:$DEFAULT_PASSWORD" | chpasswd
echo "Unsloth Studio setup..."
unsloth studio setup

LLAMA_SERVER="$HOME/.unsloth/llama.cpp/build/bin/llama-server"
if [ ! -f "$LLAMA_SERVER" ] && command -v nvidia-smi &>/dev/null && nvidia-smi &>/dev/null; then
    echo "GPU detected - building llama-server with CUDA support..."
    UNSLOTH_HOME="$HOME/.unsloth"
    LLAMA_CPP_DIR="$UNSLOTH_HOME/llama.cpp"
    
    git clone --depth 1 https://github.com/ggml-org/llama.cpp.git "$LLAMA_CPP_DIR"
    
    cmake -S "$LLAMA_CPP_DIR" -B "$LLAMA_CPP_DIR/build" \
        -DLLAMA_BUILD_TESTS=OFF \
        -DLLAMA_BUILD_EXAMPLES=OFF \
        -DLLAMA_BUILD_SERVER=ON \
        -DGGML_NATIVE=ON \
        -DGGML_CUDA=ON
    
    cmake --build "$LLAMA_CPP_DIR/build" --config Release --target llama-server -j2
    cmake --build "$LLAMA_CPP_DIR/build" --config Release --target llama-quantize -j2
    ln -sf build/bin/llama-quantize "$LLAMA_CPP_DIR/llama-quantize"
    
    echo "✅ llama-server built with CUDA support"
fi

echo "Unsloth Studio is starting..."
echo "Root password is: $DEFAULT_PASSWORD"
echo "Access at: http://localhost:8888"

# Run unsloth studio
unsloth studio -H 0.0.0.0 -p 8888
