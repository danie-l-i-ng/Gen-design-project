function draw_bond_graph(netlist, types, vals)
% Bond graph on the same grid as the other drawings (node method).
%   Each node column is a chain of 0-junctions, one per row the node touches
%   (chained 0-junctions are one junction). A part between two nodes is a
%   1-junction in its row with the element bonded above it. A part to GND
%   bonds straight off its node's column (GND has zero effort, no junction).
%   Se drives IN from the bottom row.

%% The function was created with the help of Generative A.I.

letters = 'RCI';                          % R, C, L -> R, C, I
units   = {'\Omega', 'F', 'H'};
k  = size(netlist, 1);
dx = 1.6;
sy = 1.6;                                 % row spacing (room for labels)
lw = 1.2;

% ---- same layout as draw_schematic ----
inner = setdiff(unique(netlist(:)), [1; 2]);
d = distances(graph(netlist(:,1), netlist(:,2)), 1);
[~, order] = sort(d(inner));
node_order = [1; inner(order); 2];
xpos = zeros(max(netlist(:)), 1);
xpos(node_order) = (0:numel(node_order)-1) * dx;

xn = reshape(xpos(netlist), [], 2);
x_left  = min(xn, [], 2);

[~, sorted] = sortrows([x_left, max(xn, [], 2)]);
x_right = max(xn, [], 2);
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
y = -row * sy;
y_bot = -(numel(row_end) + 1) * sy;

% ---- 0-junction chain down each node column (none for GND) ----
for nd = node_order(1:end-1).'
    ys = unique(y(any(netlist == nd, 2)));          % rows this node touches, bottom first
    if nd == 1, ys = [y_bot; ys]; end                % IN also meets the source row
    for i = 1:numel(ys)
        text(xpos(nd), ys(i), '0', 'HorizontalAlignment', 'center', ...
            'FontSize', 12, 'FontWeight', 'bold');
    end
    for i = 1:numel(ys) - 1
        if nd == 1          % power flows up from the source
            draw_bond([xpos(nd), ys(i)], [xpos(nd), ys(i+1)], 0.18, 0.18, lw, 'k');
        else                % elsewhere, top to bottom
            draw_bond([xpos(nd), ys(i+1)], [xpos(nd), ys(i)], 0.18, 0.18, lw, 'k');
        end
    end
end

% ---- source ----
P_se = [xpos(1) - 1.2, y_bot];
text(P_se(1), P_se(2), 'Se', 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
text(P_se(1), P_se(2) - 0.35, 'v_{in}', 'HorizontalAlignment', 'center', 'FontSize', 8);
draw_bond(P_se, [xpos(1), y_bot], 0.25, 0.18, lw, 'k');

% ---- parts ----
for p = 1:k
    col = part_color(p);
    a = netlist(p, 1);  b = netlist(p, 2);
    if xpos(a) > xpos(b), [a, b] = deal(b, a); end  % a = left node (GND is always right)
    yy = y(p);
    xc = x_left(p) + dx/2;
    if b == 2                                        % part to GND: straight off the column
        Pe = [xc - 0.2, yy];
        draw_bond([xpos(a), yy], Pe, 0.18, 0.05, lw, col);
        draw_element(Pe, p, types(p), vals(p), letters, units, col, 'right');
    else                                             % part between two nodes: 1-junction
        P1 = [xc, yy];
        text(P1(1), P1(2), '1', 'HorizontalAlignment', 'center', ...
            'FontSize', 12, 'FontWeight', 'bold');
        draw_bond([xpos(a), yy], P1, 0.18, 0.18, lw, 'k');
        draw_bond(P1, [xpos(b), yy], 0.18, 0.18, lw, 'k');
        Pe = P1 + [0, 0.55];
        draw_bond(P1, Pe, 0.18, 0.03, lw, col);
        draw_element(Pe, p, types(p), vals(p), letters, units, col, 'up');
    end
end
end