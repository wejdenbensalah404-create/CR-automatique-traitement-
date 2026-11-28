% Construit les modèles Simulink du TP4 avec le bloc PID Controller (à lancer sous MATLAB)
%% Réservoir
Kp = 4; Ki = 0.08; Kd = 0;
m = 'TP4_reservoir_PID'; if bdIsLoaded(m), close_system(m, 0); end
new_system(m); open_system(m);
add_block('simulink/Sources/Step', [m '/Consigne'], 'Time', '0', 'After', '2', 'Position', [20 90 50 120]);
add_block('simulink/Math Operations/Sum', [m '/Sum'], 'Inputs', '|+-', 'IconShape', 'round', 'Position', [90 95 110 115]);
add_block('simulink/Continuous/PID Controller', [m '/PID'], 'P', 'Kp', 'I', 'Ki', 'D', 'Kd', 'N', '100', 'Position', [140 85 200 125]);
add_block('simulink/Continuous/Transfer Fcn', [m '/Reservoir'], 'Numerator', '12.5', 'Denominator', '[50 1]', 'Position', [240 85 310 125]);
add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [370 90 400 120]);
add_block('simulink/Sinks/To Workspace', [m '/H'], 'VariableName', 'H', 'SaveFormat', 'Timeseries', 'Position', [370 150 420 170]);
add_line(m, 'Consigne/1', 'Sum/1', 'autorouting', 'on'); add_line(m, 'Sum/1', 'PID/1', 'autorouting', 'on');
add_line(m, 'PID/1', 'Reservoir/1', 'autorouting', 'on'); add_line(m, 'Reservoir/1', 'Scope/1', 'autorouting', 'on');
add_line(m, 'Reservoir/1', 'H/1', 'autorouting', 'on'); add_line(m, 'Reservoir/1', 'Sum/2', 'autorouting', 'on');
set_param(m, 'StopTime', '60'); save_system(m);
out = sim(m); S = stepinfo(out.H.Data, out.H.Time, 'SettlingTimeThreshold', 0.05)

%% MCC (L = 0.011 mH comme dans le tableau 4.1)
L = 0.011e-3; R = 0.8; J = 0.2; f = 1e-2; kem = 1.91; kc = 1.91;
Kp = 1; Ki = 22.86; Kd = 0;
m = 'TP4_MCC_PID'; if bdIsLoaded(m), close_system(m, 0); end
new_system(m); open_system(m);
add_block('simulink/Sources/Step', [m '/Consigne'], 'Time', '0', 'After', '10', 'Position', [20 90 50 120]);
add_block('simulink/Math Operations/Sum', [m '/S0'], 'Inputs', '|+-', 'IconShape', 'round', 'Position', [80 95 100 115]);
add_block('simulink/Continuous/PID Controller', [m '/PID'], 'P', 'Kp', 'I', 'Ki', 'D', 'Kd', 'N', '100', 'Position', [125 85 185 125]);
add_block('simulink/Math Operations/Sum', [m '/S1'], 'Inputs', '|+-', 'IconShape', 'round', 'Position', [215 95 235 115]);
add_block('simulink/Continuous/Transfer Fcn', [m '/Elec'], 'Numerator', '1', 'Denominator', '[L R]', 'Position', [260 85 320 125]);
add_block('simulink/Math Operations/Gain', [m '/kc'], 'Gain', 'kc', 'Position', [345 90 375 120]);
add_block('simulink/Math Operations/Sum', [m '/S2'], 'Inputs', '+-|', 'IconShape', 'round', 'Position', [400 95 420 115]);
add_block('simulink/Sources/Constant', [m '/Cr'], 'Value', '0', 'Position', [380 30 410 50]);
add_block('simulink/Continuous/Transfer Fcn', [m '/Meca'], 'Numerator', '1', 'Denominator', '[J f]', 'Position', [445 85 505 125]);
add_block('simulink/Math Operations/Gain', [m '/kem'], 'Gain', 'kem', 'Orientation', 'left', 'Position', [345 170 375 200]);
add_block('simulink/Sinks/Scope', [m '/Scope'], 'Position', [570 90 600 120]);
add_block('simulink/Sinks/To Workspace', [m '/W'], 'VariableName', 'W', 'SaveFormat', 'Timeseries', 'Position', [570 150 620 170]);
c = {'Consigne/1','S0/1'; 'S0/1','PID/1'; 'PID/1','S1/1'; 'S1/1','Elec/1'; 'Elec/1','kc/1'; 'kc/1','S2/1'; 'Cr/1','S2/2';
     'S2/1','Meca/1'; 'Meca/1','Scope/1'; 'Meca/1','W/1'; 'Meca/1','kem/1'; 'kem/1','S1/2'; 'Meca/1','S0/2'};
for i = 1:size(c, 1), add_line(m, c{i,1}, c{i,2}, 'autorouting', 'on'); end
set_param(m, 'StopTime', '1'); save_system(m);
out = sim(m); S = stepinfo(out.W.Data, out.W.Time, 'SettlingTimeThreshold', 0.05)
% Sans régulateur : mettre Kp = 1, Ki = 0, Kd = 0 et relancer sim(m).
