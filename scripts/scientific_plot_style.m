function outputFiles = scientific_plot_style(ax, opts)
%SCIENTIFIC_PLOT_STYLE Apply publication-ready defaults for MATLAB figures.
%
% scientific_plot_style(gca)
% scientific_plot_style(gca, 'FontSize', 12, 'LineWidth', 1.5)
% outputFiles = scientific_plot_style(gca, 'ExportStem', 'figures/result')
% MarkerSize applies only to scatter plots with uniform marker areas.
% Per-point SizeData is preserved because it may encode a scientific quantity.

arguments
    ax matlab.graphics.axis.Axes = gca
    opts.FontSize (1,1) double = 12
    opts.LineWidth (1,1) double = 1.2
    opts.MarkerSize (1,1) double = 36
    opts.FontName (1,:) char = 'Helvetica'
    opts.Grid (1,1) logical = true
    opts.Box (1,1) logical = true
    opts.Legend (1,1) logical = false
    opts.LegendLocation (1,:) char = 'best'
    opts.EqualAspect (1,1) logical = false
    opts.ColorbarLabel (1,:) char = ''
    opts.Colormap (1,:) char = ''
    opts.CLim double = []
    opts.ExportStem (1,:) char = ''
    opts.ExportFormats cell = {'png', 'pdf'}
    opts.Resolution (1,1) double = 400
end

if opts.FontSize <= 0
    error('scientific_plot_style:InvalidFontSize', 'FontSize must be positive.');
end

if opts.LineWidth <= 0
    error('scientific_plot_style:InvalidLineWidth', 'LineWidth must be positive.');
end

set(ax, 'FontName', opts.FontName, ...
        'FontSize', opts.FontSize, ...
        'LineWidth', opts.LineWidth, ...
        'TickDir', 'out');

if opts.Grid
    grid(ax, 'on');
else
    grid(ax, 'off');
end

if opts.Box
    box(ax, 'on');
else
    box(ax, 'off');
end

lineChildren = findobj(ax, 'Type', 'Line');
set(lineChildren, 'LineWidth', max(opts.LineWidth, 1.5));

scatterChildren = findobj(ax, 'Type', 'Scatter');
for idx = 1:numel(scatterChildren)
    if numel(scatterChildren(idx).SizeData) <= 1
        scatterChildren(idx).SizeData = opts.MarkerSize;
    end
end

if opts.EqualAspect
    axis(ax, 'equal');
end

if ~isempty(opts.CLim)
    if numel(opts.CLim) ~= 2 || any(~isfinite(opts.CLim)) || opts.CLim(1) >= opts.CLim(2)
        error('scientific_plot_style:InvalidCLim', 'CLim must contain two finite increasing values.');
    end
    caxis(ax, opts.CLim);
end

if ~isempty(opts.Colormap)
    colormap(ax, opts.Colormap);
end

if ~isempty(opts.ColorbarLabel)
    cb = colorbar(ax);
    cb.Label.String = opts.ColorbarLabel;
    cb.Label.FontSize = opts.FontSize + 1;
    cb.TickDirection = 'out';
end

if opts.Legend
    legend(ax, 'Location', opts.LegendLocation, 'Box', 'on');
end

outputFiles = {};
if ~isempty(opts.ExportStem)
    fig = ancestor(ax, 'figure');
    outputFiles = export_scientific_figure(fig, opts.ExportStem, opts.ExportFormats, opts.Resolution);
end
end

function outputFiles = export_scientific_figure(fig, outputStem, formats, resolution)
%EXPORT_SCIENTIFIC_FIGURE Export a MATLAB figure in one or more formats.

if resolution <= 0
    error('scientific_plot_style:InvalidResolution', 'Resolution must be positive.');
end

if isempty(formats)
    error('scientific_plot_style:InvalidFormats', 'ExportFormats must contain at least one format.');
end

[outDir, ~, ~] = fileparts(outputStem);
if ~isempty(outDir) && ~exist(outDir, 'dir')
    mkdir(outDir);
end

outputFiles = cell(1, numel(formats));
for idx = 1:numel(formats)
    ext = lower(strrep(formats{idx}, '.', ''));
    if isempty(ext)
        error('scientific_plot_style:InvalidFormat', 'Empty export format is not valid.');
    end

    outputFile = [outputStem, '.', ext];
    switch ext
        case {'png', 'tif', 'tiff', 'jpg', 'jpeg'}
            exportgraphics(fig, outputFile, 'Resolution', resolution);
        case {'pdf', 'eps', 'svg'}
            exportgraphics(fig, outputFile, 'ContentType', 'vector');
        otherwise
            exportgraphics(fig, outputFile);
    end
    outputFiles{idx} = outputFile;
end
end
