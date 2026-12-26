"""Phase P4 (iteration 1): two-stage sizing with the parameter set of section 7.4.2 of the report.

Inputs (all coherent with the previous chapters):
  - Delta v_ideal = 2193.6 m/s and t_b = 67.1 s from phase P2 (m_asc = 250 kg, H-03)
  - m_fl = 60 kg (H-03), Delta v_2 = 700 m/s (kept from iteration 0)
  - Isp = eta * Isp_CEA of the selected propellants (ADN/AN/GAP/Al 262.1 s SL, HTP98/RP-1 308.2 s vac),
    eta = eta_c* * eta_CF = 0.92 (provisional until P5)
  - eps_s1 = 0.30 (REXUS / VSB-30, annex E), eps_s2 = 0.50 (H-03, small pressure-fed stage)

Closure of the P2 <-> P4 loop: only Delta v_D,asc depends on m_asc in mission_requirements.m (burn(), it scales
as 1/m_asc); v_bo and Delta v_g+guiat do not. The effective mass of stage 1 is the log-mean
m_bar = m_p / ln(R) = 1 / <1/m>_t (constant mass flow), the mass that appears in int D/m dt.
"""
import sys
from math import log
import numpy as np
from p4_iter0 import size, G0

DV0, TB = 2193.6, 67.1
VG, DVD, MASC0, MARG = 1085.4 + 639.2, 364.5, 250.0, 0.05
ETA = 0.92
ISP_CEA = (262.1, 308.2)
ISP = tuple(round(ETA * x) for x in ISP_CEA)     # (241, 284)
EPS = (0.30, 0.50)
DV2, MFL, MPL = 700.0, 60.0, 30.0


def dv_ideal(m_asc):
    """Delta v_ideal of P2 for another m_asc (exact: only the ascent drag loss depends on it)."""
    return (1 + MARG) * (VG + DVD * MASC0 / m_asc)


def m_eff(stage):
    return stage['mp'] / log(stage['R'])


def run(dv=DV0, dv2=DV2, isp=ISP, eps=EPS, mfl=MFL):
    return size(dv, dv2, isp=isp, eps=eps, mfl=mfl)


