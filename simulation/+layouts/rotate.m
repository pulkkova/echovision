function L = rotate(L, rot)
%ROTATE The same layout with rotation rot ('equal', 'radial' or 'along'): L.rot [rad].
    L.rot_name = rot;
    switch rot
        case 'equal',  L.rot = repmat(pi / 2, size(L.pos, 1), 1);
        case 'radial', L.rot = atan2(L.pos(:, 2), L.pos(:, 1));
        case 'along',  L.rot = L.tangent;
    end
end
