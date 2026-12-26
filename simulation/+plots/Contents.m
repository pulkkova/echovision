% +PLOTS Shared drawing of every step: figures, board, cells, maps (results standard).
%   Lengths are passed in m and drawn in mm.
%
%   fig = plots.new_figure(w, h)              white, light-theme, invisible figure [px]
%   plots.save_figure(fig, out, name)         export out/name.png at 150 dpi and close
%   plots.rect(r, col, style, rot_deg, ctr)   rectangle [x1 x2 y1 y2], rotated and shifted
%   plots.circle(ctr, r, col, style)          circle
%   plots.arrow(a, b, col)                    arrow from a to b
%   plots.board(p)                            board outline, lens hole and every keep-out
%   plots.cells(L, p, q)                      cell outlines and ports; with q, filled by q >= 1
%   plots.ideal_map(A, E, db, p, V)           ideal map in dB re the main peak, with the view
%   plots.verif_map(A, E, db, p, V, src, pk)  verification map in dB re P_ref, sources x, peaks o
