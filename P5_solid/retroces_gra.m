function geo = retroces_gra(gra, pas)
% RETROCES_GRA  Evolució geomètrica de la secció del gra (independent de la pressió).
%
% Com que la velocitat de regressió és la mateixa a tota la superfície (no hi ha combustió erosiva),
% la forma del gra només depèn de la distància cremada y, no del temps. Per això la geometria es
% calcula una sola vegada: per a cada y es guarden el perímetre de combustió P(y) i l'àrea de
% propergol A(y), amb maskedContourFinder.m del codi original. La balística (simula_motor.m) només
% ha d'interpolar aquestes taules, i es pot repetir tantes vegades com calgui sense refer la geometria.
%
%   pas : increment de y entre dos càlculs del contorn [cel·les] (per defecte 1)

if nargin < 2, pas = 1; end
h = gra.h;  U = gra.U;  mask = gra.mask;

% Nodes de la paret de la carcassa (anell exterior), per detectar quan el front hi arriba
R  = gra.D_int/2;
[X, Y] = ndgrid(gra.x, gra.x);
anell  = hypot(X,Y) >= R - 1.5*h & hypot(X,Y) <= R;

ws = warning('off', 'all');                 % maskedContourFinder avisa en cel·les degenerades
[B, P, A] = maskedContourFinder(U, mask);
A0 = A;
y = 0;  Ptab = P;  Atab = A;  cont = {B};  ycont = 0;
y_web = NaN;
kmax = 4*gra.N;
for k = 1:kmax
    U = avanca_front(U, pas);
    [B, P, A] = maskedContourFinder(U, mask);
    y(end+1) = k*pas;  Ptab(end+1) = P;  Atab(end+1) = A;   %#ok<AGROW>
    if isnan(y_web) && any(U(anell) <= 0)
        y_web = k*pas;
    end
    if mod(k, max(1, round(gra.N/40))) == 0
        cont{end+1} = B;  ycont(end+1) = k*pas;              %#ok<AGROW>
    end
    if A < 1e-3*A0 || P <= 0
        break
    end
end
warning(ws);

geo.y      = y(:)*h;            % [m] distància cremada
geo.P      = Ptab(:)*h;         % [m] perímetre de combustió (dins de la carcassa)
geo.A      = Atab(:)*h^2;       % [m^2] àrea de propergol
geo.A0     = A0*h^2;
geo.A_case = pi*R^2;
geo.VL     = geo.A0/geo.A_case;            % càrrega volumètrica
geo.A_port0 = geo.A_case - geo.A0;         % àrea inicial del canal
geo.y_web  = y_web*h;                       % distància a la qual el front toca la carcassa
if isnan(y_web), geo.y_web = geo.y(end); end
geo.f_sliver = interp1(geo.y, geo.A, geo.y_web)/geo.A0;   % propergol que queda en tocar la carcassa
geo.contorns = cont;
geo.y_contorns = ycont*h;
geo.gra = gra;
end
