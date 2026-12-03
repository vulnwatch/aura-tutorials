# The tooling image of this repository (scripts/tooling.sh): the official
# Playwright image that Aura's tooling uses, pinned by version and digest,
# which provides Node.js and Playwright's Chromium, with FFmpeg, which
# HyperFrames needs to encode the videos. Keep the version in sync with
# playwright in package.json, so that its browsers are the ones that
# Playwright expects.
FROM mcr.microsoft.com/playwright:v1.65.2-noble@sha256:d25b33f3d4d72b7cdc149823ebe8ced8df5d9cd2ceb543cfc92e1bfac071d2e5

RUN apt-get update \
    && apt-get install --yes --no-install-recommends ffmpeg \
    && rm -rf /var/lib/apt/lists/*
