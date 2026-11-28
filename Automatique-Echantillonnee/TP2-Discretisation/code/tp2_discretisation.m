% TP2 Automatique échantillonnée - Discrétisation d'un signal à temps continu
% Wejden Ben Salah - INSAT IIA
clear; close all; clc;
addpath('../../../outils'); init_tp;

%% ===== II. Effet de la période d'échantillonnage (sinus 1 rad/s + ZOH) =====
t  = 0:1e-3:20;  x = sin(t);
Tl = [0.1 0.5 1 2];
h = figure('position', [0 0 900 700]);
for k = 1:numel(Tl)
  T = Tl(k); tk = 0:T:20; xk = sin(tk);
  subplot(2, 2, k); plot(t, x, 'b'); hold on; stairs(tk, xk, 'r'); grid on;
  xlabel('t (s)'); title(sprintf('T = %.1f s', T)); axis([0 20 -1.3 1.3]);
  if k == 1, legend('sin(t)', 'sortie ZOH', 'location', 'southwest'); end
  err(k) = max(abs(interp1(tk, xk, t, 'previous', 'extrap') - x));
end
sauver(h, 'fig1_zoh_sinus_variation_T');
fprintf('Erreur max signal bloqué / sinus : '); fprintf('T=%.1f : %.3f  ', [Tl; err]); fprintf('\n');

%% ===== III. Système G(s) = 9/(s+9) =====
G = tf(9, [1 9])                         % Q1
p = pole(G), z = zero(G)                 % Q2
rlocus(G);                               % commande demandée (affiche le lieu)
Kl = 0:0.01:5; pl = -9 - 9*Kl;           % pôle de la BF de K.G : s = -9(1+K)
h = figure; plot(pl, 0*pl, 'b', 'linewidth', 2); hold on; plot(-9, 0, 'rx', 'markersize', 12, 'linewidth', 2);
plot(-9*(1+[1 2 4]), [0 0 0], 'k^'); text(-18, 0.15, 'K=1'); text(-27, 0.15, 'K=2'); text(-45, 0.15, 'K=4');
grid on; axis([-60 5 -1 1]); xlabel('Axe réel'); ylabel('Axe imaginaire');
legend('lieu des racines', 'pôle de G(s) : -9', 'location', 'northwest');
title('Lieu des racines de G(s) = 9/(s+9)');
sauver(h, 'fig2_rlocus_G');
Gzpk = zpk([], -9, 9)                    % Q3 bloc Zero-Pole : zéros [], pôles -9, gain 9
h = figure; pzmap(G); grid on; title('Pôles et zéros de G(s) (bloc Zero-Pole)');
axis([-10 1 -1 1]); sauver(h, 'fig3_pzmap_G');

T  = 0.1;  a = exp(-9*T);
Gz = c2d(G, T, 'zoh')                    % Q4 : (1-e^{-9T})/(z-e^{-9T})
fprintf('a = e^{-9T} = %.4f ; 1-a = %.4f\n', a, 1-a);

% Q6 : sans bloqueur -> invariance impulsionnelle (c2d 'impulse' de MATLAB = T*Z{G(s)})
Gimp = tf(T*9*[1 0], [1 -a], T)          % = T*9z/(z-a), identique à c2d(G,T,'impulse') sous MATLAB
tc = 0:1e-3:1;  yc = step(G, tc);
[yz, tz] = step(Gz, 1);  [yi, ti] = step(Gimp, 1);
h = figure; plot(tc, yc, 'b'); hold on; stairs(tz, yz, 'r'); stairs(ti, yi, 'g'); grid on;
xlabel('t (s)'); ylabel('s(t)'); ylim([0 1.7]);
legend('continu G(s)', 'avec B0 (zoh)', 'sans B0 (impulse)', 'location', 'east');
title(sprintf('Réponse indicielle avec et sans bloqueur (T = %.2f s)', T));
sauver(h, 'fig4_G_avec_sans_bloqueur_T01');
fprintf('Valeurs finales : continu %.3f, zoh %.3f, impulse %.3f\n', dcgain(G), dcgain(Gz), dcgain(Gimp));
% influence de T sur l'écart sans bloqueur
Ts = [0.2 0.1 0.05 0.01];
for k = 1:numel(Ts)
  ak = exp(-9*Ts(k));
  fprintf('T=%.2f : gain statique zoh = %.3f ; sans B0 = %.3f\n', Ts(k), 1, 9*Ts(k)/(1-ak));
