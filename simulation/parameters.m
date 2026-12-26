function p = parameters()
%PARAMETERS Every requirement, part value, rule and method setting of Phase 1.
%   p = parameters() returns one struct. Each value cites the document
%   section that defines it:
%     S1 = docs/phase1/step1-requirements.md
%     S2 = docs/phase1/step2-components-and-rules.md
%   Units are SI (m, s, Hz) unless the field name says otherwise.

    %% Physical constants
    p.c = 343;                          % speed of sound used by the processing [m/s]  S1 L3

    %% Requirements (Step 1)
    p.req.n_mics      = 64;             % microphones on one flat board           S1 F1
    p.req.board_max   = 0.200;          % board side, square [m]                  S1 F2
    p.req.f_upper     = [20e3, 15e3];   % upper frequency options [Hz]            S1 O1
    p.req.passive_lo  = 2e3;            % passive band lower edge [Hz]            S1 P1
    p.req.active_band = [14e3 20e3; 10e3 15e3];  % active band per option [Hz]    S1 O1
    p.req.width_p     = 30;             % passive width limit [deg] at 5 kHz      S1 P4
    p.req.width_p_f   = 5e3;            % frequency of the passive width limit    S1 P4
    p.req.width_a     = 15;             % active width limit [deg] at band edge   S1 A4
    p.req.peak_limit  = -6;             % unwanted-peak limit, both modes [dB]    S1 P5 A5
    p.req.peak_goal   = -10;            % unwanted-peak goal, both modes [dB]     S1 P5 A5
    p.req.dist_p      = [0.5 5];        % passive source distance [m]             S1 P3
    p.req.dist_a      = [0.8 3];        % active reflector distance [m]           S1 A2
    p.req.pattern_min = 0.75;           % pattern measure limit (share)           S1 F5
    p.req.dist_a_ext  = 4;              % extended active distance [m]            S1 A2
    p.req.panel       = 0.30;           % reference reflector side [m]            S1 A3
    p.req.panel_tilt  = 20;             % reported reflector tilt [deg]           S1 A3
    p.req.echo_snr    = 10;             % echo peak above map noise floor [dB]    S1 A8
    p.req.input_snr_a = 20;             % input SNR of the A8 test [dB]           S1 A8 P11
    p.req.level_a     = 70;             % chirp level 1 m in front [dB SPL]       S1 A9
    p.req.overlay     = 0.05;           % overlay error, share of image width     S1 C2
    p.req.overlay_cal = 2;              % overlay calibration distance [m]        S1 C2
    p.req.rate_a      = 5;              % active maps per second                  S1 S2
    p.req.delay_a     = 0.6;            % active delay limit [s]                  S1 S2
    p.req.dist_err    = 0.05;           % distance error limit [m]                S1 A6 A7
    p.req.temp        = [18 25];        % room temperature [C]                    S1 L3
    p.req.rh          = [20 80];        % room relative humidity [%]              S1 L3
    p.req.dir_err     = 5;              % direction error limit [deg]             S1 P6
    p.req.pair_sep    = 30;             % two-source separation [deg]             S1 P7
    p.req.pair_low    = -6;             % level of the weaker source [dB]         S1 P7
    p.req.pair_err    = 10;             % each peak within this of its source [deg]  S1 P7
    p.req.pair_dip    = 0.5;            % least dip below the weaker peak [dB]    S1 P7
    p.req.pair_snr    = 20;             % input SNR of the two-source test [dB]   S1 P7
    p.req.rel_err     = 1;              % relative-power error limit, +- [dB]     S1 P8
    p.req.contrast    = 10;             % least contrast at 0 dB input SNR [dB]   S1 P9
    p.req.noise_var   = 1;              % noise-only map variation limit [dB]     S1 P10
    p.req.input_snr   = [0 10 20];      % input SNR conditions [dB]               S1 P11
    p.req.rate_p      = 10;             % passive maps per second                 S1 S1
    p.req.delay_p     = 0.3;            % passive delay limit [s]                 S1 S1

    %% Microphone: Infineon IM72D128V01 (datasheet v1.01, 2022-05-05)
    p.mic.name        = 'IM72D128V01';
    p.mic.len         = 4.0e-3;         % package length [m]             p11  S2 2A
    p.mic.wid         = 3.0e-3;         % package width [m]              p11
    p.mic.hgt         = 1.2e-3;         % package height [m]             p11
    p.mic.tol         = 0.1e-3;         % package outline tolerance [m]  p11
    p.mic.port_end    = 1.32e-3;        % port centre to near short edge [m]  p11
    p.mic.pcb_hole    = 0.8e-3;         % recommended PCB sound hole [m] p12
    p.mic.f_clk       = [2.9e6 3.3e6];  % clock range, high-performance mode  p7
    p.mic.duty        = [0.48 0.52];    % clock duty limit above 3 MHz   p7
    p.mic.t_edge      = 13e-9;          % clock rise and fall time, max  p7
    p.mic.t_dd        = [40e-9 80e-9];  % data driven after edge         p8
    p.mic.t_hz        = [5e-9 30e-9];   % data high-Z after edge         p8
    p.mic.t_dv        = 100e-9;         % data valid after edge, max     p9
    p.mic.c_load      = 200e-12;        % data output load, max [F]      p8
    p.mic.idd_max     = 1.12e-3;        % supply current at 3.072 MHz, max  p8
    p.mic.aop         = 128;            % acoustic overload point [dB SPL]  p6
    p.mic.sens_tol    = 1;              % sensitivity tolerance [dB]     p6
    p.mic.sens        = -36;            % sensitivity [dBFS at 94 dB SPL] p6
    p.mic.noise_psd   = -150;           % noise floor above 3 kHz [dBFS/sqrt(Hz)]  Figure 9 p5
    p.mic.vdd         = [1.62 3.6];     % supply range [V]               p7
    p.mic.c_clk       = 10e-12;         % clock input capacitance [F]: not given in D1, assumed (S2 2H)
    p.mic.v_th        = [0.35 0.65];    % clock input switching range, share of VDD (VIL, VIH)  p7
    p.mic.resp_f      = [1 5 10 15 20 25 30 35 37 40 45 50] * 1e3;   % response curve [Hz]  Figure 3
    p.mic.resp_db     = [0 0.5 1 2 3.5 7 10 17 25 15 9 6];           % [dB re 1 kHz], typical  Figure 3
    p.mic.gain_spread = 1.5;            % gain spread, +- [dB]: assumed at 20 kHz, used at every frequency (S2 2A)
    p.mic.phase_spread = 5;             % phase spread, +- [deg]: assumed up to 20 kHz (S2 2A)
    p.mic.pos_spread  = 0.1e-3;         % sound-hole position spread, +- [m] in y and z (S2 2A, PCB)

    %% Transmitter: Dayton Audio ND16FA-6 (Dayton spec sheet)
    p.tx.name         = 'ND16FA-6';
    p.tx.flange_d     = 32.5e-3;        % front flange diameter [m]
    p.tx.body_d       = 25e-3;          % body (cutout) diameter [m]
    p.tx.depth        = 14.5e-3;        % overall depth [m]
    p.tx.spl_2v83     = 88;             % sensitivity [dB SPL @ 2.83 V, 1 m]
    p.tx.resp_f       = [2 3 4 5 6 7 8 10 12 15 18 20] * 1e3;   % response curve [Hz]  S2 2A
    p.tx.resp_ang     = [0 15 30 45];   % angle from the transmitter axis [deg]
    p.tx.resp_db      = [86 89 88 89 89.5 90 88 88 87.5 85 86 86;     % 0 deg   [dB SPL at 2.83 V, 1 m]
                         86 89 88 88.5 89 89 87.5 87.5 86.5 84 85 84; % 15 deg
                         86 89 88 88 88.5 88 86.5 86 85 83 81 79;     % 30 deg
                         86 89 88 88 87 86 84 84 82 79 76 72];        % 45 deg

    %% Transmitter driver: Diodes PAM8302A (datasheet DS41333 Rev. 6-2)
    p.amp.gain        = 23.5;           % fixed gain [dB]                p3
    p.amp.vdd         = [2.0 5.5];      % supply range [V]               p3
    p.amp.iq          = 8e-3;           % quiescent current, max [A]     p3
    p.amp.eff         = 0.85;           % peak efficiency, lower value   p3
    p.tx.r            = 6;              % transmitter impedance [ohm]    ND16FA-6

    %% Clock buffer: TI CDCLVC1108, 1:8 (datasheet SCAS895B, February 2017)
    p.buf.fanout      = 8;              % outputs                        p1
    p.buf.tpd         = [0.8e-9 2.0e-9];  % propagation delay at 3.3 V   p7
    p.buf.skew_p      = 180e-12;        % pulse skew (high/low delay difference)  p7
    p.buf.r_out       = 45;             % output impedance [ohm]         p6
    p.buf.slew_in     = 1e9;            % least input slew rate [V/s]    p5
    p.buf.idd         = 10e-3;          % static current, max [A]        p6
    p.buf.c_pd        = 6e-12;          % power dissipation capacitance per output [F]  p6
    p.buf.vdd         = [3.0 3.6];      % supply range [V]               p5
    p.buf.v_ih        = 0.6;            % input high level above VDD/2 [V]  p5

    %% Exposure limits for high-frequency sound, public (S2 2F)
    p.expo.band       = [17.8e3 22.4e3];  % 20 kHz third-octave band [Hz]
    p.expo.limit_20k  = 70;             % ICNIRP (INIRC-IRPA 1984) public, slow time weighting [dB SPL]
    p.expo.limit_hc   = 75;             % Health Canada Safety Code 24, 16 and 20 kHz bands [dB SPL]

    %% Camera: Pcam 5C, OV5640 sensor, SJ2718-650 lens
    p.cam.f_lens      = 2.78e-3;        % focal length [m]               SJ2718-650
    p.cam.lens_d      = 14.0e-3;        % lens barrel diameter [m]       SJ2718-650
    p.cam.fov_full    = [102.6 78.4 57.4];    % full-sensor view D, H, V [deg]   SJ2718-650
    p.cam.sensor_full = [3.674e-3 2.738e-3];  % full sensor image area [m]       OV5640 brief p2
    p.cam.sensor_720p = [3.584e-3 2.016e-3];  % sensor area used by 720p, 2x2 binning [m]  OV5640 brief

    %% Derived rules (Step 2C)
    p.rule.cap_len    = 1.0e-3;         % capacitor strip depth beyond VDD end [m]   S2 2C
    p.rule.cap_gap    = 0.3e-3;         % gap package to capacitor strip [m]         S2 2C
    p.rule.courtyard  = 0.25e-3;        % placement margin around each cell [m]      S2 2C
    p.rule.hole_d     = 15.0e-3;        % lens hole diameter [m]                     S2 2C
    p.rule.hole_clear = 0.5e-3;         % hole edge to any cell [m]                  S2 2C
    p.rule.edge       = 1.0e-3;         % board edge to any cell [m]                 S2 2C
    p.rule.screw_d    = 3.2e-3;         % screw hole diameter, M3 clearance [m]      S2 2C
    p.rule.screw_c    = 5.0e-3;         % screw centre to both board edges [m]       S2 2C
    p.rule.screw_keep = 4.0e-3;         % screw keep-out radius [m]                  S2 2C
    p.rule.tx_gap     = 2.0e-3;         % board top edge to transmitter flange [m]   S2 2C
    p.tx.pos = [0, 0, p.req.board_max / 2 + p.rule.tx_gap + p.tx.flange_d / 2];   % transmitter centre [m]  S2 2C
    p.rule.clk_trace  = p.mic.t_edge / (2.2 * p.buf.r_out) - p.buf.fanout * p.mic.c_clk;  % largest clock trace load of one buffer output [F]  S2 2C

    %% Signal chain (Step 2B)
    p.chain.f_pdm     = 3.072e6;        % PDM clock [Hz]                 S2 2B
    p.chain.decim     = 64;             % decimation ratio               S2 2B
    p.chain.fs        = p.chain.f_pdm / p.chain.decim;   % PCM rate [Hz]
    p.chain.bits      = 16;             % stored bits per sample         S2 2B
    p.chain.vdd       = 3.3;            % microphone supply [V]          S2 2B
    p.chain.cic_order = 5;              % order of the first (CIC) filter        S2 2E
    p.chain.cic_decim = 16;             % its decimation: 3.072 MHz -> 192 kHz   S2 2E
    p.chain.ripple    = 0.1;            % largest gain error 0-20 kHz [dB]       S2 2E
    p.chain.alias_min = 70;             % least rejection of sound that folds into 0-20 kHz [dB]  S2 2E
    p.chain.coef_bits = 18;             % FIR coefficient width (DSP slice input) S2 2E
    p.chain.f_logic   = 98.304e6;       % logic clock = 32 x PDM clock [Hz]      S2 2H

    %% Processing on the Zybo Z7-20 (S2 2A)
    p.zybo.arm_clk    = 667e6;          % Cortex-A9 clock [Hz]                    D7 p3, p5
    p.zybo.arm_cores  = 2;              % Cortex-A9 cores                         D7 p3, p5
    p.zybo.arm_mac    = 2;              % single-precision multiply-adds per clock per core (NEON, peak):
                                        % not confirmed, ARM DDI0409 timing tables could not be read (S5)
    p.zybo.arm_usable = 1/3;            % share of the peak that real code reaches: assumed (S5)
    p.zybo.dsp        = 220;            % multiplier blocks (DSP slices)          D7 p5
    p.zybo.dsp_filters = 3;             % used by the PDM-to-PCM filters          S2 2E

    %% Active link (Step 2F)
    p.act.chirp_t     = 3e-3;           % chirp duration [s]                     S2 2F
    p.act.amp_lead    = 0.1;            % amplifier switched on before the chirp [s]  S2 2F
    p.act.panel_step  = 1e-3;           % panel integration step [m] (< 1/16 wavelength at 20 kHz)

    %% Camera mounting (Step 2G), assumed until the Phase 2 mount drawing
    p.cam.lateral     = 0.5e-3;         % lens axis offset from the board centre [m] (hole clearance)
    p.cam.axial       = [0 12e-3];      % lens entrance behind the front face [m] (barrel length)
    p.cam.tilt        = 1;              % lens axis tilt [deg]
    p.cam.f_tol       = 0.05;           % focal length tolerance (share)       SJ2718-650

    %% Connections (Step 2H), assumed until the Phase 2 drawing
    p.conn.cable      = 0.3;            % Pmod cable length [m]
    p.conn.t_cable    = 5e-9;           % cable delay [s/m] (velocity 0.66 c)
    p.conn.c_pin      = 10e-12;         % FPGA input pin with Zybo trace [F]
    p.conn.t_out      = 6e-9;           % FPGA register to Pmod pin [s]
    p.conn.t_in       = 3e-9;           % Pmod pin to FPGA register [s]
    p.conn.duty_fpga  = 1e-9;           % FPGA output high/low time difference [s]
    p.conn.r_ja       = 1000;           % largest series resistance assumed on JA [ohm] (not given in D7)
    p.conn.z_cable    = 100;            % cable impedance of one signal beside ground [ohm]
    p.conn.r_fpga     = 40;             % FPGA output resistance at 12 mA [ohm]
    p.conn.t_edge     = 1.5e-9;         % FPGA output edge, 10-90 %, fast slew [s]
    p.conn.c_term     = 100e-12;        % clock termination capacitor at the buffer [F] (S2 2H)
    p.conn.board      = 0.3;            % longest data trace on the 200 mm board [m]
    p.conn.c_board    = 130e-12;        % board trace capacitance [F/m] (50 ohm trace on FR4)
    p.conn.t_board    = 6.5e-9;         % board trace delay [s/m] (50 ohm x 130 pF/m)

    %% Method settings (Step 3), each justified by a convergence check   S3
    p.method.view_edge_pts = 51;        % points per image edge for the view outline
    p.method.scan_step  = 0.5;          % scan grid step, a and e [deg]
    p.method.ray_n      = 360;          % rays that bound the main response
    p.method.ray_step   = 0.002;        % ray step in direction cosines
    p.method.min_rise   = 1e-3;         % rise that ends the main response, share of the peak (-30 dB)
    p.method.k_step     = 0.25;         % grid and ray step in k = f(u-v)/c [cycles/m]
    p.method.cut_step   = 0.5;          % coarse cut step to bracket a crossing [deg]
    p.method.cut_tol    = 0.005;        % bisection tolerance of a crossing [deg]
    p.method.src_step   = 2.5;          % width source grid over the view, convergence check [deg]
    p.method.f_step     = 1/24;         % frequency step of curves [octave]
    p.method.dist_step  = 1e-3;         % distance step of a range profile [m]
    p.method.search.n_sample = 4000;    % Halton parameter sets of the sample (Step 4: 2000 failed the doubling check)
    p.method.search.n_refine = 20;      % best sets refined, for each rotation
    p.method.search.step0    = 0.125;   % first compass step (share of range)
    p.method.search.step_min = 1/512;   % last compass step
    p.method.search.min_gain = 1e-3;    % least gain of one compass move [dB]
    p.method.search.tol      = 0.2;     % search reaches the true best, and doubling N and M changes it, by less [dB]

    %% Result conventions (Step 3H)                                         S3 3H
    p.conv.ideal_db    = [-20 0];       % ideal maps: dB re the main peak
    p.conv.verif_db    = [-40 5];       % verification maps: dB re P_ref
    p.conv.echo_db     = [-40 0];       % echo maps: dB re their main peak
    p.conv.p_ref       = 1;             % power reference: unit mean-square received power
    p.conv.display_step = 0.25;         % display grid, a and e [deg]
    p.conv.f_ratio     = sqrt(2);       % largest ratio of neighbouring standard frequencies
    p.conv.f_std       = {std_freq(p.req.passive_lo, p.req.f_upper(1), p.conv.f_ratio), ...
                          std_freq(p.req.active_band(1, 1), p.req.active_band(1, 2), p.conv.f_ratio); ...
                          std_freq(p.req.passive_lo, p.req.f_upper(2), p.conv.f_ratio), ...
                          std_freq(p.req.active_band(2, 1), p.req.active_band(2, 2), p.conv.f_ratio)};
                                        % {option, mode}: passive, active [Hz]
end

function f = std_freq(f1, f2, r)
    % Band edges and equal-ratio frequencies between, neighbours at most r apart.
    n = ceil(log(f2 / f1) / log(r) - 1e-12);
    f = f1 * (f2 / f1).^((0:n) / n);
end
