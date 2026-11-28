function S = mesures(F, t, E)
  y = step(F, t) * E; S = stepinfo(y, t, E * dcgain(F), 'SettlingTimeThreshold', 0.05);
  S.yinf = E * dcgain(F); S.err = E - S.yinf;
end
