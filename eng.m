function s = eng(v, unit)

%% The function was created with the help of Generative A.I.
% 3.3e-6, 'H'  ->  '3.3 \muH'
pre = {'n', '\mu', 'm', '', 'k', 'M'};
e = min(max(floor(log10(v)/3 + 1e-9), -3), 2);
s = sprintf('%g %s%s', v / 10^(3*e), pre{e+4}, unit);
end