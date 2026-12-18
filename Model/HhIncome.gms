# ======================================================================================================================
# Household income and portfolio accounting
# - See consumers.gms for consumption decisions and budget constraint
# ======================================================================================================================

# ======================================================================================================================
# Variable definition
# - Define variables and group them based on endogeneity, inflation or growth adjustment, and how they should be forecast (if exogenous)
# ======================================================================================================================
$IF %stage% == "variables":

  $GROUP G_HhIncome_endo_a
    vHhAkt[portf_,a_,t]$(0) "Husholdningernes finansielle aktiver, Kilde: jf. se for portefølje."
    vHhPas[portf_,a_,t]$(0) "Husholdningernes finansielle passiver, Kilde: jf. se for portefølje."
    vHhAktOmk[portf_,t]$(0) "Administrations- og investeringsomkostninger knyttet til finansielle aktiver"
    vHhPasOmk[portf_,t]$(0) "Administrations- og investeringsomkostninger knyttet til finansielle passiver"
    vHhPas[portf_,a_,t]$(RealKred[portf_] and (a18t100[a_]) and t.val > %AgeData_t1%) ""
    vHhPas[portf_,a_,t]$(Bank[portf_] and t.val > %AgeData_t1% and a[a_]) ""
    vHhPas[portf_,a_,t]$(portfTot[portf_] and t.val > %AgeData_t1% and a[a_]) ""
    vHhAkt[portf_,a_,t]$(fin_akt[portf_] and d1vHhAkt[portf_,t] and t.val > %AgeData_t1% and a[a_]) ""
    vHhAkt[portf_,a_,t]$(pensPortf[portf_] and a15t100[a_] and t.val > %AgeData_t1%) ""
    vHhAkt[portf_,a_,t]$(portfTot[portf_] and t.val > %AgeData_t1% and a[a_]) ""
    vHhPens[pens_,a_,t]$(pens[pens_] and a15t100[a_] and t.val > %AgeData_t1%) "Husholdningernes pensionsformue."
    vHhPensAfk[pens_,a_,t]$(aVal[a_] >= 15 and t.val > %AgeData_t1%) "Afkast fra pensionsformue EFTER SKAT."
    vHhPensIndb[pens_,a_,t]$(a15t100[a_] and t.val > %AgeData_t1%) "Pensionsindbetalinger fra husholdningerne."
    vHhPensUdb[pens_,a_,t]$(a15t100[a_] and t.val > %AgeData_t1%) "Pensionsudbetalinger til husholdningerne."
    vPensArv[pens_,a_,t]$(aVal[a_] >= 15 and t.val > %AgeData_t1%) "Pension udbetalt til arvinger i tilfælde af død."
    vHhInd[a_,t]$((a0t100[a_] and t.val > %AgeData_t1%)) "Husholdningernes løbende indkomst efter skat (ekslusiv kapitalindkomst)."
    vtHhx[a_,t]$(a0t100[a_] and t.val > %AgeData_t1%) "Skatter knyttet til husholdningerne ekskl. pensionsafkastskat, ejendomsværdiskat, dødsboskat og øvrig skat på kapitalindkomst."
    vHhNFErest[a_,t]$(a0t100[a_] and t.val > %AgeData_t1%) "Kapitaloverførsler, direkte investeringer mv.."
    vtHhxAfk[a_,t]$(aVal[a_] > 0 and t.val > %AgeData_t1%) "Imputeret kapitalbeskatning ekskl. pension, bolig og realkreditgæld."
    vRealkreditFradrag[a_,t]$(aVal[a_] > 0 and t.val > %AgeData_t1%) "Imputeret fradrag fra realkreditgæld. Ikke databelagt!"
    vHhFormue[a_,t]$((a0t100[a_] and t.val > %AgeData_t1%)) "Samlet formue inklusiv bolig."
    vHhPensEfterSkat[a_,t]$(a0t100[a_] and t.val > %AgeData_t1%) "Pensionsformue EFTER SKAT"  
    vHhIndMv[a_,t]$(a18t100[a_] and t.val > %AgeData_t1%) "Husholdningers indkomst og lån i friværdi."
    vHhFraMigration[a_,t]$(a[a_] and aVal[a_] > 0 and t.val > %AgeData_t1%) "Nettoformue medbragt af netto-indvandrere."

    rPensIndb[pens,a_,t]$((a15t100[a_]) and t.val > %AgeData_t1%) "Pensionsindbetalingsrate."
    rPensUdb[pens,a_,t]$((a15t100[a_]) and t.val > %AgeData_t1% and (d1vHhPens[pens,t] or d1vHhPens[pens,t-1])) "Pensionsudbetalingsrate" # Alderspensionen eksisterer først fra 2013 og frem
    rRealKred2Bolig[a_,t]$((a18t100[a_]) and t.val > %AgeData_t1%) "Husholdningernes realkreditgæld relativt til deres boligformue."
    rHhAktOmk[portf_,t]$(0) "Administrations- og investeringsomkostningsrate knyttet til finansielle aktiver"
    rHhPasOmk[portf_,t]$(0) "Administrations- og investeringsomkostningsrate knyttet til finansielle passiver"
  ;

  $GROUP G_HhIncome_endo_a_tot   
    vHhIndMv[aTot,t]
    vHhPas[RealKred,aTot,t]$(t.val > %AgeData_t1%)
    vHhPensIndb[pens,aTot,t]$(t.val > %AgeData_t1%)
    vHhPensUdb[pens,aTot,t]$(t.val > %AgeData_t1%)
    vHhPensAfk[pens,aTot,t]$(t.val > %AgeData_t1%)
    vPensArv[pens_,aTot,t]$(t.val > %AgeData_t1%)
    cHh_a[portf_,a_,t]$(aTot[a_] and portf[portf_]) "Aldersafhængigt additivt led i husholdningens aktiv-beholdninger, vHhAkt."
    vtHhxAfk[aTot,t]$(t.val > %AgeData_t1%)
    vRealkreditFradrag[aTot,t]$(t.val > %AgeData_t1%)
  ;

  $GROUP G_HhIncome_endo 
    G_HhIncome_endo_a
    G_HhIncome_endo_a_tot

    pBoligRigid[t] "Rigid boligpris til brug i rRealKred2Bolig."
    
    vtHh[a_,t]$(aTot[a_]) "Skatter knyttet til husholdningerne."
    vDispInd[t]$(t.val > %NettoFin_t1%) "Disponibel bruttoindkomst i husholdninger og organisationer, Kilde: ADAM[Yd_h]"
    vHhInd[a_,t]$(aTot[a_]) "Husholdningernes løbende indkomst efter skat (ekslusiv kapitalindkomst)."
    vtHhx[a_,t]$(aTot[a_])
    vHhNet[t]$(t.val > %AgeData_t1%) "Husholdningernes finansielle portefølje, Kilde: jf. se for portefølje."
    vHhAkt[portfTot,aTot,t]$(t.val > %AgeData_t1%)
    vHhPas[portfTot,aTot,t]$(t.val > %AgeData_t1%)
    vHhAkt[pensPortf,aTot,t]$(t.val > %NettoFin_t1%)
    vHhPas[Bank,aTot,t]
    vHhAkt[portf_,aTot,t]$(fin_akt[portf_] and d1vHhAkt[portf_,t] and t.val > %AgeData_t1%)
    vHhNetRenter[t]$(t.val > %NettoFin_t1%) "Husholdningernes nettoformueindkomst, Kilde: ADAM[Tin_h]"
    vHhAktRenter[portf_,t]$(t.val > %NettoFin_t1% and d1vHhAkt[portf_,t] and portf[portf_]) "Husholdningernes formueindkomst fra aktiver"
    vHhPasRenter[portf_,t]$(t.val > %NettoFin_t1% and d1vHhPas[portf_,t] and portf[portf_]) "Husholdningernes renteudgifter"
    vHhOmv[portf_,t]$(t.val > %NettoFin_t1% and portfTot[portf_]) "Omvurderinger på husholdningernes finansielle nettoformue, Kilde: ADAM[Wn_h]-ADAM[Wn_h][-1]-ADAM[Tfn_h]"
    vHhAktOmv[portf_,t]$(t.val > %NettoFin_t1% and d1vHhAkt[portf_,t] and portf[portf_]) "Omvurderinger på husholdningernes finansielle aktiver"
    vHhPasOmv[portf_,t]$(t.val > %NettoFin_t1% and d1vHhPas[portf_,t] and portf[portf_]) "Omvurderinger på husholdningernes finansielle passiver"
    jvHhOmv[t]$(t.val > %NettoFin_t1%) "Aggregeret J-led."
    vHhPensEfterSkat[a_,t]$(aTot[a_]) "Pensionsformue EFTER SKAT"  
    rHhPasOmk[RealKred,t]$(t.val > %NettoFin_t1%)
    vHhAktOmk[pensPortf,t]$(t.val > %NettoFin_t1%)
    vHhAktOmk[Bank,t]$(t.val > %NettoFin_t1%)
    vHhAktOmk[portfTot,t]$(t.val > %NettoFin_t1%)
    vHhPasOmk[RealKred,t]$(t.val > %NettoFin_t1%)
    vHhPasOmk[Bank,t]$(t.val > %NettoFin_t1%)
    vHhPasOmk[portfTot,t]$(t.val > %NettoFin_t1%)
    vHhPens[pens,aTot,t]$(t.val > %NettoFin_t1%)
    vHhNFE[t]$(t.val > %NettoFin_t1%) "Nettofordringserhvervelse for husholdningerne, Kilde: ADAM[Tfn_h]"
    vHhNFErest[a_,t]$(aTot[a_] and t.val > %NettoFin_t1%) "Kapitaloverførsler, direkte investeringer mv."
    vKolPensKor[t]$(t.val > %NettoFin_t1%) "Korrektion til disponibel indkomst, da nettoudbetalinger til kolletiv pension og ikke afkast fra denne indgår"
    vKolPens[t]$(t.val > %NettoFin_t1%) "Kolletiv pensionsformue"
    vKolPensUdb[t]$(t.val > %NettoFin_t1%) "Kolletive pensionsudbetalinger"
    vKolPensIndb[t]$(t.val > %NettoFin_t1%) "Kolletive pensionsindbetalinger"
    vKolPensAfk[t]$(t.val > %NettoFin_t1%) "Pensionsafkast fra kollektive pensionsordninger"
    vKolPensOmv[t]$(t.val > %NettoFin_t1%) "Pensionsomvurderinger på kollektive pensionsordninger"
    vLejeAfEjerBolig[t] "Imputeret værdi af lejeværdi af egen bolig, Kilde: ADAM[byrhh] * ADAM[Yrh]"
    vHhFraVirkKap[t] "Nettokapitaloverførsler fra virksomhederne til husholdningerne, Kilde: ADAM[Tknr_h]"
    vHhFraVirkOev[t] "Øvrige nettooverførsler fra virksomhederne til husholdningerne, Kilde: ADAM[Trn_h] - ADAM[Tr_o_h] + ADAM[Trks] + ADAM[Trr_hc_o]"
    vHhFraVirk[t] "Andre nettooverførsler fra virksomhederne til husholdningerne, Kilde: ADAM[Tknr_h] + ADAM[Trn_h] - ADAM[Tr_o_h] + ADAM[Trks] + ADAM[Trr_hc_o]"
    vHhTilUdl[t] "Skat til udlandet og nettopensionsbetalinger til udlandet, Kilde: ADAM[Syn_e] + (ADAM[Typc_cf_e] - ADAM[Tpc_e_z]) - ADAM[Typc_e_h] - ADAM[Tpc_h_e] + vtPALudl"
    vHhFraMigration[aTot,t]$(t.val > %AgeData_t1%)
    vHhFormue[a_,t]$(aTot[a_]) "Samlet formue inklusiv bolig."
    vHhPensIndb[pensTot,aTot,t]$(t.val > %NettoFin_t1%)
    vHhPensUdb[pensTot,aTot,t]$(t.val > %NettoFin_t1%)
    vHhPensAfk[pensTot,aTot,t]$(t.val > %NettoFin_t1%)
    
    mrHhAktAfk[portf_,t]$(portf[portf_]) "Husholdningens marginale afkast efter skat for aktive/passiv typen."
    mrHhPasAfk[portf_,t]$(portf[portf_]) "Husholdningens marginale afkast efter skat for aktive/passiv typen."
    mrHhxAfk[t] "Marginalt afkast efter skat på vHhx (husholdningernes formue ekskl. pension, bolig og realkreditgæld)."
    dvHhxAfk2dvBolig[t]$(t.val > %NettoFin_t1%) "Marginal ændring i afkastet på vHhx efter skat, når boligværdien ændrer sig (lagget effekt via pBoligRigid)"
    rHhAktAfk[portf_,t]$(portf[portf_]) "Husholdningens samlede afkastrate for aktiv/passiv typen."
    rHhPasAfk[portf_,t]$(portf[portf_]) "Husholdningens samlede afkastrate for aktiv/passiv typen."
    rBoligOmkRest[t] "Øvrige ejerboligomkostninger ift. boligens værdi."
    jrHhAktOmv[portf_,t]$(pensPortf[portf_]) "J-led som dækker forskel mellem husholdningens rente og den gennemsnitlige omvurdering på aktivet/passivet."
    rRealKred2Bolig[aTot,t]
    jvHhPensAfk[pens_,a_,t]$(aTot[a_] and pens[pens_] and t.val > %NettoFin_t1%) "Aldersfordelt additivt j-led"
    rPensIndb[pens,aTot,t]$(t.val > %NettoFin_t1%)
    rPensUdb[pens,aTot,t]$(t.val > %NettoFin_t1% and (d1vHhPens[pens,t] or d1vHhPens[pens,t-1]))
    rPensArv[pens,a_,t]$(aTot[a_] and t.val > %AgeData_t1% and (d1vHhPens[pens,t] or d1vHhPens[pens,t-1])) "Andel af pensionsformue, som udbetales i tilfælde af død."
    rKolPensUdb[t]$(t.val > %NettoFin_t1%) "Kolletiv pensionsudbetalingsrate"
    rKolPensIndb[t]$(t.val > %NettoFin_t1%) "Kolletiv pensionsindbetalingsrate"

    rRenteBankGaeld[t] "Pengeinstitutternes effektive udlånsrente. Kilde: ADAM[iwlo]"
    rRenteBankIndskud[t] "Pengeinstitutternes effektive indskudsrente. Kilde: ADAM[iwde]"
  ; 

  $GROUP G_HhIncome_endo G_HhIncome_endo$(tx0[t]); # Restrict endo group to tx0[t]

  $GROUP G_HhIncome_exogenous_forecast
    ErAktieAfk_static[t] "Husholdningernes forventede aktieafkast i historisk periode."
    rPensArv[pens,a_,t]$(a[a_])
    rPensUdb_a[pens,a,t] "Aldersspecifikt led i pensionsudbetalingsrate."
    rPensIndb2loensum[pens_,a_,t] "Pensionsindbetalinger ift. lønsum i pensionsmodel"
    rPensAfk2Pens[pens_,a_,t] "Pensionsafkast ift. pensionsformue i pensionsmodel"
    rHhAktOmk[portf_,t]$(pensPortf[portf_]) "Administrations- og investeringsomkostningsrate knyttet til finansielle aktiver"
    rPensIndb_a[pens,a,t] "Aldersspecifikt led i pensionsindbetalingsrate."
  ;
  $GROUP+ G_exogenous_forecast G_HhIncome_exogenous_forecast$(tx1[t]);

  $GROUP G_HhIncome_forecast_as_zero
    jvHhPensAfk
    jrHhPensAfk[pens_,t] "Ikke-aldersfordelt multiplikativt j-led"
    jfrPensIndb[pens,t] "J-led på rPensIndb"
    jfrPensUdb[pens,t] "J-led på rPensUdb"
    jmrHhxAfk[t] "J-led."
    jrHhAktRenter[portf_,t] "J-led som dækker forskel mellem husholdningens rente og den gennemsnitlige rente på aktivet/passivet."
    jrHhPasRenter[portf_,t] "J-led som dækker forskel mellem husholdningens rente og den gennemsnitlige rente på aktivet/passivet."
    jrHhAktOmv[portf_,t]$(not pensPortf[portf_]) "J-led som dækker forskel mellem husholdningens rente og den gennemsnitlige omvurdering på aktivet/passivet."
    jrHhPasOmv[portf_,t] "J-led som dækker forskel mellem husholdningens rente og den gennemsnitlige omvurdering på aktivet/passivet."
    jvKolPensOmv[t] "j-led"
    jvKolPensAfk[t] "j-led"
  ;
  $GROUP+ G_forecast_as_zero G_HhIncome_forecast_as_zero$(tx1[t]);

  $GROUP G_HhIncome_ARIMA_forecast
    rBidragsSats[t] "Gennemsnitlig bidragssats på realkreditlån, ultimo året. Kilde: ADAM[iwbid]"
    rHhAktOmk[portf_,t]$(Bank[portf_])
    rHhPasOmk[portf_,t]$(Bank[portf_])
  ;
  $GROUP+ G_ARIMA_forecast G_HhIncome_ARIMA_forecast;

  $GROUP G_HhIncome_constants
    rRealKredTraeg "Træghed i pBoligRigid."
  ;
  $GROUP+ G_constants G_HhIncome_constants;

  $GROUP G_HhIncome_fixed_forecast
    rPensUdb[pens,a_,t]$((aTot[a_] or a15t100[a_]) and sameas('Kap',pens))

    # Portfolio
    rHhFraVirkKap[t] "Nettokapitaloverførsler fra virksomhederne til husholdningerne ift. BNP."
    rHhFraVirkOev[t] "Andre nettooverførsler fra virksomhederne til husholdningerne ift. BNP."
    rHhTilUdlRest[t] "Andre nettooverførsler fra virksomhederne til udlandet ift. BNP."
    cHh_t[portf_,t] "Tidsvariant additivt led i husholdningens aktiv-beholdninger, vHhAkt."
    dvHhAkt2dvHhx[portf_,t] "Ændring i husholdningens finansielle aktiver, vHhAkt, for en ændring i formuen vHhx (eksklusiv pension og bolig)."
    dvHhPas2dvHhx[portf_,t] "Ændring i husholdningens passiver, vHhPas, for en ændring i formuen vHhx (eksklusiv pension og bolig)."    
    dvHhAkt2dvBolig[portf_,t] "Ændring i husholdningers finansielle aktiver, vHhAkt, for en ændring i bolig-formuen vBolig."
    dvHhPas2dvBolig[portf_,t] "Ændring i husholdningers passiver, vHhPas, for en ændring i bolig-formuen vBolig."
    rBoligOmkRestRes[t] "Øvrige ejerboligomkostninger ift. boligens værdi - residual efter materialer, løn og ejendomsværdiskat."
    rRealKred2Bolig_a[a,t] "Aldersspecifikt led i husholdningernes langsigtede realkreditgæld relativt til deres boligformue."
    rRealKred2Bolig_t[t] "Tidsvariant led i husholdningernes langsigtede realkreditgæld relativt til deres boligformue."
    tPensKor[t] "Ca. skattesats på ubeskattet pensionsformue til beregning af vHhFormue."
    rKolPensIndb2ATPIndb[t] "Indbetalingsrate for kollektiv pension ift. indbetalingsrate for ATP-pension"
    rKolPensUdb2ATPUdb[t] "Udbetalingsrate for kollektiv pension ift. udbetalingsrate for ATP-pension"
  ;
  $GROUP+ G_fixed_forecast G_HhIncome_fixed_forecast;
