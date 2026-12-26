function T = explora_gra_neutre(N_malla, dir_out)
% EXPLORA_GRA_NEUTRE  Escombrat de grans NO progressius per al vehicle nou (massa inert de l'etapa 1 desglossada).
%
% Vehicle base: D1 = 0.45 m, Delta v2 = 1100 m/s, Delta v_ideal = 2438.9 m/s (part B, gra BATES 2 segments
% a 3.0 MPa), redimensionat amb dissenya_vehicle per obtenir m_p1, m0, rendiments i tovera. Per a cada gra:
% retrocés -> dimensionament (L i gola) -> simulació acoblada a l'ascens.
% Criteris: no progressiu (Ab_max <= 1.05 Ab_0 durant la combustió principal), a sense arrossegament <= 10 g0,
% >= 90 % del propergol cremat amb Pc >= 1.5 MPa (alumini), J <= 0.6, residual <= 5 %, Pc amb marge < 10 MPa.
if nargin < 1 || isempty(N_malla), N_malla = 100; end
arrel = fileparts(fileparts(mfilename('fullpath')));
if nargin < 2 || isempty(dir_out), dir_out = fullfile(arrel, 'resultats', 'estudi_gra_neutre'); end
if ~exist(dir_out, 'dir'), mkdir(dir_out); end

%% Vehicle base
S = load(fullfile(arrel, 'resultats', 'ultim', 'resultats.mat'), 'mis');
cv = config_vehicle();
cv.D1 = 0.45;  cv.dv2 = 1100;  cv.dv_ideal = 2438.9;  cv.Pc_max = 3.0e6;
cv.gra.tipus = 'tub';  cv.gra.r_port = 0.45;  cv.extrems_inhibits = false;  cv.N_segments = 2;
veh = dissenya_vehicle(cv, S.mis, false);
par = veh.par;  cfg0 = veh.cfg;  cfg0.N_malla = N_malla;
mp = par.req.mp1;  m0 = cfg0.m0_vehicle;
Ab_obj = ((m0 - mp)/m0)^(1 - par.prop.n);
fprintf('Base: m_p1 = %.1f kg, m0 = %.1f kg, eps = %.2f. Gra d''acceleració constant: Ab_fi/Ab_0 ~ %.2f\n', ...
        mp, m0, cfg0.eps, Ab_obj);

%% Grans
G = {};
for Ns = [1 2 3]
  for rp = 0.35:0.05:0.60
    G{end+1} = struct('tipus','tub','r_port',rp,'inh',false,'Ns',Ns); %#ok<AGROW>
  end
end
for Ns = [1 2]
  for rn = [0.20 0.25 0.30]
    for rr = [0.70 0.80 0.90]
      for w = [0.06 0.10]
        for Nf = [8 10 12]
          G{end+1} = struct('tipus','finocyl','r_nucli',rn,'N',Nf,'r_ranura',rr,'amp_ranura',w, ...
                            'inh',Ns == 1,'Ns',Ns); %#ok<AGROW>
        end
      end
    end
  end
end
for Nf = [6 8 10]
  for rpu = [0.60 0.70 0.80 0.85]
    for rv = [0.25 0.35]
      G{end+1} = struct('tipus','estrella','N',Nf,'r_punta',rpu,'r_vall',rv,'inh',true,'Ns',1); %#ok<AGROW>
    end
  end
end
Pcs = [2.5 3.0 3.5]*1e6;
nG = numel(G);  n = nG*numel(Pcs);
fprintf('%d grans x %d pressions = %d casos\n', nG, numel(Pcs), n);
R = nan(n, 21);  desc = strings(n, 1);  k = 0;  t0 = tic;
D_int = diametre_interior(par, cfg0.D, max(Pcs));       % mateixa carcassa per a totes les pressions (la més gruixuda)
for ig = 1:nG
    g = G{ig};
    def = cfg0.gra;  f = setdiff(fieldnames(g), {'inh','Ns'});
    for q = 1:numel(f), def.(f{q}) = g.(f{q}); end
    try
        geo = retroces_gra(genera_gra(def, D_int, N_malla), 1);
    catch err
        fprintf('  gra %d: error de geometria (%s)\n', ig, err.message);  k = k + numel(Pcs);  continue
    end
    for P = Pcs
        k = k + 1;  desc(k) = descriu(g);
        cfg = cfg0;  cfg.Pc_max = P;  cfg.gra = def;  cfg.extrems_inhibits = g.inh;  cfg.N_segments = g.Ns;
        try
            mot = dimensiona_motor(par, cfg, geo);
            sim = simula_amb_ascens(par, cfg, mot, geo, []);
            p = par.prop;  Ab = area_combustio(geo, mot.L, cfg, sim.y);
            Pqs = (mot.rho*p.a*p.cstar*Ab/(mot.At*p.p0^p.n)).^(1/(1-p.n));
            i0 = find(sim.Pc >= 0.95*Pqs & Pqs > 0, 1);
            iw = find(sim.y >= geo.y_web, 1);  if isempty(iw), iw = find(Ab > 0, 1, 'last'); end
            pr = i0:iw;
            prog = max(Ab(pr))/Ab(i0);  regr = Ab(iw)/Ab(i0);
            f15 = 100*trapz(sim.t, sim.mdot.*(sim.Pc >= 1.5e6))/trapz(sim.t, sim.mdot);
            q = 0.5*rho_atm(max(sim.tr.h(:)',0))'.*sim.tr.v.^2;
            a_nod = max(sim.a);
            ok = prog <= 1.05 && a_nod <= par.req.a_max && f15 >= 90 && mot.J <= par.req.J_max && ...
                 sim.f_residual <= par.req.sliver_max && sim.Pc_max*(1 + par.req.marge_Pc) <= par.req.Pc_lim;
            R(k,:) = [ig, P/1e6, prog, regr, a_nod, max(sim.a_sens), sim.Pc_max/1e6, min(sim.Pc(pr))/1e6, f15, ...
                      mot.J, 100*sim.f_residual, geo.VL, mot.L, sim.Isp, sim.It/1e3, sim.t_accio, max(q)/1e3, ...
                      sim.F_max/1e3, 1e3*geo.y_web, 1e3*mot.Dt, ok];
        catch err
            R(k,1:2) = [ig, P/1e6];
            fprintf('  %s P=%.1f: %s\n', desc(k), P/1e6, err.message);
        end
    end
    if mod(ig, 20) == 0, fprintf('  %d/%d grans (%.0f s)\n', ig, nG, toc(t0)); end
end
T = array2table(R, 'VariableNames', {'id_gra','Pcmax_MPa','Abmax_Ab0','Abfi_Ab0','a_sense_D_g0','a_amb_D_g0', ...
    'Pc_max_MPa','Pc_min_princ_MPa','pct_mp_Pc_1p5','J','residual_pct','VL','L_gra_m','Isp_vol_s','It_kNs', ...
    't_accio_s','q_max_kPa','F_max_kN','web_mm','Dt_mm','compleix'});
T.gra = desc;  T = movevars(T, 'gra', 'After', 'id_gra');  T.compleix = T.compleix == 1;
T = sortrows(T, {'compleix', 'Isp_vol_s'}, {'descend', 'descend'});
writetable(T, fullfile(dir_out, 'explora_gra_neutre.csv'));
save(fullfile(dir_out, 'explora_gra_neutre.mat'), 'T', 'G', 'Pcs', 'N_malla', 'Ab_obj', 'mp', 'm0');
fprintf('\n%d de %d casos compleixen. Resultats a %s\n', nnz(T.compleix), height(T), dir_out);
disp(T(1:min(30, height(T)), :));
end

function s = descriu(g)
switch g.tipus
    case 'finocyl'
        s = sprintf('finocyl N=%d rn=%.2f rr=%.2f w=%.2f', g.N, g.r_nucli, g.r_ranura, g.amp_ranura);
        if ~g.inh, s = s + sprintf(" %d seg", g.Ns); end
    case 'estrella', s = sprintf('estrella N=%d rp=%.2f rv=%.2f', g.N, g.r_punta, g.r_vall);
    case 'tub',      s = sprintf('BATES %d seg rport=%.2f', g.Ns, g.r_port);
end
s = string(s);
end
