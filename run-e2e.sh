#!/usr/bin/env bash
# Runs the E2E tests of the application on Support AI's VM (E19), then removes the stand.
#   E2E_RESULTS_DIR=/opt/e2e/results/<project>/<run> bash run-e2e.sh   # the VM target's command
#   E2E_KEEP_IMAGES=1 bash run-e2e.sh                                   # keep the images (a faster next run)
# At the end, also after an error, the stand's containers, volumes and images are removed: kept after every run,
# the images fill the VM's disk. Every image of the stand is built or pulled again on the next run.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

COMPOSE=(docker compose -f docker-compose.yml -f docker-compose.playwright.yml)

cleanup() {
    local code=$?
    if [ "${E2E_KEEP_IMAGES:-0}" = "1" ]; then
        "${COMPOSE[@]}" down --volumes --remove-orphans || true
    else
        "${COMPOSE[@]}" down --volumes --remove-orphans --rmi all || true
        docker image prune --force >/dev/null || true
    fi
    exit "${code}"
}
trap cleanup EXIT

"${COMPOSE[@]}" up --build --abort-on-container-exit --exit-code-from playwright
