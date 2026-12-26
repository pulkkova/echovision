%STEP5_PASSIVE_VERIFICATION Step 5 of the Phase 1 plan: real passive maps of
%   every shortlisted design.
%   Run from any folder:  run('simulation/scripts/step5_passive_verification.m')
%   ECHOVISION_STEP5_ONLY=<family>_o<option> runs one design only (a preview).
%   Each design is saved to results/step5/cases/<family>_o<option>.mat with
%   every input that shapes its cases; a saved design with the same inputs is
%   loaded, not run again. Its figures are drawn when it is run. The window
%   and aiming distance are saved the same way, to results/step5/cases/settings.mat.
%   Writes to simulation/results/step5/:
%     step5_window      noise-only map variation against the window, 10 noise records (P10)
%     step5_focus       the 0.5 m pairs with each aiming distance tried (P7, P8)
%     step5_settings    window, aiming distance, map step of the device, speed of sound
%     step5_single      one source at every standard position and the worst
%                       outside direction: widths, unwanted peak (V2), direction
%                       error at each input SNR (P6), contrast (P9)
%     step5_pairs       two sources 30 deg apart (P7) and their level difference (P8)
%     step5_noise       noise-only map: floor and variation (P10)
%     step5_spreads     microphone gain, phase and position spreads, doubled until a limit fails
%     step5_sound_speed direction error with the true speed of sound in the room (18-25 C, 20-80 % humidity)
%     step5_load        operations per second against the ARM and the FPGA (S1)
%     step5_summary     every requirement of every design: worst value, pass
%   Figures: step5_maps_<design>, step5_pairs_<design>, step5_noise,
%   step5_spreads, step5_window (values in the CSVs).

clear; close all;  t0 = tic;
sim = fileparts(fileparts(mfilename('fullpath')));
addpath(sim);
p   = parameters();  S = measures.settings(p);  V = S.V;
out = fullfile(sim, 'results', 'step5');  cdir = fullfile(out, 'cases');
if ~exist(cdir, 'dir'), mkdir(cdir); end
make_png = ~strcmp(getenv('ECHOVISION_NO_PLOTS'), '1');
fs  = p.chain.fs;

%% 1. Designs: the Step 4 shortlist, each layout as Step 4 saved it
T4 = readtable(fullfile(sim, 'results', 'step4', 'step4_shortlist.csv'), 'TextType', 'string');
T4 = T4(T4.status == "shortlisted", :);
D = struct('name', {}, 'family', {}, 'o', {}, 'L', {}, 'worst', {});
for i = 1:height(T4)
    o = find(T4.option(i) == ["20 kHz", "15 kHz"]);  fam = char(T4.family(i));
    C = load(fullfile(sim, 'results', 'step4', 'cases', sprintf('%s_%d_o%d.mat', fam, T4.integer(i), o)), 'R');
    L = C.R.rot(strcmp({C.R.rot.name}, T4.rotation(i))).L;
    W = readtable(fullfile(sim, 'results', 'step4', sprintf('step4_card_%s_o%d_sources.csv', fam, o)));
    [~, j] = max(W.unwanted_dB);                         % worst source direction of the design card
    D(end + 1) = struct('name', sprintf('%s_o%d', fam, o), 'family', fam, 'o', o, 'L', L, ...
        'worst', geom.dircos(W.source_a_deg(j), W.source_e_deg(j))); %#ok<SAGROW>
end
only = getenv('ECHOVISION_STEP5_ONLY');
if ~isempty(only), D = D(strcmp({D.name}, only)); assert(~isempty(D), 'no design %s', only); end
nd = numel(D);
band = @(o) [p.req.passive_lo, p.req.f_upper(o)];
spec = {'flat', 'falling'};  dist = p.req.dist_p;  snr = p.req.input_snr;
PR   = pairs(V, p);  nstd = size(V.pos_s, 1);
maps = @(xs, tau, o) reshape(acoustics.beamform(xs, fs, tau, band(o)), [S.grid_n, size(xs, 3)]);
in_view_db = @(G) 10 * log10(G(S.in_view));

%% 2. Settings, each fixed once for every design
% Saved to cases/settings.mat with every input that shapes them; loaded when
% those inputs are the same.
T_try  = [0.025 0.05 0.1 0.2];  seeds = 2:11;
rf_try = [Inf, 1 / mean(1 ./ dist)];  a_pr = 10^(-p.req.pair_snr / 20);
key = struct('designs', {{D.name}}, 'L', {{D.L}}, 'T_try', T_try, 'seeds', seeds, 'rf_try', rf_try, ...
    'fs', fs, 'c', p.c, 'PR', PR, 'req', p.req, 'mic', p.mic, 'method', p.method);
sfile = fullfile(cdir, 'settings.mat');  Z = struct();
if isfile(sfile), Z = load(sfile); end
saved = isfield(Z, 'key') && isequal(Z.key, key);

% Window (P10): the shortest whose noise-only map varies by at most 1 dB for
% every design and each of 10 fixed noise records. The noise is independent
% between microphones, so the aiming distance does not change this test.
if saved
    winT = Z.winT;  T = Z.T;