$ENDIF

# ======================================================================================================================
# Equations
# ======================================================================================================================
$IF %stage% == "equations":
  $BLOCK B_HhIncome_static$(tx0[t])
    # ------------------------------------------------------------------------------------------------------------------
    # Housing
    # ------------------------------------------------------------------------------------------------------------------
    E_vLejeAfEjerBolig[t]..
      vLejeAfEjerBolig[t] =E= vC['cBol',t]
                            - vCLejeBolig[aTot,t]
                            - rBoligOmkRest[t] * vBolig[aTot,t-1]/fv;

    E_rBoligOmkRest[t]..
      rBoligOmkRest[t] =E= (vR['bol',t] + vLoensum['bol',t] + vSelvstLoen['bol',t] + vtGrund['bol',t])
                           * qKBolig[t-1] / qK['iB','bol',t-1] / (vBolig[aTot,t-1]/fv) 
                           + rBoligOmkRestRes[t];

    E_vHhPas_RealKred_aTot_via_rRealKred2Bolig[t]$(t.val >= %NettoFin_t1%)..
      vHhPas['RealKred',aTot,t] =E= rRealKred2Bolig[aTot,t] * vBolig[aTot,t];

    E_pBoligRigid[t]..
      pBoligRigid[t] =E= (1-rRealKredTraeg) * pBolig[t] + rRealKredTraeg * pBoligRigid[t-1]/fp;

    # ------------------------------------------------------------------------------------------------------------------
    # Net financial assets budget constraint
    # ------------------------------------------------------------------------------------------------------------------
    E_vHhAkt_tot_aTot[t]$(t.val > %AgeData_t1%)..
      vHhAkt['tot',aTot,t] =E= sum(portf, vHhAkt[portf,aTot,t]);

    E_vHhPas_tot_aTot[t]$(t.val > %AgeData_t1%)..
      vHhPas['tot',aTot,t] =E= sum(portf, vHhPas[portf,aTot,t]);

    E_vHhNet[t]$(t.val > %AgeData_t1%)..
      vHhNet[t] =E= vHhAkt['tot',aTot,t] - vHhPas['tot',aTot,t];

    # Household income net of taxes and capital income
    E_vHhInd_aTot[t]$(t.val > %AgeData_t1%)..
      vHhInd[aTot,t] =E= vWHh[aTot,t]
                       + vOvf['HhTot',t]
                       + vHhPensUdb[pensTot,aTot,t] - vHhPensIndb[pensTot,aTot,t]
                       - vtHhx[aTot,t]
                       + vArv[aTot,t] + vArvKorrektion[aTot,t]
                       - vPensArv[pensTot,aTot,t] # Pension udbetalt til afdødes arvinge indgår både i vHhPensUdb[pens,tot] og vArv[tot]
                       + vHhNFErest[aTot,t];

    E_vtHh_aTot[t].. vtHh[aTot,t] =E= vtKilde[t] - vtAktieUdl[t]
                                    + vtHhAM[aTot,t]
                                    + vtPersRest[aTot,t]
                                    + vtHhVaegt[aTot,t]                
                                    + (vtPAL[t] - vtPALudl[t])
                                    + vtMedie[t]
                                    + vtArv[aTot,t]
                                    + vBidrag[aTot,t]
                                    + vtKirke[aTot,t]
                                    + jvtDirekte[t] + vtLukning[aTot,t];

    E_vtHhx_tot[t]$(t.val > %AgeData_t1%)..
      vtHhx[aTot,t] =E= vtBund[aTot,t] 
                      + vtMellem[aTot,t] 
                      + vtTop[aTot,t] 
                      + vtTopTop[aTot,t] 
                      + vtKommune[aTot,t] 
                      + vtAktieHh[aTot,t] 
                      + vtVirksomhed[aTot,t] 
                      + vtHhAM[aTot,t]
                      + (vtPersRest[aTot,t] - vtPersRestPensArv[aTot,t])
                      + vtHhVaegt[aTot,t]                
                      + vtMedie[t]
                      + vtArv[aTot,t]
                      + vBidrag[aTot,t]
                      + vtKirke[aTot,t]
                      + vtLukning[aTot,t]
                      - vtHhxAfk[aTot,t]
                      + vRealkreditFradrag[aTot,t] # Realkredit fradrag indgår i vBoligUdgift
                      + vtKildeRest[t] + jvtDirekte[t];

    E_vHhNFErest_tot[t]$(t.val > %NettoFin_t1%)..
      vHhNFErest[aTot,t] =E= vOffTilHh[t] - vOffFraHh[t]
                           - vHhInvestx[aTot,t] + vSelvstKapInd[aTot,t]
                           + vHhFraVirk[t]
                           - vHhTilUdl[t];

    # Other transfers
    E_vHhFraVirk[t]$(t.val > %NettoFin_t1%).. vHhFraVirk[t] =E= vHhFraVirkKap[t] + vHhFraVirkOev[t]; 
    E_vHhFraVirkKap[t].. vHhFraVirkKap[t] =E= rHhFraVirkKap[t] * vBNP[t]; 
    E_vHhFraVirkOev[t]$(t.val > %NettoFin_t1%).. vHhFraVirkOev[t] =E= rHhFraVirkOev[t] * vBNP[t]; 

    E_vHhTilUdl[t]$(t.val > %NettoFin_t1%).. 
      vHhTilUdl[t] =E= - vHhFraMigration[aTot,t] + rHhTilUdlRest[t] * vBNP[t]; 

    E_vHhFraMigration_aTot[t]$(t.val > %AgeData_t1%)..
      vHhFraMigration[aTot,t] =E= sum(a$(a.val > 0), vHhFraMigration[a,t] * nPop[a,t]);

    # ------------------------------------------------------------------------------------------------------------------
    # Marginal rates of return
    # ------------------------------------------------------------------------------------------------------------------
    # Omvurderinger på husholdningernes bank-gæld og -indeståender indeholder store afstemningsled ("øvrige mængdemæssige ændringer"),
    # Vi ser derfor bort fra dem ift. marginaladfærd. På sigt udskilles øvrige mængdemæssige ændringer fra omvurderinger.
    E_mrHhPasAfk[portf,t]$(t.val > %Tax_t1%)..
      mrHhPasAfk[portf,t] =E= (1 - mtHhPasAfk[portf,t]) * (rHhPasAfk[portf,t] - jrHhPasOmv[portf,t]$bank[portf]);
    E_mrHhAktAfk[portf,t]$(t.val > %Tax_t1%)..
      mrHhAktAfk[portf,t] =E= (1 - mtHhAktAfk[portf,t]) * (rHhAktAfk[portf,t] - jrHhAktOmv[portf,t]$bank[portf]);

    # Marginalt afkast efter skat på vHhx (husholdningernes formue ekskl. pension, bolig og realkreditgæld) 
    E_mrHhxAfk[t]$(t.val > %AgeData_t1%)..
      mrHhxAfk[t] =E= sum(portf, dvHhAkt2dvHhx[portf,t-1] * mrHhAktAfk[portf,t]) 
                    - dvHhPas2dvHhx['Bank',t-1] * mrHhPasAfk['Bank',t]
                    + jmrHhxAfk[t];

    E_dvHhxAfk2dvBolig[t]$(t.val > %AgeData_t1%)..
      dvHhxAfk2dvBolig[t] =E= sum(portf, dvHhAkt2dvBolig[portf,t-1] * mrHhAktAfk[portf,t])
                            - dvHhPas2dvBolig['Bank',t-1] * mrHhPasAfk['Bank',t];

    # ------------------------------------------------------------------------------------------------------------------
    # Portfolio and capital income
    # ------------------------------------------------------------------------------------------------------------------
    # vHhx opdeles i aktiver og bankgæld
    E_vHhPas_Bank_aTot[t]$(t.val >= %NettoFin_t1%)..
      vHhPas['Bank',aTot,t] =E= sum(fin_akt, vHhAkt[fin_akt,aTot,t]) - vHhx[aTot,t];

    E_vHhAkt_aTot[portf,t]$(fin_akt[portf] and d1vHhAkt[portf,t] and t.val > %AgeData_t1%)..
      vHhAkt[portf,aTot,t] =E= (cHh_a[portf,aTot,t] + cHh_t[portf,t] * nPop[aTot,t]) * vBVT2hLsnit[t]
                             + dvHhAkt2dvHhx[portf,t] * vHhx[aTot,t]
                             + dvHhAkt2dvBolig[portf,t] * pBoligRigid[t] * qBolig[aTot,t];

    E_rHhAktAfk[portf,t]$(t.val > %NettoFin_t1%)..
      rHhAktAfk[portf,t] =E= rRente[portf,t] + rOmv[portf,t] - rHhAktOmk[portf,t]
                             + jrHhAktRenter[portf,t] + jrHhAktOmv[portf,t];

    # Vi bestemmer j-led på pensionsafkast nedefra - dvs. fordelt på alder og pensionstype
    # J-leddet på omvurderingerne på pension fastsættes så pensionsafkastet ekskl. PAL-skat samt administrations- og investeringsomkostninger
    # er ens uanset om det bestemmes nedefra eller som her 
    E_jrHhAktOmv_PensTot[t]$(t.val > %NettoFin_t1%)..
      vHhPensAfk[pensTot,aTot,t] =E= rHhAktAfk['pensTot',t] * vHhAkt['pensTot',aTot,t-1]/fv 
                                     - (vtPAL[t] - vtPALudl[t]);
    # Vi har ikke indsat j-led i ovenstående relation for rHhAktAfk['pensTot',t], da denne ikke er fordelt på pens og a
