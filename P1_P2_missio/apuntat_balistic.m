%% APUNTAT BALISTIC: elevacio alpha i azimut beta per impactar al punt obj = [lat lon]
% Model: Terra esferica (Re, mu) no rotant; trajectoria plana dins el pla vertical del cercle maxim
% pad -> obj; ascens rectilini fins a h_bo (estat_burnout) i vol balistic kepleria (el·lipse) fins
% a r = Re. v_bo queda fixada per l'apogeu h_apog, de manera que alpha es l'unica incognita.
% sig = [sigma_alpha sigma_beta (graus) sigma_v (relatiu)] per a la dispersio Monte Carlo.
function S = apuntat_balistic(pad, obj, h_bo, h_apog, mu, Re, sig)
    % 1. Direccio i distancia sobre el cercle maxim
    [d, beta] = geo_inv(pad, obj, Re);

    % 2. alpha tal que l'abast = d (l'abast decreix monotonament amb alpha)
    f = @(a) Re*psi_alpha(a, h_bo, h_apog, mu, Re) - d;
    a_lim = [20 89.9];
    if f(a_lim(2)) > 0, error('Objectiu massa a prop: %.1f km', d/1e3); end
    if f(a_lim(1)) < 0, error('Objectiu fora d''abast (%.1f km) per a h_apog = %.1f km', d/1e3, h_apog/1e3); end
    alpha = fzero(f, a_lim, optimset('TolX', 1e-10));

    % 3. Trajectoria nominal (el·lipse kepleriana)
    [rb, vb, v_bo, gam] = estat_burnout(h_bo, h_apog, alpha, mu, Re);
    [psi, tof, o] = vol_kepler(rb, vb, mu, Re);
    nu = linspace(o.nu_b, o.nu_i, 500);
    s  = Re*(o.psi_b + nu - o.nu_b);                           % distancia sobre el terra [m]
    [lat, lon] = geo_dir(pad, beta, s, Re);
    S = struct('pad',pad, 'obj',obj, 'd',d, 'alpha',alpha, 'beta',beta, 'gam',gam, ...
               'v_bo',v_bo, 'rb',rb, 'vb',vb, 'tof',tof, 'h_ap',o.p/(1-o.e) - Re, ...
               's_bo',Re*o.psi_b, 'imp',[], 'traj',[], 'mc',[], 'err_num',[]);
    [S.imp(1), S.imp(2)] = geo_dir(pad, beta, Re*psi, Re);
    S.traj = struct('s',s, 'h',o.p./(1 + o.e*cos(nu)) - Re, ...
                    't',(kep_M(nu, o.e) - kep_M(o.nu_b, o.e))/o.n, 'lat',lat, 'lon',lon);

    % 4. Verificacio numerica (ode45 en 3D)
    [la0, lo0] = impacte_3d(pad, beta, rb, vb, mu, Re);
    S.err_num = geo_inv(S.imp, [la0 lo0], Re);

    % 5. Dispersio Monte Carlo: errors d'elevacio, d'azimut i d'impuls (v_bo nominal fix)
    N = 10000;  rng(1);
    da = sig(1)*randn(N,1);  db = sig(2)*randn(N,1);  dv = sig(3)*randn(N,1);
    mc = zeros(N,2);
    for k = 1:N
        ak = alpha + da(k);
        [~, zk, xk] = geom_ascens(h_bo, ak, Re);                % apagada a r = Re + h_bo sobre la recta pertorbada
        sk = Re*vol_kepler([xk; Re + zk], v_bo*(1 + dv(k))*[cosd(ak); sind(ak)], mu, Re);
        [mc(k,1), mc(k,2)] = geo_dir(pad, beta + db(k), sk, Re);
    end
    S.mc = struct('lat',mc(:,1), 'lon',mc(:,2), 'sig',sig);
end

%% Angle central total [rad] des de la plataforma fins a l'impacte, per a una elevacio alpha
function psi = psi_alpha(alpha, h_bo, h_apog, mu, Re)
    [rb, vb] = estat_burnout(h_bo, h_apog, alpha, mu, Re);
    psi = vol_kepler(rb, vb, mu, Re);
