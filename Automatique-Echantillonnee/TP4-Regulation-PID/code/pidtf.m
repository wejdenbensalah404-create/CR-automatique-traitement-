function C = pidtf(Kp, Ki, Kd, N)
% PID parallèle : C(s) = Kp + Ki/s + Kd*s/(1+s/N)  (même forme que le bloc PID Controller de Simulink)
  if nargin < 4, N = 100; end
  C = tf(Kp, 1);
  if Ki ~= 0, C = C + tf(Ki, [1 0]); end
  if Kd ~= 0, C = C + tf([Kd 0], [1/N 1]); end
end
