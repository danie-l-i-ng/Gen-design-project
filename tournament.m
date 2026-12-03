function parents = tournament(population, f)
% each parent = the better of two randomly picked circuits
np = numel(population);
winners = zeros(1, np);
for ii = 1:np
    pick = randi(np, 1, 2);
    [~, w] = min(f(pick));
    winners(ii) = pick(w);
end
parents = population(winners);
end
