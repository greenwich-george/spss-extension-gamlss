* Encoding: UTF-8.
* =====================================================================
* Validation suite -- the four reproducibility examples run through the
* installed STATS GAMLSS command. Compare the Viewer output against the
* R reference in validation/compare.md (the "_TBD_" columns).
*
* PREREQUISITES:
*   - STATS GAMLSS extension installed (see docs/extension.md).
*   - gamlss installed in SPSS's R (see docs/install.md).
*   - Edit ▸ Replace every <<REPO>> with your clone path (forward
*     slashes), e.g. C:/Users/george/spss-extension-gamlss
* =====================================================================.

* ---------------------------------------------------------------------.
* Example 1 -- simple distributional regression (rent, Gamma).
* Expect: deviance 27988.20, AIC 27996.20, SBC 28018.55;
*         Fl 0.0111511, A 0.0032598.
* ---------------------------------------------------------------------.
GET FILE='C:/Users/gf0021s/Dev/spss-extension-gamlss/validation/data/rent.sav'.
DATASET NAME rent.
STATS GAMLSS DEPENDENT = R
  /MODEL   MU = Fl A
  /FAMILY  DIST = GA
  /OUTPUT  SUMMARY=YES FITSTATS=YES DIAGPLOT=YES WORMPLOT=YES.

* ---------------------------------------------------------------------.
* Example 2 -- growth / centiles (abdom, BCT), smooth mu and sigma.
* Expect: deviance 4770.99, AIC 4794.52, SBC 4846.43;
*         centiles at x=25 -> 5th 188.73, 50th 205.39, 95th 223.70.
* ---------------------------------------------------------------------.
GET FILE='C:/Users/gf0021s/Dev/spss-extension-gamlss/validation/data/abdom.sav'.
DATASET NAME abdom.
STATS GAMLSS DEPENDENT = y
  /MODEL   MU = x  MUSMOOTH = PB  SIGMA = x  SIGMASMOOTH = PB
  /FAMILY  DIST = BCT
  /OUTPUT  FITSTATS=YES DIAGPLOT=YES WORMPLOT=YES CENTILES=YES.

* ---------------------------------------------------------------------.
* Example 3 -- counts (aids), Poisson vs Negative Binomial.
* Expect: PO  deviance 387.15, AIC 407.57;
*         NBI deviance 366.93, AIC 390.10 (NBI preferred).
* ---------------------------------------------------------------------.
GET FILE='C:/Users/gf0021s/Dev/spss-extension-gamlss/validation/data/aids.sav'.
DATASET NAME aids.
STATS GAMLSS DEPENDENT = y
  /MODEL   MU = x qrt  MUSMOOTH = PB
  /FAMILY  DIST = PO
  /OUTPUT  FITSTATS=YES DIAGPLOT=YES.
STATS GAMLSS DEPENDENT = y
  /MODEL   MU = x qrt  MUSMOOTH = PB
  /FAMILY  DIST = NBI
  /OUTPUT  FITSTATS=YES DIAGPLOT=YES.

* ---------------------------------------------------------------------.
* Example 4 -- model comparison (abdom), BCCG vs BCT.
* Expect: BCCG AIC 4799.81; BCT AIC 4794.52 (BCT preferred).
* (BCT is identical to Example 2; rerun BCCG here for the comparison.)
* ---------------------------------------------------------------------.
DATASET ACTIVATE abdom.
STATS GAMLSS DEPENDENT = y
  /MODEL   MU = x  MUSMOOTH = PB  SIGMA = x  SIGMASMOOTH = PB
  /FAMILY  DIST = BCCG
  /OUTPUT  FITSTATS=YES WORMPLOT=YES.
