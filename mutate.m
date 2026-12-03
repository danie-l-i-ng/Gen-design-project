function c = mutate(c,n_bin)
% one change per child: change a type, add a part, or remove a part
gn = get_global_nodes(bits_to_adj(c.bits));       % the circuit these bits actually make
if any(gn == 0), return, end
netlist = reshape(gn, 2, []).';
types = c.types;
k = numel(types);
unused = setdiff(1:n_bin, types);                 % bin rows this circuit isn't using
new_part = unused(randi(numel(unused)));

switch randi(3)
    case 1  % change one part's type
        types(randi(k)) = new_part;

    case 2  % add a part, same rules as generate_candidate
        next_node = max(netlist(:)) + 1;
        old = randi(k);
        switch randi(3)
            case 1  % series
                netlist(k+1,:) = [next_node, netlist(old,2)];
                netlist(old,2) = next_node;
            case 2  % parallel
                netlist(k+1,:) = netlist(old,:);
            case 3  % bridge
                netlist(k+1,:) = randperm(next_node-1, 2);
        end
         types(k+1) = new_part;

    case 3  % remove a part (never part 1, the output element)
        if k < 2, return, end
        p = randi([2 k]);
        netlist(p,:) = [];
        types(p) = [];
end

bits = netlist_to_bits(netlist);
if any(get_global_nodes(bits_to_adj(bits)) == 0)
    return                               % change broke the circuit: keep it as it was
end
c.bits    = bits;
c.types   = types;
c.netlist = netlist;
end
