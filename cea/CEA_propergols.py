import csv
import zipfile
from rocketcea.cea_obj import CEA_Obj, add_new_propellant, add_new_oxidizer, add_new_fuel

ADN = "name ADN   N 4 H 4 O 4      wt%={w}  h,cal=-35800.0   t(k)=298.15"
GAP = "name GAP   C 3 H 5 N 3 O 1  wt%={w}  h,cal=28011.0    t(k)=298.15"
SORB = "name SORB  C 6 H 14 O 6     wt%={w}  h,cal=-323542.0  t(k)=298.15"
HTPB = "name HTPB  C 7.3165 H 10.3360 O 0.1063  wt%={w}  h,cal=1200.0  t(k)=298.15"
AP = "name NH4CLO4(I)  wt%={w}  t(k)=298.15"
AN = "name NH4NO3(IV)  wt%={w}  t(k)=298.15"
AL = "name AL(cr)      wt%={w}  t(k)=298.15"
KNO3 = "name KNO3(a)     wt%={w}  t(k)=298.15"

add_new_oxidizer('N2O_L20', "oxid N2O_L N 2 O 1 wt%=100.0 h,cal=16927.0 t(k)=293.15")  
add_new_fuel('RP1_CEA', "fuel RP-1 wt%=100.0 t(k)=298.15")

PI_SL = 50 / 1.01325
SOLIDS = {   # nom: (ingredients, Pc [bar], Pc/Pe)
    "S1_AP_HTPB_Al_ref":   ([(AP, 68), (HTPB, 14), (AL, 18)],           50.0, PI_SL),
    "S2_AN_HTPB_Al":       ([(AN, 70), (HTPB, 15), (AL, 15)],           50.0, PI_SL),
    "S3_AN_GAP_Al":        ([(AN, 60), (GAP, 25), (AL, 15)],            50.0, PI_SL),
    "S4_ADN_GAP_Al":       ([(ADN, 50), (GAP, 32), (AL, 18)],           50.0, PI_SL),
    "S5_ADN_AN_GAP_Al":    ([(ADN, 40), (AN, 17), (GAP, 25), (AL, 18)], 50.0, PI_SL),
    "S6_KNSB":             ([(KNO3, 65), (SORB, 35)],                   50.0, PI_SL),
    "V1_AP_HTPB_Al_70bar": ([(AP, 68), (HTPB, 14), (AL, 18)],           70.0, 70.0),
    "V2_ADAN265_70bar":    ([(ADN, 40), (AN, 17), (GAP, 25), (AL, 18)], 70.0, 70.0),
    "V3_ADAN222_70bar":    ([(ADN, 50), (GAP, 32), (AL, 18)],           70.0, 70.0),
}
LIQUIDS = {  # nom: (oxidant, combustible, O/F) ; Pc = 25 bar, eps = 15
    "L1_LOX_Etanol":   ("LOX",        "Ethanol", 1.76),
    "L2_LOX_RP1":      ("LOX",        "RP1_CEA", 2.54),
    "L3_LOX_LCH4":     ("LOX",        "CH4",     3.16),
    "L4_N2O_Etanol":   ("N2O_L20",    "Ethanol", 5.52),
    "L5_HTP98_RP1":    ("Peroxide98", "RP1_CEA", 7.04),
    "L6_HTP98_Etanol": ("Peroxide98", "Ethanol", 4.44),
}

fitxers = []
for nom, (ingr, pc, pcpe) in SOLIDS.items():
    add_new_propellant(nom, "\n".join(l.format(w=w) for l, w in ingr))
    text = CEA_Obj(propName=nom).get_full_cea_output(Pc=pc, MR=1.0, PcOvPe=pcpe, pc_units='bar',
                                                      output='siunits', show_mass_frac=True)
    fitxers.append(f"cea_{nom}.txt")
    open(fitxers[-1], "w").write(text)

for nom, (ox, fu, of) in LIQUIDS.items():
    text = CEA_Obj(oxName=ox, fuelName=fu).get_full_cea_output(Pc=25.0, MR=of, eps=15.0, pc_units='bar',
                                                                output='siunits', show_mass_frac=True)
    fitxers.append(f"cea_{nom}.txt")
    open(fitxers[-1], "w").write(text)

with zipfile.ZipFile("sortides_CEA.zip", "w") as z:
    for f in fitxers:
        z.write(f)

cea = CEA_Obj(propName="S5_ADN_AN_GAP_Al")   # mateixa definició que el candidat S5

PSI = 145.0377            # psia per MPa (sense pc_units, RocketCEA treballa en psia)
PA = 0.101325             # [MPa] pressió a nivell del mar
G0 = 9.80665
PCS = [2, 3, 5, 7, 10]    # [MPa]
EPS = [4, 6, 8, 10, 15, 25, 40]


with open('escombrat_eps.csv', 'w', newline='') as f:
    w = csv.writer(f)
    w.writerow(['Pc_MPa', 'eps', 'Isp_buit_s', 'Isp_SL_s', 'pe_MPa', 'despreniment'])
    for pc in PCS:
        cstar = cea.get_Cstar(Pc=pc*PSI) * 0.3048               # ft/s -> m/s
        for e in EPS:
            isp_v = cea.get_Isp(Pc=pc*PSI, eps=e)
            isp_sl = isp_v - PA*e*cstar/(pc*G0)
            pe = pc / cea.get_PcOvPe(Pc=pc*PSI, eps=e)
            w.writerow([pc, e, round(isp_v, 1), round(isp_sl, 1), round(pe, 4), int(pe < 0.4*PA)])
        # sortida completa de CEA per a cada pressió (equilibri desplaçat)
        open(f'cea_full_Pc{pc}MPa_eq.txt', 'w').write(
            cea.get_full_cea_output(Pc=pc, pc_units='MPa', eps=EPS, output='siunits', show_mass_frac=True))

# Propietats de cambra i fraccions màssiques a 5 MPa amb l'expansió òptima a nivell del mar
eps_opt = cea.get_eps_at_PcOvPe(Pc=5*PSI, PcOvPe=5/PA)
mw, gam = cea.get_Chamber_MolWt_gamma(Pc=5*PSI, eps=eps_opt)
with open('propietats_cambra.csv', 'w', newline='') as f:
    w = csv.writer(f)
    w.writerow(['Pc_MPa', 'eps_opt', 'Tc_K', 'cstar_m_s', 'M_kg_kmol', 'gamma'])
    w.writerow([5, round(eps_opt, 2), round(cea.get_Tcomb(Pc=5*PSI)/1.8, 1),
                round(cea.get_Cstar(Pc=5*PSI)*0.3048, 1), round(mw, 2), round(gam, 4)])

_, mf = cea.get_SpeciesMassFractions(Pc=5*PSI, eps=eps_opt, frozen=0, min_fraction=1e-6)
with open('fraccions_massiques.csv', 'w', newline='') as f:
    w = csv.writer(f)
    w.writerow(['especie', 'cambra', 'gola', 'sortida'])
    for sp, v in sorted(mf.items(), key=lambda kv: -kv[1][1]):
        w.writerow([sp.strip('*'), round(v[1], 6), round(v[2], 6), round(v[3], 6)])

# Intent d'expansió congelada a la gola: CEA s'atura per l'alúmina (l'avís queda al fitxer)
open('cea_full_Pc5MPa_fr.txt', 'w').write(
    cea.get_full_cea_output(Pc=5, pc_units='MPa', eps=eps_opt, frozen=1, frozenAtThroat=1,
                            output='siunits', show_mass_frac=True))