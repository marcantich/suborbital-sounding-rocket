function ver = verifica_vol(vol, veh, mis, mostra)
% VERIFICA_VOL  Comprova els requisits de la missió amb la trajectòria simulada (fase P6).
if nargin < 4, mostra = true; end
cm = mis.cm;
[mar_c, d_c]   = costa_golf(vol.capsula.lat, vol.capsula.lon);
[mar_1, d_1]   = costa_golf(vol.E1g.lat, vol.E1g.lon);
[mar_2, d_2]   = costa_golf(vol.E2g.lat, vol.E2g.lon);
Pc2 = veh.in.Pc;  Pc1 = max(veh.E1.Pc)*(1 + veh.par.req.marge_Pc);

it = {
 'MIS-02', 'Apogeu >= requerit', sprintf('%.1f km (requerit %.1f km)', vol.apogeu/1e3, mis.h_apog/1e3), vol.apogeu >= mis.h_apog - 1;
 'MIS-02', 'Temps de microgravetat >= 60 s', sprintf('%.1f s amb a < 1e-3 g0 (%.1f s per sobre de %.0f km)', vol.t_ug, vol.t_sobre_hug, mis.h_ug/1e3), vol.t_ug >= cm.t_ug;
 'MIS-04', 'Acceleració màxima <= 10 g0', sprintf('%.2f g0', vol.a_max), vol.a_max <= cm.a_max;
 'TRJ-02', 'Impacte de la càpsula al mar, >= 10 km de la costa', sprintf('(%.3f, %.3f), %.1f km de la costa', vol.capsula.lat, vol.capsula.lon, d_c), mar_c && d_c >= cm.d_seg;
 'TRJ-02', 'Impacte de l''etapa 1 al mar (informatiu: dins la zona de seguretat del CEDEA)', sprintf('(%.3f, %.3f), %.1f km de la costa', vol.E1g.lat, vol.E1g.lon, d_1), mar_1;
 'TRJ-02', 'Impacte de l''etapa 2 al mar (informatiu)', sprintf('(%.3f, %.3f), %.1f km de la costa', vol.E2g.lat, vol.E2g.lon, d_2), mar_2;
 'TRJ-03', 'Amaratge de la càpsula amb paracaigudes', sprintf('%.1f m/s a l''impacte', vol.capsula.V_imp), vol.capsula.V_imp <= 12;
 'MOT-01', 'Pc < 10 MPa (sòlid amb marge, líquid)', sprintf('%.2f / %.2f MPa', Pc1/1e6, Pc2/1e6), Pc1 < 10e6 && Pc2 < 10e6;
};
ver.items = cell2struct(it, {'id', 'criteri', 'valor', 'ok'}, 2);
ver.ok = all([ver.items.ok]);
okv = [ver.items.ok];
ver.ok_missio = all(okv([1 2 3 4 7 8]));    % càpsula, acceleració i motors
ver.ok_etapes = all(okv([5 6]));            % etapes gastades al mar (TRJ-02 amb d_seg = 10 km només per a la càpsula)
ver.d_seg_etapes = min([d_1 d_2]) >= cm.d_seg;   % informatiu: totes dues a més de d_seg
ver.ok_fisic  = all(okv([2 3 4 7 8]));      % igual que ok_missio però sense l'apogeu de P1: només el t_ug real
ver.d_costa = [d_c d_1 d_2];

if mostra
    fprintf('\n=== Verificació del vol ===\n');
    for k = 1:size(it,1)
        if it{k,4}, s = '  OK '; else, s = ' [NO]'; end
        fprintf('%s %-7s %-52s %s\n', s, it{k,1}, it{k,2}, it{k,3});
    end
    fprintf('  Acceleració màxima per fase [g0]:\n');
    f = fieldnames(vol.a_fase);
    for k = 1:numel(f), fprintf('     %-28s %6.2f\n', f{k}, vol.a_fase.(f{k})); end
    if ver.ok, fprintf('  >> EL VEHICLE COMPLEIX LA MISSIÓ\n');
    elseif ver.ok_missio, fprintf('  >> La càpsula compleix la missió, però alguna etapa gastada cau massa a prop de la costa\n');
    else, fprintf('  >> EL VEHICLE NO COMPLEIX LA MISSIÓ\n'); end
end
end
