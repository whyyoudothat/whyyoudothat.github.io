"""Personen in vorgegebenen Posen: SDXL-Lightning + ControlNet OpenPose + IP-Adapter.
Speichersparend in zwei Phasen (erst Texte/Referenzen kodieren, dann erzeugen).
Aufruf: python gen_pose.py jobs.json [nur_id ...]"""
import gc, json, os, sys, time
import torch
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen


def mem(tag):
    import resource
    with open("/proc/self/status") as f:
        rss = [l for l in f if l.startswith("VmRSS")][0].split()[1]
    print(f"[{tag}] RSS {int(rss)//1024} MB", flush=True)
from gen import S, RAW, OUT, DT, load, use_reference, _local_or_id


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
            if not os.path.exists(os.path.join(RAW, name + ".png")):
                todo.append((name, seed, j))
    if todo:
        pipe = load()
        mem("geladen")
        # Phase 1: Texte und Referenzbilder kodieren
        prompts, refs = {}, {}
        with torch.inference_mode():
            for name, seed, j in todo:
                if j["prompt"] not in prompts:
                    pe, _, ppe, _ = pipe.encode_prompt(j["prompt"], device="cpu", num_images_per_prompt=1,
                                                       do_classifier_free_guidance=False)
                    prompts[j["prompt"]] = (pe, ppe)
                key = (j["ref"], j.get("ip", 0.5))
                if key not in refs:
                    img = use_reference(pipe, os.path.join(S, j["ref"]), j.get("ip", 0.5))
                    refs[key] = pipe.prepare_ip_adapter_image_embeds(img, None, "cpu", 1, False)
        mem("kodiert")
        for m in [pipe.text_encoder, pipe.text_encoder_2, getattr(pipe, "image_encoder", None)]:
            if m is not None:
                m.to("meta")
        unet, vae, sched = pipe.unet, pipe.vae, pipe.scheduler
        del pipe
        gen._ip_loaded = False
        gc.collect()
        mem("freigegeben")
        # Phase 2: ControlNet laden und erzeugen
        from diffusers import ControlNetModel, StableDiffusionXLControlNetPipeline
        cn = ControlNetModel.from_pretrained(_local_or_id("xinsir/controlnet-openpose-sdxl-1.0"), torch_dtype=DT)
        cp = StableDiffusionXLControlNetPipeline(vae=vae, text_encoder=None, text_encoder_2=None, tokenizer=None,
                                                 tokenizer_2=None, unet=unet, controlnet=cn, scheduler=sched)
        cp.set_progress_bar_config(disable=True)
        vae.enable_tiling()
        vae.enable_slicing()
        mem("controlnet")
        for name, seed, j in todo:
            t = time.time()
            pe, ppe = prompts[j["prompt"]]
            key = (j["ref"], j.get("ip", 0.5))
            unet_scale = j.get("ip", 0.5)
            cp.set_ip_adapter_scale(unet_scale) if hasattr(cp, "set_ip_adapter_scale") else None
            pose = Image.open(os.path.join(S, j["pose"])).convert("RGB")
            with torch.inference_mode():
                img = cp(prompt_embeds=pe, pooled_prompt_embeds=ppe, ip_adapter_image_embeds=refs[key],
                         image=pose, controlnet_conditioning_scale=j.get("cn", 0.85), num_inference_steps=4,
                         guidance_scale=0.0, width=j.get("w", 768), height=j.get("h", 1344),
                         generator=torch.Generator().manual_seed(seed)).images[0]
            img.save(os.path.join(RAW, name + ".png"))
            gc.collect()
            print(f"{name}: {time.time()-t:.0f}s", flush=True)
        del cp, cn, unet, vae
        gc.collect()
    # Freistellen
    from rembg import remove, new_session
    sess = new_session("isnet-general-use")
    for j in jobs:
        if only and j["id"] not in only:
            continue
        seeds = j.get("seeds", [j.get("seed", 1)])
        for k in range(len(seeds)):
            name = j["id"] if len(seeds) == 1 else f'{j["id"]}__{k}'
            out = os.path.join(OUT, name + ".png")
            if not os.path.exists(out):
                remove(Image.open(os.path.join(RAW, name + ".png")).convert("RGB"), session=sess).save(out)
    print("FERTIG", flush=True)


if __name__ == "__main__":
    main()
