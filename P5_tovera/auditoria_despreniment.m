function aud = auditoria_despreniment(f_toveres, dir_out)
% AUDITORIA_DESPRENIMENT  Auditoria del criteri de despreniment de l'estudi de toveres. NO canvia el
% disseny ni cap fitxer del codi: només llegeix un toveres.mat i compara.
%
%   f_toveres : toveres.mat d'una execució de main_CPC (per defecte resultats/ultim/toveres.mat)
%   dir_out   : carpeta de sortida (resum .md, taules .csv i figures .pdf). '' = no es desa res
%
% Què fa:
%   1. Comportament de cada tovera triada amb l'altitud, al llarg del vol simulat: p_e/p_a contra el
%      llindar de cada criteri, altitud d'adaptació i de despreniment, termes de l'empenyiment.
%   2. Recalcula l'escombrat d'eps de cada etapa (perfil triat) amb cada criterio: restricció de
%      despreniment, eps màxima admissible i òptim de cada criteri de selecció (It, Delta v).
%
% Criteris (p_sep/p_a en funció del Mach al punt de despreniment; Tema 7, diap. 22, taula de Stark 2005):
%   Summerfield 0.40 (el del codi actual) | Summerfield 0.35 | Stark pi/(3 M) (diapositiva) |
%   Stark 1/M (entregable 5) | Schmucker (1.88 M - 1)^-0.64
% Empenyiment amb despreniment: el mateix model que tovera_empenyiment.m, generalitzat: la tovera es
% comporta com si estigués truncada a la secció de despreniment, on p = p_sep (Sutton; entregable 5, eq. 10).
% Etapa 1: F = eta_CF*(CF_m + (p/Pc - pa/Pc)*A/At)*Pc*At (com empenyiment_vol.m).
% Etapa 2: F = eta*(CF_m + p/Pc*A/At)*Pc*At - pa*A (amb flux enganxat és F_buit - pa*Ae, com empenyiment_vol.m).
aqui = fileparts(fileparts(mfilename('fullpath')));
if nargin < 1 || isempty(f_toveres), f_toveres = fullfile(aqui, 'resultats', 'ultim', 'toveres.mat'); end
if nargin < 2, dir_out = fullfile(aqui, 'resultats', ['auditoria_despreniment_' char(datetime('now', 'Format', 'yyyyMMdd'))]); end
S = load(f_toveres);  est = S.toveres;
veh = est.veh;  vol = est.vol;  ct = est.ct;  T = est.tria;

C = struct('nom', {'Summerfield 0.40', 'Summerfield 0.35', 'Stark pi/(3M)', 'Stark 1/M', 'Schmucker'}, ...
           'tex', {'Summerfield 0,40 (actual)', 'Summerfield 0,35', 'Stark \pi/(3M)', 'Stark 1/M', 'Schmucker'}, ...
           'f',   {@(M) 0.40 + 0*M, @(M) 0.35 + 0*M, @(M) pi./(3*M), @(M) 1./M, @(M) (1.88*M - 1).^(-0.64)});
nC = numel(C);
aud.C = C;  aud.f_toveres = f_toveres;

%% 1. Toveres triades al llarg del vol
fprintf('\n=== Auditoria del despreniment: toveres triades (E1 eps = %.2f %s, E2 eps = %.2f %s) ===\n', ...
        T(1).eps, T(1).perfil, T(2).eps, T(2).perfil);
