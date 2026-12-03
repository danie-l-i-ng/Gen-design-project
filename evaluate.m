function f = evaluate(population, bode_data, input_node, ground_node, v_IN)
% fitness of every circuit; broken circuits get a big penalty
vals = [1e3 10e-6 1e-6];                 % R C L
f = zeros(numel(population), 1);
for ii = 1:numel(population)
    types = population(ii).types;
    prop  = zeros(numel(types), 3);
    for p = 1:numel(types)
        prop(p, types(p)) = vals(types(p));
    end
    try
        f(ii) = fitness(population(ii).bits, prop, 1, bode_data, input_node, ground_node, v_IN);
    catch
        f(ii) = 1e10;                    % circuit couldn't be built or solved
    end
    if ~isfinite(f(ii)), f(ii) = 1e10; end
end
end