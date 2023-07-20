from flask import Flask, send_file, request
from dotenv import find_dotenv, load_dotenv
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
def process():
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


if __name__ == "__main__":
    app.run()