else
    winT = cell(0, 5);
    for T = T_try
        n = round(T * fs);  ok = true;
        for i = 1:nd
            z = zeros(p.req.n_mics, n, numel(seeds));
            for r = 1:numel(seeds), rng(seeds(r), 'twister');  z(:, :, r) = acoustics.band_noise(n, fs, band(D(i).o)); end
            G = maps(z, steering(D(i).L, Inf, S, p.c), D(i).o);
            v = arrayfun(@(r) measures.variation(in_view_db(G(:, :, r))), 1:numel(seeds));
            winT(end + 1, :) = {D(i).name, 1e3 * T, min(v), max(v), all(v <= p.req.noise_var)}; %#ok<SAGROW>
            ok = ok && all(v <= p.req.noise_var);
        end
        if ok, break; end
    end
    winT = cell2table(winT, 'VariableNames', {'design', 'window_ms', 'variation_min_dB', 'variation_max_dB', 'meets_P10'});
    assert(ok, 'no window up to %.0f ms meets P10', 1e3 * T_try(end));
end
writetable(winT, fullfile(out, 'step5_window.csv'));
n = round(T * fs);  ctx = struct('n', n, 'fs', fs, 'p', p);
fprintf('Window: %.0f ms (%.1f min)\n', 1e3 * T, toc(t0) / 60);

% Aiming distance: plane-wave steering (aimed at infinity) first. If any 0.5 m
% pair fails P7 or P8, the maps are aimed at the distance whose curvature
% 1/r is the mean of 1/0.5 m and 1/5 m: the curvature error is then equal and
% smallest at both ends of the range.
if saved
    focT = Z.focT;  rf = Z.rf;
else
    focT = cell(0, 10);
    for rf = rf_try
        ok = true;
        for i = 1:nd
            rng(2, 'twister');  nz = acoustics.band_noise(n, fs, band(D(i).o));
            [xs, meta] = pair_signals(D(i).L, PR, dist(1), spec, [0, p.req.pair_low], ctx, band(D(i).o), []);
            G = maps(xs + a_pr * nz, steering(D(i).L, rf, S, p.c), D(i).o);
            for q = 1:numel(meta)
                r = pair_measures(G(:, :, q), PR(meta(q).j).s, S, meta(q).lv, p);  pass = pair_ok(r, p);
                focT(end + 1, :) = {aim_text(rf), D(i).name, meta(q).d, meta(q).spec, PR(meta(q).j).name, meta(q).lv, ...
                    val(r.dip, 'not separated'), max(r.err), r.rel, pass}; %#ok<SAGROW>
                ok = ok && pass;
            end
        end
        if ok, break; end
    end
    focT = cell2table(focT, 'VariableNames', {'aimed_at', 'design', 'distance_m', 'spectrum', 'pair', ...
        'second_level_dB', 'dip_dB', 'largest_peak_error_deg', 'level_error_dB', 'meets_P7_P8'});
    save(sfile, 'key', 'winT', 'T', 'focT', 'rf');
end
writetable(focT, fullfile(out, 'step5_focus.csv'));
fprintf('Aimed at %s (%.1f min)\n', aim_text(rf), toc(t0) / 60);

%% 3. Cases of every design
rng(1, 'twister');  U = 2 * rand(p.req.n_mics, 4, 10) - 1;  % 10 boards: evenly spread errors, the same for every design
scales = 2.^(0:4);                                        % spread sizes tried, times the Step 2 size
c_T    = acoustics.sound_speed(p.req.temp, p.req.rh);     % slowest (18 C, 20 %) and fastest (25 C, 80 %) speed of sound in the room
common = struct('T', T, 'rf', rf, 'fs', fs, 'c', p.c, 'c_T', c_T, 'U', U, 'scales', scales, 'spec', {spec}, ...
    'pos_s', V.pos_s, 'PR', PR, 'req', p.req, 'mic', p.mic, 'method', p.method, 'noise_seed', 2);
