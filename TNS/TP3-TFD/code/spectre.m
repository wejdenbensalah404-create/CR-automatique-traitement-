function [f, X] = spectre(x, Fe, Nfft)
% TFD centrée (fftshift) et axe des fréquences
  if nargin < 3, Nfft = length(x); end
  X = fftshift(fft(x, Nfft));
  f = (-Nfft/2 : Nfft/2 - 1) * Fe / Nfft;
end
