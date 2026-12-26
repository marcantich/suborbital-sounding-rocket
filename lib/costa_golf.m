function [mar, d_costa] = costa_golf(lat, lon)
% COSTA_GOLF  Indica si els punts (lat, lon) són al mar i a quina distància de la costa [km].
% Fa servir la línia de costa de P1 (P1_P2_missio/dades/costa_golf_cadis.mat, Natural Earth 1:10M);
% si no hi és, cal executar abans fase_P1_P2 amb figures (mapa_impacte la descarrega).
persistent C
if isempty(C)
    f = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'P1_P2_missio', 'dades', 'costa_golf_cadis.mat');
    C = load(f);
end
mar = ~isinterior(C.terra, lon(:), lat(:));
d_costa = zeros(numel(lat), 1);
for k = 1:numel(lat)
    d_costa(k) = min(hypot((C.costa(:,1) - lon(k))*cosd(lat(k)), C.costa(:,2) - lat(k)))*pi*6371/180;
end
end
