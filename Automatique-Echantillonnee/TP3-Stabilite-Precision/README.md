# TP3 : Stabilité et précision d'un système échantillonné asservi

| | |
|---|---|
| **Étudiante** | Wejden Ben Salah |
| **Filière / Niveau** | Informatique Industrielle et Automatique (IIA), 3ème année |
| **Matière** | Travaux Pratiques d'Automatique Échantillonnée |
| **Établissement** | INSAT, Département Génie Physique et Instrumentation |
| **Année universitaire** | 2026-2027 |

📄 [Version Word du compte rendu](CR_AE_TP3_Wejden_Ben_Salah.docx) · 💻 [Code](code/)

---

## 1. Objectif

Étudier la **stabilité** et la **précision** d'un système asservi par un **correcteur numérique proportionnel** $C = K$ suivi d'un bloqueur d'ordre zéro, et montrer l'influence du gain $K$ et de la période d'échantillonnage $T$. Deux systèmes sont étudiés : $G_1(s) = \frac{1}{s+1}$ puis un réservoir d'eau $G_1(s) = \frac{12.5}{50s+1}$.

## 2. Manipulation

![Schéma G1](figures/fig0a_schema_systeme.png)

*Figure 1 : schéma bloc du système échantillonné (fascicule, figure 3.1).*

![Schéma réservoir](figures/fig0b_schema_reservoir.png)

*Figure 2 : schéma bloc du réservoir (fascicule, figure 3.2).*

**Méthode générale.** Pour un premier ordre $G_1(s) = \frac{G_0}{\tau s+1}$ précédé d'un B0 :

$$G_1(z) = (1-z^{-1})\,\mathcal{Z}\left\{\frac{G_0}{s(\tau s+1)}\right\} = \frac{G_0(1-a)}{z-a}, \qquad a = e^{-T/\tau}$$

Avec le correcteur $K$ et le retour unitaire :

$$F(z) = \frac{K\,G_1(z)}{1+K\,G_1(z)} = \frac{K G_0(1-a)}{z - a + K G_0 (1-a)}$$

Le système bouclé est du **1er ordre**, **sans zéro**, avec un pôle unique $z_p = a - K G_0(1-a)$. Il est stable si et seulement si $|z_p| < 1$, ce qui donne :

$$0 < K < K_{lim} = \frac{1+a}{G_0(1-a)}$$

En régime permanent ($z \to 1$) pour une consigne en échelon d'amplitude $E$ :

$$S(\infty) = E\,\frac{K G_0}{1+K G_0}, \qquad \varepsilon_\infty = \frac{E}{1+K G_0}$$

Simulations : [`tp3_stabilite.m`](code/tp3_stabilite.m) (commandes `tf`, `c2d`, `feedback`, `rlocus`, `step`). Les modèles Simulink sont construits par [`construire_modeles_simulink_tp3.m`](code/construire_modeles_simulink_tp3.m).

## 3. Résultats

### Partie II : $G_1(s) = \frac{1}{s+1}$ ($G_0 = 1$, $\tau = 1$ s), avec $T = 1$ s

**Q3. Calcul de $G(z)$ en boucle fermée.** $a = e^{-1} = 0.3679$, $1-a = 0.6321$ :

$$G_1(z) = \frac{0.6321}{z-0.3679}, \qquad F(z) = \frac{0.6321\,K}{z - 0.3679 + 0.6321\,K}$$

**Q4. Vérification Matlab** pour $K = 1$ : `feedback(1*c2d(tf(1,[1 1]),1,'zoh'),1)` donne $\frac{0.6321}{z+0.2642}$, identique au calcul ($-0.3679 + 0.6321 = 0.2642$).

**Q5. Ordre, pôles, zéros, stabilité.** Système d'**ordre 1**, **aucun zéro**, pôle $z_p = 0.3679 - 0.6321K$. Le lieu des racines part de $z = 0.3679$ ($K = 0$), se déplace vers la gauche sur l'axe réel et **sort du cercle unité en $z = -1$**.

![lieu z](figures/fig1_lieu_racines_z_G1.png)

*Figure 3 : lieu des racines dans le plan z.*

**Q6-Q7. Réponses pour différents $K$ et valeur limite.**

