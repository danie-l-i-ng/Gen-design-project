function T=node_table(netlist)
% rows = nodes, columns = parts, 1 = that part touches that node.
% Internal nodes are sorted so their numbering doesn't matter.
T=zeros(max([netlist(:); 2]), size(netlist,1));
for p=1:size(netlist,1)
    T(netlist(p,:),p)=1;
end
inner=T(3:end,:);
inner=inner(any(inner,2),:);      % drop unused node numbers
T=[T(1:2,:); sortrows(inner)];
end