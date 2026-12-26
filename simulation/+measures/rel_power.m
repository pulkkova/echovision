function e = rel_power(peak_db, true_db)
%REL_POWER Relative-power error [dB]: map peak minus the true received level.
    e = peak_db - true_db;
end
