function draw_tank(x, y_bot, lw)

%% The function was created with the help of Generative A.I.
% open reservoir (ambient pressure) under GND
plot([x x], [y_bot, y_bot - 0.5], 'k', 'LineWidth', lw);
plot(x + [-0.3 -0.3 0.3 0.3], y_bot - [0.3 0.65 0.65 0.3], 'k', 'LineWidth', lw);
end