for e = 1:2
    frac = 0.5;  if e == 1, frac = ct.E1.frac_Pc; end
    H = historia_tovera(veh, vol, e, frac);
    P = props(veh, e, H);
    Me = M_de_eps(P.g, P.eps);
    t = H.t;  pa = H.pa(:);  Pc = H.Pc(:);  u = H.util(:);
    pe = P.pre*Pc;
    for c = 1:nC
        fe = C(c).f(Me);
        [F, sep, Ms, As] = empenyiment(P, Pc, pa, C(c).f, e);
        R1(e, c).llindar   = fe;                                      %#ok<AGROW>
        R1(e, c).marge     = min(pe(u)./pa(u))/fe;                    % >1: sense despreniment a la fase útil
        R1(e, c).sep_util  = any(sep & u);
        R1(e, c).It        = trapz(t, F);
        R1(e, c).dv        = trapz(t, F./H.m(:));
        R1(e, c).t_sep     = t(find(sep, 1));                         % primer instant amb despreniment
        R1(e, c).F = F;  R1(e, c).sep = sep;  R1(e, c).Ms = Ms;  R1(e, c).As = As;
        % Altitud per sota de la qual la tovera es desprendria amb la Pc de referència
        R1(e, c).h_sep = h_de_pa(P.pre*P.Pc_ref/fe);
    end
    % Termes de l'empenyiment (model actual, flux enganxat)
    CFm = sqrt(2*P.g^2/(P.g-1)*(2/(P.g+1))^((P.g+1)/(P.g-1))*(1 - P.pre^((P.g-1)/P.g)));
    Fq = P.eta*CFm*Pc*P.At;                                    % quantitat de moviment
    Fp = P.eta_p*(pe - pa)*P.eps*P.At;                         % pressió
    A1(e) = struct('H', H, 'P', P, 'Me', Me, 'pe', pe, 'Fq', Fq, 'Fp', Fp, ...
                   'h_ad', h_de_pa(P.pre*P.Pc_ref), 'h_ini', H.h(1), 'h_fi_util', H.h(find(u, 1, 'last')), ...
                   'h_fi', H.h(end)); %#ok<AGROW>
    fprintf(' Etapa %d: Me = %.3f, pe/pc = %.4g, pe/pa mín (fase útil) = %.3f, crema de %.1f a %.1f km\n', ...
            e, Me, P.pre, min(pe(u)./pa(u)), A1(e).h_ini/1e3, A1(e).h_fi/1e3);
    fprintf('   %-18s llindar  marge  desp.útil  h_sep[km]  It[kNs]  dIt[%%]   dv[m/s]  t_1r desp.[s]\n', 'criteri');
    for c = 1:nC
        r = R1(e, c);  tsep = NaN;  if ~isempty(r.t_sep), tsep = r.t_sep; end
        fprintf('   %-18s %6.3f  %5.2f  %-9s  %8.2f  %7.2f  %+6.3f  %7.1f  %6.2f\n', C(c).nom, r.llindar, r.marge, ...
                si_no(r.sep_util), r.h_sep/1e3, r.It/1e3, 100*(r.It/R1(e,1).It - 1), r.dv, tsep);
    end
end
aud.vol = R1;  aud.alt = A1;

