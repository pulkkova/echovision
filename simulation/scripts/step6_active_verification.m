%STEP6_ACTIVE_VERIFICATION Step 6 of the Phase 1 plan: echo maps of every
%   shortlisted design.
%   Run from any folder:  run('simulation/scripts/step6_active_verification.m')
%   ECHOVISION_STEP6_ONLY=<family>_o<option> runs one design only (a preview).
%   Each design is saved to results/step6/cases/<family>_o<option>.mat with
%   every input that shapes its cases; a saved design with the same inputs is
%   loaded, not run again. Its figures are drawn when it is run. The taper is
%   saved the same way, to results/step6/cases/settings.mat.
%   Writes to simulation/results/step6/:
%     step6_taper       every edge share tried: worst distance error, side peak, echo pair
%     step6_single      one panel at every standard position: direction and
%                       distance error, widths, unwanted peak, side peak, echo above the noise floor
%     step6_pairs       two panels 10 cm apart in every standard direction (A7)
%     step6_noise       noise floor and the A8 test
%     step6_spreads     microphone gain, phase and position spreads, doubled until a limit fails
%     step6_sound_speed direction and distance error with the true speed of sound in the room (18-25 C, 20-80 % humidity)
%     step6_load        operations per second against the ARM and the FPGA (S2)
%     step6_settings    taper, direct-sound cut, device grid, device method check
%     step6_summary     every requirement of every design: worst value, pass
%     step6_unknowns    what the simulation cannot know, and the build phase that measures it
%   Figures: step6_chirp, step6_maps_<design>, step6_profiles_<design>,
%   step6_angle_distance, step6_spreads (values in the CSVs).

clear; close all;  t0 = tic;
sim = fileparts(fileparts(mfilename('fullpath')));
addpath(sim);
p   = parameters();  S = measures.settings(p);  V = S.V;
out = fullfile(sim, 'results', 'step6');  cdir = fullfile(out, 'cases');
if ~exist(cdir, 'dir'), mkdir(cdir); end
make_png = ~strcmp(getenv('ECHOVISION_NO_PLOTS'), '1');
fs  = p.chain.fs;  c = p.c;  T = p.act.chirp_t;  nstd = size(V.pos_s, 1);
n   = round(0.03 * fs);                                    % 30 ms record from the chirp start
c_T = acoustics.sound_speed(p.req.temp, p.req.rh);         % slowest (18 C, 20 %) and fastest (25 C, 80 %) speed of sound in the room
t_cut = T + hypot(p.req.board_max / 2, p.tx.pos(3) + p.req.board_max / 2) / c_T(1);   % direct sound has ended (Step 2 2F)
r_prof = (p.req.dist_a(1) - 0.1:p.method.dist_step:p.req.dist_a_ext + 0.2)';        % range profile, 0.7-4.2 m
ctx = struct('n', n, 'fs', fs, 'T', T, 't_cut', t_cut, 'p', p);

%% 1. Designs: the Step 4 shortlist, each layout as Step 4 saved it
T4 = readtable(fullfile(sim, 'results', 'step4', 'step4_shortlist.csv'), 'TextType', 'string');
T4 = T4(T4.status == "shortlisted", :);
D = struct('name', {}, 'family', {}, 'o', {}, 'L', {});
for i = 1:height(T4)
    o = find(T4.option(i) == ["20 kHz", "15 kHz"]);  fam = char(T4.family(i));
    C = load(fullfile(sim, 'results', 'step4', 'cases', sprintf('%s_%d_o%d.mat', fam, T4.integer(i), o)), 'R');
    D(end + 1) = struct('name', sprintf('%s_o%d', fam, o), 'family', fam, 'o', o, ...
        'L', C.R.rot(strcmp({C.R.rot.name}, T4.rotation(i))).L); %#ok<SAGROW>
end
only = getenv('ECHOVISION_STEP6_ONLY');
if ~isempty(only), D = D(strcmp({D.name}, only)); assert(~isempty(D), 'no design %s', only); end
nd = numel(D);
band = @(o) p.req.active_band(o, :);

