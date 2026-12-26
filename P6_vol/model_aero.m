function fCd = model_aero(configuracio, cf)
% MODEL_AERO  Torna una funció Cd(M) per a una configuració del vehicle.
%   configuracio: 'vehicle' (vehicle complet, o etapa 2 + càpsula; cadascun amb la seva àrea frontal)
%                 'capsula' (càpsula sola)
%   cf.cd_model = 'constant' -> Cd = cf.Cd_const a totes les fases (hipòtesi H-02 de P1-P2).
%   cf.cd_model = 'mach'     -> interpolació (pchip) de les taules cf.cd_M / cf.cd_vehicle / cf.cd_capsula.
if strcmpi(cf.cd_model, 'constant')
    c = cf.Cd_const;  fCd = @(M) c;
    return
end
switch configuracio
    case 'vehicle', taula = cf.cd_vehicle;
    case 'capsula', taula = cf.cd_capsula;
    otherwise, error('model_aero: configuració desconeguda: %s', configuracio);
end
G   = griddedInterpolant(cf.cd_M, taula, 'pchip', 'nearest');
fCd = @(M) G(M);
end
