"""Render exported PDF and SVG files independently and reject blank results."""
import os
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET
from PIL import Image, ImageChops

out = Path(os.environ["MATLAB_NATIVE_EVIDENCE"])
project = os.environ["MATLAB_NATIVE_PROJECT"]
expected = {
    "scientific-plots-skill": {
        "scientific_scatter": ("png", "pdf", "svg"),
        "matlab_scientific_line_plot": ("png", "pdf"),
    },
    "L1xL2": {"L1_vs_L2_plot": ("png", "pdf", "svg")},
    "GPSplots": {
        "01a_Displacement_Eastward": ("png",),
        "01b_Displacement_Northwards": ("png",),
        "01c_Displacement_Vertical": ("png",),
        "02_quiverPlot_fullField": ("png",),
        "03_quiverPlot_Stations": ("png", "pdf", "svg"),
    },
}[project]


def check_pixels(path: Path) -> None:
    with Image.open(path) as raw:
        im = raw.convert("RGBA")
        rgb = Image.new("RGBA", im.size, "white")
        rgb.alpha_composite(im)
        rgb = rgb.convert("RGB")
        difference = ImageChops.difference(rgb, Image.new("RGB", rgb.size, rgb.getpixel((0, 0))))
        assert min(rgb.size) >= 100 and difference.getbbox(), f"Blank/small render: {path}"
        print(f"PASS raster: {path.name}, {rgb.size}")


for stem, formats in expected.items():
    for extension in formats:
        file = out / f"{stem}.{extension}"
        assert file.is_file(), f"Missing {file}"
        if extension == "png":
            check_pixels(file)
        elif extension == "pdf":
            subprocess.run(["pdfinfo", str(file)], check=True, timeout=30)
            prefix = out / f"{stem}_pdf_preview"
            subprocess.run(
                ["pdftoppm", "-f", "1", "-l", "1", "-singlefile",
                 "-r", "72", "-png", str(file), str(prefix)],
                check=True, timeout=120,
            )
            check_pixels(prefix.with_suffix(".png"))
        elif extension == "svg":
            xml = ET.parse(file)
            assert xml.getroot().tag.split("}")[-1] == "svg"
            preview = out / f"{stem}_svg_preview.png"
            subprocess.run(
                ["rsvg-convert", "--width", "800", "--keep-aspect-ratio",
                 "--output", str(preview), str(file)],
                check=True, timeout=120,
            )
            check_pixels(preview)

print(f"PASS all independent rendering checks for {project}.")
