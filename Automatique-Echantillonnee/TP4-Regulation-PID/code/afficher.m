function afficher(nom, S)
  fprintf('%-28s y(inf)=%7.3f  err=%7.3f  tr5%%=%7.3f s  D=%6.2f %%\n', nom, S.yinf, S.err, S.SettlingTime, S.Overshoot);
end
