function f = evaluate(population, bode_data, prop_mat, input_node, ground_node, v_IN)
% fitness of every circuit; broken circuits get a big penalty
f = zeros(numel(population), 1);
for ii = 1:numel(population)
    types = population(ii).types;
    try
        f(ii) = fitness(population(ii).bits, prop, 1, bode_data, input_node, ground_node, v_IN);
    catch
        f(ii) = 1e10;                    % circuit couldn't be built or solved
    end
    if ~isfinite(f(ii)), f(ii) = 1e10; end
end
end