$$K_{lim} = \frac{1+e^{-1}}{1-e^{-1}} = 2.164$$

![réponses K](figures/fig2_reponses_G1_differents_K.png)

*Figure 4 : réponse indicielle en boucle fermée pour K = 0.5, 1, 2, 2.164 et 2.5.*

| $K$ | Pôle $z_p$ | Module du pôle | Comportement | $S(\infty)$ | $\varepsilon_\infty$ |
|---|---|---|---|---|---|
| 0.5 | 0.052 | 0.052 | stable, apériodique | 0.333 | 0.667 |
| 1 | −0.264 | 0.264 | stable, alternance amortie | 0.500 | 0.500 |
| 2 | −0.896 | 0.896 | stable, très oscillant | 0.667 | 0.333 |
| 2.164 | −1.000 | 1.000 | **limite** : oscillations entretenues | – | – |
| 2.5 | −1.212 | 1.212 | **instable** (divergence) | – | – |

Influence de $T$ sur la limite de stabilité ($K_{lim} = \coth(T/2)$) :

| $T$ (s) | 0.1 | 0.5 | 1 | 2 |
|---|---|---|---|---|
| $K_{lim}$ | 20.02 | 4.08 | 2.16 | 1.31 |

![continu](figures/fig3_boucle_continue_G1.png)

*Figure 5 : la même boucle sans échantillonnage reste stable pour tout K > 0.*

### Partie III : réservoir d'eau $G_1(s) = \frac{12.5}{50s+1}$, consigne 2 m

**Q1. $G(z)$ en boucle fermée** ($G_0 = 12.5$, $\tau = 50$ s, $a = e^{-T/50}$) :

$$F(z) = \frac{12.5K\,(1-e^{-T/50})}{z - e^{-T/50} + 12.5K\,(1-e^{-T/50})}$$

**Q2. Vérification Matlab** ($T = 1$ s, $K = 0.5$) : `c2d` donne $G_1(z) = \frac{0.2475}{z-0.9802}$ et `feedback` donne $F(z) = \frac{0.1238}{z-0.8564}$, conforme au calcul ($12.5 \times 0.5 \times 0.0198 = 0.1238$ ; $0.9802 - 0.1238 = 0.8564$).

**Q3. Effet de la période d'échantillonnage** ($K = 0.5$) :

![variation T](figures/fig4_reservoir_variation_T.png)

*Figure 6 : réponse du réservoir pour T = 1, 5, 10 et 20 s (K = 0.5).*

| $T$ (s) | 1 | 5 | 10 | 20 |
|---|---|---|---|---|
| $a = e^{-T/50}$ | 0.980 | 0.905 | 0.819 | 0.670 |
| $K_{lim}$ | 8.00 | 1.60 | 0.80 | 0.41 |
| Comportement avec $K = 0.5$ | ≈ continu | marches visibles | dépassement | **instable** |

**Q4. Valeur de $K$ pour remplir 2 m.** Avec un correcteur proportionnel, $H(\infty) = 2\,\frac{12.5K}{1+12.5K}$ est **toujours inférieur à 2 m** : on ne peut pas atteindre exactement 2 m. On choisit $K$ selon la précision voulue :

| $K$ | $H(\infty)$ | Erreur |
|---|---|---|
| 0.5 | 1.724 m | 0.276 m (13.8 %) |
| 1.52 | 1.900 m | 0.100 m (5 %) |
| 3.92 | 1.960 m | 0.040 m (2 %) |

Avec $T = 1$ s, **$K \approx 3.92$** donne 1.96 m (erreur 2 %) tout en restant stable ($< K_{lim} = 8$).

![choix K](figures/fig5_reservoir_choix_K.png)

*Figure 7 : hauteur atteinte selon K (T = 1 s).*

**Q5. Pôles, zéros, stabilité.** Ordre 1, aucun zéro, pôle $z_p = 0.9802 - 0.2475K$ (pour $T = 1$ s). Il sort du cercle unité pour $K > K_{lim} = 8.00$.

![lieu réservoir](figures/fig6_lieu_racines_reservoir.png)

*Figure 8 : lieu des racines du réservoir (T = 1 s).*

![instable](figures/fig7_reservoir_instable.png)

*Figure 9 : K = 8.5 > K_lim : la hauteur diverge en oscillant.*

