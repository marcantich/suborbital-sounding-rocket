%% PROVA DEL DIMENSIONAMENT DE L'ETAPA 2 (una sola passada)
% Dimensiona el motor líquid amb l'encàrrec que hi ha a entrades_liq.m (F, tb, ...).
% Per tancar el bucle amb el repartiment de masses (P4), executeu tanca_etapa2.m.
clear; clc;
in  = entrades_liq();
liq = dimensiona_liq(in);