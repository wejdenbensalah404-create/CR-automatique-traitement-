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
