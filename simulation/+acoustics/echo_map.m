function P = echo_map(x, fs, s, tau, band)
%ECHO_MAP Echo power at each map cell and for each signal. Every microphone
%   signal is correlated with the sent chirp s over the band, read at that
%   microphone's echo time tau(m, cell), and the 64 results are averaged.
%   x: microphones x samples x signals, from the chirp start; tau: microphones
%   x cells [s]; P: cells x signals. Only the positive frequencies are used, so
%   the power is the smooth envelope of the echo. A chirp delayed by d gives
%   exactly 1 at the cell whose times are d. With one microphone, P is the
%   correlation itself. The delays are phase shifts, as in beamform.
    [nm, n, ns] = size(x);
    X = fft(x, [], 2);  S = fft(s(:).', n);
    k = (0:floor(n / 2))';  f = k * fs / n;
    k = k(f >= band(1) & f <= band(2));
    w = conj(S(k + 1)) / sum(abs(S(k + 1)).^2);           % the chirp, scaled to give 1
    C = zeros(ns, size(tau, 2));
    E  = exp(1j * 2 * pi * k(1) * fs / n * tau);
    dE = exp(1j * 2 * pi * fs / n * tau);
    for i = 1:numel(k)
        if i > 1, E = E .* dE.^(k(i) - k(i - 1)); end
        C = C + w(i) * (reshape(X(:, k(i) + 1, :), nm, ns).' * E);
    end
    P = (abs(C) / nm).'.^2;
end
