function ct = config_toveres()
% CONFIG_TOVERES  Dades de l'estudi de toveres (MOT-02). La tria final (eps i perfil) s'escriu a
% config_vehicle.m (cv.eps_tov1/2, cv.perfil_tov1/2).

%% Etapa 1 (sòlid): criteri principal = impuls total
ct.E1.eps     = 2:0.05:14;         % [-] escombrat de la relació d'àrees
ct.E1.criteri = 'It';              % 'It' (impuls total) | 'dv' | 'rm' (rendiment/massa)
ct.E1.perfil  = 'conica';          % 'conica' | 'campana' | 'auto'
%   [HIPÒTESI] Sòlid cònic: amb un 34 % d'Al2O3, les partícules xoquen amb la paret d'una campana i
%   l'erosionen; el con és més simple i ablatiu. CAL CITAR-HO (p. ex. Sutton, cap. 3 i 15).
ct.E1.frac_Pc = 0.5;               % [-] el criteri de despreniment s'exigeix mentre Pc >= frac_Pc*max(Pc)
                                   %     (a la cua d'apagada la pressió cau i el flux es desenganxa sempre)
ct.E1.L_max   = Inf;               % [m] llargada màxima del divergent

%% Etapa 2 (líquid): criteri principal = Delta v
ct.E2.eps     = 4:0.25:60;
ct.E2.criteri = 'dv';
ct.E2.perfil  = 'auto';            % 'auto': el perfil que dona més Delta v complint les restriccions
ct.E2.L_max   = [];                % [m] [] = longitud de l'interetapa (cv.L_interetapa): la tovera hi va a dins

%% Comú
ct.k_sep      = 0.4;               % [-] criteri de Summerfield: el flux es desenganxa si pe < k_sep*pa
                                   %     (el mateix valor que tovera_empenyiment.m i empenyiment_vol.m)
ct.n_apogeu   = 9;                 % nombre de punts de l'escombrat d'apogeu (cada un és un vol complet)
ct.max_iter   = 3;                 % iteracions tria d'eps <-> trajectòria

%% Contorn de campana (aproximació parabòlica de Rao)
% [SUPOSICIÓ] Angles d'entrada (theta_n) i de sortida (theta_e) d'una campana del 80 %, llegits
% aproximadament del gràfic de Rao (Sutton, Rocket Propulsion Elements, fig. 3-14; Huzel & Huang).
% CAL COMPROVAR-LOS amb el gràfic abans de citar-los. Per sota d'eps = 4 es pren el valor d'eps = 4.
ct.campana.f_long   = 0.80;        % [-] longitud respecte del con de 15 graus amb la mateixa eps
ct.campana.eps      = [4    5    10   15   20   25   30   40   50   100];
ct.campana.theta_n  = [21.5 23.0 26.3 28.0 29.0 29.5 30.0 31.0 31.5 33.5];   % [graus]
ct.campana.theta_e  = [14.0 13.0 11.0 10.0 9.5  9.0  8.8  8.4  8.0  7.0];    % [graus]
end
