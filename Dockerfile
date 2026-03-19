FROM unsloth/unsloth:latest

USER root

# Create workspace directory with write permissions
WORKDIR /workspace
RUN mkdir -p /workspace && chmod 777 /workspace

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
