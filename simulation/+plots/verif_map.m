function verif_map(A, E, db, p, V, src, pk)
%VERIF_MAP Verification map db (dB relative to P_ref) on the angle grid A, E,
%   on the fixed verification scale, with the view outline, the true sources
%   src (x, n x 2 [deg]) and the map peaks pk (o, n x 2 [deg]).
    imagesc(A(1, :), E(:, 1), db); axis xy equal tight manual; clim(p.conv.verif_db);  % limits: the map only
    colormap(gca, parula); hold on;
    plot([V.edge_a; V.edge_a(1)], [V.edge_e; V.edge_e(1)], 'w-');
    if nargin > 5 && ~isempty(src), plot(src(:, 1), src(:, 2), 'wx', 'MarkerSize', 8, 'LineWidth', 1.5); end
    if nargin > 6 && ~isempty(pk), plot(pk(:, 1), pk(:, 2), 'wo', 'MarkerSize', 8, 'LineWidth', 1.2); end
    xlabel('Horizontal angle (deg)'); ylabel('Vertical angle (deg)');
end
