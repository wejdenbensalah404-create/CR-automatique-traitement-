# TP2 : Convolution des signaux numériques

| | |
|---|---|
| **Étudiante** | Wejden Ben Salah |
| **Filière / Niveau** | Informatique Industrielle et Automatique (IIA), 3ème année |
| **Matière** | Traitement Numérique du Signal (TNS) |
| **Établissement** | INSAT |
| **Année universitaire** | 2026-2027 |

📄 [Version Word du compte rendu](CR_TNS_TP2_Wejden_Ben_Salah.docx) · 💻 [Code](code/)

---

## 1. Objectif

Programmer la **convolution linéaire** et la **convolution circulaire** de deux suites numériques, d'abord directement (renversement avec `fliplr` puis glissement), puis par **FFT**. Les résultats sont vérifiés par le calcul analytique, et on compare les deux convolutions.

## 2. Manipulation

Quatre routines Matlab (dossier [`code/`](code/)) et un script principal [`tp2_convolution.m`](code/tp2_convolution.m) :

**Convolution linéaire directe** : $y(n) = \sum_m x(m)\,g(n-m)$, longueur $N+M-1$.

```matlab
function y = conv_lineaire(x, g)
  N = length(x); M = length(g); L = N + M - 1;
  gr = fliplr(g);                                  % g(-m)
  xp = [zeros(1, M-1) x zeros(1, M-1)];            % zéros de part et d'autre
  y = zeros(1, L);
  for n = 0:L-1
    y(n+1) = sum(xp(n+1 : n+M) .* gr);             % g renversé glisse sur x
  end
end
```

**Convolution linéaire par FFT** : on complète les deux suites par des zéros jusqu'à $N+M-1$ points, puis $y = \mathrm{TFD}^{-1}\{X \cdot G\}$.

```matlab
function y = conv_lineaire_fft(x, g)
  L = length(x) + length(g) - 1;
  X = fft([x zeros(1, L - length(x))]);
  G = fft([g zeros(1, L - length(g))]);
  y = real(ifft(X .* G));
end
```

**Convolution circulaire directe** : $y(m) = \sum_{n=0}^{N-1} x(n)\,g(\langle m-n\rangle_N)$.

```matlab
function y = conv_circulaire(x, g)
  N = length(x);
  gr = fliplr(g);
  y = zeros(1, N);
  for m = 0:N-1
    h = circshift(gr, [0, m + 1]);                 % h(n) = g(<m-n>_N)
    y(m+1) = sum(x .* h);
  end
end
```

**Convolution circulaire par FFT** (sans zéro-padding) :

```matlab
function y = conv_circulaire_fft(x, g)
  y = real(ifft(fft(x) .* fft(g)));
end
```

> **Remarque sur le Programme 02 du fascicule** : dans la boucle, l'itération $k = 0$ écrit `y(1)`, puis $k = 1$ écrit aussi `y(1)` (`y(k)`), ce qui écrase le premier résultat, et la boucle va jusqu'à `length(x)` (11 itérations pour 10 points). La routine ci-dessus corrige ces indices avec `circshift`.

## 3. Résultats

### Partie A : convolution linéaire

**Q1-Q2.** $x(n) = 1$ pour $0 \le n \le 9$ ($N = 10$) et $g(n) = 0.7^n$ pour $0 \le n \le 19$ ($M = 20$).

**Calcul analytique.** $y(n) = \sum_{m} 0.7^{\,n-m}$ pour $m$ tel que $0 \le m \le 9$ et $0 \le n-m \le 19$ :

$$y(n) = \begin{cases} \dfrac{1-0.7^{n+1}}{0.3} & 0 \le n \le 9 \\[2mm] 0.7^{\,n-9}\,\dfrac{1-0.7^{10}}{0.3} & 10 \le n \le 19 \\[2mm] \dfrac{0.7^{\,n-9}-0.7^{20}}{0.3} & 20 \le n \le 28 \end{cases}$$

![conv x g](figures/fig1_conv_lineaire_x_g.png)

