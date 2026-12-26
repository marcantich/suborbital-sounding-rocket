function p = pressio_ISA(h)
% PRESSIO_ISA  Pressió atmosfèrica [Pa] a l'altitud geomètrica h [m].
% Mateixes capes que rho_atm.m (ISA fins a 80 km geopotencials, US76 per sobre).
r0 = 6356766;  g0 = 9.80665;  R = 287.05287;
H  = r0*h./(r0 + h);
L = [0,      288.15, -0.0065, 101325.0;
     11000,  216.65,  0.0,     22632.06;
     20000,  216.65,  0.0010,   5474.889;
     32000,  228.65,  0.0028,    868.0187;
     47000,  270.65,  0.0,       110.9063;
     51000,  270.65, -0.0028,     66.93887;
     71000,  214.65, -0.0020,      3.956420;
     80000,  196.65, -0.0020,      0.886280;
     84852,  186.87,  0.0,         0.3733836];
p = zeros(size(H));
for k = 1:numel(H)
    i  = find(H(k) >= L(:,1), 1, 'last');
    if isempty(i), i = 1; end
    dH = H(k) - L(i,1);  Tb = L(i,2);  a = L(i,3);  pb = L(i,4);
    if a == 0
        p(k) = pb*exp(-g0*dH/(R*Tb));
    else
        p(k) = pb*(Tb/(Tb + a*dH))^(g0/(R*a));
    end
end
end