if make_png, [Ad, Ed] = geom.display_grid(V, p);  sd = geom.dircos(Ad(:), Ed(:)); end
for i = 1:nd
    L = D(i).L;  o = D(i).o;
    setting = common;  setting.L = L;  setting.worst = D(i).worst;  setting.band = band(o);
    file = fullfile(cdir, [D(i).name '.mat']);
    if isfile(file)
        Z = load(file);
        if isequal(Z.setting, setting), D(i).R = Z.R;  fprintf('%s: loaded\n', D(i).name);  continue; end
    end
    t1 = tic;  tau = steering(L, rf, S, p.c);  R = struct();
    rng(2, 'twister');  nz = acoustics.band_noise(n, fs, band(o));       % one noise record, the same for every case
    Pn = maps(nz, tau, o);
    R.noise_floor = measures.noise_floor(Pn(S.in_view));  R.noise_var = measures.variation(in_view_db(Pn));
    R.noise_map = single(Pn);
    % One source at every standard position and in the worst outside direction.
    src = [V.pos_s; D(i).worst];  xs = [];  meta = zeros(0, 3);
    for d = 1:2
        for k = 1:2
            for j = 1:size(src, 1)
                xs = cat(3, xs, mic_signals(L, {source(src(j, :), dist(d), 0, 'all')}, ctx, band(o), spec{k}, p.c, []));
                meta(end + 1, :) = [d k j]; %#ok<SAGROW>
            end
        end
    end
    Ps = maps(xs, tau, o);
    is_std = meta(:, 3) <= nstd;  jn = cumsum(is_std);
    Cx = maps(xs(:, :, is_std) + nz, tau, o) - Ps(:, :, is_std) - Pn;   % sound-noise cross parts
    R.single = struct([]);  fig_maps = cell(1, size(meta, 1));
    for q = 1:size(meta, 1)
        d = meta(q, 1);  k = meta(q, 2);  j = meta(q, 3);
        m = measures.ideal(measures.map_resp(Ps(:, :, q), S), src(j, :), S);
        r = struct('d', dist(d), 'spec', spec{k}, 'pos', j, 's', src(j, :), 'unwanted', m.unwanted, ...
                   'width_h', m.width_h, 'width_v', m.width_v, 'error_clean', m.error, ...
                   'peak_clean', 10 * log10(m.peak), 'pk', [m.peak_a m.peak_e]);
        r.error = NaN(1, numel(snr));  r.peak = r.error;  r.contrast = NaN;
        if is_std(q)                                       % noise cases at the standard positions
            for s = 1:numel(snr)
                a  = 10^(-snr(s) / 20);                    % noise amplitude for this input SNR
                mq = measures.ideal(measures.map_resp(Ps(:, :, q) + a^2 * Pn + a * Cx(:, :, jn(q)), S), src(j, :), S);
                r.error(s) = mq.error;  r.peak(s) = 10 * log10(mq.peak);
            end
            r.contrast = measures.contrast(r.peak(snr == 0), R.noise_floor);   % 0 dB SNR: the noise is Pn itself
        else                                               % outside the view: no width
            r.width_h = NaN;  r.width_v = NaN;
        end
        R.single = [R.single, r];  fig_maps{q} = Ps(:, :, q);
    end
    clear Ps Cx;
    fprintf('%s: single sources (%.1f min)\n', D(i).name, toc(t1) / 60);
    % Two sources 30 deg apart, equal and 6 dB lower, at 20 dB input SNR.
    [xs, meta] = pair_signals(L, PR, dist, spec, [0, p.req.pair_low], ctx, band(o), []);
    G = maps(xs + a_pr * nz, tau, o);  R.pair = struct([]);
    for q = 1:numel(meta)
        r = pair_measures(G(:, :, q), PR(meta(q).j).s, S, meta(q).lv, p);
        r.d = meta(q).d;  r.spec = meta(q).spec;  r.pair = PR(meta(q).j).name;  r.level = meta(q).lv;
        R.pair = [R.pair, r];
    end
    fprintf('%s: pairs (%.1f min)\n', D(i).name, toc(t1) / 60);
    if make_png, draw_design(D(i).name, R, fig_maps, G, Ad, Ed, sd, S, V, p, PR, dist, spec, out); end
    clear G fig_maps;
    % Spreads: 10 boards, the spread doubled from the Step 2 size until a limit fails.
    R.spread = struct([]);  R.spread_max = 0;
    for sc = scales
        xs = [];
        for b = 1:size(U, 3)
            B = struct('g', 10.^(sc * p.mic.gain_spread * U(:, 1, b) / 20), ...
                       'phi', deg2rad(sc * p.mic.phase_spread * U(:, 2, b)), 'dpos', sc * p.mic.pos_spread * U(:, 3:4, b));
            for j = [1 6]                                 % centre and top-right corner, 5 m, flat
                xs = cat(3, xs, mic_signals(L, {source(V.pos_s(j, :), dist(2), 0, 'all')}, ctx, band(o), 'flat', p.c, B));
            end
            xs = cat(3, xs, pair_signals(L, PR(1), dist(2), {'flat'}, p.req.pair_low, ctx, band(o), B));
        end
        G = maps(xs, tau, o);  rs = struct([]);
        for b = 1:size(U, 3)
            m1 = measures.ideal(measures.map_resp(G(:, :, 3 * b - 2), S), V.pos_s(1, :), S);
            m6 = measures.ideal(measures.map_resp(G(:, :, 3 * b - 1), S), V.pos_s(6, :), S);
            pm = pair_measures(G(:, :, 3 * b), PR(1).s, S, p.req.pair_low, p);
            rs = [rs, struct('scale', sc, 'board', b, 'unwanted', [m1.unwanted, m6.unwanted], ...
                'error', [m1.error, m6.error], 'pair_err', max(pm.err), 'dip', pm.dip, 'rel', pm.rel)]; %#ok<AGROW>
        end
        R.spread = [R.spread, rs];
        if ~spread_ok(rs, p), break; end
        R.spread_max = sc;
    end
    clear G xs;
    fprintf('%s: spreads (%.1f min)\n', D(i).name, toc(t1) / 60);
    % Speed of sound: processing with 343 m/s, true speed of sound, slowest and fastest in the room.
    xs = [];  meta = zeros(0, 3);
    for t = 1:numel(c_T)
        for d = 1:2
            for j = [1 6]
                xs = cat(3, xs, mic_signals(L, {source(V.pos_s(j, :), dist(d), 0, 'all')}, ctx, band(o), 'flat', c_T(t), []));
                meta(end + 1, :) = [t d j]; %#ok<SAGROW>
            end
        end
    end
    G = maps(xs, tau, o);  R.speed = struct([]);
    for q = 1:size(meta, 1)
        m = measures.ideal(measures.map_resp(G(:, :, q), S), V.pos_s(meta(q, 3), :), S);
        R.speed = [R.speed, struct('c', c_T(meta(q, 1)), 'd', dist(meta(q, 2)), 'pos', meta(q, 3), 'error', m.error)];
    end
    clear G xs;
    R.minutes = toc(t1) / 60;  D(i).R = R;
    save(file, 'R', 'setting');
    fprintf('%s: done (%.1f min)\n', D(i).name, R.minutes);
