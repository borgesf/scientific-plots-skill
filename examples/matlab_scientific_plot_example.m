% Publication-ready line plot example using the MATLAB helper.

clear; close all; clc;

rootDir = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(rootDir, 'scripts'));

x = linspace(0, 10, 250);
y1 = sin(x);
y2 = cos(x);

fig = figure('Color', 'w', 'Position', [100, 100, 750, 450]);
ax = axes(fig);
hold(ax, 'on');
plot(ax, x, y1, 'DisplayName', 'sin(x)');
plot(ax, x, y2, '--', 'DisplayName', 'cos(x)');

xlabel(ax, 'Time (s)');
ylabel(ax, 'Amplitude (mV)');
title(ax, 'Readable scientific line plot');
outDir = fullfile(rootDir, 'figures');
outputFiles = scientific_plot_style(ax, ...
    'Legend', true, ...
    'LegendLocation', 'best', ...
    'ExportStem', fullfile(outDir, 'matlab_scientific_line_plot'), ...
    'ExportFormats', {'png', 'pdf'}, ...
    'Resolution', 400);

for idx = 1:numel(outputFiles)
    assert(isfile(outputFiles{idx}), 'Expected output was not created: %s', outputFiles{idx});
end
