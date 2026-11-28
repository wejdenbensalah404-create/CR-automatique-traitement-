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
