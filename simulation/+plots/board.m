function board(p)
%BOARD Board outline and lens hole (solid), edge margin, hole clearance and
%   screw keep-outs (dashed), in mm, without axis ticks.
    hold on; axis equal; box on;
    h = p.req.board_max / 2;  ko = rules.keepout(p);  grey = [0.6 0.6 0.6];
    plots.rect([-h h -h h], 'k', '-');
    plots.rect([-1 1 -1 1] * ko.edge, grey, '--');
    plots.circle([0 0], p.rule.hole_d / 2, 'k');
    plots.circle([0 0], ko.hole_r, grey, '--');
    for k = 1:4, plots.circle(ko.screw_c(k, :), ko.screw_r, grey, '--'); end
    xlim(1e3 * [-h h] + [-3 3]); ylim(1e3 * [-h h] + [-3 3]); set(gca, 'XTick', [], 'YTick', []);
end
