"""Generates the Stjartgruppen Battle Marks icon paintings with ComfyUI on the worker PC (Qwen Image Edit 2511 +
Lightning 4-step LoRA), using the Stjartgruppen marker wheel ring as the style reference.

Usage (from art-bible/marks): python -I comfy_icons.py ../source/marks [name ...] [--seed N]
Writes <name>.png (1024x1024, black background) per icon. make_icons.py turns them into
the addon's Media/mark-<name>.tga files. See art-bible/MARKS.md.
"""
import json
import random
import subprocess
import sys
import time
import urllib.parse
import urllib.request
import uuid
from pathlib import Path

ART_BIBLE = Path(__file__).resolve().parents[1]
STYLE_REF = ART_BIBLE / "source" / "wheel-ring.png"  # the marker wheel ring

STYLE = (
    "Using the art style of the ornate ring in image 1 (painterly high-fantasy game UI art, embossed "
    "polished gold with bright highlights and warm shadows on dark weathered iron, spiky notched "
    "battle-worn edges, small gold rivets, engraved grooves, warm rim light from the upper left), "
    "paint a single round game icon medallion: a thick embossed gold rim with short spiky points, "
    "a glossy {enamel} enamel disc inside it, and in the middle {symbol}, large, filling most of the enamel disc. "
    "Bold, simple silhouette that is easy to read when the icon is very small. "
    "Seen straight from the front, centered, filling most of the frame, on a plain flat black "
    "background, nothing else in the image. No text, no letters, no logos."
)

ICONS = {
    "kill": ("deep crimson red", "a single large upright embossed gold sword, point up"),
    "protect": ("deep sapphire blue", "an embossed gold heater shield"),
    "healer": ("bright emerald green", "a bold embossed gold plus sign with rounded ends"),
    "flag": ("ivory white", "an embossed gold banner flag waving on a short pole"),
    "danger": ("fiery orange", "a bold embossed gold exclamation mark"),
    "watch": ("royal purple", "an embossed gold open eye with a round pupil"),
    # Not a mark: "remove the mark" (/mark clear), for the marker wheel.
    "clear": ("dark charcoal iron", "a bold embossed gold curved arrow turning back, like an undo arrow"),
}


def host():
    out = subprocess.run(["ssh", "-G", "henrik-stationary"], capture_output=True, text=True).stdout
    for line in out.splitlines():
        if line.startswith("hostname "):
            return "http://" + line.split()[1] + ":8188"
    raise SystemExit("no host for henrik-stationary in ~/.ssh/config")


def upload(base, path):
    boundary = uuid.uuid4().hex
    body = (
        f"--{boundary}\r\nContent-Disposition: form-data; name=\"image\"; filename=\"{path.name}\"\r\n"
        "Content-Type: image/png\r\n\r\n"
    ).encode() + path.read_bytes() + (
        f"\r\n--{boundary}\r\nContent-Disposition: form-data; name=\"overwrite\"\r\n\r\ntrue"
        f"\r\n--{boundary}--\r\n"
    ).encode()
    req = urllib.request.Request(base + "/upload/image", body,
                                 {"Content-Type": f"multipart/form-data; boundary={boundary}"})
    return json.load(urllib.request.urlopen(req))["name"]


def workflow(ref_name, prompt, seed, prefix):
    return {
        "1": {"class_type": "UNETLoader", "inputs": {"unet_name": "qwen_image_edit_2511_int8_convrot.safetensors", "weight_dtype": "default"}},
        "2": {"class_type": "LoraLoaderModelOnly", "inputs": {"model": ["1", 0], "lora_name": "Qwen-Image-Edit-2511-Lightning-4steps-V1.0-bf16.safetensors", "strength_model": 1.0}},
        "3": {"class_type": "ModelSamplingAuraFlow", "inputs": {"model": ["2", 0], "shift": 3.0}},
        "4": {"class_type": "CFGNorm", "inputs": {"model": ["3", 0], "strength": 1.0}},
        "5": {"class_type": "CLIPLoader", "inputs": {"clip_name": "qwen_2.5_vl_7b_fp8_scaled.safetensors", "type": "qwen_image"}},
        "6": {"class_type": "VAELoader", "inputs": {"vae_name": "qwen_image_vae.safetensors"}},
        "7": {"class_type": "LoadImage", "inputs": {"image": ref_name}},
        "8": {"class_type": "TextEncodeQwenImageEditPlus", "inputs": {"clip": ["5", 0], "prompt": prompt, "vae": ["6", 0], "image1": ["7", 0]}},
        "9": {"class_type": "TextEncodeQwenImageEditPlus", "inputs": {"clip": ["5", 0], "prompt": "", "vae": ["6", 0], "image1": ["7", 0]}},
        "10": {"class_type": "EmptySD3LatentImage", "inputs": {"width": 1024, "height": 1024, "batch_size": 1}},
        "11": {"class_type": "KSampler", "inputs": {"model": ["4", 0], "seed": seed, "steps": 4, "cfg": 1.0, "sampler_name": "euler", "scheduler": "simple", "positive": ["8", 0], "negative": ["9", 0], "latent_image": ["10", 0], "denoise": 1.0}},
        "12": {"class_type": "VAEDecode", "inputs": {"samples": ["11", 0], "vae": ["6", 0]}},
        "13": {"class_type": "SaveImage", "inputs": {"images": ["12", 0], "filename_prefix": prefix}},
    }


def run(base, graph, dest):
    req = urllib.request.Request(base + "/prompt", json.dumps({"prompt": graph}).encode(),
                                 {"Content-Type": "application/json"})
    pid = json.load(urllib.request.urlopen(req))["prompt_id"]
    for _ in range(600):
        time.sleep(2)
        hist = json.load(urllib.request.urlopen(f"{base}/history/{pid}"))
        if pid in hist:
            entry = hist[pid]
            if entry.get("status", {}).get("status_str") == "error":
                raise SystemExit(json.dumps(entry["status"], indent=1)[:2000])
            img = entry["outputs"]["13"]["images"][0]
            q = urllib.parse.urlencode(img)
            dest.write_bytes(urllib.request.urlopen(f"{base}/view?{q}").read())
            return
    raise SystemExit("timed out")


def main():
    args = sys.argv[1:]
    seed = random.randint(1, 2**31)
    if "--seed" in args:
        i = args.index("--seed")
        seed = int(args[i + 1])
        del args[i:i + 2]
    out = Path(args[0])
    names = args[1:] or list(ICONS)
    out.mkdir(parents=True, exist_ok=True)
    base = host()
    ref = upload(base, STYLE_REF)
    for name in names:
        enamel, symbol = ICONS[name]
        t = time.time()
        run(base, workflow(ref, STYLE.format(enamel=enamel, symbol=symbol), seed, "stjartgruppen-marks/" + name),
            out / f"{name}.png")
        print(f"{name}.png  seed {seed}  {time.time() - t:.0f} s", flush=True)


if __name__ == "__main__":
    main()
