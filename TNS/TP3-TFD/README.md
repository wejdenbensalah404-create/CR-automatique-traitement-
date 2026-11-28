# TP3 : Transformée de Fourier Discrète

| | |
|---|---|
| **Étudiante** | Wejden Ben Salah |
| **Filière / Niveau** | Informatique Industrielle et Automatique (IIA), 3ème année |
| **Matière** | Traitement Numérique du Signal (TNS) |
| **Établissement** | INSAT |
| **Année universitaire** | 2026-2027 |

📄 [Version Word du compte rendu](CR_TNS_TP3_Wejden_Ben_Salah.docx) · 💻 [Code](code/)

---

## 1. Objectif

Étudier l'influence de la **fréquence d'échantillonnage** et de la **durée d'observation** d'un signal sur sa Transformée de Fourier Discrète (TFD) : lecture des amplitudes et fréquences, effet d'une composante continue et d'un déphasage, **fuite spectrale**, **résolution fréquentielle** et **zéro-padding**.

## 2. Manipulation

Signaux échantillonnés à $F_e = 1000$ Hz ($T_e = 1$ ms) :

| Signal | Expression | Durée |
|---|---|---|
| $x_1[n]$ | $3\cos(2\pi\,100\,nT_e)$ | 0.1 s |
| $x_2[n]$ | $5 + x_1[n]$ | 0.1 s |
| $x_3[n]$ | $5 + \cos(2\pi\,100\,nT_e - \pi/3)$ | 0.1 s |
| $x_4[n]$ | $5 + \cos(2\pi\,105\,nT_e)$ | 0.05, 0.1, 0.2 s |
| $x_5[n]$ | $x_4[n]$ complété par des zéros jusqu'à $2^p$ points | 0.05 s |

Rappels utiles :

- $N = t_{max} F_e$ échantillons, **résolution** $\Delta f = F_e/N = 1/t_{max}$ ; la raie $k$ de la TFD est à $f_k = k\,\Delta f$.
- Pour $x[n] = A\cos(2\pi f_0 nT_e + \varphi)$ avec $f_0$ multiple de $\Delta f$ : $X(\pm f_0) = \frac{NA}{2}e^{\pm j\varphi}$, et une constante $C$ donne $X(0) = NC$.

Programmes : [`tp3_tfd.m`](code/tp3_tfd.m) (script principal), [`spectre.m`](code/spectre.m) (`fft` + `fftshift` + axe des fréquences), [`trace_tfd.m`](code/trace_tfd.m) (tracés) et [`puissance2_sup.m`](code/puissance2_sup.m) (question 11).

```matlab
function [f, X] = spectre(x, Fe, Nfft)
  if nargin < 3, Nfft = length(x); end
  X = fftshift(fft(x, Nfft));
  f = (-Nfft/2 : Nfft/2 - 1) * Fe / Nfft;
end
```

## 3. Résultats

### Q1-Q3 : $x_1[n] = 3\cos(2\pi\,100\,nT_e)$, $t_{max} = 0.1$ s

$N = 100$ échantillons, $\Delta f = 10$ Hz : 100 Hz tombe exactement sur la raie $k = 10$.

![x1 re im](figures/fig1_x1_re_im.png)

*Figure 1 : parties réelle et imaginaire de X₁(f).*

![x1 amplitude](figures/fig1_x1_amplitude.png)

*Figure 2 : spectre d'amplitude brut (haut) et normalisé (bas).*

### Q4 : amplitude des raies

Les raies du spectre brut valent **150** à $\pm 100$ Hz au lieu de l'amplitude 3 du signal, et la partie imaginaire est nulle ($10^{-13}$, cosinus pair). La TFD ne donne pas directement l'amplitude : $|X(\pm f_0)| = \frac{N A}{2} = \frac{100 \times 3}{2} = 150$.

**Pour retrouver les bonnes valeurs** :

- **amplitudes** : diviser par $N$ (on obtient $A/2 = 1.5$ sur chaque raie), puis **multiplier par 2** en ne gardant que $f \ge 0$ (on obtient $A = 3$). La composante continue n'est **pas** multipliée par 2.
- **fréquences** : graduer l'axe en $f_k = k F_e / N$ et centrer avec `fftshift` pour avoir $f \in [-F_e/2, F_e/2[$. Il faut aussi que la fréquence soit un multiple de $\Delta f$, d'où le choix de $t_{max}$.

