function T = explora_gra(N_malla, Ds, Pcs, dir_out)
% EXPLORA_GRA  Pas 1 del pla: exploració de geometries de gra neutres o regressives per a l'etapa 1.
%
% Fa servir el vehicle de la iteració 3 (resultats/ultim/resultats.mat de la còpia de proves): mateixa massa
% de propergol (234.6 kg), m0 (519.2 kg), rendiments i tovera (eps = 4.4). Per a cada gra i diàmetre:
% retrocés -> dimensionament (L i gola automàtics) -> simulació acoblada a l'ascens.
% Mètriques clau: acceleració SENSE arrossegament (F/m, criteri MIS-04 sense dependre del Cd) i amb
% arrossegament, progressivitat de Ab, pressió mínima de la combustió principal (Al >= 1.5 MPa), J i residual.
%
% Ús (des de CPC_proves_2026-12-01):  T = explora_gra(100, [0.45 0.50 0.55], 2.5e6);
if nargin < 1 || isempty(N_malla), N_malla = 100; end
if nargin < 2 || isempty(Ds), Ds = [0.45 0.50 0.55]; end
if nargin < 3 || isempty(Pcs), Pcs = 2.5e6; end
arrel = fileparts(fileparts(mfilename('fullpath')));
if nargin < 4 || isempty(dir_out)
    dir_out = fullfile(arrel, 'resultats', ['estudi_gra_' char(datetime('now', 'Format', 'yyyyMMdd_HHmm'))]);
end
if ~exist(dir_out, 'dir'), mkdir(dir_out); end

S = load(fullfile(arrel, 'resultats', 'ultim', 'resultats.mat'), 'veh');
par = S.veh.par;  cfg0 = S.veh.cfg;
cfg0.N_malla = N_malla;  cfg0.a_amb_arrossegament = true;
mp = par.req.mp1;  m0 = cfg0.m0_vehicle;
fprintf('Base: m_p1 = %.1f kg, m0 = %.1f kg, eps tovera = %.2f, elevació %.1f graus\n', mp, m0, cfg0.eps, par.tray.elev);
Ab_obj = ((m0 - mp)/m0)^(1 - par.prop.n);   % Ab_final/Ab_inicial per tenir F/m constant (sense pa ni arrossegament)
fprintf('Gra d''acceleració constant: Ab_final/Ab_inicial ~ %.2f\n', Ab_obj);

%% Llista de grans
G = {};
for rn = [0.25 0.30 0.35 0.40]
  for rr = [0.60 0.70 0.80 0.90]
    for w = [0.06 0.10]
      for Nf = [6 8]
        G{end+1} = struct('tipus','finocyl','r_nucli',rn,'N',Nf,'r_ranura',rr,'amp_ranura',w,'inh',true,'Ns',1); %#ok<AGROW>
      end
    end
  end
end
for Nf = [5 6 7 8]
  for rp = [0.55 0.65 0.75 0.85]
    for rv = [0.25 0.35 0.45]
      if rv < rp - 0.15
        G{end+1} = struct('tipus','estrella','N',Nf,'r_punta',rp,'r_vall',rv,'inh',true,'Ns',1); %#ok<AGROW>
      end
    end
  end
end
for rpo = [0.35 0.45 0.55]
  for Ns = [2 3 4]
    G{end+1} = struct('tipus','tub','r_port',rpo,'inh',false,'Ns',Ns); %#ok<AGROW>
  end
end
for rpo = [0.35 0.45]
  G{end+1} = struct('tipus','tub','r_port',rpo,'inh',true,'Ns',1); %#ok<AGROW>
end

