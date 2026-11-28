function y = conv_circulaire_fft(x, g)
% Convolution circulaire par FFT (pas de zéro-padding)
  y = real(ifft(fft(x) .* fft(g)));
end
