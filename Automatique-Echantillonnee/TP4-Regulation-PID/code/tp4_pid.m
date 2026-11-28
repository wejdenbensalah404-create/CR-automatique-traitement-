% TP4 Automatique - Asservissement des systèmes continus par régulateur PID
% Wejden Ben Salah - INSAT IIA
clear; close all; clc;
addpath('../../../outils'); init_tp;

%% ===== III. Réservoir =====
G = tf(12.5, [50 1]); E = 2; t = 0:0.01:80;
% sans régulateur : boucle ouverte et boucle fermée à retour unitaire
afficher('Reservoir BO (Qe=2)', mesures(G, t, E));
S0 = mesures(feedback(G, 1), t, E); afficher('Reservoir BF sans PID', S0);
h = figure; plot(t, E * step(G, t), 'g', t, E * step(feedback(G, 1), t), 'b', t, E + 0*t, 'k--'); grid on;
xlabel('t (s)'); ylabel('H (m)'); legend('boucle ouverte', 'boucle fermée sans PID', 'consigne 2 m', 'location', 'east');
title('Réservoir sans régulateur'); sauver(h, 'fig1_reservoir_sans_PID');

trace_famille(G, [1 0 0; 5 0 0; 20 0 0], 0:0.01:20, E, 'Réservoir : effet de K_p (action P seule)', ...
  {'K_p=1', 'K_p=5', 'K_p=20'}, 'fig2_reservoir_effet_Kp', [0 2.3]);
trace_famille(G, [1 0.02 0; 1 0.1 0; 1 0.5 0; 1 2 0], 0:0.01:80, E, 'Réservoir : effet de K_i (K_p = 1)', ...
  {'K_i=0.02', 'K_i=0.1', 'K_i=0.5', 'K_i=2'}, 'fig3_reservoir_effet_Ki', [0 3.2]);
trace_famille(G, [1 0.5 0; 1 0.5 2; 1 0.5 10], 0:0.01:80, E, 'Réservoir : effet de K_d (K_p=1, K_i=0.5)', ...
  {'K_d=0', 'K_d=2', 'K_d=10'}, 'fig4_reservoir_effet_Kd', [0 3.2]);
L = {[1 0 0], [5 0 0], [20 0 0], [1 0.02 0], [1 0.1 0], [1 0.5 0], [1 2 0], [1 0.5 2], [1 0.5 10], [4 0.08 0]};
for k = 1:numel(L)
  p = L{k}; afficher(sprintf('Res Kp=%g Ki=%g Kd=%g', p), mesures(feedback(pidtf(p(1), p(2), p(3)) * G, 1), 0:0.005:150, E));
end
% réglage retenu : PI avec compensation du pôle (Ki/Kp = 1/50)
Kp = 4; Ki = Kp/50; Cr = pidtf(Kp, Ki, 0);
Fr = feedback(Cr * G, 1); Fr = minreal(Fr)
h = figure; plot(t, E * step(feedback(G, 1), t), 'b', t, E * step(Fr, t), 'r', t, E + 0*t, 'k--'); grid on;
xlim([0 30]); xlabel('t (s)'); ylabel('H (m)'); legend('sans PID (BF, C=1)', 'PI : K_p=4, K_i=0.08', 'consigne', 'location', 'southeast');
title('Réservoir : avant / après régulateur'); sauver(h, 'fig5_reservoir_avant_apres');
u = lsim(feedback(Cr, G), E * ones(size(t)), t); fprintf('Débit de commande initial : %.2f, max %.2f\n', u(1), max(u));

%% ===== IV. MCC =====
L_ = 0.011e-3; R = 0.8; J = 0.2; f = 1e-2; kem = 1.91; kc = 1.91; E = 10;
Gm = minreal(feedback(kc * tf(1, [L_ R]) * tf(1, [J f]), kem));
p = pole(Gm), K0 = dcgain(Gm)
pd = max(real(p)); fprintf('Pole dominant %.3f -> tau = %.4f s\n', pd, -1/pd);
t = 0:1e-4:1;
afficher('MCC BO (U=10 V)', mesures(Gm, t, E));
afficher('MCC BF sans PID', mesures(feedback(Gm, 1), t, E));
h = figure; plot(t, E * step(Gm, t), 'g', t, E * step(feedback(Gm, 1), t), 'b', t, E + 0*t, 'k--'); grid on;
xlim([0 0.4]); ylim([0 11]); xlabel('t (s)'); ylabel('\Omega (rad/s)');
legend('boucle ouverte U = 10 V', 'boucle fermée sans PID', 'consigne 10 rad/s', 'location', 'east');
title('MCC sans régulateur'); sauver(h, 'fig6_MCC_sans_PID');
tm = 0:1e-4:0.6;
trace_famille(Gm, [1 0 0; 5 0 0; 20 0 0], tm, E, 'MCC : effet de K_p (action P seule)', {'K_p=1', 'K_p=5', 'K_p=20'}, 'fig7_MCC_effet_Kp', [0 11.5]);
trace_famille(Gm, [1 10 0; 1 50 0; 1 200 0], tm, E, 'MCC : effet de K_i (K_p = 1)', {'K_i=10', 'K_i=50', 'K_i=200'}, 'fig8_MCC_effet_Ki', [0 16]);
trace_famille(Gm, [1 200 0; 1 200 0.02; 1 200 0.1], tm, E, 'MCC : effet de K_d (K_p=1, K_i=200)', {'K_d=0', 'K_d=0.02', 'K_d=0.1'}, 'fig9_MCC_effet_Kd', [0 16]);
L = {[1 0 0], [5 0 0], [20 0 0], [1 10 0], [1 50 0], [1 200 0], [1 200 0.02], [1 200 0.1]};
for k = 1:numel(L)
  q = L{k}; afficher(sprintf('MCC Kp=%g Ki=%g Kd=%g', q), mesures(feedback(pidtf(q(1), q(2), q(3)) * Gm, 1), 0:1e-4:3, E));
end
Kp = 1; Ki = -pd * Kp; fprintf('PI retenu MCC : Kp=%g, Ki=%.2f\n', Kp, Ki);
Fm = feedback(pidtf(Kp, Ki, 0) * Gm, 1); Sm = mesures(Fm, t, E); afficher('MCC PI retenu', Sm);
h = figure; plot(t, E * step(feedback(Gm, 1), t), 'b', t, E * step(Fm, t), 'r', t, E + 0*t, 'k--'); grid on;
xlim([0 0.5]); ylim([0 11]); xlabel('t (s)'); ylabel('\Omega (rad/s)');
legend('sans PID (BF, C=1)', sprintf('PI : K_p=%g, K_i=%.1f', Kp, Ki), 'consigne', 'location', 'southeast');
title('MCC : avant / après régulateur'); sauver(h, 'fig10_MCC_avant_apres');
um = lsim(feedback(pidtf(Kp, Ki, 0), Gm), E * ones(size(t)), t); fprintf('Tension max demandée : %.2f V\n', max(um));
