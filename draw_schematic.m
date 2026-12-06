function draw_schematic(netlist, prop, plot_title, ax)
% DRAW_SCHEMATIC  Draws a circuit as a schematic.
%   netlist    - k x 2, the two nodes of each part (1 = IN, 2 = GND, 3+ = internal)
%   prop       - k x 3 rows [R C L], one per part; part 1 is the output
%   plot_title - text for the title
%   fig        - (optional) figure to draw in

%% The function was created with the help of Generative A.I.

[~, types] = max(prop ~= 0, [], 2);         % 1 = R, 2 = C, 3 = L
vals = max(prop, [], 2);                    % each part's value

k  = size(netlist, 1);
dx = 1.6;                                   % spacing between node wires

% order node wires left to right: IN, then by distance from IN, GND last
inner = setdiff(unique(netlist(:)), [1; 2]);
d = distances(graph(netlist(:,1), netlist(:,2)), 1);
[~, order] = sort(d(inner));
node_order = [1; inner(order); 2];
xpos = zeros(max(netlist(:)), 1);
xpos(node_order) = (0:numel(node_order)-1) * dx;

% each part spans from its left node wire to its right node wire
xn = reshape(xpos(netlist), [], 2);
x_left  = min(xn, [], 2);
x_right = max(xn, [], 2);

% give each part a row; parts that don't overlap share a row
[~, sorted] = sortrows([x_left, x_right]);
row = zeros(k, 1);
row_end = [];
for p = sorted.'
    r = find(row_end <= x_left(p), 1);
    if isempty(r)
        row_end(end+1) = x_right(p);
        r = numel(row_end);
    else
        row_end(r) = x_right(p);
    end
    row(p) = r;
end
y = -row;                                   % row 1 at the top
y_bot = -(numel(row_end) + 1);              % bottom wire with the source
x_gnd = xpos(2);

if nargin < 4
    figure('Color', 'w');
else
    axes(ax); cla(ax);      % draw into the given subplot
end
hold on; axis equal; axis off; title(plot_title); lw = 1.5;

% node wires, with dots where 3 or more wires meet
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

% source on the bottom wire
xs = x_gnd / 2;
t  = linspace(0, 2*pi, 60);
plot([0, xs-0.3], [y_bot y_bot], 'k', [xs+0.3, x_gnd], [y_bot y_bot], 'k', 'LineWidth', lw);
plot(xs + 0.3*cos(t), y_bot + 0.3*sin(t), 'k', 'LineWidth', lw);
text(xs - 0.14, y_bot, '+', 'HorizontalAlignment', 'center');
text(xs + 0.14, y_bot, '-', 'HorizontalAlignment', 'center');
text(xs, y_bot - 0.55, 'V_{in}', 'HorizontalAlignment', 'center');

% ground symbol under GND
plot([x_gnd x_gnd NaN x_gnd-0.25 x_gnd+0.25 NaN x_gnd-0.16 x_gnd+0.16 NaN x_gnd-0.07 x_gnd+0.07], ...
     y_bot - [0 0.3 NaN 0.3 0.3 NaN 0.4 0.4 NaN 0.5 0.5], 'k', 'LineWidth', lw);

% parts
letters = 'RCL';
units   = {'\Omega', 'F', 'H'};
lo = log10([10   22e-9  1e-6  ]);   % smallest R, C, L in your lists
hi = log10([1e6  100e-6 3.3e-3]);   % largest R, C, L in your lists
for p = 1:k
    yy = y(p);
    xc = x_left(p) + dx/2;
    if p == 1, col = [0.85 0.1 0.1]; else, col = [0 0 0]; end
    plot([x_left(p), xc-0.3], [yy yy], 'k', [xc+0.3, x_right(p)], [yy yy], 'k', 'LineWidth', lw);

    % thickness: smallest value in the list = 1, largest = 5
    s = (log10(vals(p)) - lo(types(p))) / (hi(types(p)) - lo(types(p)));
    w = 1 + 4*min(max(s, 0), 1);

    [sx, sy] = part_symbol(types(p));
    plot(xc + sx, yy + sy, 'Color', col, 'LineWidth', w);
    label = sprintf('%c%d', letters(types(p)), p);
    if p == 1, label = [label ' (out)']; end
    text(xc, yy + 0.36, label, 'Color', col, 'HorizontalAlignment', 'center');
    text(xc, yy - 0.36, eng(vals(p), units{types(p)}), 'Color', col, ...
         'HorizontalAlignment', 'center', 'FontSize', 8);
end
end