#      (jrHhAktRenter['pensTot',t] + jrHhAktOmv['pensTot',t]) * vHhAkt['pensTot',aTot,t-1]/fv =E= 
#      sum(pens, jvHhPensAfk[pens,aTot,t] + jrHhPensAfk[pens,t] * vHhPens[pens,aTot,t-1]/fv);

    E_rHhPasAfk[portf,t]$(t.val > %NettoFin_t1%)..
      rHhPasAfk[portf,t] =E= rRente[portf,t] + rOmv[portf,t] + rHhPasOmk[portf,t] + jrHhPasRenter[portf,t] + jrHhPasOmv[portf,t];

    E_vHhAktRenter[portf,t]$(d1vHhAkt[portf,t] and t.val > %NettoFin_t1%)..
      vHhAktRenter[portf,t] =E= (rRente[portf,t] + jrHhAktRenter[portf,t]) * vHhAkt[portf,aTot,t-1]/fv;

    E_vHhPasRenter[portf,t]$(d1vHhPas[portf,t] and t.val > %NettoFin_t1%)..
      vHhPasRenter[portf,t] =E= (rRente[portf,t] + jrHhPasRenter[portf,t]) * vHhPas[portf,aTot,t-1]/fv;

    E_vHhNetRenter[t]$(t.val > %NettoFin_t1%)..
      vHhNetRenter[t] =E= sum(portf$(not Guld[portf]), vHhAktRenter[portf,t]) - sum(portf$(RealKred[portf] or Bank[portf]), vHhPasRenter[portf,t]);

    E_vHhAktOmv[portf,t]$(d1vHhAkt[portf,t] and t.val > %NettoFin_t1%)..
      vHhAktOmv[portf,t] =E= (rOmv[portf,t] + jrHhAktOmv[portf,t]) * vHhAkt[portf,aTot,t-1]/fv;

    E_vHhPasOmv[portf,t]$(d1vHhPas[portf,t] and t.val > %NettoFin_t1%)..
      vHhPasOmv[portf,t] =E= (rOmv[portf,t] + jrHhPasOmv[portf,t]) * vHhPas[portf,aTot,t-1]/fv;

    E_jvHhOmv[t]$(t.val > %NettoFin_t1%)..
      jvHhOmv[t] =E= sum(portf, jrHhAktOmv[portf,t] * vHhAkt[portf,aTot,t-1]/fv)
                     - sum(portf, jrHhPasOmv[portf,t] * vHhPas[portf,aTot,t-1]/fv);

    E_vHhOmv_tot[t]$(t.val > %NettoFin_t1%)..
      vHhOmv['Tot',t] =E= sum(portf, vHhAktOmv[portf,t]) - sum(portf, vHhPasOmv[portf,t]);

    # Administrations- og investeringsomkostninger
    E_vHhAktOmk[portf,t]$(t.val > %NettoFin_t1% and (bank[portf] or pensPortf[portf]))..
      vHhAktOmk[portf,t] =E= rHhAktOmk[portf,t] * vHhAkt[portf,aTot,t-1]/fv;

    E_vHhAktOmk_portfTot[t]$(t.val > %NettoFin_t1%)..
      vHhAktOmk['Tot',t] =E= sum(portf, vHhAktOmk[portf,t]);

    E_vHhPasOmk[portf,t]$(t.val > %NettoFin_t1% and (bank[portf] or RealKred[portf]))..
      vHhPasOmk[portf,t] =E= rHhPasOmk[portf,t] * vHhPas[portf,aTot,t-1]/fv;

    E_vHhPasOmk_portfTot[t]$(t.val > %NettoFin_t1%)..
      vHhPasOmk['Tot',t] =E= sum(portf, vHhPasOmk[portf,t]);

    E_rHhPasOmk_RealKredit[t]$(t.val > %NettoFin_t1%)..
      rHhPasOmk['RealKred',t] =E= rBidragsSats[t];

    # Forskellen mellem udlåns- og pengemarkedsrenten samt indlåns- og pengemarkedsrenten er FISIM
    E_rRenteBankGaeld[t]..
      rRenteBankGaeld[t] =E= rRente['Bank',t] + rHhPasOmk['Bank',t];

    E_rRenteBankIndskud[t]..
      rRenteBankIndskud[t] =E= rRente['Bank',t] - rHhAktOmk['Bank',t]; 

    # ------------------------------------------------------------------------------------------------------------------
    # Pensions
    # ------------------------------------------------------------------------------------------------------------------
    # Pensionsakkumulation
    E_vHhPens_aTot[pens,t]$(t.val > %NettoFin_t1%)..
      vHhPens[pens,aTot,t] =E= vHhPens[pens,aTot,t-1]/fv 
                             + vHhPensAfk[pens,aTot,t]
                             + vHhPensIndb[pens,aTot,t]
                             - vHhPensUdb[pens,aTot,t];
    # Pensionsafkast
    E_vHhPensAfk_aTot_via_jvHhPensAfk[pens,t]$(t.val > %NettoFin_t1%)..
      vHhPensAfk[pens,aTot,t] =E= (rRente['pensTot',t] + rOmv['pensTot',t] - rHhAktOmk['pensTot',t]) * vHhPens[pens,aTot,t-1]/fv
                                  - (vtPAL[t] - vtPALudl[t]) * vHhPens[pens,aTot,t-1]/vHhAkt['pensTot',aTot,t-1]
                                  + jrHhPensAfk[pens,t] * vHhPens[pens,aTot,t-1]/fv + jvHhPensAfk[pens,aTot,t] ;

    # Pensionsindbetalinger
    E_vHhPensIndb_aTot_via_rPensIndb[pens,t]$(t.val > %NettoFin_t1%)..
      vHhPensIndb[pens,aTot,t] =E= rPensIndb[pens,aTot,t] * vWHh[aTot,t] + vPensIndbOP[aTot,t]$ATP[pens];

    # Samlede pensionsudbetalinger pr. pensionstype
    E_vHhPensUdb_aTot_via_rPensUdb[pens,t]$(t.val > %NettoFin_t1%)..
      vHhPensUdb[pens,aTot,t] =E= rPensUdb[pens,aTot,t] * (vHhPens[pens,aTot,t-1]/fv + vHhPensAfk[pens,aTot,t]
                                                           + vHhPensIndb[pens,aTot,t]);

    # # Pensionsudbetalinger som går til arvinge
    E_vPensArv_aTot_via_rPensArv[pens,t]$(t.val > %AgeData_t1%)..
      vPensArv[pens,aTot,t] =E= rPensArv[pens,aTot,t] * (vHhPens[pens,aTot,t-1]/fv + vHhPensAfk[pens,aTot,t]);

    # Samlet pensions- formue, indbetalinger, udbetalinger og afkast er sum af pensionstyper
    E_vHhAkt_pensTot_aTot[t]$(t.val > %NettoFin_t1%)..
      vHhAkt['pensTot',aTot,t] =E= sum(pens, vHhPens[pens,aTot,t]);
    E_vHhPensIndb_pensTot_aTot[t]$(t.val > %NettoFin_t1%)..
      vHhPensIndb[pensTot,aTot,t] =E= sum(pens, vHhPensIndb[pens,aTot,t]);
    E_vHhPensUdb_pensTot_aTot[t]$(t.val > %NettoFin_t1%)..
      vHhPensUdb[pensTot,aTot,t] =E= sum(pens, vHhPensUdb[pens,aTot,t]);
    E_vPensArv_pensTot_aTot[t]$(t.val > %AgeData_t1%)..
      vPensArv[pensTot,aTot,t]   =E= sum(pens, vPensArv[pens,aTot,t]);
    E_vHhPensAfk_pensTot_aTot[t]$(t.val > %NettoFin_t1%)..
      vHhPensAfk[pensTot,aTot,t] =E= sum(pens, vHhPensAfk[pens,aTot,t]);

    # Pensionsformue efter skat-approksimation
    E_vHhPensEfterSkat_tot[t]$(t.val >= %NettoFin_t1%).. 
      vHhPensEfterSkat[aTot,t] =E= vHhAkt['pensTot',aTot,t] - tPensKor[t] * (vHhPens['PensX',aTot,t] + vHhPens['ATP',aTot,t] + vHhPens['kap',aTot,t]);

    # ------------------------------------------------------------------------------------------------------------------
    # Nettofordringserhvervelse for husholdningerne
    # ------------------------------------------------------------------------------------------------------------------
    E_vHhNFE[t]$(t.val > %NettoFin_t1%)..
      vHhNFE[t] =E= vHhNet[t] - vHhNet[t-1]/fv - vHhOmv['tot',t];

    # Other post model equations
    E_vHhFormue_tot[t]$(t.val >= %NettoFin_t1%)..
      vHhFormue[aTot,t] =E= vHhNet[t] + vBolig[aTot,t] - tPensKor[t] * (vHhPens['PensX',aTot,t] + vHhPens['ATP',aTot,t] + vHhPens['kap',aTot,t]);

    # ==================================================================================================================
    # Household accounting aggregated over age
    # ==================================================================================================================
    E_vDispInd[t]$(t.val > %NettoFin_t1%)..
      vDispInd[t] =E= vWHh[aTot,t] 
                    + vSelvstKapInd[aTot,t]
                    + vOvf['HhTot',t]
                    - vtHh[aTot,t] + vtArv[aTot,t]
                    + vHhNetRenter[t]
                    + vKolPensKor[t]
                    + vLejeAfEjerBolig[t]
                    + vOffTilHhNPISH[t] + vOffTilHhTillaeg[t] + vOffTilHhRest[t] - vOffFraHh[t]
                    + vHhFraVirkOev[t] - vHhTilUdl[t];

    # Disponibel indkomst beregnes, hvor kollektive pensionsformue ikke medtages - dvs. nettoudbetalinger medtages i stedet for formueindkomst (formueindkomst er ekskl. omvurderinger i NR)
    # NB: Øgede omvurderinger påvirker vDispInd negativt via PAL-skat på individuel pension, da skat men ikke indkomst er med
    E_vKolPensKor[t]$(t.val > %NettoFin_t1%)..
      vKolPensKor[t] =E= vKolPensUdb[t] - vKolPensIndb[t] - (vKolPensAfk[t] - vKolPensOmv[t]);

    E_vKolPensUdb[t]$(t.val > %NettoFin_t1%)..
      vKolPensUdb[t] =E= rKolPensUdb[t] * (vKolPens[t-1]/fv + vKolPensAfk[t] + vKolPensIndb[t]);

    E_vKolPensIndb[t]$(t.val > %NettoFin_t1%)..
      vKolPensIndb[t] =E= rKolPensIndb[t] * vWHh[aTot,t] + vPensIndbOP[aTot,t];

    E_vKolPensAfk[t]$(t.val > %NettoFin_t1%)..
      vKolPensAfk[t] =E= (rRente['pensTot',t] + rOmv['pensTot',t]) * vKolPens[t-1]/fv
                         - (vtPAL[t] - vtPALudl[t]) * vKolPens[t-1]/vHhAkt['pensTot',aTot,t-1]
                         + jvKolPensAfk[t];

    E_vKolPensOmv[t]$(t.val > %NettoFin_t1%)..
      vKolPensOmv[t] =E= (rOmv['pensTot',t] + jrHhAktOmv['pensTot',t]) * vKolPens[t-1]/fv + jvKolPensOmv[t];

    E_vKolPens[t]$(t.val > %NettoFin_t1%)..
      vKolPens[t] =E= vKolPens[t-1]/fv + vKolPensAfk[t] + vKolPensIndb[t] - vKolPensUdb[t]; 

    E_rKolPensUdb[t]$(t.val > %NettoFin_t1%)..
      rKolPensUdb[t] =E= rKolPensUdb2ATPUdb[t] * rPensUdb['ATP',aTot,t];

    E_rKolPensIndb[t]$(t.val > %NettoFin_t1%)..
      rKolPensIndb[t] =E= rKolPensIndb2ATPIndb[t] * rPensIndb['ATP',aTot,t];
  $ENDBLOCK

  #  $BLOCK B_HhIncome_forwardlooking
  #  $ENDBLOCK

  $BLOCK B_HhIncome_a$(tx0[t])
    # ==================================================================================================================
    # Household accounting disaggregated by age
    # ==================================================================================================================

    # ==================================================================================================================
    # Composition effects and aggregate parameters tie together aggregate and disaggregate systems
    # ==================================================================================================================
    E_rPensIndb[pens,a,t]$(a15t100[a] and t.val > %AgeData_t1%)..
      rPensIndb[pens,a,t] =E= rPensIndb_a[pens,a,t] * (1 + jfrPensIndb[pens,t])
                           / (rPensIndb_a[pens,a,t] * (1 + jfrPensIndb[pens,t])
                              + (1 - rPensIndb_a[pens,a,t]) * (1 - jfrPensIndb[pens,t]));

    E_rPensUdb[pens,a,t]$(a15t100[a] and t.val > %AgeData_t1% and (d1vHhPens[pens,t] or d1vHhPens[pens,t-1]))..
      rPensUdb[pens,a,t] =E= rPensUdb_a[pens,a,t] * (1 + jfrPensUdb[pens,t])
                           / (rPensUdb_a[pens,a,t] * (1 + jfrPensUdb[pens,t])
                              + (1 - rPensUdb_a[pens,a,t]) * (1 - jfrPensUdb[pens,t]));

    # ==================================================================================================================
    # Household accounting disaggregated by age
    # ==================================================================================================================
    # ------------------------------------------------------------------------------------------------------------------
    # Housing
    # ------------------------------------------------------------------------------------------------------------------
    E_rRealKred2Bolig[a,t]$(a18t100[a] and t.val > %AgeData_t1%)..
      rRealKred2Bolig[a,t] =E= (rRealKred2Bolig_a[a,t] + rRealKred2Bolig_t[t]) * pBoligRigid[t] / pBolig[t];

    E_vHhPas_RealKred[a,t]$(a18t100[a] and t.val > %AgeData_t1%)..
      vHhPas['RealKred',a,t] =E= rRealKred2Bolig[a,t] * vBolig[a,t];

    # ------------------------------------------------------------------------------------------------------------------
    # Net financial assets budget constraint
    # ------------------------------------------------------------------------------------------------------------------
    E_vHhInd[a,t]$(a0t100[a] and t.val > %AgeData_t1%)..
      vHhInd[a,t] =E= vWHh[a,t]
                    + vHhOvf[a,t]
                    + vHhPensUdb[pensTot,a,t] - vHhPensIndb[pensTot,a,t]
                    - vtHhx[a,t]
                    + vArv[a,t] + vArvKorrektion[a,t]
                    + vHhNFErest[a,t];

    # Aldersfordelt vtHh, dog er vtEjd, vtDoedsbo, vtPensArv og vtPAL fjernet, da de fratrækkes i vBoligUdgift, vArv og vHhPensUdb. Endelig fjernes skat på kapitalindkomst vtHhxAfk.
    E_vtHhx[a,t]$(a0t100[a] and t.val > %AgeData_t1%)..
      vtHhx[a,t] =E= vtBund[a,t] 
                   + vtMellem[a,t] 
                   + vtTop[a,t] 
                   + vtTopTop[a,t] 
                   + vtKommune[a,t] 
                   + vtAktieHh[a,t] 
                   + vtVirksomhed[a,t] 
                   + vtHhAM[a,t]
                   + vtPersRest[a,t]
                   + vtHhVaegt[a,t]                
                   + utMedie[t] * vSatsIndeks[t] * a18t100[a]
                   + vtArv[a,t]
                   + vBidrag[a,t]
                   + vtKirke[a,t]
                   + vtLukning[a,t]
                   - vtHhxAfk[a,t]
                   + vRealkreditFradrag[a,t] # Realkredit fradrag indgår i vBoligUdgift
                   + vtKildeRest[t] * vtKommune[a,t] / vtKommune[aTot,t]
                   + jvtDirekte[t] / nPop[aTot,t];

    E_vHhNFErest[a,t]$(a0t100[a] and t.val > %AgeData_t1%)..
      vHhNFErest[a,t] =E= vHhFraMigration[a,t]
                        + (vHhNFErest[aTot,t] - vHhFraMigration[aTot,t]) * (vWHh[a,t] + vHhOvf[a,t]) / (vWHh[aTot,t] + vOvf['HhTot',t]);

    # Vi antager at ind/ud-vandrere kommer og går med samme formue, som de øvrige i samme aldersgruppe
    E_vHhFraMigration[a,t]$(a.val > 0 and t.val > %AgeData_t1%)..
      vHhFraMigration[a,t] =E= (1-fMigration[a,t]) # (nPop[a,t] - rOverlev[a-1,t-1] * nPop[a-1,t-1]) / nPop[a,t]
                             * ((1+mrHhxAfk[t]) * vHhx[a-1,t-1]/fv + vArvBolig[a,t] + vHhPensEfterSkat[a,t]);

    # ------------------------------------------------------------------------------------------------------------------
    # Portfolio and capital income
    # ------------------------------------------------------------------------------------------------------------------
    # vHhx opdeles i aktiver og bankgæld
    E_vHhPas_Bank[a,t]$(t.val > %AgeData_t1%)..
      vHhPas['Bank',a,t] =E= sum(fin_akt, vHhAkt[fin_akt,a,t]) - vHhx[a,t];

    E_vHhAkt[portf,a,t]$(fin_akt[portf] and d1vHhAkt[portf,t] and t.val > %AgeData_t1%)..
      vHhAkt[portf,a,t] =E= (cHh_a[portf,a,t] + cHh_t[portf,t]) * vBVT2hLsnit[t]
                            + dvHhAkt2dvHhx[portf,t] * vHhx[a,t]
                            + dvHhAkt2dvBolig[portf,t] * pBoligRigid[t] * qBolig[a,t];

    E_vtHhxAfk[a,t]$(a.val > 0 and t.val > %AgeData_t1%)..
      vtHhxAfk[a,t] =E= sum(portf$(obl[portf] or bank[portf]), mtHhAktAfk[portf,t] * rHhAktAfk[portf,t] * vHhAkt[portf,a-1,t-1]/fv * fMigration[a,t])
                      + vtAktieHh[a,t]
                      - mtHhPasAfk['Bank',t] * rHhPasAfk['Bank',t] * vHhPas['Bank',a-1,t-1]/fv * fMigration[a,t];

    E_vRealkreditFradrag[a,t]$(a.val > 0 and t.val > %AgeData_t1%)..
      vRealkreditFradrag[a,t] =E= mtHhPasAfk['RealKred',t] * rHhPasAfk['RealKred',t] * vHhPas['RealKred',a-1,t-1]/fv * fMigration[a,t];

    # ------------------------------------------------------------------------------------------------------------------
    # Pensions
    # ------------------------------------------------------------------------------------------------------------------
    # Pensionsakkumulation
    # Formue og afkast ganges med nPop[a-1,t-1]/nPop[a,t], da der udbetales bonus alt efter, hvor mange der overlever
    E_vHhPens[pens,a,t]$(a15t100[a] and t.val > %AgeData_t1%)..
      vHhPens[pens,a,t] =E= (vHhPens[pens,a-1,t-1]/fv + vHhPensAfk[pens,a,t] - vPensArv[pens,a,t] * (1-rOverlev[a-1,t-1]))
                          * nPop[a-1,t-1] / nPop[a,t]
                          + vHhPensIndb[pens,a,t] - vHhPensUdb[pens,a,t];

    # Pensionsafkast
    E_vHhPensAfk[pens,a,t]$(a.val >= 15 and t.val > %AgeData_t1%)..
      vHhPensAfk[pens,a,t] =E= (rRente['pensTot',t] + rOmv['pensTot',t] - rHhAktOmk['pensTot',t]) * vHhPens[pens,a-1,t-1]/fv
                             - (vtPAL[t] - vtPALudl[t]) * vHhPens[pens,a-1,t-1]/vHhAkt['pensTot',aTot,t-1]
                             + jrHhPensAfk[pens,t] * vHhPens[pens,a-1,t-1]/fv + jvHhPensAfk[pens,a,t] ;

    # Pensionsindbetalinger
    E_vHhPensIndb[pens,a,t]$(a15t100[a] and t.val > %AgeData_t1%)..
      vHhPensIndb[pens,a,t] =E= rPensIndb[pens,a,t] * vWHh[a,t] + vPensIndbOP[a,t]$ATP[pens];

    # Pensionsudbetalinger til levende og døde
    E_vHhPensUdb[pens,a,t]$(a15t100[a] and t.val > %AgeData_t1%)..
      vHhPensUdb[pens,a,t] =E= rPensUdb[pens,a,t] 
                              * ((vHhPens[pens,a-1,t-1]/fv + vHhPensAfk[pens,a,t] 
                                  - vPensArv[pens,a,t] * (1-rOverlev[a-1,t-1])) * nPop[a-1,t-1] / nPop[a,t]
                                 + vHhPensIndb[pens,a,t]);

    E_vPensArv[pens,a,t]$(a.val >= 15 and t.val > %AgeData_t1%)..
      vPensArv[pens,a,t] =E= rPensArv[pens,a,t] * (vHhPens[pens,a-1,t-1]/fv + vHhPensAfk[pens,a,t]);

    # Samlet pensions- formue, indbetalinger, udbetalinger og afkast er sum af pensionstyper
    E_vHhAkt_pensTot[a,t]$(a15t100[a] and t.val > %AgeData_t1%)..
      vHhAkt['pensTot',a,t] =E= sum(pens, vHhPens[pens,a,t]);
    E_vHhPensIndb_pensTot[a,t]$(a15t100[a] and t.val > %AgeData_t1%)..
      vHhPensIndb[pensTot,a,t] =E= sum(pens, vHhPensIndb[pens,a,t]);
    E_vHhPensUdb_pensTot[a,t]$(a15t100[a] and t.val > %AgeData_t1%)..
      vHhPensUdb[pensTot,a,t] =E= sum(pens, vHhPensUdb[pens,a,t]);
    E_vPensArv_pensTot[a,t]$(a.val >= 15 and t.val > %AgeData_t1%)..
      vPensArv[pensTot,a,t] =E= sum(pens, vPensArv[pens,a,t]);
    E_vHhPensAfk_pensTot[a,t]$(a.val >= 15 and t.val > %AgeData_t1%)..
      vHhPensAfk[pensTot,a,t] =E= sum(pens, vHhPensAfk[pens,a,t]);

    # Other post model equations
    # Formuebegreb
    E_vHhAkt_tot[a,t]$(t.val > %AgeData_t1%)..
      vHhAkt['tot',a,t] =E= sum(portf, vHhAkt[portf,a,t]);

    E_vHhPas_tot[a,t]$(t.val > %AgeData_t1%)..
      vHhPas['tot',a,t] =E= sum(portf, vHhPas[portf,a,t]);

    E_vHhFormue[a,t]$(a0t100[a] and t.val > %AgeData_t1%)..
      vHhFormue[a,t] =E= sum(portf, vHhAkt[portf,a,t] - vHhPas[portf,a,t]) + vBolig[a,t] - tPensKor[t] * (vHhPens['PensX',a,t] + vHhPens['ATP',a,t] + vHhPens['kap',a,t]);
  
    E_vHhPensEfterSkat[a,t]$(a0t100[a] and t.val > %AgeData_t1%)..
      vHhPensEfterSkat[a,t] =E= vHhAkt['pensTot',a,t] - tPensKor[t] * (vHhPens['PensX',a,t] + vHhPens['ATP',a,t] + vHhPens['kap',a,t]);
 
    E_vHhIndMv[a,t]$(a18t100[a] and t.val > %AgeData_t1%)..
      vHhIndMv[a,t] =E= vHhInd[a,t] + (rRealKred2Bolig[a,t] * pBolig[t] - rRealKred2Bolig[a-1,t-1] * pBolig[t-1]) 
                                      * qBolig[a-1,t-1]/fv * fMigration[a,t];
  $ENDBLOCK

  $BLOCK B_HhIncome_a_tot$(tx0[t])
    # Bemærk at afkastet til beskatning ikke er lig rHhAktAfk * vHhAkt[aTot,t-1] pga. død
    E_vtHhxAfk_aTot[t]$(t.val > %AgeData_t1%)..
      vtHhxAfk[aTot,t] =E= sum(a, vtHhxAfk[a,t] * nPop[a,t]);
    E_vRealkreditFradrag_aTot[t]$(t.val > %AgeData_t1%)..
      vRealkreditFradrag[aTot,t] =E= sum(a, vRealkreditFradrag[a,t] * nPop[a,t]);

     # Portfolio
    E_cHh_a_aTot[portf,t]$(fin_akt[portf] and d1vHhAkt[portf,t] and t.val > %AgeData_t1%)..
      vHhAkt[portf,aTot,t] =E= sum(a, vHhAkt[portf,a,t] * nPop[a,t]);

    # Pensionsindbetalinger
    E_vHhPensIndb_aTot[pens,t]$(t.val > %AgeData_t1%)..
      vHhPensIndb[pens,aTot,t] =E= sum(a, vHhPensIndb[pens,a,t] * nPop[a,t]);

    # Vi beregner kun med log j-ledet, hvis j-ledet er forskelligt fra 0 eller endogeniseret, da det er problematisk at løse
    E_vHhPensUdb_aTot[pens,t]$(t.val > %AgeData_t1% and (d1vHhPens[pens,t-1] or d1vHhPens[pens,t-1]))..  # Alderspensionen eksisterer først fra 2013 og frem
      vHhPensUdb[pens,aTot,t] =E= sum(a, vHhPensUdb[pens,a,t] * nPop[a,t]) + vPensArv[pens,aTot,t];

    # Pensionsudbetalinger som går til arvinge
    E_vPensArv_aTot[pens,t]$(t.val > %AgeData_t1% and (d1vHhPens[pens,t-1] or d1vHhPens[pens,t-1]))..
      vPensArv[pens,aTot,t] =E= sum(a, vPensArv[pens,a,t] * nPop[a-1,t-1] * (1-rOverlev[a-1,t-1]));

    E_vHhPensAfk_aTot[pens,t]$(t.val > %AgeData_t1%)..
      vHhPensAfk[pens,aTot,t] =E= sum(a, vHhPensAfk[pens,a,t] * nPop[a-1,t-1]);

    E_vHhPas_RealKred_aTot[t]$(t.val > %AgeData_t1%)..
      vHhPas['RealKred',aTot,t] =E= sum(a, vHhPas['RealKred',a,t] * nPop[a,t]);

    # ------------------------------------------------------------------------------------------------------------------
    # Pensions
    # ------------------------------------------------------------------------------------------------------------------
    # Other post model equations
    # Formuebegreb

    E_vHhIndMv_tot[t]$(t.val > %AgeData_t1%).. 
      vHhIndMv[aTot,t] =E= sum(a$(a18t100[a]), vHhIndMv[a,t] * nPop[a,t]);

  $ENDBLOCK

  MODEL M_HhIncome /
    B_HhIncome_static
    #  B_HhIncome_forwardlooking
    B_HhIncome_a
    B_HhIncome_a_tot
  /; 
  model M_base / M_HhIncome /;

  $GROUP G_HhIncome_static
    G_HhIncome_endo
   -G_HhIncome_endo_a # Påvirker alene aldersfordelte størrelser
   -G_HhIncome_endo_a_tot
  ;
  model M_static / B_HhIncome_static /;
  $GROUP+ G_static G_HhIncome_static;
  $GROUP+ G_Endo G_HhIncome_endo;
