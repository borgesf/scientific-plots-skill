function test_matlab_scientific_plot_style
% Regression tests for scatter marker areas and default export.
previousFigure = get(groot, 'CurrentFigure');
fig = figure('Visible', 'off', 'Color', 'w', 'HandleVisibility', 'on');
figureCleanup = onCleanup(@() cleanupFigure(fig, previousFigure)); %#ok<NASGU>
ax = axes('Parent', fig);
hold(ax, 'on');

s1 = scatter(ax, [1 2 3], [2 3 4], [10 40 90]);
s2 = scatter(ax, [1; 2; 3], [4; 3; 2], [9; 25; 81]);
uniform = scatter(ax, [1 2 3], [1 1 1], 20);
line = plot(ax, [1 3], [1 4]);
size1 = s1.SizeData;
size2 = s2.SizeData;
assert(numel(size1) == 3 && numel(size2) == 3);

scientific_plot_style(ax, 'FontSize', 13, 'LineWidth', 2);
assert(isequal(s1.SizeData, size1), 'Row-vector marker areas changed.');
assert(isequal(s2.SizeData, size2), 'Column-vector marker areas changed.');
assert(isscalar(uniform.SizeData) && uniform.SizeData == 36, ...
    'Default uniform marker area not applied.');
assert(ax.FontSize == 13 && line.LineWidth == 2);
assert(strcmp(ax.XGrid, 'on') && strcmp(ax.Box, 'on'));

scientific_plot_style(ax, 'MarkerSize', 49, 'Grid', false, 'Box', false);
assert(isequal(s1.SizeData, size1) && isequal(s2.SizeData, size2), ...
    'Explicit MarkerSize replaced size-encoded data.');
assert(isscalar(uniform.SizeData) && uniform.SizeData == 49, ...
    'Explicit uniform marker area not applied.');
assert(strcmp(ax.XGrid, 'off') && strcmp(ax.Box, 'off'));

% Unique output directory; only these test files will be deleted.
exportDir = tempname;
assert(~isfolder(exportDir));
mkdir(exportDir);
exportCleanup = onCleanup(@() rmdir(exportDir, 's')); %#ok<NASGU>
stem = fullfile(exportDir, 'test_scatter');
files = scientific_plot_style(ax, 'MarkerSize', 49, ...
    'ExportStem', stem, 'Resolution', 150);
assert(isequal(files, {[stem '.png'], [stem '.pdf']}));
verifySignature(files{1}, uint8([137 80 78 71 13 10 26 10]));
verifySignature(files{2}, uint8('%PDF-'));
assert(isequal(s1.SizeData, size1) && isequal(s2.SizeData, size2));
fprintf('PASS: encoded scatter areas, uniform markers, axes/line style and PNG/PDF export.\n');
end

function verifySignature(filename, signature)
assert(isfile(filename), 'Expected export missing: %s', filename);
[fid, message] = fopen(filename, 'rb');
assert(fid ~= -1, '%s', message);
fileCleanup = onCleanup(@() fclose(fid)); %#ok<NASGU>
actual = fread(fid, numel(signature), '*uint8').';
assert(isequal(actual, signature), 'Invalid export signature: %s', filename);
end

function cleanupFigure(fig, previousFigure)
if isgraphics(fig, 'figure')
    delete(fig);
end
if ~isequal(get(groot, 'CurrentFigure'), previousFigure)
    if isempty(previousFigure) || isgraphics(previousFigure, 'figure')
        set(groot, 'CurrentFigure', previousFigure);
    end
end
end
