# Scientific Plot

A Claude Skill for creating and reviewing publication-quality scientific plots in Python, MATLAB, and similar tools.

The skill focuses on labels, units, axis choices, color scales, multi-panel comparability, annotations, and export quality.

GitHub repository: `scientific-plots-skill`

## Contents

```text
scientific-plot/
  SKILL.md
  README.md
  LICENSE
  references/source_notes.md
  scripts/scientific_plot_style.py
  scripts/scientific_plot_style.m
  examples/python_scientific_plot_example.py
  examples/python_residual_image_example.py
  examples/matlab_scientific_plot_example.m
```

## Requirements

- Python 3.10+
- `matplotlib`
- `numpy`
- MATLAB R2019b+ for the MATLAB helper, because it uses `arguments` blocks and `exportgraphics`

Install Python dependencies:

```bash
python -m pip install matplotlib numpy
```

## Use

Zip the folder itself and upload it as a Claude custom skill. The behavior is defined in `SKILL.md`; helper scripts and examples are optional reusable assets.

Run this from inside the `scientific-plot` folder. The first command moves to the parent directory so the zip preserves the required `scripts/`, `examples/`, and `references/` subfolders.

```bash
cd ..
zip -r scientific-plot.zip scientific-plot \
  -x "*/__pycache__/*" \
     "*/.DS_Store" \
     "scientific-plot/.gitignore" \
     "scientific-plot/figures/*" \
     "*.zip"
unzip -l scientific-plot.zip | head
```

## Install in Claude

1. Download `scientific-plot.zip` from the latest release.
2. Open Claude.
3. Go to Customize > Skills.
4. Click + > Create skill > Upload a skill.
5. Upload the ZIP file.
6. Enable the skill.

The skill activates automatically when you ask Claude to review or improve scientific plots.

## Verify Python Examples

```bash
export MPLCONFIGDIR=/tmp/scientific-plot-mpl
export XDG_CACHE_HOME=/tmp/scientific-plot-cache
export PYTHONDONTWRITEBYTECODE=1
mkdir -p "$MPLCONFIGDIR" "$XDG_CACHE_HOME"

python examples/python_scientific_plot_example.py
python examples/python_residual_image_example.py
```
