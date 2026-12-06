function draw_arrow_input(y_bot, lw, lbl)

%% The function was created with the help of Generative A.I.

% straight arrow driving the IN link (x = 0)
plot([-0.9 -0.12], [y_bot y_bot], 'k', 'LineWidth', lw);
patch('XData', [-0.14 0 -0.14], 'YData', y_bot + [0.08 0 -0.08], 'FaceColor', 'k', 'EdgeColor', 'k');
text(-0.9, y_bot + 0.25, lbl);
end
