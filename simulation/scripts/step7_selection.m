%STEP7_SELECTION Step 7 of the Phase 1 plan: the chosen design and what the
%   build must check.
%   Run from any folder:  run('simulation/scripts/step7_selection.m')
%   Reads the results of Steps 2, 4, 5 and 6; runs in seconds.
%   Writes to simulation/results/step7/:
%     step7_comparison    every requirement with a limit, for each design that passed
%                         Steps 5 and 6: worst value and margin
%     step7_trace         every Step 1 requirement: value, result of the chosen design, evidence
%     step7_decisions     every design decision: value, step, evidence, assumption, remaining risk
%     step7_channels      every microphone: number, position, rotation, data line, SELECT,
%                         clock output, Pmod port and pin, FPGA pin
%     step7_groups        every clock output: its microphones, data lines and the chain through them
%     step7_parts         every part: quantity, price, its basis and where it was read; owned parts marked
%     step7_build_checks  every check left for the hardware, with its build phase
%   Figure: step7_board (microphone numbers, data lines and clock groups).

clear; close all;  t0 = tic;
sim = fileparts(fileparts(mfilename('fullpath')));
addpath(sim);
p   = parameters();  res = fullfile(sim, 'results');
out = fullfile(res, 'step7');
if ~exist(out, 'dir'), mkdir(out); end
make_png = ~strcmp(getenv('ECHOVISION_NO_PLOTS'), '1');
rd  = @(f) readtable(fullfile(res, f), 'TextType', 'string', 'Delimiter', ',');

%% 1. Candidates: the designs that meet every requirement of Steps 5 and 6
S5 = rd('step5/step5_summary.csv');  S6 = rd('step6/step6_summary.csv');
S6 = S6(~startsWith(S6.requirement, "Reported"), :);       % reported rows have no limit
des  = unique(S5.design, 'stable');
cand = des(arrayfun(@(d) all(S5.pass(S5.design == d) == 1) && all(S6.pass(S6.design == d) == 1), des));
fprintf('Designs that pass Steps 5 and 6: %s\n', strjoin(cand, ', '));

%% 2. Comparison and choice
% Every result with a limit, for each candidate: the Step 4 results of its
% layout, the Step 5 and Step 6 summaries and the passive speed S1 (Step 5
% load table; S2 is in the Step 6 summary). Margin: the distance from the
% worst value to the limit, as a share of the limit. Choice: the design whose
% thinnest margin is the largest.
T4 = rd('step4/step4_shortlist.csv');  T4 = T4(T4.status == "shortlisted", :);
B4 = rd('step4/step4_best.csv');  L5 = rd('step5/step5_load.csv');  L6 = rd('step6/step6_load.csv');
lab4 = ["P4 main-response width at 5 kHz"; "A4 main-response width at 14 kHz"; ...
    "P5 unwanted peak at any frequency"; "A5 unwanted peak at any frequency"; "F5 pattern measure Q"];
lab1 = ["S1 time per map (s), the same for every design"; "S1 delay from the end of the window to the display (s)"];
vn  = {'step', 'design', 'requirement', 'worst'};
one = @(st, d, req, w) table(repmat(st, numel(req), 1), repmat(d, numel(req), 1), req, w, 'VariableNames', vn);
all_rows = @(st, S) table(repmat(st, height(S), 1), S.design, S.requirement, arrayfun(@val, S.worst), 'VariableNames', vn);
Q = [all_rows(5, S5); all_rows(6, S6)];                    % every result: step, design, requirement, worst value
for d = cand'
    b = best4(T4, B4, d);
    Q = [Q; one(4, d, lab4, [b.width_passive_deg; b.width_active_deg; b.peak_passive_dB; b.peak_active_dB; b.pattern_Q]); ...
        one(5, d, lab1, [L5.time_per_map_s; L5.delay_s])]; %#ok<AGROW>
