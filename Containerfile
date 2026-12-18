# The tooling image of this repository (scripts/tooling.sh): the official
# Playwright image that Aura's tooling uses, pinned by version and digest,
# which provides Node.js and Playwright's Chromium, with FFmpeg, which
# HyperFrames needs to encode the videos. Keep the version in sync with
# playwright in package.json, so that its browsers are the ones that
# Playwright expects.
FROM mcr.microsoft.com/playwright:v1.66.1-noble@sha256:6e51ecafc37cbc4a35e851b5610767561f89e7f0de7d2e91032b74a24f854199

RUN apt-get update \
    && apt-get install --yes --no-install-recommends ffmpeg \
    && rm -rf /var/lib/apt/lists/*
