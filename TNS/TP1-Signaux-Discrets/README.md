# TP1 : Signaux discrets

| | |
|---|---|
| **Étudiante** | Wejden Ben Salah |
| **Filière / Niveau** | Informatique Industrielle et Automatique (IIA), 3ème année |
| **Matière** | Traitement Numérique du Signal (TNS) |
| **Établissement** | INSAT |
| **Année universitaire** | 2026-2027 |

📄 [Version Word du compte rendu](CR_TNS_TP1_Wejden_Ben_Salah.docx) · 💻 [Code](code/)

---

## 1. Objectif

- Générer, additionner et afficher des signaux sous Matlab (`cos`, `sign`, `plot`, `subplot`, `axis`) et vérifier la période d'une somme de signaux périodiques.
- Étudier l'**échantillonnage** d'une sinusoïde et le **repliement spectral** (théorème de Shannon).
- Étudier la **quantification** uniforme et le **rapport signal sur bruit de quantification**.

## 2. Manipulation

Tout le TP est dans le script [`tp1_signaux_discrets.m`](code/tp1_signaux_discrets.m).

| Partie | Signal | Paramètres |
|---|---|---|
| 1.1 | $x_1(t) = \cos(2\pi t/5)$, $x_2(t) = \mathrm{sign}(\sin(2\pi t/3))$, $x_3 = x_1 + x_2$ | `t = 0:0.01:30` |
| 1.2 | $x(t) = \sin(2\pi f_0 t)$, $f_0 = 1$ kHz | $t_{max} = 20$ ms, pas 20 µs, $f_e$ = 4, 2, 1.1, 0.9 kHz |
| 1.3 | même sinus | $f_e = 2 f_n$, quantificateur uniforme $N$ = 64 et 256 niveaux |

Quantificateur utilisé (linéaire, *mid-rise*, pleine échelle $[-1, 1]$, sans saturation) :

$$q = \frac{2}{N}, \qquad x_q[n] = q\left\lfloor \frac{x[n]}{q}\right\rfloor + \frac{q}{2}$$

## 3. Résultats

### 1.1 Opérations sur les signaux discrets

