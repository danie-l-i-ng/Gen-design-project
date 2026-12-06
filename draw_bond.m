function draw_bond(p0, p1, trim0, trim1, lw, col)

%% The function was created with the help of Generative A.I.
% power bond from p0 to p1: a line with a half arrow at the p1 end
dv = p1 - p0;
t  = dv / norm(dv);
n  = [-t(2), t(1)];
a  = p0 + trim0*t;
b  = p1 - trim1*t;
h  = b - 0.16*t + 0.1*n;
plot([a(1) b(1) h(1)], [a(2) b(2) h(2)], 'Color', col, 'LineWidth', lw);
end