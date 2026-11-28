function trace_famille(G, liste, t, E, ttl, leg, nom, yl)
  h = figure; hold on; c = lines(size(liste, 1));
  for k = 1:size(liste, 1)
    p = liste(k, :); F = feedback(pidtf(p(1), p(2), p(3)) * G, 1);
    plot(t, E * step(F, t), 'color', c(k, :));
  end
  plot(t, E + 0*t, 'k--'); grid on; xlabel('t (s)'); title(ttl); ylim(yl);
  legend([leg, {'consigne'}], 'location', 'southeast'); sauver(h, nom);
end
