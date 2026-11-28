# TP1 : Initiation à Matlab Simulink

| | |
|---|---|
| **Étudiante** | Wejden Ben Salah |
| **Filière / Niveau** | Informatique Industrielle et Automatique (IIA), 3ème année |
| **Matière** | Travaux Pratiques d'Automatique Échantillonnée |
| **Établissement** | INSAT, Département Génie Physique et Instrumentation |
| **Année universitaire** | 2026-2027 |

📄 [Version Word du compte rendu](CR_AE_TP1_Wejden_Ben_Salah.docx) · 💻 [Code](code/)

---

## 1. Objectif

Se familiariser avec l'environnement graphique **Simulink** (bibliothèques, blocs *Sources*, *Continuous*, *Math Operations*, *Signal Routing*, *Sinks*, paramétrage des blocs) et l'utiliser pour modéliser un **système du premier ordre** :

$$G(s) = \frac{9}{s+9}$$

afin d'étudier sa **réponse temporelle** à un échelon et l'influence de l'amplitude de cet échelon.

## 2. Manipulation

### 2.1 Schéma bloc réalisé

Conformément à la figure 1.6 du fascicule, le modèle utilise les blocs **Step** (Sources), **Sum** (Math Operations, signes `+-`), **Transfer Fcn** (Continuous, numérateur `9`, dénominateur `[1 9]`), **Mux** (Signal Routing) et **Scope** (Sinks). La sortie est ramenée sur l'entrée négative du sommateur : c'est un **retour unitaire**. Le Mux permet d'afficher la consigne et la sortie sur le même Scope.

![Schéma bloc](figures/fig0_schema_bloc.png)

*Figure 1 : schéma bloc du système du premier ordre bouclé.*

Paramètres de simulation : Step à $t_0 = 1$ s (valeur par défaut), valeur initiale 0, valeur finale $A$, durée de simulation 10 s.

> Le script [`construire_modele_simulink_tp1.m`](code/construire_modele_simulink_tp1.m) construit ce modèle automatiquement sous MATLAB. Les courbes ci-dessous ont été obtenues avec le script équivalent [`tp1_premier_ordre.m`](code/tp1_premier_ordre.m) (commandes `tf`, `feedback`, `lsim`).

### 2.2 Étude théorique

Fonction de transfert en boucle fermée (retour unitaire) :

$$F(s) = \frac{G(s)}{1+G(s)} = \frac{9}{s+18} = \frac{0.5}{1+\frac{s}{18}}$$

C'est un premier ordre de **gain statique** $K = 0.5$ et de **constante de temps** $\tau = 1/18 \approx 0.0556$ s (pôle $p = -18$).

Pour un échelon d'amplitude $A$ :

$$s(t) = 0.5\,A\left(1 - e^{-18(t-t_0)}\right)$$

- valeur finale : $s(\infty) = 0.5\,A$
- temps de réponse à 5 % : $t_{r5\%} = 3\tau = 1/6 \approx 0.167$ s
- erreur statique : $\varepsilon(\infty) = \frac{A}{1+G(0)} = \frac{A}{1+1} = 0.5\,A$

## 3. Résultats

### Question 1 : réponse à un échelon unitaire

![Réponse échelon](figures/fig1_reponse_echelon_unitaire.png)

*Figure 2 : consigne (Step) et sortie observées sur le Scope.*

![Zoom](figures/fig2_zoom_transitoire.png)

*Figure 3 : zoom sur le régime transitoire.*

| Grandeur | Théorique | Simulée |
|---|---|---|
| Valeur finale $s(\infty)$ | 0.5 | 0.500 |
| Constante de temps $\tau$ | 0.0556 s | 0.0556 s (63 % de 0.5) |
| Temps de réponse à 5 % | 0.167 s | 0.167 s |
| Dépassement | 0 % | 0 % |
| Erreur statique | 0.5 | 0.500 |

### Question 2 : variation de la valeur finale du Step

![Variation de A](figures/fig3_variation_valeur_finale.png)

*Figure 4 : réponses pour A = 0.5, 1, 2 et 5.*

