---
name: scientific-plot
description: Reviews and improves scientific plots for readability, honest visual encoding, clear labels, appropriate color scales, consistent axes, and publication-quality export across Python, MATLAB, and other plotting tools.
---

# Scientific Plot

Use this skill to create, revise, or audit scientific figures. Prioritize scientific honesty, reproducibility, final-size readability, and clear visual comparisons over decoration.

## Workflow

1. Identify the outcome: review, revised code, new figure, helper, export workflow, or publication/presentation polish.
2. Identify the plot type: trend, comparison, distribution, correlation, image/map, residual/anomaly, uncertainty, or multi-panel.
3. Check semantics before styling: quantity, unit, sign convention, meaningful zero/reference value, comparison intent, dimensionality, sample spacing, and aspect ratio.
4. Check data risks: missing values, outliers, unsorted coordinates, invalid log scales, categorical ordering, normalization, and shared limits.
5. Apply the rules below. When code is requested, provide complete runnable code unless the user asks for a patch only.
6. For reviews, report scientific risks before cosmetic fixes.

## Response Style

- Be concise by default. Use the shortest answer that resolves the plotting problem.
- Expand only when the issue affects interpretation, reproducibility, or runnable code.
- Avoid generic plotting advice when a concrete fix is available.

## Review Output Format

When reviewing a plot, use this structure:

1. **Critical Issues**: misleading, non-reproducible, hidden, or invalid comparisons.
2. **Recommended Fixes**: changes needed for a clear publication-quality figure.
3. **Optional Polish**: small improvements that do not change interpretation.
4. **Revised Code**: complete runnable code when requested or when code is the clearest fix.

If no critical issues are found, say so directly.

## Core Rules

- Label every axis with quantity and unit where applicable.
- Label every colorbar with quantity, unit, and sign convention.
- Use readable final-size text: labels about 12-14 pt, ticks/legends about 10-12 pt, standalone titles about 14-18 pt.
- Keep font family, font size, line width, marker size, tick spacing, and panel dimensions consistent.
- Use annotations only for features that change interpretation.
- For bar charts, start the value axis at zero unless truncation is necessary and visibly disclosed.
- For line/scatter plots, axis limits need not include zero but must not exaggerate or hide the result.
- For residuals, anomalies, and signed quantities, center axes or color scales on the meaningful reference value.
- Use sequential colormaps for monotonic low-to-high data.
- Use diverging colormaps for signed data with a meaningful midpoint.
- Avoid rainbow/jet-style colormaps unless reproducing legacy material.
- Use equal aspect ratio when distances or shapes must be preserved.
- For multi-panel comparisons, share axes, color limits, tick intervals, and visual scale unless there is a stated reason not to.
- Do not rely on hue alone; use markers, line styles, labels, or grayscale-safe contrasts.
- Export vector formats for line art (`svg`, `pdf`, `eps`) and high-DPI raster formats for images (`png`/`tiff`, usually 300-400 DPI). Do not use screenshots as final figures.

## Plot-Type Rules

- **Line/time series**: use durable line widths, add markers only when samples matter, and disclose smoothing/filtering.
- **Scatter/correlation**: use transparency for dense data, avoid connecting unordered samples, and add one-to-one/reference lines when useful.
- **Distributions**: choose bins deliberately, show sample size when useful, and use density only for unequal sample counts.
- **Bars**: keep a zero baseline and readable category labels; use line plots for continuous trends.
- **Images/maps**: label colorbars, preserve orientation, specify coordinates/extent, and use equal aspect when geometry matters.
- **Residuals/anomalies**: use a diverging colormap centered on the physical/statistical reference, usually zero.
- **Uncertainty**: state whether bands show confidence intervals, credible intervals, standard deviation, standard error, or percentiles.
- **Multi-panel**: share axes/color limits for direct comparison and keep legends/colorbars outside data when possible.

## Common Failure Modes

- Missing units or ambiguous normalized quantities.
- Unlabeled colorbars.
- Inconsistent color limits across comparable panels.
- Cropped axes that exaggerate differences without disclosure.
- Rainbow/jet colormaps for continuous data.
- Legends or annotations covering data.
- Screenshots as final figures.
- Color-only categorical encoding.

## Coding Guidance

For Python:

- Prefer `fig, ax = plt.subplots(...)`.
- Use explicit figure size, labels, legends, colorbars, and save commands.
- Use `constrained_layout=True` or equivalent layout control.
- Save with `bbox_inches="tight"`.
- Prefer `matplotlib.rc_context` for reusable helpers.
- Include a small sanity check for nontrivial plotting code.

For MATLAB:

- Use explicit `figure`, `axes`, `xlabel`, `ylabel`, `legend`, `grid`, `box`, and export commands.
- Use `axis equal` for geometry/spatial plots.
- Prefer `exportgraphics`.
- Use explicit color limits (`clim`/`caxis`) for comparable image panels.

Bundled helpers:

- `scripts/scientific_plot_style.py`: Matplotlib defaults, colorbar, normalization, and export helpers.
- `scripts/scientific_plot_style.m`: MATLAB formatting and export helper.
- `examples/python_scientific_plot_example.py`: Python line-plot example.
- `examples/python_residual_image_example.py`: Python residual/anomaly image example.
- `examples/matlab_scientific_plot_example.m`: MATLAB line-plot example.
- `references/source_notes.md`: public source links and attribution.