**Q1-Q2.** Cosinus de période 5 s et signal carré de période 3 s (fenêtre d'amplitude $[-1.5, 1.5]$ avec `axis`) :

![cosinus](figures/fig1_cosinus.png)

*Figure 1 : x₁(t), cosinus de période 5 s.*

![carré](figures/fig2_carre.png)

*Figure 2 : x₂(t), signal carré de période 3 s.*

**Q3. Somme et période résultante.**

![somme](figures/fig3_somme.png)

*Figure 3 : x₃ = x₁ + x₂, le motif se répète toutes les 15 s.*

Vérification numérique de $x_3(t+P) = x_3(t)$ :

| $P$ testée | 3 s | 5 s | **15 s** |
|---|---|---|---|
| $\max\lvert x_3(t+P) - x_3(t)\rvert$ | 1.90 | 2.00 | **7.7·10⁻¹⁵ (≈ 0)** |

La période de $x_3$ est bien $\mathrm{PPCM}(5, 3) = 15$ s.

**Q4. Affichage avec `subplot`.**

![subplot](figures/fig4_subplot_trois_signaux.png)

*Figure 4 : les trois signaux dans la même fenêtre.*

### 1.2 Échantillonnage

**Q1-Q2.** Signal analogique (approximé par un pas de 20 µs) et signaux échantillonnés $x[n] = \sin(2\pi f_0 n / f_e)$ :

![échantillonnage](figures/fig5_echantillonnage_subplot.png)

*Figure 5 : x(t) puis x[n] pour fe = 4 kHz, 2 kHz, 1.1 kHz et 0.9 kHz (en pointillés bleus : le sinus de 100 Hz que l'on « voit » à travers les échantillons).*

**Q3.** Spectres obtenus avec `freqz(x, 1, 2048, fe)` :

![spectres](figures/fig6_spectres_freqz.png)

*Figure 6 : spectres d'amplitude des signaux échantillonnés.*

**Q4. Observations.**

| $f_e$ | $f_e/f_0$ | Shannon ($f_e > 2f_0$) | Fréquence observée | Remarque |
|---|---|---|---|---|
| 4 kHz | 4 | respecté | **1000 Hz** | 4 échantillons/période : 0, 1, 0, −1 |
| 2 kHz | 2 | cas limite | — | **tous les échantillons valent 0** ($\sin(\pi n) = 0$) |
| 1.1 kHz | 1.1 | non respecté | **100 Hz** | repliement : $f_e - f_0 = 100$ Hz |
| 0.9 kHz | 0.9 | non respecté | **100 Hz** | repliement : $f_0 - f_e = 100$ Hz, sinus **inversé** |

### 1.3 Quantification

**Q2.** La fréquence de Nyquist du signal (fréquence d'échantillonnage minimale) est :

$$f_n = 2 f_{max} = 2 f_0 = 2\ \text{kHz}$$

**Q3.** On échantillonne à $f_e = 2 f_n = 4$ kHz, soit 81 échantillons sur 20 ms.

**Q4.** Quantification sur $N = 64$ ($b = 6$ bits, $q = 0.03125$) et $N = 256$ ($b = 8$ bits, $q = 0.0078$) niveaux :

![quantification](figures/fig7_quantification.png)

*Figure 7 : échantillons, échantillons quantifiés et erreur de quantification (en pas q).*

**Q5.** Rapport signal sur bruit de quantification :

$$\mathrm{RSB} = 10\log_{10}\frac{P_{signal}}{P_{erreur}}, \qquad \mathrm{RSB}_{th} = 6.02\,b + 1.76\ \text{dB}$$

(formule théorique pour un sinus pleine échelle et une erreur uniforme sur $[-q/2, q/2]$, de puissance $q^2/12$).

| $N$ | $b$ | RSB théorique | RSB pratique ($f_e$ = 4 kHz) | RSB sur 1001 points (pas 20 µs) |
|---|---|---|---|---|
| 64 | 6 | 37.88 dB | **33.06 dB** | 36.06 dB |
| 256 | 8 | 49.92 dB | **45.10 dB** | 49.41 dB |

![RSB](figures/fig8_RSB_comparaison.png)

*Figure 8 : comparaison du RSB théorique et pratique.*

## 4. Interprétation

- **Période d'une somme** : $x_3$ est périodique de période $T$ seulement si $T$ est un multiple commun de 5 et de 3. La plus petite est le **PPCM = 15 s**. Si le rapport des périodes était irrationnel, la somme ne serait pas périodique.
- **$f_e$ = 4 kHz** : Shannon est respecté, le spectre présente un pic unique à 1 kHz. Le lobe autour du pic vient de la durée finie (fenêtre rectangulaire de 20 ms).
- **$f_e$ = 2 kHz** (cas limite $f_e = 2f_0$) : les échantillons tombent exactement sur les passages par zéro du sinus, donc le signal est **perdu**. Shannon exige une inégalité **stricte** $f_e > 2f_{max}$.
- **$f_e$ = 1.1 et 0.9 kHz** : sous-échantillonnage, il y a **repliement spectral** (aliasing). Le sinus de 1 kHz apparaît comme un sinus de **100 Hz** ($\lvert f_0 - k f_e\rvert$). Avec 0.9 kHz, il apparaît en plus en opposition de phase. On ne peut plus distinguer le vrai signal de son alias. En pratique, il faut un **filtre anti-repliement** avant l'échantillonneur.
- **Quantification** : chaque bit en plus apporte environ **6 dB** de RSB (+12 dB de 6 à 8 bits, ce qu'on retrouve en pratique : 45.10 − 33.06 = 12.04 dB).
- **Écart pratique / théorique (≈ 4.8 dB)** : à $f_e = 4f_0$, les échantillons ne prennent que 3 valeurs (0, 1, −1). Avec le quantificateur *mid-rise*, l'erreur vaut toujours $\pm q/2$ (figure 7), donc sa puissance est $q^2/4$ au lieu de $q^2/12$. On perd $10\log_{10}3 = 4.77$ dB, exactement l'écart mesuré. Le modèle théorique suppose une erreur **uniformément répartie**, ce qui demande un signal qui parcourt beaucoup de niveaux. Avec 1001 échantillons plus variés, le RSB pratique rejoint la théorie (49.41 dB contre 49.92 dB pour 8 bits).

## 5. Conclusion

Ce TP illustre les deux opérations de la conversion analogique-numérique. L'**échantillonnage** n'est fidèle que si $f_e > 2 f_{max}$ (strictement). Sinon, les hautes fréquences se replient et se confondent avec des basses fréquences ($f_0 = 1$ kHz vu comme 100 Hz), et il faut un filtre anti-repliement. La **quantification** ajoute un bruit dont la puissance dépend du pas $q$ : le RSB gagne environ 6 dB par bit (≈ 38 dB à 6 bits, ≈ 50 dB à 8 bits). La formule $6.02b + 1.76$ dB n'est valable que si l'erreur est uniformément répartie, ce que la simulation confirme : l'écart de 4.8 dB observé à 4 kHz vient du très petit nombre de valeurs distinctes prises par le signal.

## Annexe : programmes Matlab

Tous les programmes sont dans le dossier `code/` et s'exécutent sous MATLAB (ou GNU Octave avec les packages `signal` et `control`). Les fonctions communes `init_tp.m`, `sauver.m` et `stepinfo.m` (version de secours pour Octave) sont dans `outils/` à la racine du dépôt.

### `tp1_signaux_discrets.m`

```matlab
% TNS - TP1 : Signaux discrets, échantillonnage, quantification
% Wejden Ben Salah - INSAT IIA
clear; close all; clc;
addpath('../../../outils'); init_tp;

%% ===== 1.1 Opérations sur les signaux =====
t  = 0:0.01:30;
x1 = cos(2*pi*t/5);                 % Q1 : cosinus de période 5
x2 = sign(sin(2*pi*t/3));           % Q2 : carré de période 3
x3 = x1 + x2;                       % Q3 : somme
h = figure; plot(t, x1); grid on; xlabel('t (s)'); ylabel('x_1(t)'); title('Signal cosinus de période T_1 = 5 s'); sauver(h, 'fig1_cosinus');
h = figure; plot(t, x2); grid on; axis([0 30 -1.5 1.5]); xlabel('t (s)'); ylabel('x_2(t)'); title('Signal carré de période T_2 = 3 s'); sauver(h, 'fig2_carre');
h = figure; plot(t, x3); grid on; hold on; yl = [-2.5 2.5];
for k = 0:15:30, plot([k k], yl, 'r--'); end
xlabel('t (s)'); ylabel('x_3(t)'); ylim(yl); title('x_3 = x_1 + x_2 (pointillés : multiples de PPCM(5,3) = 15 s)'); sauver(h, 'fig3_somme');
% vérification de la période : x3(t+P) = x3(t) ?
for P = [3 5 15]
  d = round(P / 0.01);
  ok = abs(sin(2*pi*t(1:end-d)/3)) > 1e-6 & abs(sin(2*pi*t(1+d:end)/3)) > 1e-6;  % hors instants de saut du carré
  diffs = abs(x3(1+d:end) - x3(1:end-d)); e = max(diffs(ok));
  fprintf('Période testée P = %2d s : max|x3(t+P)-x3(t)| = %.2e\n', P, e);
end
fprintf('PPCM(5,3) = %d\n', lcm(5, 3));
h = figure('position', [0 0 800 800]);           % Q4 : subplot
subplot(3,1,1); plot(t, x1); grid on; xlabel('t (s)'); title('x_1(t) = cos(2\pi t/5)');
subplot(3,1,2); plot(t, x2); grid on; axis([0 30 -1.5 1.5]); xlabel('t (s)'); title('x_2(t) = sign(sin(2\pi t/3))');
subplot(3,1,3); plot(t, x3); grid on; xlabel('t (s)'); title('x_3(t) = x_1(t) + x_2(t), période 15 s');
sauver(h, 'fig4_subplot_trois_signaux');

%% ===== 1.2 Échantillonnage =====
T0 = 1e-3; f0 = 1/T0; tmax = 20e-3; dt = 20e-6;
t = 0:dt:tmax; x = sin(2*pi*f0*t);
fe = [4000 2000 1100 900];
h = figure('position', [0 0 900 1000]);
subplot(5,1,1); plot(t*1e3, x); grid on; title('x(t) = sin(2\pi f_0 t), f_0 = 1 kHz'); xlabel('t (ms)');
for k = 1:4
  n = 0:floor(tmax*fe(k)); tn = n/fe(k); xn{k} = sin(2*pi*f0*tn);
  subplot(5,1,k+1); plot(t*1e3, x, 'color', [0.75 0.75 0.75]); hold on; stem(tn*1e3, xn{k}, 'r', 'filled', 'markersize', 3);
  if fe(k) == 1100, plot(t*1e3, sin(2*pi*100*t), 'b--'); end
  if fe(k) == 900,  plot(t*1e3, -sin(2*pi*100*t), 'b--'); end
  grid on; ylim([-1.2 1.2]); xlabel('t (ms)'); title(sprintf('x[n], f_e = %g Hz', fe(k)));
  fprintf('fe = %4d Hz : %3d échantillons, max|x[n]| = %.2e\n', fe(k), numel(n), max(abs(xn{k})));
end
sauver(h, 'fig5_echantillonnage_subplot');
h = figure('position', [0 0 900 800]);
for k = 1:4
  [H, f] = freqz(xn{k}, 1, 2048, fe(k));
  subplot(4,1,k); plot(f, abs(H)); grid on; xlabel('f (Hz)'); ylabel('|X(f)|'); xlim([0 fe(k)/2]);
  [m, i] = max(abs(H)); title(sprintf('Spectre, f_e = %g Hz : pic à %.0f Hz (|X| max = %.2g)', fe(k), f(i), m));
end
sauver(h, 'fig6_spectres_freqz');

%% ===== 1.3 Quantification =====
fn = 2*f0;  fe = 2*fn;                       % fréquence de Nyquist et fe = 2 fn
fprintf('fn = %g Hz, fe = %g Hz\n', fn, fe);
n = 0:floor(tmax*fe); xs = sin(2*pi*f0*n/fe);
Nl = [64 256];
h = figure('position', [0 0 900 600]);
for k = 1:2
  N = Nl(k); b = log2(N); q = 2/N;           % pleine échelle [-1, 1]
  xq = q*floor(xs/q) + q/2;                  % quantificateur linéaire mid-rise
  xq = min(max(xq, -1 + q/2), 1 - q/2);      % reste dans les N niveaux
  e = xq - xs;
  RSB(k) = 10*log10(mean(xs.^2) / mean(e.^2));
  RSBth(k) = 6.02*b + 1.76;
  fprintf('N = %3d (b = %d bits), q = %.4f : RSB pratique = %.2f dB, théorique = %.2f dB\n', N, b, q, RSB(k), RSBth(k));
  % même quantificateur sur un signal "riche" (grille 20 us, 1001 points)
  xr = sin(2*pi*f0*(0:dt:tmax)); xrq = min(max(q*floor(xr/q) + q/2, -1+q/2), 1-q/2);
  RSBr(k) = 10*log10(mean(xr.^2) / mean((xrq - xr).^2));
  fprintf('           sur 1001 points (pas 20 us) : RSB = %.2f dB\n', RSBr(k));
  subplot(2,2,k); stem(n(1:12)/fe*1e3, xs(1:12), 'b'); hold on; stairs(n(1:12)/fe*1e3, xq(1:12), 'r'); grid on;
  xlabel('t (ms)'); title(sprintf('N = %d niveaux', N)); legend('x[n]', 'x_q[n]', 'location', 'southwest');
  subplot(2,2,k+2); stem(n, e/q); grid on; xlabel('n'); ylabel('e[n] / q'); ylim([-0.6 0.6]);
  title(sprintf('Erreur de quantification (en pas q = 2/%d)', N));
end
sauver(h, 'fig7_quantification');
h = figure; bar([RSBth; RSB; RSBr]'); grid on; set(gca, 'xticklabel', {'N = 64', 'N = 256'});
ylabel('RSB (dB)'); legend('théorique 6.02b+1.76', 'pratique (f_e = 4 kHz)', 'pratique (1001 points)', 'location', 'northwest');
title('Rapport signal sur bruit de quantification'); ylim([0 60]); sauver(h, 'fig8_RSB_comparaison');
```