end

%% 4. Tables (NaN never printed: 'none' = no unwanted peak, 'not separated' =
%  one peak for two sources, 'unresolved' = no half-power point, empty = not measured)
pos_name = [V.pos_name; {'worst outside'}];
X = cell(0, 15);
for i = 1:nd
    for r = D(i).R.single
        wn = ternary(r.pos <= nstd, 'unresolved', '');
        X(end + 1, :) = {D(i).name, r.d, r.spec, pos_name{r.pos}, val(r.unwanted, 'none'), val(r.width_h, wn), ...
            val(r.width_v, wn), r.error_clean, val(r.error(1), ''), val(r.error(2), ''), val(r.error(3), ''), ...
            r.peak_clean, val(r.peak(1), ''), val(r.contrast, ''), D(i).R.noise_floor}; %#ok<SAGROW>
    end
end
Ts = cell2table(X, 'VariableNames', {'design', 'distance_m', 'spectrum', 'position', 'unwanted_dB', ...
    'width_h_deg', 'width_v_deg', 'error_no_noise_deg', 'error_snr0_deg', 'error_snr10_deg', 'error_snr20_deg', ...
    'peak_no_noise_dB', 'peak_snr0_dB', 'contrast_snr0_dB', 'noise_floor_dB'});
writetable(Ts, fullfile(out, 'step5_single.csv'));
X = cell(0, 11);
for i = 1:nd
    for r = D(i).R.pair
        X(end + 1, :) = {D(i).name, r.d, r.spec, r.pair, r.level, r.err(1), r.err(2), val(r.dip, 'not separated'), ...
            r.rel, r.peak(1), r.peak(2)}; %#ok<SAGROW>
    end
end
writetable(cell2table(X, 'VariableNames', {'design', 'distance_m', 'spectrum', 'pair', 'second_level_dB', ...
    'error_1_deg', 'error_2_deg', 'dip_dB', 'level_error_dB', 'peak_1_dB', 'peak_2_dB'}), fullfile(out, 'step5_pairs.csv'));
win_max = arrayfun(@(d) winT.variation_max_dB(strcmp(winT.design, d.name) & winT.window_ms == 1e3 * T), D);
writetable(table({D.name}', arrayfun(@(d) d.R.noise_floor, D)', arrayfun(@(d) d.R.noise_var, D)', win_max', ...
    'VariableNames', {'design', 'noise_floor_dB', 'variation_dB', 'variation_worst_of_10_records_dB'}), ...
    fullfile(out, 'step5_noise.csv'));
X = cell(0, 9);
for i = 1:nd
    for r = D(i).R.spread
        X(end + 1, :) = {D(i).name, r.scale, r.board, val(r.unwanted(1), 'none'), val(r.unwanted(2), 'none'), ...
            max(r.error), r.pair_err, val(r.dip, 'not separated'), r.rel}; %#ok<SAGROW>
    end
end
writetable(cell2table(X, 'VariableNames', {'design', 'scale', 'board', 'unwanted_centre_dB', 'unwanted_corner_dB', ...
    'error_deg', 'pair_error_deg', 'pair_dip_dB', 'level_error_dB'}), fullfile(out, 'step5_spreads.csv'));
X = cell(0, 5);
for i = 1:nd
    for r = D(i).R.speed
        X(end + 1, :) = {D(i).name, r.c, r.d, pos_name{r.pos}, r.error}; %#ok<SAGROW>
    end
end
writetable(cell2table(X, 'VariableNames', {'design', 'true_speed_m_s', 'distance_m', 'position', 'error_deg'}), ...
    fullfile(out, 'step5_sound_speed.csv'));

