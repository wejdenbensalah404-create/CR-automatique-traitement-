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
