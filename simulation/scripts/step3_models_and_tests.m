%STEP3_MODELS_AND_TESTS Step 3 of the Phase 1 plan: every tool checked once.
%   Run from any folder:  run('simulation/scripts/step3_models_and_tests.m')
%   Writes to simulation/results/step3/ (every figure .png with its .csv):
%     step3_coordinates   coordinate convention (3A)
%     step3_view          viewing area from the lens, standard positions (3H)
%     step3_families      the example layout of every family (3B)
%     step3_pattern       designed layouts of every family, for the Step 1 F5 limit (3B)
%     step3_model         beamformed response, A(v), fast method, difference (3C)
%     step3_echo          chirp correlation, angle map, angle-distance map, distance profile (3C)
%     step3_grid          measures read from the scan grid, and on the halved grid (3D)
%     step3_line          measures against the exact uniform-line response (3D)
%     step3_checker       rule-checker test layouts (3E)
%     step3_search        search check (3F); step3_search.mat holds every result
%     step3_convergence   method settings and the change on refinement
%     step3_conventions, step3_positions   conventions (3H)
%     step3_values        code values against their documents (3G)
%     step3_checks        every check with value, limit and pass or fail
%   ECHOVISION_NO_PLOTS=1 skips the .png files and keeps the .csv files.
%   ECHOVISION_STEP3=tools runs everything except the search check.

clear; close all;
sim = fileparts(fileparts(mfilename('fullpath')));   % the simulation folder
addpath(sim);
p   = parameters();
out = fullfile(sim, 'results', 'step3');
if ~exist(out, 'dir'), mkdir(out); end
make_png = ~strcmp(getenv('ECHOVISION_NO_PLOTS'), '1');
do_search = ~strcmp(getenv('ECHOVISION_STEP3'), 'tools');
FAM = layouts.catalog();
S = measures.settings(p);  V = S.V;  mm = 1e-3;  nf = numel(FAM.names);
chk = cell(0, 6);                                    % part, check, value, limit, unit, pass
EX = examples(FAM, p);                               % one example layout per family
t_start = tic;

%% 1. Coordinates (3A)
T = cell2table({ ...
    'origin', 'array centre, in the Y-Z plane of the board'; ...
    '+X', 'forward, out of the front face'; '+Y', 'right, seen from behind looking forward'; '+Z', 'up'; ...
    'a', 'horizontal angle, positive toward +Y'; 'e', 'vertical angle, positive toward +Z'; ...
    'u', '(cos e cos a, cos e sin a, sin e)'; 's', 'direction cosines (u_y, u_z) = (cos e sin a, sin e)'; ...
    'r_m', '(0, y_m, z_m): sound port of microphone m'; ...
    'phi_m', 'rotation about +X from +Y toward +Z: direction of the long end (VDD end) of the cell'; ...
    'tau_m', 'arrival delay of a distant source: -r_m . u / c'}, ...
    'VariableNames', {'quantity', 'definition'});
writetable(T, fullfile(out, 'step3_coordinates.csv'));
if make_png
    fig = plots.new_figure(1600, 430);  tiledlayout(1, 4, 'TileSpacing', 'compact');
    nexttile; hold on; axis equal; box on; grid on;
    h = p.req.board_max / 2;  plots.rect([-h h -h h], 'k', '-');
    plots.circle([0 0], p.rule.hole_d / 2, 'k', '-');
    plots.arrow([0 0], [70 0], 'k');  plots.arrow([0 0], [0 70], 'k');
    text(72, -6, '+Y'); text(-12, 74, '+Z'); text(-8, -8, '+X (into page)', 'HorizontalAlignment', 'right');
    xlim([-110 110]); ylim([-110 110]); xlabel('Y (mm)'); ylabel('Z (mm)');
    title('Board seen from behind, looking forward');
    nexttile; hold on; axis equal; box on; grid on;
    plots.arrow([0 0], [0 1], 'k'); plots.arrow([0 0], [1 0], 'k');
    plots.arrow([0 0], [sind(30) cosd(30)], 'b');
    t = linspace(0, deg2rad(30), 30); plot(0.35 * sin(t), 0.35 * cos(t), 'b-');
    text(0.05, 1.05, '+X forward'); text(1.02, -0.06, '+Y'); text(0.12, 0.42, 'a > 0', 'Color', 'b');
    plot([-0.2 0.2], [0 0], 'k-', 'LineWidth', 3); xlim([-0.4 1.3]); ylim([-0.2 1.2]);
    set(gca, 'XTick', [], 'YTick', []); title('Seen from above: horizontal angle a');
    nexttile; hold on; axis equal; box on; grid on;
    plots.arrow([0 0], [1 0], 'k'); plots.arrow([0 0], [0 1], 'k');
    plots.arrow([0 0], [cosd(25) sind(25)], 'b');
    t = linspace(0, deg2rad(25), 30); plot(0.35 * cos(t), 0.35 * sin(t), 'b-');
    text(1.02, -0.06, '+X forward'); text(0.05, 1.05, '+Z'); text(0.4, 0.1, 'e > 0', 'Color', 'b');
    plot([0 0], [-0.2 0.2], 'k-', 'LineWidth', 3); xlim([-0.4 1.3]); ylim([-0.2 1.2]);
    set(gca, 'XTick', [], 'YTick', []); title('Seen from the side: vertical angle e');
    nexttile; hold on; axis equal; box on; grid on;
    Lc.pos = [0 0];  Lc.rot = deg2rad(30);  plots.cells(Lc, p);
    plot([0 4.5], [0 0], 'r:');  plots.arrow([0 0], 4.5 * [cosd(30) sind(30)], 'r');
    t = linspace(0, deg2rad(30), 30);  plot(3 * cos(t), 3 * sin(t), 'r-');
    text(3.3, 0.8, '\phi', 'Color', 'r');  text(4.2, 2.6, 'long end', 'Color', 'r', 'FontSize', 8);
    xlim([-4 7]); ylim([-5.5 5.5]); xlabel('Y (mm)'); ylabel('Z (mm)');
    title('Microphone rotation \phi (from +Y)');
    plots.save_figure(fig, out, 'step3_coordinates');
end

%% 2. Viewing area and result conventions (3H)
writetable(table(V.edge_a, V.edge_e, V.edge_s(:, 1), V.edge_s(:, 2), ...
    'VariableNames', {'a_deg', 'e_deg', 's_y', 's_z'}), fullfile(out, 'step3_view.csv'));
writetable(table(V.pos_name, V.pos_a, V.pos_e, 'VariableNames', {'position', 'a_deg', 'e_deg'}), ...
    fullfile(out, 'step3_positions.csv'));
fs = p.conv.f_std;
conv = {'view, horizontal', sprintf('+-%.2f deg (largest |a| of the image, at its corners)', V.a_max); ...
        'view, vertical', sprintf('+-%.2f deg (largest |e| of the image, at its top and bottom centre)', V.e_max); ...
        'lens fit', sprintf('theta = %.4g rho + %.4g rho^3 + %.4g rho^5 (rho in m, theta in rad)', V.k); ...
        'implied focal length at the centre', sprintf('%.3f mm (lens data 2.78 mm +-5%%)', 1e3 * V.f_paraxial); ...
        'standard positions', 'image centre, 4 edge midpoints, 4 corners (step3_positions.csv)'; ...
        'standard frequencies, passive, 20 kHz option', khz(fs{1, 1}); ...
        'standard frequencies, active, 20 kHz option', khz(fs{1, 2}); ...
        'standard frequencies, passive, 15 kHz option', khz(fs{2, 1}); ...
        'standard frequencies, active, 15 kHz option', khz(fs{2, 2}); ...
        'scan grid (measurement)', sprintf('a, e from -90 to 90 deg, step %g deg', p.method.scan_step); ...
        'display grid', sprintf('step %g deg over the view rectangle', p.conv.display_step); ...
        'ideal map scale', sprintf('%g to %g dB re the main peak', p.conv.ideal_db); ...
        'verification map scale', sprintf('%g to %g dB re P_ref', p.conv.verif_db); ...
        'echo map scale', sprintf('%g to %g dB re the main peak', p.conv.echo_db); ...
        'power reference P_ref', 'mean-square received power of 1 (one source of unit level at a microphone gives 0 dB)'};
