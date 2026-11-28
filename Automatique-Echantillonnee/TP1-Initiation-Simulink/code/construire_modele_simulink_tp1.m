% Construit automatiquement le modèle Simulink de la figure 1.6 (à lancer sous MATLAB)
% Step -> Sum(+-) -> Transfer Fcn 9/(s+9) -> Mux -> Scope, retour unitaire
mdl = 'TP1_premier_ordre';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl); open_system(mdl);
add_block('simulink/Sources/Step',               [mdl '/Step'], 'Time', '1', 'Before', '0', 'After', '1', 'Position', [30 90 60 120]);
add_block('simulink/Math Operations/Sum',        [mdl '/Sum'], 'Inputs', '|+-', 'IconShape', 'round', 'Position', [110 95 130 115]);
add_block('simulink/Continuous/Transfer Fcn',    [mdl '/Transfer Fcn'], 'Numerator', '9', 'Denominator', '[1 9]', 'Position', [180 85 260 125]);
add_block('simulink/Signal Routing/Mux',         [mdl '/Mux'], 'Inputs', '2', 'Position', [330 70 335 140]);
add_block('simulink/Sinks/Scope',                [mdl '/Scope'], 'Position', [380 90 410 120]);
add_line(mdl, 'Step/1', 'Sum/1', 'autorouting', 'on');
add_line(mdl, 'Sum/1', 'Transfer Fcn/1', 'autorouting', 'on');
add_line(mdl, 'Transfer Fcn/1', 'Mux/1', 'autorouting', 'on');
add_line(mdl, 'Transfer Fcn/1', 'Sum/2', 'autorouting', 'on');   % retour unitaire
add_line(mdl, 'Step/1', 'Mux/2', 'autorouting', 'on');
set_param(mdl, 'StopTime', '10');
save_system(mdl);
sim(mdl); open_system([mdl '/Scope']);
% Pour la question 2 : modifier 'After' du Step, ex. set_param([mdl '/Step'],'After','2'); sim(mdl)
