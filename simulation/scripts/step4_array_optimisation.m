%STEP4_ARRAY_OPTIMISATION Step 4 of the Phase 1 plan: the best layout of every family.
%   Run from any folder:  run('simulation/scripts/step4_array_optimisation.m')
%   For both upper-frequency options (Step 1 O1), every family and every
%   integer value, the Step 3 search finds the best design of every rotation.
%
%   Saving: each case (option, family, integer) is saved when it ends, to
%   results/step4/cases/<family>_<integer>_o<option>.mat, and one row is added
%   to step4_progress.csv. A case saved with the same parameters and search
%   settings is loaded instead of run, so a stopped run continues with the
%   next unfinished case. The tables and figures are built from the saved
%   cases at the end.
%
%   Writes to simulation/results/step4/:
%     step4_progress.csv          one row per case as it ends
%     step4_effort.csv            N and M check: best of every rotation at N, M and at 2N, 2M
%     step4_samples_<family>.csv  every sampled design: parameters, widths, peaks, rank per rotation
%     step4_best.csv              best design of every option, family, integer and rotation
%     step4_parameters_<family>   score and width against each parameter (figure of the samples table)
%     step4_shortlist.csv         best design of every family and option; every other design with its reason
%     step4_tradeoff              unwanted peak, widths and radius of the best design of every family and option
%     step4_card_<family>_o<option>   design card of every shortlisted design, with its .csv
%   ECHOVISION_NO_PLOTS=1 skips the .png files and keeps the .csv files.

clear; close all;
sim = fileparts(fileparts(mfilename('fullpath')));   % the simulation folder
addpath(sim);
p   = parameters();  opt = p.method.search;
out = fullfile(sim, 'results', 'step4');  cdir = fullfile(out, 'cases');
if ~exist(cdir, 'dir'), mkdir(cdir); end
make_png = ~strcmp(getenv('ECHOVISION_NO_PLOTS'), '1');
FAM = layouts.catalog();  rots = FAM.rots;  nf = numel(FAM.names);  nr = numel(rots);
S = measures.settings(p);  no = numel(p.req.f_upper);
E = arrayfun(@(o) search.context(p, S, o), 1:no, 'UniformOutput', false);
oname = arrayfun(@(o) sprintf('%g kHz', p.req.f_upper(o) / 1e3), 1:no, 'UniformOutput', false);
prog = fullfile(out, 'step4_progress.csv');
t_start = tic;

% Every case: option, family, integer value.
K = zeros(0, 3);
for o = 1:no
    for f = 1:nf
        for n = FAM.int_all{f}, K(end + 1, :) = [o f n]; end %#ok<SAGROW>
    end
end
nk = size(K, 1);
case_file = @(k, tag) fullfile(cdir, sprintf('%s_%d_o%d%s.mat', FAM.names{K(k, 2)}, K(k, 3), K(k, 1), tag));
case_name = @(k) sprintf('%s %d, %s', FAM.names{K(k, 2)}, K(k, 3), oname{K(k, 1)});

%% 1. Search effort: N and M
% The family with the most parameters, at its middle integer value, 20 kHz
% option: searched with N samples and M refined, then with both doubled. The
% best of every rotation must change by less than the tolerance; otherwise
% N and M are too small and the run stops here.
npar = cellfun(@(nm) numel(layouts.define(nm, 1, p).names), FAM.names);
[~, fe] = max(npar);  ne = FAM.int_all{fe}(ceil(end / 2));
ke = find(K(:, 1) == 1 & K(:, 2) == fe & K(:, 3) == ne);
opt2 = opt;  opt2.n_sample = 2 * opt.n_sample;  opt2.n_refine = 2 * opt.n_refine;
Fe = layouts.define(FAM.names{fe}, ne, p);
R1 = run_case(case_file(ke, ''), Fe, E{1}, opt, p, case_name(ke), prog, t_start);
R2 = run_case(case_file(ke, '_double'), Fe, E{1}, opt2, p, [case_name(ke) ', 2N 2M'], prog, t_start);
effT = cell(nr, 7);
for r = 1:nr
    d = R2.rot(r).obj - R1.rot(r).obj;
    effT(r, :) = {FAM.names{fe}, ne, rots{r}, R1.rot(r).obj, R2.rot(r).obj, d, abs(d) <= opt.tol};
