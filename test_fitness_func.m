%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Jacob Cockerill
% Daniel Ingram
% 
% MEEN 703 Generative Design Project
%
% test_fitness_func.m: This file tests the fitness function over
% known circuits.
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clc;
clear variables;
close all;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Data

% Parameters
R = 1e3; % Ohms
C = 10e-6; % Farad
L = 1e-6; % Henry


input_node = 1;
ground_node = 2;
v_IN=1;
output_element=1;

frequency_vector=logspace(-1, 8, 1000);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Applying a Test Circuit

% circuit_type="Standard";
circuit_type="VeryComplicated";
% circuit_type="RCL_2_Resistors_Parallel";
% circuit_type="RCL_R_C_I_Parallel";

[adj_matrix,prop_matrix]=known_test_circuits(circuit_type,R,C,L);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Evaluator

[FRF_mag, FRF_phase] = eval_circuit(adj_matrix,prop_matrix, output_element,frequency_vector,input_node,ground_node,v_IN);

bode_data=[frequency_vector', FRF_mag, FRF_phase];

% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % Applying a Different Test Circuit
% 
% circuit_type_diff="Standard";
% %circuit_type_diff="VeryComplicated";
% % circuit_type_diff="RCL_2_Resistors_Parallel";
% % circuit_type_diff="RCL_R_C_I_Parallel";
% 
% [adj_matrix_diff,prop_matrix_diff]=known_test_circuits(circuit_type_diff,R,C,L);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Testing Fitness Function

% nn=size(adj_matrix_diff,1);
% individual=[];
% for rr = 1:nn-1
%     individual = [individual, adj_matrix_diff(rr, rr+1:nn)];
% end
% 
% [f] = fitness(individual,prop_matrix_diff,output_element,bode_data,input_node,ground_node,v_IN)

population = generate_candiate(100, [1 20], [0.33 0.33 0.34], [0.33 0.33 0.34]);
[best, f_best, history, best_hist] = genetic_algorithm(population, bode_data, 50, 0.01, input_node, ground_node, v_IN);
figure; semilogy(history); xlabel('generation'); ylabel('best f'); grid on;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%

% best circuit vs target
nb = numel(best.bits);  n = (1 + sqrt(1 + 8*nb)) / 2;
adj = zeros(n);  k = 0;
for r = 1:n-1
    adj(r, r+1:n) = best.bits(k+1 : k+n-r);
    k = k + n - r;
end
adj = adj + adj.';

vals = [R C L];
prop = zeros(numel(best.types), 3);
for p = 1:numel(best.types)
    prop(p, best.types(p)) = vals(best.types(p));
end
[mag_best, phase_best] = eval_circuit(adj, prop, 1, frequency_vector, input_node, ground_node, v_IN);

figure;
subplot(2,1,1);
semilogx(frequency_vector, 20*log10(FRF_mag), frequency_vector, 20*log10(mag_best), '--');
ylabel('Magnitude (dB)'); legend('target', 'GA best'); grid on;
subplot(2,1,2);
semilogx(frequency_vector, FRF_phase, frequency_vector, phase_best, '--');
ylabel('Phase (deg)'); xlabel('\omega (rad/s)'); grid on;


% circuit topology: dots = nodes, lines = parts
gn = get_global_nodes(adj);              % the circuit fitness actually evaluated
netlist = reshape(gn, 2, []).';
k = size(netlist, 1);

% part labels like R1, C2, L3
letters = 'RCL';
labels = cell(k, 1);
for p = 1:k
    labels{p} = sprintf('%c%d', letters(best.types(p)), p);
end
labels{1} = [labels{1} ' (out)'];

% % weight = part number, so labels stay matched after MATLAB re-sorts the edges
% G = graph(netlist(:,1), netlist(:,2), 1:k);
% 
% node_names = cell(numnodes(G), 1);
% for nd = 1:numnodes(G)
%     node_names{nd} = sprintf('n%d', nd);
% end
% node_names{1} = 'IN';
% node_names{2} = 'GND';
% G.Nodes.Name = node_names;
% 
% figure;
% h = plot(G, 'EdgeLabel', labels(G.Edges.Weight), 'Layout', 'force', ...
%     'NodeFontSize', 11, 'EdgeFontSize', 10, 'LineWidth', 1.5, 'MarkerSize', 6);
% highlight(h, {'IN', 'GND'}, 'NodeColor', 'r', 'MarkerSize', 9);
% highlight(h, 'Edges', find(G.Edges.Weight == 1), 'EdgeColor', 'r', 'LineWidth', 3);
% title(sprintf('Best circuit (%d parts), f = %.3g', k, f_best));

% % GA best
% gn = get_global_nodes(adj);
% draw_schematic(reshape(gn, 2, []).', best.types, sprintf('GA best, f = %.3g', f_best));
% 
% % target, for comparison
% gn_t = get_global_nodes(adj_matrix);
% [~, types_t] = max(prop_matrix ~= 0, [], 2);
% draw_schematic(reshape(gn_t, 2, []).', types_t, 'Target');

[best, f_best, history, best_hist] = genetic_algorithm(population, bode_data, 50, 0.01, input_node, ground_node, v_IN);

fig = figure('Color', 'w');
gif_name = 'ga_evolution.gif';
for g = 1:numel(best_hist)
    % decode bits (don't use .netlist, crossover doesn't update it)
    b = best_hist(g).bits;
    n = (1 + sqrt(1 + 8*numel(b))) / 2;
    A = zeros(n); A(tril(true(n), -1)) = b; adj = A + A.';
    gn = get_global_nodes(adj);

    draw_schematic(reshape(gn, 2, []).', best_hist(g).types, ...
        sprintf('Generation %d,  f = %.3g', g, history(g)), fig);
    drawnow

    [img, map] = rgb2ind(frame2im(getframe(fig)), 256);
    if g == 1
        imwrite(img, map, gif_name, 'gif', 'LoopCount', Inf, 'DelayTime', 0.3);
    else
        imwrite(img, map, gif_name, 'gif', 'WriteMode', 'append', 'DelayTime', 0.3);
    end
end













function draw_schematic(netlist, types, plot_title, fig)
% DRAW_SCHEMATIC  Draws a circuit as a schematic.
%   netlist    - k x 2, the two nodes of each part (1 = IN, 2 = GND, 3+ = internal)
%   types      - part types (1 = R, 2 = C, 3 = L); part 1 is the output
%   plot_title - text for the title
% Every node is a vertical wire; every part is a horizontal branch between
% two node wires. Parts in series end up on the same row.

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
row_end = [];                               % right end of the last part in each row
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

if nargin < 4, fig = figure('Color', 'w'); end
figure(fig); clf;
hold on; axis equal; axis off; title(plot_title); lw = 1.5;
title(plot_title);
lw = 1.5;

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
values = {'1 k\Omega', '10 \muF', '1 \muH'};   % R, C, L
for p = 1:k
    yy = y(p);
    xc = x_left(p) + dx/2;                  % symbol sits in the first gap
    if p == 1, col = [0.85 0.1 0.1]; else, col = [0 0 0]; end
    plot([x_left(p), xc-0.3], [yy yy], 'k', [xc+0.3, x_right(p)], [yy yy], 'k', 'LineWidth', lw);
    [sx, sy] = part_symbol(types(p));
    plot(xc + sx, yy + sy, 'Color', col, 'LineWidth', lw);
    label = sprintf('%c%d', letters(types(p)), p);
    if p == 1, label = [label ' (out)']; end
    text(xc, yy - 0.36, values{types(p)}, 'Color', col, 'HorizontalAlignment', 'center', 'FontSize', 8);
end
end


function [sx, sy] = part_symbol(type)
% symbol drawn from x = -0.3 to 0.3
switch type
    case 1  % resistor: zigzag
        sx = [-0.3 -0.25 -0.15 -0.05 0.05 0.15 0.25 0.3];
        sy = [0 0.15 -0.15 0.15 -0.15 0.15 -0.15 0];
    case 2  % capacitor: two plates
        sx = [-0.3 -0.06 NaN -0.06 -0.06 NaN 0.06 0.06 NaN 0.06 0.3];
        sy = [0 0 NaN -0.22 0.22 NaN -0.22 0.22 NaN 0 0];
    case 3  % inductor: four loops
        t  = linspace(pi, 0, 15);
        sx = [];
        sy = [];
        for h = 1:4
            c  = -0.3 + 0.075 + 0.15*(h-1);
            sx = [sx, c + 0.075*cos(t)];
            sy = [sy, 0.15*sin(t)];
        end
end
end