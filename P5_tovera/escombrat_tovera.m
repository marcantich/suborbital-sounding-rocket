function r = escombrat_tovera(veh, vol, etapa, ct)
% ESCOMBRAT_TOVERA  Escombrat en la relació d'àrees d'una etapa, per als dos perfils, amb la trajectòria
% h(t) de vol. Per a cada eps: impuls total, Delta v propulsiu, massa de la tovera i restriccions.
%
%   r.conica, r.campana : struct de vectors (eps, It, dv, Isp, m_tov, ms, De, L, lambda, pe_pa, ok_*)
%   r.opt.(perfil).It/dv/rm : índex de l'òptim de cada criteri entre els punts que compleixen
cE = ct.(sprintf('E%d', etapa));
if etapa == 1
    D = veh.E1.D;  L_max = cE.L_max;  frac = cE.frac_Pc;
else
    D = veh.E2.D;  L_max = cE.L_max;  frac = 0.5;
    if isempty(L_max), L_max = veh.cv.L_interetapa; end
end

perfils = {'conica', 'campana'};
for p = 1:2
    nom = perfils{p};
    n = numel(cE.eps);
    s = struct();
    campsn = {'eps','It','dv','Isp','m_tov','ms','De','L','lambda','pe_pa'};
    for k = 1:numel(campsn), s.(campsn{k}) = nan(n, 1); end
    for k = 1:n
        e = cE.eps(k);
        try
            v2 = aplica_tovera(veh, etapa, e, nom);
        catch err
            if contains(err.message, 'campana impossible'), s.eps(k) = e; continue, end
            rethrow(err)
        end
        H = historia_tovera(v2, vol, etapa, frac);
        if etapa == 1
            tv = v2.par.tov;  c = contorn_tovera(v2.E1.Dt, e, tv);
            A_conv = pi*(v2.mot.D_int + v2.E1.Dt)/2*((v2.mot.D_int - v2.E1.Dt)/2/tand(tv.semiangle_conv)) ...
                     /cosd(tv.semiangle_conv);
            m_tov = tv.f_unions*tv.rho_paret*tv.t_paret*(c.A_div + A_conv);   % com pressupost_vehicle.m
            ms = v2.E1.ms;
        else
            tv = v2.in.tov;  c = contorn_tovera(v2.liq.Dt, e, tv);
            m_tov = tv.f_unions*tv.rho_abl*tv.t_abl*c.A_div;                  % només el divergent
            ms = v2.E2.ms;
        end
        s.eps(k) = e;  s.It(k) = H.It;  s.dv(k) = H.dv;  s.Isp(k) = H.Isp_mitja;
        s.m_tov(k) = m_tov;  s.ms(k) = ms;  s.De(k) = c.De;  s.L(k) = c.L_div;
        s.lambda(k) = c.lambda;  s.pe_pa(k) = H.pe_pa_min;
    end
    s.ok_sep = s.pe_pa >= ct.k_sep;
    s.ok_D   = s.De <= D;
    s.ok_L   = s.L <= L_max;
    s.ok     = s.ok_sep & s.ok_D & s.ok_L & ~isnan(s.It);
    r.(nom) = s;
    r.opt.(nom) = optims(s);
end
r.D = D;  r.L_max = L_max;  r.etapa = etapa;
end

function o = optims(s)
% Òptim de cada criteri entre els punts que compleixen les restriccions
o = struct('It', NaN, 'dv', NaN, 'rm', NaN);
i = find(s.ok);
if isempty(i), return, end
[~, k] = max(s.It(i));  o.It = i(k);
[~, k] = max(s.dv(i));  o.dv = i(k);
% Rendiment / massa: punt de genoll de la corba impuls total - massa de la tovera (el més allunyat de la
% corda que uneix la tovera més petita i la de màxim impuls). Depèn de l'interval factible escombrat.
j = i(s.m_tov(i) <= s.m_tov(o.It));
if numel(j) < 3, o.rm = o.It; return, end
x = (s.m_tov(j) - min(s.m_tov(j)))/(max(s.m_tov(j)) - min(s.m_tov(j)));
y = (s.It(j) - min(s.It(j)))/max(max(s.It(j)) - min(s.It(j)), eps);
[~, k] = max((y - y(1)) - (y(end) - y(1))/(x(end) - x(1))*(x - x(1)));
o.rm = j(k);
end
