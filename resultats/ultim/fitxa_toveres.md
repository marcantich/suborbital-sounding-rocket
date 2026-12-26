# Fitxa de toveres: iteracio3_opt

Generada per `estudi_toveres.m` el 2026-12-01 21:23.

## Etapa 1: motor sòlid

Criteri principal: **impuls total**. Restricció activa: cap (òptim interior).

| Magnitud | Valor |
|---|---|
| Perfil | conica |
| Relació d'àrees (referència -> triada) | 4.40 -> 5.05 |
| Diàmetre de gola / sortida | 107.6 / 241.7 mm |
| Longitud del divergent | 250 mm |
| Angle inicial / de sortida | 15.0 / 15.0 graus |
| Factor de divergència | 0.9830 |
| Massa de la tovera (convergent + divergent) | 6.44 kg |
| gamma / eta_CF efectiu | 1.1550 / 0.9600 |
| p_e / p_c | 0.03468 |
| p_e mínima / màxima (fase útil) | 48.1 / 95.0 kPa |
| p_e / p_a mínima (despreniment si < 0.4) | 0.66 |
| Instant(s) de tovera adaptada | t = 6.1 s, h = 1.4 km |
| C_F a l'encesa útil / final útil | 1.340 / 1.445 |
| Isp mitjana en vol | 226.4 s |
| Impuls total | 431.8 kN s |
| Delta v propulsiu | 1354.2 m/s |

### Tres criteris (només punts que compleixen les restriccions)

| Criteri | Perfil | eps | It [kN s] | Delta v [m/s] | m tovera [kg] | De [mm] | L [mm] | pe/pa mín |
|---|---|---|---|---|---|---|---|---|
| Impuls total | conica | 5.05 | 431.8 | 1352.7 | 6.44 | 242 | 250 | 0.66 |
| Delta v | conica | 4.75 | 431.6 | 1353.1 | 6.24 | 234 | 237 | 0.71 |
| Rendiment / massa | conica | 3.25 | 425.7 | 1338.4 | 5.26 | 194 | 161 | 1.20 |
| Impuls total | campana | 5.15 | 430.9 | 1351.6 | 6.06 | 244 | 204 | 0.64 |
| Delta v | campana | 5.00 | 430.8 | 1351.8 | 5.98 | 240 | 198 | 0.66 |
| Rendiment / massa | campana | 3.25 | 424.2 | 1334.8 | 5.00 | 194 | 129 | 1.20 |

Contorn del divergent (x = 0 a la gola): `contorn_tovera_E1.csv`.

## Etapa 2: motor líquid

Criteri principal: **Delta v**. Restricció activa: cap (òptim interior).

| Magnitud | Valor |
|---|---|
| Perfil | campana |
| Relació d'àrees (referència -> triada) | 25.00 -> 22.00 |
| Diàmetre de gola / sortida | 46.6 / 218.4 mm |
| Longitud del divergent | 257 mm |
| Angle inicial / de sortida | 29.2 / 9.3 graus |
| Factor de divergència | 0.9853 |
| Massa de la tovera (només divergent) | 2.34 kg |
| gamma / eta_CF efectiu | 1.1250 / 0.9634 |
| p_e / p_c | 0.00580 |
| p_e mínima / màxima (fase útil) | 14.5 / 14.5 kPa |
| p_e / p_a mínima (despreniment si < 0.4) | 0.46 |
| Instant(s) de tovera adaptada | t = 7.3 s, h = 13.8 km |
| C_F a l'encesa útil / final útil | 1.557 / 1.815 |
| Isp mitjana en vol | 275.7 s |
| Impuls total | 157.4 kN s |
| Delta v propulsiu | 1034.7 m/s |

### Tres criteris (només punts que compleixen les restriccions)

| Criteri | Perfil | eps | It [kN s] | Delta v [m/s] | m tovera [kg] | De [mm] | L [mm] | pe/pa mín |
|---|---|---|---|---|---|---|---|---|
| Impuls total | conica | 19.75 | 156.7 | 1030.3 | 2.31 | 207 | 299 | 0.53 |
| Delta v | conica | 19.75 | 156.7 | 1030.3 | 2.31 | 207 | 299 | 0.53 |
| Rendiment / massa | conica | 9.50 | 152.1 | 1006.0 | 1.05 | 144 | 181 | 1.32 |
| Impuls total | campana | 24.75 | 157.5 | 1034.0 | 2.67 | 232 | 276 | 0.40 |
| Delta v | campana | 22.00 | 157.4 | 1034.7 | 2.34 | 218 | 257 | 0.46 |
| Rendiment / massa | campana | 11.00 | 153.5 | 1015.5 | 1.07 | 154 | 161 | 1.09 |

Contorn del divergent (x = 0 a la gola): `contorn_tovera_E2.csv`.

## Efecte sobre el vol

| Magnitud | Referència | Toveres triades |
|---|---|---|
| Apogeu [km] | 89.83 | 90.13 |
| Temps de microgravetat [s] | 119.9 | 120.9 |
| Acceleració màxima [g0] | 9.01 | 9.02 |
| Massa a l'enlairament [kg] | 426.0 | 426.0 |
| Etapa 1: distància de l'impacte a la costa [km] | 2.8 | 2.8 |

## Comprovació del model de tovera del sòlid contra CEA (buit, 5 MPa)

| eps | Isp CEA [s] | error del model [%] |
|---|---|---|
| 4 | 267.8 | +0.0 |
| 6 | 280.2 | -0.2 |
| 8 | 288.3 | -0.4 |
| 10 | 294.1 | -0.5 |
| 15 | 303.5 | -0.6 |
| 25 | 313.8 | -0.7 |
| 40 | 322.0 | -0.6 |

## Hipòtesis i limitacions

- Tovera isentròpica 1D amb gamma constant. La del líquid (1.125) no està calibrada contra un escombrat de CEA.
- Gola constant: no es modela l'erosió de la gola del sòlid, que faria baixar Pc i eps durant la combustió.
- Flux bifàsic i capa límit dins d'eta_CF constant; la divergència només es corregeix en canviar de perfil.
- Despreniment del flux amb el criteri empíric de Summerfield (p_e < 0.4 p_a).
- Angles de la campana llegits aproximadament del gràfic de Rao: cal comprovar-los.
- Massa de la tovera: paret ablativa de gruix constant per un factor d'unions.
