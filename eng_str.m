function s = eng_str(v, unit)

%% The function was created with the help of Generative A.I.
% value with an engineering prefix, e.g. 4.7 k\Omega, 22 nF
if v == 0, s = ['0 ' unit]; return; end
pre = {'p', 'n', '\mu', 'm', '', 'k', 'M', 'G'};
e = min(max(floor(log10(abs(v)) / 3) * 3, -12), 9);
s = sprintf('%.3g %s%s', v / 10^e, pre{e/3 + 5}, unit);
end