*Figure 1 : x(n), g(n) et y(n) par la routine directe, la routine FFT et l'expression analytique.*

![glissement](figures/fig2_principe_glissement.png)

*Figure 2 : principe du calcul : g(n−m) renversé glisse sous x(m) ; y(n) est la somme des produits.*

**Q3.** La longueur obtenue est **29 = N + M − 1 = 10 + 20 − 1**. Les trois méthodes coïncident à $10^{-15}$ près (précision machine). Le maximum $y(9) = \frac{1-0.7^{10}}{0.3} = 3.2392$ est atteint quand toute la partie significative de $g$ est sous la porte $x$.

**Q4.** La routine FFT donne le même résultat (écart $9.9 \cdot 10^{-16}$).

**Q5. Calcul analytique pour $f(n) = e^{0.1n}$ ($N = 3$) et $h(n) = e^{-0.1n}$ ($M = 6$).**

> Le fascicule écrit « $0 \le n \le M-1$ » pour les deux suites ; on a pris $f$ de longueur $N = 3$ et $h$ de longueur $M = 2N = 6$, ce qui correspond aux paramètres indiqués.

$$y(n) = \sum_{m=m_1}^{m_2} e^{0.1m}\,e^{-0.1(n-m)} = e^{-0.1n}\sum_{m=m_1}^{m_2} e^{0.2m} = e^{-0.1n}\,\frac{e^{0.2(m_2+1)} - e^{0.2m_1}}{e^{0.2}-1}$$

avec $m_1 = \max(0, n-5)$ et $m_2 = \min(n, 2)$, pour $0 \le n \le 7$.

**Q6.**

| $n$ | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| Analytique | 1.0000 | 2.0100 | 3.0401 | 2.7508 | 2.4891 | 2.2522 | 1.4891 | 0.7408 |
| Routine directe | 1.0000 | 2.0100 | 3.0401 | 2.7508 | 2.4891 | 2.2522 | 1.4891 | 0.7408 |
| Routine FFT | 1.0000 | 2.0100 | 3.0401 | 2.7508 | 2.4891 | 2.2522 | 1.4891 | 0.7408 |

Longueur : **8 = 3 + 6 − 1**.

![conv f h](figures/fig3_conv_lineaire_f_h.png)

*Figure 3 : convolution linéaire de f(n) et h(n).*

### Partie B : convolution circulaire

**Q1-Q3.** $x(n) = 1$ et $g(n) = 0.7^n$ sur $N = M = 10$ points.

Comme $x(n) = 1$ pour tout $n$, chaque terme vaut $g(\langle m-n\rangle_{10})$ et la somme parcourt **toutes** les valeurs de $g$ quelle que soit $m$ :

$$y(m) = \sum_{k=0}^{9} 0.7^k = \frac{1-0.7^{10}}{0.3} = 3.2392 \quad \forall m$$

![conv circ x g](figures/fig4_conv_circulaire_x_g.png)

*Figure 4 : convolution linéaire (19 points) et circulaire (10 points) de x et g.*

Routine directe et routine FFT donnent 3.2392 pour les 10 valeurs (écart $4 \cdot 10^{-16}$). La longueur du résultat est **N = 10**.

**Q4. Calcul analytique pour $f(n) = e^{0.1n}$, $h(n) = e^{-0.1n}$, $N = M = 3$** :

$$y(m) = \sum_{n=0}^{2} e^{0.1n}\,e^{-0.1\langle m-n\rangle_3}$$

- $m = 0$ : $1 + e^{0.1}e^{-0.2} + e^{0.2}e^{-0.1} = 1 + e^{-0.1} + e^{0.1} = 3.0100$
- $m = 1$ : $e^{-0.1} + e^{0.1} + e^{0.2}e^{-0.2} = 3.0100$
- $m = 2$ : $e^{-0.2} + 1 + e^{0.2} = 3.0401$

**Q6.**

| $m$ | 0 | 1 | 2 |
|---|---|---|---|
| Analytique | 3.0100 | 3.0100 | 3.0401 |
| Routine directe | 3.0100 | 3.0100 | 3.0401 |
| Routine FFT | 3.0100 | 3.0100 | 3.0401 |

