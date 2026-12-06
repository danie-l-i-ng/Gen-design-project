function draw_system(netlist, prop, plot_title, system_type, ax)
% DRAW_SYSTEM  Draw a circuit as one of its analog systems.
%   system_type: "electrical"    - your draw_schematic, unchanged
%                "translational" - dampers, masses, springs
%                "rotational"    - rotary dampers, inertias, torsion springs
%                "fluid"         - restrictors, accumulators, inertance pipes
%                "bondgraph"     - bond graph (R, C, I elements, 0/1 junctions)
%   Values stay in electrical units.

%% The function was created with the help of Generative A.I.
system_type = validatestring(system_type, ...
    {'electrical', 'translational', 'rotational', 'fluid', 'bondgraph'});
if nargin < 5, ax = []; end

if strcmp(system_type, 'electrical')
    if isempty(ax)
        draw_schematic(netlist, prop, plot_title);
    else
        draw_schematic(netlist, prop, plot_title, ax);
    end
    return
end

if isempty(ax)
    figure('Color', 'w');
else
    axes(ax); cla(ax);
end
hold on; axis equal; axis off; title(plot_title);

[~, types] = max(prop ~= 0, [], 2);         % 1 = R, 2 = C, 3 = L
vals = max(prop, [], 2);

if strcmp(system_type, 'bondgraph')
    draw_bond_graph(netlist, types, vals);
else
    draw_ladder(netlist, types, vals, system_type);
end
end
