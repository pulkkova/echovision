function P = beamform(x, fs, tau, band)
%BEAMFORM Delay-and-sum power: for steering n, advance microphone m by tau(m, n),
%   sum, divide by the number of microphones, and take the mean power.
%   x is microphones x samples, or microphones x samples x signals: P(n, s) is
%   then the power of signal s, all with the same steering.
%   band (optional) [f1 f2] Hz: only the frequencies inside it count (default:
%   all). Computed one frequency at a time for every steering and signal at
%   once; by Parseval, the mean power is the sum of |spectrum|^2 / n^2 over both signs.
    [nm, n, ns] = size(x);
    if nargin < 4, band = [0, fs / 2]; end
    X = fft(x, [], 2);
    k = (0:floor(n / 2))';  f = k * fs / n;                % non-negative frequencies
    k = k(f >= band(1) & f <= band(2));
    w = 2 * ones(size(k));  w(k == 0 | 2 * k == n) = 1;     % the other sign counts the same
    P = zeros(ns, size(tau, 2));
    if isempty(k), P = P.'; return; end
    E  = exp(1j * 2 * pi * k(1) * fs / n * tau);           % steering at the first frequency
    dE = exp(1j * 2 * pi * fs / n * tau);                  % one frequency step
    for i = 1:numel(k)
        if i > 1, E = E .* dE.^(k(i) - k(i - 1)); end
        Y = reshape(X(:, k(i) + 1, :), nm, ns).' * E / nm;  % signals x steerings
        P = P + w(i) * (real(Y).^2 + imag(Y).^2);
    end
    P = P.' / n^2;
end