![conv circ f h](figures/fig5_conv_circulaire_f_h.png)

*Figure 5 : convolution linéaire (5 points) et circulaire (3 points) de f et h.*

## 4. Interprétation

- **Longueur** : la convolution linéaire de deux suites de longueurs $N$ et $M$ a $N+M-1$ échantillons (29 puis 8). La convolution circulaire sur $N$ points en a **N** (10 puis 3).
- **Lien entre les deux** : la convolution circulaire est la convolution linéaire **repliée modulo N**. Les échantillons qui dépassent $N-1$ reviennent s'ajouter au début. Pour $f$ et $h$ : linéaire = [1, 2.0100, 3.0401, 2.0100, 1], et circulaire = [1 + 2.0100, 2.0100 + 1, 3.0401] = [3.0100, 3.0100, 3.0401]. Pour $x$ et $g$, la queue de la convolution linéaire remplit exactement le début et toutes les valeurs deviennent égales à 3.2392.
- **FFT** : le produit de deux TFD sur $N$ points correspond à une convolution **circulaire**. Pour obtenir la convolution **linéaire** par FFT, il faut compléter les suites par des zéros jusqu'à au moins $N+M-1$ points, sinon on obtient une convolution circulaire.
- **Coût** : la méthode directe demande environ $N \cdot M$ multiplications. La FFT demande environ $3L\log_2 L$ ($L = N+M-1$), ce qui est beaucoup plus rapide pour les longues suites (filtrage RIF de longs signaux).

## 5. Conclusion

Les routines directes (renversement `fliplr` + glissement) et les routines FFT donnent des résultats identiques entre eux et au calcul analytique, à la précision machine près. La convolution linéaire de suites de longueurs $N$ et $M$ fait $N+M-1$ points. La convolution circulaire sur $N$ points en fait $N$ et correspond à la convolution linéaire repliée modulo $N$. La FFT réalise naturellement une convolution circulaire. Pour calculer une convolution linéaire, donc un filtrage, par FFT, il faut ajouter des zéros jusqu'à $N+M-1$ points.

## Annexe : programmes Matlab

Tous les programmes sont dans le dossier `code/` et s'exécutent sous MATLAB (ou GNU Octave avec les packages `signal` et `control`). Les fonctions communes `init_tp.m`, `sauver.m` et `stepinfo.m` (version de secours pour Octave) sont dans `outils/` à la racine du dépôt.

### `tp2_convolution.m`

