"""Publication-ready line plot example using the Python helper."""

from pathlib import Path
import sys

import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from scientific_plot_style import finish_axes, save_figure, scientific_plot_style_context


def main() -> None:
    with scientific_plot_style_context():
        time_s = np.linspace(0.0, 10.0, 250)
        signal_1_mv = np.sin(time_s)
        signal_2_mv = np.cos(time_s)

        fig, ax = plt.subplots(figsize=(7.0, 4.2), constrained_layout=True)
        ax.plot(time_s, signal_1_mv, label="sin(t)")
        ax.plot(time_s, signal_2_mv, label="cos(t)", linestyle="--")
        finish_axes(
            ax,
            xlabel="Time (s)",
            ylabel="Amplitude (mV)",
            title="Readable scientific line plot",
            legend=True,
            xlim=(time_s.min(), time_s.max()),
            ylim=(-1.15, 1.15),
        )

        output_paths = save_figure(
            fig,
            ROOT / "figures" / "python_scientific_line_plot",
            formats=("png", "svg"),
        )
        plt.close(fig)

    for output_path in output_paths:
        if not output_path.exists():
            raise RuntimeError(f"Expected output was not created: {output_path}")


if __name__ == "__main__":
    main()
