function trace_tfd(x, Fe, nom, ttl)
% Parties réelle et imaginaire (subplot 2 lignes) + spectre d'amplitude (fenêtre séparée)
  [f, X] = spectre(x, Fe); N = length(x);
  h = figure('position', [0 0 850 600]);
  subplot(2,1,1); stem(f, real(X), 'b', 'markersize', 3); grid on; xlabel('f (Hz)'); ylabel('Re\{X(f)\}');
  title(['Partie réelle de la TFD - ' ttl]);
  subplot(2,1,2); stem(f, imag(X), 'r', 'markersize', 3); grid on; xlabel('f (Hz)'); ylabel('Im\{X(f)\}');
  title(['Partie imaginaire de la TFD - ' ttl]); sauver(h, [nom '_re_im']);
  h = figure('position', [0 0 850 600]);
  subplot(2,1,1); stem(f, abs(X), 'k', 'markersize', 3); grid on; xlabel('f (Hz)'); ylabel('|X(f)|');
  title(['Spectre d''amplitude brut |X(f)| - ' ttl]);
  A = abs(X) / N; A(f ~= 0) = 2 * A(f ~= 0);            % normalisation -> amplitudes réelles
  subplot(2,1,2); stem(f(f >= 0), A(f >= 0), 'm', 'markersize', 3); grid on; xlabel('f (Hz)'); ylabel('amplitude');
  title('Spectre normalisé (|X|/N, x2 hors continu, f \geq 0)'); sauver(h, [nom '_amplitude']);
end