```matlab
% TNS - TP2 : Convolution des signaux numériques
% Wejden Ben Salah - INSAT IIA
clear; close all; clc;
addpath('../../../outils'); init_tp;

%% ===== A. Convolution linéaire : x = 1 (N=10), g = 0.7^n (M=20) =====
N = 10; M = 2*N;
x = ones(1, N); g = 0.7.^(0:M-1);
y  = conv_lineaire(x, g);            % Q1-Q2
yf = conv_lineaire_fft(x, g);        % Q4
% expression analytique
n = 0:N+M-2; ya = zeros(size(n));
for k = 1:numel(n)
  nn = n(k);
  if nn <= N-1,      ya(k) = (1 - 0.7^(nn+1)) / 0.3;
  elseif nn <= M-1,  ya(k) = 0.7^(nn-N+1) * (1 - 0.7^N) / 0.3;
  else               ya(k) = (0.7^(nn-N+1) - 0.7^M) / 0.3; end
end
fprintf('A : longueur y = %d, N+M-1 = %d\n', length(y), N+M-1);
fprintf('    écart routine/conv = %.1e, routine/fft = %.1e, routine/analytique = %.1e\n', ...
        max(abs(y - conv(x, g))), max(abs(y - yf)), max(abs(y - ya)));
fprintf('    max y = %.4f en n = %d\n', max(y), n(y == max(y)));
h = figure('position', [0 0 800 700]);
subplot(3,1,1); stem(0:N-1, x, 'k', 'filled'); xlim([-1 N+M]); grid on; title('x(n) = 1, 0 \leq n \leq 9'); xlabel('n');
subplot(3,1,2); stem(0:M-1, g, 'b', 'filled'); xlim([-1 N+M]); grid on; title('g(n) = 0.7^n, 0 \leq n \leq 19'); xlabel('n');
subplot(3,1,3); stem(n, y, 'bo'); hold on; stem(n, yf, 'rs'); plot(n, ya, 'g-'); xlim([-1 N+M]); grid on;
title(sprintf('y(n) = x(n) * g(n), longueur %d = N+M-1', length(y))); xlabel('n');
legend('routine directe (fliplr)', 'routine FFT', 'expression analytique', 'location', 'northeast');
sauver(h, 'fig1_conv_lineaire_x_g');
% illustration du glissement (étapes n = 4 et n = 14)
h = figure('position', [0 0 800 500]); gr = fliplr(g);
for i = 1:2
  nl = [4 14]; nn = nl(i); subplot(2,1,i);
  stem(0:N-1, x, 'k*'); hold on; stem(nn - (M-1:-1:0), gr, 'ro'); grid on; xlim([-20 30]);
  title(sprintf('n = %d : g(n-m) glissé sous x(m), y(%d) = %.4f', nn, nn, y(nn+1))); xlabel('m');
end
legend('x(m)', 'g(n-m)'); sauver(h, 'fig2_principe_glissement');

%% ===== A5-A6. f(n) = exp(0.1n) (N=3), h(n) = exp(-0.1n) (M=6) =====
N = 3; M = 2*N; f = exp(0.1*(0:N-1)); hh = exp(-0.1*(0:M-1));
yl = conv_lineaire(f, hh); ylf = conv_lineaire_fft(f, hh); n2 = 0:N+M-2;
ya2 = zeros(size(n2));
for k = 1:numel(n2)
  m1 = max(0, n2(k) - (M-1)); m2 = min(n2(k), N-1);
  ya2(k) = exp(-0.1*n2(k)) * (exp(0.2*(m2+1)) - exp(0.2*m1)) / (exp(0.2) - 1);
end
fprintf('A6 : longueur = %d (N+M-1 = %d)\n', length(yl), N+M-1);
fprintf('  n   analytique  directe   FFT\n'); fprintf('  %d   %.4f     %.4f    %.4f\n', [n2; ya2; yl; ylf]);
h = figure('position', [0 0 800 700]);
subplot(3,1,1); stem(0:N-1, f, 'k', 'filled'); xlim([-1 9]); grid on; title('f(n) = e^{0.1n}, 0 \leq n \leq 2'); xlabel('n');
subplot(3,1,2); stem(0:M-1, hh, 'b', 'filled'); xlim([-1 9]); grid on; title('h(n) = e^{-0.1n}, 0 \leq n \leq 5'); xlabel('n');
subplot(3,1,3); stem(n2, yl, 'bo'); hold on; stem(n2, ylf, 'rs'); plot(n2, ya2, 'g-'); xlim([-1 9]); grid on;
title(sprintf('y(n) = f(n) * h(n), longueur %d', length(yl))); xlabel('n'); legend('directe', 'FFT', 'analytique');
sauver(h, 'fig3_conv_lineaire_f_h');

%% ===== B. Convolution circulaire : x = 1, g = 0.7^n, N = M = 10 =====
N = 10; x = ones(1, N); g = 0.7.^(0:N-1);
yc = conv_circulaire(x, g); ycf = conv_circulaire_fft(x, g);
fprintf('B : longueur = %d ; valeurs = ', length(yc)); fprintf('%.4f ', yc); fprintf('\n');
fprintf('    théorie sum(g) = (1-0.7^10)/0.3 = %.4f ; écart FFT = %.1e\n', (1 - 0.7^10)/0.3, max(abs(yc - ycf)));
ylin = conv(x, g); ywrap = ylin(1:N); ywrap(1:N-1) = ywrap(1:N-1) + ylin(N+1:end);
fprintf('    linéaire repliée modulo N = '); fprintf('%.4f ', ywrap); fprintf('\n');
h = figure('position', [0 0 800 500]);
subplot(2,1,1); stem(0:2*N-2, ylin, 'k'); grid on; xlim([-1 20]); title('Convolution linéaire x*g (19 points)'); xlabel('n');
subplot(2,1,2); stem(0:N-1, yc, 'bo'); hold on; stem(0:N-1, ycf, 'rs'); grid on; xlim([-1 20]); ylim([0 4]);
title(sprintf('Convolution circulaire sur N = 10 points : y(m) = %.4f pour tout m', yc(1))); xlabel('m');
legend('routine directe', 'routine FFT', 'location', 'east'); sauver(h, 'fig4_conv_circulaire_x_g');

%% ===== B4-B6. f(n) = exp(0.1n), h(n) = exp(-0.1n), N = M = 3 =====
N = 3; f = exp(0.1*(0:N-1)); hh = exp(-0.1*(0:N-1));
yc2 = conv_circulaire(f, hh); ycf2 = conv_circulaire_fft(f, hh);
ya_c = [1 + exp(-0.1) + exp(0.1), 1 + exp(-0.1) + exp(0.1), 1 + exp(-0.2) + exp(0.2)];
yl2 = conv(f, hh);
fprintf('B6 : circulaire directe = '); fprintf('%.4f ', yc2); fprintf('\n     FFT = '); fprintf('%.4f ', ycf2);
fprintf('\n     analytique = '); fprintf('%.4f ', ya_c); fprintf('\n     linéaire (5 pts) = '); fprintf('%.4f ', yl2); fprintf('\n');
h = figure('position', [0 0 800 500]);
subplot(2,1,1); stem(0:4, yl2, 'k'); grid on; xlim([-1 5]); title('Convolution linéaire f*h (5 points)'); xlabel('n');
subplot(2,1,2); stem(0:2, yc2, 'bo'); hold on; stem(0:2, ycf2, 'rs'); plot(0:2, ya_c, 'g*', 'markersize', 10); grid on; xlim([-1 5]);
title('Convolution circulaire f \otimes h sur N = 3 points'); xlabel('m'); legend('directe', 'FFT', 'analytique', 'location', 'southeast');
sauver(h, 'fig5_conv_circulaire_f_h');
```

