function f = evaluate(population, bode_data, input_node, ground_node, v_IN, cache)
vals = [1e3 10e-6 1e-6];
np = numel(population);
f = zeros(np, 1);
for ii = 1:np
    c = population(ii);
    key = sprintf('%d', [c.bits(:); c.types(:)]);   % same bits + types = same circuit
    if isKey(cache, key)
        f(ii) = cache(key);
        continue
    end
    prop = zeros(numel(c.types), 3);
    for p = 1:numel(c.types)
        prop(p, c.types(p)) = vals(c.types(p));
    end
    try
        f(ii) = fitness(c.bits, prop, 1, bode_data, input_node, ground_node, v_IN);
    catch
        f(ii) = 1e10;
    end
    if ~isfinite(f(ii)), f(ii) = 1e10; end
    cache(key) = f(ii);
end
end