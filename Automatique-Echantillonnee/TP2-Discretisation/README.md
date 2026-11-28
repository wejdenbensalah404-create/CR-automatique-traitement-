# TP2 : Discrétisation d'un signal à temps continu

| | |
|---|---|
| **Étudiante** | Wejden Ben Salah |
| **Filière / Niveau** | Informatique Industrielle et Automatique (IIA), 3ème année |
| **Matière** | Travaux Pratiques d'Automatique Échantillonnée |
| **Établissement** | INSAT, Département Génie Physique et Instrumentation |
| **Année universitaire** | 2026-2027 |

📄 [Version Word du compte rendu](CR_AE_TP2_Wejden_Ben_Salah.docx) · 💻 [Code](code/)

---

## 1. Objectif

Étudier la **discrétisation** d'un signal et d'un système à temps continu par un **bloqueur d'ordre zéro** (B0, *Zero-Order Hold*) :

- observer l'effet de la période d'échantillonnage $T$ sur un signal sinusoïdal ;
- calculer la transformée en $z$ d'un premier ordre $G(s) = \frac{9}{s+9}$ et comparer la discrétisation **avec** et **sans** bloqueur ;
- appliquer la démarche à un système réel : le **moteur à courant continu (MCC)**.

## 2. Manipulation

Le bloqueur d'ordre zéro maintient chaque échantillon constant pendant une période :

$$B_0(s) = \frac{1-e^{-Ts}}{s}$$

La transformée en $z$ d'un système $G(s)$ précédé d'un B0 est :

$$G(z) = (1-z^{-1})\,\mathcal{Z}\left\{\frac{G(s)}{s}\right\}$$

Schémas Simulink utilisés (le script [`construire_modeles_simulink_tp2.m`](code/construire_modeles_simulink_tp2.m) les construit sous MATLAB ; les courbes viennent de [`tp2_discretisation.m`](code/tp2_discretisation.m)) :

![Schéma ZOH sinus](figures/fig0a_schema_zoh_sinus.png)

*Figure 1 : sinus de pulsation 1 rad/s bloqué par un ZOH.*

![Schéma G avec/sans B0](figures/fig0b_schema_G_avec_sans_zoh.png)

*Figure 2 : G(s) attaqué avec et sans bloqueur d'ordre zéro.*

![Schéma MCC](figures/fig0c_schema_MCC.png)

*Figure 3 : schéma bloc du MCC (équations (1) et (2) du fascicule), entrée U via un ZOH.*

## 3. Résultats

### Partie II : effet de la période d'échantillonnage

**Q1-Q2.** Signal $x(t) = \sin(t)$ ($\omega = 1$ rad/s, soit $f = 0.159$ Hz), bloqué avec $T$ = 0.1, 0.5, 1 et 2 s :

![ZOH sinus](figures/fig1_zoh_sinus_variation_T.png)

*Figure 4 : sortie du bloqueur pour différentes périodes d'échantillonnage.*

| $T$ (s) | 0.1 | 0.5 | 1 | 2 |
|---|---|---|---|---|
| Échantillons par période ($2\pi/T$) | 63 | 12.6 | 6.3 | 3.1 |
| Écart max entre sortie bloquée et sinus | 0.10 | 0.49 | 0.96 | 1.67 |

### Partie III : discrétisation de $G(s) = \frac{9}{s+9}$

**Q1.** `G = tf(9,[1 9])` donne $G(s) = \frac{9}{s+9}$.

**Q2.** Pôles et zéros (`pole`, `zero`, `rlocus`) : **un pôle réel $p = -9$, aucun zéro**. Le lieu des racines part de $-9$ et s'étend vers $-\infty$ sur l'axe réel : le pôle de la boucle fermée $K\,G(s)$ vaut $-9(1+K)$.

![rlocus](figures/fig2_rlocus_G.png)

*Figure 5 : lieu des racines de G(s).*

**Q3.** Bloc **Zero-Pole** : Zeros = `[]`, Poles = `[-9]`, Gain = `9`.

![pzmap](figures/fig3_pzmap_G.png)

*Figure 6 : diagramme pôles-zéros de G(s).*

**Q4.** Calcul de $G(z)$ avec B0. On a $\frac{G(s)}{s} = \frac{9}{s(s+9)} = \frac{1}{s} - \frac{1}{s+9}$, donc :

$$G(z) = (1-z^{-1})\left[\frac{z}{z-1} - \frac{z}{z-e^{-9T}}\right] = \frac{1-e^{-9T}}{z-e^{-9T}}$$

Pour $T = 0.1$ s : $e^{-0.9} = 0.4066$, d'où

$$G(z) = \frac{0.5934}{z - 0.4066}$$

Résultat identique à `c2d(G, 0.1, 'zoh')`. Le pôle continu $-9$ devient le pôle discret $z = e^{-9T} = 0.4066$, à l'intérieur du cercle unité.

**Q5.** Le schéma bloc Simulink est donné en figure 2 (Step → ZOH → Transfer Fcn, et Step → Zero-Pole sans bloqueur).

**Q6.** Sans bloqueur, on discrétise par **invariance impulsionnelle** (`c2d(G,T,'impulse')` sous MATLAB) :

$$G_{imp}(z) = T\cdot\mathcal{Z}\{G(s)\} = \frac{9T\,z}{z-e^{-9T}} = \frac{0.9\,z}{z-0.4066}$$

![avec sans B0](figures/fig4_G_avec_sans_bloqueur_T01.png)

*Figure 7 : réponse indicielle continue, avec B0 et sans B0 (T = 0.1 s).*

![avec sans B0 T=0.01](figures/fig5_G_avec_sans_bloqueur_T001.png)

*Figure 8 : même comparaison avec T = 0.01 s.*

| $T$ (s) | 0.2 | 0.1 | 0.05 | 0.01 |
|---|---|---|---|---|
| Gain statique avec B0 | 1.000 | 1.000 | 1.000 | 1.000 |
| Gain statique sans B0 | 2.156 | 1.517 | 1.242 | 1.046 |

### Partie IV : moteur à courant continu

**Q1.** En combinant (1) et (2) avec $C_r = 0$ :

$$\frac{\Omega(s)}{U(s)} = \frac{k_c}{(Ls+R)(Js+f) + k_c k_{em}} = \frac{1.91}{0.0022\,s^2 + 0.1601\,s + 3.656}$$

- gain statique : $K_0 = 1.91/3.656 = 0.5224$ (rad/s)/V, soit $\Omega_\infty = 104.5$ rad/s (≈ 998 tr/min) pour $U = 200$ V ;
- pôles : $s = -36.39 \pm 18.38j$, d'où $\omega_n = 40.77$ rad/s et $\xi = 0.893$ (second ordre peu oscillant).

**Q2.** Transformée en $z$ avec B0 pour $T = 10$ ms (`c2d(Gm, 0.01, 'zoh')`) :

$$G_m(z) = \frac{0.03409\,z + 0.02674}{z^2 - 1.367\,z + 0.483}$$

Pôles discrets : $z = 0.6833 \pm 0.1270j$, de module $0.695 = e^{-36.39\times 0.01}$, donc à l'intérieur du cercle unité : **stable**.

**Q3-Q4.** Réponse à un échelon de 200 V avec et sans bloqueur :

![MCC](figures/fig6_MCC_avec_sans_bloqueur.png)

*Figure 9 : vitesse du MCC, modèle continu, avec B0 et sans B0 (T = 10 ms).*

| | Continu | Avec B0 | Sans B0 |
|---|---|---|---|
| $\Omega_\infty$ (rad/s) | 104.48 | 104.48 | 103.04 |
| Dépassement | 0.2 % | 0.2 % | – |
| Temps de réponse à 5 % | 0.097 s | ≈ 0.10 s | – |

Le courant d'induit atteint **177 A** au démarrage (à vide, $C_r = 0$), car la f.c.é.m. est nulle tant que le moteur ne tourne pas.

![MCC variation T](figures/fig7_MCC_variation_T.png)

*Figure 10 : MCC discrétisé avec B0 pour T = 5, 20 et 50 ms.*

## 4. Interprétation

- **Effet de $T$ sur le signal (partie II)** : plus $T$ est petit, plus le signal en escalier suit le sinus. Pour $T = 2$ s il ne reste que 3 échantillons par période et le signal est très déformé, alors que Shannon ($T < \pi$ s) est encore respecté. Shannon garantit qu'on **peut** reconstruire le signal avec un filtre idéal. Le B0 est un reconstructeur grossier : il introduit un **retard moyen de $T/2$** et des marches d'amplitude jusqu'à $\omega T$. En pratique on prend $T$ bien plus petit que la limite (10 à 20 échantillons par période au minimum).
- **Correspondance des pôles** : la discrétisation transforme chaque pôle $p$ en $z = e^{pT}$. Un pôle stable ($\mathrm{Re}(p) < 0$) donne $|z| < 1$, donc la stabilité est conservée en boucle ouverte.
- **Avec B0** : $G(z)$ donne exactement les valeurs de la sortie continue aux instants $kT$ quand l'entrée est constante entre deux échantillons, ce qui est le cas d'un échelon. Le gain statique est conservé ($G(1) = 1$). C'est le modèle correct d'un système piloté par un calculateur et un CNA.
- **Sans B0** : l'invariance impulsionnelle conserve la réponse **impulsionnelle**, pas la réponse indicielle. Le gain statique devient $\frac{9T}{1-e^{-9T}} \neq 1$ (+52 % pour $T = 0.1$ s), et la sortie démarre dès $t = 0$ (terme direct en $z$). L'écart diminue quand $T \to 0$ (+4.6 % pour $T = 0.01$ s).
- **MCC** : avec $T = 10$ ms (environ 10 points sur le temps de réponse), le modèle discret avec B0 suit fidèlement le modèle continu. Sans B0, l'écart reste faible (1.4 %) parce que $T$ est petit devant la constante de temps du moteur. Quand $T$ augmente (50 ms), les échantillons restent exacts mais on perd l'information sur le transitoire.

## 5. Conclusion

Le bloqueur d'ordre zéro est l'élément qui relie le monde numérique au monde continu. Il rend la discrétisation **exacte aux instants d'échantillonnage** et conserve le gain statique. Sans lui, le modèle discret est faussé, d'autant plus que $T$ est grand. Le choix de la période d'échantillonnage est un compromis : un $T$ petit donne un signal fidèle et un modèle précis mais demande plus de calcul, un $T$ grand déforme le signal et ajoute un retard. Pour le MCC ($\omega_n \approx 41$ rad/s), $T = 10$ ms est un bon choix. Ces résultats préparent le TP3, où l'on verra que ce retard dû à l'échantillonnage peut **déstabiliser** un système bouclé.

## Annexe : programmes Matlab

Tous les programmes sont dans le dossier `code/` et s'exécutent sous MATLAB (ou GNU Octave avec les packages `signal` et `control`). Les fonctions communes `init_tp.m`, `sauver.m` et `stepinfo.m` (version de secours pour Octave) sont dans `outils/` à la racine du dépôt.

### `tp2_discretisation.m`

```matlab
% TP2 Automatique échantillonnée - Discrétisation d'un signal à temps continu
% Wejden Ben Salah - INSAT IIA
clear; close all; clc;
addpath('../../../outils'); init_tp;

%% ===== II. Effet de la période d'échantillonnage (sinus 1 rad/s + ZOH) =====
t  = 0:1e-3:20;  x = sin(t);
Tl = [0.1 0.5 1 2];
h = figure('position', [0 0 900 700]);
for k = 1:numel(Tl)
  T = Tl(k); tk = 0:T:20; xk = sin(tk);
  subplot(2, 2, k); plot(t, x, 'b'); hold on; stairs(tk, xk, 'r'); grid on;
  xlabel('t (s)'); title(sprintf('T = %.1f s', T)); axis([0 20 -1.3 1.3]);
  if k == 1, legend('sin(t)', 'sortie ZOH', 'location', 'southwest'); end
  err(k) = max(abs(interp1(tk, xk, t, 'previous', 'extrap') - x));
end
sauver(h, 'fig1_zoh_sinus_variation_T');
fprintf('Erreur max signal bloqué / sinus : '); fprintf('T=%.1f : %.3f  ', [Tl; err]); fprintf('\n');

%% ===== III. Système G(s) = 9/(s+9) =====
G = tf(9, [1 9])                         % Q1
p = pole(G), z = zero(G)                 % Q2
rlocus(G);                               % commande demandée (affiche le lieu)
Kl = 0:0.01:5; pl = -9 - 9*Kl;           % pôle de la BF de K.G : s = -9(1+K)
h = figure; plot(pl, 0*pl, 'b', 'linewidth', 2); hold on; plot(-9, 0, 'rx', 'markersize', 12, 'linewidth', 2);
plot(-9*(1+[1 2 4]), [0 0 0], 'k^'); text(-18, 0.15, 'K=1'); text(-27, 0.15, 'K=2'); text(-45, 0.15, 'K=4');
grid on; axis([-60 5 -1 1]); xlabel('Axe réel'); ylabel('Axe imaginaire');
legend('lieu des racines', 'pôle de G(s) : -9', 'location', 'northwest');
title('Lieu des racines de G(s) = 9/(s+9)');
sauver(h, 'fig2_rlocus_G');
Gzpk = zpk([], -9, 9)                    % Q3 bloc Zero-Pole : zéros [], pôles -9, gain 9
h = figure; pzmap(G); grid on; title('Pôles et zéros de G(s) (bloc Zero-Pole)');
axis([-10 1 -1 1]); sauver(h, 'fig3_pzmap_G');

T  = 0.1;  a = exp(-9*T);
Gz = c2d(G, T, 'zoh')                    % Q4 : (1-e^{-9T})/(z-e^{-9T})
fprintf('a = e^{-9T} = %.4f ; 1-a = %.4f\n', a, 1-a);

% Q6 : sans bloqueur -> invariance impulsionnelle (c2d 'impulse' de MATLAB = T*Z{G(s)})
Gimp = tf(T*9*[1 0], [1 -a], T)          % = T*9z/(z-a), identique à c2d(G,T,'impulse') sous MATLAB
tc = 0:1e-3:1;  yc = step(G, tc);
[yz, tz] = step(Gz, 1);  [yi, ti] = step(Gimp, 1);
h = figure; plot(tc, yc, 'b'); hold on; stairs(tz, yz, 'r'); stairs(ti, yi, 'g'); grid on;
xlabel('t (s)'); ylabel('s(t)'); ylim([0 1.7]);
legend('continu G(s)', 'avec B0 (zoh)', 'sans B0 (impulse)', 'location', 'east');
title(sprintf('Réponse indicielle avec et sans bloqueur (T = %.2f s)', T));
sauver(h, 'fig4_G_avec_sans_bloqueur_T01');
fprintf('Valeurs finales : continu %.3f, zoh %.3f, impulse %.3f\n', dcgain(G), dcgain(Gz), dcgain(Gimp));
% influence de T sur l'écart sans bloqueur
Ts = [0.2 0.1 0.05 0.01];
for k = 1:numel(Ts)
  ak = exp(-9*Ts(k));
  fprintf('T=%.2f : gain statique zoh = %.3f ; sans B0 = %.3f\n', Ts(k), 1, 9*Ts(k)/(1-ak));
end
T2 = 0.01; Gz2 = c2d(G, T2, 'zoh'); a2 = exp(-9*T2); Gimp2 = tf(T2*9*[1 0], [1 -a2], T2);
[yz2, tz2] = step(Gz2, 1); [yi2, ti2] = step(Gimp2, 1);
h = figure; plot(tc, yc, 'b'); hold on; stairs(tz2, yz2, 'r--'); stairs(ti2, yi2, 'g'); grid on;
xlabel('t (s)'); ylim([0 1.2]); legend('continu', 'avec B0', 'sans B0', 'location', 'southeast');
title('Même comparaison avec T = 0.01 s'); sauver(h, 'fig5_G_avec_sans_bloqueur_T001');

%% ===== IV. Moteur à courant continu =====
L = 0.011; R = 0.8; J = 0.2; f = 1e-2; kem = 1.91; kc = 1.91; U = 200;
Elec = tf(1, [L R]); Meca = tf(1, [J f]);
Gm = feedback(kc * Elec * Meca, kem)     % Q1 : Omega/U (Cr = 0)
pm = pole(Gm), K0 = dcgain(Gm)
[wn, zeta] = damp(Gm)
Tm  = 0.01;
Gmz = c2d(Gm, Tm, 'zoh')                 % Q2
pz  = pole(Gmz)
% sans bloqueur (invariance impulsionnelle, convention MATLAB)
[r, pp, kk] = residue(Gm.num{1}, Gm.den{1});
zp = exp(pp * Tm);
numi = Tm * (r(1) * conv([1 0], [1 -zp(2)]) + r(2) * conv([1 0], [1 -zp(1)]));
Gmi = tf(real(numi), real(poly(zp)), Tm)
tc = 0:1e-4:0.3;  yc = U * step(Gm, tc);
[yz, tz] = step(U * Gmz, 0.3); [yi, ti] = step(U * Gmi, 0.3);
h = figure; plot(tc, yc, 'b'); hold on; stairs(tz, yz, 'r'); stairs(ti, yi, 'g'); grid on;
xlabel('t (s)'); ylabel('\Omega (rad/s)');
legend('continu', 'avec B0 (T=10 ms)', 'sans B0 (T=10 ms)', 'location', 'southeast');
title('MCC : réponse à un échelon U = 200 V'); sauver(h, 'fig6_MCC_avec_sans_bloqueur');
fprintf('Omega final : continu %.2f, zoh %.2f, sans B0 %.2f rad/s\n', U*K0, U*dcgain(Gmz), U*dcgain(Gmi));
S = stepinfo(yc, tc, U*K0, 'SettlingTimeThreshold', 0.05)
% courant d'induit (pic de démarrage)
Gi = feedback(Elec, kc * Meca * kem);    % I/U
ic = U * step(Gi, tc); fprintf('Courant max au démarrage : %.1f A\n', max(ic));
% effet de la période d'échantillonnage sur le MCC
h = figure; plot(tc, yc, 'b', 'linewidth', 2); hold on; Tm_l = [0.005 0.02 0.05]; c = 'rgm';
for k = 1:3
  [yk, tk] = step(U * c2d(Gm, Tm_l(k), 'zoh'), 0.3); stairs(tk, yk, c(k));
end
grid on; xlabel('t (s)'); ylabel('\Omega (rad/s)'); title('MCC discrétisé avec B0 pour différents T');
legend('continu', 'T = 5 ms', 'T = 20 ms', 'T = 50 ms', 'location', 'southeast');
sauver(h, 'fig7_MCC_variation_T');
```

