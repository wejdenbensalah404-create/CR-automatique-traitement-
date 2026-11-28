% TP1 Automatique échantillonnée - Réponse d'un système du premier ordre
% Wejden Ben Salah - INSAT IIA
% Equivalent script du modèle Simulink de la figure 1.6 :
% Step -> Sum(+,-) -> G(s)=9/(s+9) -> Mux -> Scope, retour unitaire.
clear; close all; clc;
addpath('../../../outils'); init_tp;

G  = tf(9, [1 9])                 % boucle ouverte
F  = feedback(G, 1)               % boucle fermée (retour unitaire) = 9/(s+18)
t  = 0:1e-3:10;
t0 = 1;                           % instant du Step (valeur par défaut Simulink)

%% 1) Réponse à un échelon unitaire (comme le Scope de la figure 1.6)
u = double(t >= t0);
y = lsim(F, u, t);
h = figure; plot(t, u, 'm', t, y, 'b'); grid on;
legend('Step (consigne)', 'Sortie s(t)', 'location', 'east');
xlabel('t (s)'); ylabel('amplitude');
title('Réponse du système bouclé 9/(s+9) à un échelon unitaire');
axis([0 10 0 1.1]); sauver(h, 'fig1_reponse_echelon_unitaire');

% zoom sur le régime transitoire
h = figure; plot(t - t0, u, 'm', t - t0, y, 'b'); grid on; hold on;
tau = 1/18; yf = 0.5;
plot([tau tau], [0 0.632*yf], 'k--'); plot([0 tau], [0.632*yf 0.632*yf], 'k--');
plot([3*tau 3*tau], [0 0.95*yf], 'r--'); plot([0 3*tau], [0.95*yf 0.95*yf], 'r--');
text(tau + 0.005, 0.12, '\tau = 1/18 s', 'fontsize', 10);
text(3*tau + 0.005, 0.25, 't_{r5%} = 3\tau', 'fontsize', 10, 'color', 'r');
xlim([-0.02 0.4]); ylim([0 1.1]); xlabel('t - t_0 (s)'); ylabel('amplitude');
legend('Step', 's(t)', 'location', 'east');
title('Zoom sur le régime transitoire');
sauver(h, 'fig2_zoom_transitoire');

%% 2) Variation de la valeur finale du bloc Step
A = [0.5 1 2 5];
h = figure; hold on; grid on; c = lines(numel(A));
for k = 1:numel(A)
  yk = lsim(F, A(k) * u, t);
  plot(t, A(k) * u, '--', 'color', c(k, :));
  plot(t, yk, '-', 'color', c(k, :));
  fprintf('Step final = %4.1f -> s(inf) = %6.3f, erreur statique = %6.3f\n', A(k), yk(end), A(k) - yk(end));
end
xlabel('t (s)'); ylabel('amplitude'); axis([0 10 0 5.5]);
title('Effet de la valeur finale du Step (- - consigne, — sortie)');
legend('A=0.5', 's (A=0.5)', 'A=1', 's (A=1)', 'A=2', 's (A=2)', 'A=5', 's (A=5)', 'location', 'eastoutside');
sauver(h, 'fig3_variation_valeur_finale');

%% 3) Comparaison boucle ouverte / boucle fermée
yo = lsim(G, u, t);
h = figure; plot(t - t0, u, 'm', t - t0, yo, 'g', t - t0, y, 'b'); grid on;
xlim([-0.05 0.8]); ylim([0 1.1]); xlabel('t - t_0 (s)');
legend('Step', 'Boucle ouverte G(s)', 'Boucle fermée F(s)', 'location', 'east');
title('Boucle ouverte vs boucle fermée');
sauver(h, 'fig4_BO_vs_BF');

S = stepinfo(lsim(F, ones(size(t)), t), t, 0.5, 'SettlingTimeThreshold', 0.05)
pole(F)
