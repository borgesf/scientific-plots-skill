"""Reusable helpers for readable scientific Matplotlib figures."""

from __future__ import annotations

from contextlib import contextmanager
from pathlib import Path
from typing import Iterable, Iterator, Sequence

import matplotlib.pyplot as plt
from matplotlib.axes import Axes
from matplotlib.colorbar import Colorbar
from matplotlib.colors import TwoSlopeNorm
from matplotlib.figure import Figure
import numpy as np


def _scientific_rcparams(base_font_size: int = 12) -> dict[str, object]:
    """Return conservative Matplotlib defaults for scientific figures."""
    if base_font_size <= 0:
        raise ValueError("base_font_size must be positive.")

    return {
        "font.size": base_font_size,
        "axes.labelsize": base_font_size + 1,
        "axes.titlesize": base_font_size + 3,
        "xtick.labelsize": base_font_size - 1,
        "ytick.labelsize": base_font_size - 1,
        "legend.fontsize": base_font_size - 1,
        "axes.linewidth": 1.0,
        "lines.linewidth": 2.0,
        "lines.markersize": 6.0,
        "grid.linewidth": 0.6,
        "grid.alpha": 0.35,
        "savefig.dpi": 400,
        "savefig.bbox": "tight",
        "figure.constrained_layout.use": True,
    }


def set_scientific_plot_style(base_font_size: int = 12) -> None:
    """Set global Matplotlib defaults for scientific figures."""
    plt.rcParams.update(_scientific_rcparams(base_font_size))


@contextmanager
def scientific_plot_style_context(base_font_size: int = 12) -> Iterator[None]:
    """Temporarily apply scientific plotting defaults inside a context."""
    with plt.rc_context(_scientific_rcparams(base_font_size)):
        yield


def _validated_limits(limits: Sequence[float] | None, name: str) -> tuple[float, float] | None:
    """Validate optional axis limits."""
    if limits is None:
        return None
    if len(limits) != 2:
        raise ValueError(f"{name} must contain exactly two values.")

    lower = float(limits[0])
    upper = float(limits[1])
    if not np.isfinite([lower, upper]).all():
        raise ValueError(f"{name} must contain finite values.")
    if lower >= upper:
        raise ValueError(f"{name} lower limit must be smaller than upper limit.")
    return lower, upper


def finish_axes(
    ax: Axes,
    xlabel: str,
    ylabel: str,
    title: str | None = None,
    legend: bool = False,
    legend_location: str = "best",
    equal_aspect: bool = False,
    grid: bool = True,
    minor_ticks: bool = False,
    xlim: Sequence[float] | None = None,
    ylim: Sequence[float] | None = None,
) -> None:
    """Apply common axis labels, grid, legend, and aspect settings."""
    ax.set_xlabel(xlabel)
    ax.set_ylabel(ylabel)
    if title:
        ax.set_title(title)

    x_limits = _validated_limits(xlim, "xlim")
    y_limits = _validated_limits(ylim, "ylim")
    if x_limits is not None:
        ax.set_xlim(*x_limits)
    if y_limits is not None:
        ax.set_ylim(*y_limits)

    ax.tick_params(direction="out")
    if minor_ticks:
        ax.minorticks_on()
    if grid:
        ax.grid(True, which="major")
        if minor_ticks:
            ax.grid(True, which="minor", alpha=0.15)
    else:
        ax.grid(False)
    if equal_aspect:
        ax.set_aspect("equal", adjustable="box")
    if legend:
        handles, labels = ax.get_legend_handles_labels()
        if handles:
            ax.legend(handles, labels, loc=legend_location, frameon=True)


def centered_norm(values: np.ndarray | Sequence[float], center: float = 0.0) -> TwoSlopeNorm:
    """Return a symmetric diverging normalization around a reference value."""
    if not np.isfinite(center):
        raise ValueError("center must be finite.")

    arr = np.asarray(values, dtype=float)
    finite_values = arr[np.isfinite(arr)]
    if finite_values.size == 0:
        spread = 1.0
    else:
        spread = float(np.max(np.abs(finite_values - center)))
    if not np.isfinite(spread) or spread == 0:
        spread = 1.0
    return TwoSlopeNorm(vmin=center - spread, vcenter=center, vmax=center + spread)


def finite_limits(values: np.ndarray | Sequence[float], padding_fraction: float = 0.05) -> tuple[float, float]:
    """Return finite data limits with a small padding."""
    if padding_fraction < 0:
        raise ValueError("padding_fraction must be nonnegative.")

    arr = np.asarray(values, dtype=float)
    finite_values = arr[np.isfinite(arr)]
    if finite_values.size == 0:
        raise ValueError("values must contain at least one finite value.")

    lower = float(np.min(finite_values))
    upper = float(np.max(finite_values))
    if lower == upper:
        padding = max(abs(lower), 1.0) * padding_fraction
    else:
        padding = (upper - lower) * padding_fraction
    return lower - padding, upper + padding


def add_labeled_colorbar(
    fig: Figure,
    mappable,
    ax: Axes | Sequence[Axes],
    label: str,
    extend: str = "neither",
    pad: float = 0.02,
    fraction: float = 0.046,
) -> Colorbar:
    """Add a labeled colorbar with outward ticks."""
    colorbar = fig.colorbar(mappable, ax=ax, extend=extend, pad=pad, fraction=fraction)
    colorbar.set_label(label)
    colorbar.ax.tick_params(direction="out")
    return colorbar


def save_figure(
    fig: Figure,
    output_stem: str | Path,
    formats: Iterable[str] = ("png", "svg"),
    dpi: int = 400,
    transparent: bool = False,
) -> list[Path]:
    """Save a figure in one or more formats."""
    output_stem = Path(output_stem)
    output_stem.parent.mkdir(parents=True, exist_ok=True)

    output_paths: list[Path] = []
    format_list = tuple(formats)
    if not format_list:
        raise ValueError("formats must contain at least one file extension.")

    for ext in format_list:
        ext = ext.lower().lstrip(".")
        if not ext:
            raise ValueError("empty file extension is not valid.")

        kwargs = {"bbox_inches": "tight", "transparent": transparent}
        if ext in {"png", "tif", "tiff", "jpg", "jpeg"}:
            kwargs["dpi"] = dpi

        output_path = output_stem.with_suffix(f".{ext}")
        fig.savefig(output_path, **kwargs)
        output_paths.append(output_path)

    return output_paths