| Valeur finale du Step $A$ | $s(\infty)$ | Erreur statique $A - s(\infty)$ |
|---|---|---|
| 0.5 | 0.25 | 0.25 |
| 1 | 0.50 | 0.50 |
| 2 | 1.00 | 1.00 |
| 5 | 2.50 | 2.50 |

### Complément : boucle ouverte vs boucle fermée

![BO vs BF](figures/fig4_BO_vs_BF.png)

*Figure 5 : réponse de G(s) seule (boucle ouverte) et du système bouclé.*

## 4. Interprétation

- **Allure** : la réponse est une exponentielle sans dépassement, typique d'un premier ordre (pôle réel négatif $-18$, donc système **stable**).
- **Linéarité** : quand la valeur finale du Step est multipliée par $k$, la sortie est multipliée par $k$, et la forme et la rapidité restent identiques ($\tau$ ne dépend pas de $A$). C'est le principe de **proportionnalité** des systèmes linéaires.
- **Précision** : la sortie ne vaut que la moitié de la consigne. Le système en boucle fermée présente une **erreur statique de 50 %**, quelle que soit $A$. C'est normal : la boucle ouverte est de **classe 0** (pas d'intégrateur) et de gain statique 1, donc $\varepsilon = A/(1+1)$.
- **Effet du bouclage** : en boucle ouverte, $G(s)$ atteint la valeur finale $A$ avec $\tau = 1/9$ s. Le bouclage **double la rapidité** ($\tau$ passe de 1/9 s à 1/18 s) mais **divise le gain statique par 2**. C'est le compromis classique **rapidité / précision** d'un retour unitaire sans correcteur.

## 5. Conclusion

Ce TP a permis de prendre en main Simulink : choix des blocs dans le *Library Browser*, connexions, réglage des paramètres et visualisation des signaux avec Mux + Scope. La simulation du système $9/(s+9)$ en boucle fermée confirme les résultats théoriques : premier ordre de gain $0.5$ et de constante de temps $1/18$ s, réponse proportionnelle à l'amplitude de l'échelon. Le retour unitaire seul rend le système plus rapide mais imprécis (erreur statique de 50 %). Pour annuler cette erreur, il faudrait ajouter un **correcteur**, par exemple avec une action intégrale : ce sera l'objet du TP4 (régulateur PID).

## Annexe : programmes Matlab

Tous les programmes sont dans le dossier `code/` et s'exécutent sous MATLAB (ou GNU Octave avec les packages `signal` et `control`). Les fonctions communes `init_tp.m`, `sauver.m` et `stepinfo.m` (version de secours pour Octave) sont dans `outils/` à la racine du dépôt.

### `tp1_premier_ordre.m`

