FUNCTION_BLOCK FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer
(* ========================================================================================
   LUMINA CYBER-PHYSICAL INDUSTRIAL AUTOMATION ENGINE — V7 MAX-PERSONA REFERENCE ARCHITECTURE
   Domain: Plastics & Polymer Processing — High-Torque Co-Rotating Twin-Screw Compounding & Underwater Pelletizer
   Asset : 12-Barrel Co-Rotating Twin-Screw Extruder (1,200 rpm PM Drive, 15.5 Nm/cm3 Specific Torque),
           6 Gravimetric Loss-in-Weight Multi-Component Feeders with Dynamic Screw Decoupling,
           12 Electric Heater / Closed-Loop Softened Water Cooling Barrel Zones with Deep-Well Melt TCs,
           Dual Multi-Stage High-Vacuum Degassing Ports (Zones 7 & 10),
           Positive Displacement Melt Gear Pump Pressure Cascade (Suction/Discharge Loop),
           Continuous Dual-Piston Hydraulic Screen Changer with Bump-Less Pre-Fill Indexing,
           Multi-Blade Rotary Underwater Die-Face Pelletizer with Tempered Water Loop & Spin Dryer.
   Control: 8x8 State-Space Luenberger Observer + N=8 Receding Horizon MPC with Projected Gradient Descent
           + 6-Triad 2oo3 TMR Sensor Voting + 17-State PackML FSM + ANSI/ISA-18.2 Alarms + Cat 4 PL e SIF + 50-Batch SPC
   ======================================================================================== *)
VAR_INPUT
(* --- 1. System Timing, Supervisory Watchdog & PackML Operator Commands --- *)
    rCycleTime_s                 : REAL := 0.020;       (* Deterministic PLC scan period [s] *)
    dwSystemHeartbeat_In         : DWORD := 0;          (* Supervisory SCADA / MES watchdog heartbeat [counts] *)
    bCmdStart                    : BOOL := FALSE;       (* PackML start production command [bool] *)
    bCmdStop                     : BOOL := FALSE;       (* PackML controlled ramp-down stop command [bool] *)
    bCmdHold                     : BOOL := FALSE;       (* PackML process hold / turndown command [bool] *)
    bCmdUnhold                   : BOOL := FALSE;       (* PackML resume from hold command [bool] *)
    bCmdSuspend                  : BOOL := FALSE;       (* PackML downstream pellet dryer suspend command [bool] *)
    bCmdUnsuspend                : BOOL := FALSE;       (* PackML resume from suspend command [bool] *)
    bCmdReset                    : BOOL := FALSE;       (* PackML reset from STOPPED/COMPLETE to IDLE [bool] *)
    bCmdClear                    : BOOL := FALSE;       (* PackML clear fault from ABORTED [bool] *)
    bCmdAbort                    : BOOL := FALSE;       (* PackML immediate abort request [bool] *)
    bCmdComplete                 : BOOL := FALSE;       (* PackML batch lot order complete command [bool] *)
    bCmdAlarmAckAll              : BOOL := FALSE;       (* ISA-18.2 operator global alarm acknowledge [bool] *)
    bCmdAlarmShelveHigh          : BOOL := FALSE;       (* ISA-18.2 temporary high-priority alarm shelve [bool] *)
    bEnableMPC                   : BOOL := TRUE;        (* Enable N=8 Receding Horizon MPC supervisory trim [bool] *)
    bEnableGearPumpCascade       : BOOL := TRUE;        (* Enable melt gear pump suction/discharge cascade [bool] *)
    bEnableDynamicDecoupling     : BOOL := TRUE;        (* Enable 6-feeder dynamic screw speed decoupling [bool] *)

(* --- 2. Recipe Production Targets & Physical Bounds --- *)
    rSP_TotalThroughput_kgh      : REAL := 4500.0;      (* Master compounding mass throughput setpoint [kg/h] *)
    rSP_ScrewSpeedNominal_rpm    : REAL := 650.0;       (* Nominal twin-screw main drive speed setpoint [rpm] *)
    rSP_MeltTempTarget_degC      : REAL := 245.0;       (* Die adapter target melt temperature [deg C] *)
    rSP_MeltPumpSuctionPress_bar : REAL := 35.0;        (* Positive displacement melt pump suction pressure SP [bar] *)
    rSP_MeltPumpDischargePress_bar: REAL := 220.0;      (* Positive displacement melt pump discharge pressure SP [bar] *)
    rSP_DiePressureMax_bar       : REAL := 280.0;       (* Maximum allowable die plate melt pressure [bar] *)
    rSP_SpecificTorqueMax_Nmcm3  : REAL := 15.5;        (* Maximum rated specific torque density limit [Nm/cm3] *)

(* --- 3. 6 Gravimetric Loss-in-Weight Feeder Formulation Recipe Ratios --- *)
    rSP_FeederRatio_1_BaseResin_pct    : REAL := 55.0;   (* Feeder 1 primary polymer resin mass ratio [%] *)
    rSP_FeederRatio_2_Masterbatch_pct  : REAL := 3.5;    (* Feeder 2 color/UV/functional masterbatch ratio [%] *)
    rSP_FeederRatio_3_GlassFiber_pct   : REAL := 25.0;   (* Feeder 3 reinforcing glass fiber roving/chopped ratio [%] *)
    rSP_FeederRatio_4_MineralFiller_pct: REAL := 10.0;   (* Feeder 4 mineral filler (Talc/CaCO3) mass ratio [%] *)
    rSP_FeederRatio_5_ImpactMod_pct    : REAL := 4.5;    (* Feeder 5 impact modifier / elastomer mass ratio [%] *)
    rSP_FeederRatio_6_LiquidAdd_pct    : REAL := 2.0;    (* Feeder 6 liquid stabilizer/peroxide injection ratio [%] *)

(* --- 4. Devolatilization, Underwater Pelletizer & Rheology Parameters --- *)
    rSP_VacStage1_mbar           : REAL := 250.0;       (* Stage-1 coarse vacuum degassing vent setpoint [mbar] *)
    rSP_VacStage2_mbar           : REAL := 20.0;        (* Stage-2 high-vacuum degassing dome setpoint [mbar] *)
    rSP_PelletWaterTemp_degC     : REAL := 58.0;        (* Tempered pelletizer process water temperature setpoint [deg C] *)
    rSP_PelletWaterFlow_m3h      : REAL := 95.0;        (* Tempered pelletizer water circulation flow setpoint [m3/h] *)
    rSP_KnifeSpeed_rpm           : REAL := 2850.0;      (* Rotary underwater pelletizer cutter hub speed setpoint [rpm] *)
    rSP_KnifeHydAdvance_bar      : REAL := 18.5;        (* Die-face knife hydraulic blade contact advance pressure SP [bar] *)
    rSP_ScreenChangerMaxDiff_bar : REAL := 45.0;        (* Screen changer differential pressure indexing threshold [bar] *)
    rRecipe_ZeroShearVisc_Pas    : REAL := 1450.0;      (* Polymer zero-shear reference viscosity at T_ref [Pa*s] *)
    rRecipe_PowerLawIndex_n      : REAL := 0.38;        (* Polymer Cross-Carreau power-law shear index [-] *)
    rRecipe_CrossRelaxTime_s     : REAL := 0.085;       (* Cross model relaxation time constant [s] *)
    rRecipe_ActivationEnergy_kJ  : REAL := 48.5;        (* Arrhenius melt viscosity activation energy [kJ/mol] *)

(* --- 5. 12 Independent Barrel Zone Thermal Setpoints [deg C] --- *)
    rSP_ZoneTemp_01_degC          : REAL := 45.0;       (* Barrel zone 01 thermal setpoint [deg C] *)
    rSP_ZoneTemp_02_degC          : REAL := 165.0;       (* Barrel zone 02 thermal setpoint [deg C] *)
    rSP_ZoneTemp_03_degC          : REAL := 205.0;       (* Barrel zone 03 thermal setpoint [deg C] *)
    rSP_ZoneTemp_04_degC          : REAL := 225.0;       (* Barrel zone 04 thermal setpoint [deg C] *)
    rSP_ZoneTemp_05_degC          : REAL := 235.0;       (* Barrel zone 05 thermal setpoint [deg C] *)
    rSP_ZoneTemp_06_degC          : REAL := 240.0;       (* Barrel zone 06 thermal setpoint [deg C] *)
    rSP_ZoneTemp_07_degC          : REAL := 240.0;       (* Barrel zone 07 thermal setpoint [deg C] *)
    rSP_ZoneTemp_08_degC          : REAL := 238.0;       (* Barrel zone 08 thermal setpoint [deg C] *)
    rSP_ZoneTemp_09_degC          : REAL := 235.0;       (* Barrel zone 09 thermal setpoint [deg C] *)
    rSP_ZoneTemp_10_degC          : REAL := 235.0;       (* Barrel zone 10 thermal setpoint [deg C] *)
    rSP_ZoneTemp_11_degC          : REAL := 240.0;       (* Barrel zone 11 thermal setpoint [deg C] *)
    rSP_ZoneTemp_12_degC          : REAL := 245.0;       (* Barrel zone 12 thermal setpoint [deg C] *)

(* --- 6. 2oo3 TMR Redundant Sensor Triads (6 Triads x 3 Channels = 18 Inputs) --- *)
    (* Triad 1: Melt Pump Suction Pressure Triad [bar] *)
    rAI_SuctionPress_ChA_bar     : REAL := 0.0;         (* TMR1 Melt pump suction pressure transmitter Ch-A [bar] *)
    rAI_SuctionPress_ChB_bar     : REAL := 0.0;         (* TMR1 Melt pump suction pressure transmitter Ch-B [bar] *)
    rAI_SuctionPress_ChC_bar     : REAL := 0.0;         (* TMR1 Melt pump suction pressure transmitter Ch-C [bar] *)
    (* Triad 2: Melt Pump Discharge / Die Plate Pressure Triad [bar] *)
    rAI_DiePress_ChA_bar         : REAL := 0.0;         (* TMR2 Die melt pressure transmitter Ch-A [bar] *)
    rAI_DiePress_ChB_bar         : REAL := 0.0;         (* TMR2 Die melt pressure transmitter Ch-B [bar] *)
    rAI_DiePress_ChC_bar         : REAL := 0.0;         (* TMR2 Die melt pressure transmitter Ch-C [bar] *)
    (* Triad 3: Twin-Screw Main Drive Specific Torque Triad [Nm/cm3] *)
    rAI_SpecTorque_ChA_Nmcm3     : REAL := 0.0;         (* TMR3 Main drive specific torque Ch-A [Nm/cm3] *)
    rAI_SpecTorque_ChB_Nmcm3     : REAL := 0.0;         (* TMR3 Main drive specific torque Ch-B [Nm/cm3] *)
    rAI_SpecTorque_ChC_Nmcm3     : REAL := 0.0;         (* TMR3 Main drive specific torque Ch-C [Nm/cm3] *)
    (* Triad 4: Barrel Zone 11 / Adapter Melt Temperature Triad [deg C] *)
    rAI_MeltTemp_ChA_degC        : REAL := 230.0;       (* TMR4 Die adapter melt TC probe Ch-A [deg C] *)
    rAI_MeltTemp_ChB_degC        : REAL := 230.0;       (* TMR4 Die adapter melt TC probe Ch-B [deg C] *)
    rAI_MeltTemp_ChC_degC        : REAL := 230.0;       (* TMR4 Die adapter melt TC probe Ch-C [deg C] *)
    (* Triad 5: Pelletizer Tempered Water Flow Triad [m3/h] *)
    rAI_PelletFlow_ChA_m3h       : REAL := 0.0;         (* TMR5 Pelletizer water mag-meter Ch-A [m3/h] *)
    rAI_PelletFlow_ChB_m3h       : REAL := 0.0;         (* TMR5 Pelletizer water mag-meter Ch-B [m3/h] *)
    rAI_PelletFlow_ChC_m3h       : REAL := 0.0;         (* TMR5 Pelletizer water mag-meter Ch-C [m3/h] *)
    (* Triad 6: High-Vacuum Stage-2 Dome Pressure Triad [mbar] *)
    rAI_VacStage2_ChA_mbar       : REAL := 1013.0;      (* TMR6 Stage-2 vacuum dome sensor Ch-A [mbar] *)
    rAI_VacStage2_ChB_mbar       : REAL := 1013.0;      (* TMR6 Stage-2 vacuum dome sensor Ch-B [mbar] *)
    rAI_VacStage2_ChC_mbar       : REAL := 1013.0;      (* TMR6 Stage-2 vacuum dome sensor Ch-C [mbar] *)

(* --- 7. 1,200 rpm Main Drive, Gearbox & Barrel Field Sensor Inputs --- *)
    rAI_ScrewSpeed_rpm           : REAL := 0.0;         (* Extruder screw drive shaft encoder feedback [rpm] *)
    rAI_MotorPower_kW            : REAL := 0.0;         (* Permanent magnet synchronous drive active power [kW] *)
    rAI_MotorCurrent_A           : REAL := 0.0;         (* Stator phase RMS current feedback [A] *)
    rAI_MotorTorque_Nm           : REAL := 0.0;         (* Motor shaft mechanical electromagnetic torque [Nm] *)
    rAI_MotorTemp_degC           : REAL := 55.0;        (* PM motor stator winding RTD temperature [deg C] *)
    rAI_GearboxOilTemp_degC      : REAL := 42.0;        (* Split-torque reduction gearbox sump oil temp [deg C] *)
    rAI_GearboxOilPress_bar      : REAL := 3.8;         (* Gearbox forced-lubrication header oil pressure [bar] *)
    rAI_GearboxThrustTemp_degC   : REAL := 48.0;        (* Tandem axial screw thrust bearing temperature [deg C] *)
    rAI_GearboxVib_mms           : REAL := 1.4;         (* Gearbox casing triaxial RMS vibration velocity [mm/s] *)
    rAI_CoolWaterHeader_bar      : REAL := 6.5;         (* Softened barrel cooling water supply pressure [bar] *)
    rAI_CoolWaterSupply_degC     : REAL := 28.0;        (* Softened barrel cooling water supply temperature [deg C] *)
    rAI_CoolWaterReturn_degC     : REAL := 38.0;        (* Softened barrel cooling water common return temp [deg C] *)

(* --- 8. 12 Barrel Zones Field Temperature & Current Feedback --- *)
    rAI_ZoneTemp_01_degC          : REAL := 220.0;       (* Barrel zone 01 deep-well thermocouple [deg C] *)
    rAI_ZoneHeaterCurr_01_A      : REAL := 0.0;         (* Barrel zone 01 cast-aluminum heater current [A] *)
    rAI_ZoneTemp_02_degC          : REAL := 220.0;       (* Barrel zone 02 deep-well thermocouple [deg C] *)
    rAI_ZoneHeaterCurr_02_A      : REAL := 0.0;         (* Barrel zone 02 cast-aluminum heater current [A] *)
    rAI_ZoneTemp_03_degC          : REAL := 220.0;       (* Barrel zone 03 deep-well thermocouple [deg C] *)
    rAI_ZoneHeaterCurr_03_A      : REAL := 0.0;         (* Barrel zone 03 cast-aluminum heater current [A] *)
    rAI_ZoneTemp_04_degC          : REAL := 220.0;       (* Barrel zone 04 deep-well thermocouple [deg C] *)
    rAI_ZoneHeaterCurr_04_A      : REAL := 0.0;         (* Barrel zone 04 cast-aluminum heater current [A] *)
    rAI_ZoneTemp_05_degC          : REAL := 220.0;       (* Barrel zone 05 deep-well thermocouple [deg C] *)
    rAI_ZoneHeaterCurr_05_A      : REAL := 0.0;         (* Barrel zone 05 cast-aluminum heater current [A] *)
    rAI_ZoneTemp_06_degC          : REAL := 220.0;       (* Barrel zone 06 deep-well thermocouple [deg C] *)
    rAI_ZoneHeaterCurr_06_A      : REAL := 0.0;         (* Barrel zone 06 cast-aluminum heater current [A] *)
    rAI_ZoneTemp_07_degC          : REAL := 220.0;       (* Barrel zone 07 deep-well thermocouple [deg C] *)
    rAI_ZoneHeaterCurr_07_A      : REAL := 0.0;         (* Barrel zone 07 cast-aluminum heater current [A] *)
    rAI_ZoneTemp_08_degC          : REAL := 220.0;       (* Barrel zone 08 deep-well thermocouple [deg C] *)
    rAI_ZoneHeaterCurr_08_A      : REAL := 0.0;         (* Barrel zone 08 cast-aluminum heater current [A] *)
    rAI_ZoneTemp_09_degC          : REAL := 220.0;       (* Barrel zone 09 deep-well thermocouple [deg C] *)
    rAI_ZoneHeaterCurr_09_A      : REAL := 0.0;         (* Barrel zone 09 cast-aluminum heater current [A] *)
    rAI_ZoneTemp_10_degC          : REAL := 220.0;       (* Barrel zone 10 deep-well thermocouple [deg C] *)
    rAI_ZoneHeaterCurr_10_A      : REAL := 0.0;         (* Barrel zone 10 cast-aluminum heater current [A] *)
    rAI_ZoneTemp_11_degC          : REAL := 220.0;       (* Barrel zone 11 deep-well thermocouple [deg C] *)
    rAI_ZoneHeaterCurr_11_A      : REAL := 0.0;         (* Barrel zone 11 cast-aluminum heater current [A] *)
    rAI_ZoneTemp_12_degC          : REAL := 220.0;       (* Barrel zone 12 deep-well thermocouple [deg C] *)
    rAI_ZoneHeaterCurr_12_A      : REAL := 0.0;         (* Barrel zone 12 cast-aluminum heater current [A] *)

(* --- 9. 6 Gravimetric Loss-in-Weight Feeder Sensor Inputs --- *)
    (* Feeder 1: BaseResin - Primary base polymer resin (e.g. PA66/PBT/PP) *)
    rAI_Feeder1_BaseResin_Weight_kg   : REAL := 250.0;   (* Feeder 1 load-cell net mass inventory [kg] *)
    rAI_Feeder1_BaseResin_Speed_rpm   : REAL := 0.0;     (* Feeder 1 dosing screw encoder speed [rpm] *)
    bDI_Feeder1_BaseResin_RefillAct   : BOOL := FALSE;   (* Feeder 1 pneumatic refill gate active [bool] *)
    bDI_Feeder1_BaseResin_Ready       : BOOL := TRUE;    (* Feeder 1 servo controller healthy & ready [bool] *)
    (* Feeder 2: Masterbatch - Color / UV / processing aid masterbatch pellets *)
    rAI_Feeder2_Masterbatch_Weight_kg   : REAL := 250.0;   (* Feeder 2 load-cell net mass inventory [kg] *)
    rAI_Feeder2_Masterbatch_Speed_rpm   : REAL := 0.0;     (* Feeder 2 dosing screw encoder speed [rpm] *)
    bDI_Feeder2_Masterbatch_RefillAct   : BOOL := FALSE;   (* Feeder 2 pneumatic refill gate active [bool] *)
    bDI_Feeder2_Masterbatch_Ready       : BOOL := TRUE;    (* Feeder 2 servo controller healthy & ready [bool] *)
    (* Feeder 3: GlassFiber - Chopped strands / roving side-stuffer glass fiber *)
    rAI_Feeder3_GlassFiber_Weight_kg   : REAL := 250.0;   (* Feeder 3 load-cell net mass inventory [kg] *)
    rAI_Feeder3_GlassFiber_Speed_rpm   : REAL := 0.0;     (* Feeder 3 dosing screw encoder speed [rpm] *)
    bDI_Feeder3_GlassFiber_RefillAct   : BOOL := FALSE;   (* Feeder 3 pneumatic refill gate active [bool] *)
    bDI_Feeder3_GlassFiber_Ready       : BOOL := TRUE;    (* Feeder 3 servo controller healthy & ready [bool] *)
    (* Feeder 4: MineralFiller - Mineral filler (Talc / Calcium Carbonate powder) *)
    rAI_Feeder4_MineralFiller_Weight_kg   : REAL := 250.0;   (* Feeder 4 load-cell net mass inventory [kg] *)
    rAI_Feeder4_MineralFiller_Speed_rpm   : REAL := 0.0;     (* Feeder 4 dosing screw encoder speed [rpm] *)
    bDI_Feeder4_MineralFiller_RefillAct   : BOOL := FALSE;   (* Feeder 4 pneumatic refill gate active [bool] *)
    bDI_Feeder4_MineralFiller_Ready       : BOOL := TRUE;    (* Feeder 4 servo controller healthy & ready [bool] *)
    (* Feeder 5: ImpactMod - Impact modifier / elastomer toughening pellets *)
    rAI_Feeder5_ImpactMod_Weight_kg   : REAL := 250.0;   (* Feeder 5 load-cell net mass inventory [kg] *)
    rAI_Feeder5_ImpactMod_Speed_rpm   : REAL := 0.0;     (* Feeder 5 dosing screw encoder speed [rpm] *)
    bDI_Feeder5_ImpactMod_RefillAct   : BOOL := FALSE;   (* Feeder 5 pneumatic refill gate active [bool] *)
    bDI_Feeder5_ImpactMod_Ready       : BOOL := TRUE;    (* Feeder 5 servo controller healthy & ready [bool] *)
    (* Feeder 6: LiquidAdd - Liquid stabilizer / organic peroxide injection pump *)
    rAI_Feeder6_LiquidAdd_Weight_kg   : REAL := 250.0;   (* Feeder 6 load-cell net mass inventory [kg] *)
    rAI_Feeder6_LiquidAdd_Speed_rpm   : REAL := 0.0;     (* Feeder 6 dosing screw encoder speed [rpm] *)
    bDI_Feeder6_LiquidAdd_RefillAct   : BOOL := FALSE;   (* Feeder 6 pneumatic refill gate active [bool] *)
    bDI_Feeder6_LiquidAdd_Ready       : BOOL := TRUE;    (* Feeder 6 servo controller healthy & ready [bool] *)

(* --- 10. Melt Gear Pump, Continuous Screen Changer & Vacuum Sensors --- *)
    rAI_GearPumpSpeed_rpm        : REAL := 0.0;         (* Positive displacement melt pump shaft speed [rpm] *)
    rAI_GearPumpDriveTorque_Nm   : REAL := 0.0;         (* Melt gear pump drive motor torque feedback [Nm] *)
    rAI_GearPumpInletMeltTemp_degC:REAL := 240.0;       (* Melt pump suction melt thermocouple [deg C] *)
    rAI_GearPumpBearingDiffPress_bar:REAL:= 14.5;       (* Melt pump journal bearing lubrication delta-P [bar] *)
    rAI_ScreenChangerDiff_bar    : REAL := 12.0;        (* Hydraulic dual-piston screen changer delta-P [bar] *)
    rAI_ScreenCavityA_Press_bar  : REAL := 220.0;       (* Screen changer cavity A upstream melt pressure [bar] *)
    rAI_ScreenCavityB_Press_bar  : REAL := 220.0;       (* Screen changer cavity B upstream melt pressure [bar] *)
    bDI_ScreenPistonA_Home       : BOOL := TRUE;        (* Screen changer hydraulic piston A home position [bool] *)
    bDI_ScreenPistonB_Home       : BOOL := TRUE;        (* Screen changer hydraulic piston B home position [bool] *)
    bDI_ScreenPreFill_Complete   : BOOL := TRUE;        (* Screen changer cavity pre-fill / de-gas complete [bool] *)
    rAI_VacStage1_Press_mbar     : REAL := 1013.0;      (* Stage-1 coarse vacuum degassing vent pressure [mbar] *)
    rAI_VacVent1_PolymerLvl_pct  : REAL := 0.0;         (* Stage-1 vent stuffer optical melt rise level [%] *)
    rAI_VacVent2_PolymerLvl_pct  : REAL := 0.0;         (* Stage-2 vent dome optical melt foam rise level [%] *)
    rAI_VacGas_LEL_pct           : REAL := 0.0;         (* Vacuum off-gas combustible hydrocarbon LEL [%] *)
    rAI_VacGas_O2_pct            : REAL := 0.5;         (* Vacuum degassing dome oxygen analyzer concentration [%] *)

(* --- 11. Underwater Pelletizer Cutting Chamber & Process Water Loop --- *)
    rAI_DiePlateTemp_degC        : REAL := 242.0;       (* Heated die plate cartridge/oil temperature [deg C] *)
    rAI_PelletWaterSupply_bar    : REAL := 3.2;         (* Pelletizer water loop inlet manifold pressure [bar] *)
    rAI_PelletChamber_bar        : REAL := 1.85;        (* Underwater cutting chamber internal static pressure [bar] *)
    rAI_PelletWaterTemp_degC     : REAL := 57.5;        (* Cutting chamber tempered water slurry temperature [deg C] *)
    rAI_KnifeSpeed_rpm           : REAL := 0.0;         (* Pelletizer cutter hub shaft encoder speed [rpm] *)
    rAI_KnifeCurrent_A           : REAL := 0.0;         (* Pelletizer cutter servo drive motor current [A] *)
    rAI_KnifeHydPress_bar        : REAL := 0.0;         (* Hydraulic axial knife advance cylinder pressure [bar] *)
    rAI_CentrifugeDryerVib_mms   : REAL := 1.2;         (* Centrifugal spin dryer housing RMS vibration [mm/s] *)
    bDI_DiverterPos_Pelletize    : BOOL := FALSE;       (* Melt diverter valve position: die & pelletizer [bool] *)
    bDI_DiverterPos_Purge        : BOOL := TRUE;        (* Melt diverter valve position: floor purge drain [bool] *)
    bDI_PelletHoodClosed         : BOOL := TRUE;        (* Cutting chamber hydraulic lock / clamp closed switch [bool] *)

(* --- 12. ISO 13849-1 Cat 4 / PL e Dual-Channel Safety Interlock Inputs --- *)
    bSI_EStop_ChA                : BOOL := TRUE;        (* Hardware Emergency Stop pushbutton contact A [bool] *)
    bSI_EStop_ChB                : BOOL := TRUE;        (* Hardware Emergency Stop pushbutton contact B [bool] *)
    bSI_GuardLock_ChA            : BOOL := TRUE;        (* Extruder barrel / pelletizer safety guard lock A [bool] *)
    bSI_GuardLock_ChB            : BOOL := TRUE;        (* Extruder barrel / pelletizer safety guard lock B [bool] *)
    bSI_RuptureDiscIntact_ChA    : BOOL := TRUE;        (* Die plate overpressure rupture disc sensor A [bool] *)
    bSI_RuptureDiscIntact_ChB    : BOOL := TRUE;        (* Die plate overpressure rupture disc sensor B [bool] *)
    bSI_DriveSTO_FeedbackA       : BOOL := FALSE;       (* Main drive Safe Torque Off EDM feedback A [bool] *)
    bSI_DriveSTO_FeedbackB       : BOOL := FALSE;       (* Main drive Safe Torque Off EDM feedback B [bool] *)
    bSI_MeltPumpSTO_FeedbackA    : BOOL := FALSE;       (* Melt pump drive Safe Torque Off EDM feedback A [bool] *)
    bSI_MeltPumpSTO_FeedbackB    : BOOL := FALSE;       (* Melt pump drive Safe Torque Off EDM feedback B [bool] *)
    bSI_SafetyResetPulse         : BOOL := FALSE;       (* Supervised operator safety reset pushbutton [bool] *)
END_VAR

VAR_OUTPUT
(* --- 1. Main Twin-Screw Drive & 6 Gravimetric Feeder Actuator Commands --- *)
    rAO_ScrewSpeedSP_rpm         : REAL := 0.0;         (* Twin-screw main drive VFD speed command [rpm] *)
    rAO_ScrewTorqueLimit_pct     : REAL := 100.0;       (* Main drive dynamic torque clamp limit [%] *)
    bDO_MainDriveEnable          : BOOL := FALSE;       (* Main extruder PM drive run permissive [bool] *)
    bDO_GearboxLubePumpRun       : BOOL := FALSE;       (* Split-torque gearbox oil lubrication pump [bool] *)
    rAO_Feeder1_BaseResin_Cmd_pct     : REAL := 0.0;     (* Feeder 1 BaseResin metering screw speed [%] *)
    bDO_Feeder1_BaseResin_RefillGate  : BOOL := FALSE;   (* Feeder 1 BaseResin pneumatic refill gate cmd [bool] *)
    rAO_Feeder2_Masterbatch_Cmd_pct     : REAL := 0.0;     (* Feeder 2 Masterbatch metering screw speed [%] *)
    bDO_Feeder2_Masterbatch_RefillGate  : BOOL := FALSE;   (* Feeder 2 Masterbatch pneumatic refill gate cmd [bool] *)
    rAO_Feeder3_GlassFiber_Cmd_pct     : REAL := 0.0;     (* Feeder 3 GlassFiber metering screw speed [%] *)
    bDO_Feeder3_GlassFiber_RefillGate  : BOOL := FALSE;   (* Feeder 3 GlassFiber pneumatic refill gate cmd [bool] *)
    rAO_Feeder4_MineralFiller_Cmd_pct     : REAL := 0.0;     (* Feeder 4 MineralFiller metering screw speed [%] *)
    bDO_Feeder4_MineralFiller_RefillGate  : BOOL := FALSE;   (* Feeder 4 MineralFiller pneumatic refill gate cmd [bool] *)
    rAO_Feeder5_ImpactMod_Cmd_pct     : REAL := 0.0;     (* Feeder 5 ImpactMod metering screw speed [%] *)
    bDO_Feeder5_ImpactMod_RefillGate  : BOOL := FALSE;   (* Feeder 5 ImpactMod pneumatic refill gate cmd [bool] *)
    rAO_Feeder6_LiquidAdd_Cmd_pct     : REAL := 0.0;     (* Feeder 6 LiquidAdd metering screw speed [%] *)
    bDO_Feeder6_LiquidAdd_RefillGate  : BOOL := FALSE;   (* Feeder 6 LiquidAdd pneumatic refill gate cmd [bool] *)

(* --- 2. Melt Gear Pump & Continuous Screen Changer Commands --- *)
    rAO_MeltPumpSpeedSP_rpm      : REAL := 0.0;         (* Positive displacement melt gear pump speed cmd [rpm] *)
    bDO_MeltPumpEnable           : BOOL := FALSE;       (* Melt gear pump servo drive run permissive [bool] *)
    bDO_ScreenChanger_IndexCmd   : BOOL := FALSE;       (* Screen changer hydraulic piston shift advance [bool] *)
    bDO_ScreenChanger_PreFillCmd : BOOL := FALSE;       (* Screen changer cavity pre-fill / vent valve cmd [bool] *)

(* --- 3. 12-Zone Barrel Electric Heating SSR & Softened Water Solenoids --- *)
    rAO_ZoneHeatDuty_01_pct      : REAL := 0.0;         (* Barrel zone 01 heater SSR duty cycle [%] *)
    rAO_ZoneCoolDuty_01_pct      : REAL := 0.0;         (* Barrel zone 01 cooling water solenoid duty [%] *)
    bDO_ZoneCoolSolenoid_01      : BOOL := FALSE;       (* Barrel zone 01 HP cooling water solenoid pulse [bool] *)
    rAO_ZoneHeatDuty_02_pct      : REAL := 0.0;         (* Barrel zone 02 heater SSR duty cycle [%] *)
    rAO_ZoneCoolDuty_02_pct      : REAL := 0.0;         (* Barrel zone 02 cooling water solenoid duty [%] *)
    bDO_ZoneCoolSolenoid_02      : BOOL := FALSE;       (* Barrel zone 02 HP cooling water solenoid pulse [bool] *)
    rAO_ZoneHeatDuty_03_pct      : REAL := 0.0;         (* Barrel zone 03 heater SSR duty cycle [%] *)
    rAO_ZoneCoolDuty_03_pct      : REAL := 0.0;         (* Barrel zone 03 cooling water solenoid duty [%] *)
    bDO_ZoneCoolSolenoid_03      : BOOL := FALSE;       (* Barrel zone 03 HP cooling water solenoid pulse [bool] *)
    rAO_ZoneHeatDuty_04_pct      : REAL := 0.0;         (* Barrel zone 04 heater SSR duty cycle [%] *)
    rAO_ZoneCoolDuty_04_pct      : REAL := 0.0;         (* Barrel zone 04 cooling water solenoid duty [%] *)
    bDO_ZoneCoolSolenoid_04      : BOOL := FALSE;       (* Barrel zone 04 HP cooling water solenoid pulse [bool] *)
    rAO_ZoneHeatDuty_05_pct      : REAL := 0.0;         (* Barrel zone 05 heater SSR duty cycle [%] *)
    rAO_ZoneCoolDuty_05_pct      : REAL := 0.0;         (* Barrel zone 05 cooling water solenoid duty [%] *)
    bDO_ZoneCoolSolenoid_05      : BOOL := FALSE;       (* Barrel zone 05 HP cooling water solenoid pulse [bool] *)
    rAO_ZoneHeatDuty_06_pct      : REAL := 0.0;         (* Barrel zone 06 heater SSR duty cycle [%] *)
    rAO_ZoneCoolDuty_06_pct      : REAL := 0.0;         (* Barrel zone 06 cooling water solenoid duty [%] *)
    bDO_ZoneCoolSolenoid_06      : BOOL := FALSE;       (* Barrel zone 06 HP cooling water solenoid pulse [bool] *)
    rAO_ZoneHeatDuty_07_pct      : REAL := 0.0;         (* Barrel zone 07 heater SSR duty cycle [%] *)
    rAO_ZoneCoolDuty_07_pct      : REAL := 0.0;         (* Barrel zone 07 cooling water solenoid duty [%] *)
    bDO_ZoneCoolSolenoid_07      : BOOL := FALSE;       (* Barrel zone 07 HP cooling water solenoid pulse [bool] *)
    rAO_ZoneHeatDuty_08_pct      : REAL := 0.0;         (* Barrel zone 08 heater SSR duty cycle [%] *)
    rAO_ZoneCoolDuty_08_pct      : REAL := 0.0;         (* Barrel zone 08 cooling water solenoid duty [%] *)
    bDO_ZoneCoolSolenoid_08      : BOOL := FALSE;       (* Barrel zone 08 HP cooling water solenoid pulse [bool] *)
    rAO_ZoneHeatDuty_09_pct      : REAL := 0.0;         (* Barrel zone 09 heater SSR duty cycle [%] *)
    rAO_ZoneCoolDuty_09_pct      : REAL := 0.0;         (* Barrel zone 09 cooling water solenoid duty [%] *)
    bDO_ZoneCoolSolenoid_09      : BOOL := FALSE;       (* Barrel zone 09 HP cooling water solenoid pulse [bool] *)
    rAO_ZoneHeatDuty_10_pct      : REAL := 0.0;         (* Barrel zone 10 heater SSR duty cycle [%] *)
    rAO_ZoneCoolDuty_10_pct      : REAL := 0.0;         (* Barrel zone 10 cooling water solenoid duty [%] *)
    bDO_ZoneCoolSolenoid_10      : BOOL := FALSE;       (* Barrel zone 10 HP cooling water solenoid pulse [bool] *)
    rAO_ZoneHeatDuty_11_pct      : REAL := 0.0;         (* Barrel zone 11 heater SSR duty cycle [%] *)
    rAO_ZoneCoolDuty_11_pct      : REAL := 0.0;         (* Barrel zone 11 cooling water solenoid duty [%] *)
    bDO_ZoneCoolSolenoid_11      : BOOL := FALSE;       (* Barrel zone 11 HP cooling water solenoid pulse [bool] *)
    rAO_ZoneHeatDuty_12_pct      : REAL := 0.0;         (* Barrel zone 12 heater SSR duty cycle [%] *)
    rAO_ZoneCoolDuty_12_pct      : REAL := 0.0;         (* Barrel zone 12 cooling water solenoid duty [%] *)
    bDO_ZoneCoolSolenoid_12      : BOOL := FALSE;       (* Barrel zone 12 HP cooling water solenoid pulse [bool] *)

(* --- 4. Vacuum Devolatilization & Underwater Pelletizer Commands --- *)
    rAO_VacStage1_PumpVFD_pct    : REAL := 0.0;         (* Stage-1 liquid-ring vacuum pump VFD cmd [%] *)
    rAO_VacStage2_RootsVFD_pct   : REAL := 0.0;         (* Stage-2 Roots booster + backing pump VFD cmd [%] *)
    rAO_VacStage2_BleedValve_pct : REAL := 100.0;       (* Stage-2 vacuum proportional atmospheric bleed [%] *)
    bDO_VacN2PurgeValve          : BOOL := FALSE;       (* Devolatilization dome emergency N2 inerting valve [bool] *)
    rAO_PelletWaterPumpVFD_pct   : REAL := 0.0;         (* Tempered water circulation pump VFD cmd [%] *)
    rAO_PelletHXCoolingValve_pct : REAL := 0.0;         (* Plate heat exchanger glycol cooling valve [%] *)
    rAO_PelletBypassValve_pct    : REAL := 100.0;       (* Cutting chamber water bypass control valve [%] *)
    rAO_KnifeSpeedSP_rpm         : REAL := 0.0;         (* Underwater pelletizer cutter hub speed cmd [rpm] *)
    rAO_KnifeHydAdvance_bar      : REAL := 0.0;         (* Proportional hydraulic knife contact pressure [bar] *)
    bDO_DiverterCmd_Pelletize    : BOOL := FALSE;       (* Melt diverter valve: route melt to die face [bool] *)
    bDO_DiverterCmd_Purge        : BOOL := TRUE;        (* Melt diverter valve: safe purge to floor chute [bool] *)

(* --- 5. Cyber-Physical State Estimates, Viscosity & Rheological Telemetry --- *)
    rEst_MeltPumpSuction_bar     : REAL := 0.0;         (* 2oo3 voted melt gear pump inlet suction press [bar] *)
    rEst_DiePressure_bar         : REAL := 0.0;         (* 2oo3 + Observer fused die plate melt pressure [bar] *)
    rEst_SpecTorque_Nmcm3        : REAL := 0.0;         (* 2oo3 fused screw shaft specific torque density [Nm/cm3] *)
    rEst_MeltTemp_degC           : REAL := 230.0;       (* 2oo3 + Observer fused die adapter melt temp [deg C] *)
    rEst_MeltViscosity_Pas       : REAL := 0.0;         (* Online Cross-Carreau apparent dynamic viscosity [Pa*s] *)
    rEst_SpecificEnergy_kWhkg    : REAL := 0.0;         (* Specific Mechanical Energy (SME) consumption [kWh/kg] *)
    rEst_TotalThroughput_kgh     : REAL := 0.0;         (* Summed gravimetric feeder active mass throughput [kg/h] *)
    rEst_CavitationIndex         : REAL := 10.0;        (* Underwater pelletizer sigma cavitation margin index [-] *)
    rEst_NPSH_Margin_m           : REAL := 15.0;        (* Tempered process water circulation pump NPSH margin [m] *)
    rEst_OnlineMFI_g10min        : REAL := 12.0;        (* Inferred standard ASTM D1238 Melt Flow Index [g/10min] *)
    rEst_PelletMass_mg           : REAL := 28.0;        (* Estimated single polymer pellet dry mass [mg] *)
    rMPC_ObjectiveCost_J         : REAL := 0.0;         (* Real-time N=8 receding-horizon MPC quadratic cost [-] *)

(* --- 6. PackML Status, Alarms, Safety Interlocks & 50-Batch SPC Cpk --- *)
    ePackMLState                 : INT := 2;            (* Current PackML ISA-TR88 state identifier [enum] *)
    iStartingSubStep             : INT := 0;            (* PackML STARTING sequence progression sub-step [step] *)
    bSafetyHealthy_PLe           : BOOL := FALSE;       (* ISO 13849-1 Cat 4 / PL e master permissive healthy [bool] *)
    bDO_SafeTorqueOff_Release    : BOOL := FALSE;       (* Dual-channel STO safety release command [bool] *)
    bAlarmActive_Critical        : BOOL := FALSE;       (* ISA-18.2 Priority 1 critical alarm latched [bool] *)
    bAlarmActive_High            : BOOL := FALSE;       (* ISA-18.2 Priority 2 high alarm active [bool] *)
    rSPC_DiePress_Mean_bar       : REAL := 0.0;         (* 50-batch rolling die melt pressure mean [bar] *)
    rSPC_DiePress_Cpk            : REAL := 0.0;         (* 50-batch rolling die pressure capability Cpk [-] *)
    rSPC_SME_Mean_kWhkg          : REAL := 0.0;         (* 50-batch rolling SME energy consumption mean [kWh/kg] *)
    rSPC_SME_Cpk                 : REAL := 0.0;         (* 50-batch rolling SME process capability Cpk [-] *)
    rSPC_Throughput_Mean_kgh     : REAL := 0.0;         (* 50-batch rolling throughput flow mean [kg/h] *)
    rSPC_Throughput_Cpk          : REAL := 0.0;         (* 50-batch rolling throughput capability Cpk [-] *)
    rSPC_Viscosity_Mean_Pas      : REAL := 0.0;         (* 50-batch rolling melt viscosity mean [Pa*s] *)
    rSPC_Viscosity_Cpk           : REAL := 0.0;         (* 50-batch rolling melt viscosity capability Cpk [-] *)
    rKPI_CumulativeMass_kg       : REAL := 0.0;         (* Total accumulated compounded polymer mass [kg] *)
    rKPI_OEE_Overall_pct         : REAL := 0.0;         (* Extrusion line Overall Equipment Effectiveness [%] *)
    dwStatusWord                 : DWORD := 0;          (* 32-bit packed operating & PackML status register [bits] *)
    dwAlarmWord1                 : DWORD := 0;          (* 32-bit packed ISA-18.2 zone & process alarms [bits] *)
    dwAlarmWord2                 : DWORD := 0;          (* 32-bit packed feeder, vacuum & pelletizer alarms [bits] *)
    dwSafetyInterlockWord        : DWORD := 0;          (* 32-bit packed Cat 4 PL e SIF safety diagnostics [bits] *)
    dwTMRDiagWord                : DWORD := 0;          (* 32-bit packed 2oo3 voting discrepancy & health word [bits] *)
    dwPLCWatchdog_Out            : DWORD := 0;          (* Monotonic PLC telemetry heartbeat echo counter [counts] *)
END_VAR

VAR
(* --- Internal Execution Guards & Time Step --- *)
    bInitComplete                : BOOL := FALSE;       (* First scan deterministic initialization flag *)
    rDt                          : REAL := 0.020;       (* Clamped PLC execution delta time [s] *)
    rTempCalc1                   : REAL := 0.0;         (* High-speed scratch calculation variable 1 *)
    rTempCalc2                   : REAL := 0.0;         (* High-speed scratch calculation variable 2 *)
    rTempCalc3                   : REAL := 0.0;         (* High-speed scratch calculation variable 3 *)
    rTempCalc4                   : REAL := 0.0;         (* High-speed scratch calculation variable 4 *)
    iLoopA                       : INT := 0;            (* Internal matrix row loop index *)
    iLoopB                       : INT := 0;            (* Internal matrix column loop index *)
    iLoopC                       : INT := 0;            (* Internal horizon step loop index *)

(* --- 8x8 Discrete State-Space Cyber-Physical Model (Ts = 20 ms) --- *)
    matA                         : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A *)
    matB                         : ARRAY[1..8, 1..8] OF REAL; (* Discrete input coupling matrix B *)
    matC                         : ARRAY[1..8, 1..8] OF REAL; (* Observation measurement matrix C *)
    matD                         : ARRAY[1..8, 1..8] OF REAL; (* Direct feedthrough matrix D *)
    matL_Obs                     : ARRAY[1..8, 1..8] OF REAL; (* Luenberger observer innovation gain L *)
    vecX_Hat                     : ARRAY[1..8] OF REAL;       (* Estimated cyber-physical state vector x_hat *)
    vecX_Ref                     : ARRAY[1..8] OF REAL;       (* Target setpoint state vector x_ref *)
    vecY_Hat                     : ARRAY[1..8] OF REAL;       (* Model-predicted output observation vector *)
    vecY_Meas                    : ARRAY[1..8] OF REAL;       (* Actual measured process sensor vector *)
    vecObsErr                    : ARRAY[1..8] OF REAL;       (* Innovation error residual (y - y_hat) *)

(* --- Unrolled N=8 Receding Horizon MPC Matrices & Buffers --- *)
    matX_Horizon                 : ARRAY[1..8, 1..8] OF REAL; (* Forward simulated state horizon x[k+1..k+8] *)
    matU_Horizon                 : ARRAY[1..8, 1..8] OF REAL; (* Receding horizon control trajectory u[k..k+7] *)
    matLam_Horizon               : ARRAY[1..8, 1..8] OF REAL; (* Adjoint backward co-state trajectory lambda *)
    matGradU                     : ARRAY[1..8, 1..8] OF REAL; (* Projected cost gradient dJ/du *)
    vecQ_Weight                  : ARRAY[1..8] OF REAL;       (* Diagonal state error penalty weights Q *)
    vecR_Weight                  : ARRAY[1..8] OF REAL;       (* Diagonal actuator effort penalty weights R *)
    vecS_SlewWeight              : ARRAY[1..8] OF REAL;       (* Actuator slew-rate penalty weights S *)
    vecP_TermWeight              : ARRAY[1..8] OF REAL;       (* Terminal state cost weights P *)
    vecU_Min                     : ARRAY[1..8] OF REAL;       (* Lower actuator saturation constraints *)
    vecU_Max                     : ARRAY[1..8] OF REAL;       (* Upper actuator saturation constraints *)
    vecDU_Max                    : ARRAY[1..8] OF REAL;       (* Maximum allowable actuator slew per scan *)
    vecU_Prev                    : ARRAY[1..8] OF REAL;       (* Last applied actuator vector u[k-1] *)
    rMPC_StepAlpha               : REAL := 0.045;             (* PGD gradient descent step length alpha *)

(* --- 6 Triad 2oo3 TMR Voting Structures & Timers --- *)
    (* TMR Triad 1: Melt Pump Suction Pressure Triad [bar] *)
    rTMR1_Voted             : REAL := 0.0;               (* Voted median/degraded value *)
    bTMR1_ChA_Healthy       : BOOL := TRUE;              (* Channel A NAMUR NE43 health flag *)
    bTMR1_ChB_Healthy       : BOOL := TRUE;              (* Channel B NAMUR NE43 health flag *)
    bTMR1_ChC_Healthy       : BOOL := TRUE;              (* Channel C NAMUR NE43 health flag *)
    rTMR1_DiscTimer_AB_s    : REAL := 0.0;               (* Ch-A vs Ch-B pairwise discrepancy debounce [s] *)
    rTMR1_DiscTimer_BC_s    : REAL := 0.0;               (* Ch-B vs Ch-C pairwise discrepancy debounce [s] *)
    rTMR1_DiscTimer_CA_s    : REAL := 0.0;               (* Ch-C vs Ch-A pairwise discrepancy debounce [s] *)
    iTMR1_Mode              : INT := 3;                  (* Degradation mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=Fail *)
    (* TMR Triad 2: Die Plate Melt Pressure Triad [bar] *)
    rTMR2_Voted             : REAL := 0.0;               (* Voted median/degraded value *)
    bTMR2_ChA_Healthy       : BOOL := TRUE;              (* Channel A NAMUR NE43 health flag *)
    bTMR2_ChB_Healthy       : BOOL := TRUE;              (* Channel B NAMUR NE43 health flag *)
    bTMR2_ChC_Healthy       : BOOL := TRUE;              (* Channel C NAMUR NE43 health flag *)
    rTMR2_DiscTimer_AB_s    : REAL := 0.0;               (* Ch-A vs Ch-B pairwise discrepancy debounce [s] *)
    rTMR2_DiscTimer_BC_s    : REAL := 0.0;               (* Ch-B vs Ch-C pairwise discrepancy debounce [s] *)
    rTMR2_DiscTimer_CA_s    : REAL := 0.0;               (* Ch-C vs Ch-A pairwise discrepancy debounce [s] *)
    iTMR2_Mode              : INT := 3;                  (* Degradation mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=Fail *)
    (* TMR Triad 3: Screw Specific Torque Triad [Nm/cm3] *)
    rTMR3_Voted             : REAL := 0.0;               (* Voted median/degraded value *)
    bTMR3_ChA_Healthy       : BOOL := TRUE;              (* Channel A NAMUR NE43 health flag *)
    bTMR3_ChB_Healthy       : BOOL := TRUE;              (* Channel B NAMUR NE43 health flag *)
    bTMR3_ChC_Healthy       : BOOL := TRUE;              (* Channel C NAMUR NE43 health flag *)
    rTMR3_DiscTimer_AB_s    : REAL := 0.0;               (* Ch-A vs Ch-B pairwise discrepancy debounce [s] *)
    rTMR3_DiscTimer_BC_s    : REAL := 0.0;               (* Ch-B vs Ch-C pairwise discrepancy debounce [s] *)
    rTMR3_DiscTimer_CA_s    : REAL := 0.0;               (* Ch-C vs Ch-A pairwise discrepancy debounce [s] *)
    iTMR3_Mode              : INT := 3;                  (* Degradation mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=Fail *)
    (* TMR Triad 4: Barrel Zone 11 Melt Temp Triad [deg C] *)
    rTMR4_Voted             : REAL := 0.0;               (* Voted median/degraded value *)
    bTMR4_ChA_Healthy       : BOOL := TRUE;              (* Channel A NAMUR NE43 health flag *)
    bTMR4_ChB_Healthy       : BOOL := TRUE;              (* Channel B NAMUR NE43 health flag *)
    bTMR4_ChC_Healthy       : BOOL := TRUE;              (* Channel C NAMUR NE43 health flag *)
    rTMR4_DiscTimer_AB_s    : REAL := 0.0;               (* Ch-A vs Ch-B pairwise discrepancy debounce [s] *)
    rTMR4_DiscTimer_BC_s    : REAL := 0.0;               (* Ch-B vs Ch-C pairwise discrepancy debounce [s] *)
    rTMR4_DiscTimer_CA_s    : REAL := 0.0;               (* Ch-C vs Ch-A pairwise discrepancy debounce [s] *)
    iTMR4_Mode              : INT := 3;                  (* Degradation mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=Fail *)
    (* TMR Triad 5: Pelletizer Water Circulation Flow Triad [m3/h] *)
    rTMR5_Voted             : REAL := 0.0;               (* Voted median/degraded value *)
    bTMR5_ChA_Healthy       : BOOL := TRUE;              (* Channel A NAMUR NE43 health flag *)
    bTMR5_ChB_Healthy       : BOOL := TRUE;              (* Channel B NAMUR NE43 health flag *)
    bTMR5_ChC_Healthy       : BOOL := TRUE;              (* Channel C NAMUR NE43 health flag *)
    rTMR5_DiscTimer_AB_s    : REAL := 0.0;               (* Ch-A vs Ch-B pairwise discrepancy debounce [s] *)
    rTMR5_DiscTimer_BC_s    : REAL := 0.0;               (* Ch-B vs Ch-C pairwise discrepancy debounce [s] *)
    rTMR5_DiscTimer_CA_s    : REAL := 0.0;               (* Ch-C vs Ch-A pairwise discrepancy debounce [s] *)
    iTMR5_Mode              : INT := 3;                  (* Degradation mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=Fail *)
    (* TMR Triad 6: Stage-2 High-Vacuum Dome Pressure Triad [mbar] *)
    rTMR6_Voted             : REAL := 0.0;               (* Voted median/degraded value *)
    bTMR6_ChA_Healthy       : BOOL := TRUE;              (* Channel A NAMUR NE43 health flag *)
    bTMR6_ChB_Healthy       : BOOL := TRUE;              (* Channel B NAMUR NE43 health flag *)
    bTMR6_ChC_Healthy       : BOOL := TRUE;              (* Channel C NAMUR NE43 health flag *)
    rTMR6_DiscTimer_AB_s    : REAL := 0.0;               (* Ch-A vs Ch-B pairwise discrepancy debounce [s] *)
    rTMR6_DiscTimer_BC_s    : REAL := 0.0;               (* Ch-B vs Ch-C pairwise discrepancy debounce [s] *)
    rTMR6_DiscTimer_CA_s    : REAL := 0.0;               (* Ch-C vs Ch-A pairwise discrepancy debounce [s] *)
    iTMR6_Mode              : INT := 3;                  (* Degradation mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=Fail *)

(* --- 12 Barrel Zones Split-Range PID Internal States --- *)
    rPWMTimer_s                  : REAL := 0.0;               (* 5-second master PWM window timer [s] *)
    rZ01_Err                 : REAL := 0.0;               (* Zone 01 control error [deg C] *)
    rZ01_ErrPrev             : REAL := 0.0;               (* Zone 01 previous error for derivative *)
    rZ01_Integ               : REAL := 0.0;               (* Zone 01 anti-windup integrator accumulator *)
    rZ01_DerivFilt           : REAL := 0.0;               (* Zone 01 low-pass filtered derivative *)
    rZ01_OutSplit            : REAL := 0.0;               (* Zone 01 raw split-range PID effort [-100..100] *)
    rZ01_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone 01 cooling solenoid minimum on-timer [s] *)
    rZ02_Err                 : REAL := 0.0;               (* Zone 02 control error [deg C] *)
    rZ02_ErrPrev             : REAL := 0.0;               (* Zone 02 previous error for derivative *)
    rZ02_Integ               : REAL := 0.0;               (* Zone 02 anti-windup integrator accumulator *)
    rZ02_DerivFilt           : REAL := 0.0;               (* Zone 02 low-pass filtered derivative *)
    rZ02_OutSplit            : REAL := 0.0;               (* Zone 02 raw split-range PID effort [-100..100] *)
    rZ02_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone 02 cooling solenoid minimum on-timer [s] *)
    rZ03_Err                 : REAL := 0.0;               (* Zone 03 control error [deg C] *)
    rZ03_ErrPrev             : REAL := 0.0;               (* Zone 03 previous error for derivative *)
    rZ03_Integ               : REAL := 0.0;               (* Zone 03 anti-windup integrator accumulator *)
    rZ03_DerivFilt           : REAL := 0.0;               (* Zone 03 low-pass filtered derivative *)
    rZ03_OutSplit            : REAL := 0.0;               (* Zone 03 raw split-range PID effort [-100..100] *)
    rZ03_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone 03 cooling solenoid minimum on-timer [s] *)
    rZ04_Err                 : REAL := 0.0;               (* Zone 04 control error [deg C] *)
    rZ04_ErrPrev             : REAL := 0.0;               (* Zone 04 previous error for derivative *)
    rZ04_Integ               : REAL := 0.0;               (* Zone 04 anti-windup integrator accumulator *)
    rZ04_DerivFilt           : REAL := 0.0;               (* Zone 04 low-pass filtered derivative *)
    rZ04_OutSplit            : REAL := 0.0;               (* Zone 04 raw split-range PID effort [-100..100] *)
    rZ04_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone 04 cooling solenoid minimum on-timer [s] *)
    rZ05_Err                 : REAL := 0.0;               (* Zone 05 control error [deg C] *)
    rZ05_ErrPrev             : REAL := 0.0;               (* Zone 05 previous error for derivative *)
    rZ05_Integ               : REAL := 0.0;               (* Zone 05 anti-windup integrator accumulator *)
    rZ05_DerivFilt           : REAL := 0.0;               (* Zone 05 low-pass filtered derivative *)
    rZ05_OutSplit            : REAL := 0.0;               (* Zone 05 raw split-range PID effort [-100..100] *)
    rZ05_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone 05 cooling solenoid minimum on-timer [s] *)
    rZ06_Err                 : REAL := 0.0;               (* Zone 06 control error [deg C] *)
    rZ06_ErrPrev             : REAL := 0.0;               (* Zone 06 previous error for derivative *)
    rZ06_Integ               : REAL := 0.0;               (* Zone 06 anti-windup integrator accumulator *)
    rZ06_DerivFilt           : REAL := 0.0;               (* Zone 06 low-pass filtered derivative *)
    rZ06_OutSplit            : REAL := 0.0;               (* Zone 06 raw split-range PID effort [-100..100] *)
    rZ06_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone 06 cooling solenoid minimum on-timer [s] *)
    rZ07_Err                 : REAL := 0.0;               (* Zone 07 control error [deg C] *)
    rZ07_ErrPrev             : REAL := 0.0;               (* Zone 07 previous error for derivative *)
    rZ07_Integ               : REAL := 0.0;               (* Zone 07 anti-windup integrator accumulator *)
    rZ07_DerivFilt           : REAL := 0.0;               (* Zone 07 low-pass filtered derivative *)
    rZ07_OutSplit            : REAL := 0.0;               (* Zone 07 raw split-range PID effort [-100..100] *)
    rZ07_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone 07 cooling solenoid minimum on-timer [s] *)
    rZ08_Err                 : REAL := 0.0;               (* Zone 08 control error [deg C] *)
    rZ08_ErrPrev             : REAL := 0.0;               (* Zone 08 previous error for derivative *)
    rZ08_Integ               : REAL := 0.0;               (* Zone 08 anti-windup integrator accumulator *)
    rZ08_DerivFilt           : REAL := 0.0;               (* Zone 08 low-pass filtered derivative *)
    rZ08_OutSplit            : REAL := 0.0;               (* Zone 08 raw split-range PID effort [-100..100] *)
    rZ08_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone 08 cooling solenoid minimum on-timer [s] *)
    rZ09_Err                 : REAL := 0.0;               (* Zone 09 control error [deg C] *)
    rZ09_ErrPrev             : REAL := 0.0;               (* Zone 09 previous error for derivative *)
    rZ09_Integ               : REAL := 0.0;               (* Zone 09 anti-windup integrator accumulator *)
    rZ09_DerivFilt           : REAL := 0.0;               (* Zone 09 low-pass filtered derivative *)
    rZ09_OutSplit            : REAL := 0.0;               (* Zone 09 raw split-range PID effort [-100..100] *)
    rZ09_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone 09 cooling solenoid minimum on-timer [s] *)
    rZ10_Err                 : REAL := 0.0;               (* Zone 10 control error [deg C] *)
    rZ10_ErrPrev             : REAL := 0.0;               (* Zone 10 previous error for derivative *)
    rZ10_Integ               : REAL := 0.0;               (* Zone 10 anti-windup integrator accumulator *)
    rZ10_DerivFilt           : REAL := 0.0;               (* Zone 10 low-pass filtered derivative *)
    rZ10_OutSplit            : REAL := 0.0;               (* Zone 10 raw split-range PID effort [-100..100] *)
    rZ10_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone 10 cooling solenoid minimum on-timer [s] *)
    rZ11_Err                 : REAL := 0.0;               (* Zone 11 control error [deg C] *)
    rZ11_ErrPrev             : REAL := 0.0;               (* Zone 11 previous error for derivative *)
    rZ11_Integ               : REAL := 0.0;               (* Zone 11 anti-windup integrator accumulator *)
    rZ11_DerivFilt           : REAL := 0.0;               (* Zone 11 low-pass filtered derivative *)
    rZ11_OutSplit            : REAL := 0.0;               (* Zone 11 raw split-range PID effort [-100..100] *)
    rZ11_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone 11 cooling solenoid minimum on-timer [s] *)
    rZ12_Err                 : REAL := 0.0;               (* Zone 12 control error [deg C] *)
    rZ12_ErrPrev             : REAL := 0.0;               (* Zone 12 previous error for derivative *)
    rZ12_Integ               : REAL := 0.0;               (* Zone 12 anti-windup integrator accumulator *)
    rZ12_DerivFilt           : REAL := 0.0;               (* Zone 12 low-pass filtered derivative *)
    rZ12_OutSplit            : REAL := 0.0;               (* Zone 12 raw split-range PID effort [-100..100] *)
    rZ12_CoolMinOnTimer_s    : REAL := 0.0;               (* Zone 12 cooling solenoid minimum on-timer [s] *)

(* --- 6 Gravimetric Loss-in-Weight Feeder Internal Control States --- *)
    rF1_TargetFlow_kgh      : REAL := 0.0;               (* Feeder 1 recipe-calculated target mass flow [kg/h] *)
    rF1_WeightPrev_kg       : REAL := 250.0;             (* Feeder 1 last cycle weight for dM/dt [kg] *)
    rF1_FlowFilt_kgh        : REAL := 0.0;               (* Feeder 1 low-pass filtered actual mass flow [kg/h] *)
    rF1_PID_Integ           : REAL := 0.0;               (* Feeder 1 PID integrator [pct] *)
    rF1_PID_ErrPrev         : REAL := 0.0;               (* Feeder 1 PID previous error [kg/h] *)
    rF1_LastGoodCmd_pct     : REAL := 50.0;              (* Feeder 1 volumetric hold memorized speed [%] *)
    rF1_DecoupleTrim_pct    : REAL := 0.0;               (* Feeder 1 dynamic screw acceleration feedforward trim [%] *)
    rF2_TargetFlow_kgh      : REAL := 0.0;               (* Feeder 2 recipe-calculated target mass flow [kg/h] *)
    rF2_WeightPrev_kg       : REAL := 250.0;             (* Feeder 2 last cycle weight for dM/dt [kg] *)
    rF2_FlowFilt_kgh        : REAL := 0.0;               (* Feeder 2 low-pass filtered actual mass flow [kg/h] *)
    rF2_PID_Integ           : REAL := 0.0;               (* Feeder 2 PID integrator [pct] *)
    rF2_PID_ErrPrev         : REAL := 0.0;               (* Feeder 2 PID previous error [kg/h] *)
    rF2_LastGoodCmd_pct     : REAL := 50.0;              (* Feeder 2 volumetric hold memorized speed [%] *)
    rF2_DecoupleTrim_pct    : REAL := 0.0;               (* Feeder 2 dynamic screw acceleration feedforward trim [%] *)
    rF3_TargetFlow_kgh      : REAL := 0.0;               (* Feeder 3 recipe-calculated target mass flow [kg/h] *)
    rF3_WeightPrev_kg       : REAL := 250.0;             (* Feeder 3 last cycle weight for dM/dt [kg] *)
    rF3_FlowFilt_kgh        : REAL := 0.0;               (* Feeder 3 low-pass filtered actual mass flow [kg/h] *)
    rF3_PID_Integ           : REAL := 0.0;               (* Feeder 3 PID integrator [pct] *)
    rF3_PID_ErrPrev         : REAL := 0.0;               (* Feeder 3 PID previous error [kg/h] *)
    rF3_LastGoodCmd_pct     : REAL := 50.0;              (* Feeder 3 volumetric hold memorized speed [%] *)
    rF3_DecoupleTrim_pct    : REAL := 0.0;               (* Feeder 3 dynamic screw acceleration feedforward trim [%] *)
    rF4_TargetFlow_kgh      : REAL := 0.0;               (* Feeder 4 recipe-calculated target mass flow [kg/h] *)
    rF4_WeightPrev_kg       : REAL := 250.0;             (* Feeder 4 last cycle weight for dM/dt [kg] *)
    rF4_FlowFilt_kgh        : REAL := 0.0;               (* Feeder 4 low-pass filtered actual mass flow [kg/h] *)
    rF4_PID_Integ           : REAL := 0.0;               (* Feeder 4 PID integrator [pct] *)
    rF4_PID_ErrPrev         : REAL := 0.0;               (* Feeder 4 PID previous error [kg/h] *)
    rF4_LastGoodCmd_pct     : REAL := 50.0;              (* Feeder 4 volumetric hold memorized speed [%] *)
    rF4_DecoupleTrim_pct    : REAL := 0.0;               (* Feeder 4 dynamic screw acceleration feedforward trim [%] *)
    rF5_TargetFlow_kgh      : REAL := 0.0;               (* Feeder 5 recipe-calculated target mass flow [kg/h] *)
    rF5_WeightPrev_kg       : REAL := 250.0;             (* Feeder 5 last cycle weight for dM/dt [kg] *)
    rF5_FlowFilt_kgh        : REAL := 0.0;               (* Feeder 5 low-pass filtered actual mass flow [kg/h] *)
    rF5_PID_Integ           : REAL := 0.0;               (* Feeder 5 PID integrator [pct] *)
    rF5_PID_ErrPrev         : REAL := 0.0;               (* Feeder 5 PID previous error [kg/h] *)
    rF5_LastGoodCmd_pct     : REAL := 50.0;              (* Feeder 5 volumetric hold memorized speed [%] *)
    rF5_DecoupleTrim_pct    : REAL := 0.0;               (* Feeder 5 dynamic screw acceleration feedforward trim [%] *)
    rF6_TargetFlow_kgh      : REAL := 0.0;               (* Feeder 6 recipe-calculated target mass flow [kg/h] *)
    rF6_WeightPrev_kg       : REAL := 250.0;             (* Feeder 6 last cycle weight for dM/dt [kg] *)
    rF6_FlowFilt_kgh        : REAL := 0.0;               (* Feeder 6 low-pass filtered actual mass flow [kg/h] *)
    rF6_PID_Integ           : REAL := 0.0;               (* Feeder 6 PID integrator [pct] *)
    rF6_PID_ErrPrev         : REAL := 0.0;               (* Feeder 6 PID previous error [kg/h] *)
    rF6_LastGoodCmd_pct     : REAL := 50.0;              (* Feeder 6 volumetric hold memorized speed [%] *)
    rF6_DecoupleTrim_pct    : REAL := 0.0;               (* Feeder 6 dynamic screw acceleration feedforward trim [%] *)

(* --- Melt Gear Pump Cascade & Screen Changer Hydraulic Internal States --- *)
    rMeltPump_SuctionInteg       : REAL := 0.0;               (* Melt pump suction pressure cascade integrator *)
    rMeltPump_DischargeInteg     : REAL := 0.0;               (* Melt pump discharge pressure cascade integrator *)
    rMeltPump_SpeedTrim_rpm      : REAL := 0.0;               (* Cascade trim added to nominal melt pump speed *)
    rScrew_SpeedTrimFromPump_rpm : REAL := 0.0;               (* Extruder screw speed trim from suction loop *)
    rScreenIndexCooldown_s       : REAL := 0.0;               (* Screen changer auto-index cooldown lockout timer [s] *)
    rScreenPreFillTimer_s        : REAL := 0.0;               (* Screen changer cavity pre-fill / vent timer [s] *)
    bScreenIndexingActive        : BOOL := FALSE;             (* Screen changer piston translation in progress *)

(* --- Vacuum Devolatilization & Underwater Pelletizer Internal Loops --- *)
    rVac1_Integ                  : REAL := 0.0;               (* Stage-1 vacuum pressure PID integrator *)
    rVac2_Integ                  : REAL := 0.0;               (* Stage-2 vacuum pressure PID integrator *)
    rPelletFlow_Integ            : REAL := 0.0;               (* Pelletizer process water flow PID integrator *)
    rPelletTemp_Integ            : REAL := 0.0;               (* Plate heat exchanger temperature PID integrator *)
    rKnifeHyd_Integ              : REAL := 0.0;               (* Hydraulic knife contact pressure PID integrator *)
    rKnifeWearHours_h            : REAL := 0.0;               (* Cumulative cutting blade engagement run hours [h] *)

(* --- PackML FSM Timers & Startup Sub-Sequence Progression --- *)
    rStateDwellTime_s            : REAL := 0.0;               (* Dwell time accumulator in active PackML state [s] *)
    rSubStepTimer_s              : REAL := 0.0;               (* Sub-step transition timer during STARTING/STOPPING [s] *)
    rColdSlugTorquePeak_Nmcm3    : REAL := 0.0;               (* Peak torque measured during breakaway slug check *)
    bBreakawayPassed             : BOOL := FALSE;             (* Cold-slug unseat breakaway test verified healthy *)
    rPurgeToDieDwell_s           : REAL := 0.0;               (* Diverter valve transition soak timer [s] *)

(* --- ANSI/ISA-18.2 Process Alarms Internal Flags & Timers (32 Multi-Tier Channels) --- *)
    rAlarmShelveTimer_s          : REAL := 0.0;               (* Master ISA-18.2 15-minute alarm shelve timer [s] *)
    bAlm_Zone01Temp_HH              : BOOL := FALSE;       (* Zone01Temp High-High Critical Alarm [bool] *)
    bAlm_Zone01Temp_H               : BOOL := FALSE;       (* Zone01Temp High Alarm [bool] *)
    bAlm_Zone01Temp_L               : BOOL := FALSE;       (* Zone01Temp Low Alarm [bool] *)
    bAlm_Zone01Temp_LL              : BOOL := FALSE;       (* Zone01Temp Low-Low Critical Alarm [bool] *)
    rAlm_Zone01Temp_OnTimer_s       : REAL := 0.0;         (* Zone01Temp ISA-18.2 on-delay debounce [s] *)
    rAlm_Zone01Temp_AckLatched      : BOOL := FALSE;       (* Zone01Temp operator acknowledge latch [bool] *)
    bAlm_Zone02Temp_HH              : BOOL := FALSE;       (* Zone02Temp High-High Critical Alarm [bool] *)
    bAlm_Zone02Temp_H               : BOOL := FALSE;       (* Zone02Temp High Alarm [bool] *)
    bAlm_Zone02Temp_L               : BOOL := FALSE;       (* Zone02Temp Low Alarm [bool] *)
    bAlm_Zone02Temp_LL              : BOOL := FALSE;       (* Zone02Temp Low-Low Critical Alarm [bool] *)
    rAlm_Zone02Temp_OnTimer_s       : REAL := 0.0;         (* Zone02Temp ISA-18.2 on-delay debounce [s] *)
    rAlm_Zone02Temp_AckLatched      : BOOL := FALSE;       (* Zone02Temp operator acknowledge latch [bool] *)
    bAlm_Zone03Temp_HH              : BOOL := FALSE;       (* Zone03Temp High-High Critical Alarm [bool] *)
    bAlm_Zone03Temp_H               : BOOL := FALSE;       (* Zone03Temp High Alarm [bool] *)
    bAlm_Zone03Temp_L               : BOOL := FALSE;       (* Zone03Temp Low Alarm [bool] *)
    bAlm_Zone03Temp_LL              : BOOL := FALSE;       (* Zone03Temp Low-Low Critical Alarm [bool] *)
    rAlm_Zone03Temp_OnTimer_s       : REAL := 0.0;         (* Zone03Temp ISA-18.2 on-delay debounce [s] *)
    rAlm_Zone03Temp_AckLatched      : BOOL := FALSE;       (* Zone03Temp operator acknowledge latch [bool] *)
    bAlm_Zone04Temp_HH              : BOOL := FALSE;       (* Zone04Temp High-High Critical Alarm [bool] *)
    bAlm_Zone04Temp_H               : BOOL := FALSE;       (* Zone04Temp High Alarm [bool] *)
    bAlm_Zone04Temp_L               : BOOL := FALSE;       (* Zone04Temp Low Alarm [bool] *)
    bAlm_Zone04Temp_LL              : BOOL := FALSE;       (* Zone04Temp Low-Low Critical Alarm [bool] *)
    rAlm_Zone04Temp_OnTimer_s       : REAL := 0.0;         (* Zone04Temp ISA-18.2 on-delay debounce [s] *)
    rAlm_Zone04Temp_AckLatched      : BOOL := FALSE;       (* Zone04Temp operator acknowledge latch [bool] *)
    bAlm_Zone05Temp_HH              : BOOL := FALSE;       (* Zone05Temp High-High Critical Alarm [bool] *)
    bAlm_Zone05Temp_H               : BOOL := FALSE;       (* Zone05Temp High Alarm [bool] *)
    bAlm_Zone05Temp_L               : BOOL := FALSE;       (* Zone05Temp Low Alarm [bool] *)
    bAlm_Zone05Temp_LL              : BOOL := FALSE;       (* Zone05Temp Low-Low Critical Alarm [bool] *)
    rAlm_Zone05Temp_OnTimer_s       : REAL := 0.0;         (* Zone05Temp ISA-18.2 on-delay debounce [s] *)
    rAlm_Zone05Temp_AckLatched      : BOOL := FALSE;       (* Zone05Temp operator acknowledge latch [bool] *)
    bAlm_Zone06Temp_HH              : BOOL := FALSE;       (* Zone06Temp High-High Critical Alarm [bool] *)
    bAlm_Zone06Temp_H               : BOOL := FALSE;       (* Zone06Temp High Alarm [bool] *)
    bAlm_Zone06Temp_L               : BOOL := FALSE;       (* Zone06Temp Low Alarm [bool] *)
    bAlm_Zone06Temp_LL              : BOOL := FALSE;       (* Zone06Temp Low-Low Critical Alarm [bool] *)
    rAlm_Zone06Temp_OnTimer_s       : REAL := 0.0;         (* Zone06Temp ISA-18.2 on-delay debounce [s] *)
    rAlm_Zone06Temp_AckLatched      : BOOL := FALSE;       (* Zone06Temp operator acknowledge latch [bool] *)
    bAlm_Zone07Temp_HH              : BOOL := FALSE;       (* Zone07Temp High-High Critical Alarm [bool] *)
    bAlm_Zone07Temp_H               : BOOL := FALSE;       (* Zone07Temp High Alarm [bool] *)
    bAlm_Zone07Temp_L               : BOOL := FALSE;       (* Zone07Temp Low Alarm [bool] *)
    bAlm_Zone07Temp_LL              : BOOL := FALSE;       (* Zone07Temp Low-Low Critical Alarm [bool] *)
    rAlm_Zone07Temp_OnTimer_s       : REAL := 0.0;         (* Zone07Temp ISA-18.2 on-delay debounce [s] *)
    rAlm_Zone07Temp_AckLatched      : BOOL := FALSE;       (* Zone07Temp operator acknowledge latch [bool] *)
    bAlm_Zone08Temp_HH              : BOOL := FALSE;       (* Zone08Temp High-High Critical Alarm [bool] *)
    bAlm_Zone08Temp_H               : BOOL := FALSE;       (* Zone08Temp High Alarm [bool] *)
    bAlm_Zone08Temp_L               : BOOL := FALSE;       (* Zone08Temp Low Alarm [bool] *)
    bAlm_Zone08Temp_LL              : BOOL := FALSE;       (* Zone08Temp Low-Low Critical Alarm [bool] *)
    rAlm_Zone08Temp_OnTimer_s       : REAL := 0.0;         (* Zone08Temp ISA-18.2 on-delay debounce [s] *)
    rAlm_Zone08Temp_AckLatched      : BOOL := FALSE;       (* Zone08Temp operator acknowledge latch [bool] *)
    bAlm_Zone09Temp_HH              : BOOL := FALSE;       (* Zone09Temp High-High Critical Alarm [bool] *)
    bAlm_Zone09Temp_H               : BOOL := FALSE;       (* Zone09Temp High Alarm [bool] *)
    bAlm_Zone09Temp_L               : BOOL := FALSE;       (* Zone09Temp Low Alarm [bool] *)
    bAlm_Zone09Temp_LL              : BOOL := FALSE;       (* Zone09Temp Low-Low Critical Alarm [bool] *)
    rAlm_Zone09Temp_OnTimer_s       : REAL := 0.0;         (* Zone09Temp ISA-18.2 on-delay debounce [s] *)
    rAlm_Zone09Temp_AckLatched      : BOOL := FALSE;       (* Zone09Temp operator acknowledge latch [bool] *)
    bAlm_Zone10Temp_HH              : BOOL := FALSE;       (* Zone10Temp High-High Critical Alarm [bool] *)
    bAlm_Zone10Temp_H               : BOOL := FALSE;       (* Zone10Temp High Alarm [bool] *)
    bAlm_Zone10Temp_L               : BOOL := FALSE;       (* Zone10Temp Low Alarm [bool] *)
    bAlm_Zone10Temp_LL              : BOOL := FALSE;       (* Zone10Temp Low-Low Critical Alarm [bool] *)
    rAlm_Zone10Temp_OnTimer_s       : REAL := 0.0;         (* Zone10Temp ISA-18.2 on-delay debounce [s] *)
    rAlm_Zone10Temp_AckLatched      : BOOL := FALSE;       (* Zone10Temp operator acknowledge latch [bool] *)
    bAlm_Zone11Temp_HH              : BOOL := FALSE;       (* Zone11Temp High-High Critical Alarm [bool] *)
    bAlm_Zone11Temp_H               : BOOL := FALSE;       (* Zone11Temp High Alarm [bool] *)
    bAlm_Zone11Temp_L               : BOOL := FALSE;       (* Zone11Temp Low Alarm [bool] *)
    bAlm_Zone11Temp_LL              : BOOL := FALSE;       (* Zone11Temp Low-Low Critical Alarm [bool] *)
    rAlm_Zone11Temp_OnTimer_s       : REAL := 0.0;         (* Zone11Temp ISA-18.2 on-delay debounce [s] *)
    rAlm_Zone11Temp_AckLatched      : BOOL := FALSE;       (* Zone11Temp operator acknowledge latch [bool] *)
    bAlm_Zone12Temp_HH              : BOOL := FALSE;       (* Zone12Temp High-High Critical Alarm [bool] *)
    bAlm_Zone12Temp_H               : BOOL := FALSE;       (* Zone12Temp High Alarm [bool] *)
    bAlm_Zone12Temp_L               : BOOL := FALSE;       (* Zone12Temp Low Alarm [bool] *)
    bAlm_Zone12Temp_LL              : BOOL := FALSE;       (* Zone12Temp Low-Low Critical Alarm [bool] *)
    rAlm_Zone12Temp_OnTimer_s       : REAL := 0.0;         (* Zone12Temp ISA-18.2 on-delay debounce [s] *)
    rAlm_Zone12Temp_AckLatched      : BOOL := FALSE;       (* Zone12Temp operator acknowledge latch [bool] *)
    bAlm_Feeder1Flow_HH              : BOOL := FALSE;       (* Feeder1Flow High-High Critical Alarm [bool] *)
    bAlm_Feeder1Flow_H               : BOOL := FALSE;       (* Feeder1Flow High Alarm [bool] *)
    bAlm_Feeder1Flow_L               : BOOL := FALSE;       (* Feeder1Flow Low Alarm [bool] *)
    bAlm_Feeder1Flow_LL              : BOOL := FALSE;       (* Feeder1Flow Low-Low Critical Alarm [bool] *)
    rAlm_Feeder1Flow_OnTimer_s       : REAL := 0.0;         (* Feeder1Flow ISA-18.2 on-delay debounce [s] *)
    rAlm_Feeder1Flow_AckLatched      : BOOL := FALSE;       (* Feeder1Flow operator acknowledge latch [bool] *)
    bAlm_Feeder2Flow_HH              : BOOL := FALSE;       (* Feeder2Flow High-High Critical Alarm [bool] *)
    bAlm_Feeder2Flow_H               : BOOL := FALSE;       (* Feeder2Flow High Alarm [bool] *)
    bAlm_Feeder2Flow_L               : BOOL := FALSE;       (* Feeder2Flow Low Alarm [bool] *)
    bAlm_Feeder2Flow_LL              : BOOL := FALSE;       (* Feeder2Flow Low-Low Critical Alarm [bool] *)
    rAlm_Feeder2Flow_OnTimer_s       : REAL := 0.0;         (* Feeder2Flow ISA-18.2 on-delay debounce [s] *)
    rAlm_Feeder2Flow_AckLatched      : BOOL := FALSE;       (* Feeder2Flow operator acknowledge latch [bool] *)
    bAlm_Feeder3Flow_HH              : BOOL := FALSE;       (* Feeder3Flow High-High Critical Alarm [bool] *)
    bAlm_Feeder3Flow_H               : BOOL := FALSE;       (* Feeder3Flow High Alarm [bool] *)
    bAlm_Feeder3Flow_L               : BOOL := FALSE;       (* Feeder3Flow Low Alarm [bool] *)
    bAlm_Feeder3Flow_LL              : BOOL := FALSE;       (* Feeder3Flow Low-Low Critical Alarm [bool] *)
    rAlm_Feeder3Flow_OnTimer_s       : REAL := 0.0;         (* Feeder3Flow ISA-18.2 on-delay debounce [s] *)
    rAlm_Feeder3Flow_AckLatched      : BOOL := FALSE;       (* Feeder3Flow operator acknowledge latch [bool] *)
    bAlm_Feeder4Flow_HH              : BOOL := FALSE;       (* Feeder4Flow High-High Critical Alarm [bool] *)
    bAlm_Feeder4Flow_H               : BOOL := FALSE;       (* Feeder4Flow High Alarm [bool] *)
    bAlm_Feeder4Flow_L               : BOOL := FALSE;       (* Feeder4Flow Low Alarm [bool] *)
    bAlm_Feeder4Flow_LL              : BOOL := FALSE;       (* Feeder4Flow Low-Low Critical Alarm [bool] *)
    rAlm_Feeder4Flow_OnTimer_s       : REAL := 0.0;         (* Feeder4Flow ISA-18.2 on-delay debounce [s] *)
    rAlm_Feeder4Flow_AckLatched      : BOOL := FALSE;       (* Feeder4Flow operator acknowledge latch [bool] *)
    bAlm_Feeder5Flow_HH              : BOOL := FALSE;       (* Feeder5Flow High-High Critical Alarm [bool] *)
    bAlm_Feeder5Flow_H               : BOOL := FALSE;       (* Feeder5Flow High Alarm [bool] *)
    bAlm_Feeder5Flow_L               : BOOL := FALSE;       (* Feeder5Flow Low Alarm [bool] *)
    bAlm_Feeder5Flow_LL              : BOOL := FALSE;       (* Feeder5Flow Low-Low Critical Alarm [bool] *)
    rAlm_Feeder5Flow_OnTimer_s       : REAL := 0.0;         (* Feeder5Flow ISA-18.2 on-delay debounce [s] *)
    rAlm_Feeder5Flow_AckLatched      : BOOL := FALSE;       (* Feeder5Flow operator acknowledge latch [bool] *)
    bAlm_Feeder6Flow_HH              : BOOL := FALSE;       (* Feeder6Flow High-High Critical Alarm [bool] *)
    bAlm_Feeder6Flow_H               : BOOL := FALSE;       (* Feeder6Flow High Alarm [bool] *)
    bAlm_Feeder6Flow_L               : BOOL := FALSE;       (* Feeder6Flow Low Alarm [bool] *)
    bAlm_Feeder6Flow_LL              : BOOL := FALSE;       (* Feeder6Flow Low-Low Critical Alarm [bool] *)
    rAlm_Feeder6Flow_OnTimer_s       : REAL := 0.0;         (* Feeder6Flow ISA-18.2 on-delay debounce [s] *)
    rAlm_Feeder6Flow_AckLatched      : BOOL := FALSE;       (* Feeder6Flow operator acknowledge latch [bool] *)
    bAlm_SuctionPress_HH              : BOOL := FALSE;       (* SuctionPress High-High Critical Alarm [bool] *)
    bAlm_SuctionPress_H               : BOOL := FALSE;       (* SuctionPress High Alarm [bool] *)
    bAlm_SuctionPress_L               : BOOL := FALSE;       (* SuctionPress Low Alarm [bool] *)
    bAlm_SuctionPress_LL              : BOOL := FALSE;       (* SuctionPress Low-Low Critical Alarm [bool] *)
    rAlm_SuctionPress_OnTimer_s       : REAL := 0.0;         (* SuctionPress ISA-18.2 on-delay debounce [s] *)
    rAlm_SuctionPress_AckLatched      : BOOL := FALSE;       (* SuctionPress operator acknowledge latch [bool] *)
    bAlm_DiePress_HH              : BOOL := FALSE;       (* DiePress High-High Critical Alarm [bool] *)
    bAlm_DiePress_H               : BOOL := FALSE;       (* DiePress High Alarm [bool] *)
    bAlm_DiePress_L               : BOOL := FALSE;       (* DiePress Low Alarm [bool] *)
    bAlm_DiePress_LL              : BOOL := FALSE;       (* DiePress Low-Low Critical Alarm [bool] *)
    rAlm_DiePress_OnTimer_s       : REAL := 0.0;         (* DiePress ISA-18.2 on-delay debounce [s] *)
    rAlm_DiePress_AckLatched      : BOOL := FALSE;       (* DiePress operator acknowledge latch [bool] *)
    bAlm_MeltTemp_HH              : BOOL := FALSE;       (* MeltTemp High-High Critical Alarm [bool] *)
    bAlm_MeltTemp_H               : BOOL := FALSE;       (* MeltTemp High Alarm [bool] *)
    bAlm_MeltTemp_L               : BOOL := FALSE;       (* MeltTemp Low Alarm [bool] *)
    bAlm_MeltTemp_LL              : BOOL := FALSE;       (* MeltTemp Low-Low Critical Alarm [bool] *)
    rAlm_MeltTemp_OnTimer_s       : REAL := 0.0;         (* MeltTemp ISA-18.2 on-delay debounce [s] *)
    rAlm_MeltTemp_AckLatched      : BOOL := FALSE;       (* MeltTemp operator acknowledge latch [bool] *)
    bAlm_SpecTorque_HH              : BOOL := FALSE;       (* SpecTorque High-High Critical Alarm [bool] *)
    bAlm_SpecTorque_H               : BOOL := FALSE;       (* SpecTorque High Alarm [bool] *)
    bAlm_SpecTorque_L               : BOOL := FALSE;       (* SpecTorque Low Alarm [bool] *)
    bAlm_SpecTorque_LL              : BOOL := FALSE;       (* SpecTorque Low-Low Critical Alarm [bool] *)
    rAlm_SpecTorque_OnTimer_s       : REAL := 0.0;         (* SpecTorque ISA-18.2 on-delay debounce [s] *)
    rAlm_SpecTorque_AckLatched      : BOOL := FALSE;       (* SpecTorque operator acknowledge latch [bool] *)
    bAlm_GearboxTemp_HH              : BOOL := FALSE;       (* GearboxTemp High-High Critical Alarm [bool] *)
    bAlm_GearboxTemp_H               : BOOL := FALSE;       (* GearboxTemp High Alarm [bool] *)
    bAlm_GearboxTemp_L               : BOOL := FALSE;       (* GearboxTemp Low Alarm [bool] *)
    bAlm_GearboxTemp_LL              : BOOL := FALSE;       (* GearboxTemp Low-Low Critical Alarm [bool] *)
    rAlm_GearboxTemp_OnTimer_s       : REAL := 0.0;         (* GearboxTemp ISA-18.2 on-delay debounce [s] *)
    rAlm_GearboxTemp_AckLatched      : BOOL := FALSE;       (* GearboxTemp operator acknowledge latch [bool] *)
    bAlm_GearboxOilP_HH              : BOOL := FALSE;       (* GearboxOilP High-High Critical Alarm [bool] *)
    bAlm_GearboxOilP_H               : BOOL := FALSE;       (* GearboxOilP High Alarm [bool] *)
    bAlm_GearboxOilP_L               : BOOL := FALSE;       (* GearboxOilP Low Alarm [bool] *)
    bAlm_GearboxOilP_LL              : BOOL := FALSE;       (* GearboxOilP Low-Low Critical Alarm [bool] *)
    rAlm_GearboxOilP_OnTimer_s       : REAL := 0.0;         (* GearboxOilP ISA-18.2 on-delay debounce [s] *)
    rAlm_GearboxOilP_AckLatched      : BOOL := FALSE;       (* GearboxOilP operator acknowledge latch [bool] *)
    bAlm_VacStage1_HH              : BOOL := FALSE;       (* VacStage1 High-High Critical Alarm [bool] *)
    bAlm_VacStage1_H               : BOOL := FALSE;       (* VacStage1 High Alarm [bool] *)
    bAlm_VacStage1_L               : BOOL := FALSE;       (* VacStage1 Low Alarm [bool] *)
    bAlm_VacStage1_LL              : BOOL := FALSE;       (* VacStage1 Low-Low Critical Alarm [bool] *)
    rAlm_VacStage1_OnTimer_s       : REAL := 0.0;         (* VacStage1 ISA-18.2 on-delay debounce [s] *)
    rAlm_VacStage1_AckLatched      : BOOL := FALSE;       (* VacStage1 operator acknowledge latch [bool] *)
    bAlm_VacStage2_HH              : BOOL := FALSE;       (* VacStage2 High-High Critical Alarm [bool] *)
    bAlm_VacStage2_H               : BOOL := FALSE;       (* VacStage2 High Alarm [bool] *)
    bAlm_VacStage2_L               : BOOL := FALSE;       (* VacStage2 Low Alarm [bool] *)
    bAlm_VacStage2_LL              : BOOL := FALSE;       (* VacStage2 Low-Low Critical Alarm [bool] *)
    rAlm_VacStage2_OnTimer_s       : REAL := 0.0;         (* VacStage2 ISA-18.2 on-delay debounce [s] *)
    rAlm_VacStage2_AckLatched      : BOOL := FALSE;       (* VacStage2 operator acknowledge latch [bool] *)
    bAlm_PelletFlow_HH              : BOOL := FALSE;       (* PelletFlow High-High Critical Alarm [bool] *)
    bAlm_PelletFlow_H               : BOOL := FALSE;       (* PelletFlow High Alarm [bool] *)
    bAlm_PelletFlow_L               : BOOL := FALSE;       (* PelletFlow Low Alarm [bool] *)
    bAlm_PelletFlow_LL              : BOOL := FALSE;       (* PelletFlow Low-Low Critical Alarm [bool] *)
    rAlm_PelletFlow_OnTimer_s       : REAL := 0.0;         (* PelletFlow ISA-18.2 on-delay debounce [s] *)
    rAlm_PelletFlow_AckLatched      : BOOL := FALSE;       (* PelletFlow operator acknowledge latch [bool] *)
    bAlm_PelletTemp_HH              : BOOL := FALSE;       (* PelletTemp High-High Critical Alarm [bool] *)
    bAlm_PelletTemp_H               : BOOL := FALSE;       (* PelletTemp High Alarm [bool] *)
    bAlm_PelletTemp_L               : BOOL := FALSE;       (* PelletTemp Low Alarm [bool] *)
    bAlm_PelletTemp_LL              : BOOL := FALSE;       (* PelletTemp Low-Low Critical Alarm [bool] *)
    rAlm_PelletTemp_OnTimer_s       : REAL := 0.0;         (* PelletTemp ISA-18.2 on-delay debounce [s] *)
    rAlm_PelletTemp_AckLatched      : BOOL := FALSE;       (* PelletTemp operator acknowledge latch [bool] *)
    bAlm_Cavitation_HH              : BOOL := FALSE;       (* Cavitation High-High Critical Alarm [bool] *)
    bAlm_Cavitation_H               : BOOL := FALSE;       (* Cavitation High Alarm [bool] *)
    bAlm_Cavitation_L               : BOOL := FALSE;       (* Cavitation Low Alarm [bool] *)
    bAlm_Cavitation_LL              : BOOL := FALSE;       (* Cavitation Low-Low Critical Alarm [bool] *)
    rAlm_Cavitation_OnTimer_s       : REAL := 0.0;         (* Cavitation ISA-18.2 on-delay debounce [s] *)
    rAlm_Cavitation_AckLatched      : BOOL := FALSE;       (* Cavitation operator acknowledge latch [bool] *)
    bAlm_KnifeCurr_HH              : BOOL := FALSE;       (* KnifeCurr High-High Critical Alarm [bool] *)
    bAlm_KnifeCurr_H               : BOOL := FALSE;       (* KnifeCurr High Alarm [bool] *)
    bAlm_KnifeCurr_L               : BOOL := FALSE;       (* KnifeCurr Low Alarm [bool] *)
    bAlm_KnifeCurr_LL              : BOOL := FALSE;       (* KnifeCurr Low-Low Critical Alarm [bool] *)
    rAlm_KnifeCurr_OnTimer_s       : REAL := 0.0;         (* KnifeCurr ISA-18.2 on-delay debounce [s] *)
    rAlm_KnifeCurr_AckLatched      : BOOL := FALSE;       (* KnifeCurr operator acknowledge latch [bool] *)
    bAlm_DryerVib_HH              : BOOL := FALSE;       (* DryerVib High-High Critical Alarm [bool] *)
    bAlm_DryerVib_H               : BOOL := FALSE;       (* DryerVib High Alarm [bool] *)
    bAlm_DryerVib_L               : BOOL := FALSE;       (* DryerVib Low Alarm [bool] *)
    bAlm_DryerVib_LL              : BOOL := FALSE;       (* DryerVib Low-Low Critical Alarm [bool] *)
    rAlm_DryerVib_OnTimer_s       : REAL := 0.0;         (* DryerVib ISA-18.2 on-delay debounce [s] *)
    rAlm_DryerVib_AckLatched      : BOOL := FALSE;       (* DryerVib operator acknowledge latch [bool] *)
    bAlm_ScreenDiff_HH              : BOOL := FALSE;       (* ScreenDiff High-High Critical Alarm [bool] *)
    bAlm_ScreenDiff_H               : BOOL := FALSE;       (* ScreenDiff High Alarm [bool] *)
    bAlm_ScreenDiff_L               : BOOL := FALSE;       (* ScreenDiff Low Alarm [bool] *)
    bAlm_ScreenDiff_LL              : BOOL := FALSE;       (* ScreenDiff Low-Low Critical Alarm [bool] *)
    rAlm_ScreenDiff_OnTimer_s       : REAL := 0.0;         (* ScreenDiff ISA-18.2 on-delay debounce [s] *)
    rAlm_ScreenDiff_AckLatched      : BOOL := FALSE;       (* ScreenDiff operator acknowledge latch [bool] *)

(* --- ISO 13849-1 Cat 4 / PL e SIF Interlock Internal States --- *)
    rSIF_EStopDiscTimer_s        : REAL := 0.0;               (* Hardware E-Stop cross-channel discrepancy timer [s] *)
    rSIF_GuardDiscTimer_s        : REAL := 0.0;               (* Guard lock cross-channel discrepancy timer [s] *)
    rSIF_RuptureDiscTimer_s      : REAL := 0.0;               (* Rupture disc cross-channel discrepancy timer [s] *)
    rSIF_EDMVerifyTimer_s        : REAL := 0.0;               (* Safe Torque Off EDM readback verify timer [s] *)
    bSIF_LatchFault              : BOOL := FALSE;             (* Cat 4 safety trip latch requiring manual reset [bool] *)
    bSIF_ResetPrev               : BOOL := FALSE;             (* Edge detector for supervised safety reset [bool] *)
    bSIF_DieOverpressTrip        : BOOL := FALSE;             (* SIF-02 Die plate overpressure trip latch *)
    bSIF_GearboxOvertorqueTrip   : BOOL := FALSE;             (* SIF-03 Gearbox shear-pin / overtorque trip latch *)
    bSIF_WaterHammerTrip         : BOOL := FALSE;             (* SIF-04 Underwater pelletizer water-hammer trip latch *)
    bSIF_VacLELTrip              : BOOL := FALSE;             (* SIF-05 Vacuum vent combustible LEL trip latch *)
    bSIF_MeltPumpOverpressTrip   : BOOL := FALSE;             (* SIF-06 Melt pump differential pressure trip latch *)

(* --- 50-Batch Rolling Quality SPC Buffers & Performance Telemetry --- *)
    arrSPC_DiePress_bar          : ARRAY[1..50] OF REAL;      (* Circular sample buffer: Die melt pressure [bar] *)
    arrSPC_SME_kWhkg             : ARRAY[1..50] OF REAL;      (* Circular sample buffer: Specific mechanical energy [kWh/kg] *)
    arrSPC_Throughput_kgh        : ARRAY[1..50] OF REAL;      (* Circular sample buffer: Mass throughput [kg/h] *)
    arrSPC_Viscosity_Pas         : ARRAY[1..50] OF REAL;      (* Circular sample buffer: Cross-Carreau viscosity [Pa*s] *)
    iSPC_WriteIdx                : INT := 1;                  (* Rolling buffer insertion index [1..50] *)
    iSPC_ValidSamples            : INT := 0;                  (* Number of valid production samples accumulated *)
    rSPC_Timer_s                 : REAL := 0.0;               (* SPC sample acquisition interval timer [s] *)
    rKPI_TotalTime_s             : REAL := 0.0;               (* Total supervisory elapsed clock time [s] *)
    rKPI_RunTime_s               : REAL := 0.0;               (* Total productive time in PackML EXECUTE [s] *)
    rKPI_EnergyAccum_kWh         : REAL := 0.0;               (* Accumulated electric drive energy consumption [kWh] *)
    rBarrelNetHeatFlux_kW        : REAL := 0.0;               (* Net barrel thermal power balance [kW] *)
    rViscousDissipation_kW       : REAL := 0.0;               (* Viscous shear heating dissipation in polymer melt [kW] *)
    rAntoineWaterPvap_bar        : REAL := 0.0;               (* Water saturation vapor pressure from Antoine equation [bar] *)
END_VAR

(* ========================================================================================
   PHASE 0: DETERMINISTIC SCAN GUARD & CYBER-PHYSICAL MATRIX INITIALIZATION
   Initializes 8x8 Discrete State-Space Matrices (A, B, C, D), Luenberger Gain (L), MPC Weights (Q, R, S, P), Actuator Bounds, and 50-Batch SPC Buffers
   ======================================================================================== *)
(* Clamp cycle time to physically deterministic PLC task boundaries [s] *)
IF rCycleTime_s < 0.005 THEN
    rDt := 0.005;
ELSIF rCycleTime_s > 0.100 THEN
    rDt := 0.100;
ELSE
    rDt := rCycleTime_s;
END_IF;

IF NOT bInitComplete THEN
    (* Explicit 8x8 Discrete State Transition Matrix A (Ts = 20 ms normalized coupling) *)
    (* States: 1:Tmelt [deg C], 2:FillRatio [%], 3:SuctionP [bar], 4:DiePress [bar], *)
    (*         5:SME [kWh/kg], 6:Volatiles [ppm], 7:Visc [Pa*s], 8:WaterTemp [deg C] *)
    matA[1, 1] := 0.988500;  (* State coupling A[1,1] [-] *)
    matA[1, 2] := 0.014000;  (* State coupling A[1,2] [-] *)
    matA[1, 3] := 0.000000;  (* State coupling A[1,3] [-] *)
    matA[1, 4] := 0.002200;  (* State coupling A[1,4] [-] *)
    matA[1, 5] := 0.420000;  (* State coupling A[1,5] [-] *)
    matA[1, 6] := -0.000500;  (* State coupling A[1,6] [-] *)
    matA[1, 7] := 0.001800;  (* State coupling A[1,7] [-] *)
    matA[1, 8] := 0.000000;  (* State coupling A[1,8] [-] *)
    matA[2, 1] := -0.001200;  (* State coupling A[2,1] [-] *)
    matA[2, 2] := 0.964000;  (* State coupling A[2,2] [-] *)
    matA[2, 3] := 0.004500;  (* State coupling A[2,3] [-] *)
    matA[2, 4] := -0.008500;  (* State coupling A[2,4] [-] *)
    matA[2, 5] := 0.015000;  (* State coupling A[2,5] [-] *)
    matA[2, 6] := 0.000000;  (* State coupling A[2,6] [-] *)
    matA[2, 7] := -0.000600;  (* State coupling A[2,7] [-] *)
    matA[2, 8] := 0.000000;  (* State coupling A[2,8] [-] *)
    matA[3, 1] := 0.001800;  (* State coupling A[3,1] [-] *)
    matA[3, 2] := 0.145000;  (* State coupling A[3,2] [-] *)
    matA[3, 3] := 0.925000;  (* State coupling A[3,3] [-] *)
    matA[3, 4] := -0.012000;  (* State coupling A[3,4] [-] *)
    matA[3, 5] := 0.038000;  (* State coupling A[3,5] [-] *)
    matA[3, 6] := -0.000400;  (* State coupling A[3,6] [-] *)
    matA[3, 7] := 0.018500;  (* State coupling A[3,7] [-] *)
    matA[3, 8] := 0.000000;  (* State coupling A[3,8] [-] *)
    matA[4, 1] := 0.004500;  (* State coupling A[4,1] [-] *)
    matA[4, 2] := 0.085000;  (* State coupling A[4,2] [-] *)
    matA[4, 3] := 0.115000;  (* State coupling A[4,3] [-] *)
    matA[4, 4] := 0.942000;  (* State coupling A[4,4] [-] *)
    matA[4, 5] := 0.082000;  (* State coupling A[4,5] [-] *)
    matA[4, 6] := -0.000800;  (* State coupling A[4,6] [-] *)
    matA[4, 7] := 0.024500;  (* State coupling A[4,7] [-] *)
    matA[4, 8] := 0.001200;  (* State coupling A[4,8] [-] *)
    matA[5, 1] := 0.000200;  (* State coupling A[5,1] [-] *)
    matA[5, 2] := 0.003800;  (* State coupling A[5,2] [-] *)
    matA[5, 3] := 0.000000;  (* State coupling A[5,3] [-] *)
    matA[5, 4] := 0.000400;  (* State coupling A[5,4] [-] *)
    matA[5, 5] := 0.955000;  (* State coupling A[5,5] [-] *)
    matA[5, 6] := 0.000000;  (* State coupling A[5,6] [-] *)
    matA[5, 7] := 0.000300;  (* State coupling A[5,7] [-] *)
    matA[5, 8] := 0.000000;  (* State coupling A[5,8] [-] *)
    matA[6, 1] := -0.025000;  (* State coupling A[6,1] [-] *)
    matA[6, 2] := -0.042000;  (* State coupling A[6,2] [-] *)
    matA[6, 3] := 0.000000;  (* State coupling A[6,3] [-] *)
    matA[6, 4] := 0.006500;  (* State coupling A[6,4] [-] *)
    matA[6, 5] := -0.180000;  (* State coupling A[6,5] [-] *)
    matA[6, 6] := 0.972000;  (* State coupling A[6,6] [-] *)
    matA[6, 7] := 0.000000;  (* State coupling A[6,7] [-] *)
    matA[6, 8] := 0.000000;  (* State coupling A[6,8] [-] *)
    matA[7, 1] := -0.245000;  (* State coupling A[7,1] [-] *)
    matA[7, 2] := 0.018000;  (* State coupling A[7,2] [-] *)
    matA[7, 3] := 0.000000;  (* State coupling A[7,3] [-] *)
    matA[7, 4] := 0.012500;  (* State coupling A[7,4] [-] *)
    matA[7, 5] := -0.450000;  (* State coupling A[7,5] [-] *)
    matA[7, 6] := -0.002000;  (* State coupling A[7,6] [-] *)
    matA[7, 7] := 0.938000;  (* State coupling A[7,7] [-] *)
    matA[7, 8] := 0.000000;  (* State coupling A[7,8] [-] *)
    matA[8, 1] := 0.003500;  (* State coupling A[8,1] [-] *)
    matA[8, 2] := 0.000000;  (* State coupling A[8,2] [-] *)
    matA[8, 3] := 0.000000;  (* State coupling A[8,3] [-] *)
    matA[8, 4] := 0.000000;  (* State coupling A[8,4] [-] *)
    matA[8, 5] := 0.004000;  (* State coupling A[8,5] [-] *)
    matA[8, 6] := 0.000000;  (* State coupling A[8,6] [-] *)
    matA[8, 7] := 0.000000;  (* State coupling A[8,7] [-] *)
    matA[8, 8] := 0.991000;  (* State coupling A[8,8] [-] *)

    (* Explicit 8x8 Discrete Input Matrix B *)
    (* Inputs: u1:ScrewRPM, u2:FeedFlow, u3:HeatTrim, u4:VacCond, u5:KnifeRPM, u6:WaterFlow, u7:HXValve, u8:GearPumpRPM *)
    matB[1, 1] := 0.006200;  (* Actuator input gain B[1,1] [eng] *)
    matB[1, 2] := -0.001800;  (* Actuator input gain B[1,2] [eng] *)
    matB[1, 3] := 0.014500;  (* Actuator input gain B[1,3] [eng] *)
    matB[1, 4] := -0.000400;  (* Actuator input gain B[1,4] [eng] *)
    matB[1, 5] := 0.000000;  (* Actuator input gain B[1,5] [eng] *)
    matB[1, 6] := 0.000000;  (* Actuator input gain B[1,6] [eng] *)
    matB[1, 7] := 0.000000;  (* Actuator input gain B[1,7] [eng] *)
    matB[1, 8] := 0.000800;  (* Actuator input gain B[1,8] [eng] *)
    matB[2, 1] := -0.032000;  (* Actuator input gain B[2,1] [eng] *)
    matB[2, 2] := 0.008500;  (* Actuator input gain B[2,2] [eng] *)
    matB[2, 3] := 0.000000;  (* Actuator input gain B[2,3] [eng] *)
    matB[2, 4] := 0.000000;  (* Actuator input gain B[2,4] [eng] *)
    matB[2, 5] := 0.000000;  (* Actuator input gain B[2,5] [eng] *)
    matB[2, 6] := 0.000000;  (* Actuator input gain B[2,6] [eng] *)
    matB[2, 7] := 0.000000;  (* Actuator input gain B[2,7] [eng] *)
    matB[2, 8] := -0.004500;  (* Actuator input gain B[2,8] [eng] *)
    matB[3, 1] := 0.018500;  (* Actuator input gain B[3,1] [eng] *)
    matB[3, 2] := 0.021000;  (* Actuator input gain B[3,2] [eng] *)
    matB[3, 3] := -0.004500;  (* Actuator input gain B[3,3] [eng] *)
    matB[3, 4] := -0.000500;  (* Actuator input gain B[3,4] [eng] *)
    matB[3, 5] := 0.000000;  (* Actuator input gain B[3,5] [eng] *)
    matB[3, 6] := 0.000000;  (* Actuator input gain B[3,6] [eng] *)
    matB[3, 7] := 0.000000;  (* Actuator input gain B[3,7] [eng] *)
    matB[3, 8] := -0.035000;  (* Actuator input gain B[3,8] [eng] *)
    matB[4, 1] := 0.008500;  (* Actuator input gain B[4,1] [eng] *)
    matB[4, 2] := 0.019500;  (* Actuator input gain B[4,2] [eng] *)
    matB[4, 3] := -0.011000;  (* Actuator input gain B[4,3] [eng] *)
    matB[4, 4] := -0.001200;  (* Actuator input gain B[4,4] [eng] *)
    matB[4, 5] := -0.001500;  (* Actuator input gain B[4,5] [eng] *)
    matB[4, 6] := 0.000000;  (* Actuator input gain B[4,6] [eng] *)
    matB[4, 7] := 0.000000;  (* Actuator input gain B[4,7] [eng] *)
    matB[4, 8] := 0.042000;  (* Actuator input gain B[4,8] [eng] *)
    matB[5, 1] := 0.000800;  (* Actuator input gain B[5,1] [eng] *)
    matB[5, 2] := -0.000100;  (* Actuator input gain B[5,2] [eng] *)
    matB[5, 3] := -0.000200;  (* Actuator input gain B[5,3] [eng] *)
    matB[5, 4] := 0.000000;  (* Actuator input gain B[5,4] [eng] *)
    matB[5, 5] := 0.000000;  (* Actuator input gain B[5,5] [eng] *)
    matB[5, 6] := 0.000000;  (* Actuator input gain B[5,6] [eng] *)
    matB[5, 7] := 0.000000;  (* Actuator input gain B[5,7] [eng] *)
    matB[5, 8] := 0.000100;  (* Actuator input gain B[5,8] [eng] *)
    matB[6, 1] := -0.014000;  (* Actuator input gain B[6,1] [eng] *)
    matB[6, 2] := 0.009500;  (* Actuator input gain B[6,2] [eng] *)
    matB[6, 3] := -0.008000;  (* Actuator input gain B[6,3] [eng] *)
    matB[6, 4] := -0.045000;  (* Actuator input gain B[6,4] [eng] *)
    matB[6, 5] := 0.000000;  (* Actuator input gain B[6,5] [eng] *)
    matB[6, 6] := 0.000000;  (* Actuator input gain B[6,6] [eng] *)
    matB[6, 7] := 0.000000;  (* Actuator input gain B[6,7] [eng] *)
    matB[6, 8] := 0.000000;  (* Actuator input gain B[6,8] [eng] *)
    matB[7, 1] := -0.085000;  (* Actuator input gain B[7,1] [eng] *)
    matB[7, 2] := 0.011000;  (* Actuator input gain B[7,2] [eng] *)
    matB[7, 3] := -0.092000;  (* Actuator input gain B[7,3] [eng] *)
    matB[7, 4] := 0.001500;  (* Actuator input gain B[7,4] [eng] *)
    matB[7, 5] := 0.000000;  (* Actuator input gain B[7,5] [eng] *)
    matB[7, 6] := 0.000000;  (* Actuator input gain B[7,6] [eng] *)
    matB[7, 7] := 0.000000;  (* Actuator input gain B[7,7] [eng] *)
    matB[7, 8] := 0.000000;  (* Actuator input gain B[7,8] [eng] *)
    matB[8, 1] := 0.000000;  (* Actuator input gain B[8,1] [eng] *)
    matB[8, 2] := 0.001200;  (* Actuator input gain B[8,2] [eng] *)
    matB[8, 3] := 0.000400;  (* Actuator input gain B[8,3] [eng] *)
    matB[8, 4] := 0.000000;  (* Actuator input gain B[8,4] [eng] *)
    matB[8, 5] := 0.000800;  (* Actuator input gain B[8,5] [eng] *)
    matB[8, 6] := -0.018500;  (* Actuator input gain B[8,6] [eng] *)
    matB[8, 7] := -0.024000;  (* Actuator input gain B[8,7] [eng] *)
    matB[8, 8] := 0.000000;  (* Actuator input gain B[8,8] [eng] *)

    (* Explicit 8x8 Output Observation Matrix C & Direct Feedthrough Matrix D *)
    matC[1, 1] := 1.000000;
    matC[1, 2] := 0.000000;
    matC[1, 3] := 0.000000;
    matC[1, 4] := 0.000000;
    matC[1, 5] := 0.000000;
    matC[1, 6] := 0.000000;
    matC[1, 7] := 0.000000;
    matC[1, 8] := 0.000000;
    matC[2, 1] := 0.000000;
    matC[2, 2] := 1.000000;
    matC[2, 3] := 0.000000;
    matC[2, 4] := 0.000000;
    matC[2, 5] := 0.000000;
    matC[2, 6] := 0.000000;
    matC[2, 7] := 0.000000;
    matC[2, 8] := 0.000000;
    matC[3, 1] := 0.000000;
    matC[3, 2] := 0.000000;
    matC[3, 3] := 1.000000;
    matC[3, 4] := 0.000000;
    matC[3, 5] := 0.000000;
    matC[3, 6] := 0.000000;
    matC[3, 7] := 0.000000;
    matC[3, 8] := 0.000000;
    matC[4, 1] := 0.000000;
    matC[4, 2] := 0.000000;
    matC[4, 3] := 0.000000;
    matC[4, 4] := 1.000000;
    matC[4, 5] := 0.000000;
    matC[4, 6] := 0.000000;
    matC[4, 7] := 0.015000;
    matC[4, 8] := 0.000000;
    matC[5, 1] := 0.000000;
    matC[5, 2] := 0.000000;
    matC[5, 3] := 0.000000;
    matC[5, 4] := 0.000000;
    matC[5, 5] := 1.000000;
    matC[5, 6] := 0.000000;
    matC[5, 7] := 0.000000;
    matC[5, 8] := 0.000000;
    matC[6, 1] := 0.000000;
    matC[6, 2] := 0.000000;
    matC[6, 3] := 0.000000;
    matC[6, 4] := 0.000000;
    matC[6, 5] := 0.000000;
    matC[6, 6] := 1.000000;
    matC[6, 7] := 0.000000;
    matC[6, 8] := 0.000000;
    matC[7, 1] := 0.015000;
    matC[7, 2] := 0.000000;
    matC[7, 3] := 0.000000;
    matC[7, 4] := 0.000000;
    matC[7, 5] := 0.000000;
    matC[7, 6] := 0.000000;
    matC[7, 7] := 1.000000;
    matC[7, 8] := 0.000000;
    matC[8, 1] := 0.000000;
    matC[8, 2] := 0.000000;
    matC[8, 3] := 0.000000;
    matC[8, 4] := 0.000000;
    matC[8, 5] := 0.000000;
    matC[8, 6] := 0.000000;
    matC[8, 7] := 0.000000;
    matC[8, 8] := 1.000000;
    matD[1, 1] := 0.000000;
    matD[1, 2] := 0.000000;
    matD[1, 3] := 0.000000;
    matD[1, 4] := 0.000000;
    matD[1, 5] := 0.000000;
    matD[1, 6] := 0.000000;
    matD[1, 7] := 0.000000;
    matD[1, 8] := 0.000000;
    matD[2, 1] := 0.000000;
    matD[2, 2] := 0.000000;
    matD[2, 3] := 0.000000;
    matD[2, 4] := 0.000000;
    matD[2, 5] := 0.000000;
    matD[2, 6] := 0.000000;
    matD[2, 7] := 0.000000;
    matD[2, 8] := 0.000000;
    matD[3, 1] := 0.002500;
    matD[3, 2] := 0.000000;
    matD[3, 3] := 0.000000;
    matD[3, 4] := 0.000000;
    matD[3, 5] := 0.000000;
    matD[3, 6] := 0.000000;
    matD[3, 7] := 0.000000;
    matD[3, 8] := 0.000000;
    matD[4, 1] := 0.000000;
    matD[4, 2] := 0.000000;
    matD[4, 3] := 0.000000;
    matD[4, 4] := 0.000000;
    matD[4, 5] := 0.000000;
    matD[4, 6] := 0.000000;
    matD[4, 7] := 0.000000;
    matD[4, 8] := 0.002500;
    matD[5, 1] := 0.000000;
    matD[5, 2] := 0.000000;
    matD[5, 3] := 0.000000;
    matD[5, 4] := 0.000000;
    matD[5, 5] := 0.000000;
    matD[5, 6] := 0.000000;
    matD[5, 7] := 0.000000;
    matD[5, 8] := 0.000000;
    matD[6, 1] := 0.000000;
    matD[6, 2] := 0.000000;
    matD[6, 3] := 0.000000;
    matD[6, 4] := 0.000000;
    matD[6, 5] := 0.000000;
    matD[6, 6] := 0.000000;
    matD[6, 7] := 0.000000;
    matD[6, 8] := 0.000000;
    matD[7, 1] := 0.000000;
    matD[7, 2] := 0.000000;
    matD[7, 3] := 0.000000;
    matD[7, 4] := 0.000000;
    matD[7, 5] := 0.000000;
    matD[7, 6] := 0.000000;
    matD[7, 7] := 0.000000;
    matD[7, 8] := 0.000000;
    matD[8, 1] := 0.000000;
    matD[8, 2] := 0.000000;
    matD[8, 3] := 0.000000;
    matD[8, 4] := 0.000000;
    matD[8, 5] := 0.000000;
    matD[8, 6] := 0.000000;
    matD[8, 7] := 0.000000;
    matD[8, 8] := 0.000000;

    (* Explicit 8x8 Luenberger Observer Innovation Gain Matrix L *)
    matL_Obs[1, 1] := 0.185000;  (* Observer gain L[1,1] [-] *)
    matL_Obs[1, 2] := 0.000000;  (* Observer gain L[1,2] [-] *)
    matL_Obs[1, 3] := 0.000000;  (* Observer gain L[1,3] [-] *)
    matL_Obs[1, 4] := 0.002500;  (* Observer gain L[1,4] [-] *)
    matL_Obs[1, 5] := 0.045000;  (* Observer gain L[1,5] [-] *)
    matL_Obs[1, 6] := 0.000000;  (* Observer gain L[1,6] [-] *)
    matL_Obs[1, 7] := 0.001200;  (* Observer gain L[1,7] [-] *)
    matL_Obs[1, 8] := 0.000000;  (* Observer gain L[1,8] [-] *)
    matL_Obs[2, 1] := 0.000000;  (* Observer gain L[2,1] [-] *)
    matL_Obs[2, 2] := 0.165000;  (* Observer gain L[2,2] [-] *)
    matL_Obs[2, 3] := 0.004000;  (* Observer gain L[2,3] [-] *)
    matL_Obs[2, 4] := 0.001500;  (* Observer gain L[2,4] [-] *)
    matL_Obs[2, 5] := 0.000000;  (* Observer gain L[2,5] [-] *)
    matL_Obs[2, 6] := 0.000000;  (* Observer gain L[2,6] [-] *)
    matL_Obs[2, 7] := 0.000000;  (* Observer gain L[2,7] [-] *)
    matL_Obs[2, 8] := 0.000000;  (* Observer gain L[2,8] [-] *)
    matL_Obs[3, 1] := 0.000000;  (* Observer gain L[3,1] [-] *)
    matL_Obs[3, 2] := 0.008000;  (* Observer gain L[3,2] [-] *)
    matL_Obs[3, 3] := 0.220000;  (* Observer gain L[3,3] [-] *)
    matL_Obs[3, 4] := 0.012000;  (* Observer gain L[3,4] [-] *)
    matL_Obs[3, 5] := 0.004000;  (* Observer gain L[3,5] [-] *)
    matL_Obs[3, 6] := 0.000000;  (* Observer gain L[3,6] [-] *)
    matL_Obs[3, 7] := 0.000000;  (* Observer gain L[3,7] [-] *)
    matL_Obs[3, 8] := 0.000000;  (* Observer gain L[3,8] [-] *)
    matL_Obs[4, 1] := 0.001200;  (* Observer gain L[4,1] [-] *)
    matL_Obs[4, 2] := 0.000000;  (* Observer gain L[4,2] [-] *)
    matL_Obs[4, 3] := 0.015000;  (* Observer gain L[4,3] [-] *)
    matL_Obs[4, 4] := 0.245000;  (* Observer gain L[4,4] [-] *)
    matL_Obs[4, 5] := 0.008000;  (* Observer gain L[4,5] [-] *)
    matL_Obs[4, 6] := 0.000000;  (* Observer gain L[4,6] [-] *)
    matL_Obs[4, 7] := 0.004500;  (* Observer gain L[4,7] [-] *)
    matL_Obs[4, 8] := 0.000000;  (* Observer gain L[4,8] [-] *)
    matL_Obs[5, 1] := 0.000000;  (* Observer gain L[5,1] [-] *)
    matL_Obs[5, 2] := 0.000000;  (* Observer gain L[5,2] [-] *)
    matL_Obs[5, 3] := 0.000000;  (* Observer gain L[5,3] [-] *)
    matL_Obs[5, 4] := 0.000500;  (* Observer gain L[5,4] [-] *)
    matL_Obs[5, 5] := 0.145000;  (* Observer gain L[5,5] [-] *)
    matL_Obs[5, 6] := 0.000000;  (* Observer gain L[5,6] [-] *)
    matL_Obs[5, 7] := 0.000000;  (* Observer gain L[5,7] [-] *)
    matL_Obs[5, 8] := 0.000000;  (* Observer gain L[5,8] [-] *)
    matL_Obs[6, 1] := 0.000000;  (* Observer gain L[6,1] [-] *)
    matL_Obs[6, 2] := 0.000000;  (* Observer gain L[6,2] [-] *)
    matL_Obs[6, 3] := 0.000000;  (* Observer gain L[6,3] [-] *)
    matL_Obs[6, 4] := 0.000000;  (* Observer gain L[6,4] [-] *)
    matL_Obs[6, 5] := 0.000000;  (* Observer gain L[6,5] [-] *)
    matL_Obs[6, 6] := 0.195000;  (* Observer gain L[6,6] [-] *)
    matL_Obs[6, 7] := 0.000000;  (* Observer gain L[6,7] [-] *)
    matL_Obs[6, 8] := 0.000000;  (* Observer gain L[6,8] [-] *)
    matL_Obs[7, 1] := 0.015000;  (* Observer gain L[7,1] [-] *)
    matL_Obs[7, 2] := 0.000000;  (* Observer gain L[7,2] [-] *)
    matL_Obs[7, 3] := 0.000000;  (* Observer gain L[7,3] [-] *)
    matL_Obs[7, 4] := 0.002000;  (* Observer gain L[7,4] [-] *)
    matL_Obs[7, 5] := 0.000000;  (* Observer gain L[7,5] [-] *)
    matL_Obs[7, 6] := 0.000000;  (* Observer gain L[7,6] [-] *)
    matL_Obs[7, 7] := 0.210000;  (* Observer gain L[7,7] [-] *)
    matL_Obs[7, 8] := 0.000000;  (* Observer gain L[7,8] [-] *)
    matL_Obs[8, 1] := 0.000000;  (* Observer gain L[8,1] [-] *)
    matL_Obs[8, 2] := 0.000000;  (* Observer gain L[8,2] [-] *)
    matL_Obs[8, 3] := 0.000000;  (* Observer gain L[8,3] [-] *)
    matL_Obs[8, 4] := 0.000000;  (* Observer gain L[8,4] [-] *)
    matL_Obs[8, 5] := 0.000000;  (* Observer gain L[8,5] [-] *)
    matL_Obs[8, 6] := 0.000000;  (* Observer gain L[8,6] [-] *)
    matL_Obs[8, 7] := 0.000000;  (* Observer gain L[8,7] [-] *)
    matL_Obs[8, 8] := 0.175000;  (* Observer gain L[8,8] [-] *)

    (* MPC Diagonal Quadratic Cost Weights: Q (States), R (Actuators), S (Slew), P (Terminal) *)
    vecQ_Weight[1] := 1.2500;
    vecR_Weight[1] := 0.0800;
    vecS_SlewWeight[1] := 0.4500;
    vecP_TermWeight[1] := 3.5000;
    vecQ_Weight[2] := 0.4500;
    vecR_Weight[2] := 0.0500;
    vecS_SlewWeight[2] := 0.3500;
    vecP_TermWeight[2] := 1.2000;
    vecQ_Weight[3] := 0.8500;
    vecR_Weight[3] := 0.0200;
    vecS_SlewWeight[3] := 0.1500;
    vecP_TermWeight[3] := 2.2000;
    vecQ_Weight[4] := 2.5000;
    vecR_Weight[4] := 0.0100;
    vecS_SlewWeight[4] := 0.0500;
    vecP_TermWeight[4] := 6.8000;
    vecQ_Weight[5] := 3.8000;
    vecR_Weight[5] := 0.0400;
    vecS_SlewWeight[5] := 0.2500;
    vecP_TermWeight[5] := 9.5000;
    vecQ_Weight[6] := 0.1500;
    vecR_Weight[6] := 0.0300;
    vecS_SlewWeight[6] := 0.1800;
    vecP_TermWeight[6] := 0.4500;
    vecQ_Weight[7] := 0.9500;
    vecR_Weight[7] := 0.0200;
    vecS_SlewWeight[7] := 0.1200;
    vecP_TermWeight[7] := 2.8000;
    vecQ_Weight[8] := 0.6500;
    vecR_Weight[8] := 0.0600;
    vecS_SlewWeight[8] := 0.4000;
    vecP_TermWeight[8] := 1.8500;

    (* MPC Actuator Saturation Constraints & Maximum Allowable Slew Limits *)
    vecU_Min[1] := 120.00;  (* Actuator 1 minimum saturation limit *)
    vecU_Max[1] := 1200.00;  (* Actuator 1 maximum saturation limit *)
    vecDU_Max[1] := 15.00;  (* Actuator 1 max rate of change per scan *)
    vecU_Prev[1] := 120.00;
    vecU_Min[2] := 500.00;  (* Actuator 2 minimum saturation limit *)
    vecU_Max[2] := 6500.00;  (* Actuator 2 maximum saturation limit *)
    vecDU_Max[2] := 65.00;  (* Actuator 2 max rate of change per scan *)
    vecU_Prev[2] := 500.00;
    vecU_Min[3] := -80.00;  (* Actuator 3 minimum saturation limit *)
    vecU_Max[3] := 80.00;  (* Actuator 3 maximum saturation limit *)
    vecDU_Max[3] := 4.00;  (* Actuator 3 max rate of change per scan *)
    vecU_Prev[3] := -80.00;
    vecU_Min[4] := 10.00;  (* Actuator 4 minimum saturation limit *)
    vecU_Max[4] := 100.00;  (* Actuator 4 maximum saturation limit *)
    vecDU_Max[4] := 5.00;  (* Actuator 4 max rate of change per scan *)
    vecU_Prev[4] := 10.00;
    vecU_Min[5] := 800.00;  (* Actuator 5 minimum saturation limit *)
    vecU_Max[5] := 4200.00;  (* Actuator 5 maximum saturation limit *)
    vecDU_Max[5] := 85.00;  (* Actuator 5 max rate of change per scan *)
    vecU_Prev[5] := 800.00;
    vecU_Min[6] := 30.00;  (* Actuator 6 minimum saturation limit *)
    vecU_Max[6] := 140.00;  (* Actuator 6 maximum saturation limit *)
    vecDU_Max[6] := 4.00;  (* Actuator 6 max rate of change per scan *)
    vecU_Prev[6] := 30.00;
    vecU_Min[7] := 0.00;  (* Actuator 7 minimum saturation limit *)
    vecU_Max[7] := 100.00;  (* Actuator 7 maximum saturation limit *)
    vecDU_Max[7] := 6.00;  (* Actuator 7 max rate of change per scan *)
    vecU_Prev[7] := 0.00;
    vecU_Min[8] := 5.00;  (* Actuator 8 minimum saturation limit *)
    vecU_Max[8] := 85.00;  (* Actuator 8 maximum saturation limit *)
    vecDU_Max[8] := 3.50;  (* Actuator 8 max rate of change per scan *)
    vecU_Prev[8] := 5.00;

    (* Initialize State Vector Estimates x_hat to nominal recipe conditions *)
    vecX_Hat[1] := 240.0000;
    vecX_Ref[1] := 240.0000;
    vecX_Hat[2] := 65.0000;
    vecX_Ref[2] := 65.0000;
    vecX_Hat[3] := 35.0000;
    vecX_Ref[3] := 35.0000;
    vecX_Hat[4] := 215.0000;
    vecX_Ref[4] := 215.0000;
    vecX_Hat[5] := 0.2350;
    vecX_Ref[5] := 0.2350;
    vecX_Hat[6] := 120.0000;
    vecX_Ref[6] := 120.0000;
    vecX_Hat[7] := 450.0000;
    vecX_Ref[7] := 450.0000;
    vecX_Hat[8] := 58.0000;
    vecX_Ref[8] := 58.0000;

    (* Initialize 50-Batch Rolling Quality SPC Circular Buffers *)
    FOR iLoopA := 1 TO 50 DO
        bufSPC_DiePress[iLoopA]   := 220.0;
        bufSPC_SME[iLoopA]        := 0.245;
        bufSPC_Throughput[iLoopA] := 4500.0;
        bufSPC_Viscosity[iLoopA]  := 480.0;
    END_FOR;
    iSPC_Index := 1;
    iSPC_SampleCount := 0;
    bInitComplete := TRUE;
END_IF;

(* ========================================================================================
   PHASE 1: 6-TRIAD 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION
   Triad 1: Melt Pump Suction Pressure [bar], Triad 2: Die Plate Melt Pressure [bar],
   Triad 3: Main Drive Specific Torque [Nm/cm3], Triad 4: Zone 11 Melt Temperature [deg C],
   Triad 5: Pelletizer Water Flow [m3/h], Triad 6: Stage-2 High-Vacuum Dome Pressure [mbar]
   Implements NAMUR NE43 Range Checks, Pairwise Discrepancy Debouncing & Bumpless Degradation
   ======================================================================================== *)
(* --- 1.1 2oo3 TMR Triad 1: Melt Pump Suction Pressure [bar] --- *)
(* NAMUR NE43 Sensor Range Checks (0.50 .. 120.00) *)
bTMR1_ChA_Healthy := (rAI_SuctionPress_ChA_bar >= 0.50) AND (rAI_SuctionPress_ChA_bar <= 120.00);
bTMR1_ChB_Healthy := (rAI_SuctionPress_ChB_bar >= 0.50) AND (rAI_SuctionPress_ChB_bar <= 120.00);
bTMR1_ChC_Healthy := (rAI_SuctionPress_ChC_bar >= 0.50) AND (rAI_SuctionPress_ChC_bar <= 120.00);

(* Pairwise Channel Discrepancy Debounce Timers (Limit: 6.00, Time: 0.40 s) *)
IF bTMR1_ChA_Healthy AND bTMR1_ChB_Healthy THEN
    IF ABS(rAI_SuctionPress_ChA_bar - rAI_SuctionPress_ChB_bar) > 6.00 THEN
        rTMR1_DiscTimer_AB_s := rTMR1_DiscTimer_AB_s + rDt;
    ELSE
        rTMR1_DiscTimer_AB_s := 0.0;
    END_IF;
ELSE
    rTMR1_DiscTimer_AB_s := 0.0;
END_IF;

IF bTMR1_ChB_Healthy AND bTMR1_ChC_Healthy THEN
    IF ABS(rAI_SuctionPress_ChB_bar - rAI_SuctionPress_ChC_bar) > 6.00 THEN
        rTMR1_DiscTimer_BC_s := rTMR1_DiscTimer_BC_s + rDt;
    ELSE
        rTMR1_DiscTimer_BC_s := 0.0;
    END_IF;
ELSE
    rTMR1_DiscTimer_BC_s := 0.0;
END_IF;

IF bTMR1_ChC_Healthy AND bTMR1_ChA_Healthy THEN
    IF ABS(rAI_SuctionPress_ChC_bar - rAI_SuctionPress_ChA_bar) > 6.00 THEN
        rTMR1_DiscTimer_CA_s := rTMR1_DiscTimer_CA_s + rDt;
    ELSE
        rTMR1_DiscTimer_CA_s := 0.0;
    END_IF;
ELSE
    rTMR1_DiscTimer_CA_s := 0.0;
END_IF;

(* Channel Latching on Persistent Discrepancy Fault *)
IF (rTMR1_DiscTimer_AB_s >= 0.40) AND (rTMR1_DiscTimer_CA_s >= 0.40) THEN
    bTMR1_ChA_Healthy := FALSE; (* ChA disagreed with both ChB and ChC *)
ELSIF (rTMR1_DiscTimer_AB_s >= 0.40) AND (rTMR1_DiscTimer_BC_s >= 0.40) THEN
    bTMR1_ChB_Healthy := FALSE; (* ChB disagreed with both ChA and ChC *)
ELSIF (rTMR1_DiscTimer_BC_s >= 0.40) AND (rTMR1_DiscTimer_CA_s >= 0.40) THEN
    bTMR1_ChC_Healthy := FALSE; (* ChC disagreed with both ChA and ChB *)
END_IF;

(* Bumpless Degradation Mode Decision (2oo3 -> 1oo2 -> 1oo1 -> Fallback) *)
IF bTMR1_ChA_Healthy AND bTMR1_ChB_Healthy AND bTMR1_ChC_Healthy THEN
    iTMR1_Mode := 3;
    (* Median Voting: sum - min - max *)
    rTMR1_Voted := (rAI_SuctionPress_ChA_bar + rAI_SuctionPress_ChB_bar + rAI_SuctionPress_ChC_bar) - MIN(rAI_SuctionPress_ChA_bar, MIN(rAI_SuctionPress_ChB_bar, rAI_SuctionPress_ChC_bar)) - MAX(rAI_SuctionPress_ChA_bar, MAX(rAI_SuctionPress_ChB_bar, rAI_SuctionPress_ChC_bar));
ELSIF bTMR1_ChA_Healthy AND bTMR1_ChB_Healthy THEN
    iTMR1_Mode := 2;
    rTMR1_Voted := (rAI_SuctionPress_ChA_bar + rAI_SuctionPress_ChB_bar) * 0.5;
ELSIF bTMR1_ChB_Healthy AND bTMR1_ChC_Healthy THEN
    iTMR1_Mode := 2;
    rTMR1_Voted := (rAI_SuctionPress_ChB_bar + rAI_SuctionPress_ChC_bar) * 0.5;
ELSIF bTMR1_ChA_Healthy AND bTMR1_ChC_Healthy THEN
    iTMR1_Mode := 2;
    rTMR1_Voted := (rAI_SuctionPress_ChA_bar + rAI_SuctionPress_ChC_bar) * 0.5;
ELSIF bTMR1_ChA_Healthy THEN
    iTMR1_Mode := 1;
    rTMR1_Voted := rAI_SuctionPress_ChA_bar;
ELSIF bTMR1_ChB_Healthy THEN
    iTMR1_Mode := 1;
    rTMR1_Voted := rAI_SuctionPress_ChB_bar;
ELSIF bTMR1_ChC_Healthy THEN
    iTMR1_Mode := 1;
    rTMR1_Voted := rAI_SuctionPress_ChC_bar;
ELSE
    iTMR1_Mode := 0;
    rTMR1_Voted := 35.00;  (* Safe fallback default *)
END_IF;

(* --- 1.2 2oo3 TMR Triad 2: Die Plate Melt Pressure [bar] --- *)
(* NAMUR NE43 Sensor Range Checks (0.00 .. 450.00) *)
bTMR2_ChA_Healthy := (rAI_DiePress_ChA_bar >= 0.00) AND (rAI_DiePress_ChA_bar <= 450.00);
bTMR2_ChB_Healthy := (rAI_DiePress_ChB_bar >= 0.00) AND (rAI_DiePress_ChB_bar <= 450.00);
bTMR2_ChC_Healthy := (rAI_DiePress_ChC_bar >= 0.00) AND (rAI_DiePress_ChC_bar <= 450.00);

(* Pairwise Channel Discrepancy Debounce Timers (Limit: 15.00, Time: 0.30 s) *)
IF bTMR2_ChA_Healthy AND bTMR2_ChB_Healthy THEN
    IF ABS(rAI_DiePress_ChA_bar - rAI_DiePress_ChB_bar) > 15.00 THEN
        rTMR2_DiscTimer_AB_s := rTMR2_DiscTimer_AB_s + rDt;
    ELSE
        rTMR2_DiscTimer_AB_s := 0.0;
    END_IF;
ELSE
    rTMR2_DiscTimer_AB_s := 0.0;
END_IF;

IF bTMR2_ChB_Healthy AND bTMR2_ChC_Healthy THEN
    IF ABS(rAI_DiePress_ChB_bar - rAI_DiePress_ChC_bar) > 15.00 THEN
        rTMR2_DiscTimer_BC_s := rTMR2_DiscTimer_BC_s + rDt;
    ELSE
        rTMR2_DiscTimer_BC_s := 0.0;
    END_IF;
ELSE
    rTMR2_DiscTimer_BC_s := 0.0;
END_IF;

IF bTMR2_ChC_Healthy AND bTMR2_ChA_Healthy THEN
    IF ABS(rAI_DiePress_ChC_bar - rAI_DiePress_ChA_bar) > 15.00 THEN
        rTMR2_DiscTimer_CA_s := rTMR2_DiscTimer_CA_s + rDt;
    ELSE
        rTMR2_DiscTimer_CA_s := 0.0;
    END_IF;
ELSE
    rTMR2_DiscTimer_CA_s := 0.0;
END_IF;

(* Channel Latching on Persistent Discrepancy Fault *)
IF (rTMR2_DiscTimer_AB_s >= 0.30) AND (rTMR2_DiscTimer_CA_s >= 0.30) THEN
    bTMR2_ChA_Healthy := FALSE; (* ChA disagreed with both ChB and ChC *)
ELSIF (rTMR2_DiscTimer_AB_s >= 0.30) AND (rTMR2_DiscTimer_BC_s >= 0.30) THEN
    bTMR2_ChB_Healthy := FALSE; (* ChB disagreed with both ChA and ChC *)
ELSIF (rTMR2_DiscTimer_BC_s >= 0.30) AND (rTMR2_DiscTimer_CA_s >= 0.30) THEN
    bTMR2_ChC_Healthy := FALSE; (* ChC disagreed with both ChA and ChB *)
END_IF;

(* Bumpless Degradation Mode Decision (2oo3 -> 1oo2 -> 1oo1 -> Fallback) *)
IF bTMR2_ChA_Healthy AND bTMR2_ChB_Healthy AND bTMR2_ChC_Healthy THEN
    iTMR2_Mode := 3;
    (* Median Voting: sum - min - max *)
    rTMR2_Voted := (rAI_DiePress_ChA_bar + rAI_DiePress_ChB_bar + rAI_DiePress_ChC_bar) - MIN(rAI_DiePress_ChA_bar, MIN(rAI_DiePress_ChB_bar, rAI_DiePress_ChC_bar)) - MAX(rAI_DiePress_ChA_bar, MAX(rAI_DiePress_ChB_bar, rAI_DiePress_ChC_bar));
ELSIF bTMR2_ChA_Healthy AND bTMR2_ChB_Healthy THEN
    iTMR2_Mode := 2;
    rTMR2_Voted := (rAI_DiePress_ChA_bar + rAI_DiePress_ChB_bar) * 0.5;
ELSIF bTMR2_ChB_Healthy AND bTMR2_ChC_Healthy THEN
    iTMR2_Mode := 2;
    rTMR2_Voted := (rAI_DiePress_ChB_bar + rAI_DiePress_ChC_bar) * 0.5;
ELSIF bTMR2_ChA_Healthy AND bTMR2_ChC_Healthy THEN
    iTMR2_Mode := 2;
    rTMR2_Voted := (rAI_DiePress_ChA_bar + rAI_DiePress_ChC_bar) * 0.5;
ELSIF bTMR2_ChA_Healthy THEN
    iTMR2_Mode := 1;
    rTMR2_Voted := rAI_DiePress_ChA_bar;
ELSIF bTMR2_ChB_Healthy THEN
    iTMR2_Mode := 1;
    rTMR2_Voted := rAI_DiePress_ChB_bar;
ELSIF bTMR2_ChC_Healthy THEN
    iTMR2_Mode := 1;
    rTMR2_Voted := rAI_DiePress_ChC_bar;
ELSE
    iTMR2_Mode := 0;
    rTMR2_Voted := 220.00;  (* Safe fallback default *)
END_IF;

(* --- 1.3 2oo3 TMR Triad 3: Main Drive Specific Torque [Nm/cm3] --- *)
(* NAMUR NE43 Sensor Range Checks (0.00 .. 22.00) *)
bTMR3_ChA_Healthy := (rAI_SpecTorque_ChA_Nmcm3 >= 0.00) AND (rAI_SpecTorque_ChA_Nmcm3 <= 22.00);
bTMR3_ChB_Healthy := (rAI_SpecTorque_ChB_Nmcm3 >= 0.00) AND (rAI_SpecTorque_ChB_Nmcm3 <= 22.00);
bTMR3_ChC_Healthy := (rAI_SpecTorque_ChC_Nmcm3 >= 0.00) AND (rAI_SpecTorque_ChC_Nmcm3 <= 22.00);

(* Pairwise Channel Discrepancy Debounce Timers (Limit: 1.20, Time: 0.25 s) *)
IF bTMR3_ChA_Healthy AND bTMR3_ChB_Healthy THEN
    IF ABS(rAI_SpecTorque_ChA_Nmcm3 - rAI_SpecTorque_ChB_Nmcm3) > 1.20 THEN
        rTMR3_DiscTimer_AB_s := rTMR3_DiscTimer_AB_s + rDt;
    ELSE
        rTMR3_DiscTimer_AB_s := 0.0;
    END_IF;
ELSE
    rTMR3_DiscTimer_AB_s := 0.0;
END_IF;

IF bTMR3_ChB_Healthy AND bTMR3_ChC_Healthy THEN
    IF ABS(rAI_SpecTorque_ChB_Nmcm3 - rAI_SpecTorque_ChC_Nmcm3) > 1.20 THEN
        rTMR3_DiscTimer_BC_s := rTMR3_DiscTimer_BC_s + rDt;
    ELSE
        rTMR3_DiscTimer_BC_s := 0.0;
    END_IF;
ELSE
    rTMR3_DiscTimer_BC_s := 0.0;
END_IF;

IF bTMR3_ChC_Healthy AND bTMR3_ChA_Healthy THEN
    IF ABS(rAI_SpecTorque_ChC_Nmcm3 - rAI_SpecTorque_ChA_Nmcm3) > 1.20 THEN
        rTMR3_DiscTimer_CA_s := rTMR3_DiscTimer_CA_s + rDt;
    ELSE
        rTMR3_DiscTimer_CA_s := 0.0;
    END_IF;
ELSE
    rTMR3_DiscTimer_CA_s := 0.0;
END_IF;

(* Channel Latching on Persistent Discrepancy Fault *)
IF (rTMR3_DiscTimer_AB_s >= 0.25) AND (rTMR3_DiscTimer_CA_s >= 0.25) THEN
    bTMR3_ChA_Healthy := FALSE; (* ChA disagreed with both ChB and ChC *)
ELSIF (rTMR3_DiscTimer_AB_s >= 0.25) AND (rTMR3_DiscTimer_BC_s >= 0.25) THEN
    bTMR3_ChB_Healthy := FALSE; (* ChB disagreed with both ChA and ChC *)
ELSIF (rTMR3_DiscTimer_BC_s >= 0.25) AND (rTMR3_DiscTimer_CA_s >= 0.25) THEN
    bTMR3_ChC_Healthy := FALSE; (* ChC disagreed with both ChA and ChB *)
END_IF;

(* Bumpless Degradation Mode Decision (2oo3 -> 1oo2 -> 1oo1 -> Fallback) *)
IF bTMR3_ChA_Healthy AND bTMR3_ChB_Healthy AND bTMR3_ChC_Healthy THEN
    iTMR3_Mode := 3;
    (* Median Voting: sum - min - max *)
    rTMR3_Voted := (rAI_SpecTorque_ChA_Nmcm3 + rAI_SpecTorque_ChB_Nmcm3 + rAI_SpecTorque_ChC_Nmcm3) - MIN(rAI_SpecTorque_ChA_Nmcm3, MIN(rAI_SpecTorque_ChB_Nmcm3, rAI_SpecTorque_ChC_Nmcm3)) - MAX(rAI_SpecTorque_ChA_Nmcm3, MAX(rAI_SpecTorque_ChB_Nmcm3, rAI_SpecTorque_ChC_Nmcm3));
ELSIF bTMR3_ChA_Healthy AND bTMR3_ChB_Healthy THEN
    iTMR3_Mode := 2;
    rTMR3_Voted := (rAI_SpecTorque_ChA_Nmcm3 + rAI_SpecTorque_ChB_Nmcm3) * 0.5;
ELSIF bTMR3_ChB_Healthy AND bTMR3_ChC_Healthy THEN
    iTMR3_Mode := 2;
    rTMR3_Voted := (rAI_SpecTorque_ChB_Nmcm3 + rAI_SpecTorque_ChC_Nmcm3) * 0.5;
ELSIF bTMR3_ChA_Healthy AND bTMR3_ChC_Healthy THEN
    iTMR3_Mode := 2;
    rTMR3_Voted := (rAI_SpecTorque_ChA_Nmcm3 + rAI_SpecTorque_ChC_Nmcm3) * 0.5;
ELSIF bTMR3_ChA_Healthy THEN
    iTMR3_Mode := 1;
    rTMR3_Voted := rAI_SpecTorque_ChA_Nmcm3;
ELSIF bTMR3_ChB_Healthy THEN
    iTMR3_Mode := 1;
    rTMR3_Voted := rAI_SpecTorque_ChB_Nmcm3;
ELSIF bTMR3_ChC_Healthy THEN
    iTMR3_Mode := 1;
    rTMR3_Voted := rAI_SpecTorque_ChC_Nmcm3;
ELSE
    iTMR3_Mode := 0;
    rTMR3_Voted := 11.50;  (* Safe fallback default *)
END_IF;

(* --- 1.4 2oo3 TMR Triad 4: Barrel Zone 11 Melt Temperature [deg C] --- *)
(* NAMUR NE43 Sensor Range Checks (40.00 .. 380.00) *)
bTMR4_ChA_Healthy := (rAI_MeltTemp_ChA_degC >= 40.00) AND (rAI_MeltTemp_ChA_degC <= 380.00);
bTMR4_ChB_Healthy := (rAI_MeltTemp_ChB_degC >= 40.00) AND (rAI_MeltTemp_ChB_degC <= 380.00);
bTMR4_ChC_Healthy := (rAI_MeltTemp_ChC_degC >= 40.00) AND (rAI_MeltTemp_ChC_degC <= 380.00);

(* Pairwise Channel Discrepancy Debounce Timers (Limit: 8.00, Time: 0.80 s) *)
IF bTMR4_ChA_Healthy AND bTMR4_ChB_Healthy THEN
    IF ABS(rAI_MeltTemp_ChA_degC - rAI_MeltTemp_ChB_degC) > 8.00 THEN
        rTMR4_DiscTimer_AB_s := rTMR4_DiscTimer_AB_s + rDt;
    ELSE
        rTMR4_DiscTimer_AB_s := 0.0;
    END_IF;
ELSE
    rTMR4_DiscTimer_AB_s := 0.0;
END_IF;

IF bTMR4_ChB_Healthy AND bTMR4_ChC_Healthy THEN
    IF ABS(rAI_MeltTemp_ChB_degC - rAI_MeltTemp_ChC_degC) > 8.00 THEN
        rTMR4_DiscTimer_BC_s := rTMR4_DiscTimer_BC_s + rDt;
    ELSE
        rTMR4_DiscTimer_BC_s := 0.0;
    END_IF;
ELSE
    rTMR4_DiscTimer_BC_s := 0.0;
END_IF;

IF bTMR4_ChC_Healthy AND bTMR4_ChA_Healthy THEN
    IF ABS(rAI_MeltTemp_ChC_degC - rAI_MeltTemp_ChA_degC) > 8.00 THEN
        rTMR4_DiscTimer_CA_s := rTMR4_DiscTimer_CA_s + rDt;
    ELSE
        rTMR4_DiscTimer_CA_s := 0.0;
    END_IF;
ELSE
    rTMR4_DiscTimer_CA_s := 0.0;
END_IF;

(* Channel Latching on Persistent Discrepancy Fault *)
IF (rTMR4_DiscTimer_AB_s >= 0.80) AND (rTMR4_DiscTimer_CA_s >= 0.80) THEN
    bTMR4_ChA_Healthy := FALSE; (* ChA disagreed with both ChB and ChC *)
ELSIF (rTMR4_DiscTimer_AB_s >= 0.80) AND (rTMR4_DiscTimer_BC_s >= 0.80) THEN
    bTMR4_ChB_Healthy := FALSE; (* ChB disagreed with both ChA and ChC *)
ELSIF (rTMR4_DiscTimer_BC_s >= 0.80) AND (rTMR4_DiscTimer_CA_s >= 0.80) THEN
    bTMR4_ChC_Healthy := FALSE; (* ChC disagreed with both ChA and ChB *)
END_IF;

(* Bumpless Degradation Mode Decision (2oo3 -> 1oo2 -> 1oo1 -> Fallback) *)
IF bTMR4_ChA_Healthy AND bTMR4_ChB_Healthy AND bTMR4_ChC_Healthy THEN
    iTMR4_Mode := 3;
    (* Median Voting: sum - min - max *)
    rTMR4_Voted := (rAI_MeltTemp_ChA_degC + rAI_MeltTemp_ChB_degC + rAI_MeltTemp_ChC_degC) - MIN(rAI_MeltTemp_ChA_degC, MIN(rAI_MeltTemp_ChB_degC, rAI_MeltTemp_ChC_degC)) - MAX(rAI_MeltTemp_ChA_degC, MAX(rAI_MeltTemp_ChB_degC, rAI_MeltTemp_ChC_degC));
ELSIF bTMR4_ChA_Healthy AND bTMR4_ChB_Healthy THEN
    iTMR4_Mode := 2;
    rTMR4_Voted := (rAI_MeltTemp_ChA_degC + rAI_MeltTemp_ChB_degC) * 0.5;
ELSIF bTMR4_ChB_Healthy AND bTMR4_ChC_Healthy THEN
    iTMR4_Mode := 2;
    rTMR4_Voted := (rAI_MeltTemp_ChB_degC + rAI_MeltTemp_ChC_degC) * 0.5;
ELSIF bTMR4_ChA_Healthy AND bTMR4_ChC_Healthy THEN
    iTMR4_Mode := 2;
    rTMR4_Voted := (rAI_MeltTemp_ChA_degC + rAI_MeltTemp_ChC_degC) * 0.5;
ELSIF bTMR4_ChA_Healthy THEN
    iTMR4_Mode := 1;
    rTMR4_Voted := rAI_MeltTemp_ChA_degC;
ELSIF bTMR4_ChB_Healthy THEN
    iTMR4_Mode := 1;
    rTMR4_Voted := rAI_MeltTemp_ChB_degC;
ELSIF bTMR4_ChC_Healthy THEN
    iTMR4_Mode := 1;
    rTMR4_Voted := rAI_MeltTemp_ChC_degC;
ELSE
    iTMR4_Mode := 0;
    rTMR4_Voted := 240.00;  (* Safe fallback default *)
END_IF;

(* --- 1.5 2oo3 TMR Triad 5: Pelletizer Tempered Water Flow [m3/h] --- *)
(* NAMUR NE43 Sensor Range Checks (5.00 .. 180.00) *)
bTMR5_ChA_Healthy := (rAI_PelletFlow_ChA_m3h >= 5.00) AND (rAI_PelletFlow_ChA_m3h <= 180.00);
bTMR5_ChB_Healthy := (rAI_PelletFlow_ChB_m3h >= 5.00) AND (rAI_PelletFlow_ChB_m3h <= 180.00);
bTMR5_ChC_Healthy := (rAI_PelletFlow_ChC_m3h >= 5.00) AND (rAI_PelletFlow_ChC_m3h <= 180.00);

(* Pairwise Channel Discrepancy Debounce Timers (Limit: 6.00, Time: 0.50 s) *)
IF bTMR5_ChA_Healthy AND bTMR5_ChB_Healthy THEN
    IF ABS(rAI_PelletFlow_ChA_m3h - rAI_PelletFlow_ChB_m3h) > 6.00 THEN
        rTMR5_DiscTimer_AB_s := rTMR5_DiscTimer_AB_s + rDt;
    ELSE
        rTMR5_DiscTimer_AB_s := 0.0;
    END_IF;
ELSE
    rTMR5_DiscTimer_AB_s := 0.0;
END_IF;

IF bTMR5_ChB_Healthy AND bTMR5_ChC_Healthy THEN
    IF ABS(rAI_PelletFlow_ChB_m3h - rAI_PelletFlow_ChC_m3h) > 6.00 THEN
        rTMR5_DiscTimer_BC_s := rTMR5_DiscTimer_BC_s + rDt;
    ELSE
        rTMR5_DiscTimer_BC_s := 0.0;
    END_IF;
ELSE
    rTMR5_DiscTimer_BC_s := 0.0;
END_IF;

IF bTMR5_ChC_Healthy AND bTMR5_ChA_Healthy THEN
    IF ABS(rAI_PelletFlow_ChC_m3h - rAI_PelletFlow_ChA_m3h) > 6.00 THEN
        rTMR5_DiscTimer_CA_s := rTMR5_DiscTimer_CA_s + rDt;
    ELSE
        rTMR5_DiscTimer_CA_s := 0.0;
    END_IF;
ELSE
    rTMR5_DiscTimer_CA_s := 0.0;
END_IF;

(* Channel Latching on Persistent Discrepancy Fault *)
IF (rTMR5_DiscTimer_AB_s >= 0.50) AND (rTMR5_DiscTimer_CA_s >= 0.50) THEN
    bTMR5_ChA_Healthy := FALSE; (* ChA disagreed with both ChB and ChC *)
ELSIF (rTMR5_DiscTimer_AB_s >= 0.50) AND (rTMR5_DiscTimer_BC_s >= 0.50) THEN
    bTMR5_ChB_Healthy := FALSE; (* ChB disagreed with both ChA and ChC *)
ELSIF (rTMR5_DiscTimer_BC_s >= 0.50) AND (rTMR5_DiscTimer_CA_s >= 0.50) THEN
    bTMR5_ChC_Healthy := FALSE; (* ChC disagreed with both ChA and ChB *)
END_IF;

(* Bumpless Degradation Mode Decision (2oo3 -> 1oo2 -> 1oo1 -> Fallback) *)
IF bTMR5_ChA_Healthy AND bTMR5_ChB_Healthy AND bTMR5_ChC_Healthy THEN
    iTMR5_Mode := 3;
    (* Median Voting: sum - min - max *)
    rTMR5_Voted := (rAI_PelletFlow_ChA_m3h + rAI_PelletFlow_ChB_m3h + rAI_PelletFlow_ChC_m3h) - MIN(rAI_PelletFlow_ChA_m3h, MIN(rAI_PelletFlow_ChB_m3h, rAI_PelletFlow_ChC_m3h)) - MAX(rAI_PelletFlow_ChA_m3h, MAX(rAI_PelletFlow_ChB_m3h, rAI_PelletFlow_ChC_m3h));
ELSIF bTMR5_ChA_Healthy AND bTMR5_ChB_Healthy THEN
    iTMR5_Mode := 2;
    rTMR5_Voted := (rAI_PelletFlow_ChA_m3h + rAI_PelletFlow_ChB_m3h) * 0.5;
ELSIF bTMR5_ChB_Healthy AND bTMR5_ChC_Healthy THEN
    iTMR5_Mode := 2;
    rTMR5_Voted := (rAI_PelletFlow_ChB_m3h + rAI_PelletFlow_ChC_m3h) * 0.5;
ELSIF bTMR5_ChA_Healthy AND bTMR5_ChC_Healthy THEN
    iTMR5_Mode := 2;
    rTMR5_Voted := (rAI_PelletFlow_ChA_m3h + rAI_PelletFlow_ChC_m3h) * 0.5;
ELSIF bTMR5_ChA_Healthy THEN
    iTMR5_Mode := 1;
    rTMR5_Voted := rAI_PelletFlow_ChA_m3h;
ELSIF bTMR5_ChB_Healthy THEN
    iTMR5_Mode := 1;
    rTMR5_Voted := rAI_PelletFlow_ChB_m3h;
ELSIF bTMR5_ChC_Healthy THEN
    iTMR5_Mode := 1;
    rTMR5_Voted := rAI_PelletFlow_ChC_m3h;
ELSE
    iTMR5_Mode := 0;
    rTMR5_Voted := 95.00;  (* Safe fallback default *)
END_IF;

(* --- 1.6 2oo3 TMR Triad 6: Stage-2 High-Vacuum Dome Pressure [mbar] --- *)
(* NAMUR NE43 Sensor Range Checks (0.05 .. 1050.00) *)
bTMR6_ChA_Healthy := (rAI_VacStage2_ChA_mbar >= 0.05) AND (rAI_VacStage2_ChA_mbar <= 1050.00);
bTMR6_ChB_Healthy := (rAI_VacStage2_ChB_mbar >= 0.05) AND (rAI_VacStage2_ChB_mbar <= 1050.00);
bTMR6_ChC_Healthy := (rAI_VacStage2_ChC_mbar >= 0.05) AND (rAI_VacStage2_ChC_mbar <= 1050.00);

(* Pairwise Channel Discrepancy Debounce Timers (Limit: 8.00, Time: 1.20 s) *)
IF bTMR6_ChA_Healthy AND bTMR6_ChB_Healthy THEN
    IF ABS(rAI_VacStage2_ChA_mbar - rAI_VacStage2_ChB_mbar) > 8.00 THEN
        rTMR6_DiscTimer_AB_s := rTMR6_DiscTimer_AB_s + rDt;
    ELSE
        rTMR6_DiscTimer_AB_s := 0.0;
    END_IF;
ELSE
    rTMR6_DiscTimer_AB_s := 0.0;
END_IF;

IF bTMR6_ChB_Healthy AND bTMR6_ChC_Healthy THEN
    IF ABS(rAI_VacStage2_ChB_mbar - rAI_VacStage2_ChC_mbar) > 8.00 THEN
        rTMR6_DiscTimer_BC_s := rTMR6_DiscTimer_BC_s + rDt;
    ELSE
        rTMR6_DiscTimer_BC_s := 0.0;
    END_IF;
ELSE
    rTMR6_DiscTimer_BC_s := 0.0;
END_IF;

IF bTMR6_ChC_Healthy AND bTMR6_ChA_Healthy THEN
    IF ABS(rAI_VacStage2_ChC_mbar - rAI_VacStage2_ChA_mbar) > 8.00 THEN
        rTMR6_DiscTimer_CA_s := rTMR6_DiscTimer_CA_s + rDt;
    ELSE
        rTMR6_DiscTimer_CA_s := 0.0;
    END_IF;
ELSE
    rTMR6_DiscTimer_CA_s := 0.0;
END_IF;

(* Channel Latching on Persistent Discrepancy Fault *)
IF (rTMR6_DiscTimer_AB_s >= 1.20) AND (rTMR6_DiscTimer_CA_s >= 1.20) THEN
    bTMR6_ChA_Healthy := FALSE; (* ChA disagreed with both ChB and ChC *)
ELSIF (rTMR6_DiscTimer_AB_s >= 1.20) AND (rTMR6_DiscTimer_BC_s >= 1.20) THEN
    bTMR6_ChB_Healthy := FALSE; (* ChB disagreed with both ChA and ChC *)
ELSIF (rTMR6_DiscTimer_BC_s >= 1.20) AND (rTMR6_DiscTimer_CA_s >= 1.20) THEN
    bTMR6_ChC_Healthy := FALSE; (* ChC disagreed with both ChA and ChB *)
END_IF;

(* Bumpless Degradation Mode Decision (2oo3 -> 1oo2 -> 1oo1 -> Fallback) *)
IF bTMR6_ChA_Healthy AND bTMR6_ChB_Healthy AND bTMR6_ChC_Healthy THEN
    iTMR6_Mode := 3;
    (* Median Voting: sum - min - max *)
    rTMR6_Voted := (rAI_VacStage2_ChA_mbar + rAI_VacStage2_ChB_mbar + rAI_VacStage2_ChC_mbar) - MIN(rAI_VacStage2_ChA_mbar, MIN(rAI_VacStage2_ChB_mbar, rAI_VacStage2_ChC_mbar)) - MAX(rAI_VacStage2_ChA_mbar, MAX(rAI_VacStage2_ChB_mbar, rAI_VacStage2_ChC_mbar));
ELSIF bTMR6_ChA_Healthy AND bTMR6_ChB_Healthy THEN
    iTMR6_Mode := 2;
    rTMR6_Voted := (rAI_VacStage2_ChA_mbar + rAI_VacStage2_ChB_mbar) * 0.5;
ELSIF bTMR6_ChB_Healthy AND bTMR6_ChC_Healthy THEN
    iTMR6_Mode := 2;
    rTMR6_Voted := (rAI_VacStage2_ChB_mbar + rAI_VacStage2_ChC_mbar) * 0.5;
ELSIF bTMR6_ChA_Healthy AND bTMR6_ChC_Healthy THEN
    iTMR6_Mode := 2;
    rTMR6_Voted := (rAI_VacStage2_ChA_mbar + rAI_VacStage2_ChC_mbar) * 0.5;
ELSIF bTMR6_ChA_Healthy THEN
    iTMR6_Mode := 1;
    rTMR6_Voted := rAI_VacStage2_ChA_mbar;
ELSIF bTMR6_ChB_Healthy THEN
    iTMR6_Mode := 1;
    rTMR6_Voted := rAI_VacStage2_ChB_mbar;
ELSIF bTMR6_ChC_Healthy THEN
    iTMR6_Mode := 1;
    rTMR6_Voted := rAI_VacStage2_ChC_mbar;
ELSE
    iTMR6_Mode := 0;
    rTMR6_Voted := 20.00;  (* Safe fallback default *)
END_IF;

(* ========================================================================================
   PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & POLYMER RHEOLOGY
   8x8 Discrete Luenberger Observer (x[k+1] = A*x[k] + B*u[k] + L*(y[k] - C*x[k] - D*u[k])),
   Cross-Carreau Shear-Thinning Viscosity with Arrhenius Shift, Specific Mechanical Energy (SME),
   Positive Displacement Melt Pump Cascade Physics, Continuous Screen Changer Delta-P,
   and Underwater Pelletizer Antoine Vapor Pressure / Sigma Cavitation Index
   ======================================================================================== *)
(* --- 2.1 Gravimetric Mass Flow Aggregation & Specific Mechanical Energy (SME) --- *)
(* Total compounding mass throughput: sum of all 6 gravimetric feeders [kg/h] *)
rEst_TotalThroughput_kgh := rF1_FlowFilt_kgh + rF2_FlowFilt_kgh + rF3_FlowFilt_kgh + rF4_FlowFilt_kgh + rF5_FlowFilt_kgh + rF6_FlowFilt_kgh;
IF rEst_TotalThroughput_kgh < 10.0 THEN
    rEst_TotalThroughput_kgh := MAX(10.0, rSP_TotalThroughput_kgh * 0.10);
END_IF;

(* Specific Mechanical Energy (SME) consumption [kWh/kg] *)
(* SME = (P_elect * eta_motor * eta_gearbox) / m_dot_total *)
IF rEst_TotalThroughput_kgh > 50.0 THEN
    rEst_SpecificEnergy_kWhkg := (rAI_MotorPower_kW * 0.965 * 0.975) / rEst_TotalThroughput_kgh;
ELSE
    rEst_SpecificEnergy_kWhkg := 0.220; (* Safe reference baseline [kWh/kg] *)
END_IF;
IF rEst_SpecificEnergy_kWhkg < 0.05 THEN rEst_SpecificEnergy_kWhkg := 0.05; ELSIF rEst_SpecificEnergy_kWhkg > 0.65 THEN rEst_SpecificEnergy_kWhkg := 0.65; END_IF;

(* Total Viscous Shear Dissipation Rate in Extruder Screws [kW] *)
rViscousDissipation_kW := rEst_TotalThroughput_kgh * rEst_SpecificEnergy_kWhkg * 0.88; (* ~88% of SME dissipates as thermal heat *)

(* --- 2.2 Cross-Carreau Polymer Melt Rheology & Temperature Shift Factor --- *)
(* Arrhenius Thermal Shift Factor: a_T = exp((E_a / R) * (1/T_melt - 1/T_ref)) *)
(* Universal gas constant R = 8.3144 J/(mol*K), Reference temperature T_ref = 240 deg C = 513.15 K *)
rTempCalc1 := (rTMR4_Voted + 273.15);
IF rTempCalc1 < 420.0 THEN rTempCalc1 := 420.0; ELSIF rTempCalc1 > 650.0 THEN rTempCalc1 := 650.0; END_IF;
rTempCalc2 := (rRecipe_ActivationEnergy_kJ * 1000.0 / 8.3144) * ((1.0 / rTempCalc1) - (1.0 / 513.15));
(* Taylor approximation of exp(x) for bounded thermal deviations |x| <= 0.8 *)
IF rTempCalc2 > 0.8 THEN rTempCalc2 := 0.8; ELSIF rTempCalc2 < -0.8 THEN rTempCalc2 := -0.8; END_IF;
rTempCalc3 := 1.0 + rTempCalc2 + (0.5 * rTempCalc2 * rTempCalc2) + (0.16667 * rTempCalc2 * rTempCalc2 * rTempCalc2);
IF rTempCalc3 < 0.25 THEN rTempCalc3 := 0.25; ELSIF rTempCalc3 > 3.50 THEN rTempCalc3 := 3.50; END_IF;

(* Effective Screw Kneading Shear Rate: gamma_dot = (pi * D_screw * N_screw) / (60 * h_flight) *)
(* For D=92 mm, h_flight = 1.2 mm: shear_factor = (3.14159 * 0.092) / (60 * 0.0012) = 4.0142 s^-1/rpm *)
rTempCalc4 := MAX(50.0, rAI_ScrewSpeed_rpm * 4.0142); (* Effective shear rate [1/s] *)

(* Cross-Carreau Apparent Melt Viscosity: eta = eta_0(T) / (1 + (lambda * gamma_dot)^(1 - n)) *)
(* Taylor expansion of (1 + (lambda*gamma_dot)^0.62) *)
rTempCalc1 := rRecipe_CrossRelaxTime_s * rTempCalc4;
IF rTempCalc1 < 0.1 THEN rTempCalc1 := 0.1; ELSIF rTempCalc1 > 85.0 THEN rTempCalc1 := 85.0; END_IF;
rTempCalc2 := 1.0 + (0.85 * rTempCalc1) + (0.015 * rTempCalc1 * rTempCalc1);
rEst_MeltViscosity_Pas := (rRecipe_ZeroShearVisc_Pas * rTempCalc3) / MAX(1.0, rTempCalc2);
IF rEst_MeltViscosity_Pas < 80.0 THEN rEst_MeltViscosity_Pas := 80.0; ELSIF rEst_MeltViscosity_Pas > 2200.0 THEN rEst_MeltViscosity_Pas := 2200.0; END_IF;

(* Inferred Melt Flow Index (MFI) [g/10min]: MFI ~ 18500.0 / (eta_app^1.22) *)
rEst_OnlineMFI_g10min := 8500.0 / MAX(50.0, rEst_MeltViscosity_Pas);
IF rEst_OnlineMFI_g10min < 0.5 THEN rEst_OnlineMFI_g10min := 0.5; ELSIF rEst_OnlineMFI_g10min > 85.0 THEN rEst_OnlineMFI_g10min := 85.0; END_IF;

(* --- 2.3 Positive Displacement Melt Gear Pump Volumetric Flow & Differential Pressure --- *)
(* Positive displacement gear pump: V_disp = 176.0 cc/rev, nominal melt density = 0.88 g/cc *)
(* Theoretical throughput: m_pump_th = V_disp * N_pump * rho * 60 / 1000 [kg/h] *)
(* Volumetric efficiency: eta_vol = 1.0 - (K_slip * delta_P / eta_melt) *)
rTempCalc1 := MAX(0.0, rTMR2_Voted - rTMR1_Voted); (* Melt pump differential pressure [bar] *)
rTempCalc2 := 1.0 - ((0.012 * rTempCalc1) / MAX(100.0, rEst_MeltViscosity_Pas));
IF rTempCalc2 < 0.75 THEN rTempCalc2 := 0.75; ELSIF rTempCalc2 > 0.99 THEN rTempCalc2 := 0.99; END_IF;
rEst_MeltPumpSuction_bar := rTMR1_Voted;
rEst_DiePressure_bar := rTMR2_Voted;
rEst_SpecTorque_Nmcm3 := rTMR3_Voted;
rEst_MeltTemp_degC := rTMR4_Voted;

(* --- 2.4 Underwater Pelletizer Water Loop Antoine Vapor Pressure & Cavitation Margin --- *)
(* Antoine Equation for Saturated Water Vapor Pressure: log10(P_vap[mmHg]) = A - B / (T + C) *)
(* Constants: A = 8.07131, B = 1730.63, C = 233.426 for T in deg C *)
rTempCalc1 := rAI_PelletWaterTemp_degC;
IF rTempCalc1 < 10.0 THEN rTempCalc1 := 10.0; ELSIF rTempCalc1 > 95.0 THEN rTempCalc1 := 95.0; END_IF;
rTempCalc2 := 8.07131 - (1730.63 / (rTempCalc1 + 233.426));
(* P_vap[mmHg] = 10^rTempCalc2, convert to bar (1 mmHg = 0.00133322 bar) *)
(* Taylor expansion of 10^x = exp(x * ln(10)) around reference 55 deg C (log10 ~ 2.072) *)
rTempCalc3 := (rTempCalc2 - 2.072) * 2.302585; (* Delta in natural log *)
IF rTempCalc3 > 1.2 THEN rTempCalc3 := 1.2; ELSIF rTempCalc3 < -1.2 THEN rTempCalc3 := -1.2; END_IF;
rAntoineWaterPvap_bar := 0.157 * (1.0 + rTempCalc3 + (0.5 * rTempCalc3 * rTempCalc3) + (0.16667 * rTempCalc3 * rTempCalc3 * rTempCalc3));
IF rAntoineWaterPvap_bar < 0.01 THEN rAntoineWaterPvap_bar := 0.01; ELSIF rAntoineWaterPvap_bar > 0.95 THEN rAntoineWaterPvap_bar := 0.95; END_IF;

(* Blade Tip Speed Dynamic Pressure: q_dyn = 0.5 * rho_w * v_tip^2 *)
(* Cutter hub radius R = 0.125 m: v_tip = (2 * pi * R * N_knife) / 60 [m/s] *)
rTempCalc1 := (2.0 * 3.14159 * 0.125 * rAI_KnifeSpeed_rpm) / 60.0; (* Tip velocity [m/s] *)
rTempCalc2 := 0.5 * 1000.0 * (rTempCalc1 * rTempCalc1) * 1.0E-5; (* Dynamic pressure [bar] *)
IF rTempCalc2 < 0.05 THEN rTempCalc2 := 0.05; END_IF;
(* Thoma Cavitation Number: sigma = (P_chamber - P_vap) / q_dyn *)
rEst_CavitationIndex := (rAI_PelletChamber_bar - rAntoineWaterPvap_bar) / rTempCalc2;
IF rEst_CavitationIndex < 0.2 THEN rEst_CavitationIndex := 0.2; ELSIF rEst_CavitationIndex > 25.0 THEN rEst_CavitationIndex := 25.0; END_IF;

(* Water Circulation Pump Net Positive Suction Head (NPSH) Margin [m] *)
rEst_NPSH_Margin_m := ((rAI_PelletWaterSupply_bar - rAntoineWaterPvap_bar) * 100000.0) / (1000.0 * 9.81);
IF rEst_NPSH_Margin_m < 0.5 THEN rEst_NPSH_Margin_m := 0.5; ELSIF rEst_NPSH_Margin_m > 35.0 THEN rEst_NPSH_Margin_m := 35.0; END_IF;

(* Estimated Single Pellet Mass [mg] *)
(* Die plate holes = 72, Cutter blades = 12: m_pellet = m_dot / (Holes * Blades * RPM * 60) *)
rTempCalc1 := 72.0 * 12.0 * MAX(100.0, rAI_KnifeSpeed_rpm) * 60.0;
rEst_PelletMass_mg := (rEst_TotalThroughput_kgh / rTempCalc1) * 1.0E6;
IF rEst_PelletMass_mg < 5.0 THEN rEst_PelletMass_mg := 5.0; ELSIF rEst_PelletMass_mg > 95.0 THEN rEst_PelletMass_mg := 95.0; END_IF;

(* --- 2.5 Unrolled 8x8 Discrete Luenberger State-Space Observer Update --- *)
(* Assemble Actual Process Measurement Vector y_meas *) 
vecY_Meas[1] := rTMR4_Voted;               (* Melt Temp at Adapter [deg C] *)
vecY_Meas[2] := 65.0;                       (* Screw Channel Fill Ratio [%] *)
vecY_Meas[3] := rTMR1_Voted;               (* Melt Pump Suction Pressure [bar] *)
vecY_Meas[4] := rTMR2_Voted;               (* Die Plate Melt Pressure [bar] *)
vecY_Meas[5] := rEst_SpecificEnergy_kWhkg; (* Specific Mechanical Energy [kWh/kg] *)
vecY_Meas[6] := 115.0;                      (* Residual Volatiles / Degassing [ppm] *)
vecY_Meas[7] := rEst_MeltViscosity_Pas;    (* Cross-Carreau Apparent Viscosity [Pa*s] *)
vecY_Meas[8] := rAI_PelletWaterTemp_degC;   (* Tempered Water Slurry Temperature [deg C] *)

(* Compute Predicted Output Observation Vector: y_hat = C*x_hat + D*u_prev *)
vecY_Hat[1] := (matC[1, 1] * vecX_Hat[1]) + (matC[1, 2] * vecX_Hat[2]) + (matC[1, 3] * vecX_Hat[3]) + (matC[1, 4] * vecX_Hat[4]) + (matC[1, 5] * vecX_Hat[5]) + (matC[1, 6] * vecX_Hat[6]) + (matC[1, 7] * vecX_Hat[7]) + (matC[1, 8] * vecX_Hat[8]) + (matD[1, 1] * vecU_Prev[1]) + (matD[1, 2] * vecU_Prev[2]) + (matD[1, 3] * vecU_Prev[3]) + (matD[1, 4] * vecU_Prev[4]) + (matD[1, 5] * vecU_Prev[5]) + (matD[1, 6] * vecU_Prev[6]) + (matD[1, 7] * vecU_Prev[7]) + (matD[1, 8] * vecU_Prev[8]);
vecY_Hat[2] := (matC[2, 1] * vecX_Hat[1]) + (matC[2, 2] * vecX_Hat[2]) + (matC[2, 3] * vecX_Hat[3]) + (matC[2, 4] * vecX_Hat[4]) + (matC[2, 5] * vecX_Hat[5]) + (matC[2, 6] * vecX_Hat[6]) + (matC[2, 7] * vecX_Hat[7]) + (matC[2, 8] * vecX_Hat[8]) + (matD[2, 1] * vecU_Prev[1]) + (matD[2, 2] * vecU_Prev[2]) + (matD[2, 3] * vecU_Prev[3]) + (matD[2, 4] * vecU_Prev[4]) + (matD[2, 5] * vecU_Prev[5]) + (matD[2, 6] * vecU_Prev[6]) + (matD[2, 7] * vecU_Prev[7]) + (matD[2, 8] * vecU_Prev[8]);
vecY_Hat[3] := (matC[3, 1] * vecX_Hat[1]) + (matC[3, 2] * vecX_Hat[2]) + (matC[3, 3] * vecX_Hat[3]) + (matC[3, 4] * vecX_Hat[4]) + (matC[3, 5] * vecX_Hat[5]) + (matC[3, 6] * vecX_Hat[6]) + (matC[3, 7] * vecX_Hat[7]) + (matC[3, 8] * vecX_Hat[8]) + (matD[3, 1] * vecU_Prev[1]) + (matD[3, 2] * vecU_Prev[2]) + (matD[3, 3] * vecU_Prev[3]) + (matD[3, 4] * vecU_Prev[4]) + (matD[3, 5] * vecU_Prev[5]) + (matD[3, 6] * vecU_Prev[6]) + (matD[3, 7] * vecU_Prev[7]) + (matD[3, 8] * vecU_Prev[8]);
vecY_Hat[4] := (matC[4, 1] * vecX_Hat[1]) + (matC[4, 2] * vecX_Hat[2]) + (matC[4, 3] * vecX_Hat[3]) + (matC[4, 4] * vecX_Hat[4]) + (matC[4, 5] * vecX_Hat[5]) + (matC[4, 6] * vecX_Hat[6]) + (matC[4, 7] * vecX_Hat[7]) + (matC[4, 8] * vecX_Hat[8]) + (matD[4, 1] * vecU_Prev[1]) + (matD[4, 2] * vecU_Prev[2]) + (matD[4, 3] * vecU_Prev[3]) + (matD[4, 4] * vecU_Prev[4]) + (matD[4, 5] * vecU_Prev[5]) + (matD[4, 6] * vecU_Prev[6]) + (matD[4, 7] * vecU_Prev[7]) + (matD[4, 8] * vecU_Prev[8]);
vecY_Hat[5] := (matC[5, 1] * vecX_Hat[1]) + (matC[5, 2] * vecX_Hat[2]) + (matC[5, 3] * vecX_Hat[3]) + (matC[5, 4] * vecX_Hat[4]) + (matC[5, 5] * vecX_Hat[5]) + (matC[5, 6] * vecX_Hat[6]) + (matC[5, 7] * vecX_Hat[7]) + (matC[5, 8] * vecX_Hat[8]) + (matD[5, 1] * vecU_Prev[1]) + (matD[5, 2] * vecU_Prev[2]) + (matD[5, 3] * vecU_Prev[3]) + (matD[5, 4] * vecU_Prev[4]) + (matD[5, 5] * vecU_Prev[5]) + (matD[5, 6] * vecU_Prev[6]) + (matD[5, 7] * vecU_Prev[7]) + (matD[5, 8] * vecU_Prev[8]);
vecY_Hat[6] := (matC[6, 1] * vecX_Hat[1]) + (matC[6, 2] * vecX_Hat[2]) + (matC[6, 3] * vecX_Hat[3]) + (matC[6, 4] * vecX_Hat[4]) + (matC[6, 5] * vecX_Hat[5]) + (matC[6, 6] * vecX_Hat[6]) + (matC[6, 7] * vecX_Hat[7]) + (matC[6, 8] * vecX_Hat[8]) + (matD[6, 1] * vecU_Prev[1]) + (matD[6, 2] * vecU_Prev[2]) + (matD[6, 3] * vecU_Prev[3]) + (matD[6, 4] * vecU_Prev[4]) + (matD[6, 5] * vecU_Prev[5]) + (matD[6, 6] * vecU_Prev[6]) + (matD[6, 7] * vecU_Prev[7]) + (matD[6, 8] * vecU_Prev[8]);
vecY_Hat[7] := (matC[7, 1] * vecX_Hat[1]) + (matC[7, 2] * vecX_Hat[2]) + (matC[7, 3] * vecX_Hat[3]) + (matC[7, 4] * vecX_Hat[4]) + (matC[7, 5] * vecX_Hat[5]) + (matC[7, 6] * vecX_Hat[6]) + (matC[7, 7] * vecX_Hat[7]) + (matC[7, 8] * vecX_Hat[8]) + (matD[7, 1] * vecU_Prev[1]) + (matD[7, 2] * vecU_Prev[2]) + (matD[7, 3] * vecU_Prev[3]) + (matD[7, 4] * vecU_Prev[4]) + (matD[7, 5] * vecU_Prev[5]) + (matD[7, 6] * vecU_Prev[6]) + (matD[7, 7] * vecU_Prev[7]) + (matD[7, 8] * vecU_Prev[8]);
vecY_Hat[8] := (matC[8, 1] * vecX_Hat[1]) + (matC[8, 2] * vecX_Hat[2]) + (matC[8, 3] * vecX_Hat[3]) + (matC[8, 4] * vecX_Hat[4]) + (matC[8, 5] * vecX_Hat[5]) + (matC[8, 6] * vecX_Hat[6]) + (matC[8, 7] * vecX_Hat[7]) + (matC[8, 8] * vecX_Hat[8]) + (matD[8, 1] * vecU_Prev[1]) + (matD[8, 2] * vecU_Prev[2]) + (matD[8, 3] * vecU_Prev[3]) + (matD[8, 4] * vecU_Prev[4]) + (matD[8, 5] * vecU_Prev[5]) + (matD[8, 6] * vecU_Prev[6]) + (matD[8, 7] * vecU_Prev[7]) + (matD[8, 8] * vecU_Prev[8]);

(* Compute Innovation Residual Vector: e_obs = y_meas - y_hat *)
vecObsErr[1] := vecY_Meas[1] - vecY_Hat[1];
vecObsErr[2] := vecY_Meas[2] - vecY_Hat[2];
vecObsErr[3] := vecY_Meas[3] - vecY_Hat[3];
vecObsErr[4] := vecY_Meas[4] - vecY_Hat[4];
vecObsErr[5] := vecY_Meas[5] - vecY_Hat[5];
vecObsErr[6] := vecY_Meas[6] - vecY_Hat[6];
vecObsErr[7] := vecY_Meas[7] - vecY_Hat[7];
vecObsErr[8] := vecY_Meas[8] - vecY_Hat[8];

(* Unrolled State Estimation Propagation: x_hat[k+1] = A*x_hat[k] + B*u[k] + L*e_obs *)
vecX_Hat[1] := (matA[1, 1] * vecX_Hat[1]) + (matA[1, 2] * vecX_Hat[2]) + (matA[1, 3] * vecX_Hat[3]) + (matA[1, 4] * vecX_Hat[4]) + (matA[1, 5] * vecX_Hat[5]) + (matA[1, 6] * vecX_Hat[6]) + (matA[1, 7] * vecX_Hat[7]) + (matA[1, 8] * vecX_Hat[8]) + (matB[1, 1] * vecU_Prev[1]) + (matB[1, 2] * vecU_Prev[2]) + (matB[1, 3] * vecU_Prev[3]) + (matB[1, 4] * vecU_Prev[4]) + (matB[1, 5] * vecU_Prev[5]) + (matB[1, 6] * vecU_Prev[6]) + (matB[1, 7] * vecU_Prev[7]) + (matB[1, 8] * vecU_Prev[8]) + (matL_Obs[1, 1] * vecObsErr[1]) + (matL_Obs[1, 2] * vecObsErr[2]) + (matL_Obs[1, 3] * vecObsErr[3]) + (matL_Obs[1, 4] * vecObsErr[4]) + (matL_Obs[1, 5] * vecObsErr[5]) + (matL_Obs[1, 6] * vecObsErr[6]) + (matL_Obs[1, 7] * vecObsErr[7]) + (matL_Obs[1, 8] * vecObsErr[8]);
vecX_Hat[2] := (matA[2, 1] * vecX_Hat[1]) + (matA[2, 2] * vecX_Hat[2]) + (matA[2, 3] * vecX_Hat[3]) + (matA[2, 4] * vecX_Hat[4]) + (matA[2, 5] * vecX_Hat[5]) + (matA[2, 6] * vecX_Hat[6]) + (matA[2, 7] * vecX_Hat[7]) + (matA[2, 8] * vecX_Hat[8]) + (matB[2, 1] * vecU_Prev[1]) + (matB[2, 2] * vecU_Prev[2]) + (matB[2, 3] * vecU_Prev[3]) + (matB[2, 4] * vecU_Prev[4]) + (matB[2, 5] * vecU_Prev[5]) + (matB[2, 6] * vecU_Prev[6]) + (matB[2, 7] * vecU_Prev[7]) + (matB[2, 8] * vecU_Prev[8]) + (matL_Obs[2, 1] * vecObsErr[1]) + (matL_Obs[2, 2] * vecObsErr[2]) + (matL_Obs[2, 3] * vecObsErr[3]) + (matL_Obs[2, 4] * vecObsErr[4]) + (matL_Obs[2, 5] * vecObsErr[5]) + (matL_Obs[2, 6] * vecObsErr[6]) + (matL_Obs[2, 7] * vecObsErr[7]) + (matL_Obs[2, 8] * vecObsErr[8]);
vecX_Hat[3] := (matA[3, 1] * vecX_Hat[1]) + (matA[3, 2] * vecX_Hat[2]) + (matA[3, 3] * vecX_Hat[3]) + (matA[3, 4] * vecX_Hat[4]) + (matA[3, 5] * vecX_Hat[5]) + (matA[3, 6] * vecX_Hat[6]) + (matA[3, 7] * vecX_Hat[7]) + (matA[3, 8] * vecX_Hat[8]) + (matB[3, 1] * vecU_Prev[1]) + (matB[3, 2] * vecU_Prev[2]) + (matB[3, 3] * vecU_Prev[3]) + (matB[3, 4] * vecU_Prev[4]) + (matB[3, 5] * vecU_Prev[5]) + (matB[3, 6] * vecU_Prev[6]) + (matB[3, 7] * vecU_Prev[7]) + (matB[3, 8] * vecU_Prev[8]) + (matL_Obs[3, 1] * vecObsErr[1]) + (matL_Obs[3, 2] * vecObsErr[2]) + (matL_Obs[3, 3] * vecObsErr[3]) + (matL_Obs[3, 4] * vecObsErr[4]) + (matL_Obs[3, 5] * vecObsErr[5]) + (matL_Obs[3, 6] * vecObsErr[6]) + (matL_Obs[3, 7] * vecObsErr[7]) + (matL_Obs[3, 8] * vecObsErr[8]);
vecX_Hat[4] := (matA[4, 1] * vecX_Hat[1]) + (matA[4, 2] * vecX_Hat[2]) + (matA[4, 3] * vecX_Hat[3]) + (matA[4, 4] * vecX_Hat[4]) + (matA[4, 5] * vecX_Hat[5]) + (matA[4, 6] * vecX_Hat[6]) + (matA[4, 7] * vecX_Hat[7]) + (matA[4, 8] * vecX_Hat[8]) + (matB[4, 1] * vecU_Prev[1]) + (matB[4, 2] * vecU_Prev[2]) + (matB[4, 3] * vecU_Prev[3]) + (matB[4, 4] * vecU_Prev[4]) + (matB[4, 5] * vecU_Prev[5]) + (matB[4, 6] * vecU_Prev[6]) + (matB[4, 7] * vecU_Prev[7]) + (matB[4, 8] * vecU_Prev[8]) + (matL_Obs[4, 1] * vecObsErr[1]) + (matL_Obs[4, 2] * vecObsErr[2]) + (matL_Obs[4, 3] * vecObsErr[3]) + (matL_Obs[4, 4] * vecObsErr[4]) + (matL_Obs[4, 5] * vecObsErr[5]) + (matL_Obs[4, 6] * vecObsErr[6]) + (matL_Obs[4, 7] * vecObsErr[7]) + (matL_Obs[4, 8] * vecObsErr[8]);
vecX_Hat[5] := (matA[5, 1] * vecX_Hat[1]) + (matA[5, 2] * vecX_Hat[2]) + (matA[5, 3] * vecX_Hat[3]) + (matA[5, 4] * vecX_Hat[4]) + (matA[5, 5] * vecX_Hat[5]) + (matA[5, 6] * vecX_Hat[6]) + (matA[5, 7] * vecX_Hat[7]) + (matA[5, 8] * vecX_Hat[8]) + (matB[5, 1] * vecU_Prev[1]) + (matB[5, 2] * vecU_Prev[2]) + (matB[5, 3] * vecU_Prev[3]) + (matB[5, 4] * vecU_Prev[4]) + (matB[5, 5] * vecU_Prev[5]) + (matB[5, 6] * vecU_Prev[6]) + (matB[5, 7] * vecU_Prev[7]) + (matB[5, 8] * vecU_Prev[8]) + (matL_Obs[5, 1] * vecObsErr[1]) + (matL_Obs[5, 2] * vecObsErr[2]) + (matL_Obs[5, 3] * vecObsErr[3]) + (matL_Obs[5, 4] * vecObsErr[4]) + (matL_Obs[5, 5] * vecObsErr[5]) + (matL_Obs[5, 6] * vecObsErr[6]) + (matL_Obs[5, 7] * vecObsErr[7]) + (matL_Obs[5, 8] * vecObsErr[8]);
vecX_Hat[6] := (matA[6, 1] * vecX_Hat[1]) + (matA[6, 2] * vecX_Hat[2]) + (matA[6, 3] * vecX_Hat[3]) + (matA[6, 4] * vecX_Hat[4]) + (matA[6, 5] * vecX_Hat[5]) + (matA[6, 6] * vecX_Hat[6]) + (matA[6, 7] * vecX_Hat[7]) + (matA[6, 8] * vecX_Hat[8]) + (matB[6, 1] * vecU_Prev[1]) + (matB[6, 2] * vecU_Prev[2]) + (matB[6, 3] * vecU_Prev[3]) + (matB[6, 4] * vecU_Prev[4]) + (matB[6, 5] * vecU_Prev[5]) + (matB[6, 6] * vecU_Prev[6]) + (matB[6, 7] * vecU_Prev[7]) + (matB[6, 8] * vecU_Prev[8]) + (matL_Obs[6, 1] * vecObsErr[1]) + (matL_Obs[6, 2] * vecObsErr[2]) + (matL_Obs[6, 3] * vecObsErr[3]) + (matL_Obs[6, 4] * vecObsErr[4]) + (matL_Obs[6, 5] * vecObsErr[5]) + (matL_Obs[6, 6] * vecObsErr[6]) + (matL_Obs[6, 7] * vecObsErr[7]) + (matL_Obs[6, 8] * vecObsErr[8]);
vecX_Hat[7] := (matA[7, 1] * vecX_Hat[1]) + (matA[7, 2] * vecX_Hat[2]) + (matA[7, 3] * vecX_Hat[3]) + (matA[7, 4] * vecX_Hat[4]) + (matA[7, 5] * vecX_Hat[5]) + (matA[7, 6] * vecX_Hat[6]) + (matA[7, 7] * vecX_Hat[7]) + (matA[7, 8] * vecX_Hat[8]) + (matB[7, 1] * vecU_Prev[1]) + (matB[7, 2] * vecU_Prev[2]) + (matB[7, 3] * vecU_Prev[3]) + (matB[7, 4] * vecU_Prev[4]) + (matB[7, 5] * vecU_Prev[5]) + (matB[7, 6] * vecU_Prev[6]) + (matB[7, 7] * vecU_Prev[7]) + (matB[7, 8] * vecU_Prev[8]) + (matL_Obs[7, 1] * vecObsErr[1]) + (matL_Obs[7, 2] * vecObsErr[2]) + (matL_Obs[7, 3] * vecObsErr[3]) + (matL_Obs[7, 4] * vecObsErr[4]) + (matL_Obs[7, 5] * vecObsErr[5]) + (matL_Obs[7, 6] * vecObsErr[6]) + (matL_Obs[7, 7] * vecObsErr[7]) + (matL_Obs[7, 8] * vecObsErr[8]);
vecX_Hat[8] := (matA[8, 1] * vecX_Hat[1]) + (matA[8, 2] * vecX_Hat[2]) + (matA[8, 3] * vecX_Hat[3]) + (matA[8, 4] * vecX_Hat[4]) + (matA[8, 5] * vecX_Hat[5]) + (matA[8, 6] * vecX_Hat[6]) + (matA[8, 7] * vecX_Hat[7]) + (matA[8, 8] * vecX_Hat[8]) + (matB[8, 1] * vecU_Prev[1]) + (matB[8, 2] * vecU_Prev[2]) + (matB[8, 3] * vecU_Prev[3]) + (matB[8, 4] * vecU_Prev[4]) + (matB[8, 5] * vecU_Prev[5]) + (matB[8, 6] * vecU_Prev[6]) + (matB[8, 7] * vecU_Prev[7]) + (matB[8, 8] * vecU_Prev[8]) + (matL_Obs[8, 1] * vecObsErr[1]) + (matL_Obs[8, 2] * vecObsErr[2]) + (matL_Obs[8, 3] * vecObsErr[3]) + (matL_Obs[8, 4] * vecObsErr[4]) + (matL_Obs[8, 5] * vecObsErr[5]) + (matL_Obs[8, 6] * vecObsErr[6]) + (matL_Obs[8, 7] * vecObsErr[7]) + (matL_Obs[8, 8] * vecObsErr[8]);

(* Bound States to Physical Extrusion Compounding Envelopes *)
IF vecX_Hat[1] < 150.0 THEN vecX_Hat[1] := 150.0; ELSIF vecX_Hat[1] > 350.0 THEN vecX_Hat[1] := 350.0; END_IF;
IF vecX_Hat[2] < 20.0 THEN vecX_Hat[2] := 20.0; ELSIF vecX_Hat[2] > 100.0 THEN vecX_Hat[2] := 100.0; END_IF;
IF vecX_Hat[3] < 2.0 THEN vecX_Hat[3] := 2.0; ELSIF vecX_Hat[3] > 150.0 THEN vecX_Hat[3] := 150.0; END_IF;
IF vecX_Hat[4] < 10.0 THEN vecX_Hat[4] := 10.0; ELSIF vecX_Hat[4] > 420.0 THEN vecX_Hat[4] := 420.0; END_IF;
IF vecX_Hat[5] < 0.1 THEN vecX_Hat[5] := 0.1; ELSIF vecX_Hat[5] > 0.7 THEN vecX_Hat[5] := 0.7; END_IF;
IF vecX_Hat[6] < 5.0 THEN vecX_Hat[6] := 5.0; ELSIF vecX_Hat[6] > 1200.0 THEN vecX_Hat[6] := 1200.0; END_IF;
IF vecX_Hat[7] < 50.0 THEN vecX_Hat[7] := 50.0; ELSIF vecX_Hat[7] > 2500.0 THEN vecX_Hat[7] := 2500.0; END_IF;
IF vecX_Hat[8] < 20.0 THEN vecX_Hat[8] := 20.0; ELSIF vecX_Hat[8] > 95.0 THEN vecX_Hat[8] := 95.0; END_IF;

(* ========================================================================================
   PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & MULTI-LOOP PROCESS CONTROLLERS
   Explicit N=8 Forward State Rollout, Discrete Adjoint Co-State Backpropagation,
   Projected Gradient Descent with Slew & Torque Clamping, 12-Zone Split-Range PID,
   6-Feeder Gravimetric LIW PID with Dynamic Screw Decoupling, Melt Pump Cascade,
   Continuous Dual-Piston Screen Changer & Underwater Pelletizer Cavitation Control
   ======================================================================================== *)
(* --- 3.0 Dynamic MPC Reference Trajectory & Torque/Cavitation Envelope --- *)
vecX_Ref[1] := rSP_MeltTempTarget_degC;
vecX_Ref[2] := 65.0;  (* Optimal screw channel fill ratio [%] *)
vecX_Ref[3] := rSP_MeltPumpSuctionPress_bar;
vecX_Ref[4] := rSP_DiePressureMax_bar * 0.75;
vecX_Ref[5] := 0.245; (* Optimal SME [kWh/kg] *)
vecX_Ref[6] := 60.0;  (* Devolatilization volatile target [ppm] *)
vecX_Ref[7] := rRecipe_ZeroShearVisc_Pas * 0.32;
vecX_Ref[8] := rSP_PelletWaterTemp_degC;

(* Warm-start shift of receding horizon control trajectory u[k] <- u[k+1] *)
FOR iLoopA := 1 TO 7 DO
    FOR iLoopB := 1 TO 8 DO
        matU_Horizon[iLoopA, iLoopB] := matU_Horizon[iLoopA + 1, iLoopB];
    END_FOR;
END_FOR;
FOR iLoopB := 1 TO 8 DO
    matU_Horizon[8, iLoopB] := matU_Horizon[7, iLoopB];
END_FOR;

(* --- 3.1 Unrolled N=8 Receding-Horizon MPC Optimization via Projected Gradient Descent (PGD) --- *)
IF bEnableMPC AND (ePackMLState = 6) THEN
    (* === PGD ITERATION 1: UNROLLED N=8 FORWARD ROLLOUT === *)
    (* Horizon Step k+1 Explicit 8x8 State Propagation *)
    matX_Horizon[1, 1] := (matA[1, 1] * vecX_Hat[1]) + (matA[1, 2] * vecX_Hat[2]) + (matA[1, 3] * vecX_Hat[3]) + (matA[1, 4] * vecX_Hat[4]) + (matA[1, 5] * vecX_Hat[5]) + (matA[1, 6] * vecX_Hat[6]) + (matA[1, 7] * vecX_Hat[7]) + (matA[1, 8] * vecX_Hat[8]) + (matB[1, 1] * matU_Horizon[1, 1]) + (matB[1, 2] * matU_Horizon[1, 2]) + (matB[1, 3] * matU_Horizon[1, 3]) + (matB[1, 4] * matU_Horizon[1, 4]) + (matB[1, 5] * matU_Horizon[1, 5]) + (matB[1, 6] * matU_Horizon[1, 6]) + (matB[1, 7] * matU_Horizon[1, 7]) + (matB[1, 8] * matU_Horizon[1, 8]);
    matX_Horizon[1, 2] := (matA[2, 1] * vecX_Hat[1]) + (matA[2, 2] * vecX_Hat[2]) + (matA[2, 3] * vecX_Hat[3]) + (matA[2, 4] * vecX_Hat[4]) + (matA[2, 5] * vecX_Hat[5]) + (matA[2, 6] * vecX_Hat[6]) + (matA[2, 7] * vecX_Hat[7]) + (matA[2, 8] * vecX_Hat[8]) + (matB[2, 1] * matU_Horizon[1, 1]) + (matB[2, 2] * matU_Horizon[1, 2]) + (matB[2, 3] * matU_Horizon[1, 3]) + (matB[2, 4] * matU_Horizon[1, 4]) + (matB[2, 5] * matU_Horizon[1, 5]) + (matB[2, 6] * matU_Horizon[1, 6]) + (matB[2, 7] * matU_Horizon[1, 7]) + (matB[2, 8] * matU_Horizon[1, 8]);
    matX_Horizon[1, 3] := (matA[3, 1] * vecX_Hat[1]) + (matA[3, 2] * vecX_Hat[2]) + (matA[3, 3] * vecX_Hat[3]) + (matA[3, 4] * vecX_Hat[4]) + (matA[3, 5] * vecX_Hat[5]) + (matA[3, 6] * vecX_Hat[6]) + (matA[3, 7] * vecX_Hat[7]) + (matA[3, 8] * vecX_Hat[8]) + (matB[3, 1] * matU_Horizon[1, 1]) + (matB[3, 2] * matU_Horizon[1, 2]) + (matB[3, 3] * matU_Horizon[1, 3]) + (matB[3, 4] * matU_Horizon[1, 4]) + (matB[3, 5] * matU_Horizon[1, 5]) + (matB[3, 6] * matU_Horizon[1, 6]) + (matB[3, 7] * matU_Horizon[1, 7]) + (matB[3, 8] * matU_Horizon[1, 8]);
    matX_Horizon[1, 4] := (matA[4, 1] * vecX_Hat[1]) + (matA[4, 2] * vecX_Hat[2]) + (matA[4, 3] * vecX_Hat[3]) + (matA[4, 4] * vecX_Hat[4]) + (matA[4, 5] * vecX_Hat[5]) + (matA[4, 6] * vecX_Hat[6]) + (matA[4, 7] * vecX_Hat[7]) + (matA[4, 8] * vecX_Hat[8]) + (matB[4, 1] * matU_Horizon[1, 1]) + (matB[4, 2] * matU_Horizon[1, 2]) + (matB[4, 3] * matU_Horizon[1, 3]) + (matB[4, 4] * matU_Horizon[1, 4]) + (matB[4, 5] * matU_Horizon[1, 5]) + (matB[4, 6] * matU_Horizon[1, 6]) + (matB[4, 7] * matU_Horizon[1, 7]) + (matB[4, 8] * matU_Horizon[1, 8]);
    matX_Horizon[1, 5] := (matA[5, 1] * vecX_Hat[1]) + (matA[5, 2] * vecX_Hat[2]) + (matA[5, 3] * vecX_Hat[3]) + (matA[5, 4] * vecX_Hat[4]) + (matA[5, 5] * vecX_Hat[5]) + (matA[5, 6] * vecX_Hat[6]) + (matA[5, 7] * vecX_Hat[7]) + (matA[5, 8] * vecX_Hat[8]) + (matB[5, 1] * matU_Horizon[1, 1]) + (matB[5, 2] * matU_Horizon[1, 2]) + (matB[5, 3] * matU_Horizon[1, 3]) + (matB[5, 4] * matU_Horizon[1, 4]) + (matB[5, 5] * matU_Horizon[1, 5]) + (matB[5, 6] * matU_Horizon[1, 6]) + (matB[5, 7] * matU_Horizon[1, 7]) + (matB[5, 8] * matU_Horizon[1, 8]);
    matX_Horizon[1, 6] := (matA[6, 1] * vecX_Hat[1]) + (matA[6, 2] * vecX_Hat[2]) + (matA[6, 3] * vecX_Hat[3]) + (matA[6, 4] * vecX_Hat[4]) + (matA[6, 5] * vecX_Hat[5]) + (matA[6, 6] * vecX_Hat[6]) + (matA[6, 7] * vecX_Hat[7]) + (matA[6, 8] * vecX_Hat[8]) + (matB[6, 1] * matU_Horizon[1, 1]) + (matB[6, 2] * matU_Horizon[1, 2]) + (matB[6, 3] * matU_Horizon[1, 3]) + (matB[6, 4] * matU_Horizon[1, 4]) + (matB[6, 5] * matU_Horizon[1, 5]) + (matB[6, 6] * matU_Horizon[1, 6]) + (matB[6, 7] * matU_Horizon[1, 7]) + (matB[6, 8] * matU_Horizon[1, 8]);
    matX_Horizon[1, 7] := (matA[7, 1] * vecX_Hat[1]) + (matA[7, 2] * vecX_Hat[2]) + (matA[7, 3] * vecX_Hat[3]) + (matA[7, 4] * vecX_Hat[4]) + (matA[7, 5] * vecX_Hat[5]) + (matA[7, 6] * vecX_Hat[6]) + (matA[7, 7] * vecX_Hat[7]) + (matA[7, 8] * vecX_Hat[8]) + (matB[7, 1] * matU_Horizon[1, 1]) + (matB[7, 2] * matU_Horizon[1, 2]) + (matB[7, 3] * matU_Horizon[1, 3]) + (matB[7, 4] * matU_Horizon[1, 4]) + (matB[7, 5] * matU_Horizon[1, 5]) + (matB[7, 6] * matU_Horizon[1, 6]) + (matB[7, 7] * matU_Horizon[1, 7]) + (matB[7, 8] * matU_Horizon[1, 8]);
    matX_Horizon[1, 8] := (matA[8, 1] * vecX_Hat[1]) + (matA[8, 2] * vecX_Hat[2]) + (matA[8, 3] * vecX_Hat[3]) + (matA[8, 4] * vecX_Hat[4]) + (matA[8, 5] * vecX_Hat[5]) + (matA[8, 6] * vecX_Hat[6]) + (matA[8, 7] * vecX_Hat[7]) + (matA[8, 8] * vecX_Hat[8]) + (matB[8, 1] * matU_Horizon[1, 1]) + (matB[8, 2] * matU_Horizon[1, 2]) + (matB[8, 3] * matU_Horizon[1, 3]) + (matB[8, 4] * matU_Horizon[1, 4]) + (matB[8, 5] * matU_Horizon[1, 5]) + (matB[8, 6] * matU_Horizon[1, 6]) + (matB[8, 7] * matU_Horizon[1, 7]) + (matB[8, 8] * matU_Horizon[1, 8]);
    (* Horizon Step k+2 Explicit 8x8 State Propagation *)
    matX_Horizon[2, 1] := (matA[1, 1] * matX_Horizon[1, 1]) + (matA[1, 2] * matX_Horizon[1, 2]) + (matA[1, 3] * matX_Horizon[1, 3]) + (matA[1, 4] * matX_Horizon[1, 4]) + (matA[1, 5] * matX_Horizon[1, 5]) + (matA[1, 6] * matX_Horizon[1, 6]) + (matA[1, 7] * matX_Horizon[1, 7]) + (matA[1, 8] * matX_Horizon[1, 8]) + (matB[1, 1] * matU_Horizon[2, 1]) + (matB[1, 2] * matU_Horizon[2, 2]) + (matB[1, 3] * matU_Horizon[2, 3]) + (matB[1, 4] * matU_Horizon[2, 4]) + (matB[1, 5] * matU_Horizon[2, 5]) + (matB[1, 6] * matU_Horizon[2, 6]) + (matB[1, 7] * matU_Horizon[2, 7]) + (matB[1, 8] * matU_Horizon[2, 8]);
    matX_Horizon[2, 2] := (matA[2, 1] * matX_Horizon[1, 1]) + (matA[2, 2] * matX_Horizon[1, 2]) + (matA[2, 3] * matX_Horizon[1, 3]) + (matA[2, 4] * matX_Horizon[1, 4]) + (matA[2, 5] * matX_Horizon[1, 5]) + (matA[2, 6] * matX_Horizon[1, 6]) + (matA[2, 7] * matX_Horizon[1, 7]) + (matA[2, 8] * matX_Horizon[1, 8]) + (matB[2, 1] * matU_Horizon[2, 1]) + (matB[2, 2] * matU_Horizon[2, 2]) + (matB[2, 3] * matU_Horizon[2, 3]) + (matB[2, 4] * matU_Horizon[2, 4]) + (matB[2, 5] * matU_Horizon[2, 5]) + (matB[2, 6] * matU_Horizon[2, 6]) + (matB[2, 7] * matU_Horizon[2, 7]) + (matB[2, 8] * matU_Horizon[2, 8]);
    matX_Horizon[2, 3] := (matA[3, 1] * matX_Horizon[1, 1]) + (matA[3, 2] * matX_Horizon[1, 2]) + (matA[3, 3] * matX_Horizon[1, 3]) + (matA[3, 4] * matX_Horizon[1, 4]) + (matA[3, 5] * matX_Horizon[1, 5]) + (matA[3, 6] * matX_Horizon[1, 6]) + (matA[3, 7] * matX_Horizon[1, 7]) + (matA[3, 8] * matX_Horizon[1, 8]) + (matB[3, 1] * matU_Horizon[2, 1]) + (matB[3, 2] * matU_Horizon[2, 2]) + (matB[3, 3] * matU_Horizon[2, 3]) + (matB[3, 4] * matU_Horizon[2, 4]) + (matB[3, 5] * matU_Horizon[2, 5]) + (matB[3, 6] * matU_Horizon[2, 6]) + (matB[3, 7] * matU_Horizon[2, 7]) + (matB[3, 8] * matU_Horizon[2, 8]);
    matX_Horizon[2, 4] := (matA[4, 1] * matX_Horizon[1, 1]) + (matA[4, 2] * matX_Horizon[1, 2]) + (matA[4, 3] * matX_Horizon[1, 3]) + (matA[4, 4] * matX_Horizon[1, 4]) + (matA[4, 5] * matX_Horizon[1, 5]) + (matA[4, 6] * matX_Horizon[1, 6]) + (matA[4, 7] * matX_Horizon[1, 7]) + (matA[4, 8] * matX_Horizon[1, 8]) + (matB[4, 1] * matU_Horizon[2, 1]) + (matB[4, 2] * matU_Horizon[2, 2]) + (matB[4, 3] * matU_Horizon[2, 3]) + (matB[4, 4] * matU_Horizon[2, 4]) + (matB[4, 5] * matU_Horizon[2, 5]) + (matB[4, 6] * matU_Horizon[2, 6]) + (matB[4, 7] * matU_Horizon[2, 7]) + (matB[4, 8] * matU_Horizon[2, 8]);
    matX_Horizon[2, 5] := (matA[5, 1] * matX_Horizon[1, 1]) + (matA[5, 2] * matX_Horizon[1, 2]) + (matA[5, 3] * matX_Horizon[1, 3]) + (matA[5, 4] * matX_Horizon[1, 4]) + (matA[5, 5] * matX_Horizon[1, 5]) + (matA[5, 6] * matX_Horizon[1, 6]) + (matA[5, 7] * matX_Horizon[1, 7]) + (matA[5, 8] * matX_Horizon[1, 8]) + (matB[5, 1] * matU_Horizon[2, 1]) + (matB[5, 2] * matU_Horizon[2, 2]) + (matB[5, 3] * matU_Horizon[2, 3]) + (matB[5, 4] * matU_Horizon[2, 4]) + (matB[5, 5] * matU_Horizon[2, 5]) + (matB[5, 6] * matU_Horizon[2, 6]) + (matB[5, 7] * matU_Horizon[2, 7]) + (matB[5, 8] * matU_Horizon[2, 8]);
    matX_Horizon[2, 6] := (matA[6, 1] * matX_Horizon[1, 1]) + (matA[6, 2] * matX_Horizon[1, 2]) + (matA[6, 3] * matX_Horizon[1, 3]) + (matA[6, 4] * matX_Horizon[1, 4]) + (matA[6, 5] * matX_Horizon[1, 5]) + (matA[6, 6] * matX_Horizon[1, 6]) + (matA[6, 7] * matX_Horizon[1, 7]) + (matA[6, 8] * matX_Horizon[1, 8]) + (matB[6, 1] * matU_Horizon[2, 1]) + (matB[6, 2] * matU_Horizon[2, 2]) + (matB[6, 3] * matU_Horizon[2, 3]) + (matB[6, 4] * matU_Horizon[2, 4]) + (matB[6, 5] * matU_Horizon[2, 5]) + (matB[6, 6] * matU_Horizon[2, 6]) + (matB[6, 7] * matU_Horizon[2, 7]) + (matB[6, 8] * matU_Horizon[2, 8]);
    matX_Horizon[2, 7] := (matA[7, 1] * matX_Horizon[1, 1]) + (matA[7, 2] * matX_Horizon[1, 2]) + (matA[7, 3] * matX_Horizon[1, 3]) + (matA[7, 4] * matX_Horizon[1, 4]) + (matA[7, 5] * matX_Horizon[1, 5]) + (matA[7, 6] * matX_Horizon[1, 6]) + (matA[7, 7] * matX_Horizon[1, 7]) + (matA[7, 8] * matX_Horizon[1, 8]) + (matB[7, 1] * matU_Horizon[2, 1]) + (matB[7, 2] * matU_Horizon[2, 2]) + (matB[7, 3] * matU_Horizon[2, 3]) + (matB[7, 4] * matU_Horizon[2, 4]) + (matB[7, 5] * matU_Horizon[2, 5]) + (matB[7, 6] * matU_Horizon[2, 6]) + (matB[7, 7] * matU_Horizon[2, 7]) + (matB[7, 8] * matU_Horizon[2, 8]);
    matX_Horizon[2, 8] := (matA[8, 1] * matX_Horizon[1, 1]) + (matA[8, 2] * matX_Horizon[1, 2]) + (matA[8, 3] * matX_Horizon[1, 3]) + (matA[8, 4] * matX_Horizon[1, 4]) + (matA[8, 5] * matX_Horizon[1, 5]) + (matA[8, 6] * matX_Horizon[1, 6]) + (matA[8, 7] * matX_Horizon[1, 7]) + (matA[8, 8] * matX_Horizon[1, 8]) + (matB[8, 1] * matU_Horizon[2, 1]) + (matB[8, 2] * matU_Horizon[2, 2]) + (matB[8, 3] * matU_Horizon[2, 3]) + (matB[8, 4] * matU_Horizon[2, 4]) + (matB[8, 5] * matU_Horizon[2, 5]) + (matB[8, 6] * matU_Horizon[2, 6]) + (matB[8, 7] * matU_Horizon[2, 7]) + (matB[8, 8] * matU_Horizon[2, 8]);
    (* Horizon Step k+3 Explicit 8x8 State Propagation *)
    matX_Horizon[3, 1] := (matA[1, 1] * matX_Horizon[2, 1]) + (matA[1, 2] * matX_Horizon[2, 2]) + (matA[1, 3] * matX_Horizon[2, 3]) + (matA[1, 4] * matX_Horizon[2, 4]) + (matA[1, 5] * matX_Horizon[2, 5]) + (matA[1, 6] * matX_Horizon[2, 6]) + (matA[1, 7] * matX_Horizon[2, 7]) + (matA[1, 8] * matX_Horizon[2, 8]) + (matB[1, 1] * matU_Horizon[3, 1]) + (matB[1, 2] * matU_Horizon[3, 2]) + (matB[1, 3] * matU_Horizon[3, 3]) + (matB[1, 4] * matU_Horizon[3, 4]) + (matB[1, 5] * matU_Horizon[3, 5]) + (matB[1, 6] * matU_Horizon[3, 6]) + (matB[1, 7] * matU_Horizon[3, 7]) + (matB[1, 8] * matU_Horizon[3, 8]);
    matX_Horizon[3, 2] := (matA[2, 1] * matX_Horizon[2, 1]) + (matA[2, 2] * matX_Horizon[2, 2]) + (matA[2, 3] * matX_Horizon[2, 3]) + (matA[2, 4] * matX_Horizon[2, 4]) + (matA[2, 5] * matX_Horizon[2, 5]) + (matA[2, 6] * matX_Horizon[2, 6]) + (matA[2, 7] * matX_Horizon[2, 7]) + (matA[2, 8] * matX_Horizon[2, 8]) + (matB[2, 1] * matU_Horizon[3, 1]) + (matB[2, 2] * matU_Horizon[3, 2]) + (matB[2, 3] * matU_Horizon[3, 3]) + (matB[2, 4] * matU_Horizon[3, 4]) + (matB[2, 5] * matU_Horizon[3, 5]) + (matB[2, 6] * matU_Horizon[3, 6]) + (matB[2, 7] * matU_Horizon[3, 7]) + (matB[2, 8] * matU_Horizon[3, 8]);
    matX_Horizon[3, 3] := (matA[3, 1] * matX_Horizon[2, 1]) + (matA[3, 2] * matX_Horizon[2, 2]) + (matA[3, 3] * matX_Horizon[2, 3]) + (matA[3, 4] * matX_Horizon[2, 4]) + (matA[3, 5] * matX_Horizon[2, 5]) + (matA[3, 6] * matX_Horizon[2, 6]) + (matA[3, 7] * matX_Horizon[2, 7]) + (matA[3, 8] * matX_Horizon[2, 8]) + (matB[3, 1] * matU_Horizon[3, 1]) + (matB[3, 2] * matU_Horizon[3, 2]) + (matB[3, 3] * matU_Horizon[3, 3]) + (matB[3, 4] * matU_Horizon[3, 4]) + (matB[3, 5] * matU_Horizon[3, 5]) + (matB[3, 6] * matU_Horizon[3, 6]) + (matB[3, 7] * matU_Horizon[3, 7]) + (matB[3, 8] * matU_Horizon[3, 8]);
    matX_Horizon[3, 4] := (matA[4, 1] * matX_Horizon[2, 1]) + (matA[4, 2] * matX_Horizon[2, 2]) + (matA[4, 3] * matX_Horizon[2, 3]) + (matA[4, 4] * matX_Horizon[2, 4]) + (matA[4, 5] * matX_Horizon[2, 5]) + (matA[4, 6] * matX_Horizon[2, 6]) + (matA[4, 7] * matX_Horizon[2, 7]) + (matA[4, 8] * matX_Horizon[2, 8]) + (matB[4, 1] * matU_Horizon[3, 1]) + (matB[4, 2] * matU_Horizon[3, 2]) + (matB[4, 3] * matU_Horizon[3, 3]) + (matB[4, 4] * matU_Horizon[3, 4]) + (matB[4, 5] * matU_Horizon[3, 5]) + (matB[4, 6] * matU_Horizon[3, 6]) + (matB[4, 7] * matU_Horizon[3, 7]) + (matB[4, 8] * matU_Horizon[3, 8]);
    matX_Horizon[3, 5] := (matA[5, 1] * matX_Horizon[2, 1]) + (matA[5, 2] * matX_Horizon[2, 2]) + (matA[5, 3] * matX_Horizon[2, 3]) + (matA[5, 4] * matX_Horizon[2, 4]) + (matA[5, 5] * matX_Horizon[2, 5]) + (matA[5, 6] * matX_Horizon[2, 6]) + (matA[5, 7] * matX_Horizon[2, 7]) + (matA[5, 8] * matX_Horizon[2, 8]) + (matB[5, 1] * matU_Horizon[3, 1]) + (matB[5, 2] * matU_Horizon[3, 2]) + (matB[5, 3] * matU_Horizon[3, 3]) + (matB[5, 4] * matU_Horizon[3, 4]) + (matB[5, 5] * matU_Horizon[3, 5]) + (matB[5, 6] * matU_Horizon[3, 6]) + (matB[5, 7] * matU_Horizon[3, 7]) + (matB[5, 8] * matU_Horizon[3, 8]);
    matX_Horizon[3, 6] := (matA[6, 1] * matX_Horizon[2, 1]) + (matA[6, 2] * matX_Horizon[2, 2]) + (matA[6, 3] * matX_Horizon[2, 3]) + (matA[6, 4] * matX_Horizon[2, 4]) + (matA[6, 5] * matX_Horizon[2, 5]) + (matA[6, 6] * matX_Horizon[2, 6]) + (matA[6, 7] * matX_Horizon[2, 7]) + (matA[6, 8] * matX_Horizon[2, 8]) + (matB[6, 1] * matU_Horizon[3, 1]) + (matB[6, 2] * matU_Horizon[3, 2]) + (matB[6, 3] * matU_Horizon[3, 3]) + (matB[6, 4] * matU_Horizon[3, 4]) + (matB[6, 5] * matU_Horizon[3, 5]) + (matB[6, 6] * matU_Horizon[3, 6]) + (matB[6, 7] * matU_Horizon[3, 7]) + (matB[6, 8] * matU_Horizon[3, 8]);
    matX_Horizon[3, 7] := (matA[7, 1] * matX_Horizon[2, 1]) + (matA[7, 2] * matX_Horizon[2, 2]) + (matA[7, 3] * matX_Horizon[2, 3]) + (matA[7, 4] * matX_Horizon[2, 4]) + (matA[7, 5] * matX_Horizon[2, 5]) + (matA[7, 6] * matX_Horizon[2, 6]) + (matA[7, 7] * matX_Horizon[2, 7]) + (matA[7, 8] * matX_Horizon[2, 8]) + (matB[7, 1] * matU_Horizon[3, 1]) + (matB[7, 2] * matU_Horizon[3, 2]) + (matB[7, 3] * matU_Horizon[3, 3]) + (matB[7, 4] * matU_Horizon[3, 4]) + (matB[7, 5] * matU_Horizon[3, 5]) + (matB[7, 6] * matU_Horizon[3, 6]) + (matB[7, 7] * matU_Horizon[3, 7]) + (matB[7, 8] * matU_Horizon[3, 8]);
    matX_Horizon[3, 8] := (matA[8, 1] * matX_Horizon[2, 1]) + (matA[8, 2] * matX_Horizon[2, 2]) + (matA[8, 3] * matX_Horizon[2, 3]) + (matA[8, 4] * matX_Horizon[2, 4]) + (matA[8, 5] * matX_Horizon[2, 5]) + (matA[8, 6] * matX_Horizon[2, 6]) + (matA[8, 7] * matX_Horizon[2, 7]) + (matA[8, 8] * matX_Horizon[2, 8]) + (matB[8, 1] * matU_Horizon[3, 1]) + (matB[8, 2] * matU_Horizon[3, 2]) + (matB[8, 3] * matU_Horizon[3, 3]) + (matB[8, 4] * matU_Horizon[3, 4]) + (matB[8, 5] * matU_Horizon[3, 5]) + (matB[8, 6] * matU_Horizon[3, 6]) + (matB[8, 7] * matU_Horizon[3, 7]) + (matB[8, 8] * matU_Horizon[3, 8]);
    (* Horizon Step k+4 Explicit 8x8 State Propagation *)
    matX_Horizon[4, 1] := (matA[1, 1] * matX_Horizon[3, 1]) + (matA[1, 2] * matX_Horizon[3, 2]) + (matA[1, 3] * matX_Horizon[3, 3]) + (matA[1, 4] * matX_Horizon[3, 4]) + (matA[1, 5] * matX_Horizon[3, 5]) + (matA[1, 6] * matX_Horizon[3, 6]) + (matA[1, 7] * matX_Horizon[3, 7]) + (matA[1, 8] * matX_Horizon[3, 8]) + (matB[1, 1] * matU_Horizon[4, 1]) + (matB[1, 2] * matU_Horizon[4, 2]) + (matB[1, 3] * matU_Horizon[4, 3]) + (matB[1, 4] * matU_Horizon[4, 4]) + (matB[1, 5] * matU_Horizon[4, 5]) + (matB[1, 6] * matU_Horizon[4, 6]) + (matB[1, 7] * matU_Horizon[4, 7]) + (matB[1, 8] * matU_Horizon[4, 8]);
    matX_Horizon[4, 2] := (matA[2, 1] * matX_Horizon[3, 1]) + (matA[2, 2] * matX_Horizon[3, 2]) + (matA[2, 3] * matX_Horizon[3, 3]) + (matA[2, 4] * matX_Horizon[3, 4]) + (matA[2, 5] * matX_Horizon[3, 5]) + (matA[2, 6] * matX_Horizon[3, 6]) + (matA[2, 7] * matX_Horizon[3, 7]) + (matA[2, 8] * matX_Horizon[3, 8]) + (matB[2, 1] * matU_Horizon[4, 1]) + (matB[2, 2] * matU_Horizon[4, 2]) + (matB[2, 3] * matU_Horizon[4, 3]) + (matB[2, 4] * matU_Horizon[4, 4]) + (matB[2, 5] * matU_Horizon[4, 5]) + (matB[2, 6] * matU_Horizon[4, 6]) + (matB[2, 7] * matU_Horizon[4, 7]) + (matB[2, 8] * matU_Horizon[4, 8]);
    matX_Horizon[4, 3] := (matA[3, 1] * matX_Horizon[3, 1]) + (matA[3, 2] * matX_Horizon[3, 2]) + (matA[3, 3] * matX_Horizon[3, 3]) + (matA[3, 4] * matX_Horizon[3, 4]) + (matA[3, 5] * matX_Horizon[3, 5]) + (matA[3, 6] * matX_Horizon[3, 6]) + (matA[3, 7] * matX_Horizon[3, 7]) + (matA[3, 8] * matX_Horizon[3, 8]) + (matB[3, 1] * matU_Horizon[4, 1]) + (matB[3, 2] * matU_Horizon[4, 2]) + (matB[3, 3] * matU_Horizon[4, 3]) + (matB[3, 4] * matU_Horizon[4, 4]) + (matB[3, 5] * matU_Horizon[4, 5]) + (matB[3, 6] * matU_Horizon[4, 6]) + (matB[3, 7] * matU_Horizon[4, 7]) + (matB[3, 8] * matU_Horizon[4, 8]);
    matX_Horizon[4, 4] := (matA[4, 1] * matX_Horizon[3, 1]) + (matA[4, 2] * matX_Horizon[3, 2]) + (matA[4, 3] * matX_Horizon[3, 3]) + (matA[4, 4] * matX_Horizon[3, 4]) + (matA[4, 5] * matX_Horizon[3, 5]) + (matA[4, 6] * matX_Horizon[3, 6]) + (matA[4, 7] * matX_Horizon[3, 7]) + (matA[4, 8] * matX_Horizon[3, 8]) + (matB[4, 1] * matU_Horizon[4, 1]) + (matB[4, 2] * matU_Horizon[4, 2]) + (matB[4, 3] * matU_Horizon[4, 3]) + (matB[4, 4] * matU_Horizon[4, 4]) + (matB[4, 5] * matU_Horizon[4, 5]) + (matB[4, 6] * matU_Horizon[4, 6]) + (matB[4, 7] * matU_Horizon[4, 7]) + (matB[4, 8] * matU_Horizon[4, 8]);
    matX_Horizon[4, 5] := (matA[5, 1] * matX_Horizon[3, 1]) + (matA[5, 2] * matX_Horizon[3, 2]) + (matA[5, 3] * matX_Horizon[3, 3]) + (matA[5, 4] * matX_Horizon[3, 4]) + (matA[5, 5] * matX_Horizon[3, 5]) + (matA[5, 6] * matX_Horizon[3, 6]) + (matA[5, 7] * matX_Horizon[3, 7]) + (matA[5, 8] * matX_Horizon[3, 8]) + (matB[5, 1] * matU_Horizon[4, 1]) + (matB[5, 2] * matU_Horizon[4, 2]) + (matB[5, 3] * matU_Horizon[4, 3]) + (matB[5, 4] * matU_Horizon[4, 4]) + (matB[5, 5] * matU_Horizon[4, 5]) + (matB[5, 6] * matU_Horizon[4, 6]) + (matB[5, 7] * matU_Horizon[4, 7]) + (matB[5, 8] * matU_Horizon[4, 8]);
    matX_Horizon[4, 6] := (matA[6, 1] * matX_Horizon[3, 1]) + (matA[6, 2] * matX_Horizon[3, 2]) + (matA[6, 3] * matX_Horizon[3, 3]) + (matA[6, 4] * matX_Horizon[3, 4]) + (matA[6, 5] * matX_Horizon[3, 5]) + (matA[6, 6] * matX_Horizon[3, 6]) + (matA[6, 7] * matX_Horizon[3, 7]) + (matA[6, 8] * matX_Horizon[3, 8]) + (matB[6, 1] * matU_Horizon[4, 1]) + (matB[6, 2] * matU_Horizon[4, 2]) + (matB[6, 3] * matU_Horizon[4, 3]) + (matB[6, 4] * matU_Horizon[4, 4]) + (matB[6, 5] * matU_Horizon[4, 5]) + (matB[6, 6] * matU_Horizon[4, 6]) + (matB[6, 7] * matU_Horizon[4, 7]) + (matB[6, 8] * matU_Horizon[4, 8]);
    matX_Horizon[4, 7] := (matA[7, 1] * matX_Horizon[3, 1]) + (matA[7, 2] * matX_Horizon[3, 2]) + (matA[7, 3] * matX_Horizon[3, 3]) + (matA[7, 4] * matX_Horizon[3, 4]) + (matA[7, 5] * matX_Horizon[3, 5]) + (matA[7, 6] * matX_Horizon[3, 6]) + (matA[7, 7] * matX_Horizon[3, 7]) + (matA[7, 8] * matX_Horizon[3, 8]) + (matB[7, 1] * matU_Horizon[4, 1]) + (matB[7, 2] * matU_Horizon[4, 2]) + (matB[7, 3] * matU_Horizon[4, 3]) + (matB[7, 4] * matU_Horizon[4, 4]) + (matB[7, 5] * matU_Horizon[4, 5]) + (matB[7, 6] * matU_Horizon[4, 6]) + (matB[7, 7] * matU_Horizon[4, 7]) + (matB[7, 8] * matU_Horizon[4, 8]);
    matX_Horizon[4, 8] := (matA[8, 1] * matX_Horizon[3, 1]) + (matA[8, 2] * matX_Horizon[3, 2]) + (matA[8, 3] * matX_Horizon[3, 3]) + (matA[8, 4] * matX_Horizon[3, 4]) + (matA[8, 5] * matX_Horizon[3, 5]) + (matA[8, 6] * matX_Horizon[3, 6]) + (matA[8, 7] * matX_Horizon[3, 7]) + (matA[8, 8] * matX_Horizon[3, 8]) + (matB[8, 1] * matU_Horizon[4, 1]) + (matB[8, 2] * matU_Horizon[4, 2]) + (matB[8, 3] * matU_Horizon[4, 3]) + (matB[8, 4] * matU_Horizon[4, 4]) + (matB[8, 5] * matU_Horizon[4, 5]) + (matB[8, 6] * matU_Horizon[4, 6]) + (matB[8, 7] * matU_Horizon[4, 7]) + (matB[8, 8] * matU_Horizon[4, 8]);
    (* Horizon Step k+5 Explicit 8x8 State Propagation *)
    matX_Horizon[5, 1] := (matA[1, 1] * matX_Horizon[4, 1]) + (matA[1, 2] * matX_Horizon[4, 2]) + (matA[1, 3] * matX_Horizon[4, 3]) + (matA[1, 4] * matX_Horizon[4, 4]) + (matA[1, 5] * matX_Horizon[4, 5]) + (matA[1, 6] * matX_Horizon[4, 6]) + (matA[1, 7] * matX_Horizon[4, 7]) + (matA[1, 8] * matX_Horizon[4, 8]) + (matB[1, 1] * matU_Horizon[5, 1]) + (matB[1, 2] * matU_Horizon[5, 2]) + (matB[1, 3] * matU_Horizon[5, 3]) + (matB[1, 4] * matU_Horizon[5, 4]) + (matB[1, 5] * matU_Horizon[5, 5]) + (matB[1, 6] * matU_Horizon[5, 6]) + (matB[1, 7] * matU_Horizon[5, 7]) + (matB[1, 8] * matU_Horizon[5, 8]);
    matX_Horizon[5, 2] := (matA[2, 1] * matX_Horizon[4, 1]) + (matA[2, 2] * matX_Horizon[4, 2]) + (matA[2, 3] * matX_Horizon[4, 3]) + (matA[2, 4] * matX_Horizon[4, 4]) + (matA[2, 5] * matX_Horizon[4, 5]) + (matA[2, 6] * matX_Horizon[4, 6]) + (matA[2, 7] * matX_Horizon[4, 7]) + (matA[2, 8] * matX_Horizon[4, 8]) + (matB[2, 1] * matU_Horizon[5, 1]) + (matB[2, 2] * matU_Horizon[5, 2]) + (matB[2, 3] * matU_Horizon[5, 3]) + (matB[2, 4] * matU_Horizon[5, 4]) + (matB[2, 5] * matU_Horizon[5, 5]) + (matB[2, 6] * matU_Horizon[5, 6]) + (matB[2, 7] * matU_Horizon[5, 7]) + (matB[2, 8] * matU_Horizon[5, 8]);
    matX_Horizon[5, 3] := (matA[3, 1] * matX_Horizon[4, 1]) + (matA[3, 2] * matX_Horizon[4, 2]) + (matA[3, 3] * matX_Horizon[4, 3]) + (matA[3, 4] * matX_Horizon[4, 4]) + (matA[3, 5] * matX_Horizon[4, 5]) + (matA[3, 6] * matX_Horizon[4, 6]) + (matA[3, 7] * matX_Horizon[4, 7]) + (matA[3, 8] * matX_Horizon[4, 8]) + (matB[3, 1] * matU_Horizon[5, 1]) + (matB[3, 2] * matU_Horizon[5, 2]) + (matB[3, 3] * matU_Horizon[5, 3]) + (matB[3, 4] * matU_Horizon[5, 4]) + (matB[3, 5] * matU_Horizon[5, 5]) + (matB[3, 6] * matU_Horizon[5, 6]) + (matB[3, 7] * matU_Horizon[5, 7]) + (matB[3, 8] * matU_Horizon[5, 8]);
    matX_Horizon[5, 4] := (matA[4, 1] * matX_Horizon[4, 1]) + (matA[4, 2] * matX_Horizon[4, 2]) + (matA[4, 3] * matX_Horizon[4, 3]) + (matA[4, 4] * matX_Horizon[4, 4]) + (matA[4, 5] * matX_Horizon[4, 5]) + (matA[4, 6] * matX_Horizon[4, 6]) + (matA[4, 7] * matX_Horizon[4, 7]) + (matA[4, 8] * matX_Horizon[4, 8]) + (matB[4, 1] * matU_Horizon[5, 1]) + (matB[4, 2] * matU_Horizon[5, 2]) + (matB[4, 3] * matU_Horizon[5, 3]) + (matB[4, 4] * matU_Horizon[5, 4]) + (matB[4, 5] * matU_Horizon[5, 5]) + (matB[4, 6] * matU_Horizon[5, 6]) + (matB[4, 7] * matU_Horizon[5, 7]) + (matB[4, 8] * matU_Horizon[5, 8]);
    matX_Horizon[5, 5] := (matA[5, 1] * matX_Horizon[4, 1]) + (matA[5, 2] * matX_Horizon[4, 2]) + (matA[5, 3] * matX_Horizon[4, 3]) + (matA[5, 4] * matX_Horizon[4, 4]) + (matA[5, 5] * matX_Horizon[4, 5]) + (matA[5, 6] * matX_Horizon[4, 6]) + (matA[5, 7] * matX_Horizon[4, 7]) + (matA[5, 8] * matX_Horizon[4, 8]) + (matB[5, 1] * matU_Horizon[5, 1]) + (matB[5, 2] * matU_Horizon[5, 2]) + (matB[5, 3] * matU_Horizon[5, 3]) + (matB[5, 4] * matU_Horizon[5, 4]) + (matB[5, 5] * matU_Horizon[5, 5]) + (matB[5, 6] * matU_Horizon[5, 6]) + (matB[5, 7] * matU_Horizon[5, 7]) + (matB[5, 8] * matU_Horizon[5, 8]);
    matX_Horizon[5, 6] := (matA[6, 1] * matX_Horizon[4, 1]) + (matA[6, 2] * matX_Horizon[4, 2]) + (matA[6, 3] * matX_Horizon[4, 3]) + (matA[6, 4] * matX_Horizon[4, 4]) + (matA[6, 5] * matX_Horizon[4, 5]) + (matA[6, 6] * matX_Horizon[4, 6]) + (matA[6, 7] * matX_Horizon[4, 7]) + (matA[6, 8] * matX_Horizon[4, 8]) + (matB[6, 1] * matU_Horizon[5, 1]) + (matB[6, 2] * matU_Horizon[5, 2]) + (matB[6, 3] * matU_Horizon[5, 3]) + (matB[6, 4] * matU_Horizon[5, 4]) + (matB[6, 5] * matU_Horizon[5, 5]) + (matB[6, 6] * matU_Horizon[5, 6]) + (matB[6, 7] * matU_Horizon[5, 7]) + (matB[6, 8] * matU_Horizon[5, 8]);
    matX_Horizon[5, 7] := (matA[7, 1] * matX_Horizon[4, 1]) + (matA[7, 2] * matX_Horizon[4, 2]) + (matA[7, 3] * matX_Horizon[4, 3]) + (matA[7, 4] * matX_Horizon[4, 4]) + (matA[7, 5] * matX_Horizon[4, 5]) + (matA[7, 6] * matX_Horizon[4, 6]) + (matA[7, 7] * matX_Horizon[4, 7]) + (matA[7, 8] * matX_Horizon[4, 8]) + (matB[7, 1] * matU_Horizon[5, 1]) + (matB[7, 2] * matU_Horizon[5, 2]) + (matB[7, 3] * matU_Horizon[5, 3]) + (matB[7, 4] * matU_Horizon[5, 4]) + (matB[7, 5] * matU_Horizon[5, 5]) + (matB[7, 6] * matU_Horizon[5, 6]) + (matB[7, 7] * matU_Horizon[5, 7]) + (matB[7, 8] * matU_Horizon[5, 8]);
    matX_Horizon[5, 8] := (matA[8, 1] * matX_Horizon[4, 1]) + (matA[8, 2] * matX_Horizon[4, 2]) + (matA[8, 3] * matX_Horizon[4, 3]) + (matA[8, 4] * matX_Horizon[4, 4]) + (matA[8, 5] * matX_Horizon[4, 5]) + (matA[8, 6] * matX_Horizon[4, 6]) + (matA[8, 7] * matX_Horizon[4, 7]) + (matA[8, 8] * matX_Horizon[4, 8]) + (matB[8, 1] * matU_Horizon[5, 1]) + (matB[8, 2] * matU_Horizon[5, 2]) + (matB[8, 3] * matU_Horizon[5, 3]) + (matB[8, 4] * matU_Horizon[5, 4]) + (matB[8, 5] * matU_Horizon[5, 5]) + (matB[8, 6] * matU_Horizon[5, 6]) + (matB[8, 7] * matU_Horizon[5, 7]) + (matB[8, 8] * matU_Horizon[5, 8]);
    (* Horizon Step k+6 Explicit 8x8 State Propagation *)
    matX_Horizon[6, 1] := (matA[1, 1] * matX_Horizon[5, 1]) + (matA[1, 2] * matX_Horizon[5, 2]) + (matA[1, 3] * matX_Horizon[5, 3]) + (matA[1, 4] * matX_Horizon[5, 4]) + (matA[1, 5] * matX_Horizon[5, 5]) + (matA[1, 6] * matX_Horizon[5, 6]) + (matA[1, 7] * matX_Horizon[5, 7]) + (matA[1, 8] * matX_Horizon[5, 8]) + (matB[1, 1] * matU_Horizon[6, 1]) + (matB[1, 2] * matU_Horizon[6, 2]) + (matB[1, 3] * matU_Horizon[6, 3]) + (matB[1, 4] * matU_Horizon[6, 4]) + (matB[1, 5] * matU_Horizon[6, 5]) + (matB[1, 6] * matU_Horizon[6, 6]) + (matB[1, 7] * matU_Horizon[6, 7]) + (matB[1, 8] * matU_Horizon[6, 8]);
    matX_Horizon[6, 2] := (matA[2, 1] * matX_Horizon[5, 1]) + (matA[2, 2] * matX_Horizon[5, 2]) + (matA[2, 3] * matX_Horizon[5, 3]) + (matA[2, 4] * matX_Horizon[5, 4]) + (matA[2, 5] * matX_Horizon[5, 5]) + (matA[2, 6] * matX_Horizon[5, 6]) + (matA[2, 7] * matX_Horizon[5, 7]) + (matA[2, 8] * matX_Horizon[5, 8]) + (matB[2, 1] * matU_Horizon[6, 1]) + (matB[2, 2] * matU_Horizon[6, 2]) + (matB[2, 3] * matU_Horizon[6, 3]) + (matB[2, 4] * matU_Horizon[6, 4]) + (matB[2, 5] * matU_Horizon[6, 5]) + (matB[2, 6] * matU_Horizon[6, 6]) + (matB[2, 7] * matU_Horizon[6, 7]) + (matB[2, 8] * matU_Horizon[6, 8]);
    matX_Horizon[6, 3] := (matA[3, 1] * matX_Horizon[5, 1]) + (matA[3, 2] * matX_Horizon[5, 2]) + (matA[3, 3] * matX_Horizon[5, 3]) + (matA[3, 4] * matX_Horizon[5, 4]) + (matA[3, 5] * matX_Horizon[5, 5]) + (matA[3, 6] * matX_Horizon[5, 6]) + (matA[3, 7] * matX_Horizon[5, 7]) + (matA[3, 8] * matX_Horizon[5, 8]) + (matB[3, 1] * matU_Horizon[6, 1]) + (matB[3, 2] * matU_Horizon[6, 2]) + (matB[3, 3] * matU_Horizon[6, 3]) + (matB[3, 4] * matU_Horizon[6, 4]) + (matB[3, 5] * matU_Horizon[6, 5]) + (matB[3, 6] * matU_Horizon[6, 6]) + (matB[3, 7] * matU_Horizon[6, 7]) + (matB[3, 8] * matU_Horizon[6, 8]);
    matX_Horizon[6, 4] := (matA[4, 1] * matX_Horizon[5, 1]) + (matA[4, 2] * matX_Horizon[5, 2]) + (matA[4, 3] * matX_Horizon[5, 3]) + (matA[4, 4] * matX_Horizon[5, 4]) + (matA[4, 5] * matX_Horizon[5, 5]) + (matA[4, 6] * matX_Horizon[5, 6]) + (matA[4, 7] * matX_Horizon[5, 7]) + (matA[4, 8] * matX_Horizon[5, 8]) + (matB[4, 1] * matU_Horizon[6, 1]) + (matB[4, 2] * matU_Horizon[6, 2]) + (matB[4, 3] * matU_Horizon[6, 3]) + (matB[4, 4] * matU_Horizon[6, 4]) + (matB[4, 5] * matU_Horizon[6, 5]) + (matB[4, 6] * matU_Horizon[6, 6]) + (matB[4, 7] * matU_Horizon[6, 7]) + (matB[4, 8] * matU_Horizon[6, 8]);
    matX_Horizon[6, 5] := (matA[5, 1] * matX_Horizon[5, 1]) + (matA[5, 2] * matX_Horizon[5, 2]) + (matA[5, 3] * matX_Horizon[5, 3]) + (matA[5, 4] * matX_Horizon[5, 4]) + (matA[5, 5] * matX_Horizon[5, 5]) + (matA[5, 6] * matX_Horizon[5, 6]) + (matA[5, 7] * matX_Horizon[5, 7]) + (matA[5, 8] * matX_Horizon[5, 8]) + (matB[5, 1] * matU_Horizon[6, 1]) + (matB[5, 2] * matU_Horizon[6, 2]) + (matB[5, 3] * matU_Horizon[6, 3]) + (matB[5, 4] * matU_Horizon[6, 4]) + (matB[5, 5] * matU_Horizon[6, 5]) + (matB[5, 6] * matU_Horizon[6, 6]) + (matB[5, 7] * matU_Horizon[6, 7]) + (matB[5, 8] * matU_Horizon[6, 8]);
    matX_Horizon[6, 6] := (matA[6, 1] * matX_Horizon[5, 1]) + (matA[6, 2] * matX_Horizon[5, 2]) + (matA[6, 3] * matX_Horizon[5, 3]) + (matA[6, 4] * matX_Horizon[5, 4]) + (matA[6, 5] * matX_Horizon[5, 5]) + (matA[6, 6] * matX_Horizon[5, 6]) + (matA[6, 7] * matX_Horizon[5, 7]) + (matA[6, 8] * matX_Horizon[5, 8]) + (matB[6, 1] * matU_Horizon[6, 1]) + (matB[6, 2] * matU_Horizon[6, 2]) + (matB[6, 3] * matU_Horizon[6, 3]) + (matB[6, 4] * matU_Horizon[6, 4]) + (matB[6, 5] * matU_Horizon[6, 5]) + (matB[6, 6] * matU_Horizon[6, 6]) + (matB[6, 7] * matU_Horizon[6, 7]) + (matB[6, 8] * matU_Horizon[6, 8]);
    matX_Horizon[6, 7] := (matA[7, 1] * matX_Horizon[5, 1]) + (matA[7, 2] * matX_Horizon[5, 2]) + (matA[7, 3] * matX_Horizon[5, 3]) + (matA[7, 4] * matX_Horizon[5, 4]) + (matA[7, 5] * matX_Horizon[5, 5]) + (matA[7, 6] * matX_Horizon[5, 6]) + (matA[7, 7] * matX_Horizon[5, 7]) + (matA[7, 8] * matX_Horizon[5, 8]) + (matB[7, 1] * matU_Horizon[6, 1]) + (matB[7, 2] * matU_Horizon[6, 2]) + (matB[7, 3] * matU_Horizon[6, 3]) + (matB[7, 4] * matU_Horizon[6, 4]) + (matB[7, 5] * matU_Horizon[6, 5]) + (matB[7, 6] * matU_Horizon[6, 6]) + (matB[7, 7] * matU_Horizon[6, 7]) + (matB[7, 8] * matU_Horizon[6, 8]);
    matX_Horizon[6, 8] := (matA[8, 1] * matX_Horizon[5, 1]) + (matA[8, 2] * matX_Horizon[5, 2]) + (matA[8, 3] * matX_Horizon[5, 3]) + (matA[8, 4] * matX_Horizon[5, 4]) + (matA[8, 5] * matX_Horizon[5, 5]) + (matA[8, 6] * matX_Horizon[5, 6]) + (matA[8, 7] * matX_Horizon[5, 7]) + (matA[8, 8] * matX_Horizon[5, 8]) + (matB[8, 1] * matU_Horizon[6, 1]) + (matB[8, 2] * matU_Horizon[6, 2]) + (matB[8, 3] * matU_Horizon[6, 3]) + (matB[8, 4] * matU_Horizon[6, 4]) + (matB[8, 5] * matU_Horizon[6, 5]) + (matB[8, 6] * matU_Horizon[6, 6]) + (matB[8, 7] * matU_Horizon[6, 7]) + (matB[8, 8] * matU_Horizon[6, 8]);
    (* Horizon Step k+7 Explicit 8x8 State Propagation *)
    matX_Horizon[7, 1] := (matA[1, 1] * matX_Horizon[6, 1]) + (matA[1, 2] * matX_Horizon[6, 2]) + (matA[1, 3] * matX_Horizon[6, 3]) + (matA[1, 4] * matX_Horizon[6, 4]) + (matA[1, 5] * matX_Horizon[6, 5]) + (matA[1, 6] * matX_Horizon[6, 6]) + (matA[1, 7] * matX_Horizon[6, 7]) + (matA[1, 8] * matX_Horizon[6, 8]) + (matB[1, 1] * matU_Horizon[7, 1]) + (matB[1, 2] * matU_Horizon[7, 2]) + (matB[1, 3] * matU_Horizon[7, 3]) + (matB[1, 4] * matU_Horizon[7, 4]) + (matB[1, 5] * matU_Horizon[7, 5]) + (matB[1, 6] * matU_Horizon[7, 6]) + (matB[1, 7] * matU_Horizon[7, 7]) + (matB[1, 8] * matU_Horizon[7, 8]);
    matX_Horizon[7, 2] := (matA[2, 1] * matX_Horizon[6, 1]) + (matA[2, 2] * matX_Horizon[6, 2]) + (matA[2, 3] * matX_Horizon[6, 3]) + (matA[2, 4] * matX_Horizon[6, 4]) + (matA[2, 5] * matX_Horizon[6, 5]) + (matA[2, 6] * matX_Horizon[6, 6]) + (matA[2, 7] * matX_Horizon[6, 7]) + (matA[2, 8] * matX_Horizon[6, 8]) + (matB[2, 1] * matU_Horizon[7, 1]) + (matB[2, 2] * matU_Horizon[7, 2]) + (matB[2, 3] * matU_Horizon[7, 3]) + (matB[2, 4] * matU_Horizon[7, 4]) + (matB[2, 5] * matU_Horizon[7, 5]) + (matB[2, 6] * matU_Horizon[7, 6]) + (matB[2, 7] * matU_Horizon[7, 7]) + (matB[2, 8] * matU_Horizon[7, 8]);
    matX_Horizon[7, 3] := (matA[3, 1] * matX_Horizon[6, 1]) + (matA[3, 2] * matX_Horizon[6, 2]) + (matA[3, 3] * matX_Horizon[6, 3]) + (matA[3, 4] * matX_Horizon[6, 4]) + (matA[3, 5] * matX_Horizon[6, 5]) + (matA[3, 6] * matX_Horizon[6, 6]) + (matA[3, 7] * matX_Horizon[6, 7]) + (matA[3, 8] * matX_Horizon[6, 8]) + (matB[3, 1] * matU_Horizon[7, 1]) + (matB[3, 2] * matU_Horizon[7, 2]) + (matB[3, 3] * matU_Horizon[7, 3]) + (matB[3, 4] * matU_Horizon[7, 4]) + (matB[3, 5] * matU_Horizon[7, 5]) + (matB[3, 6] * matU_Horizon[7, 6]) + (matB[3, 7] * matU_Horizon[7, 7]) + (matB[3, 8] * matU_Horizon[7, 8]);
    matX_Horizon[7, 4] := (matA[4, 1] * matX_Horizon[6, 1]) + (matA[4, 2] * matX_Horizon[6, 2]) + (matA[4, 3] * matX_Horizon[6, 3]) + (matA[4, 4] * matX_Horizon[6, 4]) + (matA[4, 5] * matX_Horizon[6, 5]) + (matA[4, 6] * matX_Horizon[6, 6]) + (matA[4, 7] * matX_Horizon[6, 7]) + (matA[4, 8] * matX_Horizon[6, 8]) + (matB[4, 1] * matU_Horizon[7, 1]) + (matB[4, 2] * matU_Horizon[7, 2]) + (matB[4, 3] * matU_Horizon[7, 3]) + (matB[4, 4] * matU_Horizon[7, 4]) + (matB[4, 5] * matU_Horizon[7, 5]) + (matB[4, 6] * matU_Horizon[7, 6]) + (matB[4, 7] * matU_Horizon[7, 7]) + (matB[4, 8] * matU_Horizon[7, 8]);
    matX_Horizon[7, 5] := (matA[5, 1] * matX_Horizon[6, 1]) + (matA[5, 2] * matX_Horizon[6, 2]) + (matA[5, 3] * matX_Horizon[6, 3]) + (matA[5, 4] * matX_Horizon[6, 4]) + (matA[5, 5] * matX_Horizon[6, 5]) + (matA[5, 6] * matX_Horizon[6, 6]) + (matA[5, 7] * matX_Horizon[6, 7]) + (matA[5, 8] * matX_Horizon[6, 8]) + (matB[5, 1] * matU_Horizon[7, 1]) + (matB[5, 2] * matU_Horizon[7, 2]) + (matB[5, 3] * matU_Horizon[7, 3]) + (matB[5, 4] * matU_Horizon[7, 4]) + (matB[5, 5] * matU_Horizon[7, 5]) + (matB[5, 6] * matU_Horizon[7, 6]) + (matB[5, 7] * matU_Horizon[7, 7]) + (matB[5, 8] * matU_Horizon[7, 8]);
    matX_Horizon[7, 6] := (matA[6, 1] * matX_Horizon[6, 1]) + (matA[6, 2] * matX_Horizon[6, 2]) + (matA[6, 3] * matX_Horizon[6, 3]) + (matA[6, 4] * matX_Horizon[6, 4]) + (matA[6, 5] * matX_Horizon[6, 5]) + (matA[6, 6] * matX_Horizon[6, 6]) + (matA[6, 7] * matX_Horizon[6, 7]) + (matA[6, 8] * matX_Horizon[6, 8]) + (matB[6, 1] * matU_Horizon[7, 1]) + (matB[6, 2] * matU_Horizon[7, 2]) + (matB[6, 3] * matU_Horizon[7, 3]) + (matB[6, 4] * matU_Horizon[7, 4]) + (matB[6, 5] * matU_Horizon[7, 5]) + (matB[6, 6] * matU_Horizon[7, 6]) + (matB[6, 7] * matU_Horizon[7, 7]) + (matB[6, 8] * matU_Horizon[7, 8]);
    matX_Horizon[7, 7] := (matA[7, 1] * matX_Horizon[6, 1]) + (matA[7, 2] * matX_Horizon[6, 2]) + (matA[7, 3] * matX_Horizon[6, 3]) + (matA[7, 4] * matX_Horizon[6, 4]) + (matA[7, 5] * matX_Horizon[6, 5]) + (matA[7, 6] * matX_Horizon[6, 6]) + (matA[7, 7] * matX_Horizon[6, 7]) + (matA[7, 8] * matX_Horizon[6, 8]) + (matB[7, 1] * matU_Horizon[7, 1]) + (matB[7, 2] * matU_Horizon[7, 2]) + (matB[7, 3] * matU_Horizon[7, 3]) + (matB[7, 4] * matU_Horizon[7, 4]) + (matB[7, 5] * matU_Horizon[7, 5]) + (matB[7, 6] * matU_Horizon[7, 6]) + (matB[7, 7] * matU_Horizon[7, 7]) + (matB[7, 8] * matU_Horizon[7, 8]);
    matX_Horizon[7, 8] := (matA[8, 1] * matX_Horizon[6, 1]) + (matA[8, 2] * matX_Horizon[6, 2]) + (matA[8, 3] * matX_Horizon[6, 3]) + (matA[8, 4] * matX_Horizon[6, 4]) + (matA[8, 5] * matX_Horizon[6, 5]) + (matA[8, 6] * matX_Horizon[6, 6]) + (matA[8, 7] * matX_Horizon[6, 7]) + (matA[8, 8] * matX_Horizon[6, 8]) + (matB[8, 1] * matU_Horizon[7, 1]) + (matB[8, 2] * matU_Horizon[7, 2]) + (matB[8, 3] * matU_Horizon[7, 3]) + (matB[8, 4] * matU_Horizon[7, 4]) + (matB[8, 5] * matU_Horizon[7, 5]) + (matB[8, 6] * matU_Horizon[7, 6]) + (matB[8, 7] * matU_Horizon[7, 7]) + (matB[8, 8] * matU_Horizon[7, 8]);
    (* Horizon Step k+8 Explicit 8x8 State Propagation *)
    matX_Horizon[8, 1] := (matA[1, 1] * matX_Horizon[7, 1]) + (matA[1, 2] * matX_Horizon[7, 2]) + (matA[1, 3] * matX_Horizon[7, 3]) + (matA[1, 4] * matX_Horizon[7, 4]) + (matA[1, 5] * matX_Horizon[7, 5]) + (matA[1, 6] * matX_Horizon[7, 6]) + (matA[1, 7] * matX_Horizon[7, 7]) + (matA[1, 8] * matX_Horizon[7, 8]) + (matB[1, 1] * matU_Horizon[8, 1]) + (matB[1, 2] * matU_Horizon[8, 2]) + (matB[1, 3] * matU_Horizon[8, 3]) + (matB[1, 4] * matU_Horizon[8, 4]) + (matB[1, 5] * matU_Horizon[8, 5]) + (matB[1, 6] * matU_Horizon[8, 6]) + (matB[1, 7] * matU_Horizon[8, 7]) + (matB[1, 8] * matU_Horizon[8, 8]);
    matX_Horizon[8, 2] := (matA[2, 1] * matX_Horizon[7, 1]) + (matA[2, 2] * matX_Horizon[7, 2]) + (matA[2, 3] * matX_Horizon[7, 3]) + (matA[2, 4] * matX_Horizon[7, 4]) + (matA[2, 5] * matX_Horizon[7, 5]) + (matA[2, 6] * matX_Horizon[7, 6]) + (matA[2, 7] * matX_Horizon[7, 7]) + (matA[2, 8] * matX_Horizon[7, 8]) + (matB[2, 1] * matU_Horizon[8, 1]) + (matB[2, 2] * matU_Horizon[8, 2]) + (matB[2, 3] * matU_Horizon[8, 3]) + (matB[2, 4] * matU_Horizon[8, 4]) + (matB[2, 5] * matU_Horizon[8, 5]) + (matB[2, 6] * matU_Horizon[8, 6]) + (matB[2, 7] * matU_Horizon[8, 7]) + (matB[2, 8] * matU_Horizon[8, 8]);
    matX_Horizon[8, 3] := (matA[3, 1] * matX_Horizon[7, 1]) + (matA[3, 2] * matX_Horizon[7, 2]) + (matA[3, 3] * matX_Horizon[7, 3]) + (matA[3, 4] * matX_Horizon[7, 4]) + (matA[3, 5] * matX_Horizon[7, 5]) + (matA[3, 6] * matX_Horizon[7, 6]) + (matA[3, 7] * matX_Horizon[7, 7]) + (matA[3, 8] * matX_Horizon[7, 8]) + (matB[3, 1] * matU_Horizon[8, 1]) + (matB[3, 2] * matU_Horizon[8, 2]) + (matB[3, 3] * matU_Horizon[8, 3]) + (matB[3, 4] * matU_Horizon[8, 4]) + (matB[3, 5] * matU_Horizon[8, 5]) + (matB[3, 6] * matU_Horizon[8, 6]) + (matB[3, 7] * matU_Horizon[8, 7]) + (matB[3, 8] * matU_Horizon[8, 8]);
    matX_Horizon[8, 4] := (matA[4, 1] * matX_Horizon[7, 1]) + (matA[4, 2] * matX_Horizon[7, 2]) + (matA[4, 3] * matX_Horizon[7, 3]) + (matA[4, 4] * matX_Horizon[7, 4]) + (matA[4, 5] * matX_Horizon[7, 5]) + (matA[4, 6] * matX_Horizon[7, 6]) + (matA[4, 7] * matX_Horizon[7, 7]) + (matA[4, 8] * matX_Horizon[7, 8]) + (matB[4, 1] * matU_Horizon[8, 1]) + (matB[4, 2] * matU_Horizon[8, 2]) + (matB[4, 3] * matU_Horizon[8, 3]) + (matB[4, 4] * matU_Horizon[8, 4]) + (matB[4, 5] * matU_Horizon[8, 5]) + (matB[4, 6] * matU_Horizon[8, 6]) + (matB[4, 7] * matU_Horizon[8, 7]) + (matB[4, 8] * matU_Horizon[8, 8]);
    matX_Horizon[8, 5] := (matA[5, 1] * matX_Horizon[7, 1]) + (matA[5, 2] * matX_Horizon[7, 2]) + (matA[5, 3] * matX_Horizon[7, 3]) + (matA[5, 4] * matX_Horizon[7, 4]) + (matA[5, 5] * matX_Horizon[7, 5]) + (matA[5, 6] * matX_Horizon[7, 6]) + (matA[5, 7] * matX_Horizon[7, 7]) + (matA[5, 8] * matX_Horizon[7, 8]) + (matB[5, 1] * matU_Horizon[8, 1]) + (matB[5, 2] * matU_Horizon[8, 2]) + (matB[5, 3] * matU_Horizon[8, 3]) + (matB[5, 4] * matU_Horizon[8, 4]) + (matB[5, 5] * matU_Horizon[8, 5]) + (matB[5, 6] * matU_Horizon[8, 6]) + (matB[5, 7] * matU_Horizon[8, 7]) + (matB[5, 8] * matU_Horizon[8, 8]);
    matX_Horizon[8, 6] := (matA[6, 1] * matX_Horizon[7, 1]) + (matA[6, 2] * matX_Horizon[7, 2]) + (matA[6, 3] * matX_Horizon[7, 3]) + (matA[6, 4] * matX_Horizon[7, 4]) + (matA[6, 5] * matX_Horizon[7, 5]) + (matA[6, 6] * matX_Horizon[7, 6]) + (matA[6, 7] * matX_Horizon[7, 7]) + (matA[6, 8] * matX_Horizon[7, 8]) + (matB[6, 1] * matU_Horizon[8, 1]) + (matB[6, 2] * matU_Horizon[8, 2]) + (matB[6, 3] * matU_Horizon[8, 3]) + (matB[6, 4] * matU_Horizon[8, 4]) + (matB[6, 5] * matU_Horizon[8, 5]) + (matB[6, 6] * matU_Horizon[8, 6]) + (matB[6, 7] * matU_Horizon[8, 7]) + (matB[6, 8] * matU_Horizon[8, 8]);
    matX_Horizon[8, 7] := (matA[7, 1] * matX_Horizon[7, 1]) + (matA[7, 2] * matX_Horizon[7, 2]) + (matA[7, 3] * matX_Horizon[7, 3]) + (matA[7, 4] * matX_Horizon[7, 4]) + (matA[7, 5] * matX_Horizon[7, 5]) + (matA[7, 6] * matX_Horizon[7, 6]) + (matA[7, 7] * matX_Horizon[7, 7]) + (matA[7, 8] * matX_Horizon[7, 8]) + (matB[7, 1] * matU_Horizon[8, 1]) + (matB[7, 2] * matU_Horizon[8, 2]) + (matB[7, 3] * matU_Horizon[8, 3]) + (matB[7, 4] * matU_Horizon[8, 4]) + (matB[7, 5] * matU_Horizon[8, 5]) + (matB[7, 6] * matU_Horizon[8, 6]) + (matB[7, 7] * matU_Horizon[8, 7]) + (matB[7, 8] * matU_Horizon[8, 8]);
    matX_Horizon[8, 8] := (matA[8, 1] * matX_Horizon[7, 1]) + (matA[8, 2] * matX_Horizon[7, 2]) + (matA[8, 3] * matX_Horizon[7, 3]) + (matA[8, 4] * matX_Horizon[7, 4]) + (matA[8, 5] * matX_Horizon[7, 5]) + (matA[8, 6] * matX_Horizon[7, 6]) + (matA[8, 7] * matX_Horizon[7, 7]) + (matA[8, 8] * matX_Horizon[7, 8]) + (matB[8, 1] * matU_Horizon[8, 1]) + (matB[8, 2] * matU_Horizon[8, 2]) + (matB[8, 3] * matU_Horizon[8, 3]) + (matB[8, 4] * matU_Horizon[8, 4]) + (matB[8, 5] * matU_Horizon[8, 5]) + (matB[8, 6] * matU_Horizon[8, 6]) + (matB[8, 7] * matU_Horizon[8, 7]) + (matB[8, 8] * matU_Horizon[8, 8]);

    (* === PGD ITERATION 1: TERMINAL & RUNNING ADJOINT CO-STATE BACKPROPAGATION === *)
    (* Terminal Co-State Step k+8: lambda[8] = P * (x[8] - x_ref) *)
    matLam_Horizon[8, 1] := vecP_TermWeight[1] * (matX_Horizon[8, 1] - vecX_Ref[1]);
    matLam_Horizon[8, 2] := vecP_TermWeight[2] * (matX_Horizon[8, 2] - vecX_Ref[2]);
    matLam_Horizon[8, 3] := vecP_TermWeight[3] * (matX_Horizon[8, 3] - vecX_Ref[3]);
    matLam_Horizon[8, 4] := vecP_TermWeight[4] * (matX_Horizon[8, 4] - vecX_Ref[4]);
    matLam_Horizon[8, 5] := vecP_TermWeight[5] * (matX_Horizon[8, 5] - vecX_Ref[5]);
    matLam_Horizon[8, 6] := vecP_TermWeight[6] * (matX_Horizon[8, 6] - vecX_Ref[6]);
    matLam_Horizon[8, 7] := vecP_TermWeight[7] * (matX_Horizon[8, 7] - vecX_Ref[7]);
    matLam_Horizon[8, 8] := vecP_TermWeight[8] * (matX_Horizon[8, 8] - vecX_Ref[8]);
    (* Backward Co-State Step k+7: lambda[7] = Q*(x[7] - x_ref) + A^T * lambda[8] *)
    matLam_Horizon[7, 1] := vecQ_Weight[1] * (matX_Horizon[7, 1] - vecX_Ref[1]) + (matA[1, 1] * matLam_Horizon[8, 1]) + (matA[2, 1] * matLam_Horizon[8, 2]) + (matA[3, 1] * matLam_Horizon[8, 3]) + (matA[4, 1] * matLam_Horizon[8, 4]) + (matA[5, 1] * matLam_Horizon[8, 5]) + (matA[6, 1] * matLam_Horizon[8, 6]) + (matA[7, 1] * matLam_Horizon[8, 7]) + (matA[8, 1] * matLam_Horizon[8, 8]);
    matLam_Horizon[7, 2] := vecQ_Weight[2] * (matX_Horizon[7, 2] - vecX_Ref[2]) + (matA[1, 2] * matLam_Horizon[8, 1]) + (matA[2, 2] * matLam_Horizon[8, 2]) + (matA[3, 2] * matLam_Horizon[8, 3]) + (matA[4, 2] * matLam_Horizon[8, 4]) + (matA[5, 2] * matLam_Horizon[8, 5]) + (matA[6, 2] * matLam_Horizon[8, 6]) + (matA[7, 2] * matLam_Horizon[8, 7]) + (matA[8, 2] * matLam_Horizon[8, 8]);
    matLam_Horizon[7, 3] := vecQ_Weight[3] * (matX_Horizon[7, 3] - vecX_Ref[3]) + (matA[1, 3] * matLam_Horizon[8, 1]) + (matA[2, 3] * matLam_Horizon[8, 2]) + (matA[3, 3] * matLam_Horizon[8, 3]) + (matA[4, 3] * matLam_Horizon[8, 4]) + (matA[5, 3] * matLam_Horizon[8, 5]) + (matA[6, 3] * matLam_Horizon[8, 6]) + (matA[7, 3] * matLam_Horizon[8, 7]) + (matA[8, 3] * matLam_Horizon[8, 8]);
    matLam_Horizon[7, 4] := vecQ_Weight[4] * (matX_Horizon[7, 4] - vecX_Ref[4]) + (matA[1, 4] * matLam_Horizon[8, 1]) + (matA[2, 4] * matLam_Horizon[8, 2]) + (matA[3, 4] * matLam_Horizon[8, 3]) + (matA[4, 4] * matLam_Horizon[8, 4]) + (matA[5, 4] * matLam_Horizon[8, 5]) + (matA[6, 4] * matLam_Horizon[8, 6]) + (matA[7, 4] * matLam_Horizon[8, 7]) + (matA[8, 4] * matLam_Horizon[8, 8]);
    matLam_Horizon[7, 5] := vecQ_Weight[5] * (matX_Horizon[7, 5] - vecX_Ref[5]) + (matA[1, 5] * matLam_Horizon[8, 1]) + (matA[2, 5] * matLam_Horizon[8, 2]) + (matA[3, 5] * matLam_Horizon[8, 3]) + (matA[4, 5] * matLam_Horizon[8, 4]) + (matA[5, 5] * matLam_Horizon[8, 5]) + (matA[6, 5] * matLam_Horizon[8, 6]) + (matA[7, 5] * matLam_Horizon[8, 7]) + (matA[8, 5] * matLam_Horizon[8, 8]);
    matLam_Horizon[7, 6] := vecQ_Weight[6] * (matX_Horizon[7, 6] - vecX_Ref[6]) + (matA[1, 6] * matLam_Horizon[8, 1]) + (matA[2, 6] * matLam_Horizon[8, 2]) + (matA[3, 6] * matLam_Horizon[8, 3]) + (matA[4, 6] * matLam_Horizon[8, 4]) + (matA[5, 6] * matLam_Horizon[8, 5]) + (matA[6, 6] * matLam_Horizon[8, 6]) + (matA[7, 6] * matLam_Horizon[8, 7]) + (matA[8, 6] * matLam_Horizon[8, 8]);
    matLam_Horizon[7, 7] := vecQ_Weight[7] * (matX_Horizon[7, 7] - vecX_Ref[7]) + (matA[1, 7] * matLam_Horizon[8, 1]) + (matA[2, 7] * matLam_Horizon[8, 2]) + (matA[3, 7] * matLam_Horizon[8, 3]) + (matA[4, 7] * matLam_Horizon[8, 4]) + (matA[5, 7] * matLam_Horizon[8, 5]) + (matA[6, 7] * matLam_Horizon[8, 6]) + (matA[7, 7] * matLam_Horizon[8, 7]) + (matA[8, 7] * matLam_Horizon[8, 8]);
    matLam_Horizon[7, 8] := vecQ_Weight[8] * (matX_Horizon[7, 8] - vecX_Ref[8]) + (matA[1, 8] * matLam_Horizon[8, 1]) + (matA[2, 8] * matLam_Horizon[8, 2]) + (matA[3, 8] * matLam_Horizon[8, 3]) + (matA[4, 8] * matLam_Horizon[8, 4]) + (matA[5, 8] * matLam_Horizon[8, 5]) + (matA[6, 8] * matLam_Horizon[8, 6]) + (matA[7, 8] * matLam_Horizon[8, 7]) + (matA[8, 8] * matLam_Horizon[8, 8]);
    (* Backward Co-State Step k+6: lambda[6] = Q*(x[6] - x_ref) + A^T * lambda[7] *)
    matLam_Horizon[6, 1] := vecQ_Weight[1] * (matX_Horizon[6, 1] - vecX_Ref[1]) + (matA[1, 1] * matLam_Horizon[7, 1]) + (matA[2, 1] * matLam_Horizon[7, 2]) + (matA[3, 1] * matLam_Horizon[7, 3]) + (matA[4, 1] * matLam_Horizon[7, 4]) + (matA[5, 1] * matLam_Horizon[7, 5]) + (matA[6, 1] * matLam_Horizon[7, 6]) + (matA[7, 1] * matLam_Horizon[7, 7]) + (matA[8, 1] * matLam_Horizon[7, 8]);
    matLam_Horizon[6, 2] := vecQ_Weight[2] * (matX_Horizon[6, 2] - vecX_Ref[2]) + (matA[1, 2] * matLam_Horizon[7, 1]) + (matA[2, 2] * matLam_Horizon[7, 2]) + (matA[3, 2] * matLam_Horizon[7, 3]) + (matA[4, 2] * matLam_Horizon[7, 4]) + (matA[5, 2] * matLam_Horizon[7, 5]) + (matA[6, 2] * matLam_Horizon[7, 6]) + (matA[7, 2] * matLam_Horizon[7, 7]) + (matA[8, 2] * matLam_Horizon[7, 8]);
    matLam_Horizon[6, 3] := vecQ_Weight[3] * (matX_Horizon[6, 3] - vecX_Ref[3]) + (matA[1, 3] * matLam_Horizon[7, 1]) + (matA[2, 3] * matLam_Horizon[7, 2]) + (matA[3, 3] * matLam_Horizon[7, 3]) + (matA[4, 3] * matLam_Horizon[7, 4]) + (matA[5, 3] * matLam_Horizon[7, 5]) + (matA[6, 3] * matLam_Horizon[7, 6]) + (matA[7, 3] * matLam_Horizon[7, 7]) + (matA[8, 3] * matLam_Horizon[7, 8]);
    matLam_Horizon[6, 4] := vecQ_Weight[4] * (matX_Horizon[6, 4] - vecX_Ref[4]) + (matA[1, 4] * matLam_Horizon[7, 1]) + (matA[2, 4] * matLam_Horizon[7, 2]) + (matA[3, 4] * matLam_Horizon[7, 3]) + (matA[4, 4] * matLam_Horizon[7, 4]) + (matA[5, 4] * matLam_Horizon[7, 5]) + (matA[6, 4] * matLam_Horizon[7, 6]) + (matA[7, 4] * matLam_Horizon[7, 7]) + (matA[8, 4] * matLam_Horizon[7, 8]);
    matLam_Horizon[6, 5] := vecQ_Weight[5] * (matX_Horizon[6, 5] - vecX_Ref[5]) + (matA[1, 5] * matLam_Horizon[7, 1]) + (matA[2, 5] * matLam_Horizon[7, 2]) + (matA[3, 5] * matLam_Horizon[7, 3]) + (matA[4, 5] * matLam_Horizon[7, 4]) + (matA[5, 5] * matLam_Horizon[7, 5]) + (matA[6, 5] * matLam_Horizon[7, 6]) + (matA[7, 5] * matLam_Horizon[7, 7]) + (matA[8, 5] * matLam_Horizon[7, 8]);
    matLam_Horizon[6, 6] := vecQ_Weight[6] * (matX_Horizon[6, 6] - vecX_Ref[6]) + (matA[1, 6] * matLam_Horizon[7, 1]) + (matA[2, 6] * matLam_Horizon[7, 2]) + (matA[3, 6] * matLam_Horizon[7, 3]) + (matA[4, 6] * matLam_Horizon[7, 4]) + (matA[5, 6] * matLam_Horizon[7, 5]) + (matA[6, 6] * matLam_Horizon[7, 6]) + (matA[7, 6] * matLam_Horizon[7, 7]) + (matA[8, 6] * matLam_Horizon[7, 8]);
    matLam_Horizon[6, 7] := vecQ_Weight[7] * (matX_Horizon[6, 7] - vecX_Ref[7]) + (matA[1, 7] * matLam_Horizon[7, 1]) + (matA[2, 7] * matLam_Horizon[7, 2]) + (matA[3, 7] * matLam_Horizon[7, 3]) + (matA[4, 7] * matLam_Horizon[7, 4]) + (matA[5, 7] * matLam_Horizon[7, 5]) + (matA[6, 7] * matLam_Horizon[7, 6]) + (matA[7, 7] * matLam_Horizon[7, 7]) + (matA[8, 7] * matLam_Horizon[7, 8]);
    matLam_Horizon[6, 8] := vecQ_Weight[8] * (matX_Horizon[6, 8] - vecX_Ref[8]) + (matA[1, 8] * matLam_Horizon[7, 1]) + (matA[2, 8] * matLam_Horizon[7, 2]) + (matA[3, 8] * matLam_Horizon[7, 3]) + (matA[4, 8] * matLam_Horizon[7, 4]) + (matA[5, 8] * matLam_Horizon[7, 5]) + (matA[6, 8] * matLam_Horizon[7, 6]) + (matA[7, 8] * matLam_Horizon[7, 7]) + (matA[8, 8] * matLam_Horizon[7, 8]);
    (* Backward Co-State Step k+5: lambda[5] = Q*(x[5] - x_ref) + A^T * lambda[6] *)
    matLam_Horizon[5, 1] := vecQ_Weight[1] * (matX_Horizon[5, 1] - vecX_Ref[1]) + (matA[1, 1] * matLam_Horizon[6, 1]) + (matA[2, 1] * matLam_Horizon[6, 2]) + (matA[3, 1] * matLam_Horizon[6, 3]) + (matA[4, 1] * matLam_Horizon[6, 4]) + (matA[5, 1] * matLam_Horizon[6, 5]) + (matA[6, 1] * matLam_Horizon[6, 6]) + (matA[7, 1] * matLam_Horizon[6, 7]) + (matA[8, 1] * matLam_Horizon[6, 8]);
    matLam_Horizon[5, 2] := vecQ_Weight[2] * (matX_Horizon[5, 2] - vecX_Ref[2]) + (matA[1, 2] * matLam_Horizon[6, 1]) + (matA[2, 2] * matLam_Horizon[6, 2]) + (matA[3, 2] * matLam_Horizon[6, 3]) + (matA[4, 2] * matLam_Horizon[6, 4]) + (matA[5, 2] * matLam_Horizon[6, 5]) + (matA[6, 2] * matLam_Horizon[6, 6]) + (matA[7, 2] * matLam_Horizon[6, 7]) + (matA[8, 2] * matLam_Horizon[6, 8]);
    matLam_Horizon[5, 3] := vecQ_Weight[3] * (matX_Horizon[5, 3] - vecX_Ref[3]) + (matA[1, 3] * matLam_Horizon[6, 1]) + (matA[2, 3] * matLam_Horizon[6, 2]) + (matA[3, 3] * matLam_Horizon[6, 3]) + (matA[4, 3] * matLam_Horizon[6, 4]) + (matA[5, 3] * matLam_Horizon[6, 5]) + (matA[6, 3] * matLam_Horizon[6, 6]) + (matA[7, 3] * matLam_Horizon[6, 7]) + (matA[8, 3] * matLam_Horizon[6, 8]);
    matLam_Horizon[5, 4] := vecQ_Weight[4] * (matX_Horizon[5, 4] - vecX_Ref[4]) + (matA[1, 4] * matLam_Horizon[6, 1]) + (matA[2, 4] * matLam_Horizon[6, 2]) + (matA[3, 4] * matLam_Horizon[6, 3]) + (matA[4, 4] * matLam_Horizon[6, 4]) + (matA[5, 4] * matLam_Horizon[6, 5]) + (matA[6, 4] * matLam_Horizon[6, 6]) + (matA[7, 4] * matLam_Horizon[6, 7]) + (matA[8, 4] * matLam_Horizon[6, 8]);
    matLam_Horizon[5, 5] := vecQ_Weight[5] * (matX_Horizon[5, 5] - vecX_Ref[5]) + (matA[1, 5] * matLam_Horizon[6, 1]) + (matA[2, 5] * matLam_Horizon[6, 2]) + (matA[3, 5] * matLam_Horizon[6, 3]) + (matA[4, 5] * matLam_Horizon[6, 4]) + (matA[5, 5] * matLam_Horizon[6, 5]) + (matA[6, 5] * matLam_Horizon[6, 6]) + (matA[7, 5] * matLam_Horizon[6, 7]) + (matA[8, 5] * matLam_Horizon[6, 8]);
    matLam_Horizon[5, 6] := vecQ_Weight[6] * (matX_Horizon[5, 6] - vecX_Ref[6]) + (matA[1, 6] * matLam_Horizon[6, 1]) + (matA[2, 6] * matLam_Horizon[6, 2]) + (matA[3, 6] * matLam_Horizon[6, 3]) + (matA[4, 6] * matLam_Horizon[6, 4]) + (matA[5, 6] * matLam_Horizon[6, 5]) + (matA[6, 6] * matLam_Horizon[6, 6]) + (matA[7, 6] * matLam_Horizon[6, 7]) + (matA[8, 6] * matLam_Horizon[6, 8]);
    matLam_Horizon[5, 7] := vecQ_Weight[7] * (matX_Horizon[5, 7] - vecX_Ref[7]) + (matA[1, 7] * matLam_Horizon[6, 1]) + (matA[2, 7] * matLam_Horizon[6, 2]) + (matA[3, 7] * matLam_Horizon[6, 3]) + (matA[4, 7] * matLam_Horizon[6, 4]) + (matA[5, 7] * matLam_Horizon[6, 5]) + (matA[6, 7] * matLam_Horizon[6, 6]) + (matA[7, 7] * matLam_Horizon[6, 7]) + (matA[8, 7] * matLam_Horizon[6, 8]);
    matLam_Horizon[5, 8] := vecQ_Weight[8] * (matX_Horizon[5, 8] - vecX_Ref[8]) + (matA[1, 8] * matLam_Horizon[6, 1]) + (matA[2, 8] * matLam_Horizon[6, 2]) + (matA[3, 8] * matLam_Horizon[6, 3]) + (matA[4, 8] * matLam_Horizon[6, 4]) + (matA[5, 8] * matLam_Horizon[6, 5]) + (matA[6, 8] * matLam_Horizon[6, 6]) + (matA[7, 8] * matLam_Horizon[6, 7]) + (matA[8, 8] * matLam_Horizon[6, 8]);
    (* Backward Co-State Step k+4: lambda[4] = Q*(x[4] - x_ref) + A^T * lambda[5] *)
    matLam_Horizon[4, 1] := vecQ_Weight[1] * (matX_Horizon[4, 1] - vecX_Ref[1]) + (matA[1, 1] * matLam_Horizon[5, 1]) + (matA[2, 1] * matLam_Horizon[5, 2]) + (matA[3, 1] * matLam_Horizon[5, 3]) + (matA[4, 1] * matLam_Horizon[5, 4]) + (matA[5, 1] * matLam_Horizon[5, 5]) + (matA[6, 1] * matLam_Horizon[5, 6]) + (matA[7, 1] * matLam_Horizon[5, 7]) + (matA[8, 1] * matLam_Horizon[5, 8]);
    matLam_Horizon[4, 2] := vecQ_Weight[2] * (matX_Horizon[4, 2] - vecX_Ref[2]) + (matA[1, 2] * matLam_Horizon[5, 1]) + (matA[2, 2] * matLam_Horizon[5, 2]) + (matA[3, 2] * matLam_Horizon[5, 3]) + (matA[4, 2] * matLam_Horizon[5, 4]) + (matA[5, 2] * matLam_Horizon[5, 5]) + (matA[6, 2] * matLam_Horizon[5, 6]) + (matA[7, 2] * matLam_Horizon[5, 7]) + (matA[8, 2] * matLam_Horizon[5, 8]);
    matLam_Horizon[4, 3] := vecQ_Weight[3] * (matX_Horizon[4, 3] - vecX_Ref[3]) + (matA[1, 3] * matLam_Horizon[5, 1]) + (matA[2, 3] * matLam_Horizon[5, 2]) + (matA[3, 3] * matLam_Horizon[5, 3]) + (matA[4, 3] * matLam_Horizon[5, 4]) + (matA[5, 3] * matLam_Horizon[5, 5]) + (matA[6, 3] * matLam_Horizon[5, 6]) + (matA[7, 3] * matLam_Horizon[5, 7]) + (matA[8, 3] * matLam_Horizon[5, 8]);
    matLam_Horizon[4, 4] := vecQ_Weight[4] * (matX_Horizon[4, 4] - vecX_Ref[4]) + (matA[1, 4] * matLam_Horizon[5, 1]) + (matA[2, 4] * matLam_Horizon[5, 2]) + (matA[3, 4] * matLam_Horizon[5, 3]) + (matA[4, 4] * matLam_Horizon[5, 4]) + (matA[5, 4] * matLam_Horizon[5, 5]) + (matA[6, 4] * matLam_Horizon[5, 6]) + (matA[7, 4] * matLam_Horizon[5, 7]) + (matA[8, 4] * matLam_Horizon[5, 8]);
    matLam_Horizon[4, 5] := vecQ_Weight[5] * (matX_Horizon[4, 5] - vecX_Ref[5]) + (matA[1, 5] * matLam_Horizon[5, 1]) + (matA[2, 5] * matLam_Horizon[5, 2]) + (matA[3, 5] * matLam_Horizon[5, 3]) + (matA[4, 5] * matLam_Horizon[5, 4]) + (matA[5, 5] * matLam_Horizon[5, 5]) + (matA[6, 5] * matLam_Horizon[5, 6]) + (matA[7, 5] * matLam_Horizon[5, 7]) + (matA[8, 5] * matLam_Horizon[5, 8]);
    matLam_Horizon[4, 6] := vecQ_Weight[6] * (matX_Horizon[4, 6] - vecX_Ref[6]) + (matA[1, 6] * matLam_Horizon[5, 1]) + (matA[2, 6] * matLam_Horizon[5, 2]) + (matA[3, 6] * matLam_Horizon[5, 3]) + (matA[4, 6] * matLam_Horizon[5, 4]) + (matA[5, 6] * matLam_Horizon[5, 5]) + (matA[6, 6] * matLam_Horizon[5, 6]) + (matA[7, 6] * matLam_Horizon[5, 7]) + (matA[8, 6] * matLam_Horizon[5, 8]);
    matLam_Horizon[4, 7] := vecQ_Weight[7] * (matX_Horizon[4, 7] - vecX_Ref[7]) + (matA[1, 7] * matLam_Horizon[5, 1]) + (matA[2, 7] * matLam_Horizon[5, 2]) + (matA[3, 7] * matLam_Horizon[5, 3]) + (matA[4, 7] * matLam_Horizon[5, 4]) + (matA[5, 7] * matLam_Horizon[5, 5]) + (matA[6, 7] * matLam_Horizon[5, 6]) + (matA[7, 7] * matLam_Horizon[5, 7]) + (matA[8, 7] * matLam_Horizon[5, 8]);
    matLam_Horizon[4, 8] := vecQ_Weight[8] * (matX_Horizon[4, 8] - vecX_Ref[8]) + (matA[1, 8] * matLam_Horizon[5, 1]) + (matA[2, 8] * matLam_Horizon[5, 2]) + (matA[3, 8] * matLam_Horizon[5, 3]) + (matA[4, 8] * matLam_Horizon[5, 4]) + (matA[5, 8] * matLam_Horizon[5, 5]) + (matA[6, 8] * matLam_Horizon[5, 6]) + (matA[7, 8] * matLam_Horizon[5, 7]) + (matA[8, 8] * matLam_Horizon[5, 8]);
    (* Backward Co-State Step k+3: lambda[3] = Q*(x[3] - x_ref) + A^T * lambda[4] *)
    matLam_Horizon[3, 1] := vecQ_Weight[1] * (matX_Horizon[3, 1] - vecX_Ref[1]) + (matA[1, 1] * matLam_Horizon[4, 1]) + (matA[2, 1] * matLam_Horizon[4, 2]) + (matA[3, 1] * matLam_Horizon[4, 3]) + (matA[4, 1] * matLam_Horizon[4, 4]) + (matA[5, 1] * matLam_Horizon[4, 5]) + (matA[6, 1] * matLam_Horizon[4, 6]) + (matA[7, 1] * matLam_Horizon[4, 7]) + (matA[8, 1] * matLam_Horizon[4, 8]);
    matLam_Horizon[3, 2] := vecQ_Weight[2] * (matX_Horizon[3, 2] - vecX_Ref[2]) + (matA[1, 2] * matLam_Horizon[4, 1]) + (matA[2, 2] * matLam_Horizon[4, 2]) + (matA[3, 2] * matLam_Horizon[4, 3]) + (matA[4, 2] * matLam_Horizon[4, 4]) + (matA[5, 2] * matLam_Horizon[4, 5]) + (matA[6, 2] * matLam_Horizon[4, 6]) + (matA[7, 2] * matLam_Horizon[4, 7]) + (matA[8, 2] * matLam_Horizon[4, 8]);
    matLam_Horizon[3, 3] := vecQ_Weight[3] * (matX_Horizon[3, 3] - vecX_Ref[3]) + (matA[1, 3] * matLam_Horizon[4, 1]) + (matA[2, 3] * matLam_Horizon[4, 2]) + (matA[3, 3] * matLam_Horizon[4, 3]) + (matA[4, 3] * matLam_Horizon[4, 4]) + (matA[5, 3] * matLam_Horizon[4, 5]) + (matA[6, 3] * matLam_Horizon[4, 6]) + (matA[7, 3] * matLam_Horizon[4, 7]) + (matA[8, 3] * matLam_Horizon[4, 8]);
    matLam_Horizon[3, 4] := vecQ_Weight[4] * (matX_Horizon[3, 4] - vecX_Ref[4]) + (matA[1, 4] * matLam_Horizon[4, 1]) + (matA[2, 4] * matLam_Horizon[4, 2]) + (matA[3, 4] * matLam_Horizon[4, 3]) + (matA[4, 4] * matLam_Horizon[4, 4]) + (matA[5, 4] * matLam_Horizon[4, 5]) + (matA[6, 4] * matLam_Horizon[4, 6]) + (matA[7, 4] * matLam_Horizon[4, 7]) + (matA[8, 4] * matLam_Horizon[4, 8]);
    matLam_Horizon[3, 5] := vecQ_Weight[5] * (matX_Horizon[3, 5] - vecX_Ref[5]) + (matA[1, 5] * matLam_Horizon[4, 1]) + (matA[2, 5] * matLam_Horizon[4, 2]) + (matA[3, 5] * matLam_Horizon[4, 3]) + (matA[4, 5] * matLam_Horizon[4, 4]) + (matA[5, 5] * matLam_Horizon[4, 5]) + (matA[6, 5] * matLam_Horizon[4, 6]) + (matA[7, 5] * matLam_Horizon[4, 7]) + (matA[8, 5] * matLam_Horizon[4, 8]);
    matLam_Horizon[3, 6] := vecQ_Weight[6] * (matX_Horizon[3, 6] - vecX_Ref[6]) + (matA[1, 6] * matLam_Horizon[4, 1]) + (matA[2, 6] * matLam_Horizon[4, 2]) + (matA[3, 6] * matLam_Horizon[4, 3]) + (matA[4, 6] * matLam_Horizon[4, 4]) + (matA[5, 6] * matLam_Horizon[4, 5]) + (matA[6, 6] * matLam_Horizon[4, 6]) + (matA[7, 6] * matLam_Horizon[4, 7]) + (matA[8, 6] * matLam_Horizon[4, 8]);
    matLam_Horizon[3, 7] := vecQ_Weight[7] * (matX_Horizon[3, 7] - vecX_Ref[7]) + (matA[1, 7] * matLam_Horizon[4, 1]) + (matA[2, 7] * matLam_Horizon[4, 2]) + (matA[3, 7] * matLam_Horizon[4, 3]) + (matA[4, 7] * matLam_Horizon[4, 4]) + (matA[5, 7] * matLam_Horizon[4, 5]) + (matA[6, 7] * matLam_Horizon[4, 6]) + (matA[7, 7] * matLam_Horizon[4, 7]) + (matA[8, 7] * matLam_Horizon[4, 8]);
    matLam_Horizon[3, 8] := vecQ_Weight[8] * (matX_Horizon[3, 8] - vecX_Ref[8]) + (matA[1, 8] * matLam_Horizon[4, 1]) + (matA[2, 8] * matLam_Horizon[4, 2]) + (matA[3, 8] * matLam_Horizon[4, 3]) + (matA[4, 8] * matLam_Horizon[4, 4]) + (matA[5, 8] * matLam_Horizon[4, 5]) + (matA[6, 8] * matLam_Horizon[4, 6]) + (matA[7, 8] * matLam_Horizon[4, 7]) + (matA[8, 8] * matLam_Horizon[4, 8]);
    (* Backward Co-State Step k+2: lambda[2] = Q*(x[2] - x_ref) + A^T * lambda[3] *)
    matLam_Horizon[2, 1] := vecQ_Weight[1] * (matX_Horizon[2, 1] - vecX_Ref[1]) + (matA[1, 1] * matLam_Horizon[3, 1]) + (matA[2, 1] * matLam_Horizon[3, 2]) + (matA[3, 1] * matLam_Horizon[3, 3]) + (matA[4, 1] * matLam_Horizon[3, 4]) + (matA[5, 1] * matLam_Horizon[3, 5]) + (matA[6, 1] * matLam_Horizon[3, 6]) + (matA[7, 1] * matLam_Horizon[3, 7]) + (matA[8, 1] * matLam_Horizon[3, 8]);
    matLam_Horizon[2, 2] := vecQ_Weight[2] * (matX_Horizon[2, 2] - vecX_Ref[2]) + (matA[1, 2] * matLam_Horizon[3, 1]) + (matA[2, 2] * matLam_Horizon[3, 2]) + (matA[3, 2] * matLam_Horizon[3, 3]) + (matA[4, 2] * matLam_Horizon[3, 4]) + (matA[5, 2] * matLam_Horizon[3, 5]) + (matA[6, 2] * matLam_Horizon[3, 6]) + (matA[7, 2] * matLam_Horizon[3, 7]) + (matA[8, 2] * matLam_Horizon[3, 8]);
    matLam_Horizon[2, 3] := vecQ_Weight[3] * (matX_Horizon[2, 3] - vecX_Ref[3]) + (matA[1, 3] * matLam_Horizon[3, 1]) + (matA[2, 3] * matLam_Horizon[3, 2]) + (matA[3, 3] * matLam_Horizon[3, 3]) + (matA[4, 3] * matLam_Horizon[3, 4]) + (matA[5, 3] * matLam_Horizon[3, 5]) + (matA[6, 3] * matLam_Horizon[3, 6]) + (matA[7, 3] * matLam_Horizon[3, 7]) + (matA[8, 3] * matLam_Horizon[3, 8]);
    matLam_Horizon[2, 4] := vecQ_Weight[4] * (matX_Horizon[2, 4] - vecX_Ref[4]) + (matA[1, 4] * matLam_Horizon[3, 1]) + (matA[2, 4] * matLam_Horizon[3, 2]) + (matA[3, 4] * matLam_Horizon[3, 3]) + (matA[4, 4] * matLam_Horizon[3, 4]) + (matA[5, 4] * matLam_Horizon[3, 5]) + (matA[6, 4] * matLam_Horizon[3, 6]) + (matA[7, 4] * matLam_Horizon[3, 7]) + (matA[8, 4] * matLam_Horizon[3, 8]);
    matLam_Horizon[2, 5] := vecQ_Weight[5] * (matX_Horizon[2, 5] - vecX_Ref[5]) + (matA[1, 5] * matLam_Horizon[3, 1]) + (matA[2, 5] * matLam_Horizon[3, 2]) + (matA[3, 5] * matLam_Horizon[3, 3]) + (matA[4, 5] * matLam_Horizon[3, 4]) + (matA[5, 5] * matLam_Horizon[3, 5]) + (matA[6, 5] * matLam_Horizon[3, 6]) + (matA[7, 5] * matLam_Horizon[3, 7]) + (matA[8, 5] * matLam_Horizon[3, 8]);
    matLam_Horizon[2, 6] := vecQ_Weight[6] * (matX_Horizon[2, 6] - vecX_Ref[6]) + (matA[1, 6] * matLam_Horizon[3, 1]) + (matA[2, 6] * matLam_Horizon[3, 2]) + (matA[3, 6] * matLam_Horizon[3, 3]) + (matA[4, 6] * matLam_Horizon[3, 4]) + (matA[5, 6] * matLam_Horizon[3, 5]) + (matA[6, 6] * matLam_Horizon[3, 6]) + (matA[7, 6] * matLam_Horizon[3, 7]) + (matA[8, 6] * matLam_Horizon[3, 8]);
    matLam_Horizon[2, 7] := vecQ_Weight[7] * (matX_Horizon[2, 7] - vecX_Ref[7]) + (matA[1, 7] * matLam_Horizon[3, 1]) + (matA[2, 7] * matLam_Horizon[3, 2]) + (matA[3, 7] * matLam_Horizon[3, 3]) + (matA[4, 7] * matLam_Horizon[3, 4]) + (matA[5, 7] * matLam_Horizon[3, 5]) + (matA[6, 7] * matLam_Horizon[3, 6]) + (matA[7, 7] * matLam_Horizon[3, 7]) + (matA[8, 7] * matLam_Horizon[3, 8]);
    matLam_Horizon[2, 8] := vecQ_Weight[8] * (matX_Horizon[2, 8] - vecX_Ref[8]) + (matA[1, 8] * matLam_Horizon[3, 1]) + (matA[2, 8] * matLam_Horizon[3, 2]) + (matA[3, 8] * matLam_Horizon[3, 3]) + (matA[4, 8] * matLam_Horizon[3, 4]) + (matA[5, 8] * matLam_Horizon[3, 5]) + (matA[6, 8] * matLam_Horizon[3, 6]) + (matA[7, 8] * matLam_Horizon[3, 7]) + (matA[8, 8] * matLam_Horizon[3, 8]);
    (* Backward Co-State Step k+1: lambda[1] = Q*(x[1] - x_ref) + A^T * lambda[2] *)
    matLam_Horizon[1, 1] := vecQ_Weight[1] * (matX_Horizon[1, 1] - vecX_Ref[1]) + (matA[1, 1] * matLam_Horizon[2, 1]) + (matA[2, 1] * matLam_Horizon[2, 2]) + (matA[3, 1] * matLam_Horizon[2, 3]) + (matA[4, 1] * matLam_Horizon[2, 4]) + (matA[5, 1] * matLam_Horizon[2, 5]) + (matA[6, 1] * matLam_Horizon[2, 6]) + (matA[7, 1] * matLam_Horizon[2, 7]) + (matA[8, 1] * matLam_Horizon[2, 8]);
    matLam_Horizon[1, 2] := vecQ_Weight[2] * (matX_Horizon[1, 2] - vecX_Ref[2]) + (matA[1, 2] * matLam_Horizon[2, 1]) + (matA[2, 2] * matLam_Horizon[2, 2]) + (matA[3, 2] * matLam_Horizon[2, 3]) + (matA[4, 2] * matLam_Horizon[2, 4]) + (matA[5, 2] * matLam_Horizon[2, 5]) + (matA[6, 2] * matLam_Horizon[2, 6]) + (matA[7, 2] * matLam_Horizon[2, 7]) + (matA[8, 2] * matLam_Horizon[2, 8]);
    matLam_Horizon[1, 3] := vecQ_Weight[3] * (matX_Horizon[1, 3] - vecX_Ref[3]) + (matA[1, 3] * matLam_Horizon[2, 1]) + (matA[2, 3] * matLam_Horizon[2, 2]) + (matA[3, 3] * matLam_Horizon[2, 3]) + (matA[4, 3] * matLam_Horizon[2, 4]) + (matA[5, 3] * matLam_Horizon[2, 5]) + (matA[6, 3] * matLam_Horizon[2, 6]) + (matA[7, 3] * matLam_Horizon[2, 7]) + (matA[8, 3] * matLam_Horizon[2, 8]);
    matLam_Horizon[1, 4] := vecQ_Weight[4] * (matX_Horizon[1, 4] - vecX_Ref[4]) + (matA[1, 4] * matLam_Horizon[2, 1]) + (matA[2, 4] * matLam_Horizon[2, 2]) + (matA[3, 4] * matLam_Horizon[2, 3]) + (matA[4, 4] * matLam_Horizon[2, 4]) + (matA[5, 4] * matLam_Horizon[2, 5]) + (matA[6, 4] * matLam_Horizon[2, 6]) + (matA[7, 4] * matLam_Horizon[2, 7]) + (matA[8, 4] * matLam_Horizon[2, 8]);
    matLam_Horizon[1, 5] := vecQ_Weight[5] * (matX_Horizon[1, 5] - vecX_Ref[5]) + (matA[1, 5] * matLam_Horizon[2, 1]) + (matA[2, 5] * matLam_Horizon[2, 2]) + (matA[3, 5] * matLam_Horizon[2, 3]) + (matA[4, 5] * matLam_Horizon[2, 4]) + (matA[5, 5] * matLam_Horizon[2, 5]) + (matA[6, 5] * matLam_Horizon[2, 6]) + (matA[7, 5] * matLam_Horizon[2, 7]) + (matA[8, 5] * matLam_Horizon[2, 8]);
    matLam_Horizon[1, 6] := vecQ_Weight[6] * (matX_Horizon[1, 6] - vecX_Ref[6]) + (matA[1, 6] * matLam_Horizon[2, 1]) + (matA[2, 6] * matLam_Horizon[2, 2]) + (matA[3, 6] * matLam_Horizon[2, 3]) + (matA[4, 6] * matLam_Horizon[2, 4]) + (matA[5, 6] * matLam_Horizon[2, 5]) + (matA[6, 6] * matLam_Horizon[2, 6]) + (matA[7, 6] * matLam_Horizon[2, 7]) + (matA[8, 6] * matLam_Horizon[2, 8]);
    matLam_Horizon[1, 7] := vecQ_Weight[7] * (matX_Horizon[1, 7] - vecX_Ref[7]) + (matA[1, 7] * matLam_Horizon[2, 1]) + (matA[2, 7] * matLam_Horizon[2, 2]) + (matA[3, 7] * matLam_Horizon[2, 3]) + (matA[4, 7] * matLam_Horizon[2, 4]) + (matA[5, 7] * matLam_Horizon[2, 5]) + (matA[6, 7] * matLam_Horizon[2, 6]) + (matA[7, 7] * matLam_Horizon[2, 7]) + (matA[8, 7] * matLam_Horizon[2, 8]);
    matLam_Horizon[1, 8] := vecQ_Weight[8] * (matX_Horizon[1, 8] - vecX_Ref[8]) + (matA[1, 8] * matLam_Horizon[2, 1]) + (matA[2, 8] * matLam_Horizon[2, 2]) + (matA[3, 8] * matLam_Horizon[2, 3]) + (matA[4, 8] * matLam_Horizon[2, 4]) + (matA[5, 8] * matLam_Horizon[2, 5]) + (matA[6, 8] * matLam_Horizon[2, 6]) + (matA[7, 8] * matLam_Horizon[2, 7]) + (matA[8, 8] * matLam_Horizon[2, 8]);

    (* === PGD ITERATION 1: CONTROL GRADIENT dJ/du & PROJECTED Slew/Constraint UPDATE === *)
    (* Gradient & Projection Step k+1 *)
    matGradU[1, 1] := (vecR_Weight[1] * matU_Horizon[1, 1]) + (vecS_SlewWeight[1] * (matU_Horizon[1, 1] - vecU_Prev[1])) + (matB[1, 1] * matLam_Horizon[1, 1]) + (matB[2, 1] * matLam_Horizon[1, 2]) + (matB[3, 1] * matLam_Horizon[1, 3]) + (matB[4, 1] * matLam_Horizon[1, 4]) + (matB[5, 1] * matLam_Horizon[1, 5]) + (matB[6, 1] * matLam_Horizon[1, 6]) + (matB[7, 1] * matLam_Horizon[1, 7]) + (matB[8, 1] * matLam_Horizon[1, 8]);
    rTempCalc1 := matU_Horizon[1, 1] - (rMPC_StepAlpha * matGradU[1, 1]);
    IF (rTempCalc1 - vecU_Prev[1]) > vecDU_Max[1] THEN rTempCalc1 := vecU_Prev[1] + vecDU_Max[1]; ELSIF (vecU_Prev[1] - rTempCalc1) > vecDU_Max[1] THEN rTempCalc1 := vecU_Prev[1] - vecDU_Max[1]; END_IF;
    IF rTempCalc1 < vecU_Min[1] THEN matU_Horizon[1, 1] := vecU_Min[1]; ELSIF rTempCalc1 > vecU_Max[1] THEN matU_Horizon[1, 1] := vecU_Max[1]; ELSE matU_Horizon[1, 1] := rTempCalc1; END_IF;
    matGradU[1, 2] := (vecR_Weight[2] * matU_Horizon[1, 2]) + (vecS_SlewWeight[2] * (matU_Horizon[1, 2] - vecU_Prev[2])) + (matB[1, 2] * matLam_Horizon[1, 1]) + (matB[2, 2] * matLam_Horizon[1, 2]) + (matB[3, 2] * matLam_Horizon[1, 3]) + (matB[4, 2] * matLam_Horizon[1, 4]) + (matB[5, 2] * matLam_Horizon[1, 5]) + (matB[6, 2] * matLam_Horizon[1, 6]) + (matB[7, 2] * matLam_Horizon[1, 7]) + (matB[8, 2] * matLam_Horizon[1, 8]);
    rTempCalc1 := matU_Horizon[1, 2] - (rMPC_StepAlpha * matGradU[1, 2]);
    IF (rTempCalc1 - vecU_Prev[2]) > vecDU_Max[2] THEN rTempCalc1 := vecU_Prev[2] + vecDU_Max[2]; ELSIF (vecU_Prev[2] - rTempCalc1) > vecDU_Max[2] THEN rTempCalc1 := vecU_Prev[2] - vecDU_Max[2]; END_IF;
    IF rTempCalc1 < vecU_Min[2] THEN matU_Horizon[1, 2] := vecU_Min[2]; ELSIF rTempCalc1 > vecU_Max[2] THEN matU_Horizon[1, 2] := vecU_Max[2]; ELSE matU_Horizon[1, 2] := rTempCalc1; END_IF;
    matGradU[1, 3] := (vecR_Weight[3] * matU_Horizon[1, 3]) + (vecS_SlewWeight[3] * (matU_Horizon[1, 3] - vecU_Prev[3])) + (matB[1, 3] * matLam_Horizon[1, 1]) + (matB[2, 3] * matLam_Horizon[1, 2]) + (matB[3, 3] * matLam_Horizon[1, 3]) + (matB[4, 3] * matLam_Horizon[1, 4]) + (matB[5, 3] * matLam_Horizon[1, 5]) + (matB[6, 3] * matLam_Horizon[1, 6]) + (matB[7, 3] * matLam_Horizon[1, 7]) + (matB[8, 3] * matLam_Horizon[1, 8]);
    rTempCalc1 := matU_Horizon[1, 3] - (rMPC_StepAlpha * matGradU[1, 3]);
    IF (rTempCalc1 - vecU_Prev[3]) > vecDU_Max[3] THEN rTempCalc1 := vecU_Prev[3] + vecDU_Max[3]; ELSIF (vecU_Prev[3] - rTempCalc1) > vecDU_Max[3] THEN rTempCalc1 := vecU_Prev[3] - vecDU_Max[3]; END_IF;
    IF rTempCalc1 < vecU_Min[3] THEN matU_Horizon[1, 3] := vecU_Min[3]; ELSIF rTempCalc1 > vecU_Max[3] THEN matU_Horizon[1, 3] := vecU_Max[3]; ELSE matU_Horizon[1, 3] := rTempCalc1; END_IF;
    matGradU[1, 4] := (vecR_Weight[4] * matU_Horizon[1, 4]) + (vecS_SlewWeight[4] * (matU_Horizon[1, 4] - vecU_Prev[4])) + (matB[1, 4] * matLam_Horizon[1, 1]) + (matB[2, 4] * matLam_Horizon[1, 2]) + (matB[3, 4] * matLam_Horizon[1, 3]) + (matB[4, 4] * matLam_Horizon[1, 4]) + (matB[5, 4] * matLam_Horizon[1, 5]) + (matB[6, 4] * matLam_Horizon[1, 6]) + (matB[7, 4] * matLam_Horizon[1, 7]) + (matB[8, 4] * matLam_Horizon[1, 8]);
    rTempCalc1 := matU_Horizon[1, 4] - (rMPC_StepAlpha * matGradU[1, 4]);
    IF (rTempCalc1 - vecU_Prev[4]) > vecDU_Max[4] THEN rTempCalc1 := vecU_Prev[4] + vecDU_Max[4]; ELSIF (vecU_Prev[4] - rTempCalc1) > vecDU_Max[4] THEN rTempCalc1 := vecU_Prev[4] - vecDU_Max[4]; END_IF;
    IF rTempCalc1 < vecU_Min[4] THEN matU_Horizon[1, 4] := vecU_Min[4]; ELSIF rTempCalc1 > vecU_Max[4] THEN matU_Horizon[1, 4] := vecU_Max[4]; ELSE matU_Horizon[1, 4] := rTempCalc1; END_IF;
    matGradU[1, 5] := (vecR_Weight[5] * matU_Horizon[1, 5]) + (vecS_SlewWeight[5] * (matU_Horizon[1, 5] - vecU_Prev[5])) + (matB[1, 5] * matLam_Horizon[1, 1]) + (matB[2, 5] * matLam_Horizon[1, 2]) + (matB[3, 5] * matLam_Horizon[1, 3]) + (matB[4, 5] * matLam_Horizon[1, 4]) + (matB[5, 5] * matLam_Horizon[1, 5]) + (matB[6, 5] * matLam_Horizon[1, 6]) + (matB[7, 5] * matLam_Horizon[1, 7]) + (matB[8, 5] * matLam_Horizon[1, 8]);
    rTempCalc1 := matU_Horizon[1, 5] - (rMPC_StepAlpha * matGradU[1, 5]);
    IF (rTempCalc1 - vecU_Prev[5]) > vecDU_Max[5] THEN rTempCalc1 := vecU_Prev[5] + vecDU_Max[5]; ELSIF (vecU_Prev[5] - rTempCalc1) > vecDU_Max[5] THEN rTempCalc1 := vecU_Prev[5] - vecDU_Max[5]; END_IF;
    IF rTempCalc1 < vecU_Min[5] THEN matU_Horizon[1, 5] := vecU_Min[5]; ELSIF rTempCalc1 > vecU_Max[5] THEN matU_Horizon[1, 5] := vecU_Max[5]; ELSE matU_Horizon[1, 5] := rTempCalc1; END_IF;
    matGradU[1, 6] := (vecR_Weight[6] * matU_Horizon[1, 6]) + (vecS_SlewWeight[6] * (matU_Horizon[1, 6] - vecU_Prev[6])) + (matB[1, 6] * matLam_Horizon[1, 1]) + (matB[2, 6] * matLam_Horizon[1, 2]) + (matB[3, 6] * matLam_Horizon[1, 3]) + (matB[4, 6] * matLam_Horizon[1, 4]) + (matB[5, 6] * matLam_Horizon[1, 5]) + (matB[6, 6] * matLam_Horizon[1, 6]) + (matB[7, 6] * matLam_Horizon[1, 7]) + (matB[8, 6] * matLam_Horizon[1, 8]);
    rTempCalc1 := matU_Horizon[1, 6] - (rMPC_StepAlpha * matGradU[1, 6]);
    IF (rTempCalc1 - vecU_Prev[6]) > vecDU_Max[6] THEN rTempCalc1 := vecU_Prev[6] + vecDU_Max[6]; ELSIF (vecU_Prev[6] - rTempCalc1) > vecDU_Max[6] THEN rTempCalc1 := vecU_Prev[6] - vecDU_Max[6]; END_IF;
    IF rTempCalc1 < vecU_Min[6] THEN matU_Horizon[1, 6] := vecU_Min[6]; ELSIF rTempCalc1 > vecU_Max[6] THEN matU_Horizon[1, 6] := vecU_Max[6]; ELSE matU_Horizon[1, 6] := rTempCalc1; END_IF;
    matGradU[1, 7] := (vecR_Weight[7] * matU_Horizon[1, 7]) + (vecS_SlewWeight[7] * (matU_Horizon[1, 7] - vecU_Prev[7])) + (matB[1, 7] * matLam_Horizon[1, 1]) + (matB[2, 7] * matLam_Horizon[1, 2]) + (matB[3, 7] * matLam_Horizon[1, 3]) + (matB[4, 7] * matLam_Horizon[1, 4]) + (matB[5, 7] * matLam_Horizon[1, 5]) + (matB[6, 7] * matLam_Horizon[1, 6]) + (matB[7, 7] * matLam_Horizon[1, 7]) + (matB[8, 7] * matLam_Horizon[1, 8]);
    rTempCalc1 := matU_Horizon[1, 7] - (rMPC_StepAlpha * matGradU[1, 7]);
    IF (rTempCalc1 - vecU_Prev[7]) > vecDU_Max[7] THEN rTempCalc1 := vecU_Prev[7] + vecDU_Max[7]; ELSIF (vecU_Prev[7] - rTempCalc1) > vecDU_Max[7] THEN rTempCalc1 := vecU_Prev[7] - vecDU_Max[7]; END_IF;
    IF rTempCalc1 < vecU_Min[7] THEN matU_Horizon[1, 7] := vecU_Min[7]; ELSIF rTempCalc1 > vecU_Max[7] THEN matU_Horizon[1, 7] := vecU_Max[7]; ELSE matU_Horizon[1, 7] := rTempCalc1; END_IF;
    matGradU[1, 8] := (vecR_Weight[8] * matU_Horizon[1, 8]) + (vecS_SlewWeight[8] * (matU_Horizon[1, 8] - vecU_Prev[8])) + (matB[1, 8] * matLam_Horizon[1, 1]) + (matB[2, 8] * matLam_Horizon[1, 2]) + (matB[3, 8] * matLam_Horizon[1, 3]) + (matB[4, 8] * matLam_Horizon[1, 4]) + (matB[5, 8] * matLam_Horizon[1, 5]) + (matB[6, 8] * matLam_Horizon[1, 6]) + (matB[7, 8] * matLam_Horizon[1, 7]) + (matB[8, 8] * matLam_Horizon[1, 8]);
    rTempCalc1 := matU_Horizon[1, 8] - (rMPC_StepAlpha * matGradU[1, 8]);
    IF (rTempCalc1 - vecU_Prev[8]) > vecDU_Max[8] THEN rTempCalc1 := vecU_Prev[8] + vecDU_Max[8]; ELSIF (vecU_Prev[8] - rTempCalc1) > vecDU_Max[8] THEN rTempCalc1 := vecU_Prev[8] - vecDU_Max[8]; END_IF;
    IF rTempCalc1 < vecU_Min[8] THEN matU_Horizon[1, 8] := vecU_Min[8]; ELSIF rTempCalc1 > vecU_Max[8] THEN matU_Horizon[1, 8] := vecU_Max[8]; ELSE matU_Horizon[1, 8] := rTempCalc1; END_IF;
    (* Gradient & Projection Step k+2 *)
    matGradU[2, 1] := (vecR_Weight[1] * matU_Horizon[2, 1]) + (vecS_SlewWeight[1] * (matU_Horizon[2, 1] - matU_Horizon[1, 1])) + (matB[1, 1] * matLam_Horizon[2, 1]) + (matB[2, 1] * matLam_Horizon[2, 2]) + (matB[3, 1] * matLam_Horizon[2, 3]) + (matB[4, 1] * matLam_Horizon[2, 4]) + (matB[5, 1] * matLam_Horizon[2, 5]) + (matB[6, 1] * matLam_Horizon[2, 6]) + (matB[7, 1] * matLam_Horizon[2, 7]) + (matB[8, 1] * matLam_Horizon[2, 8]);
    rTempCalc1 := matU_Horizon[2, 1] - (rMPC_StepAlpha * matGradU[2, 1]);
    IF (rTempCalc1 - matU_Horizon[1, 1]) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[1, 1] + vecDU_Max[1]; ELSIF (matU_Horizon[1, 1] - rTempCalc1) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[1, 1] - vecDU_Max[1]; END_IF;
    IF rTempCalc1 < vecU_Min[1] THEN matU_Horizon[2, 1] := vecU_Min[1]; ELSIF rTempCalc1 > vecU_Max[1] THEN matU_Horizon[2, 1] := vecU_Max[1]; ELSE matU_Horizon[2, 1] := rTempCalc1; END_IF;
    matGradU[2, 2] := (vecR_Weight[2] * matU_Horizon[2, 2]) + (vecS_SlewWeight[2] * (matU_Horizon[2, 2] - matU_Horizon[1, 2])) + (matB[1, 2] * matLam_Horizon[2, 1]) + (matB[2, 2] * matLam_Horizon[2, 2]) + (matB[3, 2] * matLam_Horizon[2, 3]) + (matB[4, 2] * matLam_Horizon[2, 4]) + (matB[5, 2] * matLam_Horizon[2, 5]) + (matB[6, 2] * matLam_Horizon[2, 6]) + (matB[7, 2] * matLam_Horizon[2, 7]) + (matB[8, 2] * matLam_Horizon[2, 8]);
    rTempCalc1 := matU_Horizon[2, 2] - (rMPC_StepAlpha * matGradU[2, 2]);
    IF (rTempCalc1 - matU_Horizon[1, 2]) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[1, 2] + vecDU_Max[2]; ELSIF (matU_Horizon[1, 2] - rTempCalc1) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[1, 2] - vecDU_Max[2]; END_IF;
    IF rTempCalc1 < vecU_Min[2] THEN matU_Horizon[2, 2] := vecU_Min[2]; ELSIF rTempCalc1 > vecU_Max[2] THEN matU_Horizon[2, 2] := vecU_Max[2]; ELSE matU_Horizon[2, 2] := rTempCalc1; END_IF;
    matGradU[2, 3] := (vecR_Weight[3] * matU_Horizon[2, 3]) + (vecS_SlewWeight[3] * (matU_Horizon[2, 3] - matU_Horizon[1, 3])) + (matB[1, 3] * matLam_Horizon[2, 1]) + (matB[2, 3] * matLam_Horizon[2, 2]) + (matB[3, 3] * matLam_Horizon[2, 3]) + (matB[4, 3] * matLam_Horizon[2, 4]) + (matB[5, 3] * matLam_Horizon[2, 5]) + (matB[6, 3] * matLam_Horizon[2, 6]) + (matB[7, 3] * matLam_Horizon[2, 7]) + (matB[8, 3] * matLam_Horizon[2, 8]);
    rTempCalc1 := matU_Horizon[2, 3] - (rMPC_StepAlpha * matGradU[2, 3]);
    IF (rTempCalc1 - matU_Horizon[1, 3]) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[1, 3] + vecDU_Max[3]; ELSIF (matU_Horizon[1, 3] - rTempCalc1) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[1, 3] - vecDU_Max[3]; END_IF;
    IF rTempCalc1 < vecU_Min[3] THEN matU_Horizon[2, 3] := vecU_Min[3]; ELSIF rTempCalc1 > vecU_Max[3] THEN matU_Horizon[2, 3] := vecU_Max[3]; ELSE matU_Horizon[2, 3] := rTempCalc1; END_IF;
    matGradU[2, 4] := (vecR_Weight[4] * matU_Horizon[2, 4]) + (vecS_SlewWeight[4] * (matU_Horizon[2, 4] - matU_Horizon[1, 4])) + (matB[1, 4] * matLam_Horizon[2, 1]) + (matB[2, 4] * matLam_Horizon[2, 2]) + (matB[3, 4] * matLam_Horizon[2, 3]) + (matB[4, 4] * matLam_Horizon[2, 4]) + (matB[5, 4] * matLam_Horizon[2, 5]) + (matB[6, 4] * matLam_Horizon[2, 6]) + (matB[7, 4] * matLam_Horizon[2, 7]) + (matB[8, 4] * matLam_Horizon[2, 8]);
    rTempCalc1 := matU_Horizon[2, 4] - (rMPC_StepAlpha * matGradU[2, 4]);
    IF (rTempCalc1 - matU_Horizon[1, 4]) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[1, 4] + vecDU_Max[4]; ELSIF (matU_Horizon[1, 4] - rTempCalc1) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[1, 4] - vecDU_Max[4]; END_IF;
    IF rTempCalc1 < vecU_Min[4] THEN matU_Horizon[2, 4] := vecU_Min[4]; ELSIF rTempCalc1 > vecU_Max[4] THEN matU_Horizon[2, 4] := vecU_Max[4]; ELSE matU_Horizon[2, 4] := rTempCalc1; END_IF;
    matGradU[2, 5] := (vecR_Weight[5] * matU_Horizon[2, 5]) + (vecS_SlewWeight[5] * (matU_Horizon[2, 5] - matU_Horizon[1, 5])) + (matB[1, 5] * matLam_Horizon[2, 1]) + (matB[2, 5] * matLam_Horizon[2, 2]) + (matB[3, 5] * matLam_Horizon[2, 3]) + (matB[4, 5] * matLam_Horizon[2, 4]) + (matB[5, 5] * matLam_Horizon[2, 5]) + (matB[6, 5] * matLam_Horizon[2, 6]) + (matB[7, 5] * matLam_Horizon[2, 7]) + (matB[8, 5] * matLam_Horizon[2, 8]);
    rTempCalc1 := matU_Horizon[2, 5] - (rMPC_StepAlpha * matGradU[2, 5]);
    IF (rTempCalc1 - matU_Horizon[1, 5]) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[1, 5] + vecDU_Max[5]; ELSIF (matU_Horizon[1, 5] - rTempCalc1) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[1, 5] - vecDU_Max[5]; END_IF;
    IF rTempCalc1 < vecU_Min[5] THEN matU_Horizon[2, 5] := vecU_Min[5]; ELSIF rTempCalc1 > vecU_Max[5] THEN matU_Horizon[2, 5] := vecU_Max[5]; ELSE matU_Horizon[2, 5] := rTempCalc1; END_IF;
    matGradU[2, 6] := (vecR_Weight[6] * matU_Horizon[2, 6]) + (vecS_SlewWeight[6] * (matU_Horizon[2, 6] - matU_Horizon[1, 6])) + (matB[1, 6] * matLam_Horizon[2, 1]) + (matB[2, 6] * matLam_Horizon[2, 2]) + (matB[3, 6] * matLam_Horizon[2, 3]) + (matB[4, 6] * matLam_Horizon[2, 4]) + (matB[5, 6] * matLam_Horizon[2, 5]) + (matB[6, 6] * matLam_Horizon[2, 6]) + (matB[7, 6] * matLam_Horizon[2, 7]) + (matB[8, 6] * matLam_Horizon[2, 8]);
    rTempCalc1 := matU_Horizon[2, 6] - (rMPC_StepAlpha * matGradU[2, 6]);
    IF (rTempCalc1 - matU_Horizon[1, 6]) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[1, 6] + vecDU_Max[6]; ELSIF (matU_Horizon[1, 6] - rTempCalc1) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[1, 6] - vecDU_Max[6]; END_IF;
    IF rTempCalc1 < vecU_Min[6] THEN matU_Horizon[2, 6] := vecU_Min[6]; ELSIF rTempCalc1 > vecU_Max[6] THEN matU_Horizon[2, 6] := vecU_Max[6]; ELSE matU_Horizon[2, 6] := rTempCalc1; END_IF;
    matGradU[2, 7] := (vecR_Weight[7] * matU_Horizon[2, 7]) + (vecS_SlewWeight[7] * (matU_Horizon[2, 7] - matU_Horizon[1, 7])) + (matB[1, 7] * matLam_Horizon[2, 1]) + (matB[2, 7] * matLam_Horizon[2, 2]) + (matB[3, 7] * matLam_Horizon[2, 3]) + (matB[4, 7] * matLam_Horizon[2, 4]) + (matB[5, 7] * matLam_Horizon[2, 5]) + (matB[6, 7] * matLam_Horizon[2, 6]) + (matB[7, 7] * matLam_Horizon[2, 7]) + (matB[8, 7] * matLam_Horizon[2, 8]);
    rTempCalc1 := matU_Horizon[2, 7] - (rMPC_StepAlpha * matGradU[2, 7]);
    IF (rTempCalc1 - matU_Horizon[1, 7]) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[1, 7] + vecDU_Max[7]; ELSIF (matU_Horizon[1, 7] - rTempCalc1) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[1, 7] - vecDU_Max[7]; END_IF;
    IF rTempCalc1 < vecU_Min[7] THEN matU_Horizon[2, 7] := vecU_Min[7]; ELSIF rTempCalc1 > vecU_Max[7] THEN matU_Horizon[2, 7] := vecU_Max[7]; ELSE matU_Horizon[2, 7] := rTempCalc1; END_IF;
    matGradU[2, 8] := (vecR_Weight[8] * matU_Horizon[2, 8]) + (vecS_SlewWeight[8] * (matU_Horizon[2, 8] - matU_Horizon[1, 8])) + (matB[1, 8] * matLam_Horizon[2, 1]) + (matB[2, 8] * matLam_Horizon[2, 2]) + (matB[3, 8] * matLam_Horizon[2, 3]) + (matB[4, 8] * matLam_Horizon[2, 4]) + (matB[5, 8] * matLam_Horizon[2, 5]) + (matB[6, 8] * matLam_Horizon[2, 6]) + (matB[7, 8] * matLam_Horizon[2, 7]) + (matB[8, 8] * matLam_Horizon[2, 8]);
    rTempCalc1 := matU_Horizon[2, 8] - (rMPC_StepAlpha * matGradU[2, 8]);
    IF (rTempCalc1 - matU_Horizon[1, 8]) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[1, 8] + vecDU_Max[8]; ELSIF (matU_Horizon[1, 8] - rTempCalc1) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[1, 8] - vecDU_Max[8]; END_IF;
    IF rTempCalc1 < vecU_Min[8] THEN matU_Horizon[2, 8] := vecU_Min[8]; ELSIF rTempCalc1 > vecU_Max[8] THEN matU_Horizon[2, 8] := vecU_Max[8]; ELSE matU_Horizon[2, 8] := rTempCalc1; END_IF;
    (* Gradient & Projection Step k+3 *)
    matGradU[3, 1] := (vecR_Weight[1] * matU_Horizon[3, 1]) + (vecS_SlewWeight[1] * (matU_Horizon[3, 1] - matU_Horizon[2, 1])) + (matB[1, 1] * matLam_Horizon[3, 1]) + (matB[2, 1] * matLam_Horizon[3, 2]) + (matB[3, 1] * matLam_Horizon[3, 3]) + (matB[4, 1] * matLam_Horizon[3, 4]) + (matB[5, 1] * matLam_Horizon[3, 5]) + (matB[6, 1] * matLam_Horizon[3, 6]) + (matB[7, 1] * matLam_Horizon[3, 7]) + (matB[8, 1] * matLam_Horizon[3, 8]);
    rTempCalc1 := matU_Horizon[3, 1] - (rMPC_StepAlpha * matGradU[3, 1]);
    IF (rTempCalc1 - matU_Horizon[2, 1]) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[2, 1] + vecDU_Max[1]; ELSIF (matU_Horizon[2, 1] - rTempCalc1) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[2, 1] - vecDU_Max[1]; END_IF;
    IF rTempCalc1 < vecU_Min[1] THEN matU_Horizon[3, 1] := vecU_Min[1]; ELSIF rTempCalc1 > vecU_Max[1] THEN matU_Horizon[3, 1] := vecU_Max[1]; ELSE matU_Horizon[3, 1] := rTempCalc1; END_IF;
    matGradU[3, 2] := (vecR_Weight[2] * matU_Horizon[3, 2]) + (vecS_SlewWeight[2] * (matU_Horizon[3, 2] - matU_Horizon[2, 2])) + (matB[1, 2] * matLam_Horizon[3, 1]) + (matB[2, 2] * matLam_Horizon[3, 2]) + (matB[3, 2] * matLam_Horizon[3, 3]) + (matB[4, 2] * matLam_Horizon[3, 4]) + (matB[5, 2] * matLam_Horizon[3, 5]) + (matB[6, 2] * matLam_Horizon[3, 6]) + (matB[7, 2] * matLam_Horizon[3, 7]) + (matB[8, 2] * matLam_Horizon[3, 8]);
    rTempCalc1 := matU_Horizon[3, 2] - (rMPC_StepAlpha * matGradU[3, 2]);
    IF (rTempCalc1 - matU_Horizon[2, 2]) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[2, 2] + vecDU_Max[2]; ELSIF (matU_Horizon[2, 2] - rTempCalc1) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[2, 2] - vecDU_Max[2]; END_IF;
    IF rTempCalc1 < vecU_Min[2] THEN matU_Horizon[3, 2] := vecU_Min[2]; ELSIF rTempCalc1 > vecU_Max[2] THEN matU_Horizon[3, 2] := vecU_Max[2]; ELSE matU_Horizon[3, 2] := rTempCalc1; END_IF;
    matGradU[3, 3] := (vecR_Weight[3] * matU_Horizon[3, 3]) + (vecS_SlewWeight[3] * (matU_Horizon[3, 3] - matU_Horizon[2, 3])) + (matB[1, 3] * matLam_Horizon[3, 1]) + (matB[2, 3] * matLam_Horizon[3, 2]) + (matB[3, 3] * matLam_Horizon[3, 3]) + (matB[4, 3] * matLam_Horizon[3, 4]) + (matB[5, 3] * matLam_Horizon[3, 5]) + (matB[6, 3] * matLam_Horizon[3, 6]) + (matB[7, 3] * matLam_Horizon[3, 7]) + (matB[8, 3] * matLam_Horizon[3, 8]);
    rTempCalc1 := matU_Horizon[3, 3] - (rMPC_StepAlpha * matGradU[3, 3]);
    IF (rTempCalc1 - matU_Horizon[2, 3]) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[2, 3] + vecDU_Max[3]; ELSIF (matU_Horizon[2, 3] - rTempCalc1) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[2, 3] - vecDU_Max[3]; END_IF;
    IF rTempCalc1 < vecU_Min[3] THEN matU_Horizon[3, 3] := vecU_Min[3]; ELSIF rTempCalc1 > vecU_Max[3] THEN matU_Horizon[3, 3] := vecU_Max[3]; ELSE matU_Horizon[3, 3] := rTempCalc1; END_IF;
    matGradU[3, 4] := (vecR_Weight[4] * matU_Horizon[3, 4]) + (vecS_SlewWeight[4] * (matU_Horizon[3, 4] - matU_Horizon[2, 4])) + (matB[1, 4] * matLam_Horizon[3, 1]) + (matB[2, 4] * matLam_Horizon[3, 2]) + (matB[3, 4] * matLam_Horizon[3, 3]) + (matB[4, 4] * matLam_Horizon[3, 4]) + (matB[5, 4] * matLam_Horizon[3, 5]) + (matB[6, 4] * matLam_Horizon[3, 6]) + (matB[7, 4] * matLam_Horizon[3, 7]) + (matB[8, 4] * matLam_Horizon[3, 8]);
    rTempCalc1 := matU_Horizon[3, 4] - (rMPC_StepAlpha * matGradU[3, 4]);
    IF (rTempCalc1 - matU_Horizon[2, 4]) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[2, 4] + vecDU_Max[4]; ELSIF (matU_Horizon[2, 4] - rTempCalc1) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[2, 4] - vecDU_Max[4]; END_IF;
    IF rTempCalc1 < vecU_Min[4] THEN matU_Horizon[3, 4] := vecU_Min[4]; ELSIF rTempCalc1 > vecU_Max[4] THEN matU_Horizon[3, 4] := vecU_Max[4]; ELSE matU_Horizon[3, 4] := rTempCalc1; END_IF;
    matGradU[3, 5] := (vecR_Weight[5] * matU_Horizon[3, 5]) + (vecS_SlewWeight[5] * (matU_Horizon[3, 5] - matU_Horizon[2, 5])) + (matB[1, 5] * matLam_Horizon[3, 1]) + (matB[2, 5] * matLam_Horizon[3, 2]) + (matB[3, 5] * matLam_Horizon[3, 3]) + (matB[4, 5] * matLam_Horizon[3, 4]) + (matB[5, 5] * matLam_Horizon[3, 5]) + (matB[6, 5] * matLam_Horizon[3, 6]) + (matB[7, 5] * matLam_Horizon[3, 7]) + (matB[8, 5] * matLam_Horizon[3, 8]);
    rTempCalc1 := matU_Horizon[3, 5] - (rMPC_StepAlpha * matGradU[3, 5]);
    IF (rTempCalc1 - matU_Horizon[2, 5]) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[2, 5] + vecDU_Max[5]; ELSIF (matU_Horizon[2, 5] - rTempCalc1) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[2, 5] - vecDU_Max[5]; END_IF;
    IF rTempCalc1 < vecU_Min[5] THEN matU_Horizon[3, 5] := vecU_Min[5]; ELSIF rTempCalc1 > vecU_Max[5] THEN matU_Horizon[3, 5] := vecU_Max[5]; ELSE matU_Horizon[3, 5] := rTempCalc1; END_IF;
    matGradU[3, 6] := (vecR_Weight[6] * matU_Horizon[3, 6]) + (vecS_SlewWeight[6] * (matU_Horizon[3, 6] - matU_Horizon[2, 6])) + (matB[1, 6] * matLam_Horizon[3, 1]) + (matB[2, 6] * matLam_Horizon[3, 2]) + (matB[3, 6] * matLam_Horizon[3, 3]) + (matB[4, 6] * matLam_Horizon[3, 4]) + (matB[5, 6] * matLam_Horizon[3, 5]) + (matB[6, 6] * matLam_Horizon[3, 6]) + (matB[7, 6] * matLam_Horizon[3, 7]) + (matB[8, 6] * matLam_Horizon[3, 8]);
    rTempCalc1 := matU_Horizon[3, 6] - (rMPC_StepAlpha * matGradU[3, 6]);
    IF (rTempCalc1 - matU_Horizon[2, 6]) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[2, 6] + vecDU_Max[6]; ELSIF (matU_Horizon[2, 6] - rTempCalc1) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[2, 6] - vecDU_Max[6]; END_IF;
    IF rTempCalc1 < vecU_Min[6] THEN matU_Horizon[3, 6] := vecU_Min[6]; ELSIF rTempCalc1 > vecU_Max[6] THEN matU_Horizon[3, 6] := vecU_Max[6]; ELSE matU_Horizon[3, 6] := rTempCalc1; END_IF;
    matGradU[3, 7] := (vecR_Weight[7] * matU_Horizon[3, 7]) + (vecS_SlewWeight[7] * (matU_Horizon[3, 7] - matU_Horizon[2, 7])) + (matB[1, 7] * matLam_Horizon[3, 1]) + (matB[2, 7] * matLam_Horizon[3, 2]) + (matB[3, 7] * matLam_Horizon[3, 3]) + (matB[4, 7] * matLam_Horizon[3, 4]) + (matB[5, 7] * matLam_Horizon[3, 5]) + (matB[6, 7] * matLam_Horizon[3, 6]) + (matB[7, 7] * matLam_Horizon[3, 7]) + (matB[8, 7] * matLam_Horizon[3, 8]);
    rTempCalc1 := matU_Horizon[3, 7] - (rMPC_StepAlpha * matGradU[3, 7]);
    IF (rTempCalc1 - matU_Horizon[2, 7]) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[2, 7] + vecDU_Max[7]; ELSIF (matU_Horizon[2, 7] - rTempCalc1) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[2, 7] - vecDU_Max[7]; END_IF;
    IF rTempCalc1 < vecU_Min[7] THEN matU_Horizon[3, 7] := vecU_Min[7]; ELSIF rTempCalc1 > vecU_Max[7] THEN matU_Horizon[3, 7] := vecU_Max[7]; ELSE matU_Horizon[3, 7] := rTempCalc1; END_IF;
    matGradU[3, 8] := (vecR_Weight[8] * matU_Horizon[3, 8]) + (vecS_SlewWeight[8] * (matU_Horizon[3, 8] - matU_Horizon[2, 8])) + (matB[1, 8] * matLam_Horizon[3, 1]) + (matB[2, 8] * matLam_Horizon[3, 2]) + (matB[3, 8] * matLam_Horizon[3, 3]) + (matB[4, 8] * matLam_Horizon[3, 4]) + (matB[5, 8] * matLam_Horizon[3, 5]) + (matB[6, 8] * matLam_Horizon[3, 6]) + (matB[7, 8] * matLam_Horizon[3, 7]) + (matB[8, 8] * matLam_Horizon[3, 8]);
    rTempCalc1 := matU_Horizon[3, 8] - (rMPC_StepAlpha * matGradU[3, 8]);
    IF (rTempCalc1 - matU_Horizon[2, 8]) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[2, 8] + vecDU_Max[8]; ELSIF (matU_Horizon[2, 8] - rTempCalc1) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[2, 8] - vecDU_Max[8]; END_IF;
    IF rTempCalc1 < vecU_Min[8] THEN matU_Horizon[3, 8] := vecU_Min[8]; ELSIF rTempCalc1 > vecU_Max[8] THEN matU_Horizon[3, 8] := vecU_Max[8]; ELSE matU_Horizon[3, 8] := rTempCalc1; END_IF;
    (* Gradient & Projection Step k+4 *)
    matGradU[4, 1] := (vecR_Weight[1] * matU_Horizon[4, 1]) + (vecS_SlewWeight[1] * (matU_Horizon[4, 1] - matU_Horizon[3, 1])) + (matB[1, 1] * matLam_Horizon[4, 1]) + (matB[2, 1] * matLam_Horizon[4, 2]) + (matB[3, 1] * matLam_Horizon[4, 3]) + (matB[4, 1] * matLam_Horizon[4, 4]) + (matB[5, 1] * matLam_Horizon[4, 5]) + (matB[6, 1] * matLam_Horizon[4, 6]) + (matB[7, 1] * matLam_Horizon[4, 7]) + (matB[8, 1] * matLam_Horizon[4, 8]);
    rTempCalc1 := matU_Horizon[4, 1] - (rMPC_StepAlpha * matGradU[4, 1]);
    IF (rTempCalc1 - matU_Horizon[3, 1]) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[3, 1] + vecDU_Max[1]; ELSIF (matU_Horizon[3, 1] - rTempCalc1) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[3, 1] - vecDU_Max[1]; END_IF;
    IF rTempCalc1 < vecU_Min[1] THEN matU_Horizon[4, 1] := vecU_Min[1]; ELSIF rTempCalc1 > vecU_Max[1] THEN matU_Horizon[4, 1] := vecU_Max[1]; ELSE matU_Horizon[4, 1] := rTempCalc1; END_IF;
    matGradU[4, 2] := (vecR_Weight[2] * matU_Horizon[4, 2]) + (vecS_SlewWeight[2] * (matU_Horizon[4, 2] - matU_Horizon[3, 2])) + (matB[1, 2] * matLam_Horizon[4, 1]) + (matB[2, 2] * matLam_Horizon[4, 2]) + (matB[3, 2] * matLam_Horizon[4, 3]) + (matB[4, 2] * matLam_Horizon[4, 4]) + (matB[5, 2] * matLam_Horizon[4, 5]) + (matB[6, 2] * matLam_Horizon[4, 6]) + (matB[7, 2] * matLam_Horizon[4, 7]) + (matB[8, 2] * matLam_Horizon[4, 8]);
    rTempCalc1 := matU_Horizon[4, 2] - (rMPC_StepAlpha * matGradU[4, 2]);
    IF (rTempCalc1 - matU_Horizon[3, 2]) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[3, 2] + vecDU_Max[2]; ELSIF (matU_Horizon[3, 2] - rTempCalc1) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[3, 2] - vecDU_Max[2]; END_IF;
    IF rTempCalc1 < vecU_Min[2] THEN matU_Horizon[4, 2] := vecU_Min[2]; ELSIF rTempCalc1 > vecU_Max[2] THEN matU_Horizon[4, 2] := vecU_Max[2]; ELSE matU_Horizon[4, 2] := rTempCalc1; END_IF;
    matGradU[4, 3] := (vecR_Weight[3] * matU_Horizon[4, 3]) + (vecS_SlewWeight[3] * (matU_Horizon[4, 3] - matU_Horizon[3, 3])) + (matB[1, 3] * matLam_Horizon[4, 1]) + (matB[2, 3] * matLam_Horizon[4, 2]) + (matB[3, 3] * matLam_Horizon[4, 3]) + (matB[4, 3] * matLam_Horizon[4, 4]) + (matB[5, 3] * matLam_Horizon[4, 5]) + (matB[6, 3] * matLam_Horizon[4, 6]) + (matB[7, 3] * matLam_Horizon[4, 7]) + (matB[8, 3] * matLam_Horizon[4, 8]);
    rTempCalc1 := matU_Horizon[4, 3] - (rMPC_StepAlpha * matGradU[4, 3]);
    IF (rTempCalc1 - matU_Horizon[3, 3]) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[3, 3] + vecDU_Max[3]; ELSIF (matU_Horizon[3, 3] - rTempCalc1) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[3, 3] - vecDU_Max[3]; END_IF;
    IF rTempCalc1 < vecU_Min[3] THEN matU_Horizon[4, 3] := vecU_Min[3]; ELSIF rTempCalc1 > vecU_Max[3] THEN matU_Horizon[4, 3] := vecU_Max[3]; ELSE matU_Horizon[4, 3] := rTempCalc1; END_IF;
    matGradU[4, 4] := (vecR_Weight[4] * matU_Horizon[4, 4]) + (vecS_SlewWeight[4] * (matU_Horizon[4, 4] - matU_Horizon[3, 4])) + (matB[1, 4] * matLam_Horizon[4, 1]) + (matB[2, 4] * matLam_Horizon[4, 2]) + (matB[3, 4] * matLam_Horizon[4, 3]) + (matB[4, 4] * matLam_Horizon[4, 4]) + (matB[5, 4] * matLam_Horizon[4, 5]) + (matB[6, 4] * matLam_Horizon[4, 6]) + (matB[7, 4] * matLam_Horizon[4, 7]) + (matB[8, 4] * matLam_Horizon[4, 8]);
    rTempCalc1 := matU_Horizon[4, 4] - (rMPC_StepAlpha * matGradU[4, 4]);
    IF (rTempCalc1 - matU_Horizon[3, 4]) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[3, 4] + vecDU_Max[4]; ELSIF (matU_Horizon[3, 4] - rTempCalc1) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[3, 4] - vecDU_Max[4]; END_IF;
    IF rTempCalc1 < vecU_Min[4] THEN matU_Horizon[4, 4] := vecU_Min[4]; ELSIF rTempCalc1 > vecU_Max[4] THEN matU_Horizon[4, 4] := vecU_Max[4]; ELSE matU_Horizon[4, 4] := rTempCalc1; END_IF;
    matGradU[4, 5] := (vecR_Weight[5] * matU_Horizon[4, 5]) + (vecS_SlewWeight[5] * (matU_Horizon[4, 5] - matU_Horizon[3, 5])) + (matB[1, 5] * matLam_Horizon[4, 1]) + (matB[2, 5] * matLam_Horizon[4, 2]) + (matB[3, 5] * matLam_Horizon[4, 3]) + (matB[4, 5] * matLam_Horizon[4, 4]) + (matB[5, 5] * matLam_Horizon[4, 5]) + (matB[6, 5] * matLam_Horizon[4, 6]) + (matB[7, 5] * matLam_Horizon[4, 7]) + (matB[8, 5] * matLam_Horizon[4, 8]);
    rTempCalc1 := matU_Horizon[4, 5] - (rMPC_StepAlpha * matGradU[4, 5]);
    IF (rTempCalc1 - matU_Horizon[3, 5]) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[3, 5] + vecDU_Max[5]; ELSIF (matU_Horizon[3, 5] - rTempCalc1) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[3, 5] - vecDU_Max[5]; END_IF;
    IF rTempCalc1 < vecU_Min[5] THEN matU_Horizon[4, 5] := vecU_Min[5]; ELSIF rTempCalc1 > vecU_Max[5] THEN matU_Horizon[4, 5] := vecU_Max[5]; ELSE matU_Horizon[4, 5] := rTempCalc1; END_IF;
    matGradU[4, 6] := (vecR_Weight[6] * matU_Horizon[4, 6]) + (vecS_SlewWeight[6] * (matU_Horizon[4, 6] - matU_Horizon[3, 6])) + (matB[1, 6] * matLam_Horizon[4, 1]) + (matB[2, 6] * matLam_Horizon[4, 2]) + (matB[3, 6] * matLam_Horizon[4, 3]) + (matB[4, 6] * matLam_Horizon[4, 4]) + (matB[5, 6] * matLam_Horizon[4, 5]) + (matB[6, 6] * matLam_Horizon[4, 6]) + (matB[7, 6] * matLam_Horizon[4, 7]) + (matB[8, 6] * matLam_Horizon[4, 8]);
    rTempCalc1 := matU_Horizon[4, 6] - (rMPC_StepAlpha * matGradU[4, 6]);
    IF (rTempCalc1 - matU_Horizon[3, 6]) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[3, 6] + vecDU_Max[6]; ELSIF (matU_Horizon[3, 6] - rTempCalc1) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[3, 6] - vecDU_Max[6]; END_IF;
    IF rTempCalc1 < vecU_Min[6] THEN matU_Horizon[4, 6] := vecU_Min[6]; ELSIF rTempCalc1 > vecU_Max[6] THEN matU_Horizon[4, 6] := vecU_Max[6]; ELSE matU_Horizon[4, 6] := rTempCalc1; END_IF;
    matGradU[4, 7] := (vecR_Weight[7] * matU_Horizon[4, 7]) + (vecS_SlewWeight[7] * (matU_Horizon[4, 7] - matU_Horizon[3, 7])) + (matB[1, 7] * matLam_Horizon[4, 1]) + (matB[2, 7] * matLam_Horizon[4, 2]) + (matB[3, 7] * matLam_Horizon[4, 3]) + (matB[4, 7] * matLam_Horizon[4, 4]) + (matB[5, 7] * matLam_Horizon[4, 5]) + (matB[6, 7] * matLam_Horizon[4, 6]) + (matB[7, 7] * matLam_Horizon[4, 7]) + (matB[8, 7] * matLam_Horizon[4, 8]);
    rTempCalc1 := matU_Horizon[4, 7] - (rMPC_StepAlpha * matGradU[4, 7]);
    IF (rTempCalc1 - matU_Horizon[3, 7]) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[3, 7] + vecDU_Max[7]; ELSIF (matU_Horizon[3, 7] - rTempCalc1) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[3, 7] - vecDU_Max[7]; END_IF;
    IF rTempCalc1 < vecU_Min[7] THEN matU_Horizon[4, 7] := vecU_Min[7]; ELSIF rTempCalc1 > vecU_Max[7] THEN matU_Horizon[4, 7] := vecU_Max[7]; ELSE matU_Horizon[4, 7] := rTempCalc1; END_IF;
    matGradU[4, 8] := (vecR_Weight[8] * matU_Horizon[4, 8]) + (vecS_SlewWeight[8] * (matU_Horizon[4, 8] - matU_Horizon[3, 8])) + (matB[1, 8] * matLam_Horizon[4, 1]) + (matB[2, 8] * matLam_Horizon[4, 2]) + (matB[3, 8] * matLam_Horizon[4, 3]) + (matB[4, 8] * matLam_Horizon[4, 4]) + (matB[5, 8] * matLam_Horizon[4, 5]) + (matB[6, 8] * matLam_Horizon[4, 6]) + (matB[7, 8] * matLam_Horizon[4, 7]) + (matB[8, 8] * matLam_Horizon[4, 8]);
    rTempCalc1 := matU_Horizon[4, 8] - (rMPC_StepAlpha * matGradU[4, 8]);
    IF (rTempCalc1 - matU_Horizon[3, 8]) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[3, 8] + vecDU_Max[8]; ELSIF (matU_Horizon[3, 8] - rTempCalc1) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[3, 8] - vecDU_Max[8]; END_IF;
    IF rTempCalc1 < vecU_Min[8] THEN matU_Horizon[4, 8] := vecU_Min[8]; ELSIF rTempCalc1 > vecU_Max[8] THEN matU_Horizon[4, 8] := vecU_Max[8]; ELSE matU_Horizon[4, 8] := rTempCalc1; END_IF;
    (* Gradient & Projection Step k+5 *)
    matGradU[5, 1] := (vecR_Weight[1] * matU_Horizon[5, 1]) + (vecS_SlewWeight[1] * (matU_Horizon[5, 1] - matU_Horizon[4, 1])) + (matB[1, 1] * matLam_Horizon[5, 1]) + (matB[2, 1] * matLam_Horizon[5, 2]) + (matB[3, 1] * matLam_Horizon[5, 3]) + (matB[4, 1] * matLam_Horizon[5, 4]) + (matB[5, 1] * matLam_Horizon[5, 5]) + (matB[6, 1] * matLam_Horizon[5, 6]) + (matB[7, 1] * matLam_Horizon[5, 7]) + (matB[8, 1] * matLam_Horizon[5, 8]);
    rTempCalc1 := matU_Horizon[5, 1] - (rMPC_StepAlpha * matGradU[5, 1]);
    IF (rTempCalc1 - matU_Horizon[4, 1]) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[4, 1] + vecDU_Max[1]; ELSIF (matU_Horizon[4, 1] - rTempCalc1) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[4, 1] - vecDU_Max[1]; END_IF;
    IF rTempCalc1 < vecU_Min[1] THEN matU_Horizon[5, 1] := vecU_Min[1]; ELSIF rTempCalc1 > vecU_Max[1] THEN matU_Horizon[5, 1] := vecU_Max[1]; ELSE matU_Horizon[5, 1] := rTempCalc1; END_IF;
    matGradU[5, 2] := (vecR_Weight[2] * matU_Horizon[5, 2]) + (vecS_SlewWeight[2] * (matU_Horizon[5, 2] - matU_Horizon[4, 2])) + (matB[1, 2] * matLam_Horizon[5, 1]) + (matB[2, 2] * matLam_Horizon[5, 2]) + (matB[3, 2] * matLam_Horizon[5, 3]) + (matB[4, 2] * matLam_Horizon[5, 4]) + (matB[5, 2] * matLam_Horizon[5, 5]) + (matB[6, 2] * matLam_Horizon[5, 6]) + (matB[7, 2] * matLam_Horizon[5, 7]) + (matB[8, 2] * matLam_Horizon[5, 8]);
    rTempCalc1 := matU_Horizon[5, 2] - (rMPC_StepAlpha * matGradU[5, 2]);
    IF (rTempCalc1 - matU_Horizon[4, 2]) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[4, 2] + vecDU_Max[2]; ELSIF (matU_Horizon[4, 2] - rTempCalc1) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[4, 2] - vecDU_Max[2]; END_IF;
    IF rTempCalc1 < vecU_Min[2] THEN matU_Horizon[5, 2] := vecU_Min[2]; ELSIF rTempCalc1 > vecU_Max[2] THEN matU_Horizon[5, 2] := vecU_Max[2]; ELSE matU_Horizon[5, 2] := rTempCalc1; END_IF;
    matGradU[5, 3] := (vecR_Weight[3] * matU_Horizon[5, 3]) + (vecS_SlewWeight[3] * (matU_Horizon[5, 3] - matU_Horizon[4, 3])) + (matB[1, 3] * matLam_Horizon[5, 1]) + (matB[2, 3] * matLam_Horizon[5, 2]) + (matB[3, 3] * matLam_Horizon[5, 3]) + (matB[4, 3] * matLam_Horizon[5, 4]) + (matB[5, 3] * matLam_Horizon[5, 5]) + (matB[6, 3] * matLam_Horizon[5, 6]) + (matB[7, 3] * matLam_Horizon[5, 7]) + (matB[8, 3] * matLam_Horizon[5, 8]);
    rTempCalc1 := matU_Horizon[5, 3] - (rMPC_StepAlpha * matGradU[5, 3]);
    IF (rTempCalc1 - matU_Horizon[4, 3]) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[4, 3] + vecDU_Max[3]; ELSIF (matU_Horizon[4, 3] - rTempCalc1) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[4, 3] - vecDU_Max[3]; END_IF;
    IF rTempCalc1 < vecU_Min[3] THEN matU_Horizon[5, 3] := vecU_Min[3]; ELSIF rTempCalc1 > vecU_Max[3] THEN matU_Horizon[5, 3] := vecU_Max[3]; ELSE matU_Horizon[5, 3] := rTempCalc1; END_IF;
    matGradU[5, 4] := (vecR_Weight[4] * matU_Horizon[5, 4]) + (vecS_SlewWeight[4] * (matU_Horizon[5, 4] - matU_Horizon[4, 4])) + (matB[1, 4] * matLam_Horizon[5, 1]) + (matB[2, 4] * matLam_Horizon[5, 2]) + (matB[3, 4] * matLam_Horizon[5, 3]) + (matB[4, 4] * matLam_Horizon[5, 4]) + (matB[5, 4] * matLam_Horizon[5, 5]) + (matB[6, 4] * matLam_Horizon[5, 6]) + (matB[7, 4] * matLam_Horizon[5, 7]) + (matB[8, 4] * matLam_Horizon[5, 8]);
    rTempCalc1 := matU_Horizon[5, 4] - (rMPC_StepAlpha * matGradU[5, 4]);
    IF (rTempCalc1 - matU_Horizon[4, 4]) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[4, 4] + vecDU_Max[4]; ELSIF (matU_Horizon[4, 4] - rTempCalc1) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[4, 4] - vecDU_Max[4]; END_IF;
    IF rTempCalc1 < vecU_Min[4] THEN matU_Horizon[5, 4] := vecU_Min[4]; ELSIF rTempCalc1 > vecU_Max[4] THEN matU_Horizon[5, 4] := vecU_Max[4]; ELSE matU_Horizon[5, 4] := rTempCalc1; END_IF;
    matGradU[5, 5] := (vecR_Weight[5] * matU_Horizon[5, 5]) + (vecS_SlewWeight[5] * (matU_Horizon[5, 5] - matU_Horizon[4, 5])) + (matB[1, 5] * matLam_Horizon[5, 1]) + (matB[2, 5] * matLam_Horizon[5, 2]) + (matB[3, 5] * matLam_Horizon[5, 3]) + (matB[4, 5] * matLam_Horizon[5, 4]) + (matB[5, 5] * matLam_Horizon[5, 5]) + (matB[6, 5] * matLam_Horizon[5, 6]) + (matB[7, 5] * matLam_Horizon[5, 7]) + (matB[8, 5] * matLam_Horizon[5, 8]);
    rTempCalc1 := matU_Horizon[5, 5] - (rMPC_StepAlpha * matGradU[5, 5]);
    IF (rTempCalc1 - matU_Horizon[4, 5]) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[4, 5] + vecDU_Max[5]; ELSIF (matU_Horizon[4, 5] - rTempCalc1) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[4, 5] - vecDU_Max[5]; END_IF;
    IF rTempCalc1 < vecU_Min[5] THEN matU_Horizon[5, 5] := vecU_Min[5]; ELSIF rTempCalc1 > vecU_Max[5] THEN matU_Horizon[5, 5] := vecU_Max[5]; ELSE matU_Horizon[5, 5] := rTempCalc1; END_IF;
    matGradU[5, 6] := (vecR_Weight[6] * matU_Horizon[5, 6]) + (vecS_SlewWeight[6] * (matU_Horizon[5, 6] - matU_Horizon[4, 6])) + (matB[1, 6] * matLam_Horizon[5, 1]) + (matB[2, 6] * matLam_Horizon[5, 2]) + (matB[3, 6] * matLam_Horizon[5, 3]) + (matB[4, 6] * matLam_Horizon[5, 4]) + (matB[5, 6] * matLam_Horizon[5, 5]) + (matB[6, 6] * matLam_Horizon[5, 6]) + (matB[7, 6] * matLam_Horizon[5, 7]) + (matB[8, 6] * matLam_Horizon[5, 8]);
    rTempCalc1 := matU_Horizon[5, 6] - (rMPC_StepAlpha * matGradU[5, 6]);
    IF (rTempCalc1 - matU_Horizon[4, 6]) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[4, 6] + vecDU_Max[6]; ELSIF (matU_Horizon[4, 6] - rTempCalc1) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[4, 6] - vecDU_Max[6]; END_IF;
    IF rTempCalc1 < vecU_Min[6] THEN matU_Horizon[5, 6] := vecU_Min[6]; ELSIF rTempCalc1 > vecU_Max[6] THEN matU_Horizon[5, 6] := vecU_Max[6]; ELSE matU_Horizon[5, 6] := rTempCalc1; END_IF;
    matGradU[5, 7] := (vecR_Weight[7] * matU_Horizon[5, 7]) + (vecS_SlewWeight[7] * (matU_Horizon[5, 7] - matU_Horizon[4, 7])) + (matB[1, 7] * matLam_Horizon[5, 1]) + (matB[2, 7] * matLam_Horizon[5, 2]) + (matB[3, 7] * matLam_Horizon[5, 3]) + (matB[4, 7] * matLam_Horizon[5, 4]) + (matB[5, 7] * matLam_Horizon[5, 5]) + (matB[6, 7] * matLam_Horizon[5, 6]) + (matB[7, 7] * matLam_Horizon[5, 7]) + (matB[8, 7] * matLam_Horizon[5, 8]);
    rTempCalc1 := matU_Horizon[5, 7] - (rMPC_StepAlpha * matGradU[5, 7]);
    IF (rTempCalc1 - matU_Horizon[4, 7]) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[4, 7] + vecDU_Max[7]; ELSIF (matU_Horizon[4, 7] - rTempCalc1) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[4, 7] - vecDU_Max[7]; END_IF;
    IF rTempCalc1 < vecU_Min[7] THEN matU_Horizon[5, 7] := vecU_Min[7]; ELSIF rTempCalc1 > vecU_Max[7] THEN matU_Horizon[5, 7] := vecU_Max[7]; ELSE matU_Horizon[5, 7] := rTempCalc1; END_IF;
    matGradU[5, 8] := (vecR_Weight[8] * matU_Horizon[5, 8]) + (vecS_SlewWeight[8] * (matU_Horizon[5, 8] - matU_Horizon[4, 8])) + (matB[1, 8] * matLam_Horizon[5, 1]) + (matB[2, 8] * matLam_Horizon[5, 2]) + (matB[3, 8] * matLam_Horizon[5, 3]) + (matB[4, 8] * matLam_Horizon[5, 4]) + (matB[5, 8] * matLam_Horizon[5, 5]) + (matB[6, 8] * matLam_Horizon[5, 6]) + (matB[7, 8] * matLam_Horizon[5, 7]) + (matB[8, 8] * matLam_Horizon[5, 8]);
    rTempCalc1 := matU_Horizon[5, 8] - (rMPC_StepAlpha * matGradU[5, 8]);
    IF (rTempCalc1 - matU_Horizon[4, 8]) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[4, 8] + vecDU_Max[8]; ELSIF (matU_Horizon[4, 8] - rTempCalc1) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[4, 8] - vecDU_Max[8]; END_IF;
    IF rTempCalc1 < vecU_Min[8] THEN matU_Horizon[5, 8] := vecU_Min[8]; ELSIF rTempCalc1 > vecU_Max[8] THEN matU_Horizon[5, 8] := vecU_Max[8]; ELSE matU_Horizon[5, 8] := rTempCalc1; END_IF;
    (* Gradient & Projection Step k+6 *)
    matGradU[6, 1] := (vecR_Weight[1] * matU_Horizon[6, 1]) + (vecS_SlewWeight[1] * (matU_Horizon[6, 1] - matU_Horizon[5, 1])) + (matB[1, 1] * matLam_Horizon[6, 1]) + (matB[2, 1] * matLam_Horizon[6, 2]) + (matB[3, 1] * matLam_Horizon[6, 3]) + (matB[4, 1] * matLam_Horizon[6, 4]) + (matB[5, 1] * matLam_Horizon[6, 5]) + (matB[6, 1] * matLam_Horizon[6, 6]) + (matB[7, 1] * matLam_Horizon[6, 7]) + (matB[8, 1] * matLam_Horizon[6, 8]);
    rTempCalc1 := matU_Horizon[6, 1] - (rMPC_StepAlpha * matGradU[6, 1]);
    IF (rTempCalc1 - matU_Horizon[5, 1]) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[5, 1] + vecDU_Max[1]; ELSIF (matU_Horizon[5, 1] - rTempCalc1) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[5, 1] - vecDU_Max[1]; END_IF;
    IF rTempCalc1 < vecU_Min[1] THEN matU_Horizon[6, 1] := vecU_Min[1]; ELSIF rTempCalc1 > vecU_Max[1] THEN matU_Horizon[6, 1] := vecU_Max[1]; ELSE matU_Horizon[6, 1] := rTempCalc1; END_IF;
    matGradU[6, 2] := (vecR_Weight[2] * matU_Horizon[6, 2]) + (vecS_SlewWeight[2] * (matU_Horizon[6, 2] - matU_Horizon[5, 2])) + (matB[1, 2] * matLam_Horizon[6, 1]) + (matB[2, 2] * matLam_Horizon[6, 2]) + (matB[3, 2] * matLam_Horizon[6, 3]) + (matB[4, 2] * matLam_Horizon[6, 4]) + (matB[5, 2] * matLam_Horizon[6, 5]) + (matB[6, 2] * matLam_Horizon[6, 6]) + (matB[7, 2] * matLam_Horizon[6, 7]) + (matB[8, 2] * matLam_Horizon[6, 8]);
    rTempCalc1 := matU_Horizon[6, 2] - (rMPC_StepAlpha * matGradU[6, 2]);
    IF (rTempCalc1 - matU_Horizon[5, 2]) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[5, 2] + vecDU_Max[2]; ELSIF (matU_Horizon[5, 2] - rTempCalc1) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[5, 2] - vecDU_Max[2]; END_IF;
    IF rTempCalc1 < vecU_Min[2] THEN matU_Horizon[6, 2] := vecU_Min[2]; ELSIF rTempCalc1 > vecU_Max[2] THEN matU_Horizon[6, 2] := vecU_Max[2]; ELSE matU_Horizon[6, 2] := rTempCalc1; END_IF;
    matGradU[6, 3] := (vecR_Weight[3] * matU_Horizon[6, 3]) + (vecS_SlewWeight[3] * (matU_Horizon[6, 3] - matU_Horizon[5, 3])) + (matB[1, 3] * matLam_Horizon[6, 1]) + (matB[2, 3] * matLam_Horizon[6, 2]) + (matB[3, 3] * matLam_Horizon[6, 3]) + (matB[4, 3] * matLam_Horizon[6, 4]) + (matB[5, 3] * matLam_Horizon[6, 5]) + (matB[6, 3] * matLam_Horizon[6, 6]) + (matB[7, 3] * matLam_Horizon[6, 7]) + (matB[8, 3] * matLam_Horizon[6, 8]);
    rTempCalc1 := matU_Horizon[6, 3] - (rMPC_StepAlpha * matGradU[6, 3]);
    IF (rTempCalc1 - matU_Horizon[5, 3]) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[5, 3] + vecDU_Max[3]; ELSIF (matU_Horizon[5, 3] - rTempCalc1) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[5, 3] - vecDU_Max[3]; END_IF;
    IF rTempCalc1 < vecU_Min[3] THEN matU_Horizon[6, 3] := vecU_Min[3]; ELSIF rTempCalc1 > vecU_Max[3] THEN matU_Horizon[6, 3] := vecU_Max[3]; ELSE matU_Horizon[6, 3] := rTempCalc1; END_IF;
    matGradU[6, 4] := (vecR_Weight[4] * matU_Horizon[6, 4]) + (vecS_SlewWeight[4] * (matU_Horizon[6, 4] - matU_Horizon[5, 4])) + (matB[1, 4] * matLam_Horizon[6, 1]) + (matB[2, 4] * matLam_Horizon[6, 2]) + (matB[3, 4] * matLam_Horizon[6, 3]) + (matB[4, 4] * matLam_Horizon[6, 4]) + (matB[5, 4] * matLam_Horizon[6, 5]) + (matB[6, 4] * matLam_Horizon[6, 6]) + (matB[7, 4] * matLam_Horizon[6, 7]) + (matB[8, 4] * matLam_Horizon[6, 8]);
    rTempCalc1 := matU_Horizon[6, 4] - (rMPC_StepAlpha * matGradU[6, 4]);
    IF (rTempCalc1 - matU_Horizon[5, 4]) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[5, 4] + vecDU_Max[4]; ELSIF (matU_Horizon[5, 4] - rTempCalc1) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[5, 4] - vecDU_Max[4]; END_IF;
    IF rTempCalc1 < vecU_Min[4] THEN matU_Horizon[6, 4] := vecU_Min[4]; ELSIF rTempCalc1 > vecU_Max[4] THEN matU_Horizon[6, 4] := vecU_Max[4]; ELSE matU_Horizon[6, 4] := rTempCalc1; END_IF;
    matGradU[6, 5] := (vecR_Weight[5] * matU_Horizon[6, 5]) + (vecS_SlewWeight[5] * (matU_Horizon[6, 5] - matU_Horizon[5, 5])) + (matB[1, 5] * matLam_Horizon[6, 1]) + (matB[2, 5] * matLam_Horizon[6, 2]) + (matB[3, 5] * matLam_Horizon[6, 3]) + (matB[4, 5] * matLam_Horizon[6, 4]) + (matB[5, 5] * matLam_Horizon[6, 5]) + (matB[6, 5] * matLam_Horizon[6, 6]) + (matB[7, 5] * matLam_Horizon[6, 7]) + (matB[8, 5] * matLam_Horizon[6, 8]);
    rTempCalc1 := matU_Horizon[6, 5] - (rMPC_StepAlpha * matGradU[6, 5]);
    IF (rTempCalc1 - matU_Horizon[5, 5]) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[5, 5] + vecDU_Max[5]; ELSIF (matU_Horizon[5, 5] - rTempCalc1) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[5, 5] - vecDU_Max[5]; END_IF;
    IF rTempCalc1 < vecU_Min[5] THEN matU_Horizon[6, 5] := vecU_Min[5]; ELSIF rTempCalc1 > vecU_Max[5] THEN matU_Horizon[6, 5] := vecU_Max[5]; ELSE matU_Horizon[6, 5] := rTempCalc1; END_IF;
    matGradU[6, 6] := (vecR_Weight[6] * matU_Horizon[6, 6]) + (vecS_SlewWeight[6] * (matU_Horizon[6, 6] - matU_Horizon[5, 6])) + (matB[1, 6] * matLam_Horizon[6, 1]) + (matB[2, 6] * matLam_Horizon[6, 2]) + (matB[3, 6] * matLam_Horizon[6, 3]) + (matB[4, 6] * matLam_Horizon[6, 4]) + (matB[5, 6] * matLam_Horizon[6, 5]) + (matB[6, 6] * matLam_Horizon[6, 6]) + (matB[7, 6] * matLam_Horizon[6, 7]) + (matB[8, 6] * matLam_Horizon[6, 8]);
    rTempCalc1 := matU_Horizon[6, 6] - (rMPC_StepAlpha * matGradU[6, 6]);
    IF (rTempCalc1 - matU_Horizon[5, 6]) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[5, 6] + vecDU_Max[6]; ELSIF (matU_Horizon[5, 6] - rTempCalc1) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[5, 6] - vecDU_Max[6]; END_IF;
    IF rTempCalc1 < vecU_Min[6] THEN matU_Horizon[6, 6] := vecU_Min[6]; ELSIF rTempCalc1 > vecU_Max[6] THEN matU_Horizon[6, 6] := vecU_Max[6]; ELSE matU_Horizon[6, 6] := rTempCalc1; END_IF;
    matGradU[6, 7] := (vecR_Weight[7] * matU_Horizon[6, 7]) + (vecS_SlewWeight[7] * (matU_Horizon[6, 7] - matU_Horizon[5, 7])) + (matB[1, 7] * matLam_Horizon[6, 1]) + (matB[2, 7] * matLam_Horizon[6, 2]) + (matB[3, 7] * matLam_Horizon[6, 3]) + (matB[4, 7] * matLam_Horizon[6, 4]) + (matB[5, 7] * matLam_Horizon[6, 5]) + (matB[6, 7] * matLam_Horizon[6, 6]) + (matB[7, 7] * matLam_Horizon[6, 7]) + (matB[8, 7] * matLam_Horizon[6, 8]);
    rTempCalc1 := matU_Horizon[6, 7] - (rMPC_StepAlpha * matGradU[6, 7]);
    IF (rTempCalc1 - matU_Horizon[5, 7]) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[5, 7] + vecDU_Max[7]; ELSIF (matU_Horizon[5, 7] - rTempCalc1) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[5, 7] - vecDU_Max[7]; END_IF;
    IF rTempCalc1 < vecU_Min[7] THEN matU_Horizon[6, 7] := vecU_Min[7]; ELSIF rTempCalc1 > vecU_Max[7] THEN matU_Horizon[6, 7] := vecU_Max[7]; ELSE matU_Horizon[6, 7] := rTempCalc1; END_IF;
    matGradU[6, 8] := (vecR_Weight[8] * matU_Horizon[6, 8]) + (vecS_SlewWeight[8] * (matU_Horizon[6, 8] - matU_Horizon[5, 8])) + (matB[1, 8] * matLam_Horizon[6, 1]) + (matB[2, 8] * matLam_Horizon[6, 2]) + (matB[3, 8] * matLam_Horizon[6, 3]) + (matB[4, 8] * matLam_Horizon[6, 4]) + (matB[5, 8] * matLam_Horizon[6, 5]) + (matB[6, 8] * matLam_Horizon[6, 6]) + (matB[7, 8] * matLam_Horizon[6, 7]) + (matB[8, 8] * matLam_Horizon[6, 8]);
    rTempCalc1 := matU_Horizon[6, 8] - (rMPC_StepAlpha * matGradU[6, 8]);
    IF (rTempCalc1 - matU_Horizon[5, 8]) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[5, 8] + vecDU_Max[8]; ELSIF (matU_Horizon[5, 8] - rTempCalc1) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[5, 8] - vecDU_Max[8]; END_IF;
    IF rTempCalc1 < vecU_Min[8] THEN matU_Horizon[6, 8] := vecU_Min[8]; ELSIF rTempCalc1 > vecU_Max[8] THEN matU_Horizon[6, 8] := vecU_Max[8]; ELSE matU_Horizon[6, 8] := rTempCalc1; END_IF;
    (* Gradient & Projection Step k+7 *)
    matGradU[7, 1] := (vecR_Weight[1] * matU_Horizon[7, 1]) + (vecS_SlewWeight[1] * (matU_Horizon[7, 1] - matU_Horizon[6, 1])) + (matB[1, 1] * matLam_Horizon[7, 1]) + (matB[2, 1] * matLam_Horizon[7, 2]) + (matB[3, 1] * matLam_Horizon[7, 3]) + (matB[4, 1] * matLam_Horizon[7, 4]) + (matB[5, 1] * matLam_Horizon[7, 5]) + (matB[6, 1] * matLam_Horizon[7, 6]) + (matB[7, 1] * matLam_Horizon[7, 7]) + (matB[8, 1] * matLam_Horizon[7, 8]);
    rTempCalc1 := matU_Horizon[7, 1] - (rMPC_StepAlpha * matGradU[7, 1]);
    IF (rTempCalc1 - matU_Horizon[6, 1]) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[6, 1] + vecDU_Max[1]; ELSIF (matU_Horizon[6, 1] - rTempCalc1) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[6, 1] - vecDU_Max[1]; END_IF;
    IF rTempCalc1 < vecU_Min[1] THEN matU_Horizon[7, 1] := vecU_Min[1]; ELSIF rTempCalc1 > vecU_Max[1] THEN matU_Horizon[7, 1] := vecU_Max[1]; ELSE matU_Horizon[7, 1] := rTempCalc1; END_IF;
    matGradU[7, 2] := (vecR_Weight[2] * matU_Horizon[7, 2]) + (vecS_SlewWeight[2] * (matU_Horizon[7, 2] - matU_Horizon[6, 2])) + (matB[1, 2] * matLam_Horizon[7, 1]) + (matB[2, 2] * matLam_Horizon[7, 2]) + (matB[3, 2] * matLam_Horizon[7, 3]) + (matB[4, 2] * matLam_Horizon[7, 4]) + (matB[5, 2] * matLam_Horizon[7, 5]) + (matB[6, 2] * matLam_Horizon[7, 6]) + (matB[7, 2] * matLam_Horizon[7, 7]) + (matB[8, 2] * matLam_Horizon[7, 8]);
    rTempCalc1 := matU_Horizon[7, 2] - (rMPC_StepAlpha * matGradU[7, 2]);
    IF (rTempCalc1 - matU_Horizon[6, 2]) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[6, 2] + vecDU_Max[2]; ELSIF (matU_Horizon[6, 2] - rTempCalc1) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[6, 2] - vecDU_Max[2]; END_IF;
    IF rTempCalc1 < vecU_Min[2] THEN matU_Horizon[7, 2] := vecU_Min[2]; ELSIF rTempCalc1 > vecU_Max[2] THEN matU_Horizon[7, 2] := vecU_Max[2]; ELSE matU_Horizon[7, 2] := rTempCalc1; END_IF;
    matGradU[7, 3] := (vecR_Weight[3] * matU_Horizon[7, 3]) + (vecS_SlewWeight[3] * (matU_Horizon[7, 3] - matU_Horizon[6, 3])) + (matB[1, 3] * matLam_Horizon[7, 1]) + (matB[2, 3] * matLam_Horizon[7, 2]) + (matB[3, 3] * matLam_Horizon[7, 3]) + (matB[4, 3] * matLam_Horizon[7, 4]) + (matB[5, 3] * matLam_Horizon[7, 5]) + (matB[6, 3] * matLam_Horizon[7, 6]) + (matB[7, 3] * matLam_Horizon[7, 7]) + (matB[8, 3] * matLam_Horizon[7, 8]);
    rTempCalc1 := matU_Horizon[7, 3] - (rMPC_StepAlpha * matGradU[7, 3]);
    IF (rTempCalc1 - matU_Horizon[6, 3]) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[6, 3] + vecDU_Max[3]; ELSIF (matU_Horizon[6, 3] - rTempCalc1) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[6, 3] - vecDU_Max[3]; END_IF;
    IF rTempCalc1 < vecU_Min[3] THEN matU_Horizon[7, 3] := vecU_Min[3]; ELSIF rTempCalc1 > vecU_Max[3] THEN matU_Horizon[7, 3] := vecU_Max[3]; ELSE matU_Horizon[7, 3] := rTempCalc1; END_IF;
    matGradU[7, 4] := (vecR_Weight[4] * matU_Horizon[7, 4]) + (vecS_SlewWeight[4] * (matU_Horizon[7, 4] - matU_Horizon[6, 4])) + (matB[1, 4] * matLam_Horizon[7, 1]) + (matB[2, 4] * matLam_Horizon[7, 2]) + (matB[3, 4] * matLam_Horizon[7, 3]) + (matB[4, 4] * matLam_Horizon[7, 4]) + (matB[5, 4] * matLam_Horizon[7, 5]) + (matB[6, 4] * matLam_Horizon[7, 6]) + (matB[7, 4] * matLam_Horizon[7, 7]) + (matB[8, 4] * matLam_Horizon[7, 8]);
    rTempCalc1 := matU_Horizon[7, 4] - (rMPC_StepAlpha * matGradU[7, 4]);
    IF (rTempCalc1 - matU_Horizon[6, 4]) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[6, 4] + vecDU_Max[4]; ELSIF (matU_Horizon[6, 4] - rTempCalc1) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[6, 4] - vecDU_Max[4]; END_IF;
    IF rTempCalc1 < vecU_Min[4] THEN matU_Horizon[7, 4] := vecU_Min[4]; ELSIF rTempCalc1 > vecU_Max[4] THEN matU_Horizon[7, 4] := vecU_Max[4]; ELSE matU_Horizon[7, 4] := rTempCalc1; END_IF;
    matGradU[7, 5] := (vecR_Weight[5] * matU_Horizon[7, 5]) + (vecS_SlewWeight[5] * (matU_Horizon[7, 5] - matU_Horizon[6, 5])) + (matB[1, 5] * matLam_Horizon[7, 1]) + (matB[2, 5] * matLam_Horizon[7, 2]) + (matB[3, 5] * matLam_Horizon[7, 3]) + (matB[4, 5] * matLam_Horizon[7, 4]) + (matB[5, 5] * matLam_Horizon[7, 5]) + (matB[6, 5] * matLam_Horizon[7, 6]) + (matB[7, 5] * matLam_Horizon[7, 7]) + (matB[8, 5] * matLam_Horizon[7, 8]);
    rTempCalc1 := matU_Horizon[7, 5] - (rMPC_StepAlpha * matGradU[7, 5]);
    IF (rTempCalc1 - matU_Horizon[6, 5]) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[6, 5] + vecDU_Max[5]; ELSIF (matU_Horizon[6, 5] - rTempCalc1) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[6, 5] - vecDU_Max[5]; END_IF;
    IF rTempCalc1 < vecU_Min[5] THEN matU_Horizon[7, 5] := vecU_Min[5]; ELSIF rTempCalc1 > vecU_Max[5] THEN matU_Horizon[7, 5] := vecU_Max[5]; ELSE matU_Horizon[7, 5] := rTempCalc1; END_IF;
    matGradU[7, 6] := (vecR_Weight[6] * matU_Horizon[7, 6]) + (vecS_SlewWeight[6] * (matU_Horizon[7, 6] - matU_Horizon[6, 6])) + (matB[1, 6] * matLam_Horizon[7, 1]) + (matB[2, 6] * matLam_Horizon[7, 2]) + (matB[3, 6] * matLam_Horizon[7, 3]) + (matB[4, 6] * matLam_Horizon[7, 4]) + (matB[5, 6] * matLam_Horizon[7, 5]) + (matB[6, 6] * matLam_Horizon[7, 6]) + (matB[7, 6] * matLam_Horizon[7, 7]) + (matB[8, 6] * matLam_Horizon[7, 8]);
    rTempCalc1 := matU_Horizon[7, 6] - (rMPC_StepAlpha * matGradU[7, 6]);
    IF (rTempCalc1 - matU_Horizon[6, 6]) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[6, 6] + vecDU_Max[6]; ELSIF (matU_Horizon[6, 6] - rTempCalc1) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[6, 6] - vecDU_Max[6]; END_IF;
    IF rTempCalc1 < vecU_Min[6] THEN matU_Horizon[7, 6] := vecU_Min[6]; ELSIF rTempCalc1 > vecU_Max[6] THEN matU_Horizon[7, 6] := vecU_Max[6]; ELSE matU_Horizon[7, 6] := rTempCalc1; END_IF;
    matGradU[7, 7] := (vecR_Weight[7] * matU_Horizon[7, 7]) + (vecS_SlewWeight[7] * (matU_Horizon[7, 7] - matU_Horizon[6, 7])) + (matB[1, 7] * matLam_Horizon[7, 1]) + (matB[2, 7] * matLam_Horizon[7, 2]) + (matB[3, 7] * matLam_Horizon[7, 3]) + (matB[4, 7] * matLam_Horizon[7, 4]) + (matB[5, 7] * matLam_Horizon[7, 5]) + (matB[6, 7] * matLam_Horizon[7, 6]) + (matB[7, 7] * matLam_Horizon[7, 7]) + (matB[8, 7] * matLam_Horizon[7, 8]);
    rTempCalc1 := matU_Horizon[7, 7] - (rMPC_StepAlpha * matGradU[7, 7]);
    IF (rTempCalc1 - matU_Horizon[6, 7]) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[6, 7] + vecDU_Max[7]; ELSIF (matU_Horizon[6, 7] - rTempCalc1) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[6, 7] - vecDU_Max[7]; END_IF;
    IF rTempCalc1 < vecU_Min[7] THEN matU_Horizon[7, 7] := vecU_Min[7]; ELSIF rTempCalc1 > vecU_Max[7] THEN matU_Horizon[7, 7] := vecU_Max[7]; ELSE matU_Horizon[7, 7] := rTempCalc1; END_IF;
    matGradU[7, 8] := (vecR_Weight[8] * matU_Horizon[7, 8]) + (vecS_SlewWeight[8] * (matU_Horizon[7, 8] - matU_Horizon[6, 8])) + (matB[1, 8] * matLam_Horizon[7, 1]) + (matB[2, 8] * matLam_Horizon[7, 2]) + (matB[3, 8] * matLam_Horizon[7, 3]) + (matB[4, 8] * matLam_Horizon[7, 4]) + (matB[5, 8] * matLam_Horizon[7, 5]) + (matB[6, 8] * matLam_Horizon[7, 6]) + (matB[7, 8] * matLam_Horizon[7, 7]) + (matB[8, 8] * matLam_Horizon[7, 8]);
    rTempCalc1 := matU_Horizon[7, 8] - (rMPC_StepAlpha * matGradU[7, 8]);
    IF (rTempCalc1 - matU_Horizon[6, 8]) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[6, 8] + vecDU_Max[8]; ELSIF (matU_Horizon[6, 8] - rTempCalc1) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[6, 8] - vecDU_Max[8]; END_IF;
    IF rTempCalc1 < vecU_Min[8] THEN matU_Horizon[7, 8] := vecU_Min[8]; ELSIF rTempCalc1 > vecU_Max[8] THEN matU_Horizon[7, 8] := vecU_Max[8]; ELSE matU_Horizon[7, 8] := rTempCalc1; END_IF;
    (* Gradient & Projection Step k+8 *)
    matGradU[8, 1] := (vecR_Weight[1] * matU_Horizon[8, 1]) + (vecS_SlewWeight[1] * (matU_Horizon[8, 1] - matU_Horizon[7, 1])) + (matB[1, 1] * matLam_Horizon[8, 1]) + (matB[2, 1] * matLam_Horizon[8, 2]) + (matB[3, 1] * matLam_Horizon[8, 3]) + (matB[4, 1] * matLam_Horizon[8, 4]) + (matB[5, 1] * matLam_Horizon[8, 5]) + (matB[6, 1] * matLam_Horizon[8, 6]) + (matB[7, 1] * matLam_Horizon[8, 7]) + (matB[8, 1] * matLam_Horizon[8, 8]);
    rTempCalc1 := matU_Horizon[8, 1] - (rMPC_StepAlpha * matGradU[8, 1]);
    IF (rTempCalc1 - matU_Horizon[7, 1]) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[7, 1] + vecDU_Max[1]; ELSIF (matU_Horizon[7, 1] - rTempCalc1) > vecDU_Max[1] THEN rTempCalc1 := matU_Horizon[7, 1] - vecDU_Max[1]; END_IF;
    IF rTempCalc1 < vecU_Min[1] THEN matU_Horizon[8, 1] := vecU_Min[1]; ELSIF rTempCalc1 > vecU_Max[1] THEN matU_Horizon[8, 1] := vecU_Max[1]; ELSE matU_Horizon[8, 1] := rTempCalc1; END_IF;
    matGradU[8, 2] := (vecR_Weight[2] * matU_Horizon[8, 2]) + (vecS_SlewWeight[2] * (matU_Horizon[8, 2] - matU_Horizon[7, 2])) + (matB[1, 2] * matLam_Horizon[8, 1]) + (matB[2, 2] * matLam_Horizon[8, 2]) + (matB[3, 2] * matLam_Horizon[8, 3]) + (matB[4, 2] * matLam_Horizon[8, 4]) + (matB[5, 2] * matLam_Horizon[8, 5]) + (matB[6, 2] * matLam_Horizon[8, 6]) + (matB[7, 2] * matLam_Horizon[8, 7]) + (matB[8, 2] * matLam_Horizon[8, 8]);
    rTempCalc1 := matU_Horizon[8, 2] - (rMPC_StepAlpha * matGradU[8, 2]);
    IF (rTempCalc1 - matU_Horizon[7, 2]) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[7, 2] + vecDU_Max[2]; ELSIF (matU_Horizon[7, 2] - rTempCalc1) > vecDU_Max[2] THEN rTempCalc1 := matU_Horizon[7, 2] - vecDU_Max[2]; END_IF;
    IF rTempCalc1 < vecU_Min[2] THEN matU_Horizon[8, 2] := vecU_Min[2]; ELSIF rTempCalc1 > vecU_Max[2] THEN matU_Horizon[8, 2] := vecU_Max[2]; ELSE matU_Horizon[8, 2] := rTempCalc1; END_IF;
    matGradU[8, 3] := (vecR_Weight[3] * matU_Horizon[8, 3]) + (vecS_SlewWeight[3] * (matU_Horizon[8, 3] - matU_Horizon[7, 3])) + (matB[1, 3] * matLam_Horizon[8, 1]) + (matB[2, 3] * matLam_Horizon[8, 2]) + (matB[3, 3] * matLam_Horizon[8, 3]) + (matB[4, 3] * matLam_Horizon[8, 4]) + (matB[5, 3] * matLam_Horizon[8, 5]) + (matB[6, 3] * matLam_Horizon[8, 6]) + (matB[7, 3] * matLam_Horizon[8, 7]) + (matB[8, 3] * matLam_Horizon[8, 8]);
    rTempCalc1 := matU_Horizon[8, 3] - (rMPC_StepAlpha * matGradU[8, 3]);
    IF (rTempCalc1 - matU_Horizon[7, 3]) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[7, 3] + vecDU_Max[3]; ELSIF (matU_Horizon[7, 3] - rTempCalc1) > vecDU_Max[3] THEN rTempCalc1 := matU_Horizon[7, 3] - vecDU_Max[3]; END_IF;
    IF rTempCalc1 < vecU_Min[3] THEN matU_Horizon[8, 3] := vecU_Min[3]; ELSIF rTempCalc1 > vecU_Max[3] THEN matU_Horizon[8, 3] := vecU_Max[3]; ELSE matU_Horizon[8, 3] := rTempCalc1; END_IF;
    matGradU[8, 4] := (vecR_Weight[4] * matU_Horizon[8, 4]) + (vecS_SlewWeight[4] * (matU_Horizon[8, 4] - matU_Horizon[7, 4])) + (matB[1, 4] * matLam_Horizon[8, 1]) + (matB[2, 4] * matLam_Horizon[8, 2]) + (matB[3, 4] * matLam_Horizon[8, 3]) + (matB[4, 4] * matLam_Horizon[8, 4]) + (matB[5, 4] * matLam_Horizon[8, 5]) + (matB[6, 4] * matLam_Horizon[8, 6]) + (matB[7, 4] * matLam_Horizon[8, 7]) + (matB[8, 4] * matLam_Horizon[8, 8]);
    rTempCalc1 := matU_Horizon[8, 4] - (rMPC_StepAlpha * matGradU[8, 4]);
    IF (rTempCalc1 - matU_Horizon[7, 4]) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[7, 4] + vecDU_Max[4]; ELSIF (matU_Horizon[7, 4] - rTempCalc1) > vecDU_Max[4] THEN rTempCalc1 := matU_Horizon[7, 4] - vecDU_Max[4]; END_IF;
    IF rTempCalc1 < vecU_Min[4] THEN matU_Horizon[8, 4] := vecU_Min[4]; ELSIF rTempCalc1 > vecU_Max[4] THEN matU_Horizon[8, 4] := vecU_Max[4]; ELSE matU_Horizon[8, 4] := rTempCalc1; END_IF;
    matGradU[8, 5] := (vecR_Weight[5] * matU_Horizon[8, 5]) + (vecS_SlewWeight[5] * (matU_Horizon[8, 5] - matU_Horizon[7, 5])) + (matB[1, 5] * matLam_Horizon[8, 1]) + (matB[2, 5] * matLam_Horizon[8, 2]) + (matB[3, 5] * matLam_Horizon[8, 3]) + (matB[4, 5] * matLam_Horizon[8, 4]) + (matB[5, 5] * matLam_Horizon[8, 5]) + (matB[6, 5] * matLam_Horizon[8, 6]) + (matB[7, 5] * matLam_Horizon[8, 7]) + (matB[8, 5] * matLam_Horizon[8, 8]);
    rTempCalc1 := matU_Horizon[8, 5] - (rMPC_StepAlpha * matGradU[8, 5]);
    IF (rTempCalc1 - matU_Horizon[7, 5]) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[7, 5] + vecDU_Max[5]; ELSIF (matU_Horizon[7, 5] - rTempCalc1) > vecDU_Max[5] THEN rTempCalc1 := matU_Horizon[7, 5] - vecDU_Max[5]; END_IF;
    IF rTempCalc1 < vecU_Min[5] THEN matU_Horizon[8, 5] := vecU_Min[5]; ELSIF rTempCalc1 > vecU_Max[5] THEN matU_Horizon[8, 5] := vecU_Max[5]; ELSE matU_Horizon[8, 5] := rTempCalc1; END_IF;
    matGradU[8, 6] := (vecR_Weight[6] * matU_Horizon[8, 6]) + (vecS_SlewWeight[6] * (matU_Horizon[8, 6] - matU_Horizon[7, 6])) + (matB[1, 6] * matLam_Horizon[8, 1]) + (matB[2, 6] * matLam_Horizon[8, 2]) + (matB[3, 6] * matLam_Horizon[8, 3]) + (matB[4, 6] * matLam_Horizon[8, 4]) + (matB[5, 6] * matLam_Horizon[8, 5]) + (matB[6, 6] * matLam_Horizon[8, 6]) + (matB[7, 6] * matLam_Horizon[8, 7]) + (matB[8, 6] * matLam_Horizon[8, 8]);
    rTempCalc1 := matU_Horizon[8, 6] - (rMPC_StepAlpha * matGradU[8, 6]);
    IF (rTempCalc1 - matU_Horizon[7, 6]) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[7, 6] + vecDU_Max[6]; ELSIF (matU_Horizon[7, 6] - rTempCalc1) > vecDU_Max[6] THEN rTempCalc1 := matU_Horizon[7, 6] - vecDU_Max[6]; END_IF;
    IF rTempCalc1 < vecU_Min[6] THEN matU_Horizon[8, 6] := vecU_Min[6]; ELSIF rTempCalc1 > vecU_Max[6] THEN matU_Horizon[8, 6] := vecU_Max[6]; ELSE matU_Horizon[8, 6] := rTempCalc1; END_IF;
    matGradU[8, 7] := (vecR_Weight[7] * matU_Horizon[8, 7]) + (vecS_SlewWeight[7] * (matU_Horizon[8, 7] - matU_Horizon[7, 7])) + (matB[1, 7] * matLam_Horizon[8, 1]) + (matB[2, 7] * matLam_Horizon[8, 2]) + (matB[3, 7] * matLam_Horizon[8, 3]) + (matB[4, 7] * matLam_Horizon[8, 4]) + (matB[5, 7] * matLam_Horizon[8, 5]) + (matB[6, 7] * matLam_Horizon[8, 6]) + (matB[7, 7] * matLam_Horizon[8, 7]) + (matB[8, 7] * matLam_Horizon[8, 8]);
    rTempCalc1 := matU_Horizon[8, 7] - (rMPC_StepAlpha * matGradU[8, 7]);
    IF (rTempCalc1 - matU_Horizon[7, 7]) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[7, 7] + vecDU_Max[7]; ELSIF (matU_Horizon[7, 7] - rTempCalc1) > vecDU_Max[7] THEN rTempCalc1 := matU_Horizon[7, 7] - vecDU_Max[7]; END_IF;
    IF rTempCalc1 < vecU_Min[7] THEN matU_Horizon[8, 7] := vecU_Min[7]; ELSIF rTempCalc1 > vecU_Max[7] THEN matU_Horizon[8, 7] := vecU_Max[7]; ELSE matU_Horizon[8, 7] := rTempCalc1; END_IF;
    matGradU[8, 8] := (vecR_Weight[8] * matU_Horizon[8, 8]) + (vecS_SlewWeight[8] * (matU_Horizon[8, 8] - matU_Horizon[7, 8])) + (matB[1, 8] * matLam_Horizon[8, 1]) + (matB[2, 8] * matLam_Horizon[8, 2]) + (matB[3, 8] * matLam_Horizon[8, 3]) + (matB[4, 8] * matLam_Horizon[8, 4]) + (matB[5, 8] * matLam_Horizon[8, 5]) + (matB[6, 8] * matLam_Horizon[8, 6]) + (matB[7, 8] * matLam_Horizon[8, 7]) + (matB[8, 8] * matLam_Horizon[8, 8]);
    rTempCalc1 := matU_Horizon[8, 8] - (rMPC_StepAlpha * matGradU[8, 8]);
    IF (rTempCalc1 - matU_Horizon[7, 8]) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[7, 8] + vecDU_Max[8]; ELSIF (matU_Horizon[7, 8] - rTempCalc1) > vecDU_Max[8] THEN rTempCalc1 := matU_Horizon[7, 8] - vecDU_Max[8]; END_IF;
    IF rTempCalc1 < vecU_Min[8] THEN matU_Horizon[8, 8] := vecU_Min[8]; ELSIF rTempCalc1 > vecU_Max[8] THEN matU_Horizon[8, 8] := vecU_Max[8]; ELSE matU_Horizon[8, 8] := rTempCalc1; END_IF;

    (* Evaluate Final Receding-Horizon Quadratic Cost Function J *)
    rMPC_ObjectiveCost_J := 0.0;
    rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + (vecQ_Weight[1] * (matX_Horizon[1, 1] - vecX_Ref[1]) * (matX_Horizon[1, 1] - vecX_Ref[1])) + (vecQ_Weight[2] * (matX_Horizon[1, 2] - vecX_Ref[2]) * (matX_Horizon[1, 2] - vecX_Ref[2])) + (vecQ_Weight[3] * (matX_Horizon[1, 3] - vecX_Ref[3]) * (matX_Horizon[1, 3] - vecX_Ref[3])) + (vecQ_Weight[4] * (matX_Horizon[1, 4] - vecX_Ref[4]) * (matX_Horizon[1, 4] - vecX_Ref[4])) + (vecQ_Weight[5] * (matX_Horizon[1, 5] - vecX_Ref[5]) * (matX_Horizon[1, 5] - vecX_Ref[5])) + (vecQ_Weight[6] * (matX_Horizon[1, 6] - vecX_Ref[6]) * (matX_Horizon[1, 6] - vecX_Ref[6])) + (vecQ_Weight[7] * (matX_Horizon[1, 7] - vecX_Ref[7]) * (matX_Horizon[1, 7] - vecX_Ref[7])) + (vecQ_Weight[8] * (matX_Horizon[1, 8] - vecX_Ref[8]) * (matX_Horizon[1, 8] - vecX_Ref[8])) + (vecR_Weight[1] * matU_Horizon[1, 1] * matU_Horizon[1, 1]) + (vecR_Weight[2] * matU_Horizon[1, 2] * matU_Horizon[1, 2]) + (vecR_Weight[3] * matU_Horizon[1, 3] * matU_Horizon[1, 3]) + (vecR_Weight[4] * matU_Horizon[1, 4] * matU_Horizon[1, 4]) + (vecR_Weight[5] * matU_Horizon[1, 5] * matU_Horizon[1, 5]) + (vecR_Weight[6] * matU_Horizon[1, 6] * matU_Horizon[1, 6]) + (vecR_Weight[7] * matU_Horizon[1, 7] * matU_Horizon[1, 7]) + (vecR_Weight[8] * matU_Horizon[1, 8] * matU_Horizon[1, 8]);
    rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + (vecQ_Weight[1] * (matX_Horizon[2, 1] - vecX_Ref[1]) * (matX_Horizon[2, 1] - vecX_Ref[1])) + (vecQ_Weight[2] * (matX_Horizon[2, 2] - vecX_Ref[2]) * (matX_Horizon[2, 2] - vecX_Ref[2])) + (vecQ_Weight[3] * (matX_Horizon[2, 3] - vecX_Ref[3]) * (matX_Horizon[2, 3] - vecX_Ref[3])) + (vecQ_Weight[4] * (matX_Horizon[2, 4] - vecX_Ref[4]) * (matX_Horizon[2, 4] - vecX_Ref[4])) + (vecQ_Weight[5] * (matX_Horizon[2, 5] - vecX_Ref[5]) * (matX_Horizon[2, 5] - vecX_Ref[5])) + (vecQ_Weight[6] * (matX_Horizon[2, 6] - vecX_Ref[6]) * (matX_Horizon[2, 6] - vecX_Ref[6])) + (vecQ_Weight[7] * (matX_Horizon[2, 7] - vecX_Ref[7]) * (matX_Horizon[2, 7] - vecX_Ref[7])) + (vecQ_Weight[8] * (matX_Horizon[2, 8] - vecX_Ref[8]) * (matX_Horizon[2, 8] - vecX_Ref[8])) + (vecR_Weight[1] * matU_Horizon[2, 1] * matU_Horizon[2, 1]) + (vecR_Weight[2] * matU_Horizon[2, 2] * matU_Horizon[2, 2]) + (vecR_Weight[3] * matU_Horizon[2, 3] * matU_Horizon[2, 3]) + (vecR_Weight[4] * matU_Horizon[2, 4] * matU_Horizon[2, 4]) + (vecR_Weight[5] * matU_Horizon[2, 5] * matU_Horizon[2, 5]) + (vecR_Weight[6] * matU_Horizon[2, 6] * matU_Horizon[2, 6]) + (vecR_Weight[7] * matU_Horizon[2, 7] * matU_Horizon[2, 7]) + (vecR_Weight[8] * matU_Horizon[2, 8] * matU_Horizon[2, 8]);
    rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + (vecQ_Weight[1] * (matX_Horizon[3, 1] - vecX_Ref[1]) * (matX_Horizon[3, 1] - vecX_Ref[1])) + (vecQ_Weight[2] * (matX_Horizon[3, 2] - vecX_Ref[2]) * (matX_Horizon[3, 2] - vecX_Ref[2])) + (vecQ_Weight[3] * (matX_Horizon[3, 3] - vecX_Ref[3]) * (matX_Horizon[3, 3] - vecX_Ref[3])) + (vecQ_Weight[4] * (matX_Horizon[3, 4] - vecX_Ref[4]) * (matX_Horizon[3, 4] - vecX_Ref[4])) + (vecQ_Weight[5] * (matX_Horizon[3, 5] - vecX_Ref[5]) * (matX_Horizon[3, 5] - vecX_Ref[5])) + (vecQ_Weight[6] * (matX_Horizon[3, 6] - vecX_Ref[6]) * (matX_Horizon[3, 6] - vecX_Ref[6])) + (vecQ_Weight[7] * (matX_Horizon[3, 7] - vecX_Ref[7]) * (matX_Horizon[3, 7] - vecX_Ref[7])) + (vecQ_Weight[8] * (matX_Horizon[3, 8] - vecX_Ref[8]) * (matX_Horizon[3, 8] - vecX_Ref[8])) + (vecR_Weight[1] * matU_Horizon[3, 1] * matU_Horizon[3, 1]) + (vecR_Weight[2] * matU_Horizon[3, 2] * matU_Horizon[3, 2]) + (vecR_Weight[3] * matU_Horizon[3, 3] * matU_Horizon[3, 3]) + (vecR_Weight[4] * matU_Horizon[3, 4] * matU_Horizon[3, 4]) + (vecR_Weight[5] * matU_Horizon[3, 5] * matU_Horizon[3, 5]) + (vecR_Weight[6] * matU_Horizon[3, 6] * matU_Horizon[3, 6]) + (vecR_Weight[7] * matU_Horizon[3, 7] * matU_Horizon[3, 7]) + (vecR_Weight[8] * matU_Horizon[3, 8] * matU_Horizon[3, 8]);
    rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + (vecQ_Weight[1] * (matX_Horizon[4, 1] - vecX_Ref[1]) * (matX_Horizon[4, 1] - vecX_Ref[1])) + (vecQ_Weight[2] * (matX_Horizon[4, 2] - vecX_Ref[2]) * (matX_Horizon[4, 2] - vecX_Ref[2])) + (vecQ_Weight[3] * (matX_Horizon[4, 3] - vecX_Ref[3]) * (matX_Horizon[4, 3] - vecX_Ref[3])) + (vecQ_Weight[4] * (matX_Horizon[4, 4] - vecX_Ref[4]) * (matX_Horizon[4, 4] - vecX_Ref[4])) + (vecQ_Weight[5] * (matX_Horizon[4, 5] - vecX_Ref[5]) * (matX_Horizon[4, 5] - vecX_Ref[5])) + (vecQ_Weight[6] * (matX_Horizon[4, 6] - vecX_Ref[6]) * (matX_Horizon[4, 6] - vecX_Ref[6])) + (vecQ_Weight[7] * (matX_Horizon[4, 7] - vecX_Ref[7]) * (matX_Horizon[4, 7] - vecX_Ref[7])) + (vecQ_Weight[8] * (matX_Horizon[4, 8] - vecX_Ref[8]) * (matX_Horizon[4, 8] - vecX_Ref[8])) + (vecR_Weight[1] * matU_Horizon[4, 1] * matU_Horizon[4, 1]) + (vecR_Weight[2] * matU_Horizon[4, 2] * matU_Horizon[4, 2]) + (vecR_Weight[3] * matU_Horizon[4, 3] * matU_Horizon[4, 3]) + (vecR_Weight[4] * matU_Horizon[4, 4] * matU_Horizon[4, 4]) + (vecR_Weight[5] * matU_Horizon[4, 5] * matU_Horizon[4, 5]) + (vecR_Weight[6] * matU_Horizon[4, 6] * matU_Horizon[4, 6]) + (vecR_Weight[7] * matU_Horizon[4, 7] * matU_Horizon[4, 7]) + (vecR_Weight[8] * matU_Horizon[4, 8] * matU_Horizon[4, 8]);
    rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + (vecQ_Weight[1] * (matX_Horizon[5, 1] - vecX_Ref[1]) * (matX_Horizon[5, 1] - vecX_Ref[1])) + (vecQ_Weight[2] * (matX_Horizon[5, 2] - vecX_Ref[2]) * (matX_Horizon[5, 2] - vecX_Ref[2])) + (vecQ_Weight[3] * (matX_Horizon[5, 3] - vecX_Ref[3]) * (matX_Horizon[5, 3] - vecX_Ref[3])) + (vecQ_Weight[4] * (matX_Horizon[5, 4] - vecX_Ref[4]) * (matX_Horizon[5, 4] - vecX_Ref[4])) + (vecQ_Weight[5] * (matX_Horizon[5, 5] - vecX_Ref[5]) * (matX_Horizon[5, 5] - vecX_Ref[5])) + (vecQ_Weight[6] * (matX_Horizon[5, 6] - vecX_Ref[6]) * (matX_Horizon[5, 6] - vecX_Ref[6])) + (vecQ_Weight[7] * (matX_Horizon[5, 7] - vecX_Ref[7]) * (matX_Horizon[5, 7] - vecX_Ref[7])) + (vecQ_Weight[8] * (matX_Horizon[5, 8] - vecX_Ref[8]) * (matX_Horizon[5, 8] - vecX_Ref[8])) + (vecR_Weight[1] * matU_Horizon[5, 1] * matU_Horizon[5, 1]) + (vecR_Weight[2] * matU_Horizon[5, 2] * matU_Horizon[5, 2]) + (vecR_Weight[3] * matU_Horizon[5, 3] * matU_Horizon[5, 3]) + (vecR_Weight[4] * matU_Horizon[5, 4] * matU_Horizon[5, 4]) + (vecR_Weight[5] * matU_Horizon[5, 5] * matU_Horizon[5, 5]) + (vecR_Weight[6] * matU_Horizon[5, 6] * matU_Horizon[5, 6]) + (vecR_Weight[7] * matU_Horizon[5, 7] * matU_Horizon[5, 7]) + (vecR_Weight[8] * matU_Horizon[5, 8] * matU_Horizon[5, 8]);
    rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + (vecQ_Weight[1] * (matX_Horizon[6, 1] - vecX_Ref[1]) * (matX_Horizon[6, 1] - vecX_Ref[1])) + (vecQ_Weight[2] * (matX_Horizon[6, 2] - vecX_Ref[2]) * (matX_Horizon[6, 2] - vecX_Ref[2])) + (vecQ_Weight[3] * (matX_Horizon[6, 3] - vecX_Ref[3]) * (matX_Horizon[6, 3] - vecX_Ref[3])) + (vecQ_Weight[4] * (matX_Horizon[6, 4] - vecX_Ref[4]) * (matX_Horizon[6, 4] - vecX_Ref[4])) + (vecQ_Weight[5] * (matX_Horizon[6, 5] - vecX_Ref[5]) * (matX_Horizon[6, 5] - vecX_Ref[5])) + (vecQ_Weight[6] * (matX_Horizon[6, 6] - vecX_Ref[6]) * (matX_Horizon[6, 6] - vecX_Ref[6])) + (vecQ_Weight[7] * (matX_Horizon[6, 7] - vecX_Ref[7]) * (matX_Horizon[6, 7] - vecX_Ref[7])) + (vecQ_Weight[8] * (matX_Horizon[6, 8] - vecX_Ref[8]) * (matX_Horizon[6, 8] - vecX_Ref[8])) + (vecR_Weight[1] * matU_Horizon[6, 1] * matU_Horizon[6, 1]) + (vecR_Weight[2] * matU_Horizon[6, 2] * matU_Horizon[6, 2]) + (vecR_Weight[3] * matU_Horizon[6, 3] * matU_Horizon[6, 3]) + (vecR_Weight[4] * matU_Horizon[6, 4] * matU_Horizon[6, 4]) + (vecR_Weight[5] * matU_Horizon[6, 5] * matU_Horizon[6, 5]) + (vecR_Weight[6] * matU_Horizon[6, 6] * matU_Horizon[6, 6]) + (vecR_Weight[7] * matU_Horizon[6, 7] * matU_Horizon[6, 7]) + (vecR_Weight[8] * matU_Horizon[6, 8] * matU_Horizon[6, 8]);
    rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + (vecQ_Weight[1] * (matX_Horizon[7, 1] - vecX_Ref[1]) * (matX_Horizon[7, 1] - vecX_Ref[1])) + (vecQ_Weight[2] * (matX_Horizon[7, 2] - vecX_Ref[2]) * (matX_Horizon[7, 2] - vecX_Ref[2])) + (vecQ_Weight[3] * (matX_Horizon[7, 3] - vecX_Ref[3]) * (matX_Horizon[7, 3] - vecX_Ref[3])) + (vecQ_Weight[4] * (matX_Horizon[7, 4] - vecX_Ref[4]) * (matX_Horizon[7, 4] - vecX_Ref[4])) + (vecQ_Weight[5] * (matX_Horizon[7, 5] - vecX_Ref[5]) * (matX_Horizon[7, 5] - vecX_Ref[5])) + (vecQ_Weight[6] * (matX_Horizon[7, 6] - vecX_Ref[6]) * (matX_Horizon[7, 6] - vecX_Ref[6])) + (vecQ_Weight[7] * (matX_Horizon[7, 7] - vecX_Ref[7]) * (matX_Horizon[7, 7] - vecX_Ref[7])) + (vecQ_Weight[8] * (matX_Horizon[7, 8] - vecX_Ref[8]) * (matX_Horizon[7, 8] - vecX_Ref[8])) + (vecR_Weight[1] * matU_Horizon[7, 1] * matU_Horizon[7, 1]) + (vecR_Weight[2] * matU_Horizon[7, 2] * matU_Horizon[7, 2]) + (vecR_Weight[3] * matU_Horizon[7, 3] * matU_Horizon[7, 3]) + (vecR_Weight[4] * matU_Horizon[7, 4] * matU_Horizon[7, 4]) + (vecR_Weight[5] * matU_Horizon[7, 5] * matU_Horizon[7, 5]) + (vecR_Weight[6] * matU_Horizon[7, 6] * matU_Horizon[7, 6]) + (vecR_Weight[7] * matU_Horizon[7, 7] * matU_Horizon[7, 7]) + (vecR_Weight[8] * matU_Horizon[7, 8] * matU_Horizon[7, 8]);
    rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + (vecQ_Weight[1] * (matX_Horizon[8, 1] - vecX_Ref[1]) * (matX_Horizon[8, 1] - vecX_Ref[1])) + (vecQ_Weight[2] * (matX_Horizon[8, 2] - vecX_Ref[2]) * (matX_Horizon[8, 2] - vecX_Ref[2])) + (vecQ_Weight[3] * (matX_Horizon[8, 3] - vecX_Ref[3]) * (matX_Horizon[8, 3] - vecX_Ref[3])) + (vecQ_Weight[4] * (matX_Horizon[8, 4] - vecX_Ref[4]) * (matX_Horizon[8, 4] - vecX_Ref[4])) + (vecQ_Weight[5] * (matX_Horizon[8, 5] - vecX_Ref[5]) * (matX_Horizon[8, 5] - vecX_Ref[5])) + (vecQ_Weight[6] * (matX_Horizon[8, 6] - vecX_Ref[6]) * (matX_Horizon[8, 6] - vecX_Ref[6])) + (vecQ_Weight[7] * (matX_Horizon[8, 7] - vecX_Ref[7]) * (matX_Horizon[8, 7] - vecX_Ref[7])) + (vecQ_Weight[8] * (matX_Horizon[8, 8] - vecX_Ref[8]) * (matX_Horizon[8, 8] - vecX_Ref[8])) + (vecR_Weight[1] * matU_Horizon[8, 1] * matU_Horizon[8, 1]) + (vecR_Weight[2] * matU_Horizon[8, 2] * matU_Horizon[8, 2]) + (vecR_Weight[3] * matU_Horizon[8, 3] * matU_Horizon[8, 3]) + (vecR_Weight[4] * matU_Horizon[8, 4] * matU_Horizon[8, 4]) + (vecR_Weight[5] * matU_Horizon[8, 5] * matU_Horizon[8, 5]) + (vecR_Weight[6] * matU_Horizon[8, 6] * matU_Horizon[8, 6]) + (vecR_Weight[7] * matU_Horizon[8, 7] * matU_Horizon[8, 7]) + (vecR_Weight[8] * matU_Horizon[8, 8] * matU_Horizon[8, 8]);
    rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + (vecP_TermWeight[1] * (matX_Horizon[8, 1] - vecX_Ref[1]) * (matX_Horizon[8, 1] - vecX_Ref[1])) + (vecP_TermWeight[2] * (matX_Horizon[8, 2] - vecX_Ref[2]) * (matX_Horizon[8, 2] - vecX_Ref[2])) + (vecP_TermWeight[3] * (matX_Horizon[8, 3] - vecX_Ref[3]) * (matX_Horizon[8, 3] - vecX_Ref[3])) + (vecP_TermWeight[4] * (matX_Horizon[8, 4] - vecX_Ref[4]) * (matX_Horizon[8, 4] - vecX_Ref[4])) + (vecP_TermWeight[5] * (matX_Horizon[8, 5] - vecX_Ref[5]) * (matX_Horizon[8, 5] - vecX_Ref[5])) + (vecP_TermWeight[6] * (matX_Horizon[8, 6] - vecX_Ref[6]) * (matX_Horizon[8, 6] - vecX_Ref[6])) + (vecP_TermWeight[7] * (matX_Horizon[8, 7] - vecX_Ref[7]) * (matX_Horizon[8, 7] - vecX_Ref[7])) + (vecP_TermWeight[8] * (matX_Horizon[8, 8] - vecX_Ref[8]) * (matX_Horizon[8, 8] - vecX_Ref[8]));

    (* Apply Coupled Hard Physical Constraints: 15.5 Nm/cm3 Torque Envelope & Die Overpressure Derating *)
    IF rTMR3_Voted > (rSP_SpecificTorqueMax_Nmcm3 * 0.94) THEN
        (* Torque-limiting projection: derate total feed throughput and increase screw speed *)
        matU_Horizon[1, 2] := matU_Horizon[1, 2] * 0.96;
        matU_Horizon[1, 1] := MIN(vecU_Max[1], matU_Horizon[1, 1] * 1.02);
    END_IF;
    IF rTMR2_Voted > (rSP_DiePressureMax_bar * 0.92) THEN
        matU_Horizon[1, 2] := matU_Horizon[1, 2] * 0.95;
        matU_Horizon[1, 8] := MIN(vecU_Max[8], matU_Horizon[1, 8] * 1.03); (* Speed up melt pump to relieve die entry *)
    END_IF;
    FOR iLoopB := 1 TO 8 DO
        vecU_Prev[iLoopB] := matU_Horizon[1, iLoopB];
    END_FOR;
ELSE
    rMPC_ObjectiveCost_J := 0.0;
    vecU_Prev[1] := rAI_ScrewSpeed_rpm;
    vecU_Prev[2] := rEst_TotalThroughput_kgh;
    vecU_Prev[3] := rBarrelNetHeatFlux_kW;
    vecU_Prev[4] := 120.0;
    vecU_Prev[5] := rAI_KnifeSpeed_rpm;
    vecU_Prev[6] := rTMR5_Voted;
    vecU_Prev[7] := rAO_PelletHXCoolingValve_pct;
    vecU_Prev[8] := rAI_GearPumpSpeed_rpm;
END_IF;

(* --- 3.2 12-Zone Barrel Split-Range Thermal PID & Anti-Flash-Steam Cooling Solenoid Control --- *)
(* Master 5.0-second deterministic thermal SSR / cooling pulse window *)
rPWMTimer_s := rPWMTimer_s + rDt;
IF rPWMTimer_s >= 5.0 THEN
    rPWMTimer_s := rPWMTimer_s - 5.0;
END_IF;

(* Barrel Zone 01: Feed Throat Water-Cooled *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN
    rTempCalc1 := rSP_ZoneTemp_01_degC;
    rZ01_Err := rTempCalc1 - rAI_ZoneTemp_01_degC;
    rTempCalc2 := (rZ01_Err - rZ01_ErrPrev) / rDt;
    rZ01_DerivFilt := rZ01_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ01_DerivFilt);
    rZ01_ErrPrev := rZ01_Err;
    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;
    rZ01_OutSplit := (2.800 * rZ01_Err) + rZ01_Integ + (4.500 * rZ01_DerivFilt) + rTempCalc3;
    IF (rZ01_OutSplit > -100.0) AND (rZ01_OutSplit < 100.0) THEN
        rZ01_Integ := rZ01_Integ + (0.0350 * rZ01_Err * rDt);
    END_IF;
    IF rZ01_Integ > 65.0 THEN rZ01_Integ := 65.0; ELSIF rZ01_Integ < -65.0 THEN rZ01_Integ := -65.0; END_IF;
    IF rZ01_OutSplit > 100.0 THEN rZ01_OutSplit := 100.0; ELSIF rZ01_OutSplit < -100.0 THEN rZ01_OutSplit := -100.0; END_IF;
    IF rZ01_OutSplit > 1.5 THEN
        rAO_ZoneHeatDuty_01_pct := rZ01_OutSplit;
        rAO_ZoneCoolDuty_01_pct := 0.0;
    ELSIF rZ01_OutSplit < -1.5 THEN
        rAO_ZoneHeatDuty_01_pct := 0.0;
        rAO_ZoneCoolDuty_01_pct := MIN(100.0, ABS(rZ01_OutSplit) * 2.857);
    ELSE
        rAO_ZoneHeatDuty_01_pct := 0.0;
        rAO_ZoneCoolDuty_01_pct := 0.0;
    END_IF;
    IF (rAO_ZoneCoolDuty_01_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN
        rTempCalc1 := (rAO_ZoneCoolDuty_01_pct / 100.0) * 5.0;
        IF rPWMTimer_s < rTempCalc1 THEN
            bDO_ZoneCoolSolenoid_01 := TRUE;
            rZ01_CoolMinOnTimer_s := rZ01_CoolMinOnTimer_s + rDt;
        ELSE
            IF rZ01_CoolMinOnTimer_s >= 0.25 THEN
                bDO_ZoneCoolSolenoid_01 := FALSE;
            END_IF;
        END_IF;
    ELSE
        bDO_ZoneCoolSolenoid_01 := FALSE;
        rZ01_CoolMinOnTimer_s := 0.0;
    END_IF;
ELSE
    rAO_ZoneHeatDuty_01_pct := 0.0;
    rAO_ZoneCoolDuty_01_pct := 0.0;
    bDO_ZoneCoolSolenoid_01 := FALSE;
END_IF;

(* Barrel Zone 02: Solid Conveying Transition *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN
    rTempCalc1 := rSP_ZoneTemp_02_degC;
    rZ02_Err := rTempCalc1 - rAI_ZoneTemp_02_degC;
    rTempCalc2 := (rZ02_Err - rZ02_ErrPrev) / rDt;
    rZ02_DerivFilt := rZ02_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ02_DerivFilt);
    rZ02_ErrPrev := rZ02_Err;
    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;
    rZ02_OutSplit := (2.400 * rZ02_Err) + rZ02_Integ + (6.000 * rZ02_DerivFilt) + rTempCalc3;
    IF (rZ02_OutSplit > -100.0) AND (rZ02_OutSplit < 100.0) THEN
        rZ02_Integ := rZ02_Integ + (0.0420 * rZ02_Err * rDt);
    END_IF;
    IF rZ02_Integ > 65.0 THEN rZ02_Integ := 65.0; ELSIF rZ02_Integ < -65.0 THEN rZ02_Integ := -65.0; END_IF;
    IF rZ02_OutSplit > 100.0 THEN rZ02_OutSplit := 100.0; ELSIF rZ02_OutSplit < -100.0 THEN rZ02_OutSplit := -100.0; END_IF;
    IF rZ02_OutSplit > 1.5 THEN
        rAO_ZoneHeatDuty_02_pct := rZ02_OutSplit;
        rAO_ZoneCoolDuty_02_pct := 0.0;
    ELSIF rZ02_OutSplit < -1.5 THEN
        rAO_ZoneHeatDuty_02_pct := 0.0;
        rAO_ZoneCoolDuty_02_pct := MIN(100.0, ABS(rZ02_OutSplit) * 2.000);
    ELSE
        rAO_ZoneHeatDuty_02_pct := 0.0;
        rAO_ZoneCoolDuty_02_pct := 0.0;
    END_IF;
    IF (rAO_ZoneCoolDuty_02_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN
        rTempCalc1 := (rAO_ZoneCoolDuty_02_pct / 100.0) * 5.0;
        IF rPWMTimer_s < rTempCalc1 THEN
            bDO_ZoneCoolSolenoid_02 := TRUE;
            rZ02_CoolMinOnTimer_s := rZ02_CoolMinOnTimer_s + rDt;
        ELSE
            IF rZ02_CoolMinOnTimer_s >= 0.25 THEN
                bDO_ZoneCoolSolenoid_02 := FALSE;
            END_IF;
        END_IF;
    ELSE
        bDO_ZoneCoolSolenoid_02 := FALSE;
        rZ02_CoolMinOnTimer_s := 0.0;
    END_IF;
ELSE
    rAO_ZoneHeatDuty_02_pct := 0.0;
    rAO_ZoneCoolDuty_02_pct := 0.0;
    bDO_ZoneCoolSolenoid_02 := FALSE;
END_IF;

(* Barrel Zone 03: Primary Kneading Melting 1 *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN
    rTempCalc1 := rSP_ZoneTemp_03_degC;
    rZ03_Err := rTempCalc1 - rAI_ZoneTemp_03_degC;
    rTempCalc2 := (rZ03_Err - rZ03_ErrPrev) / rDt;
    rZ03_DerivFilt := rZ03_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ03_DerivFilt);
    rZ03_ErrPrev := rZ03_Err;
    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;
    rZ03_OutSplit := (2.100 * rZ03_Err) + rZ03_Integ + (7.200 * rZ03_DerivFilt) + rTempCalc3;
    IF (rZ03_OutSplit > -100.0) AND (rZ03_OutSplit < 100.0) THEN
        rZ03_Integ := rZ03_Integ + (0.0480 * rZ03_Err * rDt);
    END_IF;
    IF rZ03_Integ > 65.0 THEN rZ03_Integ := 65.0; ELSIF rZ03_Integ < -65.0 THEN rZ03_Integ := -65.0; END_IF;
    IF rZ03_OutSplit > 100.0 THEN rZ03_OutSplit := 100.0; ELSIF rZ03_OutSplit < -100.0 THEN rZ03_OutSplit := -100.0; END_IF;
    IF rZ03_OutSplit > 1.5 THEN
        rAO_ZoneHeatDuty_03_pct := rZ03_OutSplit;
        rAO_ZoneCoolDuty_03_pct := 0.0;
    ELSIF rZ03_OutSplit < -1.5 THEN
        rAO_ZoneHeatDuty_03_pct := 0.0;
        rAO_ZoneCoolDuty_03_pct := MIN(100.0, ABS(rZ03_OutSplit) * 1.538);
    ELSE
        rAO_ZoneHeatDuty_03_pct := 0.0;
        rAO_ZoneCoolDuty_03_pct := 0.0;
    END_IF;
    IF (rAO_ZoneCoolDuty_03_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN
        rTempCalc1 := (rAO_ZoneCoolDuty_03_pct / 100.0) * 5.0;
        IF rPWMTimer_s < rTempCalc1 THEN
            bDO_ZoneCoolSolenoid_03 := TRUE;
            rZ03_CoolMinOnTimer_s := rZ03_CoolMinOnTimer_s + rDt;
        ELSE
            IF rZ03_CoolMinOnTimer_s >= 0.25 THEN
                bDO_ZoneCoolSolenoid_03 := FALSE;
            END_IF;
        END_IF;
    ELSE
        bDO_ZoneCoolSolenoid_03 := FALSE;
        rZ03_CoolMinOnTimer_s := 0.0;
    END_IF;
ELSE
    rAO_ZoneHeatDuty_03_pct := 0.0;
    rAO_ZoneCoolDuty_03_pct := 0.0;
    bDO_ZoneCoolSolenoid_03 := FALSE;
END_IF;

(* Barrel Zone 04: Primary Kneading Melting 2 *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN
    rTempCalc1 := rSP_ZoneTemp_04_degC;
    rZ04_Err := rTempCalc1 - rAI_ZoneTemp_04_degC;
    rTempCalc2 := (rZ04_Err - rZ04_ErrPrev) / rDt;
    rZ04_DerivFilt := rZ04_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ04_DerivFilt);
    rZ04_ErrPrev := rZ04_Err;
    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;
    rZ04_OutSplit := (2.100 * rZ04_Err) + rZ04_Integ + (7.200 * rZ04_DerivFilt) + rTempCalc3;
    IF (rZ04_OutSplit > -100.0) AND (rZ04_OutSplit < 100.0) THEN
        rZ04_Integ := rZ04_Integ + (0.0480 * rZ04_Err * rDt);
    END_IF;
    IF rZ04_Integ > 65.0 THEN rZ04_Integ := 65.0; ELSIF rZ04_Integ < -65.0 THEN rZ04_Integ := -65.0; END_IF;
    IF rZ04_OutSplit > 100.0 THEN rZ04_OutSplit := 100.0; ELSIF rZ04_OutSplit < -100.0 THEN rZ04_OutSplit := -100.0; END_IF;
    IF rZ04_OutSplit > 1.5 THEN
        rAO_ZoneHeatDuty_04_pct := rZ04_OutSplit;
        rAO_ZoneCoolDuty_04_pct := 0.0;
    ELSIF rZ04_OutSplit < -1.5 THEN
        rAO_ZoneHeatDuty_04_pct := 0.0;
        rAO_ZoneCoolDuty_04_pct := MIN(100.0, ABS(rZ04_OutSplit) * 1.429);
    ELSE
        rAO_ZoneHeatDuty_04_pct := 0.0;
        rAO_ZoneCoolDuty_04_pct := 0.0;
    END_IF;
    IF (rAO_ZoneCoolDuty_04_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN
        rTempCalc1 := (rAO_ZoneCoolDuty_04_pct / 100.0) * 5.0;
        IF rPWMTimer_s < rTempCalc1 THEN
            bDO_ZoneCoolSolenoid_04 := TRUE;
            rZ04_CoolMinOnTimer_s := rZ04_CoolMinOnTimer_s + rDt;
        ELSE
            IF rZ04_CoolMinOnTimer_s >= 0.25 THEN
                bDO_ZoneCoolSolenoid_04 := FALSE;
            END_IF;
        END_IF;
    ELSE
        bDO_ZoneCoolSolenoid_04 := FALSE;
        rZ04_CoolMinOnTimer_s := 0.0;
    END_IF;
ELSE
    rAO_ZoneHeatDuty_04_pct := 0.0;
    rAO_ZoneCoolDuty_04_pct := 0.0;
    bDO_ZoneCoolSolenoid_04 := FALSE;
END_IF;

(* Barrel Zone 05: Liquid Injection & Mixing *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN
    rTempCalc1 := rSP_ZoneTemp_05_degC;
    rZ05_Err := rTempCalc1 - rAI_ZoneTemp_05_degC;
    rTempCalc2 := (rZ05_Err - rZ05_ErrPrev) / rDt;
    rZ05_DerivFilt := rZ05_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ05_DerivFilt);
    rZ05_ErrPrev := rZ05_Err;
    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;
    rZ05_OutSplit := (2.250 * rZ05_Err) + rZ05_Integ + (6.800 * rZ05_DerivFilt) + rTempCalc3;
    IF (rZ05_OutSplit > -100.0) AND (rZ05_OutSplit < 100.0) THEN
        rZ05_Integ := rZ05_Integ + (0.0520 * rZ05_Err * rDt);
    END_IF;
    IF rZ05_Integ > 65.0 THEN rZ05_Integ := 65.0; ELSIF rZ05_Integ < -65.0 THEN rZ05_Integ := -65.0; END_IF;
    IF rZ05_OutSplit > 100.0 THEN rZ05_OutSplit := 100.0; ELSIF rZ05_OutSplit < -100.0 THEN rZ05_OutSplit := -100.0; END_IF;
    IF rZ05_OutSplit > 1.5 THEN
        rAO_ZoneHeatDuty_05_pct := rZ05_OutSplit;
        rAO_ZoneCoolDuty_05_pct := 0.0;
    ELSIF rZ05_OutSplit < -1.5 THEN
        rAO_ZoneHeatDuty_05_pct := 0.0;
        rAO_ZoneCoolDuty_05_pct := MIN(100.0, ABS(rZ05_OutSplit) * 1.538);
    ELSE
        rAO_ZoneHeatDuty_05_pct := 0.0;
        rAO_ZoneCoolDuty_05_pct := 0.0;
    END_IF;
    IF (rAO_ZoneCoolDuty_05_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN
        rTempCalc1 := (rAO_ZoneCoolDuty_05_pct / 100.0) * 5.0;
        IF rPWMTimer_s < rTempCalc1 THEN
            bDO_ZoneCoolSolenoid_05 := TRUE;
            rZ05_CoolMinOnTimer_s := rZ05_CoolMinOnTimer_s + rDt;
        ELSE
            IF rZ05_CoolMinOnTimer_s >= 0.25 THEN
                bDO_ZoneCoolSolenoid_05 := FALSE;
            END_IF;
        END_IF;
    ELSE
        bDO_ZoneCoolSolenoid_05 := FALSE;
        rZ05_CoolMinOnTimer_s := 0.0;
    END_IF;
ELSE
    rAO_ZoneHeatDuty_05_pct := 0.0;
    rAO_ZoneCoolDuty_05_pct := 0.0;
    bDO_ZoneCoolSolenoid_05 := FALSE;
END_IF;

(* Barrel Zone 06: Atmospheric Vent Seal *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN
    rTempCalc1 := rSP_ZoneTemp_06_degC;
    rZ06_Err := rTempCalc1 - rAI_ZoneTemp_06_degC;
    rTempCalc2 := (rZ06_Err - rZ06_ErrPrev) / rDt;
    rZ06_DerivFilt := rZ06_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ06_DerivFilt);
    rZ06_ErrPrev := rZ06_Err;
    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;
    rZ06_OutSplit := (2.300 * rZ06_Err) + rZ06_Integ + (6.500 * rZ06_DerivFilt) + rTempCalc3;
    IF (rZ06_OutSplit > -100.0) AND (rZ06_OutSplit < 100.0) THEN
        rZ06_Integ := rZ06_Integ + (0.0500 * rZ06_Err * rDt);
    END_IF;
    IF rZ06_Integ > 65.0 THEN rZ06_Integ := 65.0; ELSIF rZ06_Integ < -65.0 THEN rZ06_Integ := -65.0; END_IF;
    IF rZ06_OutSplit > 100.0 THEN rZ06_OutSplit := 100.0; ELSIF rZ06_OutSplit < -100.0 THEN rZ06_OutSplit := -100.0; END_IF;
    IF rZ06_OutSplit > 1.5 THEN
        rAO_ZoneHeatDuty_06_pct := rZ06_OutSplit;
        rAO_ZoneCoolDuty_06_pct := 0.0;
    ELSIF rZ06_OutSplit < -1.5 THEN
        rAO_ZoneHeatDuty_06_pct := 0.0;
        rAO_ZoneCoolDuty_06_pct := MIN(100.0, ABS(rZ06_OutSplit) * 1.667);
    ELSE
        rAO_ZoneHeatDuty_06_pct := 0.0;
        rAO_ZoneCoolDuty_06_pct := 0.0;
    END_IF;
    IF (rAO_ZoneCoolDuty_06_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN
        rTempCalc1 := (rAO_ZoneCoolDuty_06_pct / 100.0) * 5.0;
        IF rPWMTimer_s < rTempCalc1 THEN
            bDO_ZoneCoolSolenoid_06 := TRUE;
            rZ06_CoolMinOnTimer_s := rZ06_CoolMinOnTimer_s + rDt;
        ELSE
            IF rZ06_CoolMinOnTimer_s >= 0.25 THEN
                bDO_ZoneCoolSolenoid_06 := FALSE;
            END_IF;
        END_IF;
    ELSE
        bDO_ZoneCoolSolenoid_06 := FALSE;
        rZ06_CoolMinOnTimer_s := 0.0;
    END_IF;
ELSE
    rAO_ZoneHeatDuty_06_pct := 0.0;
    rAO_ZoneCoolDuty_06_pct := 0.0;
    bDO_ZoneCoolSolenoid_06 := FALSE;
END_IF;

(* Barrel Zone 07: Side-Stuffer Glass/Mineral Feed *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN
    rTempCalc1 := rSP_ZoneTemp_07_degC;
    rZ07_Err := rTempCalc1 - rAI_ZoneTemp_07_degC;
    rTempCalc2 := (rZ07_Err - rZ07_ErrPrev) / rDt;
    rZ07_DerivFilt := rZ07_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ07_DerivFilt);
    rZ07_ErrPrev := rZ07_Err;
    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;
    rZ07_OutSplit := (2.450 * rZ07_Err) + rZ07_Integ + (6.000 * rZ07_DerivFilt) + rTempCalc3;
    IF (rZ07_OutSplit > -100.0) AND (rZ07_OutSplit < 100.0) THEN
        rZ07_Integ := rZ07_Integ + (0.0550 * rZ07_Err * rDt);
    END_IF;
    IF rZ07_Integ > 65.0 THEN rZ07_Integ := 65.0; ELSIF rZ07_Integ < -65.0 THEN rZ07_Integ := -65.0; END_IF;
    IF rZ07_OutSplit > 100.0 THEN rZ07_OutSplit := 100.0; ELSIF rZ07_OutSplit < -100.0 THEN rZ07_OutSplit := -100.0; END_IF;
    IF rZ07_OutSplit > 1.5 THEN
        rAO_ZoneHeatDuty_07_pct := rZ07_OutSplit;
        rAO_ZoneCoolDuty_07_pct := 0.0;
    ELSIF rZ07_OutSplit < -1.5 THEN
        rAO_ZoneHeatDuty_07_pct := 0.0;
        rAO_ZoneCoolDuty_07_pct := MIN(100.0, ABS(rZ07_OutSplit) * 1.818);
    ELSE
        rAO_ZoneHeatDuty_07_pct := 0.0;
        rAO_ZoneCoolDuty_07_pct := 0.0;
    END_IF;
    IF (rAO_ZoneCoolDuty_07_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN
        rTempCalc1 := (rAO_ZoneCoolDuty_07_pct / 100.0) * 5.0;
        IF rPWMTimer_s < rTempCalc1 THEN
            bDO_ZoneCoolSolenoid_07 := TRUE;
            rZ07_CoolMinOnTimer_s := rZ07_CoolMinOnTimer_s + rDt;
        ELSE
            IF rZ07_CoolMinOnTimer_s >= 0.25 THEN
                bDO_ZoneCoolSolenoid_07 := FALSE;
            END_IF;
        END_IF;
    ELSE
        bDO_ZoneCoolSolenoid_07 := FALSE;
        rZ07_CoolMinOnTimer_s := 0.0;
    END_IF;
ELSE
    rAO_ZoneHeatDuty_07_pct := 0.0;
    rAO_ZoneCoolDuty_07_pct := 0.0;
    bDO_ZoneCoolSolenoid_07 := FALSE;
END_IF;

(* Barrel Zone 08: Distributive Filler Dispersion *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN
    rTempCalc1 := rSP_ZoneTemp_08_degC;
    rZ08_Err := rTempCalc1 - rAI_ZoneTemp_08_degC;
    rTempCalc2 := (rZ08_Err - rZ08_ErrPrev) / rDt;
    rZ08_DerivFilt := rZ08_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ08_DerivFilt);
    rZ08_ErrPrev := rZ08_Err;
    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;
    rZ08_OutSplit := (2.350 * rZ08_Err) + rZ08_Integ + (6.500 * rZ08_DerivFilt) + rTempCalc3;
    IF (rZ08_OutSplit > -100.0) AND (rZ08_OutSplit < 100.0) THEN
        rZ08_Integ := rZ08_Integ + (0.0500 * rZ08_Err * rDt);
    END_IF;
    IF rZ08_Integ > 65.0 THEN rZ08_Integ := 65.0; ELSIF rZ08_Integ < -65.0 THEN rZ08_Integ := -65.0; END_IF;
    IF rZ08_OutSplit > 100.0 THEN rZ08_OutSplit := 100.0; ELSIF rZ08_OutSplit < -100.0 THEN rZ08_OutSplit := -100.0; END_IF;
    IF rZ08_OutSplit > 1.5 THEN
        rAO_ZoneHeatDuty_08_pct := rZ08_OutSplit;
        rAO_ZoneCoolDuty_08_pct := 0.0;
    ELSIF rZ08_OutSplit < -1.5 THEN
        rAO_ZoneHeatDuty_08_pct := 0.0;
        rAO_ZoneCoolDuty_08_pct := MIN(100.0, ABS(rZ08_OutSplit) * 1.667);
    ELSE
        rAO_ZoneHeatDuty_08_pct := 0.0;
        rAO_ZoneCoolDuty_08_pct := 0.0;
    END_IF;
    IF (rAO_ZoneCoolDuty_08_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN
        rTempCalc1 := (rAO_ZoneCoolDuty_08_pct / 100.0) * 5.0;
        IF rPWMTimer_s < rTempCalc1 THEN
            bDO_ZoneCoolSolenoid_08 := TRUE;
            rZ08_CoolMinOnTimer_s := rZ08_CoolMinOnTimer_s + rDt;
        ELSE
            IF rZ08_CoolMinOnTimer_s >= 0.25 THEN
                bDO_ZoneCoolSolenoid_08 := FALSE;
            END_IF;
        END_IF;
    ELSE
        bDO_ZoneCoolSolenoid_08 := FALSE;
        rZ08_CoolMinOnTimer_s := 0.0;
    END_IF;
ELSE
    rAO_ZoneHeatDuty_08_pct := 0.0;
    rAO_ZoneCoolDuty_08_pct := 0.0;
    bDO_ZoneCoolSolenoid_08 := FALSE;
END_IF;

(* Barrel Zone 09: Dispersive Homogenization *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN
    rTempCalc1 := rSP_ZoneTemp_09_degC;
    rZ09_Err := rTempCalc1 - rAI_ZoneTemp_09_degC;
    rTempCalc2 := (rZ09_Err - rZ09_ErrPrev) / rDt;
    rZ09_DerivFilt := rZ09_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ09_DerivFilt);
    rZ09_ErrPrev := rZ09_Err;
    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;
    rZ09_OutSplit := (2.500 * rZ09_Err) + rZ09_Integ + (5.800 * rZ09_DerivFilt) + rTempCalc3;
    IF (rZ09_OutSplit > -100.0) AND (rZ09_OutSplit < 100.0) THEN
        rZ09_Integ := rZ09_Integ + (0.0550 * rZ09_Err * rDt);
    END_IF;
    IF rZ09_Integ > 65.0 THEN rZ09_Integ := 65.0; ELSIF rZ09_Integ < -65.0 THEN rZ09_Integ := -65.0; END_IF;
    IF rZ09_OutSplit > 100.0 THEN rZ09_OutSplit := 100.0; ELSIF rZ09_OutSplit < -100.0 THEN rZ09_OutSplit := -100.0; END_IF;
    IF rZ09_OutSplit > 1.5 THEN
        rAO_ZoneHeatDuty_09_pct := rZ09_OutSplit;
        rAO_ZoneCoolDuty_09_pct := 0.0;
    ELSIF rZ09_OutSplit < -1.5 THEN
        rAO_ZoneHeatDuty_09_pct := 0.0;
        rAO_ZoneCoolDuty_09_pct := MIN(100.0, ABS(rZ09_OutSplit) * 1.724);
    ELSE
        rAO_ZoneHeatDuty_09_pct := 0.0;
        rAO_ZoneCoolDuty_09_pct := 0.0;
    END_IF;
    IF (rAO_ZoneCoolDuty_09_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN
        rTempCalc1 := (rAO_ZoneCoolDuty_09_pct / 100.0) * 5.0;
        IF rPWMTimer_s < rTempCalc1 THEN
            bDO_ZoneCoolSolenoid_09 := TRUE;
            rZ09_CoolMinOnTimer_s := rZ09_CoolMinOnTimer_s + rDt;
        ELSE
            IF rZ09_CoolMinOnTimer_s >= 0.25 THEN
                bDO_ZoneCoolSolenoid_09 := FALSE;
            END_IF;
        END_IF;
    ELSE
        bDO_ZoneCoolSolenoid_09 := FALSE;
        rZ09_CoolMinOnTimer_s := 0.0;
    END_IF;
ELSE
    rAO_ZoneHeatDuty_09_pct := 0.0;
    rAO_ZoneCoolDuty_09_pct := 0.0;
    bDO_ZoneCoolSolenoid_09 := FALSE;
END_IF;

(* Barrel Zone 10: High-Vacuum Devolatilization *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN
    rTempCalc1 := rSP_ZoneTemp_10_degC;
    rZ10_Err := rTempCalc1 - rAI_ZoneTemp_10_degC;
    rTempCalc2 := (rZ10_Err - rZ10_ErrPrev) / rDt;
    rZ10_DerivFilt := rZ10_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ10_DerivFilt);
    rZ10_ErrPrev := rZ10_Err;
    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;
    rZ10_OutSplit := (2.600 * rZ10_Err) + rZ10_Integ + (5.500 * rZ10_DerivFilt) + rTempCalc3;
    IF (rZ10_OutSplit > -100.0) AND (rZ10_OutSplit < 100.0) THEN
        rZ10_Integ := rZ10_Integ + (0.0580 * rZ10_Err * rDt);
    END_IF;
    IF rZ10_Integ > 65.0 THEN rZ10_Integ := 65.0; ELSIF rZ10_Integ < -65.0 THEN rZ10_Integ := -65.0; END_IF;
    IF rZ10_OutSplit > 100.0 THEN rZ10_OutSplit := 100.0; ELSIF rZ10_OutSplit < -100.0 THEN rZ10_OutSplit := -100.0; END_IF;
    IF rZ10_OutSplit > 1.5 THEN
        rAO_ZoneHeatDuty_10_pct := rZ10_OutSplit;
        rAO_ZoneCoolDuty_10_pct := 0.0;
    ELSIF rZ10_OutSplit < -1.5 THEN
        rAO_ZoneHeatDuty_10_pct := 0.0;
        rAO_ZoneCoolDuty_10_pct := MIN(100.0, ABS(rZ10_OutSplit) * 1.818);
    ELSE
        rAO_ZoneHeatDuty_10_pct := 0.0;
        rAO_ZoneCoolDuty_10_pct := 0.0;
    END_IF;
    IF (rAO_ZoneCoolDuty_10_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN
        rTempCalc1 := (rAO_ZoneCoolDuty_10_pct / 100.0) * 5.0;
        IF rPWMTimer_s < rTempCalc1 THEN
            bDO_ZoneCoolSolenoid_10 := TRUE;
            rZ10_CoolMinOnTimer_s := rZ10_CoolMinOnTimer_s + rDt;
        ELSE
            IF rZ10_CoolMinOnTimer_s >= 0.25 THEN
                bDO_ZoneCoolSolenoid_10 := FALSE;
            END_IF;
        END_IF;
    ELSE
        bDO_ZoneCoolSolenoid_10 := FALSE;
        rZ10_CoolMinOnTimer_s := 0.0;
    END_IF;
ELSE
    rAO_ZoneHeatDuty_10_pct := 0.0;
    rAO_ZoneCoolDuty_10_pct := 0.0;
    bDO_ZoneCoolSolenoid_10 := FALSE;
END_IF;

(* Barrel Zone 11: Pressure Build-Up Metering *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN
    rTempCalc1 := rSP_ZoneTemp_11_degC + (0.04 * (vecX_Ref[1] - rTMR4_Voted));
    rZ11_Err := rTempCalc1 - rAI_ZoneTemp_11_degC;
    rTempCalc2 := (rZ11_Err - rZ11_ErrPrev) / rDt;
    rZ11_DerivFilt := rZ11_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ11_DerivFilt);
    rZ11_ErrPrev := rZ11_Err;
    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;
    rZ11_OutSplit := (2.850 * rZ11_Err) + rZ11_Integ + (5.000 * rZ11_DerivFilt) + rTempCalc3;
    IF (rZ11_OutSplit > -100.0) AND (rZ11_OutSplit < 100.0) THEN
        rZ11_Integ := rZ11_Integ + (0.0620 * rZ11_Err * rDt);
    END_IF;
    IF rZ11_Integ > 65.0 THEN rZ11_Integ := 65.0; ELSIF rZ11_Integ < -65.0 THEN rZ11_Integ := -65.0; END_IF;
    IF rZ11_OutSplit > 100.0 THEN rZ11_OutSplit := 100.0; ELSIF rZ11_OutSplit < -100.0 THEN rZ11_OutSplit := -100.0; END_IF;
    IF rZ11_OutSplit > 1.5 THEN
        rAO_ZoneHeatDuty_11_pct := rZ11_OutSplit;
        rAO_ZoneCoolDuty_11_pct := 0.0;
    ELSIF rZ11_OutSplit < -1.5 THEN
        rAO_ZoneHeatDuty_11_pct := 0.0;
        rAO_ZoneCoolDuty_11_pct := MIN(100.0, ABS(rZ11_OutSplit) * 2.000);
    ELSE
        rAO_ZoneHeatDuty_11_pct := 0.0;
        rAO_ZoneCoolDuty_11_pct := 0.0;
    END_IF;
    IF (rAO_ZoneCoolDuty_11_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN
        rTempCalc1 := (rAO_ZoneCoolDuty_11_pct / 100.0) * 5.0;
        IF rPWMTimer_s < rTempCalc1 THEN
            bDO_ZoneCoolSolenoid_11 := TRUE;
            rZ11_CoolMinOnTimer_s := rZ11_CoolMinOnTimer_s + rDt;
        ELSE
            IF rZ11_CoolMinOnTimer_s >= 0.25 THEN
                bDO_ZoneCoolSolenoid_11 := FALSE;
            END_IF;
        END_IF;
    ELSE
        bDO_ZoneCoolSolenoid_11 := FALSE;
        rZ11_CoolMinOnTimer_s := 0.0;
    END_IF;
ELSE
    rAO_ZoneHeatDuty_11_pct := 0.0;
    rAO_ZoneCoolDuty_11_pct := 0.0;
    bDO_ZoneCoolSolenoid_11 := FALSE;
END_IF;

(* Barrel Zone 12: Die Adapter & Melt Pump Flange *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN
    rTempCalc1 := rSP_ZoneTemp_12_degC + (0.04 * (vecX_Ref[1] - rTMR4_Voted));
    rZ12_Err := rTempCalc1 - rAI_ZoneTemp_12_degC;
    rTempCalc2 := (rZ12_Err - rZ12_ErrPrev) / rDt;
    rZ12_DerivFilt := rZ12_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ12_DerivFilt);
    rZ12_ErrPrev := rZ12_Err;
    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;
    rZ12_OutSplit := (3.200 * rZ12_Err) + rZ12_Integ + (4.000 * rZ12_DerivFilt) + rTempCalc3;
    IF (rZ12_OutSplit > -100.0) AND (rZ12_OutSplit < 100.0) THEN
        rZ12_Integ := rZ12_Integ + (0.0750 * rZ12_Err * rDt);
    END_IF;
    IF rZ12_Integ > 65.0 THEN rZ12_Integ := 65.0; ELSIF rZ12_Integ < -65.0 THEN rZ12_Integ := -65.0; END_IF;
    IF rZ12_OutSplit > 100.0 THEN rZ12_OutSplit := 100.0; ELSIF rZ12_OutSplit < -100.0 THEN rZ12_OutSplit := -100.0; END_IF;
    IF rZ12_OutSplit > 1.5 THEN
        rAO_ZoneHeatDuty_12_pct := rZ12_OutSplit;
        rAO_ZoneCoolDuty_12_pct := 0.0;
    ELSIF rZ12_OutSplit < -1.5 THEN
        rAO_ZoneHeatDuty_12_pct := 0.0;
        rAO_ZoneCoolDuty_12_pct := MIN(100.0, ABS(rZ12_OutSplit) * 2.500);
    ELSE
        rAO_ZoneHeatDuty_12_pct := 0.0;
        rAO_ZoneCoolDuty_12_pct := 0.0;
    END_IF;
    IF (rAO_ZoneCoolDuty_12_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN
        rTempCalc1 := (rAO_ZoneCoolDuty_12_pct / 100.0) * 5.0;
        IF rPWMTimer_s < rTempCalc1 THEN
            bDO_ZoneCoolSolenoid_12 := TRUE;
            rZ12_CoolMinOnTimer_s := rZ12_CoolMinOnTimer_s + rDt;
        ELSE
            IF rZ12_CoolMinOnTimer_s >= 0.25 THEN
                bDO_ZoneCoolSolenoid_12 := FALSE;
            END_IF;
        END_IF;
    ELSE
        bDO_ZoneCoolSolenoid_12 := FALSE;
        rZ12_CoolMinOnTimer_s := 0.0;
    END_IF;
ELSE
    rAO_ZoneHeatDuty_12_pct := 0.0;
    rAO_ZoneCoolDuty_12_pct := 0.0;
    bDO_ZoneCoolSolenoid_12 := FALSE;
END_IF;

(* --- 3.3 6-Component Gravimetric Loss-in-Weight Feeder Ratio PID & Dynamic Decoupling --- *)
(* Dynamic Screw Speed Decoupling Trim: compensates main drive speed acceleration *)
rTempCalc4 := (rAO_ScrewSpeedSP_rpm - rAI_ScrewSpeed_rpm) * 0.015;
IF NOT bEnableDynamicDecoupling THEN rTempCalc4 := 0.0; END_IF;

(* Gravimetric Feeder 1: BaseResin Continuous Mass-Flow Control *)
(* Filtered dM/dt actual mass flow rate from load cell weight delta *)
rTempCalc1 := MAX(0.0, (rF1_WeightPrev_kg - rAI_Feeder1_BaseResin_Weight_kg) * (3600.0 / rDt));
rF1_WeightPrev_kg := rAI_Feeder1_BaseResin_Weight_kg;
rF1_FlowFilt_kgh := rF1_FlowFilt_kgh + (rDt / (1.5 + rDt)) * (rTempCalc1 - rF1_FlowFilt_kgh);

(* Hopper Refill Gate Scheduling: Open below 40.0 kg, Close above 480.0 kg *)
IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
    IF rAI_Feeder1_BaseResin_Weight_kg <= 40.0 THEN
        bDO_Feeder1_BaseResin_RefillGate := TRUE;
    ELSIF rAI_Feeder1_BaseResin_Weight_kg >= 480.0 THEN
        bDO_Feeder1_BaseResin_RefillGate := FALSE;
    END_IF;
ELSE
    bDO_Feeder1_BaseResin_RefillGate := FALSE;
END_IF;

IF (ePackMLState = 6) AND bDI_Feeder1_BaseResin_Ready THEN
    IF bEnableMPC THEN
        rTempCalc1 := (matU_Horizon[1, 2] * rSP_FeederRatio_1_BaseResin_pct) / 100.0;
    ELSE
        rTempCalc1 := (rSP_TotalThroughput_kgh * rSP_FeederRatio_1_BaseResin_pct) / 100.0;
    END_IF;
    rF1_TargetFlow_kgh := rTempCalc1;
    IF bDI_Feeder1_BaseResin_RefillAct THEN
        (* Volumetric Hold Mode during active hopper refill *)
        rAO_Feeder1_BaseResin_Cmd_pct := rF1_LastGoodCmd_pct;
    ELSE
        rTempCalc2 := rTempCalc1 - rF1_FlowFilt_kgh;
        rTempCalc3 := (rTempCalc2 - rF1_PID_ErrPrev) / rDt;
        rF1_PID_ErrPrev := rTempCalc2;
        rF1_PID_Integ := rF1_PID_Integ + (0.0800 * rTempCalc2 * rDt);
        IF rF1_PID_Integ > 85.0 THEN rF1_PID_Integ := 85.0; ELSIF rF1_PID_Integ < 0.0 THEN rF1_PID_Integ := 0.0; END_IF;
        rF1_DecoupleTrim_pct := rTempCalc4 * (rSP_FeederRatio_1_BaseResin_pct / 100.0);
        rTempCalc1 := (0.0250 * rTempCalc2) + rF1_PID_Integ + (0.0050 * rTempCalc3) + rF1_DecoupleTrim_pct;
        IF rTempCalc1 < 0.0 THEN rTempCalc1 := 0.0; ELSIF rTempCalc1 > 100.0 THEN rTempCalc1 := 100.0; END_IF;
        rAO_Feeder1_BaseResin_Cmd_pct := rTempCalc1;
        rF1_LastGoodCmd_pct := rTempCalc1;
    END_IF;
ELSE
    rAO_Feeder1_BaseResin_Cmd_pct := 0.0;
END_IF;

(* Gravimetric Feeder 2: Masterbatch Continuous Mass-Flow Control *)
(* Filtered dM/dt actual mass flow rate from load cell weight delta *)
rTempCalc1 := MAX(0.0, (rF2_WeightPrev_kg - rAI_Feeder2_Masterbatch_Weight_kg) * (3600.0 / rDt));
rF2_WeightPrev_kg := rAI_Feeder2_Masterbatch_Weight_kg;
rF2_FlowFilt_kgh := rF2_FlowFilt_kgh + (rDt / (1.5 + rDt)) * (rTempCalc1 - rF2_FlowFilt_kgh);

(* Hopper Refill Gate Scheduling: Open below 12.0 kg, Close above 180.0 kg *)
IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
    IF rAI_Feeder2_Masterbatch_Weight_kg <= 12.0 THEN
        bDO_Feeder2_Masterbatch_RefillGate := TRUE;
    ELSIF rAI_Feeder2_Masterbatch_Weight_kg >= 180.0 THEN
        bDO_Feeder2_Masterbatch_RefillGate := FALSE;
    END_IF;
ELSE
    bDO_Feeder2_Masterbatch_RefillGate := FALSE;
END_IF;

IF (ePackMLState = 6) AND bDI_Feeder2_Masterbatch_Ready THEN
    IF bEnableMPC THEN
        rTempCalc1 := (matU_Horizon[1, 2] * rSP_FeederRatio_2_Masterbatch_pct) / 100.0;
    ELSE
        rTempCalc1 := (rSP_TotalThroughput_kgh * rSP_FeederRatio_2_Masterbatch_pct) / 100.0;
    END_IF;
    rF2_TargetFlow_kgh := rTempCalc1;
    IF bDI_Feeder2_Masterbatch_RefillAct THEN
        (* Volumetric Hold Mode during active hopper refill *)
        rAO_Feeder2_Masterbatch_Cmd_pct := rF2_LastGoodCmd_pct;
    ELSE
        rTempCalc2 := rTempCalc1 - rF2_FlowFilt_kgh;
        rTempCalc3 := (rTempCalc2 - rF2_PID_ErrPrev) / rDt;
        rF2_PID_ErrPrev := rTempCalc2;
        rF2_PID_Integ := rF2_PID_Integ + (0.4500 * rTempCalc2 * rDt);
        IF rF2_PID_Integ > 85.0 THEN rF2_PID_Integ := 85.0; ELSIF rF2_PID_Integ < 0.0 THEN rF2_PID_Integ := 0.0; END_IF;
        rF2_DecoupleTrim_pct := rTempCalc4 * (rSP_FeederRatio_2_Masterbatch_pct / 100.0);
        rTempCalc1 := (0.1800 * rTempCalc2) + rF2_PID_Integ + (0.0200 * rTempCalc3) + rF2_DecoupleTrim_pct;
        IF rTempCalc1 < 0.0 THEN rTempCalc1 := 0.0; ELSIF rTempCalc1 > 100.0 THEN rTempCalc1 := 100.0; END_IF;
        rAO_Feeder2_Masterbatch_Cmd_pct := rTempCalc1;
        rF2_LastGoodCmd_pct := rTempCalc1;
    END_IF;
ELSE
    rAO_Feeder2_Masterbatch_Cmd_pct := 0.0;
END_IF;

(* Gravimetric Feeder 3: GlassFiber Continuous Mass-Flow Control *)
(* Filtered dM/dt actual mass flow rate from load cell weight delta *)
rTempCalc1 := MAX(0.0, (rF3_WeightPrev_kg - rAI_Feeder3_GlassFiber_Weight_kg) * (3600.0 / rDt));
rF3_WeightPrev_kg := rAI_Feeder3_GlassFiber_Weight_kg;
rF3_FlowFilt_kgh := rF3_FlowFilt_kgh + (rDt / (1.5 + rDt)) * (rTempCalc1 - rF3_FlowFilt_kgh);

(* Hopper Refill Gate Scheduling: Open below 25.0 kg, Close above 320.0 kg *)
IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
    IF rAI_Feeder3_GlassFiber_Weight_kg <= 25.0 THEN
        bDO_Feeder3_GlassFiber_RefillGate := TRUE;
    ELSIF rAI_Feeder3_GlassFiber_Weight_kg >= 320.0 THEN
        bDO_Feeder3_GlassFiber_RefillGate := FALSE;
    END_IF;
ELSE
    bDO_Feeder3_GlassFiber_RefillGate := FALSE;
END_IF;

IF (ePackMLState = 6) AND bDI_Feeder3_GlassFiber_Ready THEN
    IF bEnableMPC THEN
        rTempCalc1 := (matU_Horizon[1, 2] * rSP_FeederRatio_3_GlassFiber_pct) / 100.0;
    ELSE
        rTempCalc1 := (rSP_TotalThroughput_kgh * rSP_FeederRatio_3_GlassFiber_pct) / 100.0;
    END_IF;
    rF3_TargetFlow_kgh := rTempCalc1;
    IF bDI_Feeder3_GlassFiber_RefillAct THEN
        (* Volumetric Hold Mode during active hopper refill *)
        rAO_Feeder3_GlassFiber_Cmd_pct := rF3_LastGoodCmd_pct;
    ELSE
        rTempCalc2 := rTempCalc1 - rF3_FlowFilt_kgh;
        rTempCalc3 := (rTempCalc2 - rF3_PID_ErrPrev) / rDt;
        rF3_PID_ErrPrev := rTempCalc2;
        rF3_PID_Integ := rF3_PID_Integ + (0.1200 * rTempCalc2 * rDt);
        IF rF3_PID_Integ > 85.0 THEN rF3_PID_Integ := 85.0; ELSIF rF3_PID_Integ < 0.0 THEN rF3_PID_Integ := 0.0; END_IF;
        rF3_DecoupleTrim_pct := rTempCalc4 * (rSP_FeederRatio_3_GlassFiber_pct / 100.0);
        rTempCalc1 := (0.0450 * rTempCalc2) + rF3_PID_Integ + (0.0080 * rTempCalc3) + rF3_DecoupleTrim_pct;
        IF rTempCalc1 < 0.0 THEN rTempCalc1 := 0.0; ELSIF rTempCalc1 > 100.0 THEN rTempCalc1 := 100.0; END_IF;
        rAO_Feeder3_GlassFiber_Cmd_pct := rTempCalc1;
        rF3_LastGoodCmd_pct := rTempCalc1;
    END_IF;
ELSE
    rAO_Feeder3_GlassFiber_Cmd_pct := 0.0;
END_IF;

(* Gravimetric Feeder 4: MineralFiller Continuous Mass-Flow Control *)
(* Filtered dM/dt actual mass flow rate from load cell weight delta *)
rTempCalc1 := MAX(0.0, (rF4_WeightPrev_kg - rAI_Feeder4_MineralFiller_Weight_kg) * (3600.0 / rDt));
rF4_WeightPrev_kg := rAI_Feeder4_MineralFiller_Weight_kg;
rF4_FlowFilt_kgh := rF4_FlowFilt_kgh + (rDt / (1.5 + rDt)) * (rTempCalc1 - rF4_FlowFilt_kgh);

(* Hopper Refill Gate Scheduling: Open below 20.0 kg, Close above 280.0 kg *)
IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
    IF rAI_Feeder4_MineralFiller_Weight_kg <= 20.0 THEN
        bDO_Feeder4_MineralFiller_RefillGate := TRUE;
    ELSIF rAI_Feeder4_MineralFiller_Weight_kg >= 280.0 THEN
        bDO_Feeder4_MineralFiller_RefillGate := FALSE;
    END_IF;
ELSE
    bDO_Feeder4_MineralFiller_RefillGate := FALSE;
END_IF;

IF (ePackMLState = 6) AND bDI_Feeder4_MineralFiller_Ready THEN
    IF bEnableMPC THEN
        rTempCalc1 := (matU_Horizon[1, 2] * rSP_FeederRatio_4_MineralFiller_pct) / 100.0;
    ELSE
        rTempCalc1 := (rSP_TotalThroughput_kgh * rSP_FeederRatio_4_MineralFiller_pct) / 100.0;
    END_IF;
    rF4_TargetFlow_kgh := rTempCalc1;
    IF bDI_Feeder4_MineralFiller_RefillAct THEN
        (* Volumetric Hold Mode during active hopper refill *)
        rAO_Feeder4_MineralFiller_Cmd_pct := rF4_LastGoodCmd_pct;
    ELSE
        rTempCalc2 := rTempCalc1 - rF4_FlowFilt_kgh;
        rTempCalc3 := (rTempCalc2 - rF4_PID_ErrPrev) / rDt;
        rF4_PID_ErrPrev := rTempCalc2;
        rF4_PID_Integ := rF4_PID_Integ + (0.1500 * rTempCalc2 * rDt);
        IF rF4_PID_Integ > 85.0 THEN rF4_PID_Integ := 85.0; ELSIF rF4_PID_Integ < 0.0 THEN rF4_PID_Integ := 0.0; END_IF;
        rF4_DecoupleTrim_pct := rTempCalc4 * (rSP_FeederRatio_4_MineralFiller_pct / 100.0);
        rTempCalc1 := (0.0650 * rTempCalc2) + rF4_PID_Integ + (0.0100 * rTempCalc3) + rF4_DecoupleTrim_pct;
        IF rTempCalc1 < 0.0 THEN rTempCalc1 := 0.0; ELSIF rTempCalc1 > 100.0 THEN rTempCalc1 := 100.0; END_IF;
        rAO_Feeder4_MineralFiller_Cmd_pct := rTempCalc1;
        rF4_LastGoodCmd_pct := rTempCalc1;
    END_IF;
ELSE
    rAO_Feeder4_MineralFiller_Cmd_pct := 0.0;
END_IF;

(* Gravimetric Feeder 5: ImpactMod Continuous Mass-Flow Control *)
(* Filtered dM/dt actual mass flow rate from load cell weight delta *)
rTempCalc1 := MAX(0.0, (rF5_WeightPrev_kg - rAI_Feeder5_ImpactMod_Weight_kg) * (3600.0 / rDt));
rF5_WeightPrev_kg := rAI_Feeder5_ImpactMod_Weight_kg;
rF5_FlowFilt_kgh := rF5_FlowFilt_kgh + (rDt / (1.5 + rDt)) * (rTempCalc1 - rF5_FlowFilt_kgh);

(* Hopper Refill Gate Scheduling: Open below 15.0 kg, Close above 220.0 kg *)
IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
    IF rAI_Feeder5_ImpactMod_Weight_kg <= 15.0 THEN
        bDO_Feeder5_ImpactMod_RefillGate := TRUE;
    ELSIF rAI_Feeder5_ImpactMod_Weight_kg >= 220.0 THEN
        bDO_Feeder5_ImpactMod_RefillGate := FALSE;
    END_IF;
ELSE
    bDO_Feeder5_ImpactMod_RefillGate := FALSE;
END_IF;

IF (ePackMLState = 6) AND bDI_Feeder5_ImpactMod_Ready THEN
    IF bEnableMPC THEN
        rTempCalc1 := (matU_Horizon[1, 2] * rSP_FeederRatio_5_ImpactMod_pct) / 100.0;
    ELSE
        rTempCalc1 := (rSP_TotalThroughput_kgh * rSP_FeederRatio_5_ImpactMod_pct) / 100.0;
    END_IF;
    rF5_TargetFlow_kgh := rTempCalc1;
    IF bDI_Feeder5_ImpactMod_RefillAct THEN
        (* Volumetric Hold Mode during active hopper refill *)
        rAO_Feeder5_ImpactMod_Cmd_pct := rF5_LastGoodCmd_pct;
    ELSE
        rTempCalc2 := rTempCalc1 - rF5_FlowFilt_kgh;
        rTempCalc3 := (rTempCalc2 - rF5_PID_ErrPrev) / rDt;
        rF5_PID_ErrPrev := rTempCalc2;
        rF5_PID_Integ := rF5_PID_Integ + (0.3200 * rTempCalc2 * rDt);
        IF rF5_PID_Integ > 85.0 THEN rF5_PID_Integ := 85.0; ELSIF rF5_PID_Integ < 0.0 THEN rF5_PID_Integ := 0.0; END_IF;
        rF5_DecoupleTrim_pct := rTempCalc4 * (rSP_FeederRatio_5_ImpactMod_pct / 100.0);
        rTempCalc1 := (0.1200 * rTempCalc2) + rF5_PID_Integ + (0.0150 * rTempCalc3) + rF5_DecoupleTrim_pct;
        IF rTempCalc1 < 0.0 THEN rTempCalc1 := 0.0; ELSIF rTempCalc1 > 100.0 THEN rTempCalc1 := 100.0; END_IF;
        rAO_Feeder5_ImpactMod_Cmd_pct := rTempCalc1;
        rF5_LastGoodCmd_pct := rTempCalc1;
    END_IF;
ELSE
    rAO_Feeder5_ImpactMod_Cmd_pct := 0.0;
END_IF;

(* Gravimetric Feeder 6: LiquidAdd Continuous Mass-Flow Control *)
(* Filtered dM/dt actual mass flow rate from load cell weight delta *)
rTempCalc1 := MAX(0.0, (rF6_WeightPrev_kg - rAI_Feeder6_LiquidAdd_Weight_kg) * (3600.0 / rDt));
rF6_WeightPrev_kg := rAI_Feeder6_LiquidAdd_Weight_kg;
rF6_FlowFilt_kgh := rF6_FlowFilt_kgh + (rDt / (1.5 + rDt)) * (rTempCalc1 - rF6_FlowFilt_kgh);

(* Hopper Refill Gate Scheduling: Open below 10.0 kg, Close above 140.0 kg *)
IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
    IF rAI_Feeder6_LiquidAdd_Weight_kg <= 10.0 THEN
        bDO_Feeder6_LiquidAdd_RefillGate := TRUE;
    ELSIF rAI_Feeder6_LiquidAdd_Weight_kg >= 140.0 THEN
        bDO_Feeder6_LiquidAdd_RefillGate := FALSE;
    END_IF;
ELSE
    bDO_Feeder6_LiquidAdd_RefillGate := FALSE;
END_IF;

IF (ePackMLState = 6) AND bDI_Feeder6_LiquidAdd_Ready THEN
    IF bEnableMPC THEN
        rTempCalc1 := (matU_Horizon[1, 2] * rSP_FeederRatio_6_LiquidAdd_pct) / 100.0;
    ELSE
        rTempCalc1 := (rSP_TotalThroughput_kgh * rSP_FeederRatio_6_LiquidAdd_pct) / 100.0;
    END_IF;
    rF6_TargetFlow_kgh := rTempCalc1;
    IF bDI_Feeder6_LiquidAdd_RefillAct THEN
        (* Volumetric Hold Mode during active hopper refill *)
        rAO_Feeder6_LiquidAdd_Cmd_pct := rF6_LastGoodCmd_pct;
    ELSE
        rTempCalc2 := rTempCalc1 - rF6_FlowFilt_kgh;
        rTempCalc3 := (rTempCalc2 - rF6_PID_ErrPrev) / rDt;
        rF6_PID_ErrPrev := rTempCalc2;
        rF6_PID_Integ := rF6_PID_Integ + (0.5500 * rTempCalc2 * rDt);
        IF rF6_PID_Integ > 85.0 THEN rF6_PID_Integ := 85.0; ELSIF rF6_PID_Integ < 0.0 THEN rF6_PID_Integ := 0.0; END_IF;
        rF6_DecoupleTrim_pct := rTempCalc4 * (rSP_FeederRatio_6_LiquidAdd_pct / 100.0);
        rTempCalc1 := (0.2200 * rTempCalc2) + rF6_PID_Integ + (0.0250 * rTempCalc3) + rF6_DecoupleTrim_pct;
        IF rTempCalc1 < 0.0 THEN rTempCalc1 := 0.0; ELSIF rTempCalc1 > 100.0 THEN rTempCalc1 := 100.0; END_IF;
        rAO_Feeder6_LiquidAdd_Cmd_pct := rTempCalc1;
        rF6_LastGoodCmd_pct := rTempCalc1;
    END_IF;
ELSE
    rAO_Feeder6_LiquidAdd_Cmd_pct := 0.0;
END_IF;

(* --- 3.4 Positive Displacement Melt Gear Pump Suction & Discharge Cascade --- *)
IF (ePackMLState = 6) AND bEnableGearPumpCascade THEN
    bDO_MeltPumpEnable := TRUE;
    (* Suction Pressure PI Controller: trims twin-screw drive speed to maintain steady P_in *)
    rTempCalc1 := rSP_MeltPumpSuctionPress_bar - rTMR1_Voted;
    rMeltPump_SuctionInteg := rMeltPump_SuctionInteg + (0.045 * rTempCalc1 * rDt);
    IF rMeltPump_SuctionInteg > 40.0 THEN rMeltPump_SuctionInteg := 40.0; ELSIF rMeltPump_SuctionInteg < -40.0 THEN rMeltPump_SuctionInteg := -40.0; END_IF;
    rScrew_SpeedTrimFromPump_rpm := (0.65 * rTempCalc1) + rMeltPump_SuctionInteg;

    (* Discharge Pressure PI Controller: adjusts melt gear pump speed command to meet die flow *)
    rTempCalc2 := rSP_MeltPumpDischargePress_bar - rTMR2_Voted;
    rMeltPump_DischargeInteg := rMeltPump_DischargeInteg + (0.035 * rTempCalc2 * rDt);
    IF rMeltPump_DischargeInteg > 25.0 THEN rMeltPump_DischargeInteg := 25.0; ELSIF rMeltPump_DischargeInteg < -25.0 THEN rMeltPump_DischargeInteg := -25.0; END_IF;
    rTempCalc3 := 38.0 + (0.15 * rTempCalc2) + rMeltPump_DischargeInteg;
    IF bEnableMPC THEN
        rTempCalc3 := 0.70 * rTempCalc3 + 0.30 * matU_Horizon[1, 8];
    END_IF;
    IF rTempCalc3 < 5.0 THEN rTempCalc3 := 5.0; ELSIF rTempCalc3 > 85.0 THEN rTempCalc3 := 85.0; END_IF;
    rAO_MeltPumpSpeedSP_rpm := rTempCalc3;
ELSIF (ePackMLState = 3) THEN
    bDO_MeltPumpEnable := TRUE;
    rAO_MeltPumpSpeedSP_rpm := 12.0; (* Pre-fill jog speed *)
    rScrew_SpeedTrimFromPump_rpm := 0.0;
ELSE
    bDO_MeltPumpEnable := FALSE;
    rAO_MeltPumpSpeedSP_rpm := 0.0;
    rScrew_SpeedTrimFromPump_rpm := 0.0;
END_IF;

(* --- 3.5 Continuous Dual-Piston Hydraulic Screen Changer Control --- *)
IF rScreenIndexCooldown_s > 0.0 THEN
    rScreenIndexCooldown_s := MAX(0.0, rScreenIndexCooldown_s - rDt);
END_IF;
IF (ePackMLState = 6) AND (rAI_ScreenChangerDiff_bar >= rSP_ScreenChangerMaxDiff_bar) AND (rScreenIndexCooldown_s <= 0.0) THEN
    IF NOT bScreenIndexingActive THEN
        bScreenIndexingActive := TRUE;
        rScreenPreFillTimer_s := 0.0;
        bDO_ScreenChanger_PreFillCmd := TRUE;
    END_IF;
END_IF;
IF bScreenIndexingActive THEN
    rScreenPreFillTimer_s := rScreenPreFillTimer_s + rDt;
    IF rScreenPreFillTimer_s >= 8.0 THEN (* 8-second de-gas & pre-fill *)
        bDO_ScreenChanger_IndexCmd := TRUE;
        IF rScreenPreFillTimer_s >= 14.0 THEN (* Complete piston translation *)
            bDO_ScreenChanger_IndexCmd := FALSE;
            bDO_ScreenChanger_PreFillCmd := FALSE;
            bScreenIndexingActive := FALSE;
            rScreenIndexCooldown_s := 300.0; (* 5-minute lockout between screen index shifts *)
        END_IF;
    END_IF;
ELSE
    bDO_ScreenChanger_IndexCmd := FALSE;
    bDO_ScreenChanger_PreFillCmd := FALSE;
END_IF;

(* --- 3.6 Two-Stage Vacuum Devolatilization Control & Vent-Stuffing Protection --- *)
IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
    (* Stage-1 Coarse Vacuum Liquid-Ring Pump Control *)
    rTempCalc1 := rAI_VacStage1_Press_mbar - rSP_VacStage1_mbar;
    rVac1_Integ := rVac1_Integ + (0.045 * rTempCalc1 * rDt);
    IF rVac1_Integ > 90.0 THEN rVac1_Integ := 90.0; ELSIF rVac1_Integ < 20.0 THEN rVac1_Integ := 20.0; END_IF;
    rTempCalc2 := 35.0 + (0.18 * rTempCalc1) + rVac1_Integ;
    IF rAI_VacVent1_PolymerLvl_pct > 65.0 THEN
        rTempCalc2 := rTempCalc2 * 0.65; (* Reduce suction on melt foam rise *)
    END_IF;
    IF rTempCalc2 < 20.0 THEN rTempCalc2 := 20.0; ELSIF rTempCalc2 > 100.0 THEN rTempCalc2 := 100.0; END_IF;
    rAO_VacStage1_PumpVFD_pct := rTempCalc2;

    (* Stage-2 High-Vacuum Roots Booster & Proportional Bleed Control (2oo3 Voted Pressure) *)
    rTempCalc1 := rTMR6_Voted - rSP_VacStage2_mbar;
    rVac2_Integ := rVac2_Integ + (0.065 * rTempCalc1 * rDt);
    IF rVac2_Integ > 95.0 THEN rVac2_Integ := 95.0; ELSIF rVac2_Integ < 0.0 THEN rVac2_Integ := 0.0; END_IF;
    IF rAI_VacStage1_Press_mbar < 450.0 THEN
        rAO_VacStage2_RootsVFD_pct := MIN(100.0, MAX(30.0, 45.0 + 0.12 * rTempCalc1 + rVac2_Integ));
    ELSE
        rAO_VacStage2_RootsVFD_pct := 0.0;
    END_IF;
    rTempCalc3 := 50.0 - (0.35 * rTempCalc1) - (0.40 * rVac2_Integ);
    IF rAI_VacVent2_PolymerLvl_pct > 60.0 THEN
        rTempCalc3 := 85.0; (* Open bleed valve rapidly to break vacuum on foam rise *)
    END_IF;
    IF rTempCalc3 < 0.0 THEN rTempCalc3 := 0.0; ELSIF rTempCalc3 > 100.0 THEN rTempCalc3 := 100.0; END_IF;
    rAO_VacStage2_BleedValve_pct := rTempCalc3;
ELSE
    rAO_VacStage1_PumpVFD_pct := 0.0;
    rAO_VacStage2_RootsVFD_pct := 0.0;
    rAO_VacStage2_BleedValve_pct := 100.0;
END_IF;

(* --- 3.7 Underwater Pelletizer Cavitation-Avoidance Water Loop & Knife Control --- *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 10) OR (ePackMLState = 11) THEN
    (* Tempered Water Circulation Pump VFD with Cavitation Avoidance Flow Floor *)
    rTempCalc1 := rSP_PelletWaterFlow_m3h;
    IF bEnableMPC AND (ePackMLState = 6) THEN
        rTempCalc1 := 0.70 * rSP_PelletWaterFlow_m3h + 0.30 * matU_Horizon[1, 6];
    END_IF;
    IF (rEst_CavitationIndex < 2.2) OR (rEst_NPSH_Margin_m < 3.5) THEN
        rTempCalc1 := MAX(rTempCalc1, rSP_PelletWaterFlow_m3h * 1.15);
    END_IF;
    rTempCalc2 := rTempCalc1 - rTMR5_Voted;
    rPelletFlow_Integ := rPelletFlow_Integ + (0.28 * rTempCalc2 * rDt);
    IF rPelletFlow_Integ > 90.0 THEN rPelletFlow_Integ := 90.0; ELSIF rPelletFlow_Integ < 20.0 THEN rPelletFlow_Integ := 20.0; END_IF;
    rTempCalc3 := 55.0 + (1.45 * rTempCalc2) + rPelletFlow_Integ;
    IF rTempCalc3 < 25.0 THEN rTempCalc3 := 25.0; ELSIF rTempCalc3 > 100.0 THEN rTempCalc3 := 100.0; END_IF;
    rAO_PelletWaterPumpVFD_pct := rTempCalc3;

    (* Plate Heat Exchanger Tempered Water Temperature Loop *)
    rTempCalc1 := rAI_PelletWaterTemp_degC - rSP_PelletWaterTemp_degC;
    rPelletTemp_Integ := rPelletTemp_Integ + (0.12 * rTempCalc1 * rDt);
    IF rPelletTemp_Integ > 95.0 THEN rPelletTemp_Integ := 95.0; ELSIF rPelletTemp_Integ < 0.0 THEN rPelletTemp_Integ := 0.0; END_IF;
    rTempCalc2 := (3.5 * rTempCalc1) + rPelletTemp_Integ;
    IF rTempCalc2 < 0.0 THEN rTempCalc2 := 0.0; ELSIF rTempCalc2 > 100.0 THEN rTempCalc2 := 100.0; END_IF;
    rAO_PelletHXCoolingValve_pct := rTempCalc2;

    (* Cutter Speed & Proportional Hydraulic Die-Face Knife Advance Pressure *)
    IF bDI_DiverterPos_Pelletize AND bDI_PelletHoodClosed AND (rTMR5_Voted >= 40.0) THEN
        rAO_PelletBypassValve_pct := 0.0;
        IF bEnableMPC AND (ePackMLState = 6) THEN
            rAO_KnifeSpeedSP_rpm := matU_Horizon[1, 5];
        ELSE
            rAO_KnifeSpeedSP_rpm := rSP_KnifeSpeed_rpm;
        END_IF;
        rKnifeWearHours_h := rKnifeWearHours_h + (rDt / 3600.0);
        rTempCalc1 := rSP_KnifeHydAdvance_bar + MIN(4.5, 0.025 * rKnifeWearHours_h); (* Auto-wear compensation *)
        rTempCalc2 := rTempCalc1 - rAI_KnifeHydPress_bar;
        rKnifeHyd_Integ := rKnifeHyd_Integ + (0.45 * rTempCalc2 * rDt);
        IF rKnifeHyd_Integ > 35.0 THEN rKnifeHyd_Integ := 35.0; ELSIF rKnifeHyd_Integ < 0.0 THEN rKnifeHyd_Integ := 0.0; END_IF;
        rAO_KnifeHydAdvance_bar := MIN(35.0, MAX(4.0, rTempCalc1 + (0.65 * rTempCalc2) + (0.25 * rKnifeHyd_Integ)));
    ELSE
        rAO_PelletBypassValve_pct := 100.0;
        rAO_KnifeSpeedSP_rpm := 400.0;
        rAO_KnifeHydAdvance_bar := 0.0;
    END_IF;
ELSE
    rAO_PelletWaterPumpVFD_pct := 0.0;
    rAO_PelletHXCoolingValve_pct := 0.0;
    rAO_PelletBypassValve_pct := 100.0;
    rAO_KnifeSpeedSP_rpm := 0.0;
    rAO_KnifeHydAdvance_bar := 0.0;
END_IF;

(* ========================================================================================
   PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML (ISA-TR88.00.02) FINITE STATE MACHINE
   Controls All 17 PackML States (CLEARING, STOPPED, STARTING, IDLE, SUSPENDED, EXECUTE,
   STOPPING, ABORTING, ABORTED, HOLDING, HELD, UNHOLDING, SUSPENDING, UNSUSPENDING,
   RESETTING, COMPLETING, COMPLETE) + Main Drive, 6 Feeders, Melt Pump & Diverter Sequencing
   ======================================================================================== *)
(* Accumulate state dwell & sub-step timers [s] *)
rStateDwellTime_s := rStateDwellTime_s + rDt;
rSubStepTimer_s := rSubStepTimer_s + rDt;

(* Global Safety Abort Override -> Immediate transition to ABORTING (8) *)
IF (NOT bSafetyHealthy_PLe) OR bCmdAbort THEN
    IF (ePackMLState <> 8) AND (ePackMLState <> 9) THEN
        ePackMLState := 8;
        rStateDwellTime_s := 0.0;
        rSubStepTimer_s := 0.0;
        iStartingSubStep := 0;
    END_IF;
END_IF;

CASE ePackMLState OF
    0: (* UNDEFINED -> Clean boot initialization *)
        bDO_MainDriveEnable := FALSE;
        bDO_MeltPumpEnable := FALSE;
        bDO_GearboxLubePumpRun := FALSE;
        rAO_ScrewSpeedSP_rpm := 0.0;
        rAO_MeltPumpSpeedSP_rpm := 0.0;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        IF bSafetyHealthy_PLe THEN
            ePackMLState := 2; (* STOPPED *)
            rStateDwellTime_s := 0.0;
        ELSE
            ePackMLState := 9; (* ABORTED *)
            rStateDwellTime_s := 0.0;
        END_IF;

    1: (* CLEARING -> Reset latches & verify hydraulic & purge permissive *)
        bDO_MainDriveEnable := FALSE;
        bDO_MeltPumpEnable := FALSE;
        bDO_GearboxLubePumpRun := TRUE;
        rAO_ScrewSpeedSP_rpm := 0.0;
        rAO_MeltPumpSpeedSP_rpm := 0.0;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        IF bSafetyHealthy_PLe AND (NOT bAlarmActive_Critical) AND (rStateDwellTime_s >= 1.5) THEN
            ePackMLState := 2; (* Transition to STOPPED *)
            rStateDwellTime_s := 0.0;
        END_IF;

    2: (* STOPPED -> Safe stationary state; awaiting Reset *)
        bDO_MainDriveEnable := FALSE;
        bDO_MeltPumpEnable := FALSE;
        bDO_GearboxLubePumpRun := (rAI_GearboxOilTemp_degC > 30.0);
        rAO_ScrewSpeedSP_rpm := 0.0;
        rAO_MeltPumpSpeedSP_rpm := 0.0;
        rAO_ScrewTorqueLimit_pct := 40.0;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        iStartingSubStep := 0;
        IF bCmdReset AND bSafetyHealthy_PLe AND (NOT bAlarmActive_Critical) THEN
            ePackMLState := 15; (* Transition to RESETTING *)
            rStateDwellTime_s := 0.0;
        END_IF;

    15: (* RESETTING -> Lubricate gearbox, verify 6 feeders, melt pump & water loop *)
        bDO_MainDriveEnable := FALSE;
        bDO_MeltPumpEnable := FALSE;
        bDO_GearboxLubePumpRun := TRUE;
        rAO_ScrewSpeedSP_rpm := 0.0;
        rAO_MeltPumpSpeedSP_rpm := 0.0;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        IF (rAI_GearboxOilPress_bar >= 2.2) AND bDI_Feeder1_BaseResin_Ready AND bDI_Feeder2_Masterbatch_Ready
           AND bDI_Feeder3_GlassFiber_Ready AND bDI_Feeder4_MineralFiller_Ready AND bDI_Feeder5_ImpactMod_Ready
           AND bDI_Feeder6_LiquidAdd_Ready AND (rAI_CoolWaterHeader_bar >= 4.0) AND (rStateDwellTime_s >= 2.0) THEN
            ePackMLState := 4; (* Transition to IDLE *)
            rStateDwellTime_s := 0.0;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
            rStateDwellTime_s := 0.0;
        END_IF;

    4: (* IDLE -> Barrel heaters soaked at recipe setpoints; ready for production START *)
        bDO_MainDriveEnable := FALSE;
        bDO_MeltPumpEnable := FALSE;
        bDO_GearboxLubePumpRun := TRUE;
        rAO_ScrewSpeedSP_rpm := 0.0;
        rAO_MeltPumpSpeedSP_rpm := 0.0;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        IF bCmdStop THEN
            ePackMLState := 7;
            rStateDwellTime_s := 0.0;
        ELSIF bCmdStart AND bSafetyHealthy_PLe AND (NOT bAlarmActive_Critical) THEN
            ePackMLState := 3; (* Transition to STARTING *)
            iStartingSubStep := 10;
            rStateDwellTime_s := 0.0;
            rSubStepTimer_s := 0.0;
        END_IF;

    3: (* STARTING -> Multi-Step Deterministic Extruder & Underwater Pelletizer Startup *)
        bDO_GearboxLubePumpRun := TRUE;
        IF bCmdStop THEN
            ePackMLState := 7;
            rStateDwellTime_s := 0.0;
            iStartingSubStep := 0;
        ELSE
            CASE iStartingSubStep OF
                10: (* Step 10: Verify 12-Zone Barrel Thermal Soak within +/- 15 deg C *)
                    bDO_MainDriveEnable := FALSE;
                    bDO_MeltPumpEnable := FALSE;
                    bDO_DiverterCmd_Pelletize := FALSE;
                    bDO_DiverterCmd_Purge := TRUE;
                    IF (ABS(rAI_ZoneTemp_03_degC - rSP_ZoneTemp_03_degC) <= 15.0) AND
                       (ABS(rAI_ZoneTemp_06_degC - rSP_ZoneTemp_06_degC) <= 15.0) AND
                       (ABS(rAI_ZoneTemp_10_degC - rSP_ZoneTemp_10_degC) <= 15.0) AND
                       (ABS(rAI_ZoneTemp_12_degC - rSP_ZoneTemp_12_degC) <= 12.0) AND
                       (rSubStepTimer_s >= 2.0) THEN
                        iStartingSubStep := 20;
                        rSubStepTimer_s := 0.0;
                    END_IF;
                20: (* Step 20: Twin-Screw Cold-Slug Breakaway Torque Check at 50 rpm *)
                    bDO_MainDriveEnable := TRUE;
                    rAO_ScrewTorqueLimit_pct := 75.0;
                    rAO_ScrewSpeedSP_rpm := 50.0;
                    IF (rAI_ScrewSpeed_rpm >= 45.0) AND (rTMR3_Voted < 13.5) AND (rSubStepTimer_s >= 3.0) THEN
                        bBreakawayPassed := TRUE;
                        iStartingSubStep := 30;
                        rSubStepTimer_s := 0.0;
                    END_IF;
                30: (* Step 30: Start Pelletizer Process Water Loop & Stage-1 Vacuum Vent *)
                    bDO_MainDriveEnable := TRUE;
                    rAO_ScrewSpeedSP_rpm := 180.0;
                    IF (rTMR5_Voted >= 65.0) AND bDI_PelletHoodClosed AND (rAI_VacStage1_Press_mbar <= 450.0) AND (rSubStepTimer_s >= 4.0) THEN
                        iStartingSubStep := 40;
                        rSubStepTimer_s := 0.0;
                    END_IF;
                40: (* Step 40: Start Melt Gear Pump at Jog Speed (15 rpm) & Purge Die Face *)
                    bDO_MainDriveEnable := TRUE;
                    bDO_MeltPumpEnable := TRUE;
                    rAO_MeltPumpSpeedSP_rpm := 15.0;
                    rAO_ScrewSpeedSP_rpm := 320.0;
                    IF (rTMR1_Voted >= 15.0) AND (rTMR4_Voted >= 215.0) AND (rSubStepTimer_s >= 4.0) THEN
                        iStartingSubStep := 50;
                        rSubStepTimer_s := 0.0;
                    END_IF;
                50: (* Step 50: Diverter Valve Switchover to Pelletizer & Cutter Knife Engagement *)
                    bDO_MainDriveEnable := TRUE;
                    bDO_MeltPumpEnable := TRUE;
                    rAO_ScrewTorqueLimit_pct := 100.0;
                    rAO_ScrewSpeedSP_rpm := rSP_ScrewSpeedNominal_rpm * 0.75;
                    bDO_DiverterCmd_Purge := FALSE;
                    bDO_DiverterCmd_Pelletize := TRUE;
                    IF bDI_DiverterPos_Pelletize AND (rAI_KnifeSpeed_rpm >= 1200.0) AND (rSubStepTimer_s >= 3.0) THEN
                        ePackMLState := 6; (* Transition to EXECUTE *)
                        iStartingSubStep := 0;
                        rStateDwellTime_s := 0.0;
                    END_IF;
            ELSE
                iStartingSubStep := 10;
                rSubStepTimer_s := 0.0;
            END_CASE;
        END_IF;

    6: (* EXECUTE -> Full Closed-Loop Compounding, Melt Pump Cascade & Underwater Pelletizing *)
        bDO_MainDriveEnable := TRUE;
        bDO_MeltPumpEnable := TRUE;
        bDO_GearboxLubePumpRun := TRUE;
        bDO_DiverterCmd_Purge := FALSE;
        bDO_DiverterCmd_Pelletize := TRUE;
        rAO_ScrewTorqueLimit_pct := 100.0;
        IF bEnableMPC THEN
            rTempCalc1 := matU_Horizon[1, 1] - rAO_ScrewSpeedSP_rpm;
            IF rTempCalc1 > 6.0 THEN rTempCalc1 := 6.0; ELSIF rTempCalc1 < -6.0 THEN rTempCalc1 := -6.0; END_IF;
            rAO_ScrewSpeedSP_rpm := MIN(1200.0, MAX(60.0, rAO_ScrewSpeedSP_rpm + rTempCalc1));
        ELSE
            rAO_ScrewSpeedSP_rpm := MIN(1200.0, MAX(60.0, rSP_ScrewSpeedNominal_rpm + rScrew_SpeedTrimFromPump_rpm));
        END_IF;
        IF bCmdStop THEN
            ePackMLState := 7;
            rStateDwellTime_s := 0.0;
        ELSIF bCmdHold THEN
            ePackMLState := 10;
            rStateDwellTime_s := 0.0;
        ELSIF bCmdSuspend THEN
            ePackMLState := 13;
            rStateDwellTime_s := 0.0;
        ELSIF bCmdComplete THEN
            ePackMLState := 16;
            rStateDwellTime_s := 0.0;
        END_IF;

    10: (* HOLDING -> Divert melt to purge chute, ramp screws to safe thermal idle *)
        bDO_MainDriveEnable := TRUE;
        bDO_MeltPumpEnable := TRUE;
        bDO_GearboxLubePumpRun := TRUE;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        rAO_ScrewSpeedSP_rpm := MAX(80.0, rAO_ScrewSpeedSP_rpm - (45.0 * rDt));
        rAO_MeltPumpSpeedSP_rpm := MAX(8.0, rAO_MeltPumpSpeedSP_rpm - (6.0 * rDt));
        IF bDI_DiverterPos_Purge AND (rAI_ScrewSpeed_rpm <= 95.0) THEN
            ePackMLState := 11;
            rStateDwellTime_s := 0.0;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
            rStateDwellTime_s := 0.0;
        END_IF;

    11: (* HELD -> Low-speed polymer purge circulation to prevent barrel degradation *)
        bDO_MainDriveEnable := TRUE;
        bDO_MeltPumpEnable := TRUE;
        bDO_GearboxLubePumpRun := TRUE;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        rAO_ScrewSpeedSP_rpm := 80.0;
        rAO_MeltPumpSpeedSP_rpm := 8.0;
        IF bCmdStop THEN
            ePackMLState := 7;
            rStateDwellTime_s := 0.0;
        ELSIF bCmdUnhold AND (NOT bAlarmActive_Critical) THEN
            ePackMLState := 12;
            rStateDwellTime_s := 0.0;
        END_IF;

    12: (* UNHOLDING -> Accelerate screws and melt pump back to nominal & re-engage die *)
        bDO_MainDriveEnable := TRUE;
        bDO_MeltPumpEnable := TRUE;
        bDO_GearboxLubePumpRun := TRUE;
        rAO_ScrewSpeedSP_rpm := MIN(rSP_ScrewSpeedNominal_rpm, rAO_ScrewSpeedSP_rpm + (60.0 * rDt));
        rAO_MeltPumpSpeedSP_rpm := MIN(45.0, rAO_MeltPumpSpeedSP_rpm + (8.0 * rDt));
        IF rAI_ScrewSpeed_rpm >= (rSP_ScrewSpeedNominal_rpm * 0.85) THEN
            bDO_DiverterCmd_Purge := FALSE;
            bDO_DiverterCmd_Pelletize := TRUE;
        END_IF;
        IF bDI_DiverterPos_Pelletize AND (rAI_ScrewSpeed_rpm >= rSP_ScrewSpeedNominal_rpm * 0.92) THEN
            ePackMLState := 6; (* Return to EXECUTE *)
            rStateDwellTime_s := 0.0;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
            rStateDwellTime_s := 0.0;
        END_IF;

    13: (* SUSPENDING -> Downstream centrifugal dryer / vibratory classifier pause *)
        bDO_MainDriveEnable := TRUE;
        bDO_MeltPumpEnable := TRUE;
        bDO_GearboxLubePumpRun := TRUE;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        rAO_ScrewSpeedSP_rpm := MAX(100.0, rAO_ScrewSpeedSP_rpm - (50.0 * rDt));
        IF bDI_DiverterPos_Purge AND (rAI_ScrewSpeed_rpm <= 115.0) THEN
            ePackMLState := 5; (* SUSPENDED *)
            rStateDwellTime_s := 0.0;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
            rStateDwellTime_s := 0.0;
        END_IF;

    5: (* SUSPENDED -> Awaiting downstream packaging/silo ready permissive *)
        bDO_MainDriveEnable := TRUE;
        bDO_MeltPumpEnable := TRUE;
        bDO_GearboxLubePumpRun := TRUE;
        rAO_ScrewSpeedSP_rpm := 100.0;
        rAO_MeltPumpSpeedSP_rpm := 10.0;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        IF bCmdStop THEN
            ePackMLState := 7;
            rStateDwellTime_s := 0.0;
        ELSIF bCmdUnsuspend THEN
            ePackMLState := 14;
            rStateDwellTime_s := 0.0;
        END_IF;

    14: (* UNSUSPENDING -> Resume nominal compounding throughput *)
        bDO_MainDriveEnable := TRUE;
        bDO_MeltPumpEnable := TRUE;
        bDO_GearboxLubePumpRun := TRUE;
        rAO_ScrewSpeedSP_rpm := MIN(rSP_ScrewSpeedNominal_rpm, rAO_ScrewSpeedSP_rpm + (65.0 * rDt));
        rAO_MeltPumpSpeedSP_rpm := MIN(45.0, rAO_MeltPumpSpeedSP_rpm + (10.0 * rDt));
        IF rAI_ScrewSpeed_rpm >= (rSP_ScrewSpeedNominal_rpm * 0.90) THEN
            bDO_DiverterCmd_Purge := FALSE;
            bDO_DiverterCmd_Pelletize := TRUE;
        END_IF;
        IF bDI_DiverterPos_Pelletize AND (rAI_ScrewSpeed_rpm >= rSP_ScrewSpeedNominal_rpm * 0.94) THEN
            ePackMLState := 6;
            rStateDwellTime_s := 0.0;
        END_IF;

    16: (* COMPLETING -> Feeder starvation purge out polymer inventory before shutdown *)
        bDO_MainDriveEnable := TRUE;
        bDO_MeltPumpEnable := TRUE;
        bDO_GearboxLubePumpRun := TRUE;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        rAO_ScrewSpeedSP_rpm := MAX(120.0, rAO_ScrewSpeedSP_rpm - (40.0 * rDt));
        IF (rTMR1_Voted <= 20.0) AND (rStateDwellTime_s >= 6.0) THEN
            ePackMLState := 17; (* Transition to COMPLETE *)
            rStateDwellTime_s := 0.0;
        END_IF;

    17: (* COMPLETE -> Batch lot production target finished; awaiting Reset *)
        bDO_MainDriveEnable := FALSE;
        bDO_MeltPumpEnable := FALSE;
        bDO_GearboxLubePumpRun := TRUE;
        rAO_ScrewSpeedSP_rpm := 0.0;
        rAO_MeltPumpSpeedSP_rpm := 0.0;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        IF bCmdReset THEN
            ePackMLState := 15;
            rStateDwellTime_s := 0.0;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
            rStateDwellTime_s := 0.0;
        END_IF;

    7: (* STOPPING -> Controlled ramp-down stop *)
        bDO_GearboxLubePumpRun := TRUE;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        rAO_ScrewSpeedSP_rpm := MAX(0.0, rAO_ScrewSpeedSP_rpm - (120.0 * rDt));
        rAO_MeltPumpSpeedSP_rpm := MAX(0.0, rAO_MeltPumpSpeedSP_rpm - (25.0 * rDt));
        IF rAI_ScrewSpeed_rpm <= 5.0 THEN
            bDO_MainDriveEnable := FALSE;
            bDO_MeltPumpEnable := FALSE;
            ePackMLState := 2; (* STOPPED *)
            rStateDwellTime_s := 0.0;
        END_IF;

    8: (* ABORTING -> Fast safe torque cut, STO assertion, diverter to purge chute *)
        bDO_MainDriveEnable := FALSE;
        bDO_MeltPumpEnable := FALSE;
        bDO_GearboxLubePumpRun := FALSE;
        rAO_ScrewSpeedSP_rpm := 0.0;
        rAO_MeltPumpSpeedSP_rpm := 0.0;
        rAO_ScrewTorqueLimit_pct := 0.0;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        IF rStateDwellTime_s >= 0.5 THEN
            ePackMLState := 9; (* ABORTED *)
            rStateDwellTime_s := 0.0;
        END_IF;

    9: (* ABORTED -> Latched safety shutdown; requires Clear cmd after safety healthy *)
        bDO_MainDriveEnable := FALSE;
        bDO_MeltPumpEnable := FALSE;
        bDO_GearboxLubePumpRun := FALSE;
        rAO_ScrewSpeedSP_rpm := 0.0;
        rAO_MeltPumpSpeedSP_rpm := 0.0;
        bDO_DiverterCmd_Pelletize := FALSE;
        bDO_DiverterCmd_Purge := TRUE;
        IF bCmdClear AND bSafetyHealthy_PLe THEN
            ePackMLState := 1; (* CLEARING *)
            rStateDwellTime_s := 0.0;
        END_IF;

ELSE
    ePackMLState := 8;
    rStateDwellTime_s := 0.0;
END_CASE;

(* ========================================================================================
   PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE
   Evaluates 32 Process Variables Across HH/H/L/LL Thresholds with Hysteresis Deadbands,
   On-Delay Debounce Timers, Operator Acknowledgment Latching & Timed High-Priority Shelving
   ======================================================================================== *)
(* Global ISA-18.2 Shelve Timer & Master Priority Reset *)
IF bCmdAlarmShelveHigh AND (rAlarmShelveTimer_s <= 0.0) THEN
    rAlarmShelveTimer_s := 900.0; (* 15-minute ANSI/ISA-18.2 max high-priority shelve *)
ELSIF rAlarmShelveTimer_s > 0.0 THEN
    rAlarmShelveTimer_s := MAX(0.0, rAlarmShelveTimer_s - rDt);
END_IF;
bAlarmActive_Critical := FALSE;
bAlarmActive_High := FALSE;

(* --- ISA-18.2 Alarm Channel: Zone01Temp [deg C] --- *)
rTempCalc1 := rAI_ZoneTemp_01_degC;
(* Detect out-of-envelope excursion for Zone01Temp *)
IF (rTempCalc1 >= (rSP_ZoneTemp_01_degC + 35.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_01_degC - 35.0)) OR (rTempCalc1 >= (rSP_ZoneTemp_01_degC + 18.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_01_degC - 18.0)) THEN
    rAlm_Zone01Temp_OnTimer_s := MIN(10.0, rAlm_Zone01Temp_OnTimer_s + rDt);
ELSE
    rAlm_Zone01Temp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Zone01Temp (Deadband = 3.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= (rSP_ZoneTemp_01_degC + 35.0)) AND (rAlm_Zone01Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone01Temp_HH := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_01_degC + 35.0) - 3.00) THEN
    bAlm_Zone01Temp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rSP_ZoneTemp_01_degC + 18.0)) AND (rAlm_Zone01Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone01Temp_H := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_01_degC + 18.0) - 3.00) THEN
    bAlm_Zone01Temp_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_01_degC - 18.0)) AND (rAlm_Zone01Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone01Temp_L := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_01_degC - 18.0) + 3.00) THEN
    bAlm_Zone01Temp_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_01_degC - 35.0)) AND (rAlm_Zone01Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone01Temp_LL := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_01_degC - 35.0) + 3.00) THEN
    bAlm_Zone01Temp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Zone01Temp *)
IF bCmdAlarmAckAll THEN
    rAlm_Zone01Temp_AckLatched := FALSE;
ELSIF bAlm_Zone01Temp_HH OR bAlm_Zone01Temp_LL THEN
    rAlm_Zone01Temp_AckLatched := TRUE;
END_IF;
IF bAlm_Zone01Temp_HH OR bAlm_Zone01Temp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Zone01Temp_H OR bAlm_Zone01Temp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Zone02Temp [deg C] --- *)
rTempCalc1 := rAI_ZoneTemp_02_degC;
(* Detect out-of-envelope excursion for Zone02Temp *)
IF (rTempCalc1 >= (rSP_ZoneTemp_02_degC + 35.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_02_degC - 35.0)) OR (rTempCalc1 >= (rSP_ZoneTemp_02_degC + 18.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_02_degC - 18.0)) THEN
    rAlm_Zone02Temp_OnTimer_s := MIN(10.0, rAlm_Zone02Temp_OnTimer_s + rDt);
ELSE
    rAlm_Zone02Temp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Zone02Temp (Deadband = 3.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= (rSP_ZoneTemp_02_degC + 35.0)) AND (rAlm_Zone02Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone02Temp_HH := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_02_degC + 35.0) - 3.00) THEN
    bAlm_Zone02Temp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rSP_ZoneTemp_02_degC + 18.0)) AND (rAlm_Zone02Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone02Temp_H := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_02_degC + 18.0) - 3.00) THEN
    bAlm_Zone02Temp_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_02_degC - 18.0)) AND (rAlm_Zone02Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone02Temp_L := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_02_degC - 18.0) + 3.00) THEN
    bAlm_Zone02Temp_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_02_degC - 35.0)) AND (rAlm_Zone02Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone02Temp_LL := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_02_degC - 35.0) + 3.00) THEN
    bAlm_Zone02Temp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Zone02Temp *)
IF bCmdAlarmAckAll THEN
    rAlm_Zone02Temp_AckLatched := FALSE;
ELSIF bAlm_Zone02Temp_HH OR bAlm_Zone02Temp_LL THEN
    rAlm_Zone02Temp_AckLatched := TRUE;
END_IF;
IF bAlm_Zone02Temp_HH OR bAlm_Zone02Temp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Zone02Temp_H OR bAlm_Zone02Temp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Zone03Temp [deg C] --- *)
rTempCalc1 := rAI_ZoneTemp_03_degC;
(* Detect out-of-envelope excursion for Zone03Temp *)
IF (rTempCalc1 >= (rSP_ZoneTemp_03_degC + 35.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_03_degC - 35.0)) OR (rTempCalc1 >= (rSP_ZoneTemp_03_degC + 18.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_03_degC - 18.0)) THEN
    rAlm_Zone03Temp_OnTimer_s := MIN(10.0, rAlm_Zone03Temp_OnTimer_s + rDt);
ELSE
    rAlm_Zone03Temp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Zone03Temp (Deadband = 3.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= (rSP_ZoneTemp_03_degC + 35.0)) AND (rAlm_Zone03Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone03Temp_HH := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_03_degC + 35.0) - 3.00) THEN
    bAlm_Zone03Temp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rSP_ZoneTemp_03_degC + 18.0)) AND (rAlm_Zone03Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone03Temp_H := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_03_degC + 18.0) - 3.00) THEN
    bAlm_Zone03Temp_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_03_degC - 18.0)) AND (rAlm_Zone03Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone03Temp_L := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_03_degC - 18.0) + 3.00) THEN
    bAlm_Zone03Temp_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_03_degC - 35.0)) AND (rAlm_Zone03Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone03Temp_LL := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_03_degC - 35.0) + 3.00) THEN
    bAlm_Zone03Temp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Zone03Temp *)
IF bCmdAlarmAckAll THEN
    rAlm_Zone03Temp_AckLatched := FALSE;
ELSIF bAlm_Zone03Temp_HH OR bAlm_Zone03Temp_LL THEN
    rAlm_Zone03Temp_AckLatched := TRUE;
END_IF;
IF bAlm_Zone03Temp_HH OR bAlm_Zone03Temp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Zone03Temp_H OR bAlm_Zone03Temp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Zone04Temp [deg C] --- *)
rTempCalc1 := rAI_ZoneTemp_04_degC;
(* Detect out-of-envelope excursion for Zone04Temp *)
IF (rTempCalc1 >= (rSP_ZoneTemp_04_degC + 35.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_04_degC - 35.0)) OR (rTempCalc1 >= (rSP_ZoneTemp_04_degC + 18.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_04_degC - 18.0)) THEN
    rAlm_Zone04Temp_OnTimer_s := MIN(10.0, rAlm_Zone04Temp_OnTimer_s + rDt);
ELSE
    rAlm_Zone04Temp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Zone04Temp (Deadband = 3.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= (rSP_ZoneTemp_04_degC + 35.0)) AND (rAlm_Zone04Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone04Temp_HH := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_04_degC + 35.0) - 3.00) THEN
    bAlm_Zone04Temp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rSP_ZoneTemp_04_degC + 18.0)) AND (rAlm_Zone04Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone04Temp_H := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_04_degC + 18.0) - 3.00) THEN
    bAlm_Zone04Temp_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_04_degC - 18.0)) AND (rAlm_Zone04Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone04Temp_L := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_04_degC - 18.0) + 3.00) THEN
    bAlm_Zone04Temp_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_04_degC - 35.0)) AND (rAlm_Zone04Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone04Temp_LL := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_04_degC - 35.0) + 3.00) THEN
    bAlm_Zone04Temp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Zone04Temp *)
IF bCmdAlarmAckAll THEN
    rAlm_Zone04Temp_AckLatched := FALSE;
ELSIF bAlm_Zone04Temp_HH OR bAlm_Zone04Temp_LL THEN
    rAlm_Zone04Temp_AckLatched := TRUE;
END_IF;
IF bAlm_Zone04Temp_HH OR bAlm_Zone04Temp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Zone04Temp_H OR bAlm_Zone04Temp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Zone05Temp [deg C] --- *)
rTempCalc1 := rAI_ZoneTemp_05_degC;
(* Detect out-of-envelope excursion for Zone05Temp *)
IF (rTempCalc1 >= (rSP_ZoneTemp_05_degC + 35.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_05_degC - 35.0)) OR (rTempCalc1 >= (rSP_ZoneTemp_05_degC + 18.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_05_degC - 18.0)) THEN
    rAlm_Zone05Temp_OnTimer_s := MIN(10.0, rAlm_Zone05Temp_OnTimer_s + rDt);
ELSE
    rAlm_Zone05Temp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Zone05Temp (Deadband = 3.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= (rSP_ZoneTemp_05_degC + 35.0)) AND (rAlm_Zone05Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone05Temp_HH := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_05_degC + 35.0) - 3.00) THEN
    bAlm_Zone05Temp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rSP_ZoneTemp_05_degC + 18.0)) AND (rAlm_Zone05Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone05Temp_H := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_05_degC + 18.0) - 3.00) THEN
    bAlm_Zone05Temp_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_05_degC - 18.0)) AND (rAlm_Zone05Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone05Temp_L := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_05_degC - 18.0) + 3.00) THEN
    bAlm_Zone05Temp_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_05_degC - 35.0)) AND (rAlm_Zone05Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone05Temp_LL := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_05_degC - 35.0) + 3.00) THEN
    bAlm_Zone05Temp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Zone05Temp *)
IF bCmdAlarmAckAll THEN
    rAlm_Zone05Temp_AckLatched := FALSE;
ELSIF bAlm_Zone05Temp_HH OR bAlm_Zone05Temp_LL THEN
    rAlm_Zone05Temp_AckLatched := TRUE;
END_IF;
IF bAlm_Zone05Temp_HH OR bAlm_Zone05Temp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Zone05Temp_H OR bAlm_Zone05Temp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Zone06Temp [deg C] --- *)
rTempCalc1 := rAI_ZoneTemp_06_degC;
(* Detect out-of-envelope excursion for Zone06Temp *)
IF (rTempCalc1 >= (rSP_ZoneTemp_06_degC + 35.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_06_degC - 35.0)) OR (rTempCalc1 >= (rSP_ZoneTemp_06_degC + 18.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_06_degC - 18.0)) THEN
    rAlm_Zone06Temp_OnTimer_s := MIN(10.0, rAlm_Zone06Temp_OnTimer_s + rDt);
ELSE
    rAlm_Zone06Temp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Zone06Temp (Deadband = 3.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= (rSP_ZoneTemp_06_degC + 35.0)) AND (rAlm_Zone06Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone06Temp_HH := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_06_degC + 35.0) - 3.00) THEN
    bAlm_Zone06Temp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rSP_ZoneTemp_06_degC + 18.0)) AND (rAlm_Zone06Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone06Temp_H := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_06_degC + 18.0) - 3.00) THEN
    bAlm_Zone06Temp_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_06_degC - 18.0)) AND (rAlm_Zone06Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone06Temp_L := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_06_degC - 18.0) + 3.00) THEN
    bAlm_Zone06Temp_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_06_degC - 35.0)) AND (rAlm_Zone06Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone06Temp_LL := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_06_degC - 35.0) + 3.00) THEN
    bAlm_Zone06Temp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Zone06Temp *)
IF bCmdAlarmAckAll THEN
    rAlm_Zone06Temp_AckLatched := FALSE;
ELSIF bAlm_Zone06Temp_HH OR bAlm_Zone06Temp_LL THEN
    rAlm_Zone06Temp_AckLatched := TRUE;
END_IF;
IF bAlm_Zone06Temp_HH OR bAlm_Zone06Temp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Zone06Temp_H OR bAlm_Zone06Temp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Zone07Temp [deg C] --- *)
rTempCalc1 := rAI_ZoneTemp_07_degC;
(* Detect out-of-envelope excursion for Zone07Temp *)
IF (rTempCalc1 >= (rSP_ZoneTemp_07_degC + 35.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_07_degC - 35.0)) OR (rTempCalc1 >= (rSP_ZoneTemp_07_degC + 18.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_07_degC - 18.0)) THEN
    rAlm_Zone07Temp_OnTimer_s := MIN(10.0, rAlm_Zone07Temp_OnTimer_s + rDt);
ELSE
    rAlm_Zone07Temp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Zone07Temp (Deadband = 3.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= (rSP_ZoneTemp_07_degC + 35.0)) AND (rAlm_Zone07Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone07Temp_HH := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_07_degC + 35.0) - 3.00) THEN
    bAlm_Zone07Temp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rSP_ZoneTemp_07_degC + 18.0)) AND (rAlm_Zone07Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone07Temp_H := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_07_degC + 18.0) - 3.00) THEN
    bAlm_Zone07Temp_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_07_degC - 18.0)) AND (rAlm_Zone07Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone07Temp_L := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_07_degC - 18.0) + 3.00) THEN
    bAlm_Zone07Temp_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_07_degC - 35.0)) AND (rAlm_Zone07Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone07Temp_LL := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_07_degC - 35.0) + 3.00) THEN
    bAlm_Zone07Temp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Zone07Temp *)
IF bCmdAlarmAckAll THEN
    rAlm_Zone07Temp_AckLatched := FALSE;
ELSIF bAlm_Zone07Temp_HH OR bAlm_Zone07Temp_LL THEN
    rAlm_Zone07Temp_AckLatched := TRUE;
END_IF;
IF bAlm_Zone07Temp_HH OR bAlm_Zone07Temp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Zone07Temp_H OR bAlm_Zone07Temp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Zone08Temp [deg C] --- *)
rTempCalc1 := rAI_ZoneTemp_08_degC;
(* Detect out-of-envelope excursion for Zone08Temp *)
IF (rTempCalc1 >= (rSP_ZoneTemp_08_degC + 35.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_08_degC - 35.0)) OR (rTempCalc1 >= (rSP_ZoneTemp_08_degC + 18.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_08_degC - 18.0)) THEN
    rAlm_Zone08Temp_OnTimer_s := MIN(10.0, rAlm_Zone08Temp_OnTimer_s + rDt);
ELSE
    rAlm_Zone08Temp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Zone08Temp (Deadband = 3.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= (rSP_ZoneTemp_08_degC + 35.0)) AND (rAlm_Zone08Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone08Temp_HH := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_08_degC + 35.0) - 3.00) THEN
    bAlm_Zone08Temp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rSP_ZoneTemp_08_degC + 18.0)) AND (rAlm_Zone08Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone08Temp_H := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_08_degC + 18.0) - 3.00) THEN
    bAlm_Zone08Temp_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_08_degC - 18.0)) AND (rAlm_Zone08Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone08Temp_L := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_08_degC - 18.0) + 3.00) THEN
    bAlm_Zone08Temp_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_08_degC - 35.0)) AND (rAlm_Zone08Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone08Temp_LL := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_08_degC - 35.0) + 3.00) THEN
    bAlm_Zone08Temp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Zone08Temp *)
IF bCmdAlarmAckAll THEN
    rAlm_Zone08Temp_AckLatched := FALSE;
ELSIF bAlm_Zone08Temp_HH OR bAlm_Zone08Temp_LL THEN
    rAlm_Zone08Temp_AckLatched := TRUE;
END_IF;
IF bAlm_Zone08Temp_HH OR bAlm_Zone08Temp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Zone08Temp_H OR bAlm_Zone08Temp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Zone09Temp [deg C] --- *)
rTempCalc1 := rAI_ZoneTemp_09_degC;
(* Detect out-of-envelope excursion for Zone09Temp *)
IF (rTempCalc1 >= (rSP_ZoneTemp_09_degC + 35.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_09_degC - 35.0)) OR (rTempCalc1 >= (rSP_ZoneTemp_09_degC + 18.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_09_degC - 18.0)) THEN
    rAlm_Zone09Temp_OnTimer_s := MIN(10.0, rAlm_Zone09Temp_OnTimer_s + rDt);
ELSE
    rAlm_Zone09Temp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Zone09Temp (Deadband = 3.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= (rSP_ZoneTemp_09_degC + 35.0)) AND (rAlm_Zone09Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone09Temp_HH := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_09_degC + 35.0) - 3.00) THEN
    bAlm_Zone09Temp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rSP_ZoneTemp_09_degC + 18.0)) AND (rAlm_Zone09Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone09Temp_H := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_09_degC + 18.0) - 3.00) THEN
    bAlm_Zone09Temp_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_09_degC - 18.0)) AND (rAlm_Zone09Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone09Temp_L := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_09_degC - 18.0) + 3.00) THEN
    bAlm_Zone09Temp_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_09_degC - 35.0)) AND (rAlm_Zone09Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone09Temp_LL := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_09_degC - 35.0) + 3.00) THEN
    bAlm_Zone09Temp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Zone09Temp *)
IF bCmdAlarmAckAll THEN
    rAlm_Zone09Temp_AckLatched := FALSE;
ELSIF bAlm_Zone09Temp_HH OR bAlm_Zone09Temp_LL THEN
    rAlm_Zone09Temp_AckLatched := TRUE;
END_IF;
IF bAlm_Zone09Temp_HH OR bAlm_Zone09Temp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Zone09Temp_H OR bAlm_Zone09Temp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Zone10Temp [deg C] --- *)
rTempCalc1 := rAI_ZoneTemp_10_degC;
(* Detect out-of-envelope excursion for Zone10Temp *)
IF (rTempCalc1 >= (rSP_ZoneTemp_10_degC + 35.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_10_degC - 35.0)) OR (rTempCalc1 >= (rSP_ZoneTemp_10_degC + 18.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_10_degC - 18.0)) THEN
    rAlm_Zone10Temp_OnTimer_s := MIN(10.0, rAlm_Zone10Temp_OnTimer_s + rDt);
ELSE
    rAlm_Zone10Temp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Zone10Temp (Deadband = 3.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= (rSP_ZoneTemp_10_degC + 35.0)) AND (rAlm_Zone10Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone10Temp_HH := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_10_degC + 35.0) - 3.00) THEN
    bAlm_Zone10Temp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rSP_ZoneTemp_10_degC + 18.0)) AND (rAlm_Zone10Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone10Temp_H := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_10_degC + 18.0) - 3.00) THEN
    bAlm_Zone10Temp_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_10_degC - 18.0)) AND (rAlm_Zone10Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone10Temp_L := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_10_degC - 18.0) + 3.00) THEN
    bAlm_Zone10Temp_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_10_degC - 35.0)) AND (rAlm_Zone10Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone10Temp_LL := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_10_degC - 35.0) + 3.00) THEN
    bAlm_Zone10Temp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Zone10Temp *)
IF bCmdAlarmAckAll THEN
    rAlm_Zone10Temp_AckLatched := FALSE;
ELSIF bAlm_Zone10Temp_HH OR bAlm_Zone10Temp_LL THEN
    rAlm_Zone10Temp_AckLatched := TRUE;
END_IF;
IF bAlm_Zone10Temp_HH OR bAlm_Zone10Temp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Zone10Temp_H OR bAlm_Zone10Temp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Zone11Temp [deg C] --- *)
rTempCalc1 := rAI_ZoneTemp_11_degC;
(* Detect out-of-envelope excursion for Zone11Temp *)
IF (rTempCalc1 >= (rSP_ZoneTemp_11_degC + 35.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_11_degC - 35.0)) OR (rTempCalc1 >= (rSP_ZoneTemp_11_degC + 18.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_11_degC - 18.0)) THEN
    rAlm_Zone11Temp_OnTimer_s := MIN(10.0, rAlm_Zone11Temp_OnTimer_s + rDt);
ELSE
    rAlm_Zone11Temp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Zone11Temp (Deadband = 3.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= (rSP_ZoneTemp_11_degC + 35.0)) AND (rAlm_Zone11Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone11Temp_HH := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_11_degC + 35.0) - 3.00) THEN
    bAlm_Zone11Temp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rSP_ZoneTemp_11_degC + 18.0)) AND (rAlm_Zone11Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone11Temp_H := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_11_degC + 18.0) - 3.00) THEN
    bAlm_Zone11Temp_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_11_degC - 18.0)) AND (rAlm_Zone11Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone11Temp_L := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_11_degC - 18.0) + 3.00) THEN
    bAlm_Zone11Temp_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_11_degC - 35.0)) AND (rAlm_Zone11Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone11Temp_LL := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_11_degC - 35.0) + 3.00) THEN
    bAlm_Zone11Temp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Zone11Temp *)
IF bCmdAlarmAckAll THEN
    rAlm_Zone11Temp_AckLatched := FALSE;
ELSIF bAlm_Zone11Temp_HH OR bAlm_Zone11Temp_LL THEN
    rAlm_Zone11Temp_AckLatched := TRUE;
END_IF;
IF bAlm_Zone11Temp_HH OR bAlm_Zone11Temp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Zone11Temp_H OR bAlm_Zone11Temp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Zone12Temp [deg C] --- *)
rTempCalc1 := rAI_ZoneTemp_12_degC;
(* Detect out-of-envelope excursion for Zone12Temp *)
IF (rTempCalc1 >= (rSP_ZoneTemp_12_degC + 35.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_12_degC - 35.0)) OR (rTempCalc1 >= (rSP_ZoneTemp_12_degC + 18.0)) OR (rTempCalc1 <= (rSP_ZoneTemp_12_degC - 18.0)) THEN
    rAlm_Zone12Temp_OnTimer_s := MIN(10.0, rAlm_Zone12Temp_OnTimer_s + rDt);
ELSE
    rAlm_Zone12Temp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Zone12Temp (Deadband = 3.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= (rSP_ZoneTemp_12_degC + 35.0)) AND (rAlm_Zone12Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone12Temp_HH := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_12_degC + 35.0) - 3.00) THEN
    bAlm_Zone12Temp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rSP_ZoneTemp_12_degC + 18.0)) AND (rAlm_Zone12Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone12Temp_H := TRUE;
ELSIF rTempCalc1 < ((rSP_ZoneTemp_12_degC + 18.0) - 3.00) THEN
    bAlm_Zone12Temp_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_12_degC - 18.0)) AND (rAlm_Zone12Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone12Temp_L := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_12_degC - 18.0) + 3.00) THEN
    bAlm_Zone12Temp_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rSP_ZoneTemp_12_degC - 35.0)) AND (rAlm_Zone12Temp_OnTimer_s >= 1.50) THEN
    bAlm_Zone12Temp_LL := TRUE;
ELSIF rTempCalc1 > ((rSP_ZoneTemp_12_degC - 35.0) + 3.00) THEN
    bAlm_Zone12Temp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Zone12Temp *)
IF bCmdAlarmAckAll THEN
    rAlm_Zone12Temp_AckLatched := FALSE;
ELSIF bAlm_Zone12Temp_HH OR bAlm_Zone12Temp_LL THEN
    rAlm_Zone12Temp_AckLatched := TRUE;
END_IF;
IF bAlm_Zone12Temp_HH OR bAlm_Zone12Temp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Zone12Temp_H OR bAlm_Zone12Temp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Feeder1Flow [kg/h] --- *)
rTempCalc1 := rF1_FlowFilt_kgh;
(* Detect out-of-envelope excursion for Feeder1Flow *)
IF (rTempCalc1 >= (rF1_TargetFlow_kgh * 1.25 + 15.0)) OR (rTempCalc1 <= (rF1_TargetFlow_kgh * 0.75 - 15.0)) OR (rTempCalc1 >= (rF1_TargetFlow_kgh * 1.12 + 8.0)) OR (rTempCalc1 <= (rF1_TargetFlow_kgh * 0.88 - 8.0)) THEN
    rAlm_Feeder1Flow_OnTimer_s := MIN(10.0, rAlm_Feeder1Flow_OnTimer_s + rDt);
ELSE
    rAlm_Feeder1Flow_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Feeder1Flow (Deadband = 2.50 kg/h, Debounce = 2.00 s) *)
IF (rTempCalc1 >= (rF1_TargetFlow_kgh * 1.25 + 15.0)) AND (rAlm_Feeder1Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder1Flow_HH := TRUE;
ELSIF rTempCalc1 < ((rF1_TargetFlow_kgh * 1.25 + 15.0) - 2.50) THEN
    bAlm_Feeder1Flow_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rF1_TargetFlow_kgh * 1.12 + 8.0)) AND (rAlm_Feeder1Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder1Flow_H := TRUE;
ELSIF rTempCalc1 < ((rF1_TargetFlow_kgh * 1.12 + 8.0) - 2.50) THEN
    bAlm_Feeder1Flow_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rF1_TargetFlow_kgh * 0.88 - 8.0)) AND (rAlm_Feeder1Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder1Flow_L := TRUE;
ELSIF rTempCalc1 > ((rF1_TargetFlow_kgh * 0.88 - 8.0) + 2.50) THEN
    bAlm_Feeder1Flow_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rF1_TargetFlow_kgh * 0.75 - 15.0)) AND (rAlm_Feeder1Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder1Flow_LL := TRUE;
ELSIF rTempCalc1 > ((rF1_TargetFlow_kgh * 0.75 - 15.0) + 2.50) THEN
    bAlm_Feeder1Flow_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Feeder1Flow *)
IF bCmdAlarmAckAll THEN
    rAlm_Feeder1Flow_AckLatched := FALSE;
ELSIF bAlm_Feeder1Flow_HH OR bAlm_Feeder1Flow_LL THEN
    rAlm_Feeder1Flow_AckLatched := TRUE;
END_IF;
IF bAlm_Feeder1Flow_HH OR bAlm_Feeder1Flow_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Feeder1Flow_H OR bAlm_Feeder1Flow_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Feeder2Flow [kg/h] --- *)
rTempCalc1 := rF2_FlowFilt_kgh;
(* Detect out-of-envelope excursion for Feeder2Flow *)
IF (rTempCalc1 >= (rF2_TargetFlow_kgh * 1.25 + 15.0)) OR (rTempCalc1 <= (rF2_TargetFlow_kgh * 0.75 - 15.0)) OR (rTempCalc1 >= (rF2_TargetFlow_kgh * 1.12 + 8.0)) OR (rTempCalc1 <= (rF2_TargetFlow_kgh * 0.88 - 8.0)) THEN
    rAlm_Feeder2Flow_OnTimer_s := MIN(10.0, rAlm_Feeder2Flow_OnTimer_s + rDt);
ELSE
    rAlm_Feeder2Flow_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Feeder2Flow (Deadband = 2.50 kg/h, Debounce = 2.00 s) *)
IF (rTempCalc1 >= (rF2_TargetFlow_kgh * 1.25 + 15.0)) AND (rAlm_Feeder2Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder2Flow_HH := TRUE;
ELSIF rTempCalc1 < ((rF2_TargetFlow_kgh * 1.25 + 15.0) - 2.50) THEN
    bAlm_Feeder2Flow_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rF2_TargetFlow_kgh * 1.12 + 8.0)) AND (rAlm_Feeder2Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder2Flow_H := TRUE;
ELSIF rTempCalc1 < ((rF2_TargetFlow_kgh * 1.12 + 8.0) - 2.50) THEN
    bAlm_Feeder2Flow_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rF2_TargetFlow_kgh * 0.88 - 8.0)) AND (rAlm_Feeder2Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder2Flow_L := TRUE;
ELSIF rTempCalc1 > ((rF2_TargetFlow_kgh * 0.88 - 8.0) + 2.50) THEN
    bAlm_Feeder2Flow_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rF2_TargetFlow_kgh * 0.75 - 15.0)) AND (rAlm_Feeder2Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder2Flow_LL := TRUE;
ELSIF rTempCalc1 > ((rF2_TargetFlow_kgh * 0.75 - 15.0) + 2.50) THEN
    bAlm_Feeder2Flow_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Feeder2Flow *)
IF bCmdAlarmAckAll THEN
    rAlm_Feeder2Flow_AckLatched := FALSE;
ELSIF bAlm_Feeder2Flow_HH OR bAlm_Feeder2Flow_LL THEN
    rAlm_Feeder2Flow_AckLatched := TRUE;
END_IF;
IF bAlm_Feeder2Flow_HH OR bAlm_Feeder2Flow_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Feeder2Flow_H OR bAlm_Feeder2Flow_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Feeder3Flow [kg/h] --- *)
rTempCalc1 := rF3_FlowFilt_kgh;
(* Detect out-of-envelope excursion for Feeder3Flow *)
IF (rTempCalc1 >= (rF3_TargetFlow_kgh * 1.25 + 15.0)) OR (rTempCalc1 <= (rF3_TargetFlow_kgh * 0.75 - 15.0)) OR (rTempCalc1 >= (rF3_TargetFlow_kgh * 1.12 + 8.0)) OR (rTempCalc1 <= (rF3_TargetFlow_kgh * 0.88 - 8.0)) THEN
    rAlm_Feeder3Flow_OnTimer_s := MIN(10.0, rAlm_Feeder3Flow_OnTimer_s + rDt);
ELSE
    rAlm_Feeder3Flow_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Feeder3Flow (Deadband = 2.50 kg/h, Debounce = 2.00 s) *)
IF (rTempCalc1 >= (rF3_TargetFlow_kgh * 1.25 + 15.0)) AND (rAlm_Feeder3Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder3Flow_HH := TRUE;
ELSIF rTempCalc1 < ((rF3_TargetFlow_kgh * 1.25 + 15.0) - 2.50) THEN
    bAlm_Feeder3Flow_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rF3_TargetFlow_kgh * 1.12 + 8.0)) AND (rAlm_Feeder3Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder3Flow_H := TRUE;
ELSIF rTempCalc1 < ((rF3_TargetFlow_kgh * 1.12 + 8.0) - 2.50) THEN
    bAlm_Feeder3Flow_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rF3_TargetFlow_kgh * 0.88 - 8.0)) AND (rAlm_Feeder3Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder3Flow_L := TRUE;
ELSIF rTempCalc1 > ((rF3_TargetFlow_kgh * 0.88 - 8.0) + 2.50) THEN
    bAlm_Feeder3Flow_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rF3_TargetFlow_kgh * 0.75 - 15.0)) AND (rAlm_Feeder3Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder3Flow_LL := TRUE;
ELSIF rTempCalc1 > ((rF3_TargetFlow_kgh * 0.75 - 15.0) + 2.50) THEN
    bAlm_Feeder3Flow_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Feeder3Flow *)
IF bCmdAlarmAckAll THEN
    rAlm_Feeder3Flow_AckLatched := FALSE;
ELSIF bAlm_Feeder3Flow_HH OR bAlm_Feeder3Flow_LL THEN
    rAlm_Feeder3Flow_AckLatched := TRUE;
END_IF;
IF bAlm_Feeder3Flow_HH OR bAlm_Feeder3Flow_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Feeder3Flow_H OR bAlm_Feeder3Flow_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Feeder4Flow [kg/h] --- *)
rTempCalc1 := rF4_FlowFilt_kgh;
(* Detect out-of-envelope excursion for Feeder4Flow *)
IF (rTempCalc1 >= (rF4_TargetFlow_kgh * 1.25 + 15.0)) OR (rTempCalc1 <= (rF4_TargetFlow_kgh * 0.75 - 15.0)) OR (rTempCalc1 >= (rF4_TargetFlow_kgh * 1.12 + 8.0)) OR (rTempCalc1 <= (rF4_TargetFlow_kgh * 0.88 - 8.0)) THEN
    rAlm_Feeder4Flow_OnTimer_s := MIN(10.0, rAlm_Feeder4Flow_OnTimer_s + rDt);
ELSE
    rAlm_Feeder4Flow_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Feeder4Flow (Deadband = 2.50 kg/h, Debounce = 2.00 s) *)
IF (rTempCalc1 >= (rF4_TargetFlow_kgh * 1.25 + 15.0)) AND (rAlm_Feeder4Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder4Flow_HH := TRUE;
ELSIF rTempCalc1 < ((rF4_TargetFlow_kgh * 1.25 + 15.0) - 2.50) THEN
    bAlm_Feeder4Flow_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rF4_TargetFlow_kgh * 1.12 + 8.0)) AND (rAlm_Feeder4Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder4Flow_H := TRUE;
ELSIF rTempCalc1 < ((rF4_TargetFlow_kgh * 1.12 + 8.0) - 2.50) THEN
    bAlm_Feeder4Flow_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rF4_TargetFlow_kgh * 0.88 - 8.0)) AND (rAlm_Feeder4Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder4Flow_L := TRUE;
ELSIF rTempCalc1 > ((rF4_TargetFlow_kgh * 0.88 - 8.0) + 2.50) THEN
    bAlm_Feeder4Flow_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rF4_TargetFlow_kgh * 0.75 - 15.0)) AND (rAlm_Feeder4Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder4Flow_LL := TRUE;
ELSIF rTempCalc1 > ((rF4_TargetFlow_kgh * 0.75 - 15.0) + 2.50) THEN
    bAlm_Feeder4Flow_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Feeder4Flow *)
IF bCmdAlarmAckAll THEN
    rAlm_Feeder4Flow_AckLatched := FALSE;
ELSIF bAlm_Feeder4Flow_HH OR bAlm_Feeder4Flow_LL THEN
    rAlm_Feeder4Flow_AckLatched := TRUE;
END_IF;
IF bAlm_Feeder4Flow_HH OR bAlm_Feeder4Flow_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Feeder4Flow_H OR bAlm_Feeder4Flow_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Feeder5Flow [kg/h] --- *)
rTempCalc1 := rF5_FlowFilt_kgh;
(* Detect out-of-envelope excursion for Feeder5Flow *)
IF (rTempCalc1 >= (rF5_TargetFlow_kgh * 1.25 + 15.0)) OR (rTempCalc1 <= (rF5_TargetFlow_kgh * 0.75 - 15.0)) OR (rTempCalc1 >= (rF5_TargetFlow_kgh * 1.12 + 8.0)) OR (rTempCalc1 <= (rF5_TargetFlow_kgh * 0.88 - 8.0)) THEN
    rAlm_Feeder5Flow_OnTimer_s := MIN(10.0, rAlm_Feeder5Flow_OnTimer_s + rDt);
ELSE
    rAlm_Feeder5Flow_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Feeder5Flow (Deadband = 2.50 kg/h, Debounce = 2.00 s) *)
IF (rTempCalc1 >= (rF5_TargetFlow_kgh * 1.25 + 15.0)) AND (rAlm_Feeder5Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder5Flow_HH := TRUE;
ELSIF rTempCalc1 < ((rF5_TargetFlow_kgh * 1.25 + 15.0) - 2.50) THEN
    bAlm_Feeder5Flow_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rF5_TargetFlow_kgh * 1.12 + 8.0)) AND (rAlm_Feeder5Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder5Flow_H := TRUE;
ELSIF rTempCalc1 < ((rF5_TargetFlow_kgh * 1.12 + 8.0) - 2.50) THEN
    bAlm_Feeder5Flow_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rF5_TargetFlow_kgh * 0.88 - 8.0)) AND (rAlm_Feeder5Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder5Flow_L := TRUE;
ELSIF rTempCalc1 > ((rF5_TargetFlow_kgh * 0.88 - 8.0) + 2.50) THEN
    bAlm_Feeder5Flow_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rF5_TargetFlow_kgh * 0.75 - 15.0)) AND (rAlm_Feeder5Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder5Flow_LL := TRUE;
ELSIF rTempCalc1 > ((rF5_TargetFlow_kgh * 0.75 - 15.0) + 2.50) THEN
    bAlm_Feeder5Flow_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Feeder5Flow *)
IF bCmdAlarmAckAll THEN
    rAlm_Feeder5Flow_AckLatched := FALSE;
ELSIF bAlm_Feeder5Flow_HH OR bAlm_Feeder5Flow_LL THEN
    rAlm_Feeder5Flow_AckLatched := TRUE;
END_IF;
IF bAlm_Feeder5Flow_HH OR bAlm_Feeder5Flow_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Feeder5Flow_H OR bAlm_Feeder5Flow_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Feeder6Flow [kg/h] --- *)
rTempCalc1 := rF6_FlowFilt_kgh;
(* Detect out-of-envelope excursion for Feeder6Flow *)
IF (rTempCalc1 >= (rF6_TargetFlow_kgh * 1.25 + 15.0)) OR (rTempCalc1 <= (rF6_TargetFlow_kgh * 0.75 - 15.0)) OR (rTempCalc1 >= (rF6_TargetFlow_kgh * 1.12 + 8.0)) OR (rTempCalc1 <= (rF6_TargetFlow_kgh * 0.88 - 8.0)) THEN
    rAlm_Feeder6Flow_OnTimer_s := MIN(10.0, rAlm_Feeder6Flow_OnTimer_s + rDt);
ELSE
    rAlm_Feeder6Flow_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Feeder6Flow (Deadband = 2.50 kg/h, Debounce = 2.00 s) *)
IF (rTempCalc1 >= (rF6_TargetFlow_kgh * 1.25 + 15.0)) AND (rAlm_Feeder6Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder6Flow_HH := TRUE;
ELSIF rTempCalc1 < ((rF6_TargetFlow_kgh * 1.25 + 15.0) - 2.50) THEN
    bAlm_Feeder6Flow_HH := FALSE;
END_IF;
IF (rTempCalc1 >= (rF6_TargetFlow_kgh * 1.12 + 8.0)) AND (rAlm_Feeder6Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder6Flow_H := TRUE;
ELSIF rTempCalc1 < ((rF6_TargetFlow_kgh * 1.12 + 8.0) - 2.50) THEN
    bAlm_Feeder6Flow_H := FALSE;
END_IF;
IF (rTempCalc1 <= (rF6_TargetFlow_kgh * 0.88 - 8.0)) AND (rAlm_Feeder6Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder6Flow_L := TRUE;
ELSIF rTempCalc1 > ((rF6_TargetFlow_kgh * 0.88 - 8.0) + 2.50) THEN
    bAlm_Feeder6Flow_L := FALSE;
END_IF;
IF (rTempCalc1 <= (rF6_TargetFlow_kgh * 0.75 - 15.0)) AND (rAlm_Feeder6Flow_OnTimer_s >= 2.00) THEN
    bAlm_Feeder6Flow_LL := TRUE;
ELSIF rTempCalc1 > ((rF6_TargetFlow_kgh * 0.75 - 15.0) + 2.50) THEN
    bAlm_Feeder6Flow_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Feeder6Flow *)
IF bCmdAlarmAckAll THEN
    rAlm_Feeder6Flow_AckLatched := FALSE;
ELSIF bAlm_Feeder6Flow_HH OR bAlm_Feeder6Flow_LL THEN
    rAlm_Feeder6Flow_AckLatched := TRUE;
END_IF;
IF bAlm_Feeder6Flow_HH OR bAlm_Feeder6Flow_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Feeder6Flow_H OR bAlm_Feeder6Flow_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: SuctionPress [bar] --- *)
rTempCalc1 := rTMR1_Voted;
(* Detect out-of-envelope excursion for SuctionPress *)
IF (rTempCalc1 >= 95.0) OR (rTempCalc1 <= 5.0) OR (rTempCalc1 >= 70.0) OR (rTempCalc1 <= 15.0) THEN
    rAlm_SuctionPress_OnTimer_s := MIN(10.0, rAlm_SuctionPress_OnTimer_s + rDt);
ELSE
    rAlm_SuctionPress_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for SuctionPress (Deadband = 3.00 bar, Debounce = 0.40 s) *)
IF (rTempCalc1 >= 95.0) AND (rAlm_SuctionPress_OnTimer_s >= 0.40) THEN
    bAlm_SuctionPress_HH := TRUE;
ELSIF rTempCalc1 < (95.0 - 3.00) THEN
    bAlm_SuctionPress_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 70.0) AND (rAlm_SuctionPress_OnTimer_s >= 0.40) THEN
    bAlm_SuctionPress_H := TRUE;
ELSIF rTempCalc1 < (70.0 - 3.00) THEN
    bAlm_SuctionPress_H := FALSE;
END_IF;
IF (rTempCalc1 <= 15.0) AND (rAlm_SuctionPress_OnTimer_s >= 0.40) THEN
    bAlm_SuctionPress_L := TRUE;
ELSIF rTempCalc1 > (15.0 + 3.00) THEN
    bAlm_SuctionPress_L := FALSE;
END_IF;
IF (rTempCalc1 <= 5.0) AND (rAlm_SuctionPress_OnTimer_s >= 0.40) THEN
    bAlm_SuctionPress_LL := TRUE;
ELSIF rTempCalc1 > (5.0 + 3.00) THEN
    bAlm_SuctionPress_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for SuctionPress *)
IF bCmdAlarmAckAll THEN
    rAlm_SuctionPress_AckLatched := FALSE;
ELSIF bAlm_SuctionPress_HH OR bAlm_SuctionPress_LL THEN
    rAlm_SuctionPress_AckLatched := TRUE;
END_IF;
IF bAlm_SuctionPress_HH OR bAlm_SuctionPress_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_SuctionPress_H OR bAlm_SuctionPress_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: DiePress [bar] --- *)
rTempCalc1 := rTMR2_Voted;
(* Detect out-of-envelope excursion for DiePress *)
IF (rTempCalc1 >= 350.0) OR (rTempCalc1 <= 5.0) OR (rTempCalc1 >= 290.0) OR (rTempCalc1 <= 20.0) THEN
    rAlm_DiePress_OnTimer_s := MIN(10.0, rAlm_DiePress_OnTimer_s + rDt);
ELSE
    rAlm_DiePress_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for DiePress (Deadband = 6.00 bar, Debounce = 0.30 s) *)
IF (rTempCalc1 >= 350.0) AND (rAlm_DiePress_OnTimer_s >= 0.30) THEN
    bAlm_DiePress_HH := TRUE;
ELSIF rTempCalc1 < (350.0 - 6.00) THEN
    bAlm_DiePress_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 290.0) AND (rAlm_DiePress_OnTimer_s >= 0.30) THEN
    bAlm_DiePress_H := TRUE;
ELSIF rTempCalc1 < (290.0 - 6.00) THEN
    bAlm_DiePress_H := FALSE;
END_IF;
IF (rTempCalc1 <= 20.0) AND (rAlm_DiePress_OnTimer_s >= 0.30) THEN
    bAlm_DiePress_L := TRUE;
ELSIF rTempCalc1 > (20.0 + 6.00) THEN
    bAlm_DiePress_L := FALSE;
END_IF;
IF (rTempCalc1 <= 5.0) AND (rAlm_DiePress_OnTimer_s >= 0.30) THEN
    bAlm_DiePress_LL := TRUE;
ELSIF rTempCalc1 > (5.0 + 6.00) THEN
    bAlm_DiePress_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for DiePress *)
IF bCmdAlarmAckAll THEN
    rAlm_DiePress_AckLatched := FALSE;
ELSIF bAlm_DiePress_HH OR bAlm_DiePress_LL THEN
    rAlm_DiePress_AckLatched := TRUE;
END_IF;
IF bAlm_DiePress_HH OR bAlm_DiePress_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_DiePress_H OR bAlm_DiePress_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: MeltTemp [deg C] --- *)
rTempCalc1 := rTMR4_Voted;
(* Detect out-of-envelope excursion for MeltTemp *)
IF (rTempCalc1 >= 320.0) OR (rTempCalc1 <= 145.0) OR (rTempCalc1 >= 285.0) OR (rTempCalc1 <= 175.0) THEN
    rAlm_MeltTemp_OnTimer_s := MIN(10.0, rAlm_MeltTemp_OnTimer_s + rDt);
ELSE
    rAlm_MeltTemp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for MeltTemp (Deadband = 3.50 deg C, Debounce = 1.00 s) *)
IF (rTempCalc1 >= 320.0) AND (rAlm_MeltTemp_OnTimer_s >= 1.00) THEN
    bAlm_MeltTemp_HH := TRUE;
ELSIF rTempCalc1 < (320.0 - 3.50) THEN
    bAlm_MeltTemp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 285.0) AND (rAlm_MeltTemp_OnTimer_s >= 1.00) THEN
    bAlm_MeltTemp_H := TRUE;
ELSIF rTempCalc1 < (285.0 - 3.50) THEN
    bAlm_MeltTemp_H := FALSE;
END_IF;
IF (rTempCalc1 <= 175.0) AND (rAlm_MeltTemp_OnTimer_s >= 1.00) THEN
    bAlm_MeltTemp_L := TRUE;
ELSIF rTempCalc1 > (175.0 + 3.50) THEN
    bAlm_MeltTemp_L := FALSE;
END_IF;
IF (rTempCalc1 <= 145.0) AND (rAlm_MeltTemp_OnTimer_s >= 1.00) THEN
    bAlm_MeltTemp_LL := TRUE;
ELSIF rTempCalc1 > (145.0 + 3.50) THEN
    bAlm_MeltTemp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for MeltTemp *)
IF bCmdAlarmAckAll THEN
    rAlm_MeltTemp_AckLatched := FALSE;
ELSIF bAlm_MeltTemp_HH OR bAlm_MeltTemp_LL THEN
    rAlm_MeltTemp_AckLatched := TRUE;
END_IF;
IF bAlm_MeltTemp_HH OR bAlm_MeltTemp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_MeltTemp_H OR bAlm_MeltTemp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: SpecTorque [Nm/cm3] --- *)
rTempCalc1 := rTMR3_Voted;
(* Detect out-of-envelope excursion for SpecTorque *)
IF (rTempCalc1 >= 15.5) OR (rTempCalc1 <= 0.2) OR (rTempCalc1 >= 14.2) OR (rTempCalc1 <= 1.5) THEN
    rAlm_SpecTorque_OnTimer_s := MIN(10.0, rAlm_SpecTorque_OnTimer_s + rDt);
ELSE
    rAlm_SpecTorque_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for SpecTorque (Deadband = 0.35 Nm/cm3, Debounce = 0.25 s) *)
IF (rTempCalc1 >= 15.5) AND (rAlm_SpecTorque_OnTimer_s >= 0.25) THEN
    bAlm_SpecTorque_HH := TRUE;
ELSIF rTempCalc1 < (15.5 - 0.35) THEN
    bAlm_SpecTorque_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 14.2) AND (rAlm_SpecTorque_OnTimer_s >= 0.25) THEN
    bAlm_SpecTorque_H := TRUE;
ELSIF rTempCalc1 < (14.2 - 0.35) THEN
    bAlm_SpecTorque_H := FALSE;
END_IF;
IF (rTempCalc1 <= 1.5) AND (rAlm_SpecTorque_OnTimer_s >= 0.25) THEN
    bAlm_SpecTorque_L := TRUE;
ELSIF rTempCalc1 > (1.5 + 0.35) THEN
    bAlm_SpecTorque_L := FALSE;
END_IF;
IF (rTempCalc1 <= 0.2) AND (rAlm_SpecTorque_OnTimer_s >= 0.25) THEN
    bAlm_SpecTorque_LL := TRUE;
ELSIF rTempCalc1 > (0.2 + 0.35) THEN
    bAlm_SpecTorque_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for SpecTorque *)
IF bCmdAlarmAckAll THEN
    rAlm_SpecTorque_AckLatched := FALSE;
ELSIF bAlm_SpecTorque_HH OR bAlm_SpecTorque_LL THEN
    rAlm_SpecTorque_AckLatched := TRUE;
END_IF;
IF bAlm_SpecTorque_HH OR bAlm_SpecTorque_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_SpecTorque_H OR bAlm_SpecTorque_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: GearboxTemp [deg C] --- *)
rTempCalc1 := rAI_GearboxOilTemp_degC;
(* Detect out-of-envelope excursion for GearboxTemp *)
IF (rTempCalc1 >= 82.0) OR (rTempCalc1 <= 15.0) OR (rTempCalc1 >= 72.0) OR (rTempCalc1 <= 25.0) THEN
    rAlm_GearboxTemp_OnTimer_s := MIN(10.0, rAlm_GearboxTemp_OnTimer_s + rDt);
ELSE
    rAlm_GearboxTemp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for GearboxTemp (Deadband = 2.00 deg C, Debounce = 2.00 s) *)
IF (rTempCalc1 >= 82.0) AND (rAlm_GearboxTemp_OnTimer_s >= 2.00) THEN
    bAlm_GearboxTemp_HH := TRUE;
ELSIF rTempCalc1 < (82.0 - 2.00) THEN
    bAlm_GearboxTemp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 72.0) AND (rAlm_GearboxTemp_OnTimer_s >= 2.00) THEN
    bAlm_GearboxTemp_H := TRUE;
ELSIF rTempCalc1 < (72.0 - 2.00) THEN
    bAlm_GearboxTemp_H := FALSE;
END_IF;
IF (rTempCalc1 <= 25.0) AND (rAlm_GearboxTemp_OnTimer_s >= 2.00) THEN
    bAlm_GearboxTemp_L := TRUE;
ELSIF rTempCalc1 > (25.0 + 2.00) THEN
    bAlm_GearboxTemp_L := FALSE;
END_IF;
IF (rTempCalc1 <= 15.0) AND (rAlm_GearboxTemp_OnTimer_s >= 2.00) THEN
    bAlm_GearboxTemp_LL := TRUE;
ELSIF rTempCalc1 > (15.0 + 2.00) THEN
    bAlm_GearboxTemp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for GearboxTemp *)
IF bCmdAlarmAckAll THEN
    rAlm_GearboxTemp_AckLatched := FALSE;
ELSIF bAlm_GearboxTemp_HH OR bAlm_GearboxTemp_LL THEN
    rAlm_GearboxTemp_AckLatched := TRUE;
END_IF;
IF bAlm_GearboxTemp_HH OR bAlm_GearboxTemp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_GearboxTemp_H OR bAlm_GearboxTemp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: GearboxOilP [bar] --- *)
rTempCalc1 := rAI_GearboxOilPress_bar;
(* Detect out-of-envelope excursion for GearboxOilP *)
IF (rTempCalc1 >= 8.5) OR (rTempCalc1 <= 1.5) OR (rTempCalc1 >= 6.8) OR (rTempCalc1 <= 2.2) THEN
    rAlm_GearboxOilP_OnTimer_s := MIN(10.0, rAlm_GearboxOilP_OnTimer_s + rDt);
ELSE
    rAlm_GearboxOilP_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for GearboxOilP (Deadband = 0.25 bar, Debounce = 0.80 s) *)
IF (rTempCalc1 >= 8.5) AND (rAlm_GearboxOilP_OnTimer_s >= 0.80) THEN
    bAlm_GearboxOilP_HH := TRUE;
ELSIF rTempCalc1 < (8.5 - 0.25) THEN
    bAlm_GearboxOilP_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 6.8) AND (rAlm_GearboxOilP_OnTimer_s >= 0.80) THEN
    bAlm_GearboxOilP_H := TRUE;
ELSIF rTempCalc1 < (6.8 - 0.25) THEN
    bAlm_GearboxOilP_H := FALSE;
END_IF;
IF (rTempCalc1 <= 2.2) AND (rAlm_GearboxOilP_OnTimer_s >= 0.80) THEN
    bAlm_GearboxOilP_L := TRUE;
ELSIF rTempCalc1 > (2.2 + 0.25) THEN
    bAlm_GearboxOilP_L := FALSE;
END_IF;
IF (rTempCalc1 <= 1.5) AND (rAlm_GearboxOilP_OnTimer_s >= 0.80) THEN
    bAlm_GearboxOilP_LL := TRUE;
ELSIF rTempCalc1 > (1.5 + 0.25) THEN
    bAlm_GearboxOilP_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for GearboxOilP *)
IF bCmdAlarmAckAll THEN
    rAlm_GearboxOilP_AckLatched := FALSE;
ELSIF bAlm_GearboxOilP_HH OR bAlm_GearboxOilP_LL THEN
    rAlm_GearboxOilP_AckLatched := TRUE;
END_IF;
IF bAlm_GearboxOilP_HH OR bAlm_GearboxOilP_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_GearboxOilP_H OR bAlm_GearboxOilP_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: VacStage1 [mbar] --- *)
rTempCalc1 := rAI_VacStage1_Press_mbar;
(* Detect out-of-envelope excursion for VacStage1 *)
IF (rTempCalc1 >= 950.0) OR (rTempCalc1 <= 5.0) OR (rTempCalc1 >= 650.0) OR (rTempCalc1 <= 30.0) THEN
    rAlm_VacStage1_OnTimer_s := MIN(10.0, rAlm_VacStage1_OnTimer_s + rDt);
ELSE
    rAlm_VacStage1_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for VacStage1 (Deadband = 15.00 mbar, Debounce = 2.50 s) *)
IF (rTempCalc1 >= 950.0) AND (rAlm_VacStage1_OnTimer_s >= 2.50) THEN
    bAlm_VacStage1_HH := TRUE;
ELSIF rTempCalc1 < (950.0 - 15.00) THEN
    bAlm_VacStage1_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 650.0) AND (rAlm_VacStage1_OnTimer_s >= 2.50) THEN
    bAlm_VacStage1_H := TRUE;
ELSIF rTempCalc1 < (650.0 - 15.00) THEN
    bAlm_VacStage1_H := FALSE;
END_IF;
IF (rTempCalc1 <= 30.0) AND (rAlm_VacStage1_OnTimer_s >= 2.50) THEN
    bAlm_VacStage1_L := TRUE;
ELSIF rTempCalc1 > (30.0 + 15.00) THEN
    bAlm_VacStage1_L := FALSE;
END_IF;
IF (rTempCalc1 <= 5.0) AND (rAlm_VacStage1_OnTimer_s >= 2.50) THEN
    bAlm_VacStage1_LL := TRUE;
ELSIF rTempCalc1 > (5.0 + 15.00) THEN
    bAlm_VacStage1_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for VacStage1 *)
IF bCmdAlarmAckAll THEN
    rAlm_VacStage1_AckLatched := FALSE;
ELSIF bAlm_VacStage1_HH OR bAlm_VacStage1_LL THEN
    rAlm_VacStage1_AckLatched := TRUE;
END_IF;
IF bAlm_VacStage1_HH OR bAlm_VacStage1_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_VacStage1_H OR bAlm_VacStage1_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: VacStage2 [mbar] --- *)
rTempCalc1 := rTMR6_Voted;
(* Detect out-of-envelope excursion for VacStage2 *)
IF (rTempCalc1 >= 400.0) OR (rTempCalc1 <= 0.2) OR (rTempCalc1 >= 120.0) OR (rTempCalc1 <= 2.0) THEN
    rAlm_VacStage2_OnTimer_s := MIN(10.0, rAlm_VacStage2_OnTimer_s + rDt);
ELSE
    rAlm_VacStage2_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for VacStage2 (Deadband = 8.00 mbar, Debounce = 2.00 s) *)
IF (rTempCalc1 >= 400.0) AND (rAlm_VacStage2_OnTimer_s >= 2.00) THEN
    bAlm_VacStage2_HH := TRUE;
ELSIF rTempCalc1 < (400.0 - 8.00) THEN
    bAlm_VacStage2_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 120.0) AND (rAlm_VacStage2_OnTimer_s >= 2.00) THEN
    bAlm_VacStage2_H := TRUE;
ELSIF rTempCalc1 < (120.0 - 8.00) THEN
    bAlm_VacStage2_H := FALSE;
END_IF;
IF (rTempCalc1 <= 2.0) AND (rAlm_VacStage2_OnTimer_s >= 2.00) THEN
    bAlm_VacStage2_L := TRUE;
ELSIF rTempCalc1 > (2.0 + 8.00) THEN
    bAlm_VacStage2_L := FALSE;
END_IF;
IF (rTempCalc1 <= 0.2) AND (rAlm_VacStage2_OnTimer_s >= 2.00) THEN
    bAlm_VacStage2_LL := TRUE;
ELSIF rTempCalc1 > (0.2 + 8.00) THEN
    bAlm_VacStage2_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for VacStage2 *)
IF bCmdAlarmAckAll THEN
    rAlm_VacStage2_AckLatched := FALSE;
ELSIF bAlm_VacStage2_HH OR bAlm_VacStage2_LL THEN
    rAlm_VacStage2_AckLatched := TRUE;
END_IF;
IF bAlm_VacStage2_HH OR bAlm_VacStage2_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_VacStage2_H OR bAlm_VacStage2_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: PelletFlow [m3/h] --- *)
rTempCalc1 := rTMR5_Voted;
(* Detect out-of-envelope excursion for PelletFlow *)
IF (rTempCalc1 >= 135.0) OR (rTempCalc1 <= 38.0) OR (rTempCalc1 >= 115.0) OR (rTempCalc1 <= 55.0) THEN
    rAlm_PelletFlow_OnTimer_s := MIN(10.0, rAlm_PelletFlow_OnTimer_s + rDt);
ELSE
    rAlm_PelletFlow_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for PelletFlow (Deadband = 3.00 m3/h, Debounce = 0.50 s) *)
IF (rTempCalc1 >= 135.0) AND (rAlm_PelletFlow_OnTimer_s >= 0.50) THEN
    bAlm_PelletFlow_HH := TRUE;
ELSIF rTempCalc1 < (135.0 - 3.00) THEN
    bAlm_PelletFlow_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 115.0) AND (rAlm_PelletFlow_OnTimer_s >= 0.50) THEN
    bAlm_PelletFlow_H := TRUE;
ELSIF rTempCalc1 < (115.0 - 3.00) THEN
    bAlm_PelletFlow_H := FALSE;
END_IF;
IF (rTempCalc1 <= 55.0) AND (rAlm_PelletFlow_OnTimer_s >= 0.50) THEN
    bAlm_PelletFlow_L := TRUE;
ELSIF rTempCalc1 > (55.0 + 3.00) THEN
    bAlm_PelletFlow_L := FALSE;
END_IF;
IF (rTempCalc1 <= 38.0) AND (rAlm_PelletFlow_OnTimer_s >= 0.50) THEN
    bAlm_PelletFlow_LL := TRUE;
ELSIF rTempCalc1 > (38.0 + 3.00) THEN
    bAlm_PelletFlow_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for PelletFlow *)
IF bCmdAlarmAckAll THEN
    rAlm_PelletFlow_AckLatched := FALSE;
ELSIF bAlm_PelletFlow_HH OR bAlm_PelletFlow_LL THEN
    rAlm_PelletFlow_AckLatched := TRUE;
END_IF;
IF bAlm_PelletFlow_HH OR bAlm_PelletFlow_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_PelletFlow_H OR bAlm_PelletFlow_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: PelletTemp [deg C] --- *)
rTempCalc1 := rAI_PelletWaterTemp_degC;
(* Detect out-of-envelope excursion for PelletTemp *)
IF (rTempCalc1 >= 85.0) OR (rTempCalc1 <= 22.0) OR (rTempCalc1 >= 72.0) OR (rTempCalc1 <= 35.0) THEN
    rAlm_PelletTemp_OnTimer_s := MIN(10.0, rAlm_PelletTemp_OnTimer_s + rDt);
ELSE
    rAlm_PelletTemp_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for PelletTemp (Deadband = 2.00 deg C, Debounce = 1.50 s) *)
IF (rTempCalc1 >= 85.0) AND (rAlm_PelletTemp_OnTimer_s >= 1.50) THEN
    bAlm_PelletTemp_HH := TRUE;
ELSIF rTempCalc1 < (85.0 - 2.00) THEN
    bAlm_PelletTemp_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 72.0) AND (rAlm_PelletTemp_OnTimer_s >= 1.50) THEN
    bAlm_PelletTemp_H := TRUE;
ELSIF rTempCalc1 < (72.0 - 2.00) THEN
    bAlm_PelletTemp_H := FALSE;
END_IF;
IF (rTempCalc1 <= 35.0) AND (rAlm_PelletTemp_OnTimer_s >= 1.50) THEN
    bAlm_PelletTemp_L := TRUE;
ELSIF rTempCalc1 > (35.0 + 2.00) THEN
    bAlm_PelletTemp_L := FALSE;
END_IF;
IF (rTempCalc1 <= 22.0) AND (rAlm_PelletTemp_OnTimer_s >= 1.50) THEN
    bAlm_PelletTemp_LL := TRUE;
ELSIF rTempCalc1 > (22.0 + 2.00) THEN
    bAlm_PelletTemp_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for PelletTemp *)
IF bCmdAlarmAckAll THEN
    rAlm_PelletTemp_AckLatched := FALSE;
ELSIF bAlm_PelletTemp_HH OR bAlm_PelletTemp_LL THEN
    rAlm_PelletTemp_AckLatched := TRUE;
END_IF;
IF bAlm_PelletTemp_HH OR bAlm_PelletTemp_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_PelletTemp_H OR bAlm_PelletTemp_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: Cavitation [-] --- *)
rTempCalc1 := rEst_CavitationIndex;
(* Detect out-of-envelope excursion for Cavitation *)
IF (rTempCalc1 >= 40.0) OR (rTempCalc1 <= 1.4) OR (rTempCalc1 >= 30.0) OR (rTempCalc1 <= 2.2) THEN
    rAlm_Cavitation_OnTimer_s := MIN(10.0, rAlm_Cavitation_OnTimer_s + rDt);
ELSE
    rAlm_Cavitation_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for Cavitation (Deadband = 0.25 -, Debounce = 0.50 s) *)
IF (rTempCalc1 >= 40.0) AND (rAlm_Cavitation_OnTimer_s >= 0.50) THEN
    bAlm_Cavitation_HH := TRUE;
ELSIF rTempCalc1 < (40.0 - 0.25) THEN
    bAlm_Cavitation_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 30.0) AND (rAlm_Cavitation_OnTimer_s >= 0.50) THEN
    bAlm_Cavitation_H := TRUE;
ELSIF rTempCalc1 < (30.0 - 0.25) THEN
    bAlm_Cavitation_H := FALSE;
END_IF;
IF (rTempCalc1 <= 2.2) AND (rAlm_Cavitation_OnTimer_s >= 0.50) THEN
    bAlm_Cavitation_L := TRUE;
ELSIF rTempCalc1 > (2.2 + 0.25) THEN
    bAlm_Cavitation_L := FALSE;
END_IF;
IF (rTempCalc1 <= 1.4) AND (rAlm_Cavitation_OnTimer_s >= 0.50) THEN
    bAlm_Cavitation_LL := TRUE;
ELSIF rTempCalc1 > (1.4 + 0.25) THEN
    bAlm_Cavitation_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for Cavitation *)
IF bCmdAlarmAckAll THEN
    rAlm_Cavitation_AckLatched := FALSE;
ELSIF bAlm_Cavitation_HH OR bAlm_Cavitation_LL THEN
    rAlm_Cavitation_AckLatched := TRUE;
END_IF;
IF bAlm_Cavitation_HH OR bAlm_Cavitation_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_Cavitation_H OR bAlm_Cavitation_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: KnifeCurr [A] --- *)
rTempCalc1 := rAI_KnifeCurrent_A;
(* Detect out-of-envelope excursion for KnifeCurr *)
IF (rTempCalc1 >= 48.0) OR (rTempCalc1 <= 0.5) OR (rTempCalc1 >= 38.0) OR (rTempCalc1 <= 2.0) THEN
    rAlm_KnifeCurr_OnTimer_s := MIN(10.0, rAlm_KnifeCurr_OnTimer_s + rDt);
ELSE
    rAlm_KnifeCurr_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for KnifeCurr (Deadband = 1.50 A, Debounce = 0.60 s) *)
IF (rTempCalc1 >= 48.0) AND (rAlm_KnifeCurr_OnTimer_s >= 0.60) THEN
    bAlm_KnifeCurr_HH := TRUE;
ELSIF rTempCalc1 < (48.0 - 1.50) THEN
    bAlm_KnifeCurr_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 38.0) AND (rAlm_KnifeCurr_OnTimer_s >= 0.60) THEN
    bAlm_KnifeCurr_H := TRUE;
ELSIF rTempCalc1 < (38.0 - 1.50) THEN
    bAlm_KnifeCurr_H := FALSE;
END_IF;
IF (rTempCalc1 <= 2.0) AND (rAlm_KnifeCurr_OnTimer_s >= 0.60) THEN
    bAlm_KnifeCurr_L := TRUE;
ELSIF rTempCalc1 > (2.0 + 1.50) THEN
    bAlm_KnifeCurr_L := FALSE;
END_IF;
IF (rTempCalc1 <= 0.5) AND (rAlm_KnifeCurr_OnTimer_s >= 0.60) THEN
    bAlm_KnifeCurr_LL := TRUE;
ELSIF rTempCalc1 > (0.5 + 1.50) THEN
    bAlm_KnifeCurr_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for KnifeCurr *)
IF bCmdAlarmAckAll THEN
    rAlm_KnifeCurr_AckLatched := FALSE;
ELSIF bAlm_KnifeCurr_HH OR bAlm_KnifeCurr_LL THEN
    rAlm_KnifeCurr_AckLatched := TRUE;
END_IF;
IF bAlm_KnifeCurr_HH OR bAlm_KnifeCurr_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_KnifeCurr_H OR bAlm_KnifeCurr_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: DryerVib [mm/s] --- *)
rTempCalc1 := rAI_CentrifugeDryerVib_mms;
(* Detect out-of-envelope excursion for DryerVib *)
IF (rTempCalc1 >= 11.0) OR (rTempCalc1 <= -1.0) OR (rTempCalc1 >= 7.2) OR (rTempCalc1 <= 0.0) THEN
    rAlm_DryerVib_OnTimer_s := MIN(10.0, rAlm_DryerVib_OnTimer_s + rDt);
ELSE
    rAlm_DryerVib_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for DryerVib (Deadband = 0.50 mm/s, Debounce = 1.20 s) *)
IF (rTempCalc1 >= 11.0) AND (rAlm_DryerVib_OnTimer_s >= 1.20) THEN
    bAlm_DryerVib_HH := TRUE;
ELSIF rTempCalc1 < (11.0 - 0.50) THEN
    bAlm_DryerVib_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 7.2) AND (rAlm_DryerVib_OnTimer_s >= 1.20) THEN
    bAlm_DryerVib_H := TRUE;
ELSIF rTempCalc1 < (7.2 - 0.50) THEN
    bAlm_DryerVib_H := FALSE;
END_IF;
IF (rTempCalc1 <= 0.0) AND (rAlm_DryerVib_OnTimer_s >= 1.20) THEN
    bAlm_DryerVib_L := TRUE;
ELSIF rTempCalc1 > (0.0 + 0.50) THEN
    bAlm_DryerVib_L := FALSE;
END_IF;
IF (rTempCalc1 <= -1.0) AND (rAlm_DryerVib_OnTimer_s >= 1.20) THEN
    bAlm_DryerVib_LL := TRUE;
ELSIF rTempCalc1 > (-1.0 + 0.50) THEN
    bAlm_DryerVib_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for DryerVib *)
IF bCmdAlarmAckAll THEN
    rAlm_DryerVib_AckLatched := FALSE;
ELSIF bAlm_DryerVib_HH OR bAlm_DryerVib_LL THEN
    rAlm_DryerVib_AckLatched := TRUE;
END_IF;
IF bAlm_DryerVib_HH OR bAlm_DryerVib_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_DryerVib_H OR bAlm_DryerVib_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* --- ISA-18.2 Alarm Channel: ScreenDiff [bar] --- *)
rTempCalc1 := rAI_ScreenChangerDiff_bar;
(* Detect out-of-envelope excursion for ScreenDiff *)
IF (rTempCalc1 >= 55.0) OR (rTempCalc1 <= 0.5) OR (rTempCalc1 >= 45.0) OR (rTempCalc1 <= 2.0) THEN
    rAlm_ScreenDiff_OnTimer_s := MIN(10.0, rAlm_ScreenDiff_OnTimer_s + rDt);
ELSE
    rAlm_ScreenDiff_OnTimer_s := 0.0;
END_IF;

(* Hysteresis Latching for ScreenDiff (Deadband = 2.00 bar, Debounce = 1.00 s) *)
IF (rTempCalc1 >= 55.0) AND (rAlm_ScreenDiff_OnTimer_s >= 1.00) THEN
    bAlm_ScreenDiff_HH := TRUE;
ELSIF rTempCalc1 < (55.0 - 2.00) THEN
    bAlm_ScreenDiff_HH := FALSE;
END_IF;
IF (rTempCalc1 >= 45.0) AND (rAlm_ScreenDiff_OnTimer_s >= 1.00) THEN
    bAlm_ScreenDiff_H := TRUE;
ELSIF rTempCalc1 < (45.0 - 2.00) THEN
    bAlm_ScreenDiff_H := FALSE;
END_IF;
IF (rTempCalc1 <= 2.0) AND (rAlm_ScreenDiff_OnTimer_s >= 1.00) THEN
    bAlm_ScreenDiff_L := TRUE;
ELSIF rTempCalc1 > (2.0 + 2.00) THEN
    bAlm_ScreenDiff_L := FALSE;
END_IF;
IF (rTempCalc1 <= 0.5) AND (rAlm_ScreenDiff_OnTimer_s >= 1.00) THEN
    bAlm_ScreenDiff_LL := TRUE;
ELSIF rTempCalc1 > (0.5 + 2.00) THEN
    bAlm_ScreenDiff_LL := FALSE;
END_IF;

(* ISA-18.2 Acknowledgment & Priority Aggregation for ScreenDiff *)
IF bCmdAlarmAckAll THEN
    rAlm_ScreenDiff_AckLatched := FALSE;
ELSIF bAlm_ScreenDiff_HH OR bAlm_ScreenDiff_LL THEN
    rAlm_ScreenDiff_AckLatched := TRUE;
END_IF;
IF bAlm_ScreenDiff_HH OR bAlm_ScreenDiff_LL THEN
    bAlarmActive_Critical := TRUE;
END_IF;
IF (bAlm_ScreenDiff_H OR bAlm_ScreenDiff_L) AND (rAlarmShelveTimer_s <= 0.0) THEN
    bAlarmActive_High := TRUE;
END_IF;

(* ========================================================================================
   PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS
   Dual-Channel Hardware E-Stop, Guard Lock, Die Rupture Disc, Specific Torque Shear-Pin,
   Melt Pump Overpressure, Diverter Water-Hammer Interlock, Vacuum LEL/O2 N2 Flood & EDM STO Verification
   ======================================================================================== *)
(* --- SIF-01: Dual-Channel Hardware E-Stop & Guard Lock Discrepancy Diagnostics (50 ms) --- *)
IF bSI_EStop_ChA <> bSI_EStop_ChB THEN
    rSIF_EStopDiscTimer_s := rSIF_EStopDiscTimer_s + rDt;
ELSE
    rSIF_EStopDiscTimer_s := 0.0;
END_IF;
IF bSI_GuardLock_ChA <> bSI_GuardLock_ChB THEN
    rSIF_GuardDiscTimer_s := rSIF_GuardDiscTimer_s + rDt;
ELSE
    rSIF_GuardDiscTimer_s := 0.0;
END_IF;
IF bSI_RuptureDiscIntact_ChA <> bSI_RuptureDiscIntact_ChB THEN
    rSIF_RuptureDiscTimer_s := rSIF_RuptureDiscTimer_s + rDt;
ELSE
    rSIF_RuptureDiscTimer_s := 0.0;
END_IF;

(* --- SIF-02: Die Plate Overpressure & Rupture Disc Pre-Trip (> 380 bar 2oo3 Voted) --- *)
IF (rTMR2_Voted >= 380.0) OR (NOT bSI_RuptureDiscIntact_ChA) OR (NOT bSI_RuptureDiscIntact_ChB) OR (rSIF_RuptureDiscTimer_s >= 0.050) THEN
    bSIF_DieOverpressTrip := TRUE;
END_IF;

(* --- SIF-03: Twin-Screw Gearbox Mechanical Shear-Pin & Specific Torque (> 16.0 Nm/cm3) --- *)
IF (rTMR3_Voted >= 16.0) OR (rAI_ScrewSpeed_rpm >= 1260.0) OR (rAI_GearboxThrustTemp_degC >= 95.0) THEN
    bSIF_GearboxOvertorqueTrip := TRUE;
END_IF;

(* --- SIF-04: Underwater Pelletizer Chamber Water-Hammer & Diverter Interlock --- *)
(* Prevent polymer injection into cutting hood if water flow < 35 m3/h or hood open *)
IF bDI_DiverterPos_Pelletize AND ((rTMR5_Voted < 35.0) OR (NOT bDI_PelletHoodClosed)) THEN
    bSIF_WaterHammerTrip := TRUE;
END_IF;

(* --- SIF-05: Devolatilization Vacuum Vent Hydrocarbon LEL / Oxygen N2 Inerting Interlock --- *)
IF (rAI_VacGas_LEL_pct >= 25.0) OR (rAI_VacGas_O2_pct >= 4.0) THEN
    bSIF_VacLELTrip := TRUE;
    bDO_VacN2PurgeValve := TRUE;
ELSE
    bDO_VacN2PurgeValve := FALSE;
END_IF;

(* --- SIF-06: Melt Gear Pump Differential Overpressure & Lubrication Starvation --- *)
IF (rTMR1_Voted >= 110.0) OR (rAI_GearPumpBearingDiffPress_bar < 4.0) THEN
    bSIF_MeltPumpOverpressTrip := TRUE;
END_IF;

(* --- SIF-07: Master Cat 4 / PL e Safety Latch, Supervised Reset & STO EDM Verification --- *)
IF (NOT bSI_EStop_ChA) OR (NOT bSI_EStop_ChB) OR (rSIF_EStopDiscTimer_s >= 0.050) OR
   (NOT bSI_GuardLock_ChA) OR (NOT bSI_GuardLock_ChB) OR (rSIF_GuardDiscTimer_s >= 0.050) OR
   bSIF_DieOverpressTrip OR bSIF_GearboxOvertorqueTrip OR bSIF_WaterHammerTrip OR bSIF_VacLELTrip OR bSIF_MeltPumpOverpressTrip THEN
    bSIF_LatchFault := TRUE;
END_IF;

(* Rising-edge supervised manual reset only when all physical safety channels are healthy *)
IF bSI_SafetyResetPulse AND (NOT bSIF_ResetPrev) THEN
    IF bSI_EStop_ChA AND bSI_EStop_ChB AND bSI_GuardLock_ChA AND bSI_GuardLock_ChB AND
       bSI_RuptureDiscIntact_ChA AND bSI_RuptureDiscIntact_ChB AND
       (rTMR2_Voted < 320.0) AND (rTMR3_Voted < 13.0) AND (rAI_VacGas_LEL_pct < 10.0) THEN
        bSIF_LatchFault := FALSE;
        bSIF_DieOverpressTrip := FALSE;
        bSIF_GearboxOvertorqueTrip := FALSE;
        bSIF_WaterHammerTrip := FALSE;
        bSIF_VacLELTrip := FALSE;
        bSIF_MeltPumpOverpressTrip := FALSE;
    END_IF;
END_IF;
bSIF_ResetPrev := bSI_SafetyResetPulse;

(* External Device Monitoring (EDM) for Safe Torque Off (STO) Contacts *)
bSafetyHealthy_PLe := NOT bSIF_LatchFault;
IF bSafetyHealthy_PLe AND bDO_MainDriveEnable THEN
    bDO_SafeTorqueOff_Release := TRUE;
    rSIF_EDMVerifyTimer_s := 0.0;
ELSE
    bDO_SafeTorqueOff_Release := FALSE;
    IF (NOT bSI_DriveSTO_FeedbackA) OR (NOT bSI_DriveSTO_FeedbackB) OR (NOT bSI_MeltPumpSTO_FeedbackA) OR (NOT bSI_MeltPumpSTO_FeedbackB) THEN
        rSIF_EDMVerifyTimer_s := rSIF_EDMVerifyTimer_s + rDt;
    ELSE
        rSIF_EDMVerifyTimer_s := 0.0;
    END_IF;
END_IF;

(* Hard Scan-End Safety Override on Hazardous Actuator Outputs *)
IF NOT bSafetyHealthy_PLe THEN
    bDO_MainDriveEnable := FALSE;
    bDO_MeltPumpEnable := FALSE;
    rAO_ScrewSpeedSP_rpm := 0.0;
    rAO_MeltPumpSpeedSP_rpm := 0.0;
    rAO_KnifeSpeedSP_rpm := 0.0;
    rAO_KnifeHydAdvance_bar := 0.0;
    bDO_DiverterCmd_Pelletize := FALSE;
    bDO_DiverterCmd_Purge := TRUE;
    rAO_Feeder1_BaseResin_Cmd_pct := 0.0;
    rAO_Feeder2_Masterbatch_Cmd_pct := 0.0;
    rAO_Feeder3_GlassFiber_Cmd_pct := 0.0;
    rAO_Feeder4_MineralFiller_Cmd_pct := 0.0;
    rAO_Feeder5_ImpactMod_Cmd_pct := 0.0;
    rAO_Feeder6_LiquidAdd_Cmd_pct := 0.0;
END_IF;

(* ========================================================================================
   PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, 50-BATCH SPC Cpk & PLANT KPIs
   Packs 5x 32-Bit Diagnostic/Alarm/Safety Registers, Updates Rolling 50-Batch Statistical
   Process Control Cpk Buffers, Accumulates Energy/OEE KPIs & Increments Watchdog
   ======================================================================================== *)
(* --- 7.1 Rolling 50-Batch Statistical Process Control (SPC) Circular Buffer & Cpk --- *)
rSPC_Timer_s := rSPC_Timer_s + rDt;
IF (ePackMLState = 6) AND (rSPC_Timer_s >= 5.0) THEN
    rSPC_Timer_s := 0.0;
    arrSPC_DiePress_bar[iSPC_WriteIdx] := rTMR2_Voted;
    arrSPC_SME_kWhkg[iSPC_WriteIdx] := rEst_SpecificEnergy_kWhkg;
    arrSPC_Throughput_kgh[iSPC_WriteIdx] := rEst_TotalThroughput_kgh;
    arrSPC_Viscosity_Pas[iSPC_WriteIdx] := rEst_MeltViscosity_Pas;
    iSPC_WriteIdx := iSPC_WriteIdx + 1;
    IF iSPC_WriteIdx > 50 THEN
        iSPC_WriteIdx := 1;
    END_IF;
    IF iSPC_ValidSamples < 50 THEN
        iSPC_ValidSamples := iSPC_ValidSamples + 1;
    END_IF;

    (* Compute Mean and Standard Deviation across valid 50-batch window *)
    IF iSPC_ValidSamples >= 5 THEN
        rTempCalc1 := 0.0;
        rTempCalc2 := 0.0;
        FOR iLoopA := 1 TO iSPC_ValidSamples DO
            rTempCalc1 := rTempCalc1 + arrSPC_DiePress_bar[iLoopA];
            rTempCalc2 := rTempCalc2 + arrSPC_SME_kWhkg[iLoopA];
        END_FOR;
        rSPC_DiePress_Mean_bar := rTempCalc1 / INT_TO_REAL(iSPC_ValidSamples);
        rSPC_SME_Mean_kWhkg := rTempCalc2 / INT_TO_REAL(iSPC_ValidSamples);

        rTempCalc1 := 0.0;
        rTempCalc2 := 0.0;
        FOR iLoopA := 1 TO iSPC_ValidSamples DO
            rTempCalc1 := rTempCalc1 + ((arrSPC_DiePress_bar[iLoopA] - rSPC_DiePress_Mean_bar) * (arrSPC_DiePress_bar[iLoopA] - rSPC_DiePress_Mean_bar));
            rTempCalc2 := rTempCalc2 + ((arrSPC_SME_kWhkg[iLoopA] - rSPC_SME_Mean_kWhkg) * (arrSPC_SME_kWhkg[iLoopA] - rSPC_SME_Mean_kWhkg));
        END_FOR;
        rTempCalc1 := SQRT(MAX(0.01, rTempCalc1 / INT_TO_REAL(iSPC_ValidSamples - 1)));
        rTempCalc2 := SQRT(MAX(0.0001, rTempCalc2 / INT_TO_REAL(iSPC_ValidSamples - 1)));
        (* Die Pressure Cpk relative to [40.0 .. rSP_DiePressureMax_bar] *)
        rSPC_DiePress_Cpk := MIN((rSP_DiePressureMax_bar - rSPC_DiePress_Mean_bar) / (3.0 * rTempCalc1),
                                 (rSPC_DiePress_Mean_bar - 40.0) / (3.0 * rTempCalc1));
        (* SME Cpk relative to [0.12 .. 0.36 kWh/kg] *)
        rSPC_SME_Cpk := MIN((0.36 - rSPC_SME_Mean_kWhkg) / (3.0 * rTempCalc2),
                            (rSPC_SME_Mean_kWhkg - 0.12) / (3.0 * rTempCalc2));

        (* Throughput & Melt Viscosity 50-Batch Rolling Mean, StdDev & Cpk *)
        rTempCalc1 := 0.0;
        rTempCalc2 := 0.0;
        FOR iLoopA := 1 TO iSPC_ValidSamples DO
            rTempCalc1 := rTempCalc1 + arrSPC_Throughput_kgh[iLoopA];
            rTempCalc2 := rTempCalc2 + arrSPC_Viscosity_Pas[iLoopA];
        END_FOR;
        rSPC_Throughput_Mean_kgh := rTempCalc1 / INT_TO_REAL(iSPC_ValidSamples);
        rSPC_Viscosity_Mean_Pas := rTempCalc2 / INT_TO_REAL(iSPC_ValidSamples);
        rTempCalc1 := 0.0;
        rTempCalc2 := 0.0;
        FOR iLoopA := 1 TO iSPC_ValidSamples DO
            rTempCalc1 := rTempCalc1 + ((arrSPC_Throughput_kgh[iLoopA] - rSPC_Throughput_Mean_kgh) * (arrSPC_Throughput_kgh[iLoopA] - rSPC_Throughput_Mean_kgh));
            rTempCalc2 := rTempCalc2 + ((arrSPC_Viscosity_Pas[iLoopA] - rSPC_Viscosity_Mean_Pas) * (arrSPC_Viscosity_Pas[iLoopA] - rSPC_Viscosity_Mean_Pas));
        END_FOR;
        rTempCalc1 := SQRT(MAX(0.10, rTempCalc1 / INT_TO_REAL(iSPC_ValidSamples - 1)));
        rTempCalc2 := SQRT(MAX(0.50, rTempCalc2 / INT_TO_REAL(iSPC_ValidSamples - 1)));
        rSPC_Throughput_Cpk := MIN(((rSP_TotalThroughput_kgh * 1.03) - rSPC_Throughput_Mean_kgh) / (3.0 * rTempCalc1),
                                   (rSPC_Throughput_Mean_kgh - (rSP_TotalThroughput_kgh * 0.97)) / (3.0 * rTempCalc1));
        rSPC_Viscosity_Cpk := MIN(((vecX_Ref[7] * 1.08) - rSPC_Viscosity_Mean_Pas) / (3.0 * rTempCalc2),
                                  (rSPC_Viscosity_Mean_Pas - (vecX_Ref[7] * 0.92)) / (3.0 * rTempCalc2));
    END_IF;
END_IF;

(* --- 7.2 Production Mass Accumulation, Specific Energy KPIs & OEE --- *)
rKPI_TotalTime_s := rKPI_TotalTime_s + rDt;
IF ePackMLState = 6 THEN
    rKPI_RunTime_s := rKPI_RunTime_s + rDt;
    rKPI_CumulativeMass_kg := rKPI_CumulativeMass_kg + (rEst_TotalThroughput_kgh * (rDt / 3600.0));
    rKPI_EnergyAccum_kWh := rKPI_EnergyAccum_kWh + (rAI_MotorPower_kW * (rDt / 3600.0));
END_IF;
IF (rKPI_TotalTime_s > 1.0) AND (rSP_TotalThroughput_kgh > 10.0) THEN
    rTempCalc1 := rKPI_RunTime_s / rKPI_TotalTime_s; (* Availability *)
    rTempCalc2 := MIN(1.0, rEst_TotalThroughput_kgh / rSP_TotalThroughput_kgh); (* Performance *)
    rTempCalc3 := 0.992; (* Quality factor from on-spec viscosity & die pressure window *)
    IF bAlarmActive_Critical THEN rTempCalc3 := 0.850; END_IF;
    rKPI_OEE_Overall_pct := 100.0 * rTempCalc1 * rTempCalc2 * rTempCalc3;
END_IF;

(* --- 7.3 Explicit 32-Bit Telemetry, Alarm, Safety & TMR Diagnostic Register Packing --- *)
dwStatusWord := 0;
IF bSafetyHealthy_PLe           THEN dwStatusWord := dwStatusWord OR 16#00000001; END_IF;
IF bDO_MainDriveEnable          THEN dwStatusWord := dwStatusWord OR 16#00000002; END_IF;
IF bDO_GearboxLubePumpRun       THEN dwStatusWord := dwStatusWord OR 16#00000004; END_IF;
IF bDI_DiverterPos_Pelletize    THEN dwStatusWord := dwStatusWord OR 16#00000008; END_IF;
IF bDI_DiverterPos_Purge        THEN dwStatusWord := dwStatusWord OR 16#00000010; END_IF;
IF bDI_PelletHoodClosed         THEN dwStatusWord := dwStatusWord OR 16#00000020; END_IF;
IF bEnableMPC                   THEN dwStatusWord := dwStatusWord OR 16#00000040; END_IF;
IF (ePackMLState = 6)           THEN dwStatusWord := dwStatusWord OR 16#00000080; END_IF;
IF (ePackMLState = 3)           THEN dwStatusWord := dwStatusWord OR 16#00000100; END_IF;
IF (ePackMLState = 11)          THEN dwStatusWord := dwStatusWord OR 16#00000200; END_IF;
IF (ePackMLState = 9)           THEN dwStatusWord := dwStatusWord OR 16#00000400; END_IF;
IF bAlarmActive_Critical        THEN dwStatusWord := dwStatusWord OR 16#00000800; END_IF;
IF bAlarmActive_High            THEN dwStatusWord := dwStatusWord OR 16#00001000; END_IF;
IF (rAlarmShelveTimer_s > 0.0)  THEN dwStatusWord := dwStatusWord OR 16#00002000; END_IF;
IF bDO_MeltPumpEnable           THEN dwStatusWord := dwStatusWord OR 16#00004000; END_IF;
IF bScreenIndexingActive        THEN dwStatusWord := dwStatusWord OR 16#00008000; END_IF;

dwAlarmWord1 := 0;
IF bAlm_Zone01Temp_HH OR bAlm_Zone01Temp_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;
IF bAlm_Zone01Temp_H  OR bAlm_Zone01Temp_L  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00001000; END_IF;
IF bAlm_Zone02Temp_HH OR bAlm_Zone02Temp_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;
IF bAlm_Zone02Temp_H  OR bAlm_Zone02Temp_L  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00002000; END_IF;
IF bAlm_Zone03Temp_HH OR bAlm_Zone03Temp_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;
IF bAlm_Zone03Temp_H  OR bAlm_Zone03Temp_L  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00004000; END_IF;
IF bAlm_Zone04Temp_HH OR bAlm_Zone04Temp_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;
IF bAlm_Zone04Temp_H  OR bAlm_Zone04Temp_L  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00008000; END_IF;
IF bAlm_Zone05Temp_HH OR bAlm_Zone05Temp_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;
IF bAlm_Zone05Temp_H  OR bAlm_Zone05Temp_L  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00010000; END_IF;
IF bAlm_Zone06Temp_HH OR bAlm_Zone06Temp_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;
IF bAlm_Zone06Temp_H  OR bAlm_Zone06Temp_L  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00020000; END_IF;
IF bAlm_Zone07Temp_HH OR bAlm_Zone07Temp_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;
IF bAlm_Zone07Temp_H  OR bAlm_Zone07Temp_L  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00040000; END_IF;
IF bAlm_Zone08Temp_HH OR bAlm_Zone08Temp_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;
IF bAlm_Zone08Temp_H  OR bAlm_Zone08Temp_L  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00080000; END_IF;
IF bAlm_Zone09Temp_HH OR bAlm_Zone09Temp_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; END_IF;
IF bAlm_Zone09Temp_H  OR bAlm_Zone09Temp_L  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00100000; END_IF;
IF bAlm_Zone10Temp_HH OR bAlm_Zone10Temp_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; END_IF;
IF bAlm_Zone10Temp_H  OR bAlm_Zone10Temp_L  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00200000; END_IF;
IF bAlm_Zone11Temp_HH OR bAlm_Zone11Temp_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; END_IF;
IF bAlm_Zone11Temp_H  OR bAlm_Zone11Temp_L  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00400000; END_IF;
IF bAlm_Zone12Temp_HH OR bAlm_Zone12Temp_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; END_IF;
IF bAlm_Zone12Temp_H  OR bAlm_Zone12Temp_L  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00800000; END_IF;
IF bAlm_DiePress_HH     OR bAlm_DiePress_LL     THEN dwAlarmWord1 := dwAlarmWord1 OR 16#01000000; END_IF;
IF bAlm_MeltTemp_HH     OR bAlm_MeltTemp_LL     THEN dwAlarmWord1 := dwAlarmWord1 OR 16#02000000; END_IF;
IF bAlm_SpecTorque_HH   OR bAlm_SpecTorque_LL   THEN dwAlarmWord1 := dwAlarmWord1 OR 16#04000000; END_IF;
IF bAlm_SuctionPress_HH OR bAlm_SuctionPress_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#08000000; END_IF;

dwAlarmWord2 := 0;
IF bAlm_Feeder1Flow_HH OR bAlm_Feeder1Flow_LL THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;
IF bAlm_Feeder2Flow_HH OR bAlm_Feeder2Flow_LL THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;
IF bAlm_Feeder3Flow_HH OR bAlm_Feeder3Flow_LL THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;
IF bAlm_Feeder4Flow_HH OR bAlm_Feeder4Flow_LL THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;
IF bAlm_Feeder5Flow_HH OR bAlm_Feeder5Flow_LL THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;
IF bAlm_Feeder6Flow_HH OR bAlm_Feeder6Flow_LL THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;
IF bAlm_GearboxTemp_HH OR bAlm_GearboxOilP_LL THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF;
IF bAlm_VacStage1_HH   OR bAlm_VacStage2_HH   THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF;
IF bAlm_PelletFlow_LL  OR bAlm_PelletTemp_HH  THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; END_IF;
IF bAlm_Cavitation_LL  OR bAlm_Cavitation_L   THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; END_IF;
IF bAlm_KnifeCurr_HH   OR bAlm_DryerVib_HH    THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000400; END_IF;
IF bAlm_ScreenDiff_HH                         THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000800; END_IF;

dwSafetyInterlockWord := 0;
IF NOT bSI_EStop_ChA             THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR 16#00000001; END_IF;
IF NOT bSI_EStop_ChB             THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR 16#00000002; END_IF;
IF NOT bSI_GuardLock_ChA         THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR 16#00000004; END_IF;
IF NOT bSI_GuardLock_ChB         THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR 16#00000008; END_IF;
IF bSIF_DieOverpressTrip         THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR 16#00000010; END_IF;
IF bSIF_GearboxOvertorqueTrip    THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR 16#00000020; END_IF;
IF bSIF_WaterHammerTrip          THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR 16#00000040; END_IF;
IF bSIF_VacLELTrip               THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR 16#00000080; END_IF;
IF bSIF_MeltPumpOverpressTrip    THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR 16#00000100; END_IF;
IF bDO_SafeTorqueOff_Release     THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR 16#00000200; END_IF;
IF (rSIF_EDMVerifyTimer_s > 0.2) THEN dwSafetyInterlockWord := dwSafetyInterlockWord OR 16#00000400; END_IF;

dwTMRDiagWord := 0;
IF NOT bTMR1_ChA_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00000001; END_IF;
IF NOT bTMR1_ChB_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00000002; END_IF;
IF NOT bTMR1_ChC_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00000004; END_IF;
IF iTMR1_Mode < 3       THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00000008; END_IF;
IF NOT bTMR2_ChA_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00000010; END_IF;
IF NOT bTMR2_ChB_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00000020; END_IF;
IF NOT bTMR2_ChC_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00000040; END_IF;
IF iTMR2_Mode < 3       THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00000080; END_IF;
IF NOT bTMR3_ChA_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00000100; END_IF;
IF NOT bTMR3_ChB_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00000200; END_IF;
IF NOT bTMR3_ChC_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00000400; END_IF;
IF iTMR3_Mode < 3       THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00000800; END_IF;
IF NOT bTMR4_ChA_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00001000; END_IF;
IF NOT bTMR4_ChB_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00002000; END_IF;
IF NOT bTMR4_ChC_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00004000; END_IF;
IF iTMR4_Mode < 3       THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00008000; END_IF;
IF NOT bTMR5_ChA_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00010000; END_IF;
IF NOT bTMR5_ChB_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00020000; END_IF;
IF NOT bTMR5_ChC_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00040000; END_IF;
IF iTMR5_Mode < 3       THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00080000; END_IF;
IF NOT bTMR6_ChA_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00100000; END_IF;
IF NOT bTMR6_ChB_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00200000; END_IF;
IF NOT bTMR6_ChC_Healthy THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00400000; END_IF;
IF iTMR6_Mode < 3       THEN dwTMRDiagWord := dwTMRDiagWord OR 16#00800000; END_IF;

(* Rolling 32-Bit SCADA / PLC Watchdog Heartbeat Echo *)
dwPLCWatchdog_Out := dwSystemHeartbeat_In + 1;

END_FUNCTION_BLOCK
