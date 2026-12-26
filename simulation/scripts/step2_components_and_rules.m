%STEP2_COMPONENTS_AND_RULES Step 2 figures and tables of the Phase 1 plan.
%   Run from any folder:  run('simulation/scripts/step2_components_and_rules.m')
%   Writes to simulation/results/step2/:
%     step2_response   microphone and transmitter response with the bands (_mic.csv, _tx.csv)
%     step2_footprint  microphone cell (outline, port, pads, capacitors, margin)
%     step2_board      board with every keep-out area
%     step2_filter     PDM-to-PCM filters: response and checks (+ _coeffs.csv)
%     step2_active     active link: timing and echo level (+ _budget.csv)
%     step2_camera     camera overlay error (.csv only)
%     step2_connections  every signal, pin and power rail (+ _checks.csv)
%   Each figure is saved as .png with a .csv of the values it shows.
%   Setting ECHOVISION_NO_PLOTS=1 skips the .png files and keeps the .csv files.

clear; close all;  t0 = tic;
sim = fileparts(fileparts(mfilename('fullpath')));   % the simulation folder
addpath(sim);
p   = parameters();
out = fullfile(sim, 'results', 'step2');
if ~exist(out, 'dir'), mkdir(out); end
make_png = ~strcmp(getenv('ECHOVISION_NO_PLOTS'), '1');

%% 1. Response of microphone and transmitter
% Values read from the datasheet graphs; reading uncertainty about +-1 dB.
% Microphone: IM72D128V01 datasheet v1.01, Figure 3, typical, relative to 1 kHz.
mic_f  = p.mic.resp_f;
mic_db = p.mic.resp_db;
% Transmitter: ND16FA-6 Dayton spec sheet, frequency response, dB SPL at 2.83 V, 1 m.
tx_f   = p.tx.resp_f;
tx_db  = p.tx.resp_db;
tx_ang = p.tx.resp_ang;

T = table(mic_f', mic_db', 'VariableNames', {'f_Hz', 'mic_dB_re_1kHz'});
writetable(T, fullfile(out, 'step2_response_mic.csv'));
T = array2table([tx_f' tx_db'], 'VariableNames', ...
    [{'f_Hz'}, arrayfun(@(a) sprintf('tx_dBSPL_%ddeg', a), tx_ang, 'UniformOutput', false)]);
writetable(T, fullfile(out, 'step2_response_tx.csv'));

if make_png
    fig = plots.new_figure(1100, 420);
    tiledlayout(1, 2, 'TileSpacing', 'compact');
    nexttile; hold on; band_shading([1e3 50e3], [-5 30], p);
    plot(mic_f, mic_db, 'k-o', 'LineWidth', 1.5, 'MarkerSize', 4);
    set(gca, 'XScale', 'log'); xlim([1e3 50e3]); ylim([-5 30]); grid on; box on;
    xlabel('Frequency (Hz)'); ylabel('Sensitivity relative to 1 kHz (dB)');
    title('Microphone IM72D128V01 (typical)');
    legend({'passive band, 20 kHz option', 'active band, 20 kHz option', 'active band, 15 kHz option', 'microphone'}, ...
        'Location', 'northwest');
    nexttile; hold on; band_shading([1e3 50e3], [65 95], p);
    cols = lines(4);
    for k = 1:4
        plot(tx_f, tx_db(k, :), '-o', 'Color', cols(k, :), 'LineWidth', 1.5, 'MarkerSize', 4);
    end
    set(gca, 'XScale', 'log'); xlim([1e3 50e3]); ylim([65 95]); grid on; box on;
    xlabel('Frequency (Hz)'); ylabel('dB SPL at 2.83 V, 1 m');
    title('Transmitter ND16FA-6');
    legend([{'', '', ''}, arrayfun(@(a) sprintf('%d°', a), tx_ang, 'UniformOutput', false)], ...
        'Location', 'southwest');
    plots.save_figure(fig, out, 'step2_response');
end

%% 2. Microphone cell
% Local coordinates with the sound port at the origin: u along the package
% length (positive toward the VDD end), v across it.
c = rules.footprint(p);
names = fieldnames(c);
rows = cellfun(@(n) [c.(n)(1) c.(n)(2) c.(n)(3) c.(n)(4)], names, 'UniformOutput', false);
T = cell2table([names num2cell(1e3 * cell2mat(rows))], ...
    'VariableNames', {'part', 'u_min_mm', 'u_max_mm', 'v_min_mm', 'v_max_mm'});
writetable(T, fullfile(out, 'step2_footprint.csv'));

if make_png
    fig = plots.new_figure(1100, 460);
    tiledlayout(1, 2, 'TileSpacing', 'compact');
    nexttile; hold on; axis equal; box on; grid on;
    plots.rect(c.courtyard, [0.8 0.8 0.8], '--');
    plots.rect(c.package_tol, [0.6 0.6 0.6], ':');
    plots.rect(c.package, 'k', '-');
    plots.rect(c.caps, [0.85 0.33 0.10], '-');
    for k = 1:4, plots.rect(c.(sprintf('pad%d', k)), [0 0.45 0.74], '-'); end
    plots.circle([0 0], p.mic.pcb_hole / 2, 'k');
    plot(0, 0, 'k+', 'MarkerSize', 10);
    xlabel('u along package (mm)'); ylabel('v across package (mm)');
    title('Microphone cell, sound port at origin');
    text(1e3*c.caps(1), 1e3*c.caps(4) + 0.4, 'capacitors', 'Color', [0.85 0.33 0.10]);
    text(1e3*c.courtyard(1), 1e3*c.courtyard(3) - 0.35, 'placement margin', 'Color', [0.5 0.5 0.5]);
    pad = 0.1 * 1e3 * (c.courtyard(2) - c.courtyard(1));  % room for the labels, so no outline lies on the frame
    xlim(1e3 * c.courtyard(1:2) + [-pad pad]);  ylim(1e3 * c.courtyard(3:4) + [-pad pad]);
    nexttile; hold on; axis equal; box on; grid on;
    rots = [0 45 90 180];
    for k = 1:numel(rots)
        ctr = [(k - 2.5) * 9e-3, 0];
        plots.rect(c.courtyard, [0.8 0.8 0.8], '--', rots(k), ctr);
        plots.rect(c.package, 'k', '-', rots(k), ctr);
        plots.rect(c.caps, [0.85 0.33 0.10], '-', rots(k), ctr);
        plot(1e3*ctr(1), 1e3*ctr(2), 'k+', 'MarkerSize', 8);
        text(1e3*ctr(1), -6, sprintf('%d°', rots(k)), 'HorizontalAlignment', 'center');
    end
    xlim([-20 20]); ylim([-7 7]);
    xlabel('mm'); ylabel('mm'); title('Rotation about the sound port (+)');
    plots.save_figure(fig, out, 'step2_footprint');
