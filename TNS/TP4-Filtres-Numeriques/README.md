# TP4 : Analyse des filtres numériques

| | |
|---|---|
| **Étudiante** | Wejden Ben Salah |
| **Filière / Niveau** | Informatique Industrielle et Automatique (IIA), 3ème année |
| **Matière** | Traitement Numérique du Signal (TNS) |
| **Établissement** | INSAT |
| **Année universitaire** | 2026-2027 |

📄 [Version Word du compte rendu](CR_TNS_TP4_Wejden_Ben_Salah.docx) · 💻 [Code](code/)

---

## 1. Objectif

- Utiliser les fonctions Matlab liées à la **transformée en Z** : `tf` / `dfilt`, `roots`, `zplane` / `pzmap`, `impz` (TZ inverse), `freqz`, `invfreqz`.
- Relier la **position des pôles et des zéros** à la **stabilité**, à la **réponse impulsionnelle** et à la **réponse en fréquence**.
- Analyser un **filtre passe-bas RII du second ordre**.

## 2. Manipulation

Script : [`tp4_filtres.m`](code/tp4_filtres.m).

**Fonctions de transfert étudiées** ($T_e = 0.01$ s, soit $F_e = 100$ Hz) :

$$H_1(z) = \frac{z-0.3}{z^2-1.3z+0.7}, \qquad H_2(z) = \frac{z^2-0.3}{z^3-1.3z^2+0.7z+1.5}$$

> **Remarque sur les coefficients.** `tf(Num, Den, Te)` lit les coefficients en **puissances positives** de $z$. En revanche `impz`, `freqz` et `zplane` les lisent en puissances de $z^{-1}$. Il faut donc compléter le numérateur par des zéros à gauche pour qu'il ait la même longueur que le dénominateur :
> $H_1(z) = \frac{z^{-1} - 0.3z^{-2}}{1 - 1.3z^{-1} + 0.7z^{-2}}$, soit `b = [0 1 -0.3]` et `a = [1 -1.3 0.7]`.
> Avec `Num = [1 -0.3]` directement (comme dans le programme du fascicule), on analyse $z\,H_1(z)$, c'est-à-dire $H_1$ avancé d'un échantillon. Les pôles et le module $|H|$ sont les mêmes, mais la réponse impulsionnelle est décalée d'un pas et la phase change.

**Filtre RII de la partie II** : on utilise les coefficients du programme `b = [0.079 0.158 0.079]`, `a = [1 -1.2 0.516]`, c'est-à-dire

$$H(z) = \frac{0.079z^2 + 0.158z + 0.079}{z^2 - 1.2z + 0.516}$$

> L'énoncé écrit le dénominateur $0.516z^2 - 1.2z + 1$ (coefficients inversés). Ce polynôme aurait des pôles d'un module de $1/0.718 = 1.39$, donc un filtre **instable**. C'est la version du programme Matlab, stable et de gain statique unitaire, qui est la bonne.

## 3. Résultats

### Partie I : fonctions de transfert

**Q1-Q2.** Déclaration (`Te = 0.01; Num = [1 -0.3]; Den = [1 -1.3 0.7];`) puis affichage de la TZ :

```
>> H = tf(Num, Den, Te)
           z - 0.3
 y1:  -----------------
      z^2 - 1.3 z + 0.7
Sampling time: 0.01 s
```

et de même pour $H_2$ : `(z^2 - 0.3) / (z^3 - 1.3 z^2 + 0.7 z + 1.5)`.

**Q3. Pôles et zéros** (`roots`, `zplane`) :

| | Zéros | Pôles | Module des pôles | Stabilité |
|---|---|---|---|---|
| $H_1$ | 0.3 | $0.65 \pm 0.527j$ | 0.837 | **stable** (tous les pôles dans le cercle unité) |
| $H_2$ | $\pm 0.548$ | $1.004 \pm 1.055j$ ; $-0.708$ | 1.456 ; 0.708 | **instable** (2 pôles hors du cercle unité) |

![H1 zplane](figures/fig1a_H1_zplane.png)

