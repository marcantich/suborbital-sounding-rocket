function gra = genera_gra(def, D_int, N)
% GENERA_GRA  Secció transversal del gra en el format del codi original (camp U a la malla N x N).
%
%   U > 0 : propergol    U < 0 : canal (buit)    U = 0 : superfície de combustió
% Com a loadImage.m, U està limitat a [-1, 1]; aquí, però, es construeix a partir de la distància
% al contorn (en cel·les), de manera que el contorn inicial té precisió inferior a una cel·la.
% La màscara circular (generateCircularMask.m) representa la carcassa.
%
% Paràmetres geomètrics adimensionals, respecte del radi exterior del gra R = D_int/2:
%   'tub'      : def.r_port                           (canal circular)
%   'finocyl'  : def.r_nucli, def.N, def.r_ranura, def.amp_ranura
%                (canal circular + N ranures radials; r_ranura = radi de la punta de la ranura)
%   'estrella' : def.N, def.r_punta, def.r_vall       (estrella de costats rectes)
%   'imatge'   : def.fitxer                           (imatge en blanc i negre, com a FINAL.m)

R = D_int/2;
h = D_int/(N-1);
x = linspace(-R, R, N);
[X, Y] = ndgrid(x, x);
rr = hypot(X, Y);

switch lower(def.tipus)
    case 'tub'
        d = rr - def.r_port*R;

    case 'finocyl'
        d  = rr - def.r_nucli*R;
        Ls = def.r_ranura*R;  ws = def.amp_ranura*R;
        for k = 0:def.N-1
            th = 2*pi*k/def.N;
            u  =  X*cos(th) + Y*sin(th);
            v  = -X*sin(th) + Y*cos(th);
            qx = abs(u - Ls/2) - Ls/2;
            qy = abs(v) - ws/2;
            sd = hypot(max(qx,0), max(qy,0)) + min(max(qx,qy), 0);   % distància amb signe a un rectangle
            d  = min(d, sd);
        end

    case 'estrella'
        th = (0:2*def.N-1)*pi/def.N;
        rv = repmat([def.r_punta def.r_vall], 1, def.N)*R;
        px = rv.*cos(th);  py = rv.*sin(th);
        d  = dist_poligon(X, Y, px, py);

    case 'imatge'
        IM = imread(def.fitxer);
        if size(IM,3) > 1
            IM = 0.2989*double(IM(:,:,1)) + 0.5870*double(IM(:,:,2)) + 0.1140*double(IM(:,:,3));
        end
        IM = double(IM);
        [ny, nx] = size(IM);
        [xi, yi] = meshgrid(linspace(1,nx,N), linspace(1,ny,N));
        IM = interp2(IM, xi, yi, 'linear');              % substitueix imresize (sense toolbox)
        IM = fliplr(permute(IM, [2 1]));                 % mateixa orientació que loadImage.m
        gra.U = IM*2/255 - 1;
        d = [];

    otherwise
        error('genera_gra: tipus de gra desconegut: %s', def.tipus);
end

if ~isempty(d)
    gra.U = max(min(d/h, 1), -1);
end
gra.mask  = generateCircularMask([N-1, N-1]);
gra.h     = h;
gra.D_int = D_int;
gra.N     = N;
gra.x     = x;
gra.def   = def;
end

function d = dist_poligon(X, Y, px, py)
% Distància amb signe a un polígon tancat (negativa a dins).
n  = numel(px);
d2 = inf(size(X));
for k = 1:n
    k2 = mod(k, n) + 1;
    ax = px(k); ay = py(k); bx = px(k2); by = py(k2);
    ex = bx - ax; ey = by - ay;
    t  = ((X-ax)*ex + (Y-ay)*ey) / (ex^2 + ey^2);
    t  = min(max(t, 0), 1);
    d2 = min(d2, (X - ax - t*ex).^2 + (Y - ay - t*ey).^2);
end
d  = sqrt(d2);
in = inpolygon(X, Y, px, py);
d(in) = -d(in);
end
