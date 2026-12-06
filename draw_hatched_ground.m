function draw_hatched_ground(x, y_bot, lw)

%% The function was created with the help of Generative A.I.
% fixed mechanical ground under GND
yg = y_bot - 0.3;
plot([x x NaN x-0.35 x+0.35], [y_bot yg NaN yg yg], 'k', 'LineWidth', lw);
hx = x + linspace(-0.35, 0.23, 6);
HX = [hx; hx + 0.12; nan(1, 6)];
HY = [repmat(yg - 0.12, 1, 6); repmat(yg, 1, 6); nan(1, 6)];
plot(HX(:), HY(:), 'k', 'LineWidth', 1);
end