*Figure 1 : pôles (×) et zéros (o) de H₁(z).*

![H2 zplane](figures/fig2a_H2_zplane.png)

*Figure 2 : pôles et zéros de H₂(z) : deux pôles sont hors du cercle unité.*

**Q4. TZ inverse (réponse impulsionnelle, `impz`).** Les premiers termes suivent l'équation récurrente :

- $H_1$ : $h(n) = 1.3h(n-1) - 0.7h(n-2) + \delta(n-1) - 0.3\delta(n-2)$, d'où $h = [0,\ 1,\ 1,\ 0.6,\ 0.08,\ -0.316, \dots]$
- $H_2$ : $h = [0,\ 1,\ 1.3,\ 0.69,\ -1.513,\ -4.4, \dots]$

![H1 impz](figures/fig1b_H1_impz.png)

*Figure 3 : réponse impulsionnelle de H₁ : sinusoïde amortie.*

![H2 impz](figures/fig2b_H2_impz.png)

*Figure 4 : réponse impulsionnelle de H₂ : oscillation divergente (≈ 10⁶ après 40 échantillons).*

**Q5. Réponse en fréquence (`freqz`).**

![H1 freqz](figures/fig1c_H1_freqz.png)

*Figure 5 : amplitude et phase de H₁ (0 à Fe/2 = 50 Hz).*

![H2 freqz](figures/fig2c_H2_freqz.png)

*Figure 6 : « réponse en fréquence » de H₂, sans signification physique car le système est instable.*

$H_1$ a un gain statique $H_1(1) = \frac{0.7}{0.4} = 1.75$ et une **résonance** de 4.16 à 10.6 Hz. Cette fréquence correspond à l'argument des pôles : $\arctan(0.527/0.65) = 39°$, soit $\frac{39}{360} \times 100 \approx 10.8$ Hz.

**`invfreqz`** : à partir de la réponse en fréquence de $H_1$, `invfreqz(H, w, 2, 2)` retrouve exactement `b = [0 1 -0.3]` et `a = [1 -1.3 0.7]`.

### Partie II : filtre passe-bas RII du second ordre

**Q1. Réponse impulsionnelle** ($N = 32$) :

![RII impz](figures/fig3a_RII_impz.png)

*Figure 7 : réponse impulsionnelle du filtre RII.*

$h = [0.079,\ 0.253,\ 0.342,\ 0.280,\ 0.159,\ 0.047, \dots]$ : maximum en $n = 2$, puis une petite oscillation qui s'amortit ($|h(31)| \approx 2 \cdot 10^{-5}$). La réponse est **infinie** en théorie (RII) mais décroît comme $0.718^n$. On a $\sum h(n) = 1.000 = H(1)$.

**Q2. Réponse en fréquence** ($L = 256$ points, amplitude en dB) :

![RII freqz](figures/fig3b_RII_freqz.png)

*Figure 8 : réponse en amplitude (dB) et en phase du filtre RII.*

| Caractéristique | Valeur |
|---|---|
| Gain statique $H(1)$ | $\frac{0.316}{0.316} = 1$ (0 dB) |
| Léger dépassement | +1.0 dB vers $\omega/\pi \approx 0.14$ |
| Fréquence de coupure à −3 dB | $\omega_c \approx 0.26\,\pi$ rad/échantillon ($f_c \approx 0.13\,F_e$) |
| Gain à $\omega = \pi$ ($F_e/2$) | 0 ($-\infty$ dB) : zéro double en $z = -1$ |
| Phase | de 0 à $-\pi$, non linéaire |

**Q3. Pôles et zéros :**

![RII zplane](figures/fig3c_RII_zplane.png)

*Figure 9 : pôles et zéros du filtre RII.*

- **zéro double** en $z = -1$ (le numérateur vaut $0.079(z+1)^2$) ;
- **pôles** $z = 0.6 \pm 0.395j$, de module **0.718** et d'argument $\pm 33.4°$, à l'intérieur du cercle unité : le filtre est **stable**.

## 4. Interprétation

