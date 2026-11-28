% Initialisation commune : packages Octave (ignoré sous MATLAB)
if exist('OCTAVE_VERSION', 'builtin')
  pkg load control; pkg load signal;
  graphics_toolkit qt;
  set(0, 'defaultfigurevisible', 'off');
end
set(0, 'defaultaxesfontsize', 11, 'defaultlinelinewidth', 1.4);
