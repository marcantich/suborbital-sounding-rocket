function veh2 = aplica_tovera(veh, etapa, eps, perfil)
% APLICA_TOVERA  Canvia la tovera d'una etapa d'un vehicle JA dissenyat, sense redimensionar el motor:
% la gola, el propergol i el cabal es mantenen; canvien l'empenyiment, la Isp i la massa inert.
% El resultat es pot passar directament a simula_vol.m.
%
%   etapa : 1 (sòlid) | 2 (líquid);   eps: relació d'àrees;   perfil: 'conica' | 'campana'
ct = config_toveres();
veh2 = veh;
switch etapa
    case 1
        tv = veh.par.tov;  tv.campana = ct.campana;
        c0 = contorn_tovera(veh.E1.Dt, veh.E1.eps, tv);          % tovera actual
        tv.perfil = perfil;
        c1 = contorn_tovera(veh.E1.Dt, eps, tv);
        % Només canvia el divergent (mateixa fórmula de massa que pressupost_vehicle.m)
        dm = tv.f_unions*tv.rho_paret*tv.t_paret*(c1.A_div - c0.A_div);
        veh2.par.tov = tv;
        veh2.par.eta.CF = veh.par.eta.CF*c1.k_lambda/c0.k_lambda;
        veh2.E1.eps = eps;  veh2.E1.Ae = eps*veh.E1.At;  veh2.E1.De = c1.De;
        veh2.E1.ms = veh.E1.ms + dm;  veh2.E1.dm_tov = dm;
        veh2.mot.eps = eps;  veh2.mot.Ae = veh2.E1.Ae;  veh2.mot.De = c1.De;
    case 2
        in = veh.in;  in.tov.campana = ct.campana;
        c0 = contorn_tovera(veh.liq.Dt, in.eps, in.tov);
        in.tov.perfil = perfil;
        c1 = contorn_tovera(veh.liq.Dt, eps, in.tov);
        % Isp escalada amb el CF ideal al buit (gamma constant), com a dissenya_vehicle.m
        Isp = veh.in.Isp*CF_ideal(in.gamma, eps, in.Pc, 0)/CF_ideal(in.gamma, in.eps, in.Pc, 0) ...
              *c1.k_lambda/c0.k_lambda;
        in.eps = eps;  in.Isp = Isp;
        in.F = veh.liq.mdot*Isp*veh.par.g0;                      % mateix cabal -> mateixa gola
        in.mostra = false;
        liq = dimensiona_liq(in);
        veh2.in = in;  veh2.liq = liq;
        veh2.E2.F_vac = in.F;  veh2.E2.Isp = Isp;  veh2.E2.Ae = liq.Ae;  veh2.E2.pe = liq.Pe;
        veh2.E2.dm_tov = liq.ms2 - veh.E2.ms;
        veh2.E2.ms = liq.ms2;  veh2.E2.L = liq.L_E2;
        veh2.mE2 = veh2.E2.mp + veh2.E2.ms;
    otherwise
        error('aplica_tovera: etapa ha de ser 1 o 2.');
end
veh2.m0 = veh2.m_fl + veh2.E2.mp + veh2.E2.ms + veh2.E1.mp + veh2.E1.ms;
end
