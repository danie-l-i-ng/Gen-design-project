function [c1, c2] = crossover(p1, p2)
% single-point crossover; circuits of different sizes are just copied
c1 = p1;
c2 = p2;
if numel(p1.bits) ~= numel(p2.bits)
    return
end

cut = randi(numel(p1.bits) - 1);         % swap everything after the cut
c1.bits(cut+1:end) = p2.bits(cut+1:end);
c2.bits(cut+1:end) = p1.bits(cut+1:end);

k = numel(p1.types);
if k > 1
    cut = randi(k - 1);
    c1.types(cut+1:end) = p2.types(cut+1:end);
    c2.types(cut+1:end) = p1.types(cut+1:end);
end
end
