function [best, f_best, history] = genetic_algorithm(population, bode_data, prop_matrix, n_gen, p_mut, input_node, ground_node, v_IN)
% Basic genetic algorithm (Martins & Ning, Ch. 7):
%   evaluate -> select -> crossover -> mutate, repeated for n_gen generations
%
% population : 1 x np struct array from generate_candiate, with fields
%              bits  - the individual (unwrapped adjacency matrix)
%              types - 1 x k part types (1 = R, 2 = C, 3 = L)
%              Part 1 is the output element.
% p_mut      : chance that each bit / part type gets mutated (try 0.01)

warning('off', 'MATLAB:singularMatrix');
warning('off', 'MATLAB:nearlySingularMatrix');
tol=sqrt(eps);

np      = numel(population);
history = zeros(n_gen, 1);

% 1) evaluate the initial population
f = evaluate(population, bode_data, prop_matrix, input_node, ground_node, v_IN);

stall_limit = 20;   % stop after this many generations with no improvement
stall = 0;

for gen = 1:n_gen
    [~, i_best] = min(f);
    elite = population(i_best);

    % 2) selection: tournament
    parents = tournament(population, f);

    % 3) crossover: sort by size so most pairs are the same size
    [~, order] = sort(arrayfun(@(c) numel(c.types), parents));
    parents  = parents(order);
    children = parents;
    for ii = 1:2:np-1
        [children(ii), children(ii+1)] = crossover(parents(ii), parents(ii+1));
    end

    % 4) mutation
    for ii = 1:np
        children(ii) = mutate(children(ii));
    end

    % elitism: the best circuit always survives unchanged
    children(1) = elite;

    % 5) new generation
    population = children;
    f = evaluate(population, bode_data, input_node, ground_node, v_IN);
    history(gen) = min(f);
    fprintf('generation %d: best f = %g\n', gen, history(gen));

    if gen > 1 && history(gen) >= history(gen-1)
        stall = stall + 1;
    else
        stall = 0;
    end
    if history(gen) < tol || stall >= stall_limit
        break
    end

end
history = history(1:gen);     % drop unused zeros if it stopped early

[f_best, i_best] = min(f);
best = population(i_best);
end