%% 2. Escombrat d'eps amb cada criteri (perfil triat de cada etapa)
for e = 1:2
    perfil = T(e).perfil;
    ee = ct.(sprintf('E%d', e)).eps(:);
    frac = 0.5;  if e == 1, frac = ct.E1.frac_Pc; end
    s0 = est.R{e}.(perfil);
    n = numel(ee);
    It = nan(n, nC);  dv = nan(n, nC);  mg = nan(n, nC);
    fprintf(' Escombrat etapa %d (%s, %d punts)...\n', e, perfil, n);
    for k = 1:n
        try
            v2 = aplica_tovera(veh, e, ee(k), perfil);
        catch err
            if contains(err.message, 'campana impossible'), continue, end
            rethrow(err)
        end
        H = historia_tovera(v2, vol, e, frac);
        P = props(v2, e, H);
        Me = M_de_eps(P.g, P.eps);
        u = H.util(:);  pe_pa = P.pre*H.Pc(u)./H.pa(u);
        for c = 1:nC
            F = empenyiment(P, H.Pc(:), H.pa(:), C(c).f, e);
            It(k, c) = trapz(H.t, F);  dv(k, c) = trapz(H.t, F./H.m(:));
            mg(k, c) = min(pe_pa)/C(c).f(Me);
        end
    end
    geo = s0.ok_D & s0.ok_L;                                   % restriccions geomètriques (no canvien)
    for c = 1:nC
        ok = geo & mg(:, c) >= 1 & ~isnan(It(:, c));
        [iIt, idv] = deal(NaN);
        if any(ok)
            i = find(ok);  [~, a] = max(It(i, c));  iIt = i(a);  [~, b] = max(dv(i, c));  idv = i(b);
        end
        jsep = find(mg(:, c) >= 1 & ~isnan(It(:, c)), 1, 'last');
        if isempty(jsep), jsep = NaN; end
        R2(e, c) = struct('eps_max_sep', tria_v(ee, jsep), 'eps_It', tria_v(ee, iIt), 'It', tria_v(It(:, c), iIt), ...
                          'eps_dv', tria_v(ee, idv), 'dv', tria_v(dv(:, c), idv), 'ok', ok); %#ok<AGROW>
    end
    B2(e) = struct('eps', ee, 'It', It, 'dv', dv, 'mg', mg, 'geo', geo, 'perfil', perfil); %#ok<AGROW>
    % Comprovació: amb Summerfield 0.40 s'han de recuperar els valors de l'estudi original
    d = max(abs(It(:, 1) - s0.It)./s0.It, [], 'omitnan');
    fprintf('   comprovació contra estudi_toveres (Summerfield 0.40): error màxim en It = %.2e\n', d);
    crit = T(e).criteri;  if strcmp(crit, 'rm'), crit = 'dv'; end
    fprintf('   %-18s eps_max(desp.)  òptim It: eps  It[kNs]   òptim dv: eps  dv[m/s]   tria (%s)\n', 'criteri', crit);
    for c = 1:nC
        r = R2(e, c);
        fprintf('   %-18s %10.2f   %12.2f %8.2f  %12.2f %8.1f   %6.2f\n', C(c).nom, r.eps_max_sep, r.eps_It, ...
                r.It/1e3, r.eps_dv, r.dv, r.(['eps_' crit]));
    end
end
aud.escombrat = R2;  aud.B = B2;

%% Sortides
if ~isempty(dir_out)
    if ~exist(dir_out, 'dir'), mkdir(dir_out); end
    figura_altitud(A1, R1, C, T, fullfile(dir_out, 'fig_aud_altitud.pdf'));
    figura_escombrat(B2, R2, C, T, fullfile(dir_out, 'fig_aud_escombrat.pdf'));
    escriu_resum(aud, T, fullfile(dir_out, 'resum_auditoria.md'));
    save(fullfile(dir_out, 'auditoria.mat'), 'aud');
    fprintf('Auditoria desada a %s\n', dir_out);
end
end

%% ---------------------------------------------------------------------------------------------------
function P = props(v, e, H)
% Propietats de la tovera de l'etapa e que fa servir el model d'empenyiment
if e == 1
    P.g = v.par.prop.gamma_n;  P.eps = v.E1.eps;  P.At = v.E1.At;  P.eta = v.par.eta.CF;
    P.eta_p = P.eta;                                           % empenyiment_vol.m: eta també al terme pa*Ae
    P.Pc_ref = trapz(H.t(H.util), H.Pc(H.util))/(H.t(find(H.util, 1, 'last')) - H.t(find(H.util, 1)));
else
    P.g = v.in.gamma;  P.eps = v.in.eps;  P.At = v.liq.At;
    P.eta = v.E2.F_vac/(CF_ideal(P.g, P.eps, v.in.Pc, 0)*v.in.Pc*P.At);
    P.eta_p = NaN;                                             % E2: eta al buit, pa*Ae exacte
    P.Pc_ref = v.in.Pc;
end
P.pre = pr_de_eps(P.g, P.eps);
end