writetable(cell2table(conv, 'VariableNames', {'item', 'value'}), fullfile(out, 'step3_conventions.csv'));
if make_png
    fig = plots.new_figure(1150, 430);  tiledlayout(1, 2, 'TileSpacing', 'compact');
    nexttile; hold on; axis equal; box on; grid on;
    hv = plot([V.edge_a; V.edge_a(1)], [V.edge_e; V.edge_e(1)], 'k-', 'LineWidth', 1.5);
    hr = plot(V.a_max * [-1 1 1 -1 -1], V.e_max * [-1 -1 1 1 -1], '--', 'Color', [0.6 0.6 0.6]);
    hp = plot(V.pos_a, V.pos_e, 'bo', 'MarkerFaceColor', 'b');
    for i = 1:9, text(V.pos_a(i), V.pos_e(i) + 2.2, V.pos_name{i}, 'HorizontalAlignment', 'center', 'FontSize', 8); end
    xlim([-50 50]); ylim([-30 30]); xlabel('Horizontal angle (deg)'); ylabel('Vertical angle (deg)');
    legend([hv hr hp], {'image edge', 'map area', 'test positions'}, 'Location', 'southoutside', ...
        'Orientation', 'horizontal');
    title('Viewing area of the 1280 x 720 image and the 9 test positions');
    nexttile; hold on; box on; grid on;
    r = linspace(0, hypot(p.cam.sensor_full(1), p.cam.sensor_full(2)) / 2, 200);
    plot(1e3 * r, rad2deg(V.k(1) * r + V.k(2) * r.^3 + V.k(3) * r.^5), 'k-', 'LineWidth', 1.5);
    plot(1e3 * r, rad2deg(atan(r / p.cam.f_lens)), 'k:');       % no distortion: angle = atan(distance / f)
    w = p.cam.sensor_full / 2;  rho = [w(2) w(1) hypot(w(1), w(2))];
    plot(1e3 * rho, p.cam.fov_full([3 2 1]) / 2, 'ro', 'MarkerFaceColor', 'r');
    h7 = p.cam.sensor_720p / 2;
    xline(1e3 * [h7(2) h7(1) hypot(h7(1), h7(2))], '--', {'image top', 'image side', 'image corner'}, 'Color', [0.5 0.5 0.5]);
    xlabel('Distance from the image centre on the sensor (mm)'); ylabel('Angle from the lens axis (deg)');
    legend({'fit through the lens data', 'lens without distortion', 'lens data: vertical, horizontal, diagonal'}, ...
        'Location', 'southeast');
    title('Lens SJ2718-650: angle against distance on the sensor');
    plots.save_figure(fig, out, 'step3_view');
end

%% 3. Layout families (3B)
rots = FAM.rots;
famT = cell(0, 5);  Lfam = cell(nf, 1);
for f = 1:nf
    F = layouts.define(EX(f).name, EX(f).n_int, p);
    L = layouts.make(F, EX(f).x, EX(f).rot);  R = rules.check(L, p, p.req.pattern_min);
    assert(R.pass, '%s example does not pass the rules', EX(f).name);
    Lfam{f} = L;
    famT(end + 1, :) = {EX(f).name, EX(f).n_int, EX(f).rot, strjoin(compose('%.4g', EX(f).x), ' '), R.Q}; %#ok<SAGROW>
end
writetable(cell2table(famT, 'VariableNames', {'family', 'integer', 'rotation', 'parameters_SI', 'pattern_Q'}), ...
    fullfile(out, 'step3_families.csv'));
if make_png
    fig = plots.new_figure(1300, 900);  tiledlayout(2, 3, 'TileSpacing', 'compact');
    for f = 1:nf
        nexttile; plots.board(p); plots.cells(Lfam{f}, p);
        title([FAM.labels(f), pattern_label(Lfam{f}), {visible(famT{f, 5})}], 'FontSize', 9);
    end
    sgtitle({'Example layout of every family, radial rotation', ratio_note}, 'FontSize', 10);
    plots.save_figure(fig, out, 'step3_families');
end

% Family check: every parameter set in range gives 64 distinct positions
% with the declared symmetry (Halton sets at every integer value, the three
% rotations in turn).
n_sets = 200;
for f = 1:nf
    worst_sym = 0;  n_bad = 0;  n_all = 0;
    for ni = FAM.int_all{f}
        F = layouts.define(FAM.names{f}, ni, p);  Z = search.halton(n_sets, numel(F.lo));
        for i = 1:n_sets
            L = layouts.make(F, layouts.decode(F, Z(i, :)), rots{mod(i - 1, 3) + 1});
            D = hypot(L.pos(:, 1) - L.pos(:, 1)', L.pos(:, 2) - L.pos(:, 2)');
            D(logical(eye(size(D)))) = inf;  dmin = min(D(:));
            es = layouts.symmetry(L);  n_all = n_all + 1;
            n_bad = n_bad + (size(L.pos, 1) ~= p.req.n_mics || dmin <= 0 || es > 1e-9);
            worst_sym = max(worst_sym, es);
        end
    end
    chk = add(chk, '3B', sprintf('%s: %d Halton sets give 64 distinct positions with the declared symmetry', ...
        FAM.names{f}, n_all), n_bad, 0, 'sets failing', n_bad == 0);
    chk = add(chk, '3B', sprintf('%s: largest symmetry error', FAM.names{f}), worst_sym, 1e-9, 'm', worst_sym <= 1e-9);
end

%% 4. Pattern measure (3B, Step 1 F5)
% The designed pattern sets: the family example first, then its steps
% toward crowding. Every layout passes every Step 2 rule (radial rotation).
PS = pattern_sets();  patT = cell(0, 6);  Lpat = cell(size(PS));
for f = 1:nf
    for k = 1:size(PS, 2)
        e = PS{f, k};  F = layouts.define(e{1}, e{2}, p);
        L = layouts.make(F, e{3}, 'radial');  R = rules.check(L, p, p.req.pattern_min);
        assert(R.pass_overlap && R.pass_hole && R.pass_edge && R.pass_screw, ...
            '%s pattern layout %d does not pass the rules', e{1}, k);
        Lpat{f, k} = L;
        patT(end + 1, :) = {e{1}, e{2}, k, strjoin(compose('%.4g', e{3}), ' '), R.Q, R.Q >= p.req.pattern_min}; %#ok<SAGROW>
    end
end
writetable(cell2table(patT, 'VariableNames', {'family', 'integer', 'panel', 'parameters_SI', 'pattern_Q', ...
    'passes_F5'}), fullfile(out, 'step3_pattern.csv'));
if make_png
    fig = plots.new_figure(2000, 2100);  tiledlayout(nf, size(PS, 2), 'TileSpacing', 'compact');
    for f = 1:nf
        for k = 1:size(PS, 2)
            L = Lpat{f, k};  [Q, q] = rules.pattern(L);
            nexttile; plots.board(p); plots.cells(L, p, q);
            if Q >= p.req.pattern_min, c = 'k'; else, c = [0.85 0.33 0.10]; end
            lab = FAM.labels{f};  if k == 1, lab = [lab ' (example)']; end
            title([{lab}, pattern_label(L), {visible(Q)}], 'Color', c, 'FontSize', 8);
        end
    end
    sgtitle({'Designed layouts for the pattern rule, radial rotation, all meeting the placement rules', ...
        sprintf(['Orange microphone: not part of a visible pattern. Orange title: pattern visible for ' ...
        'fewer than %.0f %% of microphones (fails).'], 100 * p.req.pattern_min), ratio_note}, 'FontSize', 10);
    plots.save_figure(fig, out, 'step3_pattern');
end
% Pattern check: clear examples pass, clear counter-examples fail. The
% counter-example moves every microphone of the example by half the typical
% spacing, in a direction from the Halton sequence (not the golden angle,
% which would only shift the sunflower along its own spirals).
for f = 1:nf
    L = Lfam{f};  Q1 = rules.pattern(L);
    D = hypot(L.pos(:, 1) - L.pos(:, 1)', L.pos(:, 2) - L.pos(:, 2)');  D(logical(eye(size(D)))) = inf;
    th = 2 * pi * search.halton(size(L.pos, 1), 1);
    Lj = L;  Lj.pos = L.pos + 0.5 * median(min(D)) * [cos(th), sin(th)];
    Q2 = rules.pattern(Lj);
    chk = add(chk, '3B', sprintf('%s: pattern measure of the clear example passes', FAM.names{f}), ...
        Q1, p.req.pattern_min, 'share', Q1 >= p.req.pattern_min);
    chk = add(chk, '3B', sprintf('%s: pattern measure of the disordered counter-example fails', FAM.names{f}), ...
        Q2, p.req.pattern_min, 'share', Q2 < p.req.pattern_min);
end

