function p = puissance2_sup(N)
% Q11 : renvoie le plus petit p tel que 2^p dépasse N (équivalent de nextpow2, en strict)
  p = 0;
  while 2^p <= N
    p = p + 1;
  end
end