$ENDIF

$IF %stage% == "exogenous_values":  
# ======================================================================================================================
# Load data
# ======================================================================================================================
  # Totaler og aggregater fra makrobk indlæses
  $GROUP G_HhIncome_makrobk
    vHhAkt$(aTot[a_] and t.val >= %NettoFin_t1%), vHhPas$(aTot[a_] and t.val >= %NettoFin_t1%), vHhNet
    vBolig$(aTot[a_]), vHhNFErest$(aTot[a_]), rRealKred2Bolig$(aTot[a_])
    vHhNetRenter, vHhAktRenter, vHhPasRenter, vHhOmv, vHhAktOmv, vHhPasOmv, vHhNFE
    vKolPensKor$(t.val > %NettoFin_t1%), vKolPens, vKolPensIndb$(t.val > %NettoFin_t1%), vKolPensUdb$(t.val > %NettoFin_t1%)
    vLejeAfEjerBolig
    vHhFraVirkOev, vHhFraVirkKap, vHhTilUdl, vHhPens$(pens[pens_] and aTot[a_])
    vHhPensIndb$(aTot[a_] and t.val >= %NettoFin_t1%), vHhPensUdb$(aTot[a_] and t.val >= %NettoFin_t1%), vHhPensAfk$(aTot[a_] and t.val >= %NettoFin_t1%)
    vDispInd$(t.val >= 2000)
    rBidragsSats, rRenteBankIndskud, rRenteBankGaeld
  ;
  @load(G_HhIncome_makrobk, "../Data/Makrobk/makrobk.gdx")

  # Aldersfordelt data fra aldersprofiler indlæses
  $GROUP G_HhIncome_aldersprofiler     
    vHhAkt$(a[a_] and not pensPortf[portf_]), vHhPas$(a[a_])
    vBolig$(a[a_]), vHhNFErest$(a[a_]), rRealKred2Bolig$(a[a_])
    dvHhAkt2dvHhx, dvHhPas2dvHhx, dvHhAkt2dvBolig, dvHhPas2dvBolig
  ; 
  $GROUP G_HhIncome_aldersprofiler
    G_HhIncome_aldersprofiler$(t.val >= %AgeData_t1%)
  ;
  @load(G_HhIncome_aldersprofiler, "../Data/Aldersprofiler/aldersprofiler.gdx")

  $GROUP G_HhIncome_pension
    # Pensionsvariable dækker alle datadækkede år
    vHhAkt$(a[a_] and pensPortf[portf_]), vHhPens$(a[a_])
    rPensArv, rPensUdb_a, vHhPensAfk$(a[a_]), vHhPensIndb$(a[a_]), vHhPensUdb$(a[a_]), vPensArv
  ;
  @load(G_HhIncome_pension, "../Data/Pension/pension.gdx")


  # Variable som er datadækket og ikke må ændres af kalibrering
  $GROUP G_HhIncome_data 
    G_HhIncome_makrobk
    rPensUdb_a
  ; 
  # Variable som er datadækket, men data ændres lidt ved kalibrering
  $GROUP G_HhIncome_data_imprecise
    vHhNFErest$(aTot[a_])
    vHhNFE