**Q6. Erreur statique.** Le système est de **classe 0** (pas d'intégrateur, ni dans $G_1$ ni dans $C$) :

$$\varepsilon_\infty = \frac{2}{1 + 12.5K} \quad \text{(m)}$$

Elle est non nulle et diminue quand $K$ augmente (0.276 m pour $K = 0.5$ ; 0.04 m pour $K = 3.92$).

## 4. Interprétation

- **L'échantillonnage déstabilise.** En continu, un premier ordre bouclé par un gain $K$ est stable pour tout $K > 0$ (figure 5). Une fois échantillonné, il devient instable au-delà de $K_{lim}$. Le bloqueur introduit un **retard moyen de $T/2$**, et ce retard réduit la marge de stabilité.
- **Rôle de $T$** : $K_{lim}$ diminue quand $T$ augmente (de 20 pour $T = 0.1$ s à 1.3 pour $T = 2$ s). Pour le réservoir, $K = 0.5$ est stable avec $T = 1$ s mais instable avec $T = 20$ s. Il faut choisir $T$ petit devant la constante de temps du système ($T \ll \tau$).
- **Allure des réponses** : un pôle réel **négatif** dans le plan $z$ ($-1 < z_p < 0$) donne une réponse qui **alterne** d'un échantillon à l'autre, un comportement qui n'existe pas en continu pour un premier ordre. En $z_p = -1$ on obtient une oscillation entretenue de période $2T$.
- **Dilemme stabilité / précision** : augmenter $K$ réduit l'erreur statique $\frac{1}{1+KG_0}$ mais rapproche le pôle du cercle unité. Un correcteur proportionnel ne peut jamais annuler l'erreur : il faut une **action intégrale** (TP4).

## 5. Conclusion

Pour un système échantillonné bouclé par un correcteur proportionnel, la stabilité dépend à la fois du gain $K$ **et** de la période d'échantillonnage $T$ : le pôle $z_p = a - KG_0(1-a)$ doit rester dans le cercle unité, ce qui impose $K < \frac{1+a}{G_0(1-a)}$. Augmenter $K$ améliore la précision mais dégrade la stabilité, et l'erreur statique $\frac{E}{1+KG_0}$ ne s'annule jamais. Pour le réservoir, on atteint 1.96 m sur 2 m avec $K \approx 3.9$ et $T = 1$ s. Atteindre exactement 2 m demande un régulateur avec action intégrale, étudié au TP4.

## Annexe : programmes Matlab

Tous les programmes sont dans le dossier `code/` et s'exécutent sous MATLAB (ou GNU Octave avec les packages `signal` et `control`). Les fonctions communes `init_tp.m`, `sauver.m` et `stepinfo.m` (version de secours pour Octave) sont dans `outils/` à la racine du dépôt.

### `tp3_stabilite.m`

```matlab
% TP3 Automatique échantillonnée - Stabilité et précision d'un système échantillonné asservi
% Wejden Ben Salah - INSAT IIA
clear; close all; clc;
addpath('../../../outils'); init_tp;
th = linspace(0, 2*pi, 400);

%% ===== II. G1(s) = 1/(s+1), correcteur K, B0 =====
G1 = tf(1, [1 1]);  T = 1;  a = exp(-T);
G1z = c2d(G1, T, 'zoh')                       % (1-a)/(z-a)
K = 1;
Fz = feedback(K * G1z, 1)                     % Q4 : vérification
fprintf('Théorie : K(1-a)/(z - a + K(1-a)) = %.4f/(z %+.4f)\n', K*(1-a), -a + K*(1-a));
fprintf('Pole BF = %.4f, zéros : aucun\n', pole(Fz));
Klim = (1 + a) / (1 - a);  fprintf('K limite (T=1) = %.4f\n', Klim);
for Tk = [0.1 0.5 1 2], ak = exp(-Tk); fprintf('T=%.1f : Klim = %.3f\n', Tk, (1+ak)/(1-ak)); end

% Q5 : lieu des racines dans le plan z
rlocus(G1z);
Kl = 0:0.01:3; pz = a - Kl*(1-a);
h = figure; plot(cos(th), sin(th), 'k--'); hold on; plot(pz, 0*pz, 'b', 'linewidth', 2);
plot(a, 0, 'rx', 'markersize', 12, 'linewidth', 2); plot(-1, 0, 'ro', 'markersize', 10, 'linewidth', 2);
text(-1.05, 0.12, sprintf('K_{lim} = %.3f', Klim)); text(a - 0.05, 0.12, 'K = 0');
axis equal; axis([-1.6 1.2 -1.1 1.1]); grid on; xlabel('Re(z)'); ylabel('Im(z)');
title('Lieu des racines dans le plan z (G_1, T = 1 s)'); legend('cercle unité', 'pôle BF z(K)', 'location', 'southwest');
sauver(h, 'fig1_lieu_racines_z_G1');

% Q6-Q7 : réponses pour différents K
Kv = [0.5 1 2 Klim 2.5]; N = 25; c = lines(5);
h = figure('position', [0 0 900 650]);
for k = 1:numel(Kv)
  F = feedback(Kv(k) * G1z, 1); [y, tt] = step(F, N);
  subplot(3, 2, k); stairs(tt, y, 'color', c(k, :)); hold on; plot([0 N], [1 1], 'k:'); grid on;
  if abs(Kv(k) - Klim) < 1e-6, ttl = sprintf('K = K_{lim} = %.3f (oscillations entretenues)', Kv(k));
  else ttl = sprintf('K = %.1f', Kv(k)); end
  title(ttl); xlabel('t (s)'); ylabel('S');
  fprintf('K=%.3f : pôle %.4f, |pôle| = %.4f, S(inf) théorique = %.4f, erreur = %.4f\n', Kv(k), pole(F), abs(pole(F)), Kv(k)/(1+Kv(k)), 1/(1+Kv(k)));
end
sauver(h, 'fig2_reponses_G1_differents_K');

% comparaison continu (sans échantillonnage) : toujours stable
h = figure; tc = 0:0.01:10; hold on;
for k = [1 3 5], plot(tc, step(feedback(Kv(k)*G1, 1), tc), 'color', c(k, :)); end
grid on; xlabel('t (s)'); title('Même boucle en continu (sans échantillonnage)');
legend('K=0.5', 'K=2', 'K=2.5', 'location', 'southeast'); sauver(h, 'fig3_boucle_continue_G1');

%% ===== III. Réservoir : G1(s) = 12.5/(50s+1), consigne 2 m =====
Gr = tf(12.5, [50 1]); H0 = 2;
Tl = [1 5 10 20];
for Tk = Tl
  ak = exp(-Tk/50); fprintf('T=%2d s : a=%.4f, Klim=%.4f\n', Tk, ak, (1+ak)/(12.5*(1-ak)));
end
T = 1; a = exp(-T/50); Grz = c2d(Gr, T, 'zoh')
K = 0.5; Frz = feedback(K * Grz, 1)
fprintf('Théorie : 12.5K(1-a) = %.4f, pôle = %.4f\n', 12.5*K*(1-a), a - 12.5*K*(1-a));

% Q3 : différentes périodes d'échantillonnage, K = 0.5
h = figure; hold on; c = lines(4); tc = 0:0.1:200;
plot(tc, H0 * step(feedback(K * Gr, 1), tc), 'k', 'linewidth', 2);
for k = 1:numel(Tl)
  F = feedback(K * c2d(Gr, Tl(k), 'zoh'), 1); [y, tt] = step(H0 * F, 200); stairs(tt, y, 'color', c(k, :));
end
grid on; xlabel('t (s)'); ylabel('H (m)'); ylim([0 4]);
legend('continu', 'T = 1 s', 'T = 5 s', 'T = 10 s', 'T = 20 s', 'location', 'northeast');
title('Réservoir, K = 0.5 : effet de la période d''échantillonnage'); sauver(h, 'fig4_reservoir_variation_T');

% Q4 : choix de K pour approcher 2 m
Kc = [0.5 1.52 3.92];
h = figure; hold on; c = lines(3);
for k = 1:3
  F = feedback(Kc(k) * Grz, 1); [y, tt] = step(H0 * F, 60); stairs(tt, y, 'color', c(k, :));
  fprintf('K=%.2f : H(inf) = %.3f m, erreur = %.3f m\n', Kc(k), H0*12.5*Kc(k)/(1+12.5*Kc(k)), H0/(1+12.5*Kc(k)));
end
plot([0 60], [2 2], 'k--'); grid on; xlabel('t (s)'); ylabel('H (m)'); ylim([0 2.2]);
legend('K = 0.5', 'K = 1.52 (erreur 5 %)', 'K = 3.92 (erreur 2 %)', 'consigne 2 m', 'location', 'southeast');
title('Réservoir, T = 1 s : hauteur atteinte selon K'); sauver(h, 'fig5_reservoir_choix_K');

% Q5 : lieu des racines + valeur limite
Klim_r = (1 + a) / (12.5 * (1 - a));
Kl = 0:0.01:10; pz = a - 12.5*Kl*(1-a);
h = figure; plot(cos(th), sin(th), 'k--'); hold on; plot(pz, 0*pz, 'b', 'linewidth', 2);
plot(a, 0, 'rx', 'markersize', 12, 'linewidth', 2); plot(-1, 0, 'ro', 'markersize', 10, 'linewidth', 2);
text(-1.05, 0.12, sprintf('K_{lim} = %.2f', Klim_r)); axis equal; axis([-1.6 1.2 -1.1 1.1]); grid on;
xlabel('Re(z)'); ylabel('Im(z)'); title('Lieu des racines du réservoir (T = 1 s)'); sauver(h, 'fig6_lieu_racines_reservoir');
Fl = feedback(8.5 * Grz, 1); [y, tt] = step(H0 * Fl, 40);
h = figure; stairs(tt, y); grid on; xlabel('t (s)'); ylabel('H (m)');
title('Réservoir, T = 1 s, K = 8.5 > K_{lim} : instable'); sauver(h, 'fig7_reservoir_instable');
```

### `construire_modeles_simulink_tp3.m`

```matlab
% Construit les modèles Simulink du TP3 (à lancer sous MATLAB)
% e -> Sum -> [échantillonneur] -> K -> B0 (Zero-Order Hold) -> G1(s) -> S, retour unitaire
% L'échantillonneur + bloqueur sont réalisés par le bloc Zero-Order Hold de période T.
modeles = {'TP3_G1', '1', '[1 1]', 1, 1, 25; 'TP3_reservoir', '12.5', '[50 1]', 1, 2, 200};
for i = 1:2
  m = modeles{i,1}; T = modeles{i,4}; K = 1; A = modeles{i,5};
  if bdIsLoaded(m), close_system(m, 0); end
  new_system(m); open_system(m);
  add_block('simulink/Sources/Step', [m '/Consigne'], 'Time', '0', 'After', num2str(A), 'Position', [20 90 50 120]);
  add_block('simulink/Math Operations/Sum', [m '/Sum'], 'Inputs', '|+-', 'IconShape', 'round', 'Position', [90 95 110 115]);
  add_block('simulink/Discrete/Zero-Order Hold', [m '/Echantillonneur'], 'SampleTime', 'T', 'Position', [140 90 175 120]);
  add_block('simulink/Math Operations/Gain', [m '/K'], 'Gain', 'K', 'Position', [200 90 230 120]);
  add_block('simulink/Discrete/Zero-Order Hold', [m '/B0'], 'SampleTime', 'T', 'Position', [260 90 295 120]);
  add_block('simulink/Continuous/Transfer Fcn', [m '/G1'], 'Numerator', modeles{i,2}, 'Denominator', modeles{i,3}, 'Position', [330 85 400 125]);
  add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [460 90 490 120]);
  add_line(m, 'Consigne/1', 'Sum/1', 'autorouting', 'on'); add_line(m, 'Sum/1', 'Echantillonneur/1', 'autorouting', 'on');
  add_line(m, 'Echantillonneur/1', 'K/1', 'autorouting', 'on'); add_line(m, 'K/1', 'B0/1', 'autorouting', 'on');
  add_line(m, 'B0/1', 'G1/1', 'autorouting', 'on'); add_line(m, 'G1/1', 'Scope/1', 'autorouting', 'on');
  add_line(m, 'G1/1', 'Sum/2', 'autorouting', 'on');
  set_param(m, 'StopTime', num2str(modeles{i,6})); save_system(m);
end
% Faire varier K et T dans le workspace puis relancer : K = 2.164; T = 1; sim('TP3_G1')
```
