function adj = bits_to_adj(bits)
n = (1 + sqrt(1 + 8*numel(bits))) / 2;
adj = zeros(n);
k = 0;
for r = 1:n-1
    adj(r, r+1:n) = bits(k+1 : k+n-r);
    k = k + n - r;
end
adj = adj + adj.';
end