end
qv = @(st, d, req) val(Q.worst(Q.step == st & Q.design == d & Q.requirement == req));
r = p.req;  le = 1;  ge = -1;                               % limit is a maximum (le) or a minimum (ge)
lim = {
    4, lab4(1), r.width_p, le;
    4, lab4(2), r.width_a, le;
    4, lab4(3), r.peak_limit, le;
    4, lab4(4), r.peak_limit, le;
    4, lab4(5), r.pattern_min, ge;
    5, "Unwanted peak in the full-band map, standard positions (P5 per frequency: met in Step 4)", r.peak_limit, le;
    5, "V2 unwanted peak from the worst outside direction", r.peak_limit, le;
    5, "P6 direction error, input SNR 0, 10 and 20 dB", r.dir_err, le;
    5, "P6 direction error, true speed of sound, 18-25 C and 20-80 % humidity", r.dir_err, le;
    5, "P7 two sources: largest peak error", r.pair_err, le;
    5, "P7 two sources: smallest dip", r.pair_dip, ge;
    5, "P8 level difference error", r.rel_err, le;
    5, "P9 contrast at 0 dB input SNR", r.contrast, ge;
    5, "P10 noise-only variation (worst of the noise records)", r.noise_var, le;
    5, "Spreads, Step 2 size: unwanted peak", r.peak_limit, le;
    5, "Spreads, Step 2 size: direction error", r.dir_err, le;
    5, "Spreads, Step 2 size: two-source peak error", r.pair_err, le;
    5, "Spreads, Step 2 size: two-source dip", r.pair_dip, ge;
    5, "Spreads, Step 2 size: level difference error", r.rel_err, le;
    5, "Spreads: largest size meeting every limit (times the Step 2 size, up to 16 tried)", 1, ge;
    5, lab1(1), 1 / r.rate_p, le;
    5, lab1(2), r.delay_p, le;
    6, "A6 direction error, 0.8 and 3 m", r.dir_err, le;
    6, "A6 distance error (cm), 0.8 and 3 m", 100 * r.dist_err, le;
    6, "A6 with the true speed of sound, 18-25 C and 20-80 % humidity: direction error", r.dir_err, le;
    6, "A6 with the true speed of sound, 18-25 C and 20-80 % humidity: distance error (cm)", 100 * r.dist_err, le;
    6, "A7 echo pairs: largest distance error (cm)", 100 * r.dist_err, le;
    6, "A7 echo pairs: smallest dip", r.pair_dip, ge;
    6, "A8 echo above the noise floor, noise 20 dB below the echo", r.echo_snr, ge;
    6, "Unwanted peak in the angle map (A5 per frequency: met in Step 4)", r.peak_limit, le;
    6, "Side peak in distance (A5 limit)", r.peak_limit, le;
    6, "Spreads, Step 2 size: direction error", r.dir_err, le;
    6, "Spreads, Step 2 size: distance error (cm)", 100 * r.dist_err, le;
    6, "Spreads: largest size meeting every limit (times the Step 2 size, up to 16 tried)", 1, ge;
    6, "S2 time per map (s), the same for every design", 1 / r.rate_a, le;
    6, "S2 delay from the chirp to the display (s)", r.delay_a, le};
for st = [4 5 6]                                            % every result has its limit, and no other
    assert(isempty(setxor(unique(Q.requirement(Q.step == st)), [lim{[lim{:, 1}] == st, 2}])), 'Step %d rows and limits differ', st);
end
nl = size(lim, 1);  nc = numel(cand);  W = zeros(nl, nc);  M = zeros(nl, nc);
for k = 1:nl
    for j = 1:nc
        W(k, j) = qv(lim{k, 1}, cand(j), lim{k, 2});
        M(k, j) = 100 * lim{k, 4} * (lim{k, 3} - W(k, j)) / abs(lim{k, 3});
    end
