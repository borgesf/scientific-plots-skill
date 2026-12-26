function validate_matlab_graphics
% Native graphics validation for exact public commits in disposable CI.
% Source scripts containing clear/close all run only inside the fresh worker.
project = getenv('MATLAB_NATIVE_PROJECT');
source = getenv('MATLAB_NATIVE_SOURCE');
deps = getenv('MATLAB_NATIVE_DEPS');
out = getenv('MATLAB_NATIVE_EVIDENCE');
assert(isfolder(source) && isfolder(out));
fprintf('MATLAB version: %s (%s)\n', version, version('-release'));
assert(~verLessThan('matlab', '25.1'), 'SVG requires R2025a or newer.');
logFile = fullfile(out, 'native-matlab.log');
diary(logFile);
logCleanup = onCleanup(@() diary('off')); %#ok<NASGU>
fprintf('MATLAB version: %s (%s)\n', version, version('-release'));
fprintf('Project: %s\n', project);
close all; % Disposable runner, not a user session.

switch project
    case 'scientific-plots-skill'
        % Run the published regression itself, including its PNG/PDF checks.
        addpath(fullfile(source, 'scripts'), fullfile(source, 'tests'), '-begin');
        assert(strcmp(which('scientific_plot_style'), ...
            fullfile(source, 'scripts', 'scientific_plot_style.m')));
        test_matlab_scientific_plot_style;
        % Save the exact helper's real size-encoded scatter output in all formats.
        fig = figure('Visible', 'on', 'Color', 'w', ...
            'Position', [100 100 650 450]);
        ax = axes('Parent', fig);
        hold(ax, 'on');
        h = scatter(ax, 1:3, [1 3 2], [10 40 90], 'filled');
        u = scatter(ax, 1:3, [3 1 2], 20);
        plot(ax, 1:3, [1.5 2.5 1.5]);
        xlabel(ax, 'Distance (m)');
        ylabel(ax, 'Synthetic displacement (cm)');
        assert(~isfile(fullfile(out, 'scientific_scatter.png')));
        scientific_plot_style(ax, 'MarkerSize', 49, ...
            'ExportStem', fullfile(out, 'scientific_scatter'), ...
            'ExportFormats', {'png','pdf','svg'}, 'Resolution', 150);
        assert(isequal(h.SizeData, [10 40 90]) && isscalar(u.SizeData) && u.SizeData == 49);
        checkFormats(out, 'scientific_scatter', {'png','pdf','svg'});
        % Use the unchanged bundled line example as a second project entrypoint.
        work = tempname;
        assert(~isfolder(work));
        mkdir(work);
        mkdir(fullfile(work, 'scripts'));
        mkdir(fullfile(work, 'examples'));
        copyfile(fullfile(source, 'scripts','scientific_plot_style.m'), ...
            fullfile(work, 'scripts','scientific_plot_style.m'));
        copyfile(fullfile(source, 'examples','matlab_scientific_plot_example.m'), ...
            fullfile(work, 'examples','matlab_scientific_plot_example.m'));
        % Script clears its caller's variables, so invoke in base workspace.
        evalin('base', sprintf('run(''%s'');', ...
            fullfile(work, 'examples','matlab_scientific_plot_example.m')));
        copyfile(fullfile(work, 'figures','matlab_scientific_line_plot.png'),out);
        copyfile(fullfile(work, 'figures','matlab_scientific_line_plot.pdf'),out);
        checkFormats(out, 'matlab_scientific_line_plot', {'png','pdf'});
        fprintf('PASS scientific-plots-skill: helper and example exports.\n');

    case 'L1xL2'
        % Copy the exact script only; never copy its tracked example PNG.
        work = tempname;
        mkdir(work);
        copyfile(fullfile(source, 'L1xL2.m'), fullfile(work, 'L1xL2.m'));
        assert(~isfile(fullfile(work, 'L1_vs_L2_plot.png')));
        cd(work);
        evalin('base','L1xL2;');
        copyfile(fullfile(work, 'L1_vs_L2_plot.png'), out);
        assert(evalin('base', ['Nwells==20 && nout==2 && ' ...
            'MAE_L1<=MAE_L2+1e-10 && RMSE_L2<=RMSE_L1+1e-10']));
        % Native script PNG is its existing output. Additional PDF/SVG use
        % the exact same result figure, not a generic substitute plot.
        fig = get(groot,'CurrentFigure');
        assert(isgraphics(fig,'figure') && numel(findall(fig,'Type','axes'))>=5);
        exportgraphics(fig, fullfile(out, 'L1_vs_L2_plot.pdf'), 'ContentType','vector');
        exportgraphics(fig, fullfile(out, 'L1_vs_L2_plot.svg'));
        checkFormats(out,'L1_vs_L2_plot',{'png','pdf','svg'});
        fprintf('PASS L1xL2: exact default script and actual figure exports.\n');

    case 'GPSplots'
        % Dependency paths are established by pinned public checkouts in CI.
        addpath(fullfile(deps, 'okada','okada'), fullfile(deps,'cmocean'), '-begin');
        assert(strcmp(which('okada85'), fullfile(deps,'okada','okada','okada85.m')));
        assert(strcmp(which('cmocean'), fullfile(deps,'cmocean','cmocean.m')));
        work = tempname;
        mkdir(work);
        copyfile(fullfile(source,'Displacement_GPS_Earthquakes.m'),work);
        cd(work);
        stems = {'01a_Displacement_Eastward','01b_Displacement_Northwards', ...
            '01c_Displacement_Vertical','02_quiverPlot_fullField','03_quiverPlot_Stations'};
        for k=1:numel(stems)
            assert(~isfile(fullfile(work,[stems{k} '.png'])));
        end
        evalin('base','Displacement_GPS_Earthquakes;');
        assert(evalin('base', ['size(Stations,1)==3 && ' ...
            'all(isfinite(station_uE(:))) && all(isfinite(station_uN(:)))']));
        for k=1:numel(stems)
            copyfile(fullfile(work,[stems{k} '.png']),out);
            checkFormats(out, stems{k}, {'png'});
        end
        assert(numel(findall(groot,'Type','figure'))==5);
        fig=get(groot,'CurrentFigure'); % Fifth (corrected station-arrow figure)
        assert(isgraphics(fig,'figure'));
        quivers = findall(fig,'Type','quiver');
        assert(numel(quivers)==4, 'Expected three station arrows and reference arrow.');
        stations = evalin('base','Stations');
        uv = 500*[evalin('base','station_uE(:)'), evalin('base','station_uN(:)')];
        for k=1:size(stations,1)
            matched = false;
            for q=1:numel(quivers)
                obj = quivers(q);
                if isequal([obj.XData obj.YData], stations(k,:))
                    assert(max(abs([obj.UData obj.VData] - uv(k,:))) < 1e-8);
                    matched = true;
                end
            end
            assert(matched,'Missing corrected station quiver %d.',k);
        end
        exportgraphics(fig, fullfile(out,'03_quiverPlot_Stations.pdf'), ...
            'ContentType','vector');
        exportgraphics(fig, fullfile(out,'03_quiverPlot_Stations.svg'));
        checkFormats(out,'03_quiverPlot_Stations',{'pdf','svg'});
        fprintf('PASS GPSplots: five original PNGs and station-figure PDF/SVG.\n');

    otherwise
        error('Unexpected project: %s',project);
end
fprintf('PASS complete native graphics validation for %s.\n',project);
end

function checkFormats(out, stem, formats)
for k=1:numel(formats)
    file = fullfile(out, [stem '.' formats{k}]);
    assert(isfile(file), 'Missing export: %s', file);
    details = dir(file);
    assert(details.bytes > 100, 'Unexpectedly small export: %s', file);
    switch formats{k}
        case 'png'
            pixels = imread(file);
            assert(size(pixels,1)>100 && size(pixels,2)>100 && ...
                max(double(pixels(:)))>min(double(pixels(:))), ...
                'PNG is too small or uniformly blank: %s',file);
        case 'pdf'
            fid=fopen(file,'rb');
            assert(fid~=-1);
            cleanup=onCleanup(@() fclose(fid)); %#ok<NASGU>
            assert(isequal(fread(fid,5,'*uint8').',uint8('%PDF-')));
            clear cleanup
        case 'svg'
            svg=fileread(file);
            assert(~isempty(regexp(svg,'<(?:\w+:)?svg(?:\s|>)','once')) && ...
                ~isempty(regexp(svg,'</(?:\w+:)?svg\s*>','once')));
    end
    fprintf('PASS file %s (%d bytes)\n',file,details.bytes);
end
end
