% Construit les modèles Simulink du TP3 (à lancer sous MATLAB)
% e -> Sum -> [échantillonneur] -> K -> B0 (Zero-Order Hold) -> G1(s) -> S, retour unitaire
% L'échantillonneur + bloqueur sont réalisés par le bloc Zero-Order Hold de période T.
modeles = {'TP3_G1', '1', '[1 1]', 1, 1, 25; 'TP3_reservoir', '12.5', '[50 1]', 1, 2, 200};
for i = 1:2
  m = modeles{i,1}; T = modeles{i,4}; K = 1; A = modeles{i,5};
  if bdIsLoaded(m), close_system(m, 0); end
  new_system(m); open_system(m);
  add_block('simulink/Sources/Step', [m '/Consigne'], 'Time', '0', 'After', num2str(A), 'Position', [20 90 50 120]);
  add_block('simulink/Math Operations/Sum', [m '/Sum'], 'Inputs', '|+-', 'IconShape', 'round', 'Position', [90 95 110 115]);
  add_block('simulink/Discrete/Zero-Order Hold', [m '/Echantillonneur'], 'SampleTime', 'T', 'Position', [140 90 175 120]);
  add_block('simulink/Math Operations/Gain', [m '/K'], 'Gain', 'K', 'Position', [200 90 230 120]);
  add_block('simulink/Discrete/Zero-Order Hold', [m '/B0'], 'SampleTime', 'T', 'Position', [260 90 295 120]);
  add_block('simulink/Continuous/Transfer Fcn', [m '/G1'], 'Numerator', modeles{i,2}, 'Denominator', modeles{i,3}, 'Position', [330 85 400 125]);
  add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [460 90 490 120]);
  add_line(m, 'Consigne/1', 'Sum/1', 'autorouting', 'on'); add_line(m, 'Sum/1', 'Echantillonneur/1', 'autorouting', 'on');
  add_line(m, 'Echantillonneur/1', 'K/1', 'autorouting', 'on'); add_line(m, 'K/1', 'B0/1', 'autorouting', 'on');
  add_line(m, 'B0/1', 'G1/1', 'autorouting', 'on'); add_line(m, 'G1/1', 'Scope/1', 'autorouting', 'on');
  add_line(m, 'G1/1', 'Sum/2', 'autorouting', 'on');
  set_param(m, 'StopTime', num2str(modeles{i,6})); save_system(m);
end
% Faire varier K et T dans le workspace puis relancer : K = 2.164; T = 1; sim('TP3_G1')
