function fl = noise_floor(map_view)
%NOISE_FLOOR Noise floor [dB]: mean power of a noise-only map over the view.
    fl = 10 * log10(mean(map_view(:)));
end