%% 2. Cases, the same for every design, with the echo levels of the Step 2 link budget
% Every panel faces the array centre. A facing panel is a mirror: its echo
% comes from the transmitter's mirror image; its true position is the mirror
% point. The tilted panel sends no mirror echo to the array: a point at its
% centre. Level at each frequency: transmitter response in the panel direction
% set to the A9 level, Kirchhoff echo of the panel, worst air absorption.
CS = cell(1, 2);
for o = 1:2
    b    = band(o);  f_lv = linspace(b(1), b(2), 13);       % as Step 2
    on   = interp1(p.tx.resp_f, p.tx.resp_db(1, :), f_lv);
    air  = max(acoustics.air_absorption(f_lv(:), p.req.temp, p.req.rh), [], 2)';
    lev  = @(ctr, tilt) interp2(p.tx.resp_ang, p.tx.resp_f, p.tx.resp_db', acosd(ctr(1) / norm(ctr)) * ones(size(f_lv)), f_lv) ...
        - max(on) + p.req.level_a + 20 * log10(acoustics.panel_echo(p.tx.pos, [0 0 0], ctr, tilt, p.req.panel, f_lv, p.c, ...
        p.act.panel_step)) - air * 2 * norm(ctr);
    cs = struct('kind', {}, 'pos', {}, 'd', {}, 'refl', {}, 'u', {}, 'r', {});
    for d = [p.req.dist_a, p.req.dist_a_ext]
        for j = 1:nstd
            ctr = d * geom.unit(V.pos_s(j, :));  rf = mirror(ctr, p.tx.pos, lev(ctr, 0), f_lv);
            cs(end + 1) = struct('kind', 'single', 'pos', j, 'd', d, 'refl', rf, 'u', rf.u, 'r', rf.r); %#ok<SAGROW>
        end
    end
    for d = [p.req.dist_a(1), p.req.dist_a(2) - 0.1]
        for j = 1:nstd
            u = geom.unit(V.pos_s(j, :));  L1 = lev(d * u, 0);    % equal echoes: both at the nearer level
            rf = [mirror(d * u, p.tx.pos, L1, f_lv), mirror((d + 0.1) * u, p.tx.pos, L1, f_lv)];
            um = rf(1).u + rf(2).u;                            % profile between the two mirror points
            cs(end + 1) = struct('kind', 'pair', 'pos', j, 'd', d, 'refl', rf, 'u', um / norm(um), 'r', [rf.r]); %#ok<SAGROW>
        end
    end
    for d = [p.req.dist_a, p.req.dist_a_ext]
        q  = [d 0 0];
        rf = struct('img', [], 'q', q, 'u', [1 0 0], 'r', d, 'L', lev(q, p.req.panel_tilt), 'f', f_lv);
        cs(end + 1) = struct('kind', 'tilted', 'pos', 1, 'd', d, 'refl', rf, 'u', rf.u, 'r', d); %#ok<SAGROW>
    end
    CS{o} = cs;
end
noise_spl = p.mic.noise_psd - p.mic.sens + 94 + 10 * log10(diff(p.req.active_band, 1, 2));   % self-noise in the band (Step 2)
n_rms = 20e-6 * 10.^(noise_spl / 20);                      % [Pa]
fprintf('Cases: %d per design (%.1f min)\n', numel(CS{1}), toc(t0) / 60);

%% 3. Taper: the least edge share, in steps of 10 %, that meets A6 (distance),
% A7 and the A5 goal for side peaks in distance, with self-noise, for every
% design at 0.8 and 3 m. Saved to cases/settings.mat with every input that shapes it.
a_try = 0:0.1:1;
key = struct('designs', {{D.name}}, 'L', {{D.L}}, 'a_try', a_try, 'cases', {CS}, 'n', n, 'fs', fs, 'c', c, ...
    't_cut', t_cut, 'r_prof', r_prof, 'n_rms', n_rms, 'req', p.req, 'mic', p.mic, 'method', p.method, 'noise_seed', 2);
sfile = fullfile(cdir, 'settings.mat');  Z = struct();
if isfile(sfile), Z = load(sfile); end
if isfield(Z, 'key') && isequal(Z.key, key)
    tapT = Z.tapT;  alpha = Z.alpha;
else
    tapT = cell(0, 7);
    for alpha = a_try
        w = struct('err', 0, 'width', 0, 'side', -Inf, 'perr', 0, 'dip', Inf);
        for i = 1:nd
            o = D(i).o;  rng(2, 'twister');  nz = n_rms(o) * acoustics.band_noise(n, fs, band(o));
            for k = find([CS{o}.d] <= p.req.dist_a(2) & ~strcmp({CS{o}.kind}, 'tilted'))
                cs = CS{o}(k);  x = cut(echoes(D(i).L.pos, cs.refl, alpha, ctx, band(o), c) + nz, ctx);
                r  = range_measures(range_profile(x, D(i).L.pos, cs.u, r_prof, alpha, ctx, band(o)), r_prof, cs, S.min_rise);
                if strcmp(cs.kind, 'pair')
                    w.perr = max(w.perr, max(abs(r.err)));  w.dip = min(w.dip, ternary(isnan(r.dip), -Inf, r.dip));
                else
                    w.err = max(w.err, abs(r.err));  w.width = max(w.width, r.width);  w.side = max(w.side, r.side);
                end
            end
        end
        pass = w.err <= p.req.dist_err && w.perr <= p.req.dist_err && w.dip >= p.req.pair_dip && w.side <= p.req.peak_goal;
        tapT(end + 1, :) = {100 * alpha, 100 * w.err, 100 * w.width, w.side, 100 * w.perr, w.dip, pass}; %#ok<SAGROW>
        fprintf('Edge share %.0f %%: distance error %.2f cm, side peak %.1f dB, pair dip %.1f dB (%.1f min)\n', ...
            100 * alpha, 100 * w.err, w.side, w.dip, toc(t0) / 60);
        if pass, break; end
    end
    tapT = cell2table(tapT, 'VariableNames', {'edge_share_pct', 'distance_error_cm', 'range_width_cm', ...
        'side_peak_dB', 'pair_distance_error_cm', 'pair_dip_dB', 'meets'});
    assert(tapT.meets(end), 'no edge share up to 100 %% meets A6, A7 and the side-peak goal');
    save(sfile, 'key', 'tapT', 'alpha');
end
writetable(tapT, fullfile(out, 'step6_taper.csv'));
fprintf('Taper: edge share %.0f %% (%.1f min)\n', 100 * alpha, toc(t0) / 60);

%% 4. Cases of every design
rng(1, 'twister');  U = 2 * rand(p.req.n_mics, 4, 10) - 1;  % 10 boards, the same as Step 5
scales = 2.^(0:4);                                         % spread sizes tried, times the Step 2 size
common = struct('alpha', alpha, 'n', n, 'fs', fs, 'c', c, 'c_T', c_T, 't_cut', t_cut, 'r_prof', r_prof, ...
    'n_rms', n_rms, 'U', U, 'scales', scales, 'req', p.req, 'mic', p.mic, 'method', p.method, 'noise_seed', 2);
if make_png, [Ad, Ed] = geom.display_grid(V, p);  sd = geom.dircos(Ad(:), Ed(:)); end
ug = geom.unit(S.grid_s);  ah = -V.a_max:0.25:V.a_max;     % scan grid; angle-distance figure
for i = 1:nd
    L = D(i).L;  o = D(i).o;  cs_all = CS{o};  s = sent_chirp(alpha, ctx, band(o));
    setting = common;  setting.L = L;  setting.band = band(o);  setting.cases = cs_all;
    file = fullfile(cdir, [D(i).name '.mat']);
    if isfile(file)
        Z = load(file);
        if isequal(Z.setting, setting), D(i).R = Z.R;  fprintf('%s: loaded\n', D(i).name);  continue; end
    end
    t1 = tic;  R = struct();
    amap = @(x, r) reshape(device_map(x, fs, s, acoustics.delay_echo(L.pos, p.tx.pos, r * ug, c), band(o)), S.grid_n);
    rng(2, 'twister');  nz = n_rms(o) * acoustics.band_noise(n, fs, band(o));   % one noise record for every case
    Pn = amap(cut(nz, ctx), p.req.dist_a(2));              % noise only, at 3 m
    R.floor = measures.noise_floor(Pn(S.in_view));
    % One panel at every standard position, echo pairs, the tilted panel; self-noise.
    R.case = struct([]);  figA = {};  figP = cell(1, numel(cs_all));
    for k = 1:numel(cs_all)
        cs = cs_all(k);  x = cut(echoes(L.pos, cs.refl, alpha, ctx, band(o), c) + nz, ctx);
        pr = range_profile(x, L.pos, cs.u, r_prof, alpha, ctx, band(o));  figP{k} = single(pr);
        r  = range_measures(pr, r_prof, cs, S.min_rise);
        if strcmp(cs.kind, 'single') && cs.pos == 1 && cs.d == p.req.dist_a(2), R.prof_c = single(pr); end   % chirp figure
        if ~strcmp(cs.kind, 'pair')                      % angle map at the distance found
            G = amap(x, r.found);  m = measures.ideal(measures.map_resp(G, S), cs.u(2:3), S);
            r.error = m.error;  r.width_h = m.width_h;  r.width_v = m.width_v;  r.unwanted = m.unwanted;
            r.above = 10 * log10(m.peak) - R.floor;  r.pk = [m.peak_a m.peak_e];
            if strcmp(cs.kind, 'single'), figA{end + 1} = single(G); end %#ok<SAGROW>
        elseif cs.pos == 1 && cs.d == p.req.dist_a(1)      % angle-distance figure: pair at the view centre
            rh = (cs.d - 0.1:0.002:cs.d + 0.2)';  e_u = asind(cs.u(3));
            [AH, RH] = meshgrid(ah, rh);  qh = RH(:) .* geom.direction(AH(:), e_u * ones(numel(AH), 1));
            Gh = device_map(x, fs, s, acoustics.delay_echo(L.pos, p.tx.pos, qh, c), band(o));
            R.ad = single(10 * log10(reshape(Gh, size(AH)) / max(Gh)));  R.ad_r = rh;  R.ad_true = cs.r;  R.ad_e = e_u;
        end
        R.case = [R.case, r];
    end
    fprintf('%s: cases (%.1f min)\n', D(i).name, toc(t1) / 60);
    % A8: facing panel at 3 m in the view centre, noise 20 dB below the echo
    % (echo power over its 3 ms at the array centre against the noise power).
    k  = find(strcmp({cs_all.kind}, 'single') & [cs_all.pos] == 1 & [cs_all.d] == p.req.dist_a(2));
    e0 = echoes(zeros(1, 2), cs_all(k).refl, alpha, ctx, band(o), c);
    e0 = e0(round(norm(cs_all(k).refl.img) / c * fs) + (1:numel(s)));
    a8 = sqrt(mean(e0.^2) / 10^(p.req.input_snr_a / 10)) / n_rms(o);
    x  = cut(echoes(L.pos, cs_all(k).refl, alpha, ctx, band(o), c) + a8 * nz, ctx);
    m  = measures.ideal(measures.map_resp(amap(x, R.case(k).found), S), cs_all(k).u(2:3), S);
    R.a8 = 10 * log10(m.peak) - (R.floor + 20 * log10(a8));
    % Device method against the exact echo map: every single-panel profile, and
    % the angle map of the first case.
    R.check = 0;
    for k = find(strcmp({cs_all.kind}, 'single'))
        x  = cut(echoes(L.pos, cs_all(k).refl, alpha, ctx, band(o), c) + nz, ctx);
        tq = acoustics.delay_echo(L.pos, p.tx.pos, r_prof * cs_all(k).u, c);
        if k == 1, tq = [tq, acoustics.delay_echo(L.pos, p.tx.pos, R.case(1).found * ug, c)]; end
        Pe = acoustics.echo_map(x, fs, s, tq, band(o));
        R.check = max(R.check, max(abs(device_map(x, fs, s, tq, band(o)) - Pe)) / max(Pe));
    end
    fprintf('%s: A8 and device check (%.1f min)\n', D(i).name, toc(t1) / 60);
    if make_png, draw_design(D(i).name, R, figA, figP, cs_all, Ad, Ed, sd, S, V, p, r_prof, out); end
    % Spreads: 10 boards, the spread doubled from the Step 2 size until a limit
    % fails; panels at the view centre and the top-right corner at 3 m, no noise.
    R.spread = struct([]);  R.spread_max = 0;
    ks = find(strcmp({cs_all.kind}, 'single') & ismember([cs_all.pos], [1 6]) & [cs_all.d] == p.req.dist_a(2));
    for sc = scales
        rs = struct([]);
        for b = 1:size(U, 3)
            g = 10.^(sc * p.mic.gain_spread * U(:, 1, b) / 20);  phi = deg2rad(sc * p.mic.phase_spread * U(:, 2, b));
            for k = ks
                x  = echoes(L.pos + sc * p.mic.pos_spread * U(:, 3:4, b), cs_all(k).refl, alpha, ctx, band(o), c);
                rs = [rs, read_case(cut(acoustics.mic_errors(x, g, phi), ctx), L, cs_all(k), amap, r_prof, alpha, ctx, band(o), S)]; %#ok<AGROW>
                rs(end).scale = sc;  rs(end).board = b;
            end
        end
        R.spread = [R.spread, rs];
        if ~spread_ok(rs, p), break; end
        R.spread_max = sc;
    end
    fprintf('%s: spreads (%.1f min)\n', D(i).name, toc(t1) / 60);
    % Speed of sound: processing with 343 m/s, true speed of sound, slowest and fastest in the room; self-noise.
    R.speed = struct([]);
    for ct = c_T
        for k = find(strcmp({cs_all.kind}, 'single') & ismember([cs_all.pos], [1 6]) & ismember([cs_all.d], p.req.dist_a))
            x = cut(echoes(L.pos, cs_all(k).refl, alpha, ctx, band(o), ct) + nz, ctx);
            r = read_case(x, L, cs_all(k), amap, r_prof, alpha, ctx, band(o), S);  r.c = ct;  r.d = cs_all(k).d;
            R.speed = [R.speed, r];
        end
    end
    R.minutes = toc(t1) / 60;  D(i).R = R;
    save(file, 'R', 'setting');
    fprintf('%s: done (%.1f min)\n', D(i).name, R.minutes);
end

%% 5. Tables (NaN never printed: 'none' = no unwanted or side peak,
%  'not separated' = one peak for two echoes, 'unresolved' = no half-power point)
pos_name = V.pos_name;  is = @(R, kind) strcmp({R.case.kind}, kind);
X = cell(0, 15);
for i = 1:nd
    for r = D(i).R.case(~is(D(i).R, 'pair'))
        X(end + 1, :) = {D(i).name, r.kind, pos_name{r.pos}, r.d, r.r, r.error, 100 * r.err, ...
            val(r.width_h, 'unresolved'), val(r.width_v, 'unresolved'), val(100 * r.width, 'unresolved'), ...
            val(r.unwanted, 'none'), val(r.side, 'none'), r.above, r.pk(1), r.pk(2)}; %#ok<SAGROW>
    end
end
writetable(cell2table(X, 'VariableNames', {'design', 'panel', 'position', 'distance_m', 'true_distance_m', ...
    'direction_error_deg', 'distance_error_cm', 'width_h_deg', 'width_v_deg', 'range_width_cm', 'unwanted_dB', ...
    'side_peak_dB', 'echo_above_floor_dB', 'peak_a_deg', 'peak_e_deg'}), fullfile(out, 'step6_single.csv'));
X = cell(0, 7);
for i = 1:nd
    for r = D(i).R.case(is(D(i).R, 'pair'))
        X(end + 1, :) = {D(i).name, pos_name{r.pos}, r.r(1), r.r(2), 100 * r.err(1), 100 * r.err(2), ...
            val(r.dip, 'not separated')}; %#ok<SAGROW>
    end
end
writetable(cell2table(X, 'VariableNames', {'design', 'direction', 'true_distance_1_m', 'true_distance_2_m', ...
    'distance_error_1_cm', 'distance_error_2_cm', 'dip_dB'}), fullfile(out, 'step6_pairs.csv'));
writetable(table({D.name}', arrayfun(@(d) d.R.floor, D)' - 20 * log10(20e-6), arrayfun(@(d) d.R.a8, D)', ...
    'VariableNames', {'design', 'noise_floor_dB_SPL', 'A8_echo_above_floor_dB'}), fullfile(out, 'step6_noise.csv'));
X = cell(0, 8);
for i = 1:nd
    for r = D(i).R.spread
        X(end + 1, :) = {D(i).name, r.scale, r.board, pos_name{r.pos}, r.error, 100 * r.err, ...
            val(r.unwanted, 'none'), val(r.side, 'none')}; %#ok<SAGROW>
    end
end
writetable(cell2table(X, 'VariableNames', {'design', 'scale', 'board', 'position', 'direction_error_deg', ...
    'distance_error_cm', 'unwanted_dB', 'side_peak_dB'}), fullfile(out, 'step6_spreads.csv'));
X = cell(0, 6);
for i = 1:nd
    for r = D(i).R.speed
        X(end + 1, :) = {D(i).name, r.c, r.d, pos_name{r.pos}, r.error, 100 * r.err}; %#ok<SAGROW>
    end
end
writetable(cell2table(X, 'VariableNames', {'design', 'true_speed_m_s', 'distance_m', 'position', ...
    'direction_error_deg', 'distance_error_cm'}), fullfile(out, 'step6_sound_speed.csv'));

%% 6. Processing load (S2): the device method on the device grid
sg_of = @(d) d.R.case(is(d.R, 'single'));
w_min = min(arrayfun(@(d) min([[sg_of(d).width_h], [sg_of(d).width_v]]), D));   % narrowest angle width
r_min = min(arrayfun(@(d) min([sg_of(d).width]), D));                            % narrowest range width
step  = w_min / 4;  step_d = r_min / 4;
n_dir = (2 * ceil(V.a_max / step) + 1) * (2 * ceil(V.e_max / step) + 1);
n_dst = floor((p.req.dist_a_ext - p.req.dist_a(1)) / step_d) + 1;
fft_ops = 2.5 * (n * log2(n) + 4 * n * log2(4 * n));       % forward FFT and the 4 times longer inverse FFT
ops   = p.req.rate_a * p.req.n_mics * (fft_ops + 8 * n_dir * n_dst);   % 8 multiply-adds per cell and microphone
arm_u = p.zybo.arm_usable * p.zybo.arm_clk * p.zybo.arm_cores * p.zybo.arm_mac;
fpga  = (p.zybo.dsp - p.zybo.dsp_filters) * p.chain.f_logic;
if ops <= arm_u
    verdict = 'the ARM is enough';    t_map = ops / p.req.rate_a / arm_u;
else
    verdict = 'the FPGA must help';   t_map = ops / p.req.rate_a / fpga;   % the FPGA multipliers do the sums
end
t_last = T + 2 * p.req.dist_a_ext / c_T(1);                % the last echo of 4 m has arrived
delay  = t_last + t_map + 1 / 30;                          % plus one camera frame at 30 frames/s
meets_S2 = t_map <= 1 / p.req.rate_a && delay <= p.req.delay_a;
writetable(table(step, n_dir, 100 * step_d, n_dst, n_dir * n_dst, ops, arm_u, fpga, ops / fpga, {verdict}, ...
    t_map, delay, meets_S2, 'VariableNames', {'angle_step_deg', 'directions', 'distance_step_cm', 'distances', ...
    'cells', 'multiply_adds_per_s', 'arm_usable_per_s', 'fpga_per_s', 'fpga_share_needed', 'verdict', ...
    'time_per_map_s', 'delay_s', 'meets_S2'}), fullfile(out, 'step6_load.csv'));
chk = max(arrayfun(@(d) d.R.check, D));  chk_lim = 1 - 10^(-0.01);
writetable(cell2table({
    'chirp edges', sprintf('cosine, %.0f %% of the chirp', 100 * alpha), 'least share meeting A6, A7 and the side-peak goal (step6_taper)';
    'direct sound cut', sprintf('samples before %.2f ms unused', 1e3 * t_cut), 'the direct sound has ended at the farthest microphone at the slowest speed of sound (Step 2)';
    'device grid', sprintf('%.2f deg, %.2f cm over %g-%g m', step, 100 * step_d, p.req.dist_a(1), p.req.dist_a_ext), ...
        'a quarter of the narrowest angle and range width';
    'device method check', sprintf('%.5f of the peak (limit %.4f = 0.1 dB)', chk, chk_lim), ...
        'largest difference from the exact echo map: every single-panel profile and one angle map of every design';
    'speed of sound in the processing', sprintf('%g m/s', c), 'fixed; the true speed follows the room (step6_sound_speed)'}, ...
    'VariableNames', {'setting', 'value', 'rule'}), fullfile(out, 'step6_settings.csv'));
assert(chk <= chk_lim, 'the device method differs from the exact echo map by more than 0.1 dB');

%% 7. Summary: every requirement of every design, worst value and pass
X = cell(0, 4);
for i = 1:nd
    R = D(i).R;  ca = R.case;  sg = ca(is(R, 'single') & [ca.d] <= p.req.dist_a(2));
    s4 = ca(is(R, 'single') & [ca.d] == p.req.dist_a_ext);  pr = ca(is(R, 'pair'));  tl = ca(is(R, 'tilted'));
    sp = R.spread([R.spread.scale] == 1);
    e6 = max([sg.error]);  d6 = max(abs([sg.err]));  pe = max(abs([pr.err]));  dips = [pr.dip];
    un = max([sg.unwanted]);  sd6 = max([sg.side]);  ec = max([R.speed.error]);  dc = max(abs([R.speed.err]));
    rows = {
        'A6 direction error, 0.8 and 3 m', e6, e6 <= p.req.dir_err;
        'A6 distance error (cm), 0.8 and 3 m', 100 * d6, d6 <= p.req.dist_err;
        'A6 with the true speed of sound, 18-25 C and 20-80 % humidity: direction error', ec, ec <= p.req.dir_err;
        'A6 with the true speed of sound, 18-25 C and 20-80 % humidity: distance error (cm)', 100 * dc, dc <= p.req.dist_err;
        'A7 echo pairs: largest distance error (cm)', 100 * pe, pe <= p.req.dist_err;
        'A7 echo pairs: smallest dip', dip_text(dips), all(dips >= p.req.pair_dip);
        'A8 echo above the noise floor, noise 20 dB below the echo', R.a8, R.a8 >= p.req.echo_snr;
        'Unwanted peak in the angle map (A5 per frequency: met in Step 4)', val(un, 'none'), isnan(un) || un <= p.req.peak_limit;
        'Side peak in distance (A5 limit)', val(sd6, 'none'), isnan(sd6) || sd6 <= p.req.peak_limit;
        'Spreads, Step 2 size: direction error', max([sp.error]), max([sp.error]) <= p.req.dir_err;
        'Spreads, Step 2 size: distance error (cm)', 100 * max(abs([sp.err])), max(abs([sp.err])) <= p.req.dist_err;
        sprintf('Spreads: largest size meeting every limit (times the Step 2 size, up to %g tried)', scales(end)), R.spread_max, R.spread_max >= 1;
        'S2 time per map (s), the same for every design', t_map, t_map <= 1 / p.req.rate_a;
        'S2 delay from the chirp to the display (s)', delay, delay <= p.req.delay_a;
        'Reported: echo above the noise floor with self-noise, 0.8 and 3 m (smallest)', min([sg.above]), '';
        'Reported: 4 m direction error', max([s4.error]), '';
        'Reported: 4 m distance error (cm)', 100 * max(abs([s4.err])), '';
        'Reported: tilted panel, echo above the noise floor (smallest)', min([tl.above]), ''};
    rows(:, 3) = cellfun(@(v) ternary(islogical(v), double(v), v), rows(:, 3), 'UniformOutput', false);   % 1/0; empty: no limit
    X = [X; [repmat({D(i).name}, size(rows, 1), 1), rows]]; %#ok<AGROW>
end
writetable(cell2table(X, 'VariableNames', {'design', 'requirement', 'worst', 'pass'}), fullfile(out, 'step6_summary.csv'));
writetable(cell2table({
    'ringing of the transmitter after the chirp, within the 0.5 ms between the device''s cut and the nearest echo (Step 2, 2F)', 'Phase 5: direct sound recorded with the transmitter mounted';
    'direct sound after the device''s cut, including the PDM filters (0.2 ms delay, 0.4 ms long)', 'Phase 5: direct sound recorded';
    'echoes of real reflectors: shape, edges, surface', 'Phase 5: known reflectors';
    'fixed delay of the amplifier and the PDM filters', 'Phase 3 (filters) and Phase 5 (amplifier): measured once and subtracted';
    'microphone rise of up to 3.5 dB near 19 kHz (left out, as in Step 2)', 'Phase 5: range width and side peaks measured';
    'transmitter mounting position (simulated at its drawn centre)', 'Phase 5: position measured'}, ...
    'VariableNames', {'unknown', 'measured_in'}), fullfile(out, 'step6_unknowns.csv'));

%% 8. Figures of every design together (each design's maps are drawn when it is run)
if make_png
    fig = plots.new_figure(1300, 420);  tiledlayout(1, 2, 'TileSpacing', 'compact');
    nexttile;  hold on;  grid on;  box on;  col = lines(2);  sty = {'-', '--'};
    for o = 1:2
        for j = [1 6]                                      % view centre and top-right corner, 3 m
            k = find(strcmp({CS{o}.kind}, 'single') & [CS{o}.pos] == j & [CS{o}.d] == p.req.dist_a(2));
            plot(CS{o}(k).refl.f / 1e3, CS{o}(k).refl.L, sty{o}, 'Color', col(1 + (j == 6), :), 'LineWidth', 1.5, ...
                'DisplayName', sprintf('%s, %g kHz option', V.pos_name{j}, p.req.f_upper(o) / 1e3));
        end
    end
    xlabel('Frequency (kHz)');  ylabel('Echo at the array centre (dB SPL)');  legend('Location', 'southwest');
    title('Echo of a facing panel at 3 m (Step 2 link budget)');
    nexttile;  y = 10 * log10(double(D(1).R.prof_c) / max(D(1).R.prof_c));
    k = find(strcmp({CS{D(1).o}.kind}, 'single') & [CS{D(1).o}.pos] == 1 & [CS{D(1).o}.d] == p.req.dist_a(2));
    plot(r_prof - CS{D(1).o}(k).r, y, 'k');  grid on;  hold on;
    yline(p.req.peak_goal, '--', 'Color', 'r', 'LineWidth', 1);  xlim([-0.15 0.15]);  ylim([-40 3]);
    xlabel('Distance from the mirror point (m)');  ylabel('Echo (dB; 0 dB = peak)');
    title(sprintf('%s, view centre at 3 m: range profile (red dashed: -10 dB goal)', D(1).name), 'Interpreter', 'none');
    sgtitle(sprintf('Chirp: %g ms sweep over the active band, cosine edges %.0f %% of the chirp', ...
        1e3 * T, 100 * alpha), 'FontSize', 10, 'Interpreter', 'none');
    plots.save_figure(fig, out, 'step6_chirp');
    fig = plots.new_figure(2000, 700);  tl = tiledlayout(2, ceil(nd / 2), 'TileSpacing', 'tight');
    for i = 1:nd
        nexttile;  imagesc(ah, D(i).R.ad_r, D(i).R.ad);  axis xy;  clim(p.conv.echo_db);  hold on;
        plot([0 0], D(i).R.ad_true, 'wx', 'MarkerSize', 8, 'LineWidth', 1.5);
        title(D(i).name, 'Interpreter', 'none', 'FontSize', 9);
    end
    title(tl, sprintf(['Horizontal angle against distance through two panels 10 cm apart at the view centre ' ...
        '(0.8 and 0.9 m), at the vertical angle of their mirror points (%.1f deg), self-noise. x: true positions.'], ...
        D(1).R.ad_e), 'FontSize', 10);
    xlabel(tl, 'Horizontal angle (deg)');  ylabel(tl, 'Distance (m)');
    cb = colorbar;  cb.Layout.Tile = 'east';  cb.Label.String = 'Echo (dB; 0 dB = strongest)';
    plots.save_figure(fig, out, 'step6_angle_distance');
    fam = unique({D.family}, 'stable');  col = lines(numel(fam));
    style = @(i) {ternary(D(i).o == 1, '-o', '--o'), 'Color', col(strcmp(fam, D(i).family), :), 'DisplayName', D(i).name};
    lab = {'Worst direction error (deg)', 'Worst distance error (cm)', 'Worst unwanted peak (dB)', 'Worst side peak in distance (dB)'};
    lim = [p.req.dir_err, 100 * p.req.dist_err, p.req.peak_limit, p.req.peak_limit];
    fig = plots.new_figure(1700, 450);  tl = tiledlayout(1, 4, 'TileSpacing', 'compact');
    for k = 1:4
        nexttile; hold on; grid on;
        for i = 1:nd
            sc = unique([D(i).R.spread.scale]);
            y  = arrayfun(@(v) spread_worst(D(i).R.spread([D(i).R.spread.scale] == v), k), sc);
            st = style(i);  plot(sc, y, st{:});
        end
        set(gca, 'XScale', 'log');  xticks(scales);  xlabel('Spread, times the Step 2 size');  ylabel(lab{k});
        yline(lim(k), '--', 'Color', 'r', 'HandleVisibility', 'off');
        yl = [min([ylim, lim(k)]), max([ylim, lim(k)])];  ylim(yl + [-1 1] * 0.05 * diff(yl));
    end
    legend('Location', 'eastoutside', 'Interpreter', 'none');
    title(tl, sprintf(['Microphone spreads: worst of 10 boards, panels at the view centre and the top-right corner ' ...
        'at 3 m. Red dashed line: Step 1 limit. Each line ends at the first size that fails, or at %g.'], scales(end)), 'FontSize', 10);
    plots.save_figure(fig, out, 'step6_spreads');
end
fprintf('Step 6: %d designs (%.0f min). Results in %s\n', nd, toc(t0) / 60, out);

%% Local functions
function rf = mirror(ctr, t, Lf, f)
    % A facing panel centred at ctr: the transmitter's mirror image img in its
    % plane, and the mirror point m, where the path from t to the array centre
    % meets the panel (true direction u, distance r). Echo level Lf at f.
    nr  = -ctr / norm(ctr);  img = t - 2 * ((t - ctr) * nr') * nr;
    m   = img - ((img - ctr) * nr') / (img * nr') * img;
    rf  = struct('img', img, 'q', [], 'u', m / norm(m), 'r', norm(m), 'L', Lf, 'f', f);
end

function [s, fi] = sent_chirp(alpha, ctx, band)
    % The sent chirp, a linear sweep over the band, with cosine edges over the
    % share alpha of its length (half at each end); fi: frequency at each sample.
    t  = (0:round(ctx.T * ctx.fs) - 1)' / ctx.fs;  B = diff(band);
    fi = band(1) + B / ctx.T * t;
    s  = sin(2 * pi * (band(1) * t + B / (2 * ctx.T) * t.^2));
    te = alpha * ctx.T / 2;  w = ones(size(t));
    if te > 0
        a = t < te;  w(a) = 0.5 * (1 - cos(pi * t(a) / te));
        b = t > ctx.T - te;  w(b) = 0.5 * (1 - cos(pi * (ctx.T - t(b)) / te));
    end
    s = s .* w;
end

function x = echoes(pos, refl, alpha, ctx, band, ct)
    % Microphone signals [Pa] of the reflectors refl and the direct sound, for
    % microphones at pos and the speed of sound ct. Each echo is the chirp
    % scaled at every instant to its level at that frequency (level at the
    % array centre, 1/distance at each microphone). Direct sound: the on-axis
    % level (as Step 2, before any off-axis loss), 1/distance from the transmitter.
    p = ctx.p;  n = ctx.n;  [s, fi] = sent_chirp(alpha, ctx, band);  pad = @(v) [v; zeros(n - numel(v), 1)];
    r = [zeros(size(pos, 1), 1), pos];  x = zeros(size(pos, 1), n);
    for k = 1:numel(refl)
        a = sqrt(2) * 20e-6 * 10.^(interp1(refl(k).f, refl(k).L, fi) / 20);
        if isempty(refl(k).q)                               % mirror image
            dm = vecnorm(r - refl(k).img, 2, 2);  tau = dm / ct;  g = norm(refl(k).img) ./ dm;
        else                                                % point reflector
            tau = acoustics.delay_echo(pos, p.tx.pos, refl(k).q, ct);  g = norm(refl(k).q) ./ vecnorm(r - refl(k).q, 2, 2);
        end
        x = x + g .* acoustics.simulate(pad(a .* s), ctx.fs, tau);
    end
    on = @(f) interp1(p.tx.resp_f, p.tx.resp_db(1, :), f);
    a  = sqrt(2) * 20e-6 * 10.^((on(fi) - max(on(linspace(band(1), band(2), 13))) + p.req.level_a) / 20);
    dd = vecnorm(r - p.tx.pos, 2, 2);
    x  = x + acoustics.simulate(pad(a .* s), ctx.fs, dd / ct) ./ dd;
end

function x = cut(x, ctx)
    % Samples before the direct sound has ended are not used.
    x(:, (0:ctx.n - 1) / ctx.fs < ctx.t_cut, :) = 0;
end

function P = device_map(x, fs, s, tau, band)
    % Echo power at each cell as the device computes it: each microphone's
    % correlation with the chirp (positive frequencies of the band, as
    % acoustics.echo_map), shifted down by the band centre, sampled at 4 fs,
    % read at the echo time by linear interpolation and turned back by the
    % band-centre phase; averaged over the microphones. One column per signal.
    [nm, n, ns] = size(x);  N = 4 * n;
    X = fft(x, [], 2);  Sc = fft(s(:).', n);
    k = (0:floor(n / 2))';  k = k(k * fs / n >= band(1) & k * fs / n <= band(2));
    w = conj(Sc(k + 1)) / sum(abs(Sc(k + 1)).^2);
    k0 = round(mean(band) / (fs / n));
    Zf = zeros(nm, N, ns);  Zf(:, mod(k - k0, N) + 1, :) = X(:, k + 1, :) .* w;
    z  = N * ifft(Zf, [], 2);                               % baseband correlation at 4 fs
    ti = tau * 4 * fs;  i0 = floor(ti);  a = ti - i0;  i0 = mod(i0, N);  i1 = mod(i0 + 1, N);
    ph = exp(1j * 2 * pi * k0 * fs / n * tau);  rows = repmat((1:nm)', 1, size(tau, 2));
    P  = zeros(size(tau, 2), ns);
    for j = 1:ns
        zj = z(:, :, j);
        v  = (1 - a) .* zj(rows + nm * i0) + a .* zj(rows + nm * i1);
        P(:, j) = abs(sum(v .* ph, 1) / nm).^2;
    end
end

function pr = range_profile(x, pos, u, r_prof, alpha, ctx, band)
    % Range profile along direction u.
    p  = ctx.p;
    pr = device_map(x, ctx.fs, sent_chirp(alpha, ctx, band), acoustics.delay_echo(pos, p.tx.pos, r_prof * u, p.c), band);
end

function r = range_measures(pr, r_prof, cs, rise)
    % Measures of one case read on its range profile; the angle-map fields are
    % filled by the caller (NaN for an echo pair).
    r = struct('kind', cs.kind, 'pos', cs.pos, 'd', cs.d, 'r', cs.r, 'found', NaN(size(cs.r)), 'err', NaN(size(cs.r)), ...
        'width', NaN, 'side', NaN, 'dip', NaN, 'error', NaN, 'width_h', NaN, 'width_v', NaN, 'unwanted', NaN, ...
        'above', NaN, 'pk', [NaN NaN]);
    if strcmp(cs.kind, 'pair')                              % the peak nearest each panel
        for k = 1:2, r.found(k) = measures.peak1d(r_prof, pr, cs.r(k)); end
        r.dip = measures.dip(r_prof, 10 * log10(pr), cs.r(1), cs.r(2));
    else                                                    % the highest point, as the device shows it
        [~, k] = max(pr);  r.found = r_prof(k);
        r.width = measures.width1d(r_prof, pr, r.found);  r.side = measures.side1d(r_prof, pr, r.found, rise);
    end
    r.err = r.found - cs.r;
end

function r = read_case(x, L, cs, amap, r_prof, alpha, ctx, band, S)
    % Distance error, side peak, direction error and unwanted peak of one
    % single-panel case (spreads, speed of sound).
    q = range_measures(range_profile(x, L.pos, cs.u, r_prof, alpha, ctx, band), r_prof, cs, S.min_rise);
    m = measures.ideal(measures.map_resp(amap(x, q.found), S), cs.u(2:3), S);
    r = struct('scale', 0, 'board', 0, 'c', 0, 'd', cs.d, 'pos', cs.pos, 'error', m.error, 'err', q.err, ...
        'unwanted', m.unwanted, 'side', q.side);
end

function ok = spread_ok(rs, p)
    % Every limit for the boards of one spread size ('none' passes).
    u = [rs.unwanted];  sd = [rs.side];
    ok = all([rs.error] <= p.req.dir_err) && all(abs([rs.err]) <= p.req.dist_err) && ...
         all(isnan(u) | u <= p.req.peak_limit) && all(isnan(sd) | sd <= p.req.peak_limit);
end

function y = spread_worst(rs, k)
    switch k
        case 1, y = max([rs.error]);
        case 2, y = 100 * max(abs([rs.err]));
        case 3, y = max([rs.unwanted]);
        case 4, y = max([rs.side]);
    end
end

function draw_design(name, R, figA, figP, cs_all, Ad, Ed, sd, S, V, p, r_prof, out)
    % Angle maps of every single panel (rows 0.8, 3 and 4 m) and range profiles
    % of every single panel and echo pair, of one design.
    nstd = size(V.pos_s, 1);  sg = find(strcmp({cs_all.kind}, 'single'));  rc = R.case;
    show = @(G) reshape(10 * log10(max(feval(measures.map_resp(double(G), S), sd) / max(G(:)), 1e-12)), size(Ad));
    fig = plots.new_figure(2700, 760);  tl = tiledlayout(3, nstd, 'TileSpacing', 'tight');
    for q = 1:numel(sg)
        r = rc(sg(q));  nexttile;  [a0, e0] = geom.angles(cs_all(sg(q)).u(2:3));
        plots.verif_map(Ad, Ed, show(figA{q}), p, V, [a0 e0], r.pk);  clim(p.conv.echo_db);
        title(sprintf('%s: %s', V.pos_name{r.pos}, db_text(r.unwanted, 'no unwanted peak')), 'FontSize', 8);
        xlabel('');  ylabel(ternary(r.pos == 1, sprintf('%g m', r.d), ''));
    end
    title(tl, sprintf(['%s: one facing panel at each standard position, self-noise; map at the distance found. ' ...
        'Tile title: highest unwanted peak, in dB below the main peak. x: mirror point, o: peak found, white line: camera image.'], ...
        name), 'Interpreter', 'none', 'FontSize', 10);
    xlabel(tl, 'Horizontal angle (deg)');  ylabel(tl, 'Vertical angle (deg)');
    cb = colorbar;  cb.Layout.Tile = 'east';  cb.Label.String = 'Echo (dB; 0 dB = main peak)';
    plots.save_figure(fig, out, ['step6_maps_' name]);
    fig = plots.new_figure(2700, 1100);  tl = tiledlayout(5, nstd, 'TileSpacing', 'tight');
    for k = [sg, find(strcmp({cs_all.kind}, 'pair'))]
        r = rc(k);  nexttile;  y = 10 * log10(max(double(figP{k}) / max(figP{k}), 1e-12));
        plot(r_prof, y, 'k');  grid on;  hold on;
        for v = r.r, xline(v, '--', 'Color', 'r', 'LineWidth', 1); end
        xlim([r.r(1) - 0.15, r.r(end) + 0.15]);  ylim([-40 3]);
        if strcmp(r.kind, 'pair')
            title(sprintf('%s: dip %s', V.pos_name{r.pos}, db_text(r.dip, 'not separated')), 'FontSize', 8);
            ylabel(ternary(r.pos == 1, sprintf('pair %g-%g m', r.d, r.d + 0.1), ''));
        else
            title(sprintf('%s: side peak %s', V.pos_name{r.pos}, db_text(r.side, 'none')), 'FontSize', 8);
            ylabel(ternary(r.pos == 1, sprintf('%g m', r.d), ''));
        end
    end
    title(tl, sprintf(['%s: range profiles along each mirror-point direction, self-noise. Rows: one panel at 0.8, 3 and 4 m; ' ...
        'two panels 10 cm apart. Red dashed: true distances. Level in dB; 0 dB = highest point.'], name), ...
        'Interpreter', 'none', 'FontSize', 10);
    xlabel(tl, 'Distance (m)');
    plots.save_figure(fig, out, ['step6_profiles_' name]);
end

function v = val(x, none), if isnan(x), v = none; else, v = x; end, end
function s = db_text(x, none), if isnan(x), s = none; else, s = sprintf('%.1f dB', x); end, end
function v = dip_text(d), if any(isnan(d)), v = 'not separated'; else, v = min(d); end, end
function y = ternary(c, a, b), if c, y = a; else, y = b; end, end
