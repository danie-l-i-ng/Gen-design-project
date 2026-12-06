function draw_element(P, p, type, val, letters, units, col, mode)

%% The function was created with the help of Generative A.I.
% element label (e.g. C_3) and its value
label = sprintf('%c_{%d}', letters(type), p);
if p == 1, label = [label ' (out)']; end
val_str = eng_str(val, units{type});
if strcmp(mode, 'up')       % above its 1-junction, value on top
    text(P(1), P(2), label, 'Color', col, 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom', 'FontWeight', 'bold');
    text(P(1), P(2) + 0.32, val_str, 'Color', col, 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom', 'FontSize', 8);
else                         % at the end of a horizontal bond, value underneath
    text(P(1), P(2), label, 'Color', col, 'HorizontalAlignment', 'left', ...
        'VerticalAlignment', 'middle', 'FontWeight', 'bold');
    text(P(1), P(2) - 0.32, val_str, 'Color', col, 'HorizontalAlignment', 'left', ...
        'VerticalAlignment', 'middle', 'FontSize', 8);
end
end
