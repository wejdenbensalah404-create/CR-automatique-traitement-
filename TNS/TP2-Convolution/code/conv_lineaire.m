function y = conv_lineaire(x, g)
% Convolution linéaire directe y(n) = sum_m x(m) g(n-m), avec renversement par fliplr
  N = length(x); M = length(g); L = N + M - 1;
  gr = fliplr(g);                                  % g(-m)
  xp = [zeros(1, M-1) x zeros(1, M-1)];            % zéros de part et d'autre
  y = zeros(1, L);
  for n = 0:L-1
    y(n+1) = sum(xp(n+1 : n+M) .* gr);             % on fait glisser g renversé sur x
  end
end
