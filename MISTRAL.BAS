10 REM ************************************************
20 REM * MISTRAL ANDROID - JEU THOMSON (ANNEES 80)   *
30 REM * CIBLE : TO8 / TO9+ - BASIC 512 - 320X200 16C *
40 REM * 5 NIVEAUX - SPRITES - SONS - SCORE - VIES   *
50 REM ************************************************
60 SCREEN 0
70 COLOR 0,0:COLOR 1,4095:COLOR 2,3840:COLOR 3,240
80 COLOR 4,15:COLOR 5,4080:COLOR 6,255:COLOR 7,3855
90 CLS
100 DIM MAP$(24),BR$(7),CE$(7),DO$(7),EN1$(7),EN2$(7),PF1$(15),PF2$(15)
110 DIM CX(29),CY(29),EX(9),EY(9),ED(9),OEX(9),OEY(9)
120 HS=0
130 GOSUB 3900
140 GOSUB 1000
150 GOTO 140
1000 REM ECRAN TITRE
1010 CLS
1020 LOCATE 12,6:PRINT "MISTRAL ANDROID"
1030 LOCATE 8,9:PRINT "UN JEU THOMSON DES ANNEES 80"
1040 LOCATE 12,12:PRINT "5 NIVEAUX - 3 VIES"
1050 LOCATE 12,15:PRINT "RECORD ";HS
1060 LOCATE 8,19:PRINT "APPUYER SUR ESPACE POUR JOUER"
1070 PX=152:PY=80:FR=0:GOSUB 3000
1080 K$=INKEY$:IF K$<>" " THEN 1080
1090 GOSUB 2000
1095 RETURN
2000 REM BOUCLE PRINCIPALE
2010 SC=0:VI=3:N=1
2020 GOSUB 2200
2030 LV=0:GO=0:GOSUB 2500
2040 IF GO=1 THEN 2060
2050 IF LV=1 THEN 2070
2055 GOTO 2020
2060 IF SC>HS THEN HS=SC
2062 GOSUB 2890
2064 RETURN
2070 SC=SC+500:N=N+1
2072 IF N>5 THEN 2080
2074 GOTO 2020
2080 IF SC>HS THEN HS=SC
2082 GOSUB 2910
2084 RETURN
2200 REM CHARGEMENT DU NIVEAU N
2210 IF N=1 THEN RESTORE 4000
2220 IF N=2 THEN RESTORE 4100
2230 IF N=3 THEN RESTORE 4200
2240 IF N=4 THEN RESTORE 4300
2250 IF N=5 THEN RESTORE 4400
2260 FOR Y=0 TO 24:READ MAP$(Y):NEXT Y
2270 CN=0:NE=0
2280 FOR TY=0 TO 24
2290 FOR TX=0 TO 39
2300 C$=MID$(MAP$(TY),TX+1,1)
2310 IF C$="S" THEN SPX=TX*8:SPY=TY*8
2320 IF C$="X" THEN GX=TX*8:GY=TY*8
2330 IF C$="o" THEN CX(CN)=TX:CY(CN)=TY:CN=CN+1
2340 IF C$="E" THEN EX(NE)=TX*8:EY(NE)=TY*8:ED(NE)=1
2350 IF C$="E" AND NE MOD 2=1 THEN ED(NE)=-1
2360 IF C$="E" THEN NE=NE+1
2370 NEXT TX
2380 NEXT TY
2390 PX=SPX:PY=SPY:VX=0:VY=0:GR=0:FC=0:FR=0:BC=0:BL=1:EF=0
2400 CLS
2410 FOR TY=0 TO 24:FOR TX=0 TO 39:GOSUB 3100:NEXT TX:NEXT TY
2420 GOSUB 3400
2430 FOR I=0 TO NE-1:EI=I:GOSUB 3250:NEXT I
2440 GOSUB 3000
2450 RETURN
2500 REM BOUCLE DE JEU DU NIVEAU
2510 LV=0:GO=0:HIT=0
2520 OPX=PX:OPY=PY
2530 FOR I=0 TO NE-1:OEX(I)=EX(I):OEY(I)=EY(I):NEXT I
2540 K$=INKEY$
2550 VX=0
2560 IF K$="Q" OR K$="G" THEN VX=-2
2570 IF K$="D" THEN VX=2
2580 IF K$="P" THEN GOSUB 2880
2590 IF GR=-1 AND (K$="Z" OR K$=" " OR K$="H") THEN VY=-6:GR=0:SOUND 1,90,6
2600 VY=VY+0.4:IF VY>8 THEN VY=8
2610 NX=PX+VX:XW=NX:IF VX>0 THEN XW=NX+7
2620 X=XW:Y=PY+1:GOSUB 3600:S1=S:X=XW:Y=PY+14:GOSUB 3600:S2=S
2630 IF S1=-1 OR S2=-1 THEN VX=0 ELSE PX=NX
2640 NY=PY+VY:GR=0
2650 IF VY>=0 THEN 2670
2660 GOTO 2690
2670 Y=NY+15:X=PX+1:GOSUB 3600:S1=S:X=PX+6:GOSUB 3600:S2=S
2680 IF S1=-1 OR S2=-1 THEN TY=INT((NY+15)/8):PY=TY*8-16:VY=0:GR=-1 ELSE PY=NY
2690 IF VY>=0 THEN 2710
2695 Y=NY:X=PX+1:GOSUB 3600:S1=S:X=PX+6:GOSUB 3600:S2=S
2700 IF S1=-1 OR S2=-1 THEN VY=0 ELSE PY=NY
2710 X0=OPX:Y0=OPY:BW=8:BH=16:GOSUB 3300
2720 FOR I=0 TO NE-1
2730 X0=OEX(I):Y0=OEY(I):BW=8:BH=8:GOSUB 3300
2740 EX(I)=EX(I)+ED(I):FX=EX(I):IF ED(I)>0 THEN FX=FX+8
2750 X=FX:Y=EY(I)+4:GOSUB 3600:IF S=-1 THEN ED(I)=-ED(I):EX(I)=OEX(I)
2760 X=FX:Y=EY(I)+9:GOSUB 3600:IF S=0 THEN ED(I)=-ED(I):EX(I)=OEX(I)
2770 EF=1-EF:EI=I:GOSUB 3250
2780 NEXT I
2790 IF VX<>0 THEN FC=FC+1:IF FC>5 THEN FC=0:FR=1-FR
2800 GOSUB 3000
2810 BC=BC+1:IF BC>18 THEN BC=0:BL=1-BL:GOSUB 3450
2820 GOSUB 3400
2830 FOR I=0 TO NE-1:IF ABS(PX-EX(I))<8 AND ABS(PY-EY(I))<13 THEN HIT=1
2840 IF HIT=1 THEN 2850
2845 GOTO 2870
2850 VI=VI-1:SOUND 1,30,40
2855 IF VI<=0 THEN 2865
2860 PX=SPX:PY=SPY:VX=0:VY=0:GR=0
2862 GOTO 2870
2865 GO=1:RETURN
2870 FOR I=0 TO CN-1:IF CX(I)>=0 THEN IF ABS(PX-CX(I)*8)<8 AND ABS(PY-CY(I)*8)<16 THEN GOSUB 2900
2875 IF ABS(PX-GX)<8 AND ABS(PY-GY)<16 THEN LV=1:RETURN
2877 FOR I=1 TO 35:NEXT I
2878 OPX=PX:OPY=PY:FOR I=0 TO NE-1:OEX(I)=EX(I):OEY(I)=EY(I):NEXT I
2879 GOTO 2540
2880 REM PAUSE
2881 LOCATE 15,12:PRINT "  PAUSE  "
2882 K$=INKEY$:IF K$<>"" THEN 2882
2883 K$=INKEY$:IF K$<>"P" THEN 2883
2884 LOCATE 15,12:PRINT "         "
2885 RETURN
2890 REM GAME OVER
2891 CLS
2892 LOCATE 14,10:PRINT "GAME OVER"
2893 LOCATE 10,13:PRINT "SCORE FINAL : ";SC
2894 LOCATE 8,17:PRINT "APPUYER SUR UNE TOUCHE"
2895 K$=INKEY$:IF K$="" THEN 2895
2896 RETURN
2900 REM RAMASSAGE D'UNE CELLULE
2901 CT=CX(I):CU=CY(I):CX(I)=-1:SC=SC+100:SOUND 1,110,4
2902 MAP$(CU)=LEFT$(MAP$(CU),CT)+" "+MID$(MAP$(CU),CT+2)
2903 TX=CT:TY=CU:GOSUB 3100
2904 RETURN
2910 REM NIVEAUX TERMINES
2911 CLS
2912 LOCATE 6,9:PRINT "BRAVO ! TOUS LES NIVEAUX SONT TERMINES"
2913 LOCATE 12,13:PRINT "SCORE : ";SC
2914 LOCATE 8,17:PRINT "APPUYER SUR UNE TOUCHE"
2915 K$=INKEY$:IF K$="" THEN 2915
2916 RETURN
3000 REM DESSIN DU JOUEUR (ANDROID)
3010 FOR DY=0 TO 15
3020 IF FR=0 THEN P$=PF1$(DY) ELSE P$=PF2$(DY)
3030 FOR DX=0 TO 7
3040 CH$=MID$(P$,DX+1,1)
3050 IF CH$>="0" AND CH$<="9" THEN PSET(PX+DX,PY+DY),VAL(CH$)
3060 NEXT DX
3070 NEXT DY
3080 RETURN
3100 REM DESSIN D'UNE TUILE (TX,TY)
3110 C$=MID$(MAP$(TY),TX+1,1)
3120 IF C$=" " OR C$="E" OR C$="S" THEN RETURN
3130 IF C$="o" AND BL=0 THEN RETURN
3140 FOR DY=0 TO 7
3150 P$=""
3160 IF C$="#" THEN P$=BR$(DY)
3170 IF C$="o" THEN P$=CE$(DY)
3180 IF C$="X" THEN P$=DO$(DY)
3190 FOR DX=0 TO 7
3200 CH$=MID$(P$,DX+1,1)
3210 IF CH$>="0" AND CH$<="9" THEN PSET(TX*8+DX,TY*8+DY),VAL(CH$)
3220 NEXT DX
3230 NEXT DY
3240 RETURN
3250 REM DESSIN D'UN ENNEMI (EI)
3255 FOR DY=0 TO 7
3260 IF EF=0 THEN P$=EN1$(DY) ELSE P$=EN2$(DY)
3265 FOR DX=0 TO 7
3270 CH$=MID$(P$,DX+1,1)
3275 IF CH$>="0" AND CH$<="9" THEN PSET(EX(EI)+DX,EY(EI)+DY),VAL(CH$)
3280 NEXT DX
3285 NEXT DY
3290 RETURN
3300 REM EFFACE UNE ZONE (X0,Y0,BW,BH) EN REDESSINANT LE FOND
3310 FOR TY=INT(Y0/8) TO INT((Y0+BH-1)/8)
3320 FOR TX=INT(X0/8) TO INT((X0+BW-1)/8)
3330 GOSUB 3100
3340 NEXT TX
3350 NEXT TY
3360 RETURN
3400 REM AFFICHAGE DU SCORE
3410 LOCATE 0,0:PRINT "SCORE ";SC;"   VIES ";VI;"   NIVEAU ";N;"   RECORD ";HS;"   "
3420 LOCATE 0,1:PRINT "Q/D: DEPLACER   Z: SAUT   P: PAUSE              "
3430 RETURN
3450 REM REDESSIN DES CELLULES (CLIGNOTEMENT)
3460 FOR I=0 TO CN-1:TX=CX(I):TY=CY(I):GOSUB 3100:NEXT I
3470 RETURN
3600 REM TESTE SI LE PIXEL (X,Y) EST SOLIDE -> S
3610 TX=INT(X/8):TY=INT(Y/8):S=0
3620 IF TX<0 OR TX>39 OR TY<0 OR TY>24 THEN S=-1:RETURN
3630 IF MID$(MAP$(TY),TX+1,1)="#" THEN S=-1
3640 RETURN
3900 REM LECTURE DES SPRITES
3910 RESTORE 5200
3920 FOR I=0 TO 7:READ BR$(I):NEXT I
3930 FOR I=0 TO 7:READ CE$(I):NEXT I
3940 FOR I=0 TO 7:READ DO$(I):NEXT I
3950 FOR I=0 TO 7:READ EN1$(I):NEXT I
3960 FOR I=0 TO 7:READ EN2$(I):NEXT I
3970 FOR I=0 TO 15:READ PF1$(I):NEXT I
3980 FOR I=0 TO 15:READ PF2$(I):NEXT I
3990 RETURN
4000 DATA "                                        "
4001 DATA "                                        "
4002 DATA "                                        "
4003 DATA "                                        "
4004 DATA "                                        "
4005 DATA "                                        "
4006 DATA "                                        "
4007 DATA "                                        "
4008 DATA "                                        "
4009 DATA "                                        "
4010 DATA "                                        "
4011 DATA "                                        "
4012 DATA "                                        "
4013 DATA "                                        "
4014 DATA "                          E o           "
4015 DATA "                        ########        "
4016 DATA "                                        "
4017 DATA "                                        "
4018 DATA "            oo                          "
4019 DATA "          ########                      "
4020 DATA "                                        "
4021 DATA "                                        "
4022 DATA "  S  oo           E              o   X  "
4023 DATA "########################################"
4024 DATA "########################################"
4100 DATA "                                        "
4101 DATA "                                        "
4102 DATA "                                        "
4103 DATA "                                        "
4104 DATA "                                        "
4105 DATA "                                        "
4106 DATA "                                        "
4107 DATA "                                   oX   "
4108 DATA "                                  ####  "
4109 DATA "                                        "
4110 DATA "                                oE      "
4111 DATA "                              #####     "
4112 DATA "                                        "
4113 DATA "                          E             "
4114 DATA "                        #####           "
4115 DATA "                                        "
4116 DATA "                  E                     "
4117 DATA "                #####                   "
4118 DATA "                                        "
4119 DATA "          o                             "
4120 DATA "        #####                           "
4121 DATA "                                        "
4122 DATA "  S o         Eo                        "
4123 DATA "########################################"
4124 DATA "########################################"
4200 DATA "                                        "
4201 DATA "                                        "
4202 DATA "                                        "
4203 DATA "                                        "
4204 DATA "                                        "
4205 DATA "                                        "
4206 DATA "           o                            "
4207 DATA "        #######                         "
4208 DATA "                                        "
4209 DATA "                                        "
4210 DATA "                             E X        "
4211 DATA "                          ########      "
4212 DATA "                                        "
4213 DATA "                                        "
4214 DATA "              E                         "
4215 DATA "            ######                      "
4216 DATA "                                        "
4217 DATA "                                        "
4218 DATA "        o             E                 "
4219 DATA "      #####         #####               "
4220 DATA "                                        "
4221 DATA "                                        "
4222 DATA "  S o       E    o               E o    "
4223 DATA "########################################"
4224 DATA "########################################"
4300 DATA "                                        "
4301 DATA "                                        "
4302 DATA "                                        "
4303 DATA "                                        "
4304 DATA "                          Eo            "
4305 DATA "                      #########         "
4306 DATA "                                        "
4307 DATA "              E                         "
4308 DATA "            #####                       "
4309 DATA "                                        "
4310 DATA "                                o X     "
4311 DATA "                              ######    "
4312 DATA "                                        "
4313 DATA "                         E              "
4314 DATA "                       #####            "
4315 DATA "                                        "
4316 DATA "                E                       "
4317 DATA "              #####                     "
4318 DATA "                                        "
4319 DATA "       o                                "
4320 DATA "     #####                              "
4321 DATA "                                        "
4322 DATA "  So      E         o               o   "
4323 DATA "########################################"
4324 DATA "########################################"
4400 DATA "                                        "
4401 DATA "                                        "
4402 DATA "                                        "
4403 DATA "                                 o X    "
4404 DATA "                              #######   "
4405 DATA "                                        "
4406 DATA "                                        "
4407 DATA "      o               E                 "
4408 DATA "    ######          ######              "
4409 DATA "                                        "
4410 DATA "                                        "
4411 DATA "             E                 E        "
4412 DATA "          #######           #######     "
4413 DATA "                                        "
4414 DATA "                                        "
4415 DATA "                       E                "
4416 DATA "                    #######             "
4417 DATA "                                        "
4418 DATA "                                        "
4419 DATA "           o                            "
4420 DATA "        #######                         "
4421 DATA "                                        "
4422 DATA "  S o           Eo                  o   "
4423 DATA "########################################"
4424 DATA "########################################"
5200 DATA "22222222","22222222","22222222","20000002"
5210 DATA "22222222","22222222","02000200","22222222"
5220 DATA "   5    ","  555   "," 55555  ","55555555"
5230 DATA "55555555"," 55555  ","  555   ","   5    "
5240 DATA "33333333","36777763","36777763","36777763"
5250 DATA "36777763","36777763","36777763","33333333"
5260 DATA " 77777  "," 71117  "," 77777  "," 73337  "
5270 DATA "77777777"," 77777  "," 72 27  "," 7   7  "
5280 DATA " 77777  "," 71117  "," 77777  "," 73337  "
5290 DATA "77777777"," 77777  "," 27 72  "," 7   7  "
5300 DATA " 111111 "," 141141 "," 111111 "," 133331 "
5310 DATA " 111111 "," 111111 ","61111116","61111116"
5320 DATA " 111111 "," 111111 "," 111111 "," 111111 "
5330 DATA " 111111 "," 111111 "," 112211 "," 112211 "
5340 DATA " 111111 "," 111111 "," 111111 "," 111111 "
5350 DATA " 111111 "," 111111 ","61111116","61111116"
5360 DATA " 111111 "," 111111 "," 111111 "," 111111 "
5370 DATA " 111111 "," 111111 "," 111111 "," 1  1   "
