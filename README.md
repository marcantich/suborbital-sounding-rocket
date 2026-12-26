<div align="center">

# GSS-01 · Recoverable suborbital sounding rocket

**Preliminary propulsion design of a two-stage microgravity sounding rocket, from mission requirements to a 6-phase flight simulation with Monte Carlo dispersion**

Master's in Aeronautical Engineering (MUEA) · UPC – ESEIAAT · *Rocket Combustion and Propulsion* (CPC), 2026-27

![MATLAB](https://img.shields.io/badge/MATLAB-R2025b-e16737)
![Python](https://img.shields.io/badge/Python-RocketCEA-3776AB?logo=python&logoColor=white)
![Status](https://img.shields.io/badge/nominal%20mission-all%20requirements%20met-success)

<img src="assets/rocket_banner.jpg" width="900" alt="Render of the GSS-01 rocket">

### [🚀 Explore the mission in 3D →](https://marcantich.github.io/suborbital-sounding-rocket/)
<sub>Interactive web: 3D model with exploded and cut views, mission simulator 0–535 s with the real data, impact map. Runs in the browser.</sub>

</div>

---

## The mission

A "New Space" company wants a **recoverable sounding rocket** that gives a **30 kg scientific payload at least 60 s below 10⁻³ g**, launched and recovered from the Iberian coast, with **≤ 10 g** on the experiment at every phase (burn, re-entry, parachute opening), **non-toxic propellants** and **chamber pressure < 10 MPa**.

## The vehicle

| | Stage 1 | Stage 2 |
|---|---|---|
| Engine | Solid rocket motor | Liquid, pressure-fed |
| Propellant | ADN / AN / GAP / Al (green, chlorine-free) | HTP 98 % / RP-1, catalytic decomposition |
| Grain / feed | 2-segment BATES, port 0.55 R, 195 kg | He-pressurised tanks, 4.59 MPa |
| Chamber pressure | 2.74 MPa max / 2.20 MPa mean | 2.50 MPa, O/F = 7.04 |
| Thrust / burn time | 35.3 kN max / 15.1 s | 7.87 kN (vac) / 21.4 s |
| Isp | 226 s (flight) | 295 s (vac) |
| Nozzle | Conical, ε = 5.05 (max total impulse) | ε = 25 |

**Lift-off mass 426 kg · length 6.85 m · Δv<sub>ideal</sub> = 2459 m/s · launch from El Arenosillo (CEDEA, Huelva), elevation 74°, azimuth 217°.**

## Inside the rocket

Rendered in Blender (Cycles, 4K) by a Python pipeline from the dimensions of the final design: stage lengths, tanks, grain and fins come from a geometry file, and the nozzle contours are read directly from the CSVs written by the nozzle study.

<p align="center"><img src="assets/renders/cutaway.jpg" width="100%" alt="Full cutaway of the rocket"></p>

<table>
<tr><td width="50%"><img src="assets/renders/zoom_E1.jpg" alt="Stage 1"><br><sub><b>Stage 1.</b> 2-segment BATES grain (195 kg ADN/AN/GAP/Al), conical nozzle ε = 5.05, carbon fins</sub></td>
<td width="50%"><img src="assets/renders/zoom_E2.jpg" alt="Stage 2 engine"><br><sub><b>Stage 2 engine.</b> HTP tank → catalyst bed → chamber (Pc = 2.5 MPa) → nozzle ε = 25, inside the interstage</sub></td></tr>
<tr><td><img src="assets/renders/zoom_tancs.jpg" alt="Tanks"><br><sub><b>Feed system.</b> He bottle (spherical), RP-1 and HTP tanks pressurised at 4.59 MPa</sub></td>
<td><img src="assets/renders/zoom_capsula.jpg" alt="Capsule"><br><sub><b>Capsule.</b> 30 kg payload racks, avionics and recovery bay</sub></td></tr>
</table>

<p align="center"><img src="assets/renders/blueprint_seccio.jpg" width="100%" alt="Section blueprint"></p>

<table>
<tr>
<td align="center" width="38%"><img src="assets/renders/paracaigudes.jpg" width="230" alt="Capsule under the main parachute"><br><sub>Recovery: pilot chute at 6 km, main at 1.5 km, splashdown at 8 m/s</sub></td>
<td align="center" width="62%"><a href="assets/poster_preview.jpg"><img src="assets/poster_preview.jpg" width="420" alt="A0 technical poster"></a><br><sub>A0 technical poster (in Catalan), generated from the same data · <a href="https://marcantich.github.io/suborbital-sounding-rocket/poster.html">open the web version</a></sub></td>
</tr>
</table>

## Results (nominal flight)

| Requirement | Criterion | Result | |
|---|---|---|:-:|
| MIS-02 | Microgravity time ≥ 60 s | **119.9 s** below 10⁻³ g₀ (apogee 89.8 km) | ✅ |
| MIS-04 | Max acceleration ≤ 10 g₀ | **9.01 g₀** (end of stage 1 burn) | ✅ |
| TRJ-02 | Capsule splashdown ≥ 10 km offshore | 72.9 km offshore, 85 km downrange | ✅ |
| TRJ-03 | Parachute recovery | 8.0 m/s at splashdown | ✅ |
| MOT-01 | P<sub>c</sub> < 10 MPa | 3.15 MPa (solid, with margin) / 2.50 MPa (liquid) | ✅ |

<table>
<tr>
<td align="center" width="50%"><img src="assets/sim_vol.gif" width="420" alt="Flight simulation"><br><sub>6-phase flight: stage 1 → coast → stage 2 → ballistic capsule → pilot chute → main chute</sub></td>
<td align="center" width="50%"><img src="assets/gra_empenta.gif" width="420" alt="Grain burnback and thrust curve"><br><sub>Level-set burnback of the BATES grain and the resulting P<sub>c</sub>(t), F(t)</sub></td>
</tr>
</table>

<p align="center"><img src="assets/fig_vol.png" width="820" alt="Altitude, trajectories, acceleration, Mach and dynamic pressure"></p>

### Monte Carlo (200 flights)

Gaussian dispersions on launch elevation and azimuth, total impulse of each motor, drag coefficient and inert masses. The design is **robust in safety** and **marginal in apogee**:

| | Flights that comply |
|---|---|
| Acceleration ≤ 10 g₀, P<sub>c</sub> < 10 MPa, parachute recovery, all impacts at sea | **200 / 200** |
| Microgravity time ≥ 60 s | **190 / 200 (95 %)** |
| Apogee ≥ required 89.7 km | 114 / 200 (57 %) |

Apogee 91.6 ± 11.3 km, capsule R95 = 24.7 km. The nominal apogee sits only 0.1 km above the requirement, so about half the dispersed flights fall short of it; the microgravity requirement itself, which is what the payload needs, is met in 95 % of the cases. Raising the nominal margin (more stage-2 Δv) is the obvious next iteration.

<p align="center"><img src="assets/montecarlo.gif" width="560" alt="Monte Carlo impact dispersion"></p>

## How it works

```
config_missio ──► P1-P2: mission (apogee, aiming, ideal Δv)
config_vehicle ─► dissenya_vehicle
                   1. stage 2: Tsiolkovsky ⇄ liquid engine sizing (tanks, pressurant, chamber)
                   2. stage 1: grain burnback (level set) + P4–P5 loop (mass split ⇄ internal ballistics)
                   3. inert mass budget and lengths
                ──► vehicle sheet (fitxa_vehicle.md)
config_vol ─────► simula_vol: point mass in the vertical plane, spherical Earth, ISA/US76, Cd(Mach), 6 phases
                ──► verifica_vol ──► flight report (informe_vol.md)
                ──► nozzle study (3 criteria) · Monte Carlo · design iteration
```

- **Propellant selection**: NASA CEA via [RocketCEA](https://github.com/Applied-Python/rocketcea) for 6 solid and several liquid candidates ([cea/CEA_propergols.py](cea/CEA_propergols.py)).
- **Solid motor** ([P5_solid/](P5_solid)): level-set front propagation (vectorised, ~100× faster than the original double loop), burning area of channel and segment faces, chamber mass balance with Vieille's law, isentropic nozzle with separation check (Summerfield).
- **Liquid motor** ([P5_liquid/](P5_liquid)): closes stage 2 between Tsiolkovsky and component sizing (tanks, He bottle, catalyst bed, chamber, injector).
- **Nozzles** ([P5_tovera/](P5_tovera)): area-ratio sweep with the simulated trajectory for the three criteria (total impulse, Δv, performance / mass), conical and bell contours (throat arc + parabolic approximation of a Rao thrust-optimised nozzle).
- **Flight** ([P6_vol/](P6_vol)): 2D point-mass model over a spherical non-rotating Earth, altitude-dependent thrust, separation events, parachutes, impact points over the real coastline of the Gulf of Cádiz, Monte Carlo.

## Run it

```matlab
>> main_CPC          % 'optimitzat' mode reads config/millor_disseny.mat
```
Results go to `resultats/<date>_<name>/` and `resultats/ultim/`. The latest run is committed in [resultats/ultim/](resultats/ultim) (vehicle sheet, flight report and nozzle sheet are Markdown, in Catalan).

> **Note on the solid-motor validation.** `P5_solid/valida_FINAL.m` compares our motor model with the original *SRM-GrainBurn2D* solver (A. Hernández Rubio, bachelor's thesis), which is not redistributed here. It is optional: the main pipeline does not need it.

## Team

Group GSS-01: **Marc Antich Climent**, Pablo Urioste Alarcón, Martí Esquerda Pujol, Adrià Solà, Ángel Raya.
Code comments and result sheets are in Catalan (the course language). The renders, the interactive web and the poster are generated by a Blender + Python pipeline driven by the same JSON/result files.
