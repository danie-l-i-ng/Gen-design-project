function f = evaluate(population, bode_data, parts, input_node, ground_node, v_IN)
f = zeros(numel(population), 1);
for ii = 1:numel(population)
    prop = parts(population(ii).types, :);      % this circuit's parts from the bin
    try
        f(ii) = fitness(population(ii).bits, prop, 1, bode_data, input_node, ground_node, v_IN);
    catch
        f(ii) = 1e10;
    end
    if ~isfinite(f(ii)), f(ii) = 1e10; end
end
end
