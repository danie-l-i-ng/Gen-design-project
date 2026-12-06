function draw_rotary_input(y_bot, lw)

%% The function was created with the help of Generative A.I.
% input shaft with a curved arrow (angular velocity source)
plot([-0.8 0], [y_bot y_bot], 'k', 'LineWidth', lw);
th = linspace(deg2rad(40), deg2rad(320), 40);
xa = -0.45 + 0.09*cos(th);
ya = y_bot + 0.24*sin(th);
plot(xa, ya, 'k', 'LineWidth', lw);
tg  = [-0.09*sin(th(end)), 0.24*cos(th(end))];
tg  = tg / norm(tg);
nm  = [-tg(2), tg(1)];
pe  = [xa(end), ya(end)];
tip = pe + 0.12*tg;
patch('XData', [pe(1) + 0.05*nm(1), tip(1), pe(1) - 0.05*nm(1)], ...
    'YData', [pe(2) + 0.05*nm(2), tip(2), pe(2) - 0.05*nm(2)], ...
    'FaceColor', 'k', 'EdgeColor', 'k');
text(-0.45, y_bot + 0.42, '\omega_{in}', 'HorizontalAlignment', 'center');
end