%% 5. Processing load (S1): delay-and-sum at the device's map step, 20 kHz band (the larger)
w = [arrayfun(@(d) min([d.R.single.width_h]), D), arrayfun(@(d) min([d.R.single.width_v]), D)];
w_min = min(w);                                            % narrowest main response of any map
step  = w_min / 4;
n_dir = (2 * ceil(V.a_max / step) + 1) * (2 * ceil(V.e_max / step) + 1);
f_dev = (0:floor(n / 2)) * fs / n;
n_f   = nnz(f_dev >= p.req.passive_lo & f_dev <= max(p.req.f_upper));
% Per microphone, direction and tone: one complex multiply-add, plus one complex
% multiply that makes the next steering factor from the last (E = E*dE, as
% acoustics.beamform): 8 real multiply-adds. Stored factors (16 bits per part) would need 456 MB per map.
ops   = p.req.rate_p * (8 * p.req.n_mics * n_dir * n_f + p.req.n_mics * 2.5 * n * log2(n));   % multiply-adds per second
arm   = p.zybo.arm_clk * p.zybo.arm_cores * p.zybo.arm_mac;   % theoretical peak
arm_u = p.zybo.arm_usable * arm;                          % what real code reaches
fpga  = (p.zybo.dsp - p.zybo.dsp_filters) * p.chain.f_logic;
if ops <= arm_u
    verdict = 'the ARM is enough';    t_map = ops / p.req.rate_p / arm_u;
else
    verdict = 'the FPGA must help';   t_map = ops / p.req.rate_p / fpga;   % the FPGA multipliers do the sums
end
delay = t_map + 1 / 30;                                    % plus one camera frame at 30 frames/s
meets_S1 = t_map <= 1 / p.req.rate_p && delay <= p.req.delay_p;
writetable(table(step, n_dir, n_f, max(p.req.f_upper) / 1e3, ops, arm, arm_u, fpga, ops / fpga, {verdict}, t_map, delay, meets_S1, ...
    'VariableNames', {'map_step_deg', 'directions', 'frequencies', 'band_top_kHz', 'multiply_adds_per_s', ...
    'arm_peak_per_s', 'arm_usable_per_s', 'fpga_per_s', 'fpga_share_needed', 'verdict', 'time_per_map_s', ...
    'delay_s', 'meets_S1'}), fullfile(out, 'step5_load.csv'));
writetable(cell2table({
    'window', sprintf('%.0f ms', 1e3 * T), 'shortest that meets P10 for every design and each of 10 noise records';
    'aiming distance', aim_text(rf), 'plane wave if every 0.5 m pair meets P7 and P8; else the distance with equal curvature error at 0.5 and 5 m';
    'map step of the device', sprintf('%.2f deg', step), 'a quarter of the narrowest main response: a peak between points loses at most about 0.4 dB';
    'speed of sound in the processing', sprintf('%g m/s', p.c), 'fixed; the true speed follows the room (step5_sound_speed)'}, ...
    'VariableNames', {'setting', 'value', 'rule'}), fullfile(out, 'step5_settings.csv'));

%% 6. Summary: every requirement of every design, worst value and pass
X = cell(0, 4);
for i = 1:nd
    R = D(i).R;  sg = R.single;  in = [sg.pos] <= nstd;  pr = R.pair;
    sp = R.spread([R.spread.scale] == 1);  pe = arrayfun(@(r) max(r.err), pr);
    u_in = max([sg(in).unwanted]);  u_out = max([sg(~in).unwanted]);
    e6 = max([sg(in).error]);  e_c = max([R.speed.error]);
    dips = [pr.dip];  rels = abs([pr.rel]);  con = min([sg(in).contrast]);
    nv = max(R.noise_var, win_max(i));
    su = max([sp.unwanted]);  se = max([sp.error]);  spe = max([sp.pair_err]);  sdp = [sp.dip];  sl = max(abs([sp.rel]));
    rows = {
        'Unwanted peak in the full-band map, standard positions (P5 per frequency: met in Step 4)', val(u_in, 'none'), isnan(u_in) || u_in <= p.req.peak_limit;
        'V2 unwanted peak from the worst outside direction', val(u_out, 'none'), isnan(u_out) || u_out <= p.req.peak_limit;
        'P6 direction error, input SNR 0, 10 and 20 dB', e6, e6 <= p.req.dir_err;
        'P6 direction error, true speed of sound, 18-25 C and 20-80 % humidity', e_c, e_c <= p.req.dir_err;
        'P7 two sources: largest peak error', max(pe), max(pe) <= p.req.pair_err;
        'P7 two sources: smallest dip', dip_text(dips), all(dips >= p.req.pair_dip);
        'P8 level difference error', max(rels), max(rels) <= p.req.rel_err;
        'P9 contrast at 0 dB input SNR', con, con >= p.req.contrast;
        'P10 noise-only variation (worst of the noise records)', nv, nv <= p.req.noise_var;
        'Spreads, Step 2 size: unwanted peak', val(su, 'none'), isnan(su) || su <= p.req.peak_limit;
        'Spreads, Step 2 size: direction error', se, se <= p.req.dir_err;
        'Spreads, Step 2 size: two-source peak error', spe, spe <= p.req.pair_err;
        'Spreads, Step 2 size: two-source dip', dip_text(sdp), all(sdp >= p.req.pair_dip);
        'Spreads, Step 2 size: level difference error', sl, sl <= p.req.rel_err;
        sprintf('Spreads: largest size meeting every limit (times the Step 2 size, up to %g tried)', scales(end)), R.spread_max, R.spread_max >= 1};
    X = [X; [repmat({D(i).name}, size(rows, 1), 1), rows]]; %#ok<AGROW>
