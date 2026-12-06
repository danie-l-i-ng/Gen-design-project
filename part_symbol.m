function [sx, sy] = part_symbol(type)

%% The function was created with the help of Generative A.I.
% symbol drawn from x = -0.3 to 0.3
switch type
    case 1  % resistor: zigzag
        sx = [-0.3 -0.25 -0.15 -0.05 0.05 0.15 0.25 0.3];
        sy = [0 0.15 -0.15 0.15 -0.15 0.15 -0.15 0];
    case 2  % capacitor: two plates
        sx = [-0.3 -0.06 NaN -0.06 -0.06 NaN 0.06 0.06 NaN 0.06 0.3];
        sy = [0 0 NaN -0.22 0.22 NaN -0.22 0.22 NaN 0 0];
    case 3  % inductor: four loops
        t  = linspace(pi, 0, 15);
        sx = [];
        sy = [];
        for h = 1:4
            c  = -0.3 + 0.075 + 0.15*(h-1);
            sx = [sx, c + 0.075*cos(t)];
            sy = [sy, 0.15*sin(t)];
        end
end
end