#    vHhx$(aTot[a_])
#    vHhPas$(Bank[portf_] and aTot[a_])
#    vHhNet
    vHhPensIndb$((t.val >= %NettoFin_t1% and aTot[a_]) or (a[a_] and tAgeData[t]))
    vHhPensUdb$((t.val >= %NettoFin_t1% and aTot[a_]) or (a[a_] and tAgeData[t]))
    vDispInd$(t.val >= 2000)
    vHhNetRenter$(t.val = 2001 or t.val = 2002 or t.val = 2006 or t.val = 2013 or t.val = 2017 or t.val = 2018)
  ;

# ======================================================================================================================
# Exogenous variables
# ======================================================================================================================

  # Ca. skattesats på ubeskattet pensionsformue til beregning af formue-variable
  tPensKor.l[t] = 0.4;

  rRealKredTraeg.l = 0.8;

  rHhAktOmk.l[pensPortf,t] = 0.005;

# ======================================================================================================================
# Data assignment
# ======================================================================================================================

  #Set Dummy for household portfolio
  d1vHhAkt[portf_,t] = yes$(vHhAkt.l[portf_,aTot,t] <> 0);
  d1vHhPas[portf_,t] = yes$(vHhPas.l[portf_,aTot,t] <> 0);
  d1vHhPens[pens,t] = yes$(vHhPens.l[pens,aTot,t] <> 0);
  d1vHhPens[pensTot,t] = yes$(vHhAkt.l['pensTot',aTot,t] <> 0);
  #Initialt sættes pBoligRigid til boligprisen. 
  pBoligRigid.l[t] = pBolig.l[t] ; 

  qBolig.l[a,t]$(tData[t]) = vBolig.l[a,t] / pBolig.l[t];
