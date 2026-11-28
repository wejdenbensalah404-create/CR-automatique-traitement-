% Construit les modèles Simulink du TP2 (à lancer sous MATLAB)
T = 0.1;   % période d'échantillonnage (à faire varier : 0.1, 0.5, 1, 2)

%% Modèle 1 : sinus 1 rad/s -> ZOH -> Scope
m = 'TP2_ZOH_sinus'; if bdIsLoaded(m), close_system(m, 0); end
new_system(m); open_system(m);
add_block('simulink/Sources/Sine Wave', [m '/Sine'], 'Frequency', '1', 'Position', [30 80 60 110]);
add_block('simulink/Discrete/Zero-Order Hold', [m '/ZOH'], 'SampleTime', 'T', 'Position', [120 80 155 110]);
add_block('simulink/Signal Routing/Mux', [m '/Mux'], 'Inputs', '2', 'Position', [220 60 225 130]);
add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [270 80 300 110]);
add_line(m, 'Sine/1', 'ZOH/1', 'autorouting', 'on'); add_line(m, 'ZOH/1', 'Mux/1', 'autorouting', 'on');
add_line(m, 'Sine/1', 'Mux/2', 'autorouting', 'on'); add_line(m, 'Mux/1', 'Scope/1', 'autorouting', 'on');
set_param(m, 'StopTime', '20'); save_system(m);

%% Modèle 2 : G(s)=9/(s+9) avec et sans ZOH + bloc Zero-Pole
m = 'TP2_G_avec_sans_ZOH'; if bdIsLoaded(m), close_system(m, 0); end
new_system(m); open_system(m);
add_block('simulink/Sources/Step', [m '/Step'], 'Time', '0', 'Position', [30 100 60 130]);
add_block('simulink/Discrete/Zero-Order Hold', [m '/ZOH'], 'SampleTime', 'T', 'Position', [110 40 145 70]);
add_block('simulink/Continuous/Transfer Fcn', [m '/G avec B0'], 'Numerator', '9', 'Denominator', '[1 9]', 'Position', [190 35 260 75]);
add_block('simulink/Continuous/Zero-Pole', [m '/G (Zero-Pole)'], 'Zeros', '[]', 'Poles', '[-9]', 'Gain', '9', 'Position', [190 150 260 190]);
add_block('simulink/Signal Routing/Mux', [m '/Mux'], 'Inputs', '2', 'Position', [320 60 325 170]);
add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [370 100 400 130]);
add_line(m, 'Step/1', 'ZOH/1', 'autorouting', 'on'); add_line(m, 'ZOH/1', 'G avec B0/1', 'autorouting', 'on');
add_line(m, 'Step/1', 'G (Zero-Pole)/1', 'autorouting', 'on');
add_line(m, 'G avec B0/1', 'Mux/1', 'autorouting', 'on'); add_line(m, 'G (Zero-Pole)/1', 'Mux/2', 'autorouting', 'on');
add_line(m, 'Mux/1', 'Scope/1', 'autorouting', 'on');
set_param(m, 'StopTime', '1'); save_system(m);

%% Modèle 3 : MCC alimenté via ZOH
L = 0.011; R = 0.8; J = 0.2; f = 1e-2; kem = 1.91; kc = 1.91; U = 200; Tm = 0.01;
m = 'TP2_MCC'; if bdIsLoaded(m), close_system(m, 0); end
new_system(m); open_system(m);
add_block('simulink/Sources/Step', [m '/U'], 'Time', '0', 'After', 'U', 'Position', [20 90 50 120]);
add_block('simulink/Discrete/Zero-Order Hold', [m '/ZOH'], 'SampleTime', 'Tm', 'Position', [80 90 115 120]);
add_block('simulink/Math Operations/Sum', [m '/S1'], 'Inputs', '|+-', 'IconShape', 'round', 'Position', [150 95 170 115]);
add_block('simulink/Continuous/Transfer Fcn', [m '/Elec'], 'Numerator', '1', 'Denominator', '[L R]', 'Position', [200 85 270 125]);
add_block('simulink/Math Operations/Gain', [m '/kc'], 'Gain', 'kc', 'Position', [300 90 330 120]);
add_block('simulink/Math Operations/Sum', [m '/S2'], 'Inputs', '+-|', 'IconShape', 'round', 'Position', [360 95 380 115]);
add_block('simulink/Sources/Constant', [m '/Cr'], 'Value', '0', 'Position', [340 30 370 50]);
add_block('simulink/Continuous/Transfer Fcn', [m '/Meca'], 'Numerator', '1', 'Denominator', '[J f]', 'Position', [410 85 480 125]);
add_block('simulink/Math Operations/Gain', [m '/kem'], 'Gain', 'kem', 'Orientation', 'left', 'Position', [300 170 330 200]);
add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [540 90 570 120]);
add_line(m, 'U/1', 'ZOH/1', 'autorouting', 'on'); add_line(m, 'ZOH/1', 'S1/1', 'autorouting', 'on');
add_line(m, 'S1/1', 'Elec/1', 'autorouting', 'on'); add_line(m, 'Elec/1', 'kc/1', 'autorouting', 'on');
add_line(m, 'kc/1', 'S2/1', 'autorouting', 'on'); add_line(m, 'Cr/1', 'S2/2', 'autorouting', 'on');
add_line(m, 'S2/1', 'Meca/1', 'autorouting', 'on'); add_line(m, 'Meca/1', 'Scope/1', 'autorouting', 'on');
add_line(m, 'Meca/1', 'kem/1', 'autorouting', 'on'); add_line(m, 'kem/1', 'S1/2', 'autorouting', 'on');
set_param(m, 'StopTime', '0.3'); save_system(m);
% Q4 (sans bloqueur) : supprimer le bloc ZOH et relier U directement à S1.
