function draw_pump(x_gnd, y_bot, lw)

%% The function was created with the help of Generative A.I.
% pressure source (pump) on the bottom pipe, pushing toward IN
xs = x_gnd / 2;
t  = linspace(0, 2*pi, 60);
plot([0, xs-0.3], [y_bot y_bot], 'k', [xs+0.3, x_gnd], [y_bot y_bot], 'k', 'LineWidth', lw);
plot(xs + 0.3*cos(t), y_bot + 0.3*sin(t), 'k', 'LineWidth', lw);
patch('XData', xs + [-0.3 -0.12 -0.12], 'YData', y_bot + [0 0.1 -0.1], 'FaceColor', 'k', 'EdgeColor', 'k');
text(xs, y_bot - 0.55, 'p_{in}', 'HorizontalAlignment', 'center');
end