function [F, sep, Ms, As] = empenyiment(P, Pc, pa, f, e)
% Empenyiment amb despreniment segons el criteri p_sep/p_a = f(M_sep) (tovera truncada a A_sep)
g = P.g;
Me = M_de_eps(g, P.eps);
M = linspace(1, Me, 3000)';
prM = (1 + (g-1)/2*M.^2).^(-g/(g-1));
fM = f(M);
pr = P.pre*ones(size(Pc));  ee = P.eps*ones(size(Pc));
Ms = nan(size(Pc));  As = nan(size(Pc));
sep = Pc > 0 & P.pre*Pc < f(Me)*pa;
for k = find(sep)'
    d = Pc(k)*prM - fM*pa(k);                                  % >0 enganxat; el primer canvi de signe és la separació
    j = find(d <= 0, 1);
    if j == 1
        Ms(k) = 1;
    else
        Ms(k) = M(j-1) + (M(j) - M(j-1))*d(j-1)/(d(j-1) - d(j));
    end
    pr(k) = (1 + (g-1)/2*Ms(k)^2)^(-g/(g-1));
    ee(k) = AR(g, Ms(k));  As(k) = ee(k);
end
CFm = sqrt(2*g^2/(g-1)*(2/(g+1))^((g+1)/(g-1)).*(1 - pr.^((g-1)/g)));
if e == 1
    F = max(P.eta*(CFm + (pr - pa./max(Pc, eps)).*ee).*Pc*P.At, 0);
else
    F = max(P.eta*(CFm + pr.*ee).*Pc*P.At - pa.*ee*P.At, 0);
end
F(Pc <= 0) = 0;
end

function a = AR(g, M)
a = 1./M.*((2/(g+1))*(1 + (g-1)/2*M.^2)).^((g+1)/(2*(g-1)));
end

function M = M_de_eps(g, eps)
M = fzero(@(x) AR(g, x) - eps, [1 + 1e-9, 60]);
end

function h = h_de_pa(p)
% Altitud on la pressió ISA val p (NaN si p és més gran que la de nivell del mar: sempre per sota)
hh = (0:10:60e3)';  [~, pp] = atmosfera(hh);
if p > pp(1), h = -Inf; return, end
h = interp1(log(pp), hh, log(p));
end

function y = tria_v(x, i)
y = NaN;  if ~isnan(i), y = x(i); end
end

function s = si_no(x)
s = 'no';  if x, s = 'SÍ'; end
end

