FUNCTION_BLOCK FB_FoodBev_Dairy_UHT_DirectSteamInfusion
(* ============================================================================ *)
(* LUMINA CYBER-PHYSICAL INDUSTRIAL AUTOMATION SUITE — FOOD & BEVERAGE        *)
(* Asset       : Multi-Stage Aseptic Dairy UHT Tubular & Direct Steam Infusion  *)
(* Throughput  : 15,000 [L/h] Nominal (4.167 [kg/s] Raw Standardized Milk)      *)
(* Stages      : 1. Regenerative Tubular Pre-Heater (4 [deg C] -> 85 [deg C]) *)
(*               2. Direct Steam Infusion Chamber (85 [deg C] -> 142 [deg C]) *)
(*               3. Helical Holding Tube (4.0 [s] Residence @ 4.2 [bar])       *)
(*               4. Flash Vacuum Deaerator Vessel (80 [kPa] Vacuum)            *)
(*               5. 2-Stage Aseptic Homogenizer (200 + 50 = 250 [bar])         *)
(*               6. Tubular Aseptic Cooler (78 [deg C] -> 20 [deg C])          *)
(*               7. Automated CIP (NaOH/HNO3) & SIP (132 [deg C], 30 [min])    *)
(* Compliance  : IEC 61131-3 Ed.3, FDA 21 CFR 113/PMO, 3-A Sanitary, EHEDG,   *)
(*               ANSI/ISA-18.2, ISA-TR88.00.02 PackML, ISO 13849-1 Cat 4 PL e *)
(* Scan Cycle  : Deterministic 100 [ms] Periodic Task (Ts = 0.100 [s])          *)
(* ============================================================================ *)

VAR_INPUT
    (* --- System & PackML Operator Commands --- *)
    bSysEnable                  : BOOL := FALSE;          (* Master PLC enable permissive [bool] *)
    bCmdStart                   : BOOL := FALSE;          (* PackML Start command rising edge [bool] *)
    bCmdStop                    : BOOL := FALSE;          (* PackML Stop command [bool] *)
    bCmdHold                    : BOOL := FALSE;          (* PackML Hold command [bool] *)
    bCmdUnhold                  : BOOL := FALSE;          (* PackML Unhold command [bool] *)
    bCmdSuspend                 : BOOL := FALSE;          (* PackML Suspend command [bool] *)
    bCmdUnsuspend               : BOOL := FALSE;          (* PackML Unsuspend command [bool] *)
    bCmdAbort                   : BOOL := FALSE;          (* PackML Abort command [bool] *)
    bCmdReset                   : BOOL := FALSE;          (* PackML Reset command [bool] *)
    bCmdClear                   : BOOL := FALSE;          (* PackML Clear fault command [bool] *)
    bCmdStartCIP                : BOOL := FALSE;          (* Initiate CIP caustic/acid wash sequence [bool] *)
    bCmdStartSIP                : BOOL := FALSE;          (* Initiate SIP steam sterilization sequence [bool] *)
    bCmdAckAlarms               : BOOL := FALSE;          (* ISA-18.2 operator alarm acknowledge [bool] *)
    bManualOverrideMPC          : BOOL := FALSE;          (* Bumpless switch to manual actuator targets [bool] *)
    bAsepticFillerReady         : BOOL := FALSE;          (* Downstream aseptic filler/surge ready [bool] *)
    bSurgeTankHighLevel         : BOOL := FALSE;          (* Downstream aseptic surge tank high suspend [bool] *)

    (* --- Physical Process Setpoints & Recipe Parameters --- *)
    rSP_ProdFlow_Lh             : REAL := 15000.0;        (* Target dairy production flowrate [L/h] *)
    rSP_PreheatTemp_C           : REAL := 85.0;           (* Regenerative pre-heater outlet setpoint [deg C] *)
    rSP_InfusionTemp_C          : REAL := 142.0;          (* Direct steam infusion sterilization target [deg C] *)
    rSP_HoldingPressure_bar     : REAL := 4.20;           (* Holding tube hydraulic back-pressure [bar] *)
    rSP_FlashVacuum_kPa         : REAL := 80.0;           (* Flash deaerator vacuum magnitude below atm [kPa] *)
    rSP_HomogStage1_bar         : REAL := 200.0;          (* Homogenizer 1st stage pressure setpoint [bar] *)
    rSP_HomogStage2_bar         : REAL := 50.0;           (* Homogenizer 2nd stage pressure setpoint [bar] *)
    rSP_CoolerOutletTemp_C      : REAL := 20.0;           (* Final cooled aseptic product temp setpoint [deg C] *)
    rSP_RawMilkDensity_kgm3     : REAL := 1030.5;         (* Standardized milk density at 20 deg C [kg/m3] *)
    rSP_RawMilkTotalSolids_pct  : REAL := 12.60;          (* Incoming standardized total solids [%] *)
    rSP_CIP_CausticTemp_C       : REAL := 85.0;           (* CIP NaOH circulation temperature setpoint [deg C] *)
    rSP_CIP_AcidTemp_C          : REAL := 70.0;           (* CIP HNO3 circulation temperature setpoint [deg C] *)
    rSP_SIP_Temp_C              : REAL := 132.0;          (* SIP sterilization minimum target temp [deg C] *)
    rSP_SIP_HoldTime_s          : REAL := 1800.0;         (* SIP mandatory sterilization dwell [s] *)

    (* --- TRIAD 1: Holding Tube Outlet Temperature 2oo3 TMR (Pt100 Class AA) --- *)
    rAI_HoldTemp_ChA_C          : REAL := 142.0;          (* Holding tube outlet RTD Channel A [deg C] *)
    rAI_HoldTemp_ChB_C          : REAL := 142.0;          (* Holding tube outlet RTD Channel B [deg C] *)
    rAI_HoldTemp_ChC_C          : REAL := 142.0;          (* Holding tube outlet RTD Channel C [deg C] *)
    bDI_HoldTemp_ChA_Fault      : BOOL := FALSE;          (* RTD Channel A transmitter NAMUR fault [bool] *)
    bDI_HoldTemp_ChB_Fault      : BOOL := FALSE;          (* RTD Channel B transmitter NAMUR fault [bool] *)
    bDI_HoldTemp_ChC_Fault      : BOOL := FALSE;          (* RTD Channel C transmitter NAMUR fault [bool] *)

    (* --- TRIAD 2: Holding Tube / DSI Chamber Pressure 2oo3 TMR --- *)
    rAI_HoldPress_ChA_bar       : REAL := 4.20;           (* Holding tube pressure transmitter Ch A [bar] *)
    rAI_HoldPress_ChB_bar       : REAL := 4.20;           (* Holding tube pressure transmitter Ch B [bar] *)
    rAI_HoldPress_ChC_bar       : REAL := 4.20;           (* Holding tube pressure transmitter Ch C [bar] *)
    bDI_HoldPress_ChA_Fault     : BOOL := FALSE;          (* Pressure Ch A NAMUR NE43 fault [bool] *)
    bDI_HoldPress_ChB_Fault     : BOOL := FALSE;          (* Pressure Ch B NAMUR NE43 fault [bool] *)
    bDI_HoldPress_ChC_Fault     : BOOL := FALSE;          (* Pressure Ch C NAMUR NE43 fault [bool] *)

    (* --- TRIAD 3: Flash Vacuum Deaerator Pressure 2oo3 TMR --- *)
    rAI_FlashVac_ChA_kPa        : REAL := 80.0;           (* Flash vessel vacuum gauge Ch A [kPa] *)
    rAI_FlashVac_ChB_kPa        : REAL := 80.0;           (* Flash vessel vacuum gauge Ch B [kPa] *)
    rAI_FlashVac_ChC_kPa        : REAL := 80.0;           (* Flash vessel vacuum gauge Ch C [kPa] *)
    bDI_FlashVac_ChA_Fault      : BOOL := FALSE;          (* Vacuum Ch A transmitter fault [bool] *)
    bDI_FlashVac_ChB_Fault      : BOOL := FALSE;          (* Vacuum Ch B transmitter fault [bool] *)
    bDI_FlashVac_ChC_Fault      : BOOL := FALSE;          (* Vacuum Ch C transmitter fault [bool] *)

    (* --- TRIAD 4: Product Flow Rate Electromagnetic Meter 2oo3 TMR --- *)
    rAI_ProdFlow_ChA_Lh         : REAL := 15000.0;        (* MagFlow meter Channel A [L/h] *)
    rAI_ProdFlow_ChB_Lh         : REAL := 15000.0;        (* MagFlow meter Channel B [L/h] *)
    rAI_ProdFlow_ChC_Lh         : REAL := 15000.0;        (* MagFlow meter Channel C [L/h] *)
    bDI_ProdFlow_ChA_Fault      : BOOL := FALSE;          (* MagFlow Ch A diagnostic fault [bool] *)
    bDI_ProdFlow_ChB_Fault      : BOOL := FALSE;          (* MagFlow Ch B diagnostic fault [bool] *)
    bDI_ProdFlow_ChC_Fault      : BOOL := FALSE;          (* MagFlow Ch C diagnostic fault [bool] *)

    (* --- Secondary Process Instrumentation & Dual-Channel Measurements --- *)
    rAI_RawMilkTemp_C           : REAL := 4.0;            (* Balance tank raw milk inlet temperature [deg C] *)
    rAI_PreheatOutTemp_ChA_C    : REAL := 85.0;           (* Tubular pre-heater outlet temp Ch A [deg C] *)
    rAI_PreheatOutTemp_ChB_C    : REAL := 85.0;           (* Tubular pre-heater outlet temp Ch B [deg C] *)
    rAI_PreheatDeltaP_bar       : REAL := 0.85;           (* Tubular pre-heater differential pressure [bar] *)
    rAI_DSI_ChamberTemp_C       : REAL := 142.2;          (* Direct steam infusion vapor dome temp [deg C] *)
    rAI_DSI_Level_pct           : REAL := 32.0;           (* DSI bottom cone liquid seal level [%] *)
    rAI_HoldTubeInTemp_C        : REAL := 142.1;          (* Holding tube inlet temperature [deg C] *)
    rAI_HoldTubeMidTemp_C       : REAL := 142.05;         (* Holding tube midpoint temperature [deg C] *)
    rAI_CulinarySteamPress_bar  : REAL := 6.50;           (* Filtered culinary steam header pressure [bar] *)
    rAI_CulinarySteamTemp_C     : REAL := 162.0;          (* Filtered culinary steam temperature [deg C] *)
    rAI_CulinarySteamFlow_kgh   : REAL := 1365.0;         (* Culinary steam mass flow to DSI [kg/h] *)
    rAI_FlashTemp_C             : REAL := 76.5;           (* Flash deaerator outlet milk temp [deg C] *)
    rAI_FlashLevel_pct          : REAL := 45.0;           (* Flash deaerator sump liquid level [%] *)
    rAI_CondensateFlow_kgh      : REAL := 1365.0;         (* Flash condenser distillate mass flow [kg/h] *)
    rAI_HomogStage1_bar         : REAL := 200.0;          (* Homogenizer Stage 1 pressure feedback [bar] *)
    rAI_HomogStage2_bar         : REAL := 50.0;           (* Homogenizer Stage 2 pressure feedback [bar] *)
    rAI_HomogMotorCurrent_A     : REAL := 185.0;          (* Homogenizer main drive current [A] *)
    rAI_HomogOilPress_bar       : REAL := 3.80;           (* Homogenizer crankcase lube oil press [bar] *)
    rAI_HomogSealSteamTemp_C    : REAL := 130.0;          (* Aseptic piston steam barrier temp [deg C] *)
    rAI_CoolerProdOutTemp_C     : REAL := 20.0;           (* Final tubular cooler product outlet temp [deg C] *)
    rAI_CoolerGlycolInTemp_C    : REAL := 2.0;            (* Chilled glycol supply temperature [deg C] *)
    rAI_CoolerProdPress_bar     : REAL := 2.60;           (* Product side pressure in aseptic cooler [bar] *)
    rAI_CoolerGlycolPress_bar   : REAL := 1.40;           (* Glycol side pressure in aseptic cooler [bar] *)
    rAI_CIP_Conductivity_mScm   : REAL := 0.20;           (* Inline CIP/rinse conductivity [mS/cm] *)
    rAI_CIP_ReturnTemp_C        : REAL := 25.0;           (* CIP return header temperature [deg C] *)
    rAI_SIP_TrapTemp_C          : REAL := 131.5;          (* SIP lowest condensate drain trap temp [deg C] *)
    rAI_SterileAirPress_bar     : REAL := 1.50;           (* 0.2 um PTFE sterile air barrier press [bar] *)
    rAI_BalanceTankLevel_pct    : REAL := 65.0;           (* Raw milk balance tank level [%] *)

    (* --- Manual Bumpless Targets [%] --- *)
    rMan_CV102_PreheatSteam_pct : REAL := 40.0;           (* Manual pre-heat valve target [%] *)
    rMan_CV201_DSI_Steam_pct    : REAL := 55.0;           (* Manual DSI infusion steam valve target [%] *)
    rMan_PV202_HoldBackPress_pct: REAL := 50.0;           (* Manual holding back-pressure valve [%] *)
    rMan_P201_DSI_Extract_pct   : REAL := 62.0;           (* Manual DSI extraction pump speed [%] *)
    rMan_CV301_FlashCond_pct    : REAL := 48.0;           (* Manual flash condenser coolant valve [%] *)
    rMan_HM401_HomogAct_pct     : REAL := 75.0;           (* Manual homogenizer actuator target [%] *)

    (* --- ISO 13849-1 Category 4 / PL e Dual-Channel Safety Interlock Feedbacks --- *)
    bSI_EStop_ChA_OK            : BOOL := TRUE;           (* Dual-channel E-Stop loop Ch A healthy [bool] *)
    bSI_EStop_ChB_OK            : BOOL := TRUE;           (* Dual-channel E-Stop loop Ch B healthy [bool] *)
    bSI_GuardDoors_ChA_OK       : BOOL := TRUE;           (* Homogenizer/DSI safety guard Ch A [bool] *)
    bSI_GuardDoors_ChB_OK       : BOOL := TRUE;           (* Homogenizer/DSI safety guard Ch B [bool] *)
    bSI_FDV601_Forward_ChA      : BOOL := FALSE;          (* Flow Diverter Valve forward pos Ch A [bool] *)
    bSI_FDV601_Forward_ChB      : BOOL := FALSE;          (* Flow Diverter Valve forward pos Ch B [bool] *)
    bSI_FDV601_Divert_ChA       : BOOL := TRUE;           (* Flow Diverter Valve divert pos Ch A [bool] *)
    bSI_FDV601_Divert_ChB       : BOOL := TRUE;           (* Flow Diverter Valve divert pos Ch B [bool] *)
    bSI_SDV201_Closed_ChA       : BOOL := TRUE;           (* Steam Shutoff Valve SDV201 closed Ch A [bool] *)
    bSI_SDV201_Closed_ChB       : BOOL := TRUE;           (* Steam Shutoff Valve SDV201 closed Ch B [bool] *)
    bSI_ContactorEDM_OK         : BOOL := TRUE;           (* Pump/Homogenizer force-guided EDM feedback [bool] *)
    rCycleTime_s                : REAL := 0.100;          (* Deterministic PLC task period [s] *)
END_VAR

VAR_OUTPUT
    (* --- Primary Actuators & Modulating Control Commands --- *)
    rAO_P101_FeedPump_pct       : REAL := 0.0;            (* Raw feed centrifugal pump VFD command [%] *)
    rAO_CV102_PreheatSteam_pct  : REAL := 0.0;            (* Pre-heater hot-water steam valve [%] *)
    rAO_CV201_DSI_Steam_pct     : REAL := 0.0;            (* Direct steam infusion modulating valve [%] *)
    rAO_PV202_HoldBackPress_pct : REAL := 0.0;            (* Holding tube back-pressure valve [%] *)
    rAO_P201_DSI_Extract_pct    : REAL := 0.0;            (* DSI extraction positive displacement pump [%] *)
    rAO_CV301_FlashCond_pct     : REAL := 0.0;            (* Flash condenser cooling water valve [%] *)
    rAO_P301_VacPump_pct        : REAL := 0.0;            (* Liquid-ring vacuum pump VFD speed [%] *)
    rAO_HM401_Stage1Act_pct     : REAL := 0.0;            (* Homogenizer 1st stage hydraulic valve [%] *)
    rAO_HM402_Stage2Act_pct     : REAL := 0.0;            (* Homogenizer 2nd stage hydraulic valve [%] *)
    rAO_CV501_CoolerGlycol_pct  : REAL := 0.0;            (* Aseptic cooler chilled glycol valve [%] *)

    (* --- Discrete Sanitary & CIP/SIP Valve Commands --- *)
    bDO_FDV601_CmdForward       : BOOL := FALSE;          (* Flow diverter valve aseptic forward cmd [bool] *)
    bDO_SDV201_SteamPermit      : BOOL := FALSE;          (* Culinary steam safety shutoff permit [bool] *)
    bDO_HomogDriveRun           : BOOL := FALSE;          (* Aseptic homogenizer motor run permit [bool] *)
    bDO_CIP_CausticDose         : BOOL := FALSE;          (* NaOH dosing pump & mixproof valve [bool] *)
    bDO_CIP_AcidDose            : BOOL := FALSE;          (* HNO3 dosing pump & mixproof valve [bool] *)
    bDO_CIP_DrainValve          : BOOL := FALSE;          (* CIP return to sewer/drain valve [bool] *)
    bDO_SIP_TrapBypass          : BOOL := FALSE;          (* SIP condensate trap bleed valve [bool] *)
    bDO_SterileAirValve         : BOOL := FALSE;          (* Sterile air barrier pressurization valve [bool] *)

    (* --- Voted Process Values, Thermodynamics & Quality KPIs --- *)
    rPV_HoldTemp_Voted_C        : REAL := 0.0;            (* 2oo3 voted holding tube outlet temp [deg C] *)
    rPV_HoldPress_Voted_bar     : REAL := 0.0;            (* 2oo3 voted holding tube pressure [bar] *)
    rPV_FlashVac_Voted_kPa      : REAL := 0.0;            (* 2oo3 voted flash deaerator vacuum [kPa] *)
    rPV_ProdFlow_Voted_Lh       : REAL := 0.0;            (* 2oo3 voted product mass/vol flow [L/h] *)
    rPV_ResidenceTime_s         : REAL := 0.0;            (* Real-time holding tube residence time [s] *)
    rPV_Lethality_F0_min        : REAL := 0.0;            (* Equivalent sterilization F0 at 121.1 C [min] *)
    rPV_BStar_Index             : REAL := 0.0;            (* Microbial spore kill factor B* [-] *)
    rPV_CStar_ChemIndex         : REAL := 0.0;            (* Thiamine/lactulose chemical damage C* [-] *)
    rPV_TotalSolidsOut_pct      : REAL := 0.0;            (* Flash-compensated product total solids [%] *)
    rPV_HomogTotalPress_bar     : REAL := 0.0;            (* Total homogenizing pressure (S1+S2) [bar] *)
    rPV_CoolerDeltaP_bar        : REAL := 0.0;            (* Product-to-glycol aseptic barrier dP [bar] *)
    rPV_FoulingIndex_pct        : REAL := 0.0;            (* Estimated tubular HX fouling index [%] *)
    rPV_SpecificSteam_kgL       : REAL := 0.0;            (* Specific culinary steam per liter milk [kg/L] *)

    (* --- PackML, CIP/SIP, Safety & Alarm Status --- *)
    iPackML_State               : INT := 1;               (* PackML 17-state code (1=STOPPED..16=COMPLETE) [-] *)
    iProcessMode                : INT := 0;               (* 0=OFF,1=PROD,2=SIP,3=CIP,4=WATER,5=MAINT [-] *)
    iCIP_Step                   : INT := 0;               (* CIP sequence step (0..70) [-] *)
    iSIP_Step                   : INT := 0;               (* SIP sequence step (0..50) [-] *)
    bAsepticIntegrityOK         : BOOL := FALSE;          (* Continuous sterile boundary verified [bool] *)
    bSIP_RequiredLatch          : BOOL := TRUE;           (* Mandatory SIP latch before forward flow [bool] *)
    bSafetyTripActive           : BOOL := FALSE;          (* ISO 13849-1 Cat 4 PL e trip active [bool] *)
    bAnyAlarmHH                 : BOOL := FALSE;          (* Active ISA-18.2 Priority 1 Critical alarm [bool] *)
    bAnyAlarmActive             : BOOL := FALSE;          (* Any active unacknowledged/present alarm [bool] *)

    (* --- 32-Bit Telemetry & SPC Quality Control Registers --- *)
    dwStatusWord01              : DWORD := 16#00000000;   (* Bit-packed PackML, mode, sterile & valve word [-] *)
    dwTMR_DiagWord              : DWORD := 16#00000000;   (* Bit-packed 2oo3 channel fault & discrepancy [-] *)
    dwAlarmWord01               : DWORD := 16#00000000;   (* Bit-packed ISA-18.2 alarms 0..23 & latches [-] *)
    dwSafetyWord01              : DWORD := 16#00000000;   (* Bit-packed Cat 4 PL e interlock diagnostics [-] *)
    rSPC_Temp_Mean_C            : REAL := 142.0;          (* 50-batch rolling mean holding temp [deg C] *)
    rSPC_Temp_Cpk               : REAL := 1.67;           (* 50-batch rolling holding temp Cpk [-] *)
    rSPC_Homog_Cpk              : REAL := 1.67;           (* 50-batch rolling homogenizer press Cpk [-] *)
    rSPC_Vac_Cpk                : REAL := 1.67;           (* 50-batch rolling flash vacuum Cpk [-] *)
    rSPC_F0_Mean_min            : REAL := 18.5;           (* 50-batch rolling F0 lethality mean [min] *)
    rMPC_ObjectiveCost          : REAL := 0.0;            (* Current receding-horizon MPC cost J [-] *)
END_VAR

VAR
    (* ======================================================================== *)
    (* SECTION A: 8x8 DISCRETE STATE-SPACE MATRICES (Ts = 0.100 [s])            *)
    (* States x1..x8:                                                           *)
    (*   x1: Pre-Heater Milk Outlet Temp [deg C]                                *)
    (*   x2: DSI Chamber Film Temp [deg C]                                      *)
    (*   x3: Holding Tube Outlet Temp [deg C]                                   *)
    (*   x4: Flash Deaerator Outlet Temp [deg C]                                *)
    (*   x5: Flash Vessel Sump Level [%]                                        *)
    (*   x6: Holding Tube Hydraulic Pressure [bar]                              *)
    (*   x7: Homogenizer Total Pressure [bar]                                   *)
    (*   x8: Thermal Fouling Resistance x1e4 [m2-K/W]                           *)
    (* ======================================================================== *)
    bMatricesInitialized        : BOOL := FALSE;          (* One-shot matrix population flag [bool] *)
    rA                          : ARRAY[1..8, 1..8] OF REAL;  (* Discrete state matrix A [8x8] *)
    rB                          : ARRAY[1..8, 1..6] OF REAL;  (* Discrete input matrix B [8x6] *)
    rC                          : ARRAY[1..6, 1..8] OF REAL;  (* Output observation matrix C [6x8] *)
    rD                          : ARRAY[1..6, 1..6] OF REAL;  (* Direct feedthrough matrix D [6x6] *)
    rL_Gain                     : ARRAY[1..8, 1..6] OF REAL;  (* Luenberger observer gain L [8x6] *)
    rX_Hat                      : ARRAY[1..8] OF REAL;        (* Current estimated state vector x_hat [8] *)
    rX_Next                     : ARRAY[1..8] OF REAL;        (* Next-step propagated state x_next [8] *)
    rY_Meas                     : ARRAY[1..6] OF REAL;        (* Measured output vector y_meas [6] *)
    rY_Hat                      : ARRAY[1..6] OF REAL;        (* Predicted output vector y_hat [6] *)
    rY_Innov                    : ARRAY[1..6] OF REAL;        (* Observer innovation e = y_meas - y_hat [6] *)
    rU_Applied                  : ARRAY[1..6] OF REAL;        (* Actual applied control vector u[k-1] [6] *)
    rX_Ref                      : ARRAY[1..8] OF REAL;        (* Target steady-state reference x_ref [8] *)
    rU_Ref                      : ARRAY[1..6] OF REAL;        (* Target steady-state control u_ref [6] *)

    (* ======================================================================== *)
    (* SECTION B: UNROLLED RECEDING-HORIZON MPC (N = 8 STEPS, 3 PGD SWEEPS)     *)
    (* ======================================================================== *)
    rMPC_Q                      : ARRAY[1..8] OF REAL;        (* Diagonal stage state penalty Q [8] *)
    rMPC_P_Term                 : ARRAY[1..8] OF REAL;        (* Diagonal terminal state penalty P [8] *)
    rMPC_R                      : ARRAY[1..6] OF REAL;        (* Diagonal actuator magnitude penalty R [6] *)
    rMPC_R_Delta                : ARRAY[1..6] OF REAL;        (* Diagonal actuator slew penalty R_du [6] *)
    rMPC_X_Pred                 : ARRAY[0..8, 1..8] OF REAL;  (* Unrolled state trajectory x[0..8] *)
    rMPC_U_Seq                  : ARRAY[0..7, 1..6] OF REAL;  (* Unrolled control sequence u[0..7] *)
    rMPC_Lambda                 : ARRAY[0..8, 1..8] OF REAL;  (* Unrolled backward co-states lambda[0..8] *)
    rMPC_GradU                  : ARRAY[0..7, 1..6] OF REAL;  (* Unrolled cost gradients dJ/du[0..7] *)
    rMPC_U_Min                  : ARRAY[1..6] OF REAL;        (* Actuator lower saturation limits [%] *)
    rMPC_U_Max                  : ARRAY[1..6] OF REAL;        (* Actuator upper saturation limits [%] *)
    rMPC_SlewMax                : ARRAY[1..6] OF REAL;        (* Max slew rate per 100 ms scan [%/scan] *)
    rMPC_StepAlpha              : REAL := 0.018;          (* PGD gradient descent step size [-] *)
    iMPC_PGD_Iter               : INT := 0;               (* PGD sweep counter (1..3) [-] *)
    rMPC_StageCost              : ARRAY[0..7] OF REAL;        (* Stage cost accumulator per horizon step [-] *)
    rMPC_TermCost               : REAL := 0.0;            (* Terminal cost at k=8 [-] *)

    (* ======================================================================== *)
    (* SECTION C: 2oo3 TMR VOTING STRUCTURES & DISCREPANCY TIMERS (4 TRIADS)    *)
    (* ======================================================================== *)
    (* Triad 1: Holding Tube Outlet Temp [deg C] *)
    rT1_ChA_Filt                : REAL := 142.0;          (* Triad 1 Ch A EMA filtered [deg C] *)
    rT1_ChB_Filt                : REAL := 142.0;          (* Triad 1 Ch B EMA filtered [deg C] *)
    rT1_ChC_Filt                : REAL := 142.0;          (* Triad 1 Ch C EMA filtered [deg C] *)
    bT1_ChA_Valid               : BOOL := TRUE;           (* Triad 1 Ch A health flag [bool] *)
    bT1_ChB_Valid               : BOOL := TRUE;           (* Triad 1 Ch B health flag [bool] *)
    bT1_ChC_Valid               : BOOL := TRUE;           (* Triad 1 Ch C health flag [bool] *)
    rT1_DiscTimer_AB_s          : REAL := 0.0;            (* Triad 1 A-B discrepancy dwell [s] *)
    rT1_DiscTimer_BC_s          : REAL := 0.0;            (* Triad 1 B-C discrepancy dwell [s] *)
    rT1_DiscTimer_CA_s          : REAL := 0.0;            (* Triad 1 C-A discrepancy dwell [s] *)
    bT1_DiscAlarm_AB            : BOOL := FALSE;          (* Triad 1 A-B latched discrepancy [bool] *)
    bT1_DiscAlarm_BC            : BOOL := FALSE;          (* Triad 1 B-C latched discrepancy [bool] *)
    bT1_DiscAlarm_CA            : BOOL := FALSE;          (* Triad 1 C-A latched discrepancy [bool] *)
    iT1_VoteMode                : INT := 3;               (* 3=2oo3, 2=1oo2, 1=1oo1, 0=SAFE [mode] *)
    rT1_LastGood                : REAL := 142.0;          (* Triad 1 bumpless hold value [deg C] *)

    (* Triad 2: Holding Tube Pressure [bar] *)
    rT2_ChA_Filt                : REAL := 4.20;           (* Triad 2 Ch A EMA filtered [bar] *)
    rT2_ChB_Filt                : REAL := 4.20;           (* Triad 2 Ch B EMA filtered [bar] *)
    rT2_ChC_Filt                : REAL := 4.20;           (* Triad 2 Ch C EMA filtered [bar] *)
    bT2_ChA_Valid               : BOOL := TRUE;           (* Triad 2 Ch A health flag [bool] *)
    bT2_ChB_Valid               : BOOL := TRUE;           (* Triad 2 Ch B health flag [bool] *)
    bT2_ChC_Valid               : BOOL := TRUE;           (* Triad 2 Ch C health flag [bool] *)
    rT2_DiscTimer_AB_s          : REAL := 0.0;            (* Triad 2 A-B discrepancy dwell [s] *)
    rT2_DiscTimer_BC_s          : REAL := 0.0;            (* Triad 2 B-C discrepancy dwell [s] *)
    rT2_DiscTimer_CA_s          : REAL := 0.0;            (* Triad 2 C-A discrepancy dwell [s] *)
    bT2_DiscAlarm_AB            : BOOL := FALSE;          (* Triad 2 A-B latched discrepancy [bool] *)
    bT2_DiscAlarm_BC            : BOOL := FALSE;          (* Triad 2 B-C latched discrepancy [bool] *)
    bT2_DiscAlarm_CA            : BOOL := FALSE;          (* Triad 2 C-A latched discrepancy [bool] *)
    iT2_VoteMode                : INT := 3;               (* 3=2oo3, 2=1oo2, 1=1oo1, 0=SAFE [mode] *)
    rT2_LastGood                : REAL := 4.20;           (* Triad 2 bumpless hold value [bar] *)

    (* Triad 3: Flash Vacuum Deaerator [kPa] *)
    rT3_ChA_Filt                : REAL := 80.0;           (* Triad 3 Ch A EMA filtered [kPa] *)
    rT3_ChB_Filt                : REAL := 80.0;           (* Triad 3 Ch B EMA filtered [kPa] *)
    rT3_ChC_Filt                : REAL := 80.0;           (* Triad 3 Ch C EMA filtered [kPa] *)
    bT3_ChA_Valid               : BOOL := TRUE;           (* Triad 3 Ch A health flag [bool] *)
    bT3_ChB_Valid               : BOOL := TRUE;           (* Triad 3 Ch B health flag [bool] *)
    bT3_ChC_Valid               : BOOL := TRUE;           (* Triad 3 Ch C health flag [bool] *)
    rT3_DiscTimer_AB_s          : REAL := 0.0;            (* Triad 3 A-B discrepancy dwell [s] *)
    rT3_DiscTimer_BC_s          : REAL := 0.0;            (* Triad 3 B-C discrepancy dwell [s] *)
    rT3_DiscTimer_CA_s          : REAL := 0.0;            (* Triad 3 C-A discrepancy dwell [s] *)
    bT3_DiscAlarm_AB            : BOOL := FALSE;          (* Triad 3 A-B latched discrepancy [bool] *)
    bT3_DiscAlarm_BC            : BOOL := FALSE;          (* Triad 3 B-C latched discrepancy [bool] *)
    bT3_DiscAlarm_CA            : BOOL := FALSE;          (* Triad 3 C-A latched discrepancy [bool] *)
    iT3_VoteMode                : INT := 3;               (* 3=2oo3, 2=1oo2, 1=1oo1, 0=SAFE [mode] *)
    rT3_LastGood                : REAL := 80.0;           (* Triad 3 bumpless hold value [kPa] *)

    (* Triad 4: Product Flow Rate [L/h] *)
    rT4_ChA_Filt                : REAL := 15000.0;        (* Triad 4 Ch A EMA filtered [L/h] *)
    rT4_ChB_Filt                : REAL := 15000.0;        (* Triad 4 Ch B EMA filtered [L/h] *)
    rT4_ChC_Filt                : REAL := 15000.0;        (* Triad 4 Ch C EMA filtered [L/h] *)
    bT4_ChA_Valid               : BOOL := TRUE;           (* Triad 4 Ch A health flag [bool] *)
    bT4_ChB_Valid               : BOOL := TRUE;           (* Triad 4 Ch B health flag [bool] *)
    bT4_ChC_Valid               : BOOL := TRUE;           (* Triad 4 Ch C health flag [bool] *)
    rT4_DiscTimer_AB_s          : REAL := 0.0;            (* Triad 4 A-B discrepancy dwell [s] *)
    rT4_DiscTimer_BC_s          : REAL := 0.0;            (* Triad 4 B-C discrepancy dwell [s] *)
    rT4_DiscTimer_CA_s          : REAL := 0.0;            (* Triad 4 C-A discrepancy dwell [s] *)
    bT4_DiscAlarm_AB            : BOOL := FALSE;          (* Triad 4 A-B latched discrepancy [bool] *)
    bT4_DiscAlarm_BC            : BOOL := FALSE;          (* Triad 4 B-C latched discrepancy [bool] *)
    bT4_DiscAlarm_CA            : BOOL := FALSE;          (* Triad 4 C-A latched discrepancy [bool] *)
    iT4_VoteMode                : INT := 3;               (* 3=2oo3, 2=1oo2, 1=1oo1, 0=SAFE [mode] *)
    rT4_LastGood                : REAL := 15000.0;        (* Triad 4 bumpless hold value [L/h] *)
    rPV_PreheatTemp_Voted_C     : REAL := 85.0;           (* 1oo2D voted pre-heater outlet temp [deg C] *)
    bPreheatTempDisc            : BOOL := FALSE;          (* Pre-heater dual RTD discrepancy [bool] *)

    (* ======================================================================== *)
    (* SECTION D: FIRST-PRINCIPLES THERMO-FLUID & MICROBIOLOGICAL CONSTANTS     *)
    (* ======================================================================== *)
    rHoldTubeVolume_L           : REAL := 16.67;          (* Holding tube geometric volume (4s @ 15k L/h) [L] *)
    rHoldTubeDiameter_m         : REAL := 0.0508;         (* 2-inch sanitary ID 316L holding tube [m] *)
    rMilkCp_kJkgK               : REAL := 3.93;           (* Standardized whole milk specific heat [kJ/kg-K] *)
    rSteamLatentHeat_kJkg       : REAL := 2138.0;         (* Saturated steam latent heat @ 3.85 bar [kJ/kg] *)
    rCleanHxU_Wm2K              : REAL := 2850.0;         (* Clean tubular HX heat transfer coeff [W/m2-K] *)
    rCurrentHxU_Wm2K            : REAL := 2850.0;         (* Estimated fouled HX U-value [W/m2-K] *)
    rSatPressAtHoldTemp_bar     : REAL := 3.82;           (* Antoine vapor saturation pressure [bar] *)
    rCalcSteamCond_kgh          : REAL := 1365.0;         (* Theoretical DSI steam mass injection [kg/h] *)
    rCalcFlashEvap_kgh          : REAL := 1365.0;         (* Theoretical flash vapor removal [kg/h] *)
    rCalcReynolds_Num           : REAL := 125000.0;       (* Pipe flow Reynolds number [-] *)
    rCalcPipeVelocity_ms        : REAL := 2.05;           (* Holding/CIP bulk fluid velocity [m/s] *)
    rSpore_D121_min             : REAL := 1.50;           (* G. stearothermophilus D-value @ 121.1 C [min] *)
    rSpore_Z_C                  : REAL := 10.0;           (* Microbial thermal resistance z-value [deg C] *)
    rChem_Z_C                   : REAL := 31.4;           (* Thiamine degradation z-value [deg C] *)
    rLethalRate_L               : REAL := 123.0;          (* Instantaneous lethal rate 10^((T-121.1)/z) [-] *)

    (* ======================================================================== *)
    (* SECTION E: 17-STATE PACKML FSM & CIP/SIP SEQUENCE TIMERS                 *)
    (* ======================================================================== *)
    rStateDwellTimer_s          : REAL := 0.0;            (* Current PackML state elapsed dwell [s] *)
    rCIP_StepTimer_s            : REAL := 0.0;            (* Current CIP step elapsed dwell [s] *)
    rSIP_StepTimer_s            : REAL := 0.0;            (* Current SIP step elapsed dwell [s] *)
    rSIP_SterileHoldAcc_s       : REAL := 0.0;            (* Accumulated valid SIP >=132 C dwell [s] *)
    rCIP_TurbulentAcc_s         : REAL := 0.0;            (* Accumulated CIP velocity >= 1.5 m/s [s] *)
    bPrevStartEdge              : BOOL := FALSE;          (* Edge detector for bCmdStart [bool] *)
    bPrevResetEdge              : BOOL := FALSE;          (* Edge detector for bCmdReset [bool] *)
    bPrevAckEdge                : BOOL := FALSE;          (* Edge detector for bCmdAckAlarms [bool] *)
    bCIP_CompletedClean         : BOOL := FALSE;          (* Last CIP loop passed all criteria [bool] *)
    bSIP_CompletedValid         : BOOL := FALSE;          (* Last SIP cycle passed >=132 C 1800s [bool] *)
    rBatchVolumeTotal_L         : REAL := 0.0;            (* Cumulative aseptic milk delivered [L] *)
    rBatchTimer_s               : REAL := 0.0;            (* Active production run duration [s] *)

    (* ======================================================================== *)
    (* SECTION F: ANSI/ISA-18.2 MULTI-TIER ALARMS (24 CHANNELS)                 *)
    (* ======================================================================== *)
    bAlmActive                  : ARRAY[1..24] OF BOOL;   (* Active alarm state [1..24] *)
    bAlmLatched                 : ARRAY[1..24] OF BOOL;   (* Latched unacknowledged state [1..24] *)
    bAlmSuppressed              : ARRAY[1..24] OF BOOL;   (* Mode-based alarm suppression [1..24] *)
    rAlmOnTimer_s               : ARRAY[1..24] OF REAL;   (* Alarm pickup debounce timer [s] *)
    rAlmOffTimer_s              : ARRAY[1..24] OF REAL;   (* Alarm dropout debounce timer [s] *)
    iAlmPriority                : ARRAY[1..24] OF INT;    (* 1=Crit(HH/LL), 2=High, 3=Warn [1..24] *)

    (* ======================================================================== *)
    (* SECTION G: ISO 13849-1 CAT 4 PL e SAFETY INTERLOCK DIAGNOSTICS           *)
    (* ======================================================================== *)
    rSF_EStop_DiscTimer_s       : REAL := 0.0;            (* E-Stop Ch A/B discrepancy timer [s] *)
    rSF_Guard_DiscTimer_s       : REAL := 0.0;            (* Safety guard Ch A/B discrepancy timer [s] *)
    rSF_FDV_DiscTimer_s         : REAL := 0.0;            (* FDV601 dual limit switch discrepancy [s] *)
    rSF_SDV_DiscTimer_s         : REAL := 0.0;            (* SDV201 dual limit switch discrepancy [s] *)
    rSF_EDM_Timer_s             : REAL := 0.0;            (* Contactor EDM verification timer [s] *)
    bSF_EStop_Fault             : BOOL := FALSE;          (* Latched Cat 4 E-Stop channel fault [bool] *)
    bSF_Guard_Fault             : BOOL := FALSE;          (* Latched Cat 4 guard channel fault [bool] *)
    bSF_FDV_Fault               : BOOL := FALSE;          (* Latched FDV601 travel/discrepancy fault [bool] *)
    bSF_SDV_Fault               : BOOL := FALSE;          (* Latched SDV201 closure/discrepancy fault [bool] *)
    bSF_EDM_Fault               : BOOL := FALSE;          (* Latched motor contactor EDM fault [bool] *)
    bSF_ThermalDivert           : BOOL := FALSE;          (* Legal thermal pasteurization divert trip [bool] *)
    bSF_BarrierDivert           : BOOL := FALSE;          (* Cooler dP / sterile seal breach divert [bool] *)

    (* ======================================================================== *)
    (* SECTION H: 50-BATCH ROLLING SPC Cpk BUFFERS & TELEMETRY COUNTERS         *)
    (* ======================================================================== *)
    rSPC_Buf_HoldTemp           : ARRAY[1..50] OF REAL;   (* 50-sample holding temp SPC ring [deg C] *)
    rSPC_Buf_HomogPress         : ARRAY[1..50] OF REAL;   (* 50-sample homogenizer press ring [bar] *)
    rSPC_Buf_FlashVac           : ARRAY[1..50] OF REAL;   (* 50-sample flash vacuum ring [kPa] *)
    rSPC_Buf_F0                 : ARRAY[1..50] OF REAL;   (* 50-sample F0 lethality ring [min] *)
    iSPC_WriteIdx               : INT := 1;               (* Circular SPC ring write pointer [1..50] *)
    iSPC_SampleCount            : INT := 0;               (* Valid sample count up to 50 [-] *)
    rSPC_SampleTimer_s          : REAL := 0.0;            (* 10-second SPC window sampling timer [s] *)
    bSPC_BuffersSeeded          : BOOL := FALSE;          (* Initial SPC buffer seeding flag [bool] *)
    rDT                         : REAL := 0.100;          (* Clamped scan delta-time [s] *)
    iIdx                        : INT := 0;               (* General loop index [-] *)
    iRow                        : INT := 0;               (* Matrix row index [-] *)
    iCol                        : INT := 0;               (* Matrix column index [-] *)
    rTmpVal                     : REAL := 0.0;            (* Scratch intermediate calculation [-] *)
    rTmpSum                     : REAL := 0.0;            (* Scratch summation accumulator [-] *)
    rTmpVar                     : REAL := 0.0;            (* Scratch variance accumulator [-] *)
    rTmpStd                     : REAL := 0.0;            (* Scratch standard deviation [-] *)
END_VAR

(* ============================================================================ *)
(* SECTION 0: DETERMINISTIC ONE-SHOT MATRIX, WEIGHT & SPC BUFFER INITIALIZATION *)
(* ============================================================================ *)
IF rCycleTime_s < 0.010 THEN
    rDT := 0.010;
ELSIF rCycleTime_s > 0.500 THEN
    rDT := 0.500;
ELSE
    rDT := rCycleTime_s;
END_IF;

IF NOT bMatricesInitialized THEN
    (* Initialize 8x8 Discrete State Transition Matrix A (Ts = 0.100 s) *)
    (* Row 1: Pre-Heater Milk Outlet Temp dynamics [deg C] *)
    rA[1,1] := 0.9420; rA[1,2] := 0.0000; rA[1,3] := 0.0145; rA[1,4] := 0.0080;
    rA[1,5] := 0.0000; rA[1,6] := 0.0020; rA[1,7] := 0.0000; rA[1,8] := -0.0185;
    (* Row 2: Direct Steam Infusion Chamber Milk Film Temp dynamics [deg C] *)
    rA[2,1] := 0.1850; rA[2,2] := 0.7650; rA[2,3] := 0.0000; rA[2,4] := 0.0000;
    rA[2,5] := -0.0120; rA[2,6] := 0.0450; rA[2,7] := 0.0000; rA[2,8] := 0.0000;
    (* Row 3: 4-Second Helical Holding Tube Outlet Temp dynamics [deg C] *)
    rA[3,1] := 0.0120; rA[3,2] := 0.1940; rA[3,3] := 0.7880; rA[3,4] := 0.0000;
    rA[3,5] := 0.0000; rA[3,6] := 0.0110; rA[3,7] := 0.0000; rA[3,8] := -0.0040;
    (* Row 4: Flash Vacuum Deaerator Outlet Milk Temp dynamics [deg C] *)
    rA[4,1] := 0.0000; rA[4,2] := 0.0000; rA[4,3] := 0.1420; rA[4,4] := 0.8250;
    rA[4,5] := 0.0085; rA[4,6] := 0.0160; rA[4,7] := 0.0000; rA[4,8] := 0.0000;
    (* Row 5: Flash Vessel Liquid Inventory / Sump Level dynamics [%] *)
    rA[5,1] := 0.0000; rA[5,2] := 0.0040; rA[5,3] := -0.0090; rA[5,4] := -0.0050;
    rA[5,5] := 0.9680; rA[5,6] := 0.0320; rA[5,7] := -0.0015; rA[5,8] := 0.0000;
    (* Row 6: Holding Tube Hydraulic Pressure dynamics [bar] *)
    rA[6,1] := 0.0000; rA[6,2] := 0.0065; rA[6,3] := 0.0035; rA[6,4] := 0.0000;
    rA[6,5] := 0.0140; rA[6,6] := 0.8750; rA[6,7] := 0.0012; rA[6,8] := 0.0025;
    (* Row 7: 2-Stage Aseptic Homogenizer Total Pressure dynamics [bar] *)
    rA[7,1] := 0.0000; rA[7,2] := 0.0000; rA[7,3] := 0.0000; rA[7,4] := 0.0180;
    rA[7,5] := 0.0450; rA[7,6] := 0.0850; rA[7,7] := 0.8920; rA[7,8] := 0.0000;
    (* Row 8: Cumulative Thermal Fouling Resistance x1e4 [m2-K/W] *)
    rA[8,1] := 0.0001; rA[8,2] := 0.0003; rA[8,3] := 0.0002; rA[8,4] := 0.0000;
    rA[8,5] := 0.0000; rA[8,6] := 0.0000; rA[8,7] := 0.0000; rA[8,8] := 0.9998;

    (* Initialize 8x6 Discrete Control Input Matrix B *)
    (* Cols u1..u6: CV102_Preheat, CV201_DSI_Steam, PV202_BackPress, P201_Extract, CV301_VacCond, HM401_Homog *)
    rB[1,1] := 0.0680; rB[1,2] := 0.0020; rB[1,3] := 0.0000; rB[1,4] := -0.0140; rB[1,5] := 0.0000; rB[1,6] := 0.0000;
    rB[2,1] := 0.0110; rB[2,2] := 0.2450; rB[2,3] := 0.0220; rB[2,4] := -0.0480; rB[2,5] := 0.0000; rB[2,6] := 0.0000;
    rB[3,1] := 0.0025; rB[3,2] := 0.0820; rB[3,3] := 0.0140; rB[3,4] := -0.0190; rB[3,5] := 0.0000; rB[3,6] := 0.0000;
    rB[4,1] := 0.0000; rB[4,2] := 0.0180; rB[4,3] := 0.0080; rB[4,4] := 0.0120;  rB[4,5] := -0.1150; rB[4,6] := 0.0000;
    rB[5,1] := 0.0000; rB[5,2] := 0.0150; rB[5,3] := -0.0280; rB[5,4] := 0.0950; rB[5,5] := 0.0210; rB[5,6] := -0.0650;
    rB[6,1] := 0.0000; rB[6,2] := 0.0185; rB[6,3] := 0.0840; rB[6,4] := 0.0290;  rB[6,5] := 0.0000; rB[6,6] := 0.0000;
    rB[7,1] := 0.0000; rB[7,2] := 0.0000; rB[7,3] := 0.0150; rB[7,4] := 0.0850;  rB[7,5] := 0.0000; rB[7,6] := 0.8650;
    rB[8,1] := 0.0000; rB[8,2] := 0.0002; rB[8,3] := 0.0000; rB[8,4] := -0.0001; rB[8,5] := 0.0000; rB[8,6] := 0.0000;

    (* Initialize 6x8 Output Observation Matrix C *)
    (* y1=T_Preheat, y2=T_HoldOut, y3=T_FlashOut, y4=L_Flash, y5=P_Hold, y6=P_HomTotal *)
    rC[1,1] := 1.0000; rC[1,2] := 0.0000; rC[1,3] := 0.0000; rC[1,4] := 0.0000; rC[1,5] := 0.0000; rC[1,6] := 0.0000; rC[1,7] := 0.0000; rC[1,8] := -0.0500;
    rC[2,1] := 0.0000; rC[2,2] := 0.0500; rC[2,3] := 0.9500; rC[2,4] := 0.0000; rC[2,5] := 0.0000; rC[2,6] := 0.0000; rC[2,7] := 0.0000; rC[2,8] := 0.0000;
    rC[3,1] := 0.0000; rC[3,2] := 0.0000; rC[3,3] := 0.0000; rC[3,4] := 1.0000; rC[3,5] := 0.0000; rC[3,6] := 0.0000; rC[3,7] := 0.0000; rC[3,8] := 0.0000;
    rC[4,1] := 0.0000; rC[4,2] := 0.0000; rC[4,3] := 0.0000; rC[4,4] := 0.0000; rC[4,5] := 1.0000; rC[4,6] := 0.0000; rC[4,7] := 0.0000; rC[4,8] := 0.0000;
    rC[5,1] := 0.0000; rC[5,2] := 0.0000; rC[5,3] := 0.0000; rC[5,4] := 0.0000; rC[5,5] := 0.0000; rC[5,6] := 1.0000; rC[5,7] := 0.0000; rC[5,8] := 0.0200;
    rC[6,1] := 0.0000; rC[6,2] := 0.0000; rC[6,3] := 0.0000; rC[6,4] := 0.0000; rC[6,5] := 0.0000; rC[6,6] := 0.0000; rC[6,7] := 1.0000; rC[6,8] := 0.0000;

    (* Initialize 6x6 Direct Feedthrough Matrix D (strictly physical actuator coupling) *)
    rD[1,1] := 0.0040; rD[1,2] := 0.0000; rD[1,3] := 0.0000; rD[1,4] := 0.0000; rD[1,5] := 0.0000; rD[1,6] := 0.0000;
    rD[2,1] := 0.0000; rD[2,2] := 0.0120; rD[2,3] := 0.0020; rD[2,4] := 0.0000; rD[2,5] := 0.0000; rD[2,6] := 0.0000;
    rD[3,1] := 0.0000; rD[3,2] := 0.0000; rD[3,3] := 0.0000; rD[3,4] := 0.0000; rD[3,5] := -0.0080; rD[3,6] := 0.0000;
    rD[4,1] := 0.0000; rD[4,2] := 0.0000; rD[4,3] := 0.0000; rD[4,4] := 0.0050; rD[4,5] := 0.0000; rD[4,6] := -0.0030;
    rD[5,1] := 0.0000; rD[5,2] := 0.0010; rD[5,3] := 0.0080; rD[5,4] := 0.0020; rD[5,5] := 0.0000; rD[5,6] := 0.0000;
    rD[6,1] := 0.0000; rD[6,2] := 0.0000; rD[6,3] := 0.0000; rD[6,4] := 0.0040; rD[6,5] := 0.0000; rD[6,6] := 0.0450;

    (* Initialize 8x6 Luenberger Observer Gain Matrix L *)
    rL_Gain[1,1] := 0.3400; rL_Gain[1,2] := 0.0120; rL_Gain[1,3] := 0.0050; rL_Gain[1,4] := 0.0000; rL_Gain[1,5] := 0.0000; rL_Gain[1,6] := 0.0000;
    rL_Gain[2,1] := 0.0650; rL_Gain[2,2] := 0.2850; rL_Gain[2,3] := 0.0080; rL_Gain[2,4] := -0.0120; rL_Gain[2,5] := 0.0400; rL_Gain[2,6] := 0.0000;
    rL_Gain[3,1] := 0.0150; rL_Gain[3,2] := 0.4200; rL_Gain[3,3] := 0.0100; rL_Gain[3,4] := 0.0000; rL_Gain[3,5] := 0.0150; rL_Gain[3,6] := 0.0000;
    rL_Gain[4,1] := 0.0000; rL_Gain[4,2] := 0.0550; rL_Gain[4,3] := 0.3800; rL_Gain[4,4] := 0.0120; rL_Gain[4,5] := 0.0100; rL_Gain[4,6] := 0.0000;
    rL_Gain[5,1] := 0.0000; rL_Gain[5,2] := 0.0000; rL_Gain[5,3] := -0.0150; rL_Gain[5,4] := 0.3600; rL_Gain[5,5] := 0.0250; rL_Gain[5,6] := -0.0040;
    rL_Gain[6,1] := 0.0000; rL_Gain[6,2] := 0.0120; rL_Gain[6,3] := 0.0000; rL_Gain[6,4] := 0.0180; rL_Gain[6,5] := 0.4100; rL_Gain[6,6] := 0.0020;
    rL_Gain[7,1] := 0.0000; rL_Gain[7,2] := 0.0000; rL_Gain[7,3] := 0.0050; rL_Gain[7,4] := 0.0350; rL_Gain[7,5] := 0.0600; rL_Gain[7,6] := 0.3900;
    rL_Gain[8,1] := -0.0080; rL_Gain[8,2] := 0.0010; rL_Gain[8,3] := 0.0000; rL_Gain[8,4] := 0.0000; rL_Gain[8,5] := 0.0040; rL_Gain[8,6] := 0.0000;

    (* Initialize MPC Weights Q, P_Term, R, R_Delta, Bounds & Slew Limits *)
    rMPC_Q[1] := 4.50;  rMPC_Q[2] := 8.00;  rMPC_Q[3] := 18.00; rMPC_Q[4] := 6.00;
    rMPC_Q[5] := 3.50;  rMPC_Q[6] := 12.00; rMPC_Q[7] := 2.50;  rMPC_Q[8] := 0.10;
    rMPC_P_Term[1] := 9.00;  rMPC_P_Term[2] := 16.00; rMPC_P_Term[3] := 42.00; rMPC_P_Term[4] := 12.00;
    rMPC_P_Term[5] := 7.00;  rMPC_P_Term[6] := 24.00; rMPC_P_Term[7] := 5.00;  rMPC_P_Term[8] := 0.25;
    rMPC_R[1] := 0.08;  rMPC_R[2] := 0.05;  rMPC_R[3] := 0.06;
    rMPC_R[4] := 0.10;  rMPC_R[5] := 0.07;  rMPC_R[6] := 0.04;
    rMPC_R_Delta[1] := 0.45; rMPC_R_Delta[2] := 0.30; rMPC_R_Delta[3] := 0.35;
    rMPC_R_Delta[4] := 0.50; rMPC_R_Delta[5] := 0.40; rMPC_R_Delta[6] := 0.35;
    rMPC_U_Min[1] := 0.0;   rMPC_U_Max[1] := 100.0; rMPC_SlewMax[1] := 4.5;
    rMPC_U_Min[2] := 0.0;   rMPC_U_Max[2] := 100.0; rMPC_SlewMax[2] := 6.0;
    rMPC_U_Min[3] := 10.0;  rMPC_U_Max[3] := 95.0;  rMPC_SlewMax[3] := 5.0;
    rMPC_U_Min[4] := 15.0;  rMPC_U_Max[4] := 100.0; rMPC_SlewMax[4] := 4.0;
    rMPC_U_Min[5] := 0.0;   rMPC_U_Max[5] := 100.0; rMPC_SlewMax[5] := 5.0;
    rMPC_U_Min[6] := 0.0;   rMPC_U_Max[6] := 100.0; rMPC_SlewMax[6] := 3.5;

    (* Seed State Vector x_hat and Reference Targets *)
    rX_Hat[1] := rAI_PreheatOutTemp_ChA_C; rX_Hat[2] := rAI_DSI_ChamberTemp_C;
    rX_Hat[3] := rAI_HoldTemp_ChA_C;       rX_Hat[4] := rAI_FlashTemp_C;
    rX_Hat[5] := rAI_FlashLevel_pct;       rX_Hat[6] := rAI_HoldPress_ChA_bar;
    rX_Hat[7] := rAI_HomogStage1_bar + rAI_HomogStage2_bar; rX_Hat[8] := 0.15;
    rX_Ref[1] := 85.0;  rX_Ref[2] := 142.2; rX_Ref[3] := 142.0; rX_Ref[4] := 76.5;
    rX_Ref[5] := 45.0;  rX_Ref[6] := 4.20;  rX_Ref[7] := 250.0; rX_Ref[8] := 0.00;
    rU_Ref[1] := 45.0;  rU_Ref[2] := 58.0;  rU_Ref[3] := 52.0;
    rU_Ref[4] := 62.5;  rU_Ref[5] := 50.0;  rU_Ref[6] := 78.0;

    FOR iRow := 0 TO 7 DO
        FOR iCol := 1 TO 6 DO
            rMPC_U_Seq[iRow, iCol] := rU_Ref[iCol];
            rMPC_GradU[iRow, iCol] := 0.0;
        END_FOR;
    END_FOR;

    (* Configure ISA-18.2 Alarm Priorities (1=Critical, 2=High, 3=Advisory) *)
    iAlmPriority[1] := 1;  iAlmPriority[2] := 1;  iAlmPriority[3] := 2;  iAlmPriority[4] := 2;
    iAlmPriority[5] := 1;  iAlmPriority[6] := 1;  iAlmPriority[7] := 2;  iAlmPriority[8] := 1;
    iAlmPriority[9] := 1;  iAlmPriority[10] := 2; iAlmPriority[11] := 1; iAlmPriority[12] := 2;
    iAlmPriority[13] := 1; iAlmPriority[14] := 2; iAlmPriority[15] := 1; iAlmPriority[16] := 2;
    iAlmPriority[17] := 1; iAlmPriority[18] := 2; iAlmPriority[19] := 2; iAlmPriority[20] := 3;
    iAlmPriority[21] := 1; iAlmPriority[22] := 2; iAlmPriority[23] := 3; iAlmPriority[24] := 3;

    (* Seed 50-Batch Rolling SPC Ring Buffers *)
    IF NOT bSPC_BuffersSeeded THEN
        FOR iIdx := 1 TO 50 DO
            rSPC_Buf_HoldTemp[iIdx] := 142.0;
            rSPC_Buf_HomogPress[iIdx] := 250.0;
            rSPC_Buf_FlashVac[iIdx] := 80.0;
            rSPC_Buf_F0[iIdx] := 18.5;
        END_FOR;
        iSPC_SampleCount := 50;
        bSPC_BuffersSeeded := TRUE;
    END_IF;
    bMatricesInitialized := TRUE;
END_IF;

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & BUMPLESS DEGRADATION         *)
(* Evaluates 4 critical Triple Modular Redundant sensor triads + 1oo2D pre-heat *)
(*   Triad 1: Holding Tube Outlet Temp [deg C]   (Tol = 0.60 deg C, t = 150 ms) *)
(*   Triad 2: Holding Tube Pressure [bar]        (Tol = 0.15 bar,   t = 150 ms) *)
(*   Triad 3: Flash Deaerator Vacuum [kPa]       (Tol = 2.00 kPa,   t = 150 ms) *)
(*   Triad 4: Product Volumetric Flow [L/h]      (Tol = 350.0 L/h,  t = 150 ms) *)
(* ============================================================================ *)

(* --- TRIAD 1: Holding Tube Outlet Temperature [deg C] --- *)
IF bDI_HoldTemp_ChA_Fault OR (rAI_HoldTemp_ChA_C < -5.0) OR (rAI_HoldTemp_ChA_C > 175.0) THEN
    bT1_ChA_Valid := FALSE;
ELSE
    bT1_ChA_Valid := TRUE;
    rT1_ChA_Filt := ((0.35) * rAI_HoldTemp_ChA_C) + ((1.0 - 0.35) * rT1_ChA_Filt);
END_IF;
IF bDI_HoldTemp_ChB_Fault OR (rAI_HoldTemp_ChB_C < -5.0) OR (rAI_HoldTemp_ChB_C > 175.0) THEN
    bT1_ChB_Valid := FALSE;
ELSE
    bT1_ChB_Valid := TRUE;
    rT1_ChB_Filt := ((0.35) * rAI_HoldTemp_ChB_C) + ((1.0 - 0.35) * rT1_ChB_Filt);
END_IF;
IF bDI_HoldTemp_ChC_Fault OR (rAI_HoldTemp_ChC_C < -5.0) OR (rAI_HoldTemp_ChC_C > 175.0) THEN
    bT1_ChC_Valid := FALSE;
ELSE
    bT1_ChC_Valid := TRUE;
    rT1_ChC_Filt := ((0.35) * rAI_HoldTemp_ChC_C) + ((1.0 - 0.35) * rT1_ChC_Filt);
END_IF;

IF bT1_ChA_Valid AND bT1_ChB_Valid THEN
    IF ABS(rT1_ChA_Filt - rT1_ChB_Filt) > 0.60 THEN
        rT1_DiscTimer_AB_s := rT1_DiscTimer_AB_s + rDT;
        IF rT1_DiscTimer_AB_s >= 0.150 THEN
            bT1_DiscAlarm_AB := TRUE;
        END_IF;
    ELSE
        rT1_DiscTimer_AB_s := 0.0;
        IF bCmdReset AND NOT bCmdAbort THEN
            bT1_DiscAlarm_AB := FALSE;
        END_IF;
    END_IF;
ELSE
    rT1_DiscTimer_AB_s := 0.0;
END_IF;
IF bT1_ChB_Valid AND bT1_ChC_Valid THEN
    IF ABS(rT1_ChB_Filt - rT1_ChC_Filt) > 0.60 THEN
        rT1_DiscTimer_BC_s := rT1_DiscTimer_BC_s + rDT;
        IF rT1_DiscTimer_BC_s >= 0.150 THEN
            bT1_DiscAlarm_BC := TRUE;
        END_IF;
    ELSE
        rT1_DiscTimer_BC_s := 0.0;
        IF bCmdReset AND NOT bCmdAbort THEN
            bT1_DiscAlarm_BC := FALSE;
        END_IF;
    END_IF;
ELSE
    rT1_DiscTimer_BC_s := 0.0;
END_IF;
IF bT1_ChC_Valid AND bT1_ChA_Valid THEN
    IF ABS(rT1_ChC_Filt - rT1_ChA_Filt) > 0.60 THEN
        rT1_DiscTimer_CA_s := rT1_DiscTimer_CA_s + rDT;
        IF rT1_DiscTimer_CA_s >= 0.150 THEN
            bT1_DiscAlarm_CA := TRUE;
        END_IF;
    ELSE
        rT1_DiscTimer_CA_s := 0.0;
        IF bCmdReset AND NOT bCmdAbort THEN
            bT1_DiscAlarm_CA := FALSE;
        END_IF;
    END_IF;
ELSE
    rT1_DiscTimer_CA_s := 0.0;
END_IF;

IF bT1_ChA_Valid AND bT1_ChB_Valid AND bT1_ChC_Valid THEN
    iT1_VoteMode := 3; (* Full 2oo3 Triple Modular Redundancy Active *)
    IF (rT1_ChA_Filt >= rT1_ChB_Filt) AND (rT1_ChA_Filt <= rT1_ChC_Filt) THEN
        rPV_HoldTemp_Voted_C := rT1_ChA_Filt;
    ELSIF (rT1_ChA_Filt <= rT1_ChB_Filt) AND (rT1_ChA_Filt >= rT1_ChC_Filt) THEN
        rPV_HoldTemp_Voted_C := rT1_ChA_Filt;
    ELSIF (rT1_ChB_Filt >= rT1_ChA_Filt) AND (rT1_ChB_Filt <= rT1_ChC_Filt) THEN
        rPV_HoldTemp_Voted_C := rT1_ChB_Filt;
    ELSIF (rT1_ChB_Filt <= rT1_ChA_Filt) AND (rT1_ChB_Filt >= rT1_ChC_Filt) THEN
        rPV_HoldTemp_Voted_C := rT1_ChB_Filt;
    ELSE
        rPV_HoldTemp_Voted_C := rT1_ChC_Filt;
    END_IF;
    (* Outlier isolation if 2 channels agree and 1 channel drifts beyond tolerance *)
    IF bT1_DiscAlarm_AB AND bT1_DiscAlarm_CA AND NOT bT1_DiscAlarm_BC THEN
        rPV_HoldTemp_Voted_C := 0.5 * (rT1_ChB_Filt + rT1_ChC_Filt);
    ELSIF bT1_DiscAlarm_AB AND bT1_DiscAlarm_BC AND NOT bT1_DiscAlarm_CA THEN
        rPV_HoldTemp_Voted_C := 0.5 * (rT1_ChA_Filt + rT1_ChC_Filt);
    ELSIF bT1_DiscAlarm_BC AND bT1_DiscAlarm_CA AND NOT bT1_DiscAlarm_AB THEN
        rPV_HoldTemp_Voted_C := 0.5 * (rT1_ChA_Filt + rT1_ChB_Filt);
    END_IF;
    rT1_LastGood := rPV_HoldTemp_Voted_C;
ELSIF bT1_ChA_Valid AND bT1_ChB_Valid AND NOT bT1_ChC_Valid THEN
    iT1_VoteMode := 2; (* Degraded 1oo2 Voting: Ch A & Ch B *)
    IF bT1_DiscAlarm_AB THEN
        (* Conservative worst-case selection during 1oo2 discrepancy *)
        IF rT1_ChA_Filt < rT1_ChB_Filt THEN rPV_HoldTemp_Voted_C := rT1_ChA_Filt; ELSE rPV_HoldTemp_Voted_C := rT1_ChB_Filt; END_IF;
    ELSE
        rPV_HoldTemp_Voted_C := 0.5 * (rT1_ChA_Filt + rT1_ChB_Filt);
    END_IF;
    rT1_LastGood := rPV_HoldTemp_Voted_C;
ELSIF bT1_ChB_Valid AND bT1_ChC_Valid AND NOT bT1_ChA_Valid THEN
    iT1_VoteMode := 2; (* Degraded 1oo2 Voting: Ch B & Ch C *)
    IF bT1_DiscAlarm_BC THEN
        IF rT1_ChB_Filt < rT1_ChC_Filt THEN rPV_HoldTemp_Voted_C := rT1_ChB_Filt; ELSE rPV_HoldTemp_Voted_C := rT1_ChC_Filt; END_IF;
    ELSE
        rPV_HoldTemp_Voted_C := 0.5 * (rT1_ChB_Filt + rT1_ChC_Filt);
    END_IF;
    rT1_LastGood := rPV_HoldTemp_Voted_C;
ELSIF bT1_ChA_Valid AND bT1_ChC_Valid AND NOT bT1_ChB_Valid THEN
    iT1_VoteMode := 2; (* Degraded 1oo2 Voting: Ch A & Ch C *)
    IF bT1_DiscAlarm_CA THEN
        IF rT1_ChA_Filt < rT1_ChC_Filt THEN rPV_HoldTemp_Voted_C := rT1_ChA_Filt; ELSE rPV_HoldTemp_Voted_C := rT1_ChC_Filt; END_IF;
    ELSE
        rPV_HoldTemp_Voted_C := 0.5 * (rT1_ChA_Filt + rT1_ChC_Filt);
    END_IF;
    rT1_LastGood := rPV_HoldTemp_Voted_C;
ELSIF bT1_ChA_Valid THEN
    iT1_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch A *)
    rPV_HoldTemp_Voted_C := rT1_ChA_Filt;
    rT1_LastGood := rPV_HoldTemp_Voted_C;
ELSIF bT1_ChB_Valid THEN
    iT1_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch B *)
    rPV_HoldTemp_Voted_C := rT1_ChB_Filt;
    rT1_LastGood := rPV_HoldTemp_Voted_C;
ELSIF bT1_ChC_Valid THEN
    iT1_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch C *)
    rPV_HoldTemp_Voted_C := rT1_ChC_Filt;
    rT1_LastGood := rPV_HoldTemp_Voted_C;
ELSE
    iT1_VoteMode := 0; (* Total Triad Loss -> Fail-Safe Conservative Value *)
    rPV_HoldTemp_Voted_C := 0.0;
END_IF;

(* --- TRIAD 2: Holding Tube Hydraulic Pressure [bar] --- *)
IF bDI_HoldPress_ChA_Fault OR (rAI_HoldPress_ChA_bar < -0.5) OR (rAI_HoldPress_ChA_bar > 12.0) THEN
    bT2_ChA_Valid := FALSE;
ELSE
    bT2_ChA_Valid := TRUE;
    rT2_ChA_Filt := ((0.30) * rAI_HoldPress_ChA_bar) + ((1.0 - 0.30) * rT2_ChA_Filt);
END_IF;
IF bDI_HoldPress_ChB_Fault OR (rAI_HoldPress_ChB_bar < -0.5) OR (rAI_HoldPress_ChB_bar > 12.0) THEN
    bT2_ChB_Valid := FALSE;
ELSE
    bT2_ChB_Valid := TRUE;
    rT2_ChB_Filt := ((0.30) * rAI_HoldPress_ChB_bar) + ((1.0 - 0.30) * rT2_ChB_Filt);
END_IF;
IF bDI_HoldPress_ChC_Fault OR (rAI_HoldPress_ChC_bar < -0.5) OR (rAI_HoldPress_ChC_bar > 12.0) THEN
    bT2_ChC_Valid := FALSE;
ELSE
    bT2_ChC_Valid := TRUE;
    rT2_ChC_Filt := ((0.30) * rAI_HoldPress_ChC_bar) + ((1.0 - 0.30) * rT2_ChC_Filt);
END_IF;

IF bT2_ChA_Valid AND bT2_ChB_Valid THEN
    IF ABS(rT2_ChA_Filt - rT2_ChB_Filt) > 0.15 THEN
        rT2_DiscTimer_AB_s := rT2_DiscTimer_AB_s + rDT;
        IF rT2_DiscTimer_AB_s >= 0.150 THEN
            bT2_DiscAlarm_AB := TRUE;
        END_IF;
    ELSE
        rT2_DiscTimer_AB_s := 0.0;
        IF bCmdReset AND NOT bCmdAbort THEN
            bT2_DiscAlarm_AB := FALSE;
        END_IF;
    END_IF;
ELSE
    rT2_DiscTimer_AB_s := 0.0;
END_IF;
IF bT2_ChB_Valid AND bT2_ChC_Valid THEN
    IF ABS(rT2_ChB_Filt - rT2_ChC_Filt) > 0.15 THEN
        rT2_DiscTimer_BC_s := rT2_DiscTimer_BC_s + rDT;
        IF rT2_DiscTimer_BC_s >= 0.150 THEN
            bT2_DiscAlarm_BC := TRUE;
        END_IF;
    ELSE
        rT2_DiscTimer_BC_s := 0.0;
        IF bCmdReset AND NOT bCmdAbort THEN
            bT2_DiscAlarm_BC := FALSE;
        END_IF;
    END_IF;
ELSE
    rT2_DiscTimer_BC_s := 0.0;
END_IF;
IF bT2_ChC_Valid AND bT2_ChA_Valid THEN
    IF ABS(rT2_ChC_Filt - rT2_ChA_Filt) > 0.15 THEN
        rT2_DiscTimer_CA_s := rT2_DiscTimer_CA_s + rDT;
        IF rT2_DiscTimer_CA_s >= 0.150 THEN
            bT2_DiscAlarm_CA := TRUE;
        END_IF;
    ELSE
        rT2_DiscTimer_CA_s := 0.0;
        IF bCmdReset AND NOT bCmdAbort THEN
            bT2_DiscAlarm_CA := FALSE;
        END_IF;
    END_IF;
ELSE
    rT2_DiscTimer_CA_s := 0.0;
END_IF;

IF bT2_ChA_Valid AND bT2_ChB_Valid AND bT2_ChC_Valid THEN
    iT2_VoteMode := 3; (* Full 2oo3 Triple Modular Redundancy Active *)
    IF (rT2_ChA_Filt >= rT2_ChB_Filt) AND (rT2_ChA_Filt <= rT2_ChC_Filt) THEN
        rPV_HoldPress_Voted_bar := rT2_ChA_Filt;
    ELSIF (rT2_ChA_Filt <= rT2_ChB_Filt) AND (rT2_ChA_Filt >= rT2_ChC_Filt) THEN
        rPV_HoldPress_Voted_bar := rT2_ChA_Filt;
    ELSIF (rT2_ChB_Filt >= rT2_ChA_Filt) AND (rT2_ChB_Filt <= rT2_ChC_Filt) THEN
        rPV_HoldPress_Voted_bar := rT2_ChB_Filt;
    ELSIF (rT2_ChB_Filt <= rT2_ChA_Filt) AND (rT2_ChB_Filt >= rT2_ChC_Filt) THEN
        rPV_HoldPress_Voted_bar := rT2_ChB_Filt;
    ELSE
        rPV_HoldPress_Voted_bar := rT2_ChC_Filt;
    END_IF;
    (* Outlier isolation if 2 channels agree and 1 channel drifts beyond tolerance *)
    IF bT2_DiscAlarm_AB AND bT2_DiscAlarm_CA AND NOT bT2_DiscAlarm_BC THEN
        rPV_HoldPress_Voted_bar := 0.5 * (rT2_ChB_Filt + rT2_ChC_Filt);
    ELSIF bT2_DiscAlarm_AB AND bT2_DiscAlarm_BC AND NOT bT2_DiscAlarm_CA THEN
        rPV_HoldPress_Voted_bar := 0.5 * (rT2_ChA_Filt + rT2_ChC_Filt);
    ELSIF bT2_DiscAlarm_BC AND bT2_DiscAlarm_CA AND NOT bT2_DiscAlarm_AB THEN
        rPV_HoldPress_Voted_bar := 0.5 * (rT2_ChA_Filt + rT2_ChB_Filt);
    END_IF;
    rT2_LastGood := rPV_HoldPress_Voted_bar;
ELSIF bT2_ChA_Valid AND bT2_ChB_Valid AND NOT bT2_ChC_Valid THEN
    iT2_VoteMode := 2; (* Degraded 1oo2 Voting: Ch A & Ch B *)
    IF bT2_DiscAlarm_AB THEN
        (* Conservative worst-case selection during 1oo2 discrepancy *)
        IF rT2_ChA_Filt < rT2_ChB_Filt THEN rPV_HoldPress_Voted_bar := rT2_ChA_Filt; ELSE rPV_HoldPress_Voted_bar := rT2_ChB_Filt; END_IF;
    ELSE
        rPV_HoldPress_Voted_bar := 0.5 * (rT2_ChA_Filt + rT2_ChB_Filt);
    END_IF;
    rT2_LastGood := rPV_HoldPress_Voted_bar;
ELSIF bT2_ChB_Valid AND bT2_ChC_Valid AND NOT bT2_ChA_Valid THEN
    iT2_VoteMode := 2; (* Degraded 1oo2 Voting: Ch B & Ch C *)
    IF bT2_DiscAlarm_BC THEN
        IF rT2_ChB_Filt < rT2_ChC_Filt THEN rPV_HoldPress_Voted_bar := rT2_ChB_Filt; ELSE rPV_HoldPress_Voted_bar := rT2_ChC_Filt; END_IF;
    ELSE
        rPV_HoldPress_Voted_bar := 0.5 * (rT2_ChB_Filt + rT2_ChC_Filt);
    END_IF;
    rT2_LastGood := rPV_HoldPress_Voted_bar;
ELSIF bT2_ChA_Valid AND bT2_ChC_Valid AND NOT bT2_ChB_Valid THEN
    iT2_VoteMode := 2; (* Degraded 1oo2 Voting: Ch A & Ch C *)
    IF bT2_DiscAlarm_CA THEN
        IF rT2_ChA_Filt < rT2_ChC_Filt THEN rPV_HoldPress_Voted_bar := rT2_ChA_Filt; ELSE rPV_HoldPress_Voted_bar := rT2_ChC_Filt; END_IF;
    ELSE
        rPV_HoldPress_Voted_bar := 0.5 * (rT2_ChA_Filt + rT2_ChC_Filt);
    END_IF;
    rT2_LastGood := rPV_HoldPress_Voted_bar;
ELSIF bT2_ChA_Valid THEN
    iT2_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch A *)
    rPV_HoldPress_Voted_bar := rT2_ChA_Filt;
    rT2_LastGood := rPV_HoldPress_Voted_bar;
ELSIF bT2_ChB_Valid THEN
    iT2_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch B *)
    rPV_HoldPress_Voted_bar := rT2_ChB_Filt;
    rT2_LastGood := rPV_HoldPress_Voted_bar;
ELSIF bT2_ChC_Valid THEN
    iT2_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch C *)
    rPV_HoldPress_Voted_bar := rT2_ChC_Filt;
    rT2_LastGood := rPV_HoldPress_Voted_bar;
ELSE
    iT2_VoteMode := 0; (* Total Triad Loss -> Fail-Safe Conservative Value *)
    rPV_HoldPress_Voted_bar := 0.0;
END_IF;

(* --- TRIAD 3: Flash Vacuum Deaerator Vacuum [kPa] --- *)
IF bDI_FlashVac_ChA_Fault OR (rAI_FlashVac_ChA_kPa < -5.0) OR (rAI_FlashVac_ChA_kPa > 101.3) THEN
    bT3_ChA_Valid := FALSE;
ELSE
    bT3_ChA_Valid := TRUE;
    rT3_ChA_Filt := ((0.28) * rAI_FlashVac_ChA_kPa) + ((1.0 - 0.28) * rT3_ChA_Filt);
END_IF;
IF bDI_FlashVac_ChB_Fault OR (rAI_FlashVac_ChB_kPa < -5.0) OR (rAI_FlashVac_ChB_kPa > 101.3) THEN
    bT3_ChB_Valid := FALSE;
ELSE
    bT3_ChB_Valid := TRUE;
    rT3_ChB_Filt := ((0.28) * rAI_FlashVac_ChB_kPa) + ((1.0 - 0.28) * rT3_ChB_Filt);
END_IF;
IF bDI_FlashVac_ChC_Fault OR (rAI_FlashVac_ChC_kPa < -5.0) OR (rAI_FlashVac_ChC_kPa > 101.3) THEN
    bT3_ChC_Valid := FALSE;
ELSE
    bT3_ChC_Valid := TRUE;
    rT3_ChC_Filt := ((0.28) * rAI_FlashVac_ChC_kPa) + ((1.0 - 0.28) * rT3_ChC_Filt);
END_IF;

IF bT3_ChA_Valid AND bT3_ChB_Valid THEN
    IF ABS(rT3_ChA_Filt - rT3_ChB_Filt) > 2.00 THEN
        rT3_DiscTimer_AB_s := rT3_DiscTimer_AB_s + rDT;
        IF rT3_DiscTimer_AB_s >= 0.150 THEN
            bT3_DiscAlarm_AB := TRUE;
        END_IF;
    ELSE
        rT3_DiscTimer_AB_s := 0.0;
        IF bCmdReset AND NOT bCmdAbort THEN
            bT3_DiscAlarm_AB := FALSE;
        END_IF;
    END_IF;
ELSE
    rT3_DiscTimer_AB_s := 0.0;
END_IF;
IF bT3_ChB_Valid AND bT3_ChC_Valid THEN
    IF ABS(rT3_ChB_Filt - rT3_ChC_Filt) > 2.00 THEN
        rT3_DiscTimer_BC_s := rT3_DiscTimer_BC_s + rDT;
        IF rT3_DiscTimer_BC_s >= 0.150 THEN
            bT3_DiscAlarm_BC := TRUE;
        END_IF;
    ELSE
        rT3_DiscTimer_BC_s := 0.0;
        IF bCmdReset AND NOT bCmdAbort THEN
            bT3_DiscAlarm_BC := FALSE;
        END_IF;
    END_IF;
ELSE
    rT3_DiscTimer_BC_s := 0.0;
END_IF;
IF bT3_ChC_Valid AND bT3_ChA_Valid THEN
    IF ABS(rT3_ChC_Filt - rT3_ChA_Filt) > 2.00 THEN
        rT3_DiscTimer_CA_s := rT3_DiscTimer_CA_s + rDT;
        IF rT3_DiscTimer_CA_s >= 0.150 THEN
            bT3_DiscAlarm_CA := TRUE;
        END_IF;
    ELSE
        rT3_DiscTimer_CA_s := 0.0;
        IF bCmdReset AND NOT bCmdAbort THEN
            bT3_DiscAlarm_CA := FALSE;
        END_IF;
    END_IF;
ELSE
    rT3_DiscTimer_CA_s := 0.0;
END_IF;

IF bT3_ChA_Valid AND bT3_ChB_Valid AND bT3_ChC_Valid THEN
    iT3_VoteMode := 3; (* Full 2oo3 Triple Modular Redundancy Active *)
    IF (rT3_ChA_Filt >= rT3_ChB_Filt) AND (rT3_ChA_Filt <= rT3_ChC_Filt) THEN
        rPV_FlashVac_Voted_kPa := rT3_ChA_Filt;
    ELSIF (rT3_ChA_Filt <= rT3_ChB_Filt) AND (rT3_ChA_Filt >= rT3_ChC_Filt) THEN
        rPV_FlashVac_Voted_kPa := rT3_ChA_Filt;
    ELSIF (rT3_ChB_Filt >= rT3_ChA_Filt) AND (rT3_ChB_Filt <= rT3_ChC_Filt) THEN
        rPV_FlashVac_Voted_kPa := rT3_ChB_Filt;
    ELSIF (rT3_ChB_Filt <= rT3_ChA_Filt) AND (rT3_ChB_Filt >= rT3_ChC_Filt) THEN
        rPV_FlashVac_Voted_kPa := rT3_ChB_Filt;
    ELSE
        rPV_FlashVac_Voted_kPa := rT3_ChC_Filt;
    END_IF;
    (* Outlier isolation if 2 channels agree and 1 channel drifts beyond tolerance *)
    IF bT3_DiscAlarm_AB AND bT3_DiscAlarm_CA AND NOT bT3_DiscAlarm_BC THEN
        rPV_FlashVac_Voted_kPa := 0.5 * (rT3_ChB_Filt + rT3_ChC_Filt);
    ELSIF bT3_DiscAlarm_AB AND bT3_DiscAlarm_BC AND NOT bT3_DiscAlarm_CA THEN
        rPV_FlashVac_Voted_kPa := 0.5 * (rT3_ChA_Filt + rT3_ChC_Filt);
    ELSIF bT3_DiscAlarm_BC AND bT3_DiscAlarm_CA AND NOT bT3_DiscAlarm_AB THEN
        rPV_FlashVac_Voted_kPa := 0.5 * (rT3_ChA_Filt + rT3_ChB_Filt);
    END_IF;
    rT3_LastGood := rPV_FlashVac_Voted_kPa;
ELSIF bT3_ChA_Valid AND bT3_ChB_Valid AND NOT bT3_ChC_Valid THEN
    iT3_VoteMode := 2; (* Degraded 1oo2 Voting: Ch A & Ch B *)
    IF bT3_DiscAlarm_AB THEN
        (* Conservative worst-case selection during 1oo2 discrepancy *)
        IF rT3_ChA_Filt < rT3_ChB_Filt THEN rPV_FlashVac_Voted_kPa := rT3_ChA_Filt; ELSE rPV_FlashVac_Voted_kPa := rT3_ChB_Filt; END_IF;
    ELSE
        rPV_FlashVac_Voted_kPa := 0.5 * (rT3_ChA_Filt + rT3_ChB_Filt);
    END_IF;
    rT3_LastGood := rPV_FlashVac_Voted_kPa;
ELSIF bT3_ChB_Valid AND bT3_ChC_Valid AND NOT bT3_ChA_Valid THEN
    iT3_VoteMode := 2; (* Degraded 1oo2 Voting: Ch B & Ch C *)
    IF bT3_DiscAlarm_BC THEN
        IF rT3_ChB_Filt < rT3_ChC_Filt THEN rPV_FlashVac_Voted_kPa := rT3_ChB_Filt; ELSE rPV_FlashVac_Voted_kPa := rT3_ChC_Filt; END_IF;
    ELSE
        rPV_FlashVac_Voted_kPa := 0.5 * (rT3_ChB_Filt + rT3_ChC_Filt);
    END_IF;
    rT3_LastGood := rPV_FlashVac_Voted_kPa;
ELSIF bT3_ChA_Valid AND bT3_ChC_Valid AND NOT bT3_ChB_Valid THEN
    iT3_VoteMode := 2; (* Degraded 1oo2 Voting: Ch A & Ch C *)
    IF bT3_DiscAlarm_CA THEN
        IF rT3_ChA_Filt < rT3_ChC_Filt THEN rPV_FlashVac_Voted_kPa := rT3_ChA_Filt; ELSE rPV_FlashVac_Voted_kPa := rT3_ChC_Filt; END_IF;
    ELSE
        rPV_FlashVac_Voted_kPa := 0.5 * (rT3_ChA_Filt + rT3_ChC_Filt);
    END_IF;
    rT3_LastGood := rPV_FlashVac_Voted_kPa;
ELSIF bT3_ChA_Valid THEN
    iT3_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch A *)
    rPV_FlashVac_Voted_kPa := rT3_ChA_Filt;
    rT3_LastGood := rPV_FlashVac_Voted_kPa;
ELSIF bT3_ChB_Valid THEN
    iT3_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch B *)
    rPV_FlashVac_Voted_kPa := rT3_ChB_Filt;
    rT3_LastGood := rPV_FlashVac_Voted_kPa;
ELSIF bT3_ChC_Valid THEN
    iT3_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch C *)
    rPV_FlashVac_Voted_kPa := rT3_ChC_Filt;
    rT3_LastGood := rPV_FlashVac_Voted_kPa;
ELSE
    iT3_VoteMode := 0; (* Total Triad Loss -> Fail-Safe Conservative Value *)
    rPV_FlashVac_Voted_kPa := 0.0;
END_IF;

(* --- TRIAD 4: Product Electromagnetic Flow [L/h] --- *)
IF bDI_ProdFlow_ChA_Fault OR (rAI_ProdFlow_ChA_Lh < 0.0) OR (rAI_ProdFlow_ChA_Lh > 25000.0) THEN
    bT4_ChA_Valid := FALSE;
ELSE
    bT4_ChA_Valid := TRUE;
    rT4_ChA_Filt := ((0.25) * rAI_ProdFlow_ChA_Lh) + ((1.0 - 0.25) * rT4_ChA_Filt);
END_IF;
IF bDI_ProdFlow_ChB_Fault OR (rAI_ProdFlow_ChB_Lh < 0.0) OR (rAI_ProdFlow_ChB_Lh > 25000.0) THEN
    bT4_ChB_Valid := FALSE;
ELSE
    bT4_ChB_Valid := TRUE;
    rT4_ChB_Filt := ((0.25) * rAI_ProdFlow_ChB_Lh) + ((1.0 - 0.25) * rT4_ChB_Filt);
END_IF;
IF bDI_ProdFlow_ChC_Fault OR (rAI_ProdFlow_ChC_Lh < 0.0) OR (rAI_ProdFlow_ChC_Lh > 25000.0) THEN
    bT4_ChC_Valid := FALSE;
ELSE
    bT4_ChC_Valid := TRUE;
    rT4_ChC_Filt := ((0.25) * rAI_ProdFlow_ChC_Lh) + ((1.0 - 0.25) * rT4_ChC_Filt);
END_IF;

IF bT4_ChA_Valid AND bT4_ChB_Valid THEN
    IF ABS(rT4_ChA_Filt - rT4_ChB_Filt) > 350.0 THEN
        rT4_DiscTimer_AB_s := rT4_DiscTimer_AB_s + rDT;
        IF rT4_DiscTimer_AB_s >= 0.150 THEN
            bT4_DiscAlarm_AB := TRUE;
        END_IF;
    ELSE
        rT4_DiscTimer_AB_s := 0.0;
        IF bCmdReset AND NOT bCmdAbort THEN
            bT4_DiscAlarm_AB := FALSE;
        END_IF;
    END_IF;
ELSE
    rT4_DiscTimer_AB_s := 0.0;
END_IF;
IF bT4_ChB_Valid AND bT4_ChC_Valid THEN
    IF ABS(rT4_ChB_Filt - rT4_ChC_Filt) > 350.0 THEN
        rT4_DiscTimer_BC_s := rT4_DiscTimer_BC_s + rDT;
        IF rT4_DiscTimer_BC_s >= 0.150 THEN
            bT4_DiscAlarm_BC := TRUE;
        END_IF;
    ELSE
        rT4_DiscTimer_BC_s := 0.0;
        IF bCmdReset AND NOT bCmdAbort THEN
            bT4_DiscAlarm_BC := FALSE;
        END_IF;
    END_IF;
ELSE
    rT4_DiscTimer_BC_s := 0.0;
END_IF;
IF bT4_ChC_Valid AND bT4_ChA_Valid THEN
    IF ABS(rT4_ChC_Filt - rT4_ChA_Filt) > 350.0 THEN
        rT4_DiscTimer_CA_s := rT4_DiscTimer_CA_s + rDT;
        IF rT4_DiscTimer_CA_s >= 0.150 THEN
            bT4_DiscAlarm_CA := TRUE;
        END_IF;
    ELSE
        rT4_DiscTimer_CA_s := 0.0;
        IF bCmdReset AND NOT bCmdAbort THEN
            bT4_DiscAlarm_CA := FALSE;
        END_IF;
    END_IF;
ELSE
    rT4_DiscTimer_CA_s := 0.0;
END_IF;

IF bT4_ChA_Valid AND bT4_ChB_Valid AND bT4_ChC_Valid THEN
    iT4_VoteMode := 3; (* Full 2oo3 Triple Modular Redundancy Active *)
    IF (rT4_ChA_Filt >= rT4_ChB_Filt) AND (rT4_ChA_Filt <= rT4_ChC_Filt) THEN
        rPV_ProdFlow_Voted_Lh := rT4_ChA_Filt;
    ELSIF (rT4_ChA_Filt <= rT4_ChB_Filt) AND (rT4_ChA_Filt >= rT4_ChC_Filt) THEN
        rPV_ProdFlow_Voted_Lh := rT4_ChA_Filt;
    ELSIF (rT4_ChB_Filt >= rT4_ChA_Filt) AND (rT4_ChB_Filt <= rT4_ChC_Filt) THEN
        rPV_ProdFlow_Voted_Lh := rT4_ChB_Filt;
    ELSIF (rT4_ChB_Filt <= rT4_ChA_Filt) AND (rT4_ChB_Filt >= rT4_ChC_Filt) THEN
        rPV_ProdFlow_Voted_Lh := rT4_ChB_Filt;
    ELSE
        rPV_ProdFlow_Voted_Lh := rT4_ChC_Filt;
    END_IF;
    (* Outlier isolation if 2 channels agree and 1 channel drifts beyond tolerance *)
    IF bT4_DiscAlarm_AB AND bT4_DiscAlarm_CA AND NOT bT4_DiscAlarm_BC THEN
        rPV_ProdFlow_Voted_Lh := 0.5 * (rT4_ChB_Filt + rT4_ChC_Filt);
    ELSIF bT4_DiscAlarm_AB AND bT4_DiscAlarm_BC AND NOT bT4_DiscAlarm_CA THEN
        rPV_ProdFlow_Voted_Lh := 0.5 * (rT4_ChA_Filt + rT4_ChC_Filt);
    ELSIF bT4_DiscAlarm_BC AND bT4_DiscAlarm_CA AND NOT bT4_DiscAlarm_AB THEN
        rPV_ProdFlow_Voted_Lh := 0.5 * (rT4_ChA_Filt + rT4_ChB_Filt);
    END_IF;
    rT4_LastGood := rPV_ProdFlow_Voted_Lh;
ELSIF bT4_ChA_Valid AND bT4_ChB_Valid AND NOT bT4_ChC_Valid THEN
    iT4_VoteMode := 2; (* Degraded 1oo2 Voting: Ch A & Ch B *)
    IF bT4_DiscAlarm_AB THEN
        (* Conservative worst-case selection during 1oo2 discrepancy *)
        IF rT4_ChA_Filt > rT4_ChB_Filt THEN rPV_ProdFlow_Voted_Lh := rT4_ChA_Filt; ELSE rPV_ProdFlow_Voted_Lh := rT4_ChB_Filt; END_IF;
    ELSE
        rPV_ProdFlow_Voted_Lh := 0.5 * (rT4_ChA_Filt + rT4_ChB_Filt);
    END_IF;
    rT4_LastGood := rPV_ProdFlow_Voted_Lh;
ELSIF bT4_ChB_Valid AND bT4_ChC_Valid AND NOT bT4_ChA_Valid THEN
    iT4_VoteMode := 2; (* Degraded 1oo2 Voting: Ch B & Ch C *)
    IF bT4_DiscAlarm_BC THEN
        IF rT4_ChB_Filt > rT4_ChC_Filt THEN rPV_ProdFlow_Voted_Lh := rT4_ChB_Filt; ELSE rPV_ProdFlow_Voted_Lh := rT4_ChC_Filt; END_IF;
    ELSE
        rPV_ProdFlow_Voted_Lh := 0.5 * (rT4_ChB_Filt + rT4_ChC_Filt);
    END_IF;
    rT4_LastGood := rPV_ProdFlow_Voted_Lh;
ELSIF bT4_ChA_Valid AND bT4_ChC_Valid AND NOT bT4_ChB_Valid THEN
    iT4_VoteMode := 2; (* Degraded 1oo2 Voting: Ch A & Ch C *)
    IF bT4_DiscAlarm_CA THEN
        IF rT4_ChA_Filt > rT4_ChC_Filt THEN rPV_ProdFlow_Voted_Lh := rT4_ChA_Filt; ELSE rPV_ProdFlow_Voted_Lh := rT4_ChC_Filt; END_IF;
    ELSE
        rPV_ProdFlow_Voted_Lh := 0.5 * (rT4_ChA_Filt + rT4_ChC_Filt);
    END_IF;
    rT4_LastGood := rPV_ProdFlow_Voted_Lh;
ELSIF bT4_ChA_Valid THEN
    iT4_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch A *)
    rPV_ProdFlow_Voted_Lh := rT4_ChA_Filt;
    rT4_LastGood := rPV_ProdFlow_Voted_Lh;
ELSIF bT4_ChB_Valid THEN
    iT4_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch B *)
    rPV_ProdFlow_Voted_Lh := rT4_ChB_Filt;
    rT4_LastGood := rPV_ProdFlow_Voted_Lh;
ELSIF bT4_ChC_Valid THEN
    iT4_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch C *)
    rPV_ProdFlow_Voted_Lh := rT4_ChC_Filt;
    rT4_LastGood := rPV_ProdFlow_Voted_Lh;
ELSE
    iT4_VoteMode := 0; (* Total Triad Loss -> Fail-Safe Conservative Value *)
    rPV_ProdFlow_Voted_Lh := 25000.0;
END_IF;

(* --- Secondary Dual-Redundant 1oo2D Pre-Heater Outlet Temperature [deg C] --- *)
IF (rAI_PreheatOutTemp_ChA_C >= -5.0) AND (rAI_PreheatOutTemp_ChA_C <= 165.0) AND
   (rAI_PreheatOutTemp_ChB_C >= -5.0) AND (rAI_PreheatOutTemp_ChB_C <= 165.0) THEN
    IF ABS(rAI_PreheatOutTemp_ChA_C - rAI_PreheatOutTemp_ChB_C) > 1.20 THEN
        bPreheatTempDisc := TRUE;
        IF rAI_PreheatOutTemp_ChA_C < rAI_PreheatOutTemp_ChB_C THEN
            rPV_PreheatTemp_Voted_C := rAI_PreheatOutTemp_ChA_C;
        ELSE
            rPV_PreheatTemp_Voted_C := rAI_PreheatOutTemp_ChB_C;
        END_IF;
    ELSE
        bPreheatTempDisc := FALSE;
        rPV_PreheatTemp_Voted_C := 0.5 * (rAI_PreheatOutTemp_ChA_C + rAI_PreheatOutTemp_ChB_C);
    END_IF;
ELSIF (rAI_PreheatOutTemp_ChA_C >= -5.0) AND (rAI_PreheatOutTemp_ChA_C <= 165.0) THEN
    bPreheatTempDisc := TRUE;
    rPV_PreheatTemp_Voted_C := rAI_PreheatOutTemp_ChA_C;
ELSIF (rAI_PreheatOutTemp_ChB_C >= -5.0) AND (rAI_PreheatOutTemp_ChB_C <= 165.0) THEN
    bPreheatTempDisc := TRUE;
    rPV_PreheatTemp_Voted_C := rAI_PreheatOutTemp_ChB_C;
ELSE
    bPreheatTempDisc := TRUE;
    rPV_PreheatTemp_Voted_C := 0.0;
END_IF;

(* --- Derived Hygienic Barrier & Homogenizer Process Measurements --- *)
rPV_HomogTotalPress_bar := rAI_HomogStage1_bar + rAI_HomogStage2_bar;
rPV_CoolerDeltaP_bar := rAI_CoolerProdPress_bar - rAI_CoolerGlycolPress_bar;

(* ============================================================================ *)
(* PHASE 2: CYBER-PHYSICAL 8x8 STATE-SPACE OBSERVER & DAIRY THERMODYNAMICS     *)
(* Discrete-Time Plant: x[k+1] = A*x[k] + B*u[k] + L*(y_meas[k] - y_hat[k])    *)
(*                      y_hat[k] = C*x[k] + D*u[k]                              *)
(* Includes First-Principles: Holding Residence Time [s], F0 Lethality [min],   *)
(* B* Spore Index [-], C* Chemical Index [-], Antoine Saturation [bar],       *)
(* DSI Steam Condensation vs Flash Evaporation Total Solids Mass Balance [%]   *)
(* ============================================================================ *)

(* Assemble Measured Output Vector y_meas[1..6] from Voted Sensors *)
rY_Meas[1] := rPV_PreheatTemp_Voted_C;  (* Pre-heater outlet temp [deg C] *)
rY_Meas[2] := rPV_HoldTemp_Voted_C;     (* Holding tube outlet temp [deg C] *)
rY_Meas[3] := rAI_FlashTemp_C;          (* Flash deaerator outlet temp [deg C] *)
rY_Meas[4] := rAI_FlashLevel_pct;       (* Flash deaerator sump level [%] *)
rY_Meas[5] := rPV_HoldPress_Voted_bar;  (* Holding tube hydraulic pressure [bar] *)
rY_Meas[6] := rPV_HomogTotalPress_bar;  (* 2-stage homogenizer total press [bar] *)

(* Assemble Previously Applied Control Vector u[1..6] *)
rU_Applied[1] := rAO_CV102_PreheatSteam_pct;
rU_Applied[2] := rAO_CV201_DSI_Steam_pct;
rU_Applied[3] := rAO_PV202_HoldBackPress_pct;
rU_Applied[4] := rAO_P201_DSI_Extract_pct;
rU_Applied[5] := rAO_CV301_FlashCond_pct;
rU_Applied[6] := rAO_HM401_Stage1Act_pct;

(* --- Step 2.1: Explicit Unrolled Output Estimation y_hat = C * x_hat + D * u --- *)
rY_Hat[1] := (rC[1,1] * rX_Hat[1]) + (rC[1,2] * rX_Hat[2]) + (rC[1,3] * rX_Hat[3]) + (rC[1,4] * rX_Hat[4]) + (rC[1,5] * rX_Hat[5]) + (rC[1,6] * rX_Hat[6]) + (rC[1,7] * rX_Hat[7]) + (rC[1,8] * rX_Hat[8]) + (rD[1,1] * rU_Applied[1]) + (rD[1,2] * rU_Applied[2]) + (rD[1,3] * rU_Applied[3]) + (rD[1,4] * rU_Applied[4]) + (rD[1,5] * rU_Applied[5]) + (rD[1,6] * rU_Applied[6]);
rY_Innov[1] := rY_Meas[1] - rY_Hat[1];
rY_Hat[2] := (rC[2,1] * rX_Hat[1]) + (rC[2,2] * rX_Hat[2]) + (rC[2,3] * rX_Hat[3]) + (rC[2,4] * rX_Hat[4]) + (rC[2,5] * rX_Hat[5]) + (rC[2,6] * rX_Hat[6]) + (rC[2,7] * rX_Hat[7]) + (rC[2,8] * rX_Hat[8]) + (rD[2,1] * rU_Applied[1]) + (rD[2,2] * rU_Applied[2]) + (rD[2,3] * rU_Applied[3]) + (rD[2,4] * rU_Applied[4]) + (rD[2,5] * rU_Applied[5]) + (rD[2,6] * rU_Applied[6]);
rY_Innov[2] := rY_Meas[2] - rY_Hat[2];
rY_Hat[3] := (rC[3,1] * rX_Hat[1]) + (rC[3,2] * rX_Hat[2]) + (rC[3,3] * rX_Hat[3]) + (rC[3,4] * rX_Hat[4]) + (rC[3,5] * rX_Hat[5]) + (rC[3,6] * rX_Hat[6]) + (rC[3,7] * rX_Hat[7]) + (rC[3,8] * rX_Hat[8]) + (rD[3,1] * rU_Applied[1]) + (rD[3,2] * rU_Applied[2]) + (rD[3,3] * rU_Applied[3]) + (rD[3,4] * rU_Applied[4]) + (rD[3,5] * rU_Applied[5]) + (rD[3,6] * rU_Applied[6]);
rY_Innov[3] := rY_Meas[3] - rY_Hat[3];
rY_Hat[4] := (rC[4,1] * rX_Hat[1]) + (rC[4,2] * rX_Hat[2]) + (rC[4,3] * rX_Hat[3]) + (rC[4,4] * rX_Hat[4]) + (rC[4,5] * rX_Hat[5]) + (rC[4,6] * rX_Hat[6]) + (rC[4,7] * rX_Hat[7]) + (rC[4,8] * rX_Hat[8]) + (rD[4,1] * rU_Applied[1]) + (rD[4,2] * rU_Applied[2]) + (rD[4,3] * rU_Applied[3]) + (rD[4,4] * rU_Applied[4]) + (rD[4,5] * rU_Applied[5]) + (rD[4,6] * rU_Applied[6]);
rY_Innov[4] := rY_Meas[4] - rY_Hat[4];
rY_Hat[5] := (rC[5,1] * rX_Hat[1]) + (rC[5,2] * rX_Hat[2]) + (rC[5,3] * rX_Hat[3]) + (rC[5,4] * rX_Hat[4]) + (rC[5,5] * rX_Hat[5]) + (rC[5,6] * rX_Hat[6]) + (rC[5,7] * rX_Hat[7]) + (rC[5,8] * rX_Hat[8]) + (rD[5,1] * rU_Applied[1]) + (rD[5,2] * rU_Applied[2]) + (rD[5,3] * rU_Applied[3]) + (rD[5,4] * rU_Applied[4]) + (rD[5,5] * rU_Applied[5]) + (rD[5,6] * rU_Applied[6]);
rY_Innov[5] := rY_Meas[5] - rY_Hat[5];
rY_Hat[6] := (rC[6,1] * rX_Hat[1]) + (rC[6,2] * rX_Hat[2]) + (rC[6,3] * rX_Hat[3]) + (rC[6,4] * rX_Hat[4]) + (rC[6,5] * rX_Hat[5]) + (rC[6,6] * rX_Hat[6]) + (rC[6,7] * rX_Hat[7]) + (rC[6,8] * rX_Hat[8]) + (rD[6,1] * rU_Applied[1]) + (rD[6,2] * rU_Applied[2]) + (rD[6,3] * rU_Applied[3]) + (rD[6,4] * rU_Applied[4]) + (rD[6,5] * rU_Applied[5]) + (rD[6,6] * rU_Applied[6]);
rY_Innov[6] := rY_Meas[6] - rY_Hat[6];

(* --- Step 2.2: Explicit Unrolled 8x8 State Propagation & Luenberger Correction --- *)
(* State x[1] propagation *)
rX_Next[1] := (rA[1,1] * rX_Hat[1]) +
          (rA[1,2] * rX_Hat[2]) +
          (rA[1,3] * rX_Hat[3]) +
          (rA[1,4] * rX_Hat[4]) +
          (rA[1,5] * rX_Hat[5]) +
          (rA[1,6] * rX_Hat[6]) +
          (rA[1,7] * rX_Hat[7]) +
          (rA[1,8] * rX_Hat[8]) +
          (rB[1,1] * rU_Applied[1]) +
          (rB[1,2] * rU_Applied[2]) +
          (rB[1,3] * rU_Applied[3]) +
          (rB[1,4] * rU_Applied[4]) +
          (rB[1,5] * rU_Applied[5]) +
          (rB[1,6] * rU_Applied[6]) +
          (rL_Gain[1,1] * rY_Innov[1]) +
          (rL_Gain[1,2] * rY_Innov[2]) +
          (rL_Gain[1,3] * rY_Innov[3]) +
          (rL_Gain[1,4] * rY_Innov[4]) +
          (rL_Gain[1,5] * rY_Innov[5]) +
          (rL_Gain[1,6] * rY_Innov[6]);
(* State x[2] propagation *)
rX_Next[2] := (rA[2,1] * rX_Hat[1]) +
          (rA[2,2] * rX_Hat[2]) +
          (rA[2,3] * rX_Hat[3]) +
          (rA[2,4] * rX_Hat[4]) +
          (rA[2,5] * rX_Hat[5]) +
          (rA[2,6] * rX_Hat[6]) +
          (rA[2,7] * rX_Hat[7]) +
          (rA[2,8] * rX_Hat[8]) +
          (rB[2,1] * rU_Applied[1]) +
          (rB[2,2] * rU_Applied[2]) +
          (rB[2,3] * rU_Applied[3]) +
          (rB[2,4] * rU_Applied[4]) +
          (rB[2,5] * rU_Applied[5]) +
          (rB[2,6] * rU_Applied[6]) +
          (rL_Gain[2,1] * rY_Innov[1]) +
          (rL_Gain[2,2] * rY_Innov[2]) +
          (rL_Gain[2,3] * rY_Innov[3]) +
          (rL_Gain[2,4] * rY_Innov[4]) +
          (rL_Gain[2,5] * rY_Innov[5]) +
          (rL_Gain[2,6] * rY_Innov[6]);
(* State x[3] propagation *)
rX_Next[3] := (rA[3,1] * rX_Hat[1]) +
          (rA[3,2] * rX_Hat[2]) +
          (rA[3,3] * rX_Hat[3]) +
          (rA[3,4] * rX_Hat[4]) +
          (rA[3,5] * rX_Hat[5]) +
          (rA[3,6] * rX_Hat[6]) +
          (rA[3,7] * rX_Hat[7]) +
          (rA[3,8] * rX_Hat[8]) +
          (rB[3,1] * rU_Applied[1]) +
          (rB[3,2] * rU_Applied[2]) +
          (rB[3,3] * rU_Applied[3]) +
          (rB[3,4] * rU_Applied[4]) +
          (rB[3,5] * rU_Applied[5]) +
          (rB[3,6] * rU_Applied[6]) +
          (rL_Gain[3,1] * rY_Innov[1]) +
          (rL_Gain[3,2] * rY_Innov[2]) +
          (rL_Gain[3,3] * rY_Innov[3]) +
          (rL_Gain[3,4] * rY_Innov[4]) +
          (rL_Gain[3,5] * rY_Innov[5]) +
          (rL_Gain[3,6] * rY_Innov[6]);
(* State x[4] propagation *)
rX_Next[4] := (rA[4,1] * rX_Hat[1]) +
          (rA[4,2] * rX_Hat[2]) +
          (rA[4,3] * rX_Hat[3]) +
          (rA[4,4] * rX_Hat[4]) +
          (rA[4,5] * rX_Hat[5]) +
          (rA[4,6] * rX_Hat[6]) +
          (rA[4,7] * rX_Hat[7]) +
          (rA[4,8] * rX_Hat[8]) +
          (rB[4,1] * rU_Applied[1]) +
          (rB[4,2] * rU_Applied[2]) +
          (rB[4,3] * rU_Applied[3]) +
          (rB[4,4] * rU_Applied[4]) +
          (rB[4,5] * rU_Applied[5]) +
          (rB[4,6] * rU_Applied[6]) +
          (rL_Gain[4,1] * rY_Innov[1]) +
          (rL_Gain[4,2] * rY_Innov[2]) +
          (rL_Gain[4,3] * rY_Innov[3]) +
          (rL_Gain[4,4] * rY_Innov[4]) +
          (rL_Gain[4,5] * rY_Innov[5]) +
          (rL_Gain[4,6] * rY_Innov[6]);
(* State x[5] propagation *)
rX_Next[5] := (rA[5,1] * rX_Hat[1]) +
          (rA[5,2] * rX_Hat[2]) +
          (rA[5,3] * rX_Hat[3]) +
          (rA[5,4] * rX_Hat[4]) +
          (rA[5,5] * rX_Hat[5]) +
          (rA[5,6] * rX_Hat[6]) +
          (rA[5,7] * rX_Hat[7]) +
          (rA[5,8] * rX_Hat[8]) +
          (rB[5,1] * rU_Applied[1]) +
          (rB[5,2] * rU_Applied[2]) +
          (rB[5,3] * rU_Applied[3]) +
          (rB[5,4] * rU_Applied[4]) +
          (rB[5,5] * rU_Applied[5]) +
          (rB[5,6] * rU_Applied[6]) +
          (rL_Gain[5,1] * rY_Innov[1]) +
          (rL_Gain[5,2] * rY_Innov[2]) +
          (rL_Gain[5,3] * rY_Innov[3]) +
          (rL_Gain[5,4] * rY_Innov[4]) +
          (rL_Gain[5,5] * rY_Innov[5]) +
          (rL_Gain[5,6] * rY_Innov[6]);
(* State x[6] propagation *)
rX_Next[6] := (rA[6,1] * rX_Hat[1]) +
          (rA[6,2] * rX_Hat[2]) +
          (rA[6,3] * rX_Hat[3]) +
          (rA[6,4] * rX_Hat[4]) +
          (rA[6,5] * rX_Hat[5]) +
          (rA[6,6] * rX_Hat[6]) +
          (rA[6,7] * rX_Hat[7]) +
          (rA[6,8] * rX_Hat[8]) +
          (rB[6,1] * rU_Applied[1]) +
          (rB[6,2] * rU_Applied[2]) +
          (rB[6,3] * rU_Applied[3]) +
          (rB[6,4] * rU_Applied[4]) +
          (rB[6,5] * rU_Applied[5]) +
          (rB[6,6] * rU_Applied[6]) +
          (rL_Gain[6,1] * rY_Innov[1]) +
          (rL_Gain[6,2] * rY_Innov[2]) +
          (rL_Gain[6,3] * rY_Innov[3]) +
          (rL_Gain[6,4] * rY_Innov[4]) +
          (rL_Gain[6,5] * rY_Innov[5]) +
          (rL_Gain[6,6] * rY_Innov[6]);
(* State x[7] propagation *)
rX_Next[7] := (rA[7,1] * rX_Hat[1]) +
          (rA[7,2] * rX_Hat[2]) +
          (rA[7,3] * rX_Hat[3]) +
          (rA[7,4] * rX_Hat[4]) +
          (rA[7,5] * rX_Hat[5]) +
          (rA[7,6] * rX_Hat[6]) +
          (rA[7,7] * rX_Hat[7]) +
          (rA[7,8] * rX_Hat[8]) +
          (rB[7,1] * rU_Applied[1]) +
          (rB[7,2] * rU_Applied[2]) +
          (rB[7,3] * rU_Applied[3]) +
          (rB[7,4] * rU_Applied[4]) +
          (rB[7,5] * rU_Applied[5]) +
          (rB[7,6] * rU_Applied[6]) +
          (rL_Gain[7,1] * rY_Innov[1]) +
          (rL_Gain[7,2] * rY_Innov[2]) +
          (rL_Gain[7,3] * rY_Innov[3]) +
          (rL_Gain[7,4] * rY_Innov[4]) +
          (rL_Gain[7,5] * rY_Innov[5]) +
          (rL_Gain[7,6] * rY_Innov[6]);
(* State x[8] propagation *)
rX_Next[8] := (rA[8,1] * rX_Hat[1]) +
          (rA[8,2] * rX_Hat[2]) +
          (rA[8,3] * rX_Hat[3]) +
          (rA[8,4] * rX_Hat[4]) +
          (rA[8,5] * rX_Hat[5]) +
          (rA[8,6] * rX_Hat[6]) +
          (rA[8,7] * rX_Hat[7]) +
          (rA[8,8] * rX_Hat[8]) +
          (rB[8,1] * rU_Applied[1]) +
          (rB[8,2] * rU_Applied[2]) +
          (rB[8,3] * rU_Applied[3]) +
          (rB[8,4] * rU_Applied[4]) +
          (rB[8,5] * rU_Applied[5]) +
          (rB[8,6] * rU_Applied[6]) +
          (rL_Gain[8,1] * rY_Innov[1]) +
          (rL_Gain[8,2] * rY_Innov[2]) +
          (rL_Gain[8,3] * rY_Innov[3]) +
          (rL_Gain[8,4] * rY_Innov[4]) +
          (rL_Gain[8,5] * rY_Innov[5]) +
          (rL_Gain[8,6] * rY_Innov[6]);

(* --- Step 2.3: Physical State Clamping & Update x_hat[k] := x_next[k] --- *)
IF rX_Next[1] < 0.0 THEN
    rX_Hat[1] := 0.0; (* Clamp state x[1] min [deg C] *)
ELSIF rX_Next[1] > 155.0 THEN
    rX_Hat[1] := 155.0; (* Clamp state x[1] max [deg C] *)
ELSE
    rX_Hat[1] := rX_Next[1];
END_IF;
IF rX_Next[2] < 0.0 THEN
    rX_Hat[2] := 0.0; (* Clamp state x[2] min [deg C] *)
ELSIF rX_Next[2] > 165.0 THEN
    rX_Hat[2] := 165.0; (* Clamp state x[2] max [deg C] *)
ELSE
    rX_Hat[2] := rX_Next[2];
END_IF;
IF rX_Next[3] < 0.0 THEN
    rX_Hat[3] := 0.0; (* Clamp state x[3] min [deg C] *)
ELSIF rX_Next[3] > 165.0 THEN
    rX_Hat[3] := 165.0; (* Clamp state x[3] max [deg C] *)
ELSE
    rX_Hat[3] := rX_Next[3];
END_IF;
IF rX_Next[4] < 0.0 THEN
    rX_Hat[4] := 0.0; (* Clamp state x[4] min [deg C] *)
ELSIF rX_Next[4] > 125.0 THEN
    rX_Hat[4] := 125.0; (* Clamp state x[4] max [deg C] *)
ELSE
    rX_Hat[4] := rX_Next[4];
END_IF;
IF rX_Next[5] < 0.0 THEN
    rX_Hat[5] := 0.0; (* Clamp state x[5] min [%] *)
ELSIF rX_Next[5] > 100.0 THEN
    rX_Hat[5] := 100.0; (* Clamp state x[5] max [%] *)
ELSE
    rX_Hat[5] := rX_Next[5];
END_IF;
IF rX_Next[6] < 0.0 THEN
    rX_Hat[6] := 0.0; (* Clamp state x[6] min [bar] *)
ELSIF rX_Next[6] > 10.0 THEN
    rX_Hat[6] := 10.0; (* Clamp state x[6] max [bar] *)
ELSE
    rX_Hat[6] := rX_Next[6];
END_IF;
IF rX_Next[7] < 0.0 THEN
    rX_Hat[7] := 0.0; (* Clamp state x[7] min [bar] *)
ELSIF rX_Next[7] > 320.0 THEN
    rX_Hat[7] := 320.0; (* Clamp state x[7] max [bar] *)
ELSE
    rX_Hat[7] := rX_Next[7];
END_IF;
IF rX_Next[8] < 0.0 THEN
    rX_Hat[8] := 0.0; (* Clamp state x[8] min [m2-K/W x1e4] *)
ELSIF rX_Next[8] > 25.0 THEN
    rX_Hat[8] := 25.0; (* Clamp state x[8] max [m2-K/W x1e4] *)
ELSE
    rX_Hat[8] := rX_Next[8];
END_IF;

(* --- Step 2.4: First-Principles Dairy UHT Thermo-Fluid & Lethality Physics --- *)
(* 1. Holding Tube Residence Time [s] & Turbulent Pipe Velocity [m/s] *)
IF rPV_ProdFlow_Voted_Lh > 100.0 THEN
    (* V_hold = 16.67 L => tau = V_hold / (Q / 3600) *)
    rPV_ResidenceTime_s := (rHoldTubeVolume_L * 3600.0) / rPV_ProdFlow_Voted_Lh;
    (* Cross-sectional area of 50.8 mm sanitary pipe = 0.0020268 m2 *)
    rCalcPipeVelocity_ms := (rPV_ProdFlow_Voted_Lh / 3600000.0) / 0.0020268;
    (* Reynolds number: rho * v * D / mu (milk viscosity at 142 C ~ 0.00028 Pa-s) *)
    rCalcReynolds_Num := (rSP_RawMilkDensity_kgm3 * rCalcPipeVelocity_ms * rHoldTubeDiameter_m) / 0.00028;
ELSE
    rPV_ResidenceTime_s := 999.0;
    rCalcPipeVelocity_ms := 0.0;
    rCalcReynolds_Num := 0.0;
END_IF;

(* 2. Antoine Vapor Saturation Pressure at Holding Tube Temperature [bar abs -> gauge] *)
(* P_sat_mmHg = 10^(8.07131 - 1730.63 / (233.426 + T_C)); 1 bar = 750.062 mmHg *)
IF rPV_HoldTemp_Voted_C > 50.0 THEN
    rTmpVal := 8.07131 - (1730.63 / (233.426 + rPV_HoldTemp_Voted_C));
    rSatPressAtHoldTemp_bar := (EXPT(10.0, rTmpVal) / 750.062) - 1.01325;
    IF rSatPressAtHoldTemp_bar < 0.0 THEN rSatPressAtHoldTemp_bar := 0.0; END_IF;
ELSE
    rSatPressAtHoldTemp_bar := 0.0;
END_IF;

(* 3. Microbiological Lethality F0 [min], Spore Index B* [-] & Chemical Index C* [-] *)
IF (rPV_HoldTemp_Voted_C >= 100.0) AND (rPV_ResidenceTime_s < 120.0) THEN
    rLethalRate_L := EXPT(10.0, (rPV_HoldTemp_Voted_C - 121.1) / rSpore_Z_C);
    rPV_Lethality_F0_min := rLethalRate_L * (rPV_ResidenceTime_s / 60.0);
    (* B* = 1.0 corresponds to 9-log reduction of G. stearothermophilus (F0 = 13.5 min) *)
    rPV_BStar_Index := rPV_Lethality_F0_min / 13.50;
    (* C* = 1.0 corresponds to 3% thiamine destruction benchmark (C0_ref = 35.0 min @ 121.1 C, z=31.4 C) *)
    rPV_CStar_ChemIndex := (EXPT(10.0, (rPV_HoldTemp_Voted_C - 121.1) / rChem_Z_C) * (rPV_ResidenceTime_s / 60.0)) / 35.0;
ELSE
    rLethalRate_L := 0.0;
    rPV_Lethality_F0_min := 0.0;
    rPV_BStar_Index := 0.0;
    rPV_CStar_ChemIndex := 0.0;
END_IF;

(* 4. Direct Steam Infusion Mass Balance & Flash Vacuum Total Solids Compensation [%] *)
(* M_milk [kg/h] = Q_Lh * rho / 1000 *)
rTmpSum := (rPV_ProdFlow_Voted_Lh * rSP_RawMilkDensity_kgm3) / 1000.0;
IF (rTmpSum > 100.0) AND (rPV_HoldTemp_Voted_C > rPV_PreheatTemp_Voted_C) THEN
    rCalcSteamCond_kgh := (rTmpSum * rMilkCp_kJkgK * (rPV_HoldTemp_Voted_C - rPV_PreheatTemp_Voted_C)) / rSteamLatentHeat_kJkg;
ELSE
    rCalcSteamCond_kgh := 0.0;
END_IF;
IF (rTmpSum > 100.0) AND (rPV_HoldTemp_Voted_C > rAI_FlashTemp_C) THEN
    (* Flash enthalpy vaporization latent heat at 80 kPa vac (~2318 kJ/kg) *)
    rCalcFlashEvap_kgh := ((rTmpSum + rAI_CulinarySteamFlow_kgh) * rMilkCp_kJkgK * (rPV_HoldTemp_Voted_C - rAI_FlashTemp_C)) / 2318.0;
ELSE
    rCalcFlashEvap_kgh := 0.0;
END_IF;
IF rTmpSum > 100.0 THEN
    (* Total solids dilution/concentration ratio: TS_out = TS_in * M_in / (M_in + M_steam - M_flash) *)
    rTmpVal := rTmpSum + rAI_CulinarySteamFlow_kgh - rAI_CondensateFlow_kgh;
    IF rTmpVal > 100.0 THEN
        rPV_TotalSolidsOut_pct := rSP_RawMilkTotalSolids_pct * (rTmpSum / rTmpVal);
    ELSE
        rPV_TotalSolidsOut_pct := rSP_RawMilkTotalSolids_pct;
    END_IF;
    rPV_SpecificSteam_kgL := rAI_CulinarySteamFlow_kgh / rPV_ProdFlow_Voted_Lh;
ELSE
    rPV_TotalSolidsOut_pct := rSP_RawMilkTotalSolids_pct;
    rPV_SpecificSteam_kgL := 0.0;
END_IF;

(* 5. Tubular Pre-Heater Fouling Resistance & Fouling Index [%] *)
rTmpVal := 1.0 / rCleanHxU_Wm2K + (rX_Hat[8] * 0.0001) + (rAI_PreheatDeltaP_bar - 0.85) * 0.00012;
IF rTmpVal > 0.0001 THEN
    rCurrentHxU_Wm2K := 1.0 / rTmpVal;
ELSE
    rCurrentHxU_Wm2K := rCleanHxU_Wm2K;
END_IF;
rPV_FoulingIndex_pct := ((rCleanHxU_Wm2K - rCurrentHxU_Wm2K) / rCleanHxU_Wm2K) * 100.0;
IF rPV_FoulingIndex_pct < 0.0 THEN rPV_FoulingIndex_pct := 0.0; END_IF;
IF rPV_FoulingIndex_pct > 100.0 THEN rPV_FoulingIndex_pct := 100.0; END_IF;

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8 UNROLLED PGD & SLEW LIMITS)  *)
(* Solves constrained quadratic trajectory optimization over horizon N = 8:     *)
(*   min J = sum_{k=0..7} (||x[k]-xref||_Q^2 + ||u[k]-uref||_R^2 + ||du||_Rd^2)*)
(*         + ||x[8]-xref||_P^2                                                  *)
(* Employs 3 unrolled Projected Gradient Descent (PGD) sweeps with exact        *)
(* forward trajectory rollout, backward co-state adjoint propagation, box       *)
(* projection [u_min, u_max], and actuator slew-rate clamping [%/scan].         *)
(* ============================================================================ *)

(* Update Dynamic Steady-State Reference Targets x_ref[1..8] from Operator SPs *)
IF iProcessMode = 1 THEN (* PRODUCTION MODE *)
    rX_Ref[1] := rSP_PreheatTemp_C;
    rX_Ref[2] := rSP_InfusionTemp_C + 0.20;
    rX_Ref[3] := rSP_InfusionTemp_C;
    (* Flash outlet target temp tracks vacuum saturation + superheat delta *)
    rX_Ref[4] := 76.50 - ((rSP_FlashVacuum_kPa - 80.0) * 0.45);
    rX_Ref[5] := 45.0;
    rX_Ref[6] := rSP_HoldingPressure_bar;
    rX_Ref[7] := rSP_HomogStage1_bar + rSP_HomogStage2_bar;
    rX_Ref[8] := 0.0;
ELSIF iProcessMode = 2 THEN (* SIP STEAM STERILIZATION MODE *)
    rX_Ref[1] := 95.0;
    rX_Ref[2] := rSP_SIP_Temp_C + 2.0;
    rX_Ref[3] := rSP_SIP_Temp_C + 1.5;
    rX_Ref[4] := 105.0;
    rX_Ref[5] := 20.0;
    rX_Ref[6] := 3.20;
    rX_Ref[7] := 10.0;
    rX_Ref[8] := 0.0;
ELSIF iProcessMode = 3 THEN (* CIP CAUSTIC/ACID WASH MODE *)
    IF (iCIP_Step >= 20) AND (iCIP_Step < 30) THEN
        rX_Ref[1] := rSP_CIP_CausticTemp_C;
        rX_Ref[2] := rSP_CIP_CausticTemp_C;
        rX_Ref[3] := rSP_CIP_CausticTemp_C;
    ELSIF (iCIP_Step >= 40) AND (iCIP_Step < 50) THEN
        rX_Ref[1] := rSP_CIP_AcidTemp_C;
        rX_Ref[2] := rSP_CIP_AcidTemp_C;
        rX_Ref[3] := rSP_CIP_AcidTemp_C;
    ELSE
        rX_Ref[1] := 25.0; rX_Ref[2] := 25.0; rX_Ref[3] := 25.0;
    END_IF;
    rX_Ref[4] := 45.0; rX_Ref[5] := 35.0; rX_Ref[6] := 2.80; rX_Ref[7] := 20.0; rX_Ref[8] := 0.0;
ELSE (* STERILE WATER / STANDBY *)
    rX_Ref[1] := 80.0; rX_Ref[2] := 136.0; rX_Ref[3] := 135.5; rX_Ref[4] := 75.0;
    rX_Ref[5] := 45.0; rX_Ref[6] := 3.80;  rX_Ref[7] := 50.0;  rX_Ref[8] := 0.0;
END_IF;

(* Warm-Start Shift Horizon Control Sequence u[0..6] <- u[1..7] *)
IF (iPackML_State = 5) OR (iPackML_State = 2) OR (iPackML_State = 4) THEN
    FOR iRow := 0 TO 6 DO
        FOR iCol := 1 TO 6 DO
            rMPC_U_Seq[iRow, iCol] := rMPC_U_Seq[iRow + 1, iCol];
        END_FOR;
    END_FOR;
    FOR iCol := 1 TO 6 DO
        rMPC_U_Seq[7, iCol] := rMPC_U_Seq[6, iCol];
    END_FOR;
ELSE
    (* Bumpless tracking of manual or safe-state outputs when MPC inactive *)
    FOR iRow := 0 TO 7 DO
        rMPC_U_Seq[iRow, 1] := rAO_CV102_PreheatSteam_pct;
        rMPC_U_Seq[iRow, 2] := rAO_CV201_DSI_Steam_pct;
        rMPC_U_Seq[iRow, 3] := rAO_PV202_HoldBackPress_pct;
        rMPC_U_Seq[iRow, 4] := rAO_P201_DSI_Extract_pct;
        rMPC_U_Seq[iRow, 5] := rAO_CV301_FlashCond_pct;
        rMPC_U_Seq[iRow, 6] := rAO_HM401_Stage1Act_pct;
    END_FOR;
END_IF;

(* Initialize Horizon Root State x_pred[0, 1..8] := x_hat[1..8] *)
rMPC_X_Pred[0, 1] := rX_Hat[1];
rMPC_X_Pred[0, 2] := rX_Hat[2];
rMPC_X_Pred[0, 3] := rX_Hat[3];
rMPC_X_Pred[0, 4] := rX_Hat[4];
rMPC_X_Pred[0, 5] := rX_Hat[5];
rMPC_X_Pred[0, 6] := rX_Hat[6];
rMPC_X_Pred[0, 7] := rX_Hat[7];
rMPC_X_Pred[0, 8] := rX_Hat[8];

(* Execute 3 Unrolled PGD Optimization Sweeps Only in Active Closed-Loop States *)
IF ((iPackML_State = 5) OR (iPackML_State = 2) OR (iPackML_State = 4)) AND NOT bManualOverrideMPC AND NOT bSafetyTripActive THEN
    (* ==================================================================== *)
    (* MPC PGD SWEEP 1 OF 3: FORWARD ROLLOUT, ADJOINT BACKPROP & UPDATE   *)
    (* ==================================================================== *)
    (* 1. Unrolled Forward Dynamics x[k+1] = A*x[k] + B*u[k], k = 0..7 *)
    (* --- Horizon Step k = 0 -> 1 --- *)
    rMPC_X_Pred[1,1] := (rA[1,1] * rMPC_X_Pred[0,1]) + (rA[1,2] * rMPC_X_Pred[0,2]) + (rA[1,3] * rMPC_X_Pred[0,3]) + (rA[1,4] * rMPC_X_Pred[0,4]) + (rA[1,5] * rMPC_X_Pred[0,5]) + (rA[1,6] * rMPC_X_Pred[0,6]) + (rA[1,7] * rMPC_X_Pred[0,7]) + (rA[1,8] * rMPC_X_Pred[0,8]) + (rB[1,1] * rMPC_U_Seq[0,1]) + (rB[1,2] * rMPC_U_Seq[0,2]) + (rB[1,3] * rMPC_U_Seq[0,3]) + (rB[1,4] * rMPC_U_Seq[0,4]) + (rB[1,5] * rMPC_U_Seq[0,5]) + (rB[1,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,2] := (rA[2,1] * rMPC_X_Pred[0,1]) + (rA[2,2] * rMPC_X_Pred[0,2]) + (rA[2,3] * rMPC_X_Pred[0,3]) + (rA[2,4] * rMPC_X_Pred[0,4]) + (rA[2,5] * rMPC_X_Pred[0,5]) + (rA[2,6] * rMPC_X_Pred[0,6]) + (rA[2,7] * rMPC_X_Pred[0,7]) + (rA[2,8] * rMPC_X_Pred[0,8]) + (rB[2,1] * rMPC_U_Seq[0,1]) + (rB[2,2] * rMPC_U_Seq[0,2]) + (rB[2,3] * rMPC_U_Seq[0,3]) + (rB[2,4] * rMPC_U_Seq[0,4]) + (rB[2,5] * rMPC_U_Seq[0,5]) + (rB[2,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,3] := (rA[3,1] * rMPC_X_Pred[0,1]) + (rA[3,2] * rMPC_X_Pred[0,2]) + (rA[3,3] * rMPC_X_Pred[0,3]) + (rA[3,4] * rMPC_X_Pred[0,4]) + (rA[3,5] * rMPC_X_Pred[0,5]) + (rA[3,6] * rMPC_X_Pred[0,6]) + (rA[3,7] * rMPC_X_Pred[0,7]) + (rA[3,8] * rMPC_X_Pred[0,8]) + (rB[3,1] * rMPC_U_Seq[0,1]) + (rB[3,2] * rMPC_U_Seq[0,2]) + (rB[3,3] * rMPC_U_Seq[0,3]) + (rB[3,4] * rMPC_U_Seq[0,4]) + (rB[3,5] * rMPC_U_Seq[0,5]) + (rB[3,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,4] := (rA[4,1] * rMPC_X_Pred[0,1]) + (rA[4,2] * rMPC_X_Pred[0,2]) + (rA[4,3] * rMPC_X_Pred[0,3]) + (rA[4,4] * rMPC_X_Pred[0,4]) + (rA[4,5] * rMPC_X_Pred[0,5]) + (rA[4,6] * rMPC_X_Pred[0,6]) + (rA[4,7] * rMPC_X_Pred[0,7]) + (rA[4,8] * rMPC_X_Pred[0,8]) + (rB[4,1] * rMPC_U_Seq[0,1]) + (rB[4,2] * rMPC_U_Seq[0,2]) + (rB[4,3] * rMPC_U_Seq[0,3]) + (rB[4,4] * rMPC_U_Seq[0,4]) + (rB[4,5] * rMPC_U_Seq[0,5]) + (rB[4,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,5] := (rA[5,1] * rMPC_X_Pred[0,1]) + (rA[5,2] * rMPC_X_Pred[0,2]) + (rA[5,3] * rMPC_X_Pred[0,3]) + (rA[5,4] * rMPC_X_Pred[0,4]) + (rA[5,5] * rMPC_X_Pred[0,5]) + (rA[5,6] * rMPC_X_Pred[0,6]) + (rA[5,7] * rMPC_X_Pred[0,7]) + (rA[5,8] * rMPC_X_Pred[0,8]) + (rB[5,1] * rMPC_U_Seq[0,1]) + (rB[5,2] * rMPC_U_Seq[0,2]) + (rB[5,3] * rMPC_U_Seq[0,3]) + (rB[5,4] * rMPC_U_Seq[0,4]) + (rB[5,5] * rMPC_U_Seq[0,5]) + (rB[5,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,6] := (rA[6,1] * rMPC_X_Pred[0,1]) + (rA[6,2] * rMPC_X_Pred[0,2]) + (rA[6,3] * rMPC_X_Pred[0,3]) + (rA[6,4] * rMPC_X_Pred[0,4]) + (rA[6,5] * rMPC_X_Pred[0,5]) + (rA[6,6] * rMPC_X_Pred[0,6]) + (rA[6,7] * rMPC_X_Pred[0,7]) + (rA[6,8] * rMPC_X_Pred[0,8]) + (rB[6,1] * rMPC_U_Seq[0,1]) + (rB[6,2] * rMPC_U_Seq[0,2]) + (rB[6,3] * rMPC_U_Seq[0,3]) + (rB[6,4] * rMPC_U_Seq[0,4]) + (rB[6,5] * rMPC_U_Seq[0,5]) + (rB[6,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,7] := (rA[7,1] * rMPC_X_Pred[0,1]) + (rA[7,2] * rMPC_X_Pred[0,2]) + (rA[7,3] * rMPC_X_Pred[0,3]) + (rA[7,4] * rMPC_X_Pred[0,4]) + (rA[7,5] * rMPC_X_Pred[0,5]) + (rA[7,6] * rMPC_X_Pred[0,6]) + (rA[7,7] * rMPC_X_Pred[0,7]) + (rA[7,8] * rMPC_X_Pred[0,8]) + (rB[7,1] * rMPC_U_Seq[0,1]) + (rB[7,2] * rMPC_U_Seq[0,2]) + (rB[7,3] * rMPC_U_Seq[0,3]) + (rB[7,4] * rMPC_U_Seq[0,4]) + (rB[7,5] * rMPC_U_Seq[0,5]) + (rB[7,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,8] := (rA[8,1] * rMPC_X_Pred[0,1]) + (rA[8,2] * rMPC_X_Pred[0,2]) + (rA[8,3] * rMPC_X_Pred[0,3]) + (rA[8,4] * rMPC_X_Pred[0,4]) + (rA[8,5] * rMPC_X_Pred[0,5]) + (rA[8,6] * rMPC_X_Pred[0,6]) + (rA[8,7] * rMPC_X_Pred[0,7]) + (rA[8,8] * rMPC_X_Pred[0,8]) + (rB[8,1] * rMPC_U_Seq[0,1]) + (rB[8,2] * rMPC_U_Seq[0,2]) + (rB[8,3] * rMPC_U_Seq[0,3]) + (rB[8,4] * rMPC_U_Seq[0,4]) + (rB[8,5] * rMPC_U_Seq[0,5]) + (rB[8,6] * rMPC_U_Seq[0,6]);
    rMPC_StageCost[0] := (rMPC_Q[1] * (rMPC_X_Pred[0,1] - rX_Ref[1]) * (rMPC_X_Pred[0,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[0,2] - rX_Ref[2]) * (rMPC_X_Pred[0,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[0,3] - rX_Ref[3]) * (rMPC_X_Pred[0,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[0,4] - rX_Ref[4]) * (rMPC_X_Pred[0,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[0,5] - rX_Ref[5]) * (rMPC_X_Pred[0,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[0,6] - rX_Ref[6]) * (rMPC_X_Pred[0,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[0,7] - rX_Ref[7]) * (rMPC_X_Pred[0,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[0,8] - rX_Ref[8]) * (rMPC_X_Pred[0,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[0,1] - rU_Ref[1]) * (rMPC_U_Seq[0,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[0,2] - rU_Ref[2]) * (rMPC_U_Seq[0,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[0,3] - rU_Ref[3]) * (rMPC_U_Seq[0,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[0,4] - rU_Ref[4]) * (rMPC_U_Seq[0,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[0,5] - rU_Ref[5]) * (rMPC_U_Seq[0,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[0,6] - rU_Ref[6]) * (rMPC_U_Seq[0,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[0,1] - rU_Applied[1]) * (rMPC_U_Seq[0,1] - rU_Applied[1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[0,2] - rU_Applied[2]) * (rMPC_U_Seq[0,2] - rU_Applied[2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[0,3] - rU_Applied[3]) * (rMPC_U_Seq[0,3] - rU_Applied[3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[0,4] - rU_Applied[4]) * (rMPC_U_Seq[0,4] - rU_Applied[4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[0,5] - rU_Applied[5]) * (rMPC_U_Seq[0,5] - rU_Applied[5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[0,6] - rU_Applied[6]) * (rMPC_U_Seq[0,6] - rU_Applied[6]));
    (* --- Horizon Step k = 1 -> 2 --- *)
    rMPC_X_Pred[2,1] := (rA[1,1] * rMPC_X_Pred[1,1]) + (rA[1,2] * rMPC_X_Pred[1,2]) + (rA[1,3] * rMPC_X_Pred[1,3]) + (rA[1,4] * rMPC_X_Pred[1,4]) + (rA[1,5] * rMPC_X_Pred[1,5]) + (rA[1,6] * rMPC_X_Pred[1,6]) + (rA[1,7] * rMPC_X_Pred[1,7]) + (rA[1,8] * rMPC_X_Pred[1,8]) + (rB[1,1] * rMPC_U_Seq[1,1]) + (rB[1,2] * rMPC_U_Seq[1,2]) + (rB[1,3] * rMPC_U_Seq[1,3]) + (rB[1,4] * rMPC_U_Seq[1,4]) + (rB[1,5] * rMPC_U_Seq[1,5]) + (rB[1,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,2] := (rA[2,1] * rMPC_X_Pred[1,1]) + (rA[2,2] * rMPC_X_Pred[1,2]) + (rA[2,3] * rMPC_X_Pred[1,3]) + (rA[2,4] * rMPC_X_Pred[1,4]) + (rA[2,5] * rMPC_X_Pred[1,5]) + (rA[2,6] * rMPC_X_Pred[1,6]) + (rA[2,7] * rMPC_X_Pred[1,7]) + (rA[2,8] * rMPC_X_Pred[1,8]) + (rB[2,1] * rMPC_U_Seq[1,1]) + (rB[2,2] * rMPC_U_Seq[1,2]) + (rB[2,3] * rMPC_U_Seq[1,3]) + (rB[2,4] * rMPC_U_Seq[1,4]) + (rB[2,5] * rMPC_U_Seq[1,5]) + (rB[2,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,3] := (rA[3,1] * rMPC_X_Pred[1,1]) + (rA[3,2] * rMPC_X_Pred[1,2]) + (rA[3,3] * rMPC_X_Pred[1,3]) + (rA[3,4] * rMPC_X_Pred[1,4]) + (rA[3,5] * rMPC_X_Pred[1,5]) + (rA[3,6] * rMPC_X_Pred[1,6]) + (rA[3,7] * rMPC_X_Pred[1,7]) + (rA[3,8] * rMPC_X_Pred[1,8]) + (rB[3,1] * rMPC_U_Seq[1,1]) + (rB[3,2] * rMPC_U_Seq[1,2]) + (rB[3,3] * rMPC_U_Seq[1,3]) + (rB[3,4] * rMPC_U_Seq[1,4]) + (rB[3,5] * rMPC_U_Seq[1,5]) + (rB[3,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,4] := (rA[4,1] * rMPC_X_Pred[1,1]) + (rA[4,2] * rMPC_X_Pred[1,2]) + (rA[4,3] * rMPC_X_Pred[1,3]) + (rA[4,4] * rMPC_X_Pred[1,4]) + (rA[4,5] * rMPC_X_Pred[1,5]) + (rA[4,6] * rMPC_X_Pred[1,6]) + (rA[4,7] * rMPC_X_Pred[1,7]) + (rA[4,8] * rMPC_X_Pred[1,8]) + (rB[4,1] * rMPC_U_Seq[1,1]) + (rB[4,2] * rMPC_U_Seq[1,2]) + (rB[4,3] * rMPC_U_Seq[1,3]) + (rB[4,4] * rMPC_U_Seq[1,4]) + (rB[4,5] * rMPC_U_Seq[1,5]) + (rB[4,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,5] := (rA[5,1] * rMPC_X_Pred[1,1]) + (rA[5,2] * rMPC_X_Pred[1,2]) + (rA[5,3] * rMPC_X_Pred[1,3]) + (rA[5,4] * rMPC_X_Pred[1,4]) + (rA[5,5] * rMPC_X_Pred[1,5]) + (rA[5,6] * rMPC_X_Pred[1,6]) + (rA[5,7] * rMPC_X_Pred[1,7]) + (rA[5,8] * rMPC_X_Pred[1,8]) + (rB[5,1] * rMPC_U_Seq[1,1]) + (rB[5,2] * rMPC_U_Seq[1,2]) + (rB[5,3] * rMPC_U_Seq[1,3]) + (rB[5,4] * rMPC_U_Seq[1,4]) + (rB[5,5] * rMPC_U_Seq[1,5]) + (rB[5,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,6] := (rA[6,1] * rMPC_X_Pred[1,1]) + (rA[6,2] * rMPC_X_Pred[1,2]) + (rA[6,3] * rMPC_X_Pred[1,3]) + (rA[6,4] * rMPC_X_Pred[1,4]) + (rA[6,5] * rMPC_X_Pred[1,5]) + (rA[6,6] * rMPC_X_Pred[1,6]) + (rA[6,7] * rMPC_X_Pred[1,7]) + (rA[6,8] * rMPC_X_Pred[1,8]) + (rB[6,1] * rMPC_U_Seq[1,1]) + (rB[6,2] * rMPC_U_Seq[1,2]) + (rB[6,3] * rMPC_U_Seq[1,3]) + (rB[6,4] * rMPC_U_Seq[1,4]) + (rB[6,5] * rMPC_U_Seq[1,5]) + (rB[6,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,7] := (rA[7,1] * rMPC_X_Pred[1,1]) + (rA[7,2] * rMPC_X_Pred[1,2]) + (rA[7,3] * rMPC_X_Pred[1,3]) + (rA[7,4] * rMPC_X_Pred[1,4]) + (rA[7,5] * rMPC_X_Pred[1,5]) + (rA[7,6] * rMPC_X_Pred[1,6]) + (rA[7,7] * rMPC_X_Pred[1,7]) + (rA[7,8] * rMPC_X_Pred[1,8]) + (rB[7,1] * rMPC_U_Seq[1,1]) + (rB[7,2] * rMPC_U_Seq[1,2]) + (rB[7,3] * rMPC_U_Seq[1,3]) + (rB[7,4] * rMPC_U_Seq[1,4]) + (rB[7,5] * rMPC_U_Seq[1,5]) + (rB[7,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,8] := (rA[8,1] * rMPC_X_Pred[1,1]) + (rA[8,2] * rMPC_X_Pred[1,2]) + (rA[8,3] * rMPC_X_Pred[1,3]) + (rA[8,4] * rMPC_X_Pred[1,4]) + (rA[8,5] * rMPC_X_Pred[1,5]) + (rA[8,6] * rMPC_X_Pred[1,6]) + (rA[8,7] * rMPC_X_Pred[1,7]) + (rA[8,8] * rMPC_X_Pred[1,8]) + (rB[8,1] * rMPC_U_Seq[1,1]) + (rB[8,2] * rMPC_U_Seq[1,2]) + (rB[8,3] * rMPC_U_Seq[1,3]) + (rB[8,4] * rMPC_U_Seq[1,4]) + (rB[8,5] * rMPC_U_Seq[1,5]) + (rB[8,6] * rMPC_U_Seq[1,6]);
    rMPC_StageCost[1] := (rMPC_Q[1] * (rMPC_X_Pred[1,1] - rX_Ref[1]) * (rMPC_X_Pred[1,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[1,2] - rX_Ref[2]) * (rMPC_X_Pred[1,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[1,3] - rX_Ref[3]) * (rMPC_X_Pred[1,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[1,4] - rX_Ref[4]) * (rMPC_X_Pred[1,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[1,5] - rX_Ref[5]) * (rMPC_X_Pred[1,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[1,6] - rX_Ref[6]) * (rMPC_X_Pred[1,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[1,7] - rX_Ref[7]) * (rMPC_X_Pred[1,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[1,8] - rX_Ref[8]) * (rMPC_X_Pred[1,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[1,1] - rU_Ref[1]) * (rMPC_U_Seq[1,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[1,2] - rU_Ref[2]) * (rMPC_U_Seq[1,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[1,3] - rU_Ref[3]) * (rMPC_U_Seq[1,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[1,4] - rU_Ref[4]) * (rMPC_U_Seq[1,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[1,5] - rU_Ref[5]) * (rMPC_U_Seq[1,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[1,6] - rU_Ref[6]) * (rMPC_U_Seq[1,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[1,1] - rMPC_U_Seq[0,1]) * (rMPC_U_Seq[1,1] - rMPC_U_Seq[0,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[1,2] - rMPC_U_Seq[0,2]) * (rMPC_U_Seq[1,2] - rMPC_U_Seq[0,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[1,3] - rMPC_U_Seq[0,3]) * (rMPC_U_Seq[1,3] - rMPC_U_Seq[0,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[1,4] - rMPC_U_Seq[0,4]) * (rMPC_U_Seq[1,4] - rMPC_U_Seq[0,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[1,5] - rMPC_U_Seq[0,5]) * (rMPC_U_Seq[1,5] - rMPC_U_Seq[0,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[1,6] - rMPC_U_Seq[0,6]) * (rMPC_U_Seq[1,6] - rMPC_U_Seq[0,6]));
    (* --- Horizon Step k = 2 -> 3 --- *)
    rMPC_X_Pred[3,1] := (rA[1,1] * rMPC_X_Pred[2,1]) + (rA[1,2] * rMPC_X_Pred[2,2]) + (rA[1,3] * rMPC_X_Pred[2,3]) + (rA[1,4] * rMPC_X_Pred[2,4]) + (rA[1,5] * rMPC_X_Pred[2,5]) + (rA[1,6] * rMPC_X_Pred[2,6]) + (rA[1,7] * rMPC_X_Pred[2,7]) + (rA[1,8] * rMPC_X_Pred[2,8]) + (rB[1,1] * rMPC_U_Seq[2,1]) + (rB[1,2] * rMPC_U_Seq[2,2]) + (rB[1,3] * rMPC_U_Seq[2,3]) + (rB[1,4] * rMPC_U_Seq[2,4]) + (rB[1,5] * rMPC_U_Seq[2,5]) + (rB[1,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,2] := (rA[2,1] * rMPC_X_Pred[2,1]) + (rA[2,2] * rMPC_X_Pred[2,2]) + (rA[2,3] * rMPC_X_Pred[2,3]) + (rA[2,4] * rMPC_X_Pred[2,4]) + (rA[2,5] * rMPC_X_Pred[2,5]) + (rA[2,6] * rMPC_X_Pred[2,6]) + (rA[2,7] * rMPC_X_Pred[2,7]) + (rA[2,8] * rMPC_X_Pred[2,8]) + (rB[2,1] * rMPC_U_Seq[2,1]) + (rB[2,2] * rMPC_U_Seq[2,2]) + (rB[2,3] * rMPC_U_Seq[2,3]) + (rB[2,4] * rMPC_U_Seq[2,4]) + (rB[2,5] * rMPC_U_Seq[2,5]) + (rB[2,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,3] := (rA[3,1] * rMPC_X_Pred[2,1]) + (rA[3,2] * rMPC_X_Pred[2,2]) + (rA[3,3] * rMPC_X_Pred[2,3]) + (rA[3,4] * rMPC_X_Pred[2,4]) + (rA[3,5] * rMPC_X_Pred[2,5]) + (rA[3,6] * rMPC_X_Pred[2,6]) + (rA[3,7] * rMPC_X_Pred[2,7]) + (rA[3,8] * rMPC_X_Pred[2,8]) + (rB[3,1] * rMPC_U_Seq[2,1]) + (rB[3,2] * rMPC_U_Seq[2,2]) + (rB[3,3] * rMPC_U_Seq[2,3]) + (rB[3,4] * rMPC_U_Seq[2,4]) + (rB[3,5] * rMPC_U_Seq[2,5]) + (rB[3,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,4] := (rA[4,1] * rMPC_X_Pred[2,1]) + (rA[4,2] * rMPC_X_Pred[2,2]) + (rA[4,3] * rMPC_X_Pred[2,3]) + (rA[4,4] * rMPC_X_Pred[2,4]) + (rA[4,5] * rMPC_X_Pred[2,5]) + (rA[4,6] * rMPC_X_Pred[2,6]) + (rA[4,7] * rMPC_X_Pred[2,7]) + (rA[4,8] * rMPC_X_Pred[2,8]) + (rB[4,1] * rMPC_U_Seq[2,1]) + (rB[4,2] * rMPC_U_Seq[2,2]) + (rB[4,3] * rMPC_U_Seq[2,3]) + (rB[4,4] * rMPC_U_Seq[2,4]) + (rB[4,5] * rMPC_U_Seq[2,5]) + (rB[4,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,5] := (rA[5,1] * rMPC_X_Pred[2,1]) + (rA[5,2] * rMPC_X_Pred[2,2]) + (rA[5,3] * rMPC_X_Pred[2,3]) + (rA[5,4] * rMPC_X_Pred[2,4]) + (rA[5,5] * rMPC_X_Pred[2,5]) + (rA[5,6] * rMPC_X_Pred[2,6]) + (rA[5,7] * rMPC_X_Pred[2,7]) + (rA[5,8] * rMPC_X_Pred[2,8]) + (rB[5,1] * rMPC_U_Seq[2,1]) + (rB[5,2] * rMPC_U_Seq[2,2]) + (rB[5,3] * rMPC_U_Seq[2,3]) + (rB[5,4] * rMPC_U_Seq[2,4]) + (rB[5,5] * rMPC_U_Seq[2,5]) + (rB[5,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,6] := (rA[6,1] * rMPC_X_Pred[2,1]) + (rA[6,2] * rMPC_X_Pred[2,2]) + (rA[6,3] * rMPC_X_Pred[2,3]) + (rA[6,4] * rMPC_X_Pred[2,4]) + (rA[6,5] * rMPC_X_Pred[2,5]) + (rA[6,6] * rMPC_X_Pred[2,6]) + (rA[6,7] * rMPC_X_Pred[2,7]) + (rA[6,8] * rMPC_X_Pred[2,8]) + (rB[6,1] * rMPC_U_Seq[2,1]) + (rB[6,2] * rMPC_U_Seq[2,2]) + (rB[6,3] * rMPC_U_Seq[2,3]) + (rB[6,4] * rMPC_U_Seq[2,4]) + (rB[6,5] * rMPC_U_Seq[2,5]) + (rB[6,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,7] := (rA[7,1] * rMPC_X_Pred[2,1]) + (rA[7,2] * rMPC_X_Pred[2,2]) + (rA[7,3] * rMPC_X_Pred[2,3]) + (rA[7,4] * rMPC_X_Pred[2,4]) + (rA[7,5] * rMPC_X_Pred[2,5]) + (rA[7,6] * rMPC_X_Pred[2,6]) + (rA[7,7] * rMPC_X_Pred[2,7]) + (rA[7,8] * rMPC_X_Pred[2,8]) + (rB[7,1] * rMPC_U_Seq[2,1]) + (rB[7,2] * rMPC_U_Seq[2,2]) + (rB[7,3] * rMPC_U_Seq[2,3]) + (rB[7,4] * rMPC_U_Seq[2,4]) + (rB[7,5] * rMPC_U_Seq[2,5]) + (rB[7,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,8] := (rA[8,1] * rMPC_X_Pred[2,1]) + (rA[8,2] * rMPC_X_Pred[2,2]) + (rA[8,3] * rMPC_X_Pred[2,3]) + (rA[8,4] * rMPC_X_Pred[2,4]) + (rA[8,5] * rMPC_X_Pred[2,5]) + (rA[8,6] * rMPC_X_Pred[2,6]) + (rA[8,7] * rMPC_X_Pred[2,7]) + (rA[8,8] * rMPC_X_Pred[2,8]) + (rB[8,1] * rMPC_U_Seq[2,1]) + (rB[8,2] * rMPC_U_Seq[2,2]) + (rB[8,3] * rMPC_U_Seq[2,3]) + (rB[8,4] * rMPC_U_Seq[2,4]) + (rB[8,5] * rMPC_U_Seq[2,5]) + (rB[8,6] * rMPC_U_Seq[2,6]);
    rMPC_StageCost[2] := (rMPC_Q[1] * (rMPC_X_Pred[2,1] - rX_Ref[1]) * (rMPC_X_Pred[2,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[2,2] - rX_Ref[2]) * (rMPC_X_Pred[2,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[2,3] - rX_Ref[3]) * (rMPC_X_Pred[2,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[2,4] - rX_Ref[4]) * (rMPC_X_Pred[2,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[2,5] - rX_Ref[5]) * (rMPC_X_Pred[2,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[2,6] - rX_Ref[6]) * (rMPC_X_Pred[2,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[2,7] - rX_Ref[7]) * (rMPC_X_Pred[2,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[2,8] - rX_Ref[8]) * (rMPC_X_Pred[2,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[2,1] - rU_Ref[1]) * (rMPC_U_Seq[2,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[2,2] - rU_Ref[2]) * (rMPC_U_Seq[2,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[2,3] - rU_Ref[3]) * (rMPC_U_Seq[2,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[2,4] - rU_Ref[4]) * (rMPC_U_Seq[2,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[2,5] - rU_Ref[5]) * (rMPC_U_Seq[2,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[2,6] - rU_Ref[6]) * (rMPC_U_Seq[2,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[2,1] - rMPC_U_Seq[1,1]) * (rMPC_U_Seq[2,1] - rMPC_U_Seq[1,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[2,2] - rMPC_U_Seq[1,2]) * (rMPC_U_Seq[2,2] - rMPC_U_Seq[1,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[2,3] - rMPC_U_Seq[1,3]) * (rMPC_U_Seq[2,3] - rMPC_U_Seq[1,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[2,4] - rMPC_U_Seq[1,4]) * (rMPC_U_Seq[2,4] - rMPC_U_Seq[1,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[2,5] - rMPC_U_Seq[1,5]) * (rMPC_U_Seq[2,5] - rMPC_U_Seq[1,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[2,6] - rMPC_U_Seq[1,6]) * (rMPC_U_Seq[2,6] - rMPC_U_Seq[1,6]));
    (* --- Horizon Step k = 3 -> 4 --- *)
    rMPC_X_Pred[4,1] := (rA[1,1] * rMPC_X_Pred[3,1]) + (rA[1,2] * rMPC_X_Pred[3,2]) + (rA[1,3] * rMPC_X_Pred[3,3]) + (rA[1,4] * rMPC_X_Pred[3,4]) + (rA[1,5] * rMPC_X_Pred[3,5]) + (rA[1,6] * rMPC_X_Pred[3,6]) + (rA[1,7] * rMPC_X_Pred[3,7]) + (rA[1,8] * rMPC_X_Pred[3,8]) + (rB[1,1] * rMPC_U_Seq[3,1]) + (rB[1,2] * rMPC_U_Seq[3,2]) + (rB[1,3] * rMPC_U_Seq[3,3]) + (rB[1,4] * rMPC_U_Seq[3,4]) + (rB[1,5] * rMPC_U_Seq[3,5]) + (rB[1,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,2] := (rA[2,1] * rMPC_X_Pred[3,1]) + (rA[2,2] * rMPC_X_Pred[3,2]) + (rA[2,3] * rMPC_X_Pred[3,3]) + (rA[2,4] * rMPC_X_Pred[3,4]) + (rA[2,5] * rMPC_X_Pred[3,5]) + (rA[2,6] * rMPC_X_Pred[3,6]) + (rA[2,7] * rMPC_X_Pred[3,7]) + (rA[2,8] * rMPC_X_Pred[3,8]) + (rB[2,1] * rMPC_U_Seq[3,1]) + (rB[2,2] * rMPC_U_Seq[3,2]) + (rB[2,3] * rMPC_U_Seq[3,3]) + (rB[2,4] * rMPC_U_Seq[3,4]) + (rB[2,5] * rMPC_U_Seq[3,5]) + (rB[2,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,3] := (rA[3,1] * rMPC_X_Pred[3,1]) + (rA[3,2] * rMPC_X_Pred[3,2]) + (rA[3,3] * rMPC_X_Pred[3,3]) + (rA[3,4] * rMPC_X_Pred[3,4]) + (rA[3,5] * rMPC_X_Pred[3,5]) + (rA[3,6] * rMPC_X_Pred[3,6]) + (rA[3,7] * rMPC_X_Pred[3,7]) + (rA[3,8] * rMPC_X_Pred[3,8]) + (rB[3,1] * rMPC_U_Seq[3,1]) + (rB[3,2] * rMPC_U_Seq[3,2]) + (rB[3,3] * rMPC_U_Seq[3,3]) + (rB[3,4] * rMPC_U_Seq[3,4]) + (rB[3,5] * rMPC_U_Seq[3,5]) + (rB[3,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,4] := (rA[4,1] * rMPC_X_Pred[3,1]) + (rA[4,2] * rMPC_X_Pred[3,2]) + (rA[4,3] * rMPC_X_Pred[3,3]) + (rA[4,4] * rMPC_X_Pred[3,4]) + (rA[4,5] * rMPC_X_Pred[3,5]) + (rA[4,6] * rMPC_X_Pred[3,6]) + (rA[4,7] * rMPC_X_Pred[3,7]) + (rA[4,8] * rMPC_X_Pred[3,8]) + (rB[4,1] * rMPC_U_Seq[3,1]) + (rB[4,2] * rMPC_U_Seq[3,2]) + (rB[4,3] * rMPC_U_Seq[3,3]) + (rB[4,4] * rMPC_U_Seq[3,4]) + (rB[4,5] * rMPC_U_Seq[3,5]) + (rB[4,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,5] := (rA[5,1] * rMPC_X_Pred[3,1]) + (rA[5,2] * rMPC_X_Pred[3,2]) + (rA[5,3] * rMPC_X_Pred[3,3]) + (rA[5,4] * rMPC_X_Pred[3,4]) + (rA[5,5] * rMPC_X_Pred[3,5]) + (rA[5,6] * rMPC_X_Pred[3,6]) + (rA[5,7] * rMPC_X_Pred[3,7]) + (rA[5,8] * rMPC_X_Pred[3,8]) + (rB[5,1] * rMPC_U_Seq[3,1]) + (rB[5,2] * rMPC_U_Seq[3,2]) + (rB[5,3] * rMPC_U_Seq[3,3]) + (rB[5,4] * rMPC_U_Seq[3,4]) + (rB[5,5] * rMPC_U_Seq[3,5]) + (rB[5,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,6] := (rA[6,1] * rMPC_X_Pred[3,1]) + (rA[6,2] * rMPC_X_Pred[3,2]) + (rA[6,3] * rMPC_X_Pred[3,3]) + (rA[6,4] * rMPC_X_Pred[3,4]) + (rA[6,5] * rMPC_X_Pred[3,5]) + (rA[6,6] * rMPC_X_Pred[3,6]) + (rA[6,7] * rMPC_X_Pred[3,7]) + (rA[6,8] * rMPC_X_Pred[3,8]) + (rB[6,1] * rMPC_U_Seq[3,1]) + (rB[6,2] * rMPC_U_Seq[3,2]) + (rB[6,3] * rMPC_U_Seq[3,3]) + (rB[6,4] * rMPC_U_Seq[3,4]) + (rB[6,5] * rMPC_U_Seq[3,5]) + (rB[6,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,7] := (rA[7,1] * rMPC_X_Pred[3,1]) + (rA[7,2] * rMPC_X_Pred[3,2]) + (rA[7,3] * rMPC_X_Pred[3,3]) + (rA[7,4] * rMPC_X_Pred[3,4]) + (rA[7,5] * rMPC_X_Pred[3,5]) + (rA[7,6] * rMPC_X_Pred[3,6]) + (rA[7,7] * rMPC_X_Pred[3,7]) + (rA[7,8] * rMPC_X_Pred[3,8]) + (rB[7,1] * rMPC_U_Seq[3,1]) + (rB[7,2] * rMPC_U_Seq[3,2]) + (rB[7,3] * rMPC_U_Seq[3,3]) + (rB[7,4] * rMPC_U_Seq[3,4]) + (rB[7,5] * rMPC_U_Seq[3,5]) + (rB[7,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,8] := (rA[8,1] * rMPC_X_Pred[3,1]) + (rA[8,2] * rMPC_X_Pred[3,2]) + (rA[8,3] * rMPC_X_Pred[3,3]) + (rA[8,4] * rMPC_X_Pred[3,4]) + (rA[8,5] * rMPC_X_Pred[3,5]) + (rA[8,6] * rMPC_X_Pred[3,6]) + (rA[8,7] * rMPC_X_Pred[3,7]) + (rA[8,8] * rMPC_X_Pred[3,8]) + (rB[8,1] * rMPC_U_Seq[3,1]) + (rB[8,2] * rMPC_U_Seq[3,2]) + (rB[8,3] * rMPC_U_Seq[3,3]) + (rB[8,4] * rMPC_U_Seq[3,4]) + (rB[8,5] * rMPC_U_Seq[3,5]) + (rB[8,6] * rMPC_U_Seq[3,6]);
    rMPC_StageCost[3] := (rMPC_Q[1] * (rMPC_X_Pred[3,1] - rX_Ref[1]) * (rMPC_X_Pred[3,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[3,2] - rX_Ref[2]) * (rMPC_X_Pred[3,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[3,3] - rX_Ref[3]) * (rMPC_X_Pred[3,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[3,4] - rX_Ref[4]) * (rMPC_X_Pred[3,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[3,5] - rX_Ref[5]) * (rMPC_X_Pred[3,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[3,6] - rX_Ref[6]) * (rMPC_X_Pred[3,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[3,7] - rX_Ref[7]) * (rMPC_X_Pred[3,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[3,8] - rX_Ref[8]) * (rMPC_X_Pred[3,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[3,1] - rU_Ref[1]) * (rMPC_U_Seq[3,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[3,2] - rU_Ref[2]) * (rMPC_U_Seq[3,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[3,3] - rU_Ref[3]) * (rMPC_U_Seq[3,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[3,4] - rU_Ref[4]) * (rMPC_U_Seq[3,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[3,5] - rU_Ref[5]) * (rMPC_U_Seq[3,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[3,6] - rU_Ref[6]) * (rMPC_U_Seq[3,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[3,1] - rMPC_U_Seq[2,1]) * (rMPC_U_Seq[3,1] - rMPC_U_Seq[2,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[3,2] - rMPC_U_Seq[2,2]) * (rMPC_U_Seq[3,2] - rMPC_U_Seq[2,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[3,3] - rMPC_U_Seq[2,3]) * (rMPC_U_Seq[3,3] - rMPC_U_Seq[2,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[3,4] - rMPC_U_Seq[2,4]) * (rMPC_U_Seq[3,4] - rMPC_U_Seq[2,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[3,5] - rMPC_U_Seq[2,5]) * (rMPC_U_Seq[3,5] - rMPC_U_Seq[2,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[3,6] - rMPC_U_Seq[2,6]) * (rMPC_U_Seq[3,6] - rMPC_U_Seq[2,6]));
    (* --- Horizon Step k = 4 -> 5 --- *)
    rMPC_X_Pred[5,1] := (rA[1,1] * rMPC_X_Pred[4,1]) + (rA[1,2] * rMPC_X_Pred[4,2]) + (rA[1,3] * rMPC_X_Pred[4,3]) + (rA[1,4] * rMPC_X_Pred[4,4]) + (rA[1,5] * rMPC_X_Pred[4,5]) + (rA[1,6] * rMPC_X_Pred[4,6]) + (rA[1,7] * rMPC_X_Pred[4,7]) + (rA[1,8] * rMPC_X_Pred[4,8]) + (rB[1,1] * rMPC_U_Seq[4,1]) + (rB[1,2] * rMPC_U_Seq[4,2]) + (rB[1,3] * rMPC_U_Seq[4,3]) + (rB[1,4] * rMPC_U_Seq[4,4]) + (rB[1,5] * rMPC_U_Seq[4,5]) + (rB[1,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,2] := (rA[2,1] * rMPC_X_Pred[4,1]) + (rA[2,2] * rMPC_X_Pred[4,2]) + (rA[2,3] * rMPC_X_Pred[4,3]) + (rA[2,4] * rMPC_X_Pred[4,4]) + (rA[2,5] * rMPC_X_Pred[4,5]) + (rA[2,6] * rMPC_X_Pred[4,6]) + (rA[2,7] * rMPC_X_Pred[4,7]) + (rA[2,8] * rMPC_X_Pred[4,8]) + (rB[2,1] * rMPC_U_Seq[4,1]) + (rB[2,2] * rMPC_U_Seq[4,2]) + (rB[2,3] * rMPC_U_Seq[4,3]) + (rB[2,4] * rMPC_U_Seq[4,4]) + (rB[2,5] * rMPC_U_Seq[4,5]) + (rB[2,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,3] := (rA[3,1] * rMPC_X_Pred[4,1]) + (rA[3,2] * rMPC_X_Pred[4,2]) + (rA[3,3] * rMPC_X_Pred[4,3]) + (rA[3,4] * rMPC_X_Pred[4,4]) + (rA[3,5] * rMPC_X_Pred[4,5]) + (rA[3,6] * rMPC_X_Pred[4,6]) + (rA[3,7] * rMPC_X_Pred[4,7]) + (rA[3,8] * rMPC_X_Pred[4,8]) + (rB[3,1] * rMPC_U_Seq[4,1]) + (rB[3,2] * rMPC_U_Seq[4,2]) + (rB[3,3] * rMPC_U_Seq[4,3]) + (rB[3,4] * rMPC_U_Seq[4,4]) + (rB[3,5] * rMPC_U_Seq[4,5]) + (rB[3,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,4] := (rA[4,1] * rMPC_X_Pred[4,1]) + (rA[4,2] * rMPC_X_Pred[4,2]) + (rA[4,3] * rMPC_X_Pred[4,3]) + (rA[4,4] * rMPC_X_Pred[4,4]) + (rA[4,5] * rMPC_X_Pred[4,5]) + (rA[4,6] * rMPC_X_Pred[4,6]) + (rA[4,7] * rMPC_X_Pred[4,7]) + (rA[4,8] * rMPC_X_Pred[4,8]) + (rB[4,1] * rMPC_U_Seq[4,1]) + (rB[4,2] * rMPC_U_Seq[4,2]) + (rB[4,3] * rMPC_U_Seq[4,3]) + (rB[4,4] * rMPC_U_Seq[4,4]) + (rB[4,5] * rMPC_U_Seq[4,5]) + (rB[4,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,5] := (rA[5,1] * rMPC_X_Pred[4,1]) + (rA[5,2] * rMPC_X_Pred[4,2]) + (rA[5,3] * rMPC_X_Pred[4,3]) + (rA[5,4] * rMPC_X_Pred[4,4]) + (rA[5,5] * rMPC_X_Pred[4,5]) + (rA[5,6] * rMPC_X_Pred[4,6]) + (rA[5,7] * rMPC_X_Pred[4,7]) + (rA[5,8] * rMPC_X_Pred[4,8]) + (rB[5,1] * rMPC_U_Seq[4,1]) + (rB[5,2] * rMPC_U_Seq[4,2]) + (rB[5,3] * rMPC_U_Seq[4,3]) + (rB[5,4] * rMPC_U_Seq[4,4]) + (rB[5,5] * rMPC_U_Seq[4,5]) + (rB[5,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,6] := (rA[6,1] * rMPC_X_Pred[4,1]) + (rA[6,2] * rMPC_X_Pred[4,2]) + (rA[6,3] * rMPC_X_Pred[4,3]) + (rA[6,4] * rMPC_X_Pred[4,4]) + (rA[6,5] * rMPC_X_Pred[4,5]) + (rA[6,6] * rMPC_X_Pred[4,6]) + (rA[6,7] * rMPC_X_Pred[4,7]) + (rA[6,8] * rMPC_X_Pred[4,8]) + (rB[6,1] * rMPC_U_Seq[4,1]) + (rB[6,2] * rMPC_U_Seq[4,2]) + (rB[6,3] * rMPC_U_Seq[4,3]) + (rB[6,4] * rMPC_U_Seq[4,4]) + (rB[6,5] * rMPC_U_Seq[4,5]) + (rB[6,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,7] := (rA[7,1] * rMPC_X_Pred[4,1]) + (rA[7,2] * rMPC_X_Pred[4,2]) + (rA[7,3] * rMPC_X_Pred[4,3]) + (rA[7,4] * rMPC_X_Pred[4,4]) + (rA[7,5] * rMPC_X_Pred[4,5]) + (rA[7,6] * rMPC_X_Pred[4,6]) + (rA[7,7] * rMPC_X_Pred[4,7]) + (rA[7,8] * rMPC_X_Pred[4,8]) + (rB[7,1] * rMPC_U_Seq[4,1]) + (rB[7,2] * rMPC_U_Seq[4,2]) + (rB[7,3] * rMPC_U_Seq[4,3]) + (rB[7,4] * rMPC_U_Seq[4,4]) + (rB[7,5] * rMPC_U_Seq[4,5]) + (rB[7,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,8] := (rA[8,1] * rMPC_X_Pred[4,1]) + (rA[8,2] * rMPC_X_Pred[4,2]) + (rA[8,3] * rMPC_X_Pred[4,3]) + (rA[8,4] * rMPC_X_Pred[4,4]) + (rA[8,5] * rMPC_X_Pred[4,5]) + (rA[8,6] * rMPC_X_Pred[4,6]) + (rA[8,7] * rMPC_X_Pred[4,7]) + (rA[8,8] * rMPC_X_Pred[4,8]) + (rB[8,1] * rMPC_U_Seq[4,1]) + (rB[8,2] * rMPC_U_Seq[4,2]) + (rB[8,3] * rMPC_U_Seq[4,3]) + (rB[8,4] * rMPC_U_Seq[4,4]) + (rB[8,5] * rMPC_U_Seq[4,5]) + (rB[8,6] * rMPC_U_Seq[4,6]);
    rMPC_StageCost[4] := (rMPC_Q[1] * (rMPC_X_Pred[4,1] - rX_Ref[1]) * (rMPC_X_Pred[4,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[4,2] - rX_Ref[2]) * (rMPC_X_Pred[4,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[4,3] - rX_Ref[3]) * (rMPC_X_Pred[4,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[4,4] - rX_Ref[4]) * (rMPC_X_Pred[4,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[4,5] - rX_Ref[5]) * (rMPC_X_Pred[4,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[4,6] - rX_Ref[6]) * (rMPC_X_Pred[4,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[4,7] - rX_Ref[7]) * (rMPC_X_Pred[4,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[4,8] - rX_Ref[8]) * (rMPC_X_Pred[4,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[4,1] - rU_Ref[1]) * (rMPC_U_Seq[4,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[4,2] - rU_Ref[2]) * (rMPC_U_Seq[4,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[4,3] - rU_Ref[3]) * (rMPC_U_Seq[4,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[4,4] - rU_Ref[4]) * (rMPC_U_Seq[4,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[4,5] - rU_Ref[5]) * (rMPC_U_Seq[4,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[4,6] - rU_Ref[6]) * (rMPC_U_Seq[4,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[4,1] - rMPC_U_Seq[3,1]) * (rMPC_U_Seq[4,1] - rMPC_U_Seq[3,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[4,2] - rMPC_U_Seq[3,2]) * (rMPC_U_Seq[4,2] - rMPC_U_Seq[3,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[4,3] - rMPC_U_Seq[3,3]) * (rMPC_U_Seq[4,3] - rMPC_U_Seq[3,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[4,4] - rMPC_U_Seq[3,4]) * (rMPC_U_Seq[4,4] - rMPC_U_Seq[3,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[4,5] - rMPC_U_Seq[3,5]) * (rMPC_U_Seq[4,5] - rMPC_U_Seq[3,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[4,6] - rMPC_U_Seq[3,6]) * (rMPC_U_Seq[4,6] - rMPC_U_Seq[3,6]));
    (* --- Horizon Step k = 5 -> 6 --- *)
    rMPC_X_Pred[6,1] := (rA[1,1] * rMPC_X_Pred[5,1]) + (rA[1,2] * rMPC_X_Pred[5,2]) + (rA[1,3] * rMPC_X_Pred[5,3]) + (rA[1,4] * rMPC_X_Pred[5,4]) + (rA[1,5] * rMPC_X_Pred[5,5]) + (rA[1,6] * rMPC_X_Pred[5,6]) + (rA[1,7] * rMPC_X_Pred[5,7]) + (rA[1,8] * rMPC_X_Pred[5,8]) + (rB[1,1] * rMPC_U_Seq[5,1]) + (rB[1,2] * rMPC_U_Seq[5,2]) + (rB[1,3] * rMPC_U_Seq[5,3]) + (rB[1,4] * rMPC_U_Seq[5,4]) + (rB[1,5] * rMPC_U_Seq[5,5]) + (rB[1,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,2] := (rA[2,1] * rMPC_X_Pred[5,1]) + (rA[2,2] * rMPC_X_Pred[5,2]) + (rA[2,3] * rMPC_X_Pred[5,3]) + (rA[2,4] * rMPC_X_Pred[5,4]) + (rA[2,5] * rMPC_X_Pred[5,5]) + (rA[2,6] * rMPC_X_Pred[5,6]) + (rA[2,7] * rMPC_X_Pred[5,7]) + (rA[2,8] * rMPC_X_Pred[5,8]) + (rB[2,1] * rMPC_U_Seq[5,1]) + (rB[2,2] * rMPC_U_Seq[5,2]) + (rB[2,3] * rMPC_U_Seq[5,3]) + (rB[2,4] * rMPC_U_Seq[5,4]) + (rB[2,5] * rMPC_U_Seq[5,5]) + (rB[2,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,3] := (rA[3,1] * rMPC_X_Pred[5,1]) + (rA[3,2] * rMPC_X_Pred[5,2]) + (rA[3,3] * rMPC_X_Pred[5,3]) + (rA[3,4] * rMPC_X_Pred[5,4]) + (rA[3,5] * rMPC_X_Pred[5,5]) + (rA[3,6] * rMPC_X_Pred[5,6]) + (rA[3,7] * rMPC_X_Pred[5,7]) + (rA[3,8] * rMPC_X_Pred[5,8]) + (rB[3,1] * rMPC_U_Seq[5,1]) + (rB[3,2] * rMPC_U_Seq[5,2]) + (rB[3,3] * rMPC_U_Seq[5,3]) + (rB[3,4] * rMPC_U_Seq[5,4]) + (rB[3,5] * rMPC_U_Seq[5,5]) + (rB[3,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,4] := (rA[4,1] * rMPC_X_Pred[5,1]) + (rA[4,2] * rMPC_X_Pred[5,2]) + (rA[4,3] * rMPC_X_Pred[5,3]) + (rA[4,4] * rMPC_X_Pred[5,4]) + (rA[4,5] * rMPC_X_Pred[5,5]) + (rA[4,6] * rMPC_X_Pred[5,6]) + (rA[4,7] * rMPC_X_Pred[5,7]) + (rA[4,8] * rMPC_X_Pred[5,8]) + (rB[4,1] * rMPC_U_Seq[5,1]) + (rB[4,2] * rMPC_U_Seq[5,2]) + (rB[4,3] * rMPC_U_Seq[5,3]) + (rB[4,4] * rMPC_U_Seq[5,4]) + (rB[4,5] * rMPC_U_Seq[5,5]) + (rB[4,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,5] := (rA[5,1] * rMPC_X_Pred[5,1]) + (rA[5,2] * rMPC_X_Pred[5,2]) + (rA[5,3] * rMPC_X_Pred[5,3]) + (rA[5,4] * rMPC_X_Pred[5,4]) + (rA[5,5] * rMPC_X_Pred[5,5]) + (rA[5,6] * rMPC_X_Pred[5,6]) + (rA[5,7] * rMPC_X_Pred[5,7]) + (rA[5,8] * rMPC_X_Pred[5,8]) + (rB[5,1] * rMPC_U_Seq[5,1]) + (rB[5,2] * rMPC_U_Seq[5,2]) + (rB[5,3] * rMPC_U_Seq[5,3]) + (rB[5,4] * rMPC_U_Seq[5,4]) + (rB[5,5] * rMPC_U_Seq[5,5]) + (rB[5,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,6] := (rA[6,1] * rMPC_X_Pred[5,1]) + (rA[6,2] * rMPC_X_Pred[5,2]) + (rA[6,3] * rMPC_X_Pred[5,3]) + (rA[6,4] * rMPC_X_Pred[5,4]) + (rA[6,5] * rMPC_X_Pred[5,5]) + (rA[6,6] * rMPC_X_Pred[5,6]) + (rA[6,7] * rMPC_X_Pred[5,7]) + (rA[6,8] * rMPC_X_Pred[5,8]) + (rB[6,1] * rMPC_U_Seq[5,1]) + (rB[6,2] * rMPC_U_Seq[5,2]) + (rB[6,3] * rMPC_U_Seq[5,3]) + (rB[6,4] * rMPC_U_Seq[5,4]) + (rB[6,5] * rMPC_U_Seq[5,5]) + (rB[6,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,7] := (rA[7,1] * rMPC_X_Pred[5,1]) + (rA[7,2] * rMPC_X_Pred[5,2]) + (rA[7,3] * rMPC_X_Pred[5,3]) + (rA[7,4] * rMPC_X_Pred[5,4]) + (rA[7,5] * rMPC_X_Pred[5,5]) + (rA[7,6] * rMPC_X_Pred[5,6]) + (rA[7,7] * rMPC_X_Pred[5,7]) + (rA[7,8] * rMPC_X_Pred[5,8]) + (rB[7,1] * rMPC_U_Seq[5,1]) + (rB[7,2] * rMPC_U_Seq[5,2]) + (rB[7,3] * rMPC_U_Seq[5,3]) + (rB[7,4] * rMPC_U_Seq[5,4]) + (rB[7,5] * rMPC_U_Seq[5,5]) + (rB[7,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,8] := (rA[8,1] * rMPC_X_Pred[5,1]) + (rA[8,2] * rMPC_X_Pred[5,2]) + (rA[8,3] * rMPC_X_Pred[5,3]) + (rA[8,4] * rMPC_X_Pred[5,4]) + (rA[8,5] * rMPC_X_Pred[5,5]) + (rA[8,6] * rMPC_X_Pred[5,6]) + (rA[8,7] * rMPC_X_Pred[5,7]) + (rA[8,8] * rMPC_X_Pred[5,8]) + (rB[8,1] * rMPC_U_Seq[5,1]) + (rB[8,2] * rMPC_U_Seq[5,2]) + (rB[8,3] * rMPC_U_Seq[5,3]) + (rB[8,4] * rMPC_U_Seq[5,4]) + (rB[8,5] * rMPC_U_Seq[5,5]) + (rB[8,6] * rMPC_U_Seq[5,6]);
    rMPC_StageCost[5] := (rMPC_Q[1] * (rMPC_X_Pred[5,1] - rX_Ref[1]) * (rMPC_X_Pred[5,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[5,2] - rX_Ref[2]) * (rMPC_X_Pred[5,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[5,3] - rX_Ref[3]) * (rMPC_X_Pred[5,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[5,4] - rX_Ref[4]) * (rMPC_X_Pred[5,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[5,5] - rX_Ref[5]) * (rMPC_X_Pred[5,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[5,6] - rX_Ref[6]) * (rMPC_X_Pred[5,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[5,7] - rX_Ref[7]) * (rMPC_X_Pred[5,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[5,8] - rX_Ref[8]) * (rMPC_X_Pred[5,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[5,1] - rU_Ref[1]) * (rMPC_U_Seq[5,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[5,2] - rU_Ref[2]) * (rMPC_U_Seq[5,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[5,3] - rU_Ref[3]) * (rMPC_U_Seq[5,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[5,4] - rU_Ref[4]) * (rMPC_U_Seq[5,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[5,5] - rU_Ref[5]) * (rMPC_U_Seq[5,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[5,6] - rU_Ref[6]) * (rMPC_U_Seq[5,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[5,1] - rMPC_U_Seq[4,1]) * (rMPC_U_Seq[5,1] - rMPC_U_Seq[4,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[5,2] - rMPC_U_Seq[4,2]) * (rMPC_U_Seq[5,2] - rMPC_U_Seq[4,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[5,3] - rMPC_U_Seq[4,3]) * (rMPC_U_Seq[5,3] - rMPC_U_Seq[4,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[5,4] - rMPC_U_Seq[4,4]) * (rMPC_U_Seq[5,4] - rMPC_U_Seq[4,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[5,5] - rMPC_U_Seq[4,5]) * (rMPC_U_Seq[5,5] - rMPC_U_Seq[4,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[5,6] - rMPC_U_Seq[4,6]) * (rMPC_U_Seq[5,6] - rMPC_U_Seq[4,6]));
    (* --- Horizon Step k = 6 -> 7 --- *)
    rMPC_X_Pred[7,1] := (rA[1,1] * rMPC_X_Pred[6,1]) + (rA[1,2] * rMPC_X_Pred[6,2]) + (rA[1,3] * rMPC_X_Pred[6,3]) + (rA[1,4] * rMPC_X_Pred[6,4]) + (rA[1,5] * rMPC_X_Pred[6,5]) + (rA[1,6] * rMPC_X_Pred[6,6]) + (rA[1,7] * rMPC_X_Pred[6,7]) + (rA[1,8] * rMPC_X_Pred[6,8]) + (rB[1,1] * rMPC_U_Seq[6,1]) + (rB[1,2] * rMPC_U_Seq[6,2]) + (rB[1,3] * rMPC_U_Seq[6,3]) + (rB[1,4] * rMPC_U_Seq[6,4]) + (rB[1,5] * rMPC_U_Seq[6,5]) + (rB[1,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,2] := (rA[2,1] * rMPC_X_Pred[6,1]) + (rA[2,2] * rMPC_X_Pred[6,2]) + (rA[2,3] * rMPC_X_Pred[6,3]) + (rA[2,4] * rMPC_X_Pred[6,4]) + (rA[2,5] * rMPC_X_Pred[6,5]) + (rA[2,6] * rMPC_X_Pred[6,6]) + (rA[2,7] * rMPC_X_Pred[6,7]) + (rA[2,8] * rMPC_X_Pred[6,8]) + (rB[2,1] * rMPC_U_Seq[6,1]) + (rB[2,2] * rMPC_U_Seq[6,2]) + (rB[2,3] * rMPC_U_Seq[6,3]) + (rB[2,4] * rMPC_U_Seq[6,4]) + (rB[2,5] * rMPC_U_Seq[6,5]) + (rB[2,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,3] := (rA[3,1] * rMPC_X_Pred[6,1]) + (rA[3,2] * rMPC_X_Pred[6,2]) + (rA[3,3] * rMPC_X_Pred[6,3]) + (rA[3,4] * rMPC_X_Pred[6,4]) + (rA[3,5] * rMPC_X_Pred[6,5]) + (rA[3,6] * rMPC_X_Pred[6,6]) + (rA[3,7] * rMPC_X_Pred[6,7]) + (rA[3,8] * rMPC_X_Pred[6,8]) + (rB[3,1] * rMPC_U_Seq[6,1]) + (rB[3,2] * rMPC_U_Seq[6,2]) + (rB[3,3] * rMPC_U_Seq[6,3]) + (rB[3,4] * rMPC_U_Seq[6,4]) + (rB[3,5] * rMPC_U_Seq[6,5]) + (rB[3,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,4] := (rA[4,1] * rMPC_X_Pred[6,1]) + (rA[4,2] * rMPC_X_Pred[6,2]) + (rA[4,3] * rMPC_X_Pred[6,3]) + (rA[4,4] * rMPC_X_Pred[6,4]) + (rA[4,5] * rMPC_X_Pred[6,5]) + (rA[4,6] * rMPC_X_Pred[6,6]) + (rA[4,7] * rMPC_X_Pred[6,7]) + (rA[4,8] * rMPC_X_Pred[6,8]) + (rB[4,1] * rMPC_U_Seq[6,1]) + (rB[4,2] * rMPC_U_Seq[6,2]) + (rB[4,3] * rMPC_U_Seq[6,3]) + (rB[4,4] * rMPC_U_Seq[6,4]) + (rB[4,5] * rMPC_U_Seq[6,5]) + (rB[4,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,5] := (rA[5,1] * rMPC_X_Pred[6,1]) + (rA[5,2] * rMPC_X_Pred[6,2]) + (rA[5,3] * rMPC_X_Pred[6,3]) + (rA[5,4] * rMPC_X_Pred[6,4]) + (rA[5,5] * rMPC_X_Pred[6,5]) + (rA[5,6] * rMPC_X_Pred[6,6]) + (rA[5,7] * rMPC_X_Pred[6,7]) + (rA[5,8] * rMPC_X_Pred[6,8]) + (rB[5,1] * rMPC_U_Seq[6,1]) + (rB[5,2] * rMPC_U_Seq[6,2]) + (rB[5,3] * rMPC_U_Seq[6,3]) + (rB[5,4] * rMPC_U_Seq[6,4]) + (rB[5,5] * rMPC_U_Seq[6,5]) + (rB[5,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,6] := (rA[6,1] * rMPC_X_Pred[6,1]) + (rA[6,2] * rMPC_X_Pred[6,2]) + (rA[6,3] * rMPC_X_Pred[6,3]) + (rA[6,4] * rMPC_X_Pred[6,4]) + (rA[6,5] * rMPC_X_Pred[6,5]) + (rA[6,6] * rMPC_X_Pred[6,6]) + (rA[6,7] * rMPC_X_Pred[6,7]) + (rA[6,8] * rMPC_X_Pred[6,8]) + (rB[6,1] * rMPC_U_Seq[6,1]) + (rB[6,2] * rMPC_U_Seq[6,2]) + (rB[6,3] * rMPC_U_Seq[6,3]) + (rB[6,4] * rMPC_U_Seq[6,4]) + (rB[6,5] * rMPC_U_Seq[6,5]) + (rB[6,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,7] := (rA[7,1] * rMPC_X_Pred[6,1]) + (rA[7,2] * rMPC_X_Pred[6,2]) + (rA[7,3] * rMPC_X_Pred[6,3]) + (rA[7,4] * rMPC_X_Pred[6,4]) + (rA[7,5] * rMPC_X_Pred[6,5]) + (rA[7,6] * rMPC_X_Pred[6,6]) + (rA[7,7] * rMPC_X_Pred[6,7]) + (rA[7,8] * rMPC_X_Pred[6,8]) + (rB[7,1] * rMPC_U_Seq[6,1]) + (rB[7,2] * rMPC_U_Seq[6,2]) + (rB[7,3] * rMPC_U_Seq[6,3]) + (rB[7,4] * rMPC_U_Seq[6,4]) + (rB[7,5] * rMPC_U_Seq[6,5]) + (rB[7,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,8] := (rA[8,1] * rMPC_X_Pred[6,1]) + (rA[8,2] * rMPC_X_Pred[6,2]) + (rA[8,3] * rMPC_X_Pred[6,3]) + (rA[8,4] * rMPC_X_Pred[6,4]) + (rA[8,5] * rMPC_X_Pred[6,5]) + (rA[8,6] * rMPC_X_Pred[6,6]) + (rA[8,7] * rMPC_X_Pred[6,7]) + (rA[8,8] * rMPC_X_Pred[6,8]) + (rB[8,1] * rMPC_U_Seq[6,1]) + (rB[8,2] * rMPC_U_Seq[6,2]) + (rB[8,3] * rMPC_U_Seq[6,3]) + (rB[8,4] * rMPC_U_Seq[6,4]) + (rB[8,5] * rMPC_U_Seq[6,5]) + (rB[8,6] * rMPC_U_Seq[6,6]);
    rMPC_StageCost[6] := (rMPC_Q[1] * (rMPC_X_Pred[6,1] - rX_Ref[1]) * (rMPC_X_Pred[6,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[6,2] - rX_Ref[2]) * (rMPC_X_Pred[6,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[6,3] - rX_Ref[3]) * (rMPC_X_Pred[6,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[6,4] - rX_Ref[4]) * (rMPC_X_Pred[6,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[6,5] - rX_Ref[5]) * (rMPC_X_Pred[6,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[6,6] - rX_Ref[6]) * (rMPC_X_Pred[6,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[6,7] - rX_Ref[7]) * (rMPC_X_Pred[6,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[6,8] - rX_Ref[8]) * (rMPC_X_Pred[6,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[6,1] - rU_Ref[1]) * (rMPC_U_Seq[6,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[6,2] - rU_Ref[2]) * (rMPC_U_Seq[6,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[6,3] - rU_Ref[3]) * (rMPC_U_Seq[6,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[6,4] - rU_Ref[4]) * (rMPC_U_Seq[6,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[6,5] - rU_Ref[5]) * (rMPC_U_Seq[6,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[6,6] - rU_Ref[6]) * (rMPC_U_Seq[6,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[6,1] - rMPC_U_Seq[5,1]) * (rMPC_U_Seq[6,1] - rMPC_U_Seq[5,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[6,2] - rMPC_U_Seq[5,2]) * (rMPC_U_Seq[6,2] - rMPC_U_Seq[5,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[6,3] - rMPC_U_Seq[5,3]) * (rMPC_U_Seq[6,3] - rMPC_U_Seq[5,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[6,4] - rMPC_U_Seq[5,4]) * (rMPC_U_Seq[6,4] - rMPC_U_Seq[5,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[6,5] - rMPC_U_Seq[5,5]) * (rMPC_U_Seq[6,5] - rMPC_U_Seq[5,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[6,6] - rMPC_U_Seq[5,6]) * (rMPC_U_Seq[6,6] - rMPC_U_Seq[5,6]));
    (* --- Horizon Step k = 7 -> 8 --- *)
    rMPC_X_Pred[8,1] := (rA[1,1] * rMPC_X_Pred[7,1]) + (rA[1,2] * rMPC_X_Pred[7,2]) + (rA[1,3] * rMPC_X_Pred[7,3]) + (rA[1,4] * rMPC_X_Pred[7,4]) + (rA[1,5] * rMPC_X_Pred[7,5]) + (rA[1,6] * rMPC_X_Pred[7,6]) + (rA[1,7] * rMPC_X_Pred[7,7]) + (rA[1,8] * rMPC_X_Pred[7,8]) + (rB[1,1] * rMPC_U_Seq[7,1]) + (rB[1,2] * rMPC_U_Seq[7,2]) + (rB[1,3] * rMPC_U_Seq[7,3]) + (rB[1,4] * rMPC_U_Seq[7,4]) + (rB[1,5] * rMPC_U_Seq[7,5]) + (rB[1,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,2] := (rA[2,1] * rMPC_X_Pred[7,1]) + (rA[2,2] * rMPC_X_Pred[7,2]) + (rA[2,3] * rMPC_X_Pred[7,3]) + (rA[2,4] * rMPC_X_Pred[7,4]) + (rA[2,5] * rMPC_X_Pred[7,5]) + (rA[2,6] * rMPC_X_Pred[7,6]) + (rA[2,7] * rMPC_X_Pred[7,7]) + (rA[2,8] * rMPC_X_Pred[7,8]) + (rB[2,1] * rMPC_U_Seq[7,1]) + (rB[2,2] * rMPC_U_Seq[7,2]) + (rB[2,3] * rMPC_U_Seq[7,3]) + (rB[2,4] * rMPC_U_Seq[7,4]) + (rB[2,5] * rMPC_U_Seq[7,5]) + (rB[2,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,3] := (rA[3,1] * rMPC_X_Pred[7,1]) + (rA[3,2] * rMPC_X_Pred[7,2]) + (rA[3,3] * rMPC_X_Pred[7,3]) + (rA[3,4] * rMPC_X_Pred[7,4]) + (rA[3,5] * rMPC_X_Pred[7,5]) + (rA[3,6] * rMPC_X_Pred[7,6]) + (rA[3,7] * rMPC_X_Pred[7,7]) + (rA[3,8] * rMPC_X_Pred[7,8]) + (rB[3,1] * rMPC_U_Seq[7,1]) + (rB[3,2] * rMPC_U_Seq[7,2]) + (rB[3,3] * rMPC_U_Seq[7,3]) + (rB[3,4] * rMPC_U_Seq[7,4]) + (rB[3,5] * rMPC_U_Seq[7,5]) + (rB[3,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,4] := (rA[4,1] * rMPC_X_Pred[7,1]) + (rA[4,2] * rMPC_X_Pred[7,2]) + (rA[4,3] * rMPC_X_Pred[7,3]) + (rA[4,4] * rMPC_X_Pred[7,4]) + (rA[4,5] * rMPC_X_Pred[7,5]) + (rA[4,6] * rMPC_X_Pred[7,6]) + (rA[4,7] * rMPC_X_Pred[7,7]) + (rA[4,8] * rMPC_X_Pred[7,8]) + (rB[4,1] * rMPC_U_Seq[7,1]) + (rB[4,2] * rMPC_U_Seq[7,2]) + (rB[4,3] * rMPC_U_Seq[7,3]) + (rB[4,4] * rMPC_U_Seq[7,4]) + (rB[4,5] * rMPC_U_Seq[7,5]) + (rB[4,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,5] := (rA[5,1] * rMPC_X_Pred[7,1]) + (rA[5,2] * rMPC_X_Pred[7,2]) + (rA[5,3] * rMPC_X_Pred[7,3]) + (rA[5,4] * rMPC_X_Pred[7,4]) + (rA[5,5] * rMPC_X_Pred[7,5]) + (rA[5,6] * rMPC_X_Pred[7,6]) + (rA[5,7] * rMPC_X_Pred[7,7]) + (rA[5,8] * rMPC_X_Pred[7,8]) + (rB[5,1] * rMPC_U_Seq[7,1]) + (rB[5,2] * rMPC_U_Seq[7,2]) + (rB[5,3] * rMPC_U_Seq[7,3]) + (rB[5,4] * rMPC_U_Seq[7,4]) + (rB[5,5] * rMPC_U_Seq[7,5]) + (rB[5,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,6] := (rA[6,1] * rMPC_X_Pred[7,1]) + (rA[6,2] * rMPC_X_Pred[7,2]) + (rA[6,3] * rMPC_X_Pred[7,3]) + (rA[6,4] * rMPC_X_Pred[7,4]) + (rA[6,5] * rMPC_X_Pred[7,5]) + (rA[6,6] * rMPC_X_Pred[7,6]) + (rA[6,7] * rMPC_X_Pred[7,7]) + (rA[6,8] * rMPC_X_Pred[7,8]) + (rB[6,1] * rMPC_U_Seq[7,1]) + (rB[6,2] * rMPC_U_Seq[7,2]) + (rB[6,3] * rMPC_U_Seq[7,3]) + (rB[6,4] * rMPC_U_Seq[7,4]) + (rB[6,5] * rMPC_U_Seq[7,5]) + (rB[6,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,7] := (rA[7,1] * rMPC_X_Pred[7,1]) + (rA[7,2] * rMPC_X_Pred[7,2]) + (rA[7,3] * rMPC_X_Pred[7,3]) + (rA[7,4] * rMPC_X_Pred[7,4]) + (rA[7,5] * rMPC_X_Pred[7,5]) + (rA[7,6] * rMPC_X_Pred[7,6]) + (rA[7,7] * rMPC_X_Pred[7,7]) + (rA[7,8] * rMPC_X_Pred[7,8]) + (rB[7,1] * rMPC_U_Seq[7,1]) + (rB[7,2] * rMPC_U_Seq[7,2]) + (rB[7,3] * rMPC_U_Seq[7,3]) + (rB[7,4] * rMPC_U_Seq[7,4]) + (rB[7,5] * rMPC_U_Seq[7,5]) + (rB[7,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,8] := (rA[8,1] * rMPC_X_Pred[7,1]) + (rA[8,2] * rMPC_X_Pred[7,2]) + (rA[8,3] * rMPC_X_Pred[7,3]) + (rA[8,4] * rMPC_X_Pred[7,4]) + (rA[8,5] * rMPC_X_Pred[7,5]) + (rA[8,6] * rMPC_X_Pred[7,6]) + (rA[8,7] * rMPC_X_Pred[7,7]) + (rA[8,8] * rMPC_X_Pred[7,8]) + (rB[8,1] * rMPC_U_Seq[7,1]) + (rB[8,2] * rMPC_U_Seq[7,2]) + (rB[8,3] * rMPC_U_Seq[7,3]) + (rB[8,4] * rMPC_U_Seq[7,4]) + (rB[8,5] * rMPC_U_Seq[7,5]) + (rB[8,6] * rMPC_U_Seq[7,6]);
    rMPC_StageCost[7] := (rMPC_Q[1] * (rMPC_X_Pred[7,1] - rX_Ref[1]) * (rMPC_X_Pred[7,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[7,2] - rX_Ref[2]) * (rMPC_X_Pred[7,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[7,3] - rX_Ref[3]) * (rMPC_X_Pred[7,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[7,4] - rX_Ref[4]) * (rMPC_X_Pred[7,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[7,5] - rX_Ref[5]) * (rMPC_X_Pred[7,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[7,6] - rX_Ref[6]) * (rMPC_X_Pred[7,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[7,7] - rX_Ref[7]) * (rMPC_X_Pred[7,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[7,8] - rX_Ref[8]) * (rMPC_X_Pred[7,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[7,1] - rU_Ref[1]) * (rMPC_U_Seq[7,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[7,2] - rU_Ref[2]) * (rMPC_U_Seq[7,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[7,3] - rU_Ref[3]) * (rMPC_U_Seq[7,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[7,4] - rU_Ref[4]) * (rMPC_U_Seq[7,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[7,5] - rU_Ref[5]) * (rMPC_U_Seq[7,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[7,6] - rU_Ref[6]) * (rMPC_U_Seq[7,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[7,1] - rMPC_U_Seq[6,1]) * (rMPC_U_Seq[7,1] - rMPC_U_Seq[6,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[7,2] - rMPC_U_Seq[6,2]) * (rMPC_U_Seq[7,2] - rMPC_U_Seq[6,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[7,3] - rMPC_U_Seq[6,3]) * (rMPC_U_Seq[7,3] - rMPC_U_Seq[6,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[7,4] - rMPC_U_Seq[6,4]) * (rMPC_U_Seq[7,4] - rMPC_U_Seq[6,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[7,5] - rMPC_U_Seq[6,5]) * (rMPC_U_Seq[7,5] - rMPC_U_Seq[6,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[7,6] - rMPC_U_Seq[6,6]) * (rMPC_U_Seq[7,6] - rMPC_U_Seq[6,6]));

    rMPC_TermCost := (rMPC_P_Term[1] * (rMPC_X_Pred[8,1] - rX_Ref[1]) * (rMPC_X_Pred[8,1] - rX_Ref[1])) + (rMPC_P_Term[2] * (rMPC_X_Pred[8,2] - rX_Ref[2]) * (rMPC_X_Pred[8,2] - rX_Ref[2])) + (rMPC_P_Term[3] * (rMPC_X_Pred[8,3] - rX_Ref[3]) * (rMPC_X_Pred[8,3] - rX_Ref[3])) + (rMPC_P_Term[4] * (rMPC_X_Pred[8,4] - rX_Ref[4]) * (rMPC_X_Pred[8,4] - rX_Ref[4])) + (rMPC_P_Term[5] * (rMPC_X_Pred[8,5] - rX_Ref[5]) * (rMPC_X_Pred[8,5] - rX_Ref[5])) + (rMPC_P_Term[6] * (rMPC_X_Pred[8,6] - rX_Ref[6]) * (rMPC_X_Pred[8,6] - rX_Ref[6])) + (rMPC_P_Term[7] * (rMPC_X_Pred[8,7] - rX_Ref[7]) * (rMPC_X_Pred[8,7] - rX_Ref[7])) + (rMPC_P_Term[8] * (rMPC_X_Pred[8,8] - rX_Ref[8]) * (rMPC_X_Pred[8,8] - rX_Ref[8]));
    rMPC_ObjectiveCost := rMPC_StageCost[0] + rMPC_StageCost[1] + rMPC_StageCost[2] + rMPC_StageCost[3] +
                          rMPC_StageCost[4] + rMPC_StageCost[5] + rMPC_StageCost[6] + rMPC_StageCost[7] + rMPC_TermCost;

    (* 2. Unrolled Backward Co-State Adjoint Propagation lambda[8..0] & Gradient dJ/du *)
    rMPC_Lambda[8,1] := 2.0 * rMPC_P_Term[1] * (rMPC_X_Pred[8,1] - rX_Ref[1]);
    rMPC_Lambda[8,2] := 2.0 * rMPC_P_Term[2] * (rMPC_X_Pred[8,2] - rX_Ref[2]);
    rMPC_Lambda[8,3] := 2.0 * rMPC_P_Term[3] * (rMPC_X_Pred[8,3] - rX_Ref[3]);
    rMPC_Lambda[8,4] := 2.0 * rMPC_P_Term[4] * (rMPC_X_Pred[8,4] - rX_Ref[4]);
    rMPC_Lambda[8,5] := 2.0 * rMPC_P_Term[5] * (rMPC_X_Pred[8,5] - rX_Ref[5]);
    rMPC_Lambda[8,6] := 2.0 * rMPC_P_Term[6] * (rMPC_X_Pred[8,6] - rX_Ref[6]);
    rMPC_Lambda[8,7] := 2.0 * rMPC_P_Term[7] * (rMPC_X_Pred[8,7] - rX_Ref[7]);
    rMPC_Lambda[8,8] := 2.0 * rMPC_P_Term[8] * (rMPC_X_Pred[8,8] - rX_Ref[8]);
    (* --- Backward Adjoint Step k = 7 --- *)
    rMPC_GradU[7,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[7,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * (rMPC_U_Seq[7,1] - rMPC_U_Seq[6,1])) + ((rB[1,1] * rMPC_Lambda[8,1]) + (rB[2,1] * rMPC_Lambda[8,2]) + (rB[3,1] * rMPC_Lambda[8,3]) + (rB[4,1] * rMPC_Lambda[8,4]) + (rB[5,1] * rMPC_Lambda[8,5]) + (rB[6,1] * rMPC_Lambda[8,6]) + (rB[7,1] * rMPC_Lambda[8,7]) + (rB[8,1] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[7,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * (rMPC_U_Seq[7,2] - rMPC_U_Seq[6,2])) + ((rB[1,2] * rMPC_Lambda[8,1]) + (rB[2,2] * rMPC_Lambda[8,2]) + (rB[3,2] * rMPC_Lambda[8,3]) + (rB[4,2] * rMPC_Lambda[8,4]) + (rB[5,2] * rMPC_Lambda[8,5]) + (rB[6,2] * rMPC_Lambda[8,6]) + (rB[7,2] * rMPC_Lambda[8,7]) + (rB[8,2] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[7,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * (rMPC_U_Seq[7,3] - rMPC_U_Seq[6,3])) + ((rB[1,3] * rMPC_Lambda[8,1]) + (rB[2,3] * rMPC_Lambda[8,2]) + (rB[3,3] * rMPC_Lambda[8,3]) + (rB[4,3] * rMPC_Lambda[8,4]) + (rB[5,3] * rMPC_Lambda[8,5]) + (rB[6,3] * rMPC_Lambda[8,6]) + (rB[7,3] * rMPC_Lambda[8,7]) + (rB[8,3] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[7,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * (rMPC_U_Seq[7,4] - rMPC_U_Seq[6,4])) + ((rB[1,4] * rMPC_Lambda[8,1]) + (rB[2,4] * rMPC_Lambda[8,2]) + (rB[3,4] * rMPC_Lambda[8,3]) + (rB[4,4] * rMPC_Lambda[8,4]) + (rB[5,4] * rMPC_Lambda[8,5]) + (rB[6,4] * rMPC_Lambda[8,6]) + (rB[7,4] * rMPC_Lambda[8,7]) + (rB[8,4] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[7,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * (rMPC_U_Seq[7,5] - rMPC_U_Seq[6,5])) + ((rB[1,5] * rMPC_Lambda[8,1]) + (rB[2,5] * rMPC_Lambda[8,2]) + (rB[3,5] * rMPC_Lambda[8,3]) + (rB[4,5] * rMPC_Lambda[8,4]) + (rB[5,5] * rMPC_Lambda[8,5]) + (rB[6,5] * rMPC_Lambda[8,6]) + (rB[7,5] * rMPC_Lambda[8,7]) + (rB[8,5] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[7,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * (rMPC_U_Seq[7,6] - rMPC_U_Seq[6,6])) + ((rB[1,6] * rMPC_Lambda[8,1]) + (rB[2,6] * rMPC_Lambda[8,2]) + (rB[3,6] * rMPC_Lambda[8,3]) + (rB[4,6] * rMPC_Lambda[8,4]) + (rB[5,6] * rMPC_Lambda[8,5]) + (rB[6,6] * rMPC_Lambda[8,6]) + (rB[7,6] * rMPC_Lambda[8,7]) + (rB[8,6] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[7,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[8,1]) + (rA[2,1] * rMPC_Lambda[8,2]) + (rA[3,1] * rMPC_Lambda[8,3]) + (rA[4,1] * rMPC_Lambda[8,4]) + (rA[5,1] * rMPC_Lambda[8,5]) + (rA[6,1] * rMPC_Lambda[8,6]) + (rA[7,1] * rMPC_Lambda[8,7]) + (rA[8,1] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[7,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[8,1]) + (rA[2,2] * rMPC_Lambda[8,2]) + (rA[3,2] * rMPC_Lambda[8,3]) + (rA[4,2] * rMPC_Lambda[8,4]) + (rA[5,2] * rMPC_Lambda[8,5]) + (rA[6,2] * rMPC_Lambda[8,6]) + (rA[7,2] * rMPC_Lambda[8,7]) + (rA[8,2] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[7,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[8,1]) + (rA[2,3] * rMPC_Lambda[8,2]) + (rA[3,3] * rMPC_Lambda[8,3]) + (rA[4,3] * rMPC_Lambda[8,4]) + (rA[5,3] * rMPC_Lambda[8,5]) + (rA[6,3] * rMPC_Lambda[8,6]) + (rA[7,3] * rMPC_Lambda[8,7]) + (rA[8,3] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[7,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[8,1]) + (rA[2,4] * rMPC_Lambda[8,2]) + (rA[3,4] * rMPC_Lambda[8,3]) + (rA[4,4] * rMPC_Lambda[8,4]) + (rA[5,4] * rMPC_Lambda[8,5]) + (rA[6,4] * rMPC_Lambda[8,6]) + (rA[7,4] * rMPC_Lambda[8,7]) + (rA[8,4] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[7,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[8,1]) + (rA[2,5] * rMPC_Lambda[8,2]) + (rA[3,5] * rMPC_Lambda[8,3]) + (rA[4,5] * rMPC_Lambda[8,4]) + (rA[5,5] * rMPC_Lambda[8,5]) + (rA[6,5] * rMPC_Lambda[8,6]) + (rA[7,5] * rMPC_Lambda[8,7]) + (rA[8,5] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[7,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[8,1]) + (rA[2,6] * rMPC_Lambda[8,2]) + (rA[3,6] * rMPC_Lambda[8,3]) + (rA[4,6] * rMPC_Lambda[8,4]) + (rA[5,6] * rMPC_Lambda[8,5]) + (rA[6,6] * rMPC_Lambda[8,6]) + (rA[7,6] * rMPC_Lambda[8,7]) + (rA[8,6] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[7,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[8,1]) + (rA[2,7] * rMPC_Lambda[8,2]) + (rA[3,7] * rMPC_Lambda[8,3]) + (rA[4,7] * rMPC_Lambda[8,4]) + (rA[5,7] * rMPC_Lambda[8,5]) + (rA[6,7] * rMPC_Lambda[8,6]) + (rA[7,7] * rMPC_Lambda[8,7]) + (rA[8,7] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[7,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[8,1]) + (rA[2,8] * rMPC_Lambda[8,2]) + (rA[3,8] * rMPC_Lambda[8,3]) + (rA[4,8] * rMPC_Lambda[8,4]) + (rA[5,8] * rMPC_Lambda[8,5]) + (rA[6,8] * rMPC_Lambda[8,6]) + (rA[7,8] * rMPC_Lambda[8,7]) + (rA[8,8] * rMPC_Lambda[8,8]));
    (* --- Backward Adjoint Step k = 6 --- *)
    rMPC_GradU[6,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[6,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[6,1] - rMPC_U_Seq[5,1]) - (rMPC_U_Seq[7,1] - rMPC_U_Seq[6,1]))) + ((rB[1,1] * rMPC_Lambda[7,1]) + (rB[2,1] * rMPC_Lambda[7,2]) + (rB[3,1] * rMPC_Lambda[7,3]) + (rB[4,1] * rMPC_Lambda[7,4]) + (rB[5,1] * rMPC_Lambda[7,5]) + (rB[6,1] * rMPC_Lambda[7,6]) + (rB[7,1] * rMPC_Lambda[7,7]) + (rB[8,1] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[6,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[6,2] - rMPC_U_Seq[5,2]) - (rMPC_U_Seq[7,2] - rMPC_U_Seq[6,2]))) + ((rB[1,2] * rMPC_Lambda[7,1]) + (rB[2,2] * rMPC_Lambda[7,2]) + (rB[3,2] * rMPC_Lambda[7,3]) + (rB[4,2] * rMPC_Lambda[7,4]) + (rB[5,2] * rMPC_Lambda[7,5]) + (rB[6,2] * rMPC_Lambda[7,6]) + (rB[7,2] * rMPC_Lambda[7,7]) + (rB[8,2] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[6,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[6,3] - rMPC_U_Seq[5,3]) - (rMPC_U_Seq[7,3] - rMPC_U_Seq[6,3]))) + ((rB[1,3] * rMPC_Lambda[7,1]) + (rB[2,3] * rMPC_Lambda[7,2]) + (rB[3,3] * rMPC_Lambda[7,3]) + (rB[4,3] * rMPC_Lambda[7,4]) + (rB[5,3] * rMPC_Lambda[7,5]) + (rB[6,3] * rMPC_Lambda[7,6]) + (rB[7,3] * rMPC_Lambda[7,7]) + (rB[8,3] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[6,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[6,4] - rMPC_U_Seq[5,4]) - (rMPC_U_Seq[7,4] - rMPC_U_Seq[6,4]))) + ((rB[1,4] * rMPC_Lambda[7,1]) + (rB[2,4] * rMPC_Lambda[7,2]) + (rB[3,4] * rMPC_Lambda[7,3]) + (rB[4,4] * rMPC_Lambda[7,4]) + (rB[5,4] * rMPC_Lambda[7,5]) + (rB[6,4] * rMPC_Lambda[7,6]) + (rB[7,4] * rMPC_Lambda[7,7]) + (rB[8,4] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[6,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[6,5] - rMPC_U_Seq[5,5]) - (rMPC_U_Seq[7,5] - rMPC_U_Seq[6,5]))) + ((rB[1,5] * rMPC_Lambda[7,1]) + (rB[2,5] * rMPC_Lambda[7,2]) + (rB[3,5] * rMPC_Lambda[7,3]) + (rB[4,5] * rMPC_Lambda[7,4]) + (rB[5,5] * rMPC_Lambda[7,5]) + (rB[6,5] * rMPC_Lambda[7,6]) + (rB[7,5] * rMPC_Lambda[7,7]) + (rB[8,5] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[6,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[6,6] - rMPC_U_Seq[5,6]) - (rMPC_U_Seq[7,6] - rMPC_U_Seq[6,6]))) + ((rB[1,6] * rMPC_Lambda[7,1]) + (rB[2,6] * rMPC_Lambda[7,2]) + (rB[3,6] * rMPC_Lambda[7,3]) + (rB[4,6] * rMPC_Lambda[7,4]) + (rB[5,6] * rMPC_Lambda[7,5]) + (rB[6,6] * rMPC_Lambda[7,6]) + (rB[7,6] * rMPC_Lambda[7,7]) + (rB[8,6] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[6,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[7,1]) + (rA[2,1] * rMPC_Lambda[7,2]) + (rA[3,1] * rMPC_Lambda[7,3]) + (rA[4,1] * rMPC_Lambda[7,4]) + (rA[5,1] * rMPC_Lambda[7,5]) + (rA[6,1] * rMPC_Lambda[7,6]) + (rA[7,1] * rMPC_Lambda[7,7]) + (rA[8,1] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[6,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[7,1]) + (rA[2,2] * rMPC_Lambda[7,2]) + (rA[3,2] * rMPC_Lambda[7,3]) + (rA[4,2] * rMPC_Lambda[7,4]) + (rA[5,2] * rMPC_Lambda[7,5]) + (rA[6,2] * rMPC_Lambda[7,6]) + (rA[7,2] * rMPC_Lambda[7,7]) + (rA[8,2] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[6,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[7,1]) + (rA[2,3] * rMPC_Lambda[7,2]) + (rA[3,3] * rMPC_Lambda[7,3]) + (rA[4,3] * rMPC_Lambda[7,4]) + (rA[5,3] * rMPC_Lambda[7,5]) + (rA[6,3] * rMPC_Lambda[7,6]) + (rA[7,3] * rMPC_Lambda[7,7]) + (rA[8,3] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[6,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[7,1]) + (rA[2,4] * rMPC_Lambda[7,2]) + (rA[3,4] * rMPC_Lambda[7,3]) + (rA[4,4] * rMPC_Lambda[7,4]) + (rA[5,4] * rMPC_Lambda[7,5]) + (rA[6,4] * rMPC_Lambda[7,6]) + (rA[7,4] * rMPC_Lambda[7,7]) + (rA[8,4] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[6,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[7,1]) + (rA[2,5] * rMPC_Lambda[7,2]) + (rA[3,5] * rMPC_Lambda[7,3]) + (rA[4,5] * rMPC_Lambda[7,4]) + (rA[5,5] * rMPC_Lambda[7,5]) + (rA[6,5] * rMPC_Lambda[7,6]) + (rA[7,5] * rMPC_Lambda[7,7]) + (rA[8,5] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[6,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[7,1]) + (rA[2,6] * rMPC_Lambda[7,2]) + (rA[3,6] * rMPC_Lambda[7,3]) + (rA[4,6] * rMPC_Lambda[7,4]) + (rA[5,6] * rMPC_Lambda[7,5]) + (rA[6,6] * rMPC_Lambda[7,6]) + (rA[7,6] * rMPC_Lambda[7,7]) + (rA[8,6] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[6,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[7,1]) + (rA[2,7] * rMPC_Lambda[7,2]) + (rA[3,7] * rMPC_Lambda[7,3]) + (rA[4,7] * rMPC_Lambda[7,4]) + (rA[5,7] * rMPC_Lambda[7,5]) + (rA[6,7] * rMPC_Lambda[7,6]) + (rA[7,7] * rMPC_Lambda[7,7]) + (rA[8,7] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[6,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[7,1]) + (rA[2,8] * rMPC_Lambda[7,2]) + (rA[3,8] * rMPC_Lambda[7,3]) + (rA[4,8] * rMPC_Lambda[7,4]) + (rA[5,8] * rMPC_Lambda[7,5]) + (rA[6,8] * rMPC_Lambda[7,6]) + (rA[7,8] * rMPC_Lambda[7,7]) + (rA[8,8] * rMPC_Lambda[7,8]));
    (* --- Backward Adjoint Step k = 5 --- *)
    rMPC_GradU[5,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[5,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[5,1] - rMPC_U_Seq[4,1]) - (rMPC_U_Seq[6,1] - rMPC_U_Seq[5,1]))) + ((rB[1,1] * rMPC_Lambda[6,1]) + (rB[2,1] * rMPC_Lambda[6,2]) + (rB[3,1] * rMPC_Lambda[6,3]) + (rB[4,1] * rMPC_Lambda[6,4]) + (rB[5,1] * rMPC_Lambda[6,5]) + (rB[6,1] * rMPC_Lambda[6,6]) + (rB[7,1] * rMPC_Lambda[6,7]) + (rB[8,1] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[5,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[5,2] - rMPC_U_Seq[4,2]) - (rMPC_U_Seq[6,2] - rMPC_U_Seq[5,2]))) + ((rB[1,2] * rMPC_Lambda[6,1]) + (rB[2,2] * rMPC_Lambda[6,2]) + (rB[3,2] * rMPC_Lambda[6,3]) + (rB[4,2] * rMPC_Lambda[6,4]) + (rB[5,2] * rMPC_Lambda[6,5]) + (rB[6,2] * rMPC_Lambda[6,6]) + (rB[7,2] * rMPC_Lambda[6,7]) + (rB[8,2] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[5,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[5,3] - rMPC_U_Seq[4,3]) - (rMPC_U_Seq[6,3] - rMPC_U_Seq[5,3]))) + ((rB[1,3] * rMPC_Lambda[6,1]) + (rB[2,3] * rMPC_Lambda[6,2]) + (rB[3,3] * rMPC_Lambda[6,3]) + (rB[4,3] * rMPC_Lambda[6,4]) + (rB[5,3] * rMPC_Lambda[6,5]) + (rB[6,3] * rMPC_Lambda[6,6]) + (rB[7,3] * rMPC_Lambda[6,7]) + (rB[8,3] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[5,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[5,4] - rMPC_U_Seq[4,4]) - (rMPC_U_Seq[6,4] - rMPC_U_Seq[5,4]))) + ((rB[1,4] * rMPC_Lambda[6,1]) + (rB[2,4] * rMPC_Lambda[6,2]) + (rB[3,4] * rMPC_Lambda[6,3]) + (rB[4,4] * rMPC_Lambda[6,4]) + (rB[5,4] * rMPC_Lambda[6,5]) + (rB[6,4] * rMPC_Lambda[6,6]) + (rB[7,4] * rMPC_Lambda[6,7]) + (rB[8,4] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[5,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[5,5] - rMPC_U_Seq[4,5]) - (rMPC_U_Seq[6,5] - rMPC_U_Seq[5,5]))) + ((rB[1,5] * rMPC_Lambda[6,1]) + (rB[2,5] * rMPC_Lambda[6,2]) + (rB[3,5] * rMPC_Lambda[6,3]) + (rB[4,5] * rMPC_Lambda[6,4]) + (rB[5,5] * rMPC_Lambda[6,5]) + (rB[6,5] * rMPC_Lambda[6,6]) + (rB[7,5] * rMPC_Lambda[6,7]) + (rB[8,5] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[5,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[5,6] - rMPC_U_Seq[4,6]) - (rMPC_U_Seq[6,6] - rMPC_U_Seq[5,6]))) + ((rB[1,6] * rMPC_Lambda[6,1]) + (rB[2,6] * rMPC_Lambda[6,2]) + (rB[3,6] * rMPC_Lambda[6,3]) + (rB[4,6] * rMPC_Lambda[6,4]) + (rB[5,6] * rMPC_Lambda[6,5]) + (rB[6,6] * rMPC_Lambda[6,6]) + (rB[7,6] * rMPC_Lambda[6,7]) + (rB[8,6] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[5,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[6,1]) + (rA[2,1] * rMPC_Lambda[6,2]) + (rA[3,1] * rMPC_Lambda[6,3]) + (rA[4,1] * rMPC_Lambda[6,4]) + (rA[5,1] * rMPC_Lambda[6,5]) + (rA[6,1] * rMPC_Lambda[6,6]) + (rA[7,1] * rMPC_Lambda[6,7]) + (rA[8,1] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[5,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[6,1]) + (rA[2,2] * rMPC_Lambda[6,2]) + (rA[3,2] * rMPC_Lambda[6,3]) + (rA[4,2] * rMPC_Lambda[6,4]) + (rA[5,2] * rMPC_Lambda[6,5]) + (rA[6,2] * rMPC_Lambda[6,6]) + (rA[7,2] * rMPC_Lambda[6,7]) + (rA[8,2] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[5,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[6,1]) + (rA[2,3] * rMPC_Lambda[6,2]) + (rA[3,3] * rMPC_Lambda[6,3]) + (rA[4,3] * rMPC_Lambda[6,4]) + (rA[5,3] * rMPC_Lambda[6,5]) + (rA[6,3] * rMPC_Lambda[6,6]) + (rA[7,3] * rMPC_Lambda[6,7]) + (rA[8,3] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[5,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[6,1]) + (rA[2,4] * rMPC_Lambda[6,2]) + (rA[3,4] * rMPC_Lambda[6,3]) + (rA[4,4] * rMPC_Lambda[6,4]) + (rA[5,4] * rMPC_Lambda[6,5]) + (rA[6,4] * rMPC_Lambda[6,6]) + (rA[7,4] * rMPC_Lambda[6,7]) + (rA[8,4] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[5,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[6,1]) + (rA[2,5] * rMPC_Lambda[6,2]) + (rA[3,5] * rMPC_Lambda[6,3]) + (rA[4,5] * rMPC_Lambda[6,4]) + (rA[5,5] * rMPC_Lambda[6,5]) + (rA[6,5] * rMPC_Lambda[6,6]) + (rA[7,5] * rMPC_Lambda[6,7]) + (rA[8,5] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[5,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[6,1]) + (rA[2,6] * rMPC_Lambda[6,2]) + (rA[3,6] * rMPC_Lambda[6,3]) + (rA[4,6] * rMPC_Lambda[6,4]) + (rA[5,6] * rMPC_Lambda[6,5]) + (rA[6,6] * rMPC_Lambda[6,6]) + (rA[7,6] * rMPC_Lambda[6,7]) + (rA[8,6] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[5,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[6,1]) + (rA[2,7] * rMPC_Lambda[6,2]) + (rA[3,7] * rMPC_Lambda[6,3]) + (rA[4,7] * rMPC_Lambda[6,4]) + (rA[5,7] * rMPC_Lambda[6,5]) + (rA[6,7] * rMPC_Lambda[6,6]) + (rA[7,7] * rMPC_Lambda[6,7]) + (rA[8,7] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[5,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[6,1]) + (rA[2,8] * rMPC_Lambda[6,2]) + (rA[3,8] * rMPC_Lambda[6,3]) + (rA[4,8] * rMPC_Lambda[6,4]) + (rA[5,8] * rMPC_Lambda[6,5]) + (rA[6,8] * rMPC_Lambda[6,6]) + (rA[7,8] * rMPC_Lambda[6,7]) + (rA[8,8] * rMPC_Lambda[6,8]));
    (* --- Backward Adjoint Step k = 4 --- *)
    rMPC_GradU[4,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[4,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[4,1] - rMPC_U_Seq[3,1]) - (rMPC_U_Seq[5,1] - rMPC_U_Seq[4,1]))) + ((rB[1,1] * rMPC_Lambda[5,1]) + (rB[2,1] * rMPC_Lambda[5,2]) + (rB[3,1] * rMPC_Lambda[5,3]) + (rB[4,1] * rMPC_Lambda[5,4]) + (rB[5,1] * rMPC_Lambda[5,5]) + (rB[6,1] * rMPC_Lambda[5,6]) + (rB[7,1] * rMPC_Lambda[5,7]) + (rB[8,1] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[4,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[4,2] - rMPC_U_Seq[3,2]) - (rMPC_U_Seq[5,2] - rMPC_U_Seq[4,2]))) + ((rB[1,2] * rMPC_Lambda[5,1]) + (rB[2,2] * rMPC_Lambda[5,2]) + (rB[3,2] * rMPC_Lambda[5,3]) + (rB[4,2] * rMPC_Lambda[5,4]) + (rB[5,2] * rMPC_Lambda[5,5]) + (rB[6,2] * rMPC_Lambda[5,6]) + (rB[7,2] * rMPC_Lambda[5,7]) + (rB[8,2] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[4,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[4,3] - rMPC_U_Seq[3,3]) - (rMPC_U_Seq[5,3] - rMPC_U_Seq[4,3]))) + ((rB[1,3] * rMPC_Lambda[5,1]) + (rB[2,3] * rMPC_Lambda[5,2]) + (rB[3,3] * rMPC_Lambda[5,3]) + (rB[4,3] * rMPC_Lambda[5,4]) + (rB[5,3] * rMPC_Lambda[5,5]) + (rB[6,3] * rMPC_Lambda[5,6]) + (rB[7,3] * rMPC_Lambda[5,7]) + (rB[8,3] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[4,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[4,4] - rMPC_U_Seq[3,4]) - (rMPC_U_Seq[5,4] - rMPC_U_Seq[4,4]))) + ((rB[1,4] * rMPC_Lambda[5,1]) + (rB[2,4] * rMPC_Lambda[5,2]) + (rB[3,4] * rMPC_Lambda[5,3]) + (rB[4,4] * rMPC_Lambda[5,4]) + (rB[5,4] * rMPC_Lambda[5,5]) + (rB[6,4] * rMPC_Lambda[5,6]) + (rB[7,4] * rMPC_Lambda[5,7]) + (rB[8,4] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[4,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[4,5] - rMPC_U_Seq[3,5]) - (rMPC_U_Seq[5,5] - rMPC_U_Seq[4,5]))) + ((rB[1,5] * rMPC_Lambda[5,1]) + (rB[2,5] * rMPC_Lambda[5,2]) + (rB[3,5] * rMPC_Lambda[5,3]) + (rB[4,5] * rMPC_Lambda[5,4]) + (rB[5,5] * rMPC_Lambda[5,5]) + (rB[6,5] * rMPC_Lambda[5,6]) + (rB[7,5] * rMPC_Lambda[5,7]) + (rB[8,5] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[4,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[4,6] - rMPC_U_Seq[3,6]) - (rMPC_U_Seq[5,6] - rMPC_U_Seq[4,6]))) + ((rB[1,6] * rMPC_Lambda[5,1]) + (rB[2,6] * rMPC_Lambda[5,2]) + (rB[3,6] * rMPC_Lambda[5,3]) + (rB[4,6] * rMPC_Lambda[5,4]) + (rB[5,6] * rMPC_Lambda[5,5]) + (rB[6,6] * rMPC_Lambda[5,6]) + (rB[7,6] * rMPC_Lambda[5,7]) + (rB[8,6] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[4,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[5,1]) + (rA[2,1] * rMPC_Lambda[5,2]) + (rA[3,1] * rMPC_Lambda[5,3]) + (rA[4,1] * rMPC_Lambda[5,4]) + (rA[5,1] * rMPC_Lambda[5,5]) + (rA[6,1] * rMPC_Lambda[5,6]) + (rA[7,1] * rMPC_Lambda[5,7]) + (rA[8,1] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[4,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[5,1]) + (rA[2,2] * rMPC_Lambda[5,2]) + (rA[3,2] * rMPC_Lambda[5,3]) + (rA[4,2] * rMPC_Lambda[5,4]) + (rA[5,2] * rMPC_Lambda[5,5]) + (rA[6,2] * rMPC_Lambda[5,6]) + (rA[7,2] * rMPC_Lambda[5,7]) + (rA[8,2] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[4,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[5,1]) + (rA[2,3] * rMPC_Lambda[5,2]) + (rA[3,3] * rMPC_Lambda[5,3]) + (rA[4,3] * rMPC_Lambda[5,4]) + (rA[5,3] * rMPC_Lambda[5,5]) + (rA[6,3] * rMPC_Lambda[5,6]) + (rA[7,3] * rMPC_Lambda[5,7]) + (rA[8,3] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[4,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[5,1]) + (rA[2,4] * rMPC_Lambda[5,2]) + (rA[3,4] * rMPC_Lambda[5,3]) + (rA[4,4] * rMPC_Lambda[5,4]) + (rA[5,4] * rMPC_Lambda[5,5]) + (rA[6,4] * rMPC_Lambda[5,6]) + (rA[7,4] * rMPC_Lambda[5,7]) + (rA[8,4] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[4,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[5,1]) + (rA[2,5] * rMPC_Lambda[5,2]) + (rA[3,5] * rMPC_Lambda[5,3]) + (rA[4,5] * rMPC_Lambda[5,4]) + (rA[5,5] * rMPC_Lambda[5,5]) + (rA[6,5] * rMPC_Lambda[5,6]) + (rA[7,5] * rMPC_Lambda[5,7]) + (rA[8,5] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[4,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[5,1]) + (rA[2,6] * rMPC_Lambda[5,2]) + (rA[3,6] * rMPC_Lambda[5,3]) + (rA[4,6] * rMPC_Lambda[5,4]) + (rA[5,6] * rMPC_Lambda[5,5]) + (rA[6,6] * rMPC_Lambda[5,6]) + (rA[7,6] * rMPC_Lambda[5,7]) + (rA[8,6] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[4,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[5,1]) + (rA[2,7] * rMPC_Lambda[5,2]) + (rA[3,7] * rMPC_Lambda[5,3]) + (rA[4,7] * rMPC_Lambda[5,4]) + (rA[5,7] * rMPC_Lambda[5,5]) + (rA[6,7] * rMPC_Lambda[5,6]) + (rA[7,7] * rMPC_Lambda[5,7]) + (rA[8,7] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[4,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[5,1]) + (rA[2,8] * rMPC_Lambda[5,2]) + (rA[3,8] * rMPC_Lambda[5,3]) + (rA[4,8] * rMPC_Lambda[5,4]) + (rA[5,8] * rMPC_Lambda[5,5]) + (rA[6,8] * rMPC_Lambda[5,6]) + (rA[7,8] * rMPC_Lambda[5,7]) + (rA[8,8] * rMPC_Lambda[5,8]));
    (* --- Backward Adjoint Step k = 3 --- *)
    rMPC_GradU[3,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[3,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[3,1] - rMPC_U_Seq[2,1]) - (rMPC_U_Seq[4,1] - rMPC_U_Seq[3,1]))) + ((rB[1,1] * rMPC_Lambda[4,1]) + (rB[2,1] * rMPC_Lambda[4,2]) + (rB[3,1] * rMPC_Lambda[4,3]) + (rB[4,1] * rMPC_Lambda[4,4]) + (rB[5,1] * rMPC_Lambda[4,5]) + (rB[6,1] * rMPC_Lambda[4,6]) + (rB[7,1] * rMPC_Lambda[4,7]) + (rB[8,1] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[3,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[3,2] - rMPC_U_Seq[2,2]) - (rMPC_U_Seq[4,2] - rMPC_U_Seq[3,2]))) + ((rB[1,2] * rMPC_Lambda[4,1]) + (rB[2,2] * rMPC_Lambda[4,2]) + (rB[3,2] * rMPC_Lambda[4,3]) + (rB[4,2] * rMPC_Lambda[4,4]) + (rB[5,2] * rMPC_Lambda[4,5]) + (rB[6,2] * rMPC_Lambda[4,6]) + (rB[7,2] * rMPC_Lambda[4,7]) + (rB[8,2] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[3,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[3,3] - rMPC_U_Seq[2,3]) - (rMPC_U_Seq[4,3] - rMPC_U_Seq[3,3]))) + ((rB[1,3] * rMPC_Lambda[4,1]) + (rB[2,3] * rMPC_Lambda[4,2]) + (rB[3,3] * rMPC_Lambda[4,3]) + (rB[4,3] * rMPC_Lambda[4,4]) + (rB[5,3] * rMPC_Lambda[4,5]) + (rB[6,3] * rMPC_Lambda[4,6]) + (rB[7,3] * rMPC_Lambda[4,7]) + (rB[8,3] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[3,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[3,4] - rMPC_U_Seq[2,4]) - (rMPC_U_Seq[4,4] - rMPC_U_Seq[3,4]))) + ((rB[1,4] * rMPC_Lambda[4,1]) + (rB[2,4] * rMPC_Lambda[4,2]) + (rB[3,4] * rMPC_Lambda[4,3]) + (rB[4,4] * rMPC_Lambda[4,4]) + (rB[5,4] * rMPC_Lambda[4,5]) + (rB[6,4] * rMPC_Lambda[4,6]) + (rB[7,4] * rMPC_Lambda[4,7]) + (rB[8,4] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[3,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[3,5] - rMPC_U_Seq[2,5]) - (rMPC_U_Seq[4,5] - rMPC_U_Seq[3,5]))) + ((rB[1,5] * rMPC_Lambda[4,1]) + (rB[2,5] * rMPC_Lambda[4,2]) + (rB[3,5] * rMPC_Lambda[4,3]) + (rB[4,5] * rMPC_Lambda[4,4]) + (rB[5,5] * rMPC_Lambda[4,5]) + (rB[6,5] * rMPC_Lambda[4,6]) + (rB[7,5] * rMPC_Lambda[4,7]) + (rB[8,5] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[3,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[3,6] - rMPC_U_Seq[2,6]) - (rMPC_U_Seq[4,6] - rMPC_U_Seq[3,6]))) + ((rB[1,6] * rMPC_Lambda[4,1]) + (rB[2,6] * rMPC_Lambda[4,2]) + (rB[3,6] * rMPC_Lambda[4,3]) + (rB[4,6] * rMPC_Lambda[4,4]) + (rB[5,6] * rMPC_Lambda[4,5]) + (rB[6,6] * rMPC_Lambda[4,6]) + (rB[7,6] * rMPC_Lambda[4,7]) + (rB[8,6] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[3,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[4,1]) + (rA[2,1] * rMPC_Lambda[4,2]) + (rA[3,1] * rMPC_Lambda[4,3]) + (rA[4,1] * rMPC_Lambda[4,4]) + (rA[5,1] * rMPC_Lambda[4,5]) + (rA[6,1] * rMPC_Lambda[4,6]) + (rA[7,1] * rMPC_Lambda[4,7]) + (rA[8,1] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[3,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[4,1]) + (rA[2,2] * rMPC_Lambda[4,2]) + (rA[3,2] * rMPC_Lambda[4,3]) + (rA[4,2] * rMPC_Lambda[4,4]) + (rA[5,2] * rMPC_Lambda[4,5]) + (rA[6,2] * rMPC_Lambda[4,6]) + (rA[7,2] * rMPC_Lambda[4,7]) + (rA[8,2] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[3,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[4,1]) + (rA[2,3] * rMPC_Lambda[4,2]) + (rA[3,3] * rMPC_Lambda[4,3]) + (rA[4,3] * rMPC_Lambda[4,4]) + (rA[5,3] * rMPC_Lambda[4,5]) + (rA[6,3] * rMPC_Lambda[4,6]) + (rA[7,3] * rMPC_Lambda[4,7]) + (rA[8,3] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[3,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[4,1]) + (rA[2,4] * rMPC_Lambda[4,2]) + (rA[3,4] * rMPC_Lambda[4,3]) + (rA[4,4] * rMPC_Lambda[4,4]) + (rA[5,4] * rMPC_Lambda[4,5]) + (rA[6,4] * rMPC_Lambda[4,6]) + (rA[7,4] * rMPC_Lambda[4,7]) + (rA[8,4] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[3,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[4,1]) + (rA[2,5] * rMPC_Lambda[4,2]) + (rA[3,5] * rMPC_Lambda[4,3]) + (rA[4,5] * rMPC_Lambda[4,4]) + (rA[5,5] * rMPC_Lambda[4,5]) + (rA[6,5] * rMPC_Lambda[4,6]) + (rA[7,5] * rMPC_Lambda[4,7]) + (rA[8,5] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[3,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[4,1]) + (rA[2,6] * rMPC_Lambda[4,2]) + (rA[3,6] * rMPC_Lambda[4,3]) + (rA[4,6] * rMPC_Lambda[4,4]) + (rA[5,6] * rMPC_Lambda[4,5]) + (rA[6,6] * rMPC_Lambda[4,6]) + (rA[7,6] * rMPC_Lambda[4,7]) + (rA[8,6] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[3,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[4,1]) + (rA[2,7] * rMPC_Lambda[4,2]) + (rA[3,7] * rMPC_Lambda[4,3]) + (rA[4,7] * rMPC_Lambda[4,4]) + (rA[5,7] * rMPC_Lambda[4,5]) + (rA[6,7] * rMPC_Lambda[4,6]) + (rA[7,7] * rMPC_Lambda[4,7]) + (rA[8,7] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[3,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[4,1]) + (rA[2,8] * rMPC_Lambda[4,2]) + (rA[3,8] * rMPC_Lambda[4,3]) + (rA[4,8] * rMPC_Lambda[4,4]) + (rA[5,8] * rMPC_Lambda[4,5]) + (rA[6,8] * rMPC_Lambda[4,6]) + (rA[7,8] * rMPC_Lambda[4,7]) + (rA[8,8] * rMPC_Lambda[4,8]));
    (* --- Backward Adjoint Step k = 2 --- *)
    rMPC_GradU[2,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[2,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[2,1] - rMPC_U_Seq[1,1]) - (rMPC_U_Seq[3,1] - rMPC_U_Seq[2,1]))) + ((rB[1,1] * rMPC_Lambda[3,1]) + (rB[2,1] * rMPC_Lambda[3,2]) + (rB[3,1] * rMPC_Lambda[3,3]) + (rB[4,1] * rMPC_Lambda[3,4]) + (rB[5,1] * rMPC_Lambda[3,5]) + (rB[6,1] * rMPC_Lambda[3,6]) + (rB[7,1] * rMPC_Lambda[3,7]) + (rB[8,1] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[2,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[2,2] - rMPC_U_Seq[1,2]) - (rMPC_U_Seq[3,2] - rMPC_U_Seq[2,2]))) + ((rB[1,2] * rMPC_Lambda[3,1]) + (rB[2,2] * rMPC_Lambda[3,2]) + (rB[3,2] * rMPC_Lambda[3,3]) + (rB[4,2] * rMPC_Lambda[3,4]) + (rB[5,2] * rMPC_Lambda[3,5]) + (rB[6,2] * rMPC_Lambda[3,6]) + (rB[7,2] * rMPC_Lambda[3,7]) + (rB[8,2] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[2,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[2,3] - rMPC_U_Seq[1,3]) - (rMPC_U_Seq[3,3] - rMPC_U_Seq[2,3]))) + ((rB[1,3] * rMPC_Lambda[3,1]) + (rB[2,3] * rMPC_Lambda[3,2]) + (rB[3,3] * rMPC_Lambda[3,3]) + (rB[4,3] * rMPC_Lambda[3,4]) + (rB[5,3] * rMPC_Lambda[3,5]) + (rB[6,3] * rMPC_Lambda[3,6]) + (rB[7,3] * rMPC_Lambda[3,7]) + (rB[8,3] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[2,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[2,4] - rMPC_U_Seq[1,4]) - (rMPC_U_Seq[3,4] - rMPC_U_Seq[2,4]))) + ((rB[1,4] * rMPC_Lambda[3,1]) + (rB[2,4] * rMPC_Lambda[3,2]) + (rB[3,4] * rMPC_Lambda[3,3]) + (rB[4,4] * rMPC_Lambda[3,4]) + (rB[5,4] * rMPC_Lambda[3,5]) + (rB[6,4] * rMPC_Lambda[3,6]) + (rB[7,4] * rMPC_Lambda[3,7]) + (rB[8,4] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[2,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[2,5] - rMPC_U_Seq[1,5]) - (rMPC_U_Seq[3,5] - rMPC_U_Seq[2,5]))) + ((rB[1,5] * rMPC_Lambda[3,1]) + (rB[2,5] * rMPC_Lambda[3,2]) + (rB[3,5] * rMPC_Lambda[3,3]) + (rB[4,5] * rMPC_Lambda[3,4]) + (rB[5,5] * rMPC_Lambda[3,5]) + (rB[6,5] * rMPC_Lambda[3,6]) + (rB[7,5] * rMPC_Lambda[3,7]) + (rB[8,5] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[2,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[2,6] - rMPC_U_Seq[1,6]) - (rMPC_U_Seq[3,6] - rMPC_U_Seq[2,6]))) + ((rB[1,6] * rMPC_Lambda[3,1]) + (rB[2,6] * rMPC_Lambda[3,2]) + (rB[3,6] * rMPC_Lambda[3,3]) + (rB[4,6] * rMPC_Lambda[3,4]) + (rB[5,6] * rMPC_Lambda[3,5]) + (rB[6,6] * rMPC_Lambda[3,6]) + (rB[7,6] * rMPC_Lambda[3,7]) + (rB[8,6] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[2,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[3,1]) + (rA[2,1] * rMPC_Lambda[3,2]) + (rA[3,1] * rMPC_Lambda[3,3]) + (rA[4,1] * rMPC_Lambda[3,4]) + (rA[5,1] * rMPC_Lambda[3,5]) + (rA[6,1] * rMPC_Lambda[3,6]) + (rA[7,1] * rMPC_Lambda[3,7]) + (rA[8,1] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[2,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[3,1]) + (rA[2,2] * rMPC_Lambda[3,2]) + (rA[3,2] * rMPC_Lambda[3,3]) + (rA[4,2] * rMPC_Lambda[3,4]) + (rA[5,2] * rMPC_Lambda[3,5]) + (rA[6,2] * rMPC_Lambda[3,6]) + (rA[7,2] * rMPC_Lambda[3,7]) + (rA[8,2] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[2,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[3,1]) + (rA[2,3] * rMPC_Lambda[3,2]) + (rA[3,3] * rMPC_Lambda[3,3]) + (rA[4,3] * rMPC_Lambda[3,4]) + (rA[5,3] * rMPC_Lambda[3,5]) + (rA[6,3] * rMPC_Lambda[3,6]) + (rA[7,3] * rMPC_Lambda[3,7]) + (rA[8,3] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[2,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[3,1]) + (rA[2,4] * rMPC_Lambda[3,2]) + (rA[3,4] * rMPC_Lambda[3,3]) + (rA[4,4] * rMPC_Lambda[3,4]) + (rA[5,4] * rMPC_Lambda[3,5]) + (rA[6,4] * rMPC_Lambda[3,6]) + (rA[7,4] * rMPC_Lambda[3,7]) + (rA[8,4] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[2,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[3,1]) + (rA[2,5] * rMPC_Lambda[3,2]) + (rA[3,5] * rMPC_Lambda[3,3]) + (rA[4,5] * rMPC_Lambda[3,4]) + (rA[5,5] * rMPC_Lambda[3,5]) + (rA[6,5] * rMPC_Lambda[3,6]) + (rA[7,5] * rMPC_Lambda[3,7]) + (rA[8,5] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[2,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[3,1]) + (rA[2,6] * rMPC_Lambda[3,2]) + (rA[3,6] * rMPC_Lambda[3,3]) + (rA[4,6] * rMPC_Lambda[3,4]) + (rA[5,6] * rMPC_Lambda[3,5]) + (rA[6,6] * rMPC_Lambda[3,6]) + (rA[7,6] * rMPC_Lambda[3,7]) + (rA[8,6] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[2,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[3,1]) + (rA[2,7] * rMPC_Lambda[3,2]) + (rA[3,7] * rMPC_Lambda[3,3]) + (rA[4,7] * rMPC_Lambda[3,4]) + (rA[5,7] * rMPC_Lambda[3,5]) + (rA[6,7] * rMPC_Lambda[3,6]) + (rA[7,7] * rMPC_Lambda[3,7]) + (rA[8,7] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[2,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[3,1]) + (rA[2,8] * rMPC_Lambda[3,2]) + (rA[3,8] * rMPC_Lambda[3,3]) + (rA[4,8] * rMPC_Lambda[3,4]) + (rA[5,8] * rMPC_Lambda[3,5]) + (rA[6,8] * rMPC_Lambda[3,6]) + (rA[7,8] * rMPC_Lambda[3,7]) + (rA[8,8] * rMPC_Lambda[3,8]));
    (* --- Backward Adjoint Step k = 1 --- *)
    rMPC_GradU[1,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[1,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[1,1] - rMPC_U_Seq[0,1]) - (rMPC_U_Seq[2,1] - rMPC_U_Seq[1,1]))) + ((rB[1,1] * rMPC_Lambda[2,1]) + (rB[2,1] * rMPC_Lambda[2,2]) + (rB[3,1] * rMPC_Lambda[2,3]) + (rB[4,1] * rMPC_Lambda[2,4]) + (rB[5,1] * rMPC_Lambda[2,5]) + (rB[6,1] * rMPC_Lambda[2,6]) + (rB[7,1] * rMPC_Lambda[2,7]) + (rB[8,1] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[1,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[1,2] - rMPC_U_Seq[0,2]) - (rMPC_U_Seq[2,2] - rMPC_U_Seq[1,2]))) + ((rB[1,2] * rMPC_Lambda[2,1]) + (rB[2,2] * rMPC_Lambda[2,2]) + (rB[3,2] * rMPC_Lambda[2,3]) + (rB[4,2] * rMPC_Lambda[2,4]) + (rB[5,2] * rMPC_Lambda[2,5]) + (rB[6,2] * rMPC_Lambda[2,6]) + (rB[7,2] * rMPC_Lambda[2,7]) + (rB[8,2] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[1,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[1,3] - rMPC_U_Seq[0,3]) - (rMPC_U_Seq[2,3] - rMPC_U_Seq[1,3]))) + ((rB[1,3] * rMPC_Lambda[2,1]) + (rB[2,3] * rMPC_Lambda[2,2]) + (rB[3,3] * rMPC_Lambda[2,3]) + (rB[4,3] * rMPC_Lambda[2,4]) + (rB[5,3] * rMPC_Lambda[2,5]) + (rB[6,3] * rMPC_Lambda[2,6]) + (rB[7,3] * rMPC_Lambda[2,7]) + (rB[8,3] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[1,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[1,4] - rMPC_U_Seq[0,4]) - (rMPC_U_Seq[2,4] - rMPC_U_Seq[1,4]))) + ((rB[1,4] * rMPC_Lambda[2,1]) + (rB[2,4] * rMPC_Lambda[2,2]) + (rB[3,4] * rMPC_Lambda[2,3]) + (rB[4,4] * rMPC_Lambda[2,4]) + (rB[5,4] * rMPC_Lambda[2,5]) + (rB[6,4] * rMPC_Lambda[2,6]) + (rB[7,4] * rMPC_Lambda[2,7]) + (rB[8,4] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[1,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[1,5] - rMPC_U_Seq[0,5]) - (rMPC_U_Seq[2,5] - rMPC_U_Seq[1,5]))) + ((rB[1,5] * rMPC_Lambda[2,1]) + (rB[2,5] * rMPC_Lambda[2,2]) + (rB[3,5] * rMPC_Lambda[2,3]) + (rB[4,5] * rMPC_Lambda[2,4]) + (rB[5,5] * rMPC_Lambda[2,5]) + (rB[6,5] * rMPC_Lambda[2,6]) + (rB[7,5] * rMPC_Lambda[2,7]) + (rB[8,5] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[1,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[1,6] - rMPC_U_Seq[0,6]) - (rMPC_U_Seq[2,6] - rMPC_U_Seq[1,6]))) + ((rB[1,6] * rMPC_Lambda[2,1]) + (rB[2,6] * rMPC_Lambda[2,2]) + (rB[3,6] * rMPC_Lambda[2,3]) + (rB[4,6] * rMPC_Lambda[2,4]) + (rB[5,6] * rMPC_Lambda[2,5]) + (rB[6,6] * rMPC_Lambda[2,6]) + (rB[7,6] * rMPC_Lambda[2,7]) + (rB[8,6] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[1,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[2,1]) + (rA[2,1] * rMPC_Lambda[2,2]) + (rA[3,1] * rMPC_Lambda[2,3]) + (rA[4,1] * rMPC_Lambda[2,4]) + (rA[5,1] * rMPC_Lambda[2,5]) + (rA[6,1] * rMPC_Lambda[2,6]) + (rA[7,1] * rMPC_Lambda[2,7]) + (rA[8,1] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[1,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[2,1]) + (rA[2,2] * rMPC_Lambda[2,2]) + (rA[3,2] * rMPC_Lambda[2,3]) + (rA[4,2] * rMPC_Lambda[2,4]) + (rA[5,2] * rMPC_Lambda[2,5]) + (rA[6,2] * rMPC_Lambda[2,6]) + (rA[7,2] * rMPC_Lambda[2,7]) + (rA[8,2] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[1,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[2,1]) + (rA[2,3] * rMPC_Lambda[2,2]) + (rA[3,3] * rMPC_Lambda[2,3]) + (rA[4,3] * rMPC_Lambda[2,4]) + (rA[5,3] * rMPC_Lambda[2,5]) + (rA[6,3] * rMPC_Lambda[2,6]) + (rA[7,3] * rMPC_Lambda[2,7]) + (rA[8,3] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[1,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[2,1]) + (rA[2,4] * rMPC_Lambda[2,2]) + (rA[3,4] * rMPC_Lambda[2,3]) + (rA[4,4] * rMPC_Lambda[2,4]) + (rA[5,4] * rMPC_Lambda[2,5]) + (rA[6,4] * rMPC_Lambda[2,6]) + (rA[7,4] * rMPC_Lambda[2,7]) + (rA[8,4] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[1,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[2,1]) + (rA[2,5] * rMPC_Lambda[2,2]) + (rA[3,5] * rMPC_Lambda[2,3]) + (rA[4,5] * rMPC_Lambda[2,4]) + (rA[5,5] * rMPC_Lambda[2,5]) + (rA[6,5] * rMPC_Lambda[2,6]) + (rA[7,5] * rMPC_Lambda[2,7]) + (rA[8,5] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[1,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[2,1]) + (rA[2,6] * rMPC_Lambda[2,2]) + (rA[3,6] * rMPC_Lambda[2,3]) + (rA[4,6] * rMPC_Lambda[2,4]) + (rA[5,6] * rMPC_Lambda[2,5]) + (rA[6,6] * rMPC_Lambda[2,6]) + (rA[7,6] * rMPC_Lambda[2,7]) + (rA[8,6] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[1,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[2,1]) + (rA[2,7] * rMPC_Lambda[2,2]) + (rA[3,7] * rMPC_Lambda[2,3]) + (rA[4,7] * rMPC_Lambda[2,4]) + (rA[5,7] * rMPC_Lambda[2,5]) + (rA[6,7] * rMPC_Lambda[2,6]) + (rA[7,7] * rMPC_Lambda[2,7]) + (rA[8,7] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[1,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[2,1]) + (rA[2,8] * rMPC_Lambda[2,2]) + (rA[3,8] * rMPC_Lambda[2,3]) + (rA[4,8] * rMPC_Lambda[2,4]) + (rA[5,8] * rMPC_Lambda[2,5]) + (rA[6,8] * rMPC_Lambda[2,6]) + (rA[7,8] * rMPC_Lambda[2,7]) + (rA[8,8] * rMPC_Lambda[2,8]));
    (* --- Backward Adjoint Step k = 0 --- *)
    rMPC_GradU[0,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[0,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[0,1] - rU_Applied[1]) - (rMPC_U_Seq[1,1] - rMPC_U_Seq[0,1]))) + ((rB[1,1] * rMPC_Lambda[1,1]) + (rB[2,1] * rMPC_Lambda[1,2]) + (rB[3,1] * rMPC_Lambda[1,3]) + (rB[4,1] * rMPC_Lambda[1,4]) + (rB[5,1] * rMPC_Lambda[1,5]) + (rB[6,1] * rMPC_Lambda[1,6]) + (rB[7,1] * rMPC_Lambda[1,7]) + (rB[8,1] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[0,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[0,2] - rU_Applied[2]) - (rMPC_U_Seq[1,2] - rMPC_U_Seq[0,2]))) + ((rB[1,2] * rMPC_Lambda[1,1]) + (rB[2,2] * rMPC_Lambda[1,2]) + (rB[3,2] * rMPC_Lambda[1,3]) + (rB[4,2] * rMPC_Lambda[1,4]) + (rB[5,2] * rMPC_Lambda[1,5]) + (rB[6,2] * rMPC_Lambda[1,6]) + (rB[7,2] * rMPC_Lambda[1,7]) + (rB[8,2] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[0,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[0,3] - rU_Applied[3]) - (rMPC_U_Seq[1,3] - rMPC_U_Seq[0,3]))) + ((rB[1,3] * rMPC_Lambda[1,1]) + (rB[2,3] * rMPC_Lambda[1,2]) + (rB[3,3] * rMPC_Lambda[1,3]) + (rB[4,3] * rMPC_Lambda[1,4]) + (rB[5,3] * rMPC_Lambda[1,5]) + (rB[6,3] * rMPC_Lambda[1,6]) + (rB[7,3] * rMPC_Lambda[1,7]) + (rB[8,3] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[0,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[0,4] - rU_Applied[4]) - (rMPC_U_Seq[1,4] - rMPC_U_Seq[0,4]))) + ((rB[1,4] * rMPC_Lambda[1,1]) + (rB[2,4] * rMPC_Lambda[1,2]) + (rB[3,4] * rMPC_Lambda[1,3]) + (rB[4,4] * rMPC_Lambda[1,4]) + (rB[5,4] * rMPC_Lambda[1,5]) + (rB[6,4] * rMPC_Lambda[1,6]) + (rB[7,4] * rMPC_Lambda[1,7]) + (rB[8,4] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[0,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[0,5] - rU_Applied[5]) - (rMPC_U_Seq[1,5] - rMPC_U_Seq[0,5]))) + ((rB[1,5] * rMPC_Lambda[1,1]) + (rB[2,5] * rMPC_Lambda[1,2]) + (rB[3,5] * rMPC_Lambda[1,3]) + (rB[4,5] * rMPC_Lambda[1,4]) + (rB[5,5] * rMPC_Lambda[1,5]) + (rB[6,5] * rMPC_Lambda[1,6]) + (rB[7,5] * rMPC_Lambda[1,7]) + (rB[8,5] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[0,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[0,6] - rU_Applied[6]) - (rMPC_U_Seq[1,6] - rMPC_U_Seq[0,6]))) + ((rB[1,6] * rMPC_Lambda[1,1]) + (rB[2,6] * rMPC_Lambda[1,2]) + (rB[3,6] * rMPC_Lambda[1,3]) + (rB[4,6] * rMPC_Lambda[1,4]) + (rB[5,6] * rMPC_Lambda[1,5]) + (rB[6,6] * rMPC_Lambda[1,6]) + (rB[7,6] * rMPC_Lambda[1,7]) + (rB[8,6] * rMPC_Lambda[1,8]));

    (* 3. Projected Gradient Descent Update & Box Saturation [u_min, u_max] *)
    rTmpVal := rMPC_U_Seq[0,1] - (rMPC_StepAlpha * rMPC_GradU[0,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[0,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[0,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[0,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,2] - (rMPC_StepAlpha * rMPC_GradU[0,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[0,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[0,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[0,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,3] - (rMPC_StepAlpha * rMPC_GradU[0,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[0,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[0,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[0,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,4] - (rMPC_StepAlpha * rMPC_GradU[0,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[0,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[0,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[0,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,5] - (rMPC_StepAlpha * rMPC_GradU[0,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[0,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[0,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[0,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,6] - (rMPC_StepAlpha * rMPC_GradU[0,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[0,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[0,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[0,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,1] - (rMPC_StepAlpha * rMPC_GradU[1,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[1,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[1,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[1,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,2] - (rMPC_StepAlpha * rMPC_GradU[1,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[1,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[1,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[1,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,3] - (rMPC_StepAlpha * rMPC_GradU[1,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[1,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[1,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[1,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,4] - (rMPC_StepAlpha * rMPC_GradU[1,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[1,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[1,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[1,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,5] - (rMPC_StepAlpha * rMPC_GradU[1,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[1,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[1,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[1,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,6] - (rMPC_StepAlpha * rMPC_GradU[1,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[1,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[1,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[1,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,1] - (rMPC_StepAlpha * rMPC_GradU[2,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[2,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[2,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[2,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,2] - (rMPC_StepAlpha * rMPC_GradU[2,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[2,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[2,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[2,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,3] - (rMPC_StepAlpha * rMPC_GradU[2,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[2,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[2,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[2,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,4] - (rMPC_StepAlpha * rMPC_GradU[2,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[2,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[2,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[2,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,5] - (rMPC_StepAlpha * rMPC_GradU[2,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[2,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[2,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[2,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,6] - (rMPC_StepAlpha * rMPC_GradU[2,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[2,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[2,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[2,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,1] - (rMPC_StepAlpha * rMPC_GradU[3,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[3,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[3,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[3,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,2] - (rMPC_StepAlpha * rMPC_GradU[3,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[3,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[3,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[3,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,3] - (rMPC_StepAlpha * rMPC_GradU[3,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[3,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[3,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[3,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,4] - (rMPC_StepAlpha * rMPC_GradU[3,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[3,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[3,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[3,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,5] - (rMPC_StepAlpha * rMPC_GradU[3,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[3,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[3,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[3,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,6] - (rMPC_StepAlpha * rMPC_GradU[3,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[3,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[3,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[3,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,1] - (rMPC_StepAlpha * rMPC_GradU[4,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[4,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[4,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[4,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,2] - (rMPC_StepAlpha * rMPC_GradU[4,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[4,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[4,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[4,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,3] - (rMPC_StepAlpha * rMPC_GradU[4,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[4,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[4,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[4,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,4] - (rMPC_StepAlpha * rMPC_GradU[4,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[4,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[4,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[4,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,5] - (rMPC_StepAlpha * rMPC_GradU[4,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[4,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[4,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[4,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,6] - (rMPC_StepAlpha * rMPC_GradU[4,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[4,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[4,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[4,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,1] - (rMPC_StepAlpha * rMPC_GradU[5,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[5,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[5,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[5,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,2] - (rMPC_StepAlpha * rMPC_GradU[5,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[5,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[5,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[5,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,3] - (rMPC_StepAlpha * rMPC_GradU[5,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[5,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[5,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[5,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,4] - (rMPC_StepAlpha * rMPC_GradU[5,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[5,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[5,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[5,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,5] - (rMPC_StepAlpha * rMPC_GradU[5,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[5,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[5,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[5,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,6] - (rMPC_StepAlpha * rMPC_GradU[5,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[5,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[5,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[5,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,1] - (rMPC_StepAlpha * rMPC_GradU[6,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[6,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[6,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[6,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,2] - (rMPC_StepAlpha * rMPC_GradU[6,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[6,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[6,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[6,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,3] - (rMPC_StepAlpha * rMPC_GradU[6,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[6,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[6,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[6,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,4] - (rMPC_StepAlpha * rMPC_GradU[6,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[6,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[6,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[6,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,5] - (rMPC_StepAlpha * rMPC_GradU[6,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[6,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[6,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[6,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,6] - (rMPC_StepAlpha * rMPC_GradU[6,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[6,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[6,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[6,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,1] - (rMPC_StepAlpha * rMPC_GradU[7,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[7,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[7,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[7,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,2] - (rMPC_StepAlpha * rMPC_GradU[7,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[7,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[7,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[7,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,3] - (rMPC_StepAlpha * rMPC_GradU[7,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[7,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[7,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[7,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,4] - (rMPC_StepAlpha * rMPC_GradU[7,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[7,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[7,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[7,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,5] - (rMPC_StepAlpha * rMPC_GradU[7,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[7,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[7,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[7,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,6] - (rMPC_StepAlpha * rMPC_GradU[7,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[7,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[7,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[7,6] := rTmpVal; END_IF;

    (* ==================================================================== *)
    (* MPC PGD SWEEP 2 OF 3: FORWARD ROLLOUT, ADJOINT BACKPROP & UPDATE   *)
    (* ==================================================================== *)
    (* 1. Unrolled Forward Dynamics x[k+1] = A*x[k] + B*u[k], k = 0..7 *)
    (* --- Horizon Step k = 0 -> 1 --- *)
    rMPC_X_Pred[1,1] := (rA[1,1] * rMPC_X_Pred[0,1]) + (rA[1,2] * rMPC_X_Pred[0,2]) + (rA[1,3] * rMPC_X_Pred[0,3]) + (rA[1,4] * rMPC_X_Pred[0,4]) + (rA[1,5] * rMPC_X_Pred[0,5]) + (rA[1,6] * rMPC_X_Pred[0,6]) + (rA[1,7] * rMPC_X_Pred[0,7]) + (rA[1,8] * rMPC_X_Pred[0,8]) + (rB[1,1] * rMPC_U_Seq[0,1]) + (rB[1,2] * rMPC_U_Seq[0,2]) + (rB[1,3] * rMPC_U_Seq[0,3]) + (rB[1,4] * rMPC_U_Seq[0,4]) + (rB[1,5] * rMPC_U_Seq[0,5]) + (rB[1,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,2] := (rA[2,1] * rMPC_X_Pred[0,1]) + (rA[2,2] * rMPC_X_Pred[0,2]) + (rA[2,3] * rMPC_X_Pred[0,3]) + (rA[2,4] * rMPC_X_Pred[0,4]) + (rA[2,5] * rMPC_X_Pred[0,5]) + (rA[2,6] * rMPC_X_Pred[0,6]) + (rA[2,7] * rMPC_X_Pred[0,7]) + (rA[2,8] * rMPC_X_Pred[0,8]) + (rB[2,1] * rMPC_U_Seq[0,1]) + (rB[2,2] * rMPC_U_Seq[0,2]) + (rB[2,3] * rMPC_U_Seq[0,3]) + (rB[2,4] * rMPC_U_Seq[0,4]) + (rB[2,5] * rMPC_U_Seq[0,5]) + (rB[2,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,3] := (rA[3,1] * rMPC_X_Pred[0,1]) + (rA[3,2] * rMPC_X_Pred[0,2]) + (rA[3,3] * rMPC_X_Pred[0,3]) + (rA[3,4] * rMPC_X_Pred[0,4]) + (rA[3,5] * rMPC_X_Pred[0,5]) + (rA[3,6] * rMPC_X_Pred[0,6]) + (rA[3,7] * rMPC_X_Pred[0,7]) + (rA[3,8] * rMPC_X_Pred[0,8]) + (rB[3,1] * rMPC_U_Seq[0,1]) + (rB[3,2] * rMPC_U_Seq[0,2]) + (rB[3,3] * rMPC_U_Seq[0,3]) + (rB[3,4] * rMPC_U_Seq[0,4]) + (rB[3,5] * rMPC_U_Seq[0,5]) + (rB[3,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,4] := (rA[4,1] * rMPC_X_Pred[0,1]) + (rA[4,2] * rMPC_X_Pred[0,2]) + (rA[4,3] * rMPC_X_Pred[0,3]) + (rA[4,4] * rMPC_X_Pred[0,4]) + (rA[4,5] * rMPC_X_Pred[0,5]) + (rA[4,6] * rMPC_X_Pred[0,6]) + (rA[4,7] * rMPC_X_Pred[0,7]) + (rA[4,8] * rMPC_X_Pred[0,8]) + (rB[4,1] * rMPC_U_Seq[0,1]) + (rB[4,2] * rMPC_U_Seq[0,2]) + (rB[4,3] * rMPC_U_Seq[0,3]) + (rB[4,4] * rMPC_U_Seq[0,4]) + (rB[4,5] * rMPC_U_Seq[0,5]) + (rB[4,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,5] := (rA[5,1] * rMPC_X_Pred[0,1]) + (rA[5,2] * rMPC_X_Pred[0,2]) + (rA[5,3] * rMPC_X_Pred[0,3]) + (rA[5,4] * rMPC_X_Pred[0,4]) + (rA[5,5] * rMPC_X_Pred[0,5]) + (rA[5,6] * rMPC_X_Pred[0,6]) + (rA[5,7] * rMPC_X_Pred[0,7]) + (rA[5,8] * rMPC_X_Pred[0,8]) + (rB[5,1] * rMPC_U_Seq[0,1]) + (rB[5,2] * rMPC_U_Seq[0,2]) + (rB[5,3] * rMPC_U_Seq[0,3]) + (rB[5,4] * rMPC_U_Seq[0,4]) + (rB[5,5] * rMPC_U_Seq[0,5]) + (rB[5,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,6] := (rA[6,1] * rMPC_X_Pred[0,1]) + (rA[6,2] * rMPC_X_Pred[0,2]) + (rA[6,3] * rMPC_X_Pred[0,3]) + (rA[6,4] * rMPC_X_Pred[0,4]) + (rA[6,5] * rMPC_X_Pred[0,5]) + (rA[6,6] * rMPC_X_Pred[0,6]) + (rA[6,7] * rMPC_X_Pred[0,7]) + (rA[6,8] * rMPC_X_Pred[0,8]) + (rB[6,1] * rMPC_U_Seq[0,1]) + (rB[6,2] * rMPC_U_Seq[0,2]) + (rB[6,3] * rMPC_U_Seq[0,3]) + (rB[6,4] * rMPC_U_Seq[0,4]) + (rB[6,5] * rMPC_U_Seq[0,5]) + (rB[6,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,7] := (rA[7,1] * rMPC_X_Pred[0,1]) + (rA[7,2] * rMPC_X_Pred[0,2]) + (rA[7,3] * rMPC_X_Pred[0,3]) + (rA[7,4] * rMPC_X_Pred[0,4]) + (rA[7,5] * rMPC_X_Pred[0,5]) + (rA[7,6] * rMPC_X_Pred[0,6]) + (rA[7,7] * rMPC_X_Pred[0,7]) + (rA[7,8] * rMPC_X_Pred[0,8]) + (rB[7,1] * rMPC_U_Seq[0,1]) + (rB[7,2] * rMPC_U_Seq[0,2]) + (rB[7,3] * rMPC_U_Seq[0,3]) + (rB[7,4] * rMPC_U_Seq[0,4]) + (rB[7,5] * rMPC_U_Seq[0,5]) + (rB[7,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,8] := (rA[8,1] * rMPC_X_Pred[0,1]) + (rA[8,2] * rMPC_X_Pred[0,2]) + (rA[8,3] * rMPC_X_Pred[0,3]) + (rA[8,4] * rMPC_X_Pred[0,4]) + (rA[8,5] * rMPC_X_Pred[0,5]) + (rA[8,6] * rMPC_X_Pred[0,6]) + (rA[8,7] * rMPC_X_Pred[0,7]) + (rA[8,8] * rMPC_X_Pred[0,8]) + (rB[8,1] * rMPC_U_Seq[0,1]) + (rB[8,2] * rMPC_U_Seq[0,2]) + (rB[8,3] * rMPC_U_Seq[0,3]) + (rB[8,4] * rMPC_U_Seq[0,4]) + (rB[8,5] * rMPC_U_Seq[0,5]) + (rB[8,6] * rMPC_U_Seq[0,6]);
    rMPC_StageCost[0] := (rMPC_Q[1] * (rMPC_X_Pred[0,1] - rX_Ref[1]) * (rMPC_X_Pred[0,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[0,2] - rX_Ref[2]) * (rMPC_X_Pred[0,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[0,3] - rX_Ref[3]) * (rMPC_X_Pred[0,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[0,4] - rX_Ref[4]) * (rMPC_X_Pred[0,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[0,5] - rX_Ref[5]) * (rMPC_X_Pred[0,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[0,6] - rX_Ref[6]) * (rMPC_X_Pred[0,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[0,7] - rX_Ref[7]) * (rMPC_X_Pred[0,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[0,8] - rX_Ref[8]) * (rMPC_X_Pred[0,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[0,1] - rU_Ref[1]) * (rMPC_U_Seq[0,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[0,2] - rU_Ref[2]) * (rMPC_U_Seq[0,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[0,3] - rU_Ref[3]) * (rMPC_U_Seq[0,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[0,4] - rU_Ref[4]) * (rMPC_U_Seq[0,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[0,5] - rU_Ref[5]) * (rMPC_U_Seq[0,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[0,6] - rU_Ref[6]) * (rMPC_U_Seq[0,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[0,1] - rU_Applied[1]) * (rMPC_U_Seq[0,1] - rU_Applied[1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[0,2] - rU_Applied[2]) * (rMPC_U_Seq[0,2] - rU_Applied[2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[0,3] - rU_Applied[3]) * (rMPC_U_Seq[0,3] - rU_Applied[3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[0,4] - rU_Applied[4]) * (rMPC_U_Seq[0,4] - rU_Applied[4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[0,5] - rU_Applied[5]) * (rMPC_U_Seq[0,5] - rU_Applied[5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[0,6] - rU_Applied[6]) * (rMPC_U_Seq[0,6] - rU_Applied[6]));
    (* --- Horizon Step k = 1 -> 2 --- *)
    rMPC_X_Pred[2,1] := (rA[1,1] * rMPC_X_Pred[1,1]) + (rA[1,2] * rMPC_X_Pred[1,2]) + (rA[1,3] * rMPC_X_Pred[1,3]) + (rA[1,4] * rMPC_X_Pred[1,4]) + (rA[1,5] * rMPC_X_Pred[1,5]) + (rA[1,6] * rMPC_X_Pred[1,6]) + (rA[1,7] * rMPC_X_Pred[1,7]) + (rA[1,8] * rMPC_X_Pred[1,8]) + (rB[1,1] * rMPC_U_Seq[1,1]) + (rB[1,2] * rMPC_U_Seq[1,2]) + (rB[1,3] * rMPC_U_Seq[1,3]) + (rB[1,4] * rMPC_U_Seq[1,4]) + (rB[1,5] * rMPC_U_Seq[1,5]) + (rB[1,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,2] := (rA[2,1] * rMPC_X_Pred[1,1]) + (rA[2,2] * rMPC_X_Pred[1,2]) + (rA[2,3] * rMPC_X_Pred[1,3]) + (rA[2,4] * rMPC_X_Pred[1,4]) + (rA[2,5] * rMPC_X_Pred[1,5]) + (rA[2,6] * rMPC_X_Pred[1,6]) + (rA[2,7] * rMPC_X_Pred[1,7]) + (rA[2,8] * rMPC_X_Pred[1,8]) + (rB[2,1] * rMPC_U_Seq[1,1]) + (rB[2,2] * rMPC_U_Seq[1,2]) + (rB[2,3] * rMPC_U_Seq[1,3]) + (rB[2,4] * rMPC_U_Seq[1,4]) + (rB[2,5] * rMPC_U_Seq[1,5]) + (rB[2,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,3] := (rA[3,1] * rMPC_X_Pred[1,1]) + (rA[3,2] * rMPC_X_Pred[1,2]) + (rA[3,3] * rMPC_X_Pred[1,3]) + (rA[3,4] * rMPC_X_Pred[1,4]) + (rA[3,5] * rMPC_X_Pred[1,5]) + (rA[3,6] * rMPC_X_Pred[1,6]) + (rA[3,7] * rMPC_X_Pred[1,7]) + (rA[3,8] * rMPC_X_Pred[1,8]) + (rB[3,1] * rMPC_U_Seq[1,1]) + (rB[3,2] * rMPC_U_Seq[1,2]) + (rB[3,3] * rMPC_U_Seq[1,3]) + (rB[3,4] * rMPC_U_Seq[1,4]) + (rB[3,5] * rMPC_U_Seq[1,5]) + (rB[3,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,4] := (rA[4,1] * rMPC_X_Pred[1,1]) + (rA[4,2] * rMPC_X_Pred[1,2]) + (rA[4,3] * rMPC_X_Pred[1,3]) + (rA[4,4] * rMPC_X_Pred[1,4]) + (rA[4,5] * rMPC_X_Pred[1,5]) + (rA[4,6] * rMPC_X_Pred[1,6]) + (rA[4,7] * rMPC_X_Pred[1,7]) + (rA[4,8] * rMPC_X_Pred[1,8]) + (rB[4,1] * rMPC_U_Seq[1,1]) + (rB[4,2] * rMPC_U_Seq[1,2]) + (rB[4,3] * rMPC_U_Seq[1,3]) + (rB[4,4] * rMPC_U_Seq[1,4]) + (rB[4,5] * rMPC_U_Seq[1,5]) + (rB[4,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,5] := (rA[5,1] * rMPC_X_Pred[1,1]) + (rA[5,2] * rMPC_X_Pred[1,2]) + (rA[5,3] * rMPC_X_Pred[1,3]) + (rA[5,4] * rMPC_X_Pred[1,4]) + (rA[5,5] * rMPC_X_Pred[1,5]) + (rA[5,6] * rMPC_X_Pred[1,6]) + (rA[5,7] * rMPC_X_Pred[1,7]) + (rA[5,8] * rMPC_X_Pred[1,8]) + (rB[5,1] * rMPC_U_Seq[1,1]) + (rB[5,2] * rMPC_U_Seq[1,2]) + (rB[5,3] * rMPC_U_Seq[1,3]) + (rB[5,4] * rMPC_U_Seq[1,4]) + (rB[5,5] * rMPC_U_Seq[1,5]) + (rB[5,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,6] := (rA[6,1] * rMPC_X_Pred[1,1]) + (rA[6,2] * rMPC_X_Pred[1,2]) + (rA[6,3] * rMPC_X_Pred[1,3]) + (rA[6,4] * rMPC_X_Pred[1,4]) + (rA[6,5] * rMPC_X_Pred[1,5]) + (rA[6,6] * rMPC_X_Pred[1,6]) + (rA[6,7] * rMPC_X_Pred[1,7]) + (rA[6,8] * rMPC_X_Pred[1,8]) + (rB[6,1] * rMPC_U_Seq[1,1]) + (rB[6,2] * rMPC_U_Seq[1,2]) + (rB[6,3] * rMPC_U_Seq[1,3]) + (rB[6,4] * rMPC_U_Seq[1,4]) + (rB[6,5] * rMPC_U_Seq[1,5]) + (rB[6,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,7] := (rA[7,1] * rMPC_X_Pred[1,1]) + (rA[7,2] * rMPC_X_Pred[1,2]) + (rA[7,3] * rMPC_X_Pred[1,3]) + (rA[7,4] * rMPC_X_Pred[1,4]) + (rA[7,5] * rMPC_X_Pred[1,5]) + (rA[7,6] * rMPC_X_Pred[1,6]) + (rA[7,7] * rMPC_X_Pred[1,7]) + (rA[7,8] * rMPC_X_Pred[1,8]) + (rB[7,1] * rMPC_U_Seq[1,1]) + (rB[7,2] * rMPC_U_Seq[1,2]) + (rB[7,3] * rMPC_U_Seq[1,3]) + (rB[7,4] * rMPC_U_Seq[1,4]) + (rB[7,5] * rMPC_U_Seq[1,5]) + (rB[7,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,8] := (rA[8,1] * rMPC_X_Pred[1,1]) + (rA[8,2] * rMPC_X_Pred[1,2]) + (rA[8,3] * rMPC_X_Pred[1,3]) + (rA[8,4] * rMPC_X_Pred[1,4]) + (rA[8,5] * rMPC_X_Pred[1,5]) + (rA[8,6] * rMPC_X_Pred[1,6]) + (rA[8,7] * rMPC_X_Pred[1,7]) + (rA[8,8] * rMPC_X_Pred[1,8]) + (rB[8,1] * rMPC_U_Seq[1,1]) + (rB[8,2] * rMPC_U_Seq[1,2]) + (rB[8,3] * rMPC_U_Seq[1,3]) + (rB[8,4] * rMPC_U_Seq[1,4]) + (rB[8,5] * rMPC_U_Seq[1,5]) + (rB[8,6] * rMPC_U_Seq[1,6]);
    rMPC_StageCost[1] := (rMPC_Q[1] * (rMPC_X_Pred[1,1] - rX_Ref[1]) * (rMPC_X_Pred[1,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[1,2] - rX_Ref[2]) * (rMPC_X_Pred[1,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[1,3] - rX_Ref[3]) * (rMPC_X_Pred[1,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[1,4] - rX_Ref[4]) * (rMPC_X_Pred[1,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[1,5] - rX_Ref[5]) * (rMPC_X_Pred[1,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[1,6] - rX_Ref[6]) * (rMPC_X_Pred[1,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[1,7] - rX_Ref[7]) * (rMPC_X_Pred[1,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[1,8] - rX_Ref[8]) * (rMPC_X_Pred[1,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[1,1] - rU_Ref[1]) * (rMPC_U_Seq[1,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[1,2] - rU_Ref[2]) * (rMPC_U_Seq[1,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[1,3] - rU_Ref[3]) * (rMPC_U_Seq[1,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[1,4] - rU_Ref[4]) * (rMPC_U_Seq[1,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[1,5] - rU_Ref[5]) * (rMPC_U_Seq[1,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[1,6] - rU_Ref[6]) * (rMPC_U_Seq[1,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[1,1] - rMPC_U_Seq[0,1]) * (rMPC_U_Seq[1,1] - rMPC_U_Seq[0,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[1,2] - rMPC_U_Seq[0,2]) * (rMPC_U_Seq[1,2] - rMPC_U_Seq[0,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[1,3] - rMPC_U_Seq[0,3]) * (rMPC_U_Seq[1,3] - rMPC_U_Seq[0,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[1,4] - rMPC_U_Seq[0,4]) * (rMPC_U_Seq[1,4] - rMPC_U_Seq[0,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[1,5] - rMPC_U_Seq[0,5]) * (rMPC_U_Seq[1,5] - rMPC_U_Seq[0,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[1,6] - rMPC_U_Seq[0,6]) * (rMPC_U_Seq[1,6] - rMPC_U_Seq[0,6]));
    (* --- Horizon Step k = 2 -> 3 --- *)
    rMPC_X_Pred[3,1] := (rA[1,1] * rMPC_X_Pred[2,1]) + (rA[1,2] * rMPC_X_Pred[2,2]) + (rA[1,3] * rMPC_X_Pred[2,3]) + (rA[1,4] * rMPC_X_Pred[2,4]) + (rA[1,5] * rMPC_X_Pred[2,5]) + (rA[1,6] * rMPC_X_Pred[2,6]) + (rA[1,7] * rMPC_X_Pred[2,7]) + (rA[1,8] * rMPC_X_Pred[2,8]) + (rB[1,1] * rMPC_U_Seq[2,1]) + (rB[1,2] * rMPC_U_Seq[2,2]) + (rB[1,3] * rMPC_U_Seq[2,3]) + (rB[1,4] * rMPC_U_Seq[2,4]) + (rB[1,5] * rMPC_U_Seq[2,5]) + (rB[1,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,2] := (rA[2,1] * rMPC_X_Pred[2,1]) + (rA[2,2] * rMPC_X_Pred[2,2]) + (rA[2,3] * rMPC_X_Pred[2,3]) + (rA[2,4] * rMPC_X_Pred[2,4]) + (rA[2,5] * rMPC_X_Pred[2,5]) + (rA[2,6] * rMPC_X_Pred[2,6]) + (rA[2,7] * rMPC_X_Pred[2,7]) + (rA[2,8] * rMPC_X_Pred[2,8]) + (rB[2,1] * rMPC_U_Seq[2,1]) + (rB[2,2] * rMPC_U_Seq[2,2]) + (rB[2,3] * rMPC_U_Seq[2,3]) + (rB[2,4] * rMPC_U_Seq[2,4]) + (rB[2,5] * rMPC_U_Seq[2,5]) + (rB[2,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,3] := (rA[3,1] * rMPC_X_Pred[2,1]) + (rA[3,2] * rMPC_X_Pred[2,2]) + (rA[3,3] * rMPC_X_Pred[2,3]) + (rA[3,4] * rMPC_X_Pred[2,4]) + (rA[3,5] * rMPC_X_Pred[2,5]) + (rA[3,6] * rMPC_X_Pred[2,6]) + (rA[3,7] * rMPC_X_Pred[2,7]) + (rA[3,8] * rMPC_X_Pred[2,8]) + (rB[3,1] * rMPC_U_Seq[2,1]) + (rB[3,2] * rMPC_U_Seq[2,2]) + (rB[3,3] * rMPC_U_Seq[2,3]) + (rB[3,4] * rMPC_U_Seq[2,4]) + (rB[3,5] * rMPC_U_Seq[2,5]) + (rB[3,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,4] := (rA[4,1] * rMPC_X_Pred[2,1]) + (rA[4,2] * rMPC_X_Pred[2,2]) + (rA[4,3] * rMPC_X_Pred[2,3]) + (rA[4,4] * rMPC_X_Pred[2,4]) + (rA[4,5] * rMPC_X_Pred[2,5]) + (rA[4,6] * rMPC_X_Pred[2,6]) + (rA[4,7] * rMPC_X_Pred[2,7]) + (rA[4,8] * rMPC_X_Pred[2,8]) + (rB[4,1] * rMPC_U_Seq[2,1]) + (rB[4,2] * rMPC_U_Seq[2,2]) + (rB[4,3] * rMPC_U_Seq[2,3]) + (rB[4,4] * rMPC_U_Seq[2,4]) + (rB[4,5] * rMPC_U_Seq[2,5]) + (rB[4,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,5] := (rA[5,1] * rMPC_X_Pred[2,1]) + (rA[5,2] * rMPC_X_Pred[2,2]) + (rA[5,3] * rMPC_X_Pred[2,3]) + (rA[5,4] * rMPC_X_Pred[2,4]) + (rA[5,5] * rMPC_X_Pred[2,5]) + (rA[5,6] * rMPC_X_Pred[2,6]) + (rA[5,7] * rMPC_X_Pred[2,7]) + (rA[5,8] * rMPC_X_Pred[2,8]) + (rB[5,1] * rMPC_U_Seq[2,1]) + (rB[5,2] * rMPC_U_Seq[2,2]) + (rB[5,3] * rMPC_U_Seq[2,3]) + (rB[5,4] * rMPC_U_Seq[2,4]) + (rB[5,5] * rMPC_U_Seq[2,5]) + (rB[5,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,6] := (rA[6,1] * rMPC_X_Pred[2,1]) + (rA[6,2] * rMPC_X_Pred[2,2]) + (rA[6,3] * rMPC_X_Pred[2,3]) + (rA[6,4] * rMPC_X_Pred[2,4]) + (rA[6,5] * rMPC_X_Pred[2,5]) + (rA[6,6] * rMPC_X_Pred[2,6]) + (rA[6,7] * rMPC_X_Pred[2,7]) + (rA[6,8] * rMPC_X_Pred[2,8]) + (rB[6,1] * rMPC_U_Seq[2,1]) + (rB[6,2] * rMPC_U_Seq[2,2]) + (rB[6,3] * rMPC_U_Seq[2,3]) + (rB[6,4] * rMPC_U_Seq[2,4]) + (rB[6,5] * rMPC_U_Seq[2,5]) + (rB[6,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,7] := (rA[7,1] * rMPC_X_Pred[2,1]) + (rA[7,2] * rMPC_X_Pred[2,2]) + (rA[7,3] * rMPC_X_Pred[2,3]) + (rA[7,4] * rMPC_X_Pred[2,4]) + (rA[7,5] * rMPC_X_Pred[2,5]) + (rA[7,6] * rMPC_X_Pred[2,6]) + (rA[7,7] * rMPC_X_Pred[2,7]) + (rA[7,8] * rMPC_X_Pred[2,8]) + (rB[7,1] * rMPC_U_Seq[2,1]) + (rB[7,2] * rMPC_U_Seq[2,2]) + (rB[7,3] * rMPC_U_Seq[2,3]) + (rB[7,4] * rMPC_U_Seq[2,4]) + (rB[7,5] * rMPC_U_Seq[2,5]) + (rB[7,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,8] := (rA[8,1] * rMPC_X_Pred[2,1]) + (rA[8,2] * rMPC_X_Pred[2,2]) + (rA[8,3] * rMPC_X_Pred[2,3]) + (rA[8,4] * rMPC_X_Pred[2,4]) + (rA[8,5] * rMPC_X_Pred[2,5]) + (rA[8,6] * rMPC_X_Pred[2,6]) + (rA[8,7] * rMPC_X_Pred[2,7]) + (rA[8,8] * rMPC_X_Pred[2,8]) + (rB[8,1] * rMPC_U_Seq[2,1]) + (rB[8,2] * rMPC_U_Seq[2,2]) + (rB[8,3] * rMPC_U_Seq[2,3]) + (rB[8,4] * rMPC_U_Seq[2,4]) + (rB[8,5] * rMPC_U_Seq[2,5]) + (rB[8,6] * rMPC_U_Seq[2,6]);
    rMPC_StageCost[2] := (rMPC_Q[1] * (rMPC_X_Pred[2,1] - rX_Ref[1]) * (rMPC_X_Pred[2,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[2,2] - rX_Ref[2]) * (rMPC_X_Pred[2,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[2,3] - rX_Ref[3]) * (rMPC_X_Pred[2,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[2,4] - rX_Ref[4]) * (rMPC_X_Pred[2,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[2,5] - rX_Ref[5]) * (rMPC_X_Pred[2,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[2,6] - rX_Ref[6]) * (rMPC_X_Pred[2,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[2,7] - rX_Ref[7]) * (rMPC_X_Pred[2,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[2,8] - rX_Ref[8]) * (rMPC_X_Pred[2,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[2,1] - rU_Ref[1]) * (rMPC_U_Seq[2,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[2,2] - rU_Ref[2]) * (rMPC_U_Seq[2,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[2,3] - rU_Ref[3]) * (rMPC_U_Seq[2,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[2,4] - rU_Ref[4]) * (rMPC_U_Seq[2,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[2,5] - rU_Ref[5]) * (rMPC_U_Seq[2,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[2,6] - rU_Ref[6]) * (rMPC_U_Seq[2,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[2,1] - rMPC_U_Seq[1,1]) * (rMPC_U_Seq[2,1] - rMPC_U_Seq[1,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[2,2] - rMPC_U_Seq[1,2]) * (rMPC_U_Seq[2,2] - rMPC_U_Seq[1,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[2,3] - rMPC_U_Seq[1,3]) * (rMPC_U_Seq[2,3] - rMPC_U_Seq[1,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[2,4] - rMPC_U_Seq[1,4]) * (rMPC_U_Seq[2,4] - rMPC_U_Seq[1,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[2,5] - rMPC_U_Seq[1,5]) * (rMPC_U_Seq[2,5] - rMPC_U_Seq[1,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[2,6] - rMPC_U_Seq[1,6]) * (rMPC_U_Seq[2,6] - rMPC_U_Seq[1,6]));
    (* --- Horizon Step k = 3 -> 4 --- *)
    rMPC_X_Pred[4,1] := (rA[1,1] * rMPC_X_Pred[3,1]) + (rA[1,2] * rMPC_X_Pred[3,2]) + (rA[1,3] * rMPC_X_Pred[3,3]) + (rA[1,4] * rMPC_X_Pred[3,4]) + (rA[1,5] * rMPC_X_Pred[3,5]) + (rA[1,6] * rMPC_X_Pred[3,6]) + (rA[1,7] * rMPC_X_Pred[3,7]) + (rA[1,8] * rMPC_X_Pred[3,8]) + (rB[1,1] * rMPC_U_Seq[3,1]) + (rB[1,2] * rMPC_U_Seq[3,2]) + (rB[1,3] * rMPC_U_Seq[3,3]) + (rB[1,4] * rMPC_U_Seq[3,4]) + (rB[1,5] * rMPC_U_Seq[3,5]) + (rB[1,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,2] := (rA[2,1] * rMPC_X_Pred[3,1]) + (rA[2,2] * rMPC_X_Pred[3,2]) + (rA[2,3] * rMPC_X_Pred[3,3]) + (rA[2,4] * rMPC_X_Pred[3,4]) + (rA[2,5] * rMPC_X_Pred[3,5]) + (rA[2,6] * rMPC_X_Pred[3,6]) + (rA[2,7] * rMPC_X_Pred[3,7]) + (rA[2,8] * rMPC_X_Pred[3,8]) + (rB[2,1] * rMPC_U_Seq[3,1]) + (rB[2,2] * rMPC_U_Seq[3,2]) + (rB[2,3] * rMPC_U_Seq[3,3]) + (rB[2,4] * rMPC_U_Seq[3,4]) + (rB[2,5] * rMPC_U_Seq[3,5]) + (rB[2,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,3] := (rA[3,1] * rMPC_X_Pred[3,1]) + (rA[3,2] * rMPC_X_Pred[3,2]) + (rA[3,3] * rMPC_X_Pred[3,3]) + (rA[3,4] * rMPC_X_Pred[3,4]) + (rA[3,5] * rMPC_X_Pred[3,5]) + (rA[3,6] * rMPC_X_Pred[3,6]) + (rA[3,7] * rMPC_X_Pred[3,7]) + (rA[3,8] * rMPC_X_Pred[3,8]) + (rB[3,1] * rMPC_U_Seq[3,1]) + (rB[3,2] * rMPC_U_Seq[3,2]) + (rB[3,3] * rMPC_U_Seq[3,3]) + (rB[3,4] * rMPC_U_Seq[3,4]) + (rB[3,5] * rMPC_U_Seq[3,5]) + (rB[3,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,4] := (rA[4,1] * rMPC_X_Pred[3,1]) + (rA[4,2] * rMPC_X_Pred[3,2]) + (rA[4,3] * rMPC_X_Pred[3,3]) + (rA[4,4] * rMPC_X_Pred[3,4]) + (rA[4,5] * rMPC_X_Pred[3,5]) + (rA[4,6] * rMPC_X_Pred[3,6]) + (rA[4,7] * rMPC_X_Pred[3,7]) + (rA[4,8] * rMPC_X_Pred[3,8]) + (rB[4,1] * rMPC_U_Seq[3,1]) + (rB[4,2] * rMPC_U_Seq[3,2]) + (rB[4,3] * rMPC_U_Seq[3,3]) + (rB[4,4] * rMPC_U_Seq[3,4]) + (rB[4,5] * rMPC_U_Seq[3,5]) + (rB[4,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,5] := (rA[5,1] * rMPC_X_Pred[3,1]) + (rA[5,2] * rMPC_X_Pred[3,2]) + (rA[5,3] * rMPC_X_Pred[3,3]) + (rA[5,4] * rMPC_X_Pred[3,4]) + (rA[5,5] * rMPC_X_Pred[3,5]) + (rA[5,6] * rMPC_X_Pred[3,6]) + (rA[5,7] * rMPC_X_Pred[3,7]) + (rA[5,8] * rMPC_X_Pred[3,8]) + (rB[5,1] * rMPC_U_Seq[3,1]) + (rB[5,2] * rMPC_U_Seq[3,2]) + (rB[5,3] * rMPC_U_Seq[3,3]) + (rB[5,4] * rMPC_U_Seq[3,4]) + (rB[5,5] * rMPC_U_Seq[3,5]) + (rB[5,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,6] := (rA[6,1] * rMPC_X_Pred[3,1]) + (rA[6,2] * rMPC_X_Pred[3,2]) + (rA[6,3] * rMPC_X_Pred[3,3]) + (rA[6,4] * rMPC_X_Pred[3,4]) + (rA[6,5] * rMPC_X_Pred[3,5]) + (rA[6,6] * rMPC_X_Pred[3,6]) + (rA[6,7] * rMPC_X_Pred[3,7]) + (rA[6,8] * rMPC_X_Pred[3,8]) + (rB[6,1] * rMPC_U_Seq[3,1]) + (rB[6,2] * rMPC_U_Seq[3,2]) + (rB[6,3] * rMPC_U_Seq[3,3]) + (rB[6,4] * rMPC_U_Seq[3,4]) + (rB[6,5] * rMPC_U_Seq[3,5]) + (rB[6,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,7] := (rA[7,1] * rMPC_X_Pred[3,1]) + (rA[7,2] * rMPC_X_Pred[3,2]) + (rA[7,3] * rMPC_X_Pred[3,3]) + (rA[7,4] * rMPC_X_Pred[3,4]) + (rA[7,5] * rMPC_X_Pred[3,5]) + (rA[7,6] * rMPC_X_Pred[3,6]) + (rA[7,7] * rMPC_X_Pred[3,7]) + (rA[7,8] * rMPC_X_Pred[3,8]) + (rB[7,1] * rMPC_U_Seq[3,1]) + (rB[7,2] * rMPC_U_Seq[3,2]) + (rB[7,3] * rMPC_U_Seq[3,3]) + (rB[7,4] * rMPC_U_Seq[3,4]) + (rB[7,5] * rMPC_U_Seq[3,5]) + (rB[7,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,8] := (rA[8,1] * rMPC_X_Pred[3,1]) + (rA[8,2] * rMPC_X_Pred[3,2]) + (rA[8,3] * rMPC_X_Pred[3,3]) + (rA[8,4] * rMPC_X_Pred[3,4]) + (rA[8,5] * rMPC_X_Pred[3,5]) + (rA[8,6] * rMPC_X_Pred[3,6]) + (rA[8,7] * rMPC_X_Pred[3,7]) + (rA[8,8] * rMPC_X_Pred[3,8]) + (rB[8,1] * rMPC_U_Seq[3,1]) + (rB[8,2] * rMPC_U_Seq[3,2]) + (rB[8,3] * rMPC_U_Seq[3,3]) + (rB[8,4] * rMPC_U_Seq[3,4]) + (rB[8,5] * rMPC_U_Seq[3,5]) + (rB[8,6] * rMPC_U_Seq[3,6]);
    rMPC_StageCost[3] := (rMPC_Q[1] * (rMPC_X_Pred[3,1] - rX_Ref[1]) * (rMPC_X_Pred[3,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[3,2] - rX_Ref[2]) * (rMPC_X_Pred[3,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[3,3] - rX_Ref[3]) * (rMPC_X_Pred[3,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[3,4] - rX_Ref[4]) * (rMPC_X_Pred[3,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[3,5] - rX_Ref[5]) * (rMPC_X_Pred[3,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[3,6] - rX_Ref[6]) * (rMPC_X_Pred[3,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[3,7] - rX_Ref[7]) * (rMPC_X_Pred[3,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[3,8] - rX_Ref[8]) * (rMPC_X_Pred[3,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[3,1] - rU_Ref[1]) * (rMPC_U_Seq[3,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[3,2] - rU_Ref[2]) * (rMPC_U_Seq[3,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[3,3] - rU_Ref[3]) * (rMPC_U_Seq[3,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[3,4] - rU_Ref[4]) * (rMPC_U_Seq[3,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[3,5] - rU_Ref[5]) * (rMPC_U_Seq[3,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[3,6] - rU_Ref[6]) * (rMPC_U_Seq[3,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[3,1] - rMPC_U_Seq[2,1]) * (rMPC_U_Seq[3,1] - rMPC_U_Seq[2,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[3,2] - rMPC_U_Seq[2,2]) * (rMPC_U_Seq[3,2] - rMPC_U_Seq[2,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[3,3] - rMPC_U_Seq[2,3]) * (rMPC_U_Seq[3,3] - rMPC_U_Seq[2,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[3,4] - rMPC_U_Seq[2,4]) * (rMPC_U_Seq[3,4] - rMPC_U_Seq[2,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[3,5] - rMPC_U_Seq[2,5]) * (rMPC_U_Seq[3,5] - rMPC_U_Seq[2,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[3,6] - rMPC_U_Seq[2,6]) * (rMPC_U_Seq[3,6] - rMPC_U_Seq[2,6]));
    (* --- Horizon Step k = 4 -> 5 --- *)
    rMPC_X_Pred[5,1] := (rA[1,1] * rMPC_X_Pred[4,1]) + (rA[1,2] * rMPC_X_Pred[4,2]) + (rA[1,3] * rMPC_X_Pred[4,3]) + (rA[1,4] * rMPC_X_Pred[4,4]) + (rA[1,5] * rMPC_X_Pred[4,5]) + (rA[1,6] * rMPC_X_Pred[4,6]) + (rA[1,7] * rMPC_X_Pred[4,7]) + (rA[1,8] * rMPC_X_Pred[4,8]) + (rB[1,1] * rMPC_U_Seq[4,1]) + (rB[1,2] * rMPC_U_Seq[4,2]) + (rB[1,3] * rMPC_U_Seq[4,3]) + (rB[1,4] * rMPC_U_Seq[4,4]) + (rB[1,5] * rMPC_U_Seq[4,5]) + (rB[1,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,2] := (rA[2,1] * rMPC_X_Pred[4,1]) + (rA[2,2] * rMPC_X_Pred[4,2]) + (rA[2,3] * rMPC_X_Pred[4,3]) + (rA[2,4] * rMPC_X_Pred[4,4]) + (rA[2,5] * rMPC_X_Pred[4,5]) + (rA[2,6] * rMPC_X_Pred[4,6]) + (rA[2,7] * rMPC_X_Pred[4,7]) + (rA[2,8] * rMPC_X_Pred[4,8]) + (rB[2,1] * rMPC_U_Seq[4,1]) + (rB[2,2] * rMPC_U_Seq[4,2]) + (rB[2,3] * rMPC_U_Seq[4,3]) + (rB[2,4] * rMPC_U_Seq[4,4]) + (rB[2,5] * rMPC_U_Seq[4,5]) + (rB[2,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,3] := (rA[3,1] * rMPC_X_Pred[4,1]) + (rA[3,2] * rMPC_X_Pred[4,2]) + (rA[3,3] * rMPC_X_Pred[4,3]) + (rA[3,4] * rMPC_X_Pred[4,4]) + (rA[3,5] * rMPC_X_Pred[4,5]) + (rA[3,6] * rMPC_X_Pred[4,6]) + (rA[3,7] * rMPC_X_Pred[4,7]) + (rA[3,8] * rMPC_X_Pred[4,8]) + (rB[3,1] * rMPC_U_Seq[4,1]) + (rB[3,2] * rMPC_U_Seq[4,2]) + (rB[3,3] * rMPC_U_Seq[4,3]) + (rB[3,4] * rMPC_U_Seq[4,4]) + (rB[3,5] * rMPC_U_Seq[4,5]) + (rB[3,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,4] := (rA[4,1] * rMPC_X_Pred[4,1]) + (rA[4,2] * rMPC_X_Pred[4,2]) + (rA[4,3] * rMPC_X_Pred[4,3]) + (rA[4,4] * rMPC_X_Pred[4,4]) + (rA[4,5] * rMPC_X_Pred[4,5]) + (rA[4,6] * rMPC_X_Pred[4,6]) + (rA[4,7] * rMPC_X_Pred[4,7]) + (rA[4,8] * rMPC_X_Pred[4,8]) + (rB[4,1] * rMPC_U_Seq[4,1]) + (rB[4,2] * rMPC_U_Seq[4,2]) + (rB[4,3] * rMPC_U_Seq[4,3]) + (rB[4,4] * rMPC_U_Seq[4,4]) + (rB[4,5] * rMPC_U_Seq[4,5]) + (rB[4,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,5] := (rA[5,1] * rMPC_X_Pred[4,1]) + (rA[5,2] * rMPC_X_Pred[4,2]) + (rA[5,3] * rMPC_X_Pred[4,3]) + (rA[5,4] * rMPC_X_Pred[4,4]) + (rA[5,5] * rMPC_X_Pred[4,5]) + (rA[5,6] * rMPC_X_Pred[4,6]) + (rA[5,7] * rMPC_X_Pred[4,7]) + (rA[5,8] * rMPC_X_Pred[4,8]) + (rB[5,1] * rMPC_U_Seq[4,1]) + (rB[5,2] * rMPC_U_Seq[4,2]) + (rB[5,3] * rMPC_U_Seq[4,3]) + (rB[5,4] * rMPC_U_Seq[4,4]) + (rB[5,5] * rMPC_U_Seq[4,5]) + (rB[5,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,6] := (rA[6,1] * rMPC_X_Pred[4,1]) + (rA[6,2] * rMPC_X_Pred[4,2]) + (rA[6,3] * rMPC_X_Pred[4,3]) + (rA[6,4] * rMPC_X_Pred[4,4]) + (rA[6,5] * rMPC_X_Pred[4,5]) + (rA[6,6] * rMPC_X_Pred[4,6]) + (rA[6,7] * rMPC_X_Pred[4,7]) + (rA[6,8] * rMPC_X_Pred[4,8]) + (rB[6,1] * rMPC_U_Seq[4,1]) + (rB[6,2] * rMPC_U_Seq[4,2]) + (rB[6,3] * rMPC_U_Seq[4,3]) + (rB[6,4] * rMPC_U_Seq[4,4]) + (rB[6,5] * rMPC_U_Seq[4,5]) + (rB[6,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,7] := (rA[7,1] * rMPC_X_Pred[4,1]) + (rA[7,2] * rMPC_X_Pred[4,2]) + (rA[7,3] * rMPC_X_Pred[4,3]) + (rA[7,4] * rMPC_X_Pred[4,4]) + (rA[7,5] * rMPC_X_Pred[4,5]) + (rA[7,6] * rMPC_X_Pred[4,6]) + (rA[7,7] * rMPC_X_Pred[4,7]) + (rA[7,8] * rMPC_X_Pred[4,8]) + (rB[7,1] * rMPC_U_Seq[4,1]) + (rB[7,2] * rMPC_U_Seq[4,2]) + (rB[7,3] * rMPC_U_Seq[4,3]) + (rB[7,4] * rMPC_U_Seq[4,4]) + (rB[7,5] * rMPC_U_Seq[4,5]) + (rB[7,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,8] := (rA[8,1] * rMPC_X_Pred[4,1]) + (rA[8,2] * rMPC_X_Pred[4,2]) + (rA[8,3] * rMPC_X_Pred[4,3]) + (rA[8,4] * rMPC_X_Pred[4,4]) + (rA[8,5] * rMPC_X_Pred[4,5]) + (rA[8,6] * rMPC_X_Pred[4,6]) + (rA[8,7] * rMPC_X_Pred[4,7]) + (rA[8,8] * rMPC_X_Pred[4,8]) + (rB[8,1] * rMPC_U_Seq[4,1]) + (rB[8,2] * rMPC_U_Seq[4,2]) + (rB[8,3] * rMPC_U_Seq[4,3]) + (rB[8,4] * rMPC_U_Seq[4,4]) + (rB[8,5] * rMPC_U_Seq[4,5]) + (rB[8,6] * rMPC_U_Seq[4,6]);
    rMPC_StageCost[4] := (rMPC_Q[1] * (rMPC_X_Pred[4,1] - rX_Ref[1]) * (rMPC_X_Pred[4,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[4,2] - rX_Ref[2]) * (rMPC_X_Pred[4,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[4,3] - rX_Ref[3]) * (rMPC_X_Pred[4,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[4,4] - rX_Ref[4]) * (rMPC_X_Pred[4,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[4,5] - rX_Ref[5]) * (rMPC_X_Pred[4,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[4,6] - rX_Ref[6]) * (rMPC_X_Pred[4,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[4,7] - rX_Ref[7]) * (rMPC_X_Pred[4,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[4,8] - rX_Ref[8]) * (rMPC_X_Pred[4,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[4,1] - rU_Ref[1]) * (rMPC_U_Seq[4,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[4,2] - rU_Ref[2]) * (rMPC_U_Seq[4,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[4,3] - rU_Ref[3]) * (rMPC_U_Seq[4,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[4,4] - rU_Ref[4]) * (rMPC_U_Seq[4,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[4,5] - rU_Ref[5]) * (rMPC_U_Seq[4,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[4,6] - rU_Ref[6]) * (rMPC_U_Seq[4,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[4,1] - rMPC_U_Seq[3,1]) * (rMPC_U_Seq[4,1] - rMPC_U_Seq[3,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[4,2] - rMPC_U_Seq[3,2]) * (rMPC_U_Seq[4,2] - rMPC_U_Seq[3,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[4,3] - rMPC_U_Seq[3,3]) * (rMPC_U_Seq[4,3] - rMPC_U_Seq[3,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[4,4] - rMPC_U_Seq[3,4]) * (rMPC_U_Seq[4,4] - rMPC_U_Seq[3,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[4,5] - rMPC_U_Seq[3,5]) * (rMPC_U_Seq[4,5] - rMPC_U_Seq[3,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[4,6] - rMPC_U_Seq[3,6]) * (rMPC_U_Seq[4,6] - rMPC_U_Seq[3,6]));
    (* --- Horizon Step k = 5 -> 6 --- *)
    rMPC_X_Pred[6,1] := (rA[1,1] * rMPC_X_Pred[5,1]) + (rA[1,2] * rMPC_X_Pred[5,2]) + (rA[1,3] * rMPC_X_Pred[5,3]) + (rA[1,4] * rMPC_X_Pred[5,4]) + (rA[1,5] * rMPC_X_Pred[5,5]) + (rA[1,6] * rMPC_X_Pred[5,6]) + (rA[1,7] * rMPC_X_Pred[5,7]) + (rA[1,8] * rMPC_X_Pred[5,8]) + (rB[1,1] * rMPC_U_Seq[5,1]) + (rB[1,2] * rMPC_U_Seq[5,2]) + (rB[1,3] * rMPC_U_Seq[5,3]) + (rB[1,4] * rMPC_U_Seq[5,4]) + (rB[1,5] * rMPC_U_Seq[5,5]) + (rB[1,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,2] := (rA[2,1] * rMPC_X_Pred[5,1]) + (rA[2,2] * rMPC_X_Pred[5,2]) + (rA[2,3] * rMPC_X_Pred[5,3]) + (rA[2,4] * rMPC_X_Pred[5,4]) + (rA[2,5] * rMPC_X_Pred[5,5]) + (rA[2,6] * rMPC_X_Pred[5,6]) + (rA[2,7] * rMPC_X_Pred[5,7]) + (rA[2,8] * rMPC_X_Pred[5,8]) + (rB[2,1] * rMPC_U_Seq[5,1]) + (rB[2,2] * rMPC_U_Seq[5,2]) + (rB[2,3] * rMPC_U_Seq[5,3]) + (rB[2,4] * rMPC_U_Seq[5,4]) + (rB[2,5] * rMPC_U_Seq[5,5]) + (rB[2,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,3] := (rA[3,1] * rMPC_X_Pred[5,1]) + (rA[3,2] * rMPC_X_Pred[5,2]) + (rA[3,3] * rMPC_X_Pred[5,3]) + (rA[3,4] * rMPC_X_Pred[5,4]) + (rA[3,5] * rMPC_X_Pred[5,5]) + (rA[3,6] * rMPC_X_Pred[5,6]) + (rA[3,7] * rMPC_X_Pred[5,7]) + (rA[3,8] * rMPC_X_Pred[5,8]) + (rB[3,1] * rMPC_U_Seq[5,1]) + (rB[3,2] * rMPC_U_Seq[5,2]) + (rB[3,3] * rMPC_U_Seq[5,3]) + (rB[3,4] * rMPC_U_Seq[5,4]) + (rB[3,5] * rMPC_U_Seq[5,5]) + (rB[3,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,4] := (rA[4,1] * rMPC_X_Pred[5,1]) + (rA[4,2] * rMPC_X_Pred[5,2]) + (rA[4,3] * rMPC_X_Pred[5,3]) + (rA[4,4] * rMPC_X_Pred[5,4]) + (rA[4,5] * rMPC_X_Pred[5,5]) + (rA[4,6] * rMPC_X_Pred[5,6]) + (rA[4,7] * rMPC_X_Pred[5,7]) + (rA[4,8] * rMPC_X_Pred[5,8]) + (rB[4,1] * rMPC_U_Seq[5,1]) + (rB[4,2] * rMPC_U_Seq[5,2]) + (rB[4,3] * rMPC_U_Seq[5,3]) + (rB[4,4] * rMPC_U_Seq[5,4]) + (rB[4,5] * rMPC_U_Seq[5,5]) + (rB[4,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,5] := (rA[5,1] * rMPC_X_Pred[5,1]) + (rA[5,2] * rMPC_X_Pred[5,2]) + (rA[5,3] * rMPC_X_Pred[5,3]) + (rA[5,4] * rMPC_X_Pred[5,4]) + (rA[5,5] * rMPC_X_Pred[5,5]) + (rA[5,6] * rMPC_X_Pred[5,6]) + (rA[5,7] * rMPC_X_Pred[5,7]) + (rA[5,8] * rMPC_X_Pred[5,8]) + (rB[5,1] * rMPC_U_Seq[5,1]) + (rB[5,2] * rMPC_U_Seq[5,2]) + (rB[5,3] * rMPC_U_Seq[5,3]) + (rB[5,4] * rMPC_U_Seq[5,4]) + (rB[5,5] * rMPC_U_Seq[5,5]) + (rB[5,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,6] := (rA[6,1] * rMPC_X_Pred[5,1]) + (rA[6,2] * rMPC_X_Pred[5,2]) + (rA[6,3] * rMPC_X_Pred[5,3]) + (rA[6,4] * rMPC_X_Pred[5,4]) + (rA[6,5] * rMPC_X_Pred[5,5]) + (rA[6,6] * rMPC_X_Pred[5,6]) + (rA[6,7] * rMPC_X_Pred[5,7]) + (rA[6,8] * rMPC_X_Pred[5,8]) + (rB[6,1] * rMPC_U_Seq[5,1]) + (rB[6,2] * rMPC_U_Seq[5,2]) + (rB[6,3] * rMPC_U_Seq[5,3]) + (rB[6,4] * rMPC_U_Seq[5,4]) + (rB[6,5] * rMPC_U_Seq[5,5]) + (rB[6,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,7] := (rA[7,1] * rMPC_X_Pred[5,1]) + (rA[7,2] * rMPC_X_Pred[5,2]) + (rA[7,3] * rMPC_X_Pred[5,3]) + (rA[7,4] * rMPC_X_Pred[5,4]) + (rA[7,5] * rMPC_X_Pred[5,5]) + (rA[7,6] * rMPC_X_Pred[5,6]) + (rA[7,7] * rMPC_X_Pred[5,7]) + (rA[7,8] * rMPC_X_Pred[5,8]) + (rB[7,1] * rMPC_U_Seq[5,1]) + (rB[7,2] * rMPC_U_Seq[5,2]) + (rB[7,3] * rMPC_U_Seq[5,3]) + (rB[7,4] * rMPC_U_Seq[5,4]) + (rB[7,5] * rMPC_U_Seq[5,5]) + (rB[7,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,8] := (rA[8,1] * rMPC_X_Pred[5,1]) + (rA[8,2] * rMPC_X_Pred[5,2]) + (rA[8,3] * rMPC_X_Pred[5,3]) + (rA[8,4] * rMPC_X_Pred[5,4]) + (rA[8,5] * rMPC_X_Pred[5,5]) + (rA[8,6] * rMPC_X_Pred[5,6]) + (rA[8,7] * rMPC_X_Pred[5,7]) + (rA[8,8] * rMPC_X_Pred[5,8]) + (rB[8,1] * rMPC_U_Seq[5,1]) + (rB[8,2] * rMPC_U_Seq[5,2]) + (rB[8,3] * rMPC_U_Seq[5,3]) + (rB[8,4] * rMPC_U_Seq[5,4]) + (rB[8,5] * rMPC_U_Seq[5,5]) + (rB[8,6] * rMPC_U_Seq[5,6]);
    rMPC_StageCost[5] := (rMPC_Q[1] * (rMPC_X_Pred[5,1] - rX_Ref[1]) * (rMPC_X_Pred[5,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[5,2] - rX_Ref[2]) * (rMPC_X_Pred[5,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[5,3] - rX_Ref[3]) * (rMPC_X_Pred[5,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[5,4] - rX_Ref[4]) * (rMPC_X_Pred[5,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[5,5] - rX_Ref[5]) * (rMPC_X_Pred[5,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[5,6] - rX_Ref[6]) * (rMPC_X_Pred[5,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[5,7] - rX_Ref[7]) * (rMPC_X_Pred[5,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[5,8] - rX_Ref[8]) * (rMPC_X_Pred[5,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[5,1] - rU_Ref[1]) * (rMPC_U_Seq[5,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[5,2] - rU_Ref[2]) * (rMPC_U_Seq[5,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[5,3] - rU_Ref[3]) * (rMPC_U_Seq[5,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[5,4] - rU_Ref[4]) * (rMPC_U_Seq[5,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[5,5] - rU_Ref[5]) * (rMPC_U_Seq[5,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[5,6] - rU_Ref[6]) * (rMPC_U_Seq[5,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[5,1] - rMPC_U_Seq[4,1]) * (rMPC_U_Seq[5,1] - rMPC_U_Seq[4,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[5,2] - rMPC_U_Seq[4,2]) * (rMPC_U_Seq[5,2] - rMPC_U_Seq[4,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[5,3] - rMPC_U_Seq[4,3]) * (rMPC_U_Seq[5,3] - rMPC_U_Seq[4,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[5,4] - rMPC_U_Seq[4,4]) * (rMPC_U_Seq[5,4] - rMPC_U_Seq[4,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[5,5] - rMPC_U_Seq[4,5]) * (rMPC_U_Seq[5,5] - rMPC_U_Seq[4,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[5,6] - rMPC_U_Seq[4,6]) * (rMPC_U_Seq[5,6] - rMPC_U_Seq[4,6]));
    (* --- Horizon Step k = 6 -> 7 --- *)
    rMPC_X_Pred[7,1] := (rA[1,1] * rMPC_X_Pred[6,1]) + (rA[1,2] * rMPC_X_Pred[6,2]) + (rA[1,3] * rMPC_X_Pred[6,3]) + (rA[1,4] * rMPC_X_Pred[6,4]) + (rA[1,5] * rMPC_X_Pred[6,5]) + (rA[1,6] * rMPC_X_Pred[6,6]) + (rA[1,7] * rMPC_X_Pred[6,7]) + (rA[1,8] * rMPC_X_Pred[6,8]) + (rB[1,1] * rMPC_U_Seq[6,1]) + (rB[1,2] * rMPC_U_Seq[6,2]) + (rB[1,3] * rMPC_U_Seq[6,3]) + (rB[1,4] * rMPC_U_Seq[6,4]) + (rB[1,5] * rMPC_U_Seq[6,5]) + (rB[1,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,2] := (rA[2,1] * rMPC_X_Pred[6,1]) + (rA[2,2] * rMPC_X_Pred[6,2]) + (rA[2,3] * rMPC_X_Pred[6,3]) + (rA[2,4] * rMPC_X_Pred[6,4]) + (rA[2,5] * rMPC_X_Pred[6,5]) + (rA[2,6] * rMPC_X_Pred[6,6]) + (rA[2,7] * rMPC_X_Pred[6,7]) + (rA[2,8] * rMPC_X_Pred[6,8]) + (rB[2,1] * rMPC_U_Seq[6,1]) + (rB[2,2] * rMPC_U_Seq[6,2]) + (rB[2,3] * rMPC_U_Seq[6,3]) + (rB[2,4] * rMPC_U_Seq[6,4]) + (rB[2,5] * rMPC_U_Seq[6,5]) + (rB[2,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,3] := (rA[3,1] * rMPC_X_Pred[6,1]) + (rA[3,2] * rMPC_X_Pred[6,2]) + (rA[3,3] * rMPC_X_Pred[6,3]) + (rA[3,4] * rMPC_X_Pred[6,4]) + (rA[3,5] * rMPC_X_Pred[6,5]) + (rA[3,6] * rMPC_X_Pred[6,6]) + (rA[3,7] * rMPC_X_Pred[6,7]) + (rA[3,8] * rMPC_X_Pred[6,8]) + (rB[3,1] * rMPC_U_Seq[6,1]) + (rB[3,2] * rMPC_U_Seq[6,2]) + (rB[3,3] * rMPC_U_Seq[6,3]) + (rB[3,4] * rMPC_U_Seq[6,4]) + (rB[3,5] * rMPC_U_Seq[6,5]) + (rB[3,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,4] := (rA[4,1] * rMPC_X_Pred[6,1]) + (rA[4,2] * rMPC_X_Pred[6,2]) + (rA[4,3] * rMPC_X_Pred[6,3]) + (rA[4,4] * rMPC_X_Pred[6,4]) + (rA[4,5] * rMPC_X_Pred[6,5]) + (rA[4,6] * rMPC_X_Pred[6,6]) + (rA[4,7] * rMPC_X_Pred[6,7]) + (rA[4,8] * rMPC_X_Pred[6,8]) + (rB[4,1] * rMPC_U_Seq[6,1]) + (rB[4,2] * rMPC_U_Seq[6,2]) + (rB[4,3] * rMPC_U_Seq[6,3]) + (rB[4,4] * rMPC_U_Seq[6,4]) + (rB[4,5] * rMPC_U_Seq[6,5]) + (rB[4,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,5] := (rA[5,1] * rMPC_X_Pred[6,1]) + (rA[5,2] * rMPC_X_Pred[6,2]) + (rA[5,3] * rMPC_X_Pred[6,3]) + (rA[5,4] * rMPC_X_Pred[6,4]) + (rA[5,5] * rMPC_X_Pred[6,5]) + (rA[5,6] * rMPC_X_Pred[6,6]) + (rA[5,7] * rMPC_X_Pred[6,7]) + (rA[5,8] * rMPC_X_Pred[6,8]) + (rB[5,1] * rMPC_U_Seq[6,1]) + (rB[5,2] * rMPC_U_Seq[6,2]) + (rB[5,3] * rMPC_U_Seq[6,3]) + (rB[5,4] * rMPC_U_Seq[6,4]) + (rB[5,5] * rMPC_U_Seq[6,5]) + (rB[5,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,6] := (rA[6,1] * rMPC_X_Pred[6,1]) + (rA[6,2] * rMPC_X_Pred[6,2]) + (rA[6,3] * rMPC_X_Pred[6,3]) + (rA[6,4] * rMPC_X_Pred[6,4]) + (rA[6,5] * rMPC_X_Pred[6,5]) + (rA[6,6] * rMPC_X_Pred[6,6]) + (rA[6,7] * rMPC_X_Pred[6,7]) + (rA[6,8] * rMPC_X_Pred[6,8]) + (rB[6,1] * rMPC_U_Seq[6,1]) + (rB[6,2] * rMPC_U_Seq[6,2]) + (rB[6,3] * rMPC_U_Seq[6,3]) + (rB[6,4] * rMPC_U_Seq[6,4]) + (rB[6,5] * rMPC_U_Seq[6,5]) + (rB[6,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,7] := (rA[7,1] * rMPC_X_Pred[6,1]) + (rA[7,2] * rMPC_X_Pred[6,2]) + (rA[7,3] * rMPC_X_Pred[6,3]) + (rA[7,4] * rMPC_X_Pred[6,4]) + (rA[7,5] * rMPC_X_Pred[6,5]) + (rA[7,6] * rMPC_X_Pred[6,6]) + (rA[7,7] * rMPC_X_Pred[6,7]) + (rA[7,8] * rMPC_X_Pred[6,8]) + (rB[7,1] * rMPC_U_Seq[6,1]) + (rB[7,2] * rMPC_U_Seq[6,2]) + (rB[7,3] * rMPC_U_Seq[6,3]) + (rB[7,4] * rMPC_U_Seq[6,4]) + (rB[7,5] * rMPC_U_Seq[6,5]) + (rB[7,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,8] := (rA[8,1] * rMPC_X_Pred[6,1]) + (rA[8,2] * rMPC_X_Pred[6,2]) + (rA[8,3] * rMPC_X_Pred[6,3]) + (rA[8,4] * rMPC_X_Pred[6,4]) + (rA[8,5] * rMPC_X_Pred[6,5]) + (rA[8,6] * rMPC_X_Pred[6,6]) + (rA[8,7] * rMPC_X_Pred[6,7]) + (rA[8,8] * rMPC_X_Pred[6,8]) + (rB[8,1] * rMPC_U_Seq[6,1]) + (rB[8,2] * rMPC_U_Seq[6,2]) + (rB[8,3] * rMPC_U_Seq[6,3]) + (rB[8,4] * rMPC_U_Seq[6,4]) + (rB[8,5] * rMPC_U_Seq[6,5]) + (rB[8,6] * rMPC_U_Seq[6,6]);
    rMPC_StageCost[6] := (rMPC_Q[1] * (rMPC_X_Pred[6,1] - rX_Ref[1]) * (rMPC_X_Pred[6,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[6,2] - rX_Ref[2]) * (rMPC_X_Pred[6,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[6,3] - rX_Ref[3]) * (rMPC_X_Pred[6,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[6,4] - rX_Ref[4]) * (rMPC_X_Pred[6,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[6,5] - rX_Ref[5]) * (rMPC_X_Pred[6,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[6,6] - rX_Ref[6]) * (rMPC_X_Pred[6,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[6,7] - rX_Ref[7]) * (rMPC_X_Pred[6,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[6,8] - rX_Ref[8]) * (rMPC_X_Pred[6,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[6,1] - rU_Ref[1]) * (rMPC_U_Seq[6,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[6,2] - rU_Ref[2]) * (rMPC_U_Seq[6,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[6,3] - rU_Ref[3]) * (rMPC_U_Seq[6,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[6,4] - rU_Ref[4]) * (rMPC_U_Seq[6,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[6,5] - rU_Ref[5]) * (rMPC_U_Seq[6,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[6,6] - rU_Ref[6]) * (rMPC_U_Seq[6,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[6,1] - rMPC_U_Seq[5,1]) * (rMPC_U_Seq[6,1] - rMPC_U_Seq[5,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[6,2] - rMPC_U_Seq[5,2]) * (rMPC_U_Seq[6,2] - rMPC_U_Seq[5,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[6,3] - rMPC_U_Seq[5,3]) * (rMPC_U_Seq[6,3] - rMPC_U_Seq[5,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[6,4] - rMPC_U_Seq[5,4]) * (rMPC_U_Seq[6,4] - rMPC_U_Seq[5,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[6,5] - rMPC_U_Seq[5,5]) * (rMPC_U_Seq[6,5] - rMPC_U_Seq[5,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[6,6] - rMPC_U_Seq[5,6]) * (rMPC_U_Seq[6,6] - rMPC_U_Seq[5,6]));
    (* --- Horizon Step k = 7 -> 8 --- *)
    rMPC_X_Pred[8,1] := (rA[1,1] * rMPC_X_Pred[7,1]) + (rA[1,2] * rMPC_X_Pred[7,2]) + (rA[1,3] * rMPC_X_Pred[7,3]) + (rA[1,4] * rMPC_X_Pred[7,4]) + (rA[1,5] * rMPC_X_Pred[7,5]) + (rA[1,6] * rMPC_X_Pred[7,6]) + (rA[1,7] * rMPC_X_Pred[7,7]) + (rA[1,8] * rMPC_X_Pred[7,8]) + (rB[1,1] * rMPC_U_Seq[7,1]) + (rB[1,2] * rMPC_U_Seq[7,2]) + (rB[1,3] * rMPC_U_Seq[7,3]) + (rB[1,4] * rMPC_U_Seq[7,4]) + (rB[1,5] * rMPC_U_Seq[7,5]) + (rB[1,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,2] := (rA[2,1] * rMPC_X_Pred[7,1]) + (rA[2,2] * rMPC_X_Pred[7,2]) + (rA[2,3] * rMPC_X_Pred[7,3]) + (rA[2,4] * rMPC_X_Pred[7,4]) + (rA[2,5] * rMPC_X_Pred[7,5]) + (rA[2,6] * rMPC_X_Pred[7,6]) + (rA[2,7] * rMPC_X_Pred[7,7]) + (rA[2,8] * rMPC_X_Pred[7,8]) + (rB[2,1] * rMPC_U_Seq[7,1]) + (rB[2,2] * rMPC_U_Seq[7,2]) + (rB[2,3] * rMPC_U_Seq[7,3]) + (rB[2,4] * rMPC_U_Seq[7,4]) + (rB[2,5] * rMPC_U_Seq[7,5]) + (rB[2,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,3] := (rA[3,1] * rMPC_X_Pred[7,1]) + (rA[3,2] * rMPC_X_Pred[7,2]) + (rA[3,3] * rMPC_X_Pred[7,3]) + (rA[3,4] * rMPC_X_Pred[7,4]) + (rA[3,5] * rMPC_X_Pred[7,5]) + (rA[3,6] * rMPC_X_Pred[7,6]) + (rA[3,7] * rMPC_X_Pred[7,7]) + (rA[3,8] * rMPC_X_Pred[7,8]) + (rB[3,1] * rMPC_U_Seq[7,1]) + (rB[3,2] * rMPC_U_Seq[7,2]) + (rB[3,3] * rMPC_U_Seq[7,3]) + (rB[3,4] * rMPC_U_Seq[7,4]) + (rB[3,5] * rMPC_U_Seq[7,5]) + (rB[3,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,4] := (rA[4,1] * rMPC_X_Pred[7,1]) + (rA[4,2] * rMPC_X_Pred[7,2]) + (rA[4,3] * rMPC_X_Pred[7,3]) + (rA[4,4] * rMPC_X_Pred[7,4]) + (rA[4,5] * rMPC_X_Pred[7,5]) + (rA[4,6] * rMPC_X_Pred[7,6]) + (rA[4,7] * rMPC_X_Pred[7,7]) + (rA[4,8] * rMPC_X_Pred[7,8]) + (rB[4,1] * rMPC_U_Seq[7,1]) + (rB[4,2] * rMPC_U_Seq[7,2]) + (rB[4,3] * rMPC_U_Seq[7,3]) + (rB[4,4] * rMPC_U_Seq[7,4]) + (rB[4,5] * rMPC_U_Seq[7,5]) + (rB[4,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,5] := (rA[5,1] * rMPC_X_Pred[7,1]) + (rA[5,2] * rMPC_X_Pred[7,2]) + (rA[5,3] * rMPC_X_Pred[7,3]) + (rA[5,4] * rMPC_X_Pred[7,4]) + (rA[5,5] * rMPC_X_Pred[7,5]) + (rA[5,6] * rMPC_X_Pred[7,6]) + (rA[5,7] * rMPC_X_Pred[7,7]) + (rA[5,8] * rMPC_X_Pred[7,8]) + (rB[5,1] * rMPC_U_Seq[7,1]) + (rB[5,2] * rMPC_U_Seq[7,2]) + (rB[5,3] * rMPC_U_Seq[7,3]) + (rB[5,4] * rMPC_U_Seq[7,4]) + (rB[5,5] * rMPC_U_Seq[7,5]) + (rB[5,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,6] := (rA[6,1] * rMPC_X_Pred[7,1]) + (rA[6,2] * rMPC_X_Pred[7,2]) + (rA[6,3] * rMPC_X_Pred[7,3]) + (rA[6,4] * rMPC_X_Pred[7,4]) + (rA[6,5] * rMPC_X_Pred[7,5]) + (rA[6,6] * rMPC_X_Pred[7,6]) + (rA[6,7] * rMPC_X_Pred[7,7]) + (rA[6,8] * rMPC_X_Pred[7,8]) + (rB[6,1] * rMPC_U_Seq[7,1]) + (rB[6,2] * rMPC_U_Seq[7,2]) + (rB[6,3] * rMPC_U_Seq[7,3]) + (rB[6,4] * rMPC_U_Seq[7,4]) + (rB[6,5] * rMPC_U_Seq[7,5]) + (rB[6,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,7] := (rA[7,1] * rMPC_X_Pred[7,1]) + (rA[7,2] * rMPC_X_Pred[7,2]) + (rA[7,3] * rMPC_X_Pred[7,3]) + (rA[7,4] * rMPC_X_Pred[7,4]) + (rA[7,5] * rMPC_X_Pred[7,5]) + (rA[7,6] * rMPC_X_Pred[7,6]) + (rA[7,7] * rMPC_X_Pred[7,7]) + (rA[7,8] * rMPC_X_Pred[7,8]) + (rB[7,1] * rMPC_U_Seq[7,1]) + (rB[7,2] * rMPC_U_Seq[7,2]) + (rB[7,3] * rMPC_U_Seq[7,3]) + (rB[7,4] * rMPC_U_Seq[7,4]) + (rB[7,5] * rMPC_U_Seq[7,5]) + (rB[7,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,8] := (rA[8,1] * rMPC_X_Pred[7,1]) + (rA[8,2] * rMPC_X_Pred[7,2]) + (rA[8,3] * rMPC_X_Pred[7,3]) + (rA[8,4] * rMPC_X_Pred[7,4]) + (rA[8,5] * rMPC_X_Pred[7,5]) + (rA[8,6] * rMPC_X_Pred[7,6]) + (rA[8,7] * rMPC_X_Pred[7,7]) + (rA[8,8] * rMPC_X_Pred[7,8]) + (rB[8,1] * rMPC_U_Seq[7,1]) + (rB[8,2] * rMPC_U_Seq[7,2]) + (rB[8,3] * rMPC_U_Seq[7,3]) + (rB[8,4] * rMPC_U_Seq[7,4]) + (rB[8,5] * rMPC_U_Seq[7,5]) + (rB[8,6] * rMPC_U_Seq[7,6]);
    rMPC_StageCost[7] := (rMPC_Q[1] * (rMPC_X_Pred[7,1] - rX_Ref[1]) * (rMPC_X_Pred[7,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[7,2] - rX_Ref[2]) * (rMPC_X_Pred[7,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[7,3] - rX_Ref[3]) * (rMPC_X_Pred[7,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[7,4] - rX_Ref[4]) * (rMPC_X_Pred[7,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[7,5] - rX_Ref[5]) * (rMPC_X_Pred[7,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[7,6] - rX_Ref[6]) * (rMPC_X_Pred[7,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[7,7] - rX_Ref[7]) * (rMPC_X_Pred[7,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[7,8] - rX_Ref[8]) * (rMPC_X_Pred[7,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[7,1] - rU_Ref[1]) * (rMPC_U_Seq[7,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[7,2] - rU_Ref[2]) * (rMPC_U_Seq[7,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[7,3] - rU_Ref[3]) * (rMPC_U_Seq[7,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[7,4] - rU_Ref[4]) * (rMPC_U_Seq[7,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[7,5] - rU_Ref[5]) * (rMPC_U_Seq[7,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[7,6] - rU_Ref[6]) * (rMPC_U_Seq[7,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[7,1] - rMPC_U_Seq[6,1]) * (rMPC_U_Seq[7,1] - rMPC_U_Seq[6,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[7,2] - rMPC_U_Seq[6,2]) * (rMPC_U_Seq[7,2] - rMPC_U_Seq[6,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[7,3] - rMPC_U_Seq[6,3]) * (rMPC_U_Seq[7,3] - rMPC_U_Seq[6,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[7,4] - rMPC_U_Seq[6,4]) * (rMPC_U_Seq[7,4] - rMPC_U_Seq[6,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[7,5] - rMPC_U_Seq[6,5]) * (rMPC_U_Seq[7,5] - rMPC_U_Seq[6,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[7,6] - rMPC_U_Seq[6,6]) * (rMPC_U_Seq[7,6] - rMPC_U_Seq[6,6]));

    rMPC_TermCost := (rMPC_P_Term[1] * (rMPC_X_Pred[8,1] - rX_Ref[1]) * (rMPC_X_Pred[8,1] - rX_Ref[1])) + (rMPC_P_Term[2] * (rMPC_X_Pred[8,2] - rX_Ref[2]) * (rMPC_X_Pred[8,2] - rX_Ref[2])) + (rMPC_P_Term[3] * (rMPC_X_Pred[8,3] - rX_Ref[3]) * (rMPC_X_Pred[8,3] - rX_Ref[3])) + (rMPC_P_Term[4] * (rMPC_X_Pred[8,4] - rX_Ref[4]) * (rMPC_X_Pred[8,4] - rX_Ref[4])) + (rMPC_P_Term[5] * (rMPC_X_Pred[8,5] - rX_Ref[5]) * (rMPC_X_Pred[8,5] - rX_Ref[5])) + (rMPC_P_Term[6] * (rMPC_X_Pred[8,6] - rX_Ref[6]) * (rMPC_X_Pred[8,6] - rX_Ref[6])) + (rMPC_P_Term[7] * (rMPC_X_Pred[8,7] - rX_Ref[7]) * (rMPC_X_Pred[8,7] - rX_Ref[7])) + (rMPC_P_Term[8] * (rMPC_X_Pred[8,8] - rX_Ref[8]) * (rMPC_X_Pred[8,8] - rX_Ref[8]));
    rMPC_ObjectiveCost := rMPC_StageCost[0] + rMPC_StageCost[1] + rMPC_StageCost[2] + rMPC_StageCost[3] +
                          rMPC_StageCost[4] + rMPC_StageCost[5] + rMPC_StageCost[6] + rMPC_StageCost[7] + rMPC_TermCost;

    (* 2. Unrolled Backward Co-State Adjoint Propagation lambda[8..0] & Gradient dJ/du *)
    rMPC_Lambda[8,1] := 2.0 * rMPC_P_Term[1] * (rMPC_X_Pred[8,1] - rX_Ref[1]);
    rMPC_Lambda[8,2] := 2.0 * rMPC_P_Term[2] * (rMPC_X_Pred[8,2] - rX_Ref[2]);
    rMPC_Lambda[8,3] := 2.0 * rMPC_P_Term[3] * (rMPC_X_Pred[8,3] - rX_Ref[3]);
    rMPC_Lambda[8,4] := 2.0 * rMPC_P_Term[4] * (rMPC_X_Pred[8,4] - rX_Ref[4]);
    rMPC_Lambda[8,5] := 2.0 * rMPC_P_Term[5] * (rMPC_X_Pred[8,5] - rX_Ref[5]);
    rMPC_Lambda[8,6] := 2.0 * rMPC_P_Term[6] * (rMPC_X_Pred[8,6] - rX_Ref[6]);
    rMPC_Lambda[8,7] := 2.0 * rMPC_P_Term[7] * (rMPC_X_Pred[8,7] - rX_Ref[7]);
    rMPC_Lambda[8,8] := 2.0 * rMPC_P_Term[8] * (rMPC_X_Pred[8,8] - rX_Ref[8]);
    (* --- Backward Adjoint Step k = 7 --- *)
    rMPC_GradU[7,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[7,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * (rMPC_U_Seq[7,1] - rMPC_U_Seq[6,1])) + ((rB[1,1] * rMPC_Lambda[8,1]) + (rB[2,1] * rMPC_Lambda[8,2]) + (rB[3,1] * rMPC_Lambda[8,3]) + (rB[4,1] * rMPC_Lambda[8,4]) + (rB[5,1] * rMPC_Lambda[8,5]) + (rB[6,1] * rMPC_Lambda[8,6]) + (rB[7,1] * rMPC_Lambda[8,7]) + (rB[8,1] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[7,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * (rMPC_U_Seq[7,2] - rMPC_U_Seq[6,2])) + ((rB[1,2] * rMPC_Lambda[8,1]) + (rB[2,2] * rMPC_Lambda[8,2]) + (rB[3,2] * rMPC_Lambda[8,3]) + (rB[4,2] * rMPC_Lambda[8,4]) + (rB[5,2] * rMPC_Lambda[8,5]) + (rB[6,2] * rMPC_Lambda[8,6]) + (rB[7,2] * rMPC_Lambda[8,7]) + (rB[8,2] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[7,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * (rMPC_U_Seq[7,3] - rMPC_U_Seq[6,3])) + ((rB[1,3] * rMPC_Lambda[8,1]) + (rB[2,3] * rMPC_Lambda[8,2]) + (rB[3,3] * rMPC_Lambda[8,3]) + (rB[4,3] * rMPC_Lambda[8,4]) + (rB[5,3] * rMPC_Lambda[8,5]) + (rB[6,3] * rMPC_Lambda[8,6]) + (rB[7,3] * rMPC_Lambda[8,7]) + (rB[8,3] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[7,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * (rMPC_U_Seq[7,4] - rMPC_U_Seq[6,4])) + ((rB[1,4] * rMPC_Lambda[8,1]) + (rB[2,4] * rMPC_Lambda[8,2]) + (rB[3,4] * rMPC_Lambda[8,3]) + (rB[4,4] * rMPC_Lambda[8,4]) + (rB[5,4] * rMPC_Lambda[8,5]) + (rB[6,4] * rMPC_Lambda[8,6]) + (rB[7,4] * rMPC_Lambda[8,7]) + (rB[8,4] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[7,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * (rMPC_U_Seq[7,5] - rMPC_U_Seq[6,5])) + ((rB[1,5] * rMPC_Lambda[8,1]) + (rB[2,5] * rMPC_Lambda[8,2]) + (rB[3,5] * rMPC_Lambda[8,3]) + (rB[4,5] * rMPC_Lambda[8,4]) + (rB[5,5] * rMPC_Lambda[8,5]) + (rB[6,5] * rMPC_Lambda[8,6]) + (rB[7,5] * rMPC_Lambda[8,7]) + (rB[8,5] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[7,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * (rMPC_U_Seq[7,6] - rMPC_U_Seq[6,6])) + ((rB[1,6] * rMPC_Lambda[8,1]) + (rB[2,6] * rMPC_Lambda[8,2]) + (rB[3,6] * rMPC_Lambda[8,3]) + (rB[4,6] * rMPC_Lambda[8,4]) + (rB[5,6] * rMPC_Lambda[8,5]) + (rB[6,6] * rMPC_Lambda[8,6]) + (rB[7,6] * rMPC_Lambda[8,7]) + (rB[8,6] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[7,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[8,1]) + (rA[2,1] * rMPC_Lambda[8,2]) + (rA[3,1] * rMPC_Lambda[8,3]) + (rA[4,1] * rMPC_Lambda[8,4]) + (rA[5,1] * rMPC_Lambda[8,5]) + (rA[6,1] * rMPC_Lambda[8,6]) + (rA[7,1] * rMPC_Lambda[8,7]) + (rA[8,1] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[7,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[8,1]) + (rA[2,2] * rMPC_Lambda[8,2]) + (rA[3,2] * rMPC_Lambda[8,3]) + (rA[4,2] * rMPC_Lambda[8,4]) + (rA[5,2] * rMPC_Lambda[8,5]) + (rA[6,2] * rMPC_Lambda[8,6]) + (rA[7,2] * rMPC_Lambda[8,7]) + (rA[8,2] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[7,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[8,1]) + (rA[2,3] * rMPC_Lambda[8,2]) + (rA[3,3] * rMPC_Lambda[8,3]) + (rA[4,3] * rMPC_Lambda[8,4]) + (rA[5,3] * rMPC_Lambda[8,5]) + (rA[6,3] * rMPC_Lambda[8,6]) + (rA[7,3] * rMPC_Lambda[8,7]) + (rA[8,3] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[7,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[8,1]) + (rA[2,4] * rMPC_Lambda[8,2]) + (rA[3,4] * rMPC_Lambda[8,3]) + (rA[4,4] * rMPC_Lambda[8,4]) + (rA[5,4] * rMPC_Lambda[8,5]) + (rA[6,4] * rMPC_Lambda[8,6]) + (rA[7,4] * rMPC_Lambda[8,7]) + (rA[8,4] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[7,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[8,1]) + (rA[2,5] * rMPC_Lambda[8,2]) + (rA[3,5] * rMPC_Lambda[8,3]) + (rA[4,5] * rMPC_Lambda[8,4]) + (rA[5,5] * rMPC_Lambda[8,5]) + (rA[6,5] * rMPC_Lambda[8,6]) + (rA[7,5] * rMPC_Lambda[8,7]) + (rA[8,5] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[7,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[8,1]) + (rA[2,6] * rMPC_Lambda[8,2]) + (rA[3,6] * rMPC_Lambda[8,3]) + (rA[4,6] * rMPC_Lambda[8,4]) + (rA[5,6] * rMPC_Lambda[8,5]) + (rA[6,6] * rMPC_Lambda[8,6]) + (rA[7,6] * rMPC_Lambda[8,7]) + (rA[8,6] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[7,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[8,1]) + (rA[2,7] * rMPC_Lambda[8,2]) + (rA[3,7] * rMPC_Lambda[8,3]) + (rA[4,7] * rMPC_Lambda[8,4]) + (rA[5,7] * rMPC_Lambda[8,5]) + (rA[6,7] * rMPC_Lambda[8,6]) + (rA[7,7] * rMPC_Lambda[8,7]) + (rA[8,7] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[7,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[8,1]) + (rA[2,8] * rMPC_Lambda[8,2]) + (rA[3,8] * rMPC_Lambda[8,3]) + (rA[4,8] * rMPC_Lambda[8,4]) + (rA[5,8] * rMPC_Lambda[8,5]) + (rA[6,8] * rMPC_Lambda[8,6]) + (rA[7,8] * rMPC_Lambda[8,7]) + (rA[8,8] * rMPC_Lambda[8,8]));
    (* --- Backward Adjoint Step k = 6 --- *)
    rMPC_GradU[6,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[6,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[6,1] - rMPC_U_Seq[5,1]) - (rMPC_U_Seq[7,1] - rMPC_U_Seq[6,1]))) + ((rB[1,1] * rMPC_Lambda[7,1]) + (rB[2,1] * rMPC_Lambda[7,2]) + (rB[3,1] * rMPC_Lambda[7,3]) + (rB[4,1] * rMPC_Lambda[7,4]) + (rB[5,1] * rMPC_Lambda[7,5]) + (rB[6,1] * rMPC_Lambda[7,6]) + (rB[7,1] * rMPC_Lambda[7,7]) + (rB[8,1] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[6,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[6,2] - rMPC_U_Seq[5,2]) - (rMPC_U_Seq[7,2] - rMPC_U_Seq[6,2]))) + ((rB[1,2] * rMPC_Lambda[7,1]) + (rB[2,2] * rMPC_Lambda[7,2]) + (rB[3,2] * rMPC_Lambda[7,3]) + (rB[4,2] * rMPC_Lambda[7,4]) + (rB[5,2] * rMPC_Lambda[7,5]) + (rB[6,2] * rMPC_Lambda[7,6]) + (rB[7,2] * rMPC_Lambda[7,7]) + (rB[8,2] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[6,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[6,3] - rMPC_U_Seq[5,3]) - (rMPC_U_Seq[7,3] - rMPC_U_Seq[6,3]))) + ((rB[1,3] * rMPC_Lambda[7,1]) + (rB[2,3] * rMPC_Lambda[7,2]) + (rB[3,3] * rMPC_Lambda[7,3]) + (rB[4,3] * rMPC_Lambda[7,4]) + (rB[5,3] * rMPC_Lambda[7,5]) + (rB[6,3] * rMPC_Lambda[7,6]) + (rB[7,3] * rMPC_Lambda[7,7]) + (rB[8,3] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[6,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[6,4] - rMPC_U_Seq[5,4]) - (rMPC_U_Seq[7,4] - rMPC_U_Seq[6,4]))) + ((rB[1,4] * rMPC_Lambda[7,1]) + (rB[2,4] * rMPC_Lambda[7,2]) + (rB[3,4] * rMPC_Lambda[7,3]) + (rB[4,4] * rMPC_Lambda[7,4]) + (rB[5,4] * rMPC_Lambda[7,5]) + (rB[6,4] * rMPC_Lambda[7,6]) + (rB[7,4] * rMPC_Lambda[7,7]) + (rB[8,4] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[6,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[6,5] - rMPC_U_Seq[5,5]) - (rMPC_U_Seq[7,5] - rMPC_U_Seq[6,5]))) + ((rB[1,5] * rMPC_Lambda[7,1]) + (rB[2,5] * rMPC_Lambda[7,2]) + (rB[3,5] * rMPC_Lambda[7,3]) + (rB[4,5] * rMPC_Lambda[7,4]) + (rB[5,5] * rMPC_Lambda[7,5]) + (rB[6,5] * rMPC_Lambda[7,6]) + (rB[7,5] * rMPC_Lambda[7,7]) + (rB[8,5] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[6,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[6,6] - rMPC_U_Seq[5,6]) - (rMPC_U_Seq[7,6] - rMPC_U_Seq[6,6]))) + ((rB[1,6] * rMPC_Lambda[7,1]) + (rB[2,6] * rMPC_Lambda[7,2]) + (rB[3,6] * rMPC_Lambda[7,3]) + (rB[4,6] * rMPC_Lambda[7,4]) + (rB[5,6] * rMPC_Lambda[7,5]) + (rB[6,6] * rMPC_Lambda[7,6]) + (rB[7,6] * rMPC_Lambda[7,7]) + (rB[8,6] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[6,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[7,1]) + (rA[2,1] * rMPC_Lambda[7,2]) + (rA[3,1] * rMPC_Lambda[7,3]) + (rA[4,1] * rMPC_Lambda[7,4]) + (rA[5,1] * rMPC_Lambda[7,5]) + (rA[6,1] * rMPC_Lambda[7,6]) + (rA[7,1] * rMPC_Lambda[7,7]) + (rA[8,1] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[6,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[7,1]) + (rA[2,2] * rMPC_Lambda[7,2]) + (rA[3,2] * rMPC_Lambda[7,3]) + (rA[4,2] * rMPC_Lambda[7,4]) + (rA[5,2] * rMPC_Lambda[7,5]) + (rA[6,2] * rMPC_Lambda[7,6]) + (rA[7,2] * rMPC_Lambda[7,7]) + (rA[8,2] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[6,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[7,1]) + (rA[2,3] * rMPC_Lambda[7,2]) + (rA[3,3] * rMPC_Lambda[7,3]) + (rA[4,3] * rMPC_Lambda[7,4]) + (rA[5,3] * rMPC_Lambda[7,5]) + (rA[6,3] * rMPC_Lambda[7,6]) + (rA[7,3] * rMPC_Lambda[7,7]) + (rA[8,3] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[6,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[7,1]) + (rA[2,4] * rMPC_Lambda[7,2]) + (rA[3,4] * rMPC_Lambda[7,3]) + (rA[4,4] * rMPC_Lambda[7,4]) + (rA[5,4] * rMPC_Lambda[7,5]) + (rA[6,4] * rMPC_Lambda[7,6]) + (rA[7,4] * rMPC_Lambda[7,7]) + (rA[8,4] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[6,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[7,1]) + (rA[2,5] * rMPC_Lambda[7,2]) + (rA[3,5] * rMPC_Lambda[7,3]) + (rA[4,5] * rMPC_Lambda[7,4]) + (rA[5,5] * rMPC_Lambda[7,5]) + (rA[6,5] * rMPC_Lambda[7,6]) + (rA[7,5] * rMPC_Lambda[7,7]) + (rA[8,5] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[6,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[7,1]) + (rA[2,6] * rMPC_Lambda[7,2]) + (rA[3,6] * rMPC_Lambda[7,3]) + (rA[4,6] * rMPC_Lambda[7,4]) + (rA[5,6] * rMPC_Lambda[7,5]) + (rA[6,6] * rMPC_Lambda[7,6]) + (rA[7,6] * rMPC_Lambda[7,7]) + (rA[8,6] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[6,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[7,1]) + (rA[2,7] * rMPC_Lambda[7,2]) + (rA[3,7] * rMPC_Lambda[7,3]) + (rA[4,7] * rMPC_Lambda[7,4]) + (rA[5,7] * rMPC_Lambda[7,5]) + (rA[6,7] * rMPC_Lambda[7,6]) + (rA[7,7] * rMPC_Lambda[7,7]) + (rA[8,7] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[6,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[7,1]) + (rA[2,8] * rMPC_Lambda[7,2]) + (rA[3,8] * rMPC_Lambda[7,3]) + (rA[4,8] * rMPC_Lambda[7,4]) + (rA[5,8] * rMPC_Lambda[7,5]) + (rA[6,8] * rMPC_Lambda[7,6]) + (rA[7,8] * rMPC_Lambda[7,7]) + (rA[8,8] * rMPC_Lambda[7,8]));
    (* --- Backward Adjoint Step k = 5 --- *)
    rMPC_GradU[5,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[5,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[5,1] - rMPC_U_Seq[4,1]) - (rMPC_U_Seq[6,1] - rMPC_U_Seq[5,1]))) + ((rB[1,1] * rMPC_Lambda[6,1]) + (rB[2,1] * rMPC_Lambda[6,2]) + (rB[3,1] * rMPC_Lambda[6,3]) + (rB[4,1] * rMPC_Lambda[6,4]) + (rB[5,1] * rMPC_Lambda[6,5]) + (rB[6,1] * rMPC_Lambda[6,6]) + (rB[7,1] * rMPC_Lambda[6,7]) + (rB[8,1] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[5,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[5,2] - rMPC_U_Seq[4,2]) - (rMPC_U_Seq[6,2] - rMPC_U_Seq[5,2]))) + ((rB[1,2] * rMPC_Lambda[6,1]) + (rB[2,2] * rMPC_Lambda[6,2]) + (rB[3,2] * rMPC_Lambda[6,3]) + (rB[4,2] * rMPC_Lambda[6,4]) + (rB[5,2] * rMPC_Lambda[6,5]) + (rB[6,2] * rMPC_Lambda[6,6]) + (rB[7,2] * rMPC_Lambda[6,7]) + (rB[8,2] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[5,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[5,3] - rMPC_U_Seq[4,3]) - (rMPC_U_Seq[6,3] - rMPC_U_Seq[5,3]))) + ((rB[1,3] * rMPC_Lambda[6,1]) + (rB[2,3] * rMPC_Lambda[6,2]) + (rB[3,3] * rMPC_Lambda[6,3]) + (rB[4,3] * rMPC_Lambda[6,4]) + (rB[5,3] * rMPC_Lambda[6,5]) + (rB[6,3] * rMPC_Lambda[6,6]) + (rB[7,3] * rMPC_Lambda[6,7]) + (rB[8,3] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[5,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[5,4] - rMPC_U_Seq[4,4]) - (rMPC_U_Seq[6,4] - rMPC_U_Seq[5,4]))) + ((rB[1,4] * rMPC_Lambda[6,1]) + (rB[2,4] * rMPC_Lambda[6,2]) + (rB[3,4] * rMPC_Lambda[6,3]) + (rB[4,4] * rMPC_Lambda[6,4]) + (rB[5,4] * rMPC_Lambda[6,5]) + (rB[6,4] * rMPC_Lambda[6,6]) + (rB[7,4] * rMPC_Lambda[6,7]) + (rB[8,4] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[5,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[5,5] - rMPC_U_Seq[4,5]) - (rMPC_U_Seq[6,5] - rMPC_U_Seq[5,5]))) + ((rB[1,5] * rMPC_Lambda[6,1]) + (rB[2,5] * rMPC_Lambda[6,2]) + (rB[3,5] * rMPC_Lambda[6,3]) + (rB[4,5] * rMPC_Lambda[6,4]) + (rB[5,5] * rMPC_Lambda[6,5]) + (rB[6,5] * rMPC_Lambda[6,6]) + (rB[7,5] * rMPC_Lambda[6,7]) + (rB[8,5] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[5,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[5,6] - rMPC_U_Seq[4,6]) - (rMPC_U_Seq[6,6] - rMPC_U_Seq[5,6]))) + ((rB[1,6] * rMPC_Lambda[6,1]) + (rB[2,6] * rMPC_Lambda[6,2]) + (rB[3,6] * rMPC_Lambda[6,3]) + (rB[4,6] * rMPC_Lambda[6,4]) + (rB[5,6] * rMPC_Lambda[6,5]) + (rB[6,6] * rMPC_Lambda[6,6]) + (rB[7,6] * rMPC_Lambda[6,7]) + (rB[8,6] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[5,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[6,1]) + (rA[2,1] * rMPC_Lambda[6,2]) + (rA[3,1] * rMPC_Lambda[6,3]) + (rA[4,1] * rMPC_Lambda[6,4]) + (rA[5,1] * rMPC_Lambda[6,5]) + (rA[6,1] * rMPC_Lambda[6,6]) + (rA[7,1] * rMPC_Lambda[6,7]) + (rA[8,1] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[5,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[6,1]) + (rA[2,2] * rMPC_Lambda[6,2]) + (rA[3,2] * rMPC_Lambda[6,3]) + (rA[4,2] * rMPC_Lambda[6,4]) + (rA[5,2] * rMPC_Lambda[6,5]) + (rA[6,2] * rMPC_Lambda[6,6]) + (rA[7,2] * rMPC_Lambda[6,7]) + (rA[8,2] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[5,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[6,1]) + (rA[2,3] * rMPC_Lambda[6,2]) + (rA[3,3] * rMPC_Lambda[6,3]) + (rA[4,3] * rMPC_Lambda[6,4]) + (rA[5,3] * rMPC_Lambda[6,5]) + (rA[6,3] * rMPC_Lambda[6,6]) + (rA[7,3] * rMPC_Lambda[6,7]) + (rA[8,3] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[5,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[6,1]) + (rA[2,4] * rMPC_Lambda[6,2]) + (rA[3,4] * rMPC_Lambda[6,3]) + (rA[4,4] * rMPC_Lambda[6,4]) + (rA[5,4] * rMPC_Lambda[6,5]) + (rA[6,4] * rMPC_Lambda[6,6]) + (rA[7,4] * rMPC_Lambda[6,7]) + (rA[8,4] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[5,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[6,1]) + (rA[2,5] * rMPC_Lambda[6,2]) + (rA[3,5] * rMPC_Lambda[6,3]) + (rA[4,5] * rMPC_Lambda[6,4]) + (rA[5,5] * rMPC_Lambda[6,5]) + (rA[6,5] * rMPC_Lambda[6,6]) + (rA[7,5] * rMPC_Lambda[6,7]) + (rA[8,5] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[5,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[6,1]) + (rA[2,6] * rMPC_Lambda[6,2]) + (rA[3,6] * rMPC_Lambda[6,3]) + (rA[4,6] * rMPC_Lambda[6,4]) + (rA[5,6] * rMPC_Lambda[6,5]) + (rA[6,6] * rMPC_Lambda[6,6]) + (rA[7,6] * rMPC_Lambda[6,7]) + (rA[8,6] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[5,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[6,1]) + (rA[2,7] * rMPC_Lambda[6,2]) + (rA[3,7] * rMPC_Lambda[6,3]) + (rA[4,7] * rMPC_Lambda[6,4]) + (rA[5,7] * rMPC_Lambda[6,5]) + (rA[6,7] * rMPC_Lambda[6,6]) + (rA[7,7] * rMPC_Lambda[6,7]) + (rA[8,7] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[5,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[6,1]) + (rA[2,8] * rMPC_Lambda[6,2]) + (rA[3,8] * rMPC_Lambda[6,3]) + (rA[4,8] * rMPC_Lambda[6,4]) + (rA[5,8] * rMPC_Lambda[6,5]) + (rA[6,8] * rMPC_Lambda[6,6]) + (rA[7,8] * rMPC_Lambda[6,7]) + (rA[8,8] * rMPC_Lambda[6,8]));
    (* --- Backward Adjoint Step k = 4 --- *)
    rMPC_GradU[4,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[4,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[4,1] - rMPC_U_Seq[3,1]) - (rMPC_U_Seq[5,1] - rMPC_U_Seq[4,1]))) + ((rB[1,1] * rMPC_Lambda[5,1]) + (rB[2,1] * rMPC_Lambda[5,2]) + (rB[3,1] * rMPC_Lambda[5,3]) + (rB[4,1] * rMPC_Lambda[5,4]) + (rB[5,1] * rMPC_Lambda[5,5]) + (rB[6,1] * rMPC_Lambda[5,6]) + (rB[7,1] * rMPC_Lambda[5,7]) + (rB[8,1] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[4,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[4,2] - rMPC_U_Seq[3,2]) - (rMPC_U_Seq[5,2] - rMPC_U_Seq[4,2]))) + ((rB[1,2] * rMPC_Lambda[5,1]) + (rB[2,2] * rMPC_Lambda[5,2]) + (rB[3,2] * rMPC_Lambda[5,3]) + (rB[4,2] * rMPC_Lambda[5,4]) + (rB[5,2] * rMPC_Lambda[5,5]) + (rB[6,2] * rMPC_Lambda[5,6]) + (rB[7,2] * rMPC_Lambda[5,7]) + (rB[8,2] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[4,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[4,3] - rMPC_U_Seq[3,3]) - (rMPC_U_Seq[5,3] - rMPC_U_Seq[4,3]))) + ((rB[1,3] * rMPC_Lambda[5,1]) + (rB[2,3] * rMPC_Lambda[5,2]) + (rB[3,3] * rMPC_Lambda[5,3]) + (rB[4,3] * rMPC_Lambda[5,4]) + (rB[5,3] * rMPC_Lambda[5,5]) + (rB[6,3] * rMPC_Lambda[5,6]) + (rB[7,3] * rMPC_Lambda[5,7]) + (rB[8,3] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[4,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[4,4] - rMPC_U_Seq[3,4]) - (rMPC_U_Seq[5,4] - rMPC_U_Seq[4,4]))) + ((rB[1,4] * rMPC_Lambda[5,1]) + (rB[2,4] * rMPC_Lambda[5,2]) + (rB[3,4] * rMPC_Lambda[5,3]) + (rB[4,4] * rMPC_Lambda[5,4]) + (rB[5,4] * rMPC_Lambda[5,5]) + (rB[6,4] * rMPC_Lambda[5,6]) + (rB[7,4] * rMPC_Lambda[5,7]) + (rB[8,4] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[4,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[4,5] - rMPC_U_Seq[3,5]) - (rMPC_U_Seq[5,5] - rMPC_U_Seq[4,5]))) + ((rB[1,5] * rMPC_Lambda[5,1]) + (rB[2,5] * rMPC_Lambda[5,2]) + (rB[3,5] * rMPC_Lambda[5,3]) + (rB[4,5] * rMPC_Lambda[5,4]) + (rB[5,5] * rMPC_Lambda[5,5]) + (rB[6,5] * rMPC_Lambda[5,6]) + (rB[7,5] * rMPC_Lambda[5,7]) + (rB[8,5] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[4,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[4,6] - rMPC_U_Seq[3,6]) - (rMPC_U_Seq[5,6] - rMPC_U_Seq[4,6]))) + ((rB[1,6] * rMPC_Lambda[5,1]) + (rB[2,6] * rMPC_Lambda[5,2]) + (rB[3,6] * rMPC_Lambda[5,3]) + (rB[4,6] * rMPC_Lambda[5,4]) + (rB[5,6] * rMPC_Lambda[5,5]) + (rB[6,6] * rMPC_Lambda[5,6]) + (rB[7,6] * rMPC_Lambda[5,7]) + (rB[8,6] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[4,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[5,1]) + (rA[2,1] * rMPC_Lambda[5,2]) + (rA[3,1] * rMPC_Lambda[5,3]) + (rA[4,1] * rMPC_Lambda[5,4]) + (rA[5,1] * rMPC_Lambda[5,5]) + (rA[6,1] * rMPC_Lambda[5,6]) + (rA[7,1] * rMPC_Lambda[5,7]) + (rA[8,1] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[4,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[5,1]) + (rA[2,2] * rMPC_Lambda[5,2]) + (rA[3,2] * rMPC_Lambda[5,3]) + (rA[4,2] * rMPC_Lambda[5,4]) + (rA[5,2] * rMPC_Lambda[5,5]) + (rA[6,2] * rMPC_Lambda[5,6]) + (rA[7,2] * rMPC_Lambda[5,7]) + (rA[8,2] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[4,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[5,1]) + (rA[2,3] * rMPC_Lambda[5,2]) + (rA[3,3] * rMPC_Lambda[5,3]) + (rA[4,3] * rMPC_Lambda[5,4]) + (rA[5,3] * rMPC_Lambda[5,5]) + (rA[6,3] * rMPC_Lambda[5,6]) + (rA[7,3] * rMPC_Lambda[5,7]) + (rA[8,3] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[4,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[5,1]) + (rA[2,4] * rMPC_Lambda[5,2]) + (rA[3,4] * rMPC_Lambda[5,3]) + (rA[4,4] * rMPC_Lambda[5,4]) + (rA[5,4] * rMPC_Lambda[5,5]) + (rA[6,4] * rMPC_Lambda[5,6]) + (rA[7,4] * rMPC_Lambda[5,7]) + (rA[8,4] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[4,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[5,1]) + (rA[2,5] * rMPC_Lambda[5,2]) + (rA[3,5] * rMPC_Lambda[5,3]) + (rA[4,5] * rMPC_Lambda[5,4]) + (rA[5,5] * rMPC_Lambda[5,5]) + (rA[6,5] * rMPC_Lambda[5,6]) + (rA[7,5] * rMPC_Lambda[5,7]) + (rA[8,5] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[4,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[5,1]) + (rA[2,6] * rMPC_Lambda[5,2]) + (rA[3,6] * rMPC_Lambda[5,3]) + (rA[4,6] * rMPC_Lambda[5,4]) + (rA[5,6] * rMPC_Lambda[5,5]) + (rA[6,6] * rMPC_Lambda[5,6]) + (rA[7,6] * rMPC_Lambda[5,7]) + (rA[8,6] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[4,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[5,1]) + (rA[2,7] * rMPC_Lambda[5,2]) + (rA[3,7] * rMPC_Lambda[5,3]) + (rA[4,7] * rMPC_Lambda[5,4]) + (rA[5,7] * rMPC_Lambda[5,5]) + (rA[6,7] * rMPC_Lambda[5,6]) + (rA[7,7] * rMPC_Lambda[5,7]) + (rA[8,7] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[4,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[5,1]) + (rA[2,8] * rMPC_Lambda[5,2]) + (rA[3,8] * rMPC_Lambda[5,3]) + (rA[4,8] * rMPC_Lambda[5,4]) + (rA[5,8] * rMPC_Lambda[5,5]) + (rA[6,8] * rMPC_Lambda[5,6]) + (rA[7,8] * rMPC_Lambda[5,7]) + (rA[8,8] * rMPC_Lambda[5,8]));
    (* --- Backward Adjoint Step k = 3 --- *)
    rMPC_GradU[3,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[3,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[3,1] - rMPC_U_Seq[2,1]) - (rMPC_U_Seq[4,1] - rMPC_U_Seq[3,1]))) + ((rB[1,1] * rMPC_Lambda[4,1]) + (rB[2,1] * rMPC_Lambda[4,2]) + (rB[3,1] * rMPC_Lambda[4,3]) + (rB[4,1] * rMPC_Lambda[4,4]) + (rB[5,1] * rMPC_Lambda[4,5]) + (rB[6,1] * rMPC_Lambda[4,6]) + (rB[7,1] * rMPC_Lambda[4,7]) + (rB[8,1] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[3,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[3,2] - rMPC_U_Seq[2,2]) - (rMPC_U_Seq[4,2] - rMPC_U_Seq[3,2]))) + ((rB[1,2] * rMPC_Lambda[4,1]) + (rB[2,2] * rMPC_Lambda[4,2]) + (rB[3,2] * rMPC_Lambda[4,3]) + (rB[4,2] * rMPC_Lambda[4,4]) + (rB[5,2] * rMPC_Lambda[4,5]) + (rB[6,2] * rMPC_Lambda[4,6]) + (rB[7,2] * rMPC_Lambda[4,7]) + (rB[8,2] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[3,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[3,3] - rMPC_U_Seq[2,3]) - (rMPC_U_Seq[4,3] - rMPC_U_Seq[3,3]))) + ((rB[1,3] * rMPC_Lambda[4,1]) + (rB[2,3] * rMPC_Lambda[4,2]) + (rB[3,3] * rMPC_Lambda[4,3]) + (rB[4,3] * rMPC_Lambda[4,4]) + (rB[5,3] * rMPC_Lambda[4,5]) + (rB[6,3] * rMPC_Lambda[4,6]) + (rB[7,3] * rMPC_Lambda[4,7]) + (rB[8,3] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[3,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[3,4] - rMPC_U_Seq[2,4]) - (rMPC_U_Seq[4,4] - rMPC_U_Seq[3,4]))) + ((rB[1,4] * rMPC_Lambda[4,1]) + (rB[2,4] * rMPC_Lambda[4,2]) + (rB[3,4] * rMPC_Lambda[4,3]) + (rB[4,4] * rMPC_Lambda[4,4]) + (rB[5,4] * rMPC_Lambda[4,5]) + (rB[6,4] * rMPC_Lambda[4,6]) + (rB[7,4] * rMPC_Lambda[4,7]) + (rB[8,4] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[3,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[3,5] - rMPC_U_Seq[2,5]) - (rMPC_U_Seq[4,5] - rMPC_U_Seq[3,5]))) + ((rB[1,5] * rMPC_Lambda[4,1]) + (rB[2,5] * rMPC_Lambda[4,2]) + (rB[3,5] * rMPC_Lambda[4,3]) + (rB[4,5] * rMPC_Lambda[4,4]) + (rB[5,5] * rMPC_Lambda[4,5]) + (rB[6,5] * rMPC_Lambda[4,6]) + (rB[7,5] * rMPC_Lambda[4,7]) + (rB[8,5] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[3,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[3,6] - rMPC_U_Seq[2,6]) - (rMPC_U_Seq[4,6] - rMPC_U_Seq[3,6]))) + ((rB[1,6] * rMPC_Lambda[4,1]) + (rB[2,6] * rMPC_Lambda[4,2]) + (rB[3,6] * rMPC_Lambda[4,3]) + (rB[4,6] * rMPC_Lambda[4,4]) + (rB[5,6] * rMPC_Lambda[4,5]) + (rB[6,6] * rMPC_Lambda[4,6]) + (rB[7,6] * rMPC_Lambda[4,7]) + (rB[8,6] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[3,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[4,1]) + (rA[2,1] * rMPC_Lambda[4,2]) + (rA[3,1] * rMPC_Lambda[4,3]) + (rA[4,1] * rMPC_Lambda[4,4]) + (rA[5,1] * rMPC_Lambda[4,5]) + (rA[6,1] * rMPC_Lambda[4,6]) + (rA[7,1] * rMPC_Lambda[4,7]) + (rA[8,1] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[3,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[4,1]) + (rA[2,2] * rMPC_Lambda[4,2]) + (rA[3,2] * rMPC_Lambda[4,3]) + (rA[4,2] * rMPC_Lambda[4,4]) + (rA[5,2] * rMPC_Lambda[4,5]) + (rA[6,2] * rMPC_Lambda[4,6]) + (rA[7,2] * rMPC_Lambda[4,7]) + (rA[8,2] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[3,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[4,1]) + (rA[2,3] * rMPC_Lambda[4,2]) + (rA[3,3] * rMPC_Lambda[4,3]) + (rA[4,3] * rMPC_Lambda[4,4]) + (rA[5,3] * rMPC_Lambda[4,5]) + (rA[6,3] * rMPC_Lambda[4,6]) + (rA[7,3] * rMPC_Lambda[4,7]) + (rA[8,3] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[3,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[4,1]) + (rA[2,4] * rMPC_Lambda[4,2]) + (rA[3,4] * rMPC_Lambda[4,3]) + (rA[4,4] * rMPC_Lambda[4,4]) + (rA[5,4] * rMPC_Lambda[4,5]) + (rA[6,4] * rMPC_Lambda[4,6]) + (rA[7,4] * rMPC_Lambda[4,7]) + (rA[8,4] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[3,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[4,1]) + (rA[2,5] * rMPC_Lambda[4,2]) + (rA[3,5] * rMPC_Lambda[4,3]) + (rA[4,5] * rMPC_Lambda[4,4]) + (rA[5,5] * rMPC_Lambda[4,5]) + (rA[6,5] * rMPC_Lambda[4,6]) + (rA[7,5] * rMPC_Lambda[4,7]) + (rA[8,5] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[3,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[4,1]) + (rA[2,6] * rMPC_Lambda[4,2]) + (rA[3,6] * rMPC_Lambda[4,3]) + (rA[4,6] * rMPC_Lambda[4,4]) + (rA[5,6] * rMPC_Lambda[4,5]) + (rA[6,6] * rMPC_Lambda[4,6]) + (rA[7,6] * rMPC_Lambda[4,7]) + (rA[8,6] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[3,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[4,1]) + (rA[2,7] * rMPC_Lambda[4,2]) + (rA[3,7] * rMPC_Lambda[4,3]) + (rA[4,7] * rMPC_Lambda[4,4]) + (rA[5,7] * rMPC_Lambda[4,5]) + (rA[6,7] * rMPC_Lambda[4,6]) + (rA[7,7] * rMPC_Lambda[4,7]) + (rA[8,7] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[3,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[4,1]) + (rA[2,8] * rMPC_Lambda[4,2]) + (rA[3,8] * rMPC_Lambda[4,3]) + (rA[4,8] * rMPC_Lambda[4,4]) + (rA[5,8] * rMPC_Lambda[4,5]) + (rA[6,8] * rMPC_Lambda[4,6]) + (rA[7,8] * rMPC_Lambda[4,7]) + (rA[8,8] * rMPC_Lambda[4,8]));
    (* --- Backward Adjoint Step k = 2 --- *)
    rMPC_GradU[2,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[2,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[2,1] - rMPC_U_Seq[1,1]) - (rMPC_U_Seq[3,1] - rMPC_U_Seq[2,1]))) + ((rB[1,1] * rMPC_Lambda[3,1]) + (rB[2,1] * rMPC_Lambda[3,2]) + (rB[3,1] * rMPC_Lambda[3,3]) + (rB[4,1] * rMPC_Lambda[3,4]) + (rB[5,1] * rMPC_Lambda[3,5]) + (rB[6,1] * rMPC_Lambda[3,6]) + (rB[7,1] * rMPC_Lambda[3,7]) + (rB[8,1] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[2,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[2,2] - rMPC_U_Seq[1,2]) - (rMPC_U_Seq[3,2] - rMPC_U_Seq[2,2]))) + ((rB[1,2] * rMPC_Lambda[3,1]) + (rB[2,2] * rMPC_Lambda[3,2]) + (rB[3,2] * rMPC_Lambda[3,3]) + (rB[4,2] * rMPC_Lambda[3,4]) + (rB[5,2] * rMPC_Lambda[3,5]) + (rB[6,2] * rMPC_Lambda[3,6]) + (rB[7,2] * rMPC_Lambda[3,7]) + (rB[8,2] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[2,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[2,3] - rMPC_U_Seq[1,3]) - (rMPC_U_Seq[3,3] - rMPC_U_Seq[2,3]))) + ((rB[1,3] * rMPC_Lambda[3,1]) + (rB[2,3] * rMPC_Lambda[3,2]) + (rB[3,3] * rMPC_Lambda[3,3]) + (rB[4,3] * rMPC_Lambda[3,4]) + (rB[5,3] * rMPC_Lambda[3,5]) + (rB[6,3] * rMPC_Lambda[3,6]) + (rB[7,3] * rMPC_Lambda[3,7]) + (rB[8,3] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[2,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[2,4] - rMPC_U_Seq[1,4]) - (rMPC_U_Seq[3,4] - rMPC_U_Seq[2,4]))) + ((rB[1,4] * rMPC_Lambda[3,1]) + (rB[2,4] * rMPC_Lambda[3,2]) + (rB[3,4] * rMPC_Lambda[3,3]) + (rB[4,4] * rMPC_Lambda[3,4]) + (rB[5,4] * rMPC_Lambda[3,5]) + (rB[6,4] * rMPC_Lambda[3,6]) + (rB[7,4] * rMPC_Lambda[3,7]) + (rB[8,4] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[2,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[2,5] - rMPC_U_Seq[1,5]) - (rMPC_U_Seq[3,5] - rMPC_U_Seq[2,5]))) + ((rB[1,5] * rMPC_Lambda[3,1]) + (rB[2,5] * rMPC_Lambda[3,2]) + (rB[3,5] * rMPC_Lambda[3,3]) + (rB[4,5] * rMPC_Lambda[3,4]) + (rB[5,5] * rMPC_Lambda[3,5]) + (rB[6,5] * rMPC_Lambda[3,6]) + (rB[7,5] * rMPC_Lambda[3,7]) + (rB[8,5] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[2,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[2,6] - rMPC_U_Seq[1,6]) - (rMPC_U_Seq[3,6] - rMPC_U_Seq[2,6]))) + ((rB[1,6] * rMPC_Lambda[3,1]) + (rB[2,6] * rMPC_Lambda[3,2]) + (rB[3,6] * rMPC_Lambda[3,3]) + (rB[4,6] * rMPC_Lambda[3,4]) + (rB[5,6] * rMPC_Lambda[3,5]) + (rB[6,6] * rMPC_Lambda[3,6]) + (rB[7,6] * rMPC_Lambda[3,7]) + (rB[8,6] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[2,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[3,1]) + (rA[2,1] * rMPC_Lambda[3,2]) + (rA[3,1] * rMPC_Lambda[3,3]) + (rA[4,1] * rMPC_Lambda[3,4]) + (rA[5,1] * rMPC_Lambda[3,5]) + (rA[6,1] * rMPC_Lambda[3,6]) + (rA[7,1] * rMPC_Lambda[3,7]) + (rA[8,1] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[2,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[3,1]) + (rA[2,2] * rMPC_Lambda[3,2]) + (rA[3,2] * rMPC_Lambda[3,3]) + (rA[4,2] * rMPC_Lambda[3,4]) + (rA[5,2] * rMPC_Lambda[3,5]) + (rA[6,2] * rMPC_Lambda[3,6]) + (rA[7,2] * rMPC_Lambda[3,7]) + (rA[8,2] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[2,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[3,1]) + (rA[2,3] * rMPC_Lambda[3,2]) + (rA[3,3] * rMPC_Lambda[3,3]) + (rA[4,3] * rMPC_Lambda[3,4]) + (rA[5,3] * rMPC_Lambda[3,5]) + (rA[6,3] * rMPC_Lambda[3,6]) + (rA[7,3] * rMPC_Lambda[3,7]) + (rA[8,3] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[2,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[3,1]) + (rA[2,4] * rMPC_Lambda[3,2]) + (rA[3,4] * rMPC_Lambda[3,3]) + (rA[4,4] * rMPC_Lambda[3,4]) + (rA[5,4] * rMPC_Lambda[3,5]) + (rA[6,4] * rMPC_Lambda[3,6]) + (rA[7,4] * rMPC_Lambda[3,7]) + (rA[8,4] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[2,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[3,1]) + (rA[2,5] * rMPC_Lambda[3,2]) + (rA[3,5] * rMPC_Lambda[3,3]) + (rA[4,5] * rMPC_Lambda[3,4]) + (rA[5,5] * rMPC_Lambda[3,5]) + (rA[6,5] * rMPC_Lambda[3,6]) + (rA[7,5] * rMPC_Lambda[3,7]) + (rA[8,5] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[2,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[3,1]) + (rA[2,6] * rMPC_Lambda[3,2]) + (rA[3,6] * rMPC_Lambda[3,3]) + (rA[4,6] * rMPC_Lambda[3,4]) + (rA[5,6] * rMPC_Lambda[3,5]) + (rA[6,6] * rMPC_Lambda[3,6]) + (rA[7,6] * rMPC_Lambda[3,7]) + (rA[8,6] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[2,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[3,1]) + (rA[2,7] * rMPC_Lambda[3,2]) + (rA[3,7] * rMPC_Lambda[3,3]) + (rA[4,7] * rMPC_Lambda[3,4]) + (rA[5,7] * rMPC_Lambda[3,5]) + (rA[6,7] * rMPC_Lambda[3,6]) + (rA[7,7] * rMPC_Lambda[3,7]) + (rA[8,7] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[2,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[3,1]) + (rA[2,8] * rMPC_Lambda[3,2]) + (rA[3,8] * rMPC_Lambda[3,3]) + (rA[4,8] * rMPC_Lambda[3,4]) + (rA[5,8] * rMPC_Lambda[3,5]) + (rA[6,8] * rMPC_Lambda[3,6]) + (rA[7,8] * rMPC_Lambda[3,7]) + (rA[8,8] * rMPC_Lambda[3,8]));
    (* --- Backward Adjoint Step k = 1 --- *)
    rMPC_GradU[1,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[1,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[1,1] - rMPC_U_Seq[0,1]) - (rMPC_U_Seq[2,1] - rMPC_U_Seq[1,1]))) + ((rB[1,1] * rMPC_Lambda[2,1]) + (rB[2,1] * rMPC_Lambda[2,2]) + (rB[3,1] * rMPC_Lambda[2,3]) + (rB[4,1] * rMPC_Lambda[2,4]) + (rB[5,1] * rMPC_Lambda[2,5]) + (rB[6,1] * rMPC_Lambda[2,6]) + (rB[7,1] * rMPC_Lambda[2,7]) + (rB[8,1] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[1,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[1,2] - rMPC_U_Seq[0,2]) - (rMPC_U_Seq[2,2] - rMPC_U_Seq[1,2]))) + ((rB[1,2] * rMPC_Lambda[2,1]) + (rB[2,2] * rMPC_Lambda[2,2]) + (rB[3,2] * rMPC_Lambda[2,3]) + (rB[4,2] * rMPC_Lambda[2,4]) + (rB[5,2] * rMPC_Lambda[2,5]) + (rB[6,2] * rMPC_Lambda[2,6]) + (rB[7,2] * rMPC_Lambda[2,7]) + (rB[8,2] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[1,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[1,3] - rMPC_U_Seq[0,3]) - (rMPC_U_Seq[2,3] - rMPC_U_Seq[1,3]))) + ((rB[1,3] * rMPC_Lambda[2,1]) + (rB[2,3] * rMPC_Lambda[2,2]) + (rB[3,3] * rMPC_Lambda[2,3]) + (rB[4,3] * rMPC_Lambda[2,4]) + (rB[5,3] * rMPC_Lambda[2,5]) + (rB[6,3] * rMPC_Lambda[2,6]) + (rB[7,3] * rMPC_Lambda[2,7]) + (rB[8,3] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[1,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[1,4] - rMPC_U_Seq[0,4]) - (rMPC_U_Seq[2,4] - rMPC_U_Seq[1,4]))) + ((rB[1,4] * rMPC_Lambda[2,1]) + (rB[2,4] * rMPC_Lambda[2,2]) + (rB[3,4] * rMPC_Lambda[2,3]) + (rB[4,4] * rMPC_Lambda[2,4]) + (rB[5,4] * rMPC_Lambda[2,5]) + (rB[6,4] * rMPC_Lambda[2,6]) + (rB[7,4] * rMPC_Lambda[2,7]) + (rB[8,4] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[1,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[1,5] - rMPC_U_Seq[0,5]) - (rMPC_U_Seq[2,5] - rMPC_U_Seq[1,5]))) + ((rB[1,5] * rMPC_Lambda[2,1]) + (rB[2,5] * rMPC_Lambda[2,2]) + (rB[3,5] * rMPC_Lambda[2,3]) + (rB[4,5] * rMPC_Lambda[2,4]) + (rB[5,5] * rMPC_Lambda[2,5]) + (rB[6,5] * rMPC_Lambda[2,6]) + (rB[7,5] * rMPC_Lambda[2,7]) + (rB[8,5] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[1,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[1,6] - rMPC_U_Seq[0,6]) - (rMPC_U_Seq[2,6] - rMPC_U_Seq[1,6]))) + ((rB[1,6] * rMPC_Lambda[2,1]) + (rB[2,6] * rMPC_Lambda[2,2]) + (rB[3,6] * rMPC_Lambda[2,3]) + (rB[4,6] * rMPC_Lambda[2,4]) + (rB[5,6] * rMPC_Lambda[2,5]) + (rB[6,6] * rMPC_Lambda[2,6]) + (rB[7,6] * rMPC_Lambda[2,7]) + (rB[8,6] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[1,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[2,1]) + (rA[2,1] * rMPC_Lambda[2,2]) + (rA[3,1] * rMPC_Lambda[2,3]) + (rA[4,1] * rMPC_Lambda[2,4]) + (rA[5,1] * rMPC_Lambda[2,5]) + (rA[6,1] * rMPC_Lambda[2,6]) + (rA[7,1] * rMPC_Lambda[2,7]) + (rA[8,1] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[1,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[2,1]) + (rA[2,2] * rMPC_Lambda[2,2]) + (rA[3,2] * rMPC_Lambda[2,3]) + (rA[4,2] * rMPC_Lambda[2,4]) + (rA[5,2] * rMPC_Lambda[2,5]) + (rA[6,2] * rMPC_Lambda[2,6]) + (rA[7,2] * rMPC_Lambda[2,7]) + (rA[8,2] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[1,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[2,1]) + (rA[2,3] * rMPC_Lambda[2,2]) + (rA[3,3] * rMPC_Lambda[2,3]) + (rA[4,3] * rMPC_Lambda[2,4]) + (rA[5,3] * rMPC_Lambda[2,5]) + (rA[6,3] * rMPC_Lambda[2,6]) + (rA[7,3] * rMPC_Lambda[2,7]) + (rA[8,3] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[1,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[2,1]) + (rA[2,4] * rMPC_Lambda[2,2]) + (rA[3,4] * rMPC_Lambda[2,3]) + (rA[4,4] * rMPC_Lambda[2,4]) + (rA[5,4] * rMPC_Lambda[2,5]) + (rA[6,4] * rMPC_Lambda[2,6]) + (rA[7,4] * rMPC_Lambda[2,7]) + (rA[8,4] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[1,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[2,1]) + (rA[2,5] * rMPC_Lambda[2,2]) + (rA[3,5] * rMPC_Lambda[2,3]) + (rA[4,5] * rMPC_Lambda[2,4]) + (rA[5,5] * rMPC_Lambda[2,5]) + (rA[6,5] * rMPC_Lambda[2,6]) + (rA[7,5] * rMPC_Lambda[2,7]) + (rA[8,5] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[1,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[2,1]) + (rA[2,6] * rMPC_Lambda[2,2]) + (rA[3,6] * rMPC_Lambda[2,3]) + (rA[4,6] * rMPC_Lambda[2,4]) + (rA[5,6] * rMPC_Lambda[2,5]) + (rA[6,6] * rMPC_Lambda[2,6]) + (rA[7,6] * rMPC_Lambda[2,7]) + (rA[8,6] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[1,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[2,1]) + (rA[2,7] * rMPC_Lambda[2,2]) + (rA[3,7] * rMPC_Lambda[2,3]) + (rA[4,7] * rMPC_Lambda[2,4]) + (rA[5,7] * rMPC_Lambda[2,5]) + (rA[6,7] * rMPC_Lambda[2,6]) + (rA[7,7] * rMPC_Lambda[2,7]) + (rA[8,7] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[1,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[2,1]) + (rA[2,8] * rMPC_Lambda[2,2]) + (rA[3,8] * rMPC_Lambda[2,3]) + (rA[4,8] * rMPC_Lambda[2,4]) + (rA[5,8] * rMPC_Lambda[2,5]) + (rA[6,8] * rMPC_Lambda[2,6]) + (rA[7,8] * rMPC_Lambda[2,7]) + (rA[8,8] * rMPC_Lambda[2,8]));
    (* --- Backward Adjoint Step k = 0 --- *)
    rMPC_GradU[0,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[0,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[0,1] - rU_Applied[1]) - (rMPC_U_Seq[1,1] - rMPC_U_Seq[0,1]))) + ((rB[1,1] * rMPC_Lambda[1,1]) + (rB[2,1] * rMPC_Lambda[1,2]) + (rB[3,1] * rMPC_Lambda[1,3]) + (rB[4,1] * rMPC_Lambda[1,4]) + (rB[5,1] * rMPC_Lambda[1,5]) + (rB[6,1] * rMPC_Lambda[1,6]) + (rB[7,1] * rMPC_Lambda[1,7]) + (rB[8,1] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[0,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[0,2] - rU_Applied[2]) - (rMPC_U_Seq[1,2] - rMPC_U_Seq[0,2]))) + ((rB[1,2] * rMPC_Lambda[1,1]) + (rB[2,2] * rMPC_Lambda[1,2]) + (rB[3,2] * rMPC_Lambda[1,3]) + (rB[4,2] * rMPC_Lambda[1,4]) + (rB[5,2] * rMPC_Lambda[1,5]) + (rB[6,2] * rMPC_Lambda[1,6]) + (rB[7,2] * rMPC_Lambda[1,7]) + (rB[8,2] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[0,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[0,3] - rU_Applied[3]) - (rMPC_U_Seq[1,3] - rMPC_U_Seq[0,3]))) + ((rB[1,3] * rMPC_Lambda[1,1]) + (rB[2,3] * rMPC_Lambda[1,2]) + (rB[3,3] * rMPC_Lambda[1,3]) + (rB[4,3] * rMPC_Lambda[1,4]) + (rB[5,3] * rMPC_Lambda[1,5]) + (rB[6,3] * rMPC_Lambda[1,6]) + (rB[7,3] * rMPC_Lambda[1,7]) + (rB[8,3] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[0,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[0,4] - rU_Applied[4]) - (rMPC_U_Seq[1,4] - rMPC_U_Seq[0,4]))) + ((rB[1,4] * rMPC_Lambda[1,1]) + (rB[2,4] * rMPC_Lambda[1,2]) + (rB[3,4] * rMPC_Lambda[1,3]) + (rB[4,4] * rMPC_Lambda[1,4]) + (rB[5,4] * rMPC_Lambda[1,5]) + (rB[6,4] * rMPC_Lambda[1,6]) + (rB[7,4] * rMPC_Lambda[1,7]) + (rB[8,4] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[0,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[0,5] - rU_Applied[5]) - (rMPC_U_Seq[1,5] - rMPC_U_Seq[0,5]))) + ((rB[1,5] * rMPC_Lambda[1,1]) + (rB[2,5] * rMPC_Lambda[1,2]) + (rB[3,5] * rMPC_Lambda[1,3]) + (rB[4,5] * rMPC_Lambda[1,4]) + (rB[5,5] * rMPC_Lambda[1,5]) + (rB[6,5] * rMPC_Lambda[1,6]) + (rB[7,5] * rMPC_Lambda[1,7]) + (rB[8,5] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[0,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[0,6] - rU_Applied[6]) - (rMPC_U_Seq[1,6] - rMPC_U_Seq[0,6]))) + ((rB[1,6] * rMPC_Lambda[1,1]) + (rB[2,6] * rMPC_Lambda[1,2]) + (rB[3,6] * rMPC_Lambda[1,3]) + (rB[4,6] * rMPC_Lambda[1,4]) + (rB[5,6] * rMPC_Lambda[1,5]) + (rB[6,6] * rMPC_Lambda[1,6]) + (rB[7,6] * rMPC_Lambda[1,7]) + (rB[8,6] * rMPC_Lambda[1,8]));

    (* 3. Projected Gradient Descent Update & Box Saturation [u_min, u_max] *)
    rTmpVal := rMPC_U_Seq[0,1] - (rMPC_StepAlpha * rMPC_GradU[0,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[0,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[0,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[0,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,2] - (rMPC_StepAlpha * rMPC_GradU[0,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[0,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[0,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[0,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,3] - (rMPC_StepAlpha * rMPC_GradU[0,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[0,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[0,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[0,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,4] - (rMPC_StepAlpha * rMPC_GradU[0,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[0,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[0,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[0,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,5] - (rMPC_StepAlpha * rMPC_GradU[0,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[0,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[0,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[0,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,6] - (rMPC_StepAlpha * rMPC_GradU[0,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[0,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[0,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[0,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,1] - (rMPC_StepAlpha * rMPC_GradU[1,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[1,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[1,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[1,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,2] - (rMPC_StepAlpha * rMPC_GradU[1,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[1,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[1,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[1,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,3] - (rMPC_StepAlpha * rMPC_GradU[1,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[1,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[1,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[1,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,4] - (rMPC_StepAlpha * rMPC_GradU[1,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[1,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[1,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[1,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,5] - (rMPC_StepAlpha * rMPC_GradU[1,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[1,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[1,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[1,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,6] - (rMPC_StepAlpha * rMPC_GradU[1,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[1,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[1,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[1,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,1] - (rMPC_StepAlpha * rMPC_GradU[2,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[2,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[2,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[2,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,2] - (rMPC_StepAlpha * rMPC_GradU[2,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[2,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[2,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[2,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,3] - (rMPC_StepAlpha * rMPC_GradU[2,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[2,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[2,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[2,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,4] - (rMPC_StepAlpha * rMPC_GradU[2,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[2,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[2,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[2,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,5] - (rMPC_StepAlpha * rMPC_GradU[2,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[2,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[2,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[2,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,6] - (rMPC_StepAlpha * rMPC_GradU[2,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[2,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[2,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[2,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,1] - (rMPC_StepAlpha * rMPC_GradU[3,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[3,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[3,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[3,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,2] - (rMPC_StepAlpha * rMPC_GradU[3,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[3,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[3,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[3,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,3] - (rMPC_StepAlpha * rMPC_GradU[3,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[3,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[3,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[3,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,4] - (rMPC_StepAlpha * rMPC_GradU[3,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[3,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[3,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[3,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,5] - (rMPC_StepAlpha * rMPC_GradU[3,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[3,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[3,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[3,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,6] - (rMPC_StepAlpha * rMPC_GradU[3,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[3,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[3,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[3,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,1] - (rMPC_StepAlpha * rMPC_GradU[4,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[4,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[4,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[4,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,2] - (rMPC_StepAlpha * rMPC_GradU[4,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[4,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[4,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[4,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,3] - (rMPC_StepAlpha * rMPC_GradU[4,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[4,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[4,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[4,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,4] - (rMPC_StepAlpha * rMPC_GradU[4,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[4,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[4,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[4,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,5] - (rMPC_StepAlpha * rMPC_GradU[4,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[4,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[4,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[4,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,6] - (rMPC_StepAlpha * rMPC_GradU[4,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[4,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[4,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[4,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,1] - (rMPC_StepAlpha * rMPC_GradU[5,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[5,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[5,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[5,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,2] - (rMPC_StepAlpha * rMPC_GradU[5,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[5,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[5,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[5,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,3] - (rMPC_StepAlpha * rMPC_GradU[5,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[5,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[5,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[5,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,4] - (rMPC_StepAlpha * rMPC_GradU[5,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[5,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[5,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[5,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,5] - (rMPC_StepAlpha * rMPC_GradU[5,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[5,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[5,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[5,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,6] - (rMPC_StepAlpha * rMPC_GradU[5,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[5,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[5,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[5,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,1] - (rMPC_StepAlpha * rMPC_GradU[6,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[6,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[6,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[6,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,2] - (rMPC_StepAlpha * rMPC_GradU[6,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[6,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[6,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[6,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,3] - (rMPC_StepAlpha * rMPC_GradU[6,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[6,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[6,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[6,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,4] - (rMPC_StepAlpha * rMPC_GradU[6,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[6,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[6,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[6,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,5] - (rMPC_StepAlpha * rMPC_GradU[6,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[6,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[6,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[6,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,6] - (rMPC_StepAlpha * rMPC_GradU[6,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[6,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[6,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[6,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,1] - (rMPC_StepAlpha * rMPC_GradU[7,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[7,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[7,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[7,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,2] - (rMPC_StepAlpha * rMPC_GradU[7,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[7,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[7,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[7,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,3] - (rMPC_StepAlpha * rMPC_GradU[7,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[7,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[7,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[7,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,4] - (rMPC_StepAlpha * rMPC_GradU[7,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[7,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[7,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[7,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,5] - (rMPC_StepAlpha * rMPC_GradU[7,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[7,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[7,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[7,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,6] - (rMPC_StepAlpha * rMPC_GradU[7,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[7,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[7,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[7,6] := rTmpVal; END_IF;

    (* ==================================================================== *)
    (* MPC PGD SWEEP 3 OF 3: FORWARD ROLLOUT, ADJOINT BACKPROP & UPDATE   *)
    (* ==================================================================== *)
    (* 1. Unrolled Forward Dynamics x[k+1] = A*x[k] + B*u[k], k = 0..7 *)
    (* --- Horizon Step k = 0 -> 1 --- *)
    rMPC_X_Pred[1,1] := (rA[1,1] * rMPC_X_Pred[0,1]) + (rA[1,2] * rMPC_X_Pred[0,2]) + (rA[1,3] * rMPC_X_Pred[0,3]) + (rA[1,4] * rMPC_X_Pred[0,4]) + (rA[1,5] * rMPC_X_Pred[0,5]) + (rA[1,6] * rMPC_X_Pred[0,6]) + (rA[1,7] * rMPC_X_Pred[0,7]) + (rA[1,8] * rMPC_X_Pred[0,8]) + (rB[1,1] * rMPC_U_Seq[0,1]) + (rB[1,2] * rMPC_U_Seq[0,2]) + (rB[1,3] * rMPC_U_Seq[0,3]) + (rB[1,4] * rMPC_U_Seq[0,4]) + (rB[1,5] * rMPC_U_Seq[0,5]) + (rB[1,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,2] := (rA[2,1] * rMPC_X_Pred[0,1]) + (rA[2,2] * rMPC_X_Pred[0,2]) + (rA[2,3] * rMPC_X_Pred[0,3]) + (rA[2,4] * rMPC_X_Pred[0,4]) + (rA[2,5] * rMPC_X_Pred[0,5]) + (rA[2,6] * rMPC_X_Pred[0,6]) + (rA[2,7] * rMPC_X_Pred[0,7]) + (rA[2,8] * rMPC_X_Pred[0,8]) + (rB[2,1] * rMPC_U_Seq[0,1]) + (rB[2,2] * rMPC_U_Seq[0,2]) + (rB[2,3] * rMPC_U_Seq[0,3]) + (rB[2,4] * rMPC_U_Seq[0,4]) + (rB[2,5] * rMPC_U_Seq[0,5]) + (rB[2,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,3] := (rA[3,1] * rMPC_X_Pred[0,1]) + (rA[3,2] * rMPC_X_Pred[0,2]) + (rA[3,3] * rMPC_X_Pred[0,3]) + (rA[3,4] * rMPC_X_Pred[0,4]) + (rA[3,5] * rMPC_X_Pred[0,5]) + (rA[3,6] * rMPC_X_Pred[0,6]) + (rA[3,7] * rMPC_X_Pred[0,7]) + (rA[3,8] * rMPC_X_Pred[0,8]) + (rB[3,1] * rMPC_U_Seq[0,1]) + (rB[3,2] * rMPC_U_Seq[0,2]) + (rB[3,3] * rMPC_U_Seq[0,3]) + (rB[3,4] * rMPC_U_Seq[0,4]) + (rB[3,5] * rMPC_U_Seq[0,5]) + (rB[3,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,4] := (rA[4,1] * rMPC_X_Pred[0,1]) + (rA[4,2] * rMPC_X_Pred[0,2]) + (rA[4,3] * rMPC_X_Pred[0,3]) + (rA[4,4] * rMPC_X_Pred[0,4]) + (rA[4,5] * rMPC_X_Pred[0,5]) + (rA[4,6] * rMPC_X_Pred[0,6]) + (rA[4,7] * rMPC_X_Pred[0,7]) + (rA[4,8] * rMPC_X_Pred[0,8]) + (rB[4,1] * rMPC_U_Seq[0,1]) + (rB[4,2] * rMPC_U_Seq[0,2]) + (rB[4,3] * rMPC_U_Seq[0,3]) + (rB[4,4] * rMPC_U_Seq[0,4]) + (rB[4,5] * rMPC_U_Seq[0,5]) + (rB[4,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,5] := (rA[5,1] * rMPC_X_Pred[0,1]) + (rA[5,2] * rMPC_X_Pred[0,2]) + (rA[5,3] * rMPC_X_Pred[0,3]) + (rA[5,4] * rMPC_X_Pred[0,4]) + (rA[5,5] * rMPC_X_Pred[0,5]) + (rA[5,6] * rMPC_X_Pred[0,6]) + (rA[5,7] * rMPC_X_Pred[0,7]) + (rA[5,8] * rMPC_X_Pred[0,8]) + (rB[5,1] * rMPC_U_Seq[0,1]) + (rB[5,2] * rMPC_U_Seq[0,2]) + (rB[5,3] * rMPC_U_Seq[0,3]) + (rB[5,4] * rMPC_U_Seq[0,4]) + (rB[5,5] * rMPC_U_Seq[0,5]) + (rB[5,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,6] := (rA[6,1] * rMPC_X_Pred[0,1]) + (rA[6,2] * rMPC_X_Pred[0,2]) + (rA[6,3] * rMPC_X_Pred[0,3]) + (rA[6,4] * rMPC_X_Pred[0,4]) + (rA[6,5] * rMPC_X_Pred[0,5]) + (rA[6,6] * rMPC_X_Pred[0,6]) + (rA[6,7] * rMPC_X_Pred[0,7]) + (rA[6,8] * rMPC_X_Pred[0,8]) + (rB[6,1] * rMPC_U_Seq[0,1]) + (rB[6,2] * rMPC_U_Seq[0,2]) + (rB[6,3] * rMPC_U_Seq[0,3]) + (rB[6,4] * rMPC_U_Seq[0,4]) + (rB[6,5] * rMPC_U_Seq[0,5]) + (rB[6,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,7] := (rA[7,1] * rMPC_X_Pred[0,1]) + (rA[7,2] * rMPC_X_Pred[0,2]) + (rA[7,3] * rMPC_X_Pred[0,3]) + (rA[7,4] * rMPC_X_Pred[0,4]) + (rA[7,5] * rMPC_X_Pred[0,5]) + (rA[7,6] * rMPC_X_Pred[0,6]) + (rA[7,7] * rMPC_X_Pred[0,7]) + (rA[7,8] * rMPC_X_Pred[0,8]) + (rB[7,1] * rMPC_U_Seq[0,1]) + (rB[7,2] * rMPC_U_Seq[0,2]) + (rB[7,3] * rMPC_U_Seq[0,3]) + (rB[7,4] * rMPC_U_Seq[0,4]) + (rB[7,5] * rMPC_U_Seq[0,5]) + (rB[7,6] * rMPC_U_Seq[0,6]);
    rMPC_X_Pred[1,8] := (rA[8,1] * rMPC_X_Pred[0,1]) + (rA[8,2] * rMPC_X_Pred[0,2]) + (rA[8,3] * rMPC_X_Pred[0,3]) + (rA[8,4] * rMPC_X_Pred[0,4]) + (rA[8,5] * rMPC_X_Pred[0,5]) + (rA[8,6] * rMPC_X_Pred[0,6]) + (rA[8,7] * rMPC_X_Pred[0,7]) + (rA[8,8] * rMPC_X_Pred[0,8]) + (rB[8,1] * rMPC_U_Seq[0,1]) + (rB[8,2] * rMPC_U_Seq[0,2]) + (rB[8,3] * rMPC_U_Seq[0,3]) + (rB[8,4] * rMPC_U_Seq[0,4]) + (rB[8,5] * rMPC_U_Seq[0,5]) + (rB[8,6] * rMPC_U_Seq[0,6]);
    rMPC_StageCost[0] := (rMPC_Q[1] * (rMPC_X_Pred[0,1] - rX_Ref[1]) * (rMPC_X_Pred[0,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[0,2] - rX_Ref[2]) * (rMPC_X_Pred[0,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[0,3] - rX_Ref[3]) * (rMPC_X_Pred[0,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[0,4] - rX_Ref[4]) * (rMPC_X_Pred[0,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[0,5] - rX_Ref[5]) * (rMPC_X_Pred[0,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[0,6] - rX_Ref[6]) * (rMPC_X_Pred[0,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[0,7] - rX_Ref[7]) * (rMPC_X_Pred[0,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[0,8] - rX_Ref[8]) * (rMPC_X_Pred[0,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[0,1] - rU_Ref[1]) * (rMPC_U_Seq[0,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[0,2] - rU_Ref[2]) * (rMPC_U_Seq[0,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[0,3] - rU_Ref[3]) * (rMPC_U_Seq[0,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[0,4] - rU_Ref[4]) * (rMPC_U_Seq[0,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[0,5] - rU_Ref[5]) * (rMPC_U_Seq[0,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[0,6] - rU_Ref[6]) * (rMPC_U_Seq[0,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[0,1] - rU_Applied[1]) * (rMPC_U_Seq[0,1] - rU_Applied[1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[0,2] - rU_Applied[2]) * (rMPC_U_Seq[0,2] - rU_Applied[2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[0,3] - rU_Applied[3]) * (rMPC_U_Seq[0,3] - rU_Applied[3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[0,4] - rU_Applied[4]) * (rMPC_U_Seq[0,4] - rU_Applied[4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[0,5] - rU_Applied[5]) * (rMPC_U_Seq[0,5] - rU_Applied[5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[0,6] - rU_Applied[6]) * (rMPC_U_Seq[0,6] - rU_Applied[6]));
    (* --- Horizon Step k = 1 -> 2 --- *)
    rMPC_X_Pred[2,1] := (rA[1,1] * rMPC_X_Pred[1,1]) + (rA[1,2] * rMPC_X_Pred[1,2]) + (rA[1,3] * rMPC_X_Pred[1,3]) + (rA[1,4] * rMPC_X_Pred[1,4]) + (rA[1,5] * rMPC_X_Pred[1,5]) + (rA[1,6] * rMPC_X_Pred[1,6]) + (rA[1,7] * rMPC_X_Pred[1,7]) + (rA[1,8] * rMPC_X_Pred[1,8]) + (rB[1,1] * rMPC_U_Seq[1,1]) + (rB[1,2] * rMPC_U_Seq[1,2]) + (rB[1,3] * rMPC_U_Seq[1,3]) + (rB[1,4] * rMPC_U_Seq[1,4]) + (rB[1,5] * rMPC_U_Seq[1,5]) + (rB[1,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,2] := (rA[2,1] * rMPC_X_Pred[1,1]) + (rA[2,2] * rMPC_X_Pred[1,2]) + (rA[2,3] * rMPC_X_Pred[1,3]) + (rA[2,4] * rMPC_X_Pred[1,4]) + (rA[2,5] * rMPC_X_Pred[1,5]) + (rA[2,6] * rMPC_X_Pred[1,6]) + (rA[2,7] * rMPC_X_Pred[1,7]) + (rA[2,8] * rMPC_X_Pred[1,8]) + (rB[2,1] * rMPC_U_Seq[1,1]) + (rB[2,2] * rMPC_U_Seq[1,2]) + (rB[2,3] * rMPC_U_Seq[1,3]) + (rB[2,4] * rMPC_U_Seq[1,4]) + (rB[2,5] * rMPC_U_Seq[1,5]) + (rB[2,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,3] := (rA[3,1] * rMPC_X_Pred[1,1]) + (rA[3,2] * rMPC_X_Pred[1,2]) + (rA[3,3] * rMPC_X_Pred[1,3]) + (rA[3,4] * rMPC_X_Pred[1,4]) + (rA[3,5] * rMPC_X_Pred[1,5]) + (rA[3,6] * rMPC_X_Pred[1,6]) + (rA[3,7] * rMPC_X_Pred[1,7]) + (rA[3,8] * rMPC_X_Pred[1,8]) + (rB[3,1] * rMPC_U_Seq[1,1]) + (rB[3,2] * rMPC_U_Seq[1,2]) + (rB[3,3] * rMPC_U_Seq[1,3]) + (rB[3,4] * rMPC_U_Seq[1,4]) + (rB[3,5] * rMPC_U_Seq[1,5]) + (rB[3,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,4] := (rA[4,1] * rMPC_X_Pred[1,1]) + (rA[4,2] * rMPC_X_Pred[1,2]) + (rA[4,3] * rMPC_X_Pred[1,3]) + (rA[4,4] * rMPC_X_Pred[1,4]) + (rA[4,5] * rMPC_X_Pred[1,5]) + (rA[4,6] * rMPC_X_Pred[1,6]) + (rA[4,7] * rMPC_X_Pred[1,7]) + (rA[4,8] * rMPC_X_Pred[1,8]) + (rB[4,1] * rMPC_U_Seq[1,1]) + (rB[4,2] * rMPC_U_Seq[1,2]) + (rB[4,3] * rMPC_U_Seq[1,3]) + (rB[4,4] * rMPC_U_Seq[1,4]) + (rB[4,5] * rMPC_U_Seq[1,5]) + (rB[4,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,5] := (rA[5,1] * rMPC_X_Pred[1,1]) + (rA[5,2] * rMPC_X_Pred[1,2]) + (rA[5,3] * rMPC_X_Pred[1,3]) + (rA[5,4] * rMPC_X_Pred[1,4]) + (rA[5,5] * rMPC_X_Pred[1,5]) + (rA[5,6] * rMPC_X_Pred[1,6]) + (rA[5,7] * rMPC_X_Pred[1,7]) + (rA[5,8] * rMPC_X_Pred[1,8]) + (rB[5,1] * rMPC_U_Seq[1,1]) + (rB[5,2] * rMPC_U_Seq[1,2]) + (rB[5,3] * rMPC_U_Seq[1,3]) + (rB[5,4] * rMPC_U_Seq[1,4]) + (rB[5,5] * rMPC_U_Seq[1,5]) + (rB[5,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,6] := (rA[6,1] * rMPC_X_Pred[1,1]) + (rA[6,2] * rMPC_X_Pred[1,2]) + (rA[6,3] * rMPC_X_Pred[1,3]) + (rA[6,4] * rMPC_X_Pred[1,4]) + (rA[6,5] * rMPC_X_Pred[1,5]) + (rA[6,6] * rMPC_X_Pred[1,6]) + (rA[6,7] * rMPC_X_Pred[1,7]) + (rA[6,8] * rMPC_X_Pred[1,8]) + (rB[6,1] * rMPC_U_Seq[1,1]) + (rB[6,2] * rMPC_U_Seq[1,2]) + (rB[6,3] * rMPC_U_Seq[1,3]) + (rB[6,4] * rMPC_U_Seq[1,4]) + (rB[6,5] * rMPC_U_Seq[1,5]) + (rB[6,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,7] := (rA[7,1] * rMPC_X_Pred[1,1]) + (rA[7,2] * rMPC_X_Pred[1,2]) + (rA[7,3] * rMPC_X_Pred[1,3]) + (rA[7,4] * rMPC_X_Pred[1,4]) + (rA[7,5] * rMPC_X_Pred[1,5]) + (rA[7,6] * rMPC_X_Pred[1,6]) + (rA[7,7] * rMPC_X_Pred[1,7]) + (rA[7,8] * rMPC_X_Pred[1,8]) + (rB[7,1] * rMPC_U_Seq[1,1]) + (rB[7,2] * rMPC_U_Seq[1,2]) + (rB[7,3] * rMPC_U_Seq[1,3]) + (rB[7,4] * rMPC_U_Seq[1,4]) + (rB[7,5] * rMPC_U_Seq[1,5]) + (rB[7,6] * rMPC_U_Seq[1,6]);
    rMPC_X_Pred[2,8] := (rA[8,1] * rMPC_X_Pred[1,1]) + (rA[8,2] * rMPC_X_Pred[1,2]) + (rA[8,3] * rMPC_X_Pred[1,3]) + (rA[8,4] * rMPC_X_Pred[1,4]) + (rA[8,5] * rMPC_X_Pred[1,5]) + (rA[8,6] * rMPC_X_Pred[1,6]) + (rA[8,7] * rMPC_X_Pred[1,7]) + (rA[8,8] * rMPC_X_Pred[1,8]) + (rB[8,1] * rMPC_U_Seq[1,1]) + (rB[8,2] * rMPC_U_Seq[1,2]) + (rB[8,3] * rMPC_U_Seq[1,3]) + (rB[8,4] * rMPC_U_Seq[1,4]) + (rB[8,5] * rMPC_U_Seq[1,5]) + (rB[8,6] * rMPC_U_Seq[1,6]);
    rMPC_StageCost[1] := (rMPC_Q[1] * (rMPC_X_Pred[1,1] - rX_Ref[1]) * (rMPC_X_Pred[1,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[1,2] - rX_Ref[2]) * (rMPC_X_Pred[1,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[1,3] - rX_Ref[3]) * (rMPC_X_Pred[1,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[1,4] - rX_Ref[4]) * (rMPC_X_Pred[1,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[1,5] - rX_Ref[5]) * (rMPC_X_Pred[1,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[1,6] - rX_Ref[6]) * (rMPC_X_Pred[1,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[1,7] - rX_Ref[7]) * (rMPC_X_Pred[1,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[1,8] - rX_Ref[8]) * (rMPC_X_Pred[1,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[1,1] - rU_Ref[1]) * (rMPC_U_Seq[1,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[1,2] - rU_Ref[2]) * (rMPC_U_Seq[1,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[1,3] - rU_Ref[3]) * (rMPC_U_Seq[1,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[1,4] - rU_Ref[4]) * (rMPC_U_Seq[1,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[1,5] - rU_Ref[5]) * (rMPC_U_Seq[1,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[1,6] - rU_Ref[6]) * (rMPC_U_Seq[1,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[1,1] - rMPC_U_Seq[0,1]) * (rMPC_U_Seq[1,1] - rMPC_U_Seq[0,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[1,2] - rMPC_U_Seq[0,2]) * (rMPC_U_Seq[1,2] - rMPC_U_Seq[0,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[1,3] - rMPC_U_Seq[0,3]) * (rMPC_U_Seq[1,3] - rMPC_U_Seq[0,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[1,4] - rMPC_U_Seq[0,4]) * (rMPC_U_Seq[1,4] - rMPC_U_Seq[0,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[1,5] - rMPC_U_Seq[0,5]) * (rMPC_U_Seq[1,5] - rMPC_U_Seq[0,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[1,6] - rMPC_U_Seq[0,6]) * (rMPC_U_Seq[1,6] - rMPC_U_Seq[0,6]));
    (* --- Horizon Step k = 2 -> 3 --- *)
    rMPC_X_Pred[3,1] := (rA[1,1] * rMPC_X_Pred[2,1]) + (rA[1,2] * rMPC_X_Pred[2,2]) + (rA[1,3] * rMPC_X_Pred[2,3]) + (rA[1,4] * rMPC_X_Pred[2,4]) + (rA[1,5] * rMPC_X_Pred[2,5]) + (rA[1,6] * rMPC_X_Pred[2,6]) + (rA[1,7] * rMPC_X_Pred[2,7]) + (rA[1,8] * rMPC_X_Pred[2,8]) + (rB[1,1] * rMPC_U_Seq[2,1]) + (rB[1,2] * rMPC_U_Seq[2,2]) + (rB[1,3] * rMPC_U_Seq[2,3]) + (rB[1,4] * rMPC_U_Seq[2,4]) + (rB[1,5] * rMPC_U_Seq[2,5]) + (rB[1,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,2] := (rA[2,1] * rMPC_X_Pred[2,1]) + (rA[2,2] * rMPC_X_Pred[2,2]) + (rA[2,3] * rMPC_X_Pred[2,3]) + (rA[2,4] * rMPC_X_Pred[2,4]) + (rA[2,5] * rMPC_X_Pred[2,5]) + (rA[2,6] * rMPC_X_Pred[2,6]) + (rA[2,7] * rMPC_X_Pred[2,7]) + (rA[2,8] * rMPC_X_Pred[2,8]) + (rB[2,1] * rMPC_U_Seq[2,1]) + (rB[2,2] * rMPC_U_Seq[2,2]) + (rB[2,3] * rMPC_U_Seq[2,3]) + (rB[2,4] * rMPC_U_Seq[2,4]) + (rB[2,5] * rMPC_U_Seq[2,5]) + (rB[2,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,3] := (rA[3,1] * rMPC_X_Pred[2,1]) + (rA[3,2] * rMPC_X_Pred[2,2]) + (rA[3,3] * rMPC_X_Pred[2,3]) + (rA[3,4] * rMPC_X_Pred[2,4]) + (rA[3,5] * rMPC_X_Pred[2,5]) + (rA[3,6] * rMPC_X_Pred[2,6]) + (rA[3,7] * rMPC_X_Pred[2,7]) + (rA[3,8] * rMPC_X_Pred[2,8]) + (rB[3,1] * rMPC_U_Seq[2,1]) + (rB[3,2] * rMPC_U_Seq[2,2]) + (rB[3,3] * rMPC_U_Seq[2,3]) + (rB[3,4] * rMPC_U_Seq[2,4]) + (rB[3,5] * rMPC_U_Seq[2,5]) + (rB[3,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,4] := (rA[4,1] * rMPC_X_Pred[2,1]) + (rA[4,2] * rMPC_X_Pred[2,2]) + (rA[4,3] * rMPC_X_Pred[2,3]) + (rA[4,4] * rMPC_X_Pred[2,4]) + (rA[4,5] * rMPC_X_Pred[2,5]) + (rA[4,6] * rMPC_X_Pred[2,6]) + (rA[4,7] * rMPC_X_Pred[2,7]) + (rA[4,8] * rMPC_X_Pred[2,8]) + (rB[4,1] * rMPC_U_Seq[2,1]) + (rB[4,2] * rMPC_U_Seq[2,2]) + (rB[4,3] * rMPC_U_Seq[2,3]) + (rB[4,4] * rMPC_U_Seq[2,4]) + (rB[4,5] * rMPC_U_Seq[2,5]) + (rB[4,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,5] := (rA[5,1] * rMPC_X_Pred[2,1]) + (rA[5,2] * rMPC_X_Pred[2,2]) + (rA[5,3] * rMPC_X_Pred[2,3]) + (rA[5,4] * rMPC_X_Pred[2,4]) + (rA[5,5] * rMPC_X_Pred[2,5]) + (rA[5,6] * rMPC_X_Pred[2,6]) + (rA[5,7] * rMPC_X_Pred[2,7]) + (rA[5,8] * rMPC_X_Pred[2,8]) + (rB[5,1] * rMPC_U_Seq[2,1]) + (rB[5,2] * rMPC_U_Seq[2,2]) + (rB[5,3] * rMPC_U_Seq[2,3]) + (rB[5,4] * rMPC_U_Seq[2,4]) + (rB[5,5] * rMPC_U_Seq[2,5]) + (rB[5,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,6] := (rA[6,1] * rMPC_X_Pred[2,1]) + (rA[6,2] * rMPC_X_Pred[2,2]) + (rA[6,3] * rMPC_X_Pred[2,3]) + (rA[6,4] * rMPC_X_Pred[2,4]) + (rA[6,5] * rMPC_X_Pred[2,5]) + (rA[6,6] * rMPC_X_Pred[2,6]) + (rA[6,7] * rMPC_X_Pred[2,7]) + (rA[6,8] * rMPC_X_Pred[2,8]) + (rB[6,1] * rMPC_U_Seq[2,1]) + (rB[6,2] * rMPC_U_Seq[2,2]) + (rB[6,3] * rMPC_U_Seq[2,3]) + (rB[6,4] * rMPC_U_Seq[2,4]) + (rB[6,5] * rMPC_U_Seq[2,5]) + (rB[6,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,7] := (rA[7,1] * rMPC_X_Pred[2,1]) + (rA[7,2] * rMPC_X_Pred[2,2]) + (rA[7,3] * rMPC_X_Pred[2,3]) + (rA[7,4] * rMPC_X_Pred[2,4]) + (rA[7,5] * rMPC_X_Pred[2,5]) + (rA[7,6] * rMPC_X_Pred[2,6]) + (rA[7,7] * rMPC_X_Pred[2,7]) + (rA[7,8] * rMPC_X_Pred[2,8]) + (rB[7,1] * rMPC_U_Seq[2,1]) + (rB[7,2] * rMPC_U_Seq[2,2]) + (rB[7,3] * rMPC_U_Seq[2,3]) + (rB[7,4] * rMPC_U_Seq[2,4]) + (rB[7,5] * rMPC_U_Seq[2,5]) + (rB[7,6] * rMPC_U_Seq[2,6]);
    rMPC_X_Pred[3,8] := (rA[8,1] * rMPC_X_Pred[2,1]) + (rA[8,2] * rMPC_X_Pred[2,2]) + (rA[8,3] * rMPC_X_Pred[2,3]) + (rA[8,4] * rMPC_X_Pred[2,4]) + (rA[8,5] * rMPC_X_Pred[2,5]) + (rA[8,6] * rMPC_X_Pred[2,6]) + (rA[8,7] * rMPC_X_Pred[2,7]) + (rA[8,8] * rMPC_X_Pred[2,8]) + (rB[8,1] * rMPC_U_Seq[2,1]) + (rB[8,2] * rMPC_U_Seq[2,2]) + (rB[8,3] * rMPC_U_Seq[2,3]) + (rB[8,4] * rMPC_U_Seq[2,4]) + (rB[8,5] * rMPC_U_Seq[2,5]) + (rB[8,6] * rMPC_U_Seq[2,6]);
    rMPC_StageCost[2] := (rMPC_Q[1] * (rMPC_X_Pred[2,1] - rX_Ref[1]) * (rMPC_X_Pred[2,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[2,2] - rX_Ref[2]) * (rMPC_X_Pred[2,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[2,3] - rX_Ref[3]) * (rMPC_X_Pred[2,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[2,4] - rX_Ref[4]) * (rMPC_X_Pred[2,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[2,5] - rX_Ref[5]) * (rMPC_X_Pred[2,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[2,6] - rX_Ref[6]) * (rMPC_X_Pred[2,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[2,7] - rX_Ref[7]) * (rMPC_X_Pred[2,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[2,8] - rX_Ref[8]) * (rMPC_X_Pred[2,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[2,1] - rU_Ref[1]) * (rMPC_U_Seq[2,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[2,2] - rU_Ref[2]) * (rMPC_U_Seq[2,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[2,3] - rU_Ref[3]) * (rMPC_U_Seq[2,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[2,4] - rU_Ref[4]) * (rMPC_U_Seq[2,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[2,5] - rU_Ref[5]) * (rMPC_U_Seq[2,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[2,6] - rU_Ref[6]) * (rMPC_U_Seq[2,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[2,1] - rMPC_U_Seq[1,1]) * (rMPC_U_Seq[2,1] - rMPC_U_Seq[1,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[2,2] - rMPC_U_Seq[1,2]) * (rMPC_U_Seq[2,2] - rMPC_U_Seq[1,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[2,3] - rMPC_U_Seq[1,3]) * (rMPC_U_Seq[2,3] - rMPC_U_Seq[1,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[2,4] - rMPC_U_Seq[1,4]) * (rMPC_U_Seq[2,4] - rMPC_U_Seq[1,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[2,5] - rMPC_U_Seq[1,5]) * (rMPC_U_Seq[2,5] - rMPC_U_Seq[1,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[2,6] - rMPC_U_Seq[1,6]) * (rMPC_U_Seq[2,6] - rMPC_U_Seq[1,6]));
    (* --- Horizon Step k = 3 -> 4 --- *)
    rMPC_X_Pred[4,1] := (rA[1,1] * rMPC_X_Pred[3,1]) + (rA[1,2] * rMPC_X_Pred[3,2]) + (rA[1,3] * rMPC_X_Pred[3,3]) + (rA[1,4] * rMPC_X_Pred[3,4]) + (rA[1,5] * rMPC_X_Pred[3,5]) + (rA[1,6] * rMPC_X_Pred[3,6]) + (rA[1,7] * rMPC_X_Pred[3,7]) + (rA[1,8] * rMPC_X_Pred[3,8]) + (rB[1,1] * rMPC_U_Seq[3,1]) + (rB[1,2] * rMPC_U_Seq[3,2]) + (rB[1,3] * rMPC_U_Seq[3,3]) + (rB[1,4] * rMPC_U_Seq[3,4]) + (rB[1,5] * rMPC_U_Seq[3,5]) + (rB[1,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,2] := (rA[2,1] * rMPC_X_Pred[3,1]) + (rA[2,2] * rMPC_X_Pred[3,2]) + (rA[2,3] * rMPC_X_Pred[3,3]) + (rA[2,4] * rMPC_X_Pred[3,4]) + (rA[2,5] * rMPC_X_Pred[3,5]) + (rA[2,6] * rMPC_X_Pred[3,6]) + (rA[2,7] * rMPC_X_Pred[3,7]) + (rA[2,8] * rMPC_X_Pred[3,8]) + (rB[2,1] * rMPC_U_Seq[3,1]) + (rB[2,2] * rMPC_U_Seq[3,2]) + (rB[2,3] * rMPC_U_Seq[3,3]) + (rB[2,4] * rMPC_U_Seq[3,4]) + (rB[2,5] * rMPC_U_Seq[3,5]) + (rB[2,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,3] := (rA[3,1] * rMPC_X_Pred[3,1]) + (rA[3,2] * rMPC_X_Pred[3,2]) + (rA[3,3] * rMPC_X_Pred[3,3]) + (rA[3,4] * rMPC_X_Pred[3,4]) + (rA[3,5] * rMPC_X_Pred[3,5]) + (rA[3,6] * rMPC_X_Pred[3,6]) + (rA[3,7] * rMPC_X_Pred[3,7]) + (rA[3,8] * rMPC_X_Pred[3,8]) + (rB[3,1] * rMPC_U_Seq[3,1]) + (rB[3,2] * rMPC_U_Seq[3,2]) + (rB[3,3] * rMPC_U_Seq[3,3]) + (rB[3,4] * rMPC_U_Seq[3,4]) + (rB[3,5] * rMPC_U_Seq[3,5]) + (rB[3,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,4] := (rA[4,1] * rMPC_X_Pred[3,1]) + (rA[4,2] * rMPC_X_Pred[3,2]) + (rA[4,3] * rMPC_X_Pred[3,3]) + (rA[4,4] * rMPC_X_Pred[3,4]) + (rA[4,5] * rMPC_X_Pred[3,5]) + (rA[4,6] * rMPC_X_Pred[3,6]) + (rA[4,7] * rMPC_X_Pred[3,7]) + (rA[4,8] * rMPC_X_Pred[3,8]) + (rB[4,1] * rMPC_U_Seq[3,1]) + (rB[4,2] * rMPC_U_Seq[3,2]) + (rB[4,3] * rMPC_U_Seq[3,3]) + (rB[4,4] * rMPC_U_Seq[3,4]) + (rB[4,5] * rMPC_U_Seq[3,5]) + (rB[4,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,5] := (rA[5,1] * rMPC_X_Pred[3,1]) + (rA[5,2] * rMPC_X_Pred[3,2]) + (rA[5,3] * rMPC_X_Pred[3,3]) + (rA[5,4] * rMPC_X_Pred[3,4]) + (rA[5,5] * rMPC_X_Pred[3,5]) + (rA[5,6] * rMPC_X_Pred[3,6]) + (rA[5,7] * rMPC_X_Pred[3,7]) + (rA[5,8] * rMPC_X_Pred[3,8]) + (rB[5,1] * rMPC_U_Seq[3,1]) + (rB[5,2] * rMPC_U_Seq[3,2]) + (rB[5,3] * rMPC_U_Seq[3,3]) + (rB[5,4] * rMPC_U_Seq[3,4]) + (rB[5,5] * rMPC_U_Seq[3,5]) + (rB[5,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,6] := (rA[6,1] * rMPC_X_Pred[3,1]) + (rA[6,2] * rMPC_X_Pred[3,2]) + (rA[6,3] * rMPC_X_Pred[3,3]) + (rA[6,4] * rMPC_X_Pred[3,4]) + (rA[6,5] * rMPC_X_Pred[3,5]) + (rA[6,6] * rMPC_X_Pred[3,6]) + (rA[6,7] * rMPC_X_Pred[3,7]) + (rA[6,8] * rMPC_X_Pred[3,8]) + (rB[6,1] * rMPC_U_Seq[3,1]) + (rB[6,2] * rMPC_U_Seq[3,2]) + (rB[6,3] * rMPC_U_Seq[3,3]) + (rB[6,4] * rMPC_U_Seq[3,4]) + (rB[6,5] * rMPC_U_Seq[3,5]) + (rB[6,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,7] := (rA[7,1] * rMPC_X_Pred[3,1]) + (rA[7,2] * rMPC_X_Pred[3,2]) + (rA[7,3] * rMPC_X_Pred[3,3]) + (rA[7,4] * rMPC_X_Pred[3,4]) + (rA[7,5] * rMPC_X_Pred[3,5]) + (rA[7,6] * rMPC_X_Pred[3,6]) + (rA[7,7] * rMPC_X_Pred[3,7]) + (rA[7,8] * rMPC_X_Pred[3,8]) + (rB[7,1] * rMPC_U_Seq[3,1]) + (rB[7,2] * rMPC_U_Seq[3,2]) + (rB[7,3] * rMPC_U_Seq[3,3]) + (rB[7,4] * rMPC_U_Seq[3,4]) + (rB[7,5] * rMPC_U_Seq[3,5]) + (rB[7,6] * rMPC_U_Seq[3,6]);
    rMPC_X_Pred[4,8] := (rA[8,1] * rMPC_X_Pred[3,1]) + (rA[8,2] * rMPC_X_Pred[3,2]) + (rA[8,3] * rMPC_X_Pred[3,3]) + (rA[8,4] * rMPC_X_Pred[3,4]) + (rA[8,5] * rMPC_X_Pred[3,5]) + (rA[8,6] * rMPC_X_Pred[3,6]) + (rA[8,7] * rMPC_X_Pred[3,7]) + (rA[8,8] * rMPC_X_Pred[3,8]) + (rB[8,1] * rMPC_U_Seq[3,1]) + (rB[8,2] * rMPC_U_Seq[3,2]) + (rB[8,3] * rMPC_U_Seq[3,3]) + (rB[8,4] * rMPC_U_Seq[3,4]) + (rB[8,5] * rMPC_U_Seq[3,5]) + (rB[8,6] * rMPC_U_Seq[3,6]);
    rMPC_StageCost[3] := (rMPC_Q[1] * (rMPC_X_Pred[3,1] - rX_Ref[1]) * (rMPC_X_Pred[3,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[3,2] - rX_Ref[2]) * (rMPC_X_Pred[3,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[3,3] - rX_Ref[3]) * (rMPC_X_Pred[3,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[3,4] - rX_Ref[4]) * (rMPC_X_Pred[3,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[3,5] - rX_Ref[5]) * (rMPC_X_Pred[3,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[3,6] - rX_Ref[6]) * (rMPC_X_Pred[3,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[3,7] - rX_Ref[7]) * (rMPC_X_Pred[3,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[3,8] - rX_Ref[8]) * (rMPC_X_Pred[3,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[3,1] - rU_Ref[1]) * (rMPC_U_Seq[3,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[3,2] - rU_Ref[2]) * (rMPC_U_Seq[3,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[3,3] - rU_Ref[3]) * (rMPC_U_Seq[3,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[3,4] - rU_Ref[4]) * (rMPC_U_Seq[3,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[3,5] - rU_Ref[5]) * (rMPC_U_Seq[3,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[3,6] - rU_Ref[6]) * (rMPC_U_Seq[3,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[3,1] - rMPC_U_Seq[2,1]) * (rMPC_U_Seq[3,1] - rMPC_U_Seq[2,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[3,2] - rMPC_U_Seq[2,2]) * (rMPC_U_Seq[3,2] - rMPC_U_Seq[2,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[3,3] - rMPC_U_Seq[2,3]) * (rMPC_U_Seq[3,3] - rMPC_U_Seq[2,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[3,4] - rMPC_U_Seq[2,4]) * (rMPC_U_Seq[3,4] - rMPC_U_Seq[2,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[3,5] - rMPC_U_Seq[2,5]) * (rMPC_U_Seq[3,5] - rMPC_U_Seq[2,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[3,6] - rMPC_U_Seq[2,6]) * (rMPC_U_Seq[3,6] - rMPC_U_Seq[2,6]));
    (* --- Horizon Step k = 4 -> 5 --- *)
    rMPC_X_Pred[5,1] := (rA[1,1] * rMPC_X_Pred[4,1]) + (rA[1,2] * rMPC_X_Pred[4,2]) + (rA[1,3] * rMPC_X_Pred[4,3]) + (rA[1,4] * rMPC_X_Pred[4,4]) + (rA[1,5] * rMPC_X_Pred[4,5]) + (rA[1,6] * rMPC_X_Pred[4,6]) + (rA[1,7] * rMPC_X_Pred[4,7]) + (rA[1,8] * rMPC_X_Pred[4,8]) + (rB[1,1] * rMPC_U_Seq[4,1]) + (rB[1,2] * rMPC_U_Seq[4,2]) + (rB[1,3] * rMPC_U_Seq[4,3]) + (rB[1,4] * rMPC_U_Seq[4,4]) + (rB[1,5] * rMPC_U_Seq[4,5]) + (rB[1,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,2] := (rA[2,1] * rMPC_X_Pred[4,1]) + (rA[2,2] * rMPC_X_Pred[4,2]) + (rA[2,3] * rMPC_X_Pred[4,3]) + (rA[2,4] * rMPC_X_Pred[4,4]) + (rA[2,5] * rMPC_X_Pred[4,5]) + (rA[2,6] * rMPC_X_Pred[4,6]) + (rA[2,7] * rMPC_X_Pred[4,7]) + (rA[2,8] * rMPC_X_Pred[4,8]) + (rB[2,1] * rMPC_U_Seq[4,1]) + (rB[2,2] * rMPC_U_Seq[4,2]) + (rB[2,3] * rMPC_U_Seq[4,3]) + (rB[2,4] * rMPC_U_Seq[4,4]) + (rB[2,5] * rMPC_U_Seq[4,5]) + (rB[2,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,3] := (rA[3,1] * rMPC_X_Pred[4,1]) + (rA[3,2] * rMPC_X_Pred[4,2]) + (rA[3,3] * rMPC_X_Pred[4,3]) + (rA[3,4] * rMPC_X_Pred[4,4]) + (rA[3,5] * rMPC_X_Pred[4,5]) + (rA[3,6] * rMPC_X_Pred[4,6]) + (rA[3,7] * rMPC_X_Pred[4,7]) + (rA[3,8] * rMPC_X_Pred[4,8]) + (rB[3,1] * rMPC_U_Seq[4,1]) + (rB[3,2] * rMPC_U_Seq[4,2]) + (rB[3,3] * rMPC_U_Seq[4,3]) + (rB[3,4] * rMPC_U_Seq[4,4]) + (rB[3,5] * rMPC_U_Seq[4,5]) + (rB[3,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,4] := (rA[4,1] * rMPC_X_Pred[4,1]) + (rA[4,2] * rMPC_X_Pred[4,2]) + (rA[4,3] * rMPC_X_Pred[4,3]) + (rA[4,4] * rMPC_X_Pred[4,4]) + (rA[4,5] * rMPC_X_Pred[4,5]) + (rA[4,6] * rMPC_X_Pred[4,6]) + (rA[4,7] * rMPC_X_Pred[4,7]) + (rA[4,8] * rMPC_X_Pred[4,8]) + (rB[4,1] * rMPC_U_Seq[4,1]) + (rB[4,2] * rMPC_U_Seq[4,2]) + (rB[4,3] * rMPC_U_Seq[4,3]) + (rB[4,4] * rMPC_U_Seq[4,4]) + (rB[4,5] * rMPC_U_Seq[4,5]) + (rB[4,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,5] := (rA[5,1] * rMPC_X_Pred[4,1]) + (rA[5,2] * rMPC_X_Pred[4,2]) + (rA[5,3] * rMPC_X_Pred[4,3]) + (rA[5,4] * rMPC_X_Pred[4,4]) + (rA[5,5] * rMPC_X_Pred[4,5]) + (rA[5,6] * rMPC_X_Pred[4,6]) + (rA[5,7] * rMPC_X_Pred[4,7]) + (rA[5,8] * rMPC_X_Pred[4,8]) + (rB[5,1] * rMPC_U_Seq[4,1]) + (rB[5,2] * rMPC_U_Seq[4,2]) + (rB[5,3] * rMPC_U_Seq[4,3]) + (rB[5,4] * rMPC_U_Seq[4,4]) + (rB[5,5] * rMPC_U_Seq[4,5]) + (rB[5,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,6] := (rA[6,1] * rMPC_X_Pred[4,1]) + (rA[6,2] * rMPC_X_Pred[4,2]) + (rA[6,3] * rMPC_X_Pred[4,3]) + (rA[6,4] * rMPC_X_Pred[4,4]) + (rA[6,5] * rMPC_X_Pred[4,5]) + (rA[6,6] * rMPC_X_Pred[4,6]) + (rA[6,7] * rMPC_X_Pred[4,7]) + (rA[6,8] * rMPC_X_Pred[4,8]) + (rB[6,1] * rMPC_U_Seq[4,1]) + (rB[6,2] * rMPC_U_Seq[4,2]) + (rB[6,3] * rMPC_U_Seq[4,3]) + (rB[6,4] * rMPC_U_Seq[4,4]) + (rB[6,5] * rMPC_U_Seq[4,5]) + (rB[6,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,7] := (rA[7,1] * rMPC_X_Pred[4,1]) + (rA[7,2] * rMPC_X_Pred[4,2]) + (rA[7,3] * rMPC_X_Pred[4,3]) + (rA[7,4] * rMPC_X_Pred[4,4]) + (rA[7,5] * rMPC_X_Pred[4,5]) + (rA[7,6] * rMPC_X_Pred[4,6]) + (rA[7,7] * rMPC_X_Pred[4,7]) + (rA[7,8] * rMPC_X_Pred[4,8]) + (rB[7,1] * rMPC_U_Seq[4,1]) + (rB[7,2] * rMPC_U_Seq[4,2]) + (rB[7,3] * rMPC_U_Seq[4,3]) + (rB[7,4] * rMPC_U_Seq[4,4]) + (rB[7,5] * rMPC_U_Seq[4,5]) + (rB[7,6] * rMPC_U_Seq[4,6]);
    rMPC_X_Pred[5,8] := (rA[8,1] * rMPC_X_Pred[4,1]) + (rA[8,2] * rMPC_X_Pred[4,2]) + (rA[8,3] * rMPC_X_Pred[4,3]) + (rA[8,4] * rMPC_X_Pred[4,4]) + (rA[8,5] * rMPC_X_Pred[4,5]) + (rA[8,6] * rMPC_X_Pred[4,6]) + (rA[8,7] * rMPC_X_Pred[4,7]) + (rA[8,8] * rMPC_X_Pred[4,8]) + (rB[8,1] * rMPC_U_Seq[4,1]) + (rB[8,2] * rMPC_U_Seq[4,2]) + (rB[8,3] * rMPC_U_Seq[4,3]) + (rB[8,4] * rMPC_U_Seq[4,4]) + (rB[8,5] * rMPC_U_Seq[4,5]) + (rB[8,6] * rMPC_U_Seq[4,6]);
    rMPC_StageCost[4] := (rMPC_Q[1] * (rMPC_X_Pred[4,1] - rX_Ref[1]) * (rMPC_X_Pred[4,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[4,2] - rX_Ref[2]) * (rMPC_X_Pred[4,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[4,3] - rX_Ref[3]) * (rMPC_X_Pred[4,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[4,4] - rX_Ref[4]) * (rMPC_X_Pred[4,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[4,5] - rX_Ref[5]) * (rMPC_X_Pred[4,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[4,6] - rX_Ref[6]) * (rMPC_X_Pred[4,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[4,7] - rX_Ref[7]) * (rMPC_X_Pred[4,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[4,8] - rX_Ref[8]) * (rMPC_X_Pred[4,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[4,1] - rU_Ref[1]) * (rMPC_U_Seq[4,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[4,2] - rU_Ref[2]) * (rMPC_U_Seq[4,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[4,3] - rU_Ref[3]) * (rMPC_U_Seq[4,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[4,4] - rU_Ref[4]) * (rMPC_U_Seq[4,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[4,5] - rU_Ref[5]) * (rMPC_U_Seq[4,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[4,6] - rU_Ref[6]) * (rMPC_U_Seq[4,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[4,1] - rMPC_U_Seq[3,1]) * (rMPC_U_Seq[4,1] - rMPC_U_Seq[3,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[4,2] - rMPC_U_Seq[3,2]) * (rMPC_U_Seq[4,2] - rMPC_U_Seq[3,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[4,3] - rMPC_U_Seq[3,3]) * (rMPC_U_Seq[4,3] - rMPC_U_Seq[3,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[4,4] - rMPC_U_Seq[3,4]) * (rMPC_U_Seq[4,4] - rMPC_U_Seq[3,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[4,5] - rMPC_U_Seq[3,5]) * (rMPC_U_Seq[4,5] - rMPC_U_Seq[3,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[4,6] - rMPC_U_Seq[3,6]) * (rMPC_U_Seq[4,6] - rMPC_U_Seq[3,6]));
    (* --- Horizon Step k = 5 -> 6 --- *)
    rMPC_X_Pred[6,1] := (rA[1,1] * rMPC_X_Pred[5,1]) + (rA[1,2] * rMPC_X_Pred[5,2]) + (rA[1,3] * rMPC_X_Pred[5,3]) + (rA[1,4] * rMPC_X_Pred[5,4]) + (rA[1,5] * rMPC_X_Pred[5,5]) + (rA[1,6] * rMPC_X_Pred[5,6]) + (rA[1,7] * rMPC_X_Pred[5,7]) + (rA[1,8] * rMPC_X_Pred[5,8]) + (rB[1,1] * rMPC_U_Seq[5,1]) + (rB[1,2] * rMPC_U_Seq[5,2]) + (rB[1,3] * rMPC_U_Seq[5,3]) + (rB[1,4] * rMPC_U_Seq[5,4]) + (rB[1,5] * rMPC_U_Seq[5,5]) + (rB[1,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,2] := (rA[2,1] * rMPC_X_Pred[5,1]) + (rA[2,2] * rMPC_X_Pred[5,2]) + (rA[2,3] * rMPC_X_Pred[5,3]) + (rA[2,4] * rMPC_X_Pred[5,4]) + (rA[2,5] * rMPC_X_Pred[5,5]) + (rA[2,6] * rMPC_X_Pred[5,6]) + (rA[2,7] * rMPC_X_Pred[5,7]) + (rA[2,8] * rMPC_X_Pred[5,8]) + (rB[2,1] * rMPC_U_Seq[5,1]) + (rB[2,2] * rMPC_U_Seq[5,2]) + (rB[2,3] * rMPC_U_Seq[5,3]) + (rB[2,4] * rMPC_U_Seq[5,4]) + (rB[2,5] * rMPC_U_Seq[5,5]) + (rB[2,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,3] := (rA[3,1] * rMPC_X_Pred[5,1]) + (rA[3,2] * rMPC_X_Pred[5,2]) + (rA[3,3] * rMPC_X_Pred[5,3]) + (rA[3,4] * rMPC_X_Pred[5,4]) + (rA[3,5] * rMPC_X_Pred[5,5]) + (rA[3,6] * rMPC_X_Pred[5,6]) + (rA[3,7] * rMPC_X_Pred[5,7]) + (rA[3,8] * rMPC_X_Pred[5,8]) + (rB[3,1] * rMPC_U_Seq[5,1]) + (rB[3,2] * rMPC_U_Seq[5,2]) + (rB[3,3] * rMPC_U_Seq[5,3]) + (rB[3,4] * rMPC_U_Seq[5,4]) + (rB[3,5] * rMPC_U_Seq[5,5]) + (rB[3,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,4] := (rA[4,1] * rMPC_X_Pred[5,1]) + (rA[4,2] * rMPC_X_Pred[5,2]) + (rA[4,3] * rMPC_X_Pred[5,3]) + (rA[4,4] * rMPC_X_Pred[5,4]) + (rA[4,5] * rMPC_X_Pred[5,5]) + (rA[4,6] * rMPC_X_Pred[5,6]) + (rA[4,7] * rMPC_X_Pred[5,7]) + (rA[4,8] * rMPC_X_Pred[5,8]) + (rB[4,1] * rMPC_U_Seq[5,1]) + (rB[4,2] * rMPC_U_Seq[5,2]) + (rB[4,3] * rMPC_U_Seq[5,3]) + (rB[4,4] * rMPC_U_Seq[5,4]) + (rB[4,5] * rMPC_U_Seq[5,5]) + (rB[4,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,5] := (rA[5,1] * rMPC_X_Pred[5,1]) + (rA[5,2] * rMPC_X_Pred[5,2]) + (rA[5,3] * rMPC_X_Pred[5,3]) + (rA[5,4] * rMPC_X_Pred[5,4]) + (rA[5,5] * rMPC_X_Pred[5,5]) + (rA[5,6] * rMPC_X_Pred[5,6]) + (rA[5,7] * rMPC_X_Pred[5,7]) + (rA[5,8] * rMPC_X_Pred[5,8]) + (rB[5,1] * rMPC_U_Seq[5,1]) + (rB[5,2] * rMPC_U_Seq[5,2]) + (rB[5,3] * rMPC_U_Seq[5,3]) + (rB[5,4] * rMPC_U_Seq[5,4]) + (rB[5,5] * rMPC_U_Seq[5,5]) + (rB[5,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,6] := (rA[6,1] * rMPC_X_Pred[5,1]) + (rA[6,2] * rMPC_X_Pred[5,2]) + (rA[6,3] * rMPC_X_Pred[5,3]) + (rA[6,4] * rMPC_X_Pred[5,4]) + (rA[6,5] * rMPC_X_Pred[5,5]) + (rA[6,6] * rMPC_X_Pred[5,6]) + (rA[6,7] * rMPC_X_Pred[5,7]) + (rA[6,8] * rMPC_X_Pred[5,8]) + (rB[6,1] * rMPC_U_Seq[5,1]) + (rB[6,2] * rMPC_U_Seq[5,2]) + (rB[6,3] * rMPC_U_Seq[5,3]) + (rB[6,4] * rMPC_U_Seq[5,4]) + (rB[6,5] * rMPC_U_Seq[5,5]) + (rB[6,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,7] := (rA[7,1] * rMPC_X_Pred[5,1]) + (rA[7,2] * rMPC_X_Pred[5,2]) + (rA[7,3] * rMPC_X_Pred[5,3]) + (rA[7,4] * rMPC_X_Pred[5,4]) + (rA[7,5] * rMPC_X_Pred[5,5]) + (rA[7,6] * rMPC_X_Pred[5,6]) + (rA[7,7] * rMPC_X_Pred[5,7]) + (rA[7,8] * rMPC_X_Pred[5,8]) + (rB[7,1] * rMPC_U_Seq[5,1]) + (rB[7,2] * rMPC_U_Seq[5,2]) + (rB[7,3] * rMPC_U_Seq[5,3]) + (rB[7,4] * rMPC_U_Seq[5,4]) + (rB[7,5] * rMPC_U_Seq[5,5]) + (rB[7,6] * rMPC_U_Seq[5,6]);
    rMPC_X_Pred[6,8] := (rA[8,1] * rMPC_X_Pred[5,1]) + (rA[8,2] * rMPC_X_Pred[5,2]) + (rA[8,3] * rMPC_X_Pred[5,3]) + (rA[8,4] * rMPC_X_Pred[5,4]) + (rA[8,5] * rMPC_X_Pred[5,5]) + (rA[8,6] * rMPC_X_Pred[5,6]) + (rA[8,7] * rMPC_X_Pred[5,7]) + (rA[8,8] * rMPC_X_Pred[5,8]) + (rB[8,1] * rMPC_U_Seq[5,1]) + (rB[8,2] * rMPC_U_Seq[5,2]) + (rB[8,3] * rMPC_U_Seq[5,3]) + (rB[8,4] * rMPC_U_Seq[5,4]) + (rB[8,5] * rMPC_U_Seq[5,5]) + (rB[8,6] * rMPC_U_Seq[5,6]);
    rMPC_StageCost[5] := (rMPC_Q[1] * (rMPC_X_Pred[5,1] - rX_Ref[1]) * (rMPC_X_Pred[5,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[5,2] - rX_Ref[2]) * (rMPC_X_Pred[5,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[5,3] - rX_Ref[3]) * (rMPC_X_Pred[5,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[5,4] - rX_Ref[4]) * (rMPC_X_Pred[5,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[5,5] - rX_Ref[5]) * (rMPC_X_Pred[5,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[5,6] - rX_Ref[6]) * (rMPC_X_Pred[5,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[5,7] - rX_Ref[7]) * (rMPC_X_Pred[5,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[5,8] - rX_Ref[8]) * (rMPC_X_Pred[5,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[5,1] - rU_Ref[1]) * (rMPC_U_Seq[5,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[5,2] - rU_Ref[2]) * (rMPC_U_Seq[5,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[5,3] - rU_Ref[3]) * (rMPC_U_Seq[5,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[5,4] - rU_Ref[4]) * (rMPC_U_Seq[5,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[5,5] - rU_Ref[5]) * (rMPC_U_Seq[5,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[5,6] - rU_Ref[6]) * (rMPC_U_Seq[5,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[5,1] - rMPC_U_Seq[4,1]) * (rMPC_U_Seq[5,1] - rMPC_U_Seq[4,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[5,2] - rMPC_U_Seq[4,2]) * (rMPC_U_Seq[5,2] - rMPC_U_Seq[4,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[5,3] - rMPC_U_Seq[4,3]) * (rMPC_U_Seq[5,3] - rMPC_U_Seq[4,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[5,4] - rMPC_U_Seq[4,4]) * (rMPC_U_Seq[5,4] - rMPC_U_Seq[4,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[5,5] - rMPC_U_Seq[4,5]) * (rMPC_U_Seq[5,5] - rMPC_U_Seq[4,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[5,6] - rMPC_U_Seq[4,6]) * (rMPC_U_Seq[5,6] - rMPC_U_Seq[4,6]));
    (* --- Horizon Step k = 6 -> 7 --- *)
    rMPC_X_Pred[7,1] := (rA[1,1] * rMPC_X_Pred[6,1]) + (rA[1,2] * rMPC_X_Pred[6,2]) + (rA[1,3] * rMPC_X_Pred[6,3]) + (rA[1,4] * rMPC_X_Pred[6,4]) + (rA[1,5] * rMPC_X_Pred[6,5]) + (rA[1,6] * rMPC_X_Pred[6,6]) + (rA[1,7] * rMPC_X_Pred[6,7]) + (rA[1,8] * rMPC_X_Pred[6,8]) + (rB[1,1] * rMPC_U_Seq[6,1]) + (rB[1,2] * rMPC_U_Seq[6,2]) + (rB[1,3] * rMPC_U_Seq[6,3]) + (rB[1,4] * rMPC_U_Seq[6,4]) + (rB[1,5] * rMPC_U_Seq[6,5]) + (rB[1,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,2] := (rA[2,1] * rMPC_X_Pred[6,1]) + (rA[2,2] * rMPC_X_Pred[6,2]) + (rA[2,3] * rMPC_X_Pred[6,3]) + (rA[2,4] * rMPC_X_Pred[6,4]) + (rA[2,5] * rMPC_X_Pred[6,5]) + (rA[2,6] * rMPC_X_Pred[6,6]) + (rA[2,7] * rMPC_X_Pred[6,7]) + (rA[2,8] * rMPC_X_Pred[6,8]) + (rB[2,1] * rMPC_U_Seq[6,1]) + (rB[2,2] * rMPC_U_Seq[6,2]) + (rB[2,3] * rMPC_U_Seq[6,3]) + (rB[2,4] * rMPC_U_Seq[6,4]) + (rB[2,5] * rMPC_U_Seq[6,5]) + (rB[2,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,3] := (rA[3,1] * rMPC_X_Pred[6,1]) + (rA[3,2] * rMPC_X_Pred[6,2]) + (rA[3,3] * rMPC_X_Pred[6,3]) + (rA[3,4] * rMPC_X_Pred[6,4]) + (rA[3,5] * rMPC_X_Pred[6,5]) + (rA[3,6] * rMPC_X_Pred[6,6]) + (rA[3,7] * rMPC_X_Pred[6,7]) + (rA[3,8] * rMPC_X_Pred[6,8]) + (rB[3,1] * rMPC_U_Seq[6,1]) + (rB[3,2] * rMPC_U_Seq[6,2]) + (rB[3,3] * rMPC_U_Seq[6,3]) + (rB[3,4] * rMPC_U_Seq[6,4]) + (rB[3,5] * rMPC_U_Seq[6,5]) + (rB[3,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,4] := (rA[4,1] * rMPC_X_Pred[6,1]) + (rA[4,2] * rMPC_X_Pred[6,2]) + (rA[4,3] * rMPC_X_Pred[6,3]) + (rA[4,4] * rMPC_X_Pred[6,4]) + (rA[4,5] * rMPC_X_Pred[6,5]) + (rA[4,6] * rMPC_X_Pred[6,6]) + (rA[4,7] * rMPC_X_Pred[6,7]) + (rA[4,8] * rMPC_X_Pred[6,8]) + (rB[4,1] * rMPC_U_Seq[6,1]) + (rB[4,2] * rMPC_U_Seq[6,2]) + (rB[4,3] * rMPC_U_Seq[6,3]) + (rB[4,4] * rMPC_U_Seq[6,4]) + (rB[4,5] * rMPC_U_Seq[6,5]) + (rB[4,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,5] := (rA[5,1] * rMPC_X_Pred[6,1]) + (rA[5,2] * rMPC_X_Pred[6,2]) + (rA[5,3] * rMPC_X_Pred[6,3]) + (rA[5,4] * rMPC_X_Pred[6,4]) + (rA[5,5] * rMPC_X_Pred[6,5]) + (rA[5,6] * rMPC_X_Pred[6,6]) + (rA[5,7] * rMPC_X_Pred[6,7]) + (rA[5,8] * rMPC_X_Pred[6,8]) + (rB[5,1] * rMPC_U_Seq[6,1]) + (rB[5,2] * rMPC_U_Seq[6,2]) + (rB[5,3] * rMPC_U_Seq[6,3]) + (rB[5,4] * rMPC_U_Seq[6,4]) + (rB[5,5] * rMPC_U_Seq[6,5]) + (rB[5,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,6] := (rA[6,1] * rMPC_X_Pred[6,1]) + (rA[6,2] * rMPC_X_Pred[6,2]) + (rA[6,3] * rMPC_X_Pred[6,3]) + (rA[6,4] * rMPC_X_Pred[6,4]) + (rA[6,5] * rMPC_X_Pred[6,5]) + (rA[6,6] * rMPC_X_Pred[6,6]) + (rA[6,7] * rMPC_X_Pred[6,7]) + (rA[6,8] * rMPC_X_Pred[6,8]) + (rB[6,1] * rMPC_U_Seq[6,1]) + (rB[6,2] * rMPC_U_Seq[6,2]) + (rB[6,3] * rMPC_U_Seq[6,3]) + (rB[6,4] * rMPC_U_Seq[6,4]) + (rB[6,5] * rMPC_U_Seq[6,5]) + (rB[6,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,7] := (rA[7,1] * rMPC_X_Pred[6,1]) + (rA[7,2] * rMPC_X_Pred[6,2]) + (rA[7,3] * rMPC_X_Pred[6,3]) + (rA[7,4] * rMPC_X_Pred[6,4]) + (rA[7,5] * rMPC_X_Pred[6,5]) + (rA[7,6] * rMPC_X_Pred[6,6]) + (rA[7,7] * rMPC_X_Pred[6,7]) + (rA[7,8] * rMPC_X_Pred[6,8]) + (rB[7,1] * rMPC_U_Seq[6,1]) + (rB[7,2] * rMPC_U_Seq[6,2]) + (rB[7,3] * rMPC_U_Seq[6,3]) + (rB[7,4] * rMPC_U_Seq[6,4]) + (rB[7,5] * rMPC_U_Seq[6,5]) + (rB[7,6] * rMPC_U_Seq[6,6]);
    rMPC_X_Pred[7,8] := (rA[8,1] * rMPC_X_Pred[6,1]) + (rA[8,2] * rMPC_X_Pred[6,2]) + (rA[8,3] * rMPC_X_Pred[6,3]) + (rA[8,4] * rMPC_X_Pred[6,4]) + (rA[8,5] * rMPC_X_Pred[6,5]) + (rA[8,6] * rMPC_X_Pred[6,6]) + (rA[8,7] * rMPC_X_Pred[6,7]) + (rA[8,8] * rMPC_X_Pred[6,8]) + (rB[8,1] * rMPC_U_Seq[6,1]) + (rB[8,2] * rMPC_U_Seq[6,2]) + (rB[8,3] * rMPC_U_Seq[6,3]) + (rB[8,4] * rMPC_U_Seq[6,4]) + (rB[8,5] * rMPC_U_Seq[6,5]) + (rB[8,6] * rMPC_U_Seq[6,6]);
    rMPC_StageCost[6] := (rMPC_Q[1] * (rMPC_X_Pred[6,1] - rX_Ref[1]) * (rMPC_X_Pred[6,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[6,2] - rX_Ref[2]) * (rMPC_X_Pred[6,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[6,3] - rX_Ref[3]) * (rMPC_X_Pred[6,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[6,4] - rX_Ref[4]) * (rMPC_X_Pred[6,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[6,5] - rX_Ref[5]) * (rMPC_X_Pred[6,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[6,6] - rX_Ref[6]) * (rMPC_X_Pred[6,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[6,7] - rX_Ref[7]) * (rMPC_X_Pred[6,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[6,8] - rX_Ref[8]) * (rMPC_X_Pred[6,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[6,1] - rU_Ref[1]) * (rMPC_U_Seq[6,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[6,2] - rU_Ref[2]) * (rMPC_U_Seq[6,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[6,3] - rU_Ref[3]) * (rMPC_U_Seq[6,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[6,4] - rU_Ref[4]) * (rMPC_U_Seq[6,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[6,5] - rU_Ref[5]) * (rMPC_U_Seq[6,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[6,6] - rU_Ref[6]) * (rMPC_U_Seq[6,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[6,1] - rMPC_U_Seq[5,1]) * (rMPC_U_Seq[6,1] - rMPC_U_Seq[5,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[6,2] - rMPC_U_Seq[5,2]) * (rMPC_U_Seq[6,2] - rMPC_U_Seq[5,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[6,3] - rMPC_U_Seq[5,3]) * (rMPC_U_Seq[6,3] - rMPC_U_Seq[5,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[6,4] - rMPC_U_Seq[5,4]) * (rMPC_U_Seq[6,4] - rMPC_U_Seq[5,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[6,5] - rMPC_U_Seq[5,5]) * (rMPC_U_Seq[6,5] - rMPC_U_Seq[5,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[6,6] - rMPC_U_Seq[5,6]) * (rMPC_U_Seq[6,6] - rMPC_U_Seq[5,6]));
    (* --- Horizon Step k = 7 -> 8 --- *)
    rMPC_X_Pred[8,1] := (rA[1,1] * rMPC_X_Pred[7,1]) + (rA[1,2] * rMPC_X_Pred[7,2]) + (rA[1,3] * rMPC_X_Pred[7,3]) + (rA[1,4] * rMPC_X_Pred[7,4]) + (rA[1,5] * rMPC_X_Pred[7,5]) + (rA[1,6] * rMPC_X_Pred[7,6]) + (rA[1,7] * rMPC_X_Pred[7,7]) + (rA[1,8] * rMPC_X_Pred[7,8]) + (rB[1,1] * rMPC_U_Seq[7,1]) + (rB[1,2] * rMPC_U_Seq[7,2]) + (rB[1,3] * rMPC_U_Seq[7,3]) + (rB[1,4] * rMPC_U_Seq[7,4]) + (rB[1,5] * rMPC_U_Seq[7,5]) + (rB[1,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,2] := (rA[2,1] * rMPC_X_Pred[7,1]) + (rA[2,2] * rMPC_X_Pred[7,2]) + (rA[2,3] * rMPC_X_Pred[7,3]) + (rA[2,4] * rMPC_X_Pred[7,4]) + (rA[2,5] * rMPC_X_Pred[7,5]) + (rA[2,6] * rMPC_X_Pred[7,6]) + (rA[2,7] * rMPC_X_Pred[7,7]) + (rA[2,8] * rMPC_X_Pred[7,8]) + (rB[2,1] * rMPC_U_Seq[7,1]) + (rB[2,2] * rMPC_U_Seq[7,2]) + (rB[2,3] * rMPC_U_Seq[7,3]) + (rB[2,4] * rMPC_U_Seq[7,4]) + (rB[2,5] * rMPC_U_Seq[7,5]) + (rB[2,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,3] := (rA[3,1] * rMPC_X_Pred[7,1]) + (rA[3,2] * rMPC_X_Pred[7,2]) + (rA[3,3] * rMPC_X_Pred[7,3]) + (rA[3,4] * rMPC_X_Pred[7,4]) + (rA[3,5] * rMPC_X_Pred[7,5]) + (rA[3,6] * rMPC_X_Pred[7,6]) + (rA[3,7] * rMPC_X_Pred[7,7]) + (rA[3,8] * rMPC_X_Pred[7,8]) + (rB[3,1] * rMPC_U_Seq[7,1]) + (rB[3,2] * rMPC_U_Seq[7,2]) + (rB[3,3] * rMPC_U_Seq[7,3]) + (rB[3,4] * rMPC_U_Seq[7,4]) + (rB[3,5] * rMPC_U_Seq[7,5]) + (rB[3,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,4] := (rA[4,1] * rMPC_X_Pred[7,1]) + (rA[4,2] * rMPC_X_Pred[7,2]) + (rA[4,3] * rMPC_X_Pred[7,3]) + (rA[4,4] * rMPC_X_Pred[7,4]) + (rA[4,5] * rMPC_X_Pred[7,5]) + (rA[4,6] * rMPC_X_Pred[7,6]) + (rA[4,7] * rMPC_X_Pred[7,7]) + (rA[4,8] * rMPC_X_Pred[7,8]) + (rB[4,1] * rMPC_U_Seq[7,1]) + (rB[4,2] * rMPC_U_Seq[7,2]) + (rB[4,3] * rMPC_U_Seq[7,3]) + (rB[4,4] * rMPC_U_Seq[7,4]) + (rB[4,5] * rMPC_U_Seq[7,5]) + (rB[4,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,5] := (rA[5,1] * rMPC_X_Pred[7,1]) + (rA[5,2] * rMPC_X_Pred[7,2]) + (rA[5,3] * rMPC_X_Pred[7,3]) + (rA[5,4] * rMPC_X_Pred[7,4]) + (rA[5,5] * rMPC_X_Pred[7,5]) + (rA[5,6] * rMPC_X_Pred[7,6]) + (rA[5,7] * rMPC_X_Pred[7,7]) + (rA[5,8] * rMPC_X_Pred[7,8]) + (rB[5,1] * rMPC_U_Seq[7,1]) + (rB[5,2] * rMPC_U_Seq[7,2]) + (rB[5,3] * rMPC_U_Seq[7,3]) + (rB[5,4] * rMPC_U_Seq[7,4]) + (rB[5,5] * rMPC_U_Seq[7,5]) + (rB[5,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,6] := (rA[6,1] * rMPC_X_Pred[7,1]) + (rA[6,2] * rMPC_X_Pred[7,2]) + (rA[6,3] * rMPC_X_Pred[7,3]) + (rA[6,4] * rMPC_X_Pred[7,4]) + (rA[6,5] * rMPC_X_Pred[7,5]) + (rA[6,6] * rMPC_X_Pred[7,6]) + (rA[6,7] * rMPC_X_Pred[7,7]) + (rA[6,8] * rMPC_X_Pred[7,8]) + (rB[6,1] * rMPC_U_Seq[7,1]) + (rB[6,2] * rMPC_U_Seq[7,2]) + (rB[6,3] * rMPC_U_Seq[7,3]) + (rB[6,4] * rMPC_U_Seq[7,4]) + (rB[6,5] * rMPC_U_Seq[7,5]) + (rB[6,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,7] := (rA[7,1] * rMPC_X_Pred[7,1]) + (rA[7,2] * rMPC_X_Pred[7,2]) + (rA[7,3] * rMPC_X_Pred[7,3]) + (rA[7,4] * rMPC_X_Pred[7,4]) + (rA[7,5] * rMPC_X_Pred[7,5]) + (rA[7,6] * rMPC_X_Pred[7,6]) + (rA[7,7] * rMPC_X_Pred[7,7]) + (rA[7,8] * rMPC_X_Pred[7,8]) + (rB[7,1] * rMPC_U_Seq[7,1]) + (rB[7,2] * rMPC_U_Seq[7,2]) + (rB[7,3] * rMPC_U_Seq[7,3]) + (rB[7,4] * rMPC_U_Seq[7,4]) + (rB[7,5] * rMPC_U_Seq[7,5]) + (rB[7,6] * rMPC_U_Seq[7,6]);
    rMPC_X_Pred[8,8] := (rA[8,1] * rMPC_X_Pred[7,1]) + (rA[8,2] * rMPC_X_Pred[7,2]) + (rA[8,3] * rMPC_X_Pred[7,3]) + (rA[8,4] * rMPC_X_Pred[7,4]) + (rA[8,5] * rMPC_X_Pred[7,5]) + (rA[8,6] * rMPC_X_Pred[7,6]) + (rA[8,7] * rMPC_X_Pred[7,7]) + (rA[8,8] * rMPC_X_Pred[7,8]) + (rB[8,1] * rMPC_U_Seq[7,1]) + (rB[8,2] * rMPC_U_Seq[7,2]) + (rB[8,3] * rMPC_U_Seq[7,3]) + (rB[8,4] * rMPC_U_Seq[7,4]) + (rB[8,5] * rMPC_U_Seq[7,5]) + (rB[8,6] * rMPC_U_Seq[7,6]);
    rMPC_StageCost[7] := (rMPC_Q[1] * (rMPC_X_Pred[7,1] - rX_Ref[1]) * (rMPC_X_Pred[7,1] - rX_Ref[1])) + (rMPC_Q[2] * (rMPC_X_Pred[7,2] - rX_Ref[2]) * (rMPC_X_Pred[7,2] - rX_Ref[2])) + (rMPC_Q[3] * (rMPC_X_Pred[7,3] - rX_Ref[3]) * (rMPC_X_Pred[7,3] - rX_Ref[3])) + (rMPC_Q[4] * (rMPC_X_Pred[7,4] - rX_Ref[4]) * (rMPC_X_Pred[7,4] - rX_Ref[4])) + (rMPC_Q[5] * (rMPC_X_Pred[7,5] - rX_Ref[5]) * (rMPC_X_Pred[7,5] - rX_Ref[5])) + (rMPC_Q[6] * (rMPC_X_Pred[7,6] - rX_Ref[6]) * (rMPC_X_Pred[7,6] - rX_Ref[6])) + (rMPC_Q[7] * (rMPC_X_Pred[7,7] - rX_Ref[7]) * (rMPC_X_Pred[7,7] - rX_Ref[7])) + (rMPC_Q[8] * (rMPC_X_Pred[7,8] - rX_Ref[8]) * (rMPC_X_Pred[7,8] - rX_Ref[8])) + (rMPC_R[1] * (rMPC_U_Seq[7,1] - rU_Ref[1]) * (rMPC_U_Seq[7,1] - rU_Ref[1])) + (rMPC_R[2] * (rMPC_U_Seq[7,2] - rU_Ref[2]) * (rMPC_U_Seq[7,2] - rU_Ref[2])) + (rMPC_R[3] * (rMPC_U_Seq[7,3] - rU_Ref[3]) * (rMPC_U_Seq[7,3] - rU_Ref[3])) + (rMPC_R[4] * (rMPC_U_Seq[7,4] - rU_Ref[4]) * (rMPC_U_Seq[7,4] - rU_Ref[4])) + (rMPC_R[5] * (rMPC_U_Seq[7,5] - rU_Ref[5]) * (rMPC_U_Seq[7,5] - rU_Ref[5])) + (rMPC_R[6] * (rMPC_U_Seq[7,6] - rU_Ref[6]) * (rMPC_U_Seq[7,6] - rU_Ref[6])) + (rMPC_R_Delta[1] * (rMPC_U_Seq[7,1] - rMPC_U_Seq[6,1]) * (rMPC_U_Seq[7,1] - rMPC_U_Seq[6,1])) + (rMPC_R_Delta[2] * (rMPC_U_Seq[7,2] - rMPC_U_Seq[6,2]) * (rMPC_U_Seq[7,2] - rMPC_U_Seq[6,2])) + (rMPC_R_Delta[3] * (rMPC_U_Seq[7,3] - rMPC_U_Seq[6,3]) * (rMPC_U_Seq[7,3] - rMPC_U_Seq[6,3])) + (rMPC_R_Delta[4] * (rMPC_U_Seq[7,4] - rMPC_U_Seq[6,4]) * (rMPC_U_Seq[7,4] - rMPC_U_Seq[6,4])) + (rMPC_R_Delta[5] * (rMPC_U_Seq[7,5] - rMPC_U_Seq[6,5]) * (rMPC_U_Seq[7,5] - rMPC_U_Seq[6,5])) + (rMPC_R_Delta[6] * (rMPC_U_Seq[7,6] - rMPC_U_Seq[6,6]) * (rMPC_U_Seq[7,6] - rMPC_U_Seq[6,6]));

    rMPC_TermCost := (rMPC_P_Term[1] * (rMPC_X_Pred[8,1] - rX_Ref[1]) * (rMPC_X_Pred[8,1] - rX_Ref[1])) + (rMPC_P_Term[2] * (rMPC_X_Pred[8,2] - rX_Ref[2]) * (rMPC_X_Pred[8,2] - rX_Ref[2])) + (rMPC_P_Term[3] * (rMPC_X_Pred[8,3] - rX_Ref[3]) * (rMPC_X_Pred[8,3] - rX_Ref[3])) + (rMPC_P_Term[4] * (rMPC_X_Pred[8,4] - rX_Ref[4]) * (rMPC_X_Pred[8,4] - rX_Ref[4])) + (rMPC_P_Term[5] * (rMPC_X_Pred[8,5] - rX_Ref[5]) * (rMPC_X_Pred[8,5] - rX_Ref[5])) + (rMPC_P_Term[6] * (rMPC_X_Pred[8,6] - rX_Ref[6]) * (rMPC_X_Pred[8,6] - rX_Ref[6])) + (rMPC_P_Term[7] * (rMPC_X_Pred[8,7] - rX_Ref[7]) * (rMPC_X_Pred[8,7] - rX_Ref[7])) + (rMPC_P_Term[8] * (rMPC_X_Pred[8,8] - rX_Ref[8]) * (rMPC_X_Pred[8,8] - rX_Ref[8]));
    rMPC_ObjectiveCost := rMPC_StageCost[0] + rMPC_StageCost[1] + rMPC_StageCost[2] + rMPC_StageCost[3] +
                          rMPC_StageCost[4] + rMPC_StageCost[5] + rMPC_StageCost[6] + rMPC_StageCost[7] + rMPC_TermCost;

    (* 2. Unrolled Backward Co-State Adjoint Propagation lambda[8..0] & Gradient dJ/du *)
    rMPC_Lambda[8,1] := 2.0 * rMPC_P_Term[1] * (rMPC_X_Pred[8,1] - rX_Ref[1]);
    rMPC_Lambda[8,2] := 2.0 * rMPC_P_Term[2] * (rMPC_X_Pred[8,2] - rX_Ref[2]);
    rMPC_Lambda[8,3] := 2.0 * rMPC_P_Term[3] * (rMPC_X_Pred[8,3] - rX_Ref[3]);
    rMPC_Lambda[8,4] := 2.0 * rMPC_P_Term[4] * (rMPC_X_Pred[8,4] - rX_Ref[4]);
    rMPC_Lambda[8,5] := 2.0 * rMPC_P_Term[5] * (rMPC_X_Pred[8,5] - rX_Ref[5]);
    rMPC_Lambda[8,6] := 2.0 * rMPC_P_Term[6] * (rMPC_X_Pred[8,6] - rX_Ref[6]);
    rMPC_Lambda[8,7] := 2.0 * rMPC_P_Term[7] * (rMPC_X_Pred[8,7] - rX_Ref[7]);
    rMPC_Lambda[8,8] := 2.0 * rMPC_P_Term[8] * (rMPC_X_Pred[8,8] - rX_Ref[8]);
    (* --- Backward Adjoint Step k = 7 --- *)
    rMPC_GradU[7,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[7,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * (rMPC_U_Seq[7,1] - rMPC_U_Seq[6,1])) + ((rB[1,1] * rMPC_Lambda[8,1]) + (rB[2,1] * rMPC_Lambda[8,2]) + (rB[3,1] * rMPC_Lambda[8,3]) + (rB[4,1] * rMPC_Lambda[8,4]) + (rB[5,1] * rMPC_Lambda[8,5]) + (rB[6,1] * rMPC_Lambda[8,6]) + (rB[7,1] * rMPC_Lambda[8,7]) + (rB[8,1] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[7,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * (rMPC_U_Seq[7,2] - rMPC_U_Seq[6,2])) + ((rB[1,2] * rMPC_Lambda[8,1]) + (rB[2,2] * rMPC_Lambda[8,2]) + (rB[3,2] * rMPC_Lambda[8,3]) + (rB[4,2] * rMPC_Lambda[8,4]) + (rB[5,2] * rMPC_Lambda[8,5]) + (rB[6,2] * rMPC_Lambda[8,6]) + (rB[7,2] * rMPC_Lambda[8,7]) + (rB[8,2] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[7,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * (rMPC_U_Seq[7,3] - rMPC_U_Seq[6,3])) + ((rB[1,3] * rMPC_Lambda[8,1]) + (rB[2,3] * rMPC_Lambda[8,2]) + (rB[3,3] * rMPC_Lambda[8,3]) + (rB[4,3] * rMPC_Lambda[8,4]) + (rB[5,3] * rMPC_Lambda[8,5]) + (rB[6,3] * rMPC_Lambda[8,6]) + (rB[7,3] * rMPC_Lambda[8,7]) + (rB[8,3] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[7,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * (rMPC_U_Seq[7,4] - rMPC_U_Seq[6,4])) + ((rB[1,4] * rMPC_Lambda[8,1]) + (rB[2,4] * rMPC_Lambda[8,2]) + (rB[3,4] * rMPC_Lambda[8,3]) + (rB[4,4] * rMPC_Lambda[8,4]) + (rB[5,4] * rMPC_Lambda[8,5]) + (rB[6,4] * rMPC_Lambda[8,6]) + (rB[7,4] * rMPC_Lambda[8,7]) + (rB[8,4] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[7,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * (rMPC_U_Seq[7,5] - rMPC_U_Seq[6,5])) + ((rB[1,5] * rMPC_Lambda[8,1]) + (rB[2,5] * rMPC_Lambda[8,2]) + (rB[3,5] * rMPC_Lambda[8,3]) + (rB[4,5] * rMPC_Lambda[8,4]) + (rB[5,5] * rMPC_Lambda[8,5]) + (rB[6,5] * rMPC_Lambda[8,6]) + (rB[7,5] * rMPC_Lambda[8,7]) + (rB[8,5] * rMPC_Lambda[8,8]));
    rMPC_GradU[7,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[7,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * (rMPC_U_Seq[7,6] - rMPC_U_Seq[6,6])) + ((rB[1,6] * rMPC_Lambda[8,1]) + (rB[2,6] * rMPC_Lambda[8,2]) + (rB[3,6] * rMPC_Lambda[8,3]) + (rB[4,6] * rMPC_Lambda[8,4]) + (rB[5,6] * rMPC_Lambda[8,5]) + (rB[6,6] * rMPC_Lambda[8,6]) + (rB[7,6] * rMPC_Lambda[8,7]) + (rB[8,6] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[7,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[8,1]) + (rA[2,1] * rMPC_Lambda[8,2]) + (rA[3,1] * rMPC_Lambda[8,3]) + (rA[4,1] * rMPC_Lambda[8,4]) + (rA[5,1] * rMPC_Lambda[8,5]) + (rA[6,1] * rMPC_Lambda[8,6]) + (rA[7,1] * rMPC_Lambda[8,7]) + (rA[8,1] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[7,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[8,1]) + (rA[2,2] * rMPC_Lambda[8,2]) + (rA[3,2] * rMPC_Lambda[8,3]) + (rA[4,2] * rMPC_Lambda[8,4]) + (rA[5,2] * rMPC_Lambda[8,5]) + (rA[6,2] * rMPC_Lambda[8,6]) + (rA[7,2] * rMPC_Lambda[8,7]) + (rA[8,2] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[7,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[8,1]) + (rA[2,3] * rMPC_Lambda[8,2]) + (rA[3,3] * rMPC_Lambda[8,3]) + (rA[4,3] * rMPC_Lambda[8,4]) + (rA[5,3] * rMPC_Lambda[8,5]) + (rA[6,3] * rMPC_Lambda[8,6]) + (rA[7,3] * rMPC_Lambda[8,7]) + (rA[8,3] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[7,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[8,1]) + (rA[2,4] * rMPC_Lambda[8,2]) + (rA[3,4] * rMPC_Lambda[8,3]) + (rA[4,4] * rMPC_Lambda[8,4]) + (rA[5,4] * rMPC_Lambda[8,5]) + (rA[6,4] * rMPC_Lambda[8,6]) + (rA[7,4] * rMPC_Lambda[8,7]) + (rA[8,4] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[7,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[8,1]) + (rA[2,5] * rMPC_Lambda[8,2]) + (rA[3,5] * rMPC_Lambda[8,3]) + (rA[4,5] * rMPC_Lambda[8,4]) + (rA[5,5] * rMPC_Lambda[8,5]) + (rA[6,5] * rMPC_Lambda[8,6]) + (rA[7,5] * rMPC_Lambda[8,7]) + (rA[8,5] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[7,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[8,1]) + (rA[2,6] * rMPC_Lambda[8,2]) + (rA[3,6] * rMPC_Lambda[8,3]) + (rA[4,6] * rMPC_Lambda[8,4]) + (rA[5,6] * rMPC_Lambda[8,5]) + (rA[6,6] * rMPC_Lambda[8,6]) + (rA[7,6] * rMPC_Lambda[8,7]) + (rA[8,6] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[7,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[8,1]) + (rA[2,7] * rMPC_Lambda[8,2]) + (rA[3,7] * rMPC_Lambda[8,3]) + (rA[4,7] * rMPC_Lambda[8,4]) + (rA[5,7] * rMPC_Lambda[8,5]) + (rA[6,7] * rMPC_Lambda[8,6]) + (rA[7,7] * rMPC_Lambda[8,7]) + (rA[8,7] * rMPC_Lambda[8,8]));
    rMPC_Lambda[7,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[7,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[8,1]) + (rA[2,8] * rMPC_Lambda[8,2]) + (rA[3,8] * rMPC_Lambda[8,3]) + (rA[4,8] * rMPC_Lambda[8,4]) + (rA[5,8] * rMPC_Lambda[8,5]) + (rA[6,8] * rMPC_Lambda[8,6]) + (rA[7,8] * rMPC_Lambda[8,7]) + (rA[8,8] * rMPC_Lambda[8,8]));
    (* --- Backward Adjoint Step k = 6 --- *)
    rMPC_GradU[6,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[6,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[6,1] - rMPC_U_Seq[5,1]) - (rMPC_U_Seq[7,1] - rMPC_U_Seq[6,1]))) + ((rB[1,1] * rMPC_Lambda[7,1]) + (rB[2,1] * rMPC_Lambda[7,2]) + (rB[3,1] * rMPC_Lambda[7,3]) + (rB[4,1] * rMPC_Lambda[7,4]) + (rB[5,1] * rMPC_Lambda[7,5]) + (rB[6,1] * rMPC_Lambda[7,6]) + (rB[7,1] * rMPC_Lambda[7,7]) + (rB[8,1] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[6,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[6,2] - rMPC_U_Seq[5,2]) - (rMPC_U_Seq[7,2] - rMPC_U_Seq[6,2]))) + ((rB[1,2] * rMPC_Lambda[7,1]) + (rB[2,2] * rMPC_Lambda[7,2]) + (rB[3,2] * rMPC_Lambda[7,3]) + (rB[4,2] * rMPC_Lambda[7,4]) + (rB[5,2] * rMPC_Lambda[7,5]) + (rB[6,2] * rMPC_Lambda[7,6]) + (rB[7,2] * rMPC_Lambda[7,7]) + (rB[8,2] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[6,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[6,3] - rMPC_U_Seq[5,3]) - (rMPC_U_Seq[7,3] - rMPC_U_Seq[6,3]))) + ((rB[1,3] * rMPC_Lambda[7,1]) + (rB[2,3] * rMPC_Lambda[7,2]) + (rB[3,3] * rMPC_Lambda[7,3]) + (rB[4,3] * rMPC_Lambda[7,4]) + (rB[5,3] * rMPC_Lambda[7,5]) + (rB[6,3] * rMPC_Lambda[7,6]) + (rB[7,3] * rMPC_Lambda[7,7]) + (rB[8,3] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[6,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[6,4] - rMPC_U_Seq[5,4]) - (rMPC_U_Seq[7,4] - rMPC_U_Seq[6,4]))) + ((rB[1,4] * rMPC_Lambda[7,1]) + (rB[2,4] * rMPC_Lambda[7,2]) + (rB[3,4] * rMPC_Lambda[7,3]) + (rB[4,4] * rMPC_Lambda[7,4]) + (rB[5,4] * rMPC_Lambda[7,5]) + (rB[6,4] * rMPC_Lambda[7,6]) + (rB[7,4] * rMPC_Lambda[7,7]) + (rB[8,4] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[6,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[6,5] - rMPC_U_Seq[5,5]) - (rMPC_U_Seq[7,5] - rMPC_U_Seq[6,5]))) + ((rB[1,5] * rMPC_Lambda[7,1]) + (rB[2,5] * rMPC_Lambda[7,2]) + (rB[3,5] * rMPC_Lambda[7,3]) + (rB[4,5] * rMPC_Lambda[7,4]) + (rB[5,5] * rMPC_Lambda[7,5]) + (rB[6,5] * rMPC_Lambda[7,6]) + (rB[7,5] * rMPC_Lambda[7,7]) + (rB[8,5] * rMPC_Lambda[7,8]));
    rMPC_GradU[6,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[6,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[6,6] - rMPC_U_Seq[5,6]) - (rMPC_U_Seq[7,6] - rMPC_U_Seq[6,6]))) + ((rB[1,6] * rMPC_Lambda[7,1]) + (rB[2,6] * rMPC_Lambda[7,2]) + (rB[3,6] * rMPC_Lambda[7,3]) + (rB[4,6] * rMPC_Lambda[7,4]) + (rB[5,6] * rMPC_Lambda[7,5]) + (rB[6,6] * rMPC_Lambda[7,6]) + (rB[7,6] * rMPC_Lambda[7,7]) + (rB[8,6] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[6,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[7,1]) + (rA[2,1] * rMPC_Lambda[7,2]) + (rA[3,1] * rMPC_Lambda[7,3]) + (rA[4,1] * rMPC_Lambda[7,4]) + (rA[5,1] * rMPC_Lambda[7,5]) + (rA[6,1] * rMPC_Lambda[7,6]) + (rA[7,1] * rMPC_Lambda[7,7]) + (rA[8,1] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[6,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[7,1]) + (rA[2,2] * rMPC_Lambda[7,2]) + (rA[3,2] * rMPC_Lambda[7,3]) + (rA[4,2] * rMPC_Lambda[7,4]) + (rA[5,2] * rMPC_Lambda[7,5]) + (rA[6,2] * rMPC_Lambda[7,6]) + (rA[7,2] * rMPC_Lambda[7,7]) + (rA[8,2] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[6,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[7,1]) + (rA[2,3] * rMPC_Lambda[7,2]) + (rA[3,3] * rMPC_Lambda[7,3]) + (rA[4,3] * rMPC_Lambda[7,4]) + (rA[5,3] * rMPC_Lambda[7,5]) + (rA[6,3] * rMPC_Lambda[7,6]) + (rA[7,3] * rMPC_Lambda[7,7]) + (rA[8,3] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[6,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[7,1]) + (rA[2,4] * rMPC_Lambda[7,2]) + (rA[3,4] * rMPC_Lambda[7,3]) + (rA[4,4] * rMPC_Lambda[7,4]) + (rA[5,4] * rMPC_Lambda[7,5]) + (rA[6,4] * rMPC_Lambda[7,6]) + (rA[7,4] * rMPC_Lambda[7,7]) + (rA[8,4] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[6,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[7,1]) + (rA[2,5] * rMPC_Lambda[7,2]) + (rA[3,5] * rMPC_Lambda[7,3]) + (rA[4,5] * rMPC_Lambda[7,4]) + (rA[5,5] * rMPC_Lambda[7,5]) + (rA[6,5] * rMPC_Lambda[7,6]) + (rA[7,5] * rMPC_Lambda[7,7]) + (rA[8,5] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[6,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[7,1]) + (rA[2,6] * rMPC_Lambda[7,2]) + (rA[3,6] * rMPC_Lambda[7,3]) + (rA[4,6] * rMPC_Lambda[7,4]) + (rA[5,6] * rMPC_Lambda[7,5]) + (rA[6,6] * rMPC_Lambda[7,6]) + (rA[7,6] * rMPC_Lambda[7,7]) + (rA[8,6] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[6,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[7,1]) + (rA[2,7] * rMPC_Lambda[7,2]) + (rA[3,7] * rMPC_Lambda[7,3]) + (rA[4,7] * rMPC_Lambda[7,4]) + (rA[5,7] * rMPC_Lambda[7,5]) + (rA[6,7] * rMPC_Lambda[7,6]) + (rA[7,7] * rMPC_Lambda[7,7]) + (rA[8,7] * rMPC_Lambda[7,8]));
    rMPC_Lambda[6,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[6,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[7,1]) + (rA[2,8] * rMPC_Lambda[7,2]) + (rA[3,8] * rMPC_Lambda[7,3]) + (rA[4,8] * rMPC_Lambda[7,4]) + (rA[5,8] * rMPC_Lambda[7,5]) + (rA[6,8] * rMPC_Lambda[7,6]) + (rA[7,8] * rMPC_Lambda[7,7]) + (rA[8,8] * rMPC_Lambda[7,8]));
    (* --- Backward Adjoint Step k = 5 --- *)
    rMPC_GradU[5,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[5,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[5,1] - rMPC_U_Seq[4,1]) - (rMPC_U_Seq[6,1] - rMPC_U_Seq[5,1]))) + ((rB[1,1] * rMPC_Lambda[6,1]) + (rB[2,1] * rMPC_Lambda[6,2]) + (rB[3,1] * rMPC_Lambda[6,3]) + (rB[4,1] * rMPC_Lambda[6,4]) + (rB[5,1] * rMPC_Lambda[6,5]) + (rB[6,1] * rMPC_Lambda[6,6]) + (rB[7,1] * rMPC_Lambda[6,7]) + (rB[8,1] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[5,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[5,2] - rMPC_U_Seq[4,2]) - (rMPC_U_Seq[6,2] - rMPC_U_Seq[5,2]))) + ((rB[1,2] * rMPC_Lambda[6,1]) + (rB[2,2] * rMPC_Lambda[6,2]) + (rB[3,2] * rMPC_Lambda[6,3]) + (rB[4,2] * rMPC_Lambda[6,4]) + (rB[5,2] * rMPC_Lambda[6,5]) + (rB[6,2] * rMPC_Lambda[6,6]) + (rB[7,2] * rMPC_Lambda[6,7]) + (rB[8,2] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[5,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[5,3] - rMPC_U_Seq[4,3]) - (rMPC_U_Seq[6,3] - rMPC_U_Seq[5,3]))) + ((rB[1,3] * rMPC_Lambda[6,1]) + (rB[2,3] * rMPC_Lambda[6,2]) + (rB[3,3] * rMPC_Lambda[6,3]) + (rB[4,3] * rMPC_Lambda[6,4]) + (rB[5,3] * rMPC_Lambda[6,5]) + (rB[6,3] * rMPC_Lambda[6,6]) + (rB[7,3] * rMPC_Lambda[6,7]) + (rB[8,3] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[5,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[5,4] - rMPC_U_Seq[4,4]) - (rMPC_U_Seq[6,4] - rMPC_U_Seq[5,4]))) + ((rB[1,4] * rMPC_Lambda[6,1]) + (rB[2,4] * rMPC_Lambda[6,2]) + (rB[3,4] * rMPC_Lambda[6,3]) + (rB[4,4] * rMPC_Lambda[6,4]) + (rB[5,4] * rMPC_Lambda[6,5]) + (rB[6,4] * rMPC_Lambda[6,6]) + (rB[7,4] * rMPC_Lambda[6,7]) + (rB[8,4] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[5,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[5,5] - rMPC_U_Seq[4,5]) - (rMPC_U_Seq[6,5] - rMPC_U_Seq[5,5]))) + ((rB[1,5] * rMPC_Lambda[6,1]) + (rB[2,5] * rMPC_Lambda[6,2]) + (rB[3,5] * rMPC_Lambda[6,3]) + (rB[4,5] * rMPC_Lambda[6,4]) + (rB[5,5] * rMPC_Lambda[6,5]) + (rB[6,5] * rMPC_Lambda[6,6]) + (rB[7,5] * rMPC_Lambda[6,7]) + (rB[8,5] * rMPC_Lambda[6,8]));
    rMPC_GradU[5,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[5,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[5,6] - rMPC_U_Seq[4,6]) - (rMPC_U_Seq[6,6] - rMPC_U_Seq[5,6]))) + ((rB[1,6] * rMPC_Lambda[6,1]) + (rB[2,6] * rMPC_Lambda[6,2]) + (rB[3,6] * rMPC_Lambda[6,3]) + (rB[4,6] * rMPC_Lambda[6,4]) + (rB[5,6] * rMPC_Lambda[6,5]) + (rB[6,6] * rMPC_Lambda[6,6]) + (rB[7,6] * rMPC_Lambda[6,7]) + (rB[8,6] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[5,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[6,1]) + (rA[2,1] * rMPC_Lambda[6,2]) + (rA[3,1] * rMPC_Lambda[6,3]) + (rA[4,1] * rMPC_Lambda[6,4]) + (rA[5,1] * rMPC_Lambda[6,5]) + (rA[6,1] * rMPC_Lambda[6,6]) + (rA[7,1] * rMPC_Lambda[6,7]) + (rA[8,1] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[5,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[6,1]) + (rA[2,2] * rMPC_Lambda[6,2]) + (rA[3,2] * rMPC_Lambda[6,3]) + (rA[4,2] * rMPC_Lambda[6,4]) + (rA[5,2] * rMPC_Lambda[6,5]) + (rA[6,2] * rMPC_Lambda[6,6]) + (rA[7,2] * rMPC_Lambda[6,7]) + (rA[8,2] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[5,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[6,1]) + (rA[2,3] * rMPC_Lambda[6,2]) + (rA[3,3] * rMPC_Lambda[6,3]) + (rA[4,3] * rMPC_Lambda[6,4]) + (rA[5,3] * rMPC_Lambda[6,5]) + (rA[6,3] * rMPC_Lambda[6,6]) + (rA[7,3] * rMPC_Lambda[6,7]) + (rA[8,3] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[5,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[6,1]) + (rA[2,4] * rMPC_Lambda[6,2]) + (rA[3,4] * rMPC_Lambda[6,3]) + (rA[4,4] * rMPC_Lambda[6,4]) + (rA[5,4] * rMPC_Lambda[6,5]) + (rA[6,4] * rMPC_Lambda[6,6]) + (rA[7,4] * rMPC_Lambda[6,7]) + (rA[8,4] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[5,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[6,1]) + (rA[2,5] * rMPC_Lambda[6,2]) + (rA[3,5] * rMPC_Lambda[6,3]) + (rA[4,5] * rMPC_Lambda[6,4]) + (rA[5,5] * rMPC_Lambda[6,5]) + (rA[6,5] * rMPC_Lambda[6,6]) + (rA[7,5] * rMPC_Lambda[6,7]) + (rA[8,5] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[5,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[6,1]) + (rA[2,6] * rMPC_Lambda[6,2]) + (rA[3,6] * rMPC_Lambda[6,3]) + (rA[4,6] * rMPC_Lambda[6,4]) + (rA[5,6] * rMPC_Lambda[6,5]) + (rA[6,6] * rMPC_Lambda[6,6]) + (rA[7,6] * rMPC_Lambda[6,7]) + (rA[8,6] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[5,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[6,1]) + (rA[2,7] * rMPC_Lambda[6,2]) + (rA[3,7] * rMPC_Lambda[6,3]) + (rA[4,7] * rMPC_Lambda[6,4]) + (rA[5,7] * rMPC_Lambda[6,5]) + (rA[6,7] * rMPC_Lambda[6,6]) + (rA[7,7] * rMPC_Lambda[6,7]) + (rA[8,7] * rMPC_Lambda[6,8]));
    rMPC_Lambda[5,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[5,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[6,1]) + (rA[2,8] * rMPC_Lambda[6,2]) + (rA[3,8] * rMPC_Lambda[6,3]) + (rA[4,8] * rMPC_Lambda[6,4]) + (rA[5,8] * rMPC_Lambda[6,5]) + (rA[6,8] * rMPC_Lambda[6,6]) + (rA[7,8] * rMPC_Lambda[6,7]) + (rA[8,8] * rMPC_Lambda[6,8]));
    (* --- Backward Adjoint Step k = 4 --- *)
    rMPC_GradU[4,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[4,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[4,1] - rMPC_U_Seq[3,1]) - (rMPC_U_Seq[5,1] - rMPC_U_Seq[4,1]))) + ((rB[1,1] * rMPC_Lambda[5,1]) + (rB[2,1] * rMPC_Lambda[5,2]) + (rB[3,1] * rMPC_Lambda[5,3]) + (rB[4,1] * rMPC_Lambda[5,4]) + (rB[5,1] * rMPC_Lambda[5,5]) + (rB[6,1] * rMPC_Lambda[5,6]) + (rB[7,1] * rMPC_Lambda[5,7]) + (rB[8,1] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[4,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[4,2] - rMPC_U_Seq[3,2]) - (rMPC_U_Seq[5,2] - rMPC_U_Seq[4,2]))) + ((rB[1,2] * rMPC_Lambda[5,1]) + (rB[2,2] * rMPC_Lambda[5,2]) + (rB[3,2] * rMPC_Lambda[5,3]) + (rB[4,2] * rMPC_Lambda[5,4]) + (rB[5,2] * rMPC_Lambda[5,5]) + (rB[6,2] * rMPC_Lambda[5,6]) + (rB[7,2] * rMPC_Lambda[5,7]) + (rB[8,2] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[4,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[4,3] - rMPC_U_Seq[3,3]) - (rMPC_U_Seq[5,3] - rMPC_U_Seq[4,3]))) + ((rB[1,3] * rMPC_Lambda[5,1]) + (rB[2,3] * rMPC_Lambda[5,2]) + (rB[3,3] * rMPC_Lambda[5,3]) + (rB[4,3] * rMPC_Lambda[5,4]) + (rB[5,3] * rMPC_Lambda[5,5]) + (rB[6,3] * rMPC_Lambda[5,6]) + (rB[7,3] * rMPC_Lambda[5,7]) + (rB[8,3] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[4,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[4,4] - rMPC_U_Seq[3,4]) - (rMPC_U_Seq[5,4] - rMPC_U_Seq[4,4]))) + ((rB[1,4] * rMPC_Lambda[5,1]) + (rB[2,4] * rMPC_Lambda[5,2]) + (rB[3,4] * rMPC_Lambda[5,3]) + (rB[4,4] * rMPC_Lambda[5,4]) + (rB[5,4] * rMPC_Lambda[5,5]) + (rB[6,4] * rMPC_Lambda[5,6]) + (rB[7,4] * rMPC_Lambda[5,7]) + (rB[8,4] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[4,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[4,5] - rMPC_U_Seq[3,5]) - (rMPC_U_Seq[5,5] - rMPC_U_Seq[4,5]))) + ((rB[1,5] * rMPC_Lambda[5,1]) + (rB[2,5] * rMPC_Lambda[5,2]) + (rB[3,5] * rMPC_Lambda[5,3]) + (rB[4,5] * rMPC_Lambda[5,4]) + (rB[5,5] * rMPC_Lambda[5,5]) + (rB[6,5] * rMPC_Lambda[5,6]) + (rB[7,5] * rMPC_Lambda[5,7]) + (rB[8,5] * rMPC_Lambda[5,8]));
    rMPC_GradU[4,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[4,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[4,6] - rMPC_U_Seq[3,6]) - (rMPC_U_Seq[5,6] - rMPC_U_Seq[4,6]))) + ((rB[1,6] * rMPC_Lambda[5,1]) + (rB[2,6] * rMPC_Lambda[5,2]) + (rB[3,6] * rMPC_Lambda[5,3]) + (rB[4,6] * rMPC_Lambda[5,4]) + (rB[5,6] * rMPC_Lambda[5,5]) + (rB[6,6] * rMPC_Lambda[5,6]) + (rB[7,6] * rMPC_Lambda[5,7]) + (rB[8,6] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[4,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[5,1]) + (rA[2,1] * rMPC_Lambda[5,2]) + (rA[3,1] * rMPC_Lambda[5,3]) + (rA[4,1] * rMPC_Lambda[5,4]) + (rA[5,1] * rMPC_Lambda[5,5]) + (rA[6,1] * rMPC_Lambda[5,6]) + (rA[7,1] * rMPC_Lambda[5,7]) + (rA[8,1] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[4,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[5,1]) + (rA[2,2] * rMPC_Lambda[5,2]) + (rA[3,2] * rMPC_Lambda[5,3]) + (rA[4,2] * rMPC_Lambda[5,4]) + (rA[5,2] * rMPC_Lambda[5,5]) + (rA[6,2] * rMPC_Lambda[5,6]) + (rA[7,2] * rMPC_Lambda[5,7]) + (rA[8,2] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[4,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[5,1]) + (rA[2,3] * rMPC_Lambda[5,2]) + (rA[3,3] * rMPC_Lambda[5,3]) + (rA[4,3] * rMPC_Lambda[5,4]) + (rA[5,3] * rMPC_Lambda[5,5]) + (rA[6,3] * rMPC_Lambda[5,6]) + (rA[7,3] * rMPC_Lambda[5,7]) + (rA[8,3] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[4,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[5,1]) + (rA[2,4] * rMPC_Lambda[5,2]) + (rA[3,4] * rMPC_Lambda[5,3]) + (rA[4,4] * rMPC_Lambda[5,4]) + (rA[5,4] * rMPC_Lambda[5,5]) + (rA[6,4] * rMPC_Lambda[5,6]) + (rA[7,4] * rMPC_Lambda[5,7]) + (rA[8,4] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[4,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[5,1]) + (rA[2,5] * rMPC_Lambda[5,2]) + (rA[3,5] * rMPC_Lambda[5,3]) + (rA[4,5] * rMPC_Lambda[5,4]) + (rA[5,5] * rMPC_Lambda[5,5]) + (rA[6,5] * rMPC_Lambda[5,6]) + (rA[7,5] * rMPC_Lambda[5,7]) + (rA[8,5] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[4,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[5,1]) + (rA[2,6] * rMPC_Lambda[5,2]) + (rA[3,6] * rMPC_Lambda[5,3]) + (rA[4,6] * rMPC_Lambda[5,4]) + (rA[5,6] * rMPC_Lambda[5,5]) + (rA[6,6] * rMPC_Lambda[5,6]) + (rA[7,6] * rMPC_Lambda[5,7]) + (rA[8,6] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[4,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[5,1]) + (rA[2,7] * rMPC_Lambda[5,2]) + (rA[3,7] * rMPC_Lambda[5,3]) + (rA[4,7] * rMPC_Lambda[5,4]) + (rA[5,7] * rMPC_Lambda[5,5]) + (rA[6,7] * rMPC_Lambda[5,6]) + (rA[7,7] * rMPC_Lambda[5,7]) + (rA[8,7] * rMPC_Lambda[5,8]));
    rMPC_Lambda[4,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[4,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[5,1]) + (rA[2,8] * rMPC_Lambda[5,2]) + (rA[3,8] * rMPC_Lambda[5,3]) + (rA[4,8] * rMPC_Lambda[5,4]) + (rA[5,8] * rMPC_Lambda[5,5]) + (rA[6,8] * rMPC_Lambda[5,6]) + (rA[7,8] * rMPC_Lambda[5,7]) + (rA[8,8] * rMPC_Lambda[5,8]));
    (* --- Backward Adjoint Step k = 3 --- *)
    rMPC_GradU[3,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[3,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[3,1] - rMPC_U_Seq[2,1]) - (rMPC_U_Seq[4,1] - rMPC_U_Seq[3,1]))) + ((rB[1,1] * rMPC_Lambda[4,1]) + (rB[2,1] * rMPC_Lambda[4,2]) + (rB[3,1] * rMPC_Lambda[4,3]) + (rB[4,1] * rMPC_Lambda[4,4]) + (rB[5,1] * rMPC_Lambda[4,5]) + (rB[6,1] * rMPC_Lambda[4,6]) + (rB[7,1] * rMPC_Lambda[4,7]) + (rB[8,1] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[3,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[3,2] - rMPC_U_Seq[2,2]) - (rMPC_U_Seq[4,2] - rMPC_U_Seq[3,2]))) + ((rB[1,2] * rMPC_Lambda[4,1]) + (rB[2,2] * rMPC_Lambda[4,2]) + (rB[3,2] * rMPC_Lambda[4,3]) + (rB[4,2] * rMPC_Lambda[4,4]) + (rB[5,2] * rMPC_Lambda[4,5]) + (rB[6,2] * rMPC_Lambda[4,6]) + (rB[7,2] * rMPC_Lambda[4,7]) + (rB[8,2] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[3,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[3,3] - rMPC_U_Seq[2,3]) - (rMPC_U_Seq[4,3] - rMPC_U_Seq[3,3]))) + ((rB[1,3] * rMPC_Lambda[4,1]) + (rB[2,3] * rMPC_Lambda[4,2]) + (rB[3,3] * rMPC_Lambda[4,3]) + (rB[4,3] * rMPC_Lambda[4,4]) + (rB[5,3] * rMPC_Lambda[4,5]) + (rB[6,3] * rMPC_Lambda[4,6]) + (rB[7,3] * rMPC_Lambda[4,7]) + (rB[8,3] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[3,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[3,4] - rMPC_U_Seq[2,4]) - (rMPC_U_Seq[4,4] - rMPC_U_Seq[3,4]))) + ((rB[1,4] * rMPC_Lambda[4,1]) + (rB[2,4] * rMPC_Lambda[4,2]) + (rB[3,4] * rMPC_Lambda[4,3]) + (rB[4,4] * rMPC_Lambda[4,4]) + (rB[5,4] * rMPC_Lambda[4,5]) + (rB[6,4] * rMPC_Lambda[4,6]) + (rB[7,4] * rMPC_Lambda[4,7]) + (rB[8,4] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[3,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[3,5] - rMPC_U_Seq[2,5]) - (rMPC_U_Seq[4,5] - rMPC_U_Seq[3,5]))) + ((rB[1,5] * rMPC_Lambda[4,1]) + (rB[2,5] * rMPC_Lambda[4,2]) + (rB[3,5] * rMPC_Lambda[4,3]) + (rB[4,5] * rMPC_Lambda[4,4]) + (rB[5,5] * rMPC_Lambda[4,5]) + (rB[6,5] * rMPC_Lambda[4,6]) + (rB[7,5] * rMPC_Lambda[4,7]) + (rB[8,5] * rMPC_Lambda[4,8]));
    rMPC_GradU[3,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[3,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[3,6] - rMPC_U_Seq[2,6]) - (rMPC_U_Seq[4,6] - rMPC_U_Seq[3,6]))) + ((rB[1,6] * rMPC_Lambda[4,1]) + (rB[2,6] * rMPC_Lambda[4,2]) + (rB[3,6] * rMPC_Lambda[4,3]) + (rB[4,6] * rMPC_Lambda[4,4]) + (rB[5,6] * rMPC_Lambda[4,5]) + (rB[6,6] * rMPC_Lambda[4,6]) + (rB[7,6] * rMPC_Lambda[4,7]) + (rB[8,6] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[3,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[4,1]) + (rA[2,1] * rMPC_Lambda[4,2]) + (rA[3,1] * rMPC_Lambda[4,3]) + (rA[4,1] * rMPC_Lambda[4,4]) + (rA[5,1] * rMPC_Lambda[4,5]) + (rA[6,1] * rMPC_Lambda[4,6]) + (rA[7,1] * rMPC_Lambda[4,7]) + (rA[8,1] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[3,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[4,1]) + (rA[2,2] * rMPC_Lambda[4,2]) + (rA[3,2] * rMPC_Lambda[4,3]) + (rA[4,2] * rMPC_Lambda[4,4]) + (rA[5,2] * rMPC_Lambda[4,5]) + (rA[6,2] * rMPC_Lambda[4,6]) + (rA[7,2] * rMPC_Lambda[4,7]) + (rA[8,2] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[3,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[4,1]) + (rA[2,3] * rMPC_Lambda[4,2]) + (rA[3,3] * rMPC_Lambda[4,3]) + (rA[4,3] * rMPC_Lambda[4,4]) + (rA[5,3] * rMPC_Lambda[4,5]) + (rA[6,3] * rMPC_Lambda[4,6]) + (rA[7,3] * rMPC_Lambda[4,7]) + (rA[8,3] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[3,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[4,1]) + (rA[2,4] * rMPC_Lambda[4,2]) + (rA[3,4] * rMPC_Lambda[4,3]) + (rA[4,4] * rMPC_Lambda[4,4]) + (rA[5,4] * rMPC_Lambda[4,5]) + (rA[6,4] * rMPC_Lambda[4,6]) + (rA[7,4] * rMPC_Lambda[4,7]) + (rA[8,4] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[3,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[4,1]) + (rA[2,5] * rMPC_Lambda[4,2]) + (rA[3,5] * rMPC_Lambda[4,3]) + (rA[4,5] * rMPC_Lambda[4,4]) + (rA[5,5] * rMPC_Lambda[4,5]) + (rA[6,5] * rMPC_Lambda[4,6]) + (rA[7,5] * rMPC_Lambda[4,7]) + (rA[8,5] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[3,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[4,1]) + (rA[2,6] * rMPC_Lambda[4,2]) + (rA[3,6] * rMPC_Lambda[4,3]) + (rA[4,6] * rMPC_Lambda[4,4]) + (rA[5,6] * rMPC_Lambda[4,5]) + (rA[6,6] * rMPC_Lambda[4,6]) + (rA[7,6] * rMPC_Lambda[4,7]) + (rA[8,6] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[3,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[4,1]) + (rA[2,7] * rMPC_Lambda[4,2]) + (rA[3,7] * rMPC_Lambda[4,3]) + (rA[4,7] * rMPC_Lambda[4,4]) + (rA[5,7] * rMPC_Lambda[4,5]) + (rA[6,7] * rMPC_Lambda[4,6]) + (rA[7,7] * rMPC_Lambda[4,7]) + (rA[8,7] * rMPC_Lambda[4,8]));
    rMPC_Lambda[3,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[3,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[4,1]) + (rA[2,8] * rMPC_Lambda[4,2]) + (rA[3,8] * rMPC_Lambda[4,3]) + (rA[4,8] * rMPC_Lambda[4,4]) + (rA[5,8] * rMPC_Lambda[4,5]) + (rA[6,8] * rMPC_Lambda[4,6]) + (rA[7,8] * rMPC_Lambda[4,7]) + (rA[8,8] * rMPC_Lambda[4,8]));
    (* --- Backward Adjoint Step k = 2 --- *)
    rMPC_GradU[2,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[2,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[2,1] - rMPC_U_Seq[1,1]) - (rMPC_U_Seq[3,1] - rMPC_U_Seq[2,1]))) + ((rB[1,1] * rMPC_Lambda[3,1]) + (rB[2,1] * rMPC_Lambda[3,2]) + (rB[3,1] * rMPC_Lambda[3,3]) + (rB[4,1] * rMPC_Lambda[3,4]) + (rB[5,1] * rMPC_Lambda[3,5]) + (rB[6,1] * rMPC_Lambda[3,6]) + (rB[7,1] * rMPC_Lambda[3,7]) + (rB[8,1] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[2,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[2,2] - rMPC_U_Seq[1,2]) - (rMPC_U_Seq[3,2] - rMPC_U_Seq[2,2]))) + ((rB[1,2] * rMPC_Lambda[3,1]) + (rB[2,2] * rMPC_Lambda[3,2]) + (rB[3,2] * rMPC_Lambda[3,3]) + (rB[4,2] * rMPC_Lambda[3,4]) + (rB[5,2] * rMPC_Lambda[3,5]) + (rB[6,2] * rMPC_Lambda[3,6]) + (rB[7,2] * rMPC_Lambda[3,7]) + (rB[8,2] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[2,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[2,3] - rMPC_U_Seq[1,3]) - (rMPC_U_Seq[3,3] - rMPC_U_Seq[2,3]))) + ((rB[1,3] * rMPC_Lambda[3,1]) + (rB[2,3] * rMPC_Lambda[3,2]) + (rB[3,3] * rMPC_Lambda[3,3]) + (rB[4,3] * rMPC_Lambda[3,4]) + (rB[5,3] * rMPC_Lambda[3,5]) + (rB[6,3] * rMPC_Lambda[3,6]) + (rB[7,3] * rMPC_Lambda[3,7]) + (rB[8,3] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[2,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[2,4] - rMPC_U_Seq[1,4]) - (rMPC_U_Seq[3,4] - rMPC_U_Seq[2,4]))) + ((rB[1,4] * rMPC_Lambda[3,1]) + (rB[2,4] * rMPC_Lambda[3,2]) + (rB[3,4] * rMPC_Lambda[3,3]) + (rB[4,4] * rMPC_Lambda[3,4]) + (rB[5,4] * rMPC_Lambda[3,5]) + (rB[6,4] * rMPC_Lambda[3,6]) + (rB[7,4] * rMPC_Lambda[3,7]) + (rB[8,4] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[2,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[2,5] - rMPC_U_Seq[1,5]) - (rMPC_U_Seq[3,5] - rMPC_U_Seq[2,5]))) + ((rB[1,5] * rMPC_Lambda[3,1]) + (rB[2,5] * rMPC_Lambda[3,2]) + (rB[3,5] * rMPC_Lambda[3,3]) + (rB[4,5] * rMPC_Lambda[3,4]) + (rB[5,5] * rMPC_Lambda[3,5]) + (rB[6,5] * rMPC_Lambda[3,6]) + (rB[7,5] * rMPC_Lambda[3,7]) + (rB[8,5] * rMPC_Lambda[3,8]));
    rMPC_GradU[2,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[2,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[2,6] - rMPC_U_Seq[1,6]) - (rMPC_U_Seq[3,6] - rMPC_U_Seq[2,6]))) + ((rB[1,6] * rMPC_Lambda[3,1]) + (rB[2,6] * rMPC_Lambda[3,2]) + (rB[3,6] * rMPC_Lambda[3,3]) + (rB[4,6] * rMPC_Lambda[3,4]) + (rB[5,6] * rMPC_Lambda[3,5]) + (rB[6,6] * rMPC_Lambda[3,6]) + (rB[7,6] * rMPC_Lambda[3,7]) + (rB[8,6] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[2,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[3,1]) + (rA[2,1] * rMPC_Lambda[3,2]) + (rA[3,1] * rMPC_Lambda[3,3]) + (rA[4,1] * rMPC_Lambda[3,4]) + (rA[5,1] * rMPC_Lambda[3,5]) + (rA[6,1] * rMPC_Lambda[3,6]) + (rA[7,1] * rMPC_Lambda[3,7]) + (rA[8,1] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[2,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[3,1]) + (rA[2,2] * rMPC_Lambda[3,2]) + (rA[3,2] * rMPC_Lambda[3,3]) + (rA[4,2] * rMPC_Lambda[3,4]) + (rA[5,2] * rMPC_Lambda[3,5]) + (rA[6,2] * rMPC_Lambda[3,6]) + (rA[7,2] * rMPC_Lambda[3,7]) + (rA[8,2] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[2,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[3,1]) + (rA[2,3] * rMPC_Lambda[3,2]) + (rA[3,3] * rMPC_Lambda[3,3]) + (rA[4,3] * rMPC_Lambda[3,4]) + (rA[5,3] * rMPC_Lambda[3,5]) + (rA[6,3] * rMPC_Lambda[3,6]) + (rA[7,3] * rMPC_Lambda[3,7]) + (rA[8,3] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[2,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[3,1]) + (rA[2,4] * rMPC_Lambda[3,2]) + (rA[3,4] * rMPC_Lambda[3,3]) + (rA[4,4] * rMPC_Lambda[3,4]) + (rA[5,4] * rMPC_Lambda[3,5]) + (rA[6,4] * rMPC_Lambda[3,6]) + (rA[7,4] * rMPC_Lambda[3,7]) + (rA[8,4] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[2,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[3,1]) + (rA[2,5] * rMPC_Lambda[3,2]) + (rA[3,5] * rMPC_Lambda[3,3]) + (rA[4,5] * rMPC_Lambda[3,4]) + (rA[5,5] * rMPC_Lambda[3,5]) + (rA[6,5] * rMPC_Lambda[3,6]) + (rA[7,5] * rMPC_Lambda[3,7]) + (rA[8,5] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[2,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[3,1]) + (rA[2,6] * rMPC_Lambda[3,2]) + (rA[3,6] * rMPC_Lambda[3,3]) + (rA[4,6] * rMPC_Lambda[3,4]) + (rA[5,6] * rMPC_Lambda[3,5]) + (rA[6,6] * rMPC_Lambda[3,6]) + (rA[7,6] * rMPC_Lambda[3,7]) + (rA[8,6] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[2,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[3,1]) + (rA[2,7] * rMPC_Lambda[3,2]) + (rA[3,7] * rMPC_Lambda[3,3]) + (rA[4,7] * rMPC_Lambda[3,4]) + (rA[5,7] * rMPC_Lambda[3,5]) + (rA[6,7] * rMPC_Lambda[3,6]) + (rA[7,7] * rMPC_Lambda[3,7]) + (rA[8,7] * rMPC_Lambda[3,8]));
    rMPC_Lambda[2,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[2,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[3,1]) + (rA[2,8] * rMPC_Lambda[3,2]) + (rA[3,8] * rMPC_Lambda[3,3]) + (rA[4,8] * rMPC_Lambda[3,4]) + (rA[5,8] * rMPC_Lambda[3,5]) + (rA[6,8] * rMPC_Lambda[3,6]) + (rA[7,8] * rMPC_Lambda[3,7]) + (rA[8,8] * rMPC_Lambda[3,8]));
    (* --- Backward Adjoint Step k = 1 --- *)
    rMPC_GradU[1,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[1,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[1,1] - rMPC_U_Seq[0,1]) - (rMPC_U_Seq[2,1] - rMPC_U_Seq[1,1]))) + ((rB[1,1] * rMPC_Lambda[2,1]) + (rB[2,1] * rMPC_Lambda[2,2]) + (rB[3,1] * rMPC_Lambda[2,3]) + (rB[4,1] * rMPC_Lambda[2,4]) + (rB[5,1] * rMPC_Lambda[2,5]) + (rB[6,1] * rMPC_Lambda[2,6]) + (rB[7,1] * rMPC_Lambda[2,7]) + (rB[8,1] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[1,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[1,2] - rMPC_U_Seq[0,2]) - (rMPC_U_Seq[2,2] - rMPC_U_Seq[1,2]))) + ((rB[1,2] * rMPC_Lambda[2,1]) + (rB[2,2] * rMPC_Lambda[2,2]) + (rB[3,2] * rMPC_Lambda[2,3]) + (rB[4,2] * rMPC_Lambda[2,4]) + (rB[5,2] * rMPC_Lambda[2,5]) + (rB[6,2] * rMPC_Lambda[2,6]) + (rB[7,2] * rMPC_Lambda[2,7]) + (rB[8,2] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[1,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[1,3] - rMPC_U_Seq[0,3]) - (rMPC_U_Seq[2,3] - rMPC_U_Seq[1,3]))) + ((rB[1,3] * rMPC_Lambda[2,1]) + (rB[2,3] * rMPC_Lambda[2,2]) + (rB[3,3] * rMPC_Lambda[2,3]) + (rB[4,3] * rMPC_Lambda[2,4]) + (rB[5,3] * rMPC_Lambda[2,5]) + (rB[6,3] * rMPC_Lambda[2,6]) + (rB[7,3] * rMPC_Lambda[2,7]) + (rB[8,3] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[1,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[1,4] - rMPC_U_Seq[0,4]) - (rMPC_U_Seq[2,4] - rMPC_U_Seq[1,4]))) + ((rB[1,4] * rMPC_Lambda[2,1]) + (rB[2,4] * rMPC_Lambda[2,2]) + (rB[3,4] * rMPC_Lambda[2,3]) + (rB[4,4] * rMPC_Lambda[2,4]) + (rB[5,4] * rMPC_Lambda[2,5]) + (rB[6,4] * rMPC_Lambda[2,6]) + (rB[7,4] * rMPC_Lambda[2,7]) + (rB[8,4] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[1,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[1,5] - rMPC_U_Seq[0,5]) - (rMPC_U_Seq[2,5] - rMPC_U_Seq[1,5]))) + ((rB[1,5] * rMPC_Lambda[2,1]) + (rB[2,5] * rMPC_Lambda[2,2]) + (rB[3,5] * rMPC_Lambda[2,3]) + (rB[4,5] * rMPC_Lambda[2,4]) + (rB[5,5] * rMPC_Lambda[2,5]) + (rB[6,5] * rMPC_Lambda[2,6]) + (rB[7,5] * rMPC_Lambda[2,7]) + (rB[8,5] * rMPC_Lambda[2,8]));
    rMPC_GradU[1,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[1,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[1,6] - rMPC_U_Seq[0,6]) - (rMPC_U_Seq[2,6] - rMPC_U_Seq[1,6]))) + ((rB[1,6] * rMPC_Lambda[2,1]) + (rB[2,6] * rMPC_Lambda[2,2]) + (rB[3,6] * rMPC_Lambda[2,3]) + (rB[4,6] * rMPC_Lambda[2,4]) + (rB[5,6] * rMPC_Lambda[2,5]) + (rB[6,6] * rMPC_Lambda[2,6]) + (rB[7,6] * rMPC_Lambda[2,7]) + (rB[8,6] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,1] := (2.0 * rMPC_Q[1] * (rMPC_X_Pred[1,1] - rX_Ref[1])) + ((rA[1,1] * rMPC_Lambda[2,1]) + (rA[2,1] * rMPC_Lambda[2,2]) + (rA[3,1] * rMPC_Lambda[2,3]) + (rA[4,1] * rMPC_Lambda[2,4]) + (rA[5,1] * rMPC_Lambda[2,5]) + (rA[6,1] * rMPC_Lambda[2,6]) + (rA[7,1] * rMPC_Lambda[2,7]) + (rA[8,1] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,2] := (2.0 * rMPC_Q[2] * (rMPC_X_Pred[1,2] - rX_Ref[2])) + ((rA[1,2] * rMPC_Lambda[2,1]) + (rA[2,2] * rMPC_Lambda[2,2]) + (rA[3,2] * rMPC_Lambda[2,3]) + (rA[4,2] * rMPC_Lambda[2,4]) + (rA[5,2] * rMPC_Lambda[2,5]) + (rA[6,2] * rMPC_Lambda[2,6]) + (rA[7,2] * rMPC_Lambda[2,7]) + (rA[8,2] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,3] := (2.0 * rMPC_Q[3] * (rMPC_X_Pred[1,3] - rX_Ref[3])) + ((rA[1,3] * rMPC_Lambda[2,1]) + (rA[2,3] * rMPC_Lambda[2,2]) + (rA[3,3] * rMPC_Lambda[2,3]) + (rA[4,3] * rMPC_Lambda[2,4]) + (rA[5,3] * rMPC_Lambda[2,5]) + (rA[6,3] * rMPC_Lambda[2,6]) + (rA[7,3] * rMPC_Lambda[2,7]) + (rA[8,3] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,4] := (2.0 * rMPC_Q[4] * (rMPC_X_Pred[1,4] - rX_Ref[4])) + ((rA[1,4] * rMPC_Lambda[2,1]) + (rA[2,4] * rMPC_Lambda[2,2]) + (rA[3,4] * rMPC_Lambda[2,3]) + (rA[4,4] * rMPC_Lambda[2,4]) + (rA[5,4] * rMPC_Lambda[2,5]) + (rA[6,4] * rMPC_Lambda[2,6]) + (rA[7,4] * rMPC_Lambda[2,7]) + (rA[8,4] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,5] := (2.0 * rMPC_Q[5] * (rMPC_X_Pred[1,5] - rX_Ref[5])) + ((rA[1,5] * rMPC_Lambda[2,1]) + (rA[2,5] * rMPC_Lambda[2,2]) + (rA[3,5] * rMPC_Lambda[2,3]) + (rA[4,5] * rMPC_Lambda[2,4]) + (rA[5,5] * rMPC_Lambda[2,5]) + (rA[6,5] * rMPC_Lambda[2,6]) + (rA[7,5] * rMPC_Lambda[2,7]) + (rA[8,5] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,6] := (2.0 * rMPC_Q[6] * (rMPC_X_Pred[1,6] - rX_Ref[6])) + ((rA[1,6] * rMPC_Lambda[2,1]) + (rA[2,6] * rMPC_Lambda[2,2]) + (rA[3,6] * rMPC_Lambda[2,3]) + (rA[4,6] * rMPC_Lambda[2,4]) + (rA[5,6] * rMPC_Lambda[2,5]) + (rA[6,6] * rMPC_Lambda[2,6]) + (rA[7,6] * rMPC_Lambda[2,7]) + (rA[8,6] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,7] := (2.0 * rMPC_Q[7] * (rMPC_X_Pred[1,7] - rX_Ref[7])) + ((rA[1,7] * rMPC_Lambda[2,1]) + (rA[2,7] * rMPC_Lambda[2,2]) + (rA[3,7] * rMPC_Lambda[2,3]) + (rA[4,7] * rMPC_Lambda[2,4]) + (rA[5,7] * rMPC_Lambda[2,5]) + (rA[6,7] * rMPC_Lambda[2,6]) + (rA[7,7] * rMPC_Lambda[2,7]) + (rA[8,7] * rMPC_Lambda[2,8]));
    rMPC_Lambda[1,8] := (2.0 * rMPC_Q[8] * (rMPC_X_Pred[1,8] - rX_Ref[8])) + ((rA[1,8] * rMPC_Lambda[2,1]) + (rA[2,8] * rMPC_Lambda[2,2]) + (rA[3,8] * rMPC_Lambda[2,3]) + (rA[4,8] * rMPC_Lambda[2,4]) + (rA[5,8] * rMPC_Lambda[2,5]) + (rA[6,8] * rMPC_Lambda[2,6]) + (rA[7,8] * rMPC_Lambda[2,7]) + (rA[8,8] * rMPC_Lambda[2,8]));
    (* --- Backward Adjoint Step k = 0 --- *)
    rMPC_GradU[0,1] := (2.0 * rMPC_R[1] * (rMPC_U_Seq[0,1] - rU_Ref[1])) + (2.0 * rMPC_R_Delta[1] * ((rMPC_U_Seq[0,1] - rU_Applied[1]) - (rMPC_U_Seq[1,1] - rMPC_U_Seq[0,1]))) + ((rB[1,1] * rMPC_Lambda[1,1]) + (rB[2,1] * rMPC_Lambda[1,2]) + (rB[3,1] * rMPC_Lambda[1,3]) + (rB[4,1] * rMPC_Lambda[1,4]) + (rB[5,1] * rMPC_Lambda[1,5]) + (rB[6,1] * rMPC_Lambda[1,6]) + (rB[7,1] * rMPC_Lambda[1,7]) + (rB[8,1] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,2] := (2.0 * rMPC_R[2] * (rMPC_U_Seq[0,2] - rU_Ref[2])) + (2.0 * rMPC_R_Delta[2] * ((rMPC_U_Seq[0,2] - rU_Applied[2]) - (rMPC_U_Seq[1,2] - rMPC_U_Seq[0,2]))) + ((rB[1,2] * rMPC_Lambda[1,1]) + (rB[2,2] * rMPC_Lambda[1,2]) + (rB[3,2] * rMPC_Lambda[1,3]) + (rB[4,2] * rMPC_Lambda[1,4]) + (rB[5,2] * rMPC_Lambda[1,5]) + (rB[6,2] * rMPC_Lambda[1,6]) + (rB[7,2] * rMPC_Lambda[1,7]) + (rB[8,2] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,3] := (2.0 * rMPC_R[3] * (rMPC_U_Seq[0,3] - rU_Ref[3])) + (2.0 * rMPC_R_Delta[3] * ((rMPC_U_Seq[0,3] - rU_Applied[3]) - (rMPC_U_Seq[1,3] - rMPC_U_Seq[0,3]))) + ((rB[1,3] * rMPC_Lambda[1,1]) + (rB[2,3] * rMPC_Lambda[1,2]) + (rB[3,3] * rMPC_Lambda[1,3]) + (rB[4,3] * rMPC_Lambda[1,4]) + (rB[5,3] * rMPC_Lambda[1,5]) + (rB[6,3] * rMPC_Lambda[1,6]) + (rB[7,3] * rMPC_Lambda[1,7]) + (rB[8,3] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,4] := (2.0 * rMPC_R[4] * (rMPC_U_Seq[0,4] - rU_Ref[4])) + (2.0 * rMPC_R_Delta[4] * ((rMPC_U_Seq[0,4] - rU_Applied[4]) - (rMPC_U_Seq[1,4] - rMPC_U_Seq[0,4]))) + ((rB[1,4] * rMPC_Lambda[1,1]) + (rB[2,4] * rMPC_Lambda[1,2]) + (rB[3,4] * rMPC_Lambda[1,3]) + (rB[4,4] * rMPC_Lambda[1,4]) + (rB[5,4] * rMPC_Lambda[1,5]) + (rB[6,4] * rMPC_Lambda[1,6]) + (rB[7,4] * rMPC_Lambda[1,7]) + (rB[8,4] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,5] := (2.0 * rMPC_R[5] * (rMPC_U_Seq[0,5] - rU_Ref[5])) + (2.0 * rMPC_R_Delta[5] * ((rMPC_U_Seq[0,5] - rU_Applied[5]) - (rMPC_U_Seq[1,5] - rMPC_U_Seq[0,5]))) + ((rB[1,5] * rMPC_Lambda[1,1]) + (rB[2,5] * rMPC_Lambda[1,2]) + (rB[3,5] * rMPC_Lambda[1,3]) + (rB[4,5] * rMPC_Lambda[1,4]) + (rB[5,5] * rMPC_Lambda[1,5]) + (rB[6,5] * rMPC_Lambda[1,6]) + (rB[7,5] * rMPC_Lambda[1,7]) + (rB[8,5] * rMPC_Lambda[1,8]));
    rMPC_GradU[0,6] := (2.0 * rMPC_R[6] * (rMPC_U_Seq[0,6] - rU_Ref[6])) + (2.0 * rMPC_R_Delta[6] * ((rMPC_U_Seq[0,6] - rU_Applied[6]) - (rMPC_U_Seq[1,6] - rMPC_U_Seq[0,6]))) + ((rB[1,6] * rMPC_Lambda[1,1]) + (rB[2,6] * rMPC_Lambda[1,2]) + (rB[3,6] * rMPC_Lambda[1,3]) + (rB[4,6] * rMPC_Lambda[1,4]) + (rB[5,6] * rMPC_Lambda[1,5]) + (rB[6,6] * rMPC_Lambda[1,6]) + (rB[7,6] * rMPC_Lambda[1,7]) + (rB[8,6] * rMPC_Lambda[1,8]));

    (* 3. Projected Gradient Descent Update & Box Saturation [u_min, u_max] *)
    rTmpVal := rMPC_U_Seq[0,1] - (rMPC_StepAlpha * rMPC_GradU[0,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[0,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[0,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[0,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,2] - (rMPC_StepAlpha * rMPC_GradU[0,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[0,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[0,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[0,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,3] - (rMPC_StepAlpha * rMPC_GradU[0,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[0,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[0,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[0,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,4] - (rMPC_StepAlpha * rMPC_GradU[0,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[0,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[0,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[0,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,5] - (rMPC_StepAlpha * rMPC_GradU[0,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[0,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[0,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[0,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[0,6] - (rMPC_StepAlpha * rMPC_GradU[0,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[0,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[0,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[0,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,1] - (rMPC_StepAlpha * rMPC_GradU[1,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[1,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[1,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[1,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,2] - (rMPC_StepAlpha * rMPC_GradU[1,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[1,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[1,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[1,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,3] - (rMPC_StepAlpha * rMPC_GradU[1,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[1,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[1,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[1,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,4] - (rMPC_StepAlpha * rMPC_GradU[1,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[1,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[1,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[1,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,5] - (rMPC_StepAlpha * rMPC_GradU[1,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[1,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[1,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[1,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[1,6] - (rMPC_StepAlpha * rMPC_GradU[1,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[1,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[1,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[1,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,1] - (rMPC_StepAlpha * rMPC_GradU[2,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[2,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[2,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[2,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,2] - (rMPC_StepAlpha * rMPC_GradU[2,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[2,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[2,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[2,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,3] - (rMPC_StepAlpha * rMPC_GradU[2,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[2,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[2,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[2,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,4] - (rMPC_StepAlpha * rMPC_GradU[2,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[2,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[2,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[2,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,5] - (rMPC_StepAlpha * rMPC_GradU[2,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[2,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[2,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[2,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[2,6] - (rMPC_StepAlpha * rMPC_GradU[2,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[2,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[2,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[2,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,1] - (rMPC_StepAlpha * rMPC_GradU[3,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[3,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[3,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[3,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,2] - (rMPC_StepAlpha * rMPC_GradU[3,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[3,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[3,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[3,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,3] - (rMPC_StepAlpha * rMPC_GradU[3,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[3,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[3,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[3,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,4] - (rMPC_StepAlpha * rMPC_GradU[3,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[3,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[3,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[3,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,5] - (rMPC_StepAlpha * rMPC_GradU[3,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[3,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[3,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[3,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[3,6] - (rMPC_StepAlpha * rMPC_GradU[3,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[3,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[3,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[3,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,1] - (rMPC_StepAlpha * rMPC_GradU[4,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[4,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[4,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[4,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,2] - (rMPC_StepAlpha * rMPC_GradU[4,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[4,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[4,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[4,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,3] - (rMPC_StepAlpha * rMPC_GradU[4,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[4,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[4,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[4,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,4] - (rMPC_StepAlpha * rMPC_GradU[4,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[4,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[4,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[4,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,5] - (rMPC_StepAlpha * rMPC_GradU[4,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[4,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[4,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[4,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[4,6] - (rMPC_StepAlpha * rMPC_GradU[4,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[4,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[4,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[4,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,1] - (rMPC_StepAlpha * rMPC_GradU[5,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[5,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[5,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[5,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,2] - (rMPC_StepAlpha * rMPC_GradU[5,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[5,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[5,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[5,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,3] - (rMPC_StepAlpha * rMPC_GradU[5,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[5,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[5,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[5,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,4] - (rMPC_StepAlpha * rMPC_GradU[5,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[5,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[5,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[5,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,5] - (rMPC_StepAlpha * rMPC_GradU[5,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[5,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[5,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[5,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[5,6] - (rMPC_StepAlpha * rMPC_GradU[5,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[5,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[5,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[5,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,1] - (rMPC_StepAlpha * rMPC_GradU[6,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[6,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[6,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[6,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,2] - (rMPC_StepAlpha * rMPC_GradU[6,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[6,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[6,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[6,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,3] - (rMPC_StepAlpha * rMPC_GradU[6,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[6,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[6,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[6,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,4] - (rMPC_StepAlpha * rMPC_GradU[6,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[6,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[6,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[6,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,5] - (rMPC_StepAlpha * rMPC_GradU[6,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[6,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[6,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[6,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[6,6] - (rMPC_StepAlpha * rMPC_GradU[6,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[6,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[6,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[6,6] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,1] - (rMPC_StepAlpha * rMPC_GradU[7,1]);
    IF rTmpVal < rMPC_U_Min[1] THEN rMPC_U_Seq[7,1] := rMPC_U_Min[1]; ELSIF rTmpVal > rMPC_U_Max[1] THEN rMPC_U_Seq[7,1] := rMPC_U_Max[1]; ELSE rMPC_U_Seq[7,1] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,2] - (rMPC_StepAlpha * rMPC_GradU[7,2]);
    IF rTmpVal < rMPC_U_Min[2] THEN rMPC_U_Seq[7,2] := rMPC_U_Min[2]; ELSIF rTmpVal > rMPC_U_Max[2] THEN rMPC_U_Seq[7,2] := rMPC_U_Max[2]; ELSE rMPC_U_Seq[7,2] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,3] - (rMPC_StepAlpha * rMPC_GradU[7,3]);
    IF rTmpVal < rMPC_U_Min[3] THEN rMPC_U_Seq[7,3] := rMPC_U_Min[3]; ELSIF rTmpVal > rMPC_U_Max[3] THEN rMPC_U_Seq[7,3] := rMPC_U_Max[3]; ELSE rMPC_U_Seq[7,3] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,4] - (rMPC_StepAlpha * rMPC_GradU[7,4]);
    IF rTmpVal < rMPC_U_Min[4] THEN rMPC_U_Seq[7,4] := rMPC_U_Min[4]; ELSIF rTmpVal > rMPC_U_Max[4] THEN rMPC_U_Seq[7,4] := rMPC_U_Max[4]; ELSE rMPC_U_Seq[7,4] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,5] - (rMPC_StepAlpha * rMPC_GradU[7,5]);
    IF rTmpVal < rMPC_U_Min[5] THEN rMPC_U_Seq[7,5] := rMPC_U_Min[5]; ELSIF rTmpVal > rMPC_U_Max[5] THEN rMPC_U_Seq[7,5] := rMPC_U_Max[5]; ELSE rMPC_U_Seq[7,5] := rTmpVal; END_IF;
    rTmpVal := rMPC_U_Seq[7,6] - (rMPC_StepAlpha * rMPC_GradU[7,6]);
    IF rTmpVal < rMPC_U_Min[6] THEN rMPC_U_Seq[7,6] := rMPC_U_Min[6]; ELSIF rTmpVal > rMPC_U_Max[6] THEN rMPC_U_Seq[7,6] := rMPC_U_Max[6]; ELSE rMPC_U_Seq[7,6] := rTmpVal; END_IF;

END_IF;

(* --- Step 3.4: Actuator Slew-Rate Limiter & Bumpless Manual Override --- *)
IF bManualOverrideMPC THEN
    rTmpVal := rMan_CV102_PreheatSteam_pct;
ELSE
    rTmpVal := rMPC_U_Seq[0, 1];
END_IF;
IF (rTmpVal - rAO_CV102_PreheatSteam_pct) > rMPC_SlewMax[1] THEN
    rAO_CV102_PreheatSteam_pct := rAO_CV102_PreheatSteam_pct + rMPC_SlewMax[1];
ELSIF (rAO_CV102_PreheatSteam_pct - rTmpVal) > rMPC_SlewMax[1] THEN
    rAO_CV102_PreheatSteam_pct := rAO_CV102_PreheatSteam_pct - rMPC_SlewMax[1];
ELSE
    rAO_CV102_PreheatSteam_pct := rTmpVal;
END_IF;
IF rAO_CV102_PreheatSteam_pct < rMPC_U_Min[1] THEN rAO_CV102_PreheatSteam_pct := rMPC_U_Min[1]; ELSIF rAO_CV102_PreheatSteam_pct > rMPC_U_Max[1] THEN rAO_CV102_PreheatSteam_pct := rMPC_U_Max[1]; END_IF;
IF bManualOverrideMPC THEN
    rTmpVal := rMan_CV201_DSI_Steam_pct;
ELSE
    rTmpVal := rMPC_U_Seq[0, 2];
END_IF;
IF (rTmpVal - rAO_CV201_DSI_Steam_pct) > rMPC_SlewMax[2] THEN
    rAO_CV201_DSI_Steam_pct := rAO_CV201_DSI_Steam_pct + rMPC_SlewMax[2];
ELSIF (rAO_CV201_DSI_Steam_pct - rTmpVal) > rMPC_SlewMax[2] THEN
    rAO_CV201_DSI_Steam_pct := rAO_CV201_DSI_Steam_pct - rMPC_SlewMax[2];
ELSE
    rAO_CV201_DSI_Steam_pct := rTmpVal;
END_IF;
IF rAO_CV201_DSI_Steam_pct < rMPC_U_Min[2] THEN rAO_CV201_DSI_Steam_pct := rMPC_U_Min[2]; ELSIF rAO_CV201_DSI_Steam_pct > rMPC_U_Max[2] THEN rAO_CV201_DSI_Steam_pct := rMPC_U_Max[2]; END_IF;
IF bManualOverrideMPC THEN
    rTmpVal := rMan_PV202_HoldBackPress_pct;
ELSE
    rTmpVal := rMPC_U_Seq[0, 3];
END_IF;
IF (rTmpVal - rAO_PV202_HoldBackPress_pct) > rMPC_SlewMax[3] THEN
    rAO_PV202_HoldBackPress_pct := rAO_PV202_HoldBackPress_pct + rMPC_SlewMax[3];
ELSIF (rAO_PV202_HoldBackPress_pct - rTmpVal) > rMPC_SlewMax[3] THEN
    rAO_PV202_HoldBackPress_pct := rAO_PV202_HoldBackPress_pct - rMPC_SlewMax[3];
ELSE
    rAO_PV202_HoldBackPress_pct := rTmpVal;
END_IF;
IF rAO_PV202_HoldBackPress_pct < rMPC_U_Min[3] THEN rAO_PV202_HoldBackPress_pct := rMPC_U_Min[3]; ELSIF rAO_PV202_HoldBackPress_pct > rMPC_U_Max[3] THEN rAO_PV202_HoldBackPress_pct := rMPC_U_Max[3]; END_IF;
IF bManualOverrideMPC THEN
    rTmpVal := rMan_P201_DSI_Extract_pct;
ELSE
    rTmpVal := rMPC_U_Seq[0, 4];
END_IF;
IF (rTmpVal - rAO_P201_DSI_Extract_pct) > rMPC_SlewMax[4] THEN
    rAO_P201_DSI_Extract_pct := rAO_P201_DSI_Extract_pct + rMPC_SlewMax[4];
ELSIF (rAO_P201_DSI_Extract_pct - rTmpVal) > rMPC_SlewMax[4] THEN
    rAO_P201_DSI_Extract_pct := rAO_P201_DSI_Extract_pct - rMPC_SlewMax[4];
ELSE
    rAO_P201_DSI_Extract_pct := rTmpVal;
END_IF;
IF rAO_P201_DSI_Extract_pct < rMPC_U_Min[4] THEN rAO_P201_DSI_Extract_pct := rMPC_U_Min[4]; ELSIF rAO_P201_DSI_Extract_pct > rMPC_U_Max[4] THEN rAO_P201_DSI_Extract_pct := rMPC_U_Max[4]; END_IF;
IF bManualOverrideMPC THEN
    rTmpVal := rMan_CV301_FlashCond_pct;
ELSE
    rTmpVal := rMPC_U_Seq[0, 5];
END_IF;
IF (rTmpVal - rAO_CV301_FlashCond_pct) > rMPC_SlewMax[5] THEN
    rAO_CV301_FlashCond_pct := rAO_CV301_FlashCond_pct + rMPC_SlewMax[5];
ELSIF (rAO_CV301_FlashCond_pct - rTmpVal) > rMPC_SlewMax[5] THEN
    rAO_CV301_FlashCond_pct := rAO_CV301_FlashCond_pct - rMPC_SlewMax[5];
ELSE
    rAO_CV301_FlashCond_pct := rTmpVal;
END_IF;
IF rAO_CV301_FlashCond_pct < rMPC_U_Min[5] THEN rAO_CV301_FlashCond_pct := rMPC_U_Min[5]; ELSIF rAO_CV301_FlashCond_pct > rMPC_U_Max[5] THEN rAO_CV301_FlashCond_pct := rMPC_U_Max[5]; END_IF;
IF bManualOverrideMPC THEN
    rTmpVal := rMan_HM401_HomogAct_pct;
ELSE
    rTmpVal := rMPC_U_Seq[0, 6];
END_IF;
IF (rTmpVal - rAO_HM401_Stage1Act_pct) > rMPC_SlewMax[6] THEN
    rAO_HM401_Stage1Act_pct := rAO_HM401_Stage1Act_pct + rMPC_SlewMax[6];
ELSIF (rAO_HM401_Stage1Act_pct - rTmpVal) > rMPC_SlewMax[6] THEN
    rAO_HM401_Stage1Act_pct := rAO_HM401_Stage1Act_pct - rMPC_SlewMax[6];
ELSE
    rAO_HM401_Stage1Act_pct := rTmpVal;
END_IF;
IF rAO_HM401_Stage1Act_pct < rMPC_U_Min[6] THEN rAO_HM401_Stage1Act_pct := rMPC_U_Min[6]; ELSIF rAO_HM401_Stage1Act_pct > rMPC_U_Max[6] THEN rAO_HM401_Stage1Act_pct := rMPC_U_Max[6]; END_IF;

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC PACKML FSM & AUTOMATED CIP/SIP SEQUENCERS   *)
(* PackML States (ISA-TR88.00.02):                                              *)
(*   0=UNDEFINED, 1=STOPPED, 2=STARTING, 3=IDLE, 4=SUSPENDED, 5=EXECUTE,        *)
(*   6=STOPPING, 7=ABORTING, 8=ABORTED, 9=HOLDING, 10=HELD, 11=UNHOLDING,       *)
(*   12=SUSPENDING, 13=UNSUSPENDING, 14=RESETTING, 15=COMPLETING, 16=COMPLETE   *)
(* Sub-Modes: 1=PRODUCTION (15k L/h), 2=SIP (132 C/1800s), 3=CIP (NaOH/HNO3),   *)
(*            4=STERILE_WATER_CIRC, 5=MANUAL_MAINT                              *)
(* ============================================================================ *)

(* Edge Detection for Operator Pushbuttons *)
rStateDwellTimer_s := rStateDwellTimer_s + rDT;

(* Global Highest-Priority PackML Abort Override *)
IF (bCmdAbort OR bSafetyTripActive OR NOT bSysEnable) AND (iPackML_State <> 7) AND (iPackML_State <> 8) THEN
    iPackML_State := 7; (* Transition -> ABORTING *)
    rStateDwellTimer_s := 0.0;
END_IF;

(* Global PackML Stop Override from Active/Idle/Held/Suspended States *)
IF bCmdStop AND ((iPackML_State = 2) OR (iPackML_State = 3) OR (iPackML_State = 4) OR
   (iPackML_State = 5) OR (iPackML_State = 9) OR (iPackML_State = 10) OR (iPackML_State = 11) OR
   (iPackML_State = 12) OR (iPackML_State = 13) OR (iPackML_State = 15) OR (iPackML_State = 16)) THEN
    iPackML_State := 6; (* Transition -> STOPPING *)
    rStateDwellTimer_s := 0.0;
END_IF;

CASE iPackML_State OF
    0: (* UNDEFINED / INITIALIZING *)
        iProcessMode := 0;
        iCIP_Step := 0;
        iSIP_Step := 0;
        bDO_FDV601_CmdForward := FALSE;
        bDO_SDV201_SteamPermit := FALSE;
        bDO_HomogDriveRun := FALSE;
        rAO_P101_FeedPump_pct := 0.0;
        rAO_P301_VacPump_pct := 0.0;
        IF bMatricesInitialized AND bSysEnable THEN
            iPackML_State := 1; (* -> STOPPED *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    1: (* STOPPED *)
        iProcessMode := 0;
        bDO_FDV601_CmdForward := FALSE;
        bDO_SDV201_SteamPermit := FALSE;
        bDO_HomogDriveRun := FALSE;
        bDO_CIP_CausticDose := FALSE;
        bDO_CIP_AcidDose := FALSE;
        bDO_CIP_DrainValve := FALSE;
        bDO_SIP_TrapBypass := FALSE;
        rAO_P101_FeedPump_pct := 0.0;
        rAO_P301_VacPump_pct := 0.0;
        rAO_HM402_Stage2Act_pct := 0.0;
        rAO_CV501_CoolerGlycol_pct := 0.0;
        (* Maintain sterile air overpressure if SIP is still valid *)
        bDO_SterileAirValve := bSIP_CompletedValid AND NOT bSIP_RequiredLatch;
        IF bCmdReset AND NOT bPrevResetEdge AND NOT bSafetyTripActive AND NOT bAnyAlarmHH THEN
            iPackML_State := 14; (* -> RESETTING *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    2: (* STARTING: Ramp Sterile Water Loop, Vacuum, Homogenizer & Pre-Heat *)
        IF bCmdStartCIP THEN
            iProcessMode := 3; (* CIP_CAUSTIC_ACID *)
            iCIP_Step := 10;
            rCIP_StepTimer_s := 0.0;
            iPackML_State := 5; (* -> EXECUTE *)
            rStateDwellTimer_s := 0.0;
        ELSIF bCmdStartSIP THEN
            iProcessMode := 2; (* SIP_STERILIZATION *)
            iSIP_Step := 10;
            rSIP_StepTimer_s := 0.0;
            rSIP_SterileHoldAcc_s := 0.0;
            iPackML_State := 5; (* -> EXECUTE *)
            rStateDwellTimer_s := 0.0;
        ELSE
            iProcessMode := 4; (* WATER_STERILE_BARRIER warmup *)
            bDO_FDV601_CmdForward := FALSE; (* Keep diverted during thermal stabilization *)
            bDO_SDV201_SteamPermit := TRUE;
            bDO_SterileAirValve := TRUE;
            rAO_P101_FeedPump_pct := 72.0;
            rAO_P301_VacPump_pct := 80.0;
            rAO_CV501_CoolerGlycol_pct := 55.0;
            IF rStateDwellTimer_s >= 5.0 THEN
                bDO_HomogDriveRun := (rAI_HomogOilPress_bar >= 2.20) AND (rAI_HomogSealSteamTemp_C >= 122.0);
            END_IF;
            (* Check thermal readiness: Hold >= 139.0 C, Press >= 4.05 bar, Vac >= 74 kPa *)
            IF (rPV_HoldTemp_Voted_C >= 139.0) AND (rPV_HoldPress_Voted_bar >= 4.05) AND
               (rPV_FlashVac_Voted_kPa >= 74.0) AND bSIP_CompletedValid AND NOT bSIP_RequiredLatch AND
               bDO_HomogDriveRun AND (rStateDwellTimer_s >= 10.0) THEN
                iProcessMode := 1; (* -> PRODUCTION *)
                iPackML_State := 5; (* -> EXECUTE *)
                rStateDwellTimer_s := 0.0;
            ELSIF rStateDwellTimer_s >= 600.0 THEN
                (* Startup thermal timeout -> HOLD *)
                iPackML_State := 9;
                rStateDwellTimer_s := 0.0;
            END_IF;
        END_IF;

    3: (* IDLE: Ready for Production, SIP, or CIP Start *)
        iProcessMode := 0;
        bDO_FDV601_CmdForward := FALSE;
        bDO_SDV201_SteamPermit := FALSE;
        bDO_HomogDriveRun := FALSE;
        bDO_SterileAirValve := bSIP_CompletedValid AND NOT bSIP_RequiredLatch;
        rAO_P101_FeedPump_pct := 0.0;
        rAO_P301_VacPump_pct := 0.0;
        IF bCmdStart AND NOT bPrevStartEdge AND NOT bAnyAlarmHH THEN
            iPackML_State := 2; (* -> STARTING *)
            rStateDwellTimer_s := 0.0;
        ELSIF bCmdStartCIP AND NOT bAnyAlarmHH THEN
            iPackML_State := 2; (* -> STARTING CIP *)
            rStateDwellTimer_s := 0.0;
        ELSIF bCmdStartSIP AND NOT bAnyAlarmHH THEN
            iPackML_State := 2; (* -> STARTING SIP *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    4: (* SUSPENDED: Aseptic Surge Tank High Level Recirculation on Sterile Water/Product *)
        iProcessMode := 4;
        bDO_FDV601_CmdForward := FALSE; (* Divert safely to sterile balance return *)
        bDO_SDV201_SteamPermit := TRUE;
        bDO_SterileAirValve := TRUE;
        rAO_P101_FeedPump_pct := 55.0;
        rAO_P301_VacPump_pct := 78.0;
        rAO_HM402_Stage2Act_pct := 35.0;
        rAO_CV501_CoolerGlycol_pct := 45.0;
        IF bCmdUnsuspend OR (NOT bSurgeTankHighLevel AND bAsepticFillerReady AND (rStateDwellTimer_s >= 5.0)) THEN
            iPackML_State := 13; (* -> UNSUSPENDING *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    5: (* EXECUTE: Active Production (15,000 L/h), SIP, or CIP Automation *)
        IF iProcessMode = 1 THEN (* === ACTIVE ASEPTIC DAIRY PRODUCTION === *)
            bDO_SDV201_SteamPermit := TRUE;
            bDO_SterileAirValve := TRUE;
            bDO_CIP_CausticDose := FALSE;
            bDO_CIP_AcidDose := FALSE;
            bDO_CIP_DrainValve := FALSE;
            bDO_SIP_TrapBypass := FALSE;
            bDO_HomogDriveRun := (rAI_HomogOilPress_bar >= 2.20) AND (rAI_HomogSealSteamTemp_C >= 122.0);

            (* Feed Pump P101 Flow Tracking Controller [15,000 L/h nominal] *)
            rTmpVal := 68.0 + ((rSP_ProdFlow_Lh - rPV_ProdFlow_Voted_Lh) * 0.0045);
            IF rTmpVal < 25.0 THEN rTmpVal := 25.0; ELSIF rTmpVal > 98.0 THEN rTmpVal := 98.0; END_IF;
            rAO_P101_FeedPump_pct := (0.20 * rTmpVal) + (0.80 * rAO_P101_FeedPump_pct);

            (* Flash Vacuum Pump P301 Control [80 kPa Vacuum] *)
            rTmpVal := 75.0 + ((rSP_FlashVacuum_kPa - rPV_FlashVac_Voted_kPa) * 1.45);
            IF rTmpVal < 20.0 THEN rTmpVal := 20.0; ELSIF rTmpVal > 100.0 THEN rTmpVal := 100.0; END_IF;
            rAO_P301_VacPump_pct := (0.25 * rTmpVal) + (0.75 * rAO_P301_VacPump_pct);

            (* Homogenizer 2nd Stage Pressure Control [50 bar] *)
            rTmpVal := 42.0 + ((rSP_HomogStage2_bar - rAI_HomogStage2_bar) * 0.65);
            IF rTmpVal < 0.0 THEN rTmpVal := 0.0; ELSIF rTmpVal > 100.0 THEN rTmpVal := 100.0; END_IF;
            rAO_HM402_Stage2Act_pct := (0.20 * rTmpVal) + (0.80 * rAO_HM402_Stage2Act_pct);

            (* Final Tubular Cooler Chilled Glycol Valve CV501 [20 deg C outlet] *)
            rTmpVal := 45.0 + ((rAI_CoolerProdOutTemp_C - rSP_CoolerOutletTemp_C) * 3.80);
            IF rTmpVal < 5.0 THEN rTmpVal := 5.0; ELSIF rTmpVal > 100.0 THEN rTmpVal := 100.0; END_IF;
            rAO_CV501_CoolerGlycol_pct := (0.20 * rTmpVal) + (0.80 * rAO_CV501_CoolerGlycol_pct);

            (* Forward Flow to Aseptic Surge/Filler Only When All Sterile Conditions Met *)
            IF bAsepticIntegrityOK AND NOT bSIP_RequiredLatch AND bAsepticFillerReady AND NOT bSurgeTankHighLevel THEN
                bDO_FDV601_CmdForward := TRUE;
                rBatchTimer_s := rBatchTimer_s + rDT;
                rBatchVolumeTotal_L := rBatchVolumeTotal_L + ((rPV_ProdFlow_Voted_Lh / 3600.0) * rDT);
            ELSE
                bDO_FDV601_CmdForward := FALSE;
            END_IF;

            IF bCmdHold OR (rAI_BalanceTankLevel_pct < 8.0) THEN
                iPackML_State := 9; (* -> HOLDING *)
                rStateDwellTimer_s := 0.0;
            ELSIF bCmdSuspend OR bSurgeTankHighLevel THEN
                iPackML_State := 12; (* -> SUSPENDING *)
                rStateDwellTimer_s := 0.0;
            END_IF;

        ELSIF iProcessMode = 2 THEN (* === AUTOMATED SIP (STEAM-IN-PLACE) SEQUENCER === *)
            rSIP_StepTimer_s := rSIP_StepTimer_s + rDT;
            bDO_FDV601_CmdForward := FALSE;
            bDO_HomogDriveRun := FALSE;
            bDO_CIP_CausticDose := FALSE;
            bDO_CIP_AcidDose := FALSE;
            rAO_P101_FeedPump_pct := 0.0;
            rAO_P301_VacPump_pct := 0.0;
            rAO_CV501_CoolerGlycol_pct := 0.0; (* Isolate cooling during SIP *)
            CASE iSIP_Step OF
                10: (* SIP Step 10: Condensate Drain & Air Purge *)
                    bDO_SDV201_SteamPermit := TRUE;
                    bDO_SIP_TrapBypass := TRUE;
                    bDO_SterileAirValve := FALSE;
                    IF rSIP_StepTimer_s >= 45.0 THEN
                        iSIP_Step := 20;
                        rSIP_StepTimer_s := 0.0;
                    END_IF;
                20: (* SIP Step 20: Steam Ramp to >= 132.0 deg C *)
                    bDO_SDV201_SteamPermit := TRUE;
                    bDO_SIP_TrapBypass := FALSE;
                    IF (rPV_HoldTemp_Voted_C >= rSP_SIP_Temp_C) AND (rAI_SIP_TrapTemp_C >= (rSP_SIP_Temp_C - 4.0)) THEN
                        iSIP_Step := 30;
                        rSIP_StepTimer_s := 0.0;
                    ELSIF rSIP_StepTimer_s >= 900.0 THEN
                        iPackML_State := 9; (* SIP heatup timeout -> HOLD *)
                        rStateDwellTimer_s := 0.0;
                    END_IF;
                30: (* SIP Step 30: Sterile Hold >= 132.0 deg C for 1800 s *)
                    bDO_SDV201_SteamPermit := TRUE;
                    IF (rPV_HoldTemp_Voted_C >= rSP_SIP_Temp_C) AND (rAI_SIP_TrapTemp_C >= (rSP_SIP_Temp_C - 4.0)) THEN
                        rSIP_SterileHoldAcc_s := rSIP_SterileHoldAcc_s + rDT;
                    ELSE
                        (* Reset dwell accumulator on temperature dip per FDA/EHEDG rules *)
                        rSIP_SterileHoldAcc_s := 0.0;
                    END_IF;
                    IF rSIP_SterileHoldAcc_s >= rSP_SIP_HoldTime_s THEN
                        iSIP_Step := 40;
                        rSIP_StepTimer_s := 0.0;
                    END_IF;
                40: (* SIP Step 40: Sterile Air Pressurization & Controlled Cooldown *)
                    bDO_SDV201_SteamPermit := FALSE;
                    bDO_SterileAirValve := TRUE;
                    rAO_CV501_CoolerGlycol_pct := 40.0;
                    IF (rAI_SterileAirPress_bar >= 1.20) AND (rSIP_StepTimer_s >= 120.0) THEN
                        bSIP_CompletedValid := TRUE;
                        bSIP_RequiredLatch := FALSE;
                        iSIP_Step := 50;
                        iPackML_State := 15; (* -> COMPLETING *)
                        rStateDwellTimer_s := 0.0;
                    END_IF;
            ELSE
                iSIP_Step := 10;
                rSIP_StepTimer_s := 0.0;
            END_CASE;

        ELSIF iProcessMode = 3 THEN (* === AUTOMATED CIP (NAOH / HNO3) SEQUENCER === *)
            rCIP_StepTimer_s := rCIP_StepTimer_s + rDT;
            bDO_FDV601_CmdForward := FALSE;
            bDO_CIP_DrainValve := TRUE;
            bDO_SDV201_SteamPermit := TRUE;
            bDO_SterileAirValve := FALSE;
            rAO_P101_FeedPump_pct := 88.0; (* Turbulent velocity >= 1.5 m/s *)
            rAO_P301_VacPump_pct := 40.0;
            bDO_HomogDriveRun := (rAI_HomogOilPress_bar >= 2.20);
            rAO_HM402_Stage2Act_pct := 15.0;
            CASE iCIP_Step OF
                10: (* CIP Step 10: Ambient Water Pre-Rinse *)
                    bDO_CIP_CausticDose := FALSE;
                    bDO_CIP_AcidDose := FALSE;
                    IF (rCIP_StepTimer_s >= 180.0) AND (rAI_CIP_Conductivity_mScm < 1.5) THEN
                        iCIP_Step := 20;
                        rCIP_StepTimer_s := 0.0;
                        rCIP_TurbulentAcc_s := 0.0;
                    END_IF;
                20: (* CIP Step 20: Caustic Dosing 2.0% NaOH to 45-65 mS/cm @ 85 C *)
                    bDO_CIP_CausticDose := (rAI_CIP_Conductivity_mScm < 52.0);
                    bDO_CIP_AcidDose := FALSE;
                    IF (rAI_CIP_Conductivity_mScm >= 45.0) AND (rAI_CIP_ReturnTemp_C >= (rSP_CIP_CausticTemp_C - 3.0)) THEN
                        iCIP_Step := 25;
                        rCIP_StepTimer_s := 0.0;
                    END_IF;
                25: (* CIP Step 25: Caustic Turbulent Circulation Dwell [900 s] *)
                    bDO_CIP_CausticDose := (rAI_CIP_Conductivity_mScm < 48.0);
                    IF (rCalcPipeVelocity_ms >= 1.50) AND (rAI_CIP_ReturnTemp_C >= (rSP_CIP_CausticTemp_C - 4.0)) THEN
                        rCIP_TurbulentAcc_s := rCIP_TurbulentAcc_s + rDT;
                    END_IF;
                    IF rCIP_TurbulentAcc_s >= 900.0 THEN
                        iCIP_Step := 30;
                        rCIP_StepTimer_s := 0.0;
                    END_IF;
                30: (* CIP Step 30: Intermediate Rinse (< 2.0 mS/cm) *)
                    bDO_CIP_CausticDose := FALSE;
                    IF (rAI_CIP_Conductivity_mScm <= 2.0) AND (rCIP_StepTimer_s >= 120.0) THEN
                        iCIP_Step := 40;
                        rCIP_StepTimer_s := 0.0;
                        rCIP_TurbulentAcc_s := 0.0;
                    END_IF;
                40: (* CIP Step 40: Acid Dosing 1.2% HNO3 to 35-55 mS/cm @ 70 C *)
                    bDO_CIP_AcidDose := (rAI_CIP_Conductivity_mScm < 42.0);
                    IF (rAI_CIP_Conductivity_mScm >= 35.0) AND (rAI_CIP_ReturnTemp_C >= (rSP_CIP_AcidTemp_C - 3.0)) THEN
                        iCIP_Step := 45;
                        rCIP_StepTimer_s := 0.0;
                    END_IF;
                45: (* CIP Step 45: Acid Turbulent Circulation Dwell [600 s] *)
                    bDO_CIP_AcidDose := (rAI_CIP_Conductivity_mScm < 38.0);
                    IF (rCalcPipeVelocity_ms >= 1.50) AND (rAI_CIP_ReturnTemp_C >= (rSP_CIP_AcidTemp_C - 4.0)) THEN
                        rCIP_TurbulentAcc_s := rCIP_TurbulentAcc_s + rDT;
                    END_IF;
                    IF rCIP_TurbulentAcc_s >= 600.0 THEN
                        iCIP_Step := 50;
                        rCIP_StepTimer_s := 0.0;
                    END_IF;
                50: (* CIP Step 50: Final Potable/RO Rinse (< 0.5 mS/cm) *)
                    bDO_CIP_AcidDose := FALSE;
                    IF (rAI_CIP_Conductivity_mScm <= 0.50) AND (rCIP_StepTimer_s >= 240.0) THEN
                        bCIP_CompletedClean := TRUE;
                        bSIP_RequiredLatch := TRUE; (* Must run SIP after CIP *)
                        bSIP_CompletedValid := FALSE;
                        iCIP_Step := 60;
                        iPackML_State := 15; (* -> COMPLETING *)
                        rStateDwellTimer_s := 0.0;
                    END_IF;
            ELSE
                iCIP_Step := 10;
                rCIP_StepTimer_s := 0.0;
            END_CASE;
        ELSE
            iPackML_State := 15; (* -> COMPLETING *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    6: (* STOPPING: Controlled Steam Cut, Cooling Flush & Depressurization *)
        bDO_FDV601_CmdForward := FALSE;
        bDO_SDV201_SteamPermit := FALSE;
        bDO_CIP_CausticDose := FALSE;
        bDO_CIP_AcidDose := FALSE;
        rAO_HM402_Stage2Act_pct := 0.0;
        IF rPV_HoldTemp_Voted_C > 75.0 THEN
            rAO_P101_FeedPump_pct := 45.0;
            rAO_CV501_CoolerGlycol_pct := 80.0;
        ELSE
            rAO_P101_FeedPump_pct := 0.0;
            bDO_HomogDriveRun := FALSE;
            rAO_P301_VacPump_pct := 0.0;
            rAO_CV501_CoolerGlycol_pct := 0.0;
            IF rStateDwellTimer_s >= 5.0 THEN
                iPackML_State := 1; (* -> STOPPED *)
                rStateDwellTimer_s := 0.0;
            END_IF;
        END_IF;

    7: (* ABORTING: Immediate Safety Energy Removal & Flow Diversion *)
        bDO_FDV601_CmdForward := FALSE;
        bDO_SDV201_SteamPermit := FALSE;
        bDO_HomogDriveRun := FALSE;
        bDO_CIP_CausticDose := FALSE;
        bDO_CIP_AcidDose := FALSE;
        bDO_SIP_TrapBypass := FALSE;
        rAO_P101_FeedPump_pct := 0.0;
        rAO_P301_VacPump_pct := 0.0;
        rAO_HM402_Stage2Act_pct := 0.0;
        rAO_CV501_CoolerGlycol_pct := 0.0;
        IF rStateDwellTimer_s >= 1.0 THEN
            iPackML_State := 8; (* -> ABORTED *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    8: (* ABORTED *)
        iProcessMode := 0;
        bDO_FDV601_CmdForward := FALSE;
        bDO_SDV201_SteamPermit := FALSE;
        bDO_HomogDriveRun := FALSE;
        IF bCmdClear AND NOT bSafetyTripActive AND bSysEnable THEN
            iPackML_State := 1; (* -> STOPPED *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    9: (* HOLDING: Divert Flow & Maintain Thermal/Barrier Equilibrium *)
        bDO_FDV601_CmdForward := FALSE;
        rAO_P101_FeedPump_pct := 45.0;
        IF rStateDwellTimer_s >= 2.0 THEN
            iPackML_State := 10; (* -> HELD *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    10: (* HELD *)
        bDO_FDV601_CmdForward := FALSE;
        IF bCmdUnhold AND NOT bAnyAlarmHH AND NOT bSafetyTripActive THEN
            iPackML_State := 11; (* -> UNHOLDING *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    11: (* UNHOLDING *)
        IF (rPV_HoldTemp_Voted_C >= 139.0) AND (rStateDwellTimer_s >= 4.0) THEN
            iPackML_State := 5; (* -> EXECUTE *)
            rStateDwellTimer_s := 0.0;
        ELSIF rStateDwellTimer_s >= 120.0 THEN
            iPackML_State := 9; (* -> HOLDING *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    12: (* SUSPENDING *)
        bDO_FDV601_CmdForward := FALSE;
        IF rStateDwellTimer_s >= 2.0 THEN
            iPackML_State := 4; (* -> SUSPENDED *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    13: (* UNSUSPENDING *)
        IF (rPV_HoldTemp_Voted_C >= 139.0) AND bAsepticIntegrityOK AND (rStateDwellTimer_s >= 3.0) THEN
            iProcessMode := 1;
            iPackML_State := 5; (* -> EXECUTE *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    14: (* RESETTING *)
        iCIP_Step := 0;
        iSIP_Step := 0;
        IF rStateDwellTimer_s >= 2.0 THEN
            iPackML_State := 3; (* -> IDLE *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    15: (* COMPLETING *)
        bDO_FDV601_CmdForward := FALSE;
        bDO_CIP_CausticDose := FALSE;
        bDO_CIP_AcidDose := FALSE;
        bDO_CIP_DrainValve := FALSE;
        IF rStateDwellTimer_s >= 3.0 THEN
            iPackML_State := 16; (* -> COMPLETE *)
            rStateDwellTimer_s := 0.0;
        END_IF;

    16: (* COMPLETE *)
        iProcessMode := 0;
        IF bCmdReset AND NOT bPrevResetEdge THEN
            iPackML_State := 14; (* -> RESETTING *)
            rStateDwellTimer_s := 0.0;
        END_IF;
ELSE
    iPackML_State := 0;
    rStateDwellTimer_s := 0.0;
END_CASE;

bPrevStartEdge := bCmdStart;
bPrevResetEdge := bCmdReset;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS (HH, H, L, LL)              *)
(* 24 Process Alarms with Asymmetric Deadband Hysteresis, Pickup/Dropout        *)
(* Debounce Timers, Mode-Based Suppression, First-Out Latching & Escalation.    *)
(* ============================================================================ *)

(* Alarm 01: Holding Tube Outlet Temp LL Critical [deg C] *)
bAlmSuppressed[1] := (iProcessMode <> 1);
IF bAlmSuppressed[1] THEN
    bAlmActive[1] := FALSE;
    rAlmOnTimer_s[1] := 0.0;
    rAlmOffTimer_s[1] := 0.0;
ELSE
    IF NOT bAlmActive[1] THEN
        IF rPV_HoldTemp_Voted_C < 138.5 THEN
            rAlmOnTimer_s[1] := rAlmOnTimer_s[1] + rDT;
            IF rAlmOnTimer_s[1] >= 0.2 THEN
                bAlmActive[1] := TRUE;
                bAlmLatched[1] := TRUE;
                rAlmOnTimer_s[1] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[1] := 0.0;
        END_IF;
    ELSE
        IF rPV_HoldTemp_Voted_C > 140.0 THEN
            rAlmOffTimer_s[1] := rAlmOffTimer_s[1] + rDT;
            IF rAlmOffTimer_s[1] >= 1.0 THEN
                bAlmActive[1] := FALSE;
                rAlmOffTimer_s[1] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[1] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[1] THEN
    bAlmLatched[1] := FALSE;
END_IF;

(* Alarm 02: Holding Tube Outlet Temp HH Critical [deg C] *)
bAlmSuppressed[2] := FALSE;
IF bAlmSuppressed[2] THEN
    bAlmActive[2] := FALSE;
    rAlmOnTimer_s[2] := 0.0;
    rAlmOffTimer_s[2] := 0.0;
ELSE
    IF NOT bAlmActive[2] THEN
        IF rPV_HoldTemp_Voted_C > 148.0 THEN
            rAlmOnTimer_s[2] := rAlmOnTimer_s[2] + rDT;
            IF rAlmOnTimer_s[2] >= 0.5 THEN
                bAlmActive[2] := TRUE;
                bAlmLatched[2] := TRUE;
                rAlmOnTimer_s[2] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[2] := 0.0;
        END_IF;
    ELSE
        IF rPV_HoldTemp_Voted_C < 145.5 THEN
            rAlmOffTimer_s[2] := rAlmOffTimer_s[2] + rDT;
            IF rAlmOffTimer_s[2] >= 1.5 THEN
                bAlmActive[2] := FALSE;
                rAlmOffTimer_s[2] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[2] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[2] THEN
    bAlmLatched[2] := FALSE;
END_IF;

(* Alarm 03: Holding Tube Outlet Temp High Warning [deg C] *)
bAlmSuppressed[3] := (iProcessMode <> 1);
IF bAlmSuppressed[3] THEN
    bAlmActive[3] := FALSE;
    rAlmOnTimer_s[3] := 0.0;
    rAlmOffTimer_s[3] := 0.0;
ELSE
    IF NOT bAlmActive[3] THEN
        IF rPV_HoldTemp_Voted_C > 144.5 THEN
            rAlmOnTimer_s[3] := rAlmOnTimer_s[3] + rDT;
            IF rAlmOnTimer_s[3] >= 2.0 THEN
                bAlmActive[3] := TRUE;
                bAlmLatched[3] := TRUE;
                rAlmOnTimer_s[3] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[3] := 0.0;
        END_IF;
    ELSE
        IF rPV_HoldTemp_Voted_C < 143.2 THEN
            rAlmOffTimer_s[3] := rAlmOffTimer_s[3] + rDT;
            IF rAlmOffTimer_s[3] >= 2.0 THEN
                bAlmActive[3] := FALSE;
                rAlmOffTimer_s[3] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[3] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[3] THEN
    bAlmLatched[3] := FALSE;
END_IF;

(* Alarm 04: Pre-Heater Outlet Temp Low [deg C] *)
bAlmSuppressed[4] := (iProcessMode <> 1);
IF bAlmSuppressed[4] THEN
    bAlmActive[4] := FALSE;
    rAlmOnTimer_s[4] := 0.0;
    rAlmOffTimer_s[4] := 0.0;
ELSE
    IF NOT bAlmActive[4] THEN
        IF rPV_PreheatTemp_Voted_C < 78.0 THEN
            rAlmOnTimer_s[4] := rAlmOnTimer_s[4] + rDT;
            IF rAlmOnTimer_s[4] >= 3.0 THEN
                bAlmActive[4] := TRUE;
                bAlmLatched[4] := TRUE;
                rAlmOnTimer_s[4] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[4] := 0.0;
        END_IF;
    ELSE
        IF rPV_PreheatTemp_Voted_C > 81.0 THEN
            rAlmOffTimer_s[4] := rAlmOffTimer_s[4] + rDT;
            IF rAlmOffTimer_s[4] >= 2.0 THEN
                bAlmActive[4] := FALSE;
                rAlmOffTimer_s[4] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[4] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[4] THEN
    bAlmLatched[4] := FALSE;
END_IF;

(* Alarm 05: Holding Tube Pressure LL Boiling Risk [bar] *)
bAlmSuppressed[5] := (iProcessMode <> 1);
IF bAlmSuppressed[5] THEN
    bAlmActive[5] := FALSE;
    rAlmOnTimer_s[5] := 0.0;
    rAlmOffTimer_s[5] := 0.0;
ELSE
    IF NOT bAlmActive[5] THEN
        IF rPV_HoldPress_Voted_bar < 4.00 THEN
            rAlmOnTimer_s[5] := rAlmOnTimer_s[5] + rDT;
            IF rAlmOnTimer_s[5] >= 0.2 THEN
                bAlmActive[5] := TRUE;
                bAlmLatched[5] := TRUE;
                rAlmOnTimer_s[5] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[5] := 0.0;
        END_IF;
    ELSE
        IF rPV_HoldPress_Voted_bar > 4.12 THEN
            rAlmOffTimer_s[5] := rAlmOffTimer_s[5] + rDT;
            IF rAlmOffTimer_s[5] >= 1.0 THEN
                bAlmActive[5] := FALSE;
                rAlmOffTimer_s[5] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[5] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[5] THEN
    bAlmLatched[5] := FALSE;
END_IF;

(* Alarm 06: Holding Tube Pressure HH Overpressure [bar] *)
bAlmSuppressed[6] := FALSE;
IF bAlmSuppressed[6] THEN
    bAlmActive[6] := FALSE;
    rAlmOnTimer_s[6] := 0.0;
    rAlmOffTimer_s[6] := 0.0;
ELSE
    IF NOT bAlmActive[6] THEN
        IF rPV_HoldPress_Voted_bar > 5.80 THEN
            rAlmOnTimer_s[6] := rAlmOnTimer_s[6] + rDT;
            IF rAlmOnTimer_s[6] >= 0.3 THEN
                bAlmActive[6] := TRUE;
                bAlmLatched[6] := TRUE;
                rAlmOnTimer_s[6] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[6] := 0.0;
        END_IF;
    ELSE
        IF rPV_HoldPress_Voted_bar < 5.40 THEN
            rAlmOffTimer_s[6] := rAlmOffTimer_s[6] + rDT;
            IF rAlmOffTimer_s[6] >= 1.5 THEN
                bAlmActive[6] := FALSE;
                rAlmOffTimer_s[6] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[6] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[6] THEN
    bAlmLatched[6] := FALSE;
END_IF;

(* Alarm 07: DSI Liquid Seal Level Low [%] (Vapor Blowby) *)
bAlmSuppressed[7] := (iProcessMode = 0) OR (iProcessMode = 2);
IF bAlmSuppressed[7] THEN
    bAlmActive[7] := FALSE;
    rAlmOnTimer_s[7] := 0.0;
    rAlmOffTimer_s[7] := 0.0;
ELSE
    IF NOT bAlmActive[7] THEN
        IF rAI_DSI_Level_pct < 15.0 THEN
            rAlmOnTimer_s[7] := rAlmOnTimer_s[7] + rDT;
            IF rAlmOnTimer_s[7] >= 2.0 THEN
                bAlmActive[7] := TRUE;
                bAlmLatched[7] := TRUE;
                rAlmOnTimer_s[7] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[7] := 0.0;
        END_IF;
    ELSE
        IF rAI_DSI_Level_pct > 22.0 THEN
            rAlmOffTimer_s[7] := rAlmOffTimer_s[7] + rDT;
            IF rAlmOffTimer_s[7] >= 2.0 THEN
                bAlmActive[7] := FALSE;
                rAlmOffTimer_s[7] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[7] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[7] THEN
    bAlmLatched[7] := FALSE;
END_IF;

(* Alarm 08: DSI Chamber Level HH Flood [%] (Infusion Risk) *)
bAlmSuppressed[8] := FALSE;
IF bAlmSuppressed[8] THEN
    bAlmActive[8] := FALSE;
    rAlmOnTimer_s[8] := 0.0;
    rAlmOffTimer_s[8] := 0.0;
ELSE
    IF NOT bAlmActive[8] THEN
        IF rAI_DSI_Level_pct > 80.0 THEN
            rAlmOnTimer_s[8] := rAlmOnTimer_s[8] + rDT;
            IF rAlmOnTimer_s[8] >= 1.0 THEN
                bAlmActive[8] := TRUE;
                bAlmLatched[8] := TRUE;
                rAlmOnTimer_s[8] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[8] := 0.0;
        END_IF;
    ELSE
        IF rAI_DSI_Level_pct < 70.0 THEN
            rAlmOffTimer_s[8] := rAlmOffTimer_s[8] + rDT;
            IF rAlmOffTimer_s[8] >= 2.0 THEN
                bAlmActive[8] := FALSE;
                rAlmOffTimer_s[8] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[8] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[8] THEN
    bAlmLatched[8] := FALSE;
END_IF;

(* Alarm 09: Product Flow HH Residence Time Violation [L/h] *)
bAlmSuppressed[9] := (iProcessMode <> 1);
IF bAlmSuppressed[9] THEN
    bAlmActive[9] := FALSE;
    rAlmOnTimer_s[9] := 0.0;
    rAlmOffTimer_s[9] := 0.0;
ELSE
    IF NOT bAlmActive[9] THEN
        IF rPV_ProdFlow_Voted_Lh > 16500.0 THEN
            rAlmOnTimer_s[9] := rAlmOnTimer_s[9] + rDT;
            IF rAlmOnTimer_s[9] >= 0.3 THEN
                bAlmActive[9] := TRUE;
                bAlmLatched[9] := TRUE;
                rAlmOnTimer_s[9] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[9] := 0.0;
        END_IF;
    ELSE
        IF rPV_ProdFlow_Voted_Lh < 15800.0 THEN
            rAlmOffTimer_s[9] := rAlmOffTimer_s[9] + rDT;
            IF rAlmOffTimer_s[9] >= 1.5 THEN
                bAlmActive[9] := FALSE;
                rAlmOffTimer_s[9] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[9] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[9] THEN
    bAlmLatched[9] := FALSE;
END_IF;

(* Alarm 10: Product Flow Low During Production [L/h] *)
bAlmSuppressed[10] := (iProcessMode <> 1);
IF bAlmSuppressed[10] THEN
    bAlmActive[10] := FALSE;
    rAlmOnTimer_s[10] := 0.0;
    rAlmOffTimer_s[10] := 0.0;
ELSE
    IF NOT bAlmActive[10] THEN
        IF rPV_ProdFlow_Voted_Lh < 12500.0 THEN
            rAlmOnTimer_s[10] := rAlmOnTimer_s[10] + rDT;
            IF rAlmOnTimer_s[10] >= 2.0 THEN
                bAlmActive[10] := TRUE;
                bAlmLatched[10] := TRUE;
                rAlmOnTimer_s[10] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[10] := 0.0;
        END_IF;
    ELSE
        IF rPV_ProdFlow_Voted_Lh > 13200.0 THEN
            rAlmOffTimer_s[10] := rAlmOffTimer_s[10] + rDT;
            IF rAlmOffTimer_s[10] >= 2.0 THEN
                bAlmActive[10] := FALSE;
                rAlmOffTimer_s[10] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[10] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[10] THEN
    bAlmLatched[10] := FALSE;
END_IF;

(* Alarm 11: Flash Vacuum Deaerator Loss Low [kPa] *)
bAlmSuppressed[11] := (iProcessMode <> 1);
IF bAlmSuppressed[11] THEN
    bAlmActive[11] := FALSE;
    rAlmOnTimer_s[11] := 0.0;
    rAlmOffTimer_s[11] := 0.0;
ELSE
    IF NOT bAlmActive[11] THEN
        IF rPV_FlashVac_Voted_kPa < 65.0 THEN
            rAlmOnTimer_s[11] := rAlmOnTimer_s[11] + rDT;
            IF rAlmOnTimer_s[11] >= 1.0 THEN
                bAlmActive[11] := TRUE;
                bAlmLatched[11] := TRUE;
                rAlmOnTimer_s[11] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[11] := 0.0;
        END_IF;
    ELSE
        IF rPV_FlashVac_Voted_kPa > 72.0 THEN
            rAlmOffTimer_s[11] := rAlmOffTimer_s[11] + rDT;
            IF rAlmOffTimer_s[11] >= 2.0 THEN
                bAlmActive[11] := FALSE;
                rAlmOffTimer_s[11] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[11] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[11] THEN
    bAlmLatched[11] := FALSE;
END_IF;

(* Alarm 12: Flash Vessel Sump Level HH [%] (Carryover) *)
bAlmSuppressed[12] := FALSE;
IF bAlmSuppressed[12] THEN
    bAlmActive[12] := FALSE;
    rAlmOnTimer_s[12] := 0.0;
    rAlmOffTimer_s[12] := 0.0;
ELSE
    IF NOT bAlmActive[12] THEN
        IF rAI_FlashLevel_pct > 85.0 THEN
            rAlmOnTimer_s[12] := rAlmOnTimer_s[12] + rDT;
            IF rAlmOnTimer_s[12] >= 1.0 THEN
                bAlmActive[12] := TRUE;
                bAlmLatched[12] := TRUE;
                rAlmOnTimer_s[12] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[12] := 0.0;
        END_IF;
    ELSE
        IF rAI_FlashLevel_pct < 75.0 THEN
            rAlmOffTimer_s[12] := rAlmOffTimer_s[12] + rDT;
            IF rAlmOffTimer_s[12] >= 2.0 THEN
                bAlmActive[12] := FALSE;
                rAlmOffTimer_s[12] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[12] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[12] THEN
    bAlmLatched[12] := FALSE;
END_IF;

(* Alarm 13: Homogenizer Total Pressure HH [bar] *)
bAlmSuppressed[13] := FALSE;
IF bAlmSuppressed[13] THEN
    bAlmActive[13] := FALSE;
    rAlmOnTimer_s[13] := 0.0;
    rAlmOffTimer_s[13] := 0.0;
ELSE
    IF NOT bAlmActive[13] THEN
        IF rPV_HomogTotalPress_bar > 285.0 THEN
            rAlmOnTimer_s[13] := rAlmOnTimer_s[13] + rDT;
            IF rAlmOnTimer_s[13] >= 0.2 THEN
                bAlmActive[13] := TRUE;
                bAlmLatched[13] := TRUE;
                rAlmOnTimer_s[13] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[13] := 0.0;
        END_IF;
    ELSE
        IF rPV_HomogTotalPress_bar < 270.0 THEN
            rAlmOffTimer_s[13] := rAlmOffTimer_s[13] + rDT;
            IF rAlmOffTimer_s[13] >= 1.5 THEN
                bAlmActive[13] := FALSE;
                rAlmOffTimer_s[13] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[13] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[13] THEN
    bAlmLatched[13] := FALSE;
END_IF;

(* Alarm 14: Homogenizer Total Pressure Low [bar] *)
bAlmSuppressed[14] := (iProcessMode <> 1);
IF bAlmSuppressed[14] THEN
    bAlmActive[14] := FALSE;
    rAlmOnTimer_s[14] := 0.0;
    rAlmOffTimer_s[14] := 0.0;
ELSE
    IF NOT bAlmActive[14] THEN
        IF rPV_HomogTotalPress_bar < 220.0 THEN
            rAlmOnTimer_s[14] := rAlmOnTimer_s[14] + rDT;
            IF rAlmOnTimer_s[14] >= 2.5 THEN
                bAlmActive[14] := TRUE;
                bAlmLatched[14] := TRUE;
                rAlmOnTimer_s[14] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[14] := 0.0;
        END_IF;
    ELSE
        IF rPV_HomogTotalPress_bar > 235.0 THEN
            rAlmOffTimer_s[14] := rAlmOffTimer_s[14] + rDT;
            IF rAlmOffTimer_s[14] >= 2.0 THEN
                bAlmActive[14] := FALSE;
                rAlmOffTimer_s[14] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[14] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[14] THEN
    bAlmLatched[14] := FALSE;
END_IF;

(* Alarm 15: Homogenizer Sterile Piston Seal Temp LL [deg C] *)
bAlmSuppressed[15] := (iProcessMode <> 1);
IF bAlmSuppressed[15] THEN
    bAlmActive[15] := FALSE;
    rAlmOnTimer_s[15] := 0.0;
    rAlmOffTimer_s[15] := 0.0;
ELSE
    IF NOT bAlmActive[15] THEN
        IF rAI_HomogSealSteamTemp_C < 120.0 THEN
            rAlmOnTimer_s[15] := rAlmOnTimer_s[15] + rDT;
            IF rAlmOnTimer_s[15] >= 1.0 THEN
                bAlmActive[15] := TRUE;
                bAlmLatched[15] := TRUE;
                rAlmOnTimer_s[15] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[15] := 0.0;
        END_IF;
    ELSE
        IF rAI_HomogSealSteamTemp_C > 124.0 THEN
            rAlmOffTimer_s[15] := rAlmOffTimer_s[15] + rDT;
            IF rAlmOffTimer_s[15] >= 2.0 THEN
                bAlmActive[15] := FALSE;
                rAlmOffTimer_s[15] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[15] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[15] THEN
    bAlmLatched[15] := FALSE;
END_IF;

(* Alarm 16: Homogenizer Crankcase Lube Oil Press Low [bar] *)
bAlmSuppressed[16] := NOT bDO_HomogDriveRun;
IF bAlmSuppressed[16] THEN
    bAlmActive[16] := FALSE;
    rAlmOnTimer_s[16] := 0.0;
    rAlmOffTimer_s[16] := 0.0;
ELSE
    IF NOT bAlmActive[16] THEN
        IF rAI_HomogOilPress_bar < 2.00 THEN
            rAlmOnTimer_s[16] := rAlmOnTimer_s[16] + rDT;
            IF rAlmOnTimer_s[16] >= 0.5 THEN
                bAlmActive[16] := TRUE;
                bAlmLatched[16] := TRUE;
                rAlmOnTimer_s[16] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[16] := 0.0;
        END_IF;
    ELSE
        IF rAI_HomogOilPress_bar > 2.50 THEN
            rAlmOffTimer_s[16] := rAlmOffTimer_s[16] + rDT;
            IF rAlmOffTimer_s[16] >= 2.0 THEN
                bAlmActive[16] := FALSE;
                rAlmOffTimer_s[16] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[16] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[16] THEN
    bAlmLatched[16] := FALSE;
END_IF;

(* Alarm 17: Aseptic Cooler Barrier dP Low [bar] *)
bAlmSuppressed[17] := (iProcessMode <> 1);
IF bAlmSuppressed[17] THEN
    bAlmActive[17] := FALSE;
    rAlmOnTimer_s[17] := 0.0;
    rAlmOffTimer_s[17] := 0.0;
ELSE
    IF NOT bAlmActive[17] THEN
        IF rPV_CoolerDeltaP_bar < 0.35 THEN
            rAlmOnTimer_s[17] := rAlmOnTimer_s[17] + rDT;
            IF rAlmOnTimer_s[17] >= 0.2 THEN
                bAlmActive[17] := TRUE;
                bAlmLatched[17] := TRUE;
                rAlmOnTimer_s[17] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[17] := 0.0;
        END_IF;
    ELSE
        IF rPV_CoolerDeltaP_bar > 0.55 THEN
            rAlmOffTimer_s[17] := rAlmOffTimer_s[17] + rDT;
            IF rAlmOffTimer_s[17] >= 1.5 THEN
                bAlmActive[17] := FALSE;
                rAlmOffTimer_s[17] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[17] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[17] THEN
    bAlmLatched[17] := FALSE;
END_IF;

(* Alarm 18: Final Product Outlet Temp High [deg C] *)
bAlmSuppressed[18] := (iProcessMode <> 1);
IF bAlmSuppressed[18] THEN
    bAlmActive[18] := FALSE;
    rAlmOnTimer_s[18] := 0.0;
    rAlmOffTimer_s[18] := 0.0;
ELSE
    IF NOT bAlmActive[18] THEN
        IF rAI_CoolerProdOutTemp_C > 25.0 THEN
            rAlmOnTimer_s[18] := rAlmOnTimer_s[18] + rDT;
            IF rAlmOnTimer_s[18] >= 3.0 THEN
                bAlmActive[18] := TRUE;
                bAlmLatched[18] := TRUE;
                rAlmOnTimer_s[18] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[18] := 0.0;
        END_IF;
    ELSE
        IF rAI_CoolerProdOutTemp_C < 22.5 THEN
            rAlmOffTimer_s[18] := rAlmOffTimer_s[18] + rDT;
            IF rAlmOffTimer_s[18] >= 2.0 THEN
                bAlmActive[18] := FALSE;
                rAlmOffTimer_s[18] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[18] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[18] THEN
    bAlmLatched[18] := FALSE;
END_IF;

(* Alarm 19: Culinary Steam Header Press Low [bar] *)
bAlmSuppressed[19] := (iProcessMode = 0);
IF bAlmSuppressed[19] THEN
    bAlmActive[19] := FALSE;
    rAlmOnTimer_s[19] := 0.0;
    rAlmOffTimer_s[19] := 0.0;
ELSE
    IF NOT bAlmActive[19] THEN
        IF rAI_CulinarySteamPress_bar < 5.00 THEN
            rAlmOnTimer_s[19] := rAlmOnTimer_s[19] + rDT;
            IF rAlmOnTimer_s[19] >= 2.0 THEN
                bAlmActive[19] := TRUE;
                bAlmLatched[19] := TRUE;
                rAlmOnTimer_s[19] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[19] := 0.0;
        END_IF;
    ELSE
        IF rAI_CulinarySteamPress_bar > 5.40 THEN
            rAlmOffTimer_s[19] := rAlmOffTimer_s[19] + rDT;
            IF rAlmOffTimer_s[19] >= 2.0 THEN
                bAlmActive[19] := FALSE;
                rAlmOffTimer_s[19] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[19] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[19] THEN
    bAlmLatched[19] := FALSE;
END_IF;

(* Alarm 20: Tubular Pre-Heater Fouling Index High [%] *)
bAlmSuppressed[20] := (iProcessMode <> 1);
IF bAlmSuppressed[20] THEN
    bAlmActive[20] := FALSE;
    rAlmOnTimer_s[20] := 0.0;
    rAlmOffTimer_s[20] := 0.0;
ELSE
    IF NOT bAlmActive[20] THEN
        IF rPV_FoulingIndex_pct > 35.0 THEN
            rAlmOnTimer_s[20] := rAlmOnTimer_s[20] + rDT;
            IF rAlmOnTimer_s[20] >= 10.0 THEN
                bAlmActive[20] := TRUE;
                bAlmLatched[20] := TRUE;
                rAlmOnTimer_s[20] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[20] := 0.0;
        END_IF;
    ELSE
        IF rPV_FoulingIndex_pct < 28.0 THEN
            rAlmOffTimer_s[20] := rAlmOffTimer_s[20] + rDT;
            IF rAlmOffTimer_s[20] >= 5.0 THEN
                bAlmActive[20] := FALSE;
                rAlmOffTimer_s[20] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[20] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[20] THEN
    bAlmLatched[20] := FALSE;
END_IF;

(* Alarm 21: Sterile Air Barrier Pressure LL [bar] *)
bAlmSuppressed[21] := bSIP_RequiredLatch;
IF bAlmSuppressed[21] THEN
    bAlmActive[21] := FALSE;
    rAlmOnTimer_s[21] := 0.0;
    rAlmOffTimer_s[21] := 0.0;
ELSE
    IF NOT bAlmActive[21] THEN
        IF rAI_SterileAirPress_bar < 0.80 THEN
            rAlmOnTimer_s[21] := rAlmOnTimer_s[21] + rDT;
            IF rAlmOnTimer_s[21] >= 0.5 THEN
                bAlmActive[21] := TRUE;
                bAlmLatched[21] := TRUE;
                rAlmOnTimer_s[21] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[21] := 0.0;
        END_IF;
    ELSE
        IF rAI_SterileAirPress_bar > 1.10 THEN
            rAlmOffTimer_s[21] := rAlmOffTimer_s[21] + rDT;
            IF rAlmOffTimer_s[21] >= 2.0 THEN
                bAlmActive[21] := FALSE;
                rAlmOffTimer_s[21] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[21] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[21] THEN
    bAlmLatched[21] := FALSE;
END_IF;

(* Alarm 22: Balance Tank Raw Milk Level Low [%] (Starve) *)
bAlmSuppressed[22] := (iProcessMode <> 1);
IF bAlmSuppressed[22] THEN
    bAlmActive[22] := FALSE;
    rAlmOnTimer_s[22] := 0.0;
    rAlmOffTimer_s[22] := 0.0;
ELSE
    IF NOT bAlmActive[22] THEN
        IF rAI_BalanceTankLevel_pct < 10.0 THEN
            rAlmOnTimer_s[22] := rAlmOnTimer_s[22] + rDT;
            IF rAlmOnTimer_s[22] >= 1.5 THEN
                bAlmActive[22] := TRUE;
                bAlmLatched[22] := TRUE;
                rAlmOnTimer_s[22] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[22] := 0.0;
        END_IF;
    ELSE
        IF rAI_BalanceTankLevel_pct > 16.0 THEN
            rAlmOffTimer_s[22] := rAlmOffTimer_s[22] + rDT;
            IF rAlmOffTimer_s[22] >= 2.0 THEN
                bAlmActive[22] := FALSE;
                rAlmOffTimer_s[22] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[22] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[22] THEN
    bAlmLatched[22] := FALSE;
END_IF;

(* Alarm 23: Total Solids Flash Dilution Drift [%] (>0.4%) *)
bAlmSuppressed[23] := (iProcessMode <> 1);
IF bAlmSuppressed[23] THEN
    bAlmActive[23] := FALSE;
    rAlmOnTimer_s[23] := 0.0;
    rAlmOffTimer_s[23] := 0.0;
ELSE
    IF NOT bAlmActive[23] THEN
        IF ABS(rPV_TotalSolidsOut_pct - rSP_RawMilkTotalSolids_pct) > 0.40 THEN
            rAlmOnTimer_s[23] := rAlmOnTimer_s[23] + rDT;
            IF rAlmOnTimer_s[23] >= 5.0 THEN
                bAlmActive[23] := TRUE;
                bAlmLatched[23] := TRUE;
                rAlmOnTimer_s[23] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[23] := 0.0;
        END_IF;
    ELSE
        IF ABS(rPV_TotalSolidsOut_pct - rSP_RawMilkTotalSolids_pct) < 0.25 THEN
            rAlmOffTimer_s[23] := rAlmOffTimer_s[23] + rDT;
            IF rAlmOffTimer_s[23] >= 3.0 THEN
                bAlmActive[23] := FALSE;
                rAlmOffTimer_s[23] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[23] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[23] THEN
    bAlmLatched[23] := FALSE;
END_IF;

(* Alarm 24: Microbial Lethality F0 Below Target [min] *)
bAlmSuppressed[24] := (iProcessMode <> 1);
IF bAlmSuppressed[24] THEN
    bAlmActive[24] := FALSE;
    rAlmOnTimer_s[24] := 0.0;
    rAlmOffTimer_s[24] := 0.0;
ELSE
    IF NOT bAlmActive[24] THEN
        IF rPV_Lethality_F0_min < 14.0 THEN
            rAlmOnTimer_s[24] := rAlmOnTimer_s[24] + rDT;
            IF rAlmOnTimer_s[24] >= 1.0 THEN
                bAlmActive[24] := TRUE;
                bAlmLatched[24] := TRUE;
                rAlmOnTimer_s[24] := 0.0;
            END_IF;
        ELSE
            rAlmOnTimer_s[24] := 0.0;
        END_IF;
    ELSE
        IF rPV_Lethality_F0_min > 16.0 THEN
            rAlmOffTimer_s[24] := rAlmOffTimer_s[24] + rDT;
            IF rAlmOffTimer_s[24] >= 2.0 THEN
                bAlmActive[24] := FALSE;
                rAlmOffTimer_s[24] := 0.0;
            END_IF;
        ELSE
            rAlmOffTimer_s[24] := 0.0;
        END_IF;
    END_IF;
END_IF;
IF bCmdAckAlarms AND NOT bPrevAckEdge AND NOT bAlmActive[24] THEN
    bAlmLatched[24] := FALSE;
END_IF;

(* Aggregate Critical Priority 1 (HH/LL) & General Active Alarm Flags *)
bAnyAlarmHH := FALSE;
bAnyAlarmActive := FALSE;
FOR iIdx := 1 TO 24 DO
    IF bAlmActive[iIdx] OR bAlmLatched[iIdx] THEN
        bAnyAlarmActive := TRUE;
        IF iAlmPriority[iIdx] = 1 THEN
            bAnyAlarmHH := TRUE;
        END_IF;
    END_IF;
END_FOR;
bPrevAckEdge := bCmdAckAlarms;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 PL e       *)
(* Dual-Channel Discrepancy (150 ms max), Force-Guided Contactor EDM, and      *)
(* FDA PMO / 3-A Legal Thermal & Sterile Barrier Flow Diversion (FDV601/SDV201)*)
(* ============================================================================ *)

(* 1. Dual-Channel E-Stop Discrepancy & Latch [150 ms] *)
IF bSI_EStop_ChA_OK <> bSI_EStop_ChB_OK THEN
    rSF_EStop_DiscTimer_s := rSF_EStop_DiscTimer_s + rDT;
    IF rSF_EStop_DiscTimer_s >= 0.150 THEN
        bSF_EStop_Fault := TRUE;
    END_IF;
ELSE
    rSF_EStop_DiscTimer_s := 0.0;
    IF bSI_EStop_ChA_OK AND bSI_EStop_ChB_OK AND bCmdClear THEN
        bSF_EStop_Fault := FALSE;
    END_IF;
END_IF;

(* 2. Dual-Channel Safety Guard Doors (Homogenizer / DSI Vault) [150 ms] *)
IF bSI_GuardDoors_ChA_OK <> bSI_GuardDoors_ChB_OK THEN
    rSF_Guard_DiscTimer_s := rSF_Guard_DiscTimer_s + rDT;
    IF rSF_Guard_DiscTimer_s >= 0.150 THEN
        bSF_Guard_Fault := TRUE;
    END_IF;
ELSE
    rSF_Guard_DiscTimer_s := 0.0;
    IF bSI_GuardDoors_ChA_OK AND bSI_GuardDoors_ChB_OK AND bCmdClear THEN
        bSF_Guard_Fault := FALSE;
    END_IF;
END_IF;

(* 3. Force-Guided Contactor EDM Monitoring for Homogenizer & Pumps [250 ms] *)
IF bDO_HomogDriveRun AND NOT bSI_ContactorEDM_OK THEN
    rSF_EDM_Timer_s := rSF_EDM_Timer_s + rDT;
    IF rSF_EDM_Timer_s >= 0.250 THEN
        bSF_EDM_Fault := TRUE;
    END_IF;
ELSIF NOT bDO_HomogDriveRun AND NOT bSI_ContactorEDM_OK THEN
    rSF_EDM_Timer_s := rSF_EDM_Timer_s + rDT;
    IF rSF_EDM_Timer_s >= 0.250 THEN
        bSF_EDM_Fault := TRUE;
    END_IF;
ELSE
    rSF_EDM_Timer_s := 0.0;
    IF bCmdClear AND bSI_ContactorEDM_OK THEN
        bSF_EDM_Fault := FALSE;
    END_IF;
END_IF;

(* 4. Cat 4 Dual-Channel Flow Diverter Valve (FDV601) Position & Discrepancy *)
IF (bSI_FDV601_Forward_ChA <> bSI_FDV601_Forward_ChB) OR
   (bSI_FDV601_Divert_ChA <> bSI_FDV601_Divert_ChB) OR
   (bSI_FDV601_Forward_ChA AND bSI_FDV601_Divert_ChA) THEN
    rSF_FDV_DiscTimer_s := rSF_FDV_DiscTimer_s + rDT;
    IF rSF_FDV_DiscTimer_s >= 0.200 THEN
        bSF_FDV_Fault := TRUE;
    END_IF;
ELSIF bDO_FDV601_CmdForward AND NOT (bSI_FDV601_Forward_ChA AND bSI_FDV601_Forward_ChB) THEN
    rSF_FDV_DiscTimer_s := rSF_FDV_DiscTimer_s + rDT;
    IF rSF_FDV_DiscTimer_s >= 0.500 THEN
        bSF_FDV_Fault := TRUE;
    END_IF;
ELSIF NOT bDO_FDV601_CmdForward AND NOT (bSI_FDV601_Divert_ChA AND bSI_FDV601_Divert_ChB) THEN
    rSF_FDV_DiscTimer_s := rSF_FDV_DiscTimer_s + rDT;
    IF rSF_FDV_DiscTimer_s >= 0.500 THEN
        bSF_FDV_Fault := TRUE;
    END_IF;
ELSE
    rSF_FDV_DiscTimer_s := 0.0;
    IF bCmdClear THEN
        bSF_FDV_Fault := FALSE;
    END_IF;
END_IF;

(* 5. Dual-Channel Steam Shutoff Valve (SDV201) Feedback Verification *)
IF (bSI_SDV201_Closed_ChA <> bSI_SDV201_Closed_ChB) THEN
    rSF_SDV_DiscTimer_s := rSF_SDV_DiscTimer_s + rDT;
    IF rSF_SDV_DiscTimer_s >= 0.200 THEN
        bSF_SDV_Fault := TRUE;
    END_IF;
ELSIF NOT bDO_SDV201_SteamPermit AND NOT (bSI_SDV201_Closed_ChA AND bSI_SDV201_Closed_ChB) THEN
    rSF_SDV_DiscTimer_s := rSF_SDV_DiscTimer_s + rDT;
    IF rSF_SDV_DiscTimer_s >= 0.600 THEN
        bSF_SDV_Fault := TRUE;
    END_IF;
ELSE
    rSF_SDV_DiscTimer_s := 0.0;
    IF bCmdClear THEN
        bSF_SDV_Fault := FALSE;
    END_IF;
END_IF;

(* 6. Legal Thermal UHT Diversion & Aseptic Boundary Breach Detection *)
bSF_ThermalDivert := (rPV_HoldTemp_Voted_C < 138.5) OR
                     (rPV_HoldPress_Voted_bar < 4.00) OR
                     (rPV_HoldPress_Voted_bar < (rSatPressAtHoldTemp_bar + 0.25)) OR
                     (rPV_ProdFlow_Voted_Lh > 16500.0) OR
                     (rPV_ResidenceTime_s < 3.64) OR
                     (iT1_VoteMode = 0) OR (iT2_VoteMode = 0) OR (iT4_VoteMode = 0);

bSF_BarrierDivert := (rPV_CoolerDeltaP_bar < 0.35) OR
                     (rAI_HomogSealSteamTemp_C < 120.0) OR
                     (rAI_SterileAirPress_bar < 0.80);

(* If aseptic barrier or thermal lethality is breached during Production, require full SIP *)
IF (iProcessMode = 1) AND (bSF_ThermalDivert OR bSF_BarrierDivert) THEN
    bSIP_RequiredLatch := TRUE;
    bSIP_CompletedValid := FALSE;
END_IF;

bAsepticIntegrityOK := NOT bSF_ThermalDivert AND NOT bSF_BarrierDivert AND
                       NOT bSF_FDV_Fault AND NOT bSIP_RequiredLatch AND bSIP_CompletedValid;

(* 7. Master ISO 13849-1 Cat 4 PL e Hard Safety Trip Consolidation *)
bSafetyTripActive := NOT (bSI_EStop_ChA_OK AND bSI_EStop_ChB_OK) OR
                     NOT (bSI_GuardDoors_ChA_OK AND bSI_GuardDoors_ChB_OK) OR
                     bSF_EStop_Fault OR bSF_Guard_Fault OR bSF_EDM_Fault OR
                     bSF_FDV_Fault OR bSF_SDV_Fault OR
                     (rPV_HoldPress_Voted_bar > 6.20) OR
                     (rPV_HomogTotalPress_bar > 295.0);

(* Hardwired Safety Override on Critical Final Elements *)
IF bSafetyTripActive THEN
    bDO_FDV601_CmdForward := FALSE;
    bDO_SDV201_SteamPermit := FALSE;
    bDO_HomogDriveRun := FALSE;
    bDO_CIP_CausticDose := FALSE;
    bDO_CIP_AcidDose := FALSE;
    rAO_CV102_PreheatSteam_pct := 0.0;
    rAO_CV201_DSI_Steam_pct := 0.0;
    rAO_P101_FeedPump_pct := 0.0;
    rAO_P201_DSI_Extract_pct := 0.0;
    rAO_P301_VacPump_pct := 0.0;
    rAO_HM401_Stage1Act_pct := 0.0;
    rAO_HM402_Stage2Act_pct := 0.0;
ELSIF (iProcessMode = 1) AND (bSF_ThermalDivert OR bSF_BarrierDivert) THEN
    (* Immediate Safe Flow Diversion (< 1 scan) while preserving circulation *)
    bDO_FDV601_CmdForward := FALSE;
END_IF;

(* ============================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY & 50-BATCH ROLLING SPC Cpk ENGINE      *)
(* Updates 50-sample circular SPC buffers every 10.0 s during Production and    *)
(* computes exact Mean, StdDev, and Process Capability Cpk for Holding Temp,    *)
(* Homogenizer Pressure, Flash Vacuum, and F0 Lethality.                        *)
(* ============================================================================ *)

(* --- 1. 50-Batch Rolling SPC Sampling (Every 10.0 s in EXECUTE Production) --- *)
IF (iPackML_State = 5) AND (iProcessMode = 1) AND bAsepticIntegrityOK THEN
    rSPC_SampleTimer_s := rSPC_SampleTimer_s + rDT;
    IF rSPC_SampleTimer_s >= 10.0 THEN
        rSPC_SampleTimer_s := 0.0;
        rSPC_Buf_HoldTemp[iSPC_WriteIdx] := rPV_HoldTemp_Voted_C;
        rSPC_Buf_HomogPress[iSPC_WriteIdx] := rPV_HomogTotalPress_bar;
        rSPC_Buf_FlashVac[iSPC_WriteIdx] := rPV_FlashVac_Voted_kPa;
        rSPC_Buf_F0[iSPC_WriteIdx] := rPV_Lethality_F0_min;
        iSPC_WriteIdx := iSPC_WriteIdx + 1;
        IF iSPC_WriteIdx > 50 THEN iSPC_WriteIdx := 1; END_IF;
        IF iSPC_SampleCount < 50 THEN iSPC_SampleCount := iSPC_SampleCount + 1; END_IF;
    END_IF;
ELSE
    rSPC_SampleTimer_s := 0.0;
END_IF;

(* --- 2. Compute SPC Mean, Variance, StdDev & Cpk Across 50-Sample Ring --- *)
IF iSPC_SampleCount >= 2 THEN
    (* A. Holding Tube Temperature Cpk (USL = 144.5 C, LSL = 139.5 C) *)
    rTmpSum := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpSum := rTmpSum + rSPC_Buf_HoldTemp[iIdx];
    END_FOR;
    rSPC_Temp_Mean_C := rTmpSum / 50.0;
    rTmpVar := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rSPC_Buf_HoldTemp[iIdx] - rSPC_Temp_Mean_C;
        rTmpVar := rTmpVar + (rTmpVal * rTmpVal);
    END_FOR;
    rTmpStd := SQRT(rTmpVar / 49.0);
    IF rTmpStd < 0.02 THEN rTmpStd := 0.02; END_IF;
    IF ((144.5 - rSPC_Temp_Mean_C) / (3.0 * rTmpStd)) < ((rSPC_Temp_Mean_C - 139.5) / (3.0 * rTmpStd)) THEN
        rSPC_Temp_Cpk := (144.5 - rSPC_Temp_Mean_C) / (3.0 * rTmpStd);
    ELSE
        rSPC_Temp_Cpk := (rSPC_Temp_Mean_C - 139.5) / (3.0 * rTmpStd);
    END_IF;

    (* B. Homogenizer Total Pressure Cpk (USL = 265.0 bar, LSL = 235.0 bar) *)
    rTmpSum := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpSum := rTmpSum + rSPC_Buf_HomogPress[iIdx];
    END_FOR;
    rTmpSum := rTmpSum / 50.0;
    rTmpVar := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rSPC_Buf_HomogPress[iIdx] - rTmpSum;
        rTmpVar := rTmpVar + (rTmpVal * rTmpVal);
    END_FOR;
    rTmpStd := SQRT(rTmpVar / 49.0);
    IF rTmpStd < 0.25 THEN rTmpStd := 0.25; END_IF;
    IF ((265.0 - rTmpSum) / (3.0 * rTmpStd)) < ((rTmpSum - 235.0) / (3.0 * rTmpStd)) THEN
        rSPC_Homog_Cpk := (265.0 - rTmpSum) / (3.0 * rTmpStd);
    ELSE
        rSPC_Homog_Cpk := (rTmpSum - 235.0) / (3.0 * rTmpStd);
    END_IF;

    (* C. Flash Deaerator Vacuum Cpk (USL = 85.0 kPa, LSL = 75.0 kPa) *)
    rTmpSum := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpSum := rTmpSum + rSPC_Buf_FlashVac[iIdx];
    END_FOR;
    rTmpSum := rTmpSum / 50.0;
    rTmpVar := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rSPC_Buf_FlashVac[iIdx] - rTmpSum;
        rTmpVar := rTmpVar + (rTmpVal * rTmpVal);
    END_FOR;
    rTmpStd := SQRT(rTmpVar / 49.0);
    IF rTmpStd < 0.10 THEN rTmpStd := 0.10; END_IF;
    IF ((85.0 - rTmpSum) / (3.0 * rTmpStd)) < ((rTmpSum - 75.0) / (3.0 * rTmpStd)) THEN
        rSPC_Vac_Cpk := (85.0 - rTmpSum) / (3.0 * rTmpStd);
    ELSE
        rSPC_Vac_Cpk := (rTmpSum - 75.0) / (3.0 * rTmpStd);
    END_IF;

    (* D. F0 Microbial Lethality Rolling Mean [min] *)
    rTmpSum := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpSum := rTmpSum + rSPC_Buf_F0[iIdx];
    END_FOR;
    rSPC_F0_Mean_min := rTmpSum / 50.0;
END_IF;

(* --- 3. 32-Bit Bit-Packed Telemetry & Diagnostic Registers (PROFINET / OPC-UA) --- *)
dwStatusWord01 := INT_TO_DWORD(iPackML_State AND 16#1F)
               OR SHL(INT_TO_DWORD(iProcessMode AND 16#07), 5)
               OR SHL(BOOL_TO_DWORD(bAsepticIntegrityOK), 8)
               OR SHL(BOOL_TO_DWORD(bSIP_CompletedValid), 9)
               OR SHL(BOOL_TO_DWORD(bSIP_RequiredLatch), 10)
               OR SHL(BOOL_TO_DWORD(bCIP_CompletedClean), 11)
               OR SHL(BOOL_TO_DWORD(bDO_FDV601_CmdForward), 12)
               OR SHL(BOOL_TO_DWORD(bDO_SDV201_SteamPermit), 13)
               OR SHL(BOOL_TO_DWORD(bDO_HomogDriveRun), 14)
               OR SHL(BOOL_TO_DWORD(bDO_SterileAirValve), 15)
               OR SHL(BOOL_TO_DWORD(bManualOverrideMPC), 16)
               OR SHL(BOOL_TO_DWORD(bSafetyTripActive), 17)
               OR SHL(BOOL_TO_DWORD(bAnyAlarmHH), 18)
               OR SHL(BOOL_TO_DWORD(bAnyAlarmActive), 19)
               OR SHL(INT_TO_DWORD(iCIP_Step AND 16#3F), 20)
               OR SHL(INT_TO_DWORD(iSIP_Step AND 16#3F), 26);

dwTMR_DiagWord := INT_TO_DWORD(iT1_VoteMode AND 16#03)
               OR SHL(INT_TO_DWORD(iT2_VoteMode AND 16#03), 2)
               OR SHL(INT_TO_DWORD(iT3_VoteMode AND 16#03), 4)
               OR SHL(INT_TO_DWORD(iT4_VoteMode AND 16#03), 6)
               OR SHL(BOOL_TO_DWORD(bT1_DiscAlarm_AB OR bT1_DiscAlarm_BC OR bT1_DiscAlarm_CA), 8)
               OR SHL(BOOL_TO_DWORD(bT2_DiscAlarm_AB OR bT2_DiscAlarm_BC OR bT2_DiscAlarm_CA), 9)
               OR SHL(BOOL_TO_DWORD(bT3_DiscAlarm_AB OR bT3_DiscAlarm_BC OR bT3_DiscAlarm_CA), 10)
               OR SHL(BOOL_TO_DWORD(bT4_DiscAlarm_AB OR bT4_DiscAlarm_BC OR bT4_DiscAlarm_CA), 11)
               OR SHL(BOOL_TO_DWORD(bPreheatTempDisc), 12)
               OR SHL(BOOL_TO_DWORD(NOT bT1_ChA_Valid), 13) OR SHL(BOOL_TO_DWORD(NOT bT1_ChB_Valid), 14) OR SHL(BOOL_TO_DWORD(NOT bT1_ChC_Valid), 15)
               OR SHL(BOOL_TO_DWORD(NOT bT2_ChA_Valid), 16) OR SHL(BOOL_TO_DWORD(NOT bT2_ChB_Valid), 17) OR SHL(BOOL_TO_DWORD(NOT bT2_ChC_Valid), 18)
               OR SHL(BOOL_TO_DWORD(NOT bT3_ChA_Valid), 19) OR SHL(BOOL_TO_DWORD(NOT bT3_ChB_Valid), 20) OR SHL(BOOL_TO_DWORD(NOT bT3_ChC_Valid), 21)
               OR SHL(BOOL_TO_DWORD(NOT bT4_ChA_Valid), 22) OR SHL(BOOL_TO_DWORD(NOT bT4_ChB_Valid), 23) OR SHL(BOOL_TO_DWORD(NOT bT4_ChC_Valid), 24);

dwAlarmWord01 := 16#00000000;
FOR iIdx := 1 TO 24 DO
    IF bAlmActive[iIdx] THEN
        dwAlarmWord01 := dwAlarmWord01 OR SHL(DWORD#1, iIdx - 1);
    END_IF;
END_FOR;
dwAlarmWord01 := dwAlarmWord01
              OR SHL(BOOL_TO_DWORD(bAnyAlarmHH), 24)
              OR SHL(BOOL_TO_DWORD(bAnyAlarmActive), 25);

dwSafetyWord01 := BOOL_TO_DWORD(bSI_EStop_ChA_OK)
               OR SHL(BOOL_TO_DWORD(bSI_EStop_ChB_OK), 1)
               OR SHL(BOOL_TO_DWORD(bSI_GuardDoors_ChA_OK), 2)
               OR SHL(BOOL_TO_DWORD(bSI_GuardDoors_ChB_OK), 3)
               OR SHL(BOOL_TO_DWORD(bSI_FDV601_Forward_ChA), 4)
               OR SHL(BOOL_TO_DWORD(bSI_FDV601_Forward_ChB), 5)
               OR SHL(BOOL_TO_DWORD(bSI_FDV601_Divert_ChA), 6)
               OR SHL(BOOL_TO_DWORD(bSI_FDV601_Divert_ChB), 7)
               OR SHL(BOOL_TO_DWORD(bSI_SDV201_Closed_ChA), 8)
               OR SHL(BOOL_TO_DWORD(bSI_SDV201_Closed_ChB), 9)
               OR SHL(BOOL_TO_DWORD(bSI_ContactorEDM_OK), 10)
               OR SHL(BOOL_TO_DWORD(bSF_EStop_Fault), 11)
               OR SHL(BOOL_TO_DWORD(bSF_Guard_Fault), 12)
               OR SHL(BOOL_TO_DWORD(bSF_FDV_Fault), 13)
               OR SHL(BOOL_TO_DWORD(bSF_SDV_Fault), 14)
               OR SHL(BOOL_TO_DWORD(bSF_EDM_Fault), 15)
               OR SHL(BOOL_TO_DWORD(bSF_ThermalDivert), 16)
               OR SHL(BOOL_TO_DWORD(bSF_BarrierDivert), 17)
               OR SHL(BOOL_TO_DWORD(bSafetyTripActive), 18);

END_FUNCTION_BLOCK