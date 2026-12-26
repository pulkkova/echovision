function x = simulate(sig, fs, tau)
%SIMULATE Microphone signals: microphone m receives sig delayed by tau(m). The
%   delay is a phase shift at each frequency (exact for signals periodic in the window).
    n = numel(sig);
    X = fft(sig(:)');
    f = ifftshift(((0:n-1) - floor(n / 2)) * fs / n);
    x = real(ifft(X .* exp(-1j * 2 * pi * tau(:) * f), [], 2));
end
