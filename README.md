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
  tests/test_matlab_scientific_plot_style.m
```

## Requirements

- Python 3.10+
- `matplotlib`
- `numpy`
- MATLAB R2020a+ for the MATLAB helper and its default PNG/PDF export, because it uses `arguments` blocks and `exportgraphics`. SVG export requires R2025a+.

Install Python dependencies:

```bash
python -m pip install matplotlib numpy
```

## Release ZIP

Use the prebuilt `scientific-plot.zip` file from the latest GitHub release. It contains the required `SKILL.md`, `scripts/`, `examples/`, and `references/` files in the correct folder layout for Claude Skills.

## Install in Claude

1. Download `scientific-plot.zip` from the latest release.
2. Open Claude.
3. Go to Customize > Skills.
4. Click + > Create skill > Upload a skill.
5. Upload the ZIP file.
6. Enable the skill.

The skill activates automatically when you ask Claude to review or improve scientific plots.

## MATLAB scatter plots

The `MarkerSize` option sets uniform scatter marker areas in points squared. Scatter plots with per-point `SizeData` keep their original marker areas, preserving any size-encoded quantity.

## Verify MATLAB helper

From the repository root in MATLAB:

```matlab
addpath('scripts', 'tests')
test_matlab_scientific_plot_style
```

The regression test creates its own temporary figure and export files.

### Validation status

This correction and its regression tests were prepared with AI assistance and have not been manually validated by the maintainer.

A native marker-only check in MATLAB Online R2026b Update 2 (26.2.0.3468271) reproduced the issue in the original helper: marker areas `[10 40 90]` became `36`. The corrected helper preserved `[10 40 90]` and applied the requested area `49` to a uniform scatter plot.

A subsequent PNG export attempt did not complete within the test window in MATLAB Online. PNG, PDF and SVG exports, and the full regression test above, remain unvalidated in that environment. No specific export defect was established.

## Verify Python Examples

```bash
python examples/python_scientific_plot_example.py
python examples/python_residual_image_example.py
```
