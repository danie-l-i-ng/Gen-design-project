function [sx, sy, bx, by, face, edge] = part_shape(system_type, type)

%% The function was created with the help of Generative A.I.
% symbol between x = -0.3 and 0.3 centred on y = 0:
% lines (sx, sy; NaN lifts the pen) and an optional filled shape (bx, by)
bx = [];  by = [];  face = 'none';  edge = true;
grey  = [0.85 0.85 0.85];
water = [0.82 0.91 1];
switch system_type
    case 'translational'
        switch type
            case 1      % damper (dashpot)
                sx = [-0.3 -0.15 NaN -0.15 -0.15 NaN -0.15 0.2  NaN -0.15 0.2   NaN 0.05 0.05 NaN 0.05 0.3];
                sy = [0    0     NaN -0.15 0.15  NaN 0.15  0.15 NaN -0.15 -0.15 NaN -0.1 0.1  NaN 0    0  ];
            case 2      % mass
                sx = [-0.3 -0.2 NaN 0.2 0.3];   sy = [0 0 NaN 0 0];
                bx = [-0.2 0.2 0.2 -0.2];       by = [-0.15 -0.15 0.15 0.15];   face = grey;
            otherwise   % spring
                nz = 6;
                sx = [-0.3, -0.22, -0.22 + 0.44*((1:nz) - 0.5)/nz, 0.22, 0.3];
                sy = [0,    0,     0.15*(-1).^(1:nz),              0,    0  ];
        end
    case 'rotational'
        switch type
            case 1      % rotary damper: disk turning in a fluid-filled cup
                sx = [-0.3 -0.14 NaN -0.14 -0.14 NaN -0.14 0.16 NaN -0.14 0.16  NaN 0.04  0.04 NaN 0.04 0.3];
                sy = [0    0     NaN -0.22 0.22  NaN 0.22  0.22 NaN -0.22 -0.22 NaN -0.16 0.16 NaN 0    0  ];
                bx = [-0.14 0.16 0.16 -0.14];   by = [-0.22 -0.22 0.22 0.22];
                face = water;  edge = false;
            case 2      % inertia: disk on the shaft
                sx = [-0.3 -0.06 NaN 0.06 0.3]; sy = [0 0 NaN 0 0];
                bx = [-0.06 0.06 0.06 -0.06];   by = [-0.25 -0.25 0.25 0.25];   face = grey;
            otherwise   % torsion spring: coil around the shaft
                n  = 4;
                tt = linspace(0, 2*pi*n, 120);
                sx = [-0.3, -0.2 + 0.4*tt/(2*pi*n) + 0.05*(1 - cos(tt)), 0.3];
                sy = [0,    0.15*sin(tt),                                   0  ];
        end
    case 'fluid'
        switch type
            case 1      % fixed restrictor  )(
                tt = linspace(-1, 1, 15);
                sx = [-0.3 0.3 NaN -0.12 + 0.07*(1 - tt.^2) NaN 0.12 - 0.07*(1 - tt.^2)];
                sy = [0    0   NaN 0.16*tt                   NaN 0.16*tt                 ];
            case 2      % accumulator with a diaphragm
                th = linspace(0, 2*pi, 40);
                sx = [-0.3 -0.18 NaN 0.18 0.3 NaN 0     0   ];
                sy = [0    0     NaN 0    0   NaN -0.14 0.14];
                bx = 0.18*cos(th);              by = 0.14*sin(th);              face = water;
            otherwise   % inertance: long pipe
                sx = [-0.3 -0.25 NaN 0.25 0.3]; sy = [0 0 NaN 0 0];
                bx = [-0.25 0.25 0.25 -0.25];   by = [-0.07 -0.07 0.07 0.07];   face = water;
        end
end
end
