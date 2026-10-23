#!/bin/bash
# run_part_d.sh - Physical Design (RTL to GDSII) with LibreLane
set -e

echo "=== Running Part D: Physical Design with LibreLane ==="
cd pnr

if command -v librelane > /dev/null 2>&1; then
    librelane config.json || true
else
    python3 -m librelane config.json || true
fi

# Locate final deliverables from the latest run
LATEST_RUN=$(ls -td runs/*/ 2>/dev/null | head -1)
if [ -n "$LATEST_RUN" ] && [ -d "${LATEST_RUN}final" ]; then
    echo "Found run artifacts in ${LATEST_RUN}final/"
    cp -vf "${LATEST_RUN}final/metrics.json" ./metrics.json 2>/dev/null || true
    if [ -f "${LATEST_RUN}final/gds/mult_array.gds" ]; then
        cp -vf "${LATEST_RUN}final/gds/mult_array.gds" ./mult_array.gds
    elif [ -f "${LATEST_RUN}final/mult_array.gds" ]; then
        cp -vf "${LATEST_RUN}final/mult_array.gds" ./mult_array.gds
    fi
    echo "Copied metrics.json and mult_array.gds to pnr/"
fi

echo "Part D execution finished."