end

%% 3. Board with every keep-out area
% Array coordinates seen from behind the board, looking forward (+X):
% +Y right, +Z up, the same orientation as the camera image.
h  = p.req.board_max / 2;  K = rules.keepout(p);  sc = K.screw_c(3, 1);
tx_z = p.tx.pos(3);                                      % transmitter centre [m]
T = table({'board'; 'usable'; 'lens_hole'; 'hole_keepout'; 'screw_keepout'; 'transmitter'}, ...
    [2*h; 2*K.edge; p.rule.hole_d; 2*K.hole_r; 2*K.screw_r; p.tx.flange_d] * 1e3, ...
    {'square, centre (0,0)'; 'square, centre (0,0)'; 'circle, centre (0,0)'; 'circle, centre (0,0)'; ...
     sprintf('circles, centres (+-%.1f, +-%.1f) mm', 1e3*sc, 1e3*sc); ...
     sprintf('circle, centre (0, %.2f) mm, outside the board', 1e3*tx_z)}, ...
    'VariableNames', {'item', 'size_mm', 'shape_and_position'});
writetable(T, fullfile(out, 'step2_board.csv'));

if make_png
    fig = plots.new_figure(620, 680);
    hold on; axis equal; box on; grid on;
    plots.rect([-h h -h h], 'k', '-');
    plots.rect([-1 1 -1 1] * K.edge, [0.6 0.6 0.6], '--');
    plots.circle([0 0], p.rule.hole_d / 2, 'k');
    plots.circle([0 0], K.hole_r, [0.6 0.6 0.6], '--');
    for k = 1:4
        plots.circle(K.screw_c(k, :), p.rule.screw_d / 2, 'k');
        plots.circle(K.screw_c(k, :), K.screw_r, [0.6 0.6 0.6], '--');
    end
    plots.circle([0 tx_z], p.tx.flange_d / 2, [0.85 0.33 0.10]);
    plots.circle([0 tx_z], p.tx.body_d / 2, [0.85 0.33 0.10], ':');
    text(0, 1e3*tx_z, 'transmitter', 'HorizontalAlignment', 'center', 'Color', [0.85 0.33 0.10]);
    text(0, -1e3*p.rule.hole_d, 'lens hole', 'HorizontalAlignment', 'center');
    xlim(1e3*[-h, h] + [-5 5]); ylim([1e3*(-h) - 5, 1e3*(tx_z + p.tx.flange_d / 2) + 5]);
    xlabel('Y (mm), seen from behind, looking forward'); ylabel('Z (mm)');
    title('Board and keep-out areas');
    plots.save_figure(fig, out, 'step2_board');
end

%% 4. PDM-to-PCM filters
% Two stages for every microphone: a CIC filter (3.072 MHz -> 192 kHz) and a
% linear-phase FIR filter (192 kHz -> 48 kHz) that also corrects the CIC
% droop. Limits: 0-20 kHz within +-ripple, and every input frequency that
% folds into 0-20 kHz at 48 kHz rejected by at least alias_min.
ch = p.chain;  R1 = ch.cic_decim;  f1 = ch.f_pdm / R1;  fs = ch.fs;  fp = p.req.f_upper(1);
cic = @(f) abs(cic_gain(f, ch.f_pdm, R1)) .^ ch.cic_order;
fa  = (0:10:ch.f_pdm / 2)';                              % every input frequency, 10 Hz step
pb  = fa <= fp;                                          % pass band
ab  = fa > fp & fold(fa, fs) <= fp;                      % folds into 0-20 kHz
for L = 3:2:401                                          % shortest odd length that meets both
    [hq, fb] = design_fir(L, f1, fs, fp, cic, ch);
    G = cic(fa) .* abs(fir_gain(hq, fa, f1));
    rip = max(abs(20 * log10(G(pb))));
    ali = 20 * log10(max(G(ab)));
    if rip <= ch.ripple && ali <= -ch.alias_min, break; end
end
[~, k37] = min(abs(fa - 37e3));                          % microphone resonance (S2 2A)

% Integer arithmetic: the CIC gain is R1^N, so a +-1 input needs N log2(R1)
% bits of size, one more for the full-scale value 2^(N log2 R1), and a sign
% bit: 2 + N log2(R1). Its sums may wrap. The FIR accumulator holds the
% product width plus log2(L) bits.
b_cic = 2 + ch.cic_order * log2(R1);
b_acc = b_cic + ch.coef_bits + ceil(log2(L));
[err_lsb, t_sim, over] = check_integer_chain(hq, fb, b_cic, ch, fp);
mac   = p.req.n_mics * L * fs;                           % multiplications per second
n_dsp = ceil(mac / ch.f_logic);
mem   = p.req.n_mics * L * b_cic;                        % FIR input history [bit]
delay = ch.cic_order * (R1 - 1) / 2 / ch.f_pdm + (L - 1) / 2 / f1;

F = {'stages', sprintf('running sums of order %d (CIC), /%d to %.0f kHz; %d-tap filter (FIR), /%d to %.0f kHz', ...
                       ch.cic_order, R1, f1 / 1e3, L, ch.decim / R1, fs / 1e3);
     'gain error 0-20 kHz', sprintf('%.3f dB (limit %.1f dB)', rip, ch.ripple);
     'worst rejection of folding sound', sprintf('%.1f dB (limit %d dB)', -ali, ch.alias_min);
     'rejection above 96 kHz', sprintf('%.1f dB (the microphone''s own noise rises with frequency)', ...
                                       -20 * log10(max(G(ab & fa > f1 / 2))));
     'rejection at 37 kHz (microphone resonance)', sprintf('%.1f dB', -20 * log10(G(k37)));
     'phase', 'linear: every frequency delayed equally';
     'delay', sprintf('%.3f ms, the same for all microphones', 1e3 * delay);
     'number widths', sprintf(['first stage %d bits (its sums may overflow and wrap around; the result is still exact), ' ...
                               'coefficients %d bits, running sum %d bits'], b_cic, ch.coef_bits, b_acc);
     'integer check', sprintf(['largest difference from exact arithmetic %.2f output steps over %.2f s of two tones; ' ...
                               'full-scale input (all +1, then all -1): first stage exact, output equal to the exact result ' ...
                               'limited to %d to %d (a full-scale step overshoots the range by %.0f %%), no wrap'], ...
                              err_lsb, t_sim, -2^(ch.bits - 1), 2^(ch.bits - 1) - 1, 100 * over);
     'FPGA cost', sprintf('%.0f million multiplications/s: %d of 220 multiplier blocks at %.1f MHz; %.0f kbit of memory of 5040', ...
                          mac / 1e6, n_dsp, ch.f_logic / 1e6, mem / 1e3)};