%% 5. Array model checks (3C), on the example of every family
c = p.c;  fs_sim = p.chain.fs;  sv = S.grid_s(S.in_view, :);
for f = 1:nf
    L = Lfam{f};  pos = L.pos;  nm = FAM.names{f};
    % Pair delay against a hand calculation.
    a0 = 30;  e0 = 10;  d = pos(2, :) - pos(1, :);
    hand = -(d(1) * cosd(e0) * sind(a0) + d(2) * sind(e0)) / c;
    tau = acoustics.delay_far(pos(1:2, :), geom.direction(a0, e0), c);  err = abs((tau(2) - tau(1)) - hand);
    chk = add(chk, '3C', sprintf('%s: pair delay equals the hand calculation', nm), err, 1e-15, 's', err <= 1e-15);
    % Near source 0.5 m straight ahead: extra path sqrt(0.5^2 + y^2 + z^2) - 0.5.
    hand = (sqrt(0.25 + sum(pos.^2, 2)) - 0.5) / c;
    err = max(abs(acoustics.delay_near(pos, [0.5 0 0], c) - hand));
    chk = add(chk, '3C', sprintf('%s: near-source delay equals the hand calculation', nm), err, 1e-15, 's', err <= 1e-15);
    % Simulated beamformed narrowband response equals A(v).
    f0 = 5e3;  s0 = geom.dircos(15, 5);  n = round(fs_sim * 0.01);
    x = acoustics.simulate(sin(2 * pi * f0 * (0:n - 1)' / fs_sim), fs_sim, acoustics.delay_far(pos, geom.unit(s0), c));
    P = acoustics.beamform(x, fs_sim, acoustics.delay_far(pos, geom.unit(sv), c));
    A = acoustics.response(pos, f0, s0, sv, c);
    err = max(abs(P / max(P) - A));
    chk = add(chk, '3C', sprintf('%s: beamformed response equals A(v)', nm), err, 1e-9, 'relative', err <= 1e-9);
    % Band: with a 15 kHz tone added, the 2-10 kHz band gives the 5 kHz map alone.
    x2 = x + acoustics.simulate(sin(2 * pi * 15e3 * (0:n - 1)' / fs_sim), fs_sim, acoustics.delay_far(pos, geom.unit(s0), c));
    P2 = acoustics.beamform(x2, fs_sim, acoustics.delay_far(pos, geom.unit(sv), c), [2e3 10e3]);
    err = max(abs(P2 - P)) / max(P);
    chk = add(chk, '3C', sprintf('%s: beamformed band leaves out the tone outside it', nm), err, 1e-9, 'relative', err <= 1e-9);
    % Several signals in one call give the same maps as one at a time.
    P3 = acoustics.beamform(cat(3, x, x2), fs_sim, acoustics.delay_far(pos, geom.unit(sv), c), [2e3 10e3]);
    err = max(abs(P3 - [P, P2]), [], 'all') / max(P);
    chk = add(chk, '3C', sprintf('%s: maps made together equal maps made one at a time', nm), err, 1e-12, 'relative', err <= 1e-12);
    % B(k) equals A(v): the response on the k grid at k = f(u - v)/c.
    ky = (-40:0.5:40);  kz = (-20:0.5:20);  B = acoustics.response_kgrid(pos, ky, kz);
    f0 = 12e3;  s0 = [0.3 0.1];  [KY, KZ] = meshgrid(ky, kz);
    sv7 = s0 - [KY(:), KZ(:)] * c / f0;
    err = max(abs(B(:) - acoustics.response(pos, f0, s0, sv7, c)));
    chk = add(chk, '3C', sprintf('%s: B(k) equals A(v) on its grid', nm), err, 1e-12, 'relative', err <= 1e-12);
    % Fast unwanted peak (from B, used by the score check) equals the full
    % measure, over frequencies and directions.
    rb = measures.mainlobe(pos, S);  err = 0;
    for f0 = p.conv.f_std{1, 1}([1 5 end])                  % 2, 7.46 and 20 kHz
        for s0 = [0 0; V.pos_s(6, :); 0.6 -0.5]'
            m = measures.ideal(@(s) acoustics.response(pos, f0, s0', s, c), s0', S);
            u7 = measures.unwanted(pos, f0, s0', rb, S);
            if isnan(m.unwanted) && isnan(u7), continue; end
            err = max(err, abs(m.unwanted - u7));
        end
    end
    chk = add(chk, '3C', sprintf('%s: fast unwanted peak equals the full measure', nm), err, 0.05, 'dB', err <= 0.05);
end
% Model figure: one layout, beamformed response, A(v), fast method and their difference.
L = Lfam{6};  pos = L.pos;  f0 = 10e3;  s0 = geom.dircos(15, 5);
[Ad, Ed] = geom.display_grid(V, p);
sd = geom.dircos(Ad(:), Ed(:));  n = round(fs_sim * 0.01);
x = acoustics.simulate(sin(2 * pi * f0 * (0:n - 1)' / fs_sim), fs_sim, acoustics.delay_far(pos, geom.unit(s0), c));
Pb = acoustics.beamform(x, fs_sim, acoustics.delay_far(pos, geom.unit(sd), c)) / 0.5;   % unit tone: power 0.5 at the source
Pa = acoustics.response(pos, f0, s0, sd, c);
Pf = acoustics.response_k(pos, (f0 / c) * (s0 - sd));
dif = max(abs([Pb - Pa, Pf - Pa]), [], 2);
writetable(table(Ad(:), Ed(:), 10 * log10(Pb), 10 * log10(Pa), 10 * log10(Pf), dif, 'VariableNames', ...
    {'a_deg', 'e_deg', 'beamformed_dB', 'A_dB', 'fast_dB', 'max_abs_difference'}), fullfile(out, 'step3_model.csv'));
if make_png
    fig = plots.new_figure(1650, 440);  tiledlayout(1, 4, 'TileSpacing', 'compact');
    maps = {Pb, Pa, Pf};  ttl = {'Simulated signals, delay-and-sum', 'Exact formula', 'Fast formula (used by the search)'};
    for i = 1:3
        nexttile; plots.ideal_map(Ad, Ed, 10 * log10(reshape(maps{i}, size(Ad))), p, V);
        plot(15, 5, 'kx', 'MarkerSize', 10, 'LineWidth', 2);  title(ttl{i});
    end
    nexttile; imagesc(Ad(1, :), Ed(:, 1), log10(max(reshape(dif, size(Ad)), 1e-18))); axis xy equal tight;
    cb = colorbar;  cb.Label.String = 'log_{10} of the difference';
    title('Largest difference (source level 1)'); xlabel('Horizontal angle (deg)'); ylabel('Vertical angle (deg)');
    sgtitle(sprintf('Three ways to compute one map: sunflower example, %g kHz, source at 15 deg horizontal, 5 deg vertical', ...
        f0 / 1e3));
    plots.save_figure(fig, out, 'step3_model');
end

% Echo tools (3C): a flat 3 ms chirp over the 20 kHz active band, ideal
% microphones, equal echo levels, and a 30 ms record from the chirp start,
% longer than the latest echo of A2 (26.4 ms at 4 m, Step 2 2F). A cell's
% distance is measured from the array centre.
band_a = p.req.active_band(1, :);  T_c = p.act.chirp_t;  n_e = round(0.03 * fs_sim);
tc = (0:round(T_c * fs_sim) - 1)' / fs_sim;
chirp = sin(2 * pi * (band_a(1) * tc + diff(band_a) / (2 * T_c) * tc.^2));
sig = [chirp; zeros(n_e - numel(chirp), 1)];
% Correlation: one microphone, the chirp delayed by d0 (between samples).
d0 = 10.0123e-3;  xc = acoustics.simulate(sig, fs_sim, d0);
td = d0 + (-0.5e-3:0.1e-6:0.5e-3);  pc = acoustics.echo_map(xc, fs_sim, chirp, td, band_a);
err = abs(acoustics.echo_map(xc, fs_sim, chirp, d0, band_a) - 1);
chk = add(chk, '3C', 'chirp delayed 10.0123 ms: correlation exactly 1 at its delay', err, 1e-12, '', err <= 1e-12);
[~, i] = max(pc);  err = abs(td(i) - d0);
chk = add(chk, '3C', 'chirp delayed 10.0123 ms: correlation highest at its delay', err, 0.1e-6, 's', err <= 0.1e-6);
w_c = measures.width1d(td * c / 2, pc, d0 * c / 2);      % range width of this chirp (figure)
x8 = xc + acoustics.simulate(sin(2 * pi * 8e3 * (0:n_e - 1)' / fs_sim), fs_sim, 0);
err = max(abs(acoustics.echo_map(x8, fs_sim, chirp, td, band_a) - pc));
chk = add(chk, '3C', 'correlation leaves out an 8 kHz tone outside the band', err, 1e-12, '', err <= 1e-12);
% Echo map: a point reflector at (12.3, -7.2) deg and 1.7342 m, between the
% profile's points, for every family.
r0 = 1.7342;  s0 = geom.dircos(12.3, -7.2);  u0 = geom.unit(s0);  q0 = r0 * u0;
r1 = p.req.dist_a(1):p.method.dist_step:p.req.dist_a_ext;     % range profile, 0.8-4 m
r2 = p.req.dist_a(1):p.method.dist_step / 2:p.req.dist_a_ext; % halved step (settings table)
d_conv = 0;
for f = 1:nf
    pos = Lfam{f}.pos;  nm = FAM.names{f};
    hand = (sqrt(1.5^2 + p.tx.pos(3)^2) + sqrt(1.5^2 + sum(pos.^2, 2))) / c;   % reflector 1.5 m straight ahead
    err = max(abs(acoustics.delay_echo(pos, p.tx.pos, [1.5 0 0], c) - hand));
    chk = add(chk, '3C', sprintf('%s: echo time equals the hand calculation', nm), err, 1e-15, 's', err <= 1e-15);
    tq = acoustics.delay_echo(pos, p.tx.pos, q0, c);  x = acoustics.simulate(sig, fs_sim, tq);
    err = abs(acoustics.echo_map(x, fs_sim, chirp, tq, band_a) - 1);
    chk = add(chk, '3C', sprintf('%s: echo map exactly 1 at the reflector', nm), err, 1e-12, '', err <= 1e-12);
    G = acoustics.echo_map(x, fs_sim, chirp, acoustics.delay_echo(pos, p.tx.pos, r0 * geom.unit(S.grid_s), c), band_a);
    m = measures.ideal(measures.map_resp(reshape(G, S.grid_n), S), s0, S);
    chk = add(chk, '3C', sprintf('%s: angle map at the reflector distance peaks at its direction', nm), ...
        m.error, 0.05, 'deg', m.error <= 0.05);
    x2 = x + acoustics.simulate(sin(2 * pi * 8e3 * (0:n_e - 1)' / fs_sim), fs_sim, tq);
    P2 = acoustics.echo_map(cat(3, x, x2), fs_sim, chirp, acoustics.delay_echo(pos, p.tx.pos, r1' * u0, c), band_a);
    e1 = abs(measures.peak1d(r1, P2(:, 1), r0) - r0);
    chk = add(chk, '3C', sprintf('%s: distance profile peaks at the reflector distance', nm), ...
        1e3 * e1, 0.5, 'mm', e1 <= 0.5e-3);
    P1 = acoustics.echo_map(x, fs_sim, chirp, acoustics.delay_echo(pos, p.tx.pos, r1' * u0, c), band_a);
    P8 = acoustics.echo_map(x2, fs_sim, chirp, acoustics.delay_echo(pos, p.tx.pos, r1' * u0, c), band_a);
    err = max(abs(P2 - [P1, P8]), [], 'all');
    chk = add(chk, '3C', sprintf('%s: echo maps made together equal maps made one at a time', nm), err, 1e-12, '', err <= 1e-12);
    % Distance step (settings table): range width with the step halved. The
    % peak read on the profile is within half a step by construction.
    Ph = acoustics.echo_map(x, fs_sim, chirp, acoustics.delay_echo(pos, p.tx.pos, r2' * u0, c), band_a);
    d_conv = max(d_conv, abs(measures.width1d(r1, P1, r0) - measures.width1d(r2, Ph, r0)));
end
% Speed of sound in the room (3C): against Cramer (1993), J. Acoust. Soc. Am.
% 93(5), 2510-2516, at 101.325 kPa and 400 ppm CO2, at the room's slowest and
% fastest corners. The ideal-gas model leaves out the argon of dry air.
c_ref = [342.41 347.64];                                % Cramer (1993) at (18 C, 20 %) and (25 C, 80 %)
err = max(abs(acoustics.sound_speed(p.req.temp, p.req.rh) - c_ref));
chk = add(chk, '3C', 'speed of sound at the room''s corners equals Cramer (1993)', err, 0.2, 'm/s', err <= 0.2);
% Echo figure: rings example.
pos = Lfam{3}.pos;  tq = acoustics.delay_echo(pos, p.tx.pos, q0, c);  x = acoustics.simulate(sig, fs_sim, tq);
Pr = acoustics.echo_map(x, fs_sim, chirp, acoustics.delay_echo(pos, p.tx.pos, r1' * u0, c), band_a);
writetable(table(r1', 10 * log10(Pr), 'VariableNames', {'distance_m', 'echo_dB'}), fullfile(out, 'step3_echo.csv'));
if make_png
    db = @(P) 10 * log10(max(P, 1e-12));
    fig = plots.new_figure(1800, 430);  tl = tiledlayout(1, 4, 'TileSpacing', 'compact');
    nexttile;  plot(100 * (td - d0) * c / 2, db(pc), 'k');  grid on;  hold on;  yline(-3, '--', 'Color', 'r', 'LineWidth', 1);
    xlim([-8 8]);  ylim([-40 3]);  xlabel('Distance from the true value (cm)');  ylabel('Correlation (dB)');
    title(sprintf('Correlation, one microphone: range width %.2f cm', 100 * w_c));
    nexttile;  Ga = acoustics.echo_map(x, fs_sim, chirp, acoustics.delay_echo(pos, p.tx.pos, r0 * geom.unit(sd), c), band_a);
    plots.verif_map(Ad, Ed, db(reshape(Ga, size(Ad))), p, V, [12.3 -7.2]);  clim(p.conv.echo_db);
    title(sprintf('Angle map at %.4f m', r0));
    nexttile;  ah = -V.a_max:0.25:V.a_max;  rh = r0 - 0.15:p.method.dist_step:r0 + 0.15;
    [AH, RH] = meshgrid(ah, rh);  qh = RH(:) .* geom.direction(AH(:), -7.2 * ones(numel(AH), 1));
    Gh = acoustics.echo_map(x, fs_sim, chirp, acoustics.delay_echo(pos, p.tx.pos, qh, c), band_a);
    imagesc(ah, rh, db(reshape(Gh, size(AH))));  axis xy;  clim(p.conv.echo_db);  hold on;
    plot(12.3, r0, 'wx', 'MarkerSize', 8, 'LineWidth', 1.5);
    xlabel('Horizontal angle (deg)');  ylabel('Distance (m)');  title('Horizontal angle against distance, at -7.2 deg');
    cb = colorbar;  cb.Label.String = 'Echo (dB; 0 dB = main peak, the echo of level 1)';
    nexttile;  plot(r1, db(Pr), 'k');  grid on;  hold on;  xline(r0, '--', 'Color', 'r', 'LineWidth', 1);
    xlim(r0 + [-0.15 0.15]);  ylim([-40 3]);  xlabel('Distance (m)');  ylabel('Echo (dB)');
    title(sprintf('Distance profile along the reflector direction (%.0f mm step)', 1e3 * p.method.dist_step));
    title(tl, ['Echo tools: rings example, flat 14-20 kHz chirp of 3 ms, point reflector at 12.3 deg horizontal, ' ...
        '-7.2 deg vertical, 1.7342 m. x: the reflector. Red dashed: -3 dB (left), true distance (right).'], 'FontSize', 10);
    plots.save_figure(fig, out, 'step3_echo');
end

% Scan grid (3D): a map read from the scan grid gives the main peak, widths
% and unwanted peak of its exact response; and the exact response measured
% on the halved grid (settings table). Source between grid points.
p2 = p;  p2.method.scan_step = p.method.scan_step / 2;  S2 = measures.settings(p2);
s0 = geom.dircos(12.3, -7.2);  gridT = cell(0, 15);  tol_g = [0.05 0.05 0.05];   % deg, deg, dB
for f = 1:nf
    pos = Lfam{f}.pos;
    for f0 = [5e3 20e3]
        resp = @(s) acoustics.response(pos, f0, s0, s, c);
        me = measures.ideal(resp, s0, S);                          % exact response on the grid
        mg = measures.ideal(measures.map_resp(me.map, S), s0, S);     % map read from the grid
        mh = measures.ideal(resp, s0, S2);                         % exact response, halved grid
        d = [mg.error, max(abs([mg.width_h - me.width_h, mg.width_v - me.width_v])), ...
             abs(mg.unwanted - me.unwanted)];
        nm = sprintf('%s, %g kHz', FAM.names{f}, f0 / 1e3);
        chk = add(chk, '3D', sprintf('%s: map read from the scan grid: main peak at the true direction', nm), ...
            d(1), tol_g(1), 'deg', d(1) <= tol_g(1));
        chk = add(chk, '3D', sprintf('%s: map read from the scan grid: widths of the exact response', nm), ...
            d(2), tol_g(2), 'deg', d(2) <= tol_g(2));
        chk = add(chk, '3D', sprintf('%s: map read from the scan grid: unwanted peak of the exact response', nm), ...
            d(3), tol_g(3), 'dB', d(3) <= tol_g(3));
        gridT(end + 1, :) = {FAM.names{f}, f0, me.error, me.width_h, me.width_v, me.unwanted, ...
            mg.error, mg.width_h, mg.width_v, mg.unwanted, mh.error, mh.width_h, mh.width_v, mh.unwanted, ...
            hypot(me.peak_a - mh.peak_a, me.peak_e - mh.peak_e)}; %#ok<SAGROW>
    end
end
writetable(cell2table(gridT, 'VariableNames', {'family', 'f_Hz', 'error_deg', 'width_h_deg', 'width_v_deg', ...
    'unwanted_dB', 'map_error_deg', 'map_width_h_deg', 'map_width_v_deg', 'map_unwanted_dB', ...
    'half_error_deg', 'half_width_h_deg', 'half_width_v_deg', 'half_unwanted_dB', 'half_peak_move_deg'}), ...
    fullfile(out, 'step3_grid.csv'));

%% 6. Measure checks on the uniform line (3D)
lineT = cell(0, 6);  N = 8;  f0 = 10e3;  lam = c / f0;  a0 = 10;  s0 = geom.dircos(a0, 0);
exact = @(d, sa) abs(sinc_n(N, 2 * pi * f0 * d * (sind(a0) - sa) / c)).^2;
for d = [0.44 1.5] * lam
    pos = [((0:N - 1)' - (N - 1) / 2) * d, zeros(N, 1)];
    m = measures.ideal(@(s) acoustics.response(pos, f0, s0, s, c), s0, S);
    % Exact width: |sin(N psi/2) / (N sin(psi/2))|^2 = 1/2.
    ph = fzero(@(x) sinc_n(N, x)^2 - 0.5, [1e-6, 2 * pi / N]);
    w_exact = asind(sind(a0) + ph * c / (2 * pi * f0 * d)) - asind(sind(a0) - ph * c / (2 * pi * f0 * d));
    % Exact strongest unwanted peak in the view: the response depends only on
    % s_y, so it is the largest value over the s_y range of the view outside
    % the first nulls (psi = +-2 pi / N).
    sy = linspace(min(V.edge_s(:, 1)), max(V.edge_s(:, 1)), 200001);
    psi = 2 * pi * f0 * d * (sind(a0) - sy) / c;  y = exact(d, sy);
    o = abs(psi) > 2 * pi / N;  u_exact = 10 * log10(max(y(o)));
    chk = add(chk, '3D', sprintf('uniform line d = %.2f lambda: width equals the exact value', d / lam), ...
        abs(m.width_h - w_exact), 0.01, 'deg', abs(m.width_h - w_exact) <= 0.01);
    tol_u = 0.1;
    chk = add(chk, '3D', sprintf('uniform line d = %.2f lambda: strongest unwanted peak equals the exact value', d / lam), ...
        abs(m.unwanted - u_exact), tol_u, 'dB', abs(m.unwanted - u_exact) <= tol_u);
    if d > lam
        % Repeated peaks lie along s_y = sin a0 - m lambda / d (a ridge across
        % the map, because the line response depends only on s_y).
        mr = [-2 -1 1 2];  sa = sind(a0) - mr * lam / d;  sa = sa(abs(sa) < 1);
        su = cosd(m.unwanted_e) * sind(m.unwanted_a);  [~, j] = min(abs(sa - su));
        tol_s = sind(S.step);
        chk = add(chk, '3D', 'uniform line d = 1.50 lambda: repeated peak reported at 0 dB', ...
            m.unwanted, -0.1, 'dB', m.unwanted >= -0.1);
        chk = add(chk, '3D', 'uniform line d = 1.50 lambda: repeated peak on its exact ridge', ...
            abs(su - sa(j)), tol_s, 's_y', abs(su - sa(j)) <= tol_s);
    end
    lineT(end + 1, :) = {d / lam, w_exact, m.width_h, u_exact, m.unwanted, m.unwanted_a}; %#ok<SAGROW>
    if d < lam, mline = m; dline = d; end
end
writetable(cell2table(lineT, 'VariableNames', {'d_over_lambda', 'width_exact_deg', 'width_measured_deg', ...
    'unwanted_exact_dB', 'unwanted_measured_dB', 'unwanted_a_deg'}), fullfile(out, 'step3_line.csv'));
% A map with no distinct minimum is reported as such.
mc = measures.ideal(@(s) ones(size(s, 1), 1), [0 0], S);
chk = add(chk, '3D', 'map without a distinct minimum: no unwanted peak is invented', ...
    double(isnan(mc.unwanted)), 1, 'reported none', isnan(mc.unwanted) && mc.no_min == S.ray_n);
% Verification measures on profiles with known answers.
xg = (-60:0.05:60)';  g = @(x0, w) exp(-(xg - x0).^2 / (2 * w^2));
yd = 10 * log10(g(-15, 6) + g(15, 6));
dip_exact = 10 * log10(max(g(-15, 6) + g(15, 6))) - 10 * log10(2 * exp(-15^2 / (2 * 6^2)));
dd = measures.dip(xg, yd, -15, 15);
chk = add(chk, '3D', 'two-source dip equals the exact value', abs(dd - dip_exact), 0.01, 'dB', abs(dd - dip_exact) <= 0.01);
dd = measures.dip(xg, 10 * log10(g(-15, 20) + g(15, 20)), -15, 15);
chk = add(chk, '3D', 'two sources without a minimum: not separated', double(isnan(dd)), 1, 'reported', isnan(dd));
xr = (2.5:1e-4:3.5)';  W = 0.05;  yr = (sin(pi * (xr - 3.02) / W) ./ (pi * (xr - 3.02) / W)).^2;
yr(isnan(yr)) = 1;  wr = measures.width1d(xr, yr, 3);  wr_exact = 0.88589 * W;
chk = add(chk, '3D', 'range width equals the exact sinc^2 width', abs(wr - wr_exact), 1e-4, 'm', abs(wr - wr_exact) <= 1e-4);
xp = measures.peak1d(xr, yr, 3);
chk = add(chk, '3D', 'distance error equals the known offset', abs(abs(xp - 3) - 0.02), 1e-4, 'm', abs(abs(xp - 3) - 0.02) <= 1e-4);
sr = measures.side1d(xr, yr, 3, S.min_rise);  sr_exact = -13.2615;   % first side peak of sinc^2
chk = add(chk, '3D', 'side peak in distance equals the exact sinc^2 side peak', abs(sr - sr_exact), 0.01, 'dB', abs(sr - sr_exact) <= 0.01);
sr = measures.side1d(xg, g(0, 6), 0, S.min_rise);
chk = add(chk, '3D', 'profile without a minimum: no side peak is invented', double(isnan(sr)), 1, 'reported none', isnan(sr));
mapv = 0.01 * ones(50, 1);  fl = measures.noise_floor(mapv);  va = measures.variation(10 * log10(mapv));
chk = add(chk, '3D', 'noise floor of a constant map', abs(fl + 20), 1e-12, 'dB', abs(fl + 20) <= 1e-12);
chk = add(chk, '3D', 'variation of a constant map', va, 1e-12, 'dB', va <= 1e-12);
chk = add(chk, '3D', 'contrast and relative-power error by definition', ...
    abs(measures.contrast(-2, -20) - 18) + abs(measures.rel_power(-7, -6) + 1), 0, 'dB', ...
    measures.contrast(-2, -20) == 18 && measures.rel_power(-7, -6) == -1);
if make_png
    pos = [((0:N - 1)' - (N - 1) / 2) * dline, zeros(N, 1)];  ac = -90:0.05:90;
    yc = acoustics.response(pos, f0, s0, geom.dircos(ac, 0 * ac), c);
    fig = plots.new_figure(900, 420); hold on; box on; grid on;
    plot(ac, 10 * log10(exact(dline, sind(ac))), 'k-', 'LineWidth', 2.5);
    plot(ac, 10 * log10(yc), '--', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.5);
    xline([-V.a_max V.a_max], ':', 'view edge');
    % The line response depends only on s_y: show the peak at the angle of
    % the horizontal cut with the same s_y.
    plot(asind(cosd(mline.unwanted_e) * sind(mline.unwanted_a)), mline.unwanted, 'ko', 'MarkerSize', 9);
    yline(-3, ':', '-3 dB'); ylim([-40 2]); xlim([-90 90]);
    xlabel('Horizontal angle (deg)'); ylabel('Level relative to main peak (dB)');
    legend({'exact formula', 'array model', '', '', ...
        sprintf('strongest unwanted peak, %.2f dB', mline.unwanted)}, 'Location', 'southwest');
    title(sprintf('Line of %d microphones, %.2f wavelength apart, %g kHz, source at %g deg: width %.3f deg (exact %.3f deg)', ...
        N, dline / lam, f0 / 1e3, a0, lineT{1, 3}, lineT{1, 2}));
    plots.save_figure(fig, out, 'step3_line');
end

%% 7. Score (3E): the region form equals the worst over all conditions
for f = 1:nf
    pos = Lfam{f}.pos;  G = measures.kgrid(p, p.req.f_upper(1), S);
    [sc, kstar] = measures.score(pos, G);  rb = measures.mainlobe(pos, S);
    % Upper bound: no sampled condition exceeds the score.
    worst = -inf;
    [sy, sz] = meshgrid(-1:0.1:1);  src = [sy(:), sz(:)];  src = src(hypot(src(:, 1), src(:, 2)) <= 1, :);
    th = linspace(0, 2 * pi, 41)';  src = [src; cos(th(1:end-1)), sin(th(1:end-1))]; %#ok<AGROW>
    for f0 = p.conv.f_std{1, 1}
        for i = 1:size(src, 1)
            worst = max(worst, measures.unwanted(pos, f0, src(i, :), rb, S));
        end
    end
    chk = add(chk, '3E', sprintf('%s: no condition exceeds the score', FAM.names{f}), ...
        worst - sc, 0.05, 'dB', worst - sc <= 0.05);
    % Attained: the condition built from the score's k reaches it.
    sv = S.grid_s(S.in_view, :);  w = kstar * c / G.f_top;
    [~, j] = min(hypot(w(1) + sv(:, 1), w(2) + sv(:, 2)));  us = w + sv(j, :);
    if norm(us) > 1, us = us / norm(us); end
    m = measures.ideal(@(s) acoustics.response(pos, G.f_top, us, s, c), us, S);
    chk = add(chk, '3E', sprintf('%s: the score is reached by an actual condition', FAM.names{f}), ...
        sc - m.unwanted, 0.25, 'dB', sc - m.unwanted <= 0.25);
end

%% 8. Rule checker tests (3E)
[tests, chk] = checker_tests(p, chk);
writetable(cell2table(tests(:, [1 2 3 4]), 'VariableNames', {'test', 'rotation_deg', 'should_be_allowed', 'allowed_by_checker'}), ...
    fullfile(out, 'step3_checker.csv'));
if make_png
    nt = size(tests, 1);  nc = 8;  fig = plots.new_figure(1700, 230 * ceil(nt / nc) + 40);
    tl = tiledlayout(ceil(nt / nc), nc, 'TileSpacing', 'compact');
    for i = 1:nt
        nexttile; hold on; axis equal; box on;
        L = tests{i, 5};  plots.cells(L, p);  ko = tests{i, 6};  ko(p);
        ctr = mean(L.pos, 1);  xlim(1e3 * ctr(1) + [-9 9]); ylim(1e3 * ctr(2) + [-9 9]);
        set(gca, 'XTick', [], 'YTick', []);
        ok = tests{i, 3} == tests{i, 4};
        title({sprintf('%s, %d°', tests{i, 1}, tests{i, 2}), ...
            sprintf('1 µm %s: %s, %s', ternary(tests{i, 3}, 'clear', 'over'), ...
            ternary(tests{i, 4}, 'allowed', 'rejected'), ternary(ok, 'correct', 'WRONG'))}, ...
            'FontSize', 8, 'Color', ternary(ok, 'k', 'r'));
    end
    title(tl, ['Placement rules at their limits: each microphone outline is 1 µm clear of a limit ' ...
        '(must be allowed) or 1 µm over it (must be rejected). Dashed: lens hole, board edge or screw limit.'], ...
        'FontSize', 11);
    plots.save_figure(fig, out, 'step3_checker');
end

%% 9. Convergence of the method settings
conT = cell(0, 6);
probe = 1:nf;                                         % the example of every family
% Scan grid step: every measure of the exact response with the step halved
% (step3_grid.csv).
gm = cell2mat(gridT(:, 3:end));                 % 1-4 grid, 5-8 map, 9-12 halved grid, 13 peak move
h = S.step / 2;
conT(end + 1, :) = {'scan_step', S.step, h, max(gm(:, 13)), 'peak position change [deg]', 0.05};
conT(end + 1, :) = {'scan_step', S.step, h, ...
    max(abs([gm(:, 2) - gm(:, 10); gm(:, 3) - gm(:, 11)])), 'width change [deg]', 0.05};
conT(end + 1, :) = {'scan_step', S.step, h, max(abs(gm(:, 4) - gm(:, 12))), 'unwanted peak change [dB]', 0.05};
% k grid step: score with the step halved.
p2 = p;  p2.method.k_step = p.method.k_step / 2;  S2 = measures.settings(p2);
G1 = measures.kgrid(p, p.req.f_upper(1), S);  G2 = measures.kgrid(p2, p.req.f_upper(1), S2);
dk = 0;  for f = probe, dk = max(dk, abs(measures.score(Lfam{f}.pos, G1) - measures.score(Lfam{f}.pos, G2))); end
conT(end + 1, :) = {'k_step', p.method.k_step, p2.method.k_step, dk, 'score change [dB]', 0.05};
% Ray count and view outline points: score with each doubled.
p2 = p;  p2.method.ray_n = 2 * p.method.ray_n;  S2 = measures.settings(p2);  G2 = measures.kgrid(p2, p.req.f_upper(1), S2);
dk = 0;  for f = probe, dk = max(dk, abs(measures.score(Lfam{f}.pos, G1) - measures.score(Lfam{f}.pos, G2))); end
conT(end + 1, :) = {'ray_n', p.method.ray_n, p2.method.ray_n, dk, 'score change [dB]', 0.05};
p2 = p;  p2.method.view_edge_pts = 4 * p.method.view_edge_pts;  S2 = measures.settings(p2);
G2 = measures.kgrid(p2, p.req.f_upper(1), S2);
dk = 0;  for f = probe, dk = max(dk, abs(measures.score(Lfam{f}.pos, G1) - measures.score(Lfam{f}.pos, G2))); end
conT(end + 1, :) = {'view_edge_pts', p.method.view_edge_pts, p2.method.view_edge_pts, dk, 'score change [dB]', 0.05};
% Ray step of the full measure: unwanted peak with the step halved.
p2 = p;  p2.method.ray_step = p.method.ray_step / 2;  S2 = measures.settings(p2);  du = 0;
for f = probe
    pos = Lfam{f}.pos;  s0 = V.pos_s(6, :);  resp = @(s) acoustics.response(pos, 20e3, s0, s, c);
    du = max(du, abs(measures.ideal(resp, s0, S).unwanted - measures.ideal(resp, s0, S2).unwanted));
end
conT(end + 1, :) = {'ray_step', p.method.ray_step, p2.method.ray_step, du, 'unwanted change [dB]', 0.05};
% Cut steps: widths with both halved.
p2 = p;  p2.method.cut_step = p.method.cut_step / 2;  p2.method.cut_tol = p.method.cut_tol / 2;
S2 = measures.settings(p2);  dw = 0;
for f = probe
    [a1, b1] = measures.widths(Lfam{f}.pos, 5e3, V.pos_s, S);  [a2, b2] = measures.widths(Lfam{f}.pos, 5e3, V.pos_s, S2);
    dw = max(dw, max(abs([a1 - a2; b1 - b2])));
end
conT(end + 1, :) = {'cut_step, cut_tol', p.method.cut_step, p2.method.cut_step, dw, 'width change [deg]', 0.005};
% Width sources: the nine standard positions against a grid over the view.
st = p.method.src_step;
[ag, eg] = meshgrid(-V.a_max:st:V.a_max, -V.e_max:st:V.e_max);  sg = geom.dircos(ag(:), eg(:));
sg = [sg(V.inside(sg), :); V.edge_s(1:4:end, :)];  dw = 0;
for f = 1:nf
    for fw = [p.req.width_p_f, p.req.active_band(1, 1)]
        [a1, b1] = measures.widths(Lfam{f}.pos, fw, V.pos_s, S);  [a2, b2] = measures.widths(Lfam{f}.pos, fw, sg, S);
        dw = max(dw, max([a2; b2]) - max([a1; b1]));
    end
end
conT(end + 1, :) = {'width sources', 9, size(sg, 1), dw, 'worst width change [deg]', 0.1};
% Frequency step of the curves: worst centre-source unwanted peak over the
% band. The k region of a source grows with frequency, so the worst value
% is at the band top whenever the curve includes both band edges.
du = 0;
for f = probe
    pos = Lfam{f}.pos;  rb = measures.mainlobe(pos, S);  v = zeros(1, 2);
    for i = 1:2
        fq = measures.band(p.req.passive_lo, p.req.f_upper(1), p.method.f_step / i);
        v(i) = max(arrayfun(@(x) measures.unwanted(pos, x, [0 0], rb, S), fq));
    end
    du = max(du, abs(diff(v)));
end
conT(end + 1, :) = {'f_step [octave]', p.method.f_step, p.method.f_step / 2, du, 'worst centre unwanted change [dB]', 0.05};
% Distance step of a range profile: range width with the step halved
% (computed with the echo checks); tolerance 1 % of the 5 cm of A6.
conT(end + 1, :) = {'dist_step [mm]', 1e3 * p.method.dist_step, 1e3 * p.method.dist_step / 2, 1e3 * d_conv, ...
    'range width change [mm]', 0.5};
% Rise that ends the main response: score with the rise ten times smaller.
p2 = p;  p2.method.min_rise = p.method.min_rise / 10;  S2 = measures.settings(p2);
G2 = measures.kgrid(p2, p.req.f_upper(1), S2);
dk = 0;  for f = 1:nf, dk = max(dk, abs(measures.score(Lfam{f}.pos, G1) - measures.score(Lfam{f}.pos, G2))); end
conT(end + 1, :) = {'min_rise', p.method.min_rise, p2.method.min_rise, dk, 'score change [dB]', 0.05};
chk = add_conv(chk, conT);
writetable(cell2table(conT, 'VariableNames', {'setting', 'value', 'refined_value', 'change', 'measure', 'tolerance'}), ...
    fullfile(out, 'step3_convergence.csv'));

%% 10. Search check (3F), 20 kHz option
% Plane: the separable-grid example with the spacing growth along Y and
% along Z free; a full scan gives its true best, the search must reach it.
if do_search
    opt = p.method.search;  E = search.context(p, S, 1);  t0 = tic;
    Fp = layouts.define(EX(1).name, EX(1).n_int, p);
    fix = layouts.encode(Fp, EX(1).x);  fix(ismember(Fp.names, {'y_g', 'z_g'})) = NaN;
    file = fullfile(out, 'step3_search.mat');
    say = @(s) fprintf('Search check: %s (%.1f min)\n', s, toc(t0) / 60);
    PL = plane_scan(Fp, fix, E);  save(file, 'PL', 'opt', 'p');
    say(sprintf('plane full scan done, best %.2f dB', PL.best));
    PL.R = search.optimise(Fp, E, opt, fix);  save(file, 'PL', 'opt', 'p');
    say('plane search done');
    ir = find(strcmp(rots, PL.rot));
    d = PL.R.rot(ir).obj - PL.best;
    chk = add(chk, '3F', 'grid plane: the full-scan best meets every rule and limit', ...
        PL.best, 100, 'dB', PL.best < 100);
    chk = add(chk, '3F', 'grid plane: the search reaches the full-scan best', d, opt.tol, 'dB', d <= opt.tol);
    srT = {'grid_sep plane (y_g, z_g)', PL.rot, opt.n_sample, opt.n_refine, PL.R.rot(ir).obj, PL.best, PL.R.n_eval};
    minutes = toc(t0) / 60;
    writetable(cell2table(srT, 'VariableNames', {'case', 'rotation', 'N', 'M', 'best_dB', 'full_scan_best_dB', ...
        'evaluations'}), fullfile(out, 'step3_search.csv'));
    save(file, 'PL', 'opt', 'p', 'minutes');
    if make_png, search_figure(PL, Fp, out); end
end

%% 11. Code values against their documents (3G)
[valT, chk] = code_values(p, sim, chk);
writetable(cell2table(valT, 'VariableNames', {'field', 'code_value', 'document', 'text_in_document', 'found'}), ...
    fullfile(out, 'step3_values.csv'));

%% 12. Check table
writetable(cell2table(chk, 'VariableNames', {'part', 'check', 'value', 'limit', 'unit', 'pass'}), ...
    fullfile(out, 'step3_checks.csv'));
fprintf('Step 3: %d of %d checks pass (%.0f min). Results in %s\n', sum([chk{:, 6}]), size(chk, 1), ...
    toc(t_start) / 60, out);

%% Local functions
function EX = examples(FAM, p)
    % The example of every family: the first layout of its pattern set, the
    % test layout of the rest of Step 3, with radial rotation.
    PS = pattern_sets();
    for f = 1:numel(FAM.names)
        EX(f).name = PS{f, 1}{1};  EX(f).n_int = PS{f, 1}{2};  EX(f).x = PS{f, 1}{3};  EX(f).rot = 'radial'; %#ok<AGROW>
        assert(strcmp(EX(f).name, FAM.names{f}));
    end
    assert(p.req.n_mics == 64);
end

function PS = pattern_sets()
    % Six designed layouts per family {name, integer, law parameters in SI}:
    % the family example first (spacing growth g = 2), then g = 1 and g = 4,
    % then the family's own steps toward crowding (inner gap, few rows, ring
    % count, turns, arm count). Every one passes every Step 2 rule with
    % radial rotation.
    mm = 1e-3;
    gs = @(ni, a, g) {'grid_sep', ni, [a*mm 85*mm g 12*mm 85*mm g]};
    gr = @(ni, b, w, g1, g2) {'grid_rc', ni, [12*mm b*mm w g1 g2 12*mm b*mm w g1 g2]};
    rg = @(ni, a, g) {'rings', ni, [a*mm 90*mm g 0.5 0]};
    s1 = @(g, tu) {'spiral1', 1, [12*mm 90*mm g tu 0]};
    sn = @(ni, tu) {'spiralN', ni, [12*mm 90*mm 2 tu 0]};
    sf = @(a, g) {'sunflower', 1, [a*mm 90*mm g 0]};
    PS = {gs(8, 12, 2), gs(8, 12, 1), gs(8, 12, 4), gs(8, 30, 2), gs(16, 12, 2), gs(16, 12, 1);
          gr(8, 85, 0.85, 2, 2), gr(8, 70, 1.2, 1, 3), gr(8, 85, 0.8, 4, 1), gr(16, 85, 0.85, 2, 2), ...
          gr(4, 85, 0.8, 2, 2), gr(4, 85, 0.8, 1, 1);
          rg(4, 15, 2), rg(3, 15, 1), rg(4, 15, 4), rg(4, 20, 2), rg(4, 25, 2), rg(5, 15, 2);
          s1(2, 3), s1(1, 2), s1(4, 3), s1(2, 4), s1(4, 4), s1(1, 4);
          sn(4, 0.5), sn(2, 1), sn(4, 0.85), sn(8, 0.25), sn(8, 0.375), sn(4, 1);
          sf(12, 2), sf(12, 1), sf(12, 4), sf(20, 2), sf(30, 4), sf(40, 1)};
end

function s = pattern_label(L)
    % The design of a layout in words, from its law parameters: two lines.
    x = L.x;  mm = @(v) 1e3 * v;
    switch L.family
        case {'grid_sep', 'grid_rc'}
            a = sprintf('%d columns x %d rows', L.n_int, 64 / L.n_int);
            h = 3 + 2 * strcmp(L.family, 'grid_rc');      % law parameters per axis
            if x(1) == x(h + 1), a = sprintf('%s, innermost %g mm', a, mm(x(1)));
            else, a = sprintf('%s, innermost column %g mm, row %g mm', a, mm(x(1)), mm(x(h + 1))); end
            if strcmp(L.family, 'grid_sep'), b = sprintf('spacing ratio %g', x(3));
            elseif x(4) == x(5), b = sprintf('edge rows %g x as wide, spacing ratio %g', x(3), x(4));
            else, b = sprintf('edge rows %g x as wide, spacing ratio %g centre, %g edge', x(3), x(4), x(5)); end
        case 'rings',     a = sprintf('%d rings, inner radius %g mm', L.n_int, mm(x(1)));  b = sprintf('spacing ratio %g', x(3));
        case 'spiral1',   a = turns(x(4));  b = sprintf('spacing ratio %g', x(3));
        case 'spiralN',   a = sprintf('%d arms, %s per arm', L.n_int, turns(x(4)));  b = sprintf('spacing ratio %g', x(3));
        case 'sunflower', a = sprintf('inner radius %g mm', mm(x(1)));  b = sprintf('area ratio %g', x(3));
    end
    s = {a, b};
end

function s = turns(t), s = sprintf('%g turn%s', t, ternary(t == 1, '', 's')); end

function s = visible(Q), s = sprintf('pattern visible for %.0f %% of microphones', 100 * Q); end

function s = ratio_note()
    s = 'Spacing ratio: outermost gap / innermost gap. Area ratio (sunflower): area per microphone, outer / inner.';
end

function [T, chk] = checker_tests(p, chk)
    % Hand-made layouts at the limit of every rule, at every rotation. Each
    % case sits 1 um inside (pass) or 1 um past (fail) its limit, from the
    % hand-calculated cell geometry.
    c = rules.footprint(p);  r = c.courtyard;  ko = rules.keepout(p);  e = 1e-6;
    L0 = @(pos, rot) struct('pos', pos, 'rot', deg2rad(rot(:)), 'nbr', ~eye(size(pos, 1)), ...
        'family', 'test', 'n_int', 1, 'sym', 'none');
    W = r(4) - r(3);  Lc = r(2) - r(1);              % cell width across, length along
    T = cell(0, 6);  noko = @(p) [];
    for rot = [0 45 90 180]
        eu = [cosd(rot) sind(rot)];  ev = [-eu(2) eu(1)];  b = [20e-3 30e-3];
        for g = [e -e]
            T(end + 1, :) = {'two microphones side by side', rot, g > 0, [], L0([b; b + (W + g) * ev], [rot rot]), noko}; %#ok<AGROW>
            T(end + 1, :) = {'two microphones end to end', rot, g > 0, [], L0([b; b + (Lc + g) * eu], [rot rot]), noko}; %#ok<AGROW>
        end
    end
    % Mixed pair: cell B rotated 90 deg, to the right of cell A (0 deg).
    yb = r(2) + (r(4) - r(3)) / 2;
    for g = [e -e]
        T(end + 1, :) = {'two microphones at right angles', 0, g > 0, [], L0([0 30e-3; yb + g, 30e-3], [0 90]), noko}; %#ok<AGROW>
    end
    % Lens-hole clearance: a cell on +Y; the edge facing the centre at hole_r.
    face = [-r(1), r(4), r(2), r(4)];                 % rotations 0, 90, 180, 270
    for k = 1:4
        rot = 90 * (k - 1);
        for g = [e -e]
            T(end + 1, :) = {'microphone at the lens hole', rot, g > 0, [], L0([ko.hole_r + face(k) + g, 0], rot), ...
                @(p) plots.circle([0 0], rules.keepout(p).hole_r, [0.6 0.6 0.6], '--')}; %#ok<AGROW>
        end
    end
    % Board edge: a cell near the +Y edge; its outermost point at the limit.
    far = [r(2), r(4), -r(1), r(2) * cosd(45) - r(3) * sind(45)];   % at 45 deg: corner (u_max, v_min)
    rotk = [0 90 180 45];
    for k = 1:4
        for g = [e -e]
            T(end + 1, :) = {'microphone at the board edge', rotk(k), g > 0, [], L0([ko.edge - far(k) - g, 0], rotk(k)), ...
                @(p) xline(1e3 * rules.keepout(p).edge, '--')}; %#ok<AGROW>
        end
    end
    % Screw keep-out: a cell left of the top-right screw, its facing edge at screw_r.
    sc = ko.screw_c(3, :);  face = [r(2), r(4), -r(1), r(4)];
    for k = 1:4
        rot = 90 * (k - 1);
        for g = [e -e]
            T(end + 1, :) = {'microphone at a screw', rot, g > 0, [], L0([sc(1) - ko.screw_r - face(k) - g, sc(2)], rot), ...
                @(p) plots.circle(rules.keepout(p).screw_c(3, :), rules.keepout(p).screw_r, [0.6 0.6 0.6], '--')}; %#ok<AGROW>
        end
    end
    for i = 1:size(T, 1)
        R = rules.check(T{i, 5}, p, 0);
        switch T{i, 1}
            case 'microphone at the lens hole',  ok = R.pass_hole;
            case 'microphone at the board edge', ok = R.pass_edge;
            case 'microphone at a screw',        ok = R.pass_screw;
            otherwise,                     ok = R.pass_overlap;   % the three pair tests
        end
        T{i, 4} = ok;
        chk = add(chk, '3E', sprintf('rule checker: %s, rotated %d deg, %s the limit', T{i, 1}, T{i, 2}, ...
            ternary(T{i, 3}, '1 um clear of', '1 um over')), double(ok), double(T{i, 3}), 'allowed', ok == T{i, 3});
    end
end

function PL = plane_scan(F, fix, E)
    % True best of the plane of the two free values: a 41 x 41 scan over
    % [0, 1]^2, then a 41 x 41 scan of the cell around its best. Radial rotation.
    free = isnan(fix);  n = 41;  PL.rot = 'radial';
    z0 = fix;  z0(free) = 0;  P = double((1:2)' == cumsum(free) & free);   % z0 + z P puts z at the free values
    x_of = @(z) layouts.decode(F, z0 + z * P);
    g = @(z) search.evaluate(layouts.make(F, x_of(z), PL.rot), E).obj;
    [Z1, Z2] = ndgrid(linspace(0, 1, n));  obj = arrayfun(@(a, b) g([a b]), Z1, Z2);
    [~, i] = min(obj(:));  h = 1 / (n - 1);
    [W1, W2] = ndgrid(min(max(Z1(i) + linspace(-h, h, n), 0), 1), min(max(Z2(i) + linspace(-h, h, n), 0), 1));
    fine = arrayfun(@(a, b) g([a b]), W1, W2);
    [PL.best, j] = min(fine(:));
    PL.fix = fix;  PL.free = free;  PL.Z1 = Z1;  PL.Z2 = Z2;  PL.obj = obj;
    PL.W1 = W1;  PL.W2 = W2;  PL.fine = fine;  PL.z = [W1(j) W2(j)];  PL.x_best = x_of(PL.z);
    PL.g_axis = zeros(2, n);                                   % parameter values of the scan
    for k = 1:n
        x = x_of([Z1(k, 1) Z1(k, 1)]);  PL.g_axis(:, k) = x(free)';
    end
end

function search_figure(PL, F, out)
    % The plane, its full-scan best and the search result.
    fig = plots.new_figure(800, 650);  hold on; box on;
    obj = PL.obj';  bad = obj >= 100;  obj(bad) = NaN;          % fails a rule or a limit
    surface(PL.g_axis(1, :), PL.g_axis(2, :), zeros(size(obj)), obj, 'EdgeColor', 'none');  axis tight;
    set(gca, 'Color', [0.8 0.8 0.8], 'Layer', 'top', 'XScale', 'log', 'YScale', 'log', 'XTick', 1:4, 'YTick', 1:4);
    cb = colorbar;  cb.Label.String = 'Strongest unwanted peak - limit (dB)';
    ir = find(strcmp({PL.R.rot.name}, PL.rot));
    xb = PL.x_best(PL.free);  xs = PL.R.rot(ir).x(PL.free);
    plot3(xb(1), xb(2), 1, 'ro', 'MarkerSize', 14, 'LineWidth', 2);
    plot3(xs(1), xs(2), 1, 'kx', 'MarkerSize', 12, 'LineWidth', 2);
    xlabel('Column spacing ratio, outer/inner'); ylabel('Row spacing ratio, outer/inner');
    legend({'', sprintf('best of the full scan, %.2f dB', PL.best), sprintf('search result, %.2f dB', ...
        PL.R.rot(ir).obj)}, 'Location', 'northwest');
    t2 = 'Search check: both spacing ratios free, every other value fixed';
    if any(bad(:)), t2 = [t2 ' (grey: breaks a rule or limit)']; end
    title({sprintf('Grid, separable: %d columns x %d rows, innermost %.0f mm, outermost %.0f mm, %s rotation', ...
        F.n_int, 64 / F.n_int, 1e3 * PL.x_best(1), 1e3 * PL.x_best(2), PL.rot), t2});
    plots.save_figure(fig, out, 'step3_search');
end

function [T, chk] = code_values(p, sim, chk)
    % Each value as written in its document; the code value must print to
    % the same text, and the text must appear in that document.
    d1 = fileread(fullfile(sim, '..', 'docs', 'phase1', 'step1-requirements.md'));
    d2 = fileread(fullfile(sim, '..', 'docs', 'phase1', 'step2-components-and-rules.md'));
    v = {'req.n_mics', p.req.n_mics, 1, '64 on one flat board';
         'req.board_max', 1e3 * p.req.board_max, 1, '200 × 200 mm';
         'req.f_upper(1)', p.req.f_upper(1) / 1e3, 1, 'passive 2–20 kHz';
         'req.f_upper(2)', p.req.f_upper(2) / 1e3, 1, 'passive 2–15 kHz';
         'req.active_band(1,:)', p.req.active_band(1, :) / 1e3, 1, 'active 14–20 kHz';
         'req.active_band(2,:)', p.req.active_band(2, :) / 1e3, 1, 'active 10–15 kHz';
         'req.width_p', p.req.width_p, 1, '≤ 30°';
         'req.width_a', p.req.width_a, 1, '≤ 15°';
         'req.peak_limit', p.req.peak_limit, 1, '≤ −6 dB';
         'req.peak_goal', p.req.peak_goal, 1, 'goal ≤ −10 dB';
         'req.dist_p', p.req.dist_p, 1, '0.5–5 m';
         'req.dist_a', p.req.dist_a, 1, '0.8–3 m';
         'mic.len, wid, hgt', 1e3 * [p.mic.len p.mic.wid p.mic.hgt], 2, '4.0 × 3.0 × 1.2 mm';
         'mic.port_end', 1e3 * p.mic.port_end, 2, '1.32 mm from one short edge';
         'mic.pcb_hole', 1e3 * p.mic.pcb_hole, 2, 'PCB sound hole Ø0.8 mm';
         'mic.aop', p.mic.aop, 2, 'AOP 128 dB SPL';
         'tx.flange_d, body_d', 1e3 * [p.tx.flange_d p.tx.body_d], 2, 'Flange Ø32.5 mm, body Ø25 mm';
         'tx.spl_2v83', p.tx.spl_2v83, 2, '88 dB SPL at 2.83 V, 1 m';
         'cam.f_lens', 1e3 * p.cam.f_lens, 2, 'f = 2.78 mm';
         'cam.fov_full', p.cam.fov_full, 2, '102.6° diagonal, 78.4° horizontal, 57.4° vertical';
         'cam.sensor_full', 1e3 * p.cam.sensor_full, 2, '3.674 × 2.738 mm';
         'cam.sensor_720p', 1e3 * p.cam.sensor_720p, 2, '3.584 × 2.016 mm';
         'rule.hole_d', 1e3 * p.rule.hole_d, 2, 'Hole Ø15.0 mm';
         'rule.hole_clear', 1e3 * p.rule.hole_clear, 2, '0.5 mm, so no cell within 8.0 mm';
         'rule.edge', 1e3 * p.rule.edge, 2, '1.0 mm edge margin';
         'rule.screw_c, screw_keep', 1e3 * [p.rule.screw_c p.rule.screw_keep], 2, 'Centres 5 mm from both edges; keep-out radius 4 mm';
         'rule.courtyard', 1e3 * p.rule.courtyard, 2, 'Placement margin around the whole cell | 0.25 mm';
         'chain.f_pdm', p.chain.f_pdm / 1e6, 2, '3.072 MHz';
         'chain.decim, fs', [p.chain.decim p.chain.fs / 1e3], 2, '÷64 → 48 kHz'};
    T = cell(size(v, 1), 5);
    for i = 1:size(v, 1)
        doc = {d1, d2};  txt = v{i, 4};  found = contains(doc{v{i, 3}}, txt);
        nums = regexp(strrep(strrep(txt, '−', '-'), '–', ' '), '-?\d+(\.\d+)?', 'match');
        nums = str2double(nums);  nums = nums(ismember(round(nums, 6), round(v{i, 2}, 6)));
        ok = found && numel(unique(round(nums, 6))) >= numel(unique(v{i, 2}));
        T(i, :) = {v{i, 1}, mat2str(v{i, 2}), sprintf('S%d', v{i, 3}), txt, ok};
        chk = add(chk, '3G', sprintf('%s matches its document', v{i, 1}), double(ok), 1, 'match', ok);
    end
end

function chk = add(chk, part, name, value, limit, unit, pass)
    chk(end + 1, :) = {part, name, value, limit, unit, logical(pass)};
end

function chk = add_conv(chk, T)
    for i = 1:size(T, 1)
        chk = add(chk, 'conv', sprintf('%s: refinement %g -> %g changes the %s', T{i, 1}, T{i, 2}, T{i, 3}, T{i, 5}), ...
            T{i, 4}, T{i, 6}, '', T{i, 4} <= T{i, 6});
    end
end

function y = sinc_n(N, x)
    % sin(N x / 2) / (N sin(x / 2)), equal to 1 at x = 0.
    y = sin(N * x / 2) ./ (N * sin(x / 2));  y(abs(sin(x / 2)) < 1e-15) = 1;
end

function s = khz(f), s = [strjoin(compose('%.2f', f / 1e3), ', ') ' kHz']; end
function y = ternary(c, a, b), if c, y = a; else, y = b; end, end
