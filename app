from flask import (
    Flask, request, redirect, jsonify,
    send_from_directory, render_template_string
)
from pathlib import Path
from PIL import Image, UnidentifiedImageError
from uuid import uuid4

app = Flask(__name__)

UPLOADS = Path(__file__).parent / "uploads"
UPLOADS.mkdir(exist_ok=True)

app.config["MAX_CONTENT_LENGTH"] = 8 * 1024 * 1024

ALLOWED_EXTENSIONS = {".jpg", ".jpeg", ".png"}

PAGE = """
<!DOCTYPE html>
<html>
<head>
    <title>Digital Announcement Board</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f1f4f8;
            margin: 40px;
            color: #222;
        }
        .container {
            max-width: 850px;
            margin: auto;
            background: white;
            padding: 30px;
            border-radius: 12px;
        }
        h1 { color: #183b63; }
        input, button {
            padding: 12px;
            margin: 8px 0;
        }
        button {
            background: #183b63;
            color: white;
            border: none;
            cursor: pointer;
            border-radius: 5px;
        }
        img {
            max-width: 180px;
            max-height: 120px;
            object-fit: contain;
            margin: 10px;
        }
        .announcement {
            border-bottom: 1px solid #ddd;
            padding: 12px;
        }
    </style>
</head>
<body>
<div class="container">
    <h1>Digital Announcement Board</h1>
    <p>Upload an announcement image below.</p>

    <form action="/upload" method="POST"
          enctype="multipart/form-data">
        <input type="file" name="image"
               accept=".jpg,.jpeg,.png" required>
        <button type="submit">Upload Announcement</button>
    </form>

    <p><a href="/display" target="_blank">
        Open Announcement Display
    </a></p>

    <h2>Uploaded Announcements</h2>
    <div id="images"></div>
</div>

<script>
async function loadImages() {
    const response = await fetch("/api/images");
    const images = await response.json();
    const area = document.getElementById("images");

    area.innerHTML = "";

    images.forEach(image => {
        const item = document.createElement("div");
        item.className = "announcement";

        const picture = document.createElement("img");
        picture.src = image.url;
        picture.alt = "Announcement";

        const remove = document.createElement("button");
        remove.textContent = "Delete";
        remove.onclick = async () => {
            if (confirm("Delete this announcement?")) {
                await fetch("/delete/" + encodeURIComponent(
                    image.filename
                ), {method: "POST"});
                loadImages();
            }
        };

        item.appendChild(picture);
        item.appendChild(remove);
        area.appendChild(item);
    });
}

loadImages();
setInterval(loadImages, 5000);
</script>
</body>
</html>
"""

DISPLAY_PAGE = """
<!DOCTYPE html>
<html>
<head>
    <title>Announcement Display</title>
    <style>
        body {
            margin: 0;
            background: #101827;
            color: white;
            font-family: Arial, sans-serif;
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            overflow: hidden;
        }
        img {
            max-width: 94vw;
            max-height: 88vh;
            object-fit: contain;
        }
        #message {
            font-size: 40px;
            text-align: center;
        }
    </style>
</head>
<body>
    <div id="message">Loading announcements...</div>
    <img id="slide" style="display:none">

<script>
let images = [];
let current = 0;

async function updateImages() {
    const response = await fetch("/api/images");
    images = await response.json();

    if (images.length === 0) {
        document.getElementById("slide").style.display = "none";
        document.getElementById("message").style.display = "block";
        document.getElementById("message").textContent =
            "Welcome! No announcements have been uploaded yet.";
        return;
    }

    current = current % images.length;
    showSlide();
}

function showSlide() {
    const slide = document.getElementById("slide");
    const message = document.getElementById("message");

    message.style.display = "none";
    slide.style.display = "block";
    slide.src = images[current].url + "?t=" + Date.now();
}

setInterval(() => {
    if (images.length > 0) {
        current = (current + 1) % images.length;
        showSlide();
    }
}, 10000);

updateImages();
setInterval(updateImages, 5000);
</script>
</body>
</html>
"""


def get_images():
    files = sorted(
        UPLOADS.glob("*.png"),
        key=lambda path: path.stat().st_mtime
    )
    return [
        {
            "filename": path.name,
            "url": "/uploads/" + path.name
        }
        for path in files
    ]


@app.route("/")
def home():
    return render_template_string(PAGE)


@app.route("/display")
def display():
    return render_template_string(DISPLAY_PAGE)


@app.route("/api/images")
def api_images():
    return jsonify(get_images())


@app.route("/uploads/<filename>")
def uploaded_file(filename):
    return send_from_directory(UPLOADS, filename)


@app.route("/upload", methods=["POST"])
def upload():
    file = request.files.get("image")

    if not file or not file.filename:
        return "No image selected", 400

    extension = Path(file.filename).suffix.lower()

    if extension not in ALLOWED_EXTENSIONS:
        return "Only JPG and PNG images are allowed", 400

    try:
        image = Image.open(file.stream)
        image.load()

        if image.width > 3000 or image.height > 3000:
            image.thumbnail((2000, 2000))

        if image.mode not in ("RGB", "RGBA"):
            image = image.convert("RGB")

        filename = str(uuid4()) + ".png"
        image.save(UPLOADS / filename, format="PNG")

    except (UnidentifiedImageError, OSError, ValueError):
        return "Invalid image file", 400

    return redirect("/")


@app.route("/delete/<filename>", methods=["POST"])
def delete(filename):
    if Path(filename).name != filename:
        return "Invalid filename", 400

    if not filename.endswith(".png"):
        return "Invalid file type", 400

    path = UPLOADS / filename

    if path.exists() and path.is_file():
        path.unlink()

    return jsonify({"success": True})


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
