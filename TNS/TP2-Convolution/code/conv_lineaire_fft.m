function y = conv_lineaire_fft(x, g)
% Convolution linéaire par FFT : zéro-padding à N+M-1 puis produit des TFD
  L = length(x) + length(g) - 1;
  X = fft([x zeros(1, L - length(x))]);
  G = fft([g zeros(1, L - length(g))]);
  y = real(ifft(X .* G));
end
