function x = mic_errors(x, g, phi)
%MIC_ERRORS Microphone signals x (one row each) with each microphone's gain
%   g(m) and phase phi(m) [rad] applied at every frequency.
    n = size(x, 2);  X = fft(x, [], 2);  kp = 2:ceil(n / 2);  kn = n + 2 - kp;
    X(:, kp) = X(:, kp) .* (g .* exp(1j * phi));
    X(:, kn) = X(:, kn) .* (g .* exp(-1j * phi));
    x = real(ifft(X, [], 2));
end
