function ideal_map(A, E, db, p, V)
%IDEAL_MAP Ideal map db (dB relative to the main peak) on the angle grid A, E,
%   on the fixed ideal scale, with the view outline.
    imagesc(A(1, :), E(:, 1), db); axis xy equal tight; clim(p.conv.ideal_db);
    colormap(gca, parula); cb = colorbar; cb.Label.String = 'Level relative to source (dB)'; hold on;
    plot([V.edge_a; V.edge_a(1)], [V.edge_e; V.edge_e(1)], 'w-');
    xlabel('Horizontal angle (deg)'); ylabel('Vertical angle (deg)');
end