- **Stabilité** : un système numérique causal est stable si et seulement si **tous ses pôles sont dans le cercle unité**. $H_1$ (|p| = 0.837) et le filtre RII (|p| = 0.718) sont stables, et leurs réponses impulsionnelles décroissent en $|p|^n$. $H_2$ a deux pôles de module 1.456, donc sa réponse diverge en $1.456^n$. Sa « réponse en fréquence » calculée par `freqz` n'a alors aucun sens physique : elle n'est pas la réponse en régime permanent puisque ce régime n'existe pas.
- **Forme de la réponse impulsionnelle** : des pôles complexes conjugués donnent une sinusoïde amortie dont la pulsation est l'argument des pôles et l'amortissement leur module. Plus le pôle est proche du cercle, plus l'oscillation dure et plus la résonance est marquée ($H_1$ : gain de 4.16 à la résonance contre 1.75 à fréquence nulle).
- **Lecture géométrique de $|H(e^{j\omega})|$** : sur le cercle unité, le gain est grand près des pôles et nul sur les zéros. Pour le filtre RII, les pôles d'argument faible (±33°) renforcent les basses fréquences, et le zéro double en $z = -1$ annule complètement la fréquence $F_e/2$. C'est un **passe-bas** (structure typique d'un Butterworth d'ordre 2 obtenu par transformation bilinéaire).
- **Filtre RII** : avec seulement 5 coefficients, on obtient une coupure nette (−40 dB vers $0.8\pi$), là où un filtre RIF demanderait beaucoup plus de coefficients. En contrepartie, la phase n'est pas linéaire et il y a un risque d'instabilité si les coefficients sont mal quantifiés.

## 5. Conclusion

Les fonctions `tf`, `roots`, `zplane`, `impz`, `freqz` et `invfreqz` permettent d'analyser complètement un filtre numérique à partir de ses coefficients. La position des pôles détermine la **stabilité** (dans le cercle unité) et la forme de la réponse impulsionnelle. Avec la position des zéros, elle détermine aussi la forme de la **réponse en fréquence**. $H_1$ est stable et résonant vers 10.6 Hz, $H_2$ est instable. Le filtre RII étudié est un **passe-bas stable** de gain unitaire, de coupure $\omega_c \approx 0.26\pi$, qui élimine totalement $F_e/2$ grâce à son zéro double en $-1$. Il faut aussi faire attention à la convention des coefficients ($z$ ou $z^{-1}$) : une erreur d'alignement décale la réponse, et des coefficients inversés peuvent rendre le filtre instable.

## Annexe : programmes Matlab

Tous les programmes sont dans le dossier `code/` et s'exécutent sous MATLAB (ou GNU Octave avec les packages `signal` et `control`). Les fonctions communes `init_tp.m`, `sauver.m` et `stepinfo.m` (version de secours pour Octave) sont dans `outils/` à la racine du dépôt.

### `tp4_filtres.m`

