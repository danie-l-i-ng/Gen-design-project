function draw_ladder(netlist, types, vals, system_type)

%% The function was created with the help of Generative A.I.
% same layout as draw_schematic, with the chosen domain's symbols
k  = size(netlist, 1);
dx = 1.6;
lw = 1.5;

inner = setdiff(unique(netlist(:)), [1; 2]);
d = distances(graph(netlist(:,1), netlist(:,2)), 1);
[~, order] = sort(d(inner));
node_order = [1; inner(order); 2];
xpos = zeros(max(netlist(:)), 1);
xpos(node_order) = (0:numel(node_order)-1) * dx;

xn = reshape(xpos(netlist), [], 2);
x_left  = min(xn, [], 2);
x_right = max(xn, [], 2);

[~, sorted] = sortrows([x_left, x_right]);
row = zeros(k, 1);
row_end = [];
for p = sorted.'
    r = find(row_end <= x_left(p), 1);
    if isempty(r)
        row_end(end+1) = x_right(p); %#ok<AGROW>
        r = numel(row_end);
    else
        row_end(r) = x_right(p);
    end
    row(p) = r;
end
y = -row;
y_bot = -(numel(row_end) + 1);
x_gnd = xpos(2);

% node links, with dots where 3 or more meet
for nd = node_order.'
    on = any(netlist == nd, 2);
    ys = y(on);
    if nd <= 2, ys = [ys; y_bot]; end
    plot([xpos(nd) xpos(nd)], [min(ys) max(ys)], 'k', 'LineWidth', lw);
    for yy = unique(y(on)).'
        n_wires = sum(y(on) == yy) + (yy < max(ys)) + (yy > min(ys));
        if n_wires >= 3
            plot(xpos(nd), yy, 'k.', 'MarkerSize', 20);
        end
    end
end

% input and ground for this domain
switch system_type
    case 'translational'
        draw_arrow_input(y_bot, lw, 'v_{in}');
        draw_hatched_ground(x_gnd, y_bot, lw);
        letters = 'cmk';                  % R, C, L -> damper, mass, spring
    case 'rotational'
        draw_rotary_input(y_bot, lw);
        draw_hatched_ground(x_gnd, y_bot, lw);
        letters = 'bJk';                  % R, C, L -> rotary damper, inertia, torsion spring
    case 'fluid'
        draw_pump(x_gnd, y_bot, lw);
        draw_tank(x_gnd, y_bot, lw);
        letters = 'RCI';                  % R, C, L -> restrictor, accumulator, inertance
end

% parts
units = {'\Omega', 'F', 'H'};
lo = log10([10   22e-9  1e-6  ]);
hi = log10([1e6  100e-6 3.3e-3]);
for p = 1:k
    yy = y(p);
    xc = x_left(p) + dx/2;
    col = part_color(p);
    plot([x_left(p), xc-0.3], [yy yy], 'k', [xc+0.3, x_right(p)], [yy yy], 'k', 'LineWidth', lw);

    s = (log10(vals(p)) - lo(types(p))) / (hi(types(p)) - lo(types(p)));
    w = 1 + 4*min(max(s, 0), 1);

    [sx, sy, bx, by, face, edge] = part_shape(system_type, types(p));
    if ~isempty(bx)
        if edge
            patch('XData', xc + bx, 'YData', yy + by, 'FaceColor', face, ...
                'EdgeColor', col, 'LineWidth', w);
        else
            patch('XData', xc + bx, 'YData', yy + by, 'FaceColor', face, 'EdgeColor', 'none');
        end
    end
    plot(xc + sx, yy + sy, 'Color', col, 'LineWidth', w);

    label = sprintf('%c%d', letters(types(p)), p);
    if p == 1, label = [label ' (out)']; end
    text(xc, yy + 0.4, label, 'Color', col, 'HorizontalAlignment', 'center');
    text(xc, yy - 0.4, eng_str(vals(p), units{types(p)}), 'Color', col, ...
        'HorizontalAlignment', 'center', 'FontSize', 8);
end
end