function v = variation(map_db)
%VARIATION Map variation [dB]: largest minus smallest value.
    v = max(map_db(:)) - min(map_db(:));
end