### Q5-Q6 : $x_2[n] = 5 + x_1[n]$

![x2 re im](figures/fig2_x2_re_im.png)

*Figure 3 : parties réelle et imaginaire de X₂(f).*

![x2 amplitude](figures/fig2_x2_amplitude.png)

*Figure 4 : spectre d'amplitude de x₂.*

La composante continue ajoute **une raie en $f = 0$** de valeur $N \times 5 = 500$, soit 5 après normalisation. Les raies à $\pm 100$ Hz restent identiques (150, soit 3 après normalisation) : la TFD est **linéaire**.

### Q7-Q8 : $x_3[n] = 5 + \cos(2\pi\,100\,nT_e - \pi/3)$

![x3 re im](figures/fig3_x3_re_im.png)

*Figure 5 : parties réelle et imaginaire de X₃(f).*

![x3 amplitude](figures/fig3_x3_amplitude.png)

*Figure 6 : spectre d'amplitude de x₃.*

| | $X(0)$ | $X(+100)$ | $X(-100)$ |
|---|---|---|---|
| Théorie $\frac{N}{2}e^{\pm j\varphi}$ | 500 | $50\,e^{-j\pi/3} = 25 - 43.3j$ | $25 + 43.3j$ |
| Simulation | 500 | $25.00 - 43.30j$ | $25.00 + 43.30j$ |

**Effet du retard (déphasage $-\pi/3$)** comparé à $X_2$ :

- **partie réelle** : à ±100 Hz elle passe de 150 à $50\cos(\pi/3) = 25$ (l'amplitude du cosinus est ici 1, d'où 50 au lieu de 150) ;
- **partie imaginaire** : elle n'est plus nulle, $\mp 43.3$, de signe opposé sur les deux raies (symétrie hermitienne $X(-f) = X^*(f)$) ;
- **spectre d'amplitude** : **inchangé** par le retard ($|X| = 50$, soit une amplitude normalisée de 1). Seule la **phase** est modifiée ($-60°$ à +100 Hz). La composante continue n'est pas affectée.

### Q9 : $x_4[n] = 5 + \cos(2\pi\,105\,nT_e)$, $t_{max} = 0.1$ s

![x4](figures/fig4_x4_tmax01.png)

*Figure 7 : spectre brut de x₄ (tmax = 0.1 s).*

105 Hz n'est **pas** un multiple de $\Delta f = 10$ Hz (105/10 = 10.5). Il n'y a pas de raie unique : l'énergie se répartit sur toutes les raies voisines (**fuite spectrale**). Les deux raies les plus hautes, à 100 et 110 Hz, ne valent que **0.649** au lieu de 1.

### Q10 : influence de la durée d'acquisition

![x4 durées](figures/fig5_x4_trois_durees.png)

*Figure 8 : spectre normalisé de x₄ pour tmax = 0.05, 0.1 et 0.2 s.*

| $t_{max}$ | $N$ | $\Delta f$ | 105 / $\Delta f$ | Raie max | Amplitude lue |
|---|---|---|---|---|---|
| 0.05 s | 50 | 20 Hz | 5.25 | 100 Hz | 0.915 |
| 0.1 s | 100 | 10 Hz | 10.5 | 100 et 110 Hz | 0.649 |
| 0.2 s | 200 | 5 Hz | **21 (entier)** | **105 Hz** | **1.000** |

**Pourquoi** : la TFD calcule la transformée de Fourier du signal **tronqué** (multiplié par une fenêtre rectangulaire de durée $t_{max}$), échantillonnée tous les $\Delta f = 1/t_{max}$. Si $f_0$ tombe sur un point de la grille, les autres points tombent sur les zéros du sinus cardinal et on lit la vraie amplitude. Sinon, on lit des points sur les flancs du lobe principal et les lobes secondaires. C'est la fuite spectrale, maximale quand $f_0$ tombe à mi-chemin entre deux raies ($t_{max} = 0.1$ s). Avec $t_{max} = 0.2$ s, la période d'observation contient un nombre entier de périodes (21) : le spectre est exact.

