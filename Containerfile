# The tooling image of this repository (scripts/tooling.sh): the official
# Playwright image that Aura's tooling uses, pinned by version and digest,
# which provides Node.js and Playwright's Chromium, with FFmpeg, which
# HyperFrames needs to encode the videos. Keep the version in sync with
# playwright in package.json, so that its browsers are the ones that
# Playwright expects.
FROM mcr.microsoft.com/playwright:v1.66.0-noble@sha256:34fd38488e4367bb217f88795119f8f07eb2822ee8684d7f24d3430945319bbe

RUN apt-get update \
    && apt-get install --yes --no-install-recommends ffmpeg \
    && rm -rf /var/lib/apt/lists/*
