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
