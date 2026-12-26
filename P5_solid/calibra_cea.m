function par = calibra_cea(par, mostra)
% CALIBRA_CEA  Converteix les sortides de CEA en les entrades del model balístic.
%
% El codi original (FINAL.m) calcula c* a partir de T, gamma i M com a gas ideal. Amb els valors
% directes de CEA (Tc, M,(1/n), gamma) aquesta c* no coincideix amb la de CEA, perquè CEA té en compte
% l'equilibri químic i les fases condensades. Per això:
%   1) es tria una temperatura efectiva T_ef tal que la c* del model = eta_c* x c*_CEA;
%   2) es tria una gamma de tovera gamma_n tal que el CF del model = CF de CEA al punt de referència.
% Així el model reprodueix exactament el rendiment de CEA, i les pèrdues reals entren per eta_c* i eta_CF.

if nargin < 2, mostra = true; end
p   = par.prop;
gt  = p.gamma_t;
Gam = sqrt(gt) * (2/(gt+1))^((gt+1)/(2*(gt-1)));
R   = par.Ru / p.M;

cstar_obj = par.eta.cstar * p.cstar_CEA;
T_ef      = (Gam*cstar_obj)^2 / R;
cstar_Tc  = sqrt(R*p.Tc) / Gam;                     % el que donaria posar Tc directament

ref = p.CEA_ref;
f   = @(gn) CF_ideal(gn, ref.eps, ref.Pc, par.pa_SL) - ref.CF;
try
    gn = fzero(f, [1.05 1.40]);
catch
    gn = gt;
    warning('calibra_cea: no s''ha pogut ajustar gamma_n; es fa servir gamma_t.');
end

par.prop.R       = R;
par.prop.Gamma   = Gam;
par.prop.T_ef    = T_ef;
par.prop.cstar   = cstar_obj;
par.prop.gamma_n = gn;

% Comprovació del model de tovera contra l'escombrat de CEA al buit (a la pressió de referència, 2.5 MPa)
v      = p.CEA_vac;
Isp_md = CF_ideal(gn, v.eps, ref.Pc, 0) * p.cstar_CEA / par.g0;
err    = 100*(Isp_md - v.Isp)./v.Isp;
par.prop.err_Isp_vac = err;

if mostra
    fprintf('\n=== Calibratge CEA -> model balístic ===\n');
    fprintf('  c* amb Tc directa          : %7.1f m/s  (CEA: %6.1f m/s, %+5.1f %%)\n', ...
            cstar_Tc, p.cstar_CEA, 100*(cstar_Tc/p.cstar_CEA-1));
    fprintf('  T efectiva (eta_c* = %.2f) : %7.1f K   -> c* = %6.1f m/s\n', par.eta.cstar, T_ef, cstar_obj);
    fprintf('  gamma gola / tovera        : %.3f / %.4f (ajustada a CF_CEA = %.3f)\n', gt, gn, ref.CF);
    fprintf('  Isp al buit, model vs CEA (2.5 MPa):\n');
    fprintf('     eps : %s\n', sprintf('%7.0f', v.eps));
    fprintf('     CEA : %s\n', sprintf('%7.1f', v.Isp));
    fprintf('     codi: %s\n', sprintf('%7.1f', Isp_md));
    fprintf('     err%%: %s\n', sprintf('%7.1f', err));
    fprintf('  Isp lliurada esperada (eta_c* x eta_CF = %.3f): %.1f s a nivell del mar\n', ...
            par.eta.cstar*par.eta.CF, par.eta.cstar*par.eta.CF*ref.Isp_SL);
end
end