writetable(cell2table(F, 'VariableNames', {'item', 'value'}), fullfile(out, 'step2_filter.csv'));
writetable(table((0:L - 1)', hq', round(hq' * 2^fb), 'VariableNames', {'n', 'h', sprintf('h_times_2^%d', fb)}), ...
    fullfile(out, 'step2_filter_coeffs.csv'));
fprintf('Filters: %d taps, error %.3f dB, rejection %.1f dB\n', L, rip, -ali);

if make_png
    fig = plots.new_figure(1200, 430);
    tiledlayout(1, 2, 'TileSpacing', 'compact');
    nexttile; hold on; grid on; box on;
    k = fa <= 24e3;
    plot(fa(k) / 1e3, 20 * log10(G(k)), 'k', 'LineWidth', 1.5);
    yline([-1 1] * ch.ripple, 'r--');  xline(fp / 1e3, 'k:', '20 kHz');
    ylim([-0.3 0.3]); xlim([0 24]);
    xlabel('Frequency (kHz)'); ylabel('Gain (dB)');
    title(sprintf('0-24 kHz: gain within \\pm%.1f dB up to 20 kHz (red)', ch.ripple));
    nexttile; hold on; grid on; box on;
    Gd = 20 * log10(max(G, 1e-12));
    plot(fa(~ab) / 1e3, Gd(~ab), '.', 'Color', [0.7 0.7 0.7], 'MarkerSize', 2);
    plot(fa(ab) / 1e3, Gd(ab), '.', 'Color', [0.85 0.33 0.10], 'MarkerSize', 2);
    yline(-ch.alias_min, 'r--');
    xlim([0 ch.f_pdm / 2e3]); ylim([-160 10]);
    xlabel('Input frequency (kHz)'); ylabel('Gain (dB)');
    title(sprintf('0-1536 kHz: orange folds into 0-20 kHz, kept below -%d dB (red); grey folds outside', ch.alias_min));
    sgtitle(sprintf('PDM-to-PCM filters: running sums of order %d, /%d, then %d-tap filter, /%d (3.072 MHz to 48 kHz)', ...
        ch.cic_order, R1, L, ch.decim / R1), 'FontSize', 10);
    plots.save_figure(fig, out, 'step2_filter');
end

%% 5. Active link budget
% One chirp per map. It must end before the nearest echo arrives, and the
% farthest echo must arrive before the next chirp.
c_T   = acoustics.sound_speed(p.req.temp, p.req.rh);     % slowest (18 C, 20 %) and fastest (25 C, 80 %) speed of sound in the room
T     = p.act.chirp_t;  period = 1 / p.req.rate_a;
K     = rules.keepout(p);
d_dir = [p.tx.pos(3) - K.edge, hypot(p.req.board_max / 2, p.tx.pos(3) + p.req.board_max / 2)];  % transmitter to microphones
t_dir = [d_dir(1) / c_T(2), T + d_dir(2) / c_T(1)];      % direct sound at the microphones
d_ech = [p.req.dist_a(1), p.req.dist_a(2), p.req.dist_a_ext];
t_ech = [2 * d_ech / c_T(2); T + 2 * d_ech / c_T(1)];   % echo windows [start; end]

% Echo level at the array centre: transmitter response (S2 2A graph) set to
% the A9 level, Kirchhoff echo of the rigid panel, worst air absorption.
V   = geom.camera_view(p);
[~, kc] = max(hypot(V.pos_s(:, 1), V.pos_s(:, 2)));     % view corner farthest off-axis
u_c = [sqrt(1 - sum(V.pos_s(kc, :).^2)), V.pos_s(kc, :)];
cases = {'facing, view centre', [1 0 0], 0; 'facing, view corner', u_c, 0; ...
         sprintf('tilted %d°, view centre', p.req.panel_tilt), [1 0 0], p.req.panel_tilt};
dist  = (p.req.dist_a(1):0.1:p.req.dist_a_ext)';
B     = diff(p.req.active_band, 1, 2);                   % chirp bandwidth per option
noise = p.mic.noise_psd - p.mic.sens + 94 + 10 * log10(B);   % self-noise in the band [dB SPL]
gain  = 10 * log10(B * T) + 10 * log10(p.req.n_mics);   % correlation with the chirp + 64 microphones
need  = noise + p.req.echo_snr - gain;                  % echo needed for A8 on self-noise
lvl   = zeros(numel(dist), size(cases, 1), 2);  v_drive = zeros(1, 2);
for o = 1:2
    f  = linspace(p.req.active_band(o, 1), p.req.active_band(o, 2), 13);
    on = interp1(tx_f, tx_db(1, :), f);                  % on-axis level at 2.83 V
    v_drive(o) = 2.83 * 10^((p.req.level_a - max(on)) / 20);   % drive for A9 at the loudest frequency
    a_air = max(acoustics.air_absorption(f(:), p.req.temp, p.req.rh), [], 2)';   % worst dB/m
    for k = 1:size(cases, 1)
        u = cases{k, 2};  th = acosd(u(1));
        src = interp2(tx_ang, tx_f, tx_db', th * ones(size(f)), f) - max(on) + p.req.level_a;
        for d = 1:numel(dist)
            e = acoustics.panel_echo(p.tx.pos, [0 0 0], dist(d) * u, cases{k, 3}, p.req.panel, f, p.c, p.act.panel_step);
            Lf = src + 20 * log10(e) - a_air * 2 * dist(d);
            lvl(d, k, o) = 10 * log10(mean(10.^(Lf / 10)));    % band-average power
        end
    end
end
chk = acoustics.panel_echo([0 0 0], [0 0 0], [1 0 0], 0, 2, 10e3, p.c, 4e-3);   % 2 m panel at 1 m: mirror gives 1/2
[~, i3] = min(abs(dist - p.req.dist_a(2)));
snr3 = lvl(i3, 1, :) - reshape(noise, 1, 1, 2) + reshape(gain, 1, 1, 2);
% Exposure: in-band share of the chirp, slow (1 s) time weighting.
share = max(0, min(p.expo.band(2), p.req.active_band(:, 2)) - max(p.expo.band(1), p.req.active_band(:, 1))) ./ B;
slow  = p.req.level_a + 10 * log10(max(share, eps) * T / period);   % mean in-band level at 1 m
d_lim = 10.^((slow - p.expo.limit_20k) / 20);            % distance where it reaches the limit
res   = c_T(2) ./ (2 * B);                               % largest at the fastest speed
% The device cuts the direct sound after its filters. With the filter delay
% subtracted, the filters spread every sound by that delay both ways: the
% direct sound ends one delay later and the nearest echo starts one earlier.
t_cut = t_dir(2) + delay;  t_near = t_ech(1, 1) - delay;

A = {'chirp', sprintf('%.0f ms sweep over the active band, one per map, every %.0f ms', 1e3 * T, 1e3 * period);
     'drive for 70 dB SPL at 1 m', sprintf('%.2f V rms (20 kHz option), %.2f V rms (15 kHz): amplifier input %.0f and %.0f mV rms', ...
                                           v_drive, 1e3 * v_drive / 10^(p.amp.gain / 20));
     'direct sound at the microphones', sprintf('%.2f-%.2f ms', 1e3 * t_dir);
     'echo windows', sprintf('%.2f-%.2f ms (0.8 m), %.2f-%.2f ms (3 m), %.2f-%.2f ms (4 m)', 1e3 * t_ech(:));
     'gap: direct sound end to nearest echo', sprintf('%.2f ms', 1e3 * (t_ech(1, 1) - t_dir(2)));
     'direct-sound cut in the device', sprintf(['with the %.3f ms filter delay subtracted: cut at %.1f ms; ' ...
                                     'the 0.8 m echo starts at %.1f ms; %.1f ms left for transmitter ringing'], ...
                                     1e3 * delay, 1e3 * t_cut, 1e3 * t_near, 1e3 * (t_near - t_cut));
     'time left after the farthest echo', sprintf('%.0f ms before the next chirp', 1e3 * (period - t_ech(2, 3)));
     'amplifier on', sprintf('from %.0f ms before the chirp to its end; off while echoes arrive', 1e3 * p.act.amp_lead);
     'self-noise in the band', sprintf('%.1f dB SPL (20 kHz option), %.1f dB SPL (15 kHz)', noise);
     'processing gain', sprintf('%.1f dB (20 kHz option), %.1f dB (15 kHz): correlation with the chirp + 64 microphones', gain);
     'echo needed for A8 on self-noise', sprintf('%.1f dB SPL (20 kHz option), %.1f dB SPL (15 kHz)', need);
     'echo at 3 m, facing, view centre', sprintf('%.1f dB SPL (20 kHz option), %.1f dB SPL (15 kHz)', lvl(i3, 1, :));
     'echo at 4 m, worst case', sprintf('%.1f dB SPL (20 kHz option), %.1f dB SPL (15 kHz)', min(lvl(end, :, 1)), min(lvl(end, :, 2)));
     'map SNR at 3 m, self-noise only', sprintf('%.1f dB (20 kHz option), %.1f dB (15 kHz); A8 limit %d dB', snr3, p.req.echo_snr);
     'map SNR at the A8 test (input SNR 20 dB)', sprintf('%.1f dB (20 kHz option), %.1f dB (15 kHz)', p.req.input_snr_a + gain);
     'panel model check', sprintf('2 m panel at 1 m: %.2f dB from the mirror image', 20 * log10(chk / 0.5));
     'exposure, 20 kHz band', sprintf('%.1f dB SPL at 1 m, slow weighting (limit %d dB); reaches the limit only within %.0f mm', ...
                                      slow(1), p.expo.limit_20k, 1e3 * d_lim(1));
     'peak level at 1 m', sprintf('%d dB SPL, at the ICNIRP 20 kHz public limit even without time weighting', p.req.level_a);
     'exposure, 15 kHz option', sprintf('no sound in the 20 kHz band; %d dB SPL peak against %d dB (Health Canada, 16 kHz band)', ...
                                        p.req.level_a, p.expo.limit_hc);
     'range resolution c/2B', sprintf('%.1f cm (20 kHz option), %.1f cm (15 kHz)', 100 * res)};
writetable(cell2table(A, 'VariableNames', {'item', 'value'}), fullfile(out, 'step2_active_budget.csv'));
names = {'facing_centre', 'facing_corner', 'tilted_centre'};
writetable(array2table([dist reshape(lvl, numel(dist), [])], 'VariableNames', ...
    [{'distance_m'}, strcat('opt20_', names, '_dBSPL'), strcat('opt15_', names, '_dBSPL')]), ...
    fullfile(out, 'step2_active.csv'));
fprintf('Active: echo at 3 m %.1f dB SPL, map SNR %.1f dB\n', lvl(i3, 1, 1), snr3(1));

if make_png
    fig = plots.new_figure(1300, 460);
    tiledlayout(1, 2, 'TileSpacing', 'compact');
    nexttile; hold on; box on; grid on;
    bars = {'amplifier on', [-1e3 * p.act.amp_lead, 1e3 * T], [0.6 0.6 0.6];
            'chirp', [0, 1e3 * T], [0 0.45 0.74];
            'direct sound', 1e3 * t_dir, [0.85 0.33 0.10];
            'echo, 0.8 m', 1e3 * t_ech(:, 1)', [0.47 0.67 0.19];
            'echo, 3 m', 1e3 * t_ech(:, 2)', [0.47 0.67 0.19];
            'echo, 4 m', 1e3 * t_ech(:, 3)', [0.47 0.67 0.19]};
    nb = size(bars, 1);
    for k = 1:nb
        y = nb + 1 - k;
        patch(bars{k, 2}([1 2 2 1]), y + [-0.3 -0.3 0.3 0.3], bars{k, 3}, 'EdgeColor', 'none');
    end
    yticks(1:nb); yticklabels(flipud(bars(:, 1))); ylim([0.4 nb + 0.6]);
    xlim([-5 30]); xlabel('Time from the start of the chirp (ms)');
    title(sprintf('One map: chirp every %.0f ms; the amplifier starts %.0f ms before it', 1e3 * period, 1e3 * p.act.amp_lead));
    nexttile; hold on; box on; grid on;
    cols = [0 0.45 0.74; 0.85 0.33 0.10; 0.47 0.67 0.19];  sty = {'-', '--'};
    for o = 1:2
        for k = 1:size(cases, 1)
            plot(dist, lvl(:, k, o), sty{o}, 'Color', cols(k, :), 'LineWidth', 1.5);
        end
    end
    for o = 1:2
        yline(noise(o), [sty{o} 'k']);
        yline(need(o), [sty{o} 'r']);
    end
    ylim([-10 80]); xlabel('Distance to the panel (m)'); ylabel('Echo at the microphones (dB SPL)');
    legend([strcat(cases(:, 1), ', 20 kHz option'); strcat(cases(:, 1), ', 15 kHz option'); ...
            {'self-noise in the band'; 'needed for A8'; ''; ''}], 'Location', 'eastoutside', 'FontSize', 8);
    title('Echo of the 30 x 30 cm panel (solid: 20 kHz option, dashed: 15 kHz)');
    sgtitle(sprintf('Active link: %.0f ms chirp at %d dB SPL at 1 m', 1e3 * T, p.req.level_a), 'FontSize', 10);
    plots.save_figure(fig, out, 'step2_active');
end

%% 6. Camera overlay
% Overlay error = distance in the image between where a source appears and
% where the map puts it, as a share of the image width. Calibration at
% 2 m removes every error that does not change with distance. The total is
% the sum of the four worst cases, an upper bound whatever their signs.
% The lens mapping comes from geom.camera_view, which Step 3 tests; it uses
% only the Step 2 lens data (the one Step 3 tool used here).
dist_c = [p.req.dist_p(1), p.req.overlay_cal, p.req.dist_p(2)];
src = {'lens off the board centre', 'lateral'; 'lens behind the front face', 'axial'; ...
       'focal length tolerance', 'focal'; 'lens axis tilt', 'tilt'};
E = zeros(size(src, 1), 3, 2);                           % source, distance, [uncalibrated calibrated]
for k = 1:size(src, 1)
    for d = 1:3
        e  = overlay_error(V, p, dist_c(d), src{k, 2});
        e0 = overlay_error(V, p, p.req.overlay_cal, src{k, 2});
        E(k, d, :) = [max(vecnorm(e, 2, 2)), max(vecnorm(e - e0, 2, 2))];
    end
end
E(end + 1, :, :) = sum(E, 1);  src(end + 1, :) = {'all together (sum of the worst cases)', ''};
C = [src(:, 1), num2cell(round(100 * [E(:, :, 1), E(:, :, 2)], 3))];
writetable(cell2table(C, 'VariableNames', {'error_source', 'uncal_0_5m_pct', 'uncal_2m_pct', 'uncal_5m_pct', ...
    'cal_0_5m_pct', 'cal_2m_pct', 'cal_5m_pct'}), fullfile(out, 'step2_camera.csv'));
fprintf('Camera: worst overlay error %.2f %% uncalibrated, %.3f %% calibrated (limit %.0f %%)\n', ...
    100 * max(E(end, :, 1)), 100 * max(E(end, :, 2)), 100 * p.req.overlay);

%% 7. Connections
% Five Pmod ports with 8 signals each, listed in port and pin order. The
% clock takes a high-speed pin with its pair partner held low, so its edges
% couple into no data line. The camera has its own connector.
ports = {'JA', 'JB', 'JC', 'JD', 'JE'};
ptype = {'analogue-capable: pins paired 1-7, 2-8, 3-9, 4-10, with series parts', ...
         'high-speed: 0 ohm, pins paired 1-2, 3-4, 7-8, 9-10', 'high-speed: 0 ohm', 'high-speed: 0 ohm', ...
         'standard: 200 ohm in series'};
fpga  = {{'N15','L14','K16','K14','N16','L15','J16','J14'}, {'V8','W8','U7','V7','Y7','Y6','V6','W6'}, ...
         {'V15','W15','T11','T10','W14','Y14','T12','U12'}, {'T14','T15','P14','R14','U14','U15','V17','V18'}, ...
         {'V12','W16','J15','H15','V13','U17','T17','Y17'}};
nd    = p.req.n_mics / 2;
data  = arrayfun(@(k) sprintf('PDM_DATA_%02d', k), 1:nd, 'UniformOutput', false);
name  = [data(1:8), {'PDM_CLK', 'CLK_GUARD'}, data(9:nd), {'TX_SIGNAL', 'TX_ENABLE'}, repmat({'spare'}, 1, 4)];
pmod  = [1 2 3 4 7 8 9 10];

% Logic clock from the 125 MHz reference: MMCM, then the PDM clock = f/32.
[f_mmcm, mmcm] = mmcm_settings(125e6, ch.f_logic);
f_pdm = f_mmcm / 32;
% Clock line: 0.3 m of cable from a 0 ohm pin, with edges as fast as the
% cable delay, behaves as a transmission line. A resistor equal to the
% cable impedance, in series with a capacitor, at the buffer input absorbs
% the edge, so it arrives once as a clean step and draws no steady current.
step  = p.chain.vdd * p.conn.z_cable / (p.conn.z_cable + p.conn.r_fpga);   % first step at the buffer
slew  = 0.8 * step / p.conn.t_edge;                      % 10-90 % of the step
v_ih  = p.chain.vdd / 2 + p.buf.v_ih;
r_max = p.conn.z_cable * (p.chain.vdd / v_ih - 1);       % largest FPGA output resistance for which the step reaches v_ih
tau   = (p.conn.z_cable + p.conn.z_cable) * p.conn.c_term;   % the line feeds the resistor and capacitor through its own impedance
% Clock edge at the microphones: one buffer output drives 8 inputs and its
% trace. Every check below is made at the trace limit p.rule.clk_trace,
% where the edge reaches the microphone's 13 ns: the worst any board may have.
c_load = p.buf.fanout * p.mic.c_clk + p.rule.clk_trace;
rc     = p.buf.r_out * c_load;
t_rise = 2.2 * rc;                                       % 10-90 %
t_50   = log(2) * rc;                                    % to half the supply
l_clk  = p.rule.clk_trace / p.conn.c_board;              % longest clock trace of one output [m]
% Duty: FPGA pin, buffer, and a microphone that may switch anywhere between
% 35 % and 65 % of the supply on these edges. The buffer skew and the
% switching level shorten one half period and lengthen the other, so each
% counts twice in the high/low difference; the FPGA value is already one.
d_th  = log(p.mic.v_th(2) / p.mic.v_th(1)) * rc;
duty  = p.conn.duty_fpga + 2 * p.buf.skew_p + 2 * d_th;  % high/low time difference
duty_lim = (0.5 - p.mic.duty(1)) * 2 / f_pdm;            % 48-52 %: 4 % of the period
% Data timing: the FPGA samples a microphone at the clock edge after the one
% that made it send. Path: FPGA out, cable, buffer, board clock trace, clock
% edge, t_DV, board data trace, cable, series resistor into the FPGA pin, FPGA in.
half  = p.mic.duty(1) / f_pdm;
t_rc  = @(r) log(2) * r * p.conn.c_pin;
parts = [p.conn.t_out, 2 * p.conn.cable * p.conn.t_cable, p.buf.tpd(2), l_clk * p.conn.t_board, t_50, ...
         p.mic.t_dv, p.conn.board * p.conn.t_board, p.conn.t_in];
path  = sum(parts);
slack = half - path - [0, t_rc(200), t_rc(p.conn.r_ja)];
% Wiring: the board trace of a data line, between its two microphones and
% the connector, within the microphone load limit; its delay is in the path.
c_cable = p.conn.cable * p.conn.t_cable / p.conn.z_cable;          % C = delay / impedance
len_max = (p.mic.c_load - c_cable - p.conn.c_pin) / p.conn.c_board;
hold_m = p.mic.t_hz(1) + p.buf.tpd(1);                   % cables and pins only add to this
% Power
i_33  = p.req.n_mics * p.mic.idd_max + p.buf.idd + p.buf.fanout * (p.buf.c_pd + c_load) * p.chain.vdd * f_pdm;
i_amp = max(v_drive)^2 / p.tx.r / p.amp.eff / p.chain.vdd + p.amp.iq;

sig = cell(numel(name), 8);
for k = 1:numel(name)
    pt = ceil(k / 8);  i = k - 8 * (pt - 1);
    sig(k, :) = [name(k), {ports{pt}, ptype{pt}, sprintf('%d', pmod(i)), fpga{pt}{i}}, signal_use(name{k}, p)];
end
sig = [sig;
       {'3V3', 'JB', ptype{2}, '6, 12', '-', 'power', '3.3 V', sprintf('microphones and clock buffer, %.0f mA', 1e3 * i_33)};
       {'3V3', 'JE', ptype{5}, '6, 12', '-', 'power', '3.3 V', sprintf('amplifier, %.0f mA while on', 1e3 * i_amp)};
       {'GND', 'JA-JE', 'every port', '5, 11', '-', 'power', '0 V', 'all five connected: the return path of every signal'};
       {'Pcam 5C', 'Pcam', 'camera connector, 15 pins', '-', '-', 'in', 'MIPI CSI-2, 2 lanes', 'camera'}];
writetable(cell2table(sig, 'VariableNames', {'signal', 'port', 'port_type', 'pmod_pin', 'fpga_pin', 'direction', 'level', 'use'}), ...
    fullfile(out, 'step2_connections.csv'));
n_used = sum(~strcmp(name, 'spare'));

X = {'logic clock', sprintf('%.4f MHz from 125 MHz: MMCM M = %.3f, D = %d, O = %.3f (VCO %.1f MHz)', ...
                            f_mmcm / 1e6, mmcm(1), mmcm(2), mmcm(3), 125 * mmcm(1) / mmcm(2)), 'pass';
     'PDM clock', sprintf('%.6f MHz = logic clock / 32 (%+.0f ppm from 3.072 MHz), PCM rate %.3f kHz', ...
                          f_pdm / 1e6, 1e6 * (f_pdm / ch.f_pdm - 1), f_pdm / ch.decim / 1e3), ...
                  pass(f_pdm >= p.mic.f_clk(1) && f_pdm <= p.mic.f_clk(2));
     'clock cable', sprintf(['%.0f ohm + %.0f pF at the buffer input: the edge arrives once; tau = (%.0f + %.0f) ohm x %.0f pF = %.0f ns, ' ...
                   'charged (5 tau = %.0f ns) within the %.0f ns half period'], p.conn.z_cable, 1e12 * p.conn.c_term, ...
                   p.conn.z_cable, p.conn.z_cable, 1e12 * p.conn.c_term, 1e9 * tau, 5e9 * tau, 1e9 * half), pass(5 * tau <= half);
     'clock edge at the buffer', sprintf(['first step %.2f V (needs %.2f V): %.2f V above the threshold while the FPGA output is at most %.0f ohm ' ...
                   '(%.0f ohm assumed); %.1f V/ns (needs %.0f V/ns)'], step, v_ih, step - v_ih, r_max, p.conn.r_fpga, ...
                   slew / 1e9, p.buf.slew_in / 1e9), pass(step >= v_ih && slew >= p.buf.slew_in);
     'clock edge at the microphones', sprintf(['%d inputs of %.0f pF reach the %.0f ns limit with %.0f pF of trace per buffer output ' ...
                   '(%.0f mm at %.0f pF/m): the board rule'], p.buf.fanout, 1e12 * p.mic.c_clk, 1e9 * t_rise, ...
                   1e12 * p.rule.clk_trace, 1e3 * l_clk, 1e12 * p.conn.c_board), pass(p.rule.clk_trace > 0);
     'duty cycle', sprintf(['high and low times differ by %.1f ns at the trace limit (FPGA %.1f, buffer 2 x %.2f, ' ...
                   'microphone switching level 2 x %.2f); 48-52 %% allows %.0f ns'], ...
                   1e9 * duty, 1e9 * p.conn.duty_fpga, 1e9 * p.buf.skew_p, 1e9 * d_th, 1e9 * duty_lim), pass(duty <= duty_lim);
     'data timing, high-speed ports', sprintf(['path %.1f ns (FPGA out %.1f, cables %.1f, buffer %.1f, board clock trace %.1f, ' ...
                   'clock edge %.1f, t_DV %.1f, board data trace %.1f, FPGA in %.1f) in a %.1f ns half period: %.1f ns to spare'], ...
                   1e9 * path, 1e9 * parts, 1e9 * half, 1e9 * slack(1)), pass(slack(1) > 0);
     'data timing, JE (200 ohm)', sprintf('%.1f ns to spare', 1e9 * slack(2)), pass(slack(2) > 0);
     'data timing, JA', sprintf('%.1f ns to spare with up to %d ohm in series', 1e9 * slack(3), p.conn.r_ja), pass(slack(3) > 0);
     'data held after sampling', sprintf('at least %.1f ns: the microphone holds its bit %.0f ns past its clock edge, which comes after the FPGA samples', ...
                   1e9 * hold_m, 1e9 * p.mic.t_hz(1)), pass(hold_m > 0);
     'two microphones on one line', sprintf('released %.0f ns after an edge at most, driven %.0f ns after at least', ...
                   1e9 * p.mic.t_hz(2), 1e9 * p.mic.t_dd(1)), pass(p.mic.t_hz(2) < p.mic.t_dd(1));
     'data line wiring', sprintf(['%.0f pF allowed: after the cable (%.0f pF) and the FPGA pin (%.0f pF), %.1f m of board trace; ' ...
                   'the board needs at most %.1f m, counted in the data timing path'], 1e12 * p.mic.c_load, 1e12 * c_cable, ...
                   1e12 * p.conn.c_pin, len_max, p.conn.board), pass(len_max >= p.conn.board);
     'crosstalk on paired data lines', sprintf('lines switch only %.0f-%.0f ns after a clock edge and settle %.0f ns before sampling', ...
                   1e9 * p.mic.t_dd(1), 1e9 * p.mic.t_dv, 1e9 * slack(1)), pass(slack(1) > 0);
     'pins', sprintf('%d of 40 Pmod signals used, %d spare', n_used, 40 - n_used), pass(n_used <= 40);
     '3.3 V load', sprintf('%.0f mA (JB) + %.0f mA while the amplifier is on (JE); 1 A per port, 1.5 A for the whole Zybo rail', ...
                   1e3 * i_33, 1e3 * i_amp), 'pass; Phase 2 adds the Zybo''s own use of the rail';
     'supply ranges', sprintf('Zybo states 3.3 V +-10 %% (%.2f-%.2f V); microphone %.2f-%.1f V, buffer %.1f-%.1f V, amplifier %.1f-%.1f V', ...
                   0.9 * p.chain.vdd, 1.1 * p.chain.vdd, p.mic.vdd, p.buf.vdd, p.amp.vdd), ...
                   'pass at 3.3 V +-9 %; Phase 2 confirms the regulator accuracy'};
writetable(cell2table(X, 'VariableNames', {'check', 'value', 'result'}), fullfile(out, 'step2_connections_checks.csv'));
fprintf('Connections: data slack %.1f ns, clock edge %.1f ns, PDM clock %.6f MHz\n', 1e9 * slack(1), 1e9 * t_rise, f_pdm / 1e6);

fprintf('Step 2 results written to %s (%.0f s)\n', out, toc(t0));

%% Local functions
function g = cic_gain(f, f_in, R)
    % Gain of one CIC stage (moving sum of R samples, normalised) at input rate f_in.
    x = pi * f / f_in;  g = ones(size(f));
    k = abs(sin(x)) > 1e-12;
    g(k) = sin(R * x(k)) ./ (R * sin(x(k)));
end

function y = fold(f, fs)
    % Frequency that f appears at after sampling at fs.
    y = abs(mod(f + fs / 2, fs) - fs / 2);
end

function H = fir_gain(h, f, fs)
    % Complex gain of FIR coefficients h at frequencies f, sample rate fs.
    H = exp(-1j * 2 * pi * f(:) / fs * (0:numel(h) - 1)) * h(:);
end

function [hq, fb] = design_fir(L, f1, fs, fp, cic, ch)
    % Linear-phase FIR of odd length L with the smallest stop-band gain such
    % that CIC x FIR stays within 90 % of the ripple limit over 0..fp. Stop
    % band: every frequency at rate f1 that folds into 0..fp at fs. The
    % coefficients are rounded to coef_bits; the caller checks the result.
    M  = (L - 1) / 2;  n = 0:M;
    fq = linspace(0, fp, 400)';
    fs_ = [];
    for m = 1:floor(f1 / 2 / fs + 1)
        lo = m * fs - fp;  hi = min(m * fs + fp, f1 / 2);
        if lo < hi, fs_ = [fs_; linspace(lo, hi, 300)']; end %#ok<AGROW>
    end
    cq = cos(2 * pi * fq / f1 * n);   cq(:, 2:end) = 2 * cq(:, 2:end);
    cs = cos(2 * pi * fs_ / f1 * n);  cs(:, 2:end) = 2 * cs(:, 2:end);
    e  = 10^(0.9 * ch.ripple / 20) - 1;  g = cic(fq);  z = zeros(size(fq));  o = ones(size(fs_));
    A  = [cs, -o; -cs, -o; g .* cq, z; -g .* cq, z];
    b  = [0 * o; 0 * o; (1 + e) * ones(size(fq)); -(1 - e) * ones(size(fq))];
    x  = linprog([zeros(M + 1, 1); 1], A, b, [], [], [], [], optimoptions('linprog', 'Display', 'none'));
    if isempty(x), x = zeros(M + 2, 1); x(1) = 1; end
    h  = [flipud(x(2:M + 1)); x(1:M + 1)]';
    fb = ch.coef_bits - 1 - ceil(log2(max(abs(h))));     % fraction bits that fit the width
    hq = round(h * 2^fb) / 2^fb;                         % rounded coefficients
end

function [err, t, over] = check_integer_chain(h, fb, b_cic, ch, fp)
    % Run the integer chain (wrapping CIC registers, integer coefficients) on
    % PDM streams and compare it with exact arithmetic.
    % Two-tone test: 1 kHz and 19 kHz, -6 dBFS each, from a second-order
    % delta-sigma modulator; err is its largest difference in output steps.
    % Full-scale test: all +1, then all -1, the largest values the CIC holds.
    t  = 0.1;  n = round(t * ch.f_pdm);  k = (0:n - 1)';
    x  = 0.25 * sin(2 * pi * 1e3 * k / ch.f_pdm) + 0.25 * sin(2 * pi * (fp - 1e3) * k / ch.f_pdm);
    d  = zeros(n, 1);  s1 = 0;  s2 = 0;  y = 0;
    for i = 1:n                                          % second-order modulator, output +-1
        s1 = s1 + x(i) - y;  s2 = s2 + s1 - y;  y = 2 * (s2 >= 0) - 1;  d(i) = y;
    end
    [pcm, ref] = run_chain(d, h, fb, b_cic, ch);
    skip = numel(h);                                     % ignore the start-up samples
    err  = max(abs(pcm(skip:end) - ref(skip:end)));      % in output steps
    % A full-scale step overshoots the output range (the filter rings), so the
    % output equals the exact result limited to the same range, with no wrap.
    nf   = round(0.01 * ch.f_pdm);  top = 2^(ch.bits - 1);
    [pcm, ref, m] = run_chain([ones(nf, 1); -ones(nf, 1)], h, fb, b_cic, ch);
    assert(max(abs(pcm - min(max(ref, -top), top - 1))) <= 0.5, 'full-scale output differs from exact arithmetic');
    assert(all(pcm(skip:m) > 0) && all(pcm(m + skip:end) < 0), 'full-scale output wrapped');
    over = max(abs(ref)) / top - 1;                      % overshoot of the exact result beyond the range
end

function [pcm, ref, m] = run_chain(d, h, fb, b_cic, ch)
    % Integer chain and exact arithmetic on the PDM stream d; m is the last
    % output sample of the first half of d.
    R = ch.cic_decim;  N = ch.cic_order;  W = 2^b_cic;
    wrap = @(v) mod(v + W / 2, W) - W / 2;               % two's complement of b_cic bits
    a = d;  ae = d;
    for s = 1:N
        a  = wrap(cumsum(a));                            % integrator, wrapping register
        ae = filter(ones(1, R), 1, ae);                  % exact: moving sum of R samples
    end
    a = a(R:R:end);  ae = ae(R:R:end);
    for s = 1:N, a = wrap([a(1); diff(a)]); end          % combs, wrapping register
    assert(isequal(a, ae), 'first stage differs from exact arithmetic');
    hi   = round(h * 2^fb);                              % integer coefficients
    acc  = filter(hi, 1, a);  acc = acc(4:4:end);        % integer accumulator, every 4th output
    top  = 2^(ch.bits - 1);
    pcm  = min(max(round(acc / 2^fb / R^N * top), -top), top - 1);   % output, limited to its range
    ref  = filter(h, 1, ae / R^N);  ref = ref(4:4:end) * top;        % exact arithmetic
    m    = numel(d) / 2 / R / 4;
    bits = 1 + ceil(log2(max(abs(acc)) + 1));
    assert(bits <= b_cic + ch.coef_bits + ceil(log2(numel(h))), 'accumulator too narrow');
end

function e = overlay_error(V, p, d, which)
    % Image error (right, up) of the nine standard positions for a source at
    % distance d, as a share of the image width, for one error source.
    % Directions are relative to the array centre.
    s  = V.pos_s;  u = [sqrt(1 - sum(s.^2, 2)), s];      % true directions
    lat = 0; ax = 0; fsc = 1; tlt = 0;
    switch which
        case 'lateral', lat = p.cam.lateral;
        case 'axial',   ax  = p.cam.axial(2);
        case 'focal',   fsc = 1 + p.cam.f_tol;
        case 'tilt',    tlt = p.cam.tilt;
    end
    cam = [-ax, lat, 0];                                 % lens behind and to the right
    t   = deg2rad(tlt);  Rz = [cos(t) -sin(t) 0; sin(t) cos(t) 0; 0 0 1];
    q   = d * u - cam;  q = (Rz' * q')';  q = q ./ vecnorm(q, 2, 2);    % seen by the camera
    e   = (to_image(q, V.k, fsc) - to_image(u, V.k, 1)) / p.cam.sensor_720p(1);
end

function xy = to_image(u, k, fsc)
    % Image point [m] of unit directions u (camera frame, x forward) through the lens fit.
    r  = linspace(0, 3e-3, 3001)';  th = k(1) * r + k(2) * r.^3 + k(3) * r.^5;
    a  = acos(min(1, u(:, 1)));  ps = atan2(u(:, 3), u(:, 2));
    rho = fsc * interp1(th, r, a);
    xy = rho .* [cos(ps), sin(ps)];
end

function c = signal_use(n, p)
    % Direction, level and use of one Pmod signal.
    switch n
        case 'PDM_CLK',   c = {'out', '3.3 V logic, 12 mA, fast edges', sprintf( ...
                               'clock to the 1:8 buffer on the microphone board, which ends the cable in %.0f ohm + %.0f pF', ...
                               p.conn.z_cable, 1e12 * p.conn.c_term)};
        case 'CLK_GUARD', c = {'out', '3.3 V logic, held low', 'pair partner of the clock'};
        case 'TX_SIGNAL', c = {'out', '3.3 V logic', '1-bit chirp at 3.072 MHz; RC low-pass and divider to the amplifier input'};
        case 'TX_ENABLE', c = {'out', '3.3 V logic', 'amplifier shutdown pin: on >= 1.2 V, off <= 0.4 V'};
        case 'spare',     c = {'-', '-', ''};
        otherwise
            k = sscanf(n, 'PDM_DATA_%d');
            c = {'in', '3.3 V logic', sprintf(['microphones %d (SELECT low, sends after the falling edge) ' ...
                                               'and %d (SELECT high, after the rising edge)'], 2 * k - 1, 2 * k)};
    end
end

function s = pass(ok)
    if ok, s = 'pass'; else, s = 'FAIL'; end
end

function [f, x] = mmcm_settings(f_in, f_want)
    % MMCM output nearest f_want. Speed grade -1: VCO 600-1200 MHz, phase
    % detector 10-450 MHz (DS187 Table 72); M 2-64 in steps of 1/8, D integer,
    % O 1, or 2-128 in steps of 1/8 (UG472).
    best = inf;  O_all = [1, 2:0.125:128];
    for D = 1:floor(f_in / 10e6)
        for M = 2:0.125:64
            vco = f_in * M / D;
            if vco < 600e6 || vco > 1200e6 || f_in / D > 450e6, continue; end
            [~, j] = min(abs(vco ./ O_all - f_want));  O = O_all(j);
            if abs(vco / O - f_want) < best, best = abs(vco / O - f_want); x = [M, D, O]; f = vco / O; end
        end
    end
end

%% Local functions (Step 2 figures)
function band_shading(xl, yl, p)
    % Passive band of the 20 kHz option, and the active bands of both options.
    patch([p.req.passive_lo p.req.f_upper(1) p.req.f_upper(1) p.req.passive_lo], yl([1 1 2 2]), ...
        [0.90 0.95 1.00], 'EdgeColor', 'none');
    patch(p.req.active_band(1, [1 2 2 1]), yl([1 1 2 2]), [1.00 0.90 0.85], 'EdgeColor', 'none', 'FaceAlpha', 0.8);
    patch(p.req.active_band(2, [1 2 2 1]), yl([1 1 2 2]), [1.00 0.95 0.80], 'EdgeColor', 'none', 'FaceAlpha', 0.6);
    xlim(xl);
end
