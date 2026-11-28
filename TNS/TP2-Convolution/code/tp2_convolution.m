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