function figura_altitud(A, R, C, T, fitxer)
f = figure('Color', 'w', 'Position', [60 60 1100 720], 'Visible', 'off');
tl = tiledlayout(f, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nomE = {'Etapa 1 (sòlid)', 'Etapa 2 (líquid)'};
cols = lines(numel(C));  est = {'-', '--', '-.', ':', '-'};
for e = 1:2
    a = A(e);  H = a.H;  u = H.util(:);  h = H.h(:)/1e3;
    % (a) p_e/p_a al llarg de la crema contra els llindars
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    plot(ax, h(u), a.pe(u)./H.pa(u), 'k', 'LineWidth', 2, 'DisplayName', 'p_e/p_a (fase útil)');
    if any(~u), plot(ax, h(~u), a.pe(~u)./H.pa(~u), 'k:', 'LineWidth', 1, 'DisplayName', 'p_e/p_a (cua d''apagada)'); end
    for c = 1:numel(C)
        yline(ax, R(e, c).llindar, est{c}, 'Color', cols(c,:), 'LineWidth', 1.3, 'DisplayName', C(c).tex);
    end
    yline(ax, 1, 'Color', [0.5 0.5 0.5], 'HandleVisibility', 'off');
    set(ax, 'YScale', 'log');  ylim(ax, [0.1 10]);
    xlabel(ax, 'h [km]');  ylabel(ax, 'p_e / p_a');
    title(ax, sprintf('%s: %s, \\epsilon = %.2f, M_e = %.2f', nomE{e}, T(e).perfil, T(e).eps, a.Me));
    legend(ax, 'Location', 'northwest', 'FontSize', 7);
    % (b) termes de l'empenyiment
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    plot(ax, h, a.Fq/1e3, 'LineWidth', 1.3, 'DisplayName', 'quantitat de moviment');
    plot(ax, h, a.Fp/1e3, 'LineWidth', 1.3, 'DisplayName', 'pressió (p_e - p_a) A_e');
    plot(ax, h, R(e, 1).F/1e3, 'k', 'LineWidth', 2, 'DisplayName', 'F (model actual)');
    plot(ax, h, H.F_adapt/1e3, 'k--', 'LineWidth', 1, 'DisplayName', 'F tovera adaptada');
    xline(ax, a.h_ad/1e3, 'r-.', 'adaptada', 'HandleVisibility', 'off');
    xlabel(ax, 'h [km]');  ylabel(ax, 'F [kN]');  title(ax, nomE{e});
    legend(ax, 'Location', 'best', 'FontSize', 7);
end
exportgraphics(f, fitxer, 'ContentType', 'vector');
close(f);
end

function figura_escombrat(B, R, C, T, fitxer)
f = figure('Color', 'w', 'Position', [60 60 1100 420], 'Visible', 'off');
tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nomE = {'Etapa 1 (sòlid): impuls total', 'Etapa 2 (líquid): \Delta v'};
camp = {'It', 'dv'};
cols = lines(numel(C));  est = {'-', '--', '-.', ':', '-'};
for e = 1:2
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    y = B(e).(camp{e})(:, 1);  y = 100*y/max(y);
    plot(ax, B(e).eps, y, 'k', 'LineWidth', 1.8, 'DisplayName', sprintf('%s, %s', camp{e}, B(e).perfil));
    for c = 1:numel(C)
        xline(ax, R(e, c).eps_max_sep, est{c}, 'Color', cols(c,:), 'LineWidth', 1.3, ...
              'DisplayName', sprintf('\\epsilon_{màx} %s = %.2f', C(c).tex, R(e, c).eps_max_sep));
    end
    xline(ax, T(e).eps, 'r', 'LineWidth', 1.5, 'DisplayName', sprintf('triada = %.2f', T(e).eps));
    xlabel(ax, '\epsilon');  ylabel(ax, '% del màxim de l''escombrat');  title(ax, nomE{e});
    ylim(ax, [95 100.2]);  legend(ax, 'Location', 'south', 'FontSize', 7);
end
exportgraphics(f, fitxer, 'ContentType', 'vector');
close(f);
end

function escriu_resum(aud, T, fitxer)
fid = fopen(fitxer, 'w', 'n', 'UTF-8');  w = @(varargin) fprintf(fid, varargin{:});
w('# Auditoria del criteri de despreniment\n\nGenerada per `auditoria_despreniment.m` el %s a partir de `%s`.\n\n', ...
  char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), aud.f_toveres);
for e = 1:2
    a = aud.alt(e);
    w('## Etapa %d (%s, eps = %.2f, M_e = %.3f)\n\n', e, T(e).perfil, T(e).eps, a.Me);
    w('Crema de %.2f a %.2f km (fase útil fins a %.2f km). Tovera adaptada a %.2f km amb Pc = %.2f MPa.\n\n', ...
      a.h_ini/1e3, a.h_fi/1e3, a.h_fi_util/1e3, a.h_ad/1e3, a.P.Pc_ref/1e6);
    w('| Criteri | p_sep/p_a a la sortida | marge mín. fase útil | despreniment fase útil | h_sep [km] | It [kN s] | dIt [%%] | dv [m/s] |\n|---|---|---|---|---|---|---|---|\n');
    for c = 1:numel(aud.C)
        r = aud.vol(e, c);
        w('| %s | %.3f | %.2f | %s | %.2f | %.2f | %+.3f | %.1f |\n', aud.C(c).nom, r.llindar, r.marge, si_no(r.sep_util), ...
          r.h_sep/1e3, r.It/1e3, 100*(r.It/aud.vol(e,1).It - 1), r.dv);
    end
    w('\n| Criteri | eps màx. sense despreniment | òptim It (eps / kN s) | òptim dv (eps / m/s) |\n|---|---|---|---|\n');
    for c = 1:numel(aud.C)
        r = aud.escombrat(e, c);
        w('| %s | %.2f | %.2f / %.2f | %.2f / %.1f |\n', aud.C(c).nom, r.eps_max_sep, r.eps_It, r.It/1e3, r.eps_dv, r.dv);
    end
    w('\n');
end
fclose(fid);
end
