function est = estudi_toveres(veh, vol, cf, mis, dir_out, ct)
% ESTUDI_TOVERES  Estudi i tria de les toveres de les dues etapes (MOT-02).
%
%   veh : dissenya_vehicle(...)      vol : simula_vol(veh, cf, mis)
%   dir_out : carpeta on es desen fitxa_toveres.md, contorns .csv i figures ([] = no es desa res)
%
% Passos:
%   1. Escombrat en eps de cada etapa i perfil (impuls total, Delta v, rendiment/massa, restriccions).
%   2. Tria segons el criteri principal de cada motor (config_toveres) i nou vol amb les toveres triades;
%      es repeteix fins que la tria no canvia (la trajectòria h(t) depèn lleugerament de la tovera).
%   3. Apogeu en funció d'eps (vol complet), figures i fitxa.
% No modifica el disseny: per fer-lo servir, escriviu la tria a config_vehicle.m.
if nargin < 5, dir_out = ''; end
if nargin < 6, ct = config_toveres(); end

%% 1-2. Escombrat i tria
vol_k = vol;  tria_ant = [];
for it = 1:ct.max_iter
    for e = 1:2
        R{e} = escombrat_tovera(veh, vol_k, e, ct); %#ok<AGROW>
        T(e) = tria(R{e}, ct.(sprintf('E%d', e)), e); %#ok<AGROW>
    end
    veh_n = aplica_tovera(veh, 1, T(1).eps, T(1).perfil);
    veh_n = aplica_tovera(veh_n, 2, T(2).eps, T(2).perfil);
    vol_k = simula_vol(veh_n, cf, mis);
    nova = [T.eps];
    fprintf('  estudi de toveres, iteració %d: E1 eps = %.2f (%s), E2 eps = %.2f (%s), apogeu %.2f km\n', ...
            it, T(1).eps, T(1).perfil, T(2).eps, T(2).perfil, vol_k.apogeu/1e3);
    if isequal(nova, tria_ant), break, end
    tria_ant = nova;
end

est.ct = ct;  est.R = R;  est.tria = T;  est.veh_ref = veh;  est.vol_ref = vol;
est.veh = veh_n;  est.vol = vol_k;
est.veh_ref_eps = [veh.E1.eps, veh.in.eps];
est.ver = verifica_vol(vol_k, veh_n, mis, false);
est.ver_ref = verifica_vol(vol, veh, mis, false);
for e = 1:2
    frac = 0.5;  if e == 1, frac = ct.E1.frac_Pc; end
    est.hist{e} = historia_tovera(veh_n, vol_k, e, frac);
end

%% 3. Apogeu en funció d'eps (cada etapa per separat, amb l'altra a la tria)
for e = 1:2
    s = R{e}.(T(e).perfil);
    i = find(s.ok);
    if isempty(i), i = find(~isnan(s.It)); end
    ee = unique([linspace(s.eps(i(1)), s.eps(i(end)), ct.n_apogeu), T(e).eps]);
    h = nan(size(ee));
    for k = 1:numel(ee)
        vv = simula_vol(aplica_tovera(veh_n, e, ee(k), T(e).perfil), cf, mis);
        h(k) = vv.apogeu;
    end
    est.apogeu{e} = struct('eps', ee, 'h', h);
end

%% Sortides
mostra_taula(est);
if ~isempty(dir_out)
    if ~exist(dir_out, 'dir'), mkdir(dir_out); end
    grafics_toveres(est, mis, fullfile(dir_out, 'figures'));
    escriu_fitxa_toveres(est, dir_out);
end
end

function T = tria(r, cE, etapa)
% Tria de l'etapa: criteri principal i perfil (si és 'auto', el que dona més valor del criteri)
camp = cE.criteri;
valor = camp;  if strcmp(camp, 'rm'), valor = 'dv'; end
perfils = {'conica', 'campana'};
if ~strcmpi(cE.perfil, 'auto'), perfils = {lower(cE.perfil)}; end
millor = -Inf;  T = [];
for p = 1:numel(perfils)
    i = r.opt.(perfils{p}).(camp);
    if isnan(i), continue, end
    v = r.(perfils{p}).(valor)(i);
    if v > millor
        millor = v;
        T = struct('etapa', etapa, 'perfil', perfils{p}, 'eps', r.(perfils{p}).eps(i), 'i', i, 'criteri', camp);
    end
end
if isempty(T)
    error('estudi_toveres: cap tovera de l''etapa %d compleix les restriccions.', etapa);
end
T.actiu = restriccio_activa(r.(T.perfil), T.i);
end

function txt = restriccio_activa(s, i)
% Quina restricció limita l'òptim (si el punt següent de l'escombrat ja no compleix)
txt = 'cap (òptim interior)';
if i == numel(s.eps), txt = 'límit de l''escombrat'; return, end
if s.ok(i+1), return, end
m = {};
if ~s.ok_sep(i+1), m{end+1} = 'despreniment del flux'; end
if ~s.ok_D(i+1),   m{end+1} = 'diàmetre de l''etapa'; end
if ~s.ok_L(i+1),   m{end+1} = 'longitud del divergent'; end
txt = strjoin(m, ' + ');
end

function mostra_taula(est)
fprintf('\n=== Estudi de toveres (MOT-02) ===\n');
nc = {'It', 'Impuls total'; 'dv', 'Delta v'; 'rm', 'Rendiment/massa'};
for e = 1:2
    fprintf(' Etapa %d     criteri            perfil     eps   It[kNs]  dv[m/s]  m_tov[kg]  De[mm]  L[mm]  pe/pa\n', e);
    for p = {'conica', 'campana'}
        s = est.R{e}.(p{1});
        for k = 1:3
            i = est.R{e}.opt.(p{1}).(nc{k,1});
            if isnan(i), continue, end
            fprintf('             %-18s %-8s %6.2f  %7.1f  %7.1f  %9.2f  %6.0f  %5.0f  %5.2f\n', nc{k,2}, p{1}, ...
                    s.eps(i), s.It(i)/1e3, s.dv(i), s.m_tov(i), 1e3*s.De(i), 1e3*s.L(i), s.pe_pa(i));
        end
    end
    T = est.tria(e);
    fprintf('  >> TRIA: %s, eps = %.2f (criteri %s; restricció activa: %s)\n', T.perfil, T.eps, T.criteri, T.actiu);
end
fprintf('  Apogeu: %.2f km (referència) -> %.2f km (toveres triades)\n', est.vol_ref.apogeu/1e3, est.vol.apogeu/1e3);
end
