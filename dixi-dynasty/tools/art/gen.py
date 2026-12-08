"""Erzeugt realistische Bilder lokal (SDXL + Lightning, CPU) und stellt sie frei (rembg).
Aufruf: python gen.py jobs.json [nur_id ...]"""
import ctypes, gc, json, os, sys, time
import torch
from diffusers import StableDiffusionXLPipeline, EulerDiscreteScheduler, AutoencoderKL
from huggingface_hub import hf_hub_download
from PIL import Image

S = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(S, "raw"); os.makedirs(RAW, exist_ok=True)
OUT = os.path.join(S, "out"); os.makedirs(OUT, exist_ok=True)
torch.set_num_threads(4)
DT = torch.bfloat16
import glob
HF = os.environ.get("HF_HOME", os.path.expanduser("~/.cache/huggingface"))


def _local_or_id(repo: str) -> str:
    # Bereits geladenes Modell direkt benutzen, sonst von Hugging Face laden.
    found = glob.glob(HF + "/hub/models--" + repo.replace("/", "--") + "/snapshots/*")
    return found[0] if found else repo


BASE = _local_or_id("stabilityai/stable-diffusion-xl-base-1.0")
VAE = _local_or_id("madebyollin/sdxl-vae-fp16-fix")

def trim():
    # Freigegebenen Speicher wirklich ans System zurückgeben (sonst OOM auf kleinen Rechnern).
    gc.collect()
    try:
        ctypes.CDLL("libc.so.6").malloc_trim(0)
    except OSError:
        pass


def load():
    vae = AutoencoderKL.from_pretrained(VAE, torch_dtype=DT)
    pipe = StableDiffusionXLPipeline.from_pretrained(BASE,
        vae=vae, torch_dtype=DT, variant="fp16", use_safetensors=True)
    pipe.load_lora_weights(hf_hub_download("ByteDance/SDXL-Lightning", "sdxl_lightning_4step_lora.safetensors"))
    # Nicht einbrennen (fuse_lora): das braucht beim Laden kurz doppelt so viel Speicher.
    vae.enable_tiling()
    pipe.scheduler = EulerDiscreteScheduler.from_config(pipe.scheduler.config, timestep_spacing="trailing")
    pipe.set_progress_bar_config(disable=True)
    trim()
    return pipe


_ip_loaded = False
_cn_pipe = None


def pose_pipe(pipe):
    """ControlNet OpenPose (xinsir, Apache-2.0): Person in genau der vorgegebenen Pose."""
    global _cn_pipe
    if _cn_pipe is None:
        from diffusers import ControlNetModel, StableDiffusionXLControlNetPipeline
        cn = ControlNetModel.from_pretrained(_local_or_id("xinsir/controlnet-openpose-sdxl-1.0"), torch_dtype=DT)
        _cn_pipe = StableDiffusionXLControlNetPipeline.from_pipe(pipe, controlnet=cn)
        _cn_pipe.set_progress_bar_config(disable=True)
    return _cn_pipe


def use_reference(pipe, ref_path, scale):
    """IP-Adapter: gleiche Person/Kleidung wie auf dem Referenzbild (Apache-2.0)."""
    global _ip_loaded
    if not _ip_loaded:
        pipe.load_ip_adapter("h94/IP-Adapter", subfolder="sdxl_models",
                             weight_name="ip-adapter-plus_sdxl_vit-h.safetensors",
                             image_encoder_folder="models/image_encoder", torch_dtype=DT)
        pipe.image_encoder.to(DT)
        _ip_loaded = True
    pipe.set_ip_adapter_scale(scale)
    ref = Image.open(ref_path)
    if ref.mode == "RGBA":
        bg = Image.new("RGB", ref.size, (200, 200, 200))
        bg.paste(ref, mask=ref.getchannel("A"))
        ref = bg
    return ref.convert("RGB")

STYLE = ""

def main():
    jobs = json.load(open(sys.argv[1]))
    only = set(sys.argv[2:])
    todo = []
    for j in jobs:
        if only and j["id"] not in only:
            continue
        seeds = j.get("seeds", [j.get("seed", 1)])
        for k, seed in enumerate(seeds):
            name = j["id"] if len(seeds) == 1 else f'{j["id"]}__{k}'
            todo.append((name, seed, j))
    # 1) Erzeugen (nur was noch fehlt)
    missing = [t for t in todo if not os.path.exists(os.path.join(RAW, t[0] + ".png"))]
    if missing:
        pipe = load()
        for name, seed, j in missing:
            t = time.time()
            g = torch.Generator().manual_seed(seed)
            extra = {}
            if j.get("ref"):
                extra["ip_adapter_image"] = use_reference(pipe, os.path.join(S, j["ref"]), j.get("ip", 0.6))
            elif _ip_loaded:
                pipe.set_ip_adapter_scale(0.0)
                extra["ip_adapter_image"] = Image.new("RGB", (224, 224), (200, 200, 200))
            with torch.inference_mode():
                if j.get("pose"):
                    pose = Image.open(os.path.join(S, j["pose"])).convert("RGB")
                    img = pose_pipe(pipe)(j["prompt"] + STYLE, image=pose, controlnet_conditioning_scale=j.get("cn", 0.8),
                                          num_inference_steps=4, guidance_scale=0.0, width=j.get("w", 768),
                                          height=j.get("h", 1344), generator=g, **extra).images[0]
                elif j.get("init"):
                    # Bild-zu-Bild: gleiche Form, nur verändert (z. B. dreckiger).
                    from diffusers import StableDiffusionXLImg2ImgPipeline
                    i2i = StableDiffusionXLImg2ImgPipeline(**pipe.components)  # teilt die Gewichte, keine Kopie
                    init = Image.open(os.path.join(S, j["init"]))
                    if init.mode == "RGBA":
                        bg = Image.new("RGB", init.size, (255, 255, 255))
                        bg.paste(init, mask=init.getchannel("A"))
                        init = bg
                    init = init.convert("RGB").resize((j.get("w", 832), j.get("h", 1216)))
                    img = i2i(j["prompt"] + STYLE, image=init, strength=j.get("strength", 0.5),
                              num_inference_steps=4, guidance_scale=0.0, generator=g, **extra).images[0]
                    del i2i
                else:
                    img = pipe(j["prompt"] + STYLE, num_inference_steps=4, guidance_scale=0.0,
                               width=j.get("w", 832), height=j.get("h", 1216), generator=g, **extra).images[0]
            img.save(os.path.join(RAW, name + ".png"))
            trim()
            print(f"{name}: {time.time()-t:.0f}s", flush=True)
        del pipe
        gc.collect()
    # 2) Freistellen (Modell ist jetzt aus dem Speicher)
    from rembg import remove, new_session
    sessions = {}
    for name, seed, j in todo:
        img = Image.open(os.path.join(RAW, name + ".png")).convert("RGB")
        if j.get("cutout", True):
            model = j.get("rembg", "isnet-general-use")
            if model not in sessions:
                sessions[model] = new_session(model)
            img = remove(img, session=sessions[model])
        if j.get("flip"):
            img = img.transpose(Image.FLIP_LEFT_RIGHT)
        img.save(os.path.join(OUT, name + ".png"))
    print("FERTIG", len(todo), flush=True)


if __name__ == "__main__":
    main()