end
writetable(cell2table(X, 'VariableNames', {'design', 'requirement', 'worst', 'pass'}), fullfile(out, 'step5_summary.csv'));

%% 7. Figures of every design together (each design's maps are drawn when it is run)
if make_png
    show = @(G) reshape(10 * log10(max(feval(measures.map_resp(double(G), S), sd), 1e-12)), size(Ad));
    fl = -10 * log10(p.req.n_mics);                       % expected noise floor [dB]
    fig = plots.new_figure(2000, 600);  tl = tiledlayout(2, ceil(nd / 2), 'TileSpacing', 'tight');
    for i = 1:nd
        nexttile;  plots.verif_map(Ad, Ed, show(D(i).R.noise_map), p, V);  clim(fl + [-1 1] * p.req.noise_var);
        title(sprintf('%s: floor %.1f dB, variation %.2f dB', D(i).name, D(i).R.noise_floor, D(i).R.noise_var), ...
            'Interpreter', 'none', 'FontSize', 8);
        xlabel('');  ylabel('');
    end
    map_labels(tl, sprintf(['Noise only, at the level of a 0 dB source, %.0f ms window. Colour scale: the expected ' ...
        'floor %.1f dB, +-%g dB. White line: camera image.'], 1e3 * T, fl, p.req.noise_var), 'Level (dB)');
    plots.save_figure(fig, out, 'step5_noise');
    % Line style of each design: one colour per family, solid 20 kHz, dashed 15 kHz.
    fam = unique({D.family}, 'stable');  col = lines(numel(fam));
    style = @(i) {ternary(D(i).o == 1, '-o', '--o'), 'Color', col(strcmp(fam, D(i).family), :), 'DisplayName', D(i).name};
    lab = {'Worst unwanted peak (dB)', 'Worst direction error (deg)', 'Smallest two-source dip (dB)', ...
        'Worst level-difference error (dB)'};
    lim = [p.req.peak_limit, p.req.dir_err, p.req.pair_dip, p.req.rel_err];
    fig = plots.new_figure(1700, 450);  tl = tiledlayout(1, 4, 'TileSpacing', 'compact');
    for k = 1:4
        nexttile; hold on; grid on;
        for i = 1:nd
            sc = unique([D(i).R.spread.scale]);
            y = arrayfun(@(c) worst_of(D(i).R.spread([D(i).R.spread.scale] == c), k), sc);
            s = style(i);  plot(sc, y, s{:});
        end
        set(gca, 'XScale', 'log');  xticks(scales);  xlabel('Spread, times the Step 2 size');  ylabel(lab{k});
        yline(lim(k), 'r--', 'HandleVisibility', 'off');
        yl = [min([ylim, lim(k)]), max([ylim, lim(k)])];  ylim(yl + [-1 1] * 0.05 * diff(yl));
    end
    legend('Location', 'eastoutside', 'Interpreter', 'none');
    title(tl, sprintf(['Microphone spreads: worst of 10 boards. Red dashed line: Step 1 limit. Each line ends at ' ...
        'the first size that fails, or at %g. A missing dip point: the two sources merged into one peak.'], scales(end)), ...
        'FontSize', 10);
    plots.save_figure(fig, out, 'step5_spreads');
    fig = plots.new_figure(700, 450);  hold on; grid on;
    for i = 1:nd
        w = winT(strcmp(winT.design, D(i).name), :);
        s = style(i);  plot(w.window_ms, w.variation_max_dB, s{:});
    end
    yline(p.req.noise_var, 'r--', 'limit (P10)', 'HandleVisibility', 'off');
    set(gca, 'XScale', 'log');  xticks(unique(winT.window_ms));
    xlabel('Window (ms)');  ylabel('Noise-only map variation, worst of 10 records (dB)');
    legend('Interpreter', 'none', 'Location', 'northeast');
    title('Noise-only map variation against the window');
    plots.save_figure(fig, out, 'step5_window');
end
fprintf('Step 5: %d designs (%.0f min). Results in %s\n', nd, toc(t0) / 60, out);

%% Local functions
function tau = steering(L, rf, S, c)
    % Delays of every scan direction: plane wave (rf = Inf) or a point at distance rf.
    u = geom.unit(S.grid_s);
    if isinf(rf), tau = acoustics.delay_far(L.pos, u, c); else, tau = acoustics.delay_near(L.pos, rf * u, c); end
end

function s = source(s0, d, level, tones)
    % A source: direction cosines s0, distance d [m], level [dB re P_ref], tones 'all', 'odd' or 'even'.
    s = struct('s', s0, 'd', d, 'level', level, 'tones', tones);
end

function x = mic_signals(L, src, ctx, band, spec, c, B)
    % Microphone signals of sources src{j}: tones at every frequency the window
    % holds, weighted by the spectrum and the microphone's average response;
    % delayed to each microphone and scaled by 1/distance (level defined at the
    % board centre); with board errors B (gain, phase, position).
    n = ctx.n;  fs = ctx.fs;  p = ctx.p;
    f = (0:floor(n / 2)) * fs / n;  f = f(f >= band(1) & f <= band(2));
    w = 10.^(interp1(log(p.mic.resp_f), p.mic.resp_db, log(f)) / 10);
    if strcmp(spec, 'falling'), w = w ./ f; end           % -3 dB per octave
    pos = L.pos;  if ~isempty(B), pos = pos + B.dpos; end
    r = [zeros(size(pos, 1), 1), pos];  t = (0:n - 1) / fs;  x = zeros(size(pos, 1), n);
    for j = 1:numel(src)
        k = 1:numel(f);
        if strcmp(src{j}.tones, 'odd'), k = 1:2:numel(f); elseif strcmp(src{j}.tones, 'even'), k = 2:2:numel(f); end
        a = sqrt(2 * w(k) / sum(w(k)) * 10^(src{j}.level / 10));   % mean square: the source level
        q = src{j}.d * geom.unit(src{j}.s);
        g = norm(q) ./ vecnorm(r - q, 2, 2);               % 1/distance, 1 at the board centre
        x = x + g .* acoustics.simulate(a * cos(2 * pi * f(k)' * t), fs, acoustics.delay_near(pos, q, c));
    end
    if ~isempty(B), x = acoustics.mic_errors(x, B.g, B.phi); end   % gain and phase of each microphone
end

function [xs, meta] = pair_signals(L, PR, dlist, spec, lvs, ctx, band, B)
    % Signals of every pair in PR at each distance, spectrum and second level:
    % the first source on the odd tones at 0 dB, the second on the even tones.
    xs = [];  meta = struct('d', {}, 'spec', {}, 'j', {}, 'lv', {});
    for d = dlist
        for k = 1:numel(spec)
            for j = 1:numel(PR)
                for lv = lvs
                    sr = {source(PR(j).s(1, :), d, 0, 'odd'), source(PR(j).s(2, :), d, lv, 'even')};
                    xs = cat(3, xs, mic_signals(L, sr, ctx, band, spec{k}, ctx.p.c, B));
                    meta(end + 1) = struct('d', d, 'spec', spec{k}, 'j', j, 'lv', lv); %#ok<AGROW>
                end
            end
        end
    end
end

function PR = pairs(V, p)
    % Four designed pairs 30 deg apart: horizontal and vertical about the
    % centre, and from the right edge midpoint and the top-right corner
    % toward the centre.
    h = p.req.pair_sep / 2;  u0 = [1 0 0];
    U = {geom.direction(-h, 0), geom.direction(h, 0);
         geom.direction(0, -h), geom.direction(0, h)};
    for j = [2 6]
        u1 = geom.unit(V.pos_s(j, :));  U(end + 1, :) = {u1, toward(u1, u0, p.req.pair_sep)}; %#ok<AGROW>
    end
    name = {'centre, horizontal', 'centre, vertical', 'right edge', 'top-right corner'};
    for j = 1:4
        s = [U{j, 1}; U{j, 2}];  PR(j).s = s(:, 2:3);  PR(j).name = name{j}; %#ok<AGROW>
        assert(all(V.inside(PR(j).s)), 'pair %d outside the view', j);
        assert(abs(acosd(U{j, 1} * U{j, 2}') - p.req.pair_sep) < 1e-9);
    end
end

function u = toward(u1, u0, ang)
    % Direction ang degrees from u1 toward u0, along the great circle.
    w = u0 - (u0 * u1') * u1;  w = w / norm(w);  u = cosd(ang) * u1 + sind(ang) * w;
end

function r = pair_measures(G, s, S, lv, p)
    % Peaks nearest the two sources, their errors and levels, the dip on the
    % great circle between the peaks (NaN: one peak), and the level error.
    resp = measures.map_resp(G, S);
    m1 = measures.ideal(resp, s(1, :), S);  m2 = measures.ideal(resp, s(2, :), S);
    r.err = [m1.error, m2.error];  r.peak = 10 * log10([m1.peak, m2.peak]);
    r.pk = [m1.peak_a m1.peak_e; m2.peak_a m2.peak_e];
    u1 = geom.direction(m1.peak_a, m1.peak_e);  u2 = geom.direction(m2.peak_a, m2.peak_e);
    sep = acosd(min(1, u1 * u2'));
    if sep < 2 * p.method.scan_step
        r.dip = NaN;
    else
        t = linspace(0, sep, ceil(sep / 0.05) + 1)';  w = u2 - (u2 * u1') * u1;  w = w / norm(w);
        u = cosd(t) * u1 + sind(t) * w;
        r.dip = measures.dip(t, 10 * log10(resp(u(:, 2:3))), 0, sep);
    end
    r.rel = measures.rel_power(r.peak(2) - r.peak(1), lv);
end

function ok = pair_ok(r, p)
    % P7 and P8 for one pair: separated with a deep enough dip, peaks near
    % their sources, level difference right.
    ok = r.dip >= p.req.pair_dip && max(r.err) <= p.req.pair_err && abs(r.rel) <= p.req.rel_err;
end

function ok = spread_ok(rs, p)
    % Every limit for the boards of one spread size ('none' unwanted peak passes).
    u = [rs.unwanted];
    ok = all(isnan(u) | u <= p.req.peak_limit) && all([rs.error] <= p.req.dir_err) && ...
         all([rs.pair_err] <= p.req.pair_err) && all([rs.dip] >= p.req.pair_dip) && all(abs([rs.rel]) <= p.req.rel_err);
end

function draw_design(name, R, Ps, G, Ad, Ed, sd, S, V, p, PR, dist, spec, out)
    % Position maps and pair maps of one design: rows 0.5 m and 5 m, each with
    % both spectra.
    show = @(M) reshape(10 * log10(max(feval(measures.map_resp(M, S), sd), 1e-12)), size(Ad));
    nstd = size(V.pos_s, 1);
    weak = {'right', 'top', 'inner', 'inner'};            % the weaker source of each pair, in the order of PR
    fig = plots.new_figure(2700, 950);  tl = tiledlayout(4, nstd, 'TileSpacing', 'tight');
    for d = 1:2
        for k = 1:2
            for q = find([R.single.d] == dist(d) & strcmp({R.single.spec}, spec{k}) & [R.single.pos] <= nstd)
                r = R.single(q);  nexttile;  [a0, e0] = geom.angles(r.s);
                plots.verif_map(Ad, Ed, show(Ps{q}), p, V, [a0 e0], r.pk);
                title(sprintf('%s: %s', V.pos_name{r.pos}, db_text(r.unwanted, 'no unwanted peak')), 'FontSize', 8);
                xlabel('');  ylabel(ternary(r.pos == 1, sprintf('%g m, %s', r.d, r.spec), ''));
            end
        end
    end
    map_labels(tl, sprintf(['%s: one source at each standard position, no noise. Tile title: highest unwanted ' ...
        'peak, in dB below the main peak. x: true source, o: peak found, white line: camera image.'], name), ...
        'Level (dB; 0 dB = peak of a 0 dB source)');
    plots.save_figure(fig, out, ['step5_maps_' name]);
    fig = plots.new_figure(2500, 1000);  tl = tiledlayout(4, numel(R.pair) / 4, 'TileSpacing', 'tight');
    for q = 1:numel(R.pair)
        r = R.pair(q);  nexttile;  j = find(strcmp({PR.name}, r.pair));  [a0, e0] = geom.angles(PR(j).s);
        plots.verif_map(Ad, Ed, show(G(:, :, q)), p, V, [a0 e0], r.pk);
        lev = ternary(r.level == 0, 'equal levels', sprintf('%s source %g dB weaker', weak{j}, -r.level));
        title(sprintf('%s, %s: dip %s', r.pair, lev, db_text(r.dip, 'not separated')), 'FontSize', 8);
        xlabel('');  ylabel(ternary(mod(q - 1, numel(R.pair) / 4) == 0, sprintf('%g m, %s', r.d, r.spec), ''));
    end
    map_labels(tl, sprintf(['%s: two sources %g deg apart, input SNR %g dB. x: true sources, o: peaks found, ' ...
        'white line: camera image.'], name, p.req.pair_sep, p.req.pair_snr), 'Level (dB; 0 dB = peak of a 0 dB source)');
    plots.save_figure(fig, out, ['step5_pairs_' name]);
end

function map_labels(tl, head, bar)
    % Shared title, axis labels and colour bar of a figure of maps.
    title(tl, head, 'Interpreter', 'none', 'FontSize', 10);
    xlabel(tl, 'Horizontal angle (deg)');  ylabel(tl, 'Vertical angle (deg)');
    cb = colorbar;  cb.Layout.Tile = 'east';  cb.Label.String = bar;
end

function y = worst_of(rs, k)
    switch k
        case 1, y = max([rs.unwanted]);
        case 2, y = max([[rs.error], [rs.pair_err]]);
        case 3, d = [rs.dip];  y = ternary(any(isnan(d)), NaN, min(d));   % NaN: a pair not separated
        case 4, y = max(abs([rs.rel]));
    end
end

function v = val(x, none), if isnan(x), v = none; else, v = x; end, end
function s = db_text(x, none), if isnan(x), s = none; else, s = sprintf('%.1f dB', x); end, end
function v = dip_text(d), if any(isnan(d)), v = 'not separated'; else, v = min(d); end, end
function s = aim_text(rf), if isinf(rf), s = 'infinity (plane wave)'; else, s = sprintf('%.2f m', rf); end, end
function y = ternary(c, a, b), if c, y = a; else, y = b; end, end