```matlab
% TP1 Automatique échantillonnée - Réponse d'un système du premier ordre
% Wejden Ben Salah - INSAT IIA
% Equivalent script du modèle Simulink de la figure 1.6 :
% Step -> Sum(+,-) -> G(s)=9/(s+9) -> Mux -> Scope, retour unitaire.
clear; close all; clc;
addpath('../../../outils'); init_tp;

G  = tf(9, [1 9])                 % boucle ouverte
F  = feedback(G, 1)               % boucle fermée (retour unitaire) = 9/(s+18)
t  = 0:1e-3:10;
t0 = 1;                           % instant du Step (valeur par défaut Simulink)

%% 1) Réponse à un échelon unitaire (comme le Scope de la figure 1.6)
u = double(t >= t0);
y = lsim(F, u, t);
h = figure; plot(t, u, 'm', t, y, 'b'); grid on;
legend('Step (consigne)', 'Sortie s(t)', 'location', 'east');
xlabel('t (s)'); ylabel('amplitude');
title('Réponse du système bouclé 9/(s+9) à un échelon unitaire');
axis([0 10 0 1.1]); sauver(h, 'fig1_reponse_echelon_unitaire');

% zoom sur le régime transitoire
h = figure; plot(t - t0, u, 'm', t - t0, y, 'b'); grid on; hold on;
tau = 1/18; yf = 0.5;
plot([tau tau], [0 0.632*yf], 'k--'); plot([0 tau], [0.632*yf 0.632*yf], 'k--');
plot([3*tau 3*tau], [0 0.95*yf], 'r--'); plot([0 3*tau], [0.95*yf 0.95*yf], 'r--');
text(tau + 0.005, 0.12, '\tau = 1/18 s', 'fontsize', 10);
text(3*tau + 0.005, 0.25, 't_{r5%} = 3\tau', 'fontsize', 10, 'color', 'r');
xlim([-0.02 0.4]); ylim([0 1.1]); xlabel('t - t_0 (s)'); ylabel('amplitude');
legend('Step', 's(t)', 'location', 'east');
title('Zoom sur le régime transitoire');
sauver(h, 'fig2_zoom_transitoire');

%% 2) Variation de la valeur finale du bloc Step
A = [0.5 1 2 5];
h = figure; hold on; grid on; c = lines(numel(A));
for k = 1:numel(A)
  yk = lsim(F, A(k) * u, t);
  plot(t, A(k) * u, '--', 'color', c(k, :));
  plot(t, yk, '-', 'color', c(k, :));
  fprintf('Step final = %4.1f -> s(inf) = %6.3f, erreur statique = %6.3f\n', A(k), yk(end), A(k) - yk(end));
end
xlabel('t (s)'); ylabel('amplitude'); axis([0 10 0 5.5]);
title('Effet de la valeur finale du Step (- - consigne, — sortie)');
legend('A=0.5', 's (A=0.5)', 'A=1', 's (A=1)', 'A=2', 's (A=2)', 'A=5', 's (A=5)', 'location', 'eastoutside');
sauver(h, 'fig3_variation_valeur_finale');

%% 3) Comparaison boucle ouverte / boucle fermée
yo = lsim(G, u, t);
h = figure; plot(t - t0, u, 'm', t - t0, yo, 'g', t - t0, y, 'b'); grid on;
xlim([-0.05 0.8]); ylim([0 1.1]); xlabel('t - t_0 (s)');
legend('Step', 'Boucle ouverte G(s)', 'Boucle fermée F(s)', 'location', 'east');
title('Boucle ouverte vs boucle fermée');
sauver(h, 'fig4_BO_vs_BF');

S = stepinfo(lsim(F, ones(size(t)), t), t, 0.5, 'SettlingTimeThreshold', 0.05)
pole(F)
```

### `construire_modele_simulink_tp1.m`

```matlab
% Construit automatiquement le modèle Simulink de la figure 1.6 (à lancer sous MATLAB)
% Step -> Sum(+-) -> Transfer Fcn 9/(s+9) -> Mux -> Scope, retour unitaire
mdl = 'TP1_premier_ordre';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl); open_system(mdl);
add_block('simulink/Sources/Step',               [mdl '/Step'], 'Time', '1', 'Before', '0', 'After', '1', 'Position', [30 90 60 120]);
add_block('simulink/Math Operations/Sum',        [mdl '/Sum'], 'Inputs', '|+-', 'IconShape', 'round', 'Position', [110 95 130 115]);
add_block('simulink/Continuous/Transfer Fcn',    [mdl '/Transfer Fcn'], 'Numerator', '9', 'Denominator', '[1 9]', 'Position', [180 85 260 125]);
add_block('simulink/Signal Routing/Mux',         [mdl '/Mux'], 'Inputs', '2', 'Position', [330 70 335 140]);
add_block('simulink/Sinks/Scope',                [mdl '/Scope'], 'Position', [380 90 410 120]);
add_line(mdl, 'Step/1', 'Sum/1', 'autorouting', 'on');
add_line(mdl, 'Sum/1', 'Transfer Fcn/1', 'autorouting', 'on');
add_line(mdl, 'Transfer Fcn/1', 'Mux/1', 'autorouting', 'on');
add_line(mdl, 'Transfer Fcn/1', 'Sum/2', 'autorouting', 'on');   % retour unitaire
add_line(mdl, 'Step/1', 'Mux/2', 'autorouting', 'on');
set_param(mdl, 'StopTime', '10');
save_system(mdl);
sim(mdl); open_system([mdl '/Scope']);
% Pour la question 2 : modifier 'After' du Step, ex. set_param([mdl '/Step'],'After','2'); sim(mdl)
```
