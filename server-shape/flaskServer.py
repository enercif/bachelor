from flask import Flask, send_file, request
from zipfile import ZipFile
from io import BytesIO
import shapeScript
import os


app = Flask(__name__)


@app.route("/imagine", methods=['POST'])
def generate():
    prompt = request.json.get("prompt")
    shapeScript.imagine(prompt)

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


if __name__ == "__main__":
    app.run()