end
[thin, kt] = min(M, [], 1);  [~, jc] = max(thin);  name = cand(jc);
C = table(string(arrayfun(@(s) sprintf('Step %d', s), [lim{:, 1}]', 'UniformOutput', false)), [lim{:, 2}]', ...
    string(arrayfun(@(k) sprintf('%s %g', ternary(lim{k, 4} == le, '<=', '>='), lim{k, 3}), (1:nl)', 'UniformOutput', false)), ...
    'VariableNames', {'step', 'requirement', 'limit'});
for j = 1:nc
    C.(char(cand(j) + "_worst")) = W(:, j);  C.(char(cand(j) + "_margin_pct")) = M(:, j);
end
writetable(C, fullfile(out, 'step7_comparison.csv'));
for j = 1:nc
    fprintf('%s: thinnest margin %.0f %% (%s)\n', cand(j), thin(j), lim{kt(j), 2});
end
fprintf('Chosen: %s\n', name);

%% 3. The chosen layout and the upper frequency (O1)
assert(all(endsWith(cand, "_o1")), 'a design of the 15 kHz option passed: O1 must be compared');
b4 = best4(T4, B4, name);
Z  = load(fullfile(res, 'step4', 'cases', sprintf('%s_%d_o1.mat', b4.family, b4.integer)), 'R');
L  = Z.R.rot(strcmp({Z.R.rot.name}, b4.rotation)).L;

%% 4. Microphone numbers: data lines and clock groups (Step 2 2H)
% Seen from behind the board (the side the microphones are on), angles are
% counted clockwise from straight up.
% - Data lines: the 32 pairs with the shortest total distance (exact, by
%   integer programming over every possible pair).
% - Clock groups: the pairs in clockwise order of their midpoints; every 4
%   in turn (8 microphones) share one clock-buffer output.
% - Numbers: lines in that order; on each line the first microphone
%   clockwise has SELECT low (odd number), the other SELECT high (even).
n   = p.req.n_mics;  pos = L.pos;  np = n / 2;              % microphones, data lines
n_out = p.buf.fanout;  m_out = n / n_out;  l_out = m_out / 2;  % clock outputs; microphones and data lines per output
cw  = @(q) mod(atan2(q(:, 1), q(:, 2)), 2 * pi);          % clockwise from up
D   = sqrt((pos(:, 1) - pos(:, 1)').^2 + (pos(:, 2) - pos(:, 2)').^2);
[I, J] = find(triu(true(n), 1));  ne = numel(I);
A   = sparse([I; J], [1:ne, 1:ne]', 1, n, ne);           % each microphone in exactly one pair
x   = intlinprog(D(sub2ind([n n], I, J)), 1:ne, [], [], A, ones(n, 1), zeros(ne, 1), ones(ne, 1), ...
    optimoptions('intlinprog', 'Display', 'off'));
pr  = [I(x > 0.5), J(x > 0.5)];  assert(size(pr, 1) == np, 'no pairing found');
for k = 1:np                                              % first microphone clockwise first
    if mod(cw(pos(pr(k, 2), :)) - cw(pos(pr(k, 1), :)), 2 * pi) > pi, pr(k, :) = pr(k, [2 1]); end
end
mid = (pos(pr(:, 1), :) + pos(pr(:, 2), :)) / 2;
[~, ord] = sortrows([cw(mid), vecnorm(mid, 2, 2)]);  pr = pr(ord, :);
dline = zeros(n, 1);  number = zeros(n, 1);
dline(pr(:, 1)) = 1:np;  dline(pr(:, 2)) = 1:np;  number(pr(:, 1)) = 2 * (1:np) - 1;  number(pr(:, 2)) = 2 * (1:np);
grp = ceil(dline / l_out);
dl  = D(sub2ind([n n], pr(:, 1), pr(:, 2)));                % length of each data line
rr  = vecnorm(pos, 2, 2);  ring = abs(rr(pr(:, 1)) - rr(pr(:, 2))) < 1e-4;   % both microphones on one ring
PM = perms(1:m_out);  chain = zeros(n_out, 1);  pair_d = zeros(n_out, 1);
for g = 1:n_out
    m = find(grp == g);  Dg = D(m, m);
    chain(g)  = min(sum(Dg(sub2ind([m_out m_out], PM(:, 1:end - 1), PM(:, 2:end))), 2));   % shortest chain through the group
    pair_d(g) = max(dl(grp(pr(:, 1)) == g));
end
assert(isequal(sort(number), (1:n)'), 'every microphone has one number');
% Clock edge at the microphones with the chain as trace (Step 2 2H:
% 2.2 x buffer output resistance x load). The trace load of one output is
% limited by the clock-trace rule (Step 2 2C), which every group must fit.
c_chain = p.conn.c_board * chain;
t_edge = 2.2 * p.buf.r_out * (m_out * p.mic.c_clk + c_chain);
c_max  = p.rule.clk_trace;                                    % largest trace load of one output
run_max = c_max / p.conn.c_board - chain;                     % trace left for the run from the buffer
assert(all(run_max > 0), 'a clock group does not fit inside the clock-trace rule');
CN = rd('step2/step2_connections.csv');
rot = mod(rad2deg(L.rot), 360);  [~, back] = sort(number);
ch = table((1:n)', 1e3 * pos(back, 1), 1e3 * pos(back, 2), rot(back), dline(back), ...
    repmat(["low"; "high"], n / 2, 1), grp(back), back, 'VariableNames', ...
    {'microphone', 'Y_mm', 'Z_mm', 'rotation_deg', 'data_line', 'SELECT', 'clock_output', 'step4_index'});
key = compose("PDM_DATA_%02d", ch.data_line);  [~, ic] = ismember(key, CN.signal);
ch.pmod_port = CN.port(ic);  ch.pmod_pin = string(CN.pmod_pin(ic));  ch.fpga_pin = CN.fpga_pin(ic);
writetable(ch, fullfile(out, 'step7_channels.csv'));
G = table((1:n_out)', compose("%d-%d", m_out * (0:n_out - 1)' + 1, m_out * (1:n_out)'), ...
    compose("%d-%d", l_out * (0:n_out - 1)' + 1, l_out * (1:n_out)'), 1e3 * pair_d, 1e3 * chain, ...
    1e12 * c_chain, 1e9 * t_edge, 1e3 * run_max, 'VariableNames', {'clock_output', 'microphones', ...
    'data_lines', 'longest_pair_mm', 'shortest_chain_mm', 'chain_pF', 'clock_edge_ns', 'run_from_buffer_max_mm'});
writetable(G, fullfile(out, 'step7_groups.csv'));
fprintf('Clock groups: chain %.0f-%.0f mm, clock edge %.1f-%.1f ns (limit 13 ns)\n', ...
    1e3 * min(chain), 1e3 * max(chain), 1e9 * min(t_edge), 1e9 * max(t_edge));

%% 5. Parts with their price (read on the date below)
% Every part the device needs that Phase 1 selected. Owned parts are listed
% without a price and are not in the total.
read_on = "2026-12-26";
PT = {
 "IM72D128V01XTMA1", "microphone", 64, 1.8208, "price at 50 or more", "Digi-Key US, product page";
 "1 uF 0402 X5R, e.g. CL05A105KA5NQNC", "microphone supply", 64, 0.19, "single-unit price (upper bound)", "Digi-Key US, search listing";
 "100 nF 0402 X7R, e.g. CL05B104KO5NNNC", "microphone supply", 64, 0.0136, "price at 50 or more", "Digi-Key US, product page";
 "CDCLVC1108PWR", "clock buffer, 1:8", 1, 5.55, "single unit", "Digi-Key US, product page";
 "100 ohm resistor, 0402", "end of the clock cable", 1, 0.10, "estimate", "-";
 "100 pF capacitor, 0402 C0G", "end of the clock cable", 1, 0.10, "estimate", "-";
 "PAM8302AASCR", "transmitter amplifier", 1, 0.66, "single unit", "Digi-Key US, search listing";
 "ND16FA-6", "transmitter", 1, 8.98, "single unit", "Parts Express (275-025), product page";
 "Pmod cable 2 x 6 pins, 7 inch (240-109)", "board to Zybo", 5, 5.00, "single unit", "Digi-Key US, product page";
 "Pcam 5C (410-358)", "camera", 1, 53.00, "single unit", "Digi-Key US, search listing";
 "Zybo Z7-20", "processing and video output", 1, NaN, "owned", "-";
 "Zybo power adapter, 5 V", "power (L2)", 1, NaN, "owned", "-";
 "HDMI cable", "video to the display", 1, NaN, "owned", "-"};
PT = cell2table(PT, 'VariableNames', {'part', 'use', 'quantity', 'unit_price_USD', 'price_basis', 'source'});
PT.total_USD = PT.quantity .* PT.unit_price_USD;  PT.total_USD(isnan(PT.total_USD)) = 0;
PT.read_on = repmat(read_on, height(PT), 1);  PT.read_on(PT.price_basis == "owned") = "-";
total = sum(PT.total_USD);
PT.unit_price_USD = string(PT.unit_price_USD);  PT.unit_price_USD(PT.price_basis == "owned") = "-";
writetable(PT, fullfile(out, 'step7_parts.csv'));
fprintf('Parts to buy: %.2f USD (board, assembly and the Phase 2 circuit parts not included)\n', total);

%% 6. Requirement trace: every Step 1 requirement for the chosen design
v  = @(st, s) qv(st, name, s);                              % worst value of the chosen design, by step and label
R6 = rd('step6/step6_summary.csv');  rep = @(s) val(R6.worst(R6.design == name & R6.requirement == s));
K4  = rd(sprintf('step4/step4_card_%s.csv', name));         % the chosen design's widths over frequency
w2k = val(K4.width_centre_deg(K4.f_Hz == p.req.passive_lo));  % at 2 kHz the corner source has no -3 dB edge in the view
CAM = rd('step2/step2_camera.csv');
cal = max(CAM{CAM.error_source == "all together (sum of the worst cases)", startsWith(CAM.Properties.VariableNames, 'cal_')});
unc = max(CAM{CAM.error_source == "all together (sum of the worst cases)", startsWith(CAM.Properties.VariableNames, 'uncal_')});
f = @(varargin) string(sprintf(varargin{:}));
TR = [
 "P1", "Passive band", "2 kHz to the O1 upper frequency", "2-20 kHz (O1: 20 kHz)", "yes", "Step 7 (this step)";
 "P2", "Sounds", "speech, music, machinery; single and simultaneous", "flat and falling (-3 dB per octave) spectra; one and two sources", "yes", "Step 5 (5A, 5C)";
 "P3", "Source distance", "0.5-5 m", "every case at 0.5 m and 5 m", "yes", "Step 5 (5C)";
 "P4", "Main-response width", "<= 30 deg at 5 kHz", f("%.1f deg (worst standard position); %.1f deg at 2 kHz, source at the centre, reported", ...
     v(4, lab4(1)), w2k), "yes", f("step4_best.csv, step4_card_%s.csv", name);
 "P5", "Strongest unwanted peak", "<= -6 dB; goal <= -10 dB", f("at most %.1f dB at any frequency; %.1f dB in the full-band map", ...
     v(4, lab4(3)), v(5, "Unwanted peak in the full-band map, standard positions (P5 per frequency: met in Step 4)")), "yes, and the goal", "step4_best.csv, step5_summary.csv";
 "P6", "Direction error", "<= 5 deg", f("%.2f deg; %.2f deg with the true speed of sound", v(5, "P6 direction error, input SNR 0, 10 and 20 dB"), ...
     v(5, "P6 direction error, true speed of sound, 18-25 C and 20-80 % humidity")), "yes", "step5_summary.csv";
 "P7", "Two sources", "each peak within 10 deg; dip >= 0.5 dB", f("%.2f deg; dip %.2f dB", v(5, "P7 two sources: largest peak error"), ...
     v(5, "P7 two sources: smallest dip")), "yes", "step5_summary.csv";
 "P8", "Relative power", "+-1 dB", f("%.2f dB", v(5, "P8 level difference error")), "yes", "step5_summary.csv";
 "P9", "Contrast", ">= 10 dB", f("%.1f dB", v(5, "P9 contrast at 0 dB input SNR")), "yes", "step5_summary.csv";
 "P10", "Noise-only map", "variation <= 1 dB", f("%.2f dB", v(5, "P10 noise-only variation (worst of the noise records)")), "yes", "step5_summary.csv";
 "P11", "Noise conditions", "input SNR 0, 10, 20 dB and noise only", "P6-P10 tested at these conditions", "yes", "Step 5 (5C)";
 "V1", "Map area", "the whole camera image", "scan and display grids cover the 1280 x 720 image", "yes", "Step 3 (3H), step3_view.png";
 "V2", "Sounds outside the view", "their unwanted peaks meet P5 and A5", f("%.1f dB from the worst outside direction", v(5, "V2 unwanted peak from the worst outside direction")), "yes", "step4_best.csv, step5_summary.csv";
 "A1", "Active band", "the O1 band", "3 ms sweep, 14-20 kHz", "yes", "step6_settings.csv";
 "A2", "Reflector distance", "0.8-3 m; 4 m reported", f("every case at 0.8 and 3 m; at 4 m %.2f deg and %.2f cm", rep("Reported: 4 m direction error"), rep("Reported: 4 m distance error (cm)")), "yes", "step6_summary.csv";
 "A3", "Reference reflector", "30 x 30 cm panel, facing; tilted 20 deg reported", f("facing panels; tilted panel %.1f dB above the noise floor", rep("Reported: tilted panel, echo above the noise floor (smallest)")), "yes", "step6_summary.csv";
 "A4", "Main-response width", "<= 15 deg at 14 kHz", f("%.1f deg (worst standard position)", v(4, lab4(2))), "yes", "step4_best.csv";
 "A5", "Strongest unwanted peak", "<= -6 dB; goal <= -10 dB", f("at most %.1f dB at any frequency; %.1f dB in the angle map; side peak in distance %.1f dB", ...
     v(4, lab4(4)), v(6, "Unwanted peak in the angle map (A5 per frequency: met in Step 4)"), v(6, "Side peak in distance (A5 limit)")), ...
     "yes, and the goal", "step4_best.csv, step6_summary.csv";
 "A6", "Direction and distance error", "<= 5 deg and <= 5 cm", f("%.2f deg, %.2f cm; with the true speed of sound %.2f deg, %.2f cm", ...
     v(6, "A6 direction error, 0.8 and 3 m"), v(6, "A6 distance error (cm), 0.8 and 3 m"), ...
     v(6, "A6 with the true speed of sound, 18-25 C and 20-80 % humidity: direction error"), ...
     v(6, "A6 with the true speed of sound, 18-25 C and 20-80 % humidity: distance error (cm)")), "yes", "step6_summary.csv";
 "A7", "Two echoes in distance", "each within 5 cm; dip >= 0.5 dB", f("%.2f cm; dip %.1f dB", v(6, "A7 echo pairs: largest distance error (cm)"), ...
     v(6, "A7 echo pairs: smallest dip")), "yes", "step6_summary.csv";
 "A8", "Echo sensitivity", ">= 10 dB", f("%.1f dB", v(6, "A8 echo above the noise floor, noise 20 dB below the echo")), "yes", "step6_summary.csv";
 "A9", "Audibility", "<= 70 dB SPL at 1 m; public exposure limits", ...
     "70 dB SPL at 1 m; 47.4 dB SPL in the 20 kHz third-octave band against the 70 dB ICNIRP public limit", "yes", "Step 2 (2F)";
 "C1", "Video", "1280 x 720, 30 frames/s", "Pcam 5C 720p mode, up to 60 frames/s", "yes, by the part", "Step 2 (2A)";
 "C2", "Overlay error", "<= 5 % of the image width", f("%.2f %% after calibration at 2 m (%.1f %% without)", cal, unc), "yes, with the calibration", "step2_camera.csv";
 "S1", "Passive speed", ">= 10 maps/s; delay <= 300 ms", f("%.0f ms per map; delay %.0f ms", 1e3 * L5.time_per_map_s, 1e3 * L5.delay_s), "yes, with the FPGA", "step5_load.csv";
 "S2", "Active speed", ">= 5 maps/s; delay <= 600 ms", f("%.0f ms per map; delay %.0f ms", 1e3 * L6.time_per_map_s, 1e3 * L6.delay_s), "yes, with the FPGA", "step6_load.csv";
 "F1", "Microphones", "64 on one flat board", "64", "yes", "step7_channels.csv";
 "F2", "Board size", "<= 200 x 200 mm", f("200 x 200 mm; outer microphones at %.1f mm from the centre", b4.radius_mm), "yes", "step4_best.csv";
 "F3", "Camera", "lens through the centre hole; no cell over the hole clearance", "every rule met", "yes", "step4_best.csv";
 "F4", "Screw holes", "at the board edge; camera mounted outside the layout", "M3 at the four corners, keep-outs met", "yes", "Step 2 (2C), step4_best.csv";
 "F5", "Pattern", "Q >= 0.75", f("Q = %.2f", v(4, lab4(5))), "yes", "step4_best.csv";
 "L1", "Platform", "Zybo Z7-20", "Zybo Z7-20", "yes", "Step 2 (2A)";
 "L2", "Power", "external supply, no battery", "the board takes 3.3 V from the Zybo's Pmod ports", "yes", "Step 2 (2H)";
 "L3", "Environment", "indoors, 18-25 C, 20-80 % humidity", f("direction error at most %.2f deg (passive), %.2f deg and %.2f cm (active) at the true speed of sound", ...
     v(5, "P6 direction error, true speed of sound, 18-25 C and 20-80 % humidity"), ...
     v(6, "A6 with the true speed of sound, 18-25 C and 20-80 % humidity: direction error"), ...
     v(6, "A6 with the true speed of sound, 18-25 C and 20-80 % humidity: distance error (cm)")), "yes", "step5_summary.csv, step6_summary.csv";
 "L4", "Cost", "no target; reported and judged", f("%.0f USD to buy, the microphones %.0f %% of it; the Zybo, its power adapter and the HDMI cable owned", ...
     total, 100 * PT.total_USD(1) / total), "reported; acceptable for one prototype", "step7_parts.csv"];
writetable(array2table(TR, 'VariableNames', {'id', 'requirement', 'value', 'result', 'met', 'evidence'}), ...
    fullfile(out, 'step7_trace.csv'));

%% 7. Decisions: every design value, with its step, evidence, assumption and risk
ST5 = rd('step5/step5_settings.csv');  ST6 = rd('step6/step6_settings.csv');
s5 = @(k) ST5.value(ST5.setting == k);  s6 = @(k) ST6.value(ST6.setting == k);
[ms, ks] = sort(M(:, jc));  close2 = [lim{ks(1:2), 2}];      % the two requirements closest to their limits
assert(all(startsWith(close2, "P")), 'the closest requirements are not passive: name their build phase');
assert(s6("chirp edges") == "cosine, 0 % of the chirp", 'the chirp edges changed: update the chirp decision');
DC = [
 "Layout", f("%s: 3 rings of %s microphones at %s mm, cells along the rings", name, ...
     strjoin(string(groupcounts(round(1e5 * rr))'), ", "), strjoin(compose("%.1f", 1e3 * unique(round(rr, 5))'), ", ")), ...
     "Steps 4 and 7", f("the largest thinnest margin: %s, %.0f %% of its limit (next design %.0f %%)", ...
     close2(1), thin(jc), max(thin(setdiff(1:nc, jc)))), "microphone spreads as Step 2", ...
     f("%s (%.0f %%) and %s (%.0f %%) are the closest to their limits (Phase 4)", close2(1), ms(1), close2(2), ms(2));
 "Upper frequency (O1)", "20 kHz: passive 2-20 kHz, active 14-20 kHz", "Step 7", ...
     "every 15 kHz design fails P7 and P8 (Step 5); narrower spots and pulses (Step 6)", ...
     "microphone response as Step 2", "its rise of up to 3.5 dB near 19 kHz is left out of the active results (Phase 5)";
 "Pattern limit (F5)", "Q >= 0.75", "Step 3", ...
     "of the Step 3 example layouts, every one that looks like its pattern has Q >= 0.75; the highest that does not has 0.62", "-", "-";
 "Microphone", "IM72D128V01, 3.3 V", "Step 2", "lowest self-noise; overload well above the direct sound", ...
     "performance at 3.3 V equals the 1.8 V data", "noise or sensitivity differ at 3.3 V (Phase 3)";
 "Transmitter and amplifier", "ND16FA-6 above the top edge; PAM8302A at 0.45 V rms", "Step 2", ...
     "70 dB SPL at 1 m in the band; exposure limits met", "amplifier wake-up within 100 ms", ...
     "a different chirp level, a slower wake-up or a switch-off click (Phase 5)";
 "Clock", "3.072 MHz from the FPGA; one 1:8 buffer (CDCLVC1108), 8 microphones per output", "Step 2", ...
     "data timing margin and clock edges at the trace limit, Step 2 (2H)", "electrical values assumed in Step 2 (2H)", ...
     "the real values reduce the timing margin or slow the clock edge (Phases 2 and 3)";
 "Recording", "48 kHz, 16 bits; running sums (order 5) and one FIR filter", "Step 2", ...
     "gain within 0.1 dB over 0-20 kHz; folded sound rejected by at least 70 dB", "-", ...
     "noise floor after the filters above the datasheet value (Phase 3)";
 "Passive window", s5("window"), "Step 5", "shortest that meets P10", "-", "-";
 "Aiming distance", s5("aiming distance"), "Step 5", "every 0.5 m pair meets P7 and P8", "-", "-";
 "Passive map step", s5("map step of the device"), "Step 5", "a quarter of the narrowest main response", "-", "-";
 "Chirp", "3 ms linear sweep, 14-20 kHz, no tapered edges; 70 dB SPL at 1 m", "Steps 2 and 6", ...
     "meets A6, A7 and the side-peak goal", "-", "transmitter ringing widens the echoes (Phase 5)";
 "Direct-sound cut", f("%s (simulation, ideal filters)", s6("direct sound cut")), "Step 6", "the direct sound has ended at the farthest microphone", ...
     "no ringing after the chirp", "the device cut and the ringing gap are those of Step 2 (2F); ringing longer than that needs a later cut (Phase 5)";
 "Active grid", s6("device grid"), "Step 6", "a quarter of the narrowest angle and range width", "-", "-";
 "Speed of sound", "343 m/s, fixed", "Steps 5 and 6", "errors over 18-25 C and 20-80 % humidity within A6 and P6", "-", ...
     f("%.2f cm at 3 m, 25 C and 80 %% humidity; measuring the temperature and humidity removes it (Phase 6)", ...
     v(6, "A6 with the true speed of sound, 18-25 C and 20-80 % humidity: distance error (cm)"));
 "Processing", f("the FPGA does the sums, using %.0f %% of its capacity in passive mode and %.0f %% in active mode", ...
     100 * L5.fpga_share_needed, 100 * L6.fpga_share_needed), "Steps 5 and 6", "the ARM alone is too slow", ...
     "ARM speed as Step 5 (5E)", "the ARM is slower than assumed (Phase 4)";
 "Camera calibration", "at 2 m, needed", "Step 2", f("%.2f %% after calibration against 5 %%", cal), ...
     "mount within the Step 2 (2G) errors", "a larger mount error raises the overlay error (Phases 2 and 4)";
 "Microphone numbers", "data lines: the pairs with the shortest total distance; clock outputs: 4 pairs each, clockwise", "Step 7", ...
     f("%d of %d lines join ring neighbours, %.0f mm apart at most; chains %.0f-%.0f mm, clock edge at most %.1f ns", ...
     sum(ring), np, 1e3 * max(dl(ring)), 1e3 * min(chain), 1e3 * max(chain), 1e9 * max(t_edge)), ...
     "-", "the routing may reorder lines between ports (Phase 2)"];
writetable(array2table(DC, 'VariableNames', {'decision', 'value', 'step', 'evidence', 'assumption', 'remaining_risk'}), ...
    fullfile(out, 'step7_decisions.csv'));

%% 8. Build checks: every check left for the hardware, with its build phase (roadmap)
BC = [
 "Phase 2", "Connector positions, routing and trace lengths; data traces within the 0.3 m assumed (1.3 m allowed)", "Step 2 (2C, 2H)";
 "Phase 2", f("Clock trace load of each buffer output at most %.0f pF, chain included (about %.0f mm at 130 pF/m)", ...
     1e12 * c_max, 1e3 * c_max / p.conn.c_board), "Step 2 (2C, 2H), Step 7";
 "Phase 2", "Camera mount: lens within 0.5 mm of the centre, entrance at most 12 mm behind the front face, tilt at most 1 deg", "Step 2 (2G)";
 "Phase 2", "Transmitter mount at its drawn centre, flange 2 mm above the top edge", "Step 2 (2C)";
 "Phase 2", "Space behind the board for the rear isolation", "plan (simulation assumptions)";
 "Phase 2", "PCB maker: 4 layers, 0.3 mm holes, sound holes within 0.1 mm", "Step 2 (2A)";
 "Phase 2", "Zybo 3.3 V regulator accuracy (at most 3.6 V at the board) and the rail's own load", "Step 2 (2H)";
 "Phase 2", "FPGA output resistance at most 47 ohm (from the FPGA maker's electrical model of the pin, IBIS), or a different termination; 10 pF clock input, 100 ohm cable, up to 1 kohm in series on JA", "Step 2 (2H)";
 "Phase 2", "Stock and quote, including the board, its assembly and the supply and amplifier circuits", "roadmap, Step 7";
 "Phase 2", "Live 1280 x 720 video at 30 frames/s through the lens hole", "Step 1 (C1)";
 "Phase 3", "Every channel comes from the microphone of the channel table", "Step 7";
 "Phase 3", "PDM timing from the final FPGA constraints (margin: Step 2, 2H)", "Step 2 (2H)";
 "Phase 3", "Clock settings confirmed by the FPGA tools", "Step 2 (2H)";
 "Phase 3", "Noise floor after the filters matches the datasheet signal-to-noise ratio", "Step 2 (2E)";
 "Phase 3", "Microphone performance at 3.3 V equals its 1.8 V data", "Step 2 (2B)";
 "Phase 3", "Fixed delay of the PDM filters, measured once and subtracted", "Step 6 (unknowns)";
 "Phase 4", "ARM speed (2 multiply-adds per clock, a third usable)", "Step 5 (5E)";
 "Phase 4", "Camera calibration at 2 m", "Step 1 (C2), Step 2 (2G)";
 "Phase 4", "Gain and phase spreads of the real microphones (assumed +-1.5 dB, +-5 deg)", "Step 2 (2A)";
 "Phase 4", "Rear sound and room reflections, not simulated", "plan (simulation assumptions)";
 "Phase 4", "Passive requirements P4-P10 and S1 measured", "Step 5";
 "Phase 5", "Amplifier wake-up within 100 ms and its switch-off click", "Step 2 (2F)";
 "Phase 5", "Chirp level 70 dB SPL at 1 m", "Step 1 (A9), Step 2 (2F)";
 "Phase 5", "Transmitter ringing ends within the gap between the device's direct-sound cut and the nearest echo (Step 2, 2F)", "Step 6 (unknowns)";
 "Phase 5", "Fixed delay of the amplifier, measured once and subtracted", "Step 6 (unknowns)";
 "Phase 5", "Echoes of real reflectors: shape, edges, surface", "Step 6 (unknowns)";
 "Phase 5", "Microphone rise of up to 3.5 dB near 19 kHz: range width and side peaks", "Step 6 (unknowns)";
 "Phase 5", "Transmitter position as mounted", "Step 6 (unknowns)";
 "Phase 5", "Active requirements A4-A8 and S2 measured", "Step 6";
 "Phase 6", "Both modes over 18-25 C and 20-80 % humidity, mode switching, long operation, safe transmitter output; actual cost", "roadmap"];
writetable(array2table(BC, 'VariableNames', {'phase', 'check', 'source'}), fullfile(out, 'step7_build_checks.csv'));

%% 9. Board figure: microphone numbers, data lines and clock groups
if make_png
    h = p.req.board_max / 2;  tx_z = p.tx.pos(3);  orange = [0.85 0.33 0.10];
    col = [lines(7); 0.35 0.35 0.35];
    fig = plots.new_figure(900, 980);  plots.board(p);  grid on;
    plots.cells(L, p);
    plots.circle([0 tx_z], p.tx.flange_d / 2, orange);
    plots.circle([0 tx_z], p.tx.body_d / 2, orange, ':');
    text(0, 1e3 * tx_z, 'transmitter', 'HorizontalAlignment', 'center', 'Color', orange, 'FontSize', 7);
    hg = gobjects(n_out, 1);
    for k = 1:np
        hg(grp(pr(k, 1))) = plot(1e3 * pos(pr(k, :), 1), 1e3 * pos(pr(k, :), 2), '-', ...
            'Color', col(grp(pr(k, 1)), :), 'LineWidth', 1.6);
    end
    hs = plot(1e3 * pos(:, 1), 1e3 * pos(:, 2), 'k.', 'MarkerSize', 9);   % sound holes, on top of the lines
    % Each number beside its own line: on the side away from the centre (toward
    % the centre on the outer ring, away from the board edge); for a line that
    % points to the centre, on its clockwise side.
    u = pos ./ rr;  partner = zeros(n, 1);  partner(pr(:, 1)) = pr(:, 2);  partner(pr(:, 2)) = pr(:, 1);
    for m = 1:n
        d = pos(partner(m), :) - pos(m, :);  e = [-d(2), d(1)] / norm(d);   % across the line
        a = e * u(m, :)';
        if abs(a) < 0.5, a = e * [u(m, 2); -u(m, 1)]; elseif rr(m) > h / 2, a = -a; end
        tp = 1e3 * (pos(m, :) + 0.0055 * sign(a) * e);
        text(tp(1), tp(2), sprintf('%d', number(m)), 'HorizontalAlignment', 'center', ...
            'FontSize', 7, 'Color', col(grp(m), :) * 0.8);
    end
    legend([hg; hs], [compose('clock output %d: microphones %d-%d', (1:n_out)', m_out * (0:n_out - 1)' + 1, ...
        m_out * (1:n_out)'); "sound hole"], 'Location', 'eastoutside', 'FontSize', 8);
    xlim(1e3 * [-h, h] + [-5 5]);  ylim([1e3 * (-h) - 5, 1e3 * (tx_z + p.tx.flange_d / 2) + 5]);
    set(gca, 'XTickMode', 'auto', 'YTickMode', 'auto');
    xlabel('Y (mm), seen from behind, the side the microphones are on');  ylabel('Z (mm)');
    title({sprintf('%s: microphone numbers, data lines and clock groups', name), ...
        'A line joins the two microphones of one data line (odd number: SELECT low)'}, 'Interpreter', 'none', 'FontSize', 10);
    plots.save_figure(fig, out, 'step7_board');
end
fprintf('Step 7: %s chosen (%.0f s). Results in %s\n', name, toc(t0), out);

%% Local functions
function x = val(s)
    % A table value as a number (CSV text or number).
    if isstring(s) || iscellstr(s), x = str2double(s); else, x = double(s); end
    assert(isscalar(x) && ~isnan(x), 'missing or non-numeric value');
end

function b = best4(T4, B4, d)
    % The Step 4 row of design d (family_o1 or family_o2): its family at its
    % shortlisted integer value and rotation.
    fam = extractBefore(d, "_o");  opt = ["20 kHz", "15 kHz"];  opt = opt(sscanf(extractAfter(d, "_o"), '%d'));
    s = T4(T4.family == fam & T4.option == opt, :);
    b = B4(B4.family == fam & B4.option == opt & B4.integer == s.integer & B4.rotation == s.rotation, :);
    assert(height(s) == 1 && height(b) == 1, 'no single Step 4 row for %s', d);
end

function y = ternary(c, a, b), if c, y = a; else, y = b; end, end
