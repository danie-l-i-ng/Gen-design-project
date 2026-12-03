function bits = netlist_to_bits(netlist)
k = size(netlist, 1);
adj = zeros(k+2);
for i = 1:k
    adj(1,i+2) = any(netlist(i,:) == 1);
    adj(2,i+2) = any(netlist(i,:) == 2);
    for j = i+1:k
        adj(i+2,j+2) = any(intersect(netlist(i,:), netlist(j,:)) > 2);
    end
end
adj = adj + adj.';
bits = [];
for r = 1:k+1
    bits = [bits, adj(r, r+1:end)];
end
end