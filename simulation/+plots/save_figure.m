function save_figure(fig, out, name)
%SAVE_FIGURE Export the figure as out/name.png at 150 dpi and close it.
    exportgraphics(fig, fullfile(out, [name '.png']), 'Resolution', 150);  close(fig);
end
