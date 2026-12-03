function [best, f_best, history, best_hist] = genetic_algorithm(population, bode_data, parts, n_gen, p_mut, input_node, ground_node, v_IN)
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
n_bin   = size(parts, 1); 
history = zeros(n_gen, 1);

% 1) evaluate the initial population
f = evaluate(population, bode_data, parts, input_node, ground_node, v_IN);

stall_limit = 40;   % stop after this many generations with no improvement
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
        children(ii).types   = fix_repeats(children(ii).types, n_bin);       
        children(ii+1).types = fix_repeats(children(ii+1).types, n_bin);
    end

    % 4) mutation
    for ii = 1:np
        children(ii) = mutate(children(ii), n_bin);
    end

    % elitism: the best circuit always survives unchanged
    children(1) = elite;

    % 5) new generation
    population = children;
    f = evaluate(population, bode_data, parts, input_node, ground_node, v_IN);
    [history(gen), i_best] = min(f);
    best_hist(gen) = population(i_best);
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