"""Residual/anomaly image example using centered color limits."""

from pathlib import Path
import sys

import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from scientific_plot_style import (
    add_labeled_colorbar,
    centered_norm,
    finish_axes,
    save_figure,
    scientific_plot_style_context,
)


def gaussian_2d(
    x_grid_km: np.ndarray,
    z_grid_km: np.ndarray,
    x0_km: float,
    z0_km: float,
    sigma_x_km: float,
    sigma_z_km: float,
    amplitude_ms: float,
) -> np.ndarray:
    """Return a 2-D Gaussian anomaly in milliseconds."""
    x_term = ((x_grid_km - x0_km) / sigma_x_km) ** 2
    z_term = ((z_grid_km - z0_km) / sigma_z_km) ** 2
    return amplitude_ms * np.exp(-0.5 * (x_term + z_term))


def main() -> None:
    with scientific_plot_style_context():
        x_km = np.linspace(0.0, 40.0, 161)
        z_km = np.linspace(0.0, 20.0, 101)
        x_grid_km, z_grid_km = np.meshgrid(x_km, z_km)

        residual_ms = (
            gaussian_2d(x_grid_km, z_grid_km, 14.0, 7.0, 4.5, 2.5, 18.0)
            - gaussian_2d(x_grid_km, z_grid_km, 27.0, 13.0, 5.5, 3.0, 13.0)
        )

        fig, ax = plt.subplots(figsize=(6.6, 4.4), constrained_layout=True)
        image = ax.imshow(
            residual_ms,
            extent=(x_km.min(), x_km.max(), z_km.max(), z_km.min()),
            cmap="RdBu_r",
            norm=centered_norm(residual_ms, center=0.0),
            interpolation="nearest",
            aspect="equal",
        )
        finish_axes(
            ax,
            xlabel="Distance (km)",
            ylabel="Depth (km)",
            title="Residual travel-time anomaly",
            grid=False,
            equal_aspect=True,
        )
        add_labeled_colorbar(
            fig,
            image,
            ax,
            label="Residual time (ms; positive = delayed arrival)",
        )

        output_paths = save_figure(
            fig,
            ROOT / "figures" / "python_residual_image",
            formats=("png", "svg"),
        )
        plt.close(fig)

    for output_path in output_paths:
        if not output_path.exists():
            raise RuntimeError(f"Expected output was not created: {output_path}")


if __name__ == "__main__":
    main()
