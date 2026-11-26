# Automated Generation of 3D Models for AR Applications

**English** · [Deutsch](README.de.md)

Code for my bachelor's thesis (B.Sc. Applied Computer Science, Ruhr University Bochum, Chair of Digital Engineering, 09/2023).
The thesis itself (in German) is included as a PDF: [`bachelor_thesis.pdf`](bachelor_thesis.pdf).

An iPad/iPhone app creates 3D models in two ways and displays them in AR:

- **Photogrammetry**: The object is photographed with Guided Capture, and Apple's ObjectCapture reconstructs a `.usdz` model from the images.
- **Generative AI**: [Shap-E](https://github.com/openai/shap-e) generates a mesh from a text prompt, Blender bakes the texture, and `usdzconvert` turns it into `.usdz`.

## Architecture

```
┌────────────┐  HTTP   ┌──────────────────┐  HTTP   ┌──────────────────────┐
│  ios-app   │ ──────► │   server-mac     │ ──────► │    server-shape      │
│ SwiftUI/AR │ ◄────── │ Flask, macOS     │ ◄────── │ Flask, CUDA GPU      │
└────────────┘  .usdz  │ ObjectCapture,   │  .zip   │ Shap-E + Blender     │
                       │ usdzconvert      │ obj+png │                      │
                       └──────────────────┘         └──────────────────────┘
```

| Folder | Contents |
|---|---|
| [`ios-app/`](ios-app) | Xcode project: gallery, import, Guided Capture, text prompt, AR view |
| [`server-mac/`](server-mac) | Flask server on the Mac: photogrammetry pipeline and conversion to `.usdz` |
| [`server-shape/`](server-shape) | Flask server with an NVIDIA GPU: Shap-E inference and Blender texture bake |

## Setup

### server-shape (GPU machine)

Requirements: NVIDIA GPU with CUDA 11.8, Python 3.10, Blender on the `PATH`.

```bash
cd server-shape
pip install -e . --extra-index-url https://download.pytorch.org/whl/cu118
cp .env.example .env
flask run --host=0.0.0.0          # port 8000 as set in .env
```

Endpoint: `POST /imagine` with `{"prompt": "...", "scale": 15}` returns a ZIP containing the `.obj` and the baked texture.

### server-mac (Mac with Apple silicon)

Requirements: macOS, [USDZ Tools](https://developer.apple.com/augmented-reality/tools/) installed at `/Applications/usdpython`.

```bash
cd server-mac
pip install -e .
cp .env.example .env              # point SERVER_IP/SERVER_PORT at server-shape
flask run --host=0.0.0.0
```

| Endpoint | Purpose |
|---|---|
| `POST /shape` | `{"prompt", "name", "scale"}` → generate a model via server-shape, returns `.usdz` |
| `POST /pg` | multipart `zipfile` + `modelName` → photogrammetry, returns `.usdz` |
| `GET /want<name>` | load an already generated model from `Models/` |

`Photogrammmetrie/ObjectCapurePipeline` is a precompiled arm64 binary that calls ObjectCapture.

### ios-app

Open `ios-app/bachelorarbeit.xcodeproj` in Xcode. Under *Product → Scheme → Edit Scheme → Run → Environment Variables*, set `SERVER_IP` and `SERVER_PORT` to point at server-mac. Run it on a real device with LiDAR: Guided Capture and AR don't work in the Simulator.

## Notes

- This repo is the state at thesis submission, not production-ready code. The servers are meant for a local network only: request parameters are passed unchecked into shell commands (`os.system`).
- `server-shape/shap_e/` is a modified copy of [openai/shap-e](https://github.com/openai/shap-e) (MIT License, see [`LICENSE`](server-shape/shap_e/LICENSE)).
- The history comes from the former separate repos `bachelor_iOS`, `bachelor_Mac`, and `bachelor_Cuda`.