nG = numel(G);  casos = combvec_(1:nG, 1:numel(Ds), 1:numel(Pcs));
n = size(casos, 1);
fprintf('%d grans x %d diàmetres x %d pressions = %d casos (malla %d)\n', nG, numel(Ds), numel(Pcs), n, N_malla);
R = nan(n, 22);  desc = strings(n, 1);  geos = cell(nG, numel(Ds), numel(Pcs));
t0 = tic;
for k = 1:n
    ig = casos(k,1);  iD = casos(k,2);  iP = casos(k,3);
    g = G{ig};  cfg = cfg0;
    cfg.D = Ds(iD);  cfg.Pc_max = Pcs(iP);
    cfg.extrems_inhibits = g.inh;  cfg.N_segments = g.Ns;
    def = cfg0.gra;  f = setdiff(fieldnames(g), {'inh','Ns'});
    for q = 1:numel(f), def.(f{q}) = g.(f{q}); end
    cfg.gra = def;
    desc(k) = descriu(g);
    try
        D_int = diametre_interior(par, cfg.D, cfg.Pc_max);
        if iP == 1 || isempty(geos{ig, iD, 1})
            geo = retroces_gra(genera_gra(def, D_int, N_malla), 1);
        else
            geo = geos{ig, iD, 1};
        end
        geos{ig, iD, iP} = geo;
        mot = dimensiona_motor(par, cfg, geo);
        sim = simula_amb_ascens(par, cfg, mot, geo, []);
        [Ab, ~] = area_combustio(geo, mot.L, cfg);
        viu = Ab > 0.05*max(Ab);  iv = find(viu);
        Ab0 = Ab(iv(1));
        % Final de la combustió principal: quan el front toca la carcassa (o últim punt viu)
        iw = find(geo.y >= geo.y_web, 1);  if isempty(iw) || iw > iv(end), iw = iv(end); end
        Abw = Ab(iw);
        % Combustió principal = Pc per sobre del 50 % de la màxima
        pr = sim.Pc > 0.5*sim.Pc_max;
        Pc_min_pr = min(sim.Pc(pr));
        F_mitja_pr = mean(sim.F(pr));
        q = 0.5*rho_atm(max(sim.tr.h(:)',0))'.*sim.tr.v.^2;
        a_sens = max(sim.a_sens);  a_nod = max(sim.a);
        ok = sim.Pc_max*(1 + par.req.marge_Pc) <= par.req.Pc_lim && a_nod <= par.req.a_max && ...
             sim.f_residual <= par.req.sliver_max && mot.J <= par.req.J_max && Pc_min_pr >= 1.5e6;
        R(k,:) = [ig, cfg.D, cfg.Pc_max/1e6, max(Ab)/Ab0, Abw/max(Ab), Abw/Ab0, sim.F_max/F_mitja_pr, ...
                  a_nod, a_sens, sim.Pc_max/1e6, Pc_min_pr/1e6, sim.Pc_mitja/1e6, mot.J, 100*sim.f_residual, ...
                  geo.VL, mot.L, sim.Isp, sim.It/1e3, sim.t_accio, max(q)/1e3, 1e3*geo.y_web, ok];
    catch err
        R(k,1:3) = [ig, cfg.D, cfg.Pc_max/1e6];
        fprintf('  %4d %-40s D=%.2f: ERROR %s\n', k, desc(k), cfg.D, err.message);
        continue
    end
    if mod(k, 20) == 0 || k == n
        fprintf('  %4d/%d (%.0f s)\n', k, n, toc(t0));
    end
end
noms = {'id_gra','D_m','Pcmax_MPa','Abmax_Ab0','Abfi_Abmax','Abfi_Ab0','Fmax_Fmitja', ...
        'a_sense_D_g0','a_amb_D_g0','Pc_max_MPa','Pc_min_princ_MPa','Pc_mitja_MPa','J','residual_pct', ...
        'VL','L_gra_m','Isp_vol_s','It_kNs','t_accio_s','q_max_kPa','web_mm','compleix'};
T = array2table(R, 'VariableNames', noms);
T.gra = desc;  T.compleix = T.compleix == 1;
T = movevars(T, 'gra', 'After', 'id_gra');
T = sortrows(T, {'compleix', 'a_sense_D_g0'}, {'descend', 'ascend'});
writetable(T, fullfile(dir_out, 'explora_gra.csv'));
save(fullfile(dir_out, 'explora_gra.mat'), 'T', 'G', 'Ds', 'Pcs', 'N_malla', 'Ab_obj');
fprintf('\n%d de %d casos compleixen (a sense arrossegament <= 10 g0, Pc, residual, J, Pc_min >= 1.5 MPa)\n', nnz(T.compleix), n);
disp(T(1:min(25, height(T)), :));
fprintf('Resultats a %s\n', dir_out);
end

function s = descriu(g)
switch g.tipus
    case 'finocyl',  s = sprintf('finocyl N=%d rn=%.2f rr=%.2f w=%.2f', g.N, g.r_nucli, g.r_ranura, g.amp_ranura);
    case 'estrella', s = sprintf('estrella N=%d rp=%.2f rv=%.2f', g.N, g.r_punta, g.r_vall);
    case 'tub'
        if g.inh, s = sprintf('tub inhibit rport=%.2f', g.r_port);
        else,     s = sprintf('BATES %d seg rport=%.2f', g.Ns, g.r_port); end
end
end

function C = combvec_(a, b, c)
[A, B, Cc] = ndgrid(a, b, c);
C = [A(:) B(:) Cc(:)];
end