end
writetable(cell2table(effT, 'VariableNames', {'family', 'integer', 'rotation', 'best_N_M', 'best_2N_2M', ...
    'change_dB', 'within_tolerance'}), fullfile(out, 'step4_effort.csv'));
assert(all([effT{:, 7}]), 'Doubling N and M changes the best by more than %.2f dB: raise N and M.', opt.tol);
fprintf('Effort check passed: N = %d, M = %d.\n', opt.n_sample, opt.n_refine);

%% 2. Every case
C = struct('o', {}, 'f', {}, 'n', {}, 'F', {}, 'R', {});
for k = 1:nk
    F = layouts.define(FAM.names{K(k, 2)}, K(k, 3), p);
    fprintf('Case %d of %d: %s\n', k, nk, case_name(k));
    R = run_case(case_file(k, ''), F, E{K(k, 1)}, opt, p, case_name(k), prog, t_start);
    C(k) = struct('o', K(k, 1), 'f', K(k, 2), 'n', K(k, 3), 'F', F, 'R', R);
end

%% 3. Samples table, one per family
for f = 1:nf
    F = layouts.define(FAM.names{f}, FAM.int_all{f}(1), p);
    T = table();
    for k = find([C.f] == f)
        R = C(k).R;  ns = size(R.Z, 1);  X = zeros(ns, numel(F.names));
        for i = 1:ns, X(i, :) = layouts.decode(C(k).F, R.Z(i, :)); end
        Tk = [table(repmat(oname(C(k).o), ns, 1), repmat(C(k).n, ns, 1), (1:ns)', ...
            'VariableNames', {'option', 'integer', 'sample'}), array2table(X, 'VariableNames', F.names), ...
            array2table([R.width R.peak], 'VariableNames', {'width_passive_deg', 'width_active_deg', ...
            'peak_passive_dB', 'peak_active_dB'}), array2table(R.obj, 'VariableNames', strcat('rank_', rots))];
        T = [T; Tk]; %#ok<AGROW>
    end
    writetable(T, fullfile(out, sprintf('step4_samples_%s.csv', FAM.names{f})));
    if make_png, parameter_figure(T, F, FAM, f, oname, out); end
end

%% 4. Best design of every option, family, integer and rotation
B = cell(0, 15);
for k = 1:nk
    for r = 1:nr
        D = C(k).R.rot(r).D;  L = C(k).R.rot(r).L;  A = D.perf;
        if isempty(A), w = [NaN NaN];  pk = [NaN NaN];  sc = NaN;  wok = false;
        else, w = A.width';  pk = A.peak';  sc = A.score;  wok = A.violation == 0; end
        B(end + 1, :) = {oname{C(k).o}, FAM.names{C(k).f}, C(k).n, rots{r}, C(k).R.rot(r).obj, ...
            D.feasible, D.rules.pass, wok, sc, w(1), w(2), pk(1), pk(2), D.rules.Q, ...
            1e3 * max(hypot(L.pos(:, 1), L.pos(:, 2)))}; %#ok<SAGROW>
    end
end
bestT = cell2table(B, 'VariableNames', {'option', 'family', 'integer', 'rotation', 'rank_dB', 'meets_all', ...
    'meets_rules', 'meets_widths', 'score_dB', 'width_passive_deg', 'width_active_deg', 'peak_passive_dB', ...
    'peak_active_dB', 'pattern_Q', 'radius_mm'});
writetable(bestT, fullfile(out, 'step4_best.csv'));

