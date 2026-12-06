function f = evaluate(population, bode_data, parts, input_node, ground_node, v_IN, size_penal)
%   evaluate: evaluates the candidate circuits
%   INPUTS: population - 
%           bode_data - 
%           input_node - 
%           ground_node -
%           v_IN -
%   OUTPUTS: f - fitness score

% initialization
f = zeros(numel(population), 1);

for ii = 1:numel(population)
    prop = parts(population(ii).types, :);      
    try
        % calling the fitness function
        f(ii) = fitness(population(ii).bits, prop, 1, bode_data, input_node, ground_node, v_IN, size_penal);
    catch
        f(ii) = 1e10;
    end
    if ~isfinite(f(ii))
        f(ii) = 1e10; 
    end
end
end