$ENDIF

# ======================================================================================================================
# Static calibration
# ======================================================================================================================
$IF %stage% == "static_calibration":
  $GROUP G_HhIncome_static_calibration_base 
    G_HhIncome_endo
    -vLejeAfEjerBolig[t], rBoligOmkRestRes[t]
    -vHhAktRenter[portf,t], jrHhAktRenter[portf,t]$(t.val > %NettoFin_t1% and d1vHhAkt[portf,t]) 
    -vHhPasRenter[portf,t], jrHhPasRenter[portf,t]$(t.val > %NettoFin_t1% and d1vHhPas[portf,t]) 
    -vHhAktOmv[portf,t]$(not pensPortf[portf]), jrHhAktOmv[portf,t]$(t.val > %NettoFin_t1% and d1vHhAkt[portf,t] and not pensPortf[portf])
    -vHhPasOmv[portf,t], jrHhPasOmv[portf,t]$(t.val > %NettoFin_t1% and d1vHhPas[portf,t])
    -vKolPensKor$(t.val > %NettoFin_t1%), jvKolPensOmv$(t.val > %NettoFin_t1%)
    -vKolPens$(t.val > %NettoFin_t1%), jvKolPensAfk$(t.val > %NettoFin_t1%)
    -vKolPensIndb$(t.val > %NettoFin_t1%), rKolPensIndb2ATPIndb$(t.val > %NettoFin_t1%)
    -vKolPensUdb$(t.val > %NettoFin_t1%), rKolPensUdb2ATPUdb$(t.val > %NettoFin_t1%)

    ErAktieAfk_static$(t.val > %NettoFin_t1%) # E_ErAktieAfk_static
    -vHhFraVirkKap, rHhFraVirkKap
    -vHhFraVirkOev, rHhFraVirkOev
    -vHhTilUdl$(t.val >= 1995), rHhTilUdlRest$(t.val >= 1995)

    -rRenteBankIndskud, rHhAktOmk[Bank,t]
    -rRenteBankGaeld, rHhPasOmk[Bank,t]
  ;
  $BLOCK B_HhIncome_static_calibration_base$(tx0[t])
    # Forventet marginalafkast beregnes ud fra forventede afkast ikke realiserede
    E_ErAktieAfk_static[t]$(t.val > %NettoFin_t1%)..
      ErAktieAfk_static[t] =E= rAktieDrift[t] * vAktieDrift[t-1]/vAktie[t-1] 
                             + rRente['Obl',t] * vVirkAkt['Obl',t-1]/vAktie[t-1] 
                             + rRente['Bank',t] * vVirkAkt['Bank',t-1]/vAktie[t-1] 
                             + ErAktieAfk_static[t] * (vVirkAkt['IndlAktier',t-1] + vVirkAkt['UdlAktier',t-1]) / vAktie[t-1]
                             - rRente['Realkred',t] * vVirkPas['RealKred',t-1] / vAktie[t-1];
  $ENDBLOCK

  $GROUP G_HhIncome_static_calibration_newdata 
    G_HhIncome_static_calibration_base
    -G_HhIncome_endo_a
  # Beregninger af led som er endogene i aldersdel (skal være uændret, når de beregnes endogent)
    -vHhPas[RealKred,aTot,t], rRealKred2Bolig[aTot,t]
    -vHhPensAfk[pens,aTot,t], jrHhPensAfk[pens,t]
    -vHhPensIndb[pens,aTot,t], rPensIndb[pens,aTot,t]
    -vHhPensUdb[pens,aTot,t]$(d1vHhPens[pens,t] or d1vHhPens[pens,t-1])
      rPensUdb[pens,aTot,t]$(d1vHhPens[pens,t] or d1vHhPens[pens,t-1])
    -vHhAkt[fin_akt,aTot,t]$(d1vHhAkt[fin_akt,t]), cHh_a[fin_akt,aTot,t]$(d1vHhAkt[fin_akt,t])
  ;
  $GROUP G_HhIncome_static_calibration_newdata
    G_HhIncome_static_calibration_newdata$(tx0[t])
  ;
  $GROUP+ G_static_calibration_newdata G_HhIncome_static_calibration_newdata;

  $GROUP G_HhIncome_static_calibration
    G_HhIncome_static_calibration_base
    jmrHhxAfk[t]$(t.val > %NettoFin_t1%) # E_jmrHhxAfk
    -vHhPas[RealKred,a18t100,t]$(t.val > %AgeData_t1%), rRealKred2Bolig_a[a18t100,t]$(t.val > %AgeData_t1%)
    -vHhPensAfk[pens,a,t], jvHhPensAfk[pens,a_,t]$(aVal[a_] >= 15 and t.val > %AgeData_t1%)
    jrHhPensAfk[pens,t]$(t.val > %AgeData_t1%) # E_jrHhPensAfk
    -vHhPensIndb[pens,a15t100,t]$(t.val > %AgeData_t1%), rPensIndb_a[pens,a15t100,t]$(t.val > %AgeData_t1%)
    -vHhAkt[fin_akt,a_,t]$(d1vHhAkt[fin_akt,t] and aVal[a_] <> 70), cHh_a[fin_akt,a,t]$(d1vHhAkt[portf_,t] and t.val > %AgeData_t1%)  # Vi udlader én aldersgruppe, men eksogeniserer totalen       
  ;
  $GROUP G_HhIncome_static_calibration
    G_HhIncome_static_calibration$(tx0[t])
  ;
  $BLOCK B_HhIncome_Static_calibration$(tx0[t])
    E_jmrHhxAfk[t]$(t.val > %AgeData_t1%)..
      mrHhxAfk[t] =E= sum(portf$(IndlAktier[portf] or UdlAktier[portf]), dvHhAkt2dvHhx[portf,t-1] * (1-mtHhAktAfk[portf,t]) * ErAktieAfk_static[t])
                    + sum(portf$(Obl[portf] or Bank[portf]), dvHhAkt2dvHhx[portf,t-1] * mrHhAktAfk[portf,t]) 
                    - dvHhPas2dvHhx['Bank',t-1] * mrHhPasAfk['Bank',t];

    E_jrHhPensAfk[pens,t]$(t.val > %AgeData_t1%)..
      jvHhPensAfk[pens,aTot,t] =E= 0;
  $ENDBLOCK
  MODEL M_HhIncome_static_calibration /
    M_HhIncome
    B_HhIncome_static_calibration_base
    B_HhIncome_Static_calibration
  /;
  model M_static_calibration / M_HhIncome_static_calibration /;
  $GROUP+ G_static_calibration G_HhIncome_static_calibration;