end

%% Vol kepleria des de (rb, vb) fins a r = Re: angle central total psi [rad], temps de vol tof [s]
% psi < 0 si el vehicle vola cap enrere (elevacio > 90 graus, possible a la dispersio Monte Carlo).
function [psi, tof, o] = vol_kepler(rb, vb, mu, Re)
    r  = norm(rb);  v = norm(vb);
    hz = rb(2)*vb(1) - rb(1)*vb(2);                            % > 0: vol cap endavant (direccio de tir)
    hm = abs(hz);                                              % moment angular especific
    en = v^2/2 - mu/r;                                         % energia especifica
    o.p = hm^2/mu;  o.e = sqrt(1 + 2*en*hm^2/mu^2);
    o.a = -mu/(2*en);  o.n = sqrt(mu/o.a^3);
    o.nu_b = acos((o.p/r - 1)/o.e);                            % anomalia veritable (pujant)
    if dot(rb, vb) < 0, o.nu_b = 2*pi - o.nu_b; end
    o.nu_i = 2*pi - acos((o.p/Re - 1)/o.e);                    % impacte (baixant)
    o.psi_b = atan2(rb(1), rb(2));                             % angle central de l'ascens (amb signe)
    psi = o.psi_b + sign(hz)*(o.nu_i - o.nu_b);                % l'arc balistic en el sentit del vol
    tof = (kep_M(o.nu_i, o.e) - kep_M(o.nu_b, o.e))/o.n;
end

%% Anomalia mitjana per a nu en (0, 2*pi)
function M = kep_M(nu, e)
    E = 2*atan2(sqrt(1-e)*sin(nu/2), sqrt(1+e)*cos(nu/2));
    M = E - e*sin(E);
end

%% Vol balistic integrat en eixos ECEF sobre la Terra no rotant (verificacio de la solucio kepleriana).
% (rb, vb): estat 2D al pla de la trajectoria.
function [lat, lon] = impacte_3d(pad, beta, rb, vb, mu, Re)
    up = [cosd(pad(1))*cosd(pad(2)); cosd(pad(1))*sind(pad(2)); sind(pad(1))];
    e  = [-sind(pad(2)); cosd(pad(2)); 0];  n = cross(up, e);
    u  = sind(beta)*e + cosd(beta)*n;                          % direccio de tir horitzontal
    f  = @(t, y) [y(4:6); -mu*y(1:3)/norm(y(1:3))^3];
    [~, ~, ~, ye] = ode45(f, [0 3600], [rb(1)*u + rb(2)*up; vb(1)*u + vb(2)*up], ...
                          odeset('RelTol',1e-11, 'AbsTol',1e-6, 'Events',@(t, y) xoc(y, Re)));
    r = ye(end, 1:3);
    lat = asind(r(3)/norm(r));  lon = atan2d(r(2), r(1));
end

function [val, term, dir] = xoc(y, Re)                         % esdeveniment: |r| = Re baixant
    val = norm(y(1:3)) - Re;  term = 1;  dir = -1;
end

%% Esfera: problema invers (distancia [m] i azimut inicial [graus]) i directe
function [d, az] = geo_inv(p1, p2, Re)
    dl = p2(2) - p1(2);
    d  = 2*Re*asin(sqrt(sind((p2(1)-p1(1))/2)^2 + cosd(p1(1))*cosd(p2(1))*sind(dl/2)^2));
    az = mod(atan2d(sind(dl)*cosd(p2(1)), cosd(p1(1))*sind(p2(1)) - sind(p1(1))*cosd(p2(1))*cosd(dl)), 360);
end

function [lat, lon] = geo_dir(p, az, s, Re)
    ds  = s/Re;
    lat = asind(sind(p(1))*cos(ds) + cosd(p(1))*sin(ds).*cosd(az));
    lon = p(2) + atan2d(sind(az).*sin(ds)*cosd(p(1)), cos(ds) - sind(p(1))*sind(lat));
end
