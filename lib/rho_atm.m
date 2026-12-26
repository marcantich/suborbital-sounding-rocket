%% ATMOSFERA: ISA (ISO 2533) de 0 a 80 km geopotencials + US STANDARD ATMOSPHERE 1976 de 80 a 100 km
function rho = rho_atm(h, g0, R)
    % Entrada:
    %   h  - Altitud geométrica [m] (escalar o vector)
    %   g0 - Aceleración de la gravedad a nivel del mar [m/s^2] (opcional, por defecto 9.80665)
    %   R  - Constante específica del aire seco [J/(kg*K)] (opcional, por defecto 287.05287)
    % La ISA llega hasta H = 80 km geopotenciales (~81 km geométricos); por encima se usa la US76.
    % Las dos normas comparten constantes y capas hasta 80 km, así que el perfil es continuo.

    if nargin < 2 || isempty(g0), g0 = 9.80665; end
    if nargin < 3 || isempty(R),  R  = 287.05287; end

    r0 = 6356766;                      % Radio efectivo de la Tierra [m]
    H = r0 * h ./ (r0 + h);           % Altitud geopotencial [m]

    % Matriz de capas: [H_base (m), T_base (K), gradient L (K/m), P_base (Pa)]
    L = [0,       288.15, -0.0065,   101325.0; ...   % ISA  Troposfera (0 - 11 km)
         11000,   216.65,  0.0,       22632.06; ...   % ISA  Tropopausa (11 - 20 km)
         20000,   216.65,  0.0010,     5474.889; ...  % ISA  Estratosfera 1 (20 - 32 km)
         32000,   228.65,  0.0028,      868.0187; ... % ISA  Estratosfera 2 (32 - 47 km)
         47000,   270.65,  0.0,         110.9063; ... % ISA  Estratopausa (47 - 51 km)
         51000,   270.65, -0.0028,       66.93887; ...% ISA  Mesosfera 1 (51 - 71 km)
         71000,   214.65, -0.0020,        3.956420; ...% ISA  Mesosfera 2 (71 - 80 km)
         80000,   196.65, -0.0020,        0.886280; ...% US76 Mesosfera 2 (80 - 86 km geométrica)
         84852,   186.87,  0.0,           0.3733836; ...% US76 Mesopausa (86 - 91 km geométrica)
         89716,   186.87,  0.00094,       0.15381];    % US76 Termosfera baja (91 - 100 km geométrica)

    rho = zeros(size(h));
    for n = 1:numel(H)
        idx = find(L(:,1) <= H(n), 1, 'last');
        if isempty(idx), idx = 1; end
        b = L(idx, :);
        dH = H(n) - b(1);

        if b(3) == 0
            T = b(2);
            P = b(4) * exp(-g0 * dH / (R * T));
        else
            T = b(2) + b(3) * dH;
            P = b(4) * (T / b(2))^(-g0 / (b(3) * R));
        end
        rho(n) = P / (R * T);
    end
end
