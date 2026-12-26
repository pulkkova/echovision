% +ACOUSTICS Array model: delays, ideal response, signals, beamformer, echo map (plan 3C).
%
%   64 ideal omnidirectional microphones, equal weights, sum divided by 64.
%   pos: sound-port positions (y, z) [m], N x 2. s: direction cosines.
%
%   tau = acoustics.delay_far(pos, u, c)      arrival delay of a distant source [s]
%   tau = acoustics.delay_near(pos, q, c)     arrival delay of a source at point q [s]
%   B = acoustics.response_k(pos, k)          ideal response B(k) at points k = f(u - v)/c
%   A = acoustics.response(pos, f, s0, s, c)  ideal response A(v) = B(f(s0 - s)/c)
%   B = acoustics.response_kgrid(pos, ky, kz) B(k) on a grid of k
%   x = acoustics.simulate(sig, fs, tau)      microphone signals, delayed by tau
%   P = acoustics.beamform(x, fs, tau, band)  delay-and-sum power for each steering and signal, over a band
%   tau = acoustics.delay_echo(pos, t, q, c)  echo time from the transmitter t to point q and back [s]
%   P = acoustics.echo_map(x, fs, s, tau, band)  echo power at each map cell: chirp correlation, summed along the echo paths
%
%   Signals of the verification steps (Steps 2, 5, 6)
%   z = acoustics.band_noise(n, fs, band)     noise flat over a band, independent between microphones
%   x = acoustics.mic_errors(x, g, phi)       each microphone's gain g and phase phi [rad] applied
%   a = acoustics.air_absorption(f, temp, rh) air absorption [dB/m], ISO 9613-1
%   c = acoustics.sound_speed(temp, rh)       speed of sound in humid air [m/s]
%   e = acoustics.panel_echo(src, rcv, ctr, tilt, side, f, c, step)  echo of a rigid square panel (Kirchhoff)
