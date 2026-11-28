# Travaux Pratiques : Automatique Échantillonnée & Traitement Numérique du Signal

**Wejden Ben Salah** · INSAT, Informatique Industrielle et Automatique (IIA), 3ème année · 2026-2027

Comptes rendus des TP d'**Automatique Échantillonnée** et de **Traitement Numérique du Signal (TNS)**. Chaque TP a son propre dossier, avec :

- `README.md` : le compte rendu (Objectif → Manipulation → Résultats → Interprétation → Conclusion), lisible directement sur GitHub ;
- `CR_*.docx` : la **version Word** du même compte rendu ;
- `code/` : les programmes Matlab ;
- `figures/` : toutes les figures, générées par les programmes.

## Partie Automatique Échantillonnée

| TP | Sujet | Compte rendu | Word |
|---|---|---|---|
| 1 | Initiation à Matlab Simulink : réponse d'un 1er ordre | [Lire](Automatique-Echantillonnee/TP1-Initiation-Simulink/) | [📄 .docx](Automatique-Echantillonnee/TP1-Initiation-Simulink/CR_AE_TP1_Wejden_Ben_Salah.docx) |
| 2 | Discrétisation d'un signal à temps continu (bloqueur d'ordre 0, MCC) | [Lire](Automatique-Echantillonnee/TP2-Discretisation/) | [📄 .docx](Automatique-Echantillonnee/TP2-Discretisation/CR_AE_TP2_Wejden_Ben_Salah.docx) |
| 3 | Stabilité et précision d'un système échantillonné asservi | [Lire](Automatique-Echantillonnee/TP3-Stabilite-Precision/) | [📄 .docx](Automatique-Echantillonnee/TP3-Stabilite-Precision/CR_AE_TP3_Wejden_Ben_Salah.docx) |
| 4 | Asservissement par régulateur PID (réservoir, MCC) | [Lire](Automatique-Echantillonnee/TP4-Regulation-PID/) | [📄 .docx](Automatique-Echantillonnee/TP4-Regulation-PID/CR_AE_TP4_Wejden_Ben_Salah.docx) |

## Partie Traitement Numérique du Signal

| TP | Sujet | Compte rendu | Word |
|---|---|---|---|
| 1 | Signaux discrets : opérations, échantillonnage, quantification | [Lire](TNS/TP1-Signaux-Discrets/) | [📄 .docx](TNS/TP1-Signaux-Discrets/CR_TNS_TP1_Wejden_Ben_Salah.docx) |
| 2 | Convolution linéaire et circulaire | [Lire](TNS/TP2-Convolution/) | [📄 .docx](TNS/TP2-Convolution/CR_TNS_TP2_Wejden_Ben_Salah.docx) |
| 3 | Transformée de Fourier Discrète | [Lire](TNS/TP3-TFD/) | [📄 .docx](TNS/TP3-TFD/CR_TNS_TP3_Wejden_Ben_Salah.docx) |
| 4 | Analyse des filtres numériques (TZ, filtre RII) | [Lire](TNS/TP4-Filtres-Numeriques/) | [📄 .docx](TNS/TP4-Filtres-Numeriques/CR_TNS_TP4_Wejden_Ben_Salah.docx) |

## Exécuter les programmes

```matlab
cd TNS/TP1-Signaux-Discrets/code
tp1_signaux_discrets          % régénère toutes les figures dans ../figures
```

- Sous **MATLAB** : Signal Processing Toolbox et Control System Toolbox. Pour les TP d'Automatique, les scripts `construire_modele(s)_simulink_tpX.m` construisent automatiquement les modèles Simulink (`.slx`) décrits dans le fascicule.
- Sous **GNU Octave** : `pkg load signal control`. Les figures de ce dépôt ont été générées avec Octave 8.4.
- `outils/` : fonctions communes (`init_tp`, `sauver`, et `stepinfo` de secours pour Octave).
