"""Inline assets/ into src/app.html -> index.html (single portable file)."""
import base64, pathlib
root = pathlib.Path(__file__).parent
html = (root / "src" / "app.html").read_text(encoding="utf-8")
for name, mime in (("bg.webp", "image/webp"), ("holding.webp", "image/webp"), ("logo.png", "image/png")):
    data = base64.b64encode((root / "assets" / name).read_bytes()).decode()
    html = html.replace(f"assets/{name}", f"data:{mime};base64,{data}")
(root / "index.html").write_text(html, encoding="utf-8")
print("built index.html", round(len(html) / 1024), "KB")
