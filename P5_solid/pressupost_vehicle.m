function veh = pressupost_vehicle(par, mot, p4, mostra, dibuixa)
% PRESSUPOST_VEHICLE  Masses inerts del motor sòlid i longituds aproximades del vehicle.
%
% Motor: carcassa cilíndrica + dos fons el·lipsoidals 2:1 (paret prima), aïllament intern,
% tovera cònica ablativa i ignitor. Vehicle: etapa 1 (diàmetre D) + interetapa + transició + etapa 2
% (diàmetre D2, llargada del dimensionament del motor líquid, par.veh.L_E2) + càpsula i ogiva.
if nargin < 4, mostra = true; end
if nargin < 5, dibuixa = true; end
c = par.carc;  tv = par.tov;  v = par.veh;
D = mot.D;  Di = mot.D_int;

% --- Motor sòlid
A_cap   = 1.084*D^2;                                   % superfície d'un fons el·lipsoidal 2:1
m_carc  = c.rho*mot.t_carc*(pi*D*mot.L + 2*A_cap);
m_aill  = c.rho_aill*c.t_aill*(pi*Di*mot.L + 2*1.084*Di^2);
ctov    = contorn_tovera(mot.Dt, mot.eps, tv);        % con o campana (tv.perfil)
L_div   = ctov.L_div;
L_conv  = (Di - mot.Dt)/2/tand(tv.semiangle_conv);
A_div   = ctov.A_div;
A_conv  = pi*(Di + mot.Dt)/2 * L_conv/cosd(tv.semiangle_conv);
m_tov   = tv.f_unions*tv.rho_paret*tv.t_paret*(A_div + A_conv);
m_inert = m_carc + m_aill + m_tov + par.altres.m_ignitor;
L_motor = mot.L + 2*D/4 + L_div;

% --- Etapa 2: llargada del dimensionament del motor líquid (dimensionat_LRE, liq.L_pell). La seva massa
%     no s'usa aquí: entra al repartiment de masses a través de par.p4.eps2.
D2     = v.D2;
L_E2   = v.L_E2;
L_tr   = v.L_transicio*(D2 < D);

% --- Resta de l'etapa 1 (aletes, interetapa, transició, separació, aviònica) i marge de creixement
if isfield(par, 'E1')
    e = par.E1;  al = e.aletes;
    m_aletes = al.N*al.f_unions*al.rho*al.gruix*(al.c_arrel + al.c_punta)/2*al.envergadura;
    m_inter  = e.f_anells*c.rho*e.t_tub*pi*D*v.L_interetapa;
    g_tr     = hypot(L_tr, (D - D2)/2);
    m_trans  = e.f_anells*c.rho*e.t_tub*pi*(D + D2)/2*g_tr*(L_tr > 0);
    m_resta  = m_aletes + m_inter + m_trans + e.m_separacio + e.m_avionica + e.m_recuperacio;
    m_MGA    = e.MGA*(m_inert + m_resta);
    ms1      = m_inert + m_resta + m_MGA;
    items1   = {'Carcassa', m_carc; 'Aïllament', m_aill; 'Tovera', m_tov; 'Ignitor', par.altres.m_ignitor; ...
                'Aletes', m_aletes; 'Interetapa', m_inter; 'Transició', m_trans; 'Separació', e.m_separacio; ...
                'Aviònica', e.m_avionica; 'Recuperació', e.m_recuperacio; sprintf('Marge (%.0f %%)', 100*e.MGA), m_MGA};
else
    ms1    = m_inert + par.altres.m_estructura_E1;
    items1 = {'Motor inert', m_inert; 'Resta (estimació)', par.altres.m_estructura_E1};
end
eps1 = ms1/(ms1 + mot.mp);

% --- Càpsula i ogiva (diàmetre D2)
L_ogiva = v.f_ogiva*D2;
L_cap   = v.L_capsula + L_ogiva;

