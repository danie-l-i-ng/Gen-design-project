function types = fix_repeats(types, n_bin)
% a circuit can't use the same bin row twice
for p = 2:numel(types)
    if any(types(1:p-1) == types(p))
        unused = setdiff(1:n_bin, types);
        types(p) = unused(randi(numel(unused)));
    end
end
end