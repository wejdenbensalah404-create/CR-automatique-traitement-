# TP4 : Asservissement des systèmes continus par régulateur PID

| | |
|---|---|
| **Étudiante** | Wejden Ben Salah |
| **Filière / Niveau** | Informatique Industrielle et Automatique (IIA), 3ème année |
| **Matière** | Travaux Pratiques d'Automatique Échantillonnée |
| **Établissement** | INSAT, Département Génie Physique et Instrumentation |
| **Année universitaire** | 2026-2027 |

📄 [Version Word du compte rendu](CR_AE_TP4_Wejden_Ben_Salah.docx) · 💻 [Code](code/)

---

## 1. Objectif

Réguler deux systèmes continus avec un **régulateur PID** :

$$C(s) = K_p + \frac{K_i}{s} + \frac{K_d\,s}{1+s/N}$$

(forme parallèle du bloc *PID Controller* de Simulink, avec un filtre de dérivée $N = 100$), puis :

- étudier l'effet de chaque gain $K_p$, $K_i$, $K_d$ sur la **stabilité**, la **rapidité** et la **précision** ;
- mesurer l'erreur statique, le temps de réponse et le dépassement **avant et après** régulation (`stepinfo`).

Les deux systèmes sont la hauteur d'eau d'un **réservoir** (consigne 2 m) et la vitesse d'un **MCC** (consigne 10 rad/s).

## 2. Manipulation

![Schéma réservoir PID](figures/fig0a_schema_reservoir_PID.png)

*Figure 1 : asservissement de la hauteur d'eau par PID (fascicule, figure 4.2).*

![Schéma MCC PID](figures/fig0b_schema_MCC_PID.png)

*Figure 2 : asservissement de la vitesse du MCC par PID (fascicule, figure 4.3).*

- « **Sans régulateur** » est pris au sens de la **boucle fermée à retour unitaire sans correcteur** ($C = 1$). La boucle ouverte est aussi donnée pour référence.
- Les indicateurs sont : erreur statique $\varepsilon_\infty$, **temps de réponse à 5 %** $t_{r5\%}$ (`stepinfo(..., 'SettlingTimeThreshold', 0.05)`) et dépassement $D\%$.
- Scripts : [`tp4_pid.m`](code/tp4_pid.m) (simulation et mesures) et [`construire_modeles_simulink_tp4.m`](code/construire_modeles_simulink_tp4.m) (modèles Simulink avec le bloc *PID Controller*).

## 3. Résultats

### Partie III : réservoir d'eau $G(s) = \frac{12.5}{50s+1}$, consigne 2 m

**Q1. Sans régulateur.**

![sans PID](figures/fig1_reservoir_sans_PID.png)

*Figure 3 : réservoir en boucle ouverte et en boucle fermée sans PID.*

En boucle ouverte, un débit de 2 donne $H = 2 \times 12.5 = 25$ m : aucun contrôle de la hauteur. En boucle fermée ($C = 1$) :

$$F(s) = \frac{12.5}{50s + 13.5} = \frac{0.926}{1 + 3.70\,s}, \quad H_\infty = 1.852\ \text{m}, \quad t_{r5\%} = 3 \times 3.70 = 11.1\ \text{s}$$

**Q2-Q3. Effet de chaque gain.**

![Kp](figures/fig2_reservoir_effet_Kp.png)

*Figure 4 : action proportionnelle seule.*

![Ki](figures/fig3_reservoir_effet_Ki.png)

*Figure 5 : action intégrale (Kp = 1).*

![Kd](figures/fig4_reservoir_effet_Kd.png)

*Figure 6 : action dérivée (Kp = 1, Ki = 0.5).*

| $K_p$ | $K_i$ | $K_d$ | $H_\infty$ (m) | $\varepsilon_\infty$ (m) | $t_{r5\%}$ (s) | $D$ (%) |
|---|---|---|---|---|---|---|
| 1 | 0 | 0 | 1.852 | 0.148 | 11.1 | 0 |
| 5 | 0 | 0 | 1.969 | 0.031 | 2.36 | 0 |
| 20 | 0 | 0 | 1.992 | 0.008 | 0.60 | 0 |
| 1 | 0.02 | 0 | 2.000 | 0 | 12.0 | 0 |
| 1 | 0.1 | 0 | 2.000 | 0 | 26.2 | 13.2 |
| 1 | 0.5 | 0 | 2.000 | 0 | 20.4 | 36.2 |
| 1 | 2 | 0 | 2.000 | 0 | 22.3 | 57.9 |
| 1 | 0.5 | 2 | 2.000 | 0 | 25.0 | 28.0 |
| 1 | 0.5 | 10 | 2.000 | 0 | 37.4 | 15.5 |

**Réglage retenu.** On choisit un PI dont le zéro compense le pôle du réservoir : $K_i/K_p = 1/50$. Alors

$$C(s)G(s) = K_p\frac{s + 0.02}{s}\cdot\frac{0.25}{s+0.02} = \frac{0.25K_p}{s} \;\Rightarrow\; F(s) = \frac{1}{1 + \frac{4}{K_p}s}$$

Avec $K_p = 4$, $K_i = 0.08$ : $F(s) = \frac{1}{s+1}$ ($\tau = 1$ s), sans dépassement et sans erreur.

**Q4. Avant / après régulation.**

![avant après](figures/fig5_reservoir_avant_apres.png)

*Figure 7 : réservoir sans PID et avec le PI retenu.*

| | Erreur statique | Temps de réponse 5 % | Dépassement |
|---|---|---|---|
| Sans PID (BF, $C = 1$) | 0.148 m (7.4 %) | 11.1 s | 0 % |
| PI $K_p = 4$, $K_i = 0.08$ | **0** | **3.0 s** | **0 %** |

### Partie IV : vitesse du MCC, consigne 10 rad/s

Avec les paramètres du tableau 4.1 ($L = 0.011$ mH) :

$$G_m(s) = \frac{\Omega(s)}{U(s)} = \frac{k_c}{(Ls+R)(Js+f) + k_c k_{em}}, \qquad K_0 = 0.5224$$

Pôles : $-22.86$ (mécanique, **dominant**, $\tau = 43.7$ ms) et $-72\,700$ (électrique, négligeable). Le MCC se comporte pratiquement comme un premier ordre $\frac{0.5224}{1 + 0.0437\,s}$.

> Le tableau 4.1 donne $L = 0.011$ mH alors que le TP2 donne $L = 0.011$ H. La valeur du TP4 a été utilisée. Avec 0.011 H, les pôles deviennent $-36.4 \pm 18.4j$ (voir TP2), mais le gain statique (0.5224) et les conclusions sur le PID restent les mêmes.

**Q5. Sans régulateur.**

![MCC sans PID](figures/fig6_MCC_sans_PID.png)

*Figure 8 : MCC en boucle ouverte (U = 10 V) et en boucle fermée sans PID.*

**Q6-Q7. Effet de chaque gain.**

![MCC Kp](figures/fig7_MCC_effet_Kp.png)

*Figure 9 : action proportionnelle seule.*

![MCC Ki](figures/fig8_MCC_effet_Ki.png)

*Figure 10 : action intégrale (Kp = 1).*

![MCC Kd](figures/fig9_MCC_effet_Kd.png)

*Figure 11 : action dérivée (Kp = 1, Ki = 200).*

| $K_p$ | $K_i$ | $K_d$ | $\Omega_\infty$ (rad/s) | $\varepsilon_\infty$ | $t_{r5\%}$ (s) | $D$ (%) |
|---|---|---|---|---|---|---|
| BO, U = 10 V | – | – | 5.224 | 4.776 | 0.131 | 0 |
| 1 | 0 | 0 | 3.431 | 6.569 | 0.086 | 0 |
| 5 | 0 | 0 | 7.232 | 2.768 | 0.036 | 0 |
| 20 | 0 | 0 | 9.127 | 0.873 | 0.011 | 0 |
| 1 | 10 | 0 | 10.000 | 0 | 0.684 | 0 |
| 1 | 50 | 0 | 10.000 | 0 | 0.095 | 5.0 |
| 1 | 200 | 0 | 10.000 | 0 | 0.156 | 31.3 |
| 1 | 200 | 0.02 | 10.000 | 0 | 0.169 | 24.7 |
| 1 | 200 | 0.1 | 10.000 | 0 | 0.213 | 15.3 |

**Réglage retenu.** Même méthode : $K_i/K_p = 22.86$ pour compenser le pôle dominant. Avec $K_p = 1$, $K_i = 22.86$ :

$$F(s) \approx \frac{1}{1 + \frac{s}{11.94}}, \quad \tau = 84\ \text{ms}$$

**Q8. Avant / après régulation.**

![MCC avant après](figures/fig10_MCC_avant_apres.png)

*Figure 12 : MCC sans PID et avec le PI retenu.*

| | Erreur statique | Temps de réponse 5 % | Dépassement |
|---|---|---|---|
| Sans PID (BF, $C = 1$) | 6.57 rad/s (66 %) | 0.086 s | 0 % |
| PI $K_p = 1$, $K_i = 22.86$ | **0** | **0.25 s** | **0 %** |

En régime permanent, le régulateur doit fournir $U = \Omega/K_0 = 10/0.5224 = 19.1$ V. **Avec une alimentation limitée à 10 V, la consigne de 10 rad/s est inatteignable** (10 V ne donnent que 5.22 rad/s). En pratique il faut une alimentation d'au moins 19.1 V, ou une consigne ≤ 5.2 rad/s.

## 4. Interprétation

**Effet de chaque action** (constaté sur les deux systèmes) :

| Action | Stabilité | Rapidité | Précision |
|---|---|---|---|
| $K_p$ ↑ | conservée ici (1er ordre), se dégrade sur un système d'ordre élevé ou échantillonné | ↑ (le pôle BF $-(1+K_pK_0)/\tau$ s'éloigne) | erreur ↓ mais **jamais nulle** : $\frac{E}{1+K_pK_0}$ |
| $K_i$ ↑ | ↓ (dépassement et oscillations augmentent) | ↑ jusqu'à un optimum, puis ↓ (oscillations longues) | **erreur statique annulée** (intégrateur : classe 1) |
| $K_d$ ↑ | ↑ (amortit, dépassement ↓) | ↓ ici (ralentit la réponse) | aucun effet en régime permanent |

- **$K_p$** accélère et réduit l'erreur, mais il faudrait un gain infini pour l'annuler. Un grand $K_p$ demande aussi une commande très forte au démarrage (saturation des actionneurs).
- **$K_i$** est la seule action qui donne une **erreur statique nulle** : tant qu'il reste une erreur, l'intégrale continue d'augmenter la commande. Mais il ajoute un pôle en 0, ce qui rend le système du 2nd ordre et peut le faire osciller ($D$ = 58 % pour $K_i = 2$ sur le réservoir).
- **$K_d$** anticipe l'évolution de l'erreur et amortit les oscillations dues à $K_i$ (36 % → 15.5 % sur le réservoir). Il ne sert presque à rien sur un procédé du 1er ordre et amplifie le bruit de mesure, d'où le filtre $N$.
- La **compensation pôle-zéro** ($K_i/K_p = 1/\tau$) donne un PI simple : la boucle fermée devient un premier ordre de gain 1, sans dépassement, dont la rapidité se règle avec $K_p$ seul.

## 5. Conclusion

Sans régulateur, les deux systèmes ont une erreur statique importante (7.4 % pour le réservoir, 66 % pour le MCC). L'action **intégrale** annule cette erreur, l'action **proportionnelle** règle la rapidité, et l'action **dérivée** réduit le dépassement. Pour ces procédés du premier ordre, un **PI** réglé par compensation du pôle dominant suffit. Le réservoir atteint exactement 2 m en 3 s sans dépassement (au lieu de 1.85 m en 11 s). Le MCC atteint exactement 10 rad/s en 0.25 s sans dépassement. Le réglage d'un correcteur doit aussi tenir compte des **limites de l'actionneur** : ici, la vitesse de 10 rad/s demande 19.1 V au moteur. Ce PI continu pourra ensuite être discrétisé (bloqueur + correcteur numérique), en tenant compte des limites de stabilité vues au TP3.

## Annexe : programmes Matlab

Tous les programmes sont dans le dossier `code/` et s'exécutent sous MATLAB (ou GNU Octave avec les packages `signal` et `control`). Les fonctions communes `init_tp.m`, `sauver.m` et `stepinfo.m` (version de secours pour Octave) sont dans `outils/` à la racine du dépôt.

### `tp4_pid.m`

```matlab
% TP4 Automatique - Asservissement des systèmes continus par régulateur PID
% Wejden Ben Salah - INSAT IIA
clear; close all; clc;
addpath('../../../outils'); init_tp;

%% ===== III. Réservoir =====
G = tf(12.5, [50 1]); E = 2; t = 0:0.01:80;
% sans régulateur : boucle ouverte et boucle fermée à retour unitaire
afficher('Reservoir BO (Qe=2)', mesures(G, t, E));
S0 = mesures(feedback(G, 1), t, E); afficher('Reservoir BF sans PID', S0);
h = figure; plot(t, E * step(G, t), 'g', t, E * step(feedback(G, 1), t), 'b', t, E + 0*t, 'k--'); grid on;
xlabel('t (s)'); ylabel('H (m)'); legend('boucle ouverte', 'boucle fermée sans PID', 'consigne 2 m', 'location', 'east');
title('Réservoir sans régulateur'); sauver(h, 'fig1_reservoir_sans_PID');

trace_famille(G, [1 0 0; 5 0 0; 20 0 0], 0:0.01:20, E, 'Réservoir : effet de K_p (action P seule)', ...
  {'K_p=1', 'K_p=5', 'K_p=20'}, 'fig2_reservoir_effet_Kp', [0 2.3]);
trace_famille(G, [1 0.02 0; 1 0.1 0; 1 0.5 0; 1 2 0], 0:0.01:80, E, 'Réservoir : effet de K_i (K_p = 1)', ...
  {'K_i=0.02', 'K_i=0.1', 'K_i=0.5', 'K_i=2'}, 'fig3_reservoir_effet_Ki', [0 3.2]);
trace_famille(G, [1 0.5 0; 1 0.5 2; 1 0.5 10], 0:0.01:80, E, 'Réservoir : effet de K_d (K_p=1, K_i=0.5)', ...
  {'K_d=0', 'K_d=2', 'K_d=10'}, 'fig4_reservoir_effet_Kd', [0 3.2]);
L = {[1 0 0], [5 0 0], [20 0 0], [1 0.02 0], [1 0.1 0], [1 0.5 0], [1 2 0], [1 0.5 2], [1 0.5 10], [4 0.08 0]};
for k = 1:numel(L)
  p = L{k}; afficher(sprintf('Res Kp=%g Ki=%g Kd=%g', p), mesures(feedback(pidtf(p(1), p(2), p(3)) * G, 1), 0:0.005:150, E));
end
% réglage retenu : PI avec compensation du pôle (Ki/Kp = 1/50)
Kp = 4; Ki = Kp/50; Cr = pidtf(Kp, Ki, 0);
Fr = feedback(Cr * G, 1); Fr = minreal(Fr)
h = figure; plot(t, E * step(feedback(G, 1), t), 'b', t, E * step(Fr, t), 'r', t, E + 0*t, 'k--'); grid on;
xlim([0 30]); xlabel('t (s)'); ylabel('H (m)'); legend('sans PID (BF, C=1)', 'PI : K_p=4, K_i=0.08', 'consigne', 'location', 'southeast');
title('Réservoir : avant / après régulateur'); sauver(h, 'fig5_reservoir_avant_apres');
u = lsim(feedback(Cr, G), E * ones(size(t)), t); fprintf('Débit de commande initial : %.2f, max %.2f\n', u(1), max(u));

%% ===== IV. MCC =====
L_ = 0.011e-3; R = 0.8; J = 0.2; f = 1e-2; kem = 1.91; kc = 1.91; E = 10;
Gm = minreal(feedback(kc * tf(1, [L_ R]) * tf(1, [J f]), kem));
p = pole(Gm), K0 = dcgain(Gm)
pd = max(real(p)); fprintf('Pole dominant %.3f -> tau = %.4f s\n', pd, -1/pd);
t = 0:1e-4:1;
afficher('MCC BO (U=10 V)', mesures(Gm, t, E));
afficher('MCC BF sans PID', mesures(feedback(Gm, 1), t, E));
h = figure; plot(t, E * step(Gm, t), 'g', t, E * step(feedback(Gm, 1), t), 'b', t, E + 0*t, 'k--'); grid on;
xlim([0 0.4]); ylim([0 11]); xlabel('t (s)'); ylabel('\Omega (rad/s)');
legend('boucle ouverte U = 10 V', 'boucle fermée sans PID', 'consigne 10 rad/s', 'location', 'east');
title('MCC sans régulateur'); sauver(h, 'fig6_MCC_sans_PID');
tm = 0:1e-4:0.6;
trace_famille(Gm, [1 0 0; 5 0 0; 20 0 0], tm, E, 'MCC : effet de K_p (action P seule)', {'K_p=1', 'K_p=5', 'K_p=20'}, 'fig7_MCC_effet_Kp', [0 11.5]);
trace_famille(Gm, [1 10 0; 1 50 0; 1 200 0], tm, E, 'MCC : effet de K_i (K_p = 1)', {'K_i=10', 'K_i=50', 'K_i=200'}, 'fig8_MCC_effet_Ki', [0 16]);
trace_famille(Gm, [1 200 0; 1 200 0.02; 1 200 0.1], tm, E, 'MCC : effet de K_d (K_p=1, K_i=200)', {'K_d=0', 'K_d=0.02', 'K_d=0.1'}, 'fig9_MCC_effet_Kd', [0 16]);
L = {[1 0 0], [5 0 0], [20 0 0], [1 10 0], [1 50 0], [1 200 0], [1 200 0.02], [1 200 0.1]};
for k = 1:numel(L)
  q = L{k}; afficher(sprintf('MCC Kp=%g Ki=%g Kd=%g', q), mesures(feedback(pidtf(q(1), q(2), q(3)) * Gm, 1), 0:1e-4:3, E));
end
Kp = 1; Ki = -pd * Kp; fprintf('PI retenu MCC : Kp=%g, Ki=%.2f\n', Kp, Ki);
Fm = feedback(pidtf(Kp, Ki, 0) * Gm, 1); Sm = mesures(Fm, t, E); afficher('MCC PI retenu', Sm);
h = figure; plot(t, E * step(feedback(Gm, 1), t), 'b', t, E * step(Fm, t), 'r', t, E + 0*t, 'k--'); grid on;
xlim([0 0.5]); ylim([0 11]); xlabel('t (s)'); ylabel('\Omega (rad/s)');
legend('sans PID (BF, C=1)', sprintf('PI : K_p=%g, K_i=%.1f', Kp, Ki), 'consigne', 'location', 'southeast');
title('MCC : avant / après régulateur'); sauver(h, 'fig10_MCC_avant_apres');
um = lsim(feedback(pidtf(Kp, Ki, 0), Gm), E * ones(size(t)), t); fprintf('Tension max demandée : %.2f V\n', max(um));
```

### `afficher.m`

```matlab
function afficher(nom, S)
  fprintf('%-28s y(inf)=%7.3f  err=%7.3f  tr5%%=%7.3f s  D=%6.2f %%\n', nom, S.yinf, S.err, S.SettlingTime, S.Overshoot);
end
```

### `mesures.m`

```matlab
function S = mesures(F, t, E)
  y = step(F, t) * E; S = stepinfo(y, t, E * dcgain(F), 'SettlingTimeThreshold', 0.05);
  S.yinf = E * dcgain(F); S.err = E - S.yinf;
end
```

### `pidtf.m`

```matlab
function C = pidtf(Kp, Ki, Kd, N)
% PID parallèle : C(s) = Kp + Ki/s + Kd*s/(1+s/N)  (même forme que le bloc PID Controller de Simulink)
  if nargin < 4, N = 100; end
  C = tf(Kp, 1);
  if Ki ~= 0, C = C + tf(Ki, [1 0]); end
  if Kd ~= 0, C = C + tf([Kd 0], [1/N 1]); end
end
```

### `trace_famille.m`

```matlab
function trace_famille(G, liste, t, E, ttl, leg, nom, yl)
  h = figure; hold on; c = lines(size(liste, 1));
  for k = 1:size(liste, 1)
    p = liste(k, :); F = feedback(pidtf(p(1), p(2), p(3)) * G, 1);
    plot(t, E * step(F, t), 'color', c(k, :));
  end
  plot(t, E + 0*t, 'k--'); grid on; xlabel('t (s)'); title(ttl); ylim(yl);
  legend([leg, {'consigne'}], 'location', 'southeast'); sauver(h, nom);
end
```

### `construire_modeles_simulink_tp4.m`

```matlab
% Construit les modèles Simulink du TP4 avec le bloc PID Controller (à lancer sous MATLAB)
%% Réservoir
Kp = 4; Ki = 0.08; Kd = 0;
m = 'TP4_reservoir_PID'; if bdIsLoaded(m), close_system(m, 0); end
new_system(m); open_system(m);
add_block('simulink/Sources/Step', [m '/Consigne'], 'Time', '0', 'After', '2', 'Position', [20 90 50 120]);
add_block('simulink/Math Operations/Sum', [m '/Sum'], 'Inputs', '|+-', 'IconShape', 'round', 'Position', [90 95 110 115]);
add_block('simulink/Continuous/PID Controller', [m '/PID'], 'P', 'Kp', 'I', 'Ki', 'D', 'Kd', 'N', '100', 'Position', [140 85 200 125]);
add_block('simulink/Continuous/Transfer Fcn', [m '/Reservoir'], 'Numerator', '12.5', 'Denominator', '[50 1]', 'Position', [240 85 310 125]);
add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [370 90 400 120]);
add_block('simulink/Sinks/To Workspace', [m '/H'], 'VariableName', 'H', 'SaveFormat', 'Timeseries', 'Position', [370 150 420 170]);
add_line(m, 'Consigne/1', 'Sum/1', 'autorouting', 'on'); add_line(m, 'Sum/1', 'PID/1', 'autorouting', 'on');
add_line(m, 'PID/1', 'Reservoir/1', 'autorouting', 'on'); add_line(m, 'Reservoir/1', 'Scope/1', 'autorouting', 'on');
add_line(m, 'Reservoir/1', 'H/1', 'autorouting', 'on'); add_line(m, 'Reservoir/1', 'Sum/2', 'autorouting', 'on');
set_param(m, 'StopTime', '60'); save_system(m);
out = sim(m); S = stepinfo(out.H.Data, out.H.Time, 'SettlingTimeThreshold', 0.05)

%% MCC (L = 0.011 mH comme dans le tableau 4.1)
L = 0.011e-3; R = 0.8; J = 0.2; f = 1e-2; kem = 1.91; kc = 1.91;
Kp = 1; Ki = 22.86; Kd = 0;
m = 'TP4_MCC_PID'; if bdIsLoaded(m), close_system(m, 0); end
new_system(m); open_system(m);
add_block('simulink/Sources/Step', [m '/Consigne'], 'Time', '0', 'After', '10', 'Position', [20 90 50 120]);
add_block('simulink/Math Operations/Sum', [m '/S0'], 'Inputs', '|+-', 'IconShape', 'round', 'Position', [80 95 100 115]);
add_block('simulink/Continuous/PID Controller', [m '/PID'], 'P', 'Kp', 'I', 'Ki', 'D', 'Kd', 'N', '100', 'Position', [125 85 185 125]);
add_block('simulink/Math Operations/Sum', [m '/S1'], 'Inputs', '|+-', 'IconShape', 'round', 'Position', [215 95 235 115]);
add_block('simulink/Continuous/Transfer Fcn', [m '/Elec'], 'Numerator', '1', 'Denominator', '[L R]', 'Position', [260 85 320 125]);
add_block('simulink/Math Operations/Gain', [m '/kc'], 'Gain', 'kc', 'Position', [345 90 375 120]);
add_block('simulink/Math Operations/Sum', [m '/S2'], 'Inputs', '+-|', 'IconShape', 'round', 'Position', [400 95 420 115]);
add_block('simulink/Sources/Constant', [m '/Cr'], 'Value', '0', 'Position', [380 30 410 50]);
add_block('simulink/Continuous/Transfer Fcn', [m '/Meca'], 'Numerator', '1', 'Denominator', '[J f]', 'Position', [445 85 505 125]);
add_block('simulink/Math Operations/Gain', [m '/kem'], 'Gain', 'kem', 'Orientation', 'left', 'Position', [345 170 375 200]);
add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [570 90 600 120]);
add_block('simulink/Sinks/To Workspace', [m '/W'], 'VariableName', 'W', 'SaveFormat', 'Timeseries', 'Position', [570 150 620 170]);
c = {'Consigne/1','S0/1'; 'S0/1','PID/1'; 'PID/1','S1/1'; 'S1/1','Elec/1'; 'Elec/1','kc/1'; 'kc/1','S2/1'; 'Cr/1','S2/2';
     'S2/1','Meca/1'; 'Meca/1','Scope/1'; 'Meca/1','W/1'; 'Meca/1','kem/1'; 'kem/1','S1/2'; 'Meca/1','S0/2'};
for i = 1:size(c, 1), add_line(m, c{i,1}, c{i,2}, 'autorouting', 'on'); end
set_param(m, 'StopTime', '1'); save_system(m);
out = sim(m); S = stepinfo(out.W.Data, out.W.Time, 'SettlingTimeThreshold', 0.05)
% Sans régulateur : mettre Kp = 1, Ki = 0, Kd = 0 et relancer sim(m).
```
