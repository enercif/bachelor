from flask import Flask, send_file, request
from dotenv import find_dotenv, load_dotenv
from zipfile import ZipFile
import requests
import zipfile
import io
import os

app = Flask(__name__)
dotenv_path = find_dotenv()
load_dotenv(dotenv_path)
SERVER_IP = os.getenv("SERVER_IP")
SERVER_PORT = os.getenv("SERVER_PORT")


@app.route("/shape", methods=["POST"])
def shape():
    prompt = request.json.get("prompt")
    name = request.json.get("name")
    scale = request.json.get("scale")
    res = requests.post(f"http://{SERVER_IP}:{SERVER_PORT}/imagine", json={"prompt": prompt, "scale": scale})

    with io.BytesIO(res.content) as zip_file:
        with zipfile.ZipFile(zip_file, "r") as zf:
            zf.extractall("dispatch")

    os.system("export PYTHONPATH=$PYTHONPATH:/Applications/usdpython/USD/lib/python; "
              "export PATH=$PATH:/Applications/usdpython/USD:/Applications/usdpython/usdzconvert; "
              f"usdzconvert dispatch/object.obj -diffuseColor dispatch/bake.png Models/{name}.usdz")

    try:
        return send_file(
            f"Models/{name}.usdz",
            as_attachment=True,
            download_name=f"{name}.usdz"
        )
    except Exception as e:
        return str(e)

@app.route("/pg", methods= ["POST"])
def pg():
    model_name = request.form.get('modelName')
    file = request.files['zipfile']
    zip_handle = ZipFile(file._file)
    zip_handle.extractall('Photogrammmetrie')
    zip_handle.close()

    print(f"DEBUG: Starting PG-Pipeline with {model_name}")
    os.system(f"./Photogrammmetrie/ObjectCapurePipeline Photogrammmetrie/Input Models/{model_name}.usdz")

    print(f"DEBUG: Clearing Input Directory")
    os.system("rm -r Photogrammmetrie/Input/*")

    try:
        return send_file(
            f"Models/{model_name}.usdz",
            as_attachment=True,
            download_name=f"{model_name}.usdz"
        )
    except Exception as e:
        return str(e)


@app.route("/want<name>", methods=["GET"])
def want(name):
    try:
        return send_file(
            f"Models/{name}.usdz",
            as_attachment=True,
            download_name=f"{name}.usdz"
        )
    except Exception as e:
        return str(e)



if __name__ == "__main__":
    app.run(threaded=True)
