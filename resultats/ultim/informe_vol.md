# Informe de vol: iteracio3_opt

Simulació de `simula_vol.m`, 2026-12-01 21:36. Guiat: **recta**, elevació 74.00 graus, azimut 217.08 graus; Cd: **mach**; apagada de l'etapa 2: **esgotament**.

**Resultat: el vehicle COMPLEIX la missió.**

## Requisits

| Requisit | Criteri | Valor | Compleix |
|---|---|---|---|
| MIS-02 | Apogeu >= requerit | 89.8 km (requerit 89.7 km) | Sí |
| MIS-02 | Temps de microgravetat >= 60 s | 119.9 s amb a < 1e-3 g0 (63.4 s per sobre de 85 km) | Sí |
| MIS-04 | Acceleració màxima <= 10 g0 | 9.01 g0 | Sí |
| TRJ-02 | Impacte de la càpsula al mar, >= 10 km de la costa | (36.486, -7.312), 72.9 km de la costa | Sí |
| TRJ-02 | Impacte de l'etapa 1 al mar (informatiu: dins la zona de seguretat del CEDEA) | (37.078, -6.757), 2.8 km de la costa | Sí |
| TRJ-02 | Impacte de l'etapa 2 al mar (informatiu) | (36.879, -6.945), 29.7 km de la costa | Sí |
| TRJ-03 | Amaratge de la càpsula amb paracaigudes | 8.0 m/s a l'impacte | Sí |
| MOT-01 | Pc < 10 MPa (sòlid amb marge, líquid) | 3.15 / 2.50 MPa | Sí |

## Esdeveniments

| Esdeveniment | t [s] | h [km] | V [m/s] | Mach |
|---|---|---|---|---|
| Final de la combustió de l'etapa 1 | 15.4 | 7.19 | 761 | 2.44 |
| Separació 1 | 15.9 | 7.55 | 735 | 2.37 |
| Encesa de l'etapa 2 | 17.9 | 8.89 | 664 | 2.18 |
| Apagada de l'etapa 2 i separació de la càpsula | 39.3 | 26.74 | 1224 | 4.09 |
| Apogeu | 153.7 | 89.83 | 315 | 1.15 |
| Inici de la microgravetat (a < 1e-3 g0) | 93.8 | 72.69 | 654 | 2.24 |
| Obertura del paracaigudes pilot | 300.8 | 6.00 | 266 | 0.84 |
| Obertura del paracaigudes principal | 361.3 | 1.50 | 58 | 0.17 |
| Amaratge | 535.3 | 0.00 | 8 | 0.02 |

Angle de trajectòria a l'apagada de l'etapa 2: 73.8 graus. Pressió dinàmica màxima: 195.0 kPa a 5.1 km. Mach màxim: 4.09.

## Acceleració màxima per fase

| Fase | a màx. [g0] |
|---|---|
| Etapa_1 | 9.01 |
| Coast_E1 | 4.47 |
| Coast | 3.09 |
| Etapa_2 | 5.75 |
| Capsula_pujada | 1.55 |
| Capsula_baixada | 5.40 |
| Paracaigudes_pilot | 6.66 |
| Paracaigudes_principal | 4.48 |

## Impactes

| Objecte | Distància [km] | Latitud | Longitud | Distància a la costa [km] |
|---|---|---|---|---|
| Càpsula | 85.0 | 36.4859 | -7.3117 | 72.9 |
| Etapa 1 | 2.7 | 37.0775 | -6.7570 | 2.8 |
| Etapa 2 | 30.4 | 36.8787 | -6.9447 | 29.7 |

Punt objectiu de P1: (36.52, -7.28), a 80.2 km.

## Monte Carlo (200 vols, 200 vàlids)

| Magnitud | Mitjana | Desv. típ. | Mínim | Màxim |
|---|---|---|---|---|
| Apogeu [km] | 91.56 | 11.33 | 59.19 | 126.13 |
| t_ug [s] | 122.20 | 33.28 | 0.00 | 205.07 |
| a màx. [g0] | 9.02 | 0.17 | 8.48 | 9.48 |
| Abast de la càpsula [km] | 87.40 | 12.92 | 56.23 | 120.54 |

### Cercle objectiu de la càpsula

Centre (36.520, -7.280), radi **28.9 km** (95 % de la dispersió de P1). Impacte nominal a 4.7 km de l'objectiu.
**Missions fora del cercle: 11 de 200 (5.5 %).**

### Dispersió i seguretat dels impactes (TRJ-02, d_seg = 10 km)

| Objecte | R50 [km] | R95 [km] | El·lipse 3σ, semieixos [km] | Segurs | Al mar a < d_seg | A terra | Distància mínima a la costa [km] |
|---|---|---|---|---|---|---|---|
| Càpsula | 9.1 | 24.7 | 38.8 × 4.8 | 200 | 0 | 0 | 55.3 |
| Etapa 1 | 0.1 | 0.4 | 0.6 × 0.2 | 0 | 200 | 0 | 2.3 |
| Etapa 2 | 7.1 | 20.2 | 32.4 × 1.9 | 200 | 0 | 0 | 14.3 |

### Compliment per requisit

| Requisit | Criteri | Vols que compleixen |
|---|---|---|
| MIS-02 | Apogeu >= requerit | 114 de 200 (57.0 %) |
| MIS-02 | Temps de microgravetat >= 60 s | 190 de 200 (95.0 %) |
| MIS-04 | Acceleració màxima <= 10 g0 | 200 de 200 (100.0 %) |
| TRJ-02 | Impacte de la càpsula al mar, >= 10 km de la costa | 200 de 200 (100.0 %) |
| TRJ-02 | Impacte de l'etapa 1 al mar (informatiu: dins la zona de seguretat del CEDEA) | 200 de 200 (100.0 %) |
| TRJ-02 | Impacte de l'etapa 2 al mar (informatiu) | 200 de 200 (100.0 %) |
| TRJ-03 | Amaratge de la càpsula amb paracaigudes | 200 de 200 (100.0 %) |
| MOT-01 | Pc < 10 MPa (sòlid amb marge, líquid) | 200 de 200 (100.0 %) |

Vols que compleixen **tots** els requisits: 114 de 200 (57.0 %).

Figures: `figures/fig_mapa_montecarlo.png`, `figures/fig_mapa_montecarlo_detall.png`,`figures/fig_montecarlo.pdf`.