$ENDIF

# ======================================================================================================================
# Dynamic calibration
# ======================================================================================================================
$IF %stage% == "deep_dynamic_calibration":
  $GROUP G_HhIncome_deep
    G_HhIncome_endo
    rPensIndb_a[pens,a15t100,tx1] # E_rPensIndb_a_forecast
  ;
  $GROUP G_HhIncome_deep G_HhIncome_deep$(tx0[t]);

  $BLOCK B_HhIncome_deep
    E_rPensIndb_a_forecast[pens,a,t]$(a15t100[a] and tx1[t])..
      vHhPensIndb[pens,a,t] / vWHh[a,t] =E= rPensIndb2loensum[pens,a,t] * vLoensum[sTot,t] / vWHh[aTot,t]; 

      #  vHhPensAfk[pens,a,t] =E= rHhAfk['pensTot',t] * vHhNet[pens,a-1,t-1]/fv
      #                           - vtPAL[t] * vHh[pens,a-1,t-1]/vHh['pensTot',aTot,t-1]
      #                           + jvHhPensAfk[pens,a,t];

      #  vHhPensAfk[pens,a,t] =E= rPensAfk2Pens[pens,a,t] * vHh[pens,aa-1,t-1]/fv / sum(aa, rPensAfk2Pens[pens,aa,t] * vHh[pens,aa-1,t-1]/fv);
  $ENDBLOCK
  MODEL M_HhIncome_deep /
    M_HhIncome
    B_HhIncome_deep
  /;
  model M_deep_dynamic_calibration / M_HhIncome_deep /;
  $GROUP+ G_deep_dynamic_calibration G_HhIncome_deep;
