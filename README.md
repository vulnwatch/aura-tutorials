# Aura Tutorials

Video tutorials that show the users of Sentinel Aura (`vulnwatch/sentinel-aura`)
what they can do and how. Each video comes from a tutorial script and is made
again, from the same script, when Aura changes what it shows.

On the website `https://vulnwatch.github.io/aura-tutorials/`, a visitor chooses
a role and follows its videos in order, or searches them. The latest
video of each tutorial is also at
`https://github.com/vulnwatch/aura-tutorials/releases/latest/download/<id>.mp4`,
and the release lists them all in `videos.json`. Each release also has a
container image of the website, `ghcr.io/vulnwatch/aura-tutorials:<tag of
the release>`, with its SBOM and signed build provenance, to host it
elsewhere (`docs/deployment.md`).

> [!NOTE]
> **Internal, non-commercial project.** These tutorials show Sentinel Aura,
> the web interface of Sentinel, an internal tool of the SUSE Security Team,
> published as open source. Neither is a commercial product: SUSE does not
> sell, market, or offer them as a product or service. They are not related
> to, affiliated with, or endorsed by any other product or company that uses
> the name Sentinel. All trademarks belong to their respective owners.

## Approach

A tutorial is a script of steps, in chapters. Each step names an action in the
UI, a caption that titles it, and the sentence that a voice reads.
One command turns a script into a narrated MP4 in three stages:

1. **Capture.** Playwright drives the real UI against a local Sentinel backend
   loaded with Sentinel's example dataset, whose data is fictional. For each
   step it saves high-resolution screenshots and the bounding box of the
   element that the step acts on. It records no video.
2. **Compose.** HyperFrames (`heygen-com/hyperframes`, Apache 2.0) turns the
   screenshots into animated scenes, one for each chapter: camera zoom and pan
   towards the target, a synthetic pointer that moves and clicks, keycaps,
   highlights, chapter cards, and transitions. The voice reads the
   narration of each step, which lasts at least as long as its sentence.
3. **Render.** HyperFrames renders the composition to an MP4, 1920x1080 at 30
   fps, with headless Chrome and FFmpeg, which mixes the voice and writes the
   title and the chapters. The narrations, at the times of the voice, are
   its subtitles, a WebVTT file beside it.

A catalog of the tasks that users do in Aura, taken from Aura's own screen
map, says what the tutorials should cover, and a lock file records what each
video was made from. When Aura releases a new version, a capture of every
script tells which videos changed: only those are made again. The
composition checks what needs no judgment, such as a target that the camera
cuts, and reviewer agents look at the rest: whether the texts
tell the truth about Aura, how the frames look, and whether the tutorials
agree with each other. `docs/authoring.md` describes the scripts, their
style, the workflows, and the review.

The voice is a model of a speech service, which reads each sentence once: the
repository keeps the clips, in `narration/`, since the service never reads a
sentence the same way twice. A render then needs neither the service nor a
network, and only a new or changed sentence, or another voice, costs a call
(`docs/authoring.md`, Narration).

## Repository

| Path | Content |
|---|---|
| `tutorials/` | The tutorial scripts, one per video |
| `flows/` | Steps that several scripts share, such as signing in |
| `narration/` | The voice, `voice.json`, and the clips that it read, one per sentence |
| `catalog/tasks.json` | The tasks of Aura's users, and which ones Aura can show |
| `tutorials.lock.json` | What each video was made from |
| `src/` | The capture, the composition, the commands of the set of tutorials, and the website (`src/site.mjs`) |
| `scripts/` | The commands: `tutorials.sh`, `backend.sh`, and `tooling.sh`; `release.sh`, `image.sh`, and `image-scan-issue.sh`, with which CI publishes and scans |
| `site/` | What the image of the website is built from, with the site: its `Containerfile` and the configuration of its web server |
| `docs/authoring.md` | The format of the scripts, their style, the workflows, and the review |
| `docs/deployment.md` | The contract of the image of the website, for who deploys it |
| `aura/` | The submodule of Sentinel Aura, pinned to a release |
| `.opencode/` | The skills that guide agents, `tutorial-author` and `aura-bump`, and the reviewers (`.opencode/README.md`) |

## Usage

Clone with `--recurse-submodules`. Then, on Linux with Docker Engine and its
Compose plugin:

```sh
scripts/tutorials.sh list              # the tutorials
scripts/tutorials.sh status            # which videos are up to date
scripts/tutorials.sh render --stale    # make the stale videos in out/<id>/<id>.mp4
scripts/tutorials.sh frames <id>       # the frames of a video, to look at
scripts/tutorials.sh check             # which videos the pinned Aura changes
scripts/tutorials.sh coverage          # which tasks have a tutorial
scripts/tutorials.sh site --serve      # the website in out/site/, on http://localhost:3003
scripts/backend.sh stop                # remove the backend when done
```

`scripts/tutorials.sh` starts the backend of `aura/` and its development server
when it needs them (`scripts/backend.sh`). A render of a new or changed
narration needs the key of the speech service, in
`~/.config/aura-tutorials/openrouter.key` (`docs/authoring.md`, Narration);
any other render needs none. Under `out/<id>/`, which Git
ignores, a render leaves the screenshots in `capture/`, the composition in
`composition/`, the video, and its subtitles, and `frames` its frames and contact sheets in
`frames/`; `site` writes the website into `out/site/`, with the videos of
`out/<id>/`, and with `--release` those of the latest release for the others
(docs/authoring.md, Publication). `scripts/tutorials.sh preview <id>` serves the
composition in HyperFrames Studio on `http://localhost:3002`.

## Isolation From Aura

- The UI under capture runs from the submodule `aura/`, which pins a release
  tag of `vulnwatch/sentinel-aura`, the version that the videos show;
  `.gitmodules` names the tag as the submodule's `branch`, from which Renovate
  proposes the next release. Moving to a newer one is a checkout of its tag
  and a commit (`docs/authoring.md`, Move to a New Version of Aura).
- The files of the submodule are never modified and no commit is made in it;
  its scripts write only to directories that its `.gitignore` ignores. Its
  `scripts/dev-env.sh` names its backend and its dependency cache after the
  path of the clone, so they never collide with those of another clone of
  Aura, which is never read for running, modified, or switched.
- The development server listens on `http://localhost:5173`;
  `scripts/backend.sh` checks that the port is free before starting it.

## Environment

Node.js commands run in containers, never on the host, as in Aura. The
container image (`Containerfile`) is the Playwright image that Aura's tooling
uses, pinned by version and digest, with FFmpeg: it provides Node.js 22.19
or later, which HyperFrames requires, Playwright's Chromium, whose headless
shell HyperFrames also renders with, and FFmpeg. `scripts/tooling.sh` builds
it and runs every command in it;
its header lists the commands, and `scripts/tooling.sh versions` prints the
versions of the tools. The dependencies of `package.json` live outside the
repository, in the user's cache directory. HyperFrames runs without
telemetry, update checks, skills, or installations of its own, and renders
without a network. Only `scripts/tooling.sh narrate` reaches an outside
service with a key, the speech service, and only with a clip to make.

## License

Apache License 2.0, for the sources and the videos (`LICENSE`).