end
T2 = 0.01; Gz2 = c2d(G, T2, 'zoh'); a2 = exp(-9*T2); Gimp2 = tf(T2*9*[1 0], [1 -a2], T2);
[yz2, tz2] = step(Gz2, 1); [yi2, ti2] = step(Gimp2, 1);
h = figure; plot(tc, yc, 'b'); hold on; stairs(tz2, yz2, 'r--'); stairs(ti2, yi2, 'g'); grid on;
xlabel('t (s)'); ylim([0 1.2]); legend('continu', 'avec B0', 'sans B0', 'location', 'southeast');
title('Même comparaison avec T = 0.01 s'); sauver(h, 'fig5_G_avec_sans_bloqueur_T001');

%% ===== IV. Moteur à courant continu =====
L = 0.011; R = 0.8; J = 0.2; f = 1e-2; kem = 1.91; kc = 1.91; U = 200;
Elec = tf(1, [L R]); Meca = tf(1, [J f]);
Gm = feedback(kc * Elec * Meca, kem)     % Q1 : Omega/U (Cr = 0)
pm = pole(Gm), K0 = dcgain(Gm)
[wn, zeta] = damp(Gm)
Tm  = 0.01;
Gmz = c2d(Gm, Tm, 'zoh')                 % Q2
pz  = pole(Gmz)
% sans bloqueur (invariance impulsionnelle, convention MATLAB)
[r, pp, kk] = residue(Gm.num{1}, Gm.den{1});
zp = exp(pp * Tm);
numi = Tm * (r(1) * conv([1 0], [1 -zp(2)]) + r(2) * conv([1 0], [1 -zp(1)]));
Gmi = tf(real(numi), real(poly(zp)), Tm)
tc = 0:1e-4:0.3;  yc = U * step(Gm, tc);
[yz, tz] = step(U * Gmz, 0.3); [yi, ti] = step(U * Gmi, 0.3);
h = figure; plot(tc, yc, 'b'); hold on; stairs(tz, yz, 'r'); stairs(ti, yi, 'g'); grid on;
xlabel('t (s)'); ylabel('\Omega (rad/s)');
legend('continu', 'avec B0 (T=10 ms)', 'sans B0 (T=10 ms)', 'location', 'southeast');
title('MCC : réponse à un échelon U = 200 V'); sauver(h, 'fig6_MCC_avec_sans_bloqueur');
fprintf('Omega final : continu %.2f, zoh %.2f, sans B0 %.2f rad/s\n', U*K0, U*dcgain(Gmz), U*dcgain(Gmi));
S = stepinfo(yc, tc, U*K0, 'SettlingTimeThreshold', 0.05)
% courant d'induit (pic de démarrage)
Gi = feedback(Elec, kc * Meca * kem);    % I/U
ic = U * step(Gi, tc); fprintf('Courant max au démarrage : %.1f A\n', max(ic));
% effet de la période d'échantillonnage sur le MCC
h = figure; plot(tc, yc, 'b', 'linewidth', 2); hold on; Tm_l = [0.005 0.02 0.05]; c = 'rgm';
for k = 1:3
  [yk, tk] = step(U * c2d(Gm, Tm_l(k), 'zoh'), 0.3); stairs(tk, yk, c(k));
end
grid on; xlabel('t (s)'); ylabel('\Omega (rad/s)'); title('MCC discrétisé avec B0 pour différents T');
legend('continu', 'T = 5 ms', 'T = 20 ms', 'T = 50 ms', 'location', 'southeast');
sauver(h, 'fig7_MCC_variation_T');