$ENDIF

# ======================================================================================================================
# Dynamic calibration for new data years
# ======================================================================================================================
$IF %stage% == "dynamic_calibration_newdata":
  $GROUP G_HhIncome_dynamic_calibration
    G_HhIncome_endo

    -vHhTilUdl[t1], rHhTilUdlRest[t1]
    -vHhAkt[fin_akt,aTot,t1]$(d1vHhAkt[fin_akt,t1]), cHh_t[fin_akt,t1]$(d1vHhAkt[fin_akt,t1])
    cHh_t[fin_akt,tx1]$(d1vHhAkt[fin_akt,tx1])
    -vHhPas[RealKred,aTot,t1], rRealKred2Bolig_t[t1]
    rRealKred2Bolig_t[tx1] # E_rRealKred2Bolig_t

    # Vi matcher til data i foreløbige år
    -vHhPensAfk[pens,aTot,t1], jrHhPensAfk[pens,t1]
    -vHhPensIndb[pens,aTot,t1]$(vHhPensIndb.l[pens,aTot,t1] <> 0), jfrPensIndb[pens,t1]$(vHhPensIndb.l[pens,aTot,t1] <> 0) # Ved nul samlede indbetalinger er j-led ikke velbestemt, da indbetalingsrater for alle aldre også er 0
    -vHhPensUdb[pens,aTot,t1], jfrPensUdb[pens,t1]
  ;
   $BLOCK B_HhIncome_dynamic_calibration
    E_rRealKred2Bolig_t[t]$(tx1[t])..
      rRealKred2Bolig_t[t] =E= rRealKred2Bolig_t_baseline[t]
                            + (permanens + (1-permanens) * 0.9**(dt[t]**1.5))
                            * (rRealKred2Bolig_t[t1] - rRealKred2Bolig_t_baseline[t1]);

    E_cHh_t_forecast[portf_,t]$(tx1[t] and fin_akt[portf_] and d1vHhAkt[portf_,t] and not sameas['bank',portf_])..
      @gradual_return_to_baseline(cHh_t);

    E_cHh_t_bank_forecast[fin_akt,t]$(sameas['bank',fin_akt] and tx1[t])..
      cHh_t[fin_akt,t] =E= cHh_t_baseline[fin_akt,t]
                         + (permanens + (1-permanens) * 0.9**(dt[t]**1.5))
                         * (cHh_t[fin_akt,t1] - cHh_t_baseline[fin_akt,t1]);
   $ENDBLOCK
  MODEL M_HhIncome_dynamic_calibration /
    M_HhIncome
     B_HhIncome_dynamic_calibration
  /;
  model M_dynamic_calibration_newdata / M_HhIncome_dynamic_calibration /;
  $GROUP+ G_dynamic_calibration_newdata G_HhIncome_dynamic_calibration;
$ENDIF