### Q11 : fonction « puissance de 2 supérieure »

```matlab
function p = puissance2_sup(N)
  p = 0;
  while 2^p <= N
    p = p + 1;
  end
end
```

Pour $t_{max} = 0.05$ s : $N = 50$, donc **$p = 6$** et $2^p = 64$ (même résultat que `nextpow2(50)`).

### Q12 : zéro-padding

![zero padding](figures/fig6_zero_padding.png)

*Figure 9 : x₄ (50 points), x₅ complété à 64 points, et enveloppe calculée sur 1024 points.*

| | Points | Pas fréquentiel | Raie max (au-delà de 50 Hz) |
|---|---|---|---|
| $x_4$ | 50 | 20 Hz | 0.915 à 100 Hz |
| $x_5$ (zéros jusqu'à 64) | 64 | 15.6 Hz | 1.495 à 109.4 Hz |
| référence 1024 points | 1024 | 0.98 Hz | 1.517 à 107.4 Hz |

**Constat** : les zéros ajoutés **ne changent pas le signal**, mais ils **resserrent la grille** sur laquelle on échantillonne la même transformée de Fourier (points rouges posés sur la courbe verte). Le spectre est donc **interpolé**, plus lisse et plus lisible.

**Utilité de l'ajout de zéros** :

- obtenir une longueur en **puissance de 2**, ce qui permet l'algorithme FFT radix-2 le plus rapide ;
- **interpoler** le spectre pour mieux localiser le maximum d'un pic ;
- compléter les suites pour faire une **convolution linéaire par FFT** (TP2).

**Limite** : le zéro-padding **n'améliore pas la résolution**. La largeur du lobe ($2/t_{max} = 40$ Hz) dépend seulement de la durée réellement observée. Avec 50 ms, le lobe de la composante continue (amplitude 5) déborde encore sur 105 Hz : le pic est déplacé vers 107 Hz et vaut 1.5 au lieu de 1. Seul un $t_{max}$ plus long (ou une fenêtre de pondération) réduit cette interférence.

## 4. Interprétation

- La TFD donne $\frac{NA}{2}$ pour un cosinus et $NC$ pour une constante : il faut **normaliser par $N$** (et multiplier par 2 pour un spectre unilatéral) pour lire les amplitudes physiques.
- La composante continue apparaît en $f = 0$ et un retard ne modifie que la **phase** : le spectre d'amplitude est invariant par translation temporelle, alors que les parties réelle et imaginaire changent.
- La **durée d'observation** fixe la résolution $\Delta f = 1/t_{max}$. Quand la fréquence du signal ne tombe pas sur la grille, la **fuite spectrale** fausse à la fois l'amplitude et la fréquence lues.
- Le **zéro-padding** interpole le spectre et donne une longueur adaptée à la FFT, mais il n'apporte aucune information nouvelle.

## 5. Conclusion

Pour lire correctement un spectre calculé par FFT, il faut normaliser les amplitudes ($/N$, ×2 hors continu), graduer l'axe des fréquences avec $kF_e/N$ et `fftshift`, et surtout choisir la **durée d'acquisition** pour que les fréquences d'intérêt tombent sur la grille $1/t_{max}$ (cas $t_{max} = 0.2$ s pour 105 Hz). Sinon, la fuite spectrale déforme le résultat. L'ajout de zéros jusqu'à $2^p$ points accélère la FFT et lisse le spectre, mais seule une observation plus longue améliore réellement la **résolution**.

## Annexe : programmes Matlab

Tous les programmes sont dans le dossier `code/` et s'exécutent sous MATLAB (ou GNU Octave avec les packages `signal` et `control`). Les fonctions communes `init_tp.m`, `sauver.m` et `stepinfo.m` (version de secours pour Octave) sont dans `outils/` à la racine du dépôt.

### `tp3_tfd.m`

```matlab
% TNS - TP3 : Transformée de Fourier Discrète
% Wejden Ben Salah - INSAT IIA
clear; close all; clc;
addpath('../../../outils'); init_tp;
Fe = 1000; Te = 1/Fe;

%% Q1-Q4 : x1[n] = 3cos(2*pi*100*n*Te), tmax = 0.1 s
tmax = 0.1; n = 0:round(tmax*Fe)-1; N = numel(n);
x1 = 3*cos(2*pi*100*n*Te);
fprintf('N = %d, résolution Fe/N = %g Hz\n', N, Fe/N);
trace_tfd(x1, Fe, 'fig1_x1', 'x_1[n] = 3cos(2\pi100nT_e)');
[f, X1] = spectre(x1, Fe);
fprintf('x1 : |X1| max = %.2f en f = %s Hz ; Im max = %.1e\n', max(abs(X1)), mat2str(f(abs(X1) > 1)), max(abs(imag(X1))));

%% Q5-Q6 : x2 = 5 + x1
x2 = 5 + x1; trace_tfd(x2, Fe, 'fig2_x2', 'x_2[n] = 5 + x_1[n]');
[f, X2] = spectre(x2, Fe);
fprintf('x2 : X2(0) = %.1f -> %.1f / N ; X2(100) = %.1f\n', real(X2(f == 0)), real(X2(f == 0))/N, real(X2(f == 100)));

%% Q7-Q8 : x3 = 5 + cos(2*pi*100*n*Te - pi/3)
x3 = 5 + cos(2*pi*100*n*Te - pi/3); trace_tfd(x3, Fe, 'fig3_x3', 'x_3[n] = 5 + cos(2\pi100nT_e - \pi/3)');
[f, X3] = spectre(x3, Fe);
k = find(f == 100);
fprintf('x3 : X3(100) = %.2f %+.2fj, |X3| = %.1f, phase = %.1f deg\n', real(X3(k)), imag(X3(k)), abs(X3(k)), angle(X3(k))*180/pi);
fprintf('     X3(-100) = %.2f %+.2fj\n', real(X3(f == -100)), imag(X3(f == -100)));

%% Q9-Q10 : x4 = 5 + cos(2*pi*105*n*Te) pour tmax = 0.1, 0.05, 0.2 s
tl = [0.05 0.1 0.2];
h = figure('position', [0 0 850 800]);
for i = 1:3
  n4 = 0:round(tl(i)*Fe)-1; N4 = numel(n4); x4 = 5 + cos(2*pi*105*n4*Te);
  [f4, X4] = spectre(x4, Fe); A = abs(X4)/N4; A(f4 ~= 0) = 2*A(f4 ~= 0);
  subplot(3,1,i); stem(f4(f4 >= 0), A(f4 >= 0), 'markersize', 3); grid on; xlim([0 200]); ylim([0 5.5]);
  xlabel('f (Hz)'); ylabel('amplitude');
  sel = f4 > 50; [m, im] = max(A(sel)); fs = f4(sel);
  title(sprintf('x_4 : t_{max} = %.2f s, N = %d, \\Deltaf = %g Hz : raie max %.3f à %g Hz', tl(i), N4, Fe/N4, m, fs(im)));
  fprintf('tmax=%.2f : N=%d, df=%g Hz, 105/df=%.2f, raie max %.3f à %g Hz\n', tl(i), N4, Fe/N4, 105/(Fe/N4), m, fs(im));
  if tl(i) == 0.1
    hh = figure; stem(f4, abs(X4), 'markersize', 3); grid on; xlabel('f (Hz)'); ylabel('|X_4(f)|');
    title('Spectre d''amplitude brut de x_4 (t_{max} = 0.1 s)'); sauver(hh, 'fig4_x4_tmax01'); figure(h);
  end
end
sauver(h, 'fig5_x4_trois_durees');

%% Q11-Q12 : zéro-padding (tmax = 0.05 s)
tmax = 0.05; n4 = 0:round(tmax*Fe)-1; N4 = numel(n4); x4 = 5 + cos(2*pi*105*n4*Te);
p = puissance2_sup(N4); fprintf('N = %d -> p = %d, 2^p = %d (nextpow2 = %d)\n', N4, p, 2^p, nextpow2(N4));
x5 = [x4 zeros(1, 2^p - N4)];
h = figure('position', [0 0 850 800]);
[fa, Xa] = spectre(x4, Fe); [fb, Xb] = spectre(x5, Fe); [fc, Xc] = spectre(x4, Fe, 1024);
nrm = @(f, X) (2 - (f == 0)) .* abs(X) / N4;     % amplitude : x2 sauf pour le continu
Aa = nrm(fa, Xa); Ab = nrm(fb, Xb); Ac = nrm(fc, Xc);
subplot(3,1,1); stem(fa(fa>=0), Aa(fa>=0), 'markersize', 3); grid on; xlim([0 200]); ylim([0 5.5]);
title(sprintf('x_4 sans zéros : %d points, pas %g Hz', N4, Fe/N4)); xlabel('f (Hz)');
subplot(3,1,2); stem(fb(fb>=0), Ab(fb>=0), 'r', 'markersize', 3); grid on; xlim([0 200]); ylim([0 5.5]);
title(sprintf('x_5 = x_4 complété par des zéros : 2^%d = %d points, pas %.2f Hz', p, 2^p, Fe/2^p)); xlabel('f (Hz)');
subplot(3,1,3); plot(fc(fc>=0), Ac(fc>=0), 'g'); hold on; stem(fb(fb>=0), Ab(fb>=0), 'r', 'markersize', 3); grid on; xlim([0 200]); ylim([0 5.5]);
title('Comparaison avec 1024 points (enveloppe = TFTD de x_4)'); xlabel('f (Hz)');
sauver(h, 'fig6_zero_padding');
[m, im] = max(2*abs(Xb(fb > 50))/N4); fbb = fb(fb > 50); fprintf('x5 : raie max %.3f à %.2f Hz\n', m, fbb(im));
[m, im] = max(2*abs(Xc(fc > 50))/N4); fcc = fc(fc > 50); fprintf('1024 pts : raie max %.3f à %.2f Hz\n', m, fcc(im));
```

### `puissance2_sup.m`

```matlab
function p = puissance2_sup(N)
% Q11 : renvoie le plus petit p tel que 2^p dépasse N (équivalent de nextpow2, en strict)
  p = 0;
  while 2^p <= N
    p = p + 1;
  end
end
```

### `spectre.m`

```matlab
function [f, X] = spectre(x, Fe, Nfft)
% TFD centrée (fftshift) et axe des fréquences
  if nargin < 3, Nfft = length(x); end
  X = fftshift(fft(x, Nfft));
  f = (-Nfft/2 : Nfft/2 - 1) * Fe / Nfft;
end
```

### `trace_tfd.m`

```matlab
function trace_tfd(x, Fe, nom, ttl)
% Parties réelle et imaginaire (subplot 2 lignes) + spectre d'amplitude (fenêtre séparée)
  [f, X] = spectre(x, Fe); N = length(x);
  h = figure('position', [0 0 850 600]);
  subplot(2,1,1); stem(f, real(X), 'b', 'markersize', 3); grid on; xlabel('f (Hz)'); ylabel('Re\{X(f)\}');
  title(['Partie réelle de la TFD - ' ttl]);
  subplot(2,1,2); stem(f, imag(X), 'r', 'markersize', 3); grid on; xlabel('f (Hz)'); ylabel('Im\{X(f)\}');
  title(['Partie imaginaire de la TFD - ' ttl]); sauver(h, [nom '_re_im']);
  h = figure('position', [0 0 850 600]);
  subplot(2,1,1); stem(f, abs(X), 'k', 'markersize', 3); grid on; xlabel('f (Hz)'); ylabel('|X(f)|');
  title(['Spectre d''amplitude brut |X(f)| - ' ttl]);
  A = abs(X) / N; A(f ~= 0) = 2 * A(f ~= 0);            % normalisation -> amplitudes réelles
  subplot(2,1,2); stem(f(f >= 0), A(f >= 0), 'm', 'markersize', 3); grid on; xlabel('f (Hz)'); ylabel('amplitude');
  title('Spectre normalisé (|X|/N, x2 hors continu, f \geq 0)'); sauver(h, [nom '_amplitude']);
end
```