%% 5. Shortlist
% The best design of every family and option: the lowest rank over its
% integer values and rotations, if it meets every rule and limit. Every
% other design is listed with its reason. Both modes share the score, so the
% design best for one mode is the design best overall.
sl = cell(0, 8);  short = zeros(0, 2);                    % case, rotation of every shortlisted design
for o = 1:no
    for f = 1:nf
        ks = find([C.o] == o & [C.f] == f);
        obj = cell2mat(arrayfun(@(k) [C(k).R.rot.obj], ks', 'UniformOutput', false));   % cases x rotations
        [best, j] = min(obj(:));  [ib, rb] = ind2sub(size(obj), j);
        for a = 1:numel(ks)
            for r = 1:nr
                D = C(ks(a)).R.rot(r).D;  v = obj(a, r);
                if a == ib && r == rb && best < 100
                    status = 'shortlisted';  why = ternary(D.perf.score <= 0, 'meets the unwanted-peak limit', ...
                        sprintf('score %.2f dB above the unwanted-peak limit', D.perf.score));
                    short(end + 1, :) = [ks(a) r]; %#ok<SAGROW>
                elseif ~D.rules.pass
                    status = 'excluded';  why = 'breaks a rule';
                elseif v >= 100
                    status = 'excluded';  why = 'breaks a width limit or has a main response without an edge';
                else
                    status = 'excluded';  why = sprintf('%.2f dB above the best of the family', v - best);
                end
                sl(end + 1, :) = {oname{o}, FAM.names{f}, C(ks(a)).n, rots{r}, v, status, why, ...
                    strjoin(compose('%.4g', C(ks(a)).R.rot(r).x), ' ')}; %#ok<SAGROW>
            end
        end
    end
end
slT = cell2table(sl, 'VariableNames', {'option', 'family', 'integer', 'rotation', 'rank_dB', 'status', ...
    'reason', 'parameters_SI'});
writetable(slT, fullfile(out, 'step4_shortlist.csv'));

%% 6. Trade-off figure and design cards
if make_png
    tradeoff_figure(C, short, FAM, oname, p, out);
    for i = 1:size(short, 1)
        k = short(i, 1);  r = short(i, 2);
        name = sprintf('step4_card_%s_o%d', FAM.names{C(k).f}, C(k).o);
        it = '';  if ~isempty(FAM.int_name{C(k).f}), it = sprintf(', %d %s', C(k).n, FAM.int_name{C(k).f}); end
        design_card(C(k).R.rot(r), C(k).o, sprintf('%s%s, %s rotation, %s option', FAM.labels{C(k).f}, ...
            it, rots{r}, oname{C(k).o}), p, S, out, name);
    end
end
fprintf('Step 4: %d cases, %d shortlisted (%.0f min). Results in %s\n', nk, size(short, 1), toc(t_start) / 60, out);

%% Local functions
function R = run_case(file, F, E, opt, p, label, prog, t_start)
    % Load the case if it was saved with the same parameters and settings;
    % otherwise search, save it and add its row to the progress table.
    if exist(file, 'file')
        S = load(file, 'R', 'opt', 'p');
        if isequaln(S.p, p) && isequaln(S.opt, opt)
            R = S.R;  fprintf('  %s: loaded\n', label);  return;
        end
    end
    t = tic;  R = search.optimise(F, E, opt);  minutes = toc(t) / 60;
    save(file, 'R', 'F', 'opt', 'p', 'minutes');
    row = [{label, opt.n_sample, opt.n_refine}, num2cell([R.rot.obj]), ...
        {R.n_eval, minutes, toc(t_start) / 60, char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm'))}];
    T = cell2table(row, 'VariableNames', [{'case', 'N', 'M'}, strcat('best_', {R.rot.name}), ...
        {'evaluations', 'minutes', 'elapsed_min', 'finished'}]);
    writetable(T, prog, 'WriteMode', 'append', 'WriteVariableNames', ~exist(prog, 'file'));
    fprintf('  %s: done in %.1f min, best %s dB (elapsed %.0f min)\n', label, minutes, ...
        strjoin(compose('%.2f', [R.rot.obj]), ' / '), toc(t_start) / 60);
end

function parameter_figure(T, F, FAM, f, oname, out)
    % Rows: the score of every sample that meets every rule and limit (best
    % rotation), one row per option; then the passive width at 5 kHz of
    % every sample that meets the rules at some rotation, unresolved widths
    % along the top edge. Columns: the parameters. Colour: integer value.
    np = numel(F.names);  no = numel(oname);  ints = FAM.int_all{f};  col = lines(numel(ints));
    rk = min(T{:, startsWith(T.Properties.VariableNames, 'rank_')}, [], 2);
    w = T.width_passive_deg;  wtop = 88;  w(w > 90) = wtop;            % unresolved: 180 in the table
    has = arrayfun(@(n) any(T.integer == n & ~isnan(w)), ints);          % integer values with any point
    fig = plots.new_figure(260 * np + 100, 260 * (no + 1));  tiledlayout(no + 1, np, 'TileSpacing', 'compact');
    for row = 1:no + 1
        for j = 1:np
            nexttile; hold on; box on; grid on;
            [x, xl] = shown(F.names{j}, T.(F.names{j}), F.name);  hp = gobjects(1, numel(ints));
            for i = 1:numel(ints)
                if row <= no
                    use = strcmp(T.option, oname{row}) & T.integer == ints(i) & rk < 100;  y = rk(use);
                else
                    use = strcmp(T.option, oname{1}) & T.integer == ints(i) & ~isnan(w);  y = w(use);
                end
                hp(i) = plot([x(use); NaN], [y; NaN], '.', 'Color', col(i, :), 'MarkerSize', 5);   % NaN: one line even when empty
            end
            if row <= no
                yline(0, 'k--');  yl = ylim;  ylim([min(yl(1), -1), max(yl(2), 1)]);   % the limit line always inside
            else
                yline(30, 'k--');  ylim([0 90]);
            end
            xlim(sort(shown(F.names{j}, [F.lo(j) F.hi(j)], F.name)));                % the parameter's whole range
            xlabel(xl, 'Interpreter', 'none');
            if j == 1
                if row <= no
                    m = strcmp(T.option, oname{row});
                    ylabel({sprintf('%s: peak - limit (dB)', oname{row}), ...
                        sprintf('meet everything: %.1f %% of tried', 100 * mean(rk(m) < 100))});
                else
                    ylabel({'Width at 5 kHz (deg)', 'at top: no -3 dB edge'});
                end
            end
        end
    end
    if numel(ints) > 1
        lg = legend(hp(has), compose(['%d ' FAM.int_name{f}], ints(has)), 'Orientation', 'horizontal');
        lg.Layout.Tile = 'north';
    end
    sgtitle({sprintf('%s: tried layouts, at their best rotation', FAM.labels{f}), ...
        'Unwanted peak: layouts that meet everything. Width: layouts that meet the rules. Dashed line: limit.'});
    plots.save_figure(fig, out, sprintf('step4_parameters_%s', FAM.names{f}));
end

function [x, xl] = shown(name, v, fam)
    % A parameter of family fam in the unit it is shown in, with its name in words.
    words = struct('y_in', 'Innermost column', 'y_out', 'Outermost column', ...
        'y_g', 'Column spacing ratio, outer/inner', 'y_bow', 'Outermost column, edge row/centre row', ...
        'y_g_c', 'Column spacing ratio, centre row', 'y_g_e', 'Column spacing ratio, edge row', ...
        'z_in', 'Innermost row', 'z_out', 'Outermost row', ...
        'z_g', 'Row spacing ratio, outer/inner', 'z_bow', 'Outermost row, edge column/centre column', ...
        'z_g_c', 'Row spacing ratio, centre column', 'z_g_e', 'Row spacing ratio, edge column', ...
        'r_in', 'Inner radius', 'r_out', 'Outer radius', 'g', 'Spacing ratio, outer/inner', ...
        'twist', 'Twist between rings (fraction of a step)', 'turns', 'Turns', 'theta0', 'Start angle');
    xl = words.(name);
    if strcmp(name, 'g') && strcmp(fam, 'sunflower'), xl = 'Area per microphone, outer/inner'; end
    if strcmp(name, 'turns') && strcmp(fam, 'spiralN'), xl = 'Turns per arm'; end
    if endsWith(name, {'_in', '_out'}), x = 1e3 * v;  xl = [xl ' (mm)'];
    elseif strcmp(name, 'theta0'), x = rad2deg(v);  xl = [xl ' (deg)'];
    else, x = v; end
end

function tradeoff_figure(C, short, FAM, oname, p, out)
    % The shortlisted design of every family and option, one panel per
    % quantity: strongest unwanted peak, width at 5 kHz, width at the start of
    % the active band, layout radius. x: family; the two options side by side.
    nf = numel(FAM.names);  no = numel(oname);  mk = {'o', 's'};  dx = [-0.15 0.15];
    V = NaN(nf, no, 4);                                              % family, option, quantity
    for i = 1:size(short, 1)
        k = short(i, 1);  R = C(k).R.rot(short(i, 2));  A = R.D.perf;
        V(C(k).f, C(k).o, :) = [A.score, A.width(1), A.width(2), 1e3 * max(hypot(R.L.pos(:, 1), R.L.pos(:, 2)))];
    end
    yl = {'Unwanted peak - limit (dB)', 'Worst -3 dB width (deg)', 'Worst -3 dB width (deg)', 'Layout radius (mm)'};
    tl = {'Strongest unwanted peak', 'Spot width at 5 kHz', 'Spot width, start of active band', ...
        'Layout radius (farthest port)'};
    lim = {0, p.req.width_p, p.req.width_a, []};
    fig = plots.new_figure(1600, 900);  tiledlayout(2, 2, 'TileSpacing', 'compact');
    for q = 1:4
        nexttile; hold on; box on; grid on;
        for o = 1:no
            h(o) = plot((1:nf) + dx(o), V(:, o, q), mk{o}, 'MarkerSize', 9, 'LineWidth', 1.5); %#ok<AGROW>
        end
        if ~isempty(lim{q}), yline(lim{q}, 'k--', 'limit', 'LabelHorizontalAlignment', 'left'); end
        if q == 4, ylim([0 1.1 * max(V(:, :, 4), [], 'all')]); elseif q > 1, ylim([0 1.2 * lim{q}]); end
        set(gca, 'XTick', 1:nf, 'XTickLabel', FAM.labels, 'XLim', [0.5 nf + 0.5]);
        ylabel(yl{q});  title(tl{q});
    end
    lg = legend(h, strcat(oname, ' option'), 'Orientation', 'horizontal');  lg.Layout.Tile = 'north';
    plots.save_figure(fig, out, 'step4_tradeoff');
end
function design_card(Rr, o, label, p, S, out, name)
    % One page per design. Top: the board; spot width and strongest unwanted
    % peak against frequency, for the centre source and the worst source.
    % Below: maps of the centre source at the standard frequencies of both
    % modes. Widths: the larger of the horizontal and vertical cut; Inf when
    % a cut has no -3 dB edge. The worst source direction (every direction in
    % front, 2.5 deg apart) is saved in the _sources.csv.
    L = Rr.L;  pos = L.pos;  V = S.V;  c = p.c;  lim = p.req.peak_limit;  f_top = p.req.f_upper(o);
    fq = measures.band(p.req.passive_lo, f_top, p.method.f_step);  nq = numel(fq);  fk = fq / 1e3;
    rb = measures.mainlobe(pos, S);
    wc = zeros(nq, 1);  ww = wc;  uc = wc;  uw = wc;
    for i = 1:nq
        w = max_width(pos, fq(i), V.pos_s, S);  wc(i) = w(1);  ww(i) = max(w);
        uc(i) = measures.unwanted(pos, fq(i), [0 0], rb, S);
        uw(i) = measures.score(pos, measures.kgrid(p, fq(i), S));
    end
    writetable(table(fq(:), wc, ww, uc, uw, 'VariableNames', {'f_Hz', 'width_centre_deg', 'width_worst_deg', ...
        'unwanted_centre_dB', 'unwanted_worst_dB'}), fullfile(out, [name '.csv']));
    g = -90:2.5:90;  [Sa, Se] = meshgrid(g);  src = geom.dircos(Sa(:), Se(:));
    [u, ua, ue] = arrayfun(@(i) measures.unwanted(pos, f_top, src(i, :), rb, S), (1:size(src, 1))');
    writetable(table(Sa(:), Se(:), u, ua, ue, 'VariableNames', {'source_a_deg', 'source_e_deg', ...
        'unwanted_dB', 'unwanted_a_deg', 'unwanted_e_deg'}), fullfile(out, [name '_sources.csv']));
    act = p.req.active_band(o, :) / 1e3;  fl = [p.req.width_p_f, 1e3 * act(1)];  wl = [p.req.width_p, p.req.width_a];

    tk = unique([2 3 5 7 10 act f_top / 1e3]);
    band = @() xregion(act, 'FaceColor', [0.6 0.6 0.6], 'FaceAlpha', 0.25);
    fig = plots.new_figure(1500, 1500);  tiledlayout(5, 3, 'TileSpacing', 'compact');
    % Board.
    nexttile; plots.board(p); plots.cells(L, p);
    sc = Rr.D.perf.score;
    title({label, sprintf('Unwanted peak %.2f dB %s limit%s', abs(sc), ternary(sc > 0, 'above', 'below'), ...
        ternary(sc > 0, ' (fails)', '')), sprintf('Pattern visible for %.0f %% of microphones (min 75 %%)', ...
        100 * Rr.D.rules.Q)}, 'FontSize', 9);
    % Spot width against frequency; no -3 dB edge drawn along the top.
    nexttile; hold on; box on; grid on;
    hb = band();  wr = ww;  wr(isinf(ww)) = NaN;  wu = NaN(nq, 1);  wu(isinf(ww)) = 88;
    h = plot(fk, wc, 'b-', fk, wr, 'r-', fk, wu, 'r:', 'LineWidth', 1.5);
    hl = plot(fl / 1e3, wl, 'kv', 'MarkerFaceColor', 'k');
    set(gca, 'XScale', 'log', 'XTick', tk, 'XLim', fk([1 end]));  ylim([0 90]);
    xlabel('Frequency (kHz)');  ylabel('-3 dB width (deg)');
    H = [hb h' hl];  keep = [true true true any(isinf(ww)) true];
    nm = {'active band', 'centre source', 'worst test position', 'no -3 dB edge', 'limit'};
    legend(H(keep), nm(keep), 'FontSize', 8);
    title('Spot width');
    % Strongest unwanted peak against frequency.
    nexttile; hold on; box on; grid on;
    hb = band();  h = plot(fk, uc, 'b-', fk, uw, 'r-', 'LineWidth', 1.5);  hl = yline(lim, 'k--');
    set(gca, 'XScale', 'log', 'XTick', tk, 'XLim', fk([1 end]));  ylim([-25 0]);
    xlabel('Frequency (kHz)');  ylabel('Level relative to source (dB)');
    legend([hb h' hl], {'active band', 'centre source', 'worst source direction', 'limit'}, ...
        'FontSize', 8, 'Location', 'northwest', 'NumColumns', 2);   % above the limit: empty for a design that meets it
    title('Strongest unwanted peak');
    % Maps of the centre source at the standard frequencies of both modes.
    [Ad, Ed] = geom.display_grid(V, p);  sd = geom.dircos(Ad(:), Ed(:));
    fs = p.conv.f_std(o, :);  md = {'Passive', 'Active'};
    for m = 1:2
        for f0 = fs{m}
            nexttile;
            plots.ideal_map(Ad, Ed, 10 * log10(reshape(acoustics.response(pos, f0, [0 0], sd, c), size(Ad))), p, V);
            title(sprintf('%s, %.2f kHz, centre source', md{m}, f0 / 1e3));
        end
    end
    plots.save_figure(fig, out, name);
end

function w = max_width(pos, f, s0, S)
    % The larger of the horizontal and vertical width of every true direction
    % s0(n, :) [deg]; Inf when a cut has no -3 dB edge.
    [h, v] = measures.widths(pos, f, s0, S);  w = [h v];  w(isnan(w)) = Inf;  w = max(w, [], 2);
end
function y = ternary(c, a, b), if c, y = a; else, y = b; end, end
