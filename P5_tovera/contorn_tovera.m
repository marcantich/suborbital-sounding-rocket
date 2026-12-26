function c = contorn_tovera(Dt, eps, tov)
% CONTORN_TOVERA  Geometria d'una tovera: contorn, longitud i àrea del divergent i pèrdua per divergència.
%
%   Dt  : diàmetre de gola [m]
%   eps : relació d'àrees Ae/At
%   tov : struct amb semiangle_div [graus] i, opcionalment, perfil ('conica' per defecte | 'campana')
%         i campana (config_toveres: f_long, eps, theta_n, theta_e)
%
%   c.L_div, c.A_div : longitud i àrea de paret del divergent (per a la massa)
%   c.lambda         : factor de divergència;  c.k_lambda: relatiu al con de tov.semiangle_div
%                      (eta_CF ja inclou la divergència del con: només es corregeix la diferència)
%   c.x, c.r         : contorn del divergent des de la gola (x = 0)
%
% Con: mateixes fórmules que feien servir pressupost_vehicle.m i dimensiona_liq.m (tronc de con).
% Campana: arc de gola de radi 0.382 Rt fins a theta_n i paràbola (Bézier quadràtica) fins a la sortida
% amb pendent theta_e. Factor de divergència aproximat: (1 + cos((alfa + theta_e)/2))/2, amb alfa
% l'angle de la corda de la campana [SUPOSICIÓ, CAL REFERÈNCIA].
perfil = 'conica';
if isfield(tov, 'perfil'), perfil = lower(tov.perfil); end
Rt = Dt/2;  Re = Rt*sqrt(eps);  De = 2*Re;
alfa = tov.semiangle_div;
L_con = (De - Dt)/2/tand(alfa);
lambda_con = (1 + cosd(alfa))/2;

switch perfil
    case 'conica'
        c.L_div = L_con;
        c.A_div = pi*(De + Dt)/2*L_con/cosd(alfa);
        c.lambda = lambda_con;
        c.theta_n = alfa;  c.theta_e = alfa;
        c.x = [0; L_con];  c.r = [Rt; Re];
    case 'campana'
        b = tov.campana;
        e = min(max(eps, b.eps(1)), b.eps(end));
        thn = interp1(b.eps, b.theta_n, e);
        the = interp1(b.eps, b.theta_e, e);
        L = b.f_long*L_con;
        % Arc de gola (aigües avall)
        ang = linspace(0, thn, 25)';
        xa = 0.382*Rt*sind(ang);
        ra = Rt + 0.382*Rt*(1 - cosd(ang));
        xn = xa(end);  rn = ra(end);
        % Punt de control: tall de les dues tangents
        xq = (Re - rn + tand(thn)*xn - tand(the)*L)/(tand(thn) - tand(the));
        rq = rn + tand(thn)*(xq - xn);
        if ~(L > xn && xq > xn && xq < L && Re > rn)
            error('contorn_tovera: campana impossible amb eps = %.2f (massa petita per a aquests angles).', eps);
        end
        s = linspace(0, 1, 120)';
        xb = (1-s).^2*xn + 2*(1-s).*s*xq + s.^2*L;
        rb = (1-s).^2*rn + 2*(1-s).*s*rq + s.^2*Re;
        c.x = [xa; xb(2:end)];  c.r = [ra; rb(2:end)];
        ds = hypot(diff(c.x), diff(c.r));
        c.A_div = sum(pi*(c.r(1:end-1) + c.r(2:end)).*ds);        % superfície de revolució
        c.L_div = L;
        a_corda = atand((Re - rn)/(L - xn));
        c.lambda = (1 + cosd((a_corda + the)/2))/2;
        c.theta_n = thn;  c.theta_e = the;
    otherwise
        error('contorn_tovera: perfil ''%s'' desconegut (''conica'' o ''campana'').', perfil);
end
c.perfil = perfil;  c.Dt = Dt;  c.De = De;  c.eps = eps;
c.k_lambda = c.lambda/lambda_con;
end
