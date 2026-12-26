function c = contrast(peak_db, floor_db)
%CONTRAST Contrast [dB]: map peak minus the noise floor.
    c = peak_db - floor_db;
end