### `conv_circulaire.m`

```matlab
function y = conv_circulaire(x, g)
% Convolution circulaire sur N points : y(m) = sum_n x(n) g(<m-n>_N)
  N = length(x); assert(length(g) == N, 'les deux suites doivent avoir la même longueur');
  gr = fliplr(g);                                  % g(<-n>) à une rotation près
  y = zeros(1, N);
  for m = 0:N-1
    h = circshift(gr, [0, m + 1]);                 % h(n) = g(<m-n>_N)
    y(m+1) = sum(x .* h);
  end
end
```

### `conv_circulaire_fft.m`

```matlab
function y = conv_circulaire_fft(x, g)
% Convolution circulaire par FFT (pas de zéro-padding)
  y = real(ifft(fft(x) .* fft(g)));
end
```

### `conv_lineaire.m`

```matlab
function y = conv_lineaire(x, g)
% Convolution linéaire directe y(n) = sum_m x(m) g(n-m), avec renversement par fliplr
  N = length(x); M = length(g); L = N + M - 1;
  gr = fliplr(g);                                  % g(-m)
  xp = [zeros(1, M-1) x zeros(1, M-1)];            % zéros de part et d'autre
  y = zeros(1, L);
  for n = 0:L-1
    y(n+1) = sum(xp(n+1 : n+M) .* gr);             % on fait glisser g renversé sur x
  end
end
```

### `conv_lineaire_fft.m`

```matlab
function y = conv_lineaire_fft(x, g)
% Convolution linéaire par FFT : zéro-padding à N+M-1 puis produit des TFD
  L = length(x) + length(g) - 1;
  X = fft([x zeros(1, L - length(x))]);
  G = fft([g zeros(1, L - length(g))]);
  y = real(ifft(X .* G));
end
```