### `construire_modeles_simulink_tp2.m`

```matlab
% Construit les modèles Simulink du TP2 (à lancer sous MATLAB)
T = 0.1;   % période d'échantillonnage (à faire varier : 0.1, 0.5, 1, 2)

%% Modèle 1 : sinus 1 rad/s -> ZOH -> Scope
m = 'TP2_ZOH_sinus'; if bdIsLoaded(m), close_system(m, 0); end
new_system(m); open_system(m);
add_block('simulink/Sources/Sine Wave', [m '/Sine'], 'Frequency', '1', 'Position', [30 80 60 110]);
add_block('simulink/Discrete/Zero-Order Hold', [m '/ZOH'], 'SampleTime', 'T', 'Position', [120 80 155 110]);
add_block('simulink/Signal Routing/Mux', [m '/Mux'], 'Inputs', '2', 'Position', [220 60 225 130]);
add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [270 80 300 110]);
add_line(m, 'Sine/1', 'ZOH/1', 'autorouting', 'on'); add_line(m, 'ZOH/1', 'Mux/1', 'autorouting', 'on');
add_line(m, 'Sine/1', 'Mux/2', 'autorouting', 'on'); add_line(m, 'Mux/1', 'Scope/1', 'autorouting', 'on');
set_param(m, 'StopTime', '20'); save_system(m);

%% Modèle 2 : G(s)=9/(s+9) avec et sans ZOH + bloc Zero-Pole
m = 'TP2_G_avec_sans_ZOH'; if bdIsLoaded(m), close_system(m, 0); end
new_system(m); open_system(m);
add_block('simulink/Sources/Step', [m '/Step'], 'Time', '0', 'Position', [30 100 60 130]);
add_block('simulink/Discrete/Zero-Order Hold', [m '/ZOH'], 'SampleTime', 'T', 'Position', [110 40 145 70]);
add_block('simulink/Continuous/Transfer Fcn', [m '/G avec B0'], 'Numerator', '9', 'Denominator', '[1 9]', 'Position', [190 35 260 75]);
add_block('simulink/Continuous/Zero-Pole', [m '/G (Zero-Pole)'], 'Zeros', '[]', 'Poles', '[-9]', 'Gain', '9', 'Position', [190 150 260 190]);
add_block('simulink/Signal Routing/Mux', [m '/Mux'], 'Inputs', '2', 'Position', [320 60 325 170]);
add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [370 100 400 130]);
add_line(m, 'Step/1', 'ZOH/1', 'autorouting', 'on'); add_line(m, 'ZOH/1', 'G avec B0/1', 'autorouting', 'on');
add_line(m, 'Step/1', 'G (Zero-Pole)/1', 'autorouting', 'on');
add_line(m, 'G avec B0/1', 'Mux/1', 'autorouting', 'on'); add_line(m, 'G (Zero-Pole)/1', 'Mux/2', 'autorouting', 'on');
add_line(m, 'Mux/1', 'Scope/1', 'autorouting', 'on');
set_param(m, 'StopTime', '1'); save_system(m);

%% Modèle 3 : MCC alimenté via ZOH
L = 0.011; R = 0.8; J = 0.2; f = 1e-2; kem = 1.91; kc = 1.91; U = 200; Tm = 0.01;
m = 'TP2_MCC'; if bdIsLoaded(m), close_system(m, 0); end
new_system(m); open_system(m);
add_block('simulink/Sources/Step', [m '/U'], 'Time', '0', 'After', 'U', 'Position', [20 90 50 120]);
add_block('simulink/Discrete/Zero-Order Hold', [m '/ZOH'], 'SampleTime', 'Tm', 'Position', [80 90 115 120]);
add_block('simulink/Math Operations/Sum', [m '/S1'], 'Inputs', '|+-', 'IconShape', 'round', 'Position', [150 95 170 115]);
add_block('simulink/Continuous/Transfer Fcn', [m '/Elec'], 'Numerator', '1', 'Denominator', '[L R]', 'Position', [200 85 270 125]);
add_block('simulink/Math Operations/Gain', [m '/kc'], 'Gain', 'kc', 'Position', [300 90 330 120]);
add_block('simulink/Math Operations/Sum', [m '/S2'], 'Inputs', '+-|', 'IconShape', 'round', 'Position', [360 95 380 115]);
add_block('simulink/Sources/Constant', [m '/Cr'], 'Value', '0', 'Position', [340 30 370 50]);
add_block('simulink/Continuous/Transfer Fcn', [m '/Meca'], 'Numerator', '1', 'Denominator', '[J f]', 'Position', [410 85 480 125]);
add_block('simulink/Math Operations/Gain', [m '/kem'], 'Gain', 'kem', 'Orientation', 'left', 'Position', [300 170 330 200]);
add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [540 90 570 120]);
add_line(m, 'U/1', 'ZOH/1', 'autorouting', 'on'); add_line(m, 'ZOH/1', 'S1/1', 'autorouting', 'on');
add_line(m, 'S1/1', 'Elec/1', 'autorouting', 'on'); add_line(m, 'Elec/1', 'kc/1', 'autorouting', 'on');
add_line(m, 'kc/1', 'S2/1', 'autorouting', 'on'); add_line(m, 'Cr/1', 'S2/2', 'autorouting', 'on');
add_line(m, 'S2/1', 'Meca/1', 'autorouting', 'on'); add_line(m, 'Meca/1', 'Scope/1', 'autorouting', 'on');
add_line(m, 'Meca/1', 'kem/1', 'autorouting', 'on'); add_line(m, 'kem/1', 'S1/2', 'autorouting', 'on');
set_param(m, 'StopTime', '0.3'); save_system(m);
% Q4 (sans bloqueur) : supprimer le bloc ZOH et relier U directement à S1.
```
