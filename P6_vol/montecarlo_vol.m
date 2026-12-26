function mc = montecarlo_vol(veh, cf, mis, N)
% MONTECARLO_VOL  Dispersió del vol: N simulacions amb errors aleatoris (gaussians, cf.mc) d'elevació,
% azimut, impuls dels dos motors, coeficient d'arrossegament i masses inerts.
%
% Per a cada vol es comproven tots els requisits (verifica_vol) i es compten les missions que
%   - deixen la càpsula FORA DEL CERCLE OBJECTIU: centre al punt objectiu de P1 (mis.obj) i radi cf.mc.R_obj
%     ('P1' = radi que conté el 95 % de la dispersió de Monte Carlo de P1 al voltant de l'objectiu | un número [km]);
%   - fan caure algun objecte (càpsula, etapa 1, etapa 2) a terra o a menys de d_seg de la costa (TRJ-02).
% Les figures les fa grafics_montecarlo.m.
if nargin < 4 || isempty(N), N = cf.mc.N; end
s = cf.mc;
nom = simula_vol(veh, cf, mis);
c = cf;  c.ajusta_elevacio = false;  c.elevacio = nom.elev;      % la dispersió es fa al voltant del vol nominal
rng(1);
mc.N = N;
[mc.apogeu, mc.t_ug, mc.a_max, mc.s_imp] = deal(nan(N,1));
[mc.lat, mc.lon, mc.latE1, mc.lonE1, mc.latE2, mc.lonE2] = deal(nan(N,1));
mc.ok = false(N,1);  mc.valid = false(N,1);
ver0 = verifica_vol(nom, veh, mis, false);
mc.requisits = ver0.items;                                       % noms dels requisits
mc.req = false(N, numel(ver0.items));
fprintf('\nMonte Carlo: %d vols\n', N);
for k = 1:N
    p = struct('d_elev', s.sig_elev*randn, 'd_az', s.sig_az*randn, 'kI1', 1 + s.sig_I1*randn, ...
               'kI2', 1 + s.sig_I2*randn, 'kCd', 1 + s.sig_Cd*randn, 'km', 1 + s.sig_m*randn);
    try
        v = simula_vol(veh, c, mis, p);
        r = verifica_vol(v, veh, mis, false);
        mc.apogeu(k) = v.apogeu;  mc.t_ug(k) = v.t_ug;  mc.a_max(k) = v.a_max;  mc.s_imp(k) = v.capsula.s_imp;
        mc.lat(k) = v.capsula.lat;  mc.lon(k) = v.capsula.lon;
        mc.latE1(k) = v.E1g.lat;  mc.lonE1(k) = v.E1g.lon;  mc.latE2(k) = v.E2g.lat;  mc.lonE2(k) = v.E2g.lon;
        mc.ok(k) = r.ok;  mc.req(k,:) = [r.items.ok];  mc.valid(k) = true;
    catch err
        fprintf('   vol %d: %s\n', k, err.message);
    end
    if mod(k, 20) == 0, fprintf('   %d/%d\n', k, N); end
end

%% Cercle objectiu
if ischar(s.R_obj)
    d1 = sort(dist_km(mis.S.mc.lat, mis.S.mc.lon, mis.obj(1), mis.obj(2)));
    mc.R_obj = d1(ceil(0.95*numel(d1)));
    mc.R_obj_font = '95 % de la dispersió de P1';
else
    mc.R_obj = s.R_obj;
    mc.R_obj_font = 'zona de recuperació fixada a config_vol';
end
mc.obj = mis.obj;  mc.d_seg = mis.cm.d_seg;
mc.d_obj = dist_km(mc.lat, mc.lon, mis.obj(1), mis.obj(2));
mc.fora = mc.valid & mc.d_obj > mc.R_obj;
d_obj_nom = dist_km(nom.capsula.lat, nom.capsula.lon, mis.obj(1), mis.obj(2));
mc.d_obj_nom = d_obj_nom;

%% Estadística d'impactes per objecte
P = {'Càpsula', mc.lat, mc.lon, nom.capsula; 'Etapa 1', mc.latE1, mc.lonE1, nom.E1g; ...
     'Etapa 2', mc.latE2, mc.lonE2, nom.E2g};
iv = mc.valid;  nv = sum(iv);  kd = pi*6371/180;
mc.mar = false(N,3);  mc.d_costa = nan(N,3);
for j = 1:3
    la = P{j,2}(iv);  lo = P{j,3}(iv);
    [mar, dc] = costa_golf(la, lo);
    mc.mar(iv,j) = mar;  mc.d_costa(iv,j) = dc;
    o.nom = P{j,1};  o.nominal = [P{j,4}.lat P{j,4}.lon];
    o.centre = [mean(la) mean(lo)];
    r = sort(dist_km(la, lo, o.centre(1), o.centre(2)));
    o.R50 = r(ceil(0.50*nv));  o.R95 = r(ceil(0.95*nv));           % cercles de dispersió al voltant de la mitjana
    EN = [(lo - o.centre(2))*cosd(o.centre(1))*kd, (la - o.centre(1))*kd];
    [V, D] = eig(cov(EN));
    o.semieixos_3s = 3*sqrt(sort(diag(D), 'descend'))';            % [km]
    th = linspace(0, 2*pi, 120);  el = 3*V*sqrt(D)*[cos(th); sin(th)];
    o.el_lat = o.centre(1) + el(2,:)/kd;  o.el_lon = o.centre(2) + el(1,:)/(kd*cosd(o.centre(1)));
    o.n_terra = sum(~mar);
    o.n_prop  = sum(mar & dc < mc.d_seg);                          % al mar però massa a prop de la costa
    o.n_segur = nv - o.n_terra - o.n_prop;
    o.d_min = min(dc(mar));  if isempty(o.d_min), o.d_min = 0; end
    o.d_mitj = mean(dc);
    mc.obj_stats(j) = o;
end

%% Resum per pantalla
fprintf('\nApogeu: %.1f +- %.1f km | t_ug: %.1f +- %.1f s | a_max: %.2f +- %.2f g0\n', ...
        mean(mc.apogeu(iv))/1e3, std(mc.apogeu(iv))/1e3, mean(mc.t_ug(iv)), std(mc.t_ug(iv)), ...
        mean(mc.a_max(iv)), std(mc.a_max(iv)));
fprintf('Vols vàlids: %d de %d\n', nv, N);
fprintf('Cercle objectiu: centre (%.3f, %.3f), R = %.1f km (%s)\n', mis.obj, mc.R_obj, mc.R_obj_font);
fprintf('  Impacte nominal de la càpsula a %.1f km de l''objectiu\n', d_obj_nom);
fprintf('  Missions FORA del cercle: %d de %d (%.1f %%)\n', sum(mc.fora), nv, 100*sum(mc.fora)/nv);
fprintf('\n  Objecte    R50    R95   | segurs  a < %.0f km  a terra | d. mínima a la costa\n', mc.d_seg);
for j = 1:3
    o = mc.obj_stats(j);
    fprintf('  %-8s %5.1f  %5.1f km | %5d  %8d  %8d  | %5.1f km\n', o.nom, o.R50, o.R95, o.n_segur, o.n_prop, o.n_terra, o.d_min);
end
fprintf('\n  Compliment de cada requisit:\n');
for j = 1:numel(mc.requisits)
    fprintf('     %-7s %-52s %5.1f %%\n', mc.requisits(j).id, mc.requisits(j).criteri, 100*sum(mc.req(iv,j))/nv);
end
fprintf('  Vols que compleixen TOTS els requisits: %d de %d (%.1f %%)\n', sum(mc.ok), nv, 100*sum(mc.ok)/nv);
end