trams = {'Ogiva', L_ogiva, D2; 'Càpsula', v.L_capsula, D2; 'Etapa 2', L_E2, D2; 'Transició', L_tr, D; ...
         'Interetapa', v.L_interetapa, D; 'Motor sòlid (etapa 1)', L_motor, D};
trams = trams([trams{:,2}] > 0, :);
L_tot = sum([trams{:,2}]);

veh.m_carc = m_carc;  veh.m_aill = m_aill;  veh.m_tov = m_tov;  veh.m_inert = m_inert;
veh.ms1 = ms1;  veh.eps1 = eps1;  veh.items_E1 = items1;  veh.m_motor_total = m_inert + mot.mp;
veh.L_motor = L_motor;  veh.L_div = L_div;  veh.L_E2 = L_E2;  veh.L_cap = L_cap;
veh.L_total = L_tot;  veh.LD = L_tot/D;  veh.trams = trams;

if mostra
    fprintf('\n=== Pressupost de masses del motor sòlid ===\n');
    fprintf('  Carcassa (%s, t = %.1f mm) : %6.1f kg\n', c.material, 1e3*mot.t_carc, m_carc);
    fprintf('  Aïllament (t = %.1f mm)         : %6.1f kg\n', 1e3*c.t_aill, m_aill);
    fprintf('  Tovera (Dt = %.0f mm, De = %.0f mm) : %6.1f kg\n', 1e3*mot.Dt, 1e3*mot.De, m_tov);
    fprintf('  Ignitor                          : %6.1f kg\n', par.altres.m_ignitor);
    fprintf('  Motor inert                      : %6.1f kg   (motor carregat: %.1f kg)\n', m_inert, veh.m_motor_total);
    fprintf('  Desglossament de l''etapa 1:\n');
    for k = 1:size(items1,1), fprintf('     %-22s %6.2f kg\n', items1{k,1}, items1{k,2}); end
    fprintf('  m_s1 = %.1f kg -> eps_s1 = %.3f   (P4 suposava %.2f -> m_s1 = %.1f kg)\n', ...
            ms1, eps1, par.p4.eps1, p4.ms1);
    fprintf('\n=== Longituds del vehicle (etapa 1: D = %.2f m; etapa 2 i càpsula: %.2f m) ===\n', D, D2);
    for k = 1:size(trams,1), fprintf('  %-24s %5.2f m\n', trams{k,1}, trams{k,2}); end
    fprintf('  %-24s %5.2f m   (L/D = %.1f)\n', 'TOTAL', L_tot, veh.LD);
end

if dibuixa
    figure('Name','Esquema del vehicle','Color','w','Position',[100 100 900 220]); hold on; axis equal off;
    x = 0;  cols = lines(size(trams,1))*0.4 + 0.6;
    for k = size(trams,1):-1:1
        Lk = trams{k,2};  Dk = trams{k,3};
        if k == 1                                          % ogiva (triangle)
            patch(x + [0 Lk 0], Dk/2*[-1 0 1], cols(k,:));
        elseif strcmp(trams{k,1}, 'Transició')             % tronc de con de D a D2
            patch(x + [0 Lk Lk 0], [-D/2 -D2/2 D2/2 D/2], cols(k,:));
        else
            rectangle('Position', [x, -Dk/2, Lk, Dk], 'FaceColor', cols(k,:), 'EdgeColor', 'k');
        end
        yt = -D/2 - 0.05 - 0.34*(Lk < 0.5 && mod(k,2) == 1);   % trams curts: etiquetes alternades
        text(x + Lk/2, yt, sprintf('%s\n%.2f m', trams{k,1}, Lk), ...
             'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'FontSize', 8);
        x = x + Lk;
    end
    patch(-[0 veh.L_div veh.L_div 0], [mot.Dt/2 mot.De/2 -mot.De/2 -mot.Dt/2], [0.4 0.4 0.4]);
    title(sprintf('Vehicle: L = %.2f m, D = %.2f m (etapa 1) / %.2f m (etapa 2)', L_tot, D, D2));
end
end