```matlab
% TNS - TP4 : Analyse des filtres numériques
% Wejden Ben Salah - INSAT IIA
clear; close all; clc;
addpath('../../../outils'); init_tp;
th = linspace(0, 2*pi, 400);

%% ===== I. Fonctions de transfert en z =====
Te = 0.01;                                          % Q1
cas = {[1 -0.3], [1 -1.3 0.7], 'H_1(z) = (z-0.3)/(z^2-1.3z+0.7)', 'H1';
       [1 0 -0.3], [1 -1.3 0.7 1.5], 'H_2(z) = (z^2-0.3)/(z^3-1.3z^2+0.7z+1.5)', 'H2'};
for i = 1:2
  Num = cas{i,1}; Den = cas{i,2}; ttl = cas{i,3}; nom = cas{i,4};
  fprintf('\n===== %s =====\n', ttl);
  H = tf(Num, Den, Te)                              % Q2 : TZ (puissances positives de z)
  if exist('dfilt', 'file'), Hd = dfilt.df1(Num, Den), end   % forme du fascicule (MATLAB)
  % coefficients en puissances de z^-1 (alignés à droite) pour impz / freqz / zplane
  L = numel(Den); b = [zeros(1, L - numel(Num)) Num]; a = Den;
  zz = roots(Num), pp = roots(Den)                  % Q3
  fprintf('modules des pôles : %s\n', mat2str(abs(pp).', 4));
  h = figure; zplane(b, a); grid on; title(['Pôles et zéros de ' ttl]); sauver(h, ['fig' num2str(i) 'a_' nom '_zplane']);
  [hn, tn] = impz(b, a, 40, 1/Te);                  % Q4 : TZ inverse = réponse impulsionnelle
  h = figure; stem(tn, hn, 'filled', 'markersize', 3); grid on; xlabel('t = nT_e (s)'); ylabel('h(n)');
  title(['Réponse impulsionnelle (TZ inverse) de ' strrep(nom, 'H', 'H_')]); sauver(h, ['fig' num2str(i) 'b_' nom '_impz']);
  fprintf('h(0..5) = %s\n', mat2str(hn(1:6).', 4));
  [Hf, f] = freqz(b, a, 512, 1/Te);                 % Q5 : réponse en fréquence
  h = figure('position', [0 0 850 650]);
  subplot(2,1,1); plot(f, abs(Hf)); grid on; xlabel('f (Hz)'); ylabel('|H(f)|'); title(['Réponse en amplitude de ' ttl]);
  subplot(2,1,2); plot(f, unwrap(angle(Hf))); grid on; xlabel('f (Hz)'); ylabel('phase (rad)'); title('Réponse en phase');
  sauver(h, ['fig' num2str(i) 'c_' nom '_freqz']);
  [m, k] = max(abs(Hf)); fprintf('|H| max = %.3f à f = %.2f Hz ; |H(0)| = %.3f\n', m, f(k), abs(Hf(1)));
end
% invfreqz : retrouver Num/Den à partir de la réponse en fréquence de H1
[Hf, w] = freqz([0 1 -0.3], [1 -1.3 0.7], 512);
[bi, ai] = invfreqz(Hf, w, 2, 2);
fprintf('\ninvfreqz sur H1 : b = %s, a = %s\n', mat2str(bi, 4), mat2str(ai, 4));

%% ===== II. Filtre passe-bas RII du second ordre =====
b = [0.079 2*0.079 0.079]; a = [1 -1.2 0.516];
N = 32; n = 0:N-1;
h = impz(b, a, N);                                 % Q1
fig = figure; stem(n, h, 'filled', 'markersize', 4); grid on; xlabel('n'); ylabel('h(n)');
title('Réponse impulsionnelle du filtre RII (N = 32)'); sauver(fig, 'fig3a_RII_impz');
fprintf('\nRII : h(0..5) = %s ; somme h = %.4f\n', mat2str(h(1:6).', 4), sum(h));
L = 256; [H, w] = freqz(b, a, L);                  % Q2
G = 20*log10(abs(H));
fig = figure('position', [0 0 850 650]);
subplot(2,1,1); plot(w/pi, G); grid on; hold on; plot([0 1], [-3 -3], 'r--'); ylim([-60 5]);
xlabel('\omega / \pi (fréquence normalisée)'); ylabel('|H| (dB)'); title('Réponse en amplitude (échelle log)');
subplot(2,1,2); plot(w/pi, angle(H)); grid on; xlabel('\omega / \pi'); ylabel('phase (rad)'); title('Réponse en phase');
sauver(fig, 'fig3b_RII_freqz');
kc = find(G <= -3, 1); wc = w(kc)/pi;
fprintf('Gain DC = %.4f (%.2f dB) ; coupure -3 dB à w/pi = %.3f ; |H(pi)| = %.2e\n', abs(H(1)), G(1), wc, abs(polyval(b, -1)/polyval(a, -1)));
zr = roots(b), pr = roots(a)                       % Q3
fprintf('|pôles| = %s, angle = %s deg\n', mat2str(abs(pr).', 4), mat2str(angle(pr).'*180/pi, 4));
fig = figure; zplane(b, a); grid on; title('Pôles et zéros du filtre RII passe-bas'); sauver(fig, 'fig3c_RII_zplane');
```
