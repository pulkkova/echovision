function fig = new_figure(w, h)
%NEW_FIGURE White, light-theme, invisible figure of w x h pixels.
    fig = figure('Position', [50 50 w h], 'Color', 'w', 'Visible', 'off');  theme(fig, 'light');
end
