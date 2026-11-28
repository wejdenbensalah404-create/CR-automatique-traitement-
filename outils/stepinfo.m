function S = stepinfo(y, t, yfinal, varargin)
% STEPINFO (version de secours pour GNU Octave, MATLAB a sa propre version)
% S = stepinfo(y, t, yfinal, 'SettlingTimeThreshold', 0.05)
% Calcule : RiseTime (10-90 %), SettlingTime, Overshoot (%), Peak, PeakTime.
  thr = 0.02;                       % 2 % par défaut comme MATLAB
  for k = 1:2:numel(varargin)
    if strcmpi(varargin{k}, 'SettlingTimeThreshold'), thr = varargin{k+1}; end
  end
  y = y(:); t = t(:);
  if nargin < 3 || isempty(yfinal), yfinal = y(end); end
  y0 = y(1); A = yfinal - y0;
  i10 = find((y - y0) / A >= 0.1, 1); i90 = find((y - y0) / A >= 0.9, 1);
  if isempty(i10) || isempty(i90), S.RiseTime = NaN; else S.RiseTime = t(i90) - t(i10); end
  out = find(abs(y - yfinal) > thr * abs(A));
  if isempty(out), S.SettlingTime = 0;
  elseif out(end) == numel(y), S.SettlingTime = NaN;   % pas stabilisé
  else S.SettlingTime = t(out(end) + 1) - t(1); end
  [S.Peak, ip] = max(abs(y)); S.PeakTime = t(ip);
  S.Overshoot = max(0, 100 * (max(sign(A) * y) - abs(yfinal)) / abs(A));
end
