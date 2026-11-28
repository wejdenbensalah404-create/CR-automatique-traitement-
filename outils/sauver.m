function sauver(h, nom)
% Sauvegarde une figure en PNG dans ../figures/
  if ~exist('../figures', 'dir'), mkdir('../figures'); end
  set(h, 'PaperPositionMode', 'auto');
  print(h, '-dpng', '-r130', fullfile('..', 'figures', [nom '.png']));
end