if __name__ == '__main__':
    print(f'Isp = {ISP} s, eps = {EPS}, m_fl = {MFL} kg, dv2 = {DV2} m/s')
    r = run()
    for k in ('dv', 'R', 'lam', 'mu', 'mp', 'ms', 'm0', 'mf'):
        print(f'  {k:4s}  E1 = {r[1][k]:8.3f}   E2 = {r[2][k]:8.3f}')
    m0 = r[1]['m0']
    mp = r[1]['mp'] + r[2]['mp']
    print(f'  m0 = {m0:.1f} kg | mp = {mp:.1f} kg (mp/m0 = {mp / m0:.3f}) | m_fl/m0 = {MFL / m0:.3f} | '
          f'm_pl/m0 = {MPL / m0:.3f}')

    # thrust and burn time coherent with H-07: t_b,i proportional to dv_i, t_b1 + t_b2 = t_b (P2)
    for i in (1, 2):
        s = r[i]
        tb = TB * s['dv'] / DV0
        F = s['mp'] * ISP[i - 1] * G0 / tb
        print(f'  E{i}: t_b = {tb:5.1f} s | F = {F / 1e3:5.2f} kN | a_ini = {F / (s["m0"] * G0):4.2f} g0 | '
              f'a_fin = {F / (s["mf"] * G0):4.2f} g0 | F_max(10 g0 m_f) = {10 * G0 * s["mf"] / 1e3:5.2f} kN')

    # split sweep
    dv2 = np.arange(150, 1350.1, 5.0)
    m0s = np.array([run(dv2=x)[1]['m0'] for x in dv2])
    i = int(np.argmin(m0s))
    band = m0s[(dv2 >= 600) & (dv2 <= 800)]
    print(f'  minim: dv2 = {dv2[i]:.0f} m/s, m0 = {m0s[i]:.1f} kg | 700: +{m0 - m0s[i]:.1f} kg '
          f'({100 * (m0 - m0s[i]) / m0s[i]:.1f} %) | 600-800: +{band.min() - m0s[i]:.1f} a +{band.max() - m0s[i]:.1f} kg')

    if len(sys.argv) > 1:   # fig_repartiment_dv.pdf (iteration 1) with the common project style
        import estil
        fig, ax = estil.figura(13, 7)
        ax.axvspan(600, 800, color=estil.LIMIT, alpha=0.08, lw=0)
        ax.plot(dv2, m0s, 'k-', lw=1.3)
        ax.plot(dv2[i], m0s[i], 'o', ms=6, mfc=estil.GROC, mec='k',
                label=rf'Mínim: $\Delta v_2 = {dv2[i]:.0f}$ m/s, $m_{{0,1}} = {m0s[i]:.1f}$ kg')
        ax.plot(DV2, m0, '*', ms=10, mfc=estil.LIMIT, mec='k',
                label=rf'Adoptat: $\Delta v_2 = {DV2:.0f}$ m/s, $m_{{0,1}} = {m0:.1f}$ kg')
        ax.set_xlim(100, 1350)
        ax.set_ylim(np.floor(m0s[i] / 5) * 5 - 5, np.floor(m0s[i] / 5) * 5 + 30)
        ax.set_xlabel(r"$\Delta v_2$ assignat a l'etapa 2 [m/s] \quad ($\Delta v_1 = \Delta v_{\mathrm{ideal}} - \Delta v_2$)")
        ax.set_ylabel(r"Massa a l'enlairament $m_{0,1}$ [kg]")
        ax.legend(loc='upper left')
        estil.desa(fig, sys.argv[1])

    # closure P2 <-> P4
    m1 = m_eff(r[1])
    print(f'  closure: m_bar,1 = {m1:.1f} kg vs m_asc = {MASC0:.0f} kg ({100 * (m1 / MASC0 - 1):+.1f} %) -> '
          f'dv_D,asc = {DVD * MASC0 / m1:.1f} m/s, dv_ideal = {dv_ideal(m1):.1f} m/s '
          f'({100 * (dv_ideal(m1) / DV0 - 1):+.2f} %)')
    ma, hist = MASC0, []
    for k in range(1, 30):
        dv = dv_ideal(ma)
        rr = run(dv=dv)
        hist.append((k, ma, dv, rr[1]['m0']))
        ma_new = m_eff(rr[1])
        if abs(ma_new - ma) < 0.05:
            break
        ma = ma_new
    for k, a, d, m in hist:
        print(f'    pass {k}: m_asc = {a:6.1f} kg -> dv_ideal = {d:7.1f} m/s -> m0 = {m:6.1f} kg')

    print('--- sensitivity (dv = 2193.6, dv2 = 700)')
    for lab, kw in (('eps_s2 = 0.40', dict(eps=(0.30, 0.40))), ('eps_s1 = 0.25', dict(eps=(0.25, 0.50))),
                    ('eps_s1 = 0.35', dict(eps=(0.35, 0.50))),
                    ('eta = 0.90', dict(isp=tuple(round(0.90 * x) for x in ISP_CEA))),
                    ('eta = 0.95', dict(isp=tuple(round(0.95 * x) for x in ISP_CEA))),
                    ('dv 2300', dict(dv=2300.0)), ('mfl 45', dict(mfl=45.0)), ('mfl 75', dict(mfl=75.0))):
        v = run(**kw)[1]['m0']
        print(f'  {lab:14s} m0 = {v:6.1f}  ({100 * (v - m0) / m0:+.1f} %)')

    print('--- annex E, iteration 0 corrected (dv = 2193.6): eps_s1 = 0.30, eps_s2 = 0.30-0.40, Isp 240/250')
    for e2 in (0.30, 0.40):
        print(f'  eps2 = {e2}: m0 = {size(DV0, 700, eps=(0.30, e2))[1]["m0"]:.1f} kg')
    print(f'  REXUS scaled: m_fl / 0.19 = {MFL / 0.19:.0f} kg')
