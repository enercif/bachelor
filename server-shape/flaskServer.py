from shap_e.diffusion.sample import sample_latents
from shap_e.diffusion.gaussian_diffusion import diffusion_from_config
from shap_e.models.download import load_model, load_config
from shap_e.util.notebooks import decode_latent_mesh
from flask import Flask, send_file, request
from zipfile import ZipFile
from io import BytesIO
import torch
import os


app = Flask(__name__)
device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
xm = load_model('transmitter', device=device)
model = load_model('text300M', device=device)
diffusion = diffusion_from_config(load_config('diffusion'))


@app.route("/imagine", methods=['POST'])
def generate():
    prompt = request.json.get("prompt")
    scale = request.json.get("scale")
    imagine(prompt, scale)

    stream = BytesIO()
    with ZipFile(stream, 'w') as zf:
        for file in os.listdir("dispatch"):
            file_path = os.path.join("dispatch", file)
            zf.write(file_path, arcname=os.path.basename(file_path))
    stream.seek(0)

    try:
        return send_file(
            stream,
            as_attachment=True,
            download_name='dispatch.zip'
        )
    except Exception as e:
        return str(e)


def imagine(prompt, scale):
    # Create Latent
    latents = sample_latents(
        batch_size=1,
        model=model,
        diffusion=diffusion,
        guidance_scale=scale,
        model_kwargs=dict(texts=[prompt]),
        progress=True,
        clip_denoised=True,
        use_fp16=True,
        use_karras=True,
        karras_steps=64,
        sigma_min=1e-3,
        sigma_max=160,
        s_churn=0,
    )

    # Export to .obj
    for i, latent in enumerate(latents):
        t = decode_latent_mesh(xm, latent).tri_mesh()
        with open(f'blenderObj.obj', 'w') as f:
            t.write_obj(f)

    # Blender
    os.system("blender -b --python blenderConverter.py")


if __name__ == "__main__":
    app.run()
