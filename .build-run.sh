#!/bin/bash
cd "$(dirname "$0")"
docker run --rm \
    -e DOCKER_HOST=tcp://localhost:2375 \
    -v /var/run/docker.sock:/var/run/docker.sock:ro \
    -v /home/janokun/git/neogeo-psp:/app \
    -w /app pspdev/pspdev make "$@"