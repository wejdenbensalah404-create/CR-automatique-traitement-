function y = conv_circulaire(x, g)
% Convolution circulaire sur N points : y(m) = sum_n x(n) g(<m-n>_N)
  N = length(x); assert(length(g) == N, 'les deux suites doivent avoir la même longueur');
  gr = fliplr(g);                                  % g(<-n>) à une rotation près
  y = zeros(1, N);
  for m = 0:N-1
    h = circshift(gr, [0, m + 1]);                 % h(n) = g(<m-n>_N)
    y(m+1) = sum(x .* h);
  end
end
