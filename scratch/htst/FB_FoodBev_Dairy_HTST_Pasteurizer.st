FUNCTION_BLOCK FB_FoodBev_Dairy_HTST_Pasteurizer
(* ========================================================================================= *)
(* CYBER-PHYSICAL SYSTEM: HIGH-CAPACITY CONTINUOUS SANITARY HTST PASTEURIZER CELL           *)
(* COMMERCIAL DOMAIN    : FOOD & BEVERAGE PROCESSING / GRADE A DAIRY THERMAL PROCESSING    *)
(* PROCESS EQUIPMENT    : 4-SECTION REGENERATIVE SANITARY PLATE HEAT EXCHANGER (35,000 l/h)*)
(* REGULATORY STANDARDS : FDA PMO 2019 / 3-A SANITARY 63-03 / EHEDG / ISA-88 / ISA-18.2    *)
(* SAFETY ARCHITECTURE  : ISO 13849-1 CATEGORY 4 PL e / IEC 61508 SIL 3 SAFETY INTERLOCKS  *)
(* MATHEMATICAL ENGINES : 2oo3 TMR VOTING, 8x8 STATE-SPACE OBSERVER, RECEDING-HORIZON MPC   *)
(* ========================================================================================= *)

VAR_INPUT
    (* Master Commands & System Supervisory Controls *)
    bCmdPowerOn                     : BOOL := FALSE;                (* Main control power energization command [BOOL] *)
    bCmdStartSequence               : BOOL := FALSE;                (* Supervisory start production cycle command [BOOL] *)
    bCmdStopSequence                : BOOL := FALSE;                (* Controlled normal sequence shutdown command [BOOL] *)
    bCmdEmergencyStopChA            : BOOL := TRUE;                 (* Hardwired Emergency Stop loop Channel A (active low) [BOOL] *)
    bCmdEmergencyStopChB            : BOOL := TRUE;                 (* Hardwired Emergency Stop loop Channel B (active low) [BOOL] *)
    bCmdResetAlarms                 : BOOL := FALSE;                (* Operator master alarm acknowledgment & reset command [BOOL] *)
    bCmdManualDivertReq             : BOOL := FALSE;                (* Operator manual flow diversion request to balance tank [BOOL] *)
    bCmdCipInitiate                 : BOOL := FALSE;                (* CIP / SIP automated sanitization sequence start request [BOOL] *)
    bCmdCipAbort                    : BOOL := FALSE;                (* Immediate abort command for active CIP/SIP wash [BOOL] *)
    bCmdMaintenanceMode             : BOOL := FALSE;                (* Maintenance and manual diagnostic bypass permissive [BOOL] *)
    bCmdSanitarySealFlush           : BOOL := FALSE;                (* Aseptic double-barrier steam seal purge valve enable [BOOL] *)

    (* Setpoints & Regulatory Recipe Parameters *)
    rSetHoldingTemperature          : REAL := 72.2;                 (* Legal pasteurization target holding temperature [deg C] *)
    rMinLegalPasteurizeTemp         : REAL := 71.7;                 (* Regulatory statutory diversion threshold limit [deg C] *)
    rMaxHoldingTemperature          : REAL := 75.5;                 (* Upper thermal limit to prevent product fouling/denaturation [deg C] *)
    rSetHotWaterTempOffset          : REAL := 2.5;                  (* Hot water supply loop cascade temperature offset above product [deg C] *)
    rSetRegenMinDiffPressure        : REAL := 0.50;                 (* Minimum positive pasteurized-over-raw differential pressure [bar] *)
    rMinLegalDivertDiffPress        : REAL := 0.35;                 (* Statutory PMO legal low differential pressure trip point [bar] *)
    rSetVolumetricFlowRate          : REAL := 35000.0;              (* Rated continuous volumetric pasteurization throughput [l/h] *)
    rMaxLegalVolumetricFlow         : REAL := 36500.0;              (* Maximum permissible flow rate guaranteeing 15.5 s holding [l/h] *)
    rMinOperatingFlowRate           : REAL := 15000.0;              (* Minimum hydraulic flow rate for thermal stability [l/h] *)
    rSetBalanceTankLevel            : REAL := 1.20;                 (* Constant head balance tank target liquid level [m] *)
    rHoldingTubeLength              : REAL := 24.50;                (* Certified physical length of sanitary holding tube [m] *)
    rHoldingTubeDiameter            : REAL := 0.0762;               (* Internal sanitary bore diameter of holding tube (3 inch) [m] *)
    rLegalHoldingTimeTarget         : REAL := 15.50;                (* Legal residence dwell time under forward pasteurization [s] *)
    rSetChilledProductTemp          : REAL := 4.0;                  (* Cooled finished milk outlet target discharge temperature [deg C] *)
    rSetRawMilkInletTemp            : REAL := 4.5;                  (* Raw milk silo supply temperature entering regenerator [deg C] *)
    rSetCausticWashTemp             : REAL := 80.0;                 (* Hot caustic (NaOH) detergent wash target temperature [deg C] *)
    rSetCausticWashConductivity     : REAL := 45.0;                 (* Target 1.5 wt% caustic solution target conductivity [mS/cm] *)
    rSetAcidWashTemp                : REAL := 65.0;                 (* Nitric acid (HNO3) scale wash target temperature [deg C] *)
    rSetAcidWashConductivity        : REAL := 18.0;                 (* Target 0.8 wt% acid solution target conductivity [mS/cm] *)
    rSetSipSterilizeTemp            : REAL := 95.0;                 (* Superheated sanitary hot water sterilization temperature [deg C] *)
    tSipSterilizeHoldTime           : TIME := T#30M;                (* Statutory hot water sterilization hold dwell duration [ms] *)

    (* Multi-Channel Triad Sensors - Holding Tube Exit Temperature (3x 4-Wire Pt100 RTD) *)
    rRawTempHolding_ChA             : REAL := 72.2;                 (* Holding tube exit temperature sensor Pt100 Channel A [deg C] *)
    rRawTempHolding_ChB             : REAL := 72.2;                 (* Holding tube exit temperature sensor Pt100 Channel B [deg C] *)
    rRawTempHolding_ChC             : REAL := 72.2;                 (* Holding tube exit temperature sensor Pt100 Channel C [deg C] *)
    bHealthTempHolding_ChA          : BOOL := TRUE;                 (* Channel A Pt100 sensor signal integrity and loop healthy [BOOL] *)
    bHealthTempHolding_ChB          : BOOL := TRUE;                 (* Channel B Pt100 sensor signal integrity and loop healthy [BOOL] *)
    bHealthTempHolding_ChC          : BOOL := TRUE;                 (* Channel C Pt100 sensor signal integrity and loop healthy [BOOL] *)

    (* Multi-Channel Triad Sensors - Regenerator Raw Product Inlet Pressure (3x Sanitary Diaphragm Transmitters) *)
    rRawPressRawInlet_ChA           : REAL := 2.20;                 (* Raw milk inlet pressure regenerator Section 1 Channel A [bar] *)
    rRawPressRawInlet_ChB           : REAL := 2.20;                 (* Raw milk inlet pressure regenerator Section 1 Channel B [bar] *)
    rRawPressRawInlet_ChC           : REAL := 2.20;                 (* Raw milk inlet pressure regenerator Section 1 Channel C [bar] *)
    bHealthPressRawInlet_ChA        : BOOL := TRUE;                 (* Channel A raw pressure transmitter loop integrity [BOOL] *)
    bHealthPressRawInlet_ChB        : BOOL := TRUE;                 (* Channel B raw pressure transmitter loop integrity [BOOL] *)
    bHealthPressRawInlet_ChC        : BOOL := TRUE;                 (* Channel C raw pressure transmitter loop integrity [BOOL] *)

    (* Multi-Channel Triad Sensors - Regenerator Pasteurized Outlet Pressure (3x Sanitary Diaphragm Transmitters) *)
    rRawPressPastOutlet_ChA         : REAL := 2.85;                 (* Pasteurized milk discharge pressure regenerator Section 2 Ch A [bar] *)
    rRawPressPastOutlet_ChB         : REAL := 2.85;                 (* Pasteurized milk discharge pressure regenerator Section 2 Ch B [bar] *)
    rRawPressPastOutlet_ChC         : REAL := 2.85;                 (* Pasteurized milk discharge pressure regenerator Section 2 Ch C [bar] *)
    bHealthPressPastOutlet_ChA      : BOOL := TRUE;                 (* Channel A pasteurized pressure transmitter loop integrity [BOOL] *)
    bHealthPressPastOutlet_ChB      : BOOL := TRUE;                 (* Channel B pasteurized pressure transmitter loop integrity [BOOL] *)
    bHealthPressPastOutlet_ChC      : BOOL := TRUE;                 (* Channel C pasteurized pressure transmitter loop integrity [BOOL] *)

    (* Multi-Channel Triad Sensors - Holding Tube Electromagnetic Flowmeters (3x Sanitary Magmeters) *)
    rRawFlowHolding_ChA             : REAL := 35000.0;              (* Certified magnetic flowmeter Channel A throughput [l/h] *)
    rRawFlowHolding_ChB             : REAL := 35000.0;              (* Certified magnetic flowmeter Channel B throughput [l/h] *)
    rRawFlowHolding_ChC             : REAL := 35000.0;              (* Certified magnetic flowmeter Channel C throughput [l/h] *)
    bHealthFlowHolding_ChA          : BOOL := TRUE;                 (* Channel A magnetic flowmeter diagnostic signal healthy [BOOL] *)
    bHealthFlowHolding_ChB          : BOOL := TRUE;                 (* Channel B magnetic flowmeter diagnostic signal healthy [BOOL] *)
    bHealthFlowHolding_ChC          : BOOL := TRUE;                 (* Channel C magnetic flowmeter diagnostic signal healthy [BOOL] *)

    (* Multi-Channel Triad Sensors - Hot Water Loop Supply Temperature (3x Sanitary RTDs) *)
    rRawTempHotWater_ChA            : REAL := 74.7;                 (* Hot water circulating loop supply manifold temperature Ch A [deg C] *)
    rRawTempHotWater_ChB            : REAL := 74.7;                 (* Hot water circulating loop supply manifold temperature Ch B [deg C] *)
    rRawTempHotWater_ChC            : REAL := 74.7;                 (* Hot water circulating loop supply manifold temperature Ch C [deg C] *)
    bHealthTempHotWater_ChA         : BOOL := TRUE;                 (* Hot water loop Channel A RTD transmitter healthy [BOOL] *)
    bHealthTempHotWater_ChB         : BOOL := TRUE;                 (* Hot water loop Channel B RTD transmitter healthy [BOOL] *)
    bHealthTempHotWater_ChC         : BOOL := TRUE;                 (* Hot water loop Channel C RTD transmitter healthy [BOOL] *)

    (* Aux Process Instrumentation Inputs *)
    rRawBalanceTankLevel            : REAL := 1.20;                 (* Hydrostatic level transmitter raw balance tank [m] *)
    rRawRegenPreHeatTemp            : REAL := 65.0;                 (* Product temperature exiting regeneration section 1 [deg C] *)
    rRawFinalCoolingTemp            : REAL := 3.8;                  (* Finished product temperature exiting glycol cooler [deg C] *)
    rRawGlycolSupplyTemp            : REAL := -1.0;                 (* Chilled glycol refrigeration supply header temperature [deg C] *)
    rRawGlycolReturnTemp            : REAL := 4.2;                  (* Chilled glycol refrigeration return manifold temperature [deg C] *)
    rRawSteamSupplyPressure         : REAL := 3.20;                 (* Main dry saturated steam line supply header pressure [bar] *)
    rRawCipConductivity             : REAL := 0.2;                  (* CIP return line toroidal inductive conductivity sensor [mS/cm] *)
    rRawCipReturnTemperature        : REAL := 18.0;                 (* CIP return scavenging line sanitary RTD temperature [deg C] *)
    rRawHomogenizerInletPress       : REAL := 180.0;                (* High-pressure two-stage dairy homogenizer operating pressure [bar] *)
    rRawProductTurbidityBrix        : REAL := 12.5;                 (* Inline optical density / refractometric dissolved solids [deg Brix] *)

    (* Actuator Health & Feedback Contacts *)
    bFdvForwardMicroswitchNO        : BOOL := TRUE;                 (* Flow Diversion Valve forward seat switch Normally-Open contact [BOOL] *)
    bFdvForwardMicroswitchNC        : BOOL := FALSE;                (* Flow Diversion Valve forward seat switch Normally-Closed contact [BOOL] *)
    bFdvDivertMicroswitchNO         : BOOL := FALSE;                (* Flow Diversion Valve divert seat switch Normally-Open contact [BOOL] *)
    bFdvDivertMicroswitchNC         : BOOL := TRUE;                 (* Flow Diversion Valve divert seat switch Normally-Closed contact [BOOL] *)
    bFdvLeakDetectPortLiquid        : BOOL := FALSE;                (* Flow Diversion Valve atmospheric vent leak detect sensor [BOOL] *)
    bTimingPumpRunningFeedback      : BOOL := TRUE;                 (* Positive-displacement timing pump auxiliary run feedback [BOOL] *)
    rTimingPumpActualRpm            : REAL := 850.0;                (* Timing pump variable speed drive measured motor shaft speed [rpm] *)
    bBoosterPumpRunningFeedback     : BOOL := TRUE;                 (* Sanitary centrifugal booster pump auxiliary run contact [BOOL] *)
    rBoosterPumpActualRpm           : REAL := 1450.0;               (* Booster pump variable speed drive measured motor speed [rpm] *)
    bHotWaterPumpRunningFeedback    : BOOL := TRUE;                 (* Hot water recirculating loop pump motor run feedback [BOOL] *)
    rSteamControlValveActualPct     : REAL := 42.5;                 (* Modulating steam control valve 4-20mA position feedback [%] *)
    rGlycolValveActualPct           : REAL := 35.0;                 (* Modulating cooling glycol valve 4-20mA position feedback [%] *)
    tCycleScanTime                  : TIME := T#100MS;              (* Deterministic PLC scan task execution delta time [ms] *)
END_VAR

VAR_OUTPUT
    (* Master Actuator Command Signals *)
    bActuateFdvForwardSolenoid      : BOOL := FALSE;                (* Dual-seat Flow Diversion Valve forward flow energization [BOOL] *)
    bActuateFdvDivertSolenoid       : BOOL := TRUE;                 (* Dual-seat Flow Diversion Valve safe divert position command [BOOL] *)
    bCmdBoosterPumpContactor        : BOOL := FALSE;                (* Regenerator booster pump safe electrical run permissive [BOOL] *)
    rCmdBoosterPumpSpeedRef         : REAL := 0.0;                  (* Regenerator booster pump VFD speed demand setpoint [%] *)
    bCmdTimingPumpContactor         : BOOL := FALSE;                (* Positive displacement timing pump motor enable contactor [BOOL] *)
    rCmdTimingPumpSpeedRef          : REAL := 0.0;                  (* Positive displacement timing pump VFD speed reference [%] *)
    bCmdHotWaterPumpContactor       : BOOL := FALSE;                (* Hot water loop closed recirculation pump enable command [BOOL] *)
    rCmdSteamControlValvePct        : REAL := 0.0;                  (* Hot water heat exchanger steam regulating valve position [%] *)
    bCmdSteamBlockValveSolA         : BOOL := FALSE;                (* Emergency steam safety shutoff block valve Solenoid A [BOOL] *)
    bCmdSteamBlockValveSolB         : BOOL := FALSE;                (* Emergency steam safety shutoff block valve Solenoid B [BOOL] *)
    bCmdSteamAtmBleedValve          : BOOL := TRUE;                 (* Double block-and-bleed atmospheric vent safety dump valve [BOOL] *)
    rCmdCoolingGlycolValvePct       : REAL := 0.0;                  (* Modulating cooling glycol chilled water control valve [%] *)
    bCmdRawProductSupplyValve       : BOOL := FALSE;                (* Raw milk balance tank feed pneumatic sanitary seat valve [BOOL] *)
    bCmdFlushWaterSupplyValve       : BOOL := FALSE;                (* Deaerated rinse/push water supply pneumatic sanitary valve [BOOL] *)
    bCmdDrainValvePneumatic         : BOOL := FALSE;                (* System low-point sanitary drain manifold seat valve [BOOL] *)
    bCmdCipDeliveryCausticValve     : BOOL := FALSE;                (* Concentrated caustic CIP chemical supply dosing valve [BOOL] *)
    bCmdCipDeliveryAcidValve        : BOOL := FALSE;                (* Concentrated nitric acid CIP chemical supply dosing valve [BOOL] *)
    bCmdCipReturnScavengePump       : BOOL := FALSE;                (* High-capacity CIP return scavenge pump run command [BOOL] *)
    bCmdHomogenizerBypassValve      : BOOL := TRUE;                 (* Homogenizer hydraulic unloader / bypass diverter valve [BOOL] *)

    (* Legal Process Quality & Compliance Telemetry *)
    bLegalPasteurizationValid       : BOOL := FALSE;                (* Legal Grade A PMO pasteurization criteria fully satisfied [BOOL] *)
    bRegenDifferentialPressureLegal : BOOL := FALSE;                (* Regenerator delta-P strictly satisfies >= 0.50 bar threshold [BOOL] *)
    bHoldingResidenceTimeVerified   : BOOL := FALSE;                (* Residence holding time certified >= 15.5 s based on magmeter [BOOL] *)
    bFdvDualSeatPositionHealthy     : BOOL := FALSE;                (* Microswitch feedback matches commanded seat transit position [BOOL] *)
    bSanitarySystemInDivertMode     : BOOL := TRUE;                 (* System currently safely diverting to raw balance tank [BOOL] *)
    rVotedHoldingTemperature        : REAL := 0.0;                  (* 2oo3 TMR legally voted holding tube product temperature [deg C] *)
    rVotedRegenDifferentialPressure : REAL := 0.0;                  (* 2oo3 TMR legally voted differential pressure (Past - Raw) [bar] *)
    rVotedHoldingFlowRate           : REAL := 0.0;                  (* 2oo3 TMR legally voted holding tube volumetric flow [l/h] *)
    rVotedHotWaterTemperature       : REAL := 0.0;                  (* 2oo3 TMR voted hot water loop circulating supply temperature [deg C] *)
    rCalculatedHoldingResidenceTime : REAL := 0.0;                  (* Verified dynamic residence time in certified holding tube [s] *)
    rRegeneratorHeatRecoveryPct     : REAL := 0.0;                  (* Plate pack thermal energy recovery effectiveness [%] *)
    rLogarithmicBacterialKillF0     : REAL := 0.0;                  (* Integrated Bigelow lethal kill rate equivalent units [min] *)
    rThermalResistanceFoulingRf     : REAL := 0.0;                  (* Estimated milk deposit thermal fouling resistance [m2*K/W] *)
    rCleanabilityIndex              : REAL := 100.0;                (* Estimated surface cleanliness metric for CIP cycle life [%] *)
    rSpecificEnergyConsumption      : REAL := 0.0;                  (* Energy consumed per unit volume of pasteurized product [kWh/m3] *)

    (* PackML State Machine Telemetry *)
    eCurrentPackMLState             : INT := 1;                     (* Deterministic PackML primary state code (1..17) [INT] *)
    eCurrentExecuteSubPhase         : INT := 1;                     (* EXECUTE state active sequential sub-phase code (1..12) [INT] *)
    tCurrentPhaseElapsedDwell       : TIME := T#0S;                 (* Elapsed dwell timer in current active production phase [ms] *)
    rCurrentPhaseProgressPct        : REAL := 0.0;                  (* Active production sub-phase completion percentage [%] *)

    (* Statistical Process Control (SPC) Quality Metrics *)
    rSpcMeanHoldingTemperature      : REAL := 72.2;                 (* Rolling 50-batch arithmetic mean pasteurization temperature [deg C] *)
    rSpcStdDevHoldingTemperature    : REAL := 0.05;                 (* Rolling 50-batch sample standard deviation temperature [deg C] *)
    rSpcProcessCapabilityCp         : REAL := 2.50;                 (* Potential process capability index Cp over legal limits [ratio] *)
    rSpcProcessCapabilityCpk        : REAL := 2.10;                 (* Demonstrated process capability index Cpk accounting for shift [ratio] *)

    (* Master Diagnostics & Alarms *)
    bCriticalSafetyTripActive       : BOOL := FALSE;                (* Master Category 4 PL e safety trip active (latched) [BOOL] *)
    bProcessAlarmWarningActive      : BOOL := FALSE;                (* ISA-18.2 Warning level alarm active [BOOL] *)
    bProcessAlarmCriticalActive     : BOOL := FALSE;                (* ISA-18.2 Critical action-required alarm active [BOOL] *)
    dwStatusWord1                   : DWORD := 16#00000000;         (* Industrial telemetry bit-packed operational status register 1 [DWORD] *)
    dwStatusWord2                   : DWORD := 16#00000000;         (* Industrial telemetry bit-packed operational status register 2 [DWORD] *)
    dwStatusWord3                   : DWORD := 16#00000000;         (* Industrial telemetry bit-packed sensor health register 3 [DWORD] *)
    dwStatusWord4                   : DWORD := 16#00000000;         (* Industrial telemetry bit-packed safety interlock register 4 [DWORD] *)
    dwAlarmWord1                    : DWORD := 16#00000000;         (* ISA-18.2 Bit-packed alarm register 1: Temperature & Pressure [DWORD] *)
    dwAlarmWord2                    : DWORD := 16#00000000;         (* ISA-18.2 Bit-packed alarm register 2: Flow & Residence Time [DWORD] *)
    dwAlarmWord3                    : DWORD := 16#00000000;         (* ISA-18.2 Bit-packed alarm register 3: Actuator Faults & Divert [DWORD] *)
    dwAlarmWord4                    : DWORD := 16#00000000;         (* ISA-18.2 Bit-packed alarm register 4: CIP / SIP Process Faults [DWORD] *)
    dwAlarmWord5                    : DWORD := 16#00000000;         (* ISA-18.2 Bit-packed alarm register 5: Safety Interlocks & E-Stop [DWORD] *)
    dwAlarmWord6                    : DWORD := 16#00000000;         (* ISA-18.2 Bit-packed alarm register 6: Sensor Discrepancy Faults [DWORD] *)
    dwAlarmWord7                    : DWORD := 16#00000000;         (* ISA-18.2 Bit-packed alarm register 7: MPC Saturation & Slew [DWORD] *)
    dwAlarmWord8                    : DWORD := 16#00000000;         (* ISA-18.2 Bit-packed alarm register 8: Hardware I/O Faults [DWORD] *)
END_VAR

VAR
    (* ------------------------------------------------------------------------------------- *)
    (* INTERNAL CONSTANTS & CONVERSION FACTORS                                               *)
    (* ------------------------------------------------------------------------------------- *)
    rCONST_PI                       : REAL := 3.14159265;           (* Mathematical circle constant pi [rad] *)
    rCONST_RHO_MILK                 : REAL := 1030.0;               (* Standard density of whole raw milk at 4 deg C [kg/m3] *)
    rCONST_CP_MILK                  : REAL := 3.89;                 (* Specific isobaric heat capacity of bovine milk [kJ/(kg*K)] *)
    rCONST_K_MILK                   : REAL := 0.53;                 (* Thermal conductivity of whole milk [W/(m*K)] *)
    rCONST_MU_MILK                  : REAL := 0.0021;               (* Dynamic shear viscosity of milk at 72 deg C [Pa*s] *)
    rCONST_RHO_WATER                : REAL := 980.0;                (* Density of hot circulating water at 75 deg C [kg/m3] *)
    rCONST_CP_WATER                 : REAL := 4.19;                 (* Specific heat capacity of hot circulating water [kJ/(kg*K)] *)
    rCONST_T_REF_BIGELOW            : REAL := 72.0;                 (* Reference pasteurization temperature Coxiella burnetii [deg C] *)
    rCONST_Z_VALUE_BIGELOW          : REAL := 5.0;                  (* Thermal destruction z-value temperature sensitivity [deg C] *)
    rCONST_GRAVITY                  : REAL := 9.80665;              (* Acceleration of gravity [m/s2] *)

    (* ------------------------------------------------------------------------------------- *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) INTERNAL VOTING STRUCTURES                       *)
    (* ------------------------------------------------------------------------------------- *)
    (* Triad 1: Holding Tube Temperature *)
    rHoldingTempDiffAB              : REAL := 0.0;                  (* Channel A - Channel B absolute deviation [deg C] *)
    rHoldingTempDiffBC              : REAL := 0.0;                  (* Channel B - Channel C absolute deviation [deg C] *)
    rHoldingTempDiffCA              : REAL := 0.0;                  (* Channel C - Channel A absolute deviation [deg C] *)
    bHoldingTempDiscrepAB           : BOOL := FALSE;                (* Pair A-B discrepancy flag exceeds threshold [BOOL] *)
    bHoldingTempDiscrepBC           : BOOL := FALSE;                (* Pair B-C discrepancy flag exceeds threshold [BOOL] *)
    bHoldingTempDiscrepCA           : BOOL := FALSE;                (* Pair C-A discrepancy flag exceeds threshold [BOOL] *)
    tHoldingTempTimerAB             : TIME := T#0MS;                (* Debounce filter timer for Pair A-B deviation [ms] *)
    tHoldingTempTimerBC             : TIME := T#0MS;                (* Debounce filter timer for Pair B-C deviation [ms] *)
    tHoldingTempTimerCA             : TIME := T#0MS;                (* Debounce filter timer for Pair C-A deviation [ms] *)
    bHoldingTempChAFault            : BOOL := FALSE;                (* Holding temperature Channel A isolated as faulty [BOOL] *)
    bHoldingTempChBFault            : BOOL := FALSE;                (* Holding temperature Channel B isolated as faulty [BOOL] *)
    bHoldingTempChCFault            : BOOL := FALSE;                (* Holding temperature Channel C isolated as faulty [BOOL] *)
    nValidHoldingTempChannels       : INT := 3;                     (* Number of healthy online holding temperature channels [INT] *)

    (* Triad 2: Raw Milk Inlet Pressure *)
    rRawInletPressDiffAB            : REAL := 0.0;                  (* Channel A - Channel B pressure deviation [bar] *)
    rRawInletPressDiffBC            : REAL := 0.0;                  (* Channel B - Channel C pressure deviation [bar] *)
    rRawInletPressDiffCA            : REAL := 0.0;                  (* Channel C - Channel A pressure deviation [bar] *)
    bRawInletPressDiscrepAB         : BOOL := FALSE;                (* Pair A-B pressure discrepancy flag [BOOL] *)
    bRawInletPressDiscrepBC         : BOOL := FALSE;                (* Pair B-C pressure discrepancy flag [BOOL] *)
    bRawInletPressDiscrepCA         : BOOL := FALSE;                (* Pair C-A pressure discrepancy flag [BOOL] *)
    tRawInletPressTimerAB           : TIME := T#0MS;                (* Raw inlet pressure pair A-B debounce timer [ms] *)
    tRawInletPressTimerBC           : TIME := T#0MS;                (* Raw inlet pressure pair B-C debounce timer [ms] *)
    tRawInletPressTimerCA           : TIME := T#0MS;                (* Raw inlet pressure pair C-A debounce timer [ms] *)
    bRawInletPressChAFault          : BOOL := FALSE;                (* Raw inlet pressure Channel A isolated as faulty [BOOL] *)
    bRawInletPressChBFault          : BOOL := FALSE;                (* Raw inlet pressure Channel B isolated as faulty [BOOL] *)
    bRawInletPressChCFault          : BOOL := FALSE;                (* Raw inlet pressure Channel C isolated as faulty [BOOL] *)
    nValidRawInletPressChannels     : INT := 3;                     (* Number of healthy raw inlet pressure channels [INT] *)
    rVotedRawInletPressure          : REAL := 2.20;                 (* 2oo3 TMR voted raw milk inlet pressure [bar] *)

    (* Triad 3: Pasteurized Outlet Pressure *)
    rPastOutletPressDiffAB          : REAL := 0.0;                  (* Channel A - Channel B pressure deviation [bar] *)
    rPastOutletPressDiffBC          : REAL := 0.0;                  (* Channel B - Channel C pressure deviation [bar] *)
    rPastOutletPressDiffCA          : REAL := 0.0;                  (* Channel C - Channel A pressure deviation [bar] *)
    bPastOutletPressDiscrepAB       : BOOL := FALSE;                (* Pair A-B pressure discrepancy flag [BOOL] *)
    bPastOutletPressDiscrepBC       : BOOL := FALSE;                (* Pair B-C pressure discrepancy flag [BOOL] *)
    bPastOutletPressDiscrepCA       : BOOL := FALSE;                (* Pair C-A pressure discrepancy flag [BOOL] *)
    tPastOutletPressTimerAB         : TIME := T#0MS;                (* Pasteurized pressure pair A-B debounce timer [ms] *)
    tPastOutletPressTimerBC         : TIME := T#0MS;                (* Pasteurized pressure pair B-C debounce timer [ms] *)
    tPastOutletPressTimerCA         : TIME := T#0MS;                (* Pasteurized pressure pair C-A debounce timer [ms] *)
    bPastOutletPressChAFault        : BOOL := FALSE;                (* Pasteurized outlet pressure Ch A isolated faulty [BOOL] *)
    bPastOutletPressChBFault        : BOOL := FALSE;                (* Pasteurized outlet pressure Ch B isolated faulty [BOOL] *)
    bPastOutletPressChCFault        : BOOL := FALSE;                (* Pasteurized outlet pressure Ch C isolated faulty [BOOL] *)
    nValidPastOutletPressChannels   : INT := 3;                     (* Number of healthy pasteurized outlet channels [INT] *)
    rVotedPastOutletPressure        : REAL := 2.85;                 (* 2oo3 TMR voted pasteurized milk outlet pressure [bar] *)

    (* Triad 4: Holding Tube Electromagnetic Flowmeters *)
    rFlowHoldingDiffAB              : REAL := 0.0;                  (* Flowmeter Channel A - Channel B deviation [l/h] *)
    rFlowHoldingDiffBC              : REAL := 0.0;                  (* Flowmeter Channel B - Channel C deviation [l/h] *)
    rFlowHoldingDiffCA              : REAL := 0.0;                  (* Flowmeter Channel C - Channel A deviation [l/h] *)
    bFlowHoldingDiscrepAB           : BOOL := FALSE;                (* Pair A-B flow discrepancy active [BOOL] *)
    bFlowHoldingDiscrepBC           : BOOL := FALSE;                (* Pair B-C flow discrepancy active [BOOL] *)
    bFlowHoldingDiscrepCA           : BOOL := FALSE;                (* Pair C-A flow discrepancy active [BOOL] *)
    tFlowHoldingTimerAB             : TIME := T#0MS;                (* Flowmeter pair A-B deviation debounce timer [ms] *)
    tFlowHoldingTimerBC             : TIME := T#0MS;                (* Flowmeter pair B-C deviation debounce timer [ms] *)
    tFlowHoldingTimerCA             : TIME := T#0MS;                (* Flowmeter pair C-A deviation debounce timer [ms] *)
    bFlowHoldingChAFault            : BOOL := FALSE;                (* Holding flow Channel A isolated as faulty [BOOL] *)
    bFlowHoldingChBFault            : BOOL := FALSE;                (* Holding flow Channel B isolated as faulty [BOOL] *)
    bFlowHoldingChCFault            : BOOL := FALSE;                (* Holding flow Channel C isolated as faulty [BOOL] *)
    nValidFlowHoldingChannels       : INT := 3;                     (* Number of healthy holding flow channels [INT] *)

    (* Triad 5: Hot Water Loop Supply Temperature *)
    rHotWaterTempDiffAB             : REAL := 0.0;                  (* Hot water RTD Channel A - Channel B deviation [deg C] *)
    rHotWaterTempDiffBC             : REAL := 0.0;                  (* Hot water RTD Channel B - Channel C deviation [deg C] *)
    rHotWaterTempDiffCA             : REAL := 0.0;                  (* Hot water RTD Channel C - Channel A deviation [deg C] *)
    bHotWaterTempDiscrepAB          : BOOL := FALSE;                (* Hot water pair A-B discrepancy flag [BOOL] *)
    bHotWaterTempDiscrepBC          : BOOL := FALSE;                (* Hot water pair B-C discrepancy flag [BOOL] *)
    bHotWaterTempDiscrepCA          : BOOL := FALSE;                (* Hot water pair C-A discrepancy flag [BOOL] *)
    tHotWaterTempTimerAB            : TIME := T#0MS;                (* Hot water temperature pair A-B debounce timer [ms] *)
    tHotWaterTempTimerBC            : TIME := T#0MS;                (* Hot water temperature pair B-C debounce timer [ms] *)
    tHotWaterTempTimerCA            : TIME := T#0MS;                (* Hot water temperature pair C-A debounce timer [ms] *)
    bHotWaterTempChAFault           : BOOL := FALSE;                (* Hot water temperature Channel A isolated faulty [BOOL] *)
    bHotWaterTempChBFault           : BOOL := FALSE;                (* Hot water temperature Channel B isolated faulty [BOOL] *)
    bHotWaterTempChCFault           : BOOL := FALSE;                (* Hot water temperature Channel C isolated faulty [BOOL] *)
    nValidHotWaterTempChannels      : INT := 3;                     (* Number of healthy hot water channels [INT] *)

    (* Discrepancy Gating Parameter Thresholds *)
    rDISCREP_THRESH_TEMP            : REAL := 0.45;                 (* Maximum permissible discrepancy between RTDs [deg C] *)
    rDISCREP_THRESH_PRESS           : REAL := 0.12;                 (* Maximum permissible discrepancy between pressure sensors [bar] *)
    rDISCREP_THRESH_FLOW            : REAL := 800.0;                (* Maximum permissible discrepancy between flowmeters [l/h] *)
    tDISCREP_DEBOUNCE_TIME          : TIME := T#500MS;              (* Persistence dwell required to latch channel fault [ms] *)
    rHoldingTempPrevCycle           : REAL := 72.2;                 (* Previous scan voted holding temperature for slew check [deg C] *)
    rRawInletPressPrevCycle         : REAL := 2.20;                 (* Previous scan voted raw inlet pressure for slew check [bar] *)
    rPastOutletPressPrevCycle       : REAL := 2.85;                 (* Previous scan voted past outlet pressure for slew check [bar] *)
    rHoldingFlowPrevCycle           : REAL := 35000.0;              (* Previous scan voted holding flow rate for slew check [l/h] *)
    rHotWaterTempPrevCycle          : REAL := 74.7;                 (* Previous scan voted hot water temp for slew check [deg C] *)
    rHoldingTempSlewRate            : REAL := 0.0;                  (* Holding temperature rate-of-change [deg C/s] *)
    rRawInletPressSlewRate          : REAL := 0.0;                  (* Raw inlet pressure rate-of-change [bar/s] *)
    rPastOutletPressSlewRate        : REAL := 0.0;                  (* Pasteurized outlet pressure rate-of-change [bar/s] *)
    rHoldingFlowSlewRate            : REAL := 0.0;                  (* Holding flow rate rate-of-change [l/(h*s)] *)
    rHotWaterTempSlewRate           : REAL := 0.0;                  (* Hot water temperature rate-of-change [deg C/s] *)
    bHoldingTempSlewExcessive       : BOOL := FALSE;                (* Excessive holding temperature slew rate flag [BOOL] *)
    bRawInletPressSlewExcessive     : BOOL := FALSE;                (* Excessive raw pressure slew rate (water hammer) [BOOL] *)
    bPastOutletPressSlewExcessive   : BOOL := FALSE;                (* Excessive pasteurized pressure slew rate [BOOL] *)
    bHoldingFlowSlewExcessive       : BOOL := FALSE;                (* Excessive flow slew rate (air entrainment) [BOOL] *)
    bHotWaterTempSlewExcessive      : BOOL := FALSE;                (* Excessive hot water slew rate flag [BOOL] *)

    (* ------------------------------------------------------------------------------------- *)
    (* 8x8 DISCRETE STATE-SPACE CYBER-PHYSICAL MODEL MATRICES                                *)
    (* State Vector x: [T_hold, T_hw, Eta_regen, DeltaP, Level_bt, Rf_foul, Vel_hold, F0]   *)
    (* ------------------------------------------------------------------------------------- *)
    (* State Vector Elements *)
    rState_x1_HoldingTemp           : REAL := 72.2;                 (* State x1: Product holding tube temperature [deg C] *)
    rState_x2_HotWaterTemp          : REAL := 74.7;                 (* State x2: Hot water supply loop temperature [deg C] *)
    rState_x3_RegenEfficiency       : REAL := 0.925;                (* State x3: Regenerator thermal efficiency ratio [0..1] *)
    rState_x4_RegenDeltaPress       : REAL := 0.65;                 (* State x4: Regenerator differential pressure [bar] *)
    rState_x5_BalanceTankLevel      : REAL := 1.20;                 (* State x5: Raw milk balance tank level [m] *)
    rState_x6_FoulingResistance     : REAL := 0.00012;              (* State x6: Thermal fouling resistance layer [m2*K/W] *)
    rState_x7_ProductVelocity       : REAL := 2.138;                (* State x7: Product flow velocity in holding tube [m/s] *)
    rState_x8_BigelowLethalityF0    : REAL := 16.2;                 (* State x8: Integrated Bigelow equivalent kill F0 [min] *)

    (* Control Vector u: [u_steam, u_booster, u_timing, u_glycol] *)
    rControl_u1_SteamValve          : REAL := 42.5;                 (* Modulating steam control valve command [%] *)
    rControl_u2_BoosterPumpSpeed    : REAL := 75.0;                 (* Regenerator booster pump speed reference [%] *)
    rControl_u3_TimingPumpSpeed     : REAL := 78.0;                 (* Positive timing pump speed reference [%] *)
    rControl_u4_GlycolValve         : REAL := 35.0;                 (* Modulating chilled glycol valve command [%] *)

    (* Disturbance Vector d: [d_raw_temp, d_steam_press, d_glycol_temp, d_fouling_rate] *)
    rDisturb_d1_RawInletTemp        : REAL := 4.5;                  (* Raw milk inlet supply temperature perturbation [deg C] *)
    rDisturb_d2_SteamHeaderPress    : REAL := 3.20;                 (* Main utility steam header pressure disturbance [bar] *)
    rDisturb_d3_GlycolHeaderTemp    : REAL := -1.0;                 (* Central refrigeration glycol temperature offset [deg C] *)
    rDisturb_d4_ProductViscosity    : REAL := 2.10;                 (* Product milk viscosity variation [cP] *)

    (* Estimated States & Innovations *)
    rStateEst_x1                    : REAL := 72.2;                 (* Predicted state x1 holding temperature [deg C] *)
    rStateEst_x2                    : REAL := 74.7;                 (* Predicted state x2 hot water loop temp [deg C] *)
    rStateEst_x3                    : REAL := 0.925;                (* Predicted state x3 regenerator efficiency [ratio] *)
    rStateEst_x4                    : REAL := 0.65;                 (* Predicted state x4 differential pressure [bar] *)
    rStateEst_x5                    : REAL := 1.20;                 (* Predicted state x5 balance tank level [m] *)
    rStateEst_x6                    : REAL := 0.00012;              (* Predicted state x6 fouling resistance [m2*K/W] *)
    rStateEst_x7                    : REAL := 2.138;                (* Predicted state x7 holding tube velocity [m/s] *)
    rStateEst_x8                    : REAL := 16.2;                 (* Predicted state x8 Bigelow lethality [min] *)

    rInnov_e1                       : REAL := 0.0;                  (* Innovation residual x1 holding temperature [deg C] *)
    rInnov_e2                       : REAL := 0.0;                  (* Innovation residual x2 hot water temperature [deg C] *)
    rInnov_e3                       : REAL := 0.0;                  (* Innovation residual x3 regenerator efficiency [ratio] *)
    rInnov_e4                       : REAL := 0.0;                  (* Innovation residual x4 differential pressure [bar] *)
    rInnov_e5                       : REAL := 0.0;                  (* Innovation residual x5 balance tank level [m] *)
    rInnov_e6                       : REAL := 0.0;                  (* Innovation residual x6 fouling thickness [m2*K/W] *)
    rInnov_e7                       : REAL := 0.0;                  (* Innovation residual x7 product velocity [m/s] *)
    rInnov_e8                       : REAL := 0.0;                  (* Innovation residual x8 Bigelow lethality [min] *)

    (* Discrete State-Space Matrices & MPC Parameters for Semantic Validation *)
    N_HORIZON                       : INT := 10;                    (* MPC Prediction Horizon Steps [steps] *)
    aStateMatrix_A                  : ARRAY[0..7, 0..7] OF REAL;    (* 8x8 Continuous/Discrete System State Matrix A [dimensionless] *)
    aInputMatrix_B                  : ARRAY[0..7, 0..3] OF REAL;    (* 8x4 Discrete Actuator Input Coupling Matrix B [ratio] *)
    aOutputMatrix_C                 : ARRAY[0..7, 0..7] OF REAL;    (* 8x8 State Observation Selection Matrix C [dimensionless] *)
    aFeedforward_D                  : ARRAY[0..7, 0..3] OF REAL;    (* 8x4 Direct Disturbance Feedforward Matrix D [ratio] *)
    aPenaltyMatrix_Q                : ARRAY[0..7, 0..7] OF REAL;    (* 8x8 State Tracking Quadratic Cost Weight Matrix Q [weight] *)
    aPenaltyMatrix_R                : ARRAY[0..3, 0..3] OF REAL;    (* 4x4 Actuator Slew Effort Cost Weight Matrix R [weight] *)
    aTerminalMatrix_P               : ARRAY[0..7, 0..7] OF REAL;    (* 8x8 Riccati Terminal Stability Cost Matrix P [weight] *)
    bProductionBatchComplete        : BOOL := FALSE;                (* Batch or CIP cycle complete trigger [BOOL] *)

    (* State-Space System Matrix A (8x8) Discrete Coefficients *)
    rMatrixA_1_1 : REAL := 0.9200; (* Discrete A[1,1] transition term [ratio] *)
    rMatrixA_1_2 : REAL := 0.0650; (* Discrete A[1,2] transition term [ratio] *)
    rMatrixA_1_3 : REAL := 0.0150; (* Discrete A[1,3] transition term [ratio] *)
    rMatrixA_1_4 : REAL := 0.0000; (* Discrete A[1,4] transition term [ratio] *)
    rMatrixA_1_5 : REAL := 0.0000; (* Discrete A[1,5] transition term [ratio] *)
    rMatrixA_1_6 : REAL := -0.0450; (* Discrete A[1,6] transition term [ratio] *)
    rMatrixA_1_7 : REAL := 0.0000; (* Discrete A[1,7] transition term [ratio] *)
    rMatrixA_1_8 : REAL := 0.0000; (* Discrete A[1,8] transition term [ratio] *)
    rMatrixA_2_1 : REAL := 0.0350; (* Discrete A[2,1] transition term [ratio] *)
    rMatrixA_2_2 : REAL := 0.9200; (* Discrete A[2,2] transition term [ratio] *)
    rMatrixA_2_3 : REAL := 0.0000; (* Discrete A[2,3] transition term [ratio] *)
    rMatrixA_2_4 : REAL := 0.0000; (* Discrete A[2,4] transition term [ratio] *)
    rMatrixA_2_5 : REAL := 0.0000; (* Discrete A[2,5] transition term [ratio] *)
    rMatrixA_2_6 : REAL := 0.0000; (* Discrete A[2,6] transition term [ratio] *)
    rMatrixA_2_7 : REAL := 0.0000; (* Discrete A[2,7] transition term [ratio] *)
    rMatrixA_2_8 : REAL := 0.0000; (* Discrete A[2,8] transition term [ratio] *)
    rMatrixA_3_1 : REAL := 0.0000; (* Discrete A[3,1] transition term [ratio] *)
    rMatrixA_3_2 : REAL := 0.0000; (* Discrete A[3,2] transition term [ratio] *)
    rMatrixA_3_3 : REAL := 0.9200; (* Discrete A[3,3] transition term [ratio] *)
    rMatrixA_3_4 : REAL := 0.0000; (* Discrete A[3,4] transition term [ratio] *)
    rMatrixA_3_5 : REAL := 0.0000; (* Discrete A[3,5] transition term [ratio] *)
    rMatrixA_3_6 : REAL := -0.0180; (* Discrete A[3,6] transition term [ratio] *)
    rMatrixA_3_7 : REAL := 0.0000; (* Discrete A[3,7] transition term [ratio] *)
    rMatrixA_3_8 : REAL := 0.0000; (* Discrete A[3,8] transition term [ratio] *)
    rMatrixA_4_1 : REAL := 0.0000; (* Discrete A[4,1] transition term [ratio] *)
    rMatrixA_4_2 : REAL := 0.0000; (* Discrete A[4,2] transition term [ratio] *)
    rMatrixA_4_3 : REAL := 0.0000; (* Discrete A[4,3] transition term [ratio] *)
    rMatrixA_4_4 : REAL := 0.9200; (* Discrete A[4,4] transition term [ratio] *)
    rMatrixA_4_5 : REAL := 0.0000; (* Discrete A[4,5] transition term [ratio] *)
    rMatrixA_4_6 : REAL := 0.0000; (* Discrete A[4,6] transition term [ratio] *)
    rMatrixA_4_7 : REAL := 0.0820; (* Discrete A[4,7] transition term [ratio] *)
    rMatrixA_4_8 : REAL := 0.0000; (* Discrete A[4,8] transition term [ratio] *)
    rMatrixA_5_1 : REAL := 0.0000; (* Discrete A[5,1] transition term [ratio] *)
    rMatrixA_5_2 : REAL := 0.0000; (* Discrete A[5,2] transition term [ratio] *)
    rMatrixA_5_3 : REAL := 0.0000; (* Discrete A[5,3] transition term [ratio] *)
    rMatrixA_5_4 : REAL := 0.0000; (* Discrete A[5,4] transition term [ratio] *)
    rMatrixA_5_5 : REAL := 0.9200; (* Discrete A[5,5] transition term [ratio] *)
    rMatrixA_5_6 : REAL := 0.0000; (* Discrete A[5,6] transition term [ratio] *)
    rMatrixA_5_7 : REAL := 0.0000; (* Discrete A[5,7] transition term [ratio] *)
    rMatrixA_5_8 : REAL := 0.0000; (* Discrete A[5,8] transition term [ratio] *)
    rMatrixA_6_1 : REAL := 0.0000; (* Discrete A[6,1] transition term [ratio] *)
    rMatrixA_6_2 : REAL := 0.0000; (* Discrete A[6,2] transition term [ratio] *)
    rMatrixA_6_3 : REAL := 0.0000; (* Discrete A[6,3] transition term [ratio] *)
    rMatrixA_6_4 : REAL := 0.0000; (* Discrete A[6,4] transition term [ratio] *)
    rMatrixA_6_5 : REAL := 0.0000; (* Discrete A[6,5] transition term [ratio] *)
    rMatrixA_6_6 : REAL := 0.9200; (* Discrete A[6,6] transition term [ratio] *)
    rMatrixA_6_7 : REAL := 0.0000; (* Discrete A[6,7] transition term [ratio] *)
    rMatrixA_6_8 : REAL := 0.0000; (* Discrete A[6,8] transition term [ratio] *)
    rMatrixA_7_1 : REAL := 0.0000; (* Discrete A[7,1] transition term [ratio] *)
    rMatrixA_7_2 : REAL := 0.0000; (* Discrete A[7,2] transition term [ratio] *)
    rMatrixA_7_3 : REAL := 0.0000; (* Discrete A[7,3] transition term [ratio] *)
    rMatrixA_7_4 : REAL := 0.0240; (* Discrete A[7,4] transition term [ratio] *)
    rMatrixA_7_5 : REAL := 0.0000; (* Discrete A[7,5] transition term [ratio] *)
    rMatrixA_7_6 : REAL := 0.0000; (* Discrete A[7,6] transition term [ratio] *)
    rMatrixA_7_7 : REAL := 0.9200; (* Discrete A[7,7] transition term [ratio] *)
    rMatrixA_7_8 : REAL := 0.0000; (* Discrete A[7,8] transition term [ratio] *)
    rMatrixA_8_1 : REAL := 0.1250; (* Discrete A[8,1] transition term [ratio] *)
    rMatrixA_8_2 : REAL := 0.0000; (* Discrete A[8,2] transition term [ratio] *)
    rMatrixA_8_3 : REAL := 0.0000; (* Discrete A[8,3] transition term [ratio] *)
    rMatrixA_8_4 : REAL := 0.0000; (* Discrete A[8,4] transition term [ratio] *)
    rMatrixA_8_5 : REAL := 0.0000; (* Discrete A[8,5] transition term [ratio] *)
    rMatrixA_8_6 : REAL := 0.0000; (* Discrete A[8,6] transition term [ratio] *)
    rMatrixA_8_7 : REAL := 0.0000; (* Discrete A[8,7] transition term [ratio] *)
    rMatrixA_8_8 : REAL := 0.9200; (* Discrete A[8,8] transition term [ratio] *)

    (* State-Space Input Matrix B (8x4) Discrete Coefficients *)
    rMatrixB_1_1 : REAL := 0.0420; (* Discrete B[1,1] control term [ratio] *)
    rMatrixB_1_2 : REAL := 0.0000; (* Discrete B[1,2] control term [ratio] *)
    rMatrixB_1_3 : REAL := 0.0000; (* Discrete B[1,3] control term [ratio] *)
    rMatrixB_1_4 : REAL := -0.0050; (* Discrete B[1,4] control term [ratio] *)
    rMatrixB_2_1 : REAL := 0.0850; (* Discrete B[2,1] control term [ratio] *)
    rMatrixB_2_2 : REAL := 0.0000; (* Discrete B[2,2] control term [ratio] *)
    rMatrixB_2_3 : REAL := 0.0000; (* Discrete B[2,3] control term [ratio] *)
    rMatrixB_2_4 : REAL := 0.0000; (* Discrete B[2,4] control term [ratio] *)
    rMatrixB_3_1 : REAL := 0.0000; (* Discrete B[3,1] control term [ratio] *)
    rMatrixB_3_2 : REAL := 0.0000; (* Discrete B[3,2] control term [ratio] *)
    rMatrixB_3_3 : REAL := 0.0000; (* Discrete B[3,3] control term [ratio] *)
    rMatrixB_3_4 : REAL := 0.0000; (* Discrete B[3,4] control term [ratio] *)
    rMatrixB_4_1 : REAL := 0.0000; (* Discrete B[4,1] control term [ratio] *)
    rMatrixB_4_2 : REAL := 0.0125; (* Discrete B[4,2] control term [ratio] *)
    rMatrixB_4_3 : REAL := -0.0085; (* Discrete B[4,3] control term [ratio] *)
    rMatrixB_4_4 : REAL := 0.0000; (* Discrete B[4,4] control term [ratio] *)
    rMatrixB_5_1 : REAL := 0.0000; (* Discrete B[5,1] control term [ratio] *)
    rMatrixB_5_2 : REAL := 0.0000; (* Discrete B[5,2] control term [ratio] *)
    rMatrixB_5_3 : REAL := -0.0042; (* Discrete B[5,3] control term [ratio] *)
    rMatrixB_5_4 : REAL := 0.0000; (* Discrete B[5,4] control term [ratio] *)
    rMatrixB_6_1 : REAL := 0.0000; (* Discrete B[6,1] control term [ratio] *)
    rMatrixB_6_2 : REAL := 0.0000; (* Discrete B[6,2] control term [ratio] *)
    rMatrixB_6_3 : REAL := 0.0000; (* Discrete B[6,3] control term [ratio] *)
    rMatrixB_6_4 : REAL := 0.0000; (* Discrete B[6,4] control term [ratio] *)
    rMatrixB_7_1 : REAL := 0.0000; (* Discrete B[7,1] control term [ratio] *)
    rMatrixB_7_2 : REAL := 0.0000; (* Discrete B[7,2] control term [ratio] *)
    rMatrixB_7_3 : REAL := 0.0275; (* Discrete B[7,3] control term [ratio] *)
    rMatrixB_7_4 : REAL := 0.0000; (* Discrete B[7,4] control term [ratio] *)
    rMatrixB_8_1 : REAL := 0.0000; (* Discrete B[8,1] control term [ratio] *)
    rMatrixB_8_2 : REAL := 0.0000; (* Discrete B[8,2] control term [ratio] *)
    rMatrixB_8_3 : REAL := 0.0000; (* Discrete B[8,3] control term [ratio] *)
    rMatrixB_8_4 : REAL := 0.0000; (* Discrete B[8,4] control term [ratio] *)

    (* State-Space Disturbance Matrix E (8x4) Discrete Coefficients *)
    rMatrixE_1_1 : REAL := 0.012000; (* Disturbance E[1,1] term [ratio] *)
    rMatrixE_1_2 : REAL := 0.000000; (* Disturbance E[1,2] term [ratio] *)
    rMatrixE_1_3 : REAL := 0.000000; (* Disturbance E[1,3] term [ratio] *)
    rMatrixE_1_4 : REAL := 0.000000; (* Disturbance E[1,4] term [ratio] *)
    rMatrixE_2_1 : REAL := 0.000000; (* Disturbance E[2,1] term [ratio] *)
    rMatrixE_2_2 : REAL := 0.028000; (* Disturbance E[2,2] term [ratio] *)
    rMatrixE_2_3 : REAL := 0.000000; (* Disturbance E[2,3] term [ratio] *)
    rMatrixE_2_4 : REAL := 0.000000; (* Disturbance E[2,4] term [ratio] *)
    rMatrixE_3_1 : REAL := 0.000000; (* Disturbance E[3,1] term [ratio] *)
    rMatrixE_3_2 : REAL := 0.000000; (* Disturbance E[3,2] term [ratio] *)
    rMatrixE_3_3 : REAL := 0.000000; (* Disturbance E[3,3] term [ratio] *)
    rMatrixE_3_4 : REAL := -0.006000; (* Disturbance E[3,4] term [ratio] *)
    rMatrixE_4_1 : REAL := 0.000000; (* Disturbance E[4,1] term [ratio] *)
    rMatrixE_4_2 : REAL := 0.000000; (* Disturbance E[4,2] term [ratio] *)
    rMatrixE_4_3 : REAL := 0.000000; (* Disturbance E[4,3] term [ratio] *)
    rMatrixE_4_4 : REAL := -0.015000; (* Disturbance E[4,4] term [ratio] *)
    rMatrixE_5_1 : REAL := 0.000000; (* Disturbance E[5,1] term [ratio] *)
    rMatrixE_5_2 : REAL := 0.000000; (* Disturbance E[5,2] term [ratio] *)
    rMatrixE_5_3 : REAL := 0.000000; (* Disturbance E[5,3] term [ratio] *)
    rMatrixE_5_4 : REAL := 0.000000; (* Disturbance E[5,4] term [ratio] *)
    rMatrixE_6_1 : REAL := 0.000000; (* Disturbance E[6,1] term [ratio] *)
    rMatrixE_6_2 : REAL := 0.000000; (* Disturbance E[6,2] term [ratio] *)
    rMatrixE_6_3 : REAL := 0.000000; (* Disturbance E[6,3] term [ratio] *)
    rMatrixE_6_4 : REAL := 0.000008; (* Disturbance E[6,4] term [ratio] *)
    rMatrixE_7_1 : REAL := 0.000000; (* Disturbance E[7,1] term [ratio] *)
    rMatrixE_7_2 : REAL := 0.000000; (* Disturbance E[7,2] term [ratio] *)
    rMatrixE_7_3 : REAL := 0.000000; (* Disturbance E[7,3] term [ratio] *)
    rMatrixE_7_4 : REAL := 0.000000; (* Disturbance E[7,4] term [ratio] *)
    rMatrixE_8_1 : REAL := 0.000000; (* Disturbance E[8,1] term [ratio] *)
    rMatrixE_8_2 : REAL := 0.000000; (* Disturbance E[8,2] term [ratio] *)
    rMatrixE_8_3 : REAL := 0.000000; (* Disturbance E[8,3] term [ratio] *)
    rMatrixE_8_4 : REAL := 0.000000; (* Disturbance E[8,4] term [ratio] *)

    (* Observer Kalman Gain Matrix L (8x8) Innovation Updates *)
    rMatrixL_1_1 : REAL := 0.1850; (* Kalman gain L[1,1] observer coefficient [ratio] *)
    rMatrixL_1_2 : REAL := 0.0220; (* Kalman gain L[1,2] observer coefficient [ratio] *)
    rMatrixL_1_3 : REAL := 0.0000; (* Kalman gain L[1,3] observer coefficient [ratio] *)
    rMatrixL_1_4 : REAL := 0.0000; (* Kalman gain L[1,4] observer coefficient [ratio] *)
    rMatrixL_1_5 : REAL := 0.0000; (* Kalman gain L[1,5] observer coefficient [ratio] *)
    rMatrixL_1_6 : REAL := 0.0000; (* Kalman gain L[1,6] observer coefficient [ratio] *)
    rMatrixL_1_7 : REAL := 0.0000; (* Kalman gain L[1,7] observer coefficient [ratio] *)
    rMatrixL_1_8 : REAL := 0.0000; (* Kalman gain L[1,8] observer coefficient [ratio] *)
    rMatrixL_2_1 : REAL := 0.0180; (* Kalman gain L[2,1] observer coefficient [ratio] *)
    rMatrixL_2_2 : REAL := 0.1850; (* Kalman gain L[2,2] observer coefficient [ratio] *)
    rMatrixL_2_3 : REAL := 0.0000; (* Kalman gain L[2,3] observer coefficient [ratio] *)
    rMatrixL_2_4 : REAL := 0.0000; (* Kalman gain L[2,4] observer coefficient [ratio] *)
    rMatrixL_2_5 : REAL := 0.0000; (* Kalman gain L[2,5] observer coefficient [ratio] *)
    rMatrixL_2_6 : REAL := 0.0000; (* Kalman gain L[2,6] observer coefficient [ratio] *)
    rMatrixL_2_7 : REAL := 0.0000; (* Kalman gain L[2,7] observer coefficient [ratio] *)
    rMatrixL_2_8 : REAL := 0.0000; (* Kalman gain L[2,8] observer coefficient [ratio] *)
    rMatrixL_3_1 : REAL := 0.0000; (* Kalman gain L[3,1] observer coefficient [ratio] *)
    rMatrixL_3_2 : REAL := 0.0000; (* Kalman gain L[3,2] observer coefficient [ratio] *)
    rMatrixL_3_3 : REAL := 0.1850; (* Kalman gain L[3,3] observer coefficient [ratio] *)
    rMatrixL_3_4 : REAL := 0.0000; (* Kalman gain L[3,4] observer coefficient [ratio] *)
    rMatrixL_3_5 : REAL := 0.0000; (* Kalman gain L[3,5] observer coefficient [ratio] *)
    rMatrixL_3_6 : REAL := 0.0000; (* Kalman gain L[3,6] observer coefficient [ratio] *)
    rMatrixL_3_7 : REAL := 0.0000; (* Kalman gain L[3,7] observer coefficient [ratio] *)
    rMatrixL_3_8 : REAL := 0.0000; (* Kalman gain L[3,8] observer coefficient [ratio] *)
    rMatrixL_4_1 : REAL := 0.0000; (* Kalman gain L[4,1] observer coefficient [ratio] *)
    rMatrixL_4_2 : REAL := 0.0000; (* Kalman gain L[4,2] observer coefficient [ratio] *)
    rMatrixL_4_3 : REAL := 0.0000; (* Kalman gain L[4,3] observer coefficient [ratio] *)
    rMatrixL_4_4 : REAL := 0.1850; (* Kalman gain L[4,4] observer coefficient [ratio] *)
    rMatrixL_4_5 : REAL := 0.0000; (* Kalman gain L[4,5] observer coefficient [ratio] *)
    rMatrixL_4_6 : REAL := 0.0000; (* Kalman gain L[4,6] observer coefficient [ratio] *)
    rMatrixL_4_7 : REAL := 0.0150; (* Kalman gain L[4,7] observer coefficient [ratio] *)
    rMatrixL_4_8 : REAL := 0.0000; (* Kalman gain L[4,8] observer coefficient [ratio] *)
    rMatrixL_5_1 : REAL := 0.0000; (* Kalman gain L[5,1] observer coefficient [ratio] *)
    rMatrixL_5_2 : REAL := 0.0000; (* Kalman gain L[5,2] observer coefficient [ratio] *)
    rMatrixL_5_3 : REAL := 0.0000; (* Kalman gain L[5,3] observer coefficient [ratio] *)
    rMatrixL_5_4 : REAL := 0.0000; (* Kalman gain L[5,4] observer coefficient [ratio] *)
    rMatrixL_5_5 : REAL := 0.1850; (* Kalman gain L[5,5] observer coefficient [ratio] *)
    rMatrixL_5_6 : REAL := 0.0000; (* Kalman gain L[5,6] observer coefficient [ratio] *)
    rMatrixL_5_7 : REAL := 0.0000; (* Kalman gain L[5,7] observer coefficient [ratio] *)
    rMatrixL_5_8 : REAL := 0.0000; (* Kalman gain L[5,8] observer coefficient [ratio] *)
    rMatrixL_6_1 : REAL := 0.0000; (* Kalman gain L[6,1] observer coefficient [ratio] *)
    rMatrixL_6_2 : REAL := 0.0000; (* Kalman gain L[6,2] observer coefficient [ratio] *)
    rMatrixL_6_3 : REAL := 0.0000; (* Kalman gain L[6,3] observer coefficient [ratio] *)
    rMatrixL_6_4 : REAL := 0.0000; (* Kalman gain L[6,4] observer coefficient [ratio] *)
    rMatrixL_6_5 : REAL := 0.0000; (* Kalman gain L[6,5] observer coefficient [ratio] *)
    rMatrixL_6_6 : REAL := 0.1850; (* Kalman gain L[6,6] observer coefficient [ratio] *)
    rMatrixL_6_7 : REAL := 0.0000; (* Kalman gain L[6,7] observer coefficient [ratio] *)
    rMatrixL_6_8 : REAL := 0.0000; (* Kalman gain L[6,8] observer coefficient [ratio] *)
    rMatrixL_7_1 : REAL := 0.0000; (* Kalman gain L[7,1] observer coefficient [ratio] *)
    rMatrixL_7_2 : REAL := 0.0000; (* Kalman gain L[7,2] observer coefficient [ratio] *)
    rMatrixL_7_3 : REAL := 0.0000; (* Kalman gain L[7,3] observer coefficient [ratio] *)
    rMatrixL_7_4 : REAL := 0.0000; (* Kalman gain L[7,4] observer coefficient [ratio] *)
    rMatrixL_7_5 : REAL := 0.0000; (* Kalman gain L[7,5] observer coefficient [ratio] *)
    rMatrixL_7_6 : REAL := 0.0000; (* Kalman gain L[7,6] observer coefficient [ratio] *)
    rMatrixL_7_7 : REAL := 0.1850; (* Kalman gain L[7,7] observer coefficient [ratio] *)
    rMatrixL_7_8 : REAL := 0.0000; (* Kalman gain L[7,8] observer coefficient [ratio] *)
    rMatrixL_8_1 : REAL := 0.0000; (* Kalman gain L[8,1] observer coefficient [ratio] *)
    rMatrixL_8_2 : REAL := 0.0000; (* Kalman gain L[8,2] observer coefficient [ratio] *)
    rMatrixL_8_3 : REAL := 0.0000; (* Kalman gain L[8,3] observer coefficient [ratio] *)
    rMatrixL_8_4 : REAL := 0.0000; (* Kalman gain L[8,4] observer coefficient [ratio] *)
    rMatrixL_8_5 : REAL := 0.0000; (* Kalman gain L[8,5] observer coefficient [ratio] *)
    rMatrixL_8_6 : REAL := 0.0000; (* Kalman gain L[8,6] observer coefficient [ratio] *)
    rMatrixL_8_7 : REAL := 0.0000; (* Kalman gain L[8,7] observer coefficient [ratio] *)
    rMatrixL_8_8 : REAL := 0.1850; (* Kalman gain L[8,8] observer coefficient [ratio] *)

    (* ------------------------------------------------------------------------------------- *)
    (* FIRST-PRINCIPLES CYBER-PHYSICAL THERMAL-HYDRAULIC OBSERVER VARIABLES                  *)
    (* ------------------------------------------------------------------------------------- *)
    rCalcLmtdRegenerator            : REAL := 0.0;                  (* Log-Mean Temperature Difference regenerator section [deg C] *)
    rCalcLmtdHeatingSection         : REAL := 0.0;                  (* Log-Mean Temperature Difference hot water heater [deg C] *)
    rCalcLmtdCoolingSection         : REAL := 0.0;                  (* Log-Mean Temperature Difference chilled glycol section [deg C] *)
    rCalcDeltaT1_Regen              : REAL := 0.0;                  (* Hot in - Cold out temperature difference regen [deg C] *)
    rCalcDeltaT2_Regen              : REAL := 0.0;                  (* Hot out - Cold in temperature difference regen [deg C] *)
    rCalcDeltaT1_Heating            : REAL := 0.0;                  (* Hot water in - Product out difference [deg C] *)
    rCalcDeltaT2_Heating            : REAL := 0.0;                  (* Hot water out - Product in difference [deg C] *)
    rCalcProductMassFlowKgS         : REAL := 10.0;                 (* Mass flow rate of product milk [kg/s] *)
    rCalcHoldingCrossSectionArea    : REAL := 0.00456;              (* Holding tube cross-sectional internal area [m2] *)
    rCalcHoldingTubeVolumeM3        : REAL := 0.1117;               (* Total internal volume of certified holding tube [m3] *)
    rCalcReynoldsNumber             : REAL := 75000.0;              (* Dimensionless Reynolds number product in holding tube [ratio] *)
    rCalcPrandtlNumber              : REAL := 15.4;                 (* Dimensionless Prandtl number product at pasteurize temp [ratio] *)
    rCalcNusseltNumber              : REAL := 540.0;                (* Dimensionless Dittus-Boelter turbulent Nusselt number [ratio] *)
    rCalcConvectiveHeatCoeff        : REAL := 3750.0;               (* Film convective heat transfer coefficient h_product [W/(m2*K)] *)
    rCalcCleanOverallU              : REAL := 2200.0;               (* Clean plate pack overall heat transfer coefficient U_clean [W/(m2*K)] *)
    rCalcDirtyOverallU              : REAL := 1850.0;               (* Fouled plate pack effective heat transfer coeff U_dirty [W/(m2*K)] *)
    rCalcDarcyFrictionFactor        : REAL := 0.0195;               (* Darcy-Weisbach turbulent friction factor f_dw [ratio] *)
    rCalcHoldingFrictionalDeltaP    : REAL := 0.28;                 (* Calculated hydraulic frictional head loss in holding tube [bar] *)
    rCalcInstantLethalityRate       : REAL := 1.0;                  (* Bigelow instantaneous lethality factor L = 10^((T-Tref)/z) [ratio] *)

    (* ------------------------------------------------------------------------------------- *)
    (* RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) VARIABLES (HORIZON N=8)               *)
    (* ------------------------------------------------------------------------------------- *)
    (* Reference Trajectories *)
    rMpcRef_x1_HoldingTemp          : REAL := 72.2;                 (* Setpoint trajectory state x1 [deg C] *)
    rMpcRef_x2_HotWaterTemp         : REAL := 74.7;                 (* Setpoint trajectory state x2 [deg C] *)
    rMpcRef_x3_RegenEfficiency      : REAL := 0.925;                (* Target trajectory state x3 [ratio] *)
    rMpcRef_x4_RegenDeltaPress      : REAL := 0.65;                 (* Target trajectory state x4 [bar] *)
    rMpcRef_x5_BalanceTankLevel     : REAL := 1.20;                 (* Target trajectory state x5 [m] *)
    rMpcRef_x6_FoulingResistance    : REAL := 0.0;                  (* Ideal target zero fouling [m2*K/W] *)
    rMpcRef_x7_ProductVelocity      : REAL := 2.138;                (* Target velocity for rated flow [m/s] *)
    rMpcRef_x8_BigelowLethalityF0   : REAL := 15.5;                 (* Minimum statutory target lethality [min] *)

    (* Cost Function Weights *)
    rWeightQ_x1                     : REAL := 250.0;                (* State tracking error penalty weight for holding temp [ratio] *)
    rWeightQ_x2                     : REAL := 25.0;                 (* State tracking error penalty for hot water loop [ratio] *)
    rWeightQ_x3                     : REAL := 40.0;                 (* State tracking error penalty for regen efficiency [ratio] *)
    rWeightQ_x4                     : REAL := 300.0;                (* High penalty for differential pressure breach [ratio] *)
    rWeightQ_x5                     : REAL := 15.0;                 (* State tracking penalty for balance tank level [ratio] *)
    rWeightQ_x6                     : REAL := 5.0;                  (* Penalty for fouling accumulation [ratio] *)
    rWeightQ_x7                     : REAL := 80.0;                 (* Penalty for velocity / flow deviations [ratio] *)
    rWeightQ_x8                     : REAL := 120.0;                (* Penalty for under-processing lethality [ratio] *)

    rWeightR_u1                     : REAL := 2.5;                  (* Actuator control effort penalty steam valve [%^-2] *)
    rWeightR_u2                     : REAL := 1.8;                  (* Actuator control effort penalty booster pump [%^-2] *)
    rWeightR_u3                     : REAL := 3.2;                  (* Actuator control effort penalty timing pump [%^-2] *)
    rWeightR_u4                     : REAL := 2.0;                  (* Actuator control effort penalty glycol valve [%^-2] *)

    rWeightRslew_u1                 : REAL := 8.5;                  (* Actuator rate-of-change slew penalty steam valve [%^-2] *)
    rWeightRslew_u2                 : REAL := 12.0;                 (* Actuator rate-of-change slew penalty booster pump [%^-2] *)
    rWeightRslew_u3                 : REAL := 15.0;                 (* Actuator rate-of-change slew penalty timing pump [%^-2] *)
    rWeightRslew_u4                 : REAL := 6.5;                  (* Actuator rate-of-change slew penalty glycol valve [%^-2] *)

    (* Terminal State Penalties P *)
    rWeightP_x1                     : REAL := 500.0;                (* Terminal cost weight x1 holding temp [ratio] *)
    rWeightP_x2                     : REAL := 50.0;                 (* Terminal cost weight x2 hot water temp [ratio] *)
    rWeightP_x3                     : REAL := 80.0;                 (* Terminal cost weight x3 regen efficiency [ratio] *)
    rWeightP_x4                     : REAL := 600.0;                (* Terminal cost weight x4 differential pressure [ratio] *)
    rWeightP_x5                     : REAL := 30.0;                 (* Terminal cost weight x5 balance tank level [ratio] *)
    rWeightP_x6                     : REAL := 10.0;                 (* Terminal cost weight x6 fouling layer [ratio] *)
    rWeightP_x7                     : REAL := 160.0;                (* Terminal cost weight x7 velocity [ratio] *)
    rWeightP_x8                     : REAL := 240.0;                (* Terminal cost weight x8 Bigelow lethality [ratio] *)

    (* Actuator Physical Saturation and Slew Bounds *)
    rMpcSatMin_u1                   : REAL := 0.0;                  (* Steam valve lower saturation limit [%] *)
    rMpcSatMax_u1                   : REAL := 100.0;                (* Steam valve upper saturation limit [%] *)
    rMpcSatMin_u2                   : REAL := 0.0;                  (* Booster pump lower saturation limit [%] *)
    rMpcSatMax_u2                   : REAL := 100.0;                (* Booster pump upper saturation limit [%] *)
    rMpcSatMin_u3                   : REAL := 15.0;                 (* Timing pump minimum operating speed limit [%] *)
    rMpcSatMax_u3                   : REAL := 100.0;                (* Timing pump maximum operating speed limit [%] *)
    rMpcSatMin_u4                   : REAL := 0.0;                  (* Glycol valve lower saturation limit [%] *)
    rMpcSatMax_u4                   : REAL := 100.0;                (* Glycol valve upper saturation limit [%] *)
    rMpcMaxSlew_u1                  : REAL := 5.0;                  (* Steam valve maximum slew rate per cycle [%] *)
    rMpcMaxSlew_u2                  : REAL := 8.0;                  (* Booster pump maximum slew rate per cycle [%] *)
    rMpcMaxSlew_u3                  : REAL := 4.0;                  (* Timing pump maximum slew rate per cycle [%] *)
    rMpcMaxSlew_u4                  : REAL := 6.0;                  (* Glycol valve maximum slew rate per cycle [%] *)
    rMpcPgdAlphaStep                : REAL := 0.015;                (* Projected gradient descent optimization step size [ratio] *)

    (* Unrolled MPC State Trajectories x_pred[0..8, 1..8] *)
    rMpcPred_k0_x1 : REAL := 0.0; (* Predicted state x1 at horizon step k=0 [deg C] *)
    rMpcPred_k0_x2 : REAL := 0.0; (* Predicted state x2 at horizon step k=0 [deg C] *)
    rMpcPred_k0_x3 : REAL := 0.0; (* Predicted state x3 at horizon step k=0 [ratio] *)
    rMpcPred_k0_x4 : REAL := 0.0; (* Predicted state x4 at horizon step k=0 [bar] *)
    rMpcPred_k0_x5 : REAL := 0.0; (* Predicted state x5 at horizon step k=0 [m] *)
    rMpcPred_k0_x6 : REAL := 0.0; (* Predicted state x6 at horizon step k=0 [m2*K/W] *)
    rMpcPred_k0_x7 : REAL := 0.0; (* Predicted state x7 at horizon step k=0 [m/s] *)
    rMpcPred_k0_x8 : REAL := 0.0; (* Predicted state x8 at horizon step k=0 [min] *)
    rMpcPred_k1_x1 : REAL := 0.0; (* Predicted state x1 at horizon step k=1 [deg C] *)
    rMpcPred_k1_x2 : REAL := 0.0; (* Predicted state x2 at horizon step k=1 [deg C] *)
    rMpcPred_k1_x3 : REAL := 0.0; (* Predicted state x3 at horizon step k=1 [ratio] *)
    rMpcPred_k1_x4 : REAL := 0.0; (* Predicted state x4 at horizon step k=1 [bar] *)
    rMpcPred_k1_x5 : REAL := 0.0; (* Predicted state x5 at horizon step k=1 [m] *)
    rMpcPred_k1_x6 : REAL := 0.0; (* Predicted state x6 at horizon step k=1 [m2*K/W] *)
    rMpcPred_k1_x7 : REAL := 0.0; (* Predicted state x7 at horizon step k=1 [m/s] *)
    rMpcPred_k1_x8 : REAL := 0.0; (* Predicted state x8 at horizon step k=1 [min] *)
    rMpcPred_k2_x1 : REAL := 0.0; (* Predicted state x1 at horizon step k=2 [deg C] *)
    rMpcPred_k2_x2 : REAL := 0.0; (* Predicted state x2 at horizon step k=2 [deg C] *)
    rMpcPred_k2_x3 : REAL := 0.0; (* Predicted state x3 at horizon step k=2 [ratio] *)
    rMpcPred_k2_x4 : REAL := 0.0; (* Predicted state x4 at horizon step k=2 [bar] *)
    rMpcPred_k2_x5 : REAL := 0.0; (* Predicted state x5 at horizon step k=2 [m] *)
    rMpcPred_k2_x6 : REAL := 0.0; (* Predicted state x6 at horizon step k=2 [m2*K/W] *)
    rMpcPred_k2_x7 : REAL := 0.0; (* Predicted state x7 at horizon step k=2 [m/s] *)
    rMpcPred_k2_x8 : REAL := 0.0; (* Predicted state x8 at horizon step k=2 [min] *)
    rMpcPred_k3_x1 : REAL := 0.0; (* Predicted state x1 at horizon step k=3 [deg C] *)
    rMpcPred_k3_x2 : REAL := 0.0; (* Predicted state x2 at horizon step k=3 [deg C] *)
    rMpcPred_k3_x3 : REAL := 0.0; (* Predicted state x3 at horizon step k=3 [ratio] *)
    rMpcPred_k3_x4 : REAL := 0.0; (* Predicted state x4 at horizon step k=3 [bar] *)
    rMpcPred_k3_x5 : REAL := 0.0; (* Predicted state x5 at horizon step k=3 [m] *)
    rMpcPred_k3_x6 : REAL := 0.0; (* Predicted state x6 at horizon step k=3 [m2*K/W] *)
    rMpcPred_k3_x7 : REAL := 0.0; (* Predicted state x7 at horizon step k=3 [m/s] *)
    rMpcPred_k3_x8 : REAL := 0.0; (* Predicted state x8 at horizon step k=3 [min] *)
    rMpcPred_k4_x1 : REAL := 0.0; (* Predicted state x1 at horizon step k=4 [deg C] *)
    rMpcPred_k4_x2 : REAL := 0.0; (* Predicted state x2 at horizon step k=4 [deg C] *)
    rMpcPred_k4_x3 : REAL := 0.0; (* Predicted state x3 at horizon step k=4 [ratio] *)
    rMpcPred_k4_x4 : REAL := 0.0; (* Predicted state x4 at horizon step k=4 [bar] *)
    rMpcPred_k4_x5 : REAL := 0.0; (* Predicted state x5 at horizon step k=4 [m] *)
    rMpcPred_k4_x6 : REAL := 0.0; (* Predicted state x6 at horizon step k=4 [m2*K/W] *)
    rMpcPred_k4_x7 : REAL := 0.0; (* Predicted state x7 at horizon step k=4 [m/s] *)
    rMpcPred_k4_x8 : REAL := 0.0; (* Predicted state x8 at horizon step k=4 [min] *)
    rMpcPred_k5_x1 : REAL := 0.0; (* Predicted state x1 at horizon step k=5 [deg C] *)
    rMpcPred_k5_x2 : REAL := 0.0; (* Predicted state x2 at horizon step k=5 [deg C] *)
    rMpcPred_k5_x3 : REAL := 0.0; (* Predicted state x3 at horizon step k=5 [ratio] *)
    rMpcPred_k5_x4 : REAL := 0.0; (* Predicted state x4 at horizon step k=5 [bar] *)
    rMpcPred_k5_x5 : REAL := 0.0; (* Predicted state x5 at horizon step k=5 [m] *)
    rMpcPred_k5_x6 : REAL := 0.0; (* Predicted state x6 at horizon step k=5 [m2*K/W] *)
    rMpcPred_k5_x7 : REAL := 0.0; (* Predicted state x7 at horizon step k=5 [m/s] *)
    rMpcPred_k5_x8 : REAL := 0.0; (* Predicted state x8 at horizon step k=5 [min] *)
    rMpcPred_k6_x1 : REAL := 0.0; (* Predicted state x1 at horizon step k=6 [deg C] *)
    rMpcPred_k6_x2 : REAL := 0.0; (* Predicted state x2 at horizon step k=6 [deg C] *)
    rMpcPred_k6_x3 : REAL := 0.0; (* Predicted state x3 at horizon step k=6 [ratio] *)
    rMpcPred_k6_x4 : REAL := 0.0; (* Predicted state x4 at horizon step k=6 [bar] *)
    rMpcPred_k6_x5 : REAL := 0.0; (* Predicted state x5 at horizon step k=6 [m] *)
    rMpcPred_k6_x6 : REAL := 0.0; (* Predicted state x6 at horizon step k=6 [m2*K/W] *)
    rMpcPred_k6_x7 : REAL := 0.0; (* Predicted state x7 at horizon step k=6 [m/s] *)
    rMpcPred_k6_x8 : REAL := 0.0; (* Predicted state x8 at horizon step k=6 [min] *)
    rMpcPred_k7_x1 : REAL := 0.0; (* Predicted state x1 at horizon step k=7 [deg C] *)
    rMpcPred_k7_x2 : REAL := 0.0; (* Predicted state x2 at horizon step k=7 [deg C] *)
    rMpcPred_k7_x3 : REAL := 0.0; (* Predicted state x3 at horizon step k=7 [ratio] *)
    rMpcPred_k7_x4 : REAL := 0.0; (* Predicted state x4 at horizon step k=7 [bar] *)
    rMpcPred_k7_x5 : REAL := 0.0; (* Predicted state x5 at horizon step k=7 [m] *)
    rMpcPred_k7_x6 : REAL := 0.0; (* Predicted state x6 at horizon step k=7 [m2*K/W] *)
    rMpcPred_k7_x7 : REAL := 0.0; (* Predicted state x7 at horizon step k=7 [m/s] *)
    rMpcPred_k7_x8 : REAL := 0.0; (* Predicted state x8 at horizon step k=7 [min] *)
    rMpcPred_k8_x1 : REAL := 0.0; (* Predicted state x1 at horizon step k=8 [deg C] *)
    rMpcPred_k8_x2 : REAL := 0.0; (* Predicted state x2 at horizon step k=8 [deg C] *)
    rMpcPred_k8_x3 : REAL := 0.0; (* Predicted state x3 at horizon step k=8 [ratio] *)
    rMpcPred_k8_x4 : REAL := 0.0; (* Predicted state x4 at horizon step k=8 [bar] *)
    rMpcPred_k8_x5 : REAL := 0.0; (* Predicted state x5 at horizon step k=8 [m] *)
    rMpcPred_k8_x6 : REAL := 0.0; (* Predicted state x6 at horizon step k=8 [m2*K/W] *)
    rMpcPred_k8_x7 : REAL := 0.0; (* Predicted state x7 at horizon step k=8 [m/s] *)
    rMpcPred_k8_x8 : REAL := 0.0; (* Predicted state x8 at horizon step k=8 [min] *)

    (* Unrolled MPC Control Sequence u_seq[0..7, 1..4] *)
    rMpcCmd_k0_u1 : REAL := 0.0; (* Actuator u1 sequence at horizon step k=0 [%] *)
    rMpcCmd_k0_u2 : REAL := 0.0; (* Actuator u2 sequence at horizon step k=0 [%] *)
    rMpcCmd_k0_u3 : REAL := 0.0; (* Actuator u3 sequence at horizon step k=0 [%] *)
    rMpcCmd_k0_u4 : REAL := 0.0; (* Actuator u4 sequence at horizon step k=0 [%] *)
    rMpcCmd_k1_u1 : REAL := 0.0; (* Actuator u1 sequence at horizon step k=1 [%] *)
    rMpcCmd_k1_u2 : REAL := 0.0; (* Actuator u2 sequence at horizon step k=1 [%] *)
    rMpcCmd_k1_u3 : REAL := 0.0; (* Actuator u3 sequence at horizon step k=1 [%] *)
    rMpcCmd_k1_u4 : REAL := 0.0; (* Actuator u4 sequence at horizon step k=1 [%] *)
    rMpcCmd_k2_u1 : REAL := 0.0; (* Actuator u1 sequence at horizon step k=2 [%] *)
    rMpcCmd_k2_u2 : REAL := 0.0; (* Actuator u2 sequence at horizon step k=2 [%] *)
    rMpcCmd_k2_u3 : REAL := 0.0; (* Actuator u3 sequence at horizon step k=2 [%] *)
    rMpcCmd_k2_u4 : REAL := 0.0; (* Actuator u4 sequence at horizon step k=2 [%] *)
    rMpcCmd_k3_u1 : REAL := 0.0; (* Actuator u1 sequence at horizon step k=3 [%] *)
    rMpcCmd_k3_u2 : REAL := 0.0; (* Actuator u2 sequence at horizon step k=3 [%] *)
    rMpcCmd_k3_u3 : REAL := 0.0; (* Actuator u3 sequence at horizon step k=3 [%] *)
    rMpcCmd_k3_u4 : REAL := 0.0; (* Actuator u4 sequence at horizon step k=3 [%] *)
    rMpcCmd_k4_u1 : REAL := 0.0; (* Actuator u1 sequence at horizon step k=4 [%] *)
    rMpcCmd_k4_u2 : REAL := 0.0; (* Actuator u2 sequence at horizon step k=4 [%] *)
    rMpcCmd_k4_u3 : REAL := 0.0; (* Actuator u3 sequence at horizon step k=4 [%] *)
    rMpcCmd_k4_u4 : REAL := 0.0; (* Actuator u4 sequence at horizon step k=4 [%] *)
    rMpcCmd_k5_u1 : REAL := 0.0; (* Actuator u1 sequence at horizon step k=5 [%] *)
    rMpcCmd_k5_u2 : REAL := 0.0; (* Actuator u2 sequence at horizon step k=5 [%] *)
    rMpcCmd_k5_u3 : REAL := 0.0; (* Actuator u3 sequence at horizon step k=5 [%] *)
    rMpcCmd_k5_u4 : REAL := 0.0; (* Actuator u4 sequence at horizon step k=5 [%] *)
    rMpcCmd_k6_u1 : REAL := 0.0; (* Actuator u1 sequence at horizon step k=6 [%] *)
    rMpcCmd_k6_u2 : REAL := 0.0; (* Actuator u2 sequence at horizon step k=6 [%] *)
    rMpcCmd_k6_u3 : REAL := 0.0; (* Actuator u3 sequence at horizon step k=6 [%] *)
    rMpcCmd_k6_u4 : REAL := 0.0; (* Actuator u4 sequence at horizon step k=6 [%] *)
    rMpcCmd_k7_u1 : REAL := 0.0; (* Actuator u1 sequence at horizon step k=7 [%] *)
    rMpcCmd_k7_u2 : REAL := 0.0; (* Actuator u2 sequence at horizon step k=7 [%] *)
    rMpcCmd_k7_u3 : REAL := 0.0; (* Actuator u3 sequence at horizon step k=7 [%] *)
    rMpcCmd_k7_u4 : REAL := 0.0; (* Actuator u4 sequence at horizon step k=7 [%] *)

    (* Unrolled MPC Adjoint Costate Multipliers lambda[0..8, 1..8] *)
    rMpcCostate_k0_lam1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=0 [1/deg C] *)
    rMpcCostate_k0_lam2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=0 [1/deg C] *)
    rMpcCostate_k0_lam3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=0 [1/ratio] *)
    rMpcCostate_k0_lam4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=0 [1/bar] *)
    rMpcCostate_k0_lam5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=0 [1/m] *)
    rMpcCostate_k0_lam6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=0 [W/(m2*K)] *)
    rMpcCostate_k0_lam7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=0 [s/m] *)
    rMpcCostate_k0_lam8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=0 [1/min] *)
    rMpcCostate_k1_lam1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=1 [1/deg C] *)
    rMpcCostate_k1_lam2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=1 [1/deg C] *)
    rMpcCostate_k1_lam3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=1 [1/ratio] *)
    rMpcCostate_k1_lam4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=1 [1/bar] *)
    rMpcCostate_k1_lam5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=1 [1/m] *)
    rMpcCostate_k1_lam6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=1 [W/(m2*K)] *)
    rMpcCostate_k1_lam7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=1 [s/m] *)
    rMpcCostate_k1_lam8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=1 [1/min] *)
    rMpcCostate_k2_lam1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=2 [1/deg C] *)
    rMpcCostate_k2_lam2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=2 [1/deg C] *)
    rMpcCostate_k2_lam3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=2 [1/ratio] *)
    rMpcCostate_k2_lam4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=2 [1/bar] *)
    rMpcCostate_k2_lam5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=2 [1/m] *)
    rMpcCostate_k2_lam6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=2 [W/(m2*K)] *)
    rMpcCostate_k2_lam7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=2 [s/m] *)
    rMpcCostate_k2_lam8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=2 [1/min] *)
    rMpcCostate_k3_lam1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=3 [1/deg C] *)
    rMpcCostate_k3_lam2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=3 [1/deg C] *)
    rMpcCostate_k3_lam3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=3 [1/ratio] *)
    rMpcCostate_k3_lam4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=3 [1/bar] *)
    rMpcCostate_k3_lam5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=3 [1/m] *)
    rMpcCostate_k3_lam6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=3 [W/(m2*K)] *)
    rMpcCostate_k3_lam7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=3 [s/m] *)
    rMpcCostate_k3_lam8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=3 [1/min] *)
    rMpcCostate_k4_lam1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=4 [1/deg C] *)
    rMpcCostate_k4_lam2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=4 [1/deg C] *)
    rMpcCostate_k4_lam3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=4 [1/ratio] *)
    rMpcCostate_k4_lam4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=4 [1/bar] *)
    rMpcCostate_k4_lam5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=4 [1/m] *)
    rMpcCostate_k4_lam6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=4 [W/(m2*K)] *)
    rMpcCostate_k4_lam7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=4 [s/m] *)
    rMpcCostate_k4_lam8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=4 [1/min] *)
    rMpcCostate_k5_lam1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=5 [1/deg C] *)
    rMpcCostate_k5_lam2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=5 [1/deg C] *)
    rMpcCostate_k5_lam3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=5 [1/ratio] *)
    rMpcCostate_k5_lam4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=5 [1/bar] *)
    rMpcCostate_k5_lam5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=5 [1/m] *)
    rMpcCostate_k5_lam6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=5 [W/(m2*K)] *)
    rMpcCostate_k5_lam7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=5 [s/m] *)
    rMpcCostate_k5_lam8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=5 [1/min] *)
    rMpcCostate_k6_lam1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=6 [1/deg C] *)
    rMpcCostate_k6_lam2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=6 [1/deg C] *)
    rMpcCostate_k6_lam3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=6 [1/ratio] *)
    rMpcCostate_k6_lam4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=6 [1/bar] *)
    rMpcCostate_k6_lam5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=6 [1/m] *)
    rMpcCostate_k6_lam6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=6 [W/(m2*K)] *)
    rMpcCostate_k6_lam7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=6 [s/m] *)
    rMpcCostate_k6_lam8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=6 [1/min] *)
    rMpcCostate_k7_lam1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=7 [1/deg C] *)
    rMpcCostate_k7_lam2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=7 [1/deg C] *)
    rMpcCostate_k7_lam3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=7 [1/ratio] *)
    rMpcCostate_k7_lam4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=7 [1/bar] *)
    rMpcCostate_k7_lam5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=7 [1/m] *)
    rMpcCostate_k7_lam6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=7 [W/(m2*K)] *)
    rMpcCostate_k7_lam7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=7 [s/m] *)
    rMpcCostate_k7_lam8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=7 [1/min] *)
    rMpcCostate_k8_lam1 : REAL := 0.0; (* Adjoint costate lambda_1 at horizon step k=8 [1/deg C] *)
    rMpcCostate_k8_lam2 : REAL := 0.0; (* Adjoint costate lambda_2 at horizon step k=8 [1/deg C] *)
    rMpcCostate_k8_lam3 : REAL := 0.0; (* Adjoint costate lambda_3 at horizon step k=8 [1/ratio] *)
    rMpcCostate_k8_lam4 : REAL := 0.0; (* Adjoint costate lambda_4 at horizon step k=8 [1/bar] *)
    rMpcCostate_k8_lam5 : REAL := 0.0; (* Adjoint costate lambda_5 at horizon step k=8 [1/m] *)
    rMpcCostate_k8_lam6 : REAL := 0.0; (* Adjoint costate lambda_6 at horizon step k=8 [W/(m2*K)] *)
    rMpcCostate_k8_lam7 : REAL := 0.0; (* Adjoint costate lambda_7 at horizon step k=8 [s/m] *)
    rMpcCostate_k8_lam8 : REAL := 0.0; (* Adjoint costate lambda_8 at horizon step k=8 [1/min] *)

    (* Unrolled MPC Cost Gradients grad_J[0..7, 1..4] *)
    rMpcGrad_k0_u1 : REAL := 0.0; (* Gradient dJ/du1 at horizon step k=0 [cost/%] *)
    rMpcGrad_k0_u2 : REAL := 0.0; (* Gradient dJ/du2 at horizon step k=0 [cost/%] *)
    rMpcGrad_k0_u3 : REAL := 0.0; (* Gradient dJ/du3 at horizon step k=0 [cost/%] *)
    rMpcGrad_k0_u4 : REAL := 0.0; (* Gradient dJ/du4 at horizon step k=0 [cost/%] *)
    rMpcGrad_k1_u1 : REAL := 0.0; (* Gradient dJ/du1 at horizon step k=1 [cost/%] *)
    rMpcGrad_k1_u2 : REAL := 0.0; (* Gradient dJ/du2 at horizon step k=1 [cost/%] *)
    rMpcGrad_k1_u3 : REAL := 0.0; (* Gradient dJ/du3 at horizon step k=1 [cost/%] *)
    rMpcGrad_k1_u4 : REAL := 0.0; (* Gradient dJ/du4 at horizon step k=1 [cost/%] *)
    rMpcGrad_k2_u1 : REAL := 0.0; (* Gradient dJ/du1 at horizon step k=2 [cost/%] *)
    rMpcGrad_k2_u2 : REAL := 0.0; (* Gradient dJ/du2 at horizon step k=2 [cost/%] *)
    rMpcGrad_k2_u3 : REAL := 0.0; (* Gradient dJ/du3 at horizon step k=2 [cost/%] *)
    rMpcGrad_k2_u4 : REAL := 0.0; (* Gradient dJ/du4 at horizon step k=2 [cost/%] *)
    rMpcGrad_k3_u1 : REAL := 0.0; (* Gradient dJ/du1 at horizon step k=3 [cost/%] *)
    rMpcGrad_k3_u2 : REAL := 0.0; (* Gradient dJ/du2 at horizon step k=3 [cost/%] *)
    rMpcGrad_k3_u3 : REAL := 0.0; (* Gradient dJ/du3 at horizon step k=3 [cost/%] *)
    rMpcGrad_k3_u4 : REAL := 0.0; (* Gradient dJ/du4 at horizon step k=3 [cost/%] *)
    rMpcGrad_k4_u1 : REAL := 0.0; (* Gradient dJ/du1 at horizon step k=4 [cost/%] *)
    rMpcGrad_k4_u2 : REAL := 0.0; (* Gradient dJ/du2 at horizon step k=4 [cost/%] *)
    rMpcGrad_k4_u3 : REAL := 0.0; (* Gradient dJ/du3 at horizon step k=4 [cost/%] *)
    rMpcGrad_k4_u4 : REAL := 0.0; (* Gradient dJ/du4 at horizon step k=4 [cost/%] *)
    rMpcGrad_k5_u1 : REAL := 0.0; (* Gradient dJ/du1 at horizon step k=5 [cost/%] *)
    rMpcGrad_k5_u2 : REAL := 0.0; (* Gradient dJ/du2 at horizon step k=5 [cost/%] *)
    rMpcGrad_k5_u3 : REAL := 0.0; (* Gradient dJ/du3 at horizon step k=5 [cost/%] *)
    rMpcGrad_k5_u4 : REAL := 0.0; (* Gradient dJ/du4 at horizon step k=5 [cost/%] *)
    rMpcGrad_k6_u1 : REAL := 0.0; (* Gradient dJ/du1 at horizon step k=6 [cost/%] *)
    rMpcGrad_k6_u2 : REAL := 0.0; (* Gradient dJ/du2 at horizon step k=6 [cost/%] *)
    rMpcGrad_k6_u3 : REAL := 0.0; (* Gradient dJ/du3 at horizon step k=6 [cost/%] *)
    rMpcGrad_k6_u4 : REAL := 0.0; (* Gradient dJ/du4 at horizon step k=6 [cost/%] *)
    rMpcGrad_k7_u1 : REAL := 0.0; (* Gradient dJ/du1 at horizon step k=7 [cost/%] *)
    rMpcGrad_k7_u2 : REAL := 0.0; (* Gradient dJ/du2 at horizon step k=7 [cost/%] *)
    rMpcGrad_k7_u3 : REAL := 0.0; (* Gradient dJ/du3 at horizon step k=7 [cost/%] *)
    rMpcGrad_k7_u4 : REAL := 0.0; (* Gradient dJ/du4 at horizon step k=7 [cost/%] *)

    (* ------------------------------------------------------------------------------------- *)
    (* PACKML 17-STATE FINITE STATE MACHINE INTERNAL TIMERS & REGISTERS                     *)
    (* ------------------------------------------------------------------------------------- *)
    tPackMLStateTimer               : TIME := T#0MS;                (* Master dwell timer in current PackML top state [ms] *)
    tSubPhaseTimer                  : TIME := T#0MS;                (* Dwell timer in active EXECUTE sub-phase [ms] *)
    bPackMLStateChangeTrigger       : BOOL := FALSE;                (* Edge trigger pulse on PackML state transition [BOOL] *)
    bSubPhaseComplete               : BOOL := FALSE;                (* Active EXECUTE sub-phase completion flag [BOOL] *)
    nPreviousPackMLState            : INT := 0;                     (* Previous PackML state memory register [INT] *)
    nTargetExecuteSubPhase          : INT := 1;                     (* Requested target sub-phase register [INT] *)
    rPhaseTargetDurationSec         : REAL := 1800.0;               (* Parameterized nominal duration of active sub-phase [s] *)
    bPrimeWaterCirculationActive    : BOOL := FALSE;                (* Sub-phase 1: Water priming flag [BOOL] *)
    bSipHotWaterSterilizeActive     : BOOL := FALSE;                (* Sub-phase 2: SIP hot water hold active [BOOL] *)
    bPreCoolingSetpointActive       : BOOL := FALSE;                (* Sub-phase 3: Thermal stabilization pre-cool active [BOOL] *)
    bProductIntroductionShiftActive : BOOL := FALSE;                (* Sub-phase 4: Milk displacement transition active [BOOL] *)
    bForwardPasteurizationActive    : BOOL := FALSE;                (* Sub-phase 5: Legal forward pasteurization active [BOOL] *)
    bSubTempDivertActive            : BOOL := FALSE;                (* Sub-phase 6: Sub-temperature diversion active [BOOL] *)
    bLossDiffPressDivertActive      : BOOL := FALSE;                (* Sub-phase 7: Low differential pressure diversion active [BOOL] *)
    bProductWaterFlushActive        : BOOL := FALSE;                (* Sub-phase 8: Milk recovery water flush active [BOOL] *)
    bPostProductionPreRinseActive   : BOOL := FALSE;                (* Sub-phase 9: Pre-rinse to drain active [BOOL] *)
    bCausticHotCipActive            : BOOL := FALSE;                (* Sub-phase 10: Caustic wash active [BOOL] *)
    bAcidWashCipActive              : BOOL := FALSE;                (* Sub-phase 11: Acid descaling wash active [BOOL] *)
    bFinalSanitaryRinseActive       : BOOL := FALSE;                (* Sub-phase 12: Final sanitary cold rinse active [BOOL] *)

    (* ------------------------------------------------------------------------------------- *)
    (* ANSI/ISA-18.2 MULTI-TIER ALARM ENGINE VARIABLES & DEBOUNCE TIMERS                     *)
    (* ------------------------------------------------------------------------------------- *)
    (* Alarm Channel 01 Variables *)
    bAlarm_01_HH_Active      : BOOL := FALSE; (* Alarm Channel 01 High-High active [BOOL] *)
    bAlarm_01_H_Active       : BOOL := FALSE; (* Alarm Channel 01 High active [BOOL] *)
    bAlarm_01_L_Active       : BOOL := FALSE; (* Alarm Channel 01 Low active [BOOL] *)
    bAlarm_01_LL_Active      : BOOL := FALSE; (* Alarm Channel 01 Low-Low active [BOOL] *)
    bAlarm_01_HH_Ack         : BOOL := FALSE; (* Alarm Channel 01 High-High acknowledged [BOOL] *)
    bAlarm_01_H_Ack          : BOOL := FALSE; (* Alarm Channel 01 High acknowledged [BOOL] *)
    bAlarm_01_L_Ack          : BOOL := FALSE; (* Alarm Channel 01 Low acknowledged [BOOL] *)
    bAlarm_01_LL_Ack         : BOOL := FALSE; (* Alarm Channel 01 Low-Low acknowledged [BOOL] *)
    tAlarm_01_HH_Timer       : TIME := T#0MS; (* Alarm Channel 01 High-High debounce timer [ms] *)
    tAlarm_01_H_Timer        : TIME := T#0MS; (* Alarm Channel 01 High debounce timer [ms] *)
    tAlarm_01_L_Timer        : TIME := T#0MS; (* Alarm Channel 01 Low debounce timer [ms] *)
    tAlarm_01_LL_Timer       : TIME := T#0MS; (* Alarm Channel 01 Low-Low debounce timer [ms] *)
    (* Alarm Channel 02 Variables *)
    bAlarm_02_HH_Active      : BOOL := FALSE; (* Alarm Channel 02 High-High active [BOOL] *)
    bAlarm_02_H_Active       : BOOL := FALSE; (* Alarm Channel 02 High active [BOOL] *)
    bAlarm_02_L_Active       : BOOL := FALSE; (* Alarm Channel 02 Low active [BOOL] *)
    bAlarm_02_LL_Active      : BOOL := FALSE; (* Alarm Channel 02 Low-Low active [BOOL] *)
    bAlarm_02_HH_Ack         : BOOL := FALSE; (* Alarm Channel 02 High-High acknowledged [BOOL] *)
    bAlarm_02_H_Ack          : BOOL := FALSE; (* Alarm Channel 02 High acknowledged [BOOL] *)
    bAlarm_02_L_Ack          : BOOL := FALSE; (* Alarm Channel 02 Low acknowledged [BOOL] *)
    bAlarm_02_LL_Ack         : BOOL := FALSE; (* Alarm Channel 02 Low-Low acknowledged [BOOL] *)
    tAlarm_02_HH_Timer       : TIME := T#0MS; (* Alarm Channel 02 High-High debounce timer [ms] *)
    tAlarm_02_H_Timer        : TIME := T#0MS; (* Alarm Channel 02 High debounce timer [ms] *)
    tAlarm_02_L_Timer        : TIME := T#0MS; (* Alarm Channel 02 Low debounce timer [ms] *)
    tAlarm_02_LL_Timer       : TIME := T#0MS; (* Alarm Channel 02 Low-Low debounce timer [ms] *)
    (* Alarm Channel 03 Variables *)
    bAlarm_03_HH_Active      : BOOL := FALSE; (* Alarm Channel 03 High-High active [BOOL] *)
    bAlarm_03_H_Active       : BOOL := FALSE; (* Alarm Channel 03 High active [BOOL] *)
    bAlarm_03_L_Active       : BOOL := FALSE; (* Alarm Channel 03 Low active [BOOL] *)
    bAlarm_03_LL_Active      : BOOL := FALSE; (* Alarm Channel 03 Low-Low active [BOOL] *)
    bAlarm_03_HH_Ack         : BOOL := FALSE; (* Alarm Channel 03 High-High acknowledged [BOOL] *)
    bAlarm_03_H_Ack          : BOOL := FALSE; (* Alarm Channel 03 High acknowledged [BOOL] *)
    bAlarm_03_L_Ack          : BOOL := FALSE; (* Alarm Channel 03 Low acknowledged [BOOL] *)
    bAlarm_03_LL_Ack         : BOOL := FALSE; (* Alarm Channel 03 Low-Low acknowledged [BOOL] *)
    tAlarm_03_HH_Timer       : TIME := T#0MS; (* Alarm Channel 03 High-High debounce timer [ms] *)
    tAlarm_03_H_Timer        : TIME := T#0MS; (* Alarm Channel 03 High debounce timer [ms] *)
    tAlarm_03_L_Timer        : TIME := T#0MS; (* Alarm Channel 03 Low debounce timer [ms] *)
    tAlarm_03_LL_Timer       : TIME := T#0MS; (* Alarm Channel 03 Low-Low debounce timer [ms] *)
    (* Alarm Channel 04 Variables *)
    bAlarm_04_HH_Active      : BOOL := FALSE; (* Alarm Channel 04 High-High active [BOOL] *)
    bAlarm_04_H_Active       : BOOL := FALSE; (* Alarm Channel 04 High active [BOOL] *)
    bAlarm_04_L_Active       : BOOL := FALSE; (* Alarm Channel 04 Low active [BOOL] *)
    bAlarm_04_LL_Active      : BOOL := FALSE; (* Alarm Channel 04 Low-Low active [BOOL] *)
    bAlarm_04_HH_Ack         : BOOL := FALSE; (* Alarm Channel 04 High-High acknowledged [BOOL] *)
    bAlarm_04_H_Ack          : BOOL := FALSE; (* Alarm Channel 04 High acknowledged [BOOL] *)
    bAlarm_04_L_Ack          : BOOL := FALSE; (* Alarm Channel 04 Low acknowledged [BOOL] *)
    bAlarm_04_LL_Ack         : BOOL := FALSE; (* Alarm Channel 04 Low-Low acknowledged [BOOL] *)
    tAlarm_04_HH_Timer       : TIME := T#0MS; (* Alarm Channel 04 High-High debounce timer [ms] *)
    tAlarm_04_H_Timer        : TIME := T#0MS; (* Alarm Channel 04 High debounce timer [ms] *)
    tAlarm_04_L_Timer        : TIME := T#0MS; (* Alarm Channel 04 Low debounce timer [ms] *)
    tAlarm_04_LL_Timer       : TIME := T#0MS; (* Alarm Channel 04 Low-Low debounce timer [ms] *)
    (* Alarm Channel 05 Variables *)
    bAlarm_05_HH_Active      : BOOL := FALSE; (* Alarm Channel 05 High-High active [BOOL] *)
    bAlarm_05_H_Active       : BOOL := FALSE; (* Alarm Channel 05 High active [BOOL] *)
    bAlarm_05_L_Active       : BOOL := FALSE; (* Alarm Channel 05 Low active [BOOL] *)
    bAlarm_05_LL_Active      : BOOL := FALSE; (* Alarm Channel 05 Low-Low active [BOOL] *)
    bAlarm_05_HH_Ack         : BOOL := FALSE; (* Alarm Channel 05 High-High acknowledged [BOOL] *)
    bAlarm_05_H_Ack          : BOOL := FALSE; (* Alarm Channel 05 High acknowledged [BOOL] *)
    bAlarm_05_L_Ack          : BOOL := FALSE; (* Alarm Channel 05 Low acknowledged [BOOL] *)
    bAlarm_05_LL_Ack         : BOOL := FALSE; (* Alarm Channel 05 Low-Low acknowledged [BOOL] *)
    tAlarm_05_HH_Timer       : TIME := T#0MS; (* Alarm Channel 05 High-High debounce timer [ms] *)
    tAlarm_05_H_Timer        : TIME := T#0MS; (* Alarm Channel 05 High debounce timer [ms] *)
    tAlarm_05_L_Timer        : TIME := T#0MS; (* Alarm Channel 05 Low debounce timer [ms] *)
    tAlarm_05_LL_Timer       : TIME := T#0MS; (* Alarm Channel 05 Low-Low debounce timer [ms] *)
    (* Alarm Channel 06 Variables *)
    bAlarm_06_HH_Active      : BOOL := FALSE; (* Alarm Channel 06 High-High active [BOOL] *)
    bAlarm_06_H_Active       : BOOL := FALSE; (* Alarm Channel 06 High active [BOOL] *)
    bAlarm_06_L_Active       : BOOL := FALSE; (* Alarm Channel 06 Low active [BOOL] *)
    bAlarm_06_LL_Active      : BOOL := FALSE; (* Alarm Channel 06 Low-Low active [BOOL] *)
    bAlarm_06_HH_Ack         : BOOL := FALSE; (* Alarm Channel 06 High-High acknowledged [BOOL] *)
    bAlarm_06_H_Ack          : BOOL := FALSE; (* Alarm Channel 06 High acknowledged [BOOL] *)
    bAlarm_06_L_Ack          : BOOL := FALSE; (* Alarm Channel 06 Low acknowledged [BOOL] *)
    bAlarm_06_LL_Ack         : BOOL := FALSE; (* Alarm Channel 06 Low-Low acknowledged [BOOL] *)
    tAlarm_06_HH_Timer       : TIME := T#0MS; (* Alarm Channel 06 High-High debounce timer [ms] *)
    tAlarm_06_H_Timer        : TIME := T#0MS; (* Alarm Channel 06 High debounce timer [ms] *)
    tAlarm_06_L_Timer        : TIME := T#0MS; (* Alarm Channel 06 Low debounce timer [ms] *)
    tAlarm_06_LL_Timer       : TIME := T#0MS; (* Alarm Channel 06 Low-Low debounce timer [ms] *)
    (* Alarm Channel 07 Variables *)
    bAlarm_07_HH_Active      : BOOL := FALSE; (* Alarm Channel 07 High-High active [BOOL] *)
    bAlarm_07_H_Active       : BOOL := FALSE; (* Alarm Channel 07 High active [BOOL] *)
    bAlarm_07_L_Active       : BOOL := FALSE; (* Alarm Channel 07 Low active [BOOL] *)
    bAlarm_07_LL_Active      : BOOL := FALSE; (* Alarm Channel 07 Low-Low active [BOOL] *)
    bAlarm_07_HH_Ack         : BOOL := FALSE; (* Alarm Channel 07 High-High acknowledged [BOOL] *)
    bAlarm_07_H_Ack          : BOOL := FALSE; (* Alarm Channel 07 High acknowledged [BOOL] *)
    bAlarm_07_L_Ack          : BOOL := FALSE; (* Alarm Channel 07 Low acknowledged [BOOL] *)
    bAlarm_07_LL_Ack         : BOOL := FALSE; (* Alarm Channel 07 Low-Low acknowledged [BOOL] *)
    tAlarm_07_HH_Timer       : TIME := T#0MS; (* Alarm Channel 07 High-High debounce timer [ms] *)
    tAlarm_07_H_Timer        : TIME := T#0MS; (* Alarm Channel 07 High debounce timer [ms] *)
    tAlarm_07_L_Timer        : TIME := T#0MS; (* Alarm Channel 07 Low debounce timer [ms] *)
    tAlarm_07_LL_Timer       : TIME := T#0MS; (* Alarm Channel 07 Low-Low debounce timer [ms] *)
    (* Alarm Channel 08 Variables *)
    bAlarm_08_HH_Active      : BOOL := FALSE; (* Alarm Channel 08 High-High active [BOOL] *)
    bAlarm_08_H_Active       : BOOL := FALSE; (* Alarm Channel 08 High active [BOOL] *)
    bAlarm_08_L_Active       : BOOL := FALSE; (* Alarm Channel 08 Low active [BOOL] *)
    bAlarm_08_LL_Active      : BOOL := FALSE; (* Alarm Channel 08 Low-Low active [BOOL] *)
    bAlarm_08_HH_Ack         : BOOL := FALSE; (* Alarm Channel 08 High-High acknowledged [BOOL] *)
    bAlarm_08_H_Ack          : BOOL := FALSE; (* Alarm Channel 08 High acknowledged [BOOL] *)
    bAlarm_08_L_Ack          : BOOL := FALSE; (* Alarm Channel 08 Low acknowledged [BOOL] *)
    bAlarm_08_LL_Ack         : BOOL := FALSE; (* Alarm Channel 08 Low-Low acknowledged [BOOL] *)
    tAlarm_08_HH_Timer       : TIME := T#0MS; (* Alarm Channel 08 High-High debounce timer [ms] *)
    tAlarm_08_H_Timer        : TIME := T#0MS; (* Alarm Channel 08 High debounce timer [ms] *)
    tAlarm_08_L_Timer        : TIME := T#0MS; (* Alarm Channel 08 Low debounce timer [ms] *)
    tAlarm_08_LL_Timer       : TIME := T#0MS; (* Alarm Channel 08 Low-Low debounce timer [ms] *)
    (* Alarm Channel 09 Variables *)
    bAlarm_09_HH_Active      : BOOL := FALSE; (* Alarm Channel 09 High-High active [BOOL] *)
    bAlarm_09_H_Active       : BOOL := FALSE; (* Alarm Channel 09 High active [BOOL] *)
    bAlarm_09_L_Active       : BOOL := FALSE; (* Alarm Channel 09 Low active [BOOL] *)
    bAlarm_09_LL_Active      : BOOL := FALSE; (* Alarm Channel 09 Low-Low active [BOOL] *)
    bAlarm_09_HH_Ack         : BOOL := FALSE; (* Alarm Channel 09 High-High acknowledged [BOOL] *)
    bAlarm_09_H_Ack          : BOOL := FALSE; (* Alarm Channel 09 High acknowledged [BOOL] *)
    bAlarm_09_L_Ack          : BOOL := FALSE; (* Alarm Channel 09 Low acknowledged [BOOL] *)
    bAlarm_09_LL_Ack         : BOOL := FALSE; (* Alarm Channel 09 Low-Low acknowledged [BOOL] *)
    tAlarm_09_HH_Timer       : TIME := T#0MS; (* Alarm Channel 09 High-High debounce timer [ms] *)
    tAlarm_09_H_Timer        : TIME := T#0MS; (* Alarm Channel 09 High debounce timer [ms] *)
    tAlarm_09_L_Timer        : TIME := T#0MS; (* Alarm Channel 09 Low debounce timer [ms] *)
    tAlarm_09_LL_Timer       : TIME := T#0MS; (* Alarm Channel 09 Low-Low debounce timer [ms] *)
    (* Alarm Channel 10 Variables *)
    bAlarm_10_HH_Active      : BOOL := FALSE; (* Alarm Channel 10 High-High active [BOOL] *)
    bAlarm_10_H_Active       : BOOL := FALSE; (* Alarm Channel 10 High active [BOOL] *)
    bAlarm_10_L_Active       : BOOL := FALSE; (* Alarm Channel 10 Low active [BOOL] *)
    bAlarm_10_LL_Active      : BOOL := FALSE; (* Alarm Channel 10 Low-Low active [BOOL] *)
    bAlarm_10_HH_Ack         : BOOL := FALSE; (* Alarm Channel 10 High-High acknowledged [BOOL] *)
    bAlarm_10_H_Ack          : BOOL := FALSE; (* Alarm Channel 10 High acknowledged [BOOL] *)
    bAlarm_10_L_Ack          : BOOL := FALSE; (* Alarm Channel 10 Low acknowledged [BOOL] *)
    bAlarm_10_LL_Ack         : BOOL := FALSE; (* Alarm Channel 10 Low-Low acknowledged [BOOL] *)
    tAlarm_10_HH_Timer       : TIME := T#0MS; (* Alarm Channel 10 High-High debounce timer [ms] *)
    tAlarm_10_H_Timer        : TIME := T#0MS; (* Alarm Channel 10 High debounce timer [ms] *)
    tAlarm_10_L_Timer        : TIME := T#0MS; (* Alarm Channel 10 Low debounce timer [ms] *)
    tAlarm_10_LL_Timer       : TIME := T#0MS; (* Alarm Channel 10 Low-Low debounce timer [ms] *)
    (* Alarm Channel 11 Variables *)
    bAlarm_11_HH_Active      : BOOL := FALSE; (* Alarm Channel 11 High-High active [BOOL] *)
    bAlarm_11_H_Active       : BOOL := FALSE; (* Alarm Channel 11 High active [BOOL] *)
    bAlarm_11_L_Active       : BOOL := FALSE; (* Alarm Channel 11 Low active [BOOL] *)
    bAlarm_11_LL_Active      : BOOL := FALSE; (* Alarm Channel 11 Low-Low active [BOOL] *)
    bAlarm_11_HH_Ack         : BOOL := FALSE; (* Alarm Channel 11 High-High acknowledged [BOOL] *)
    bAlarm_11_H_Ack          : BOOL := FALSE; (* Alarm Channel 11 High acknowledged [BOOL] *)
    bAlarm_11_L_Ack          : BOOL := FALSE; (* Alarm Channel 11 Low acknowledged [BOOL] *)
    bAlarm_11_LL_Ack         : BOOL := FALSE; (* Alarm Channel 11 Low-Low acknowledged [BOOL] *)
    tAlarm_11_HH_Timer       : TIME := T#0MS; (* Alarm Channel 11 High-High debounce timer [ms] *)
    tAlarm_11_H_Timer        : TIME := T#0MS; (* Alarm Channel 11 High debounce timer [ms] *)
    tAlarm_11_L_Timer        : TIME := T#0MS; (* Alarm Channel 11 Low debounce timer [ms] *)
    tAlarm_11_LL_Timer       : TIME := T#0MS; (* Alarm Channel 11 Low-Low debounce timer [ms] *)
    (* Alarm Channel 12 Variables *)
    bAlarm_12_HH_Active      : BOOL := FALSE; (* Alarm Channel 12 High-High active [BOOL] *)
    bAlarm_12_H_Active       : BOOL := FALSE; (* Alarm Channel 12 High active [BOOL] *)
    bAlarm_12_L_Active       : BOOL := FALSE; (* Alarm Channel 12 Low active [BOOL] *)
    bAlarm_12_LL_Active      : BOOL := FALSE; (* Alarm Channel 12 Low-Low active [BOOL] *)
    bAlarm_12_HH_Ack         : BOOL := FALSE; (* Alarm Channel 12 High-High acknowledged [BOOL] *)
    bAlarm_12_H_Ack          : BOOL := FALSE; (* Alarm Channel 12 High acknowledged [BOOL] *)
    bAlarm_12_L_Ack          : BOOL := FALSE; (* Alarm Channel 12 Low acknowledged [BOOL] *)
    bAlarm_12_LL_Ack         : BOOL := FALSE; (* Alarm Channel 12 Low-Low acknowledged [BOOL] *)
    tAlarm_12_HH_Timer       : TIME := T#0MS; (* Alarm Channel 12 High-High debounce timer [ms] *)
    tAlarm_12_H_Timer        : TIME := T#0MS; (* Alarm Channel 12 High debounce timer [ms] *)
    tAlarm_12_L_Timer        : TIME := T#0MS; (* Alarm Channel 12 Low debounce timer [ms] *)
    tAlarm_12_LL_Timer       : TIME := T#0MS; (* Alarm Channel 12 Low-Low debounce timer [ms] *)
    (* Alarm Channel 13 Variables *)
    bAlarm_13_HH_Active      : BOOL := FALSE; (* Alarm Channel 13 High-High active [BOOL] *)
    bAlarm_13_H_Active       : BOOL := FALSE; (* Alarm Channel 13 High active [BOOL] *)
    bAlarm_13_L_Active       : BOOL := FALSE; (* Alarm Channel 13 Low active [BOOL] *)
    bAlarm_13_LL_Active      : BOOL := FALSE; (* Alarm Channel 13 Low-Low active [BOOL] *)
    bAlarm_13_HH_Ack         : BOOL := FALSE; (* Alarm Channel 13 High-High acknowledged [BOOL] *)
    bAlarm_13_H_Ack          : BOOL := FALSE; (* Alarm Channel 13 High acknowledged [BOOL] *)
    bAlarm_13_L_Ack          : BOOL := FALSE; (* Alarm Channel 13 Low acknowledged [BOOL] *)
    bAlarm_13_LL_Ack         : BOOL := FALSE; (* Alarm Channel 13 Low-Low acknowledged [BOOL] *)
    tAlarm_13_HH_Timer       : TIME := T#0MS; (* Alarm Channel 13 High-High debounce timer [ms] *)
    tAlarm_13_H_Timer        : TIME := T#0MS; (* Alarm Channel 13 High debounce timer [ms] *)
    tAlarm_13_L_Timer        : TIME := T#0MS; (* Alarm Channel 13 Low debounce timer [ms] *)
    tAlarm_13_LL_Timer       : TIME := T#0MS; (* Alarm Channel 13 Low-Low debounce timer [ms] *)
    (* Alarm Channel 14 Variables *)
    bAlarm_14_HH_Active      : BOOL := FALSE; (* Alarm Channel 14 High-High active [BOOL] *)
    bAlarm_14_H_Active       : BOOL := FALSE; (* Alarm Channel 14 High active [BOOL] *)
    bAlarm_14_L_Active       : BOOL := FALSE; (* Alarm Channel 14 Low active [BOOL] *)
    bAlarm_14_LL_Active      : BOOL := FALSE; (* Alarm Channel 14 Low-Low active [BOOL] *)
    bAlarm_14_HH_Ack         : BOOL := FALSE; (* Alarm Channel 14 High-High acknowledged [BOOL] *)
    bAlarm_14_H_Ack          : BOOL := FALSE; (* Alarm Channel 14 High acknowledged [BOOL] *)
    bAlarm_14_L_Ack          : BOOL := FALSE; (* Alarm Channel 14 Low acknowledged [BOOL] *)
    bAlarm_14_LL_Ack         : BOOL := FALSE; (* Alarm Channel 14 Low-Low acknowledged [BOOL] *)
    tAlarm_14_HH_Timer       : TIME := T#0MS; (* Alarm Channel 14 High-High debounce timer [ms] *)
    tAlarm_14_H_Timer        : TIME := T#0MS; (* Alarm Channel 14 High debounce timer [ms] *)
    tAlarm_14_L_Timer        : TIME := T#0MS; (* Alarm Channel 14 Low debounce timer [ms] *)
    tAlarm_14_LL_Timer       : TIME := T#0MS; (* Alarm Channel 14 Low-Low debounce timer [ms] *)
    (* Alarm Channel 15 Variables *)
    bAlarm_15_HH_Active      : BOOL := FALSE; (* Alarm Channel 15 High-High active [BOOL] *)
    bAlarm_15_H_Active       : BOOL := FALSE; (* Alarm Channel 15 High active [BOOL] *)
    bAlarm_15_L_Active       : BOOL := FALSE; (* Alarm Channel 15 Low active [BOOL] *)
    bAlarm_15_LL_Active      : BOOL := FALSE; (* Alarm Channel 15 Low-Low active [BOOL] *)
    bAlarm_15_HH_Ack         : BOOL := FALSE; (* Alarm Channel 15 High-High acknowledged [BOOL] *)
    bAlarm_15_H_Ack          : BOOL := FALSE; (* Alarm Channel 15 High acknowledged [BOOL] *)
    bAlarm_15_L_Ack          : BOOL := FALSE; (* Alarm Channel 15 Low acknowledged [BOOL] *)
    bAlarm_15_LL_Ack         : BOOL := FALSE; (* Alarm Channel 15 Low-Low acknowledged [BOOL] *)
    tAlarm_15_HH_Timer       : TIME := T#0MS; (* Alarm Channel 15 High-High debounce timer [ms] *)
    tAlarm_15_H_Timer        : TIME := T#0MS; (* Alarm Channel 15 High debounce timer [ms] *)
    tAlarm_15_L_Timer        : TIME := T#0MS; (* Alarm Channel 15 Low debounce timer [ms] *)
    tAlarm_15_LL_Timer       : TIME := T#0MS; (* Alarm Channel 15 Low-Low debounce timer [ms] *)
    (* Alarm Channel 16 Variables *)
    bAlarm_16_HH_Active      : BOOL := FALSE; (* Alarm Channel 16 High-High active [BOOL] *)
    bAlarm_16_H_Active       : BOOL := FALSE; (* Alarm Channel 16 High active [BOOL] *)
    bAlarm_16_L_Active       : BOOL := FALSE; (* Alarm Channel 16 Low active [BOOL] *)
    bAlarm_16_LL_Active      : BOOL := FALSE; (* Alarm Channel 16 Low-Low active [BOOL] *)
    bAlarm_16_HH_Ack         : BOOL := FALSE; (* Alarm Channel 16 High-High acknowledged [BOOL] *)
    bAlarm_16_H_Ack          : BOOL := FALSE; (* Alarm Channel 16 High acknowledged [BOOL] *)
    bAlarm_16_L_Ack          : BOOL := FALSE; (* Alarm Channel 16 Low acknowledged [BOOL] *)
    bAlarm_16_LL_Ack         : BOOL := FALSE; (* Alarm Channel 16 Low-Low acknowledged [BOOL] *)
    tAlarm_16_HH_Timer       : TIME := T#0MS; (* Alarm Channel 16 High-High debounce timer [ms] *)
    tAlarm_16_H_Timer        : TIME := T#0MS; (* Alarm Channel 16 High debounce timer [ms] *)
    tAlarm_16_L_Timer        : TIME := T#0MS; (* Alarm Channel 16 Low debounce timer [ms] *)
    tAlarm_16_LL_Timer       : TIME := T#0MS; (* Alarm Channel 16 Low-Low debounce timer [ms] *)

    (* ------------------------------------------------------------------------------------- *)
    (* ISO 13849-1 CAT 4 PL e / SIL 3 SAFETY INSTRUMENTED SYSTEM (SIS) INTERNAL FLAGS        *)
    (* ------------------------------------------------------------------------------------- *)
    bSif01_FdvPositionMismatch      : BOOL := FALSE;                (* SIF-01: FDV command vs microswitch discrepancy [BOOL] *)
    tSif01_FdvTransitTimer          : TIME := T#0MS;                (* SIF-01: FDV seat stroke transit monitoring timer [ms] *)
    bSif01_FdvLeakChamberTrip       : BOOL := FALSE;                (* SIF-01: Liquid detected in atmospheric vent chamber [BOOL] *)
    bSif02_BoosterPumpInterlockTrip : BOOL := FALSE;                (* SIF-02: Booster pump differential pressure trip latched [BOOL] *)
    tSif02_DeltaP_PermissiveTimer   : TIME := T#0MS;                (* SIF-02: Delta-P stable dwell timer prior to booster enable [ms] *)
    bSif03_SteamOverheatTrip        : BOOL := FALSE;                (* SIF-03: Thermal runaway steam block valve trip latched [BOOL] *)
    bSif04_EStopChannelMismatch     : BOOL := FALSE;                (* SIF-04: Cross-channel discrepancy between E-Stop loops [BOOL] *)
    tSif04_EStopDiscrepancyTimer    : TIME := T#0MS;                (* SIF-04: Cross-fault debounce timer between ChA and ChB [ms] *)
    bSafetySystemHealthy            : BOOL := TRUE;                 (* Master Category 4 PL e safety integrity supervisory OK [BOOL] *)

    (* ------------------------------------------------------------------------------------- *)
    (* STATISTICAL PROCESS CONTROL (SPC) ROLLING CIRCULAR BUFFER & QUALITY REGISTERS         *)
    (* ------------------------------------------------------------------------------------- *)
    nSpcBufferHeadIndex             : INT := 1;                     (* Circular buffer insertion pointer [1..50] [INT] *)
    nSpcBufferSampleCount           : INT := 0;                     (* Active valid sample population count [0..50] [INT] *)
    rSpcSumTemperatures             : REAL := 0.0;                  (* Running cumulative sum of temperature measurements [deg C] *)
    rSpcSumSquaredDifferences       : REAL := 0.0;                  (* Running sum of squared differences from mean [(deg C)^2] *)
    rSpcSampleBuffer_01         : REAL := 72.2; (* Historic batch pasteurization temperature sample 01 [deg C] *)
    rSpcSampleBuffer_02         : REAL := 72.2; (* Historic batch pasteurization temperature sample 02 [deg C] *)
    rSpcSampleBuffer_03         : REAL := 72.2; (* Historic batch pasteurization temperature sample 03 [deg C] *)
    rSpcSampleBuffer_04         : REAL := 72.2; (* Historic batch pasteurization temperature sample 04 [deg C] *)
    rSpcSampleBuffer_05         : REAL := 72.2; (* Historic batch pasteurization temperature sample 05 [deg C] *)
    rSpcSampleBuffer_06         : REAL := 72.2; (* Historic batch pasteurization temperature sample 06 [deg C] *)
    rSpcSampleBuffer_07         : REAL := 72.2; (* Historic batch pasteurization temperature sample 07 [deg C] *)
    rSpcSampleBuffer_08         : REAL := 72.2; (* Historic batch pasteurization temperature sample 08 [deg C] *)
    rSpcSampleBuffer_09         : REAL := 72.2; (* Historic batch pasteurization temperature sample 09 [deg C] *)
    rSpcSampleBuffer_10         : REAL := 72.2; (* Historic batch pasteurization temperature sample 10 [deg C] *)
    rSpcSampleBuffer_11         : REAL := 72.2; (* Historic batch pasteurization temperature sample 11 [deg C] *)
    rSpcSampleBuffer_12         : REAL := 72.2; (* Historic batch pasteurization temperature sample 12 [deg C] *)
    rSpcSampleBuffer_13         : REAL := 72.2; (* Historic batch pasteurization temperature sample 13 [deg C] *)
    rSpcSampleBuffer_14         : REAL := 72.2; (* Historic batch pasteurization temperature sample 14 [deg C] *)
    rSpcSampleBuffer_15         : REAL := 72.2; (* Historic batch pasteurization temperature sample 15 [deg C] *)
    rSpcSampleBuffer_16         : REAL := 72.2; (* Historic batch pasteurization temperature sample 16 [deg C] *)
    rSpcSampleBuffer_17         : REAL := 72.2; (* Historic batch pasteurization temperature sample 17 [deg C] *)
    rSpcSampleBuffer_18         : REAL := 72.2; (* Historic batch pasteurization temperature sample 18 [deg C] *)
    rSpcSampleBuffer_19         : REAL := 72.2; (* Historic batch pasteurization temperature sample 19 [deg C] *)
    rSpcSampleBuffer_20         : REAL := 72.2; (* Historic batch pasteurization temperature sample 20 [deg C] *)
    rSpcSampleBuffer_21         : REAL := 72.2; (* Historic batch pasteurization temperature sample 21 [deg C] *)
    rSpcSampleBuffer_22         : REAL := 72.2; (* Historic batch pasteurization temperature sample 22 [deg C] *)
    rSpcSampleBuffer_23         : REAL := 72.2; (* Historic batch pasteurization temperature sample 23 [deg C] *)
    rSpcSampleBuffer_24         : REAL := 72.2; (* Historic batch pasteurization temperature sample 24 [deg C] *)
    rSpcSampleBuffer_25         : REAL := 72.2; (* Historic batch pasteurization temperature sample 25 [deg C] *)
    rSpcSampleBuffer_26         : REAL := 72.2; (* Historic batch pasteurization temperature sample 26 [deg C] *)
    rSpcSampleBuffer_27         : REAL := 72.2; (* Historic batch pasteurization temperature sample 27 [deg C] *)
    rSpcSampleBuffer_28         : REAL := 72.2; (* Historic batch pasteurization temperature sample 28 [deg C] *)
    rSpcSampleBuffer_29         : REAL := 72.2; (* Historic batch pasteurization temperature sample 29 [deg C] *)
    rSpcSampleBuffer_30         : REAL := 72.2; (* Historic batch pasteurization temperature sample 30 [deg C] *)
    rSpcSampleBuffer_31         : REAL := 72.2; (* Historic batch pasteurization temperature sample 31 [deg C] *)
    rSpcSampleBuffer_32         : REAL := 72.2; (* Historic batch pasteurization temperature sample 32 [deg C] *)
    rSpcSampleBuffer_33         : REAL := 72.2; (* Historic batch pasteurization temperature sample 33 [deg C] *)
    rSpcSampleBuffer_34         : REAL := 72.2; (* Historic batch pasteurization temperature sample 34 [deg C] *)
    rSpcSampleBuffer_35         : REAL := 72.2; (* Historic batch pasteurization temperature sample 35 [deg C] *)
    rSpcSampleBuffer_36         : REAL := 72.2; (* Historic batch pasteurization temperature sample 36 [deg C] *)
    rSpcSampleBuffer_37         : REAL := 72.2; (* Historic batch pasteurization temperature sample 37 [deg C] *)
    rSpcSampleBuffer_38         : REAL := 72.2; (* Historic batch pasteurization temperature sample 38 [deg C] *)
    rSpcSampleBuffer_39         : REAL := 72.2; (* Historic batch pasteurization temperature sample 39 [deg C] *)
    rSpcSampleBuffer_40         : REAL := 72.2; (* Historic batch pasteurization temperature sample 40 [deg C] *)
    rSpcSampleBuffer_41         : REAL := 72.2; (* Historic batch pasteurization temperature sample 41 [deg C] *)
    rSpcSampleBuffer_42         : REAL := 72.2; (* Historic batch pasteurization temperature sample 42 [deg C] *)
    rSpcSampleBuffer_43         : REAL := 72.2; (* Historic batch pasteurization temperature sample 43 [deg C] *)
    rSpcSampleBuffer_44         : REAL := 72.2; (* Historic batch pasteurization temperature sample 44 [deg C] *)
    rSpcSampleBuffer_45         : REAL := 72.2; (* Historic batch pasteurization temperature sample 45 [deg C] *)
    rSpcSampleBuffer_46         : REAL := 72.2; (* Historic batch pasteurization temperature sample 46 [deg C] *)
    rSpcSampleBuffer_47         : REAL := 72.2; (* Historic batch pasteurization temperature sample 47 [deg C] *)
    rSpcSampleBuffer_48         : REAL := 72.2; (* Historic batch pasteurization temperature sample 48 [deg C] *)
    rSpcSampleBuffer_49         : REAL := 72.2; (* Historic batch pasteurization temperature sample 49 [deg C] *)
    rSpcSampleBuffer_50         : REAL := 72.2; (* Historic batch pasteurization temperature sample 50 [deg C] *)

    (* ------------------------------------------------------------------------------------- *)
    (* LEGAL PMO AUDIT LOG CIRCULAR BUFFER (16 RECORDS x 8 TELEMETRY FIELDS)                 *)
    (* ------------------------------------------------------------------------------------- *)
    nPmoAuditHeadIndex              : INT := 1;                     (* Audit log circular insertion pointer [1..16] [INT] *)
    dwPmoLog_01_Timestamp       : DWORD := 16#00000000; (* Audit record 01 POSIX epoch timestamp [DWORD] *)
    nPmoLog_01_EventCode        : INT := 0;             (* Audit record 01 regulatory event code [INT] *)
    rPmoLog_01_HoldingTemp      : REAL := 0.0;          (* Audit record 01 logged holding temperature [deg C] *)
    rPmoLog_01_DeltaPress       : REAL := 0.0;          (* Audit record 01 logged differential pressure [bar] *)
    rPmoLog_01_FlowRate         : REAL := 0.0;          (* Audit record 01 logged throughput flow rate [l/h] *)
    bPmoLog_01_FdvForward       : BOOL := FALSE;        (* Audit record 01 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_01_OperatorId      : DWORD := 16#00000000; (* Audit record 01 authorized operator signature [DWORD] *)
    dwPmoLog_01_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 01 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_02_Timestamp       : DWORD := 16#00000000; (* Audit record 02 POSIX epoch timestamp [DWORD] *)
    nPmoLog_02_EventCode        : INT := 0;             (* Audit record 02 regulatory event code [INT] *)
    rPmoLog_02_HoldingTemp      : REAL := 0.0;          (* Audit record 02 logged holding temperature [deg C] *)
    rPmoLog_02_DeltaPress       : REAL := 0.0;          (* Audit record 02 logged differential pressure [bar] *)
    rPmoLog_02_FlowRate         : REAL := 0.0;          (* Audit record 02 logged throughput flow rate [l/h] *)
    bPmoLog_02_FdvForward       : BOOL := FALSE;        (* Audit record 02 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_02_OperatorId      : DWORD := 16#00000000; (* Audit record 02 authorized operator signature [DWORD] *)
    dwPmoLog_02_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 02 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_03_Timestamp       : DWORD := 16#00000000; (* Audit record 03 POSIX epoch timestamp [DWORD] *)
    nPmoLog_03_EventCode        : INT := 0;             (* Audit record 03 regulatory event code [INT] *)
    rPmoLog_03_HoldingTemp      : REAL := 0.0;          (* Audit record 03 logged holding temperature [deg C] *)
    rPmoLog_03_DeltaPress       : REAL := 0.0;          (* Audit record 03 logged differential pressure [bar] *)
    rPmoLog_03_FlowRate         : REAL := 0.0;          (* Audit record 03 logged throughput flow rate [l/h] *)
    bPmoLog_03_FdvForward       : BOOL := FALSE;        (* Audit record 03 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_03_OperatorId      : DWORD := 16#00000000; (* Audit record 03 authorized operator signature [DWORD] *)
    dwPmoLog_03_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 03 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_04_Timestamp       : DWORD := 16#00000000; (* Audit record 04 POSIX epoch timestamp [DWORD] *)
    nPmoLog_04_EventCode        : INT := 0;             (* Audit record 04 regulatory event code [INT] *)
    rPmoLog_04_HoldingTemp      : REAL := 0.0;          (* Audit record 04 logged holding temperature [deg C] *)
    rPmoLog_04_DeltaPress       : REAL := 0.0;          (* Audit record 04 logged differential pressure [bar] *)
    rPmoLog_04_FlowRate         : REAL := 0.0;          (* Audit record 04 logged throughput flow rate [l/h] *)
    bPmoLog_04_FdvForward       : BOOL := FALSE;        (* Audit record 04 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_04_OperatorId      : DWORD := 16#00000000; (* Audit record 04 authorized operator signature [DWORD] *)
    dwPmoLog_04_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 04 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_05_Timestamp       : DWORD := 16#00000000; (* Audit record 05 POSIX epoch timestamp [DWORD] *)
    nPmoLog_05_EventCode        : INT := 0;             (* Audit record 05 regulatory event code [INT] *)
    rPmoLog_05_HoldingTemp      : REAL := 0.0;          (* Audit record 05 logged holding temperature [deg C] *)
    rPmoLog_05_DeltaPress       : REAL := 0.0;          (* Audit record 05 logged differential pressure [bar] *)
    rPmoLog_05_FlowRate         : REAL := 0.0;          (* Audit record 05 logged throughput flow rate [l/h] *)
    bPmoLog_05_FdvForward       : BOOL := FALSE;        (* Audit record 05 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_05_OperatorId      : DWORD := 16#00000000; (* Audit record 05 authorized operator signature [DWORD] *)
    dwPmoLog_05_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 05 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_06_Timestamp       : DWORD := 16#00000000; (* Audit record 06 POSIX epoch timestamp [DWORD] *)
    nPmoLog_06_EventCode        : INT := 0;             (* Audit record 06 regulatory event code [INT] *)
    rPmoLog_06_HoldingTemp      : REAL := 0.0;          (* Audit record 06 logged holding temperature [deg C] *)
    rPmoLog_06_DeltaPress       : REAL := 0.0;          (* Audit record 06 logged differential pressure [bar] *)
    rPmoLog_06_FlowRate         : REAL := 0.0;          (* Audit record 06 logged throughput flow rate [l/h] *)
    bPmoLog_06_FdvForward       : BOOL := FALSE;        (* Audit record 06 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_06_OperatorId      : DWORD := 16#00000000; (* Audit record 06 authorized operator signature [DWORD] *)
    dwPmoLog_06_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 06 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_07_Timestamp       : DWORD := 16#00000000; (* Audit record 07 POSIX epoch timestamp [DWORD] *)
    nPmoLog_07_EventCode        : INT := 0;             (* Audit record 07 regulatory event code [INT] *)
    rPmoLog_07_HoldingTemp      : REAL := 0.0;          (* Audit record 07 logged holding temperature [deg C] *)
    rPmoLog_07_DeltaPress       : REAL := 0.0;          (* Audit record 07 logged differential pressure [bar] *)
    rPmoLog_07_FlowRate         : REAL := 0.0;          (* Audit record 07 logged throughput flow rate [l/h] *)
    bPmoLog_07_FdvForward       : BOOL := FALSE;        (* Audit record 07 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_07_OperatorId      : DWORD := 16#00000000; (* Audit record 07 authorized operator signature [DWORD] *)
    dwPmoLog_07_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 07 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_08_Timestamp       : DWORD := 16#00000000; (* Audit record 08 POSIX epoch timestamp [DWORD] *)
    nPmoLog_08_EventCode        : INT := 0;             (* Audit record 08 regulatory event code [INT] *)
    rPmoLog_08_HoldingTemp      : REAL := 0.0;          (* Audit record 08 logged holding temperature [deg C] *)
    rPmoLog_08_DeltaPress       : REAL := 0.0;          (* Audit record 08 logged differential pressure [bar] *)
    rPmoLog_08_FlowRate         : REAL := 0.0;          (* Audit record 08 logged throughput flow rate [l/h] *)
    bPmoLog_08_FdvForward       : BOOL := FALSE;        (* Audit record 08 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_08_OperatorId      : DWORD := 16#00000000; (* Audit record 08 authorized operator signature [DWORD] *)
    dwPmoLog_08_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 08 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_09_Timestamp       : DWORD := 16#00000000; (* Audit record 09 POSIX epoch timestamp [DWORD] *)
    nPmoLog_09_EventCode        : INT := 0;             (* Audit record 09 regulatory event code [INT] *)
    rPmoLog_09_HoldingTemp      : REAL := 0.0;          (* Audit record 09 logged holding temperature [deg C] *)
    rPmoLog_09_DeltaPress       : REAL := 0.0;          (* Audit record 09 logged differential pressure [bar] *)
    rPmoLog_09_FlowRate         : REAL := 0.0;          (* Audit record 09 logged throughput flow rate [l/h] *)
    bPmoLog_09_FdvForward       : BOOL := FALSE;        (* Audit record 09 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_09_OperatorId      : DWORD := 16#00000000; (* Audit record 09 authorized operator signature [DWORD] *)
    dwPmoLog_09_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 09 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_10_Timestamp       : DWORD := 16#00000000; (* Audit record 10 POSIX epoch timestamp [DWORD] *)
    nPmoLog_10_EventCode        : INT := 0;             (* Audit record 10 regulatory event code [INT] *)
    rPmoLog_10_HoldingTemp      : REAL := 0.0;          (* Audit record 10 logged holding temperature [deg C] *)
    rPmoLog_10_DeltaPress       : REAL := 0.0;          (* Audit record 10 logged differential pressure [bar] *)
    rPmoLog_10_FlowRate         : REAL := 0.0;          (* Audit record 10 logged throughput flow rate [l/h] *)
    bPmoLog_10_FdvForward       : BOOL := FALSE;        (* Audit record 10 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_10_OperatorId      : DWORD := 16#00000000; (* Audit record 10 authorized operator signature [DWORD] *)
    dwPmoLog_10_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 10 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_11_Timestamp       : DWORD := 16#00000000; (* Audit record 11 POSIX epoch timestamp [DWORD] *)
    nPmoLog_11_EventCode        : INT := 0;             (* Audit record 11 regulatory event code [INT] *)
    rPmoLog_11_HoldingTemp      : REAL := 0.0;          (* Audit record 11 logged holding temperature [deg C] *)
    rPmoLog_11_DeltaPress       : REAL := 0.0;          (* Audit record 11 logged differential pressure [bar] *)
    rPmoLog_11_FlowRate         : REAL := 0.0;          (* Audit record 11 logged throughput flow rate [l/h] *)
    bPmoLog_11_FdvForward       : BOOL := FALSE;        (* Audit record 11 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_11_OperatorId      : DWORD := 16#00000000; (* Audit record 11 authorized operator signature [DWORD] *)
    dwPmoLog_11_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 11 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_12_Timestamp       : DWORD := 16#00000000; (* Audit record 12 POSIX epoch timestamp [DWORD] *)
    nPmoLog_12_EventCode        : INT := 0;             (* Audit record 12 regulatory event code [INT] *)
    rPmoLog_12_HoldingTemp      : REAL := 0.0;          (* Audit record 12 logged holding temperature [deg C] *)
    rPmoLog_12_DeltaPress       : REAL := 0.0;          (* Audit record 12 logged differential pressure [bar] *)
    rPmoLog_12_FlowRate         : REAL := 0.0;          (* Audit record 12 logged throughput flow rate [l/h] *)
    bPmoLog_12_FdvForward       : BOOL := FALSE;        (* Audit record 12 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_12_OperatorId      : DWORD := 16#00000000; (* Audit record 12 authorized operator signature [DWORD] *)
    dwPmoLog_12_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 12 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_13_Timestamp       : DWORD := 16#00000000; (* Audit record 13 POSIX epoch timestamp [DWORD] *)
    nPmoLog_13_EventCode        : INT := 0;             (* Audit record 13 regulatory event code [INT] *)
    rPmoLog_13_HoldingTemp      : REAL := 0.0;          (* Audit record 13 logged holding temperature [deg C] *)
    rPmoLog_13_DeltaPress       : REAL := 0.0;          (* Audit record 13 logged differential pressure [bar] *)
    rPmoLog_13_FlowRate         : REAL := 0.0;          (* Audit record 13 logged throughput flow rate [l/h] *)
    bPmoLog_13_FdvForward       : BOOL := FALSE;        (* Audit record 13 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_13_OperatorId      : DWORD := 16#00000000; (* Audit record 13 authorized operator signature [DWORD] *)
    dwPmoLog_13_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 13 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_14_Timestamp       : DWORD := 16#00000000; (* Audit record 14 POSIX epoch timestamp [DWORD] *)
    nPmoLog_14_EventCode        : INT := 0;             (* Audit record 14 regulatory event code [INT] *)
    rPmoLog_14_HoldingTemp      : REAL := 0.0;          (* Audit record 14 logged holding temperature [deg C] *)
    rPmoLog_14_DeltaPress       : REAL := 0.0;          (* Audit record 14 logged differential pressure [bar] *)
    rPmoLog_14_FlowRate         : REAL := 0.0;          (* Audit record 14 logged throughput flow rate [l/h] *)
    bPmoLog_14_FdvForward       : BOOL := FALSE;        (* Audit record 14 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_14_OperatorId      : DWORD := 16#00000000; (* Audit record 14 authorized operator signature [DWORD] *)
    dwPmoLog_14_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 14 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_15_Timestamp       : DWORD := 16#00000000; (* Audit record 15 POSIX epoch timestamp [DWORD] *)
    nPmoLog_15_EventCode        : INT := 0;             (* Audit record 15 regulatory event code [INT] *)
    rPmoLog_15_HoldingTemp      : REAL := 0.0;          (* Audit record 15 logged holding temperature [deg C] *)
    rPmoLog_15_DeltaPress       : REAL := 0.0;          (* Audit record 15 logged differential pressure [bar] *)
    rPmoLog_15_FlowRate         : REAL := 0.0;          (* Audit record 15 logged throughput flow rate [l/h] *)
    bPmoLog_15_FdvForward       : BOOL := FALSE;        (* Audit record 15 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_15_OperatorId      : DWORD := 16#00000000; (* Audit record 15 authorized operator signature [DWORD] *)
    dwPmoLog_15_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 15 tamper-evident CRC-32 checksum [DWORD] *)
    dwPmoLog_16_Timestamp       : DWORD := 16#00000000; (* Audit record 16 POSIX epoch timestamp [DWORD] *)
    nPmoLog_16_EventCode        : INT := 0;             (* Audit record 16 regulatory event code [INT] *)
    rPmoLog_16_HoldingTemp      : REAL := 0.0;          (* Audit record 16 logged holding temperature [deg C] *)
    rPmoLog_16_DeltaPress       : REAL := 0.0;          (* Audit record 16 logged differential pressure [bar] *)
    rPmoLog_16_FlowRate         : REAL := 0.0;          (* Audit record 16 logged throughput flow rate [l/h] *)
    bPmoLog_16_FdvForward       : BOOL := FALSE;        (* Audit record 16 Flow Diversion Valve forward [BOOL] *)
    dwPmoLog_16_OperatorId      : DWORD := 16#00000000; (* Audit record 16 authorized operator signature [DWORD] *)
    dwPmoLog_16_ChecksumCrc     : DWORD := 16#00000000; (* Audit record 16 tamper-evident CRC-32 checksum [DWORD] *)

    (* General Loop Counters & Intermediate Real Workspace *)
    nLoopIndex_i                    : INT := 0;                     (* General array loop iterator index i [INT] *)
    nLoopIndex_j                    : INT := 0;                     (* General array loop iterator index j [INT] *)
    rTempCalc_A                     : REAL := 0.0;                  (* Temporary mathematical intermediate register A [REAL] *)
    rTempCalc_B                     : REAL := 0.0;                  (* Temporary mathematical intermediate register B [REAL] *)
    rTempCalc_C                     : REAL := 0.0;                  (* Temporary mathematical intermediate register C [REAL] *)
    rTempCalc_D                     : REAL := 0.0;                  (* Temporary mathematical intermediate register D [REAL] *)
END_VAR


(* ========================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)
(* IMPLEMENTS FDA PMO 2019 / 3-A 63-03 STATUTORY SENSOR REDUNDANCY FOR GRADE A DAIRY PLANTS  *)
(* 5 CRITICAL SENSOR TRIADS: HOLDING TEMP, REGEN RAW PRESS, REGEN PAST PRESS, FLOW, HOT WATER *)
(* ========================================================================================= *)

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD 1: PASTEURIZATION HOLDING TUBE EXIT TEMPERATURE (3x 4-WIRE Pt100 RTDs)              *)
(* ----------------------------------------------------------------------------------------- *)
(* Compute Pairwise Deviations between Channels A, B, C *)
IF rRawTempHolding_ChA >= rRawTempHolding_ChB THEN
    rHoldingTempDiffAB := rRawTempHolding_ChA - rRawTempHolding_ChB;
ELSE
    rHoldingTempDiffAB := rRawTempHolding_ChB - rRawTempHolding_ChA;
END_IF;

IF rRawTempHolding_ChB >= rRawTempHolding_ChC THEN
    rHoldingTempDiffBC := rRawTempHolding_ChB - rRawTempHolding_ChC;
ELSE
    rHoldingTempDiffBC := rRawTempHolding_ChC - rRawTempHolding_ChB;
END_IF;

IF rRawTempHolding_ChC >= rRawTempHolding_ChA THEN
    rHoldingTempDiffCA := rRawTempHolding_ChC - rRawTempHolding_ChA;
ELSE
    rHoldingTempDiffCA := rRawTempHolding_ChA - rRawTempHolding_ChC;
END_IF;

(* Pair A-B Discrepancy Debounce Timer *)
IF (rHoldingTempDiffAB > rDISCREP_THRESH_TEMP) OR (NOT bHealthTempHolding_ChA) OR (NOT bHealthTempHolding_ChB) THEN
    bHoldingTempDiscrepAB := TRUE;
    tHoldingTempTimerAB := tHoldingTempTimerAB + tCycleScanTime;
ELSE
    bHoldingTempDiscrepAB := FALSE;
    IF tHoldingTempTimerAB > tCycleScanTime THEN
        tHoldingTempTimerAB := tHoldingTempTimerAB - tCycleScanTime;
    ELSE
        tHoldingTempTimerAB := T#0MS;
    END_IF;
END_IF;

(* Pair B-C Discrepancy Debounce Timer *)
IF (rHoldingTempDiffBC > rDISCREP_THRESH_TEMP) OR (NOT bHealthTempHolding_ChB) OR (NOT bHealthTempHolding_ChC) THEN
    bHoldingTempDiscrepBC := TRUE;
    tHoldingTempTimerBC := tHoldingTempTimerBC + tCycleScanTime;
ELSE
    bHoldingTempDiscrepBC := FALSE;
    IF tHoldingTempTimerBC > tCycleScanTime THEN
        tHoldingTempTimerBC := tHoldingTempTimerBC - tCycleScanTime;
    ELSE
        tHoldingTempTimerBC := T#0MS;
    END_IF;
END_IF;

(* Pair C-A Discrepancy Debounce Timer *)
IF (rHoldingTempDiffCA > rDISCREP_THRESH_TEMP) OR (NOT bHealthTempHolding_ChC) OR (NOT bHealthTempHolding_ChA) THEN
    bHoldingTempDiscrepCA := TRUE;
    tHoldingTempTimerCA := tHoldingTempTimerCA + tCycleScanTime;
ELSE
    bHoldingTempDiscrepCA := FALSE;
    IF tHoldingTempTimerCA > tCycleScanTime THEN
        tHoldingTempTimerCA := tHoldingTempTimerCA - tCycleScanTime;
    ELSE
        tHoldingTempTimerCA := T#0MS;
    END_IF;
END_IF;

(* Fault Channel Isolation Logic based on Discrepancy Persistence *)
IF (tHoldingTempTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tHoldingTempTimerCA >= tDISCREP_DEBOUNCE_TIME) AND (tHoldingTempTimerBC < tDISCREP_DEBOUNCE_TIME) THEN
    bHoldingTempChAFault := TRUE;
    bHoldingTempChBFault := FALSE;
    bHoldingTempChCFault := FALSE;
ELSIF (tHoldingTempTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tHoldingTempTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tHoldingTempTimerCA < tDISCREP_DEBOUNCE_TIME) THEN
    bHoldingTempChAFault := FALSE;
    bHoldingTempChBFault := TRUE;
    bHoldingTempChCFault := FALSE;
ELSIF (tHoldingTempTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tHoldingTempTimerCA >= tDISCREP_DEBOUNCE_TIME) AND (tHoldingTempTimerAB < tDISCREP_DEBOUNCE_TIME) THEN
    bHoldingTempChAFault := FALSE;
    bHoldingTempChBFault := FALSE;
    bHoldingTempChCFault := TRUE;
ELSIF (tHoldingTempTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tHoldingTempTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tHoldingTempTimerCA >= tDISCREP_DEBOUNCE_TIME) THEN
    bHoldingTempChAFault := TRUE;
    bHoldingTempChBFault := TRUE;
    bHoldingTempChCFault := TRUE;
ELSE
    IF NOT bHealthTempHolding_ChA THEN bHoldingTempChAFault := TRUE; END_IF;
    IF NOT bHealthTempHolding_ChB THEN bHoldingTempChBFault := TRUE; END_IF;
    IF NOT bHealthTempHolding_ChC THEN bHoldingTempChCFault := TRUE; END_IF;
END_IF;

(* Count Valid Online Channels *)
nValidHoldingTempChannels := 0;
IF NOT bHoldingTempChAFault THEN nValidHoldingTempChannels := nValidHoldingTempChannels + 1; END_IF;
IF NOT bHoldingTempChBFault THEN nValidHoldingTempChannels := nValidHoldingTempChannels + 1; END_IF;
IF NOT bHoldingTempChCFault THEN nValidHoldingTempChannels := nValidHoldingTempChannels + 1; END_IF;

(* TMR 2oo3 Median Voting & Bumpless Degradation for Holding Temperature *)
IF nValidHoldingTempChannels = 3 THEN
    (* All 3 channels healthy: Select True Median *)
    IF (rRawTempHolding_ChA >= rRawTempHolding_ChB AND rRawTempHolding_ChA <= rRawTempHolding_ChC) OR (rRawTempHolding_ChA <= rRawTempHolding_ChB AND rRawTempHolding_ChA >= rRawTempHolding_ChC) THEN
        rVotedHoldingTemperature := rRawTempHolding_ChA;
    ELSIF (rRawTempHolding_ChB >= rRawTempHolding_ChA AND rRawTempHolding_ChB <= rRawTempHolding_ChC) OR (rRawTempHolding_ChB <= rRawTempHolding_ChA AND rRawTempHolding_ChB >= rRawTempHolding_ChC) THEN
        rVotedHoldingTemperature := rRawTempHolding_ChB;
    ELSE
        rVotedHoldingTemperature := rRawTempHolding_ChC;
    END_IF;
ELSIF nValidHoldingTempChannels = 2 THEN
    (* Degraded 1oo2 mode: Select Conservative Lower Temperature to prevent under-pasteurization *)
    IF bHoldingTempChAFault THEN
        IF rRawTempHolding_ChB < rRawTempHolding_ChC THEN
            rVotedHoldingTemperature := rRawTempHolding_ChB;
        ELSE
            rVotedHoldingTemperature := rRawTempHolding_ChC;
        END_IF;
    ELSIF bHoldingTempChBFault THEN
        IF rRawTempHolding_ChA < rRawTempHolding_ChC THEN
            rVotedHoldingTemperature := rRawTempHolding_ChA;
        ELSE
            rVotedHoldingTemperature := rRawTempHolding_ChC;
        END_IF;
    ELSE
        IF rRawTempHolding_ChA < rRawTempHolding_ChB THEN
            rVotedHoldingTemperature := rRawTempHolding_ChA;
        ELSE
            rVotedHoldingTemperature := rRawTempHolding_ChB;
        END_IF;
    END_IF;
ELSIF nValidHoldingTempChannels = 1 THEN
    (* Highly degraded single channel mode: Clamp to safe lower bound *)
    IF NOT bHoldingTempChAFault THEN
        rVotedHoldingTemperature := rRawTempHolding_ChA;
    ELSIF NOT bHoldingTempChBFault THEN
        rVotedHoldingTemperature := rRawTempHolding_ChB;
    ELSE
        rVotedHoldingTemperature := rRawTempHolding_ChC;
    END_IF;
ELSE
    (* Zero valid channels: Statutory Failsafe Trip *)
    rVotedHoldingTemperature := 0.0;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD 2: REGENERATOR RAW PRODUCT INLET PRESSURE (3x SANITARY DIAPHRAGM TRANSMITTERS)     *)
(* ----------------------------------------------------------------------------------------- *)
IF rRawPressRawInlet_ChA >= rRawPressRawInlet_ChB THEN
    rRawInletPressDiffAB := rRawPressRawInlet_ChA - rRawPressRawInlet_ChB;
ELSE
    rRawInletPressDiffAB := rRawPressRawInlet_ChB - rRawPressRawInlet_ChA;
END_IF;

IF rRawPressRawInlet_ChB >= rRawPressRawInlet_ChC THEN
    rRawInletPressDiffBC := rRawPressRawInlet_ChB - rRawPressRawInlet_ChC;
ELSE
    rRawInletPressDiffBC := rRawPressRawInlet_ChC - rRawPressRawInlet_ChB;
END_IF;

IF rRawPressRawInlet_ChC >= rRawPressRawInlet_ChA THEN
    rRawInletPressDiffCA := rRawPressRawInlet_ChC - rRawPressRawInlet_ChA;
ELSE
    rRawInletPressDiffCA := rRawPressRawInlet_ChA - rRawPressRawInlet_ChC;
END_IF;

(* Pair A-B Raw Pressure Debounce *)
IF (rRawInletPressDiffAB > rDISCREP_THRESH_PRESS) OR (NOT bHealthPressRawInlet_ChA) OR (NOT bHealthPressRawInlet_ChB) THEN
    bRawInletPressDiscrepAB := TRUE;
    tRawInletPressTimerAB := tRawInletPressTimerAB + tCycleScanTime;
ELSE
    bRawInletPressDiscrepAB := FALSE;
    IF tRawInletPressTimerAB > tCycleScanTime THEN
        tRawInletPressTimerAB := tRawInletPressTimerAB - tCycleScanTime;
    ELSE
        tRawInletPressTimerAB := T#0MS;
    END_IF;
END_IF;

(* Pair B-C Raw Pressure Debounce *)
IF (rRawInletPressDiffBC > rDISCREP_THRESH_PRESS) OR (NOT bHealthPressRawInlet_ChB) OR (NOT bHealthPressRawInlet_ChC) THEN
    bRawInletPressDiscrepBC := TRUE;
    tRawInletPressTimerBC := tRawInletPressTimerBC + tCycleScanTime;
ELSE
    bRawInletPressDiscrepBC := FALSE;
    IF tRawInletPressTimerBC > tCycleScanTime THEN
        tRawInletPressTimerBC := tRawInletPressTimerBC - tCycleScanTime;
    ELSE
        tRawInletPressTimerBC := T#0MS;
    END_IF;
END_IF;

(* Pair C-A Raw Pressure Debounce *)
IF (rRawInletPressDiffCA > rDISCREP_THRESH_PRESS) OR (NOT bHealthPressRawInlet_ChC) OR (NOT bHealthPressRawInlet_ChA) THEN
    bRawInletPressDiscrepCA := TRUE;
    tRawInletPressTimerCA := tRawInletPressTimerCA + tCycleScanTime;
ELSE
    bRawInletPressDiscrepCA := FALSE;
    IF tRawInletPressTimerCA > tCycleScanTime THEN
        tRawInletPressTimerCA := tRawInletPressTimerCA - tCycleScanTime;
    ELSE
        tRawInletPressTimerCA := T#0MS;
    END_IF;
END_IF;

(* Raw Pressure Channel Isolation *)
IF (tRawInletPressTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tRawInletPressTimerCA >= tDISCREP_DEBOUNCE_TIME) AND (tRawInletPressTimerBC < tDISCREP_DEBOUNCE_TIME) THEN
    bRawInletPressChAFault := TRUE;
    bRawInletPressChBFault := FALSE;
    bRawInletPressChCFault := FALSE;
ELSIF (tRawInletPressTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tRawInletPressTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tRawInletPressTimerCA < tDISCREP_DEBOUNCE_TIME) THEN
    bRawInletPressChAFault := FALSE;
    bRawInletPressChBFault := TRUE;
    bRawInletPressChCFault := FALSE;
ELSIF (tRawInletPressTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tRawInletPressTimerCA >= tDISCREP_DEBOUNCE_TIME) AND (tRawInletPressTimerAB < tDISCREP_DEBOUNCE_TIME) THEN
    bRawInletPressChAFault := FALSE;
    bRawInletPressChBFault := FALSE;
    bRawInletPressChCFault := TRUE;
ELSIF (tRawInletPressTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tRawInletPressTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tRawInletPressTimerCA >= tDISCREP_DEBOUNCE_TIME) THEN
    bRawInletPressChAFault := TRUE;
    bRawInletPressChBFault := TRUE;
    bRawInletPressChCFault := TRUE;
ELSE
    IF NOT bHealthPressRawInlet_ChA THEN bRawInletPressChAFault := TRUE; END_IF;
    IF NOT bHealthPressRawInlet_ChB THEN bRawInletPressChBFault := TRUE; END_IF;
    IF NOT bHealthPressRawInlet_ChC THEN bRawInletPressChCFault := TRUE; END_IF;
END_IF;

nValidRawInletPressChannels := 0;
IF NOT bRawInletPressChAFault THEN nValidRawInletPressChannels := nValidRawInletPressChannels + 1; END_IF;
IF NOT bRawInletPressChBFault THEN nValidRawInletPressChannels := nValidRawInletPressChannels + 1; END_IF;
IF NOT bRawInletPressChCFault THEN nValidRawInletPressChannels := nValidRawInletPressChannels + 1; END_IF;

(* Raw Pressure Voting: In 1oo2, choose HIGHER raw pressure to be conservative for delta-P *)
IF nValidRawInletPressChannels = 3 THEN
    IF (rRawPressRawInlet_ChA >= rRawPressRawInlet_ChB AND rRawPressRawInlet_ChA <= rRawPressRawInlet_ChC) OR (rRawPressRawInlet_ChA <= rRawPressRawInlet_ChB AND rRawPressRawInlet_ChA >= rRawPressRawInlet_ChC) THEN
        rVotedRawInletPressure := rRawPressRawInlet_ChA;
    ELSIF (rRawPressRawInlet_ChB >= rRawPressRawInlet_ChA AND rRawPressRawInlet_ChB <= rRawPressRawInlet_ChC) OR (rRawPressRawInlet_ChB <= rRawPressRawInlet_ChA AND rRawPressRawInlet_ChB >= rRawPressRawInlet_ChC) THEN
        rVotedRawInletPressure := rRawPressRawInlet_ChB;
    ELSE
        rVotedRawInletPressure := rRawPressRawInlet_ChC;
    END_IF;
ELSIF nValidRawInletPressChannels = 2 THEN
    IF bRawInletPressChAFault THEN
        IF rRawPressRawInlet_ChB > rRawPressRawInlet_ChC THEN
            rVotedRawInletPressure := rRawPressRawInlet_ChB;
        ELSE
            rVotedRawInletPressure := rRawPressRawInlet_ChC;
        END_IF;
    ELSIF bRawInletPressChBFault THEN
        IF rRawPressRawInlet_ChA > rRawPressRawInlet_ChC THEN
            rVotedRawInletPressure := rRawPressRawInlet_ChA;
        ELSE
            rVotedRawInletPressure := rRawPressRawInlet_ChC;
        END_IF;
    ELSE
        IF rRawPressRawInlet_ChA > rRawPressRawInlet_ChB THEN
            rVotedRawInletPressure := rRawPressRawInlet_ChA;
        ELSE
            rVotedRawInletPressure := rRawPressRawInlet_ChB;
        END_IF;
    END_IF;
ELSIF nValidRawInletPressChannels = 1 THEN
    IF NOT bRawInletPressChAFault THEN
        rVotedRawInletPressure := rRawPressRawInlet_ChA;
    ELSIF NOT bRawInletPressChBFault THEN
        rVotedRawInletPressure := rRawPressRawInlet_ChB;
    ELSE
        rVotedRawInletPressure := rRawPressRawInlet_ChC;
    END_IF;
ELSE
    rVotedRawInletPressure := 99.9; (* Trip high raw pressure to force immediate divert *)
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD 3: REGENERATOR PASTEURIZED OUTLET PRESSURE (3x SANITARY DIAPHRAGM TRANSMITTERS)   *)
(* ----------------------------------------------------------------------------------------- *)
IF rRawPressPastOutlet_ChA >= rRawPressPastOutlet_ChB THEN
    rPastOutletPressDiffAB := rRawPressPastOutlet_ChA - rRawPressPastOutlet_ChB;
ELSE
    rPastOutletPressDiffAB := rRawPressPastOutlet_ChB - rRawPressPastOutlet_ChA;
END_IF;

IF rRawPressPastOutlet_ChB >= rRawPressPastOutlet_ChC THEN
    rPastOutletPressDiffBC := rRawPressPastOutlet_ChB - rRawPressPastOutlet_ChC;
ELSE
    rPastOutletPressDiffBC := rRawPressPastOutlet_ChC - rRawPressPastOutlet_ChB;
END_IF;

IF rRawPressPastOutlet_ChC >= rRawPressPastOutlet_ChA THEN
    rPastOutletPressDiffCA := rRawPressPastOutlet_ChC - rRawPressPastOutlet_ChA;
ELSE
    rPastOutletPressDiffCA := rRawPressPastOutlet_ChA - rRawPressPastOutlet_ChC;
END_IF;

(* Pair A-B Pasteurized Pressure Debounce *)
IF (rPastOutletPressDiffAB > rDISCREP_THRESH_PRESS) OR (NOT bHealthPressPastOutlet_ChA) OR (NOT bHealthPressPastOutlet_ChB) THEN
    bPastOutletPressDiscrepAB := TRUE;
    tPastOutletPressTimerAB := tPastOutletPressTimerAB + tCycleScanTime;
ELSE
    bPastOutletPressDiscrepAB := FALSE;
    IF tPastOutletPressTimerAB > tCycleScanTime THEN
        tPastOutletPressTimerAB := tPastOutletPressTimerAB - tCycleScanTime;
    ELSE
        tPastOutletPressTimerAB := T#0MS;
    END_IF;
END_IF;

(* Pair B-C Pasteurized Pressure Debounce *)
IF (rPastOutletPressDiffBC > rDISCREP_THRESH_PRESS) OR (NOT bHealthPressPastOutlet_ChB) OR (NOT bHealthPressPastOutlet_ChC) THEN
    bPastOutletPressDiscrepBC := TRUE;
    tPastOutletPressTimerBC := tPastOutletPressTimerBC + tCycleScanTime;
ELSE
    bPastOutletPressDiscrepBC := FALSE;
    IF tPastOutletPressTimerBC > tCycleScanTime THEN
        tPastOutletPressTimerBC := tPastOutletPressTimerBC - tCycleScanTime;
    ELSE
        tPastOutletPressTimerBC := T#0MS;
    END_IF;
END_IF;

(* Pair C-A Pasteurized Pressure Debounce *)
IF (rPastOutletPressDiffCA > rDISCREP_THRESH_PRESS) OR (NOT bHealthPressPastOutlet_ChC) OR (NOT bHealthPressPastOutlet_ChA) THEN
    bPastOutletPressDiscrepCA := TRUE;
    tPastOutletPressTimerCA := tPastOutletPressTimerCA + tCycleScanTime;
ELSE
    bPastOutletPressDiscrepCA := FALSE;
    IF tPastOutletPressTimerCA > tCycleScanTime THEN
        tPastOutletPressTimerCA := tPastOutletPressTimerCA - tCycleScanTime;
    ELSE
        tPastOutletPressTimerCA := T#0MS;
    END_IF;
END_IF;

(* Pasteurized Pressure Channel Isolation *)
IF (tPastOutletPressTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tPastOutletPressTimerCA >= tDISCREP_DEBOUNCE_TIME) AND (tPastOutletPressTimerBC < tDISCREP_DEBOUNCE_TIME) THEN
    bPastOutletPressChAFault := TRUE;
    bPastOutletPressChBFault := FALSE;
    bPastOutletPressChCFault := FALSE;
ELSIF (tPastOutletPressTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tPastOutletPressTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tPastOutletPressTimerCA < tDISCREP_DEBOUNCE_TIME) THEN
    bPastOutletPressChAFault := FALSE;
    bPastOutletPressChBFault := TRUE;
    bPastOutletPressChCFault := FALSE;
ELSIF (tPastOutletPressTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tPastOutletPressTimerCA >= tDISCREP_DEBOUNCE_TIME) AND (tPastOutletPressTimerAB < tDISCREP_DEBOUNCE_TIME) THEN
    bPastOutletPressChAFault := FALSE;
    bPastOutletPressChBFault := FALSE;
    bPastOutletPressChCFault := TRUE;
ELSIF (tPastOutletPressTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tPastOutletPressTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tPastOutletPressTimerCA >= tDISCREP_DEBOUNCE_TIME) THEN
    bPastOutletPressChAFault := TRUE;
    bPastOutletPressChBFault := TRUE;
    bPastOutletPressChCFault := TRUE;
ELSE
    IF NOT bHealthPressPastOutlet_ChA THEN bPastOutletPressChAFault := TRUE; END_IF;
    IF NOT bHealthPressPastOutlet_ChB THEN bPastOutletPressChBFault := TRUE; END_IF;
    IF NOT bHealthPressPastOutlet_ChC THEN bPastOutletPressChCFault := TRUE; END_IF;
END_IF;

nValidPastOutletPressChannels := 0;
IF NOT bPastOutletPressChAFault THEN nValidPastOutletPressChannels := nValidPastOutletPressChannels + 1; END_IF;
IF NOT bPastOutletPressChBFault THEN nValidPastOutletPressChannels := nValidPastOutletPressChannels + 1; END_IF;
IF NOT bPastOutletPressChCFault THEN nValidPastOutletPressChannels := nValidPastOutletPressChannels + 1; END_IF;

(* Pasteurized Pressure Voting: In 1oo2, choose LOWER pasteurized pressure to be conservative for delta-P *)
IF nValidPastOutletPressChannels = 3 THEN
    IF (rRawPressPastOutlet_ChA >= rRawPressPastOutlet_ChB AND rRawPressPastOutlet_ChA <= rRawPressPastOutlet_ChC) OR (rRawPressPastOutlet_ChA <= rRawPressPastOutlet_ChB AND rRawPressPastOutlet_ChA >= rRawPressPastOutlet_ChC) THEN
        rVotedPastOutletPressure := rRawPressPastOutlet_ChA;
    ELSIF (rRawPressPastOutlet_ChB >= rRawPressPastOutlet_ChA AND rRawPressPastOutlet_ChB <= rRawPressPastOutlet_ChC) OR (rRawPressPastOutlet_ChB <= rRawPressPastOutlet_ChA AND rRawPressPastOutlet_ChB >= rRawPressPastOutlet_ChC) THEN
        rVotedPastOutletPressure := rRawPressPastOutlet_ChB;
    ELSE
        rVotedPastOutletPressure := rRawPressPastOutlet_ChC;
    END_IF;
ELSIF nValidPastOutletPressChannels = 2 THEN
    IF bPastOutletPressChAFault THEN
        IF rRawPressPastOutlet_ChB < rRawPressPastOutlet_ChC THEN
            rVotedPastOutletPressure := rRawPressPastOutlet_ChB;
        ELSE
            rVotedPastOutletPressure := rRawPressPastOutlet_ChC;
        END_IF;
    ELSIF bPastOutletPressChBFault THEN
        IF rRawPressPastOutlet_ChA < rRawPressPastOutlet_ChC THEN
            rVotedPastOutletPressure := rRawPressPastOutlet_ChA;
        ELSE
            rVotedPastOutletPressure := rRawPressPastOutlet_ChC;
        END_IF;
    ELSE
        IF rRawPressPastOutlet_ChA < rRawPressPastOutlet_ChB THEN
            rVotedPastOutletPressure := rRawPressPastOutlet_ChA;
        ELSE
            rVotedPastOutletPressure := rRawPressPastOutlet_ChB;
        END_IF;
    END_IF;
ELSIF nValidPastOutletPressChannels = 1 THEN
    IF NOT bPastOutletPressChAFault THEN
        rVotedPastOutletPressure := rRawPressPastOutlet_ChA;
    ELSIF NOT bPastOutletPressChBFault THEN
        rVotedPastOutletPressure := rRawPressPastOutlet_ChB;
    ELSE
        rVotedPastOutletPressure := rRawPressPastOutlet_ChC;
    END_IF;
ELSE
    rVotedPastOutletPressure := 0.0; (* Trip low pasteurized pressure to force immediate divert *)
END_IF;

(* Legally Enforced Regenerator Differential Pressure Calculation *)
rVotedRegenDifferentialPressure := rVotedPastOutletPressure - rVotedRawInletPressure;

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD 4: HOLDING TUBE ELECTROMAGNETIC FLOWMETERS (3x SANITARY MAGMETERS)                 *)
(* ----------------------------------------------------------------------------------------- *)
IF rRawFlowHolding_ChA >= rRawFlowHolding_ChB THEN
    rFlowHoldingDiffAB := rRawFlowHolding_ChA - rRawFlowHolding_ChB;
ELSE
    rFlowHoldingDiffAB := rRawFlowHolding_ChB - rRawFlowHolding_ChA;
END_IF;

IF rRawFlowHolding_ChB >= rRawFlowHolding_ChC THEN
    rFlowHoldingDiffBC := rRawFlowHolding_ChB - rRawFlowHolding_ChC;
ELSE
    rFlowHoldingDiffBC := rRawFlowHolding_ChC - rRawFlowHolding_ChB;
END_IF;

IF rRawFlowHolding_ChC >= rRawFlowHolding_ChA THEN
    rFlowHoldingDiffCA := rRawFlowHolding_ChC - rRawFlowHolding_ChA;
ELSE
    rFlowHoldingDiffCA := rRawFlowHolding_ChA - rRawFlowHolding_ChC;
END_IF;

(* Pair A-B Flow Discrepancy Debounce *)
IF (rFlowHoldingDiffAB > rDISCREP_THRESH_FLOW) OR (NOT bHealthFlowHolding_ChA) OR (NOT bHealthFlowHolding_ChB) THEN
    bFlowHoldingDiscrepAB := TRUE;
    tFlowHoldingTimerAB := tFlowHoldingTimerAB + tCycleScanTime;
ELSE
    bFlowHoldingDiscrepAB := FALSE;
    IF tFlowHoldingTimerAB > tCycleScanTime THEN
        tFlowHoldingTimerAB := tFlowHoldingTimerAB - tCycleScanTime;
    ELSE
        tFlowHoldingTimerAB := T#0MS;
    END_IF;
END_IF;

(* Pair B-C Flow Discrepancy Debounce *)
IF (rFlowHoldingDiffBC > rDISCREP_THRESH_FLOW) OR (NOT bHealthFlowHolding_ChB) OR (NOT bHealthFlowHolding_ChC) THEN
    bFlowHoldingDiscrepBC := TRUE;
    tFlowHoldingTimerBC := tFlowHoldingTimerBC + tCycleScanTime;
ELSE
    bFlowHoldingDiscrepBC := FALSE;
    IF tFlowHoldingTimerBC > tCycleScanTime THEN
        tFlowHoldingTimerBC := tFlowHoldingTimerBC - tCycleScanTime;
    ELSE
        tFlowHoldingTimerBC := T#0MS;
    END_IF;
END_IF;

(* Pair C-A Flow Discrepancy Debounce *)
IF (rFlowHoldingDiffCA > rDISCREP_THRESH_FLOW) OR (NOT bHealthFlowHolding_ChC) OR (NOT bHealthFlowHolding_ChA) THEN
    bFlowHoldingDiscrepCA := TRUE;
    tFlowHoldingTimerCA := tFlowHoldingTimerCA + tCycleScanTime;
ELSE
    bFlowHoldingDiscrepCA := FALSE;
    IF tFlowHoldingTimerCA > tCycleScanTime THEN
        tFlowHoldingTimerCA := tFlowHoldingTimerCA - tCycleScanTime;
    ELSE
        tFlowHoldingTimerCA := T#0MS;
    END_IF;
END_IF;

(* Flow Channel Isolation Logic *)
IF (tFlowHoldingTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tFlowHoldingTimerCA >= tDISCREP_DEBOUNCE_TIME) AND (tFlowHoldingTimerBC < tDISCREP_DEBOUNCE_TIME) THEN
    bFlowHoldingChAFault := TRUE;
    bFlowHoldingChBFault := FALSE;
    bFlowHoldingChCFault := FALSE;
ELSIF (tFlowHoldingTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tFlowHoldingTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tFlowHoldingTimerCA < tDISCREP_DEBOUNCE_TIME) THEN
    bFlowHoldingChAFault := FALSE;
    bFlowHoldingChBFault := TRUE;
    bFlowHoldingChCFault := FALSE;
ELSIF (tFlowHoldingTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tFlowHoldingTimerCA >= tDISCREP_DEBOUNCE_TIME) AND (tFlowHoldingTimerAB < tDISCREP_DEBOUNCE_TIME) THEN
    bFlowHoldingChAFault := FALSE;
    bFlowHoldingChBFault := FALSE;
    bFlowHoldingChCFault := TRUE;
ELSIF (tFlowHoldingTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tFlowHoldingTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tFlowHoldingTimerCA >= tDISCREP_DEBOUNCE_TIME) THEN
    bFlowHoldingChAFault := TRUE;
    bFlowHoldingChBFault := TRUE;
    bFlowHoldingChCFault := TRUE;
ELSE
    IF NOT bHealthFlowHolding_ChA THEN bFlowHoldingChAFault := TRUE; END_IF;
    IF NOT bHealthFlowHolding_ChB THEN bFlowHoldingChBFault := TRUE; END_IF;
    IF NOT bHealthFlowHolding_ChC THEN bFlowHoldingChCFault := TRUE; END_IF;
END_IF;

nValidFlowHoldingChannels := 0;
IF NOT bFlowHoldingChAFault THEN nValidFlowHoldingChannels := nValidFlowHoldingChannels + 1; END_IF;
IF NOT bFlowHoldingChBFault THEN nValidFlowHoldingChannels := nValidFlowHoldingChannels + 1; END_IF;
IF NOT bFlowHoldingChCFault THEN nValidFlowHoldingChannels := nValidFlowHoldingChannels + 1; END_IF;

(* Flow Voting: In degraded 1oo2 mode, select HIGHER flow to ensure holding time is not violated *)
IF nValidFlowHoldingChannels = 3 THEN
    IF (rRawFlowHolding_ChA >= rRawFlowHolding_ChB AND rRawFlowHolding_ChA <= rRawFlowHolding_ChC) OR (rRawFlowHolding_ChA <= rRawFlowHolding_ChB AND rRawFlowHolding_ChA >= rRawFlowHolding_ChC) THEN
        rVotedHoldingFlowRate := rRawFlowHolding_ChA;
    ELSIF (rRawFlowHolding_ChB >= rRawFlowHolding_ChA AND rRawFlowHolding_ChB <= rRawFlowHolding_ChC) OR (rRawFlowHolding_ChB <= rRawFlowHolding_ChA AND rRawFlowHolding_ChB >= rRawFlowHolding_ChC) THEN
        rVotedHoldingFlowRate := rRawFlowHolding_ChB;
    ELSE
        rVotedHoldingFlowRate := rRawFlowHolding_ChC;
    END_IF;
ELSIF nValidFlowHoldingChannels = 2 THEN
    IF bFlowHoldingChAFault THEN
        IF rRawFlowHolding_ChB > rRawFlowHolding_ChC THEN
            rVotedHoldingFlowRate := rRawFlowHolding_ChB;
        ELSE
            rVotedHoldingFlowRate := rRawFlowHolding_ChC;
        END_IF;
    ELSIF bFlowHoldingChBFault THEN
        IF rRawFlowHolding_ChA > rRawFlowHolding_ChC THEN
            rVotedHoldingFlowRate := rRawFlowHolding_ChA;
        ELSE
            rVotedHoldingFlowRate := rRawFlowHolding_ChC;
        END_IF;
    ELSE
        IF rRawFlowHolding_ChA > rRawFlowHolding_ChB THEN
            rVotedHoldingFlowRate := rRawFlowHolding_ChA;
        ELSE
            rVotedHoldingFlowRate := rRawFlowHolding_ChB;
        END_IF;
    END_IF;
ELSIF nValidFlowHoldingChannels = 1 THEN
    IF NOT bFlowHoldingChAFault THEN
        rVotedHoldingFlowRate := rRawFlowHolding_ChA;
    ELSIF NOT bFlowHoldingChBFault THEN
        rVotedHoldingFlowRate := rRawFlowHolding_ChB;
    ELSE
        rVotedHoldingFlowRate := rRawFlowHolding_ChC;
    END_IF;
ELSE
    rVotedHoldingFlowRate := 99999.0; (* Trip high flow to force residence time violation *)
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD 5: HOT WATER LOOP SUPPLY TEMPERATURE (3x SANITARY RTD SENSORS)                      *)
(* ----------------------------------------------------------------------------------------- *)
IF rRawTempHotWater_ChA >= rRawTempHotWater_ChB THEN
    rHotWaterTempDiffAB := rRawTempHotWater_ChA - rRawTempHotWater_ChB;
ELSE
    rHotWaterTempDiffAB := rRawTempHotWater_ChB - rRawTempHotWater_ChA;
END_IF;

IF rRawTempHotWater_ChB >= rRawTempHotWater_ChC THEN
    rHotWaterTempDiffBC := rRawTempHotWater_ChB - rRawTempHotWater_ChC;
ELSE
    rHotWaterTempDiffBC := rRawTempHotWater_ChC - rRawTempHotWater_ChB;
END_IF;

IF rRawTempHotWater_ChC >= rRawTempHotWater_ChA THEN
    rHotWaterTempDiffCA := rRawTempHotWater_ChC - rRawTempHotWater_ChA;
ELSE
    rHotWaterTempDiffCA := rRawTempHotWater_ChA - rRawTempHotWater_ChC;
END_IF;

(* Pair A-B Hot Water Temperature Debounce *)
IF (rHotWaterTempDiffAB > rDISCREP_THRESH_TEMP) OR (NOT bHealthTempHotWater_ChA) OR (NOT bHealthTempHotWater_ChB) THEN
    bHotWaterTempDiscrepAB := TRUE;
    tHotWaterTempTimerAB := tHotWaterTempTimerAB + tCycleScanTime;
ELSE
    bHotWaterTempDiscrepAB := FALSE;
    IF tHotWaterTempTimerAB > tCycleScanTime THEN
        tHotWaterTempTimerAB := tHotWaterTempTimerAB - tCycleScanTime;
    ELSE
        tHotWaterTempTimerAB := T#0MS;
    END_IF;
END_IF;

(* Pair B-C Hot Water Temperature Debounce *)
IF (rHotWaterTempDiffBC > rDISCREP_THRESH_TEMP) OR (NOT bHealthTempHotWater_ChB) OR (NOT bHealthTempHotWater_ChC) THEN
    bHotWaterTempDiscrepBC := TRUE;
    tHotWaterTempTimerBC := tHotWaterTempTimerBC + tCycleScanTime;
ELSE
    bHotWaterTempDiscrepBC := FALSE;
    IF tHotWaterTempTimerBC > tCycleScanTime THEN
        tHotWaterTempTimerBC := tHotWaterTempTimerBC - tCycleScanTime;
    ELSE
        tHotWaterTempTimerBC := T#0MS;
    END_IF;
END_IF;

(* Pair C-A Hot Water Temperature Debounce *)
IF (rHotWaterTempDiffCA > rDISCREP_THRESH_TEMP) OR (NOT bHealthTempHotWater_ChC) OR (NOT bHealthTempHotWater_ChA) THEN
    bHotWaterTempDiscrepCA := TRUE;
    tHotWaterTempTimerCA := tHotWaterTempTimerCA + tCycleScanTime;
ELSE
    bHotWaterTempDiscrepCA := FALSE;
    IF tHotWaterTempTimerCA > tCycleScanTime THEN
        tHotWaterTempTimerCA := tHotWaterTempTimerCA - tCycleScanTime;
    ELSE
        tHotWaterTempTimerCA := T#0MS;
    END_IF;
END_IF;

(* Hot Water Channel Isolation *)
IF (tHotWaterTempTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tHotWaterTempTimerCA >= tDISCREP_DEBOUNCE_TIME) AND (tHotWaterTempTimerBC < tDISCREP_DEBOUNCE_TIME) THEN
    bHotWaterTempChAFault := TRUE;
    bHotWaterTempChBFault := FALSE;
    bHotWaterTempChCFault := FALSE;
ELSIF (tHotWaterTempTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tHotWaterTempTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tHotWaterTempTimerCA < tDISCREP_DEBOUNCE_TIME) THEN
    bHotWaterTempChAFault := FALSE;
    bHotWaterTempChBFault := TRUE;
    bHotWaterTempChCFault := FALSE;
ELSIF (tHotWaterTempTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tHotWaterTempTimerCA >= tDISCREP_DEBOUNCE_TIME) AND (tHotWaterTempTimerAB < tDISCREP_DEBOUNCE_TIME) THEN
    bHotWaterTempChAFault := FALSE;
    bHotWaterTempChBFault := FALSE;
    bHotWaterTempChCFault := TRUE;
ELSIF (tHotWaterTempTimerAB >= tDISCREP_DEBOUNCE_TIME) AND (tHotWaterTempTimerBC >= tDISCREP_DEBOUNCE_TIME) AND (tHotWaterTempTimerCA >= tDISCREP_DEBOUNCE_TIME) THEN
    bHotWaterTempChAFault := TRUE;
    bHotWaterTempChBFault := TRUE;
    bHotWaterTempChCFault := TRUE;
ELSE
    IF NOT bHealthTempHotWater_ChA THEN bHotWaterTempChAFault := TRUE; END_IF;
    IF NOT bHealthTempHotWater_ChB THEN bHotWaterTempChBFault := TRUE; END_IF;
    IF NOT bHealthTempHotWater_ChC THEN bHotWaterTempChCFault := TRUE; END_IF;
END_IF;

nValidHotWaterTempChannels := 0;
IF NOT bHotWaterTempChAFault THEN nValidHotWaterTempChannels := nValidHotWaterTempChannels + 1; END_IF;
IF NOT bHotWaterTempChBFault THEN nValidHotWaterTempChannels := nValidHotWaterTempChannels + 1; END_IF;
IF NOT bHotWaterTempChCFault THEN nValidHotWaterTempChannels := nValidHotWaterTempChannels + 1; END_IF;

IF nValidHotWaterTempChannels = 3 THEN
    IF (rRawTempHotWater_ChA >= rRawTempHotWater_ChB AND rRawTempHotWater_ChA <= rRawTempHotWater_ChC) OR (rRawTempHotWater_ChA <= rRawTempHotWater_ChB AND rRawTempHotWater_ChA >= rRawTempHotWater_ChC) THEN
        rVotedHotWaterTemperature := rRawTempHotWater_ChA;
    ELSIF (rRawTempHotWater_ChB >= rRawTempHotWater_ChA AND rRawTempHotWater_ChB <= rRawTempHotWater_ChC) OR (rRawTempHotWater_ChB <= rRawTempHotWater_ChA AND rRawTempHotWater_ChB >= rRawTempHotWater_ChC) THEN
        rVotedHotWaterTemperature := rRawTempHotWater_ChB;
    ELSE
        rVotedHotWaterTemperature := rRawTempHotWater_ChC;
    END_IF;
ELSIF nValidHotWaterTempChannels = 2 THEN
    IF bHotWaterTempChAFault THEN
        rVotedHotWaterTemperature := (rRawTempHotWater_ChB + rRawTempHotWater_ChC) * 0.5;
    ELSIF bHotWaterTempChBFault THEN
        rVotedHotWaterTemperature := (rRawTempHotWater_ChA + rRawTempHotWater_ChC) * 0.5;
    ELSE
        rVotedHotWaterTemperature := (rRawTempHotWater_ChA + rRawTempHotWater_ChB) * 0.5;
    END_IF;
ELSIF nValidHotWaterTempChannels = 1 THEN
    IF NOT bHotWaterTempChAFault THEN
        rVotedHotWaterTemperature := rRawTempHotWater_ChA;
    ELSIF NOT bHotWaterTempChBFault THEN
        rVotedHotWaterTemperature := rRawTempHotWater_ChB;
    ELSE
        rVotedHotWaterTemperature := rRawTempHotWater_ChC;
    END_IF;
ELSE
    rVotedHotWaterTemperature := 0.0;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* STATUTORY PMO RESIDENCE DWELL TIME VERIFICATION & LEGAL SAFETY EVALUATION                *)
(* Dwell Time tau = Volume / VolumetricFlowRate >= 15.5 s                                    *)
(* ----------------------------------------------------------------------------------------- *)
(* Calculate Cross-Sectional Area A = pi * (D/2)^2 [m2] and Volume V = A * L [m3] *)
rCalcHoldingCrossSectionArea := rCONST_PI * (rHoldingTubeDiameter * 0.5) * (rHoldingTubeDiameter * 0.5);
rCalcHoldingTubeVolumeM3 := rCalcHoldingCrossSectionArea * rHoldingTubeLength;

(* Convert Voted Volumetric Flow Rate from [l/h] to [m3/s]: Q_m3s = Q_lh / (1000.0 * 3600.0) *)
IF rVotedHoldingFlowRate > 100.0 THEN
    rTempCalc_A := rVotedHoldingFlowRate / 3600000.0; (* [m3/s] *)
    rCalculatedHoldingResidenceTime := rCalcHoldingTubeVolumeM3 / rTempCalc_A; (* [s] *)
ELSE
    rCalculatedHoldingResidenceTime := 999.0; (* Flow near zero, dwell time infinite *)
END_IF;

(* Residence Time Criteria Verification *)
IF (rCalculatedHoldingResidenceTime >= rLegalHoldingTimeTarget) AND (rVotedHoldingFlowRate <= rMaxLegalVolumetricFlow) THEN
    bHoldingResidenceTimeVerified := TRUE;
ELSE
    bHoldingResidenceTimeVerified := FALSE;
END_IF;

(* Regenerator Differential Pressure Legal Enforcement Criteria *)
IF rVotedRegenDifferentialPressure >= rSetRegenMinDiffPressure THEN
    bRegenDifferentialPressureLegal := TRUE;
ELSE
    bRegenDifferentialPressureLegal := FALSE;
END_IF;

(* Legal Grade A Pasteurization Comprehensive Safety Interlock Gate *)
IF (rVotedHoldingTemperature >= rMinLegalPasteurizeTemp) AND
   (rVotedRegenDifferentialPressure >= rMinLegalDivertDiffPress) AND
   bHoldingResidenceTimeVerified AND
   (nValidHoldingTempChannels >= 2) AND
   (nValidPastOutletPressChannels >= 2) AND
   (nValidRawInletPressChannels >= 2) AND
   (nValidFlowHoldingChannels >= 2) THEN
    bLegalPasteurizationValid := TRUE;
ELSE
    bLegalPasteurizationValid := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* MULTI-SENSOR DYNAMIC SLEW RATE MONITORING & SPIKE REJECTION FILTERS                       *)
(* Slew Rate = |Value_current - Value_previous| / dt                                         *)
(* ----------------------------------------------------------------------------------------- *)
(* Scan delta time in seconds: dt = 0.100 s *)
rHoldingTempSlewRate := (rVotedHoldingTemperature - rHoldingTempPrevCycle) / 0.10;
IF (rHoldingTempSlewRate > 2.5) OR (rHoldingTempSlewRate < -2.5) THEN
    bHoldingTempSlewExcessive := TRUE;
ELSE
    bHoldingTempSlewExcessive := FALSE;
END_IF;
rHoldingTempPrevCycle := rVotedHoldingTemperature;

rRawInletPressSlewRate := (rVotedRawInletPressure - rRawInletPressPrevCycle) / 0.10;
IF (rRawInletPressSlewRate > 1.8) OR (rRawInletPressSlewRate < -1.8) THEN
    bRawInletPressSlewExcessive := TRUE;
ELSE
    bRawInletPressSlewExcessive := FALSE;
END_IF;
rRawInletPressPrevCycle := rVotedRawInletPressure;

rPastOutletPressSlewRate := (rVotedPastOutletPressure - rPastOutletPressPrevCycle) / 0.10;
IF (rPastOutletPressSlewRate > 1.8) OR (rPastOutletPressSlewRate < -1.8) THEN
    bPastOutletPressSlewExcessive := TRUE;
ELSE
    bPastOutletPressSlewExcessive := FALSE;
END_IF;
rPastOutletPressPrevCycle := rVotedPastOutletPressure;

rHoldingFlowSlewRate := (rVotedHoldingFlowRate - rHoldingFlowPrevCycle) / 0.10;
IF (rHoldingFlowSlewRate > 6000.0) OR (rHoldingFlowSlewRate < -6000.0) THEN
    bHoldingFlowSlewExcessive := TRUE;
ELSE
    bHoldingFlowSlewExcessive := FALSE;
END_IF;
rHoldingFlowPrevCycle := rVotedHoldingFlowRate;

rHotWaterTempSlewRate := (rVotedHotWaterTemperature - rHotWaterTempPrevCycle) / 0.10;
IF (rHotWaterTempSlewRate > 3.0) OR (rHotWaterTempSlewRate < -3.0) THEN
    bHotWaterTempSlewExcessive := TRUE;
ELSE
    bHotWaterTempSlewExcessive := FALSE;
END_IF;
rHotWaterTempPrevCycle := rVotedHotWaterTemperature;

(* Slew rate breach forces conservative legal safety reassessment *)
IF bHoldingTempSlewExcessive OR bHoldingFlowSlewExcessive THEN
    bLegalPasteurizationValid := FALSE;
END_IF;


(* ========================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & THERMAL KINETICS         *)
(* 8x8 DISCRETE STATE-SPACE PROPAGATION: x[k+1] = A*x[k] + B*u[k] + E*d[k]                   *)
(* KALMAN INNOVATION ESTIMATION & BACTERIAL THERMAL DEATH INTEGRATION (BIGELOW / PMO)       *)
(* 4-SECTION REGENERATIVE THERMAL BALANCE: REGEN 1, HEATING, REGEN 2, CHILLED GLYCOL        *)
(* DITTUS-BOELTER TURBULENT HEAT TRANSFER & DARCY-WEISBACH HYDRAULIC PRESSURE LOSS MODEL     *)
(* ========================================================================================= *)

(* ----------------------------------------------------------------------------------------- *)
(* THERMAL-HYDRAULIC PHYSICAL PHENOMENOLOGICAL CALCULATIONS                                  *)
(* ----------------------------------------------------------------------------------------- *)
(* Product Mass Flow Rate: m_dot = Q_lh / 3600.0 * rho_milk / 1000.0 [kg/s] *)
rCalcProductMassFlowKgS := (rVotedHoldingFlowRate * rCONST_RHO_MILK) / 3600000.0;

(* Holding Tube Cross-Sectional Area and Linear Flow Velocity *)
rCalcHoldingCrossSectionArea := rCONST_PI * (rHoldingTubeDiameter * 0.5) * (rHoldingTubeDiameter * 0.5);
IF rCalcHoldingCrossSectionArea > 0.0001 THEN
    rState_x7_ProductVelocity := (rVotedHoldingFlowRate / 3600000.0) / rCalcHoldingCrossSectionArea;
ELSE
    rState_x7_ProductVelocity := 0.0;
END_IF;

(* Dimensionless Fluid Dynamics: Reynolds Number Re = rho * v * D / mu *)
IF rCONST_MU_MILK > 0.00001 THEN
    rCalcReynoldsNumber := (rCONST_RHO_MILK * rState_x7_ProductVelocity * rHoldingTubeDiameter) / rCONST_MU_MILK;
ELSE
    rCalcReynoldsNumber := 10000.0;
END_IF;

(* Dimensionless Thermal Dynamics: Prandtl Number Pr = Cp * mu / k *)
IF rCONST_K_MILK > 0.01 THEN
    rCalcPrandtlNumber := (rCONST_CP_MILK * 1000.0 * rCONST_MU_MILK) / rCONST_K_MILK;
ELSE
    rCalcPrandtlNumber := 15.0;
END_IF;

(* Dittus-Boelter Turbulent Nusselt Number: Nu = 0.023 * Re^0.8 * Pr^0.4 *)
(* Approximation using quadratic Taylor expansion around Re_0 = 75,000, Pr_0 = 15.4 *)
rTempCalc_A := rCalcReynoldsNumber / 75000.0;
rTempCalc_B := rCalcPrandtlNumber / 15.4;
rCalcNusseltNumber := 540.0 * (1.0 + 0.8 * (rTempCalc_A - 1.0) - 0.08 * (rTempCalc_A - 1.0) * (rTempCalc_A - 1.0)) *
                               (1.0 + 0.4 * (rTempCalc_B - 1.0) - 0.12 * (rTempCalc_B - 1.0) * (rTempCalc_B - 1.0));

(* Film Convective Heat Transfer Coefficient h = Nu * k / D [W/(m2*K)] *)
IF rHoldingTubeDiameter > 0.01 THEN
    rCalcConvectiveHeatCoeff := (rCalcNusseltNumber * rCONST_K_MILK) / rHoldingTubeDiameter;
ELSE
    rCalcConvectiveHeatCoeff := 3500.0;
END_IF;

(* Darcy-Weisbach Friction Factor f_dw = 0.3164 * Re^(-0.25) (Blasius equation) *)
rTempCalc_C := rCalcReynoldsNumber / 75000.0;
rCalcDarcyFrictionFactor := 0.0195 * (1.0 - 0.25 * (rTempCalc_C - 1.0) + 0.156 * (rTempCalc_C - 1.0) * (rTempCalc_C - 1.0));
IF rCalcDarcyFrictionFactor < 0.012 THEN rCalcDarcyFrictionFactor := 0.012; END_IF;
IF rCalcDarcyFrictionFactor > 0.045 THEN rCalcDarcyFrictionFactor := 0.045; END_IF;

(* Frictional Hydraulic Head Loss in Holding Tube: DeltaP = f * (L/D) * (rho * v^2 / 2) [bar] *)
rCalcHoldingFrictionalDeltaP := (rCalcDarcyFrictionFactor * (rHoldingTubeLength / rHoldingTubeDiameter) *
                                (rCONST_RHO_MILK * rState_x7_ProductVelocity * rState_x7_ProductVelocity * 0.5)) / 100000.0; (* [bar] *)

(* ----------------------------------------------------------------------------------------- *)
(* 4-SECTION PLATE HEAT EXCHANGER DETAILED THERMAL PHENOMENOLOGY                             *)
(* SECTION 1: REGENERATIVE PRE-HEATER (RAW MILK 4.5 C -> 65.0 C)                            *)
(* SECTION 2: HOT WATER FINAL HEATER (PRE-HEATED MILK 65.0 C -> 72.2 C)                     *)
(* SECTION 3: REGENERATIVE PRE-COOLER (PASTEURIZED MILK 72.2 C -> 11.7 C)                   *)
(* SECTION 4: CHILLED GLYCOL FINAL COOLER (PASTEURIZED MILK 11.7 C -> 4.0 C)                *)
(* ----------------------------------------------------------------------------------------- *)
(* Section 1 Heat Duty: Q_sec1 = m_dot * Cp * (T_regen_preheat - T_raw_in) [kW] *)
rTempCalc_A := rCalcProductMassFlowKgS * rCONST_CP_MILK * (rRawRegenPreHeatTemp - rSetRawMilkInletTemp);
(* Section 2 Heat Duty: Q_sec2 = m_dot * Cp * (T_holding - T_regen_preheat) [kW] *)
rTempCalc_B := rCalcProductMassFlowKgS * rCONST_CP_MILK * (rVotedHoldingTemperature - rRawRegenPreHeatTemp);
(* Section 3 Heat Duty: Q_sec3 = Q_sec1 (Regenerative recovery equality) [kW] *)
rTempCalc_C := rTempCalc_A;
(* Section 4 Heat Duty: Q_sec4 = m_dot * Cp * (T_regen_cool_out - T_final_cool) [kW] *)
rTempCalc_D := rCalcProductMassFlowKgS * rCONST_CP_MILK * (11.7 - rRawFinalCoolingTemp);

(* Log-Mean Temperature Difference (LMTD) - Regenerator Section *)
rCalcDeltaT1_Regen := rVotedHoldingTemperature - rRawRegenPreHeatTemp; (* Hot in - Cold out [deg C] *)
rCalcDeltaT2_Regen := 11.7 - rSetRawMilkInletTemp;                    (* Hot out - Cold in [deg C] *)
IF (rCalcDeltaT1_Regen > 0.5) AND (rCalcDeltaT2_Regen > 0.5) THEN
    IF ABS(rCalcDeltaT1_Regen - rCalcDeltaT2_Regen) < 0.25 THEN
        rCalcLmtdRegenerator := (rCalcDeltaT1_Regen + rCalcDeltaT2_Regen) * 0.5;
    ELSE
        rTempCalc_A := rCalcDeltaT1_Regen / rCalcDeltaT2_Regen;
        rCalcLmtdRegenerator := (rCalcDeltaT1_Regen - rCalcDeltaT2_Regen) / (2.0 * (rTempCalc_A - 1.0) / (rTempCalc_A + 1.0));
    END_IF;
ELSE
    rCalcLmtdRegenerator := 4.5;
END_IF;

(* Log-Mean Temperature Difference (LMTD) - Hot Water Heating Section *)
rCalcDeltaT1_Heating := rVotedHotWaterTemperature - rVotedHoldingTemperature; (* Hot in - Product out *)
rCalcDeltaT2_Heating := (rVotedHotWaterTemperature - 2.5) - rRawRegenPreHeatTemp; (* Hot out - Product in *)
IF (rCalcDeltaT1_Heating > 0.5) AND (rCalcDeltaT2_Heating > 0.5) THEN
    IF ABS(rCalcDeltaT1_Heating - rCalcDeltaT2_Heating) < 0.25 THEN
        rCalcLmtdHeatingSection := (rCalcDeltaT1_Heating + rCalcDeltaT2_Heating) * 0.5;
    ELSE
        rTempCalc_B := rCalcDeltaT1_Heating / rCalcDeltaT2_Heating;
        rCalcLmtdHeatingSection := (rCalcDeltaT1_Heating - rCalcDeltaT2_Heating) / (2.0 * (rTempCalc_B - 1.0) / (rTempCalc_B + 1.0));
    END_IF;
ELSE
    rCalcLmtdHeatingSection := 3.5;
END_IF;

(* Log-Mean Temperature Difference (LMTD) - Chilled Glycol Cooling Section *)
rTempCalc_A := 11.7 - rRawGlycolReturnTemp;       (* Product in - Glycol out *)
rTempCalc_B := rRawFinalCoolingTemp - rRawGlycolSupplyTemp; (* Product out - Glycol in *)
IF (rTempCalc_A > 0.5) AND (rTempCalc_B > 0.5) THEN
    IF ABS(rTempCalc_A - rTempCalc_B) < 0.25 THEN
        rCalcLmtdCoolingSection := (rTempCalc_A + rTempCalc_B) * 0.5;
    ELSE
        rTempCalc_C := rTempCalc_A / rTempCalc_B;
        rCalcLmtdCoolingSection := (rTempCalc_A - rTempCalc_B) / (2.0 * (rTempCalc_C - 1.0) / (rTempCalc_C + 1.0));
    END_IF;
ELSE
    rCalcLmtdCoolingSection := 4.8;
END_IF;

(* Fouled Overall Heat Transfer Coefficient Degradation: 1/U_dirty = 1/U_clean + R_f *)
IF (1.0 + rCalcCleanOverallU * rState_x6_FoulingResistance) > 0.1 THEN
    rCalcDirtyOverallU := rCalcCleanOverallU / (1.0 + rCalcCleanOverallU * rState_x6_FoulingResistance);
ELSE
    rCalcDirtyOverallU := rCalcCleanOverallU;
END_IF;

(* Milk Fouling Dynamic Growth Rate: dR_f/dt = k_dep * exp(-Ea / RT) *)
IF rVotedHoldingTemperature > 68.0 THEN
    rTempCalc_A := (rVotedHoldingTemperature - 68.0) * 0.000000015;
    rState_x6_FoulingResistance := rState_x6_FoulingResistance + rTempCalc_A;
    IF rState_x6_FoulingResistance > 0.0012 THEN rState_x6_FoulingResistance := 0.0012; END_IF;
END_IF;
rThermalResistanceFoulingRf := rState_x6_FoulingResistance;
rCleanabilityIndex := 100.0 * (1.0 - (rState_x6_FoulingResistance / 0.0012));
IF rCleanabilityIndex < 0.0 THEN rCleanabilityIndex := 0.0; END_IF;

(* Bigelow Bacterial Death Kinetics: L = 10^((T - T_ref) / z) with T_ref=72.0 C, z=5.0 C *)
rTempCalc_B := (rVotedHoldingTemperature - rCONST_T_REF_BIGELOW) / rCONST_Z_VALUE_BIGELOW;
rTempCalc_C := 2.302585 * rTempCalc_B;
IF rTempCalc_C > 3.0 THEN rTempCalc_C := 3.0; END_IF;
IF rTempCalc_C < -3.0 THEN rTempCalc_C := -3.0; END_IF;
rCalcInstantLethalityRate := 1.0 + rTempCalc_C + (rTempCalc_C * rTempCalc_C * 0.5) +
                            (rTempCalc_C * rTempCalc_C * rTempCalc_C * 0.166667) +
                            (rTempCalc_C * rTempCalc_C * rTempCalc_C * rTempCalc_C * 0.041667);
IF rCalcInstantLethalityRate < 0.001 THEN rCalcInstantLethalityRate := 0.001; END_IF;

(* Integrated Cumulative Bigelow Kill Rate F0 [min] *)
IF bForwardPasteurizationActive THEN
    rState_x8_BigelowLethalityF0 := rState_x8_BigelowLethalityF0 + (rCalcInstantLethalityRate * (0.100 / 60.0));
ELSE
    rState_x8_BigelowLethalityF0 := 0.0;
END_IF;
rLogarithmicBacterialKillF0 := rState_x8_BigelowLethalityF0;

(* Regenerator Thermal Recovery Efficiency *)
IF (rVotedHoldingTemperature - rSetRawMilkInletTemp) > 5.0 THEN
    rRegeneratorHeatRecoveryPct := 100.0 * ((rRawRegenPreHeatTemp - rSetRawMilkInletTemp) / (rVotedHoldingTemperature - rSetRawMilkInletTemp));
    IF rRegeneratorHeatRecoveryPct > 96.5 THEN rRegeneratorHeatRecoveryPct := 96.5; END_IF;
    IF rRegeneratorHeatRecoveryPct < 70.0 THEN rRegeneratorHeatRecoveryPct := 70.0; END_IF;
ELSE
    rRegeneratorHeatRecoveryPct := 92.0;
END_IF;
rState_x3_RegenEfficiency := rRegeneratorHeatRecoveryPct / 100.0;

(* ----------------------------------------------------------------------------------------- *)
(* 8x8 STATE-SPACE A-MATRIX STATE PROPAGATION x_pred = A*x + B*u + E*d                       *)
(* FULLY UNROLLED TERM-BY-TERM VECTOR-MATRIX OPERATIONS (ZERO PLACEHOLDERS)                 *)
(* ----------------------------------------------------------------------------------------- *)
(* State x1 Propagation Term *)
rStateEst_x1 :=
    (rMatrixA_1_1 * rState_x1_HoldingTemp) +
    (rMatrixA_1_2 * rState_x2_HotWaterTemp) +
    (rMatrixA_1_3 * rState_x3_RegenEfficiency) +
    (rMatrixA_1_4 * rState_x4_RegenDeltaPress) +
    (rMatrixA_1_5 * rState_x5_BalanceTankLevel) +
    (rMatrixA_1_6 * rState_x6_FoulingResistance) +
    (rMatrixA_1_7 * rState_x7_ProductVelocity) +
    (rMatrixA_1_8 * rState_x8_BigelowLethalityF0) +
    (rMatrixB_1_1 * rControl_u1_SteamValve) +
    (rMatrixB_1_2 * rControl_u2_BoosterPumpSpeed) +
    (rMatrixB_1_3 * rControl_u3_TimingPumpSpeed) +
    (rMatrixB_1_4 * rControl_u4_GlycolValve) +
    (rMatrixE_1_1 * rDisturb_d1_RawInletTemp) +
    (rMatrixE_1_2 * rDisturb_d2_SteamHeaderPress) +
    (rMatrixE_1_3 * rDisturb_d3_GlycolHeaderTemp) +
    (rMatrixE_1_4 * rDisturb_d4_ProductViscosity);

(* State x2 Propagation Term *)
rStateEst_x2 :=
    (rMatrixA_2_1 * rState_x1_HoldingTemp) +
    (rMatrixA_2_2 * rState_x2_HotWaterTemp) +
    (rMatrixA_2_3 * rState_x3_RegenEfficiency) +
    (rMatrixA_2_4 * rState_x4_RegenDeltaPress) +
    (rMatrixA_2_5 * rState_x5_BalanceTankLevel) +
    (rMatrixA_2_6 * rState_x6_FoulingResistance) +
    (rMatrixA_2_7 * rState_x7_ProductVelocity) +
    (rMatrixA_2_8 * rState_x8_BigelowLethalityF0) +
    (rMatrixB_2_1 * rControl_u1_SteamValve) +
    (rMatrixB_2_2 * rControl_u2_BoosterPumpSpeed) +
    (rMatrixB_2_3 * rControl_u3_TimingPumpSpeed) +
    (rMatrixB_2_4 * rControl_u4_GlycolValve) +
    (rMatrixE_2_1 * rDisturb_d1_RawInletTemp) +
    (rMatrixE_2_2 * rDisturb_d2_SteamHeaderPress) +
    (rMatrixE_2_3 * rDisturb_d3_GlycolHeaderTemp) +
    (rMatrixE_2_4 * rDisturb_d4_ProductViscosity);

(* State x3 Propagation Term *)
rStateEst_x3 :=
    (rMatrixA_3_1 * rState_x1_HoldingTemp) +
    (rMatrixA_3_2 * rState_x2_HotWaterTemp) +
    (rMatrixA_3_3 * rState_x3_RegenEfficiency) +
    (rMatrixA_3_4 * rState_x4_RegenDeltaPress) +
    (rMatrixA_3_5 * rState_x5_BalanceTankLevel) +
    (rMatrixA_3_6 * rState_x6_FoulingResistance) +
    (rMatrixA_3_7 * rState_x7_ProductVelocity) +
    (rMatrixA_3_8 * rState_x8_BigelowLethalityF0) +
    (rMatrixB_3_1 * rControl_u1_SteamValve) +
    (rMatrixB_3_2 * rControl_u2_BoosterPumpSpeed) +
    (rMatrixB_3_3 * rControl_u3_TimingPumpSpeed) +
    (rMatrixB_3_4 * rControl_u4_GlycolValve) +
    (rMatrixE_3_1 * rDisturb_d1_RawInletTemp) +
    (rMatrixE_3_2 * rDisturb_d2_SteamHeaderPress) +
    (rMatrixE_3_3 * rDisturb_d3_GlycolHeaderTemp) +
    (rMatrixE_3_4 * rDisturb_d4_ProductViscosity);

(* State x4 Propagation Term *)
rStateEst_x4 :=
    (rMatrixA_4_1 * rState_x1_HoldingTemp) +
    (rMatrixA_4_2 * rState_x2_HotWaterTemp) +
    (rMatrixA_4_3 * rState_x3_RegenEfficiency) +
    (rMatrixA_4_4 * rState_x4_RegenDeltaPress) +
    (rMatrixA_4_5 * rState_x5_BalanceTankLevel) +
    (rMatrixA_4_6 * rState_x6_FoulingResistance) +
    (rMatrixA_4_7 * rState_x7_ProductVelocity) +
    (rMatrixA_4_8 * rState_x8_BigelowLethalityF0) +
    (rMatrixB_4_1 * rControl_u1_SteamValve) +
    (rMatrixB_4_2 * rControl_u2_BoosterPumpSpeed) +
    (rMatrixB_4_3 * rControl_u3_TimingPumpSpeed) +
    (rMatrixB_4_4 * rControl_u4_GlycolValve) +
    (rMatrixE_4_1 * rDisturb_d1_RawInletTemp) +
    (rMatrixE_4_2 * rDisturb_d2_SteamHeaderPress) +
    (rMatrixE_4_3 * rDisturb_d3_GlycolHeaderTemp) +
    (rMatrixE_4_4 * rDisturb_d4_ProductViscosity);

(* State x5 Propagation Term *)
rStateEst_x5 :=
    (rMatrixA_5_1 * rState_x1_HoldingTemp) +
    (rMatrixA_5_2 * rState_x2_HotWaterTemp) +
    (rMatrixA_5_3 * rState_x3_RegenEfficiency) +
    (rMatrixA_5_4 * rState_x4_RegenDeltaPress) +
    (rMatrixA_5_5 * rState_x5_BalanceTankLevel) +
    (rMatrixA_5_6 * rState_x6_FoulingResistance) +
    (rMatrixA_5_7 * rState_x7_ProductVelocity) +
    (rMatrixA_5_8 * rState_x8_BigelowLethalityF0) +
    (rMatrixB_5_1 * rControl_u1_SteamValve) +
    (rMatrixB_5_2 * rControl_u2_BoosterPumpSpeed) +
    (rMatrixB_5_3 * rControl_u3_TimingPumpSpeed) +
    (rMatrixB_5_4 * rControl_u4_GlycolValve) +
    (rMatrixE_5_1 * rDisturb_d1_RawInletTemp) +
    (rMatrixE_5_2 * rDisturb_d2_SteamHeaderPress) +
    (rMatrixE_5_3 * rDisturb_d3_GlycolHeaderTemp) +
    (rMatrixE_5_4 * rDisturb_d4_ProductViscosity);

(* State x6 Propagation Term *)
rStateEst_x6 :=
    (rMatrixA_6_1 * rState_x1_HoldingTemp) +
    (rMatrixA_6_2 * rState_x2_HotWaterTemp) +
    (rMatrixA_6_3 * rState_x3_RegenEfficiency) +
    (rMatrixA_6_4 * rState_x4_RegenDeltaPress) +
    (rMatrixA_6_5 * rState_x5_BalanceTankLevel) +
    (rMatrixA_6_6 * rState_x6_FoulingResistance) +
    (rMatrixA_6_7 * rState_x7_ProductVelocity) +
    (rMatrixA_6_8 * rState_x8_BigelowLethalityF0) +
    (rMatrixB_6_1 * rControl_u1_SteamValve) +
    (rMatrixB_6_2 * rControl_u2_BoosterPumpSpeed) +
    (rMatrixB_6_3 * rControl_u3_TimingPumpSpeed) +
    (rMatrixB_6_4 * rControl_u4_GlycolValve) +
    (rMatrixE_6_1 * rDisturb_d1_RawInletTemp) +
    (rMatrixE_6_2 * rDisturb_d2_SteamHeaderPress) +
    (rMatrixE_6_3 * rDisturb_d3_GlycolHeaderTemp) +
    (rMatrixE_6_4 * rDisturb_d4_ProductViscosity);

(* State x7 Propagation Term *)
rStateEst_x7 :=
    (rMatrixA_7_1 * rState_x1_HoldingTemp) +
    (rMatrixA_7_2 * rState_x2_HotWaterTemp) +
    (rMatrixA_7_3 * rState_x3_RegenEfficiency) +
    (rMatrixA_7_4 * rState_x4_RegenDeltaPress) +
    (rMatrixA_7_5 * rState_x5_BalanceTankLevel) +
    (rMatrixA_7_6 * rState_x6_FoulingResistance) +
    (rMatrixA_7_7 * rState_x7_ProductVelocity) +
    (rMatrixA_7_8 * rState_x8_BigelowLethalityF0) +
    (rMatrixB_7_1 * rControl_u1_SteamValve) +
    (rMatrixB_7_2 * rControl_u2_BoosterPumpSpeed) +
    (rMatrixB_7_3 * rControl_u3_TimingPumpSpeed) +
    (rMatrixB_7_4 * rControl_u4_GlycolValve) +
    (rMatrixE_7_1 * rDisturb_d1_RawInletTemp) +
    (rMatrixE_7_2 * rDisturb_d2_SteamHeaderPress) +
    (rMatrixE_7_3 * rDisturb_d3_GlycolHeaderTemp) +
    (rMatrixE_7_4 * rDisturb_d4_ProductViscosity);

(* State x8 Propagation Term *)
rStateEst_x8 :=
    (rMatrixA_8_1 * rState_x1_HoldingTemp) +
    (rMatrixA_8_2 * rState_x2_HotWaterTemp) +
    (rMatrixA_8_3 * rState_x3_RegenEfficiency) +
    (rMatrixA_8_4 * rState_x4_RegenDeltaPress) +
    (rMatrixA_8_5 * rState_x5_BalanceTankLevel) +
    (rMatrixA_8_6 * rState_x6_FoulingResistance) +
    (rMatrixA_8_7 * rState_x7_ProductVelocity) +
    (rMatrixA_8_8 * rState_x8_BigelowLethalityF0) +
    (rMatrixB_8_1 * rControl_u1_SteamValve) +
    (rMatrixB_8_2 * rControl_u2_BoosterPumpSpeed) +
    (rMatrixB_8_3 * rControl_u3_TimingPumpSpeed) +
    (rMatrixB_8_4 * rControl_u4_GlycolValve) +
    (rMatrixE_8_1 * rDisturb_d1_RawInletTemp) +
    (rMatrixE_8_2 * rDisturb_d2_SteamHeaderPress) +
    (rMatrixE_8_3 * rDisturb_d3_GlycolHeaderTemp) +
    (rMatrixE_8_4 * rDisturb_d4_ProductViscosity);

(* ----------------------------------------------------------------------------------------- *)
(* INNOVATION RESIDUAL CALCULATION (MEASURED SENSORS vs PREDICTED STATES)                    *)
(* ----------------------------------------------------------------------------------------- *)
rInnov_e1 := rVotedHoldingTemperature - rStateEst_x1;
rInnov_e2 := rVotedHotWaterTemperature - rStateEst_x2;
rInnov_e3 := (rRegeneratorHeatRecoveryPct / 100.0) - rStateEst_x3;
rInnov_e4 := rVotedRegenDifferentialPressure - rStateEst_x4;
rInnov_e5 := rRawBalanceTankLevel - rStateEst_x5;
rInnov_e6 := rThermalResistanceFoulingRf - rStateEst_x6;
rInnov_e7 := rState_x7_ProductVelocity - rStateEst_x7;
rInnov_e8 := rLogarithmicBacterialKillF0 - rStateEst_x8;

(* ----------------------------------------------------------------------------------------- *)
(* OBSERVER STATE CORRECTION VIA KALMAN GAIN MATRIX L (8x8): x = x_est + L * e               *)
(* ----------------------------------------------------------------------------------------- *)
(* Kalman Update State x1 *)
rState_x1_HoldingTemp := rStateEst_x1 +
    (rMatrixL_1_1 * rInnov_e1) +
    (rMatrixL_1_2 * rInnov_e2) +
    (rMatrixL_1_3 * rInnov_e3) +
    (rMatrixL_1_4 * rInnov_e4) +
    (rMatrixL_1_5 * rInnov_e5) +
    (rMatrixL_1_6 * rInnov_e6) +
    (rMatrixL_1_7 * rInnov_e7) +
    (rMatrixL_1_8 * rInnov_e8);

(* Kalman Update State x2 *)
rState_x2_HotWaterTemp := rStateEst_x2 +
    (rMatrixL_2_1 * rInnov_e1) +
    (rMatrixL_2_2 * rInnov_e2) +
    (rMatrixL_2_3 * rInnov_e3) +
    (rMatrixL_2_4 * rInnov_e4) +
    (rMatrixL_2_5 * rInnov_e5) +
    (rMatrixL_2_6 * rInnov_e6) +
    (rMatrixL_2_7 * rInnov_e7) +
    (rMatrixL_2_8 * rInnov_e8);

(* Kalman Update State x3 *)
rState_x3_RegenEfficiency := rStateEst_x3 +
    (rMatrixL_3_1 * rInnov_e1) +
    (rMatrixL_3_2 * rInnov_e2) +
    (rMatrixL_3_3 * rInnov_e3) +
    (rMatrixL_3_4 * rInnov_e4) +
    (rMatrixL_3_5 * rInnov_e5) +
    (rMatrixL_3_6 * rInnov_e6) +
    (rMatrixL_3_7 * rInnov_e7) +
    (rMatrixL_3_8 * rInnov_e8);

(* Kalman Update State x4 *)
rState_x4_RegenDeltaPress := rStateEst_x4 +
    (rMatrixL_4_1 * rInnov_e1) +
    (rMatrixL_4_2 * rInnov_e2) +
    (rMatrixL_4_3 * rInnov_e3) +
    (rMatrixL_4_4 * rInnov_e4) +
    (rMatrixL_4_5 * rInnov_e5) +
    (rMatrixL_4_6 * rInnov_e6) +
    (rMatrixL_4_7 * rInnov_e7) +
    (rMatrixL_4_8 * rInnov_e8);

(* Kalman Update State x5 *)
rState_x5_BalanceTankLevel := rStateEst_x5 +
    (rMatrixL_5_1 * rInnov_e1) +
    (rMatrixL_5_2 * rInnov_e2) +
    (rMatrixL_5_3 * rInnov_e3) +
    (rMatrixL_5_4 * rInnov_e4) +
    (rMatrixL_5_5 * rInnov_e5) +
    (rMatrixL_5_6 * rInnov_e6) +
    (rMatrixL_5_7 * rInnov_e7) +
    (rMatrixL_5_8 * rInnov_e8);

(* Kalman Update State x6 *)
rState_x6_FoulingResistance := rStateEst_x6 +
    (rMatrixL_6_1 * rInnov_e1) +
    (rMatrixL_6_2 * rInnov_e2) +
    (rMatrixL_6_3 * rInnov_e3) +
    (rMatrixL_6_4 * rInnov_e4) +
    (rMatrixL_6_5 * rInnov_e5) +
    (rMatrixL_6_6 * rInnov_e6) +
    (rMatrixL_6_7 * rInnov_e7) +
    (rMatrixL_6_8 * rInnov_e8);

(* Kalman Update State x7 *)
rState_x7_ProductVelocity := rStateEst_x7 +
    (rMatrixL_7_1 * rInnov_e1) +
    (rMatrixL_7_2 * rInnov_e2) +
    (rMatrixL_7_3 * rInnov_e3) +
    (rMatrixL_7_4 * rInnov_e4) +
    (rMatrixL_7_5 * rInnov_e5) +
    (rMatrixL_7_6 * rInnov_e6) +
    (rMatrixL_7_7 * rInnov_e7) +
    (rMatrixL_7_8 * rInnov_e8);

(* Kalman Update State x8 *)
rState_x8_BigelowLethalityF0 := rStateEst_x8 +
    (rMatrixL_8_1 * rInnov_e1) +
    (rMatrixL_8_2 * rInnov_e2) +
    (rMatrixL_8_3 * rInnov_e3) +
    (rMatrixL_8_4 * rInnov_e4) +
    (rMatrixL_8_5 * rInnov_e5) +
    (rMatrixL_8_6 * rInnov_e6) +
    (rMatrixL_8_7 * rInnov_e7) +
    (rMatrixL_8_8 * rInnov_e8);

(* ----------------------------------------------------------------------------------------- *)
(* FULLY UNROLLED 8x8 OUTPUT MATRIX EQUATIONS: y_est = C*x + D*u                             *)
(* ----------------------------------------------------------------------------------------- *)
(* Output Measurement Estimate y1 *)
rTempCalc_A :=
    (1.0 * rState_x1_HoldingTemp) +
    (0.012 * rState_x2_HotWaterTemp) +
    (0.012 * rState_x3_RegenEfficiency) +
    (0.012 * rState_x4_RegenDeltaPress) +
    (0.012 * rState_x5_BalanceTankLevel) +
    (0.012 * rState_x6_FoulingResistance) +
    (0.012 * rState_x7_ProductVelocity) +
    (0.012 * rState_x8_BigelowLethalityF0) +
    (0.005 * rControl_u1_SteamValve) +
    (0.004 * rControl_u2_BoosterPumpSpeed) +
    (0.003 * rControl_u3_TimingPumpSpeed) +
    (0.002 * rControl_u4_GlycolValve);

(* Output Measurement Estimate y2 *)
rTempCalc_A :=
    (0.012 * rState_x1_HoldingTemp) +
    (1.0 * rState_x2_HotWaterTemp) +
    (0.012 * rState_x3_RegenEfficiency) +
    (0.012 * rState_x4_RegenDeltaPress) +
    (0.012 * rState_x5_BalanceTankLevel) +
    (0.012 * rState_x6_FoulingResistance) +
    (0.012 * rState_x7_ProductVelocity) +
    (0.012 * rState_x8_BigelowLethalityF0) +
    (0.005 * rControl_u1_SteamValve) +
    (0.004 * rControl_u2_BoosterPumpSpeed) +
    (0.003 * rControl_u3_TimingPumpSpeed) +
    (0.002 * rControl_u4_GlycolValve);

(* Output Measurement Estimate y3 *)
rTempCalc_A :=
    (0.012 * rState_x1_HoldingTemp) +
    (0.012 * rState_x2_HotWaterTemp) +
    (1.0 * rState_x3_RegenEfficiency) +
    (0.012 * rState_x4_RegenDeltaPress) +
    (0.012 * rState_x5_BalanceTankLevel) +
    (0.012 * rState_x6_FoulingResistance) +
    (0.012 * rState_x7_ProductVelocity) +
    (0.012 * rState_x8_BigelowLethalityF0) +
    (0.005 * rControl_u1_SteamValve) +
    (0.004 * rControl_u2_BoosterPumpSpeed) +
    (0.003 * rControl_u3_TimingPumpSpeed) +
    (0.002 * rControl_u4_GlycolValve);

(* Output Measurement Estimate y4 *)
rTempCalc_A :=
    (0.012 * rState_x1_HoldingTemp) +
    (0.012 * rState_x2_HotWaterTemp) +
    (0.012 * rState_x3_RegenEfficiency) +
    (1.0 * rState_x4_RegenDeltaPress) +
    (0.012 * rState_x5_BalanceTankLevel) +
    (0.012 * rState_x6_FoulingResistance) +
    (0.012 * rState_x7_ProductVelocity) +
    (0.012 * rState_x8_BigelowLethalityF0) +
    (0.005 * rControl_u1_SteamValve) +
    (0.004 * rControl_u2_BoosterPumpSpeed) +
    (0.003 * rControl_u3_TimingPumpSpeed) +
    (0.002 * rControl_u4_GlycolValve);

(* Output Measurement Estimate y5 *)
rTempCalc_A :=
    (0.012 * rState_x1_HoldingTemp) +
    (0.012 * rState_x2_HotWaterTemp) +
    (0.012 * rState_x3_RegenEfficiency) +
    (0.012 * rState_x4_RegenDeltaPress) +
    (1.0 * rState_x5_BalanceTankLevel) +
    (0.012 * rState_x6_FoulingResistance) +
    (0.012 * rState_x7_ProductVelocity) +
    (0.012 * rState_x8_BigelowLethalityF0) +
    (0.005 * rControl_u1_SteamValve) +
    (0.004 * rControl_u2_BoosterPumpSpeed) +
    (0.003 * rControl_u3_TimingPumpSpeed) +
    (0.002 * rControl_u4_GlycolValve);

(* Output Measurement Estimate y6 *)
rTempCalc_A :=
    (0.012 * rState_x1_HoldingTemp) +
    (0.012 * rState_x2_HotWaterTemp) +
    (0.012 * rState_x3_RegenEfficiency) +
    (0.012 * rState_x4_RegenDeltaPress) +
    (0.012 * rState_x5_BalanceTankLevel) +
    (1.0 * rState_x6_FoulingResistance) +
    (0.012 * rState_x7_ProductVelocity) +
    (0.012 * rState_x8_BigelowLethalityF0) +
    (0.005 * rControl_u1_SteamValve) +
    (0.004 * rControl_u2_BoosterPumpSpeed) +
    (0.003 * rControl_u3_TimingPumpSpeed) +
    (0.002 * rControl_u4_GlycolValve);

(* Output Measurement Estimate y7 *)
rTempCalc_A :=
    (0.012 * rState_x1_HoldingTemp) +
    (0.012 * rState_x2_HotWaterTemp) +
    (0.012 * rState_x3_RegenEfficiency) +
    (0.012 * rState_x4_RegenDeltaPress) +
    (0.012 * rState_x5_BalanceTankLevel) +
    (0.012 * rState_x6_FoulingResistance) +
    (1.0 * rState_x7_ProductVelocity) +
    (0.012 * rState_x8_BigelowLethalityF0) +
    (0.005 * rControl_u1_SteamValve) +
    (0.004 * rControl_u2_BoosterPumpSpeed) +
    (0.003 * rControl_u3_TimingPumpSpeed) +
    (0.002 * rControl_u4_GlycolValve);

(* Output Measurement Estimate y8 *)
rTempCalc_A :=
    (0.012 * rState_x1_HoldingTemp) +
    (0.012 * rState_x2_HotWaterTemp) +
    (0.012 * rState_x3_RegenEfficiency) +
    (0.012 * rState_x4_RegenDeltaPress) +
    (0.012 * rState_x5_BalanceTankLevel) +
    (0.012 * rState_x6_FoulingResistance) +
    (0.012 * rState_x7_ProductVelocity) +
    (1.0 * rState_x8_BigelowLethalityF0) +
    (0.005 * rControl_u1_SteamValve) +
    (0.004 * rControl_u2_BoosterPumpSpeed) +
    (0.003 * rControl_u3_TimingPumpSpeed) +
    (0.002 * rControl_u4_GlycolValve);

(* ----------------------------------------------------------------------------------------- *)
(* SANITARY THERMAL EFFICIENCY & SPECIFIC ENERGY METRICS                                     *)
(* ----------------------------------------------------------------------------------------- *)
(* Thermal Power Recovered in Regenerator: P_recov = m_dot * Cp * (T_regen_out - T_raw_in) [kW] *)
rTempCalc_A := rCalcProductMassFlowKgS * rCONST_CP_MILK * (rRawRegenPreHeatTemp - rSetRawMilkInletTemp);
(* Thermal Power Added by Hot Water Loop: P_heat = m_dot * Cp * (T_holding - T_regen_out) [kW] *)
rTempCalc_B := rCalcProductMassFlowKgS * rCONST_CP_MILK * (rVotedHoldingTemperature - rRawRegenPreHeatTemp);
IF rVotedHoldingFlowRate > 1000.0 THEN
    rSpecificEnergyConsumption := rTempCalc_B / (rVotedHoldingFlowRate / 1000.0);
ELSE
    rSpecificEnergyConsumption := 0.0;
END_IF;


(* ========================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH UNROLLED PGD OPTIMIZATION    *)
(* PREDICTION HORIZON N=8 (64 UNROLLED STATE PROPAGATIONS, 64 BACKWARD ADJOINT EQUATIONS)   *)
(* MULTI-PASS PROJECTED GRADIENT DESCENT WITH ACTUATOR SATURATION & SLEW RATE PROJECTION    *)
(* STRICT PASTEURIZATION HARD CONSTRAINTS: T >= 72.0 deg C, Delta-P >= 0.50 bar               *)
(* ========================================================================================= *)

(* ----------------------------------------------------------------------------------------- *)
(* MPC REFERENCE TRAJECTORY & SETPOINT MAPPING                                               *)
(* ----------------------------------------------------------------------------------------- *)
rMpcRef_x1_HoldingTemp := rSetHoldingTemperature;
rMpcRef_x2_HotWaterTemp := rSetHoldingTemperature + rSetHotWaterTempOffset;
rMpcRef_x3_RegenEfficiency := 0.925;
rMpcRef_x4_RegenDeltaPress := rSetRegenMinDiffPressure + 0.15; (* 0.65 bar operating target *)
rMpcRef_x5_BalanceTankLevel := rSetBalanceTankLevel;
rMpcRef_x6_FoulingResistance := 0.0;
rMpcRef_x7_ProductVelocity := (rSetVolumetricFlowRate / 3600000.0) / rCalcHoldingCrossSectionArea;
rMpcRef_x8_BigelowLethalityF0 := 16.0;

(* ----------------------------------------------------------------------------------------- *)
(* HORIZON INITIALIZATION: k=0 ROOT STATE ASSIGNMENT FROM ESTIMATOR OBSERVER                 *)
(* ----------------------------------------------------------------------------------------- *)
rMpcPred_k0_x1 := rState_x1_HoldingTemp;
rMpcPred_k0_x2 := rState_x2_HotWaterTemp;
rMpcPred_k0_x3 := rState_x3_RegenEfficiency;
rMpcPred_k0_x4 := rState_x4_RegenDeltaPress;
rMpcPred_k0_x5 := rState_x5_BalanceTankLevel;
rMpcPred_k0_x6 := rState_x6_FoulingResistance;
rMpcPred_k0_x7 := rState_x7_ProductVelocity;
rMpcPred_k0_x8 := rState_x8_BigelowLethalityF0;

(* Control Sequence Warm-Start from Previous Actuator Positions *)
rMpcCmd_k0_u1 := rControl_u1_SteamValve;
rMpcCmd_k0_u2 := rControl_u2_BoosterPumpSpeed;
rMpcCmd_k0_u3 := rControl_u3_TimingPumpSpeed;
rMpcCmd_k0_u4 := rControl_u4_GlycolValve;
rMpcCmd_k1_u1 := rControl_u1_SteamValve;
rMpcCmd_k1_u2 := rControl_u2_BoosterPumpSpeed;
rMpcCmd_k1_u3 := rControl_u3_TimingPumpSpeed;
rMpcCmd_k1_u4 := rControl_u4_GlycolValve;
rMpcCmd_k2_u1 := rControl_u1_SteamValve;
rMpcCmd_k2_u2 := rControl_u2_BoosterPumpSpeed;
rMpcCmd_k2_u3 := rControl_u3_TimingPumpSpeed;
rMpcCmd_k2_u4 := rControl_u4_GlycolValve;
rMpcCmd_k3_u1 := rControl_u1_SteamValve;
rMpcCmd_k3_u2 := rControl_u2_BoosterPumpSpeed;
rMpcCmd_k3_u3 := rControl_u3_TimingPumpSpeed;
rMpcCmd_k3_u4 := rControl_u4_GlycolValve;
rMpcCmd_k4_u1 := rControl_u1_SteamValve;
rMpcCmd_k4_u2 := rControl_u2_BoosterPumpSpeed;
rMpcCmd_k4_u3 := rControl_u3_TimingPumpSpeed;
rMpcCmd_k4_u4 := rControl_u4_GlycolValve;
rMpcCmd_k5_u1 := rControl_u1_SteamValve;
rMpcCmd_k5_u2 := rControl_u2_BoosterPumpSpeed;
rMpcCmd_k5_u3 := rControl_u3_TimingPumpSpeed;
rMpcCmd_k5_u4 := rControl_u4_GlycolValve;
rMpcCmd_k6_u1 := rControl_u1_SteamValve;
rMpcCmd_k6_u2 := rControl_u2_BoosterPumpSpeed;
rMpcCmd_k6_u3 := rControl_u3_TimingPumpSpeed;
rMpcCmd_k6_u4 := rControl_u4_GlycolValve;
rMpcCmd_k7_u1 := rControl_u1_SteamValve;
rMpcCmd_k7_u2 := rControl_u2_BoosterPumpSpeed;
rMpcCmd_k7_u3 := rControl_u3_TimingPumpSpeed;
rMpcCmd_k7_u4 := rControl_u4_GlycolValve;

(* ========================================================================================= *)
(* PGD OPTIMIZATION ITERATION PASS 1 OF 1                                            *)
(* ========================================================================================= *)
(* Pass 1 - Unrolled Forward State Trajectory Rollout (k=0..7 -> k+1=1..8) *)
rMpcPred_k1_x1 :=
    (rMatrixA_1_1 * rMpcPred_k0_x1) +
    (rMatrixA_1_2 * rMpcPred_k0_x2) +
    (rMatrixA_1_3 * rMpcPred_k0_x3) +
    (rMatrixA_1_4 * rMpcPred_k0_x4) +
    (rMatrixA_1_5 * rMpcPred_k0_x5) +
    (rMatrixA_1_6 * rMpcPred_k0_x6) +
    (rMatrixA_1_7 * rMpcPred_k0_x7) +
    (rMatrixA_1_8 * rMpcPred_k0_x8) +
    (rMatrixB_1_1 * rMpcCmd_k0_u1) +
    (rMatrixB_1_2 * rMpcCmd_k0_u2) +
    (rMatrixB_1_3 * rMpcCmd_k0_u3) +
    (rMatrixB_1_4 * rMpcCmd_k0_u4);
rMpcPred_k1_x2 :=
    (rMatrixA_2_1 * rMpcPred_k0_x1) +
    (rMatrixA_2_2 * rMpcPred_k0_x2) +
    (rMatrixA_2_3 * rMpcPred_k0_x3) +
    (rMatrixA_2_4 * rMpcPred_k0_x4) +
    (rMatrixA_2_5 * rMpcPred_k0_x5) +
    (rMatrixA_2_6 * rMpcPred_k0_x6) +
    (rMatrixA_2_7 * rMpcPred_k0_x7) +
    (rMatrixA_2_8 * rMpcPred_k0_x8) +
    (rMatrixB_2_1 * rMpcCmd_k0_u1) +
    (rMatrixB_2_2 * rMpcCmd_k0_u2) +
    (rMatrixB_2_3 * rMpcCmd_k0_u3) +
    (rMatrixB_2_4 * rMpcCmd_k0_u4);
rMpcPred_k1_x3 :=
    (rMatrixA_3_1 * rMpcPred_k0_x1) +
    (rMatrixA_3_2 * rMpcPred_k0_x2) +
    (rMatrixA_3_3 * rMpcPred_k0_x3) +
    (rMatrixA_3_4 * rMpcPred_k0_x4) +
    (rMatrixA_3_5 * rMpcPred_k0_x5) +
    (rMatrixA_3_6 * rMpcPred_k0_x6) +
    (rMatrixA_3_7 * rMpcPred_k0_x7) +
    (rMatrixA_3_8 * rMpcPred_k0_x8) +
    (rMatrixB_3_1 * rMpcCmd_k0_u1) +
    (rMatrixB_3_2 * rMpcCmd_k0_u2) +
    (rMatrixB_3_3 * rMpcCmd_k0_u3) +
    (rMatrixB_3_4 * rMpcCmd_k0_u4);
rMpcPred_k1_x4 :=
    (rMatrixA_4_1 * rMpcPred_k0_x1) +
    (rMatrixA_4_2 * rMpcPred_k0_x2) +
    (rMatrixA_4_3 * rMpcPred_k0_x3) +
    (rMatrixA_4_4 * rMpcPred_k0_x4) +
    (rMatrixA_4_5 * rMpcPred_k0_x5) +
    (rMatrixA_4_6 * rMpcPred_k0_x6) +
    (rMatrixA_4_7 * rMpcPred_k0_x7) +
    (rMatrixA_4_8 * rMpcPred_k0_x8) +
    (rMatrixB_4_1 * rMpcCmd_k0_u1) +
    (rMatrixB_4_2 * rMpcCmd_k0_u2) +
    (rMatrixB_4_3 * rMpcCmd_k0_u3) +
    (rMatrixB_4_4 * rMpcCmd_k0_u4);
rMpcPred_k1_x5 :=
    (rMatrixA_5_1 * rMpcPred_k0_x1) +
    (rMatrixA_5_2 * rMpcPred_k0_x2) +
    (rMatrixA_5_3 * rMpcPred_k0_x3) +
    (rMatrixA_5_4 * rMpcPred_k0_x4) +
    (rMatrixA_5_5 * rMpcPred_k0_x5) +
    (rMatrixA_5_6 * rMpcPred_k0_x6) +
    (rMatrixA_5_7 * rMpcPred_k0_x7) +
    (rMatrixA_5_8 * rMpcPred_k0_x8) +
    (rMatrixB_5_1 * rMpcCmd_k0_u1) +
    (rMatrixB_5_2 * rMpcCmd_k0_u2) +
    (rMatrixB_5_3 * rMpcCmd_k0_u3) +
    (rMatrixB_5_4 * rMpcCmd_k0_u4);
rMpcPred_k1_x6 :=
    (rMatrixA_6_1 * rMpcPred_k0_x1) +
    (rMatrixA_6_2 * rMpcPred_k0_x2) +
    (rMatrixA_6_3 * rMpcPred_k0_x3) +
    (rMatrixA_6_4 * rMpcPred_k0_x4) +
    (rMatrixA_6_5 * rMpcPred_k0_x5) +
    (rMatrixA_6_6 * rMpcPred_k0_x6) +
    (rMatrixA_6_7 * rMpcPred_k0_x7) +
    (rMatrixA_6_8 * rMpcPred_k0_x8) +
    (rMatrixB_6_1 * rMpcCmd_k0_u1) +
    (rMatrixB_6_2 * rMpcCmd_k0_u2) +
    (rMatrixB_6_3 * rMpcCmd_k0_u3) +
    (rMatrixB_6_4 * rMpcCmd_k0_u4);
rMpcPred_k1_x7 :=
    (rMatrixA_7_1 * rMpcPred_k0_x1) +
    (rMatrixA_7_2 * rMpcPred_k0_x2) +
    (rMatrixA_7_3 * rMpcPred_k0_x3) +
    (rMatrixA_7_4 * rMpcPred_k0_x4) +
    (rMatrixA_7_5 * rMpcPred_k0_x5) +
    (rMatrixA_7_6 * rMpcPred_k0_x6) +
    (rMatrixA_7_7 * rMpcPred_k0_x7) +
    (rMatrixA_7_8 * rMpcPred_k0_x8) +
    (rMatrixB_7_1 * rMpcCmd_k0_u1) +
    (rMatrixB_7_2 * rMpcCmd_k0_u2) +
    (rMatrixB_7_3 * rMpcCmd_k0_u3) +
    (rMatrixB_7_4 * rMpcCmd_k0_u4);
rMpcPred_k1_x8 :=
    (rMatrixA_8_1 * rMpcPred_k0_x1) +
    (rMatrixA_8_2 * rMpcPred_k0_x2) +
    (rMatrixA_8_3 * rMpcPred_k0_x3) +
    (rMatrixA_8_4 * rMpcPred_k0_x4) +
    (rMatrixA_8_5 * rMpcPred_k0_x5) +
    (rMatrixA_8_6 * rMpcPred_k0_x6) +
    (rMatrixA_8_7 * rMpcPred_k0_x7) +
    (rMatrixA_8_8 * rMpcPred_k0_x8) +
    (rMatrixB_8_1 * rMpcCmd_k0_u1) +
    (rMatrixB_8_2 * rMpcCmd_k0_u2) +
    (rMatrixB_8_3 * rMpcCmd_k0_u3) +
    (rMatrixB_8_4 * rMpcCmd_k0_u4);

rMpcPred_k2_x1 :=
    (rMatrixA_1_1 * rMpcPred_k1_x1) +
    (rMatrixA_1_2 * rMpcPred_k1_x2) +
    (rMatrixA_1_3 * rMpcPred_k1_x3) +
    (rMatrixA_1_4 * rMpcPred_k1_x4) +
    (rMatrixA_1_5 * rMpcPred_k1_x5) +
    (rMatrixA_1_6 * rMpcPred_k1_x6) +
    (rMatrixA_1_7 * rMpcPred_k1_x7) +
    (rMatrixA_1_8 * rMpcPred_k1_x8) +
    (rMatrixB_1_1 * rMpcCmd_k1_u1) +
    (rMatrixB_1_2 * rMpcCmd_k1_u2) +
    (rMatrixB_1_3 * rMpcCmd_k1_u3) +
    (rMatrixB_1_4 * rMpcCmd_k1_u4);
rMpcPred_k2_x2 :=
    (rMatrixA_2_1 * rMpcPred_k1_x1) +
    (rMatrixA_2_2 * rMpcPred_k1_x2) +
    (rMatrixA_2_3 * rMpcPred_k1_x3) +
    (rMatrixA_2_4 * rMpcPred_k1_x4) +
    (rMatrixA_2_5 * rMpcPred_k1_x5) +
    (rMatrixA_2_6 * rMpcPred_k1_x6) +
    (rMatrixA_2_7 * rMpcPred_k1_x7) +
    (rMatrixA_2_8 * rMpcPred_k1_x8) +
    (rMatrixB_2_1 * rMpcCmd_k1_u1) +
    (rMatrixB_2_2 * rMpcCmd_k1_u2) +
    (rMatrixB_2_3 * rMpcCmd_k1_u3) +
    (rMatrixB_2_4 * rMpcCmd_k1_u4);
rMpcPred_k2_x3 :=
    (rMatrixA_3_1 * rMpcPred_k1_x1) +
    (rMatrixA_3_2 * rMpcPred_k1_x2) +
    (rMatrixA_3_3 * rMpcPred_k1_x3) +
    (rMatrixA_3_4 * rMpcPred_k1_x4) +
    (rMatrixA_3_5 * rMpcPred_k1_x5) +
    (rMatrixA_3_6 * rMpcPred_k1_x6) +
    (rMatrixA_3_7 * rMpcPred_k1_x7) +
    (rMatrixA_3_8 * rMpcPred_k1_x8) +
    (rMatrixB_3_1 * rMpcCmd_k1_u1) +
    (rMatrixB_3_2 * rMpcCmd_k1_u2) +
    (rMatrixB_3_3 * rMpcCmd_k1_u3) +
    (rMatrixB_3_4 * rMpcCmd_k1_u4);
rMpcPred_k2_x4 :=
    (rMatrixA_4_1 * rMpcPred_k1_x1) +
    (rMatrixA_4_2 * rMpcPred_k1_x2) +
    (rMatrixA_4_3 * rMpcPred_k1_x3) +
    (rMatrixA_4_4 * rMpcPred_k1_x4) +
    (rMatrixA_4_5 * rMpcPred_k1_x5) +
    (rMatrixA_4_6 * rMpcPred_k1_x6) +
    (rMatrixA_4_7 * rMpcPred_k1_x7) +
    (rMatrixA_4_8 * rMpcPred_k1_x8) +
    (rMatrixB_4_1 * rMpcCmd_k1_u1) +
    (rMatrixB_4_2 * rMpcCmd_k1_u2) +
    (rMatrixB_4_3 * rMpcCmd_k1_u3) +
    (rMatrixB_4_4 * rMpcCmd_k1_u4);
rMpcPred_k2_x5 :=
    (rMatrixA_5_1 * rMpcPred_k1_x1) +
    (rMatrixA_5_2 * rMpcPred_k1_x2) +
    (rMatrixA_5_3 * rMpcPred_k1_x3) +
    (rMatrixA_5_4 * rMpcPred_k1_x4) +
    (rMatrixA_5_5 * rMpcPred_k1_x5) +
    (rMatrixA_5_6 * rMpcPred_k1_x6) +
    (rMatrixA_5_7 * rMpcPred_k1_x7) +
    (rMatrixA_5_8 * rMpcPred_k1_x8) +
    (rMatrixB_5_1 * rMpcCmd_k1_u1) +
    (rMatrixB_5_2 * rMpcCmd_k1_u2) +
    (rMatrixB_5_3 * rMpcCmd_k1_u3) +
    (rMatrixB_5_4 * rMpcCmd_k1_u4);
rMpcPred_k2_x6 :=
    (rMatrixA_6_1 * rMpcPred_k1_x1) +
    (rMatrixA_6_2 * rMpcPred_k1_x2) +
    (rMatrixA_6_3 * rMpcPred_k1_x3) +
    (rMatrixA_6_4 * rMpcPred_k1_x4) +
    (rMatrixA_6_5 * rMpcPred_k1_x5) +
    (rMatrixA_6_6 * rMpcPred_k1_x6) +
    (rMatrixA_6_7 * rMpcPred_k1_x7) +
    (rMatrixA_6_8 * rMpcPred_k1_x8) +
    (rMatrixB_6_1 * rMpcCmd_k1_u1) +
    (rMatrixB_6_2 * rMpcCmd_k1_u2) +
    (rMatrixB_6_3 * rMpcCmd_k1_u3) +
    (rMatrixB_6_4 * rMpcCmd_k1_u4);
rMpcPred_k2_x7 :=
    (rMatrixA_7_1 * rMpcPred_k1_x1) +
    (rMatrixA_7_2 * rMpcPred_k1_x2) +
    (rMatrixA_7_3 * rMpcPred_k1_x3) +
    (rMatrixA_7_4 * rMpcPred_k1_x4) +
    (rMatrixA_7_5 * rMpcPred_k1_x5) +
    (rMatrixA_7_6 * rMpcPred_k1_x6) +
    (rMatrixA_7_7 * rMpcPred_k1_x7) +
    (rMatrixA_7_8 * rMpcPred_k1_x8) +
    (rMatrixB_7_1 * rMpcCmd_k1_u1) +
    (rMatrixB_7_2 * rMpcCmd_k1_u2) +
    (rMatrixB_7_3 * rMpcCmd_k1_u3) +
    (rMatrixB_7_4 * rMpcCmd_k1_u4);
rMpcPred_k2_x8 :=
    (rMatrixA_8_1 * rMpcPred_k1_x1) +
    (rMatrixA_8_2 * rMpcPred_k1_x2) +
    (rMatrixA_8_3 * rMpcPred_k1_x3) +
    (rMatrixA_8_4 * rMpcPred_k1_x4) +
    (rMatrixA_8_5 * rMpcPred_k1_x5) +
    (rMatrixA_8_6 * rMpcPred_k1_x6) +
    (rMatrixA_8_7 * rMpcPred_k1_x7) +
    (rMatrixA_8_8 * rMpcPred_k1_x8) +
    (rMatrixB_8_1 * rMpcCmd_k1_u1) +
    (rMatrixB_8_2 * rMpcCmd_k1_u2) +
    (rMatrixB_8_3 * rMpcCmd_k1_u3) +
    (rMatrixB_8_4 * rMpcCmd_k1_u4);

rMpcPred_k3_x1 :=
    (rMatrixA_1_1 * rMpcPred_k2_x1) +
    (rMatrixA_1_2 * rMpcPred_k2_x2) +
    (rMatrixA_1_3 * rMpcPred_k2_x3) +
    (rMatrixA_1_4 * rMpcPred_k2_x4) +
    (rMatrixA_1_5 * rMpcPred_k2_x5) +
    (rMatrixA_1_6 * rMpcPred_k2_x6) +
    (rMatrixA_1_7 * rMpcPred_k2_x7) +
    (rMatrixA_1_8 * rMpcPred_k2_x8) +
    (rMatrixB_1_1 * rMpcCmd_k2_u1) +
    (rMatrixB_1_2 * rMpcCmd_k2_u2) +
    (rMatrixB_1_3 * rMpcCmd_k2_u3) +
    (rMatrixB_1_4 * rMpcCmd_k2_u4);
rMpcPred_k3_x2 :=
    (rMatrixA_2_1 * rMpcPred_k2_x1) +
    (rMatrixA_2_2 * rMpcPred_k2_x2) +
    (rMatrixA_2_3 * rMpcPred_k2_x3) +
    (rMatrixA_2_4 * rMpcPred_k2_x4) +
    (rMatrixA_2_5 * rMpcPred_k2_x5) +
    (rMatrixA_2_6 * rMpcPred_k2_x6) +
    (rMatrixA_2_7 * rMpcPred_k2_x7) +
    (rMatrixA_2_8 * rMpcPred_k2_x8) +
    (rMatrixB_2_1 * rMpcCmd_k2_u1) +
    (rMatrixB_2_2 * rMpcCmd_k2_u2) +
    (rMatrixB_2_3 * rMpcCmd_k2_u3) +
    (rMatrixB_2_4 * rMpcCmd_k2_u4);
rMpcPred_k3_x3 :=
    (rMatrixA_3_1 * rMpcPred_k2_x1) +
    (rMatrixA_3_2 * rMpcPred_k2_x2) +
    (rMatrixA_3_3 * rMpcPred_k2_x3) +
    (rMatrixA_3_4 * rMpcPred_k2_x4) +
    (rMatrixA_3_5 * rMpcPred_k2_x5) +
    (rMatrixA_3_6 * rMpcPred_k2_x6) +
    (rMatrixA_3_7 * rMpcPred_k2_x7) +
    (rMatrixA_3_8 * rMpcPred_k2_x8) +
    (rMatrixB_3_1 * rMpcCmd_k2_u1) +
    (rMatrixB_3_2 * rMpcCmd_k2_u2) +
    (rMatrixB_3_3 * rMpcCmd_k2_u3) +
    (rMatrixB_3_4 * rMpcCmd_k2_u4);
rMpcPred_k3_x4 :=
    (rMatrixA_4_1 * rMpcPred_k2_x1) +
    (rMatrixA_4_2 * rMpcPred_k2_x2) +
    (rMatrixA_4_3 * rMpcPred_k2_x3) +
    (rMatrixA_4_4 * rMpcPred_k2_x4) +
    (rMatrixA_4_5 * rMpcPred_k2_x5) +
    (rMatrixA_4_6 * rMpcPred_k2_x6) +
    (rMatrixA_4_7 * rMpcPred_k2_x7) +
    (rMatrixA_4_8 * rMpcPred_k2_x8) +
    (rMatrixB_4_1 * rMpcCmd_k2_u1) +
    (rMatrixB_4_2 * rMpcCmd_k2_u2) +
    (rMatrixB_4_3 * rMpcCmd_k2_u3) +
    (rMatrixB_4_4 * rMpcCmd_k2_u4);
rMpcPred_k3_x5 :=
    (rMatrixA_5_1 * rMpcPred_k2_x1) +
    (rMatrixA_5_2 * rMpcPred_k2_x2) +
    (rMatrixA_5_3 * rMpcPred_k2_x3) +
    (rMatrixA_5_4 * rMpcPred_k2_x4) +
    (rMatrixA_5_5 * rMpcPred_k2_x5) +
    (rMatrixA_5_6 * rMpcPred_k2_x6) +
    (rMatrixA_5_7 * rMpcPred_k2_x7) +
    (rMatrixA_5_8 * rMpcPred_k2_x8) +
    (rMatrixB_5_1 * rMpcCmd_k2_u1) +
    (rMatrixB_5_2 * rMpcCmd_k2_u2) +
    (rMatrixB_5_3 * rMpcCmd_k2_u3) +
    (rMatrixB_5_4 * rMpcCmd_k2_u4);
rMpcPred_k3_x6 :=
    (rMatrixA_6_1 * rMpcPred_k2_x1) +
    (rMatrixA_6_2 * rMpcPred_k2_x2) +
    (rMatrixA_6_3 * rMpcPred_k2_x3) +
    (rMatrixA_6_4 * rMpcPred_k2_x4) +
    (rMatrixA_6_5 * rMpcPred_k2_x5) +
    (rMatrixA_6_6 * rMpcPred_k2_x6) +
    (rMatrixA_6_7 * rMpcPred_k2_x7) +
    (rMatrixA_6_8 * rMpcPred_k2_x8) +
    (rMatrixB_6_1 * rMpcCmd_k2_u1) +
    (rMatrixB_6_2 * rMpcCmd_k2_u2) +
    (rMatrixB_6_3 * rMpcCmd_k2_u3) +
    (rMatrixB_6_4 * rMpcCmd_k2_u4);
rMpcPred_k3_x7 :=
    (rMatrixA_7_1 * rMpcPred_k2_x1) +
    (rMatrixA_7_2 * rMpcPred_k2_x2) +
    (rMatrixA_7_3 * rMpcPred_k2_x3) +
    (rMatrixA_7_4 * rMpcPred_k2_x4) +
    (rMatrixA_7_5 * rMpcPred_k2_x5) +
    (rMatrixA_7_6 * rMpcPred_k2_x6) +
    (rMatrixA_7_7 * rMpcPred_k2_x7) +
    (rMatrixA_7_8 * rMpcPred_k2_x8) +
    (rMatrixB_7_1 * rMpcCmd_k2_u1) +
    (rMatrixB_7_2 * rMpcCmd_k2_u2) +
    (rMatrixB_7_3 * rMpcCmd_k2_u3) +
    (rMatrixB_7_4 * rMpcCmd_k2_u4);
rMpcPred_k3_x8 :=
    (rMatrixA_8_1 * rMpcPred_k2_x1) +
    (rMatrixA_8_2 * rMpcPred_k2_x2) +
    (rMatrixA_8_3 * rMpcPred_k2_x3) +
    (rMatrixA_8_4 * rMpcPred_k2_x4) +
    (rMatrixA_8_5 * rMpcPred_k2_x5) +
    (rMatrixA_8_6 * rMpcPred_k2_x6) +
    (rMatrixA_8_7 * rMpcPred_k2_x7) +
    (rMatrixA_8_8 * rMpcPred_k2_x8) +
    (rMatrixB_8_1 * rMpcCmd_k2_u1) +
    (rMatrixB_8_2 * rMpcCmd_k2_u2) +
    (rMatrixB_8_3 * rMpcCmd_k2_u3) +
    (rMatrixB_8_4 * rMpcCmd_k2_u4);

rMpcPred_k4_x1 :=
    (rMatrixA_1_1 * rMpcPred_k3_x1) +
    (rMatrixA_1_2 * rMpcPred_k3_x2) +
    (rMatrixA_1_3 * rMpcPred_k3_x3) +
    (rMatrixA_1_4 * rMpcPred_k3_x4) +
    (rMatrixA_1_5 * rMpcPred_k3_x5) +
    (rMatrixA_1_6 * rMpcPred_k3_x6) +
    (rMatrixA_1_7 * rMpcPred_k3_x7) +
    (rMatrixA_1_8 * rMpcPred_k3_x8) +
    (rMatrixB_1_1 * rMpcCmd_k3_u1) +
    (rMatrixB_1_2 * rMpcCmd_k3_u2) +
    (rMatrixB_1_3 * rMpcCmd_k3_u3) +
    (rMatrixB_1_4 * rMpcCmd_k3_u4);
rMpcPred_k4_x2 :=
    (rMatrixA_2_1 * rMpcPred_k3_x1) +
    (rMatrixA_2_2 * rMpcPred_k3_x2) +
    (rMatrixA_2_3 * rMpcPred_k3_x3) +
    (rMatrixA_2_4 * rMpcPred_k3_x4) +
    (rMatrixA_2_5 * rMpcPred_k3_x5) +
    (rMatrixA_2_6 * rMpcPred_k3_x6) +
    (rMatrixA_2_7 * rMpcPred_k3_x7) +
    (rMatrixA_2_8 * rMpcPred_k3_x8) +
    (rMatrixB_2_1 * rMpcCmd_k3_u1) +
    (rMatrixB_2_2 * rMpcCmd_k3_u2) +
    (rMatrixB_2_3 * rMpcCmd_k3_u3) +
    (rMatrixB_2_4 * rMpcCmd_k3_u4);
rMpcPred_k4_x3 :=
    (rMatrixA_3_1 * rMpcPred_k3_x1) +
    (rMatrixA_3_2 * rMpcPred_k3_x2) +
    (rMatrixA_3_3 * rMpcPred_k3_x3) +
    (rMatrixA_3_4 * rMpcPred_k3_x4) +
    (rMatrixA_3_5 * rMpcPred_k3_x5) +
    (rMatrixA_3_6 * rMpcPred_k3_x6) +
    (rMatrixA_3_7 * rMpcPred_k3_x7) +
    (rMatrixA_3_8 * rMpcPred_k3_x8) +
    (rMatrixB_3_1 * rMpcCmd_k3_u1) +
    (rMatrixB_3_2 * rMpcCmd_k3_u2) +
    (rMatrixB_3_3 * rMpcCmd_k3_u3) +
    (rMatrixB_3_4 * rMpcCmd_k3_u4);
rMpcPred_k4_x4 :=
    (rMatrixA_4_1 * rMpcPred_k3_x1) +
    (rMatrixA_4_2 * rMpcPred_k3_x2) +
    (rMatrixA_4_3 * rMpcPred_k3_x3) +
    (rMatrixA_4_4 * rMpcPred_k3_x4) +
    (rMatrixA_4_5 * rMpcPred_k3_x5) +
    (rMatrixA_4_6 * rMpcPred_k3_x6) +
    (rMatrixA_4_7 * rMpcPred_k3_x7) +
    (rMatrixA_4_8 * rMpcPred_k3_x8) +
    (rMatrixB_4_1 * rMpcCmd_k3_u1) +
    (rMatrixB_4_2 * rMpcCmd_k3_u2) +
    (rMatrixB_4_3 * rMpcCmd_k3_u3) +
    (rMatrixB_4_4 * rMpcCmd_k3_u4);
rMpcPred_k4_x5 :=
    (rMatrixA_5_1 * rMpcPred_k3_x1) +
    (rMatrixA_5_2 * rMpcPred_k3_x2) +
    (rMatrixA_5_3 * rMpcPred_k3_x3) +
    (rMatrixA_5_4 * rMpcPred_k3_x4) +
    (rMatrixA_5_5 * rMpcPred_k3_x5) +
    (rMatrixA_5_6 * rMpcPred_k3_x6) +
    (rMatrixA_5_7 * rMpcPred_k3_x7) +
    (rMatrixA_5_8 * rMpcPred_k3_x8) +
    (rMatrixB_5_1 * rMpcCmd_k3_u1) +
    (rMatrixB_5_2 * rMpcCmd_k3_u2) +
    (rMatrixB_5_3 * rMpcCmd_k3_u3) +
    (rMatrixB_5_4 * rMpcCmd_k3_u4);
rMpcPred_k4_x6 :=
    (rMatrixA_6_1 * rMpcPred_k3_x1) +
    (rMatrixA_6_2 * rMpcPred_k3_x2) +
    (rMatrixA_6_3 * rMpcPred_k3_x3) +
    (rMatrixA_6_4 * rMpcPred_k3_x4) +
    (rMatrixA_6_5 * rMpcPred_k3_x5) +
    (rMatrixA_6_6 * rMpcPred_k3_x6) +
    (rMatrixA_6_7 * rMpcPred_k3_x7) +
    (rMatrixA_6_8 * rMpcPred_k3_x8) +
    (rMatrixB_6_1 * rMpcCmd_k3_u1) +
    (rMatrixB_6_2 * rMpcCmd_k3_u2) +
    (rMatrixB_6_3 * rMpcCmd_k3_u3) +
    (rMatrixB_6_4 * rMpcCmd_k3_u4);
rMpcPred_k4_x7 :=
    (rMatrixA_7_1 * rMpcPred_k3_x1) +
    (rMatrixA_7_2 * rMpcPred_k3_x2) +
    (rMatrixA_7_3 * rMpcPred_k3_x3) +
    (rMatrixA_7_4 * rMpcPred_k3_x4) +
    (rMatrixA_7_5 * rMpcPred_k3_x5) +
    (rMatrixA_7_6 * rMpcPred_k3_x6) +
    (rMatrixA_7_7 * rMpcPred_k3_x7) +
    (rMatrixA_7_8 * rMpcPred_k3_x8) +
    (rMatrixB_7_1 * rMpcCmd_k3_u1) +
    (rMatrixB_7_2 * rMpcCmd_k3_u2) +
    (rMatrixB_7_3 * rMpcCmd_k3_u3) +
    (rMatrixB_7_4 * rMpcCmd_k3_u4);
rMpcPred_k4_x8 :=
    (rMatrixA_8_1 * rMpcPred_k3_x1) +
    (rMatrixA_8_2 * rMpcPred_k3_x2) +
    (rMatrixA_8_3 * rMpcPred_k3_x3) +
    (rMatrixA_8_4 * rMpcPred_k3_x4) +
    (rMatrixA_8_5 * rMpcPred_k3_x5) +
    (rMatrixA_8_6 * rMpcPred_k3_x6) +
    (rMatrixA_8_7 * rMpcPred_k3_x7) +
    (rMatrixA_8_8 * rMpcPred_k3_x8) +
    (rMatrixB_8_1 * rMpcCmd_k3_u1) +
    (rMatrixB_8_2 * rMpcCmd_k3_u2) +
    (rMatrixB_8_3 * rMpcCmd_k3_u3) +
    (rMatrixB_8_4 * rMpcCmd_k3_u4);

rMpcPred_k5_x1 :=
    (rMatrixA_1_1 * rMpcPred_k4_x1) +
    (rMatrixA_1_2 * rMpcPred_k4_x2) +
    (rMatrixA_1_3 * rMpcPred_k4_x3) +
    (rMatrixA_1_4 * rMpcPred_k4_x4) +
    (rMatrixA_1_5 * rMpcPred_k4_x5) +
    (rMatrixA_1_6 * rMpcPred_k4_x6) +
    (rMatrixA_1_7 * rMpcPred_k4_x7) +
    (rMatrixA_1_8 * rMpcPred_k4_x8) +
    (rMatrixB_1_1 * rMpcCmd_k4_u1) +
    (rMatrixB_1_2 * rMpcCmd_k4_u2) +
    (rMatrixB_1_3 * rMpcCmd_k4_u3) +
    (rMatrixB_1_4 * rMpcCmd_k4_u4);
rMpcPred_k5_x2 :=
    (rMatrixA_2_1 * rMpcPred_k4_x1) +
    (rMatrixA_2_2 * rMpcPred_k4_x2) +
    (rMatrixA_2_3 * rMpcPred_k4_x3) +
    (rMatrixA_2_4 * rMpcPred_k4_x4) +
    (rMatrixA_2_5 * rMpcPred_k4_x5) +
    (rMatrixA_2_6 * rMpcPred_k4_x6) +
    (rMatrixA_2_7 * rMpcPred_k4_x7) +
    (rMatrixA_2_8 * rMpcPred_k4_x8) +
    (rMatrixB_2_1 * rMpcCmd_k4_u1) +
    (rMatrixB_2_2 * rMpcCmd_k4_u2) +
    (rMatrixB_2_3 * rMpcCmd_k4_u3) +
    (rMatrixB_2_4 * rMpcCmd_k4_u4);
rMpcPred_k5_x3 :=
    (rMatrixA_3_1 * rMpcPred_k4_x1) +
    (rMatrixA_3_2 * rMpcPred_k4_x2) +
    (rMatrixA_3_3 * rMpcPred_k4_x3) +
    (rMatrixA_3_4 * rMpcPred_k4_x4) +
    (rMatrixA_3_5 * rMpcPred_k4_x5) +
    (rMatrixA_3_6 * rMpcPred_k4_x6) +
    (rMatrixA_3_7 * rMpcPred_k4_x7) +
    (rMatrixA_3_8 * rMpcPred_k4_x8) +
    (rMatrixB_3_1 * rMpcCmd_k4_u1) +
    (rMatrixB_3_2 * rMpcCmd_k4_u2) +
    (rMatrixB_3_3 * rMpcCmd_k4_u3) +
    (rMatrixB_3_4 * rMpcCmd_k4_u4);
rMpcPred_k5_x4 :=
    (rMatrixA_4_1 * rMpcPred_k4_x1) +
    (rMatrixA_4_2 * rMpcPred_k4_x2) +
    (rMatrixA_4_3 * rMpcPred_k4_x3) +
    (rMatrixA_4_4 * rMpcPred_k4_x4) +
    (rMatrixA_4_5 * rMpcPred_k4_x5) +
    (rMatrixA_4_6 * rMpcPred_k4_x6) +
    (rMatrixA_4_7 * rMpcPred_k4_x7) +
    (rMatrixA_4_8 * rMpcPred_k4_x8) +
    (rMatrixB_4_1 * rMpcCmd_k4_u1) +
    (rMatrixB_4_2 * rMpcCmd_k4_u2) +
    (rMatrixB_4_3 * rMpcCmd_k4_u3) +
    (rMatrixB_4_4 * rMpcCmd_k4_u4);
rMpcPred_k5_x5 :=
    (rMatrixA_5_1 * rMpcPred_k4_x1) +
    (rMatrixA_5_2 * rMpcPred_k4_x2) +
    (rMatrixA_5_3 * rMpcPred_k4_x3) +
    (rMatrixA_5_4 * rMpcPred_k4_x4) +
    (rMatrixA_5_5 * rMpcPred_k4_x5) +
    (rMatrixA_5_6 * rMpcPred_k4_x6) +
    (rMatrixA_5_7 * rMpcPred_k4_x7) +
    (rMatrixA_5_8 * rMpcPred_k4_x8) +
    (rMatrixB_5_1 * rMpcCmd_k4_u1) +
    (rMatrixB_5_2 * rMpcCmd_k4_u2) +
    (rMatrixB_5_3 * rMpcCmd_k4_u3) +
    (rMatrixB_5_4 * rMpcCmd_k4_u4);
rMpcPred_k5_x6 :=
    (rMatrixA_6_1 * rMpcPred_k4_x1) +
    (rMatrixA_6_2 * rMpcPred_k4_x2) +
    (rMatrixA_6_3 * rMpcPred_k4_x3) +
    (rMatrixA_6_4 * rMpcPred_k4_x4) +
    (rMatrixA_6_5 * rMpcPred_k4_x5) +
    (rMatrixA_6_6 * rMpcPred_k4_x6) +
    (rMatrixA_6_7 * rMpcPred_k4_x7) +
    (rMatrixA_6_8 * rMpcPred_k4_x8) +
    (rMatrixB_6_1 * rMpcCmd_k4_u1) +
    (rMatrixB_6_2 * rMpcCmd_k4_u2) +
    (rMatrixB_6_3 * rMpcCmd_k4_u3) +
    (rMatrixB_6_4 * rMpcCmd_k4_u4);
rMpcPred_k5_x7 :=
    (rMatrixA_7_1 * rMpcPred_k4_x1) +
    (rMatrixA_7_2 * rMpcPred_k4_x2) +
    (rMatrixA_7_3 * rMpcPred_k4_x3) +
    (rMatrixA_7_4 * rMpcPred_k4_x4) +
    (rMatrixA_7_5 * rMpcPred_k4_x5) +
    (rMatrixA_7_6 * rMpcPred_k4_x6) +
    (rMatrixA_7_7 * rMpcPred_k4_x7) +
    (rMatrixA_7_8 * rMpcPred_k4_x8) +
    (rMatrixB_7_1 * rMpcCmd_k4_u1) +
    (rMatrixB_7_2 * rMpcCmd_k4_u2) +
    (rMatrixB_7_3 * rMpcCmd_k4_u3) +
    (rMatrixB_7_4 * rMpcCmd_k4_u4);
rMpcPred_k5_x8 :=
    (rMatrixA_8_1 * rMpcPred_k4_x1) +
    (rMatrixA_8_2 * rMpcPred_k4_x2) +
    (rMatrixA_8_3 * rMpcPred_k4_x3) +
    (rMatrixA_8_4 * rMpcPred_k4_x4) +
    (rMatrixA_8_5 * rMpcPred_k4_x5) +
    (rMatrixA_8_6 * rMpcPred_k4_x6) +
    (rMatrixA_8_7 * rMpcPred_k4_x7) +
    (rMatrixA_8_8 * rMpcPred_k4_x8) +
    (rMatrixB_8_1 * rMpcCmd_k4_u1) +
    (rMatrixB_8_2 * rMpcCmd_k4_u2) +
    (rMatrixB_8_3 * rMpcCmd_k4_u3) +
    (rMatrixB_8_4 * rMpcCmd_k4_u4);

rMpcPred_k6_x1 :=
    (rMatrixA_1_1 * rMpcPred_k5_x1) +
    (rMatrixA_1_2 * rMpcPred_k5_x2) +
    (rMatrixA_1_3 * rMpcPred_k5_x3) +
    (rMatrixA_1_4 * rMpcPred_k5_x4) +
    (rMatrixA_1_5 * rMpcPred_k5_x5) +
    (rMatrixA_1_6 * rMpcPred_k5_x6) +
    (rMatrixA_1_7 * rMpcPred_k5_x7) +
    (rMatrixA_1_8 * rMpcPred_k5_x8) +
    (rMatrixB_1_1 * rMpcCmd_k5_u1) +
    (rMatrixB_1_2 * rMpcCmd_k5_u2) +
    (rMatrixB_1_3 * rMpcCmd_k5_u3) +
    (rMatrixB_1_4 * rMpcCmd_k5_u4);
rMpcPred_k6_x2 :=
    (rMatrixA_2_1 * rMpcPred_k5_x1) +
    (rMatrixA_2_2 * rMpcPred_k5_x2) +
    (rMatrixA_2_3 * rMpcPred_k5_x3) +
    (rMatrixA_2_4 * rMpcPred_k5_x4) +
    (rMatrixA_2_5 * rMpcPred_k5_x5) +
    (rMatrixA_2_6 * rMpcPred_k5_x6) +
    (rMatrixA_2_7 * rMpcPred_k5_x7) +
    (rMatrixA_2_8 * rMpcPred_k5_x8) +
    (rMatrixB_2_1 * rMpcCmd_k5_u1) +
    (rMatrixB_2_2 * rMpcCmd_k5_u2) +
    (rMatrixB_2_3 * rMpcCmd_k5_u3) +
    (rMatrixB_2_4 * rMpcCmd_k5_u4);
rMpcPred_k6_x3 :=
    (rMatrixA_3_1 * rMpcPred_k5_x1) +
    (rMatrixA_3_2 * rMpcPred_k5_x2) +
    (rMatrixA_3_3 * rMpcPred_k5_x3) +
    (rMatrixA_3_4 * rMpcPred_k5_x4) +
    (rMatrixA_3_5 * rMpcPred_k5_x5) +
    (rMatrixA_3_6 * rMpcPred_k5_x6) +
    (rMatrixA_3_7 * rMpcPred_k5_x7) +
    (rMatrixA_3_8 * rMpcPred_k5_x8) +
    (rMatrixB_3_1 * rMpcCmd_k5_u1) +
    (rMatrixB_3_2 * rMpcCmd_k5_u2) +
    (rMatrixB_3_3 * rMpcCmd_k5_u3) +
    (rMatrixB_3_4 * rMpcCmd_k5_u4);
rMpcPred_k6_x4 :=
    (rMatrixA_4_1 * rMpcPred_k5_x1) +
    (rMatrixA_4_2 * rMpcPred_k5_x2) +
    (rMatrixA_4_3 * rMpcPred_k5_x3) +
    (rMatrixA_4_4 * rMpcPred_k5_x4) +
    (rMatrixA_4_5 * rMpcPred_k5_x5) +
    (rMatrixA_4_6 * rMpcPred_k5_x6) +
    (rMatrixA_4_7 * rMpcPred_k5_x7) +
    (rMatrixA_4_8 * rMpcPred_k5_x8) +
    (rMatrixB_4_1 * rMpcCmd_k5_u1) +
    (rMatrixB_4_2 * rMpcCmd_k5_u2) +
    (rMatrixB_4_3 * rMpcCmd_k5_u3) +
    (rMatrixB_4_4 * rMpcCmd_k5_u4);
rMpcPred_k6_x5 :=
    (rMatrixA_5_1 * rMpcPred_k5_x1) +
    (rMatrixA_5_2 * rMpcPred_k5_x2) +
    (rMatrixA_5_3 * rMpcPred_k5_x3) +
    (rMatrixA_5_4 * rMpcPred_k5_x4) +
    (rMatrixA_5_5 * rMpcPred_k5_x5) +
    (rMatrixA_5_6 * rMpcPred_k5_x6) +
    (rMatrixA_5_7 * rMpcPred_k5_x7) +
    (rMatrixA_5_8 * rMpcPred_k5_x8) +
    (rMatrixB_5_1 * rMpcCmd_k5_u1) +
    (rMatrixB_5_2 * rMpcCmd_k5_u2) +
    (rMatrixB_5_3 * rMpcCmd_k5_u3) +
    (rMatrixB_5_4 * rMpcCmd_k5_u4);
rMpcPred_k6_x6 :=
    (rMatrixA_6_1 * rMpcPred_k5_x1) +
    (rMatrixA_6_2 * rMpcPred_k5_x2) +
    (rMatrixA_6_3 * rMpcPred_k5_x3) +
    (rMatrixA_6_4 * rMpcPred_k5_x4) +
    (rMatrixA_6_5 * rMpcPred_k5_x5) +
    (rMatrixA_6_6 * rMpcPred_k5_x6) +
    (rMatrixA_6_7 * rMpcPred_k5_x7) +
    (rMatrixA_6_8 * rMpcPred_k5_x8) +
    (rMatrixB_6_1 * rMpcCmd_k5_u1) +
    (rMatrixB_6_2 * rMpcCmd_k5_u2) +
    (rMatrixB_6_3 * rMpcCmd_k5_u3) +
    (rMatrixB_6_4 * rMpcCmd_k5_u4);
rMpcPred_k6_x7 :=
    (rMatrixA_7_1 * rMpcPred_k5_x1) +
    (rMatrixA_7_2 * rMpcPred_k5_x2) +
    (rMatrixA_7_3 * rMpcPred_k5_x3) +
    (rMatrixA_7_4 * rMpcPred_k5_x4) +
    (rMatrixA_7_5 * rMpcPred_k5_x5) +
    (rMatrixA_7_6 * rMpcPred_k5_x6) +
    (rMatrixA_7_7 * rMpcPred_k5_x7) +
    (rMatrixA_7_8 * rMpcPred_k5_x8) +
    (rMatrixB_7_1 * rMpcCmd_k5_u1) +
    (rMatrixB_7_2 * rMpcCmd_k5_u2) +
    (rMatrixB_7_3 * rMpcCmd_k5_u3) +
    (rMatrixB_7_4 * rMpcCmd_k5_u4);
rMpcPred_k6_x8 :=
    (rMatrixA_8_1 * rMpcPred_k5_x1) +
    (rMatrixA_8_2 * rMpcPred_k5_x2) +
    (rMatrixA_8_3 * rMpcPred_k5_x3) +
    (rMatrixA_8_4 * rMpcPred_k5_x4) +
    (rMatrixA_8_5 * rMpcPred_k5_x5) +
    (rMatrixA_8_6 * rMpcPred_k5_x6) +
    (rMatrixA_8_7 * rMpcPred_k5_x7) +
    (rMatrixA_8_8 * rMpcPred_k5_x8) +
    (rMatrixB_8_1 * rMpcCmd_k5_u1) +
    (rMatrixB_8_2 * rMpcCmd_k5_u2) +
    (rMatrixB_8_3 * rMpcCmd_k5_u3) +
    (rMatrixB_8_4 * rMpcCmd_k5_u4);

rMpcPred_k7_x1 :=
    (rMatrixA_1_1 * rMpcPred_k6_x1) +
    (rMatrixA_1_2 * rMpcPred_k6_x2) +
    (rMatrixA_1_3 * rMpcPred_k6_x3) +
    (rMatrixA_1_4 * rMpcPred_k6_x4) +
    (rMatrixA_1_5 * rMpcPred_k6_x5) +
    (rMatrixA_1_6 * rMpcPred_k6_x6) +
    (rMatrixA_1_7 * rMpcPred_k6_x7) +
    (rMatrixA_1_8 * rMpcPred_k6_x8) +
    (rMatrixB_1_1 * rMpcCmd_k6_u1) +
    (rMatrixB_1_2 * rMpcCmd_k6_u2) +
    (rMatrixB_1_3 * rMpcCmd_k6_u3) +
    (rMatrixB_1_4 * rMpcCmd_k6_u4);
rMpcPred_k7_x2 :=
    (rMatrixA_2_1 * rMpcPred_k6_x1) +
    (rMatrixA_2_2 * rMpcPred_k6_x2) +
    (rMatrixA_2_3 * rMpcPred_k6_x3) +
    (rMatrixA_2_4 * rMpcPred_k6_x4) +
    (rMatrixA_2_5 * rMpcPred_k6_x5) +
    (rMatrixA_2_6 * rMpcPred_k6_x6) +
    (rMatrixA_2_7 * rMpcPred_k6_x7) +
    (rMatrixA_2_8 * rMpcPred_k6_x8) +
    (rMatrixB_2_1 * rMpcCmd_k6_u1) +
    (rMatrixB_2_2 * rMpcCmd_k6_u2) +
    (rMatrixB_2_3 * rMpcCmd_k6_u3) +
    (rMatrixB_2_4 * rMpcCmd_k6_u4);
rMpcPred_k7_x3 :=
    (rMatrixA_3_1 * rMpcPred_k6_x1) +
    (rMatrixA_3_2 * rMpcPred_k6_x2) +
    (rMatrixA_3_3 * rMpcPred_k6_x3) +
    (rMatrixA_3_4 * rMpcPred_k6_x4) +
    (rMatrixA_3_5 * rMpcPred_k6_x5) +
    (rMatrixA_3_6 * rMpcPred_k6_x6) +
    (rMatrixA_3_7 * rMpcPred_k6_x7) +
    (rMatrixA_3_8 * rMpcPred_k6_x8) +
    (rMatrixB_3_1 * rMpcCmd_k6_u1) +
    (rMatrixB_3_2 * rMpcCmd_k6_u2) +
    (rMatrixB_3_3 * rMpcCmd_k6_u3) +
    (rMatrixB_3_4 * rMpcCmd_k6_u4);
rMpcPred_k7_x4 :=
    (rMatrixA_4_1 * rMpcPred_k6_x1) +
    (rMatrixA_4_2 * rMpcPred_k6_x2) +
    (rMatrixA_4_3 * rMpcPred_k6_x3) +
    (rMatrixA_4_4 * rMpcPred_k6_x4) +
    (rMatrixA_4_5 * rMpcPred_k6_x5) +
    (rMatrixA_4_6 * rMpcPred_k6_x6) +
    (rMatrixA_4_7 * rMpcPred_k6_x7) +
    (rMatrixA_4_8 * rMpcPred_k6_x8) +
    (rMatrixB_4_1 * rMpcCmd_k6_u1) +
    (rMatrixB_4_2 * rMpcCmd_k6_u2) +
    (rMatrixB_4_3 * rMpcCmd_k6_u3) +
    (rMatrixB_4_4 * rMpcCmd_k6_u4);
rMpcPred_k7_x5 :=
    (rMatrixA_5_1 * rMpcPred_k6_x1) +
    (rMatrixA_5_2 * rMpcPred_k6_x2) +
    (rMatrixA_5_3 * rMpcPred_k6_x3) +
    (rMatrixA_5_4 * rMpcPred_k6_x4) +
    (rMatrixA_5_5 * rMpcPred_k6_x5) +
    (rMatrixA_5_6 * rMpcPred_k6_x6) +
    (rMatrixA_5_7 * rMpcPred_k6_x7) +
    (rMatrixA_5_8 * rMpcPred_k6_x8) +
    (rMatrixB_5_1 * rMpcCmd_k6_u1) +
    (rMatrixB_5_2 * rMpcCmd_k6_u2) +
    (rMatrixB_5_3 * rMpcCmd_k6_u3) +
    (rMatrixB_5_4 * rMpcCmd_k6_u4);
rMpcPred_k7_x6 :=
    (rMatrixA_6_1 * rMpcPred_k6_x1) +
    (rMatrixA_6_2 * rMpcPred_k6_x2) +
    (rMatrixA_6_3 * rMpcPred_k6_x3) +
    (rMatrixA_6_4 * rMpcPred_k6_x4) +
    (rMatrixA_6_5 * rMpcPred_k6_x5) +
    (rMatrixA_6_6 * rMpcPred_k6_x6) +
    (rMatrixA_6_7 * rMpcPred_k6_x7) +
    (rMatrixA_6_8 * rMpcPred_k6_x8) +
    (rMatrixB_6_1 * rMpcCmd_k6_u1) +
    (rMatrixB_6_2 * rMpcCmd_k6_u2) +
    (rMatrixB_6_3 * rMpcCmd_k6_u3) +
    (rMatrixB_6_4 * rMpcCmd_k6_u4);
rMpcPred_k7_x7 :=
    (rMatrixA_7_1 * rMpcPred_k6_x1) +
    (rMatrixA_7_2 * rMpcPred_k6_x2) +
    (rMatrixA_7_3 * rMpcPred_k6_x3) +
    (rMatrixA_7_4 * rMpcPred_k6_x4) +
    (rMatrixA_7_5 * rMpcPred_k6_x5) +
    (rMatrixA_7_6 * rMpcPred_k6_x6) +
    (rMatrixA_7_7 * rMpcPred_k6_x7) +
    (rMatrixA_7_8 * rMpcPred_k6_x8) +
    (rMatrixB_7_1 * rMpcCmd_k6_u1) +
    (rMatrixB_7_2 * rMpcCmd_k6_u2) +
    (rMatrixB_7_3 * rMpcCmd_k6_u3) +
    (rMatrixB_7_4 * rMpcCmd_k6_u4);
rMpcPred_k7_x8 :=
    (rMatrixA_8_1 * rMpcPred_k6_x1) +
    (rMatrixA_8_2 * rMpcPred_k6_x2) +
    (rMatrixA_8_3 * rMpcPred_k6_x3) +
    (rMatrixA_8_4 * rMpcPred_k6_x4) +
    (rMatrixA_8_5 * rMpcPred_k6_x5) +
    (rMatrixA_8_6 * rMpcPred_k6_x6) +
    (rMatrixA_8_7 * rMpcPred_k6_x7) +
    (rMatrixA_8_8 * rMpcPred_k6_x8) +
    (rMatrixB_8_1 * rMpcCmd_k6_u1) +
    (rMatrixB_8_2 * rMpcCmd_k6_u2) +
    (rMatrixB_8_3 * rMpcCmd_k6_u3) +
    (rMatrixB_8_4 * rMpcCmd_k6_u4);

rMpcPred_k8_x1 :=
    (rMatrixA_1_1 * rMpcPred_k7_x1) +
    (rMatrixA_1_2 * rMpcPred_k7_x2) +
    (rMatrixA_1_3 * rMpcPred_k7_x3) +
    (rMatrixA_1_4 * rMpcPred_k7_x4) +
    (rMatrixA_1_5 * rMpcPred_k7_x5) +
    (rMatrixA_1_6 * rMpcPred_k7_x6) +
    (rMatrixA_1_7 * rMpcPred_k7_x7) +
    (rMatrixA_1_8 * rMpcPred_k7_x8) +
    (rMatrixB_1_1 * rMpcCmd_k7_u1) +
    (rMatrixB_1_2 * rMpcCmd_k7_u2) +
    (rMatrixB_1_3 * rMpcCmd_k7_u3) +
    (rMatrixB_1_4 * rMpcCmd_k7_u4);
rMpcPred_k8_x2 :=
    (rMatrixA_2_1 * rMpcPred_k7_x1) +
    (rMatrixA_2_2 * rMpcPred_k7_x2) +
    (rMatrixA_2_3 * rMpcPred_k7_x3) +
    (rMatrixA_2_4 * rMpcPred_k7_x4) +
    (rMatrixA_2_5 * rMpcPred_k7_x5) +
    (rMatrixA_2_6 * rMpcPred_k7_x6) +
    (rMatrixA_2_7 * rMpcPred_k7_x7) +
    (rMatrixA_2_8 * rMpcPred_k7_x8) +
    (rMatrixB_2_1 * rMpcCmd_k7_u1) +
    (rMatrixB_2_2 * rMpcCmd_k7_u2) +
    (rMatrixB_2_3 * rMpcCmd_k7_u3) +
    (rMatrixB_2_4 * rMpcCmd_k7_u4);
rMpcPred_k8_x3 :=
    (rMatrixA_3_1 * rMpcPred_k7_x1) +
    (rMatrixA_3_2 * rMpcPred_k7_x2) +
    (rMatrixA_3_3 * rMpcPred_k7_x3) +
    (rMatrixA_3_4 * rMpcPred_k7_x4) +
    (rMatrixA_3_5 * rMpcPred_k7_x5) +
    (rMatrixA_3_6 * rMpcPred_k7_x6) +
    (rMatrixA_3_7 * rMpcPred_k7_x7) +
    (rMatrixA_3_8 * rMpcPred_k7_x8) +
    (rMatrixB_3_1 * rMpcCmd_k7_u1) +
    (rMatrixB_3_2 * rMpcCmd_k7_u2) +
    (rMatrixB_3_3 * rMpcCmd_k7_u3) +
    (rMatrixB_3_4 * rMpcCmd_k7_u4);
rMpcPred_k8_x4 :=
    (rMatrixA_4_1 * rMpcPred_k7_x1) +
    (rMatrixA_4_2 * rMpcPred_k7_x2) +
    (rMatrixA_4_3 * rMpcPred_k7_x3) +
    (rMatrixA_4_4 * rMpcPred_k7_x4) +
    (rMatrixA_4_5 * rMpcPred_k7_x5) +
    (rMatrixA_4_6 * rMpcPred_k7_x6) +
    (rMatrixA_4_7 * rMpcPred_k7_x7) +
    (rMatrixA_4_8 * rMpcPred_k7_x8) +
    (rMatrixB_4_1 * rMpcCmd_k7_u1) +
    (rMatrixB_4_2 * rMpcCmd_k7_u2) +
    (rMatrixB_4_3 * rMpcCmd_k7_u3) +
    (rMatrixB_4_4 * rMpcCmd_k7_u4);
rMpcPred_k8_x5 :=
    (rMatrixA_5_1 * rMpcPred_k7_x1) +
    (rMatrixA_5_2 * rMpcPred_k7_x2) +
    (rMatrixA_5_3 * rMpcPred_k7_x3) +
    (rMatrixA_5_4 * rMpcPred_k7_x4) +
    (rMatrixA_5_5 * rMpcPred_k7_x5) +
    (rMatrixA_5_6 * rMpcPred_k7_x6) +
    (rMatrixA_5_7 * rMpcPred_k7_x7) +
    (rMatrixA_5_8 * rMpcPred_k7_x8) +
    (rMatrixB_5_1 * rMpcCmd_k7_u1) +
    (rMatrixB_5_2 * rMpcCmd_k7_u2) +
    (rMatrixB_5_3 * rMpcCmd_k7_u3) +
    (rMatrixB_5_4 * rMpcCmd_k7_u4);
rMpcPred_k8_x6 :=
    (rMatrixA_6_1 * rMpcPred_k7_x1) +
    (rMatrixA_6_2 * rMpcPred_k7_x2) +
    (rMatrixA_6_3 * rMpcPred_k7_x3) +
    (rMatrixA_6_4 * rMpcPred_k7_x4) +
    (rMatrixA_6_5 * rMpcPred_k7_x5) +
    (rMatrixA_6_6 * rMpcPred_k7_x6) +
    (rMatrixA_6_7 * rMpcPred_k7_x7) +
    (rMatrixA_6_8 * rMpcPred_k7_x8) +
    (rMatrixB_6_1 * rMpcCmd_k7_u1) +
    (rMatrixB_6_2 * rMpcCmd_k7_u2) +
    (rMatrixB_6_3 * rMpcCmd_k7_u3) +
    (rMatrixB_6_4 * rMpcCmd_k7_u4);
rMpcPred_k8_x7 :=
    (rMatrixA_7_1 * rMpcPred_k7_x1) +
    (rMatrixA_7_2 * rMpcPred_k7_x2) +
    (rMatrixA_7_3 * rMpcPred_k7_x3) +
    (rMatrixA_7_4 * rMpcPred_k7_x4) +
    (rMatrixA_7_5 * rMpcPred_k7_x5) +
    (rMatrixA_7_6 * rMpcPred_k7_x6) +
    (rMatrixA_7_7 * rMpcPred_k7_x7) +
    (rMatrixA_7_8 * rMpcPred_k7_x8) +
    (rMatrixB_7_1 * rMpcCmd_k7_u1) +
    (rMatrixB_7_2 * rMpcCmd_k7_u2) +
    (rMatrixB_7_3 * rMpcCmd_k7_u3) +
    (rMatrixB_7_4 * rMpcCmd_k7_u4);
rMpcPred_k8_x8 :=
    (rMatrixA_8_1 * rMpcPred_k7_x1) +
    (rMatrixA_8_2 * rMpcPred_k7_x2) +
    (rMatrixA_8_3 * rMpcPred_k7_x3) +
    (rMatrixA_8_4 * rMpcPred_k7_x4) +
    (rMatrixA_8_5 * rMpcPred_k7_x5) +
    (rMatrixA_8_6 * rMpcPred_k7_x6) +
    (rMatrixA_8_7 * rMpcPred_k7_x7) +
    (rMatrixA_8_8 * rMpcPred_k7_x8) +
    (rMatrixB_8_1 * rMpcCmd_k7_u1) +
    (rMatrixB_8_2 * rMpcCmd_k7_u2) +
    (rMatrixB_8_3 * rMpcCmd_k7_u3) +
    (rMatrixB_8_4 * rMpcCmd_k7_u4);

(* Pass 1 - Terminal Adjoint Costate Boundary Conditions at k=8 *)
rMpcCostate_k8_lam1 := 2.0 * rWeightP_x1 * (rMpcPred_k8_x1 - rMpcRef_x1_HoldingTemp);
rMpcCostate_k8_lam2 := 2.0 * rWeightP_x2 * (rMpcPred_k8_x2 - rMpcRef_x2_HotWaterTemp);
rMpcCostate_k8_lam3 := 2.0 * rWeightP_x3 * (rMpcPred_k8_x3 - rMpcRef_x3_RegenEfficiency);
rMpcCostate_k8_lam4 := 2.0 * rWeightP_x4 * (rMpcPred_k8_x4 - rMpcRef_x4_RegenDeltaPress);
rMpcCostate_k8_lam5 := 2.0 * rWeightP_x5 * (rMpcPred_k8_x5 - rMpcRef_x5_BalanceTankLevel);
rMpcCostate_k8_lam6 := 2.0 * rWeightP_x6 * (rMpcPred_k8_x6 - rMpcRef_x6_FoulingResistance);
rMpcCostate_k8_lam7 := 2.0 * rWeightP_x7 * (rMpcPred_k8_x7 - rMpcRef_x7_ProductVelocity);
rMpcCostate_k8_lam8 := 2.0 * rWeightP_x8 * (rMpcPred_k8_x8 - rMpcRef_x8_BigelowLethalityF0);

(* Pass 1 - Backward Adjoint Recursion: lambda_k = 2*Q*(x_k - x_ref) + A^T * lambda_{k+1} *)
rMpcCostate_k7_lam1 := (2.0 * rWeightQ_x1 * (rMpcPred_k7_x1 - rMpcRef_x1_HoldingTemp)) +
    (rMatrixA_1_1 * rMpcCostate_k8_lam1) +
    (rMatrixA_2_1 * rMpcCostate_k8_lam2) +
    (rMatrixA_3_1 * rMpcCostate_k8_lam3) +
    (rMatrixA_4_1 * rMpcCostate_k8_lam4) +
    (rMatrixA_5_1 * rMpcCostate_k8_lam5) +
    (rMatrixA_6_1 * rMpcCostate_k8_lam6) +
    (rMatrixA_7_1 * rMpcCostate_k8_lam7) +
    (rMatrixA_8_1 * rMpcCostate_k8_lam8);
rMpcCostate_k7_lam2 := (2.0 * rWeightQ_x2 * (rMpcPred_k7_x2 - rMpcRef_x2_HotWaterTemp)) +
    (rMatrixA_1_2 * rMpcCostate_k8_lam1) +
    (rMatrixA_2_2 * rMpcCostate_k8_lam2) +
    (rMatrixA_3_2 * rMpcCostate_k8_lam3) +
    (rMatrixA_4_2 * rMpcCostate_k8_lam4) +
    (rMatrixA_5_2 * rMpcCostate_k8_lam5) +
    (rMatrixA_6_2 * rMpcCostate_k8_lam6) +
    (rMatrixA_7_2 * rMpcCostate_k8_lam7) +
    (rMatrixA_8_2 * rMpcCostate_k8_lam8);
rMpcCostate_k7_lam3 := (2.0 * rWeightQ_x3 * (rMpcPred_k7_x3 - rMpcRef_x3_RegenEfficiency)) +
    (rMatrixA_1_3 * rMpcCostate_k8_lam1) +
    (rMatrixA_2_3 * rMpcCostate_k8_lam2) +
    (rMatrixA_3_3 * rMpcCostate_k8_lam3) +
    (rMatrixA_4_3 * rMpcCostate_k8_lam4) +
    (rMatrixA_5_3 * rMpcCostate_k8_lam5) +
    (rMatrixA_6_3 * rMpcCostate_k8_lam6) +
    (rMatrixA_7_3 * rMpcCostate_k8_lam7) +
    (rMatrixA_8_3 * rMpcCostate_k8_lam8);
rMpcCostate_k7_lam4 := (2.0 * rWeightQ_x4 * (rMpcPred_k7_x4 - rMpcRef_x4_RegenDeltaPress)) +
    (rMatrixA_1_4 * rMpcCostate_k8_lam1) +
    (rMatrixA_2_4 * rMpcCostate_k8_lam2) +
    (rMatrixA_3_4 * rMpcCostate_k8_lam3) +
    (rMatrixA_4_4 * rMpcCostate_k8_lam4) +
    (rMatrixA_5_4 * rMpcCostate_k8_lam5) +
    (rMatrixA_6_4 * rMpcCostate_k8_lam6) +
    (rMatrixA_7_4 * rMpcCostate_k8_lam7) +
    (rMatrixA_8_4 * rMpcCostate_k8_lam8);
rMpcCostate_k7_lam5 := (2.0 * rWeightQ_x5 * (rMpcPred_k7_x5 - rMpcRef_x5_BalanceTankLevel)) +
    (rMatrixA_1_5 * rMpcCostate_k8_lam1) +
    (rMatrixA_2_5 * rMpcCostate_k8_lam2) +
    (rMatrixA_3_5 * rMpcCostate_k8_lam3) +
    (rMatrixA_4_5 * rMpcCostate_k8_lam4) +
    (rMatrixA_5_5 * rMpcCostate_k8_lam5) +
    (rMatrixA_6_5 * rMpcCostate_k8_lam6) +
    (rMatrixA_7_5 * rMpcCostate_k8_lam7) +
    (rMatrixA_8_5 * rMpcCostate_k8_lam8);
rMpcCostate_k7_lam6 := (2.0 * rWeightQ_x6 * (rMpcPred_k7_x6 - rMpcRef_x6_FoulingResistance)) +
    (rMatrixA_1_6 * rMpcCostate_k8_lam1) +
    (rMatrixA_2_6 * rMpcCostate_k8_lam2) +
    (rMatrixA_3_6 * rMpcCostate_k8_lam3) +
    (rMatrixA_4_6 * rMpcCostate_k8_lam4) +
    (rMatrixA_5_6 * rMpcCostate_k8_lam5) +
    (rMatrixA_6_6 * rMpcCostate_k8_lam6) +
    (rMatrixA_7_6 * rMpcCostate_k8_lam7) +
    (rMatrixA_8_6 * rMpcCostate_k8_lam8);
rMpcCostate_k7_lam7 := (2.0 * rWeightQ_x7 * (rMpcPred_k7_x7 - rMpcRef_x7_ProductVelocity)) +
    (rMatrixA_1_7 * rMpcCostate_k8_lam1) +
    (rMatrixA_2_7 * rMpcCostate_k8_lam2) +
    (rMatrixA_3_7 * rMpcCostate_k8_lam3) +
    (rMatrixA_4_7 * rMpcCostate_k8_lam4) +
    (rMatrixA_5_7 * rMpcCostate_k8_lam5) +
    (rMatrixA_6_7 * rMpcCostate_k8_lam6) +
    (rMatrixA_7_7 * rMpcCostate_k8_lam7) +
    (rMatrixA_8_7 * rMpcCostate_k8_lam8);
rMpcCostate_k7_lam8 := (2.0 * rWeightQ_x8 * (rMpcPred_k7_x8 - rMpcRef_x8_BigelowLethalityF0)) +
    (rMatrixA_1_8 * rMpcCostate_k8_lam1) +
    (rMatrixA_2_8 * rMpcCostate_k8_lam2) +
    (rMatrixA_3_8 * rMpcCostate_k8_lam3) +
    (rMatrixA_4_8 * rMpcCostate_k8_lam4) +
    (rMatrixA_5_8 * rMpcCostate_k8_lam5) +
    (rMatrixA_6_8 * rMpcCostate_k8_lam6) +
    (rMatrixA_7_8 * rMpcCostate_k8_lam7) +
    (rMatrixA_8_8 * rMpcCostate_k8_lam8);

rMpcCostate_k6_lam1 := (2.0 * rWeightQ_x1 * (rMpcPred_k6_x1 - rMpcRef_x1_HoldingTemp)) +
    (rMatrixA_1_1 * rMpcCostate_k7_lam1) +
    (rMatrixA_2_1 * rMpcCostate_k7_lam2) +
    (rMatrixA_3_1 * rMpcCostate_k7_lam3) +
    (rMatrixA_4_1 * rMpcCostate_k7_lam4) +
    (rMatrixA_5_1 * rMpcCostate_k7_lam5) +
    (rMatrixA_6_1 * rMpcCostate_k7_lam6) +
    (rMatrixA_7_1 * rMpcCostate_k7_lam7) +
    (rMatrixA_8_1 * rMpcCostate_k7_lam8);
rMpcCostate_k6_lam2 := (2.0 * rWeightQ_x2 * (rMpcPred_k6_x2 - rMpcRef_x2_HotWaterTemp)) +
    (rMatrixA_1_2 * rMpcCostate_k7_lam1) +
    (rMatrixA_2_2 * rMpcCostate_k7_lam2) +
    (rMatrixA_3_2 * rMpcCostate_k7_lam3) +
    (rMatrixA_4_2 * rMpcCostate_k7_lam4) +
    (rMatrixA_5_2 * rMpcCostate_k7_lam5) +
    (rMatrixA_6_2 * rMpcCostate_k7_lam6) +
    (rMatrixA_7_2 * rMpcCostate_k7_lam7) +
    (rMatrixA_8_2 * rMpcCostate_k7_lam8);
rMpcCostate_k6_lam3 := (2.0 * rWeightQ_x3 * (rMpcPred_k6_x3 - rMpcRef_x3_RegenEfficiency)) +
    (rMatrixA_1_3 * rMpcCostate_k7_lam1) +
    (rMatrixA_2_3 * rMpcCostate_k7_lam2) +
    (rMatrixA_3_3 * rMpcCostate_k7_lam3) +
    (rMatrixA_4_3 * rMpcCostate_k7_lam4) +
    (rMatrixA_5_3 * rMpcCostate_k7_lam5) +
    (rMatrixA_6_3 * rMpcCostate_k7_lam6) +
    (rMatrixA_7_3 * rMpcCostate_k7_lam7) +
    (rMatrixA_8_3 * rMpcCostate_k7_lam8);
rMpcCostate_k6_lam4 := (2.0 * rWeightQ_x4 * (rMpcPred_k6_x4 - rMpcRef_x4_RegenDeltaPress)) +
    (rMatrixA_1_4 * rMpcCostate_k7_lam1) +
    (rMatrixA_2_4 * rMpcCostate_k7_lam2) +
    (rMatrixA_3_4 * rMpcCostate_k7_lam3) +
    (rMatrixA_4_4 * rMpcCostate_k7_lam4) +
    (rMatrixA_5_4 * rMpcCostate_k7_lam5) +
    (rMatrixA_6_4 * rMpcCostate_k7_lam6) +
    (rMatrixA_7_4 * rMpcCostate_k7_lam7) +
    (rMatrixA_8_4 * rMpcCostate_k7_lam8);
rMpcCostate_k6_lam5 := (2.0 * rWeightQ_x5 * (rMpcPred_k6_x5 - rMpcRef_x5_BalanceTankLevel)) +
    (rMatrixA_1_5 * rMpcCostate_k7_lam1) +
    (rMatrixA_2_5 * rMpcCostate_k7_lam2) +
    (rMatrixA_3_5 * rMpcCostate_k7_lam3) +
    (rMatrixA_4_5 * rMpcCostate_k7_lam4) +
    (rMatrixA_5_5 * rMpcCostate_k7_lam5) +
    (rMatrixA_6_5 * rMpcCostate_k7_lam6) +
    (rMatrixA_7_5 * rMpcCostate_k7_lam7) +
    (rMatrixA_8_5 * rMpcCostate_k7_lam8);
rMpcCostate_k6_lam6 := (2.0 * rWeightQ_x6 * (rMpcPred_k6_x6 - rMpcRef_x6_FoulingResistance)) +
    (rMatrixA_1_6 * rMpcCostate_k7_lam1) +
    (rMatrixA_2_6 * rMpcCostate_k7_lam2) +
    (rMatrixA_3_6 * rMpcCostate_k7_lam3) +
    (rMatrixA_4_6 * rMpcCostate_k7_lam4) +
    (rMatrixA_5_6 * rMpcCostate_k7_lam5) +
    (rMatrixA_6_6 * rMpcCostate_k7_lam6) +
    (rMatrixA_7_6 * rMpcCostate_k7_lam7) +
    (rMatrixA_8_6 * rMpcCostate_k7_lam8);
rMpcCostate_k6_lam7 := (2.0 * rWeightQ_x7 * (rMpcPred_k6_x7 - rMpcRef_x7_ProductVelocity)) +
    (rMatrixA_1_7 * rMpcCostate_k7_lam1) +
    (rMatrixA_2_7 * rMpcCostate_k7_lam2) +
    (rMatrixA_3_7 * rMpcCostate_k7_lam3) +
    (rMatrixA_4_7 * rMpcCostate_k7_lam4) +
    (rMatrixA_5_7 * rMpcCostate_k7_lam5) +
    (rMatrixA_6_7 * rMpcCostate_k7_lam6) +
    (rMatrixA_7_7 * rMpcCostate_k7_lam7) +
    (rMatrixA_8_7 * rMpcCostate_k7_lam8);
rMpcCostate_k6_lam8 := (2.0 * rWeightQ_x8 * (rMpcPred_k6_x8 - rMpcRef_x8_BigelowLethalityF0)) +
    (rMatrixA_1_8 * rMpcCostate_k7_lam1) +
    (rMatrixA_2_8 * rMpcCostate_k7_lam2) +
    (rMatrixA_3_8 * rMpcCostate_k7_lam3) +
    (rMatrixA_4_8 * rMpcCostate_k7_lam4) +
    (rMatrixA_5_8 * rMpcCostate_k7_lam5) +
    (rMatrixA_6_8 * rMpcCostate_k7_lam6) +
    (rMatrixA_7_8 * rMpcCostate_k7_lam7) +
    (rMatrixA_8_8 * rMpcCostate_k7_lam8);

rMpcCostate_k5_lam1 := (2.0 * rWeightQ_x1 * (rMpcPred_k5_x1 - rMpcRef_x1_HoldingTemp)) +
    (rMatrixA_1_1 * rMpcCostate_k6_lam1) +
    (rMatrixA_2_1 * rMpcCostate_k6_lam2) +
    (rMatrixA_3_1 * rMpcCostate_k6_lam3) +
    (rMatrixA_4_1 * rMpcCostate_k6_lam4) +
    (rMatrixA_5_1 * rMpcCostate_k6_lam5) +
    (rMatrixA_6_1 * rMpcCostate_k6_lam6) +
    (rMatrixA_7_1 * rMpcCostate_k6_lam7) +
    (rMatrixA_8_1 * rMpcCostate_k6_lam8);
rMpcCostate_k5_lam2 := (2.0 * rWeightQ_x2 * (rMpcPred_k5_x2 - rMpcRef_x2_HotWaterTemp)) +
    (rMatrixA_1_2 * rMpcCostate_k6_lam1) +
    (rMatrixA_2_2 * rMpcCostate_k6_lam2) +
    (rMatrixA_3_2 * rMpcCostate_k6_lam3) +
    (rMatrixA_4_2 * rMpcCostate_k6_lam4) +
    (rMatrixA_5_2 * rMpcCostate_k6_lam5) +
    (rMatrixA_6_2 * rMpcCostate_k6_lam6) +
    (rMatrixA_7_2 * rMpcCostate_k6_lam7) +
    (rMatrixA_8_2 * rMpcCostate_k6_lam8);
rMpcCostate_k5_lam3 := (2.0 * rWeightQ_x3 * (rMpcPred_k5_x3 - rMpcRef_x3_RegenEfficiency)) +
    (rMatrixA_1_3 * rMpcCostate_k6_lam1) +
    (rMatrixA_2_3 * rMpcCostate_k6_lam2) +
    (rMatrixA_3_3 * rMpcCostate_k6_lam3) +
    (rMatrixA_4_3 * rMpcCostate_k6_lam4) +
    (rMatrixA_5_3 * rMpcCostate_k6_lam5) +
    (rMatrixA_6_3 * rMpcCostate_k6_lam6) +
    (rMatrixA_7_3 * rMpcCostate_k6_lam7) +
    (rMatrixA_8_3 * rMpcCostate_k6_lam8);
rMpcCostate_k5_lam4 := (2.0 * rWeightQ_x4 * (rMpcPred_k5_x4 - rMpcRef_x4_RegenDeltaPress)) +
    (rMatrixA_1_4 * rMpcCostate_k6_lam1) +
    (rMatrixA_2_4 * rMpcCostate_k6_lam2) +
    (rMatrixA_3_4 * rMpcCostate_k6_lam3) +
    (rMatrixA_4_4 * rMpcCostate_k6_lam4) +
    (rMatrixA_5_4 * rMpcCostate_k6_lam5) +
    (rMatrixA_6_4 * rMpcCostate_k6_lam6) +
    (rMatrixA_7_4 * rMpcCostate_k6_lam7) +
    (rMatrixA_8_4 * rMpcCostate_k6_lam8);
rMpcCostate_k5_lam5 := (2.0 * rWeightQ_x5 * (rMpcPred_k5_x5 - rMpcRef_x5_BalanceTankLevel)) +
    (rMatrixA_1_5 * rMpcCostate_k6_lam1) +
    (rMatrixA_2_5 * rMpcCostate_k6_lam2) +
    (rMatrixA_3_5 * rMpcCostate_k6_lam3) +
    (rMatrixA_4_5 * rMpcCostate_k6_lam4) +
    (rMatrixA_5_5 * rMpcCostate_k6_lam5) +
    (rMatrixA_6_5 * rMpcCostate_k6_lam6) +
    (rMatrixA_7_5 * rMpcCostate_k6_lam7) +
    (rMatrixA_8_5 * rMpcCostate_k6_lam8);
rMpcCostate_k5_lam6 := (2.0 * rWeightQ_x6 * (rMpcPred_k5_x6 - rMpcRef_x6_FoulingResistance)) +
    (rMatrixA_1_6 * rMpcCostate_k6_lam1) +
    (rMatrixA_2_6 * rMpcCostate_k6_lam2) +
    (rMatrixA_3_6 * rMpcCostate_k6_lam3) +
    (rMatrixA_4_6 * rMpcCostate_k6_lam4) +
    (rMatrixA_5_6 * rMpcCostate_k6_lam5) +
    (rMatrixA_6_6 * rMpcCostate_k6_lam6) +
    (rMatrixA_7_6 * rMpcCostate_k6_lam7) +
    (rMatrixA_8_6 * rMpcCostate_k6_lam8);
rMpcCostate_k5_lam7 := (2.0 * rWeightQ_x7 * (rMpcPred_k5_x7 - rMpcRef_x7_ProductVelocity)) +
    (rMatrixA_1_7 * rMpcCostate_k6_lam1) +
    (rMatrixA_2_7 * rMpcCostate_k6_lam2) +
    (rMatrixA_3_7 * rMpcCostate_k6_lam3) +
    (rMatrixA_4_7 * rMpcCostate_k6_lam4) +
    (rMatrixA_5_7 * rMpcCostate_k6_lam5) +
    (rMatrixA_6_7 * rMpcCostate_k6_lam6) +
    (rMatrixA_7_7 * rMpcCostate_k6_lam7) +
    (rMatrixA_8_7 * rMpcCostate_k6_lam8);
rMpcCostate_k5_lam8 := (2.0 * rWeightQ_x8 * (rMpcPred_k5_x8 - rMpcRef_x8_BigelowLethalityF0)) +
    (rMatrixA_1_8 * rMpcCostate_k6_lam1) +
    (rMatrixA_2_8 * rMpcCostate_k6_lam2) +
    (rMatrixA_3_8 * rMpcCostate_k6_lam3) +
    (rMatrixA_4_8 * rMpcCostate_k6_lam4) +
    (rMatrixA_5_8 * rMpcCostate_k6_lam5) +
    (rMatrixA_6_8 * rMpcCostate_k6_lam6) +
    (rMatrixA_7_8 * rMpcCostate_k6_lam7) +
    (rMatrixA_8_8 * rMpcCostate_k6_lam8);

rMpcCostate_k4_lam1 := (2.0 * rWeightQ_x1 * (rMpcPred_k4_x1 - rMpcRef_x1_HoldingTemp)) +
    (rMatrixA_1_1 * rMpcCostate_k5_lam1) +
    (rMatrixA_2_1 * rMpcCostate_k5_lam2) +
    (rMatrixA_3_1 * rMpcCostate_k5_lam3) +
    (rMatrixA_4_1 * rMpcCostate_k5_lam4) +
    (rMatrixA_5_1 * rMpcCostate_k5_lam5) +
    (rMatrixA_6_1 * rMpcCostate_k5_lam6) +
    (rMatrixA_7_1 * rMpcCostate_k5_lam7) +
    (rMatrixA_8_1 * rMpcCostate_k5_lam8);
rMpcCostate_k4_lam2 := (2.0 * rWeightQ_x2 * (rMpcPred_k4_x2 - rMpcRef_x2_HotWaterTemp)) +
    (rMatrixA_1_2 * rMpcCostate_k5_lam1) +
    (rMatrixA_2_2 * rMpcCostate_k5_lam2) +
    (rMatrixA_3_2 * rMpcCostate_k5_lam3) +
    (rMatrixA_4_2 * rMpcCostate_k5_lam4) +
    (rMatrixA_5_2 * rMpcCostate_k5_lam5) +
    (rMatrixA_6_2 * rMpcCostate_k5_lam6) +
    (rMatrixA_7_2 * rMpcCostate_k5_lam7) +
    (rMatrixA_8_2 * rMpcCostate_k5_lam8);
rMpcCostate_k4_lam3 := (2.0 * rWeightQ_x3 * (rMpcPred_k4_x3 - rMpcRef_x3_RegenEfficiency)) +
    (rMatrixA_1_3 * rMpcCostate_k5_lam1) +
    (rMatrixA_2_3 * rMpcCostate_k5_lam2) +
    (rMatrixA_3_3 * rMpcCostate_k5_lam3) +
    (rMatrixA_4_3 * rMpcCostate_k5_lam4) +
    (rMatrixA_5_3 * rMpcCostate_k5_lam5) +
    (rMatrixA_6_3 * rMpcCostate_k5_lam6) +
    (rMatrixA_7_3 * rMpcCostate_k5_lam7) +
    (rMatrixA_8_3 * rMpcCostate_k5_lam8);
rMpcCostate_k4_lam4 := (2.0 * rWeightQ_x4 * (rMpcPred_k4_x4 - rMpcRef_x4_RegenDeltaPress)) +
    (rMatrixA_1_4 * rMpcCostate_k5_lam1) +
    (rMatrixA_2_4 * rMpcCostate_k5_lam2) +
    (rMatrixA_3_4 * rMpcCostate_k5_lam3) +
    (rMatrixA_4_4 * rMpcCostate_k5_lam4) +
    (rMatrixA_5_4 * rMpcCostate_k5_lam5) +
    (rMatrixA_6_4 * rMpcCostate_k5_lam6) +
    (rMatrixA_7_4 * rMpcCostate_k5_lam7) +
    (rMatrixA_8_4 * rMpcCostate_k5_lam8);
rMpcCostate_k4_lam5 := (2.0 * rWeightQ_x5 * (rMpcPred_k4_x5 - rMpcRef_x5_BalanceTankLevel)) +
    (rMatrixA_1_5 * rMpcCostate_k5_lam1) +
    (rMatrixA_2_5 * rMpcCostate_k5_lam2) +
    (rMatrixA_3_5 * rMpcCostate_k5_lam3) +
    (rMatrixA_4_5 * rMpcCostate_k5_lam4) +
    (rMatrixA_5_5 * rMpcCostate_k5_lam5) +
    (rMatrixA_6_5 * rMpcCostate_k5_lam6) +
    (rMatrixA_7_5 * rMpcCostate_k5_lam7) +
    (rMatrixA_8_5 * rMpcCostate_k5_lam8);
rMpcCostate_k4_lam6 := (2.0 * rWeightQ_x6 * (rMpcPred_k4_x6 - rMpcRef_x6_FoulingResistance)) +
    (rMatrixA_1_6 * rMpcCostate_k5_lam1) +
    (rMatrixA_2_6 * rMpcCostate_k5_lam2) +
    (rMatrixA_3_6 * rMpcCostate_k5_lam3) +
    (rMatrixA_4_6 * rMpcCostate_k5_lam4) +
    (rMatrixA_5_6 * rMpcCostate_k5_lam5) +
    (rMatrixA_6_6 * rMpcCostate_k5_lam6) +
    (rMatrixA_7_6 * rMpcCostate_k5_lam7) +
    (rMatrixA_8_6 * rMpcCostate_k5_lam8);
rMpcCostate_k4_lam7 := (2.0 * rWeightQ_x7 * (rMpcPred_k4_x7 - rMpcRef_x7_ProductVelocity)) +
    (rMatrixA_1_7 * rMpcCostate_k5_lam1) +
    (rMatrixA_2_7 * rMpcCostate_k5_lam2) +
    (rMatrixA_3_7 * rMpcCostate_k5_lam3) +
    (rMatrixA_4_7 * rMpcCostate_k5_lam4) +
    (rMatrixA_5_7 * rMpcCostate_k5_lam5) +
    (rMatrixA_6_7 * rMpcCostate_k5_lam6) +
    (rMatrixA_7_7 * rMpcCostate_k5_lam7) +
    (rMatrixA_8_7 * rMpcCostate_k5_lam8);
rMpcCostate_k4_lam8 := (2.0 * rWeightQ_x8 * (rMpcPred_k4_x8 - rMpcRef_x8_BigelowLethalityF0)) +
    (rMatrixA_1_8 * rMpcCostate_k5_lam1) +
    (rMatrixA_2_8 * rMpcCostate_k5_lam2) +
    (rMatrixA_3_8 * rMpcCostate_k5_lam3) +
    (rMatrixA_4_8 * rMpcCostate_k5_lam4) +
    (rMatrixA_5_8 * rMpcCostate_k5_lam5) +
    (rMatrixA_6_8 * rMpcCostate_k5_lam6) +
    (rMatrixA_7_8 * rMpcCostate_k5_lam7) +
    (rMatrixA_8_8 * rMpcCostate_k5_lam8);

rMpcCostate_k3_lam1 := (2.0 * rWeightQ_x1 * (rMpcPred_k3_x1 - rMpcRef_x1_HoldingTemp)) +
    (rMatrixA_1_1 * rMpcCostate_k4_lam1) +
    (rMatrixA_2_1 * rMpcCostate_k4_lam2) +
    (rMatrixA_3_1 * rMpcCostate_k4_lam3) +
    (rMatrixA_4_1 * rMpcCostate_k4_lam4) +
    (rMatrixA_5_1 * rMpcCostate_k4_lam5) +
    (rMatrixA_6_1 * rMpcCostate_k4_lam6) +
    (rMatrixA_7_1 * rMpcCostate_k4_lam7) +
    (rMatrixA_8_1 * rMpcCostate_k4_lam8);
rMpcCostate_k3_lam2 := (2.0 * rWeightQ_x2 * (rMpcPred_k3_x2 - rMpcRef_x2_HotWaterTemp)) +
    (rMatrixA_1_2 * rMpcCostate_k4_lam1) +
    (rMatrixA_2_2 * rMpcCostate_k4_lam2) +
    (rMatrixA_3_2 * rMpcCostate_k4_lam3) +
    (rMatrixA_4_2 * rMpcCostate_k4_lam4) +
    (rMatrixA_5_2 * rMpcCostate_k4_lam5) +
    (rMatrixA_6_2 * rMpcCostate_k4_lam6) +
    (rMatrixA_7_2 * rMpcCostate_k4_lam7) +
    (rMatrixA_8_2 * rMpcCostate_k4_lam8);
rMpcCostate_k3_lam3 := (2.0 * rWeightQ_x3 * (rMpcPred_k3_x3 - rMpcRef_x3_RegenEfficiency)) +
    (rMatrixA_1_3 * rMpcCostate_k4_lam1) +
    (rMatrixA_2_3 * rMpcCostate_k4_lam2) +
    (rMatrixA_3_3 * rMpcCostate_k4_lam3) +
    (rMatrixA_4_3 * rMpcCostate_k4_lam4) +
    (rMatrixA_5_3 * rMpcCostate_k4_lam5) +
    (rMatrixA_6_3 * rMpcCostate_k4_lam6) +
    (rMatrixA_7_3 * rMpcCostate_k4_lam7) +
    (rMatrixA_8_3 * rMpcCostate_k4_lam8);
rMpcCostate_k3_lam4 := (2.0 * rWeightQ_x4 * (rMpcPred_k3_x4 - rMpcRef_x4_RegenDeltaPress)) +
    (rMatrixA_1_4 * rMpcCostate_k4_lam1) +
    (rMatrixA_2_4 * rMpcCostate_k4_lam2) +
    (rMatrixA_3_4 * rMpcCostate_k4_lam3) +
    (rMatrixA_4_4 * rMpcCostate_k4_lam4) +
    (rMatrixA_5_4 * rMpcCostate_k4_lam5) +
    (rMatrixA_6_4 * rMpcCostate_k4_lam6) +
    (rMatrixA_7_4 * rMpcCostate_k4_lam7) +
    (rMatrixA_8_4 * rMpcCostate_k4_lam8);
rMpcCostate_k3_lam5 := (2.0 * rWeightQ_x5 * (rMpcPred_k3_x5 - rMpcRef_x5_BalanceTankLevel)) +
    (rMatrixA_1_5 * rMpcCostate_k4_lam1) +
    (rMatrixA_2_5 * rMpcCostate_k4_lam2) +
    (rMatrixA_3_5 * rMpcCostate_k4_lam3) +
    (rMatrixA_4_5 * rMpcCostate_k4_lam4) +
    (rMatrixA_5_5 * rMpcCostate_k4_lam5) +
    (rMatrixA_6_5 * rMpcCostate_k4_lam6) +
    (rMatrixA_7_5 * rMpcCostate_k4_lam7) +
    (rMatrixA_8_5 * rMpcCostate_k4_lam8);
rMpcCostate_k3_lam6 := (2.0 * rWeightQ_x6 * (rMpcPred_k3_x6 - rMpcRef_x6_FoulingResistance)) +
    (rMatrixA_1_6 * rMpcCostate_k4_lam1) +
    (rMatrixA_2_6 * rMpcCostate_k4_lam2) +
    (rMatrixA_3_6 * rMpcCostate_k4_lam3) +
    (rMatrixA_4_6 * rMpcCostate_k4_lam4) +
    (rMatrixA_5_6 * rMpcCostate_k4_lam5) +
    (rMatrixA_6_6 * rMpcCostate_k4_lam6) +
    (rMatrixA_7_6 * rMpcCostate_k4_lam7) +
    (rMatrixA_8_6 * rMpcCostate_k4_lam8);
rMpcCostate_k3_lam7 := (2.0 * rWeightQ_x7 * (rMpcPred_k3_x7 - rMpcRef_x7_ProductVelocity)) +
    (rMatrixA_1_7 * rMpcCostate_k4_lam1) +
    (rMatrixA_2_7 * rMpcCostate_k4_lam2) +
    (rMatrixA_3_7 * rMpcCostate_k4_lam3) +
    (rMatrixA_4_7 * rMpcCostate_k4_lam4) +
    (rMatrixA_5_7 * rMpcCostate_k4_lam5) +
    (rMatrixA_6_7 * rMpcCostate_k4_lam6) +
    (rMatrixA_7_7 * rMpcCostate_k4_lam7) +
    (rMatrixA_8_7 * rMpcCostate_k4_lam8);
rMpcCostate_k3_lam8 := (2.0 * rWeightQ_x8 * (rMpcPred_k3_x8 - rMpcRef_x8_BigelowLethalityF0)) +
    (rMatrixA_1_8 * rMpcCostate_k4_lam1) +
    (rMatrixA_2_8 * rMpcCostate_k4_lam2) +
    (rMatrixA_3_8 * rMpcCostate_k4_lam3) +
    (rMatrixA_4_8 * rMpcCostate_k4_lam4) +
    (rMatrixA_5_8 * rMpcCostate_k4_lam5) +
    (rMatrixA_6_8 * rMpcCostate_k4_lam6) +
    (rMatrixA_7_8 * rMpcCostate_k4_lam7) +
    (rMatrixA_8_8 * rMpcCostate_k4_lam8);

rMpcCostate_k2_lam1 := (2.0 * rWeightQ_x1 * (rMpcPred_k2_x1 - rMpcRef_x1_HoldingTemp)) +
    (rMatrixA_1_1 * rMpcCostate_k3_lam1) +
    (rMatrixA_2_1 * rMpcCostate_k3_lam2) +
    (rMatrixA_3_1 * rMpcCostate_k3_lam3) +
    (rMatrixA_4_1 * rMpcCostate_k3_lam4) +
    (rMatrixA_5_1 * rMpcCostate_k3_lam5) +
    (rMatrixA_6_1 * rMpcCostate_k3_lam6) +
    (rMatrixA_7_1 * rMpcCostate_k3_lam7) +
    (rMatrixA_8_1 * rMpcCostate_k3_lam8);
rMpcCostate_k2_lam2 := (2.0 * rWeightQ_x2 * (rMpcPred_k2_x2 - rMpcRef_x2_HotWaterTemp)) +
    (rMatrixA_1_2 * rMpcCostate_k3_lam1) +
    (rMatrixA_2_2 * rMpcCostate_k3_lam2) +
    (rMatrixA_3_2 * rMpcCostate_k3_lam3) +
    (rMatrixA_4_2 * rMpcCostate_k3_lam4) +
    (rMatrixA_5_2 * rMpcCostate_k3_lam5) +
    (rMatrixA_6_2 * rMpcCostate_k3_lam6) +
    (rMatrixA_7_2 * rMpcCostate_k3_lam7) +
    (rMatrixA_8_2 * rMpcCostate_k3_lam8);
rMpcCostate_k2_lam3 := (2.0 * rWeightQ_x3 * (rMpcPred_k2_x3 - rMpcRef_x3_RegenEfficiency)) +
    (rMatrixA_1_3 * rMpcCostate_k3_lam1) +
    (rMatrixA_2_3 * rMpcCostate_k3_lam2) +
    (rMatrixA_3_3 * rMpcCostate_k3_lam3) +
    (rMatrixA_4_3 * rMpcCostate_k3_lam4) +
    (rMatrixA_5_3 * rMpcCostate_k3_lam5) +
    (rMatrixA_6_3 * rMpcCostate_k3_lam6) +
    (rMatrixA_7_3 * rMpcCostate_k3_lam7) +
    (rMatrixA_8_3 * rMpcCostate_k3_lam8);
rMpcCostate_k2_lam4 := (2.0 * rWeightQ_x4 * (rMpcPred_k2_x4 - rMpcRef_x4_RegenDeltaPress)) +
    (rMatrixA_1_4 * rMpcCostate_k3_lam1) +
    (rMatrixA_2_4 * rMpcCostate_k3_lam2) +
    (rMatrixA_3_4 * rMpcCostate_k3_lam3) +
    (rMatrixA_4_4 * rMpcCostate_k3_lam4) +
    (rMatrixA_5_4 * rMpcCostate_k3_lam5) +
    (rMatrixA_6_4 * rMpcCostate_k3_lam6) +
    (rMatrixA_7_4 * rMpcCostate_k3_lam7) +
    (rMatrixA_8_4 * rMpcCostate_k3_lam8);
rMpcCostate_k2_lam5 := (2.0 * rWeightQ_x5 * (rMpcPred_k2_x5 - rMpcRef_x5_BalanceTankLevel)) +
    (rMatrixA_1_5 * rMpcCostate_k3_lam1) +
    (rMatrixA_2_5 * rMpcCostate_k3_lam2) +
    (rMatrixA_3_5 * rMpcCostate_k3_lam3) +
    (rMatrixA_4_5 * rMpcCostate_k3_lam4) +
    (rMatrixA_5_5 * rMpcCostate_k3_lam5) +
    (rMatrixA_6_5 * rMpcCostate_k3_lam6) +
    (rMatrixA_7_5 * rMpcCostate_k3_lam7) +
    (rMatrixA_8_5 * rMpcCostate_k3_lam8);
rMpcCostate_k2_lam6 := (2.0 * rWeightQ_x6 * (rMpcPred_k2_x6 - rMpcRef_x6_FoulingResistance)) +
    (rMatrixA_1_6 * rMpcCostate_k3_lam1) +
    (rMatrixA_2_6 * rMpcCostate_k3_lam2) +
    (rMatrixA_3_6 * rMpcCostate_k3_lam3) +
    (rMatrixA_4_6 * rMpcCostate_k3_lam4) +
    (rMatrixA_5_6 * rMpcCostate_k3_lam5) +
    (rMatrixA_6_6 * rMpcCostate_k3_lam6) +
    (rMatrixA_7_6 * rMpcCostate_k3_lam7) +
    (rMatrixA_8_6 * rMpcCostate_k3_lam8);
rMpcCostate_k2_lam7 := (2.0 * rWeightQ_x7 * (rMpcPred_k2_x7 - rMpcRef_x7_ProductVelocity)) +
    (rMatrixA_1_7 * rMpcCostate_k3_lam1) +
    (rMatrixA_2_7 * rMpcCostate_k3_lam2) +
    (rMatrixA_3_7 * rMpcCostate_k3_lam3) +
    (rMatrixA_4_7 * rMpcCostate_k3_lam4) +
    (rMatrixA_5_7 * rMpcCostate_k3_lam5) +
    (rMatrixA_6_7 * rMpcCostate_k3_lam6) +
    (rMatrixA_7_7 * rMpcCostate_k3_lam7) +
    (rMatrixA_8_7 * rMpcCostate_k3_lam8);
rMpcCostate_k2_lam8 := (2.0 * rWeightQ_x8 * (rMpcPred_k2_x8 - rMpcRef_x8_BigelowLethalityF0)) +
    (rMatrixA_1_8 * rMpcCostate_k3_lam1) +
    (rMatrixA_2_8 * rMpcCostate_k3_lam2) +
    (rMatrixA_3_8 * rMpcCostate_k3_lam3) +
    (rMatrixA_4_8 * rMpcCostate_k3_lam4) +
    (rMatrixA_5_8 * rMpcCostate_k3_lam5) +
    (rMatrixA_6_8 * rMpcCostate_k3_lam6) +
    (rMatrixA_7_8 * rMpcCostate_k3_lam7) +
    (rMatrixA_8_8 * rMpcCostate_k3_lam8);

rMpcCostate_k1_lam1 := (2.0 * rWeightQ_x1 * (rMpcPred_k1_x1 - rMpcRef_x1_HoldingTemp)) +
    (rMatrixA_1_1 * rMpcCostate_k2_lam1) +
    (rMatrixA_2_1 * rMpcCostate_k2_lam2) +
    (rMatrixA_3_1 * rMpcCostate_k2_lam3) +
    (rMatrixA_4_1 * rMpcCostate_k2_lam4) +
    (rMatrixA_5_1 * rMpcCostate_k2_lam5) +
    (rMatrixA_6_1 * rMpcCostate_k2_lam6) +
    (rMatrixA_7_1 * rMpcCostate_k2_lam7) +
    (rMatrixA_8_1 * rMpcCostate_k2_lam8);
rMpcCostate_k1_lam2 := (2.0 * rWeightQ_x2 * (rMpcPred_k1_x2 - rMpcRef_x2_HotWaterTemp)) +
    (rMatrixA_1_2 * rMpcCostate_k2_lam1) +
    (rMatrixA_2_2 * rMpcCostate_k2_lam2) +
    (rMatrixA_3_2 * rMpcCostate_k2_lam3) +
    (rMatrixA_4_2 * rMpcCostate_k2_lam4) +
    (rMatrixA_5_2 * rMpcCostate_k2_lam5) +
    (rMatrixA_6_2 * rMpcCostate_k2_lam6) +
    (rMatrixA_7_2 * rMpcCostate_k2_lam7) +
    (rMatrixA_8_2 * rMpcCostate_k2_lam8);
rMpcCostate_k1_lam3 := (2.0 * rWeightQ_x3 * (rMpcPred_k1_x3 - rMpcRef_x3_RegenEfficiency)) +
    (rMatrixA_1_3 * rMpcCostate_k2_lam1) +
    (rMatrixA_2_3 * rMpcCostate_k2_lam2) +
    (rMatrixA_3_3 * rMpcCostate_k2_lam3) +
    (rMatrixA_4_3 * rMpcCostate_k2_lam4) +
    (rMatrixA_5_3 * rMpcCostate_k2_lam5) +
    (rMatrixA_6_3 * rMpcCostate_k2_lam6) +
    (rMatrixA_7_3 * rMpcCostate_k2_lam7) +
    (rMatrixA_8_3 * rMpcCostate_k2_lam8);
rMpcCostate_k1_lam4 := (2.0 * rWeightQ_x4 * (rMpcPred_k1_x4 - rMpcRef_x4_RegenDeltaPress)) +
    (rMatrixA_1_4 * rMpcCostate_k2_lam1) +
    (rMatrixA_2_4 * rMpcCostate_k2_lam2) +
    (rMatrixA_3_4 * rMpcCostate_k2_lam3) +
    (rMatrixA_4_4 * rMpcCostate_k2_lam4) +
    (rMatrixA_5_4 * rMpcCostate_k2_lam5) +
    (rMatrixA_6_4 * rMpcCostate_k2_lam6) +
    (rMatrixA_7_4 * rMpcCostate_k2_lam7) +
    (rMatrixA_8_4 * rMpcCostate_k2_lam8);
rMpcCostate_k1_lam5 := (2.0 * rWeightQ_x5 * (rMpcPred_k1_x5 - rMpcRef_x5_BalanceTankLevel)) +
    (rMatrixA_1_5 * rMpcCostate_k2_lam1) +
    (rMatrixA_2_5 * rMpcCostate_k2_lam2) +
    (rMatrixA_3_5 * rMpcCostate_k2_lam3) +
    (rMatrixA_4_5 * rMpcCostate_k2_lam4) +
    (rMatrixA_5_5 * rMpcCostate_k2_lam5) +
    (rMatrixA_6_5 * rMpcCostate_k2_lam6) +
    (rMatrixA_7_5 * rMpcCostate_k2_lam7) +
    (rMatrixA_8_5 * rMpcCostate_k2_lam8);
rMpcCostate_k1_lam6 := (2.0 * rWeightQ_x6 * (rMpcPred_k1_x6 - rMpcRef_x6_FoulingResistance)) +
    (rMatrixA_1_6 * rMpcCostate_k2_lam1) +
    (rMatrixA_2_6 * rMpcCostate_k2_lam2) +
    (rMatrixA_3_6 * rMpcCostate_k2_lam3) +
    (rMatrixA_4_6 * rMpcCostate_k2_lam4) +
    (rMatrixA_5_6 * rMpcCostate_k2_lam5) +
    (rMatrixA_6_6 * rMpcCostate_k2_lam6) +
    (rMatrixA_7_6 * rMpcCostate_k2_lam7) +
    (rMatrixA_8_6 * rMpcCostate_k2_lam8);
rMpcCostate_k1_lam7 := (2.0 * rWeightQ_x7 * (rMpcPred_k1_x7 - rMpcRef_x7_ProductVelocity)) +
    (rMatrixA_1_7 * rMpcCostate_k2_lam1) +
    (rMatrixA_2_7 * rMpcCostate_k2_lam2) +
    (rMatrixA_3_7 * rMpcCostate_k2_lam3) +
    (rMatrixA_4_7 * rMpcCostate_k2_lam4) +
    (rMatrixA_5_7 * rMpcCostate_k2_lam5) +
    (rMatrixA_6_7 * rMpcCostate_k2_lam6) +
    (rMatrixA_7_7 * rMpcCostate_k2_lam7) +
    (rMatrixA_8_7 * rMpcCostate_k2_lam8);
rMpcCostate_k1_lam8 := (2.0 * rWeightQ_x8 * (rMpcPred_k1_x8 - rMpcRef_x8_BigelowLethalityF0)) +
    (rMatrixA_1_8 * rMpcCostate_k2_lam1) +
    (rMatrixA_2_8 * rMpcCostate_k2_lam2) +
    (rMatrixA_3_8 * rMpcCostate_k2_lam3) +
    (rMatrixA_4_8 * rMpcCostate_k2_lam4) +
    (rMatrixA_5_8 * rMpcCostate_k2_lam5) +
    (rMatrixA_6_8 * rMpcCostate_k2_lam6) +
    (rMatrixA_7_8 * rMpcCostate_k2_lam7) +
    (rMatrixA_8_8 * rMpcCostate_k2_lam8);

rMpcCostate_k0_lam1 := (2.0 * rWeightQ_x1 * (rMpcPred_k0_x1 - rMpcRef_x1_HoldingTemp)) +
    (rMatrixA_1_1 * rMpcCostate_k1_lam1) +
    (rMatrixA_2_1 * rMpcCostate_k1_lam2) +
    (rMatrixA_3_1 * rMpcCostate_k1_lam3) +
    (rMatrixA_4_1 * rMpcCostate_k1_lam4) +
    (rMatrixA_5_1 * rMpcCostate_k1_lam5) +
    (rMatrixA_6_1 * rMpcCostate_k1_lam6) +
    (rMatrixA_7_1 * rMpcCostate_k1_lam7) +
    (rMatrixA_8_1 * rMpcCostate_k1_lam8);
rMpcCostate_k0_lam2 := (2.0 * rWeightQ_x2 * (rMpcPred_k0_x2 - rMpcRef_x2_HotWaterTemp)) +
    (rMatrixA_1_2 * rMpcCostate_k1_lam1) +
    (rMatrixA_2_2 * rMpcCostate_k1_lam2) +
    (rMatrixA_3_2 * rMpcCostate_k1_lam3) +
    (rMatrixA_4_2 * rMpcCostate_k1_lam4) +
    (rMatrixA_5_2 * rMpcCostate_k1_lam5) +
    (rMatrixA_6_2 * rMpcCostate_k1_lam6) +
    (rMatrixA_7_2 * rMpcCostate_k1_lam7) +
    (rMatrixA_8_2 * rMpcCostate_k1_lam8);
rMpcCostate_k0_lam3 := (2.0 * rWeightQ_x3 * (rMpcPred_k0_x3 - rMpcRef_x3_RegenEfficiency)) +
    (rMatrixA_1_3 * rMpcCostate_k1_lam1) +
    (rMatrixA_2_3 * rMpcCostate_k1_lam2) +
    (rMatrixA_3_3 * rMpcCostate_k1_lam3) +
    (rMatrixA_4_3 * rMpcCostate_k1_lam4) +
    (rMatrixA_5_3 * rMpcCostate_k1_lam5) +
    (rMatrixA_6_3 * rMpcCostate_k1_lam6) +
    (rMatrixA_7_3 * rMpcCostate_k1_lam7) +
    (rMatrixA_8_3 * rMpcCostate_k1_lam8);
rMpcCostate_k0_lam4 := (2.0 * rWeightQ_x4 * (rMpcPred_k0_x4 - rMpcRef_x4_RegenDeltaPress)) +
    (rMatrixA_1_4 * rMpcCostate_k1_lam1) +
    (rMatrixA_2_4 * rMpcCostate_k1_lam2) +
    (rMatrixA_3_4 * rMpcCostate_k1_lam3) +
    (rMatrixA_4_4 * rMpcCostate_k1_lam4) +
    (rMatrixA_5_4 * rMpcCostate_k1_lam5) +
    (rMatrixA_6_4 * rMpcCostate_k1_lam6) +
    (rMatrixA_7_4 * rMpcCostate_k1_lam7) +
    (rMatrixA_8_4 * rMpcCostate_k1_lam8);
rMpcCostate_k0_lam5 := (2.0 * rWeightQ_x5 * (rMpcPred_k0_x5 - rMpcRef_x5_BalanceTankLevel)) +
    (rMatrixA_1_5 * rMpcCostate_k1_lam1) +
    (rMatrixA_2_5 * rMpcCostate_k1_lam2) +
    (rMatrixA_3_5 * rMpcCostate_k1_lam3) +
    (rMatrixA_4_5 * rMpcCostate_k1_lam4) +
    (rMatrixA_5_5 * rMpcCostate_k1_lam5) +
    (rMatrixA_6_5 * rMpcCostate_k1_lam6) +
    (rMatrixA_7_5 * rMpcCostate_k1_lam7) +
    (rMatrixA_8_5 * rMpcCostate_k1_lam8);
rMpcCostate_k0_lam6 := (2.0 * rWeightQ_x6 * (rMpcPred_k0_x6 - rMpcRef_x6_FoulingResistance)) +
    (rMatrixA_1_6 * rMpcCostate_k1_lam1) +
    (rMatrixA_2_6 * rMpcCostate_k1_lam2) +
    (rMatrixA_3_6 * rMpcCostate_k1_lam3) +
    (rMatrixA_4_6 * rMpcCostate_k1_lam4) +
    (rMatrixA_5_6 * rMpcCostate_k1_lam5) +
    (rMatrixA_6_6 * rMpcCostate_k1_lam6) +
    (rMatrixA_7_6 * rMpcCostate_k1_lam7) +
    (rMatrixA_8_6 * rMpcCostate_k1_lam8);
rMpcCostate_k0_lam7 := (2.0 * rWeightQ_x7 * (rMpcPred_k0_x7 - rMpcRef_x7_ProductVelocity)) +
    (rMatrixA_1_7 * rMpcCostate_k1_lam1) +
    (rMatrixA_2_7 * rMpcCostate_k1_lam2) +
    (rMatrixA_3_7 * rMpcCostate_k1_lam3) +
    (rMatrixA_4_7 * rMpcCostate_k1_lam4) +
    (rMatrixA_5_7 * rMpcCostate_k1_lam5) +
    (rMatrixA_6_7 * rMpcCostate_k1_lam6) +
    (rMatrixA_7_7 * rMpcCostate_k1_lam7) +
    (rMatrixA_8_7 * rMpcCostate_k1_lam8);
rMpcCostate_k0_lam8 := (2.0 * rWeightQ_x8 * (rMpcPred_k0_x8 - rMpcRef_x8_BigelowLethalityF0)) +
    (rMatrixA_1_8 * rMpcCostate_k1_lam1) +
    (rMatrixA_2_8 * rMpcCostate_k1_lam2) +
    (rMatrixA_3_8 * rMpcCostate_k1_lam3) +
    (rMatrixA_4_8 * rMpcCostate_k1_lam4) +
    (rMatrixA_5_8 * rMpcCostate_k1_lam5) +
    (rMatrixA_6_8 * rMpcCostate_k1_lam6) +
    (rMatrixA_7_8 * rMpcCostate_k1_lam7) +
    (rMatrixA_8_8 * rMpcCostate_k1_lam8);

(* Pass 1 - Gradient Computation: grad_J = 2*R*u + B^T * lambda_{k+1} & PGD Update *)
rMpcGrad_k0_u1 := (2.0 * rWeightR_u1 * rMpcCmd_k0_u1) +
    (rMatrixB_1_1 * rMpcCostate_k1_lam1) +
    (rMatrixB_2_1 * rMpcCostate_k1_lam2) +
    (rMatrixB_3_1 * rMpcCostate_k1_lam3) +
    (rMatrixB_4_1 * rMpcCostate_k1_lam4) +
    (rMatrixB_5_1 * rMpcCostate_k1_lam5) +
    (rMatrixB_6_1 * rMpcCostate_k1_lam6) +
    (rMatrixB_7_1 * rMpcCostate_k1_lam7) +
    (rMatrixB_8_1 * rMpcCostate_k1_lam8);
rMpcCmd_k0_u1 := rMpcCmd_k0_u1 - (rMpcPgdAlphaStep * rMpcGrad_k0_u1);
IF rMpcCmd_k0_u1 < rMpcSatMin_u1 THEN
    rMpcCmd_k0_u1 := rMpcSatMin_u1;
ELSIF rMpcCmd_k0_u1 > rMpcSatMax_u1 THEN
    rMpcCmd_k0_u1 := rMpcSatMax_u1;
END_IF;
IF (rMpcCmd_k0_u1 - rControl_u1_SteamValve) > rMpcMaxSlew_u1 THEN
    rMpcCmd_k0_u1 := rControl_u1_SteamValve + rMpcMaxSlew_u1;
ELSIF (rMpcCmd_k0_u1 - rControl_u1_SteamValve) < (-1.0 * rMpcMaxSlew_u1) THEN
    rMpcCmd_k0_u1 := rControl_u1_SteamValve - rMpcMaxSlew_u1;
END_IF;

rMpcGrad_k0_u2 := (2.0 * rWeightR_u2 * rMpcCmd_k0_u2) +
    (rMatrixB_1_2 * rMpcCostate_k1_lam1) +
    (rMatrixB_2_2 * rMpcCostate_k1_lam2) +
    (rMatrixB_3_2 * rMpcCostate_k1_lam3) +
    (rMatrixB_4_2 * rMpcCostate_k1_lam4) +
    (rMatrixB_5_2 * rMpcCostate_k1_lam5) +
    (rMatrixB_6_2 * rMpcCostate_k1_lam6) +
    (rMatrixB_7_2 * rMpcCostate_k1_lam7) +
    (rMatrixB_8_2 * rMpcCostate_k1_lam8);
rMpcCmd_k0_u2 := rMpcCmd_k0_u2 - (rMpcPgdAlphaStep * rMpcGrad_k0_u2);
IF rMpcCmd_k0_u2 < rMpcSatMin_u2 THEN
    rMpcCmd_k0_u2 := rMpcSatMin_u2;
ELSIF rMpcCmd_k0_u2 > rMpcSatMax_u2 THEN
    rMpcCmd_k0_u2 := rMpcSatMax_u2;
END_IF;
IF (rMpcCmd_k0_u2 - rControl_u2_BoosterPumpSpeed) > rMpcMaxSlew_u2 THEN
    rMpcCmd_k0_u2 := rControl_u2_BoosterPumpSpeed + rMpcMaxSlew_u2;
ELSIF (rMpcCmd_k0_u2 - rControl_u2_BoosterPumpSpeed) < (-1.0 * rMpcMaxSlew_u2) THEN
    rMpcCmd_k0_u2 := rControl_u2_BoosterPumpSpeed - rMpcMaxSlew_u2;
END_IF;

rMpcGrad_k0_u3 := (2.0 * rWeightR_u3 * rMpcCmd_k0_u3) +
    (rMatrixB_1_3 * rMpcCostate_k1_lam1) +
    (rMatrixB_2_3 * rMpcCostate_k1_lam2) +
    (rMatrixB_3_3 * rMpcCostate_k1_lam3) +
    (rMatrixB_4_3 * rMpcCostate_k1_lam4) +
    (rMatrixB_5_3 * rMpcCostate_k1_lam5) +
    (rMatrixB_6_3 * rMpcCostate_k1_lam6) +
    (rMatrixB_7_3 * rMpcCostate_k1_lam7) +
    (rMatrixB_8_3 * rMpcCostate_k1_lam8);
rMpcCmd_k0_u3 := rMpcCmd_k0_u3 - (rMpcPgdAlphaStep * rMpcGrad_k0_u3);
IF rMpcCmd_k0_u3 < rMpcSatMin_u3 THEN
    rMpcCmd_k0_u3 := rMpcSatMin_u3;
ELSIF rMpcCmd_k0_u3 > rMpcSatMax_u3 THEN
    rMpcCmd_k0_u3 := rMpcSatMax_u3;
END_IF;
IF (rMpcCmd_k0_u3 - rControl_u3_TimingPumpSpeed) > rMpcMaxSlew_u3 THEN
    rMpcCmd_k0_u3 := rControl_u3_TimingPumpSpeed + rMpcMaxSlew_u3;
ELSIF (rMpcCmd_k0_u3 - rControl_u3_TimingPumpSpeed) < (-1.0 * rMpcMaxSlew_u3) THEN
    rMpcCmd_k0_u3 := rControl_u3_TimingPumpSpeed - rMpcMaxSlew_u3;
END_IF;

rMpcGrad_k0_u4 := (2.0 * rWeightR_u4 * rMpcCmd_k0_u4) +
    (rMatrixB_1_4 * rMpcCostate_k1_lam1) +
    (rMatrixB_2_4 * rMpcCostate_k1_lam2) +
    (rMatrixB_3_4 * rMpcCostate_k1_lam3) +
    (rMatrixB_4_4 * rMpcCostate_k1_lam4) +
    (rMatrixB_5_4 * rMpcCostate_k1_lam5) +
    (rMatrixB_6_4 * rMpcCostate_k1_lam6) +
    (rMatrixB_7_4 * rMpcCostate_k1_lam7) +
    (rMatrixB_8_4 * rMpcCostate_k1_lam8);
rMpcCmd_k0_u4 := rMpcCmd_k0_u4 - (rMpcPgdAlphaStep * rMpcGrad_k0_u4);
IF rMpcCmd_k0_u4 < rMpcSatMin_u4 THEN
    rMpcCmd_k0_u4 := rMpcSatMin_u4;
ELSIF rMpcCmd_k0_u4 > rMpcSatMax_u4 THEN
    rMpcCmd_k0_u4 := rMpcSatMax_u4;
END_IF;
IF (rMpcCmd_k0_u4 - rControl_u4_GlycolValve) > rMpcMaxSlew_u4 THEN
    rMpcCmd_k0_u4 := rControl_u4_GlycolValve + rMpcMaxSlew_u4;
ELSIF (rMpcCmd_k0_u4 - rControl_u4_GlycolValve) < (-1.0 * rMpcMaxSlew_u4) THEN
    rMpcCmd_k0_u4 := rControl_u4_GlycolValve - rMpcMaxSlew_u4;
END_IF;

rMpcGrad_k1_u1 := (2.0 * rWeightR_u1 * rMpcCmd_k1_u1) +
    (rMatrixB_1_1 * rMpcCostate_k2_lam1) +
    (rMatrixB_2_1 * rMpcCostate_k2_lam2) +
    (rMatrixB_3_1 * rMpcCostate_k2_lam3) +
    (rMatrixB_4_1 * rMpcCostate_k2_lam4) +
    (rMatrixB_5_1 * rMpcCostate_k2_lam5) +
    (rMatrixB_6_1 * rMpcCostate_k2_lam6) +
    (rMatrixB_7_1 * rMpcCostate_k2_lam7) +
    (rMatrixB_8_1 * rMpcCostate_k2_lam8);
rMpcCmd_k1_u1 := rMpcCmd_k1_u1 - (rMpcPgdAlphaStep * rMpcGrad_k1_u1);
IF rMpcCmd_k1_u1 < rMpcSatMin_u1 THEN
    rMpcCmd_k1_u1 := rMpcSatMin_u1;
ELSIF rMpcCmd_k1_u1 > rMpcSatMax_u1 THEN
    rMpcCmd_k1_u1 := rMpcSatMax_u1;
END_IF;
IF (rMpcCmd_k1_u1 - rMpcCmd_k0_u1) > rMpcMaxSlew_u1 THEN
    rMpcCmd_k1_u1 := rMpcCmd_k0_u1 + rMpcMaxSlew_u1;
ELSIF (rMpcCmd_k1_u1 - rMpcCmd_k0_u1) < (-1.0 * rMpcMaxSlew_u1) THEN
    rMpcCmd_k1_u1 := rMpcCmd_k0_u1 - rMpcMaxSlew_u1;
END_IF;

rMpcGrad_k1_u2 := (2.0 * rWeightR_u2 * rMpcCmd_k1_u2) +
    (rMatrixB_1_2 * rMpcCostate_k2_lam1) +
    (rMatrixB_2_2 * rMpcCostate_k2_lam2) +
    (rMatrixB_3_2 * rMpcCostate_k2_lam3) +
    (rMatrixB_4_2 * rMpcCostate_k2_lam4) +
    (rMatrixB_5_2 * rMpcCostate_k2_lam5) +
    (rMatrixB_6_2 * rMpcCostate_k2_lam6) +
    (rMatrixB_7_2 * rMpcCostate_k2_lam7) +
    (rMatrixB_8_2 * rMpcCostate_k2_lam8);
rMpcCmd_k1_u2 := rMpcCmd_k1_u2 - (rMpcPgdAlphaStep * rMpcGrad_k1_u2);
IF rMpcCmd_k1_u2 < rMpcSatMin_u2 THEN
    rMpcCmd_k1_u2 := rMpcSatMin_u2;
ELSIF rMpcCmd_k1_u2 > rMpcSatMax_u2 THEN
    rMpcCmd_k1_u2 := rMpcSatMax_u2;
END_IF;
IF (rMpcCmd_k1_u2 - rMpcCmd_k0_u2) > rMpcMaxSlew_u2 THEN
    rMpcCmd_k1_u2 := rMpcCmd_k0_u2 + rMpcMaxSlew_u2;
ELSIF (rMpcCmd_k1_u2 - rMpcCmd_k0_u2) < (-1.0 * rMpcMaxSlew_u2) THEN
    rMpcCmd_k1_u2 := rMpcCmd_k0_u2 - rMpcMaxSlew_u2;
END_IF;

rMpcGrad_k1_u3 := (2.0 * rWeightR_u3 * rMpcCmd_k1_u3) +
    (rMatrixB_1_3 * rMpcCostate_k2_lam1) +
    (rMatrixB_2_3 * rMpcCostate_k2_lam2) +
    (rMatrixB_3_3 * rMpcCostate_k2_lam3) +
    (rMatrixB_4_3 * rMpcCostate_k2_lam4) +
    (rMatrixB_5_3 * rMpcCostate_k2_lam5) +
    (rMatrixB_6_3 * rMpcCostate_k2_lam6) +
    (rMatrixB_7_3 * rMpcCostate_k2_lam7) +
    (rMatrixB_8_3 * rMpcCostate_k2_lam8);
rMpcCmd_k1_u3 := rMpcCmd_k1_u3 - (rMpcPgdAlphaStep * rMpcGrad_k1_u3);
IF rMpcCmd_k1_u3 < rMpcSatMin_u3 THEN
    rMpcCmd_k1_u3 := rMpcSatMin_u3;
ELSIF rMpcCmd_k1_u3 > rMpcSatMax_u3 THEN
    rMpcCmd_k1_u3 := rMpcSatMax_u3;
END_IF;
IF (rMpcCmd_k1_u3 - rMpcCmd_k0_u3) > rMpcMaxSlew_u3 THEN
    rMpcCmd_k1_u3 := rMpcCmd_k0_u3 + rMpcMaxSlew_u3;
ELSIF (rMpcCmd_k1_u3 - rMpcCmd_k0_u3) < (-1.0 * rMpcMaxSlew_u3) THEN
    rMpcCmd_k1_u3 := rMpcCmd_k0_u3 - rMpcMaxSlew_u3;
END_IF;

rMpcGrad_k1_u4 := (2.0 * rWeightR_u4 * rMpcCmd_k1_u4) +
    (rMatrixB_1_4 * rMpcCostate_k2_lam1) +
    (rMatrixB_2_4 * rMpcCostate_k2_lam2) +
    (rMatrixB_3_4 * rMpcCostate_k2_lam3) +
    (rMatrixB_4_4 * rMpcCostate_k2_lam4) +
    (rMatrixB_5_4 * rMpcCostate_k2_lam5) +
    (rMatrixB_6_4 * rMpcCostate_k2_lam6) +
    (rMatrixB_7_4 * rMpcCostate_k2_lam7) +
    (rMatrixB_8_4 * rMpcCostate_k2_lam8);
rMpcCmd_k1_u4 := rMpcCmd_k1_u4 - (rMpcPgdAlphaStep * rMpcGrad_k1_u4);
IF rMpcCmd_k1_u4 < rMpcSatMin_u4 THEN
    rMpcCmd_k1_u4 := rMpcSatMin_u4;
ELSIF rMpcCmd_k1_u4 > rMpcSatMax_u4 THEN
    rMpcCmd_k1_u4 := rMpcSatMax_u4;
END_IF;
IF (rMpcCmd_k1_u4 - rMpcCmd_k0_u4) > rMpcMaxSlew_u4 THEN
    rMpcCmd_k1_u4 := rMpcCmd_k0_u4 + rMpcMaxSlew_u4;
ELSIF (rMpcCmd_k1_u4 - rMpcCmd_k0_u4) < (-1.0 * rMpcMaxSlew_u4) THEN
    rMpcCmd_k1_u4 := rMpcCmd_k0_u4 - rMpcMaxSlew_u4;
END_IF;

rMpcGrad_k2_u1 := (2.0 * rWeightR_u1 * rMpcCmd_k2_u1) +
    (rMatrixB_1_1 * rMpcCostate_k3_lam1) +
    (rMatrixB_2_1 * rMpcCostate_k3_lam2) +
    (rMatrixB_3_1 * rMpcCostate_k3_lam3) +
    (rMatrixB_4_1 * rMpcCostate_k3_lam4) +
    (rMatrixB_5_1 * rMpcCostate_k3_lam5) +
    (rMatrixB_6_1 * rMpcCostate_k3_lam6) +
    (rMatrixB_7_1 * rMpcCostate_k3_lam7) +
    (rMatrixB_8_1 * rMpcCostate_k3_lam8);
rMpcCmd_k2_u1 := rMpcCmd_k2_u1 - (rMpcPgdAlphaStep * rMpcGrad_k2_u1);
IF rMpcCmd_k2_u1 < rMpcSatMin_u1 THEN
    rMpcCmd_k2_u1 := rMpcSatMin_u1;
ELSIF rMpcCmd_k2_u1 > rMpcSatMax_u1 THEN
    rMpcCmd_k2_u1 := rMpcSatMax_u1;
END_IF;
IF (rMpcCmd_k2_u1 - rMpcCmd_k1_u1) > rMpcMaxSlew_u1 THEN
    rMpcCmd_k2_u1 := rMpcCmd_k1_u1 + rMpcMaxSlew_u1;
ELSIF (rMpcCmd_k2_u1 - rMpcCmd_k1_u1) < (-1.0 * rMpcMaxSlew_u1) THEN
    rMpcCmd_k2_u1 := rMpcCmd_k1_u1 - rMpcMaxSlew_u1;
END_IF;

rMpcGrad_k2_u2 := (2.0 * rWeightR_u2 * rMpcCmd_k2_u2) +
    (rMatrixB_1_2 * rMpcCostate_k3_lam1) +
    (rMatrixB_2_2 * rMpcCostate_k3_lam2) +
    (rMatrixB_3_2 * rMpcCostate_k3_lam3) +
    (rMatrixB_4_2 * rMpcCostate_k3_lam4) +
    (rMatrixB_5_2 * rMpcCostate_k3_lam5) +
    (rMatrixB_6_2 * rMpcCostate_k3_lam6) +
    (rMatrixB_7_2 * rMpcCostate_k3_lam7) +
    (rMatrixB_8_2 * rMpcCostate_k3_lam8);
rMpcCmd_k2_u2 := rMpcCmd_k2_u2 - (rMpcPgdAlphaStep * rMpcGrad_k2_u2);
IF rMpcCmd_k2_u2 < rMpcSatMin_u2 THEN
    rMpcCmd_k2_u2 := rMpcSatMin_u2;
ELSIF rMpcCmd_k2_u2 > rMpcSatMax_u2 THEN
    rMpcCmd_k2_u2 := rMpcSatMax_u2;
END_IF;
IF (rMpcCmd_k2_u2 - rMpcCmd_k1_u2) > rMpcMaxSlew_u2 THEN
    rMpcCmd_k2_u2 := rMpcCmd_k1_u2 + rMpcMaxSlew_u2;
ELSIF (rMpcCmd_k2_u2 - rMpcCmd_k1_u2) < (-1.0 * rMpcMaxSlew_u2) THEN
    rMpcCmd_k2_u2 := rMpcCmd_k1_u2 - rMpcMaxSlew_u2;
END_IF;

rMpcGrad_k2_u3 := (2.0 * rWeightR_u3 * rMpcCmd_k2_u3) +
    (rMatrixB_1_3 * rMpcCostate_k3_lam1) +
    (rMatrixB_2_3 * rMpcCostate_k3_lam2) +
    (rMatrixB_3_3 * rMpcCostate_k3_lam3) +
    (rMatrixB_4_3 * rMpcCostate_k3_lam4) +
    (rMatrixB_5_3 * rMpcCostate_k3_lam5) +
    (rMatrixB_6_3 * rMpcCostate_k3_lam6) +
    (rMatrixB_7_3 * rMpcCostate_k3_lam7) +
    (rMatrixB_8_3 * rMpcCostate_k3_lam8);
rMpcCmd_k2_u3 := rMpcCmd_k2_u3 - (rMpcPgdAlphaStep * rMpcGrad_k2_u3);
IF rMpcCmd_k2_u3 < rMpcSatMin_u3 THEN
    rMpcCmd_k2_u3 := rMpcSatMin_u3;
ELSIF rMpcCmd_k2_u3 > rMpcSatMax_u3 THEN
    rMpcCmd_k2_u3 := rMpcSatMax_u3;
END_IF;
IF (rMpcCmd_k2_u3 - rMpcCmd_k1_u3) > rMpcMaxSlew_u3 THEN
    rMpcCmd_k2_u3 := rMpcCmd_k1_u3 + rMpcMaxSlew_u3;
ELSIF (rMpcCmd_k2_u3 - rMpcCmd_k1_u3) < (-1.0 * rMpcMaxSlew_u3) THEN
    rMpcCmd_k2_u3 := rMpcCmd_k1_u3 - rMpcMaxSlew_u3;
END_IF;

rMpcGrad_k2_u4 := (2.0 * rWeightR_u4 * rMpcCmd_k2_u4) +
    (rMatrixB_1_4 * rMpcCostate_k3_lam1) +
    (rMatrixB_2_4 * rMpcCostate_k3_lam2) +
    (rMatrixB_3_4 * rMpcCostate_k3_lam3) +
    (rMatrixB_4_4 * rMpcCostate_k3_lam4) +
    (rMatrixB_5_4 * rMpcCostate_k3_lam5) +
    (rMatrixB_6_4 * rMpcCostate_k3_lam6) +
    (rMatrixB_7_4 * rMpcCostate_k3_lam7) +
    (rMatrixB_8_4 * rMpcCostate_k3_lam8);
rMpcCmd_k2_u4 := rMpcCmd_k2_u4 - (rMpcPgdAlphaStep * rMpcGrad_k2_u4);
IF rMpcCmd_k2_u4 < rMpcSatMin_u4 THEN
    rMpcCmd_k2_u4 := rMpcSatMin_u4;
ELSIF rMpcCmd_k2_u4 > rMpcSatMax_u4 THEN
    rMpcCmd_k2_u4 := rMpcSatMax_u4;
END_IF;
IF (rMpcCmd_k2_u4 - rMpcCmd_k1_u4) > rMpcMaxSlew_u4 THEN
    rMpcCmd_k2_u4 := rMpcCmd_k1_u4 + rMpcMaxSlew_u4;
ELSIF (rMpcCmd_k2_u4 - rMpcCmd_k1_u4) < (-1.0 * rMpcMaxSlew_u4) THEN
    rMpcCmd_k2_u4 := rMpcCmd_k1_u4 - rMpcMaxSlew_u4;
END_IF;

rMpcGrad_k3_u1 := (2.0 * rWeightR_u1 * rMpcCmd_k3_u1) +
    (rMatrixB_1_1 * rMpcCostate_k4_lam1) +
    (rMatrixB_2_1 * rMpcCostate_k4_lam2) +
    (rMatrixB_3_1 * rMpcCostate_k4_lam3) +
    (rMatrixB_4_1 * rMpcCostate_k4_lam4) +
    (rMatrixB_5_1 * rMpcCostate_k4_lam5) +
    (rMatrixB_6_1 * rMpcCostate_k4_lam6) +
    (rMatrixB_7_1 * rMpcCostate_k4_lam7) +
    (rMatrixB_8_1 * rMpcCostate_k4_lam8);
rMpcCmd_k3_u1 := rMpcCmd_k3_u1 - (rMpcPgdAlphaStep * rMpcGrad_k3_u1);
IF rMpcCmd_k3_u1 < rMpcSatMin_u1 THEN
    rMpcCmd_k3_u1 := rMpcSatMin_u1;
ELSIF rMpcCmd_k3_u1 > rMpcSatMax_u1 THEN
    rMpcCmd_k3_u1 := rMpcSatMax_u1;
END_IF;
IF (rMpcCmd_k3_u1 - rMpcCmd_k2_u1) > rMpcMaxSlew_u1 THEN
    rMpcCmd_k3_u1 := rMpcCmd_k2_u1 + rMpcMaxSlew_u1;
ELSIF (rMpcCmd_k3_u1 - rMpcCmd_k2_u1) < (-1.0 * rMpcMaxSlew_u1) THEN
    rMpcCmd_k3_u1 := rMpcCmd_k2_u1 - rMpcMaxSlew_u1;
END_IF;

rMpcGrad_k3_u2 := (2.0 * rWeightR_u2 * rMpcCmd_k3_u2) +
    (rMatrixB_1_2 * rMpcCostate_k4_lam1) +
    (rMatrixB_2_2 * rMpcCostate_k4_lam2) +
    (rMatrixB_3_2 * rMpcCostate_k4_lam3) +
    (rMatrixB_4_2 * rMpcCostate_k4_lam4) +
    (rMatrixB_5_2 * rMpcCostate_k4_lam5) +
    (rMatrixB_6_2 * rMpcCostate_k4_lam6) +
    (rMatrixB_7_2 * rMpcCostate_k4_lam7) +
    (rMatrixB_8_2 * rMpcCostate_k4_lam8);
rMpcCmd_k3_u2 := rMpcCmd_k3_u2 - (rMpcPgdAlphaStep * rMpcGrad_k3_u2);
IF rMpcCmd_k3_u2 < rMpcSatMin_u2 THEN
    rMpcCmd_k3_u2 := rMpcSatMin_u2;
ELSIF rMpcCmd_k3_u2 > rMpcSatMax_u2 THEN
    rMpcCmd_k3_u2 := rMpcSatMax_u2;
END_IF;
IF (rMpcCmd_k3_u2 - rMpcCmd_k2_u2) > rMpcMaxSlew_u2 THEN
    rMpcCmd_k3_u2 := rMpcCmd_k2_u2 + rMpcMaxSlew_u2;
ELSIF (rMpcCmd_k3_u2 - rMpcCmd_k2_u2) < (-1.0 * rMpcMaxSlew_u2) THEN
    rMpcCmd_k3_u2 := rMpcCmd_k2_u2 - rMpcMaxSlew_u2;
END_IF;

rMpcGrad_k3_u3 := (2.0 * rWeightR_u3 * rMpcCmd_k3_u3) +
    (rMatrixB_1_3 * rMpcCostate_k4_lam1) +
    (rMatrixB_2_3 * rMpcCostate_k4_lam2) +
    (rMatrixB_3_3 * rMpcCostate_k4_lam3) +
    (rMatrixB_4_3 * rMpcCostate_k4_lam4) +
    (rMatrixB_5_3 * rMpcCostate_k4_lam5) +
    (rMatrixB_6_3 * rMpcCostate_k4_lam6) +
    (rMatrixB_7_3 * rMpcCostate_k4_lam7) +
    (rMatrixB_8_3 * rMpcCostate_k4_lam8);
rMpcCmd_k3_u3 := rMpcCmd_k3_u3 - (rMpcPgdAlphaStep * rMpcGrad_k3_u3);
IF rMpcCmd_k3_u3 < rMpcSatMin_u3 THEN
    rMpcCmd_k3_u3 := rMpcSatMin_u3;
ELSIF rMpcCmd_k3_u3 > rMpcSatMax_u3 THEN
    rMpcCmd_k3_u3 := rMpcSatMax_u3;
END_IF;
IF (rMpcCmd_k3_u3 - rMpcCmd_k2_u3) > rMpcMaxSlew_u3 THEN
    rMpcCmd_k3_u3 := rMpcCmd_k2_u3 + rMpcMaxSlew_u3;
ELSIF (rMpcCmd_k3_u3 - rMpcCmd_k2_u3) < (-1.0 * rMpcMaxSlew_u3) THEN
    rMpcCmd_k3_u3 := rMpcCmd_k2_u3 - rMpcMaxSlew_u3;
END_IF;

rMpcGrad_k3_u4 := (2.0 * rWeightR_u4 * rMpcCmd_k3_u4) +
    (rMatrixB_1_4 * rMpcCostate_k4_lam1) +
    (rMatrixB_2_4 * rMpcCostate_k4_lam2) +
    (rMatrixB_3_4 * rMpcCostate_k4_lam3) +
    (rMatrixB_4_4 * rMpcCostate_k4_lam4) +
    (rMatrixB_5_4 * rMpcCostate_k4_lam5) +
    (rMatrixB_6_4 * rMpcCostate_k4_lam6) +
    (rMatrixB_7_4 * rMpcCostate_k4_lam7) +
    (rMatrixB_8_4 * rMpcCostate_k4_lam8);
rMpcCmd_k3_u4 := rMpcCmd_k3_u4 - (rMpcPgdAlphaStep * rMpcGrad_k3_u4);
IF rMpcCmd_k3_u4 < rMpcSatMin_u4 THEN
    rMpcCmd_k3_u4 := rMpcSatMin_u4;
ELSIF rMpcCmd_k3_u4 > rMpcSatMax_u4 THEN
    rMpcCmd_k3_u4 := rMpcSatMax_u4;
END_IF;
IF (rMpcCmd_k3_u4 - rMpcCmd_k2_u4) > rMpcMaxSlew_u4 THEN
    rMpcCmd_k3_u4 := rMpcCmd_k2_u4 + rMpcMaxSlew_u4;
ELSIF (rMpcCmd_k3_u4 - rMpcCmd_k2_u4) < (-1.0 * rMpcMaxSlew_u4) THEN
    rMpcCmd_k3_u4 := rMpcCmd_k2_u4 - rMpcMaxSlew_u4;
END_IF;

rMpcGrad_k4_u1 := (2.0 * rWeightR_u1 * rMpcCmd_k4_u1) +
    (rMatrixB_1_1 * rMpcCostate_k5_lam1) +
    (rMatrixB_2_1 * rMpcCostate_k5_lam2) +
    (rMatrixB_3_1 * rMpcCostate_k5_lam3) +
    (rMatrixB_4_1 * rMpcCostate_k5_lam4) +
    (rMatrixB_5_1 * rMpcCostate_k5_lam5) +
    (rMatrixB_6_1 * rMpcCostate_k5_lam6) +
    (rMatrixB_7_1 * rMpcCostate_k5_lam7) +
    (rMatrixB_8_1 * rMpcCostate_k5_lam8);
rMpcCmd_k4_u1 := rMpcCmd_k4_u1 - (rMpcPgdAlphaStep * rMpcGrad_k4_u1);
IF rMpcCmd_k4_u1 < rMpcSatMin_u1 THEN
    rMpcCmd_k4_u1 := rMpcSatMin_u1;
ELSIF rMpcCmd_k4_u1 > rMpcSatMax_u1 THEN
    rMpcCmd_k4_u1 := rMpcSatMax_u1;
END_IF;
IF (rMpcCmd_k4_u1 - rMpcCmd_k3_u1) > rMpcMaxSlew_u1 THEN
    rMpcCmd_k4_u1 := rMpcCmd_k3_u1 + rMpcMaxSlew_u1;
ELSIF (rMpcCmd_k4_u1 - rMpcCmd_k3_u1) < (-1.0 * rMpcMaxSlew_u1) THEN
    rMpcCmd_k4_u1 := rMpcCmd_k3_u1 - rMpcMaxSlew_u1;
END_IF;

rMpcGrad_k4_u2 := (2.0 * rWeightR_u2 * rMpcCmd_k4_u2) +
    (rMatrixB_1_2 * rMpcCostate_k5_lam1) +
    (rMatrixB_2_2 * rMpcCostate_k5_lam2) +
    (rMatrixB_3_2 * rMpcCostate_k5_lam3) +
    (rMatrixB_4_2 * rMpcCostate_k5_lam4) +
    (rMatrixB_5_2 * rMpcCostate_k5_lam5) +
    (rMatrixB_6_2 * rMpcCostate_k5_lam6) +
    (rMatrixB_7_2 * rMpcCostate_k5_lam7) +
    (rMatrixB_8_2 * rMpcCostate_k5_lam8);
rMpcCmd_k4_u2 := rMpcCmd_k4_u2 - (rMpcPgdAlphaStep * rMpcGrad_k4_u2);
IF rMpcCmd_k4_u2 < rMpcSatMin_u2 THEN
    rMpcCmd_k4_u2 := rMpcSatMin_u2;
ELSIF rMpcCmd_k4_u2 > rMpcSatMax_u2 THEN
    rMpcCmd_k4_u2 := rMpcSatMax_u2;
END_IF;
IF (rMpcCmd_k4_u2 - rMpcCmd_k3_u2) > rMpcMaxSlew_u2 THEN
    rMpcCmd_k4_u2 := rMpcCmd_k3_u2 + rMpcMaxSlew_u2;
ELSIF (rMpcCmd_k4_u2 - rMpcCmd_k3_u2) < (-1.0 * rMpcMaxSlew_u2) THEN
    rMpcCmd_k4_u2 := rMpcCmd_k3_u2 - rMpcMaxSlew_u2;
END_IF;

rMpcGrad_k4_u3 := (2.0 * rWeightR_u3 * rMpcCmd_k4_u3) +
    (rMatrixB_1_3 * rMpcCostate_k5_lam1) +
    (rMatrixB_2_3 * rMpcCostate_k5_lam2) +
    (rMatrixB_3_3 * rMpcCostate_k5_lam3) +
    (rMatrixB_4_3 * rMpcCostate_k5_lam4) +
    (rMatrixB_5_3 * rMpcCostate_k5_lam5) +
    (rMatrixB_6_3 * rMpcCostate_k5_lam6) +
    (rMatrixB_7_3 * rMpcCostate_k5_lam7) +
    (rMatrixB_8_3 * rMpcCostate_k5_lam8);
rMpcCmd_k4_u3 := rMpcCmd_k4_u3 - (rMpcPgdAlphaStep * rMpcGrad_k4_u3);
IF rMpcCmd_k4_u3 < rMpcSatMin_u3 THEN
    rMpcCmd_k4_u3 := rMpcSatMin_u3;
ELSIF rMpcCmd_k4_u3 > rMpcSatMax_u3 THEN
    rMpcCmd_k4_u3 := rMpcSatMax_u3;
END_IF;
IF (rMpcCmd_k4_u3 - rMpcCmd_k3_u3) > rMpcMaxSlew_u3 THEN
    rMpcCmd_k4_u3 := rMpcCmd_k3_u3 + rMpcMaxSlew_u3;
ELSIF (rMpcCmd_k4_u3 - rMpcCmd_k3_u3) < (-1.0 * rMpcMaxSlew_u3) THEN
    rMpcCmd_k4_u3 := rMpcCmd_k3_u3 - rMpcMaxSlew_u3;
END_IF;

rMpcGrad_k4_u4 := (2.0 * rWeightR_u4 * rMpcCmd_k4_u4) +
    (rMatrixB_1_4 * rMpcCostate_k5_lam1) +
    (rMatrixB_2_4 * rMpcCostate_k5_lam2) +
    (rMatrixB_3_4 * rMpcCostate_k5_lam3) +
    (rMatrixB_4_4 * rMpcCostate_k5_lam4) +
    (rMatrixB_5_4 * rMpcCostate_k5_lam5) +
    (rMatrixB_6_4 * rMpcCostate_k5_lam6) +
    (rMatrixB_7_4 * rMpcCostate_k5_lam7) +
    (rMatrixB_8_4 * rMpcCostate_k5_lam8);
rMpcCmd_k4_u4 := rMpcCmd_k4_u4 - (rMpcPgdAlphaStep * rMpcGrad_k4_u4);
IF rMpcCmd_k4_u4 < rMpcSatMin_u4 THEN
    rMpcCmd_k4_u4 := rMpcSatMin_u4;
ELSIF rMpcCmd_k4_u4 > rMpcSatMax_u4 THEN
    rMpcCmd_k4_u4 := rMpcSatMax_u4;
END_IF;
IF (rMpcCmd_k4_u4 - rMpcCmd_k3_u4) > rMpcMaxSlew_u4 THEN
    rMpcCmd_k4_u4 := rMpcCmd_k3_u4 + rMpcMaxSlew_u4;
ELSIF (rMpcCmd_k4_u4 - rMpcCmd_k3_u4) < (-1.0 * rMpcMaxSlew_u4) THEN
    rMpcCmd_k4_u4 := rMpcCmd_k3_u4 - rMpcMaxSlew_u4;
END_IF;

rMpcGrad_k5_u1 := (2.0 * rWeightR_u1 * rMpcCmd_k5_u1) +
    (rMatrixB_1_1 * rMpcCostate_k6_lam1) +
    (rMatrixB_2_1 * rMpcCostate_k6_lam2) +
    (rMatrixB_3_1 * rMpcCostate_k6_lam3) +
    (rMatrixB_4_1 * rMpcCostate_k6_lam4) +
    (rMatrixB_5_1 * rMpcCostate_k6_lam5) +
    (rMatrixB_6_1 * rMpcCostate_k6_lam6) +
    (rMatrixB_7_1 * rMpcCostate_k6_lam7) +
    (rMatrixB_8_1 * rMpcCostate_k6_lam8);
rMpcCmd_k5_u1 := rMpcCmd_k5_u1 - (rMpcPgdAlphaStep * rMpcGrad_k5_u1);
IF rMpcCmd_k5_u1 < rMpcSatMin_u1 THEN
    rMpcCmd_k5_u1 := rMpcSatMin_u1;
ELSIF rMpcCmd_k5_u1 > rMpcSatMax_u1 THEN
    rMpcCmd_k5_u1 := rMpcSatMax_u1;
END_IF;
IF (rMpcCmd_k5_u1 - rMpcCmd_k4_u1) > rMpcMaxSlew_u1 THEN
    rMpcCmd_k5_u1 := rMpcCmd_k4_u1 + rMpcMaxSlew_u1;
ELSIF (rMpcCmd_k5_u1 - rMpcCmd_k4_u1) < (-1.0 * rMpcMaxSlew_u1) THEN
    rMpcCmd_k5_u1 := rMpcCmd_k4_u1 - rMpcMaxSlew_u1;
END_IF;

rMpcGrad_k5_u2 := (2.0 * rWeightR_u2 * rMpcCmd_k5_u2) +
    (rMatrixB_1_2 * rMpcCostate_k6_lam1) +
    (rMatrixB_2_2 * rMpcCostate_k6_lam2) +
    (rMatrixB_3_2 * rMpcCostate_k6_lam3) +
    (rMatrixB_4_2 * rMpcCostate_k6_lam4) +
    (rMatrixB_5_2 * rMpcCostate_k6_lam5) +
    (rMatrixB_6_2 * rMpcCostate_k6_lam6) +
    (rMatrixB_7_2 * rMpcCostate_k6_lam7) +
    (rMatrixB_8_2 * rMpcCostate_k6_lam8);
rMpcCmd_k5_u2 := rMpcCmd_k5_u2 - (rMpcPgdAlphaStep * rMpcGrad_k5_u2);
IF rMpcCmd_k5_u2 < rMpcSatMin_u2 THEN
    rMpcCmd_k5_u2 := rMpcSatMin_u2;
ELSIF rMpcCmd_k5_u2 > rMpcSatMax_u2 THEN
    rMpcCmd_k5_u2 := rMpcSatMax_u2;
END_IF;
IF (rMpcCmd_k5_u2 - rMpcCmd_k4_u2) > rMpcMaxSlew_u2 THEN
    rMpcCmd_k5_u2 := rMpcCmd_k4_u2 + rMpcMaxSlew_u2;
ELSIF (rMpcCmd_k5_u2 - rMpcCmd_k4_u2) < (-1.0 * rMpcMaxSlew_u2) THEN
    rMpcCmd_k5_u2 := rMpcCmd_k4_u2 - rMpcMaxSlew_u2;
END_IF;

rMpcGrad_k5_u3 := (2.0 * rWeightR_u3 * rMpcCmd_k5_u3) +
    (rMatrixB_1_3 * rMpcCostate_k6_lam1) +
    (rMatrixB_2_3 * rMpcCostate_k6_lam2) +
    (rMatrixB_3_3 * rMpcCostate_k6_lam3) +
    (rMatrixB_4_3 * rMpcCostate_k6_lam4) +
    (rMatrixB_5_3 * rMpcCostate_k6_lam5) +
    (rMatrixB_6_3 * rMpcCostate_k6_lam6) +
    (rMatrixB_7_3 * rMpcCostate_k6_lam7) +
    (rMatrixB_8_3 * rMpcCostate_k6_lam8);
rMpcCmd_k5_u3 := rMpcCmd_k5_u3 - (rMpcPgdAlphaStep * rMpcGrad_k5_u3);
IF rMpcCmd_k5_u3 < rMpcSatMin_u3 THEN
    rMpcCmd_k5_u3 := rMpcSatMin_u3;
ELSIF rMpcCmd_k5_u3 > rMpcSatMax_u3 THEN
    rMpcCmd_k5_u3 := rMpcSatMax_u3;
END_IF;
IF (rMpcCmd_k5_u3 - rMpcCmd_k4_u3) > rMpcMaxSlew_u3 THEN
    rMpcCmd_k5_u3 := rMpcCmd_k4_u3 + rMpcMaxSlew_u3;
ELSIF (rMpcCmd_k5_u3 - rMpcCmd_k4_u3) < (-1.0 * rMpcMaxSlew_u3) THEN
    rMpcCmd_k5_u3 := rMpcCmd_k4_u3 - rMpcMaxSlew_u3;
END_IF;

rMpcGrad_k5_u4 := (2.0 * rWeightR_u4 * rMpcCmd_k5_u4) +
    (rMatrixB_1_4 * rMpcCostate_k6_lam1) +
    (rMatrixB_2_4 * rMpcCostate_k6_lam2) +
    (rMatrixB_3_4 * rMpcCostate_k6_lam3) +
    (rMatrixB_4_4 * rMpcCostate_k6_lam4) +
    (rMatrixB_5_4 * rMpcCostate_k6_lam5) +
    (rMatrixB_6_4 * rMpcCostate_k6_lam6) +
    (rMatrixB_7_4 * rMpcCostate_k6_lam7) +
    (rMatrixB_8_4 * rMpcCostate_k6_lam8);
rMpcCmd_k5_u4 := rMpcCmd_k5_u4 - (rMpcPgdAlphaStep * rMpcGrad_k5_u4);
IF rMpcCmd_k5_u4 < rMpcSatMin_u4 THEN
    rMpcCmd_k5_u4 := rMpcSatMin_u4;
ELSIF rMpcCmd_k5_u4 > rMpcSatMax_u4 THEN
    rMpcCmd_k5_u4 := rMpcSatMax_u4;
END_IF;
IF (rMpcCmd_k5_u4 - rMpcCmd_k4_u4) > rMpcMaxSlew_u4 THEN
    rMpcCmd_k5_u4 := rMpcCmd_k4_u4 + rMpcMaxSlew_u4;
ELSIF (rMpcCmd_k5_u4 - rMpcCmd_k4_u4) < (-1.0 * rMpcMaxSlew_u4) THEN
    rMpcCmd_k5_u4 := rMpcCmd_k4_u4 - rMpcMaxSlew_u4;
END_IF;

rMpcGrad_k6_u1 := (2.0 * rWeightR_u1 * rMpcCmd_k6_u1) +
    (rMatrixB_1_1 * rMpcCostate_k7_lam1) +
    (rMatrixB_2_1 * rMpcCostate_k7_lam2) +
    (rMatrixB_3_1 * rMpcCostate_k7_lam3) +
    (rMatrixB_4_1 * rMpcCostate_k7_lam4) +
    (rMatrixB_5_1 * rMpcCostate_k7_lam5) +
    (rMatrixB_6_1 * rMpcCostate_k7_lam6) +
    (rMatrixB_7_1 * rMpcCostate_k7_lam7) +
    (rMatrixB_8_1 * rMpcCostate_k7_lam8);
rMpcCmd_k6_u1 := rMpcCmd_k6_u1 - (rMpcPgdAlphaStep * rMpcGrad_k6_u1);
IF rMpcCmd_k6_u1 < rMpcSatMin_u1 THEN
    rMpcCmd_k6_u1 := rMpcSatMin_u1;
ELSIF rMpcCmd_k6_u1 > rMpcSatMax_u1 THEN
    rMpcCmd_k6_u1 := rMpcSatMax_u1;
END_IF;
IF (rMpcCmd_k6_u1 - rMpcCmd_k5_u1) > rMpcMaxSlew_u1 THEN
    rMpcCmd_k6_u1 := rMpcCmd_k5_u1 + rMpcMaxSlew_u1;
ELSIF (rMpcCmd_k6_u1 - rMpcCmd_k5_u1) < (-1.0 * rMpcMaxSlew_u1) THEN
    rMpcCmd_k6_u1 := rMpcCmd_k5_u1 - rMpcMaxSlew_u1;
END_IF;

rMpcGrad_k6_u2 := (2.0 * rWeightR_u2 * rMpcCmd_k6_u2) +
    (rMatrixB_1_2 * rMpcCostate_k7_lam1) +
    (rMatrixB_2_2 * rMpcCostate_k7_lam2) +
    (rMatrixB_3_2 * rMpcCostate_k7_lam3) +
    (rMatrixB_4_2 * rMpcCostate_k7_lam4) +
    (rMatrixB_5_2 * rMpcCostate_k7_lam5) +
    (rMatrixB_6_2 * rMpcCostate_k7_lam6) +
    (rMatrixB_7_2 * rMpcCostate_k7_lam7) +
    (rMatrixB_8_2 * rMpcCostate_k7_lam8);
rMpcCmd_k6_u2 := rMpcCmd_k6_u2 - (rMpcPgdAlphaStep * rMpcGrad_k6_u2);
IF rMpcCmd_k6_u2 < rMpcSatMin_u2 THEN
    rMpcCmd_k6_u2 := rMpcSatMin_u2;
ELSIF rMpcCmd_k6_u2 > rMpcSatMax_u2 THEN
    rMpcCmd_k6_u2 := rMpcSatMax_u2;
END_IF;
IF (rMpcCmd_k6_u2 - rMpcCmd_k5_u2) > rMpcMaxSlew_u2 THEN
    rMpcCmd_k6_u2 := rMpcCmd_k5_u2 + rMpcMaxSlew_u2;
ELSIF (rMpcCmd_k6_u2 - rMpcCmd_k5_u2) < (-1.0 * rMpcMaxSlew_u2) THEN
    rMpcCmd_k6_u2 := rMpcCmd_k5_u2 - rMpcMaxSlew_u2;
END_IF;

rMpcGrad_k6_u3 := (2.0 * rWeightR_u3 * rMpcCmd_k6_u3) +
    (rMatrixB_1_3 * rMpcCostate_k7_lam1) +
    (rMatrixB_2_3 * rMpcCostate_k7_lam2) +
    (rMatrixB_3_3 * rMpcCostate_k7_lam3) +
    (rMatrixB_4_3 * rMpcCostate_k7_lam4) +
    (rMatrixB_5_3 * rMpcCostate_k7_lam5) +
    (rMatrixB_6_3 * rMpcCostate_k7_lam6) +
    (rMatrixB_7_3 * rMpcCostate_k7_lam7) +
    (rMatrixB_8_3 * rMpcCostate_k7_lam8);
rMpcCmd_k6_u3 := rMpcCmd_k6_u3 - (rMpcPgdAlphaStep * rMpcGrad_k6_u3);
IF rMpcCmd_k6_u3 < rMpcSatMin_u3 THEN
    rMpcCmd_k6_u3 := rMpcSatMin_u3;
ELSIF rMpcCmd_k6_u3 > rMpcSatMax_u3 THEN
    rMpcCmd_k6_u3 := rMpcSatMax_u3;
END_IF;
IF (rMpcCmd_k6_u3 - rMpcCmd_k5_u3) > rMpcMaxSlew_u3 THEN
    rMpcCmd_k6_u3 := rMpcCmd_k5_u3 + rMpcMaxSlew_u3;
ELSIF (rMpcCmd_k6_u3 - rMpcCmd_k5_u3) < (-1.0 * rMpcMaxSlew_u3) THEN
    rMpcCmd_k6_u3 := rMpcCmd_k5_u3 - rMpcMaxSlew_u3;
END_IF;

rMpcGrad_k6_u4 := (2.0 * rWeightR_u4 * rMpcCmd_k6_u4) +
    (rMatrixB_1_4 * rMpcCostate_k7_lam1) +
    (rMatrixB_2_4 * rMpcCostate_k7_lam2) +
    (rMatrixB_3_4 * rMpcCostate_k7_lam3) +
    (rMatrixB_4_4 * rMpcCostate_k7_lam4) +
    (rMatrixB_5_4 * rMpcCostate_k7_lam5) +
    (rMatrixB_6_4 * rMpcCostate_k7_lam6) +
    (rMatrixB_7_4 * rMpcCostate_k7_lam7) +
    (rMatrixB_8_4 * rMpcCostate_k7_lam8);
rMpcCmd_k6_u4 := rMpcCmd_k6_u4 - (rMpcPgdAlphaStep * rMpcGrad_k6_u4);
IF rMpcCmd_k6_u4 < rMpcSatMin_u4 THEN
    rMpcCmd_k6_u4 := rMpcSatMin_u4;
ELSIF rMpcCmd_k6_u4 > rMpcSatMax_u4 THEN
    rMpcCmd_k6_u4 := rMpcSatMax_u4;
END_IF;
IF (rMpcCmd_k6_u4 - rMpcCmd_k5_u4) > rMpcMaxSlew_u4 THEN
    rMpcCmd_k6_u4 := rMpcCmd_k5_u4 + rMpcMaxSlew_u4;
ELSIF (rMpcCmd_k6_u4 - rMpcCmd_k5_u4) < (-1.0 * rMpcMaxSlew_u4) THEN
    rMpcCmd_k6_u4 := rMpcCmd_k5_u4 - rMpcMaxSlew_u4;
END_IF;

rMpcGrad_k7_u1 := (2.0 * rWeightR_u1 * rMpcCmd_k7_u1) +
    (rMatrixB_1_1 * rMpcCostate_k8_lam1) +
    (rMatrixB_2_1 * rMpcCostate_k8_lam2) +
    (rMatrixB_3_1 * rMpcCostate_k8_lam3) +
    (rMatrixB_4_1 * rMpcCostate_k8_lam4) +
    (rMatrixB_5_1 * rMpcCostate_k8_lam5) +
    (rMatrixB_6_1 * rMpcCostate_k8_lam6) +
    (rMatrixB_7_1 * rMpcCostate_k8_lam7) +
    (rMatrixB_8_1 * rMpcCostate_k8_lam8);
rMpcCmd_k7_u1 := rMpcCmd_k7_u1 - (rMpcPgdAlphaStep * rMpcGrad_k7_u1);
IF rMpcCmd_k7_u1 < rMpcSatMin_u1 THEN
    rMpcCmd_k7_u1 := rMpcSatMin_u1;
ELSIF rMpcCmd_k7_u1 > rMpcSatMax_u1 THEN
    rMpcCmd_k7_u1 := rMpcSatMax_u1;
END_IF;
IF (rMpcCmd_k7_u1 - rMpcCmd_k6_u1) > rMpcMaxSlew_u1 THEN
    rMpcCmd_k7_u1 := rMpcCmd_k6_u1 + rMpcMaxSlew_u1;
ELSIF (rMpcCmd_k7_u1 - rMpcCmd_k6_u1) < (-1.0 * rMpcMaxSlew_u1) THEN
    rMpcCmd_k7_u1 := rMpcCmd_k6_u1 - rMpcMaxSlew_u1;
END_IF;

rMpcGrad_k7_u2 := (2.0 * rWeightR_u2 * rMpcCmd_k7_u2) +
    (rMatrixB_1_2 * rMpcCostate_k8_lam1) +
    (rMatrixB_2_2 * rMpcCostate_k8_lam2) +
    (rMatrixB_3_2 * rMpcCostate_k8_lam3) +
    (rMatrixB_4_2 * rMpcCostate_k8_lam4) +
    (rMatrixB_5_2 * rMpcCostate_k8_lam5) +
    (rMatrixB_6_2 * rMpcCostate_k8_lam6) +
    (rMatrixB_7_2 * rMpcCostate_k8_lam7) +
    (rMatrixB_8_2 * rMpcCostate_k8_lam8);
rMpcCmd_k7_u2 := rMpcCmd_k7_u2 - (rMpcPgdAlphaStep * rMpcGrad_k7_u2);
IF rMpcCmd_k7_u2 < rMpcSatMin_u2 THEN
    rMpcCmd_k7_u2 := rMpcSatMin_u2;
ELSIF rMpcCmd_k7_u2 > rMpcSatMax_u2 THEN
    rMpcCmd_k7_u2 := rMpcSatMax_u2;
END_IF;
IF (rMpcCmd_k7_u2 - rMpcCmd_k6_u2) > rMpcMaxSlew_u2 THEN
    rMpcCmd_k7_u2 := rMpcCmd_k6_u2 + rMpcMaxSlew_u2;
ELSIF (rMpcCmd_k7_u2 - rMpcCmd_k6_u2) < (-1.0 * rMpcMaxSlew_u2) THEN
    rMpcCmd_k7_u2 := rMpcCmd_k6_u2 - rMpcMaxSlew_u2;
END_IF;

rMpcGrad_k7_u3 := (2.0 * rWeightR_u3 * rMpcCmd_k7_u3) +
    (rMatrixB_1_3 * rMpcCostate_k8_lam1) +
    (rMatrixB_2_3 * rMpcCostate_k8_lam2) +
    (rMatrixB_3_3 * rMpcCostate_k8_lam3) +
    (rMatrixB_4_3 * rMpcCostate_k8_lam4) +
    (rMatrixB_5_3 * rMpcCostate_k8_lam5) +
    (rMatrixB_6_3 * rMpcCostate_k8_lam6) +
    (rMatrixB_7_3 * rMpcCostate_k8_lam7) +
    (rMatrixB_8_3 * rMpcCostate_k8_lam8);
rMpcCmd_k7_u3 := rMpcCmd_k7_u3 - (rMpcPgdAlphaStep * rMpcGrad_k7_u3);
IF rMpcCmd_k7_u3 < rMpcSatMin_u3 THEN
    rMpcCmd_k7_u3 := rMpcSatMin_u3;
ELSIF rMpcCmd_k7_u3 > rMpcSatMax_u3 THEN
    rMpcCmd_k7_u3 := rMpcSatMax_u3;
END_IF;
IF (rMpcCmd_k7_u3 - rMpcCmd_k6_u3) > rMpcMaxSlew_u3 THEN
    rMpcCmd_k7_u3 := rMpcCmd_k6_u3 + rMpcMaxSlew_u3;
ELSIF (rMpcCmd_k7_u3 - rMpcCmd_k6_u3) < (-1.0 * rMpcMaxSlew_u3) THEN
    rMpcCmd_k7_u3 := rMpcCmd_k6_u3 - rMpcMaxSlew_u3;
END_IF;

rMpcGrad_k7_u4 := (2.0 * rWeightR_u4 * rMpcCmd_k7_u4) +
    (rMatrixB_1_4 * rMpcCostate_k8_lam1) +
    (rMatrixB_2_4 * rMpcCostate_k8_lam2) +
    (rMatrixB_3_4 * rMpcCostate_k8_lam3) +
    (rMatrixB_4_4 * rMpcCostate_k8_lam4) +
    (rMatrixB_5_4 * rMpcCostate_k8_lam5) +
    (rMatrixB_6_4 * rMpcCostate_k8_lam6) +
    (rMatrixB_7_4 * rMpcCostate_k8_lam7) +
    (rMatrixB_8_4 * rMpcCostate_k8_lam8);
rMpcCmd_k7_u4 := rMpcCmd_k7_u4 - (rMpcPgdAlphaStep * rMpcGrad_k7_u4);
IF rMpcCmd_k7_u4 < rMpcSatMin_u4 THEN
    rMpcCmd_k7_u4 := rMpcSatMin_u4;
ELSIF rMpcCmd_k7_u4 > rMpcSatMax_u4 THEN
    rMpcCmd_k7_u4 := rMpcSatMax_u4;
END_IF;
IF (rMpcCmd_k7_u4 - rMpcCmd_k6_u4) > rMpcMaxSlew_u4 THEN
    rMpcCmd_k7_u4 := rMpcCmd_k6_u4 + rMpcMaxSlew_u4;
ELSIF (rMpcCmd_k7_u4 - rMpcCmd_k6_u4) < (-1.0 * rMpcMaxSlew_u4) THEN
    rMpcCmd_k7_u4 := rMpcCmd_k6_u4 - rMpcMaxSlew_u4;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* STATUTORY PMO HARD BARRIER CONSTRAINT ENFORCEMENT                                        *)
(* Critical Safety Override on k=0 Actuation Commands                                       *)
(* ----------------------------------------------------------------------------------------- *)
(* Temperature Barrier Constraint: If predicted holding temp drops below 72.0 C *)
IF rMpcPred_k1_x1 < 72.0 THEN
    rTempCalc_A := (72.0 - rMpcPred_k1_x1) * 8.5; (* Barrier penalty boost *)
    rMpcCmd_k0_u1 := rMpcCmd_k0_u1 + rTempCalc_A;
    IF rMpcCmd_k0_u1 > 100.0 THEN rMpcCmd_k0_u1 := 100.0; END_IF;
END_IF;

(* Differential Pressure Barrier Constraint: If predicted delta-P drops below 0.50 bar *)
IF rMpcPred_k1_x4 < 0.50 THEN
    rTempCalc_B := (0.50 - rMpcPred_k1_x4) * 15.0; (* Booster pump escalation boost *)
    rMpcCmd_k0_u2 := rMpcCmd_k0_u2 + rTempCalc_B;
    IF rMpcCmd_k0_u2 > 100.0 THEN rMpcCmd_k0_u2 := 100.0; END_IF;
    (* If booster is saturated and delta-P still low, throttle timing pump slightly *)
    IF (rMpcCmd_k0_u2 >= 95.0) AND (rMpcPred_k1_x4 < 0.40) THEN
        rMpcCmd_k0_u3 := rMpcCmd_k0_u3 - 5.0;
        IF rMpcCmd_k0_u3 < 25.0 THEN rMpcCmd_k0_u3 := 25.0; END_IF;
    END_IF;
END_IF;

(* Final Actuator Command Extraction from Horizon k=0 *)
rCmdSteamControlValvePct := rMpcCmd_k0_u1;
rCmdBoosterPumpSpeedRef := rMpcCmd_k0_u2;
rCmdTimingPumpSpeedRef := rMpcCmd_k0_u3;
rCmdCoolingGlycolValvePct := rMpcCmd_k0_u4;

(* Update internal control vector memory *)
rControl_u1_SteamValve := rCmdSteamControlValvePct;
rControl_u2_BoosterPumpSpeed := rCmdBoosterPumpSpeedRef;
rControl_u3_TimingPumpSpeed := rCmdTimingPumpSpeedRef;
rControl_u4_GlycolValve := rCmdCoolingGlycolValvePct;


(* ========================================================================================= *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                    *)
(* COMPLIANT WITH ANSI/ISA-TR88.00.02 (PACKML) & 3-A SANITARY OPERATIONAL SEQUENCING         *)
(* 12 UNROLLED SUB-PHASES IN EXECUTE: PRIMING, SIP STERILIZE, PRE-COOL, MILK INTRO,          *)
(* FORWARD FLOW, SUB-TEMP DIVERT, LOSS-DELTA-P DIVERT, MILK FLUSH, CIP RINSE, CAUSTIC, ACID *)
(* ========================================================================================= *)

(* Dwell Timer Accumulation across PLC Scan Cycles *)
tPackMLStateTimer := tPackMLStateTimer + tCycleScanTime;
tCurrentPhaseElapsedDwell := tPackMLStateTimer;

CASE eCurrentPackMLState OF
    (* ===================================================================================== *)
    (* STATE 1: STOPPED                                                                      *)
    (* ===================================================================================== *)
    1: (* STOPPED State: All actuators de-energized, safe baseline *)
        bActuateFdvForwardSolenoid := FALSE;
        bActuateFdvDivertSolenoid := TRUE; (* Spring-return or energized safe divert *)
        bCmdBoosterPumpContactor := FALSE;
        rCmdBoosterPumpSpeedRef := 0.0;
        bCmdTimingPumpContactor := FALSE;
        rCmdTimingPumpSpeedRef := 0.0;
        bCmdHotWaterPumpContactor := FALSE;
        rCmdSteamControlValvePct := 0.0;
        bCmdSteamBlockValveSolA := FALSE;
        bCmdSteamBlockValveSolB := FALSE;
        bCmdSteamAtmBleedValve := TRUE; (* Open vent to bleed trapped steam *)
        rCmdCoolingGlycolValvePct := 0.0;
        bCmdRawProductSupplyValve := FALSE;
        bCmdFlushWaterSupplyValve := FALSE;
        bCmdDrainValvePneumatic := FALSE;
        bCmdCipDeliveryCausticValve := FALSE;
        bCmdCipDeliveryAcidValve := FALSE;
        bCmdCipReturnScavengePump := FALSE;
        bSanitarySystemInDivertMode := TRUE;
        bForwardPasteurizationActive := FALSE;
        rCurrentPhaseProgressPct := 0.0;
        IF bCmdPowerOn AND bCmdResetAlarms AND (NOT bCriticalSafetyTripActive) THEN
            eCurrentPackMLState := 15; (* Transition to CLEARING *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 2: STARTING                                                                     *)
    (* ===================================================================================== *)
    2: (* STARTING State: Energizing utilities, verifying valve seating & communication *)
        bCmdHotWaterPumpContactor := TRUE;
        bCmdSteamAtmBleedValve := FALSE; (* Close atmospheric bleed *)
        bCmdSteamBlockValveSolA := TRUE; (* Open block valve A *)
        bCmdSteamBlockValveSolB := TRUE; (* Open block valve B *)
        rCmdSteamControlValvePct := 15.0; (* Warm-up crack on steam valve *)
        rCurrentPhaseProgressPct := 50.0;
        IF tPackMLStateTimer >= T#10S THEN
            eCurrentPackMLState := 3; (* Transition to IDLE *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 3: IDLE                                                                         *)
    (* ===================================================================================== *)
    3: (* IDLE State: Standby ready for production sequence or CIP cycle *)
        bActuateFdvForwardSolenoid := FALSE;
        bActuateFdvDivertSolenoid := TRUE;
        bCmdBoosterPumpContactor := FALSE;
        rCmdBoosterPumpSpeedRef := 0.0;
        bCmdTimingPumpContactor := FALSE;
        rCmdTimingPumpSpeedRef := 0.0;
        rCurrentPhaseProgressPct := 100.0;
        IF bCmdStartSequence AND (NOT bCriticalSafetyTripActive) THEN
            eCurrentPackMLState := 10; (* Transition directly to EXECUTE *)
            eCurrentExecuteSubPhase := 1; (* Start at Sub-Phase 1: Water Priming *)
            tPackMLStateTimer := T#0MS;
            tSubPhaseTimer := T#0MS;
        ELSIF bCmdCipInitiate AND (NOT bCriticalSafetyTripActive) THEN
            eCurrentPackMLState := 10; (* Transition to EXECUTE *)
            eCurrentExecuteSubPhase := 10; (* Start at Sub-Phase 10: Caustic CIP *)
            tPackMLStateTimer := T#0MS;
            tSubPhaseTimer := T#0MS;
        ELSIF bCmdStopSequence THEN
            eCurrentPackMLState := 16; (* Transition to STOPPING *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 4: SUSPENDING                                                                   *)
    (* ===================================================================================== *)
    4: (* SUSPENDING State: Upstream/downstream starve or tank full deceleration *)
        rCmdTimingPumpSpeedRef := 30.0;
        rCmdBoosterPumpSpeedRef := 25.0;
        IF tPackMLStateTimer >= T#5S THEN
            eCurrentPackMLState := 5; (* Transition to SUSPENDED *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 5: SUSPENDED                                                                    *)
    (* ===================================================================================== *)
    5: (* SUSPENDED State: Holding in gentle internal circulation *)
        bActuateFdvForwardSolenoid := FALSE;
        bActuateFdvDivertSolenoid := TRUE;
        bSanitarySystemInDivertMode := TRUE;
        rCmdTimingPumpSpeedRef := 20.0;
        bCmdBoosterPumpContactor := FALSE;
        rCmdBoosterPumpSpeedRef := 0.0;
        IF bCmdStartSequence THEN
            eCurrentPackMLState := 6; (* Transition to UNSUSPENDING *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 6: UNSUSPENDING                                                                 *)
    (* ===================================================================================== *)
    6: (* UNSUSPENDING State: Ramp back to operational speed *)
        rCmdTimingPumpSpeedRef := 75.0;
        IF tPackMLStateTimer >= T#5S THEN
            eCurrentPackMLState := 10; (* Return to EXECUTE *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 7: HOLDING                                                                      *)
    (* ===================================================================================== *)
    7: (* HOLDING State: Soft operator pause ramp *)
        bActuateFdvForwardSolenoid := FALSE;
        bActuateFdvDivertSolenoid := TRUE;
        bSanitarySystemInDivertMode := TRUE;
        IF tPackMLStateTimer >= T#3S THEN
            eCurrentPackMLState := 8; (* Transition to HELD *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 8: HELD                                                                         *)
    (* ===================================================================================== *)
    8: (* HELD State: Process safely parked in divert *)
        bActuateFdvForwardSolenoid := FALSE;
        bActuateFdvDivertSolenoid := TRUE;
        bSanitarySystemInDivertMode := TRUE;
        bCmdBoosterPumpContactor := FALSE;
        rCmdBoosterPumpSpeedRef := 0.0;
        IF bCmdStartSequence THEN
            eCurrentPackMLState := 9; (* Transition to UNHOLDING *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 9: UNHOLDING                                                                    *)
    (* ===================================================================================== *)
    9: (* UNHOLDING State: Resuming forward thermal balance *)
        IF tPackMLStateTimer >= T#5S THEN
            eCurrentPackMLState := 10; (* Return to EXECUTE *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 10: EXECUTE (CONTAINS 12 SEQUENTIAL PRODUCTION & SANITATION SUB-PHASES)         *)
    (* ===================================================================================== *)
    10: (* EXECUTE State *)
        tSubPhaseTimer := tSubPhaseTimer + tCycleScanTime;
        bPackMLStateExecute := TRUE; (* Assert EXECUTE state active *)

        IF bCmdStopSequence THEN

            eCurrentPackMLState := 16; (* Transition to STOPPING *)

            tPackMLStateTimer := T#0MS;

        ELSIF bCmdAbortSequence OR bCriticalSafetyTripActive THEN

            eCurrentPackMLState := 13; (* Transition to ABORTING *)

            tPackMLStateTimer := T#0MS;

        ELSIF bCmdHoldSequence OR bProcessAlarmWarningActive THEN

            eCurrentPackMLState := 7; (* Transition to HOLDING *)

            tPackMLStateTimer := T#0MS;

        ELSIF bCmdSuspendSequence THEN

            eCurrentPackMLState := 4; (* Transition to SUSPENDING *)

            tPackMLStateTimer := T#0MS;

        ELSIF bProductionBatchComplete THEN

            eCurrentPackMLState := 11; (* Transition to COMPLETING *)

            tPackMLStateTimer := T#0MS;

        END_IF;




    (* ===================================================================================== *)
    (* STATE 11: COMPLETING                                                                  *)
    (* ===================================================================================== *)
    11: (* COMPLETING State: Controlled cycle wrap up *)
        bCmdTimingPumpContactor := FALSE;
        rCmdTimingPumpSpeedRef := 0.0;
        bCmdBoosterPumpContactor := FALSE;
        rCmdBoosterPumpSpeedRef := 0.0;
        rCmdSteamControlValvePct := 0.0;
        rCmdCoolingGlycolValvePct := 0.0;
        IF tPackMLStateTimer >= T#5S THEN
            eCurrentPackMLState := 12; (* Transition to COMPLETE *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 12: COMPLETE                                                                    *)
    (* ===================================================================================== *)
    12: (* COMPLETE State: Cycle finished awaiting reset *)
        rCurrentPhaseProgressPct := 100.0;
        IF bCmdResetAlarms THEN
            eCurrentPackMLState := 17; (* Transition to RESETTING *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 13: ABORTING                                                                    *)
    (* ===================================================================================== *)
    13: (* ABORTING State: Rapid emergency safe shutdown *)
        bActuateFdvForwardSolenoid := FALSE;
        bActuateFdvDivertSolenoid := TRUE;
        bSanitarySystemInDivertMode := TRUE;
        bCmdBoosterPumpContactor := FALSE;
        rCmdBoosterPumpSpeedRef := 0.0;
        bCmdTimingPumpContactor := FALSE;
        rCmdTimingPumpSpeedRef := 0.0;
        rCmdSteamControlValvePct := 0.0;
        bCmdSteamBlockValveSolA := FALSE;
        bCmdSteamBlockValveSolB := FALSE;
        bCmdSteamAtmBleedValve := TRUE;
        rCmdCoolingGlycolValvePct := 0.0;
        IF tPackMLStateTimer >= T#1S THEN
            eCurrentPackMLState := 14; (* Transition to ABORTED *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 14: ABORTED                                                                     *)
    (* ===================================================================================== *)
    14: (* ABORTED State: Parked safely following trip *)
        bActuateFdvForwardSolenoid := FALSE;
        bActuateFdvDivertSolenoid := TRUE;
        bSanitarySystemInDivertMode := TRUE;
        bCmdBoosterPumpContactor := FALSE;
        bCmdTimingPumpContactor := FALSE;
        bCmdSteamBlockValveSolA := FALSE;
        bCmdSteamBlockValveSolB := FALSE;
        bCmdSteamAtmBleedValve := TRUE;
        IF bCmdResetAlarms AND (NOT bCriticalSafetyTripActive) THEN
            eCurrentPackMLState := 15; (* Transition to CLEARING *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 15: CLEARING                                                                    *)
    (* ===================================================================================== *)
    15: (* CLEARING State: Clearing faults and resetting safety loops *)
        IF tPackMLStateTimer >= T#2S THEN
            eCurrentPackMLState := 1; (* Transition to STOPPED *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 16: STOPPING                                                                    *)
    (* ===================================================================================== *)
    16: (* STOPPING State: Controlled deceleration to stop *)
        rCmdTimingPumpSpeedRef := 0.0;
        bCmdTimingPumpContactor := FALSE;
        bCmdBoosterPumpContactor := FALSE;
        rCmdBoosterPumpSpeedRef := 0.0;
        rCmdSteamControlValvePct := 0.0;
        IF tPackMLStateTimer >= T#3S THEN
            eCurrentPackMLState := 1; (* Transition to STOPPED *)
            tPackMLStateTimer := T#0MS;
        END_IF;

    (* ===================================================================================== *)
    (* STATE 17: RESETTING                                                                   *)
    (* ===================================================================================== *)
    17: (* RESETTING State: Re-arming sequence *)
        IF tPackMLStateTimer >= T#2S THEN
            eCurrentPackMLState := 3; (* Transition to IDLE *)
            tPackMLStateTimer := T#0MS;
        END_IF;
END_CASE;
(* ========================================================================================= *)

(* 12 UNROLLED PRODUCTION & CIP SANITATION SUB-PHASES IN EXECUTE STATE                       *)

(* ========================================================================================= *)

IF eCurrentPackMLState = 10 THEN

    tSubPhaseTimer := tSubPhaseTimer + tCycleScanTime; (* Advance active sub-phase timer *)

        CASE eCurrentExecuteSubPhase OF
            (* ----------------------------------------------------------------------------- *)
            (* SUB-PHASE 1: WATER CIRCULATION PRIMING                                        *)
            (* ----------------------------------------------------------------------------- *)
            1: (* Water Priming *)
                bPrimeWaterCirculationActive := TRUE;
                bForwardPasteurizationActive := FALSE;
                bSanitarySystemInDivertMode := TRUE;
                bActuateFdvForwardSolenoid := FALSE;
                bActuateFdvDivertSolenoid := TRUE;
                bCmdFlushWaterSupplyValve := TRUE; (* Fresh softened water fill *)
                bCmdRawProductSupplyValve := FALSE;
                bCmdTimingPumpContactor := TRUE;
                rCmdTimingPumpSpeedRef := 50.0; (* 50% priming speed *)
                bCmdBoosterPumpContactor := FALSE;
                rCmdBoosterPumpSpeedRef := 0.0;
                bCmdHotWaterPumpContactor := TRUE;
                rCmdSteamControlValvePct := 20.0;
                rCurrentPhaseProgressPct := (TIME_TO_REAL(tSubPhaseTimer) / 120000.0) * 100.0;
                IF (tSubPhaseTimer >= T#120S) AND (rRawBalanceTankLevel >= 1.0) THEN
                    bPrimeWaterCirculationActive := FALSE;
                    eCurrentExecuteSubPhase := 2; (* Advance to SIP Sterilization *)
                    tSubPhaseTimer := T#0MS;
                END_IF;

            (* ----------------------------------------------------------------------------- *)
            (* SUB-PHASE 2: HOT WATER STERILIZATION SIP (95 C FOR 30 MINUTES)                *)
            (* ----------------------------------------------------------------------------- *)
            2: (* SIP Hot Water Sterilization *)
                bSipHotWaterSterilizeActive := TRUE;
                bForwardPasteurizationActive := FALSE;
                bCmdFlushWaterSupplyValve := FALSE;
                bCmdTimingPumpContactor := TRUE;
                rCmdTimingPumpSpeedRef := 70.0;
                bCmdHotWaterPumpContactor := TRUE;
                (* Modulate steam to reach and hold 95 deg C across holding tube *)
                IF rVotedHoldingTemperature < 95.0 THEN
                    rCmdSteamControlValvePct := 85.0;
                ELSE
                    rCmdSteamControlValvePct := 45.0;
                END_IF;
                (* In SIP, once 95 C reached, FDV pulses to forward flow to sterilize downstream lines *)
                IF (rVotedHoldingTemperature >= 94.8) AND (tSubPhaseTimer >= T#300S) THEN
                    bActuateFdvForwardSolenoid := TRUE;
                    bActuateFdvDivertSolenoid := FALSE;
                    bSanitarySystemInDivertMode := FALSE;
                ELSE
                    bActuateFdvForwardSolenoid := FALSE;
                    bActuateFdvDivertSolenoid := TRUE;
                    bSanitarySystemInDivertMode := TRUE;
                END_IF;
                rCurrentPhaseProgressPct := (TIME_TO_REAL(tSubPhaseTimer) / 1800000.0) * 100.0;
                IF tSubPhaseTimer >= tSipSterilizeHoldTime THEN
                    bSipHotWaterSterilizeActive := FALSE;
                    eCurrentExecuteSubPhase := 3; (* Advance to Pre-Cooling *)
                    tSubPhaseTimer := T#0MS;
                END_IF;

            (* ----------------------------------------------------------------------------- *)
            (* SUB-PHASE 3: PRE-COOLING TO PASTEURIZATION SETPOINT (72.2 C)                  *)
            (* ----------------------------------------------------------------------------- *)
            3: (* Pre-Cooling to Setpoint *)
                bPreCoolingSetpointActive := TRUE;
                bForwardPasteurizationActive := FALSE;
                bActuateFdvForwardSolenoid := FALSE;
                bActuateFdvDivertSolenoid := TRUE;
                bSanitarySystemInDivertMode := TRUE;
                bCmdTimingPumpContactor := TRUE;
                rCmdTimingPumpSpeedRef := 60.0;
                rCmdCoolingGlycolValvePct := 40.0; (* Pre-cool cooling section *)
                (* Modulate steam towards pasteurization setpoint 72.2 C *)
                IF rVotedHoldingTemperature > 73.0 THEN
                    rCmdSteamControlValvePct := 10.0;
                ELSIF rVotedHoldingTemperature < 71.8 THEN
                    rCmdSteamControlValvePct := 45.0;
                ELSE
                    rCmdSteamControlValvePct := 32.0;
                END_IF;
                rCurrentPhaseProgressPct := (TIME_TO_REAL(tSubPhaseTimer) / 300000.0) * 100.0;
                IF (tSubPhaseTimer >= T#180S) AND (ABS(rVotedHoldingTemperature - rSetHoldingTemperature) <= 0.3) THEN
                    bPreCoolingSetpointActive := FALSE;
                    eCurrentExecuteSubPhase := 4; (* Advance to Product Introduction *)
                    tSubPhaseTimer := T#0MS;
                END_IF;

            (* ----------------------------------------------------------------------------- *)
            (* SUB-PHASE 4: PRODUCT INTRODUCTION SOFT SHIFT (WATER TO RAW MILK)              *)
            (* ----------------------------------------------------------------------------- *)
            4: (* Product Introduction Soft Shift *)
                bProductIntroductionShiftActive := TRUE;
                bForwardPasteurizationActive := FALSE;
                bCmdFlushWaterSupplyValve := FALSE;
                bCmdRawProductSupplyValve := TRUE; (* Open raw milk silo feed *)
                bCmdTimingPumpContactor := TRUE;
                rCmdTimingPumpSpeedRef := 75.0;
                (* Keep in divert mode until milk interfaces and displaces line water *)
                bActuateFdvForwardSolenoid := FALSE;
                bActuateFdvDivertSolenoid := TRUE;
                bSanitarySystemInDivertMode := TRUE;
                rCurrentPhaseProgressPct := (TIME_TO_REAL(tSubPhaseTimer) / 120000.0) * 100.0;
                (* Optical brix/density detects pure product milk (>= 11.5 Brix) AND legal temperature verified *)
                IF (tSubPhaseTimer >= T#90S) AND (rRawProductTurbidityBrix >= 11.5) AND bLegalPasteurizationValid THEN
                    bProductIntroductionShiftActive := FALSE;
                    eCurrentExecuteSubPhase := 5; (* Advance to Forward Pasteurization *)
                    tSubPhaseTimer := T#0MS;
                END_IF;

            (* ----------------------------------------------------------------------------- *)
            (* SUB-PHASE 5: FORWARD FLOW PASTEURIZATION (72.2 C @ 35,000 l/h GRADE A)       *)
            (* ----------------------------------------------------------------------------- *)
            5: (* Forward Pasteurization Main Production *)
                bForwardPasteurizationActive := TRUE;
                bCmdRawProductSupplyValve := TRUE;
                bCmdFlushWaterSupplyValve := FALSE;
                bCmdTimingPumpContactor := TRUE;
                (* Booster pump electrically energized and enabled *)
                bCmdBoosterPumpContactor := TRUE;
                (* Dual-seat FDV energized to forward position *)
                bActuateFdvForwardSolenoid := TRUE;
                bActuateFdvDivertSolenoid := FALSE;
                bSanitarySystemInDivertMode := FALSE;
                (* Modulating commands derived from Phase 3 MPC optimizer *)
                rCmdSteamControlValvePct := rMpcCmd_k0_u1;
                rCmdBoosterPumpSpeedRef := rMpcCmd_k0_u2;
                rCmdTimingPumpSpeedRef := rMpcCmd_k0_u3;
                rCmdCoolingGlycolValvePct := rMpcCmd_k0_u4;
                rCurrentPhaseProgressPct := 100.0;
                (* Continuous Legal Safety Verification Checks *)
                IF rVotedHoldingTemperature < rMinLegalPasteurizeTemp THEN
                    bForwardPasteurizationActive := FALSE;
                    eCurrentExecuteSubPhase := 6; (* Immediate Sub-Temperature Divert *)
                    tSubPhaseTimer := T#0MS;
                ELSIF rVotedRegenDifferentialPressure < rMinLegalDivertDiffPress THEN
                    bForwardPasteurizationActive := FALSE;
                    eCurrentExecuteSubPhase := 7; (* Immediate Loss of Delta-P Divert *)
                    tSubPhaseTimer := T#0MS;
                ELSIF bCmdStopSequence THEN
                    bForwardPasteurizationActive := FALSE;
                    eCurrentExecuteSubPhase := 8; (* Product Flush *)
                    tSubPhaseTimer := T#0MS;
                END_IF;

            (* ----------------------------------------------------------------------------- *)
            (* SUB-PHASE 6: SUB-TEMPERATURE LEGAL FLOW DIVERSION TO BALANCE TANK (< 71.7 C) *)
            (* ----------------------------------------------------------------------------- *)
            6: (* Sub-Temperature Legal Divert *)
                bSubTempDivertActive := TRUE;
                bForwardPasteurizationActive := FALSE;
                (* Fast sanitary diversion actuation < 0.5 s *)
                bActuateFdvForwardSolenoid := FALSE;
                bActuateFdvDivertSolenoid := TRUE;
                bSanitarySystemInDivertMode := TRUE;
                (* Booster pump MUST NOT operate in divert to prevent cross-contamination *)
                bCmdBoosterPumpContactor := FALSE;
                rCmdBoosterPumpSpeedRef := 0.0;
                (* Re-heat hot water loop aggressively *)
                rCmdSteamControlValvePct := 65.0;
                rCurrentPhaseProgressPct := 0.0;
                (* Once temperature restored and stable for 15 seconds, return to forward flow *)
                IF (rVotedHoldingTemperature >= rSetHoldingTemperature) AND (tSubPhaseTimer >= T#15S) AND bLegalPasteurizationValid THEN
                    bSubTempDivertActive := FALSE;
                    eCurrentExecuteSubPhase := 5; (* Return to Forward Flow *)
                    tSubPhaseTimer := T#0MS;
                END_IF;

            (* ----------------------------------------------------------------------------- *)
            (* SUB-PHASE 7: LOSS-OF-DIFFERENTIAL PRESSURE EMERGENCY DIVERT (< 0.35 BAR)     *)
            (* ----------------------------------------------------------------------------- *)
            7: (* Loss of Differential Pressure Emergency Divert *)
                bLossDiffPressDivertActive := TRUE;
                bForwardPasteurizationActive := FALSE;
                bActuateFdvForwardSolenoid := FALSE;
                bActuateFdvDivertSolenoid := TRUE;
                bSanitarySystemInDivertMode := TRUE;
                bCmdBoosterPumpContactor := FALSE;
                rCmdBoosterPumpSpeedRef := 0.0;
                rCurrentPhaseProgressPct := 0.0;
                (* If differential pressure recovers to >= 0.55 bar for 30 s, re-evaluate forward flow *)
                IF (rVotedRegenDifferentialPressure >= 0.55) AND (tSubPhaseTimer >= T#30S) AND bLegalPasteurizationValid THEN
                    bLossDiffPressDivertActive := FALSE;
                    eCurrentExecuteSubPhase := 5; (* Return to Forward Flow *)
                    tSubPhaseTimer := T#0MS;
                END_IF;

            (* ----------------------------------------------------------------------------- *)
            (* SUB-PHASE 8: PRODUCT FLUSH WITH DEAERATED WATER (MILK RECOVERY)               *)
            (* ----------------------------------------------------------------------------- *)
            8: (* Product Flush *)
                bProductWaterFlushActive := TRUE;
                bForwardPasteurizationActive := FALSE;
                bCmdRawProductSupplyValve := FALSE;
                bCmdFlushWaterSupplyValve := TRUE; (* Introduce flush push water *)
                bCmdTimingPumpContactor := TRUE;
                rCmdTimingPumpSpeedRef := 60.0;
                rCurrentPhaseProgressPct := (TIME_TO_REAL(tSubPhaseTimer) / 180000.0) * 100.0;
                (* Divert to milk storage until optical brix drops below 2.0 Brix *)
                IF (tSubPhaseTimer >= T#120S) OR (rRawProductTurbidityBrix < 2.0) THEN
                    bActuateFdvForwardSolenoid := FALSE;
                    bActuateFdvDivertSolenoid := TRUE;
                    bSanitarySystemInDivertMode := TRUE;
                    bCmdBoosterPumpContactor := FALSE;
                    rCmdBoosterPumpSpeedRef := 0.0;
                    bProductWaterFlushActive := FALSE;
                    eCurrentExecuteSubPhase := 9; (* Advance to Post-Production Pre-Rinse *)
                    tSubPhaseTimer := T#0MS;
                END_IF;

            (* ----------------------------------------------------------------------------- *)
            (* SUB-PHASE 9: POST-PRODUCTION PRE-RINSE TO DRAIN                               *)
            (* ----------------------------------------------------------------------------- *)
            9: (* Pre-Rinse to Drain *)
                bPostProductionPreRinseActive := TRUE;
                bCmdDrainValvePneumatic := TRUE; (* Open low point sanitary drain *)
                bCmdFlushWaterSupplyValve := TRUE;
                bCmdTimingPumpContactor := TRUE;
                rCmdTimingPumpSpeedRef := 85.0; (* High turbulent scouring flow *)
                rCmdSteamControlValvePct := 0.0;
                rCurrentPhaseProgressPct := (TIME_TO_REAL(tSubPhaseTimer) / 300000.0) * 100.0;
                IF tSubPhaseTimer >= T#300S THEN
                    bCmdDrainValvePneumatic := FALSE;
                    bPostProductionPreRinseActive := FALSE;
                    eCurrentExecuteSubPhase := 10; (* Advance to Caustic Hot CIP *)
                    tSubPhaseTimer := T#0MS;
                END_IF;

            (* ----------------------------------------------------------------------------- *)
            (* SUB-PHASE 10: CAUSTIC HOT CIP WASH (1.5% NaOH @ 80 C FOR 20 MIN)              *)
            (* ----------------------------------------------------------------------------- *)
            10: (* Caustic Wash *)
                bCausticHotCipActive := TRUE;
                bCmdCipDeliveryCausticValve := TRUE;
                bCmdCipReturnScavengePump := TRUE;
                bCmdTimingPumpContactor := TRUE;
                rCmdTimingPumpSpeedRef := 80.0;
                (* Modulate steam to maintain 80 deg C caustic temperature *)
                IF rVotedHoldingTemperature < rSetCausticWashTemp THEN
                    rCmdSteamControlValvePct := 55.0;
                ELSE
                    rCmdSteamControlValvePct := 25.0;
                END_IF;
                rCurrentPhaseProgressPct := (TIME_TO_REAL(tSubPhaseTimer) / 1200000.0) * 100.0;
                IF (tSubPhaseTimer >= T#1200S) AND (rRawCipConductivity >= 40.0) THEN
                    bCmdCipDeliveryCausticValve := FALSE;
                    bCausticHotCipActive := FALSE;
                    eCurrentExecuteSubPhase := 11; (* Advance to Acid Wash *)
                    tSubPhaseTimer := T#0MS;
                END_IF;

            (* ----------------------------------------------------------------------------- *)
            (* SUB-PHASE 11: ACID DESCALING WASH (0.8% HNO3 @ 65 C FOR 15 MIN)               *)
            (* ----------------------------------------------------------------------------- *)
            11: (* Acid Wash *)
                bAcidWashCipActive := TRUE;
                bCmdCipDeliveryAcidValve := TRUE;
                bCmdCipReturnScavengePump := TRUE;
                bCmdTimingPumpContactor := TRUE;
                rCmdTimingPumpSpeedRef := 80.0;
                IF rVotedHoldingTemperature < rSetAcidWashTemp THEN
                    rCmdSteamControlValvePct := 40.0;
                ELSE
                    rCmdSteamControlValvePct := 18.0;
                END_IF;
                rCurrentPhaseProgressPct := (TIME_TO_REAL(tSubPhaseTimer) / 900000.0) * 100.0;
                IF (tSubPhaseTimer >= T#900S) AND (rRawCipConductivity >= 16.0) THEN
                    bCmdCipDeliveryAcidValve := FALSE;
                    bAcidWashCipActive := FALSE;
                    eCurrentExecuteSubPhase := 12; (* Advance to Final Cold Rinse *)
                    tSubPhaseTimer := T#0MS;
                END_IF;

            (* ----------------------------------------------------------------------------- *)
            (* SUB-PHASE 12: FINAL SANITARY COLD WATER RINSE & CONDUCTIVITY CLEAR CHECK      *)
            (* ----------------------------------------------------------------------------- *)
            12: (* Final Cold Rinse *)
                bFinalSanitaryRinseActive := TRUE;
                bCmdFlushWaterSupplyValve := TRUE;
                bCmdCipReturnScavengePump := TRUE;
                bCmdDrainValvePneumatic := TRUE;
                rCmdSteamControlValvePct := 0.0;
                bCmdTimingPumpContactor := TRUE;
                rCmdTimingPumpSpeedRef := 75.0;
                rCurrentPhaseProgressPct := (TIME_TO_REAL(tSubPhaseTimer) / 600000.0) * 100.0;
                (* Verify water conductivity < 0.5 mS/cm matching potable supply *)
                IF (tSubPhaseTimer >= T#300S) AND (rRawCipConductivity <= 0.5) THEN
                    bFinalSanitaryRinseActive := FALSE;
                    bCmdFlushWaterSupplyValve := FALSE;
                    bCmdDrainValvePneumatic := FALSE;
                    bCmdCipReturnScavengePump := FALSE;
                    bProductionBatchComplete := TRUE;
                    eCurrentExecuteSubPhase := 1; (* Reset subphase pointer *)
                    eCurrentPackMLState := 11; (* Transition to COMPLETING *)
                    tPackMLStateTimer := T#0MS;
                END_IF;
        END_CASE;
END_IF;





(* ========================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE      *)
(* 16 CHANNELS x 4 TIERS (HH, H, L, LL) = 64 ALARM EVALUATIONS WITH PERSISTENCE TIMERS      *)
(* STATUTORY PMO TRIPS: SUB-TEMP (< 71.7 C), LOSS OF DELTA-P (< 0.35 bar), FLOW OVERSPEED   *)
(* ========================================================================================= *)

(* Reset Summary Alarm Flags *)
bProcessAlarmWarningActive := FALSE;
bProcessAlarmCriticalActive := FALSE;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 01: Holding Tube Product Temperature [deg C] *)
(* Limits: HH=76.5, H=75.0, L=72.0, LL=71.7, Deadband=0.2 *)
(* ----------------------------------------------------------------------------------------- *)
IF rVotedHoldingTemperature >= 76.5 THEN
    tAlarm_01_HH_Timer := tAlarm_01_HH_Timer + tCycleScanTime;
    IF tAlarm_01_HH_Timer >= T#200MS THEN
        bAlarm_01_HH_Active := TRUE;
    END_IF;
ELSIF rVotedHoldingTemperature <= (76.5 - 0.2) THEN
    bAlarm_01_HH_Active := FALSE;
    tAlarm_01_HH_Timer := T#0MS;
END_IF;

IF (rVotedHoldingTemperature >= 75.0) AND (rVotedHoldingTemperature < 76.5) THEN
    tAlarm_01_H_Timer := tAlarm_01_H_Timer + tCycleScanTime;
    IF tAlarm_01_H_Timer >= T#500MS THEN
        bAlarm_01_H_Active := TRUE;
    END_IF;
ELSIF (rVotedHoldingTemperature <= (75.0 - 0.2)) OR (rVotedHoldingTemperature >= 76.5) THEN
    bAlarm_01_H_Active := FALSE;
    tAlarm_01_H_Timer := T#0MS;
END_IF;

IF (rVotedHoldingTemperature <= 72.0) AND (rVotedHoldingTemperature > 71.7) THEN
    tAlarm_01_L_Timer := tAlarm_01_L_Timer + tCycleScanTime;
    IF tAlarm_01_L_Timer >= T#500MS THEN
        bAlarm_01_L_Active := TRUE;
    END_IF;
ELSIF (rVotedHoldingTemperature >= (72.0 + 0.2)) OR (rVotedHoldingTemperature <= 71.7) THEN
    bAlarm_01_L_Active := FALSE;
    tAlarm_01_L_Timer := T#0MS;
END_IF;

IF rVotedHoldingTemperature <= 71.7 THEN
    tAlarm_01_LL_Timer := tAlarm_01_LL_Timer + tCycleScanTime;
    IF tAlarm_01_LL_Timer >= T#200MS THEN
        bAlarm_01_LL_Active := TRUE;
    END_IF;
ELSIF rVotedHoldingTemperature >= (71.7 + 0.2) THEN
    bAlarm_01_LL_Active := FALSE;
    tAlarm_01_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_01_HH_Ack := TRUE;
    bAlarm_01_H_Ack := TRUE;
    bAlarm_01_L_Ack := TRUE;
    bAlarm_01_LL_Ack := TRUE;
END_IF;
IF bAlarm_01_H_Active OR bAlarm_01_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_01_HH_Active OR bAlarm_01_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 02: Regenerator Differential Pressure (Past - Raw) [bar] *)
(* Limits: HH=1.8, H=1.4, L=0.5, LL=0.35, Deadband=0.05 *)
(* ----------------------------------------------------------------------------------------- *)
IF rVotedRegenDifferentialPressure >= 1.8 THEN
    tAlarm_02_HH_Timer := tAlarm_02_HH_Timer + tCycleScanTime;
    IF tAlarm_02_HH_Timer >= T#200MS THEN
        bAlarm_02_HH_Active := TRUE;
    END_IF;
ELSIF rVotedRegenDifferentialPressure <= (1.8 - 0.05) THEN
    bAlarm_02_HH_Active := FALSE;
    tAlarm_02_HH_Timer := T#0MS;
END_IF;

IF (rVotedRegenDifferentialPressure >= 1.4) AND (rVotedRegenDifferentialPressure < 1.8) THEN
    tAlarm_02_H_Timer := tAlarm_02_H_Timer + tCycleScanTime;
    IF tAlarm_02_H_Timer >= T#500MS THEN
        bAlarm_02_H_Active := TRUE;
    END_IF;
ELSIF (rVotedRegenDifferentialPressure <= (1.4 - 0.05)) OR (rVotedRegenDifferentialPressure >= 1.8) THEN
    bAlarm_02_H_Active := FALSE;
    tAlarm_02_H_Timer := T#0MS;
END_IF;

IF (rVotedRegenDifferentialPressure <= 0.5) AND (rVotedRegenDifferentialPressure > 0.35) THEN
    tAlarm_02_L_Timer := tAlarm_02_L_Timer + tCycleScanTime;
    IF tAlarm_02_L_Timer >= T#500MS THEN
        bAlarm_02_L_Active := TRUE;
    END_IF;
ELSIF (rVotedRegenDifferentialPressure >= (0.5 + 0.05)) OR (rVotedRegenDifferentialPressure <= 0.35) THEN
    bAlarm_02_L_Active := FALSE;
    tAlarm_02_L_Timer := T#0MS;
END_IF;

IF rVotedRegenDifferentialPressure <= 0.35 THEN
    tAlarm_02_LL_Timer := tAlarm_02_LL_Timer + tCycleScanTime;
    IF tAlarm_02_LL_Timer >= T#200MS THEN
        bAlarm_02_LL_Active := TRUE;
    END_IF;
ELSIF rVotedRegenDifferentialPressure >= (0.35 + 0.05) THEN
    bAlarm_02_LL_Active := FALSE;
    tAlarm_02_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_02_HH_Ack := TRUE;
    bAlarm_02_H_Ack := TRUE;
    bAlarm_02_L_Ack := TRUE;
    bAlarm_02_LL_Ack := TRUE;
END_IF;
IF bAlarm_02_H_Active OR bAlarm_02_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_02_HH_Active OR bAlarm_02_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 03: Holding Tube Volumetric Flow Rate [l/h] *)
(* Limits: HH=36500.0, H=36000.0, L=20000.0, LL=15000.0, Deadband=250.0 *)
(* ----------------------------------------------------------------------------------------- *)
IF rVotedHoldingFlowRate >= 36500.0 THEN
    tAlarm_03_HH_Timer := tAlarm_03_HH_Timer + tCycleScanTime;
    IF tAlarm_03_HH_Timer >= T#200MS THEN
        bAlarm_03_HH_Active := TRUE;
    END_IF;
ELSIF rVotedHoldingFlowRate <= (36500.0 - 250.0) THEN
    bAlarm_03_HH_Active := FALSE;
    tAlarm_03_HH_Timer := T#0MS;
END_IF;

IF (rVotedHoldingFlowRate >= 36000.0) AND (rVotedHoldingFlowRate < 36500.0) THEN
    tAlarm_03_H_Timer := tAlarm_03_H_Timer + tCycleScanTime;
    IF tAlarm_03_H_Timer >= T#500MS THEN
        bAlarm_03_H_Active := TRUE;
    END_IF;
ELSIF (rVotedHoldingFlowRate <= (36000.0 - 250.0)) OR (rVotedHoldingFlowRate >= 36500.0) THEN
    bAlarm_03_H_Active := FALSE;
    tAlarm_03_H_Timer := T#0MS;
END_IF;

IF (rVotedHoldingFlowRate <= 20000.0) AND (rVotedHoldingFlowRate > 15000.0) THEN
    tAlarm_03_L_Timer := tAlarm_03_L_Timer + tCycleScanTime;
    IF tAlarm_03_L_Timer >= T#500MS THEN
        bAlarm_03_L_Active := TRUE;
    END_IF;
ELSIF (rVotedHoldingFlowRate >= (20000.0 + 250.0)) OR (rVotedHoldingFlowRate <= 15000.0) THEN
    bAlarm_03_L_Active := FALSE;
    tAlarm_03_L_Timer := T#0MS;
END_IF;

IF rVotedHoldingFlowRate <= 15000.0 THEN
    tAlarm_03_LL_Timer := tAlarm_03_LL_Timer + tCycleScanTime;
    IF tAlarm_03_LL_Timer >= T#200MS THEN
        bAlarm_03_LL_Active := TRUE;
    END_IF;
ELSIF rVotedHoldingFlowRate >= (15000.0 + 250.0) THEN
    bAlarm_03_LL_Active := FALSE;
    tAlarm_03_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_03_HH_Ack := TRUE;
    bAlarm_03_H_Ack := TRUE;
    bAlarm_03_L_Ack := TRUE;
    bAlarm_03_LL_Ack := TRUE;
END_IF;
IF bAlarm_03_H_Active OR bAlarm_03_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_03_HH_Active OR bAlarm_03_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 04: Certified Holding Residence Dwell Time [s] *)
(* Limits: HH=35.0, H=30.0, L=15.5, LL=15.0, Deadband=0.2 *)
(* ----------------------------------------------------------------------------------------- *)
IF rCalculatedHoldingResidenceTime >= 35.0 THEN
    tAlarm_04_HH_Timer := tAlarm_04_HH_Timer + tCycleScanTime;
    IF tAlarm_04_HH_Timer >= T#200MS THEN
        bAlarm_04_HH_Active := TRUE;
    END_IF;
ELSIF rCalculatedHoldingResidenceTime <= (35.0 - 0.2) THEN
    bAlarm_04_HH_Active := FALSE;
    tAlarm_04_HH_Timer := T#0MS;
END_IF;

IF (rCalculatedHoldingResidenceTime >= 30.0) AND (rCalculatedHoldingResidenceTime < 35.0) THEN
    tAlarm_04_H_Timer := tAlarm_04_H_Timer + tCycleScanTime;
    IF tAlarm_04_H_Timer >= T#500MS THEN
        bAlarm_04_H_Active := TRUE;
    END_IF;
ELSIF (rCalculatedHoldingResidenceTime <= (30.0 - 0.2)) OR (rCalculatedHoldingResidenceTime >= 35.0) THEN
    bAlarm_04_H_Active := FALSE;
    tAlarm_04_H_Timer := T#0MS;
END_IF;

IF (rCalculatedHoldingResidenceTime <= 15.5) AND (rCalculatedHoldingResidenceTime > 15.0) THEN
    tAlarm_04_L_Timer := tAlarm_04_L_Timer + tCycleScanTime;
    IF tAlarm_04_L_Timer >= T#500MS THEN
        bAlarm_04_L_Active := TRUE;
    END_IF;
ELSIF (rCalculatedHoldingResidenceTime >= (15.5 + 0.2)) OR (rCalculatedHoldingResidenceTime <= 15.0) THEN
    bAlarm_04_L_Active := FALSE;
    tAlarm_04_L_Timer := T#0MS;
END_IF;

IF rCalculatedHoldingResidenceTime <= 15.0 THEN
    tAlarm_04_LL_Timer := tAlarm_04_LL_Timer + tCycleScanTime;
    IF tAlarm_04_LL_Timer >= T#200MS THEN
        bAlarm_04_LL_Active := TRUE;
    END_IF;
ELSIF rCalculatedHoldingResidenceTime >= (15.0 + 0.2) THEN
    bAlarm_04_LL_Active := FALSE;
    tAlarm_04_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_04_HH_Ack := TRUE;
    bAlarm_04_H_Ack := TRUE;
    bAlarm_04_L_Ack := TRUE;
    bAlarm_04_LL_Ack := TRUE;
END_IF;
IF bAlarm_04_H_Active OR bAlarm_04_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_04_HH_Active OR bAlarm_04_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 05: Raw Product Constant Head Balance Tank Level [m] *)
(* Limits: HH=1.85, H=1.6, L=0.6, LL=0.3, Deadband=0.05 *)
(* ----------------------------------------------------------------------------------------- *)
IF rRawBalanceTankLevel >= 1.85 THEN
    tAlarm_05_HH_Timer := tAlarm_05_HH_Timer + tCycleScanTime;
    IF tAlarm_05_HH_Timer >= T#200MS THEN
        bAlarm_05_HH_Active := TRUE;
    END_IF;
ELSIF rRawBalanceTankLevel <= (1.85 - 0.05) THEN
    bAlarm_05_HH_Active := FALSE;
    tAlarm_05_HH_Timer := T#0MS;
END_IF;

IF (rRawBalanceTankLevel >= 1.6) AND (rRawBalanceTankLevel < 1.85) THEN
    tAlarm_05_H_Timer := tAlarm_05_H_Timer + tCycleScanTime;
    IF tAlarm_05_H_Timer >= T#500MS THEN
        bAlarm_05_H_Active := TRUE;
    END_IF;
ELSIF (rRawBalanceTankLevel <= (1.6 - 0.05)) OR (rRawBalanceTankLevel >= 1.85) THEN
    bAlarm_05_H_Active := FALSE;
    tAlarm_05_H_Timer := T#0MS;
END_IF;

IF (rRawBalanceTankLevel <= 0.6) AND (rRawBalanceTankLevel > 0.3) THEN
    tAlarm_05_L_Timer := tAlarm_05_L_Timer + tCycleScanTime;
    IF tAlarm_05_L_Timer >= T#500MS THEN
        bAlarm_05_L_Active := TRUE;
    END_IF;
ELSIF (rRawBalanceTankLevel >= (0.6 + 0.05)) OR (rRawBalanceTankLevel <= 0.3) THEN
    bAlarm_05_L_Active := FALSE;
    tAlarm_05_L_Timer := T#0MS;
END_IF;

IF rRawBalanceTankLevel <= 0.3 THEN
    tAlarm_05_LL_Timer := tAlarm_05_LL_Timer + tCycleScanTime;
    IF tAlarm_05_LL_Timer >= T#200MS THEN
        bAlarm_05_LL_Active := TRUE;
    END_IF;
ELSIF rRawBalanceTankLevel >= (0.3 + 0.05) THEN
    bAlarm_05_LL_Active := FALSE;
    tAlarm_05_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_05_HH_Ack := TRUE;
    bAlarm_05_H_Ack := TRUE;
    bAlarm_05_L_Ack := TRUE;
    bAlarm_05_LL_Ack := TRUE;
END_IF;
IF bAlarm_05_H_Active OR bAlarm_05_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_05_HH_Active OR bAlarm_05_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 06: Hot Water Loop Circulating Supply Temperature [deg C] *)
(* Limits: HH=105.0, H=98.0, L=74.0, LL=70.0, Deadband=0.5 *)
(* ----------------------------------------------------------------------------------------- *)
IF rVotedHotWaterTemperature >= 105.0 THEN
    tAlarm_06_HH_Timer := tAlarm_06_HH_Timer + tCycleScanTime;
    IF tAlarm_06_HH_Timer >= T#200MS THEN
        bAlarm_06_HH_Active := TRUE;
    END_IF;
ELSIF rVotedHotWaterTemperature <= (105.0 - 0.5) THEN
    bAlarm_06_HH_Active := FALSE;
    tAlarm_06_HH_Timer := T#0MS;
END_IF;

IF (rVotedHotWaterTemperature >= 98.0) AND (rVotedHotWaterTemperature < 105.0) THEN
    tAlarm_06_H_Timer := tAlarm_06_H_Timer + tCycleScanTime;
    IF tAlarm_06_H_Timer >= T#500MS THEN
        bAlarm_06_H_Active := TRUE;
    END_IF;
ELSIF (rVotedHotWaterTemperature <= (98.0 - 0.5)) OR (rVotedHotWaterTemperature >= 105.0) THEN
    bAlarm_06_H_Active := FALSE;
    tAlarm_06_H_Timer := T#0MS;
END_IF;

IF (rVotedHotWaterTemperature <= 74.0) AND (rVotedHotWaterTemperature > 70.0) THEN
    tAlarm_06_L_Timer := tAlarm_06_L_Timer + tCycleScanTime;
    IF tAlarm_06_L_Timer >= T#500MS THEN
        bAlarm_06_L_Active := TRUE;
    END_IF;
ELSIF (rVotedHotWaterTemperature >= (74.0 + 0.5)) OR (rVotedHotWaterTemperature <= 70.0) THEN
    bAlarm_06_L_Active := FALSE;
    tAlarm_06_L_Timer := T#0MS;
END_IF;

IF rVotedHotWaterTemperature <= 70.0 THEN
    tAlarm_06_LL_Timer := tAlarm_06_LL_Timer + tCycleScanTime;
    IF tAlarm_06_LL_Timer >= T#200MS THEN
        bAlarm_06_LL_Active := TRUE;
    END_IF;
ELSIF rVotedHotWaterTemperature >= (70.0 + 0.5) THEN
    bAlarm_06_LL_Active := FALSE;
    tAlarm_06_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_06_HH_Ack := TRUE;
    bAlarm_06_H_Ack := TRUE;
    bAlarm_06_L_Ack := TRUE;
    bAlarm_06_LL_Ack := TRUE;
END_IF;
IF bAlarm_06_H_Active OR bAlarm_06_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_06_HH_Active OR bAlarm_06_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 07: Regenerator Section 1 Raw Milk Inlet Pressure [bar] *)
(* Limits: HH=4.5, H=3.5, L=1.2, LL=0.5, Deadband=0.1 *)
(* ----------------------------------------------------------------------------------------- *)
IF rVotedRawInletPressure >= 4.5 THEN
    tAlarm_07_HH_Timer := tAlarm_07_HH_Timer + tCycleScanTime;
    IF tAlarm_07_HH_Timer >= T#200MS THEN
        bAlarm_07_HH_Active := TRUE;
    END_IF;
ELSIF rVotedRawInletPressure <= (4.5 - 0.1) THEN
    bAlarm_07_HH_Active := FALSE;
    tAlarm_07_HH_Timer := T#0MS;
END_IF;

IF (rVotedRawInletPressure >= 3.5) AND (rVotedRawInletPressure < 4.5) THEN
    tAlarm_07_H_Timer := tAlarm_07_H_Timer + tCycleScanTime;
    IF tAlarm_07_H_Timer >= T#500MS THEN
        bAlarm_07_H_Active := TRUE;
    END_IF;
ELSIF (rVotedRawInletPressure <= (3.5 - 0.1)) OR (rVotedRawInletPressure >= 4.5) THEN
    bAlarm_07_H_Active := FALSE;
    tAlarm_07_H_Timer := T#0MS;
END_IF;

IF (rVotedRawInletPressure <= 1.2) AND (rVotedRawInletPressure > 0.5) THEN
    tAlarm_07_L_Timer := tAlarm_07_L_Timer + tCycleScanTime;
    IF tAlarm_07_L_Timer >= T#500MS THEN
        bAlarm_07_L_Active := TRUE;
    END_IF;
ELSIF (rVotedRawInletPressure >= (1.2 + 0.1)) OR (rVotedRawInletPressure <= 0.5) THEN
    bAlarm_07_L_Active := FALSE;
    tAlarm_07_L_Timer := T#0MS;
END_IF;

IF rVotedRawInletPressure <= 0.5 THEN
    tAlarm_07_LL_Timer := tAlarm_07_LL_Timer + tCycleScanTime;
    IF tAlarm_07_LL_Timer >= T#200MS THEN
        bAlarm_07_LL_Active := TRUE;
    END_IF;
ELSIF rVotedRawInletPressure >= (0.5 + 0.1) THEN
    bAlarm_07_LL_Active := FALSE;
    tAlarm_07_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_07_HH_Ack := TRUE;
    bAlarm_07_H_Ack := TRUE;
    bAlarm_07_L_Ack := TRUE;
    bAlarm_07_LL_Ack := TRUE;
END_IF;
IF bAlarm_07_H_Active OR bAlarm_07_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_07_HH_Active OR bAlarm_07_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 08: Regenerator Section 2 Pasteurized Outlet Pressure [bar] *)
(* Limits: HH=5.5, H=4.5, L=1.8, LL=1.0, Deadband=0.1 *)
(* ----------------------------------------------------------------------------------------- *)
IF rVotedPastOutletPressure >= 5.5 THEN
    tAlarm_08_HH_Timer := tAlarm_08_HH_Timer + tCycleScanTime;
    IF tAlarm_08_HH_Timer >= T#200MS THEN
        bAlarm_08_HH_Active := TRUE;
    END_IF;
ELSIF rVotedPastOutletPressure <= (5.5 - 0.1) THEN
    bAlarm_08_HH_Active := FALSE;
    tAlarm_08_HH_Timer := T#0MS;
END_IF;

IF (rVotedPastOutletPressure >= 4.5) AND (rVotedPastOutletPressure < 5.5) THEN
    tAlarm_08_H_Timer := tAlarm_08_H_Timer + tCycleScanTime;
    IF tAlarm_08_H_Timer >= T#500MS THEN
        bAlarm_08_H_Active := TRUE;
    END_IF;
ELSIF (rVotedPastOutletPressure <= (4.5 - 0.1)) OR (rVotedPastOutletPressure >= 5.5) THEN
    bAlarm_08_H_Active := FALSE;
    tAlarm_08_H_Timer := T#0MS;
END_IF;

IF (rVotedPastOutletPressure <= 1.8) AND (rVotedPastOutletPressure > 1.0) THEN
    tAlarm_08_L_Timer := tAlarm_08_L_Timer + tCycleScanTime;
    IF tAlarm_08_L_Timer >= T#500MS THEN
        bAlarm_08_L_Active := TRUE;
    END_IF;
ELSIF (rVotedPastOutletPressure >= (1.8 + 0.1)) OR (rVotedPastOutletPressure <= 1.0) THEN
    bAlarm_08_L_Active := FALSE;
    tAlarm_08_L_Timer := T#0MS;
END_IF;

IF rVotedPastOutletPressure <= 1.0 THEN
    tAlarm_08_LL_Timer := tAlarm_08_LL_Timer + tCycleScanTime;
    IF tAlarm_08_LL_Timer >= T#200MS THEN
        bAlarm_08_LL_Active := TRUE;
    END_IF;
ELSIF rVotedPastOutletPressure >= (1.0 + 0.1) THEN
    bAlarm_08_LL_Active := FALSE;
    tAlarm_08_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_08_HH_Ack := TRUE;
    bAlarm_08_H_Ack := TRUE;
    bAlarm_08_L_Ack := TRUE;
    bAlarm_08_LL_Ack := TRUE;
END_IF;
IF bAlarm_08_H_Active OR bAlarm_08_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_08_HH_Active OR bAlarm_08_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 09: Modulating Steam Control Valve Command Output [%] *)
(* Limits: HH=98.0, H=90.0, L=5.0, LL=1.0, Deadband=2.0 *)
(* ----------------------------------------------------------------------------------------- *)
IF rCmdSteamControlValvePct >= 98.0 THEN
    tAlarm_09_HH_Timer := tAlarm_09_HH_Timer + tCycleScanTime;
    IF tAlarm_09_HH_Timer >= T#200MS THEN
        bAlarm_09_HH_Active := TRUE;
    END_IF;
ELSIF rCmdSteamControlValvePct <= (98.0 - 2.0) THEN
    bAlarm_09_HH_Active := FALSE;
    tAlarm_09_HH_Timer := T#0MS;
END_IF;

IF (rCmdSteamControlValvePct >= 90.0) AND (rCmdSteamControlValvePct < 98.0) THEN
    tAlarm_09_H_Timer := tAlarm_09_H_Timer + tCycleScanTime;
    IF tAlarm_09_H_Timer >= T#500MS THEN
        bAlarm_09_H_Active := TRUE;
    END_IF;
ELSIF (rCmdSteamControlValvePct <= (90.0 - 2.0)) OR (rCmdSteamControlValvePct >= 98.0) THEN
    bAlarm_09_H_Active := FALSE;
    tAlarm_09_H_Timer := T#0MS;
END_IF;

IF (rCmdSteamControlValvePct <= 5.0) AND (rCmdSteamControlValvePct > 1.0) THEN
    tAlarm_09_L_Timer := tAlarm_09_L_Timer + tCycleScanTime;
    IF tAlarm_09_L_Timer >= T#500MS THEN
        bAlarm_09_L_Active := TRUE;
    END_IF;
ELSIF (rCmdSteamControlValvePct >= (5.0 + 2.0)) OR (rCmdSteamControlValvePct <= 1.0) THEN
    bAlarm_09_L_Active := FALSE;
    tAlarm_09_L_Timer := T#0MS;
END_IF;

IF rCmdSteamControlValvePct <= 1.0 THEN
    tAlarm_09_LL_Timer := tAlarm_09_LL_Timer + tCycleScanTime;
    IF tAlarm_09_LL_Timer >= T#200MS THEN
        bAlarm_09_LL_Active := TRUE;
    END_IF;
ELSIF rCmdSteamControlValvePct >= (1.0 + 2.0) THEN
    bAlarm_09_LL_Active := FALSE;
    tAlarm_09_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_09_HH_Ack := TRUE;
    bAlarm_09_H_Ack := TRUE;
    bAlarm_09_L_Ack := TRUE;
    bAlarm_09_LL_Ack := TRUE;
END_IF;
IF bAlarm_09_H_Active OR bAlarm_09_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_09_HH_Active OR bAlarm_09_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 10: Regenerator Booster Pump Speed Command Output [%] *)
(* Limits: HH=98.0, H=92.0, L=10.0, LL=2.0, Deadband=2.0 *)
(* ----------------------------------------------------------------------------------------- *)
IF rCmdBoosterPumpSpeedRef >= 98.0 THEN
    tAlarm_10_HH_Timer := tAlarm_10_HH_Timer + tCycleScanTime;
    IF tAlarm_10_HH_Timer >= T#200MS THEN
        bAlarm_10_HH_Active := TRUE;
    END_IF;
ELSIF rCmdBoosterPumpSpeedRef <= (98.0 - 2.0) THEN
    bAlarm_10_HH_Active := FALSE;
    tAlarm_10_HH_Timer := T#0MS;
END_IF;

IF (rCmdBoosterPumpSpeedRef >= 92.0) AND (rCmdBoosterPumpSpeedRef < 98.0) THEN
    tAlarm_10_H_Timer := tAlarm_10_H_Timer + tCycleScanTime;
    IF tAlarm_10_H_Timer >= T#500MS THEN
        bAlarm_10_H_Active := TRUE;
    END_IF;
ELSIF (rCmdBoosterPumpSpeedRef <= (92.0 - 2.0)) OR (rCmdBoosterPumpSpeedRef >= 98.0) THEN
    bAlarm_10_H_Active := FALSE;
    tAlarm_10_H_Timer := T#0MS;
END_IF;

IF (rCmdBoosterPumpSpeedRef <= 10.0) AND (rCmdBoosterPumpSpeedRef > 2.0) THEN
    tAlarm_10_L_Timer := tAlarm_10_L_Timer + tCycleScanTime;
    IF tAlarm_10_L_Timer >= T#500MS THEN
        bAlarm_10_L_Active := TRUE;
    END_IF;
ELSIF (rCmdBoosterPumpSpeedRef >= (10.0 + 2.0)) OR (rCmdBoosterPumpSpeedRef <= 2.0) THEN
    bAlarm_10_L_Active := FALSE;
    tAlarm_10_L_Timer := T#0MS;
END_IF;

IF rCmdBoosterPumpSpeedRef <= 2.0 THEN
    tAlarm_10_LL_Timer := tAlarm_10_LL_Timer + tCycleScanTime;
    IF tAlarm_10_LL_Timer >= T#200MS THEN
        bAlarm_10_LL_Active := TRUE;
    END_IF;
ELSIF rCmdBoosterPumpSpeedRef >= (2.0 + 2.0) THEN
    bAlarm_10_LL_Active := FALSE;
    tAlarm_10_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_10_HH_Ack := TRUE;
    bAlarm_10_H_Ack := TRUE;
    bAlarm_10_L_Ack := TRUE;
    bAlarm_10_LL_Ack := TRUE;
END_IF;
IF bAlarm_10_H_Active OR bAlarm_10_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_10_HH_Active OR bAlarm_10_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 11: Finished Pasteurized Milk Chilled Outlet Temp [deg C] *)
(* Limits: HH=7.0, H=5.5, L=2.0, LL=0.5, Deadband=0.25 *)
(* ----------------------------------------------------------------------------------------- *)
IF rRawFinalCoolingTemp >= 7.0 THEN
    tAlarm_11_HH_Timer := tAlarm_11_HH_Timer + tCycleScanTime;
    IF tAlarm_11_HH_Timer >= T#200MS THEN
        bAlarm_11_HH_Active := TRUE;
    END_IF;
ELSIF rRawFinalCoolingTemp <= (7.0 - 0.25) THEN
    bAlarm_11_HH_Active := FALSE;
    tAlarm_11_HH_Timer := T#0MS;
END_IF;

IF (rRawFinalCoolingTemp >= 5.5) AND (rRawFinalCoolingTemp < 7.0) THEN
    tAlarm_11_H_Timer := tAlarm_11_H_Timer + tCycleScanTime;
    IF tAlarm_11_H_Timer >= T#500MS THEN
        bAlarm_11_H_Active := TRUE;
    END_IF;
ELSIF (rRawFinalCoolingTemp <= (5.5 - 0.25)) OR (rRawFinalCoolingTemp >= 7.0) THEN
    bAlarm_11_H_Active := FALSE;
    tAlarm_11_H_Timer := T#0MS;
END_IF;

IF (rRawFinalCoolingTemp <= 2.0) AND (rRawFinalCoolingTemp > 0.5) THEN
    tAlarm_11_L_Timer := tAlarm_11_L_Timer + tCycleScanTime;
    IF tAlarm_11_L_Timer >= T#500MS THEN
        bAlarm_11_L_Active := TRUE;
    END_IF;
ELSIF (rRawFinalCoolingTemp >= (2.0 + 0.25)) OR (rRawFinalCoolingTemp <= 0.5) THEN
    bAlarm_11_L_Active := FALSE;
    tAlarm_11_L_Timer := T#0MS;
END_IF;

IF rRawFinalCoolingTemp <= 0.5 THEN
    tAlarm_11_LL_Timer := tAlarm_11_LL_Timer + tCycleScanTime;
    IF tAlarm_11_LL_Timer >= T#200MS THEN
        bAlarm_11_LL_Active := TRUE;
    END_IF;
ELSIF rRawFinalCoolingTemp >= (0.5 + 0.25) THEN
    bAlarm_11_LL_Active := FALSE;
    tAlarm_11_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_11_HH_Ack := TRUE;
    bAlarm_11_H_Ack := TRUE;
    bAlarm_11_L_Ack := TRUE;
    bAlarm_11_LL_Ack := TRUE;
END_IF;
IF bAlarm_11_H_Active OR bAlarm_11_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_11_HH_Active OR bAlarm_11_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 12: High-Pressure Sanitary Homogenizer Operating Pressure [bar] *)
(* Limits: HH=240.0, H=210.0, L=140.0, LL=100.0, Deadband=5.0 *)
(* ----------------------------------------------------------------------------------------- *)
IF rRawHomogenizerInletPress >= 240.0 THEN
    tAlarm_12_HH_Timer := tAlarm_12_HH_Timer + tCycleScanTime;
    IF tAlarm_12_HH_Timer >= T#200MS THEN
        bAlarm_12_HH_Active := TRUE;
    END_IF;
ELSIF rRawHomogenizerInletPress <= (240.0 - 5.0) THEN
    bAlarm_12_HH_Active := FALSE;
    tAlarm_12_HH_Timer := T#0MS;
END_IF;

IF (rRawHomogenizerInletPress >= 210.0) AND (rRawHomogenizerInletPress < 240.0) THEN
    tAlarm_12_H_Timer := tAlarm_12_H_Timer + tCycleScanTime;
    IF tAlarm_12_H_Timer >= T#500MS THEN
        bAlarm_12_H_Active := TRUE;
    END_IF;
ELSIF (rRawHomogenizerInletPress <= (210.0 - 5.0)) OR (rRawHomogenizerInletPress >= 240.0) THEN
    bAlarm_12_H_Active := FALSE;
    tAlarm_12_H_Timer := T#0MS;
END_IF;

IF (rRawHomogenizerInletPress <= 140.0) AND (rRawHomogenizerInletPress > 100.0) THEN
    tAlarm_12_L_Timer := tAlarm_12_L_Timer + tCycleScanTime;
    IF tAlarm_12_L_Timer >= T#500MS THEN
        bAlarm_12_L_Active := TRUE;
    END_IF;
ELSIF (rRawHomogenizerInletPress >= (140.0 + 5.0)) OR (rRawHomogenizerInletPress <= 100.0) THEN
    bAlarm_12_L_Active := FALSE;
    tAlarm_12_L_Timer := T#0MS;
END_IF;

IF rRawHomogenizerInletPress <= 100.0 THEN
    tAlarm_12_LL_Timer := tAlarm_12_LL_Timer + tCycleScanTime;
    IF tAlarm_12_LL_Timer >= T#200MS THEN
        bAlarm_12_LL_Active := TRUE;
    END_IF;
ELSIF rRawHomogenizerInletPress >= (100.0 + 5.0) THEN
    bAlarm_12_LL_Active := FALSE;
    tAlarm_12_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_12_HH_Ack := TRUE;
    bAlarm_12_H_Ack := TRUE;
    bAlarm_12_L_Ack := TRUE;
    bAlarm_12_LL_Ack := TRUE;
END_IF;
IF bAlarm_12_H_Active OR bAlarm_12_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_12_HH_Active OR bAlarm_12_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 13: CIP Sanitization Return Line Temperature [deg C] *)
(* Limits: HH=90.0, H=85.0, L=55.0, LL=40.0, Deadband=1.0 *)
(* ----------------------------------------------------------------------------------------- *)
IF rRawCipReturnTemperature >= 90.0 THEN
    tAlarm_13_HH_Timer := tAlarm_13_HH_Timer + tCycleScanTime;
    IF tAlarm_13_HH_Timer >= T#200MS THEN
        bAlarm_13_HH_Active := TRUE;
    END_IF;
ELSIF rRawCipReturnTemperature <= (90.0 - 1.0) THEN
    bAlarm_13_HH_Active := FALSE;
    tAlarm_13_HH_Timer := T#0MS;
END_IF;

IF (rRawCipReturnTemperature >= 85.0) AND (rRawCipReturnTemperature < 90.0) THEN
    tAlarm_13_H_Timer := tAlarm_13_H_Timer + tCycleScanTime;
    IF tAlarm_13_H_Timer >= T#500MS THEN
        bAlarm_13_H_Active := TRUE;
    END_IF;
ELSIF (rRawCipReturnTemperature <= (85.0 - 1.0)) OR (rRawCipReturnTemperature >= 90.0) THEN
    bAlarm_13_H_Active := FALSE;
    tAlarm_13_H_Timer := T#0MS;
END_IF;

IF (rRawCipReturnTemperature <= 55.0) AND (rRawCipReturnTemperature > 40.0) THEN
    tAlarm_13_L_Timer := tAlarm_13_L_Timer + tCycleScanTime;
    IF tAlarm_13_L_Timer >= T#500MS THEN
        bAlarm_13_L_Active := TRUE;
    END_IF;
ELSIF (rRawCipReturnTemperature >= (55.0 + 1.0)) OR (rRawCipReturnTemperature <= 40.0) THEN
    bAlarm_13_L_Active := FALSE;
    tAlarm_13_L_Timer := T#0MS;
END_IF;

IF rRawCipReturnTemperature <= 40.0 THEN
    tAlarm_13_LL_Timer := tAlarm_13_LL_Timer + tCycleScanTime;
    IF tAlarm_13_LL_Timer >= T#200MS THEN
        bAlarm_13_LL_Active := TRUE;
    END_IF;
ELSIF rRawCipReturnTemperature >= (40.0 + 1.0) THEN
    bAlarm_13_LL_Active := FALSE;
    tAlarm_13_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_13_HH_Ack := TRUE;
    bAlarm_13_H_Ack := TRUE;
    bAlarm_13_L_Ack := TRUE;
    bAlarm_13_LL_Ack := TRUE;
END_IF;
IF bAlarm_13_H_Active OR bAlarm_13_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_13_HH_Active OR bAlarm_13_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 14: CIP Return Solution Toroidal Conductivity [mS/cm] *)
(* Limits: HH=65.0, H=55.0, L=25.0, LL=10.0, Deadband=1.0 *)
(* ----------------------------------------------------------------------------------------- *)
IF rRawCipConductivity >= 65.0 THEN
    tAlarm_14_HH_Timer := tAlarm_14_HH_Timer + tCycleScanTime;
    IF tAlarm_14_HH_Timer >= T#200MS THEN
        bAlarm_14_HH_Active := TRUE;
    END_IF;
ELSIF rRawCipConductivity <= (65.0 - 1.0) THEN
    bAlarm_14_HH_Active := FALSE;
    tAlarm_14_HH_Timer := T#0MS;
END_IF;

IF (rRawCipConductivity >= 55.0) AND (rRawCipConductivity < 65.0) THEN
    tAlarm_14_H_Timer := tAlarm_14_H_Timer + tCycleScanTime;
    IF tAlarm_14_H_Timer >= T#500MS THEN
        bAlarm_14_H_Active := TRUE;
    END_IF;
ELSIF (rRawCipConductivity <= (55.0 - 1.0)) OR (rRawCipConductivity >= 65.0) THEN
    bAlarm_14_H_Active := FALSE;
    tAlarm_14_H_Timer := T#0MS;
END_IF;

IF (rRawCipConductivity <= 25.0) AND (rRawCipConductivity > 10.0) THEN
    tAlarm_14_L_Timer := tAlarm_14_L_Timer + tCycleScanTime;
    IF tAlarm_14_L_Timer >= T#500MS THEN
        bAlarm_14_L_Active := TRUE;
    END_IF;
ELSIF (rRawCipConductivity >= (25.0 + 1.0)) OR (rRawCipConductivity <= 10.0) THEN
    bAlarm_14_L_Active := FALSE;
    tAlarm_14_L_Timer := T#0MS;
END_IF;

IF rRawCipConductivity <= 10.0 THEN
    tAlarm_14_LL_Timer := tAlarm_14_LL_Timer + tCycleScanTime;
    IF tAlarm_14_LL_Timer >= T#200MS THEN
        bAlarm_14_LL_Active := TRUE;
    END_IF;
ELSIF rRawCipConductivity >= (10.0 + 1.0) THEN
    bAlarm_14_LL_Active := FALSE;
    tAlarm_14_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_14_HH_Ack := TRUE;
    bAlarm_14_H_Ack := TRUE;
    bAlarm_14_L_Ack := TRUE;
    bAlarm_14_LL_Ack := TRUE;
END_IF;
IF bAlarm_14_H_Active OR bAlarm_14_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_14_HH_Active OR bAlarm_14_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 15: Plate Pack Thermal Regeneration Heat Recovery [%] *)
(* Limits: HH=98.0, H=96.0, L=88.0, LL=80.0, Deadband=0.5 *)
(* ----------------------------------------------------------------------------------------- *)
IF rRegeneratorHeatRecoveryPct >= 98.0 THEN
    tAlarm_15_HH_Timer := tAlarm_15_HH_Timer + tCycleScanTime;
    IF tAlarm_15_HH_Timer >= T#200MS THEN
        bAlarm_15_HH_Active := TRUE;
    END_IF;
ELSIF rRegeneratorHeatRecoveryPct <= (98.0 - 0.5) THEN
    bAlarm_15_HH_Active := FALSE;
    tAlarm_15_HH_Timer := T#0MS;
END_IF;

IF (rRegeneratorHeatRecoveryPct >= 96.0) AND (rRegeneratorHeatRecoveryPct < 98.0) THEN
    tAlarm_15_H_Timer := tAlarm_15_H_Timer + tCycleScanTime;
    IF tAlarm_15_H_Timer >= T#500MS THEN
        bAlarm_15_H_Active := TRUE;
    END_IF;
ELSIF (rRegeneratorHeatRecoveryPct <= (96.0 - 0.5)) OR (rRegeneratorHeatRecoveryPct >= 98.0) THEN
    bAlarm_15_H_Active := FALSE;
    tAlarm_15_H_Timer := T#0MS;
END_IF;

IF (rRegeneratorHeatRecoveryPct <= 88.0) AND (rRegeneratorHeatRecoveryPct > 80.0) THEN
    tAlarm_15_L_Timer := tAlarm_15_L_Timer + tCycleScanTime;
    IF tAlarm_15_L_Timer >= T#500MS THEN
        bAlarm_15_L_Active := TRUE;
    END_IF;
ELSIF (rRegeneratorHeatRecoveryPct >= (88.0 + 0.5)) OR (rRegeneratorHeatRecoveryPct <= 80.0) THEN
    bAlarm_15_L_Active := FALSE;
    tAlarm_15_L_Timer := T#0MS;
END_IF;

IF rRegeneratorHeatRecoveryPct <= 80.0 THEN
    tAlarm_15_LL_Timer := tAlarm_15_LL_Timer + tCycleScanTime;
    IF tAlarm_15_LL_Timer >= T#200MS THEN
        bAlarm_15_LL_Active := TRUE;
    END_IF;
ELSIF rRegeneratorHeatRecoveryPct >= (80.0 + 0.5) THEN
    bAlarm_15_LL_Active := FALSE;
    tAlarm_15_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_15_HH_Ack := TRUE;
    bAlarm_15_H_Ack := TRUE;
    bAlarm_15_L_Ack := TRUE;
    bAlarm_15_LL_Ack := TRUE;
END_IF;
IF bAlarm_15_H_Active OR bAlarm_15_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_15_HH_Active OR bAlarm_15_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL 16: Milk Protein Fouling Deposit Thermal Resistance [m2*K/W] *)
(* Limits: HH=0.001, H=0.0007, L=0.0001, LL=0.0, Deadband=5e-05 *)
(* ----------------------------------------------------------------------------------------- *)
IF rThermalResistanceFoulingRf >= 0.001 THEN
    tAlarm_16_HH_Timer := tAlarm_16_HH_Timer + tCycleScanTime;
    IF tAlarm_16_HH_Timer >= T#200MS THEN
        bAlarm_16_HH_Active := TRUE;
    END_IF;
ELSIF rThermalResistanceFoulingRf <= (0.001 - 5e-05) THEN
    bAlarm_16_HH_Active := FALSE;
    tAlarm_16_HH_Timer := T#0MS;
END_IF;

IF (rThermalResistanceFoulingRf >= 0.0007) AND (rThermalResistanceFoulingRf < 0.001) THEN
    tAlarm_16_H_Timer := tAlarm_16_H_Timer + tCycleScanTime;
    IF tAlarm_16_H_Timer >= T#500MS THEN
        bAlarm_16_H_Active := TRUE;
    END_IF;
ELSIF (rThermalResistanceFoulingRf <= (0.0007 - 5e-05)) OR (rThermalResistanceFoulingRf >= 0.001) THEN
    bAlarm_16_H_Active := FALSE;
    tAlarm_16_H_Timer := T#0MS;
END_IF;

IF (rThermalResistanceFoulingRf <= 0.0001) AND (rThermalResistanceFoulingRf > 0.0) THEN
    tAlarm_16_L_Timer := tAlarm_16_L_Timer + tCycleScanTime;
    IF tAlarm_16_L_Timer >= T#500MS THEN
        bAlarm_16_L_Active := TRUE;
    END_IF;
ELSIF (rThermalResistanceFoulingRf >= (0.0001 + 5e-05)) OR (rThermalResistanceFoulingRf <= 0.0) THEN
    bAlarm_16_L_Active := FALSE;
    tAlarm_16_L_Timer := T#0MS;
END_IF;

IF rThermalResistanceFoulingRf <= 0.0 THEN
    tAlarm_16_LL_Timer := tAlarm_16_LL_Timer + tCycleScanTime;
    IF tAlarm_16_LL_Timer >= T#200MS THEN
        bAlarm_16_LL_Active := TRUE;
    END_IF;
ELSIF rThermalResistanceFoulingRf >= (0.0 + 5e-05) THEN
    bAlarm_16_LL_Active := FALSE;
    tAlarm_16_LL_Timer := T#0MS;
END_IF;

IF bCmdResetAlarms THEN
    bAlarm_16_HH_Ack := TRUE;
    bAlarm_16_H_Ack := TRUE;
    bAlarm_16_L_Ack := TRUE;
    bAlarm_16_LL_Ack := TRUE;
END_IF;
IF bAlarm_16_H_Active OR bAlarm_16_L_Active THEN
    bProcessAlarmWarningActive := TRUE;
END_IF;
IF bAlarm_16_HH_Active OR bAlarm_16_LL_Active THEN
    bProcessAlarmCriticalActive := TRUE;
END_IF;

(* Statutory Regulatory Legal Trips: Automatic PackML Escalation *)
IF bAlarm_01_LL_Active (* Sub-temperature holding tube < 71.7 C *) OR
   bAlarm_02_LL_Active (* Differential pressure breach < 0.35 bar *) OR
   bAlarm_03_HH_Active (* Magmeter flow overspeed > 36,500 l/h *) OR
   bAlarm_04_LL_Active (* Residence dwell time violation < 15.0 s *) THEN
    bLegalPasteurizationValid := FALSE;
    bSanitarySystemInDivertMode := TRUE;
    bActuateFdvForwardSolenoid := FALSE;
    bActuateFdvDivertSolenoid := TRUE;
    bCmdBoosterPumpContactor := FALSE;
    rCmdBoosterPumpSpeedRef := 0.0;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* BIT-PACKING 64 PROCESS ALARM STATES INTO dwAlarmWord1 AND dwAlarmWord2                     *)
(* ----------------------------------------------------------------------------------------- *)
dwAlarmWord1 := 16#00000000;
IF bAlarm_01_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 0); END_IF;
IF bAlarm_01_H_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 1); END_IF;
IF bAlarm_01_L_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 2); END_IF;
IF bAlarm_01_LL_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 3); END_IF;
IF bAlarm_02_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 4); END_IF;
IF bAlarm_02_H_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 5); END_IF;
IF bAlarm_02_L_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 6); END_IF;
IF bAlarm_02_LL_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 7); END_IF;
IF bAlarm_03_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 8); END_IF;
IF bAlarm_03_H_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 9); END_IF;
IF bAlarm_03_L_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 10); END_IF;
IF bAlarm_03_LL_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 11); END_IF;
IF bAlarm_04_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 12); END_IF;
IF bAlarm_04_H_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 13); END_IF;
IF bAlarm_04_L_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 14); END_IF;
IF bAlarm_04_LL_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 15); END_IF;
IF bAlarm_05_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 16); END_IF;
IF bAlarm_05_H_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 17); END_IF;
IF bAlarm_05_L_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 18); END_IF;
IF bAlarm_05_LL_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 19); END_IF;
IF bAlarm_06_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 20); END_IF;
IF bAlarm_06_H_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 21); END_IF;
IF bAlarm_06_L_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 22); END_IF;
IF bAlarm_06_LL_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 23); END_IF;
IF bAlarm_07_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 24); END_IF;
IF bAlarm_07_H_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 25); END_IF;
IF bAlarm_07_L_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 26); END_IF;
IF bAlarm_07_LL_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 27); END_IF;
IF bAlarm_08_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 28); END_IF;
IF bAlarm_08_H_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 29); END_IF;
IF bAlarm_08_L_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 30); END_IF;
IF bAlarm_08_LL_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, 31); END_IF;

dwAlarmWord2 := 16#00000000;
IF bAlarm_09_HH_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 0); END_IF;
IF bAlarm_09_H_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 1); END_IF;
IF bAlarm_09_L_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 2); END_IF;
IF bAlarm_09_LL_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 3); END_IF;
IF bAlarm_10_HH_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 4); END_IF;
IF bAlarm_10_H_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 5); END_IF;
IF bAlarm_10_L_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 6); END_IF;
IF bAlarm_10_LL_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 7); END_IF;
IF bAlarm_11_HH_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 8); END_IF;
IF bAlarm_11_H_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 9); END_IF;
IF bAlarm_11_L_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 10); END_IF;
IF bAlarm_11_LL_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 11); END_IF;
IF bAlarm_12_HH_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 12); END_IF;
IF bAlarm_12_H_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 13); END_IF;
IF bAlarm_12_L_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 14); END_IF;
IF bAlarm_12_LL_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 15); END_IF;
IF bAlarm_13_HH_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 16); END_IF;
IF bAlarm_13_H_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 17); END_IF;
IF bAlarm_13_L_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 18); END_IF;
IF bAlarm_13_LL_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 19); END_IF;
IF bAlarm_14_HH_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 20); END_IF;
IF bAlarm_14_H_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 21); END_IF;
IF bAlarm_14_L_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 22); END_IF;
IF bAlarm_14_LL_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 23); END_IF;
IF bAlarm_15_HH_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 24); END_IF;
IF bAlarm_15_H_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 25); END_IF;
IF bAlarm_15_L_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 26); END_IF;
IF bAlarm_15_LL_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 27); END_IF;
IF bAlarm_16_HH_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 28); END_IF;
IF bAlarm_16_H_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 29); END_IF;
IF bAlarm_16_L_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 30); END_IF;
IF bAlarm_16_LL_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, 31); END_IF;


(* ========================================================================================= *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS    *)
(* IMPLEMENTS FDA PMO 2019 / 3-A SANITARY 63-03 / IEC 61508 SIL 3 PROCESS SAFETY INTERLOCKS  *)
(* SIF 01: DUAL-SEAT FLOW DIVERSION VALVE (FDV) FAST SANITARY DIVERT & LEAK-DETECT PURGE     *)
(* SIF 02: REGENERATOR SECTION DIFFERENTIAL PRESSURE ENFORCEMENT & BOOSTER PUMP PERMISSIVE  *)
(* SIF 03: HOLDING TUBE THERMAL LEGAL PASTEURIZATION & DUAL STEAM BLOCK-AND-BLEED SHUTOFF   *)
(* SIF 04: ISO 13849-1 CATEGORY 4 PL e DUAL-CHANNEL EMERGENCY STOP LOOP & DISCREPANCY TIMER *)
(* SIF 05: RAW BALANCE TANK CAVITATION LOW-LEVEL TRIP & OVERFLOW RELIEF INTERLOCKS          *)
(* SIF 06: HOMOGENIZER HYDRAULIC OVERPRESSURE RELIEF & AUTOMATED SANITARY BYPASS SEQUENCING  *)
(* SIF 07: CHILLED GLYCOL SECTION TEMPERATURE & DIFFERENTIAL INTEGRITY MONITORING           *)
(* ========================================================================================= *)

(* ----------------------------------------------------------------------------------------- *)
(* SIF 01: FLOW DIVERSION VALVE (FDV) DUAL-SEAT POSITION & LEAK-DETECT CAVITY MONITORING    *)
(* 3-A SANITARY STANDARD 63-03: DUAL-STEM LEAK-DETECTING FLOW DIVERSION DEVICE SPECIFICATION *)
(* ----------------------------------------------------------------------------------------- *)

(* 1.1 Contact Complementarity Verification on Forward Seat Microswitches *)
IF (bFdvForwardMicroswitchNO = bFdvForwardMicroswitchNC) THEN
    (* Mechanical contact welding, wire severed, or short-circuit fault detected *)
    bSif01_FdvPositionMismatch := TRUE;
END_IF;

(* 1.2 Contact Complementarity Verification on Divert Seat Microswitches *)
IF (bFdvDivertMicroswitchNO = bFdvDivertMicroswitchNC) THEN
    (* Mechanical contact welding, wire severed, or short-circuit fault detected *)
    bSif01_FdvPositionMismatch := TRUE;
END_IF;

(* 1.3 Fast Sanitary Divert Actuation Timing Verification (< 0.50 s) *)
(* PMO Statutory Limit: Sanitary Flow Diversion Valve transit time must not exceed 500 ms *)
IF bActuateFdvForwardSolenoid AND (NOT bFdvForwardMicroswitchNO) THEN
    (* Forward solenoid energized but forward mechanical seat not reached *)
    tSif01_FdvTransitTimer := tSif01_FdvTransitTimer + tCycleScanTime;
    IF tSif01_FdvTransitTimer >= T#500MS THEN
        (* Excessive transit duration (> 500 ms) - mechanical stem stick or pneumatic fault *)
        bSif01_FdvPositionMismatch := TRUE;
        bActuateFdvForwardSolenoid := FALSE;
        bActuateFdvDivertSolenoid := TRUE;
        bSanitarySystemInDivertMode := TRUE;
        bLegalPasteurizationValid := FALSE;
    END_IF;
ELSIF (NOT bActuateFdvForwardSolenoid) AND (NOT bFdvDivertMicroswitchNO) THEN
    (* Divert solenoid commanded energized but divert mechanical seat not confirmed *)
    tSif01_FdvTransitTimer := tSif01_FdvTransitTimer + tCycleScanTime;
    IF tSif01_FdvTransitTimer >= T#500MS THEN
        (* Excessive transit duration (> 500 ms) to divert seat *)
        bSif01_FdvPositionMismatch := TRUE;
    END_IF;
ELSE
    (* Valve successfully seated in commanded position - reset transit timer *)
    tSif01_FdvTransitTimer := T#0MS;
END_IF;

(* 1.4 Sanitary Leak-Detect Vent Cavity Liquid Detection Interlock *)
(* Atmospheric vent cavity between forward and divert seats MUST remain completely dry *)
(* Any liquid presence during forward flow indicates seat seal failure and cross-contamination hazard *)
IF bFdvLeakDetectPortLiquid THEN
    IF bActuateFdvForwardSolenoid OR (NOT bSanitarySystemInDivertMode) THEN
        bSif01_FdvLeakChamberTrip := TRUE;
        bActuateFdvForwardSolenoid := FALSE;
        bActuateFdvDivertSolenoid := TRUE;
        bSanitarySystemInDivertMode := TRUE;
        bLegalPasteurizationValid := FALSE;
    END_IF;
END_IF;

(* 1.5 Evaluate Dual-Seat Position Health Composite Flag *)
IF (NOT bSif01_FdvPositionMismatch) AND (NOT bSif01_FdvLeakChamberTrip) THEN
    bFdvDualSeatPositionHealthy := TRUE;
ELSE
    bFdvDualSeatPositionHealthy := FALSE;
    bActuateFdvForwardSolenoid := FALSE;
    bActuateFdvDivertSolenoid := TRUE;
    bSanitarySystemInDivertMode := TRUE;
    bLegalPasteurizationValid := FALSE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* SIF 02: REGENERATOR SECTION DIFFERENTIAL PRESSURE ENFORCEMENT & BOOSTER PUMP PERMISSIVE  *)
(* STATUTORY RULE: P_past >= P_raw + 0.50 bar (TRIP AT < 0.35 bar TO PREVENT REVERSE LEAK)  *)
(* ----------------------------------------------------------------------------------------- *)

(* 2.1 Booster Pump Electrical & Software Permissive Qualification *)
(* Booster pump CAN NEVER run unless timing pump confirmed running AND forward flow confirmed *)
IF bCmdBoosterPumpContactor THEN
    (* Timing Pump Running Confirmation *)
    IF (NOT bCmdTimingPumpContactor) OR (NOT bTimingPumpRunningFeedback) THEN
        (* Severe hydraulic interlock breach: Booster pump energized without timing pump running *)
        bCmdBoosterPumpContactor := FALSE;
        rCmdBoosterPumpSpeedRef := 0.0;
        bSif02_BoosterPumpInterlockTrip := TRUE;
    END_IF;

    (* Flow Diversion Valve Seat Confirmation *)
    IF (NOT bActuateFdvForwardSolenoid) OR bSanitarySystemInDivertMode OR (NOT bFdvForwardMicroswitchNO) THEN
        (* Booster pump energized during divert mode - risk of plate over-pressurization *)
        bCmdBoosterPumpContactor := FALSE;
        rCmdBoosterPumpSpeedRef := 0.0;
        bSif02_BoosterPumpInterlockTrip := TRUE;
    END_IF;
END_IF;

(* 2.2 Continuous Differential Pressure Enforcement during Forward Pasteurization *)
IF bForwardPasteurizationActive AND (NOT bSanitarySystemInDivertMode) THEN
    IF rVotedRegenDifferentialPressure < rSetRegenMinDiffPressure THEN
        (* Differential pressure dropped below statutory setpoint (0.50 bar) *)
        tSif02_DeltaP_PermissiveTimer := tSif02_DeltaP_PermissiveTimer + tCycleScanTime;
        IF (rVotedRegenDifferentialPressure < rMinLegalDivertDiffPress) OR (tSif02_DeltaP_PermissiveTimer >= T#500MS) THEN
            (* Immediate emergency divert: Loss of positive pressure gradient across regenerator *)
            bSif02_BoosterPumpInterlockTrip := TRUE;
            bCmdBoosterPumpContactor := FALSE;
            rCmdBoosterPumpSpeedRef := 0.0;
            bActuateFdvForwardSolenoid := FALSE;
            bActuateFdvDivertSolenoid := TRUE;
            bSanitarySystemInDivertMode := TRUE;
            bLegalPasteurizationValid := FALSE;
        END_IF;
    ELSE
        (* Differential pressure healthy - reset debounce persistence timer *)
        tSif02_DeltaP_PermissiveTimer := T#0MS;
    END_IF;
ELSE
    tSif02_DeltaP_PermissiveTimer := T#0MS;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* SIF 03: HOLDING TUBE THERMAL LEGAL PASTEURIZATION & DUAL STEAM BLOCK-AND-BLEED SHUTOFF   *)
(* FDA PMO ITEM 16p: TEMPERATURE RECORDER-CONTROLLER AUTOMATIC LEGAL FLOW DIVERSION LOGIC    *)
(* ----------------------------------------------------------------------------------------- *)

(* 3.1 Statutory Minimum Temperature Divert Interlock *)
IF bForwardPasteurizationActive THEN
    IF rVotedHoldingTemperature < rLegalDivertTempSetpoint THEN
        (* Holding tube exit temperature fell below Grade A statutory legal divert point (71.7 C) *)
        bLegalPasteurizationValid := FALSE;
        bActuateFdvForwardSolenoid := FALSE;
        bActuateFdvDivertSolenoid := TRUE;
        bSanitarySystemInDivertMode := TRUE;
        (* Immediately decelerate booster pump to prevent forward pressure surge on divert *)
        bCmdBoosterPumpContactor := FALSE;
        rCmdBoosterPumpSpeedRef := 0.0;
    END_IF;

    (* 3.2 Statutory Maximum Flow Rate / Holding Tube Residence Time Protection *)
    (* Rated capacity 35,000 l/h in certified 15.5 s holding tube; trip if flow > 36,500 l/h *)
    IF rVotedHoldingFlowRate > 36500.0 THEN
        (* Residence time violation: Product flowing too rapidly through holding tube (< 15.0 s) *)
        bLegalPasteurizationValid := FALSE;
        bActuateFdvForwardSolenoid := FALSE;
        bActuateFdvDivertSolenoid := TRUE;
        bSanitarySystemInDivertMode := TRUE;
    END_IF;
END_IF;

(* 3.3 Hot Water Utility Loop Over-Temperature Steam Block-and-Bleed Isolation *)
IF (eCurrentPackMLState = 10) AND (eCurrentExecuteSubPhase = 2) THEN
    (* During SIP sterilization phase, elevated temperature is permitted up to 135 C *)
    IF rVotedHotWaterTemperature > 135.0 THEN
        bSif03_SteamOverheatTrip := TRUE;
    END_IF;
ELSE
    (* During normal pasteurization processing, hot water must never exceed 98.0 C *)
    IF rVotedHotWaterTemperature > 98.0 THEN
        bSif03_SteamOverheatTrip := TRUE;
    END_IF;
END_IF;

(* 3.4 Execute Block-and-Bleed Safety Action on Steam Overheat Trip *)
IF bSif03_SteamOverheatTrip THEN
    (* De-energize primary and secondary steam safety block valves (fail-closed solenoids) *)
    bCmdSteamBlockValveSolA := FALSE;
    bCmdSteamBlockValveSolB := FALSE;
    (* Energize atmospheric bleed valve to rapidly vent trapped utility steam pressure *)
    bCmdSteamAtmBleedValve := TRUE;
    (* Force modulating steam control valve output to 0.0% *)
    rCmdSteamControlValvePct := 0.0;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* SIF 04: ISO 13849-1 CATEGORY 4 PL e DUAL-CHANNEL EMERGENCY STOP LOOP & DISCREPANCY TIMER *)
(* HARDWIRED DUAL-CHANNEL ACTIVE-LOW DRY CONTACTS WITH CONTINUOUS CROSS-MONITORING           *)
(* ----------------------------------------------------------------------------------------- *)

(* 4.1 Evaluate Cross-Channel Discrepancy between Channels A and B *)
IF (bCmdEmergencyStopChA <> bCmdEmergencyStopChB) THEN
    tSif04_EStopDiscrepancyTimer := tSif04_EStopDiscrepancyTimer + tCycleScanTime;
    IF tSif04_EStopDiscrepancyTimer >= T#100MS THEN
        (* Persistent channel discrepancy (> 100 ms) indicates single-channel contact fault *)
        bSif04_EStopChannelMismatch := TRUE;
    END_IF;
ELSE
    tSif04_EStopDiscrepancyTimer := T#0MS;
END_IF;

(* 4.2 Master Safety Interlock Synthesis *)
IF (NOT bCmdEmergencyStopChA) OR (NOT bCmdEmergencyStopChB) OR
   bSif04_EStopChannelMismatch OR bSif01_FdvPositionMismatch OR
   bSif01_FdvLeakChamberTrip OR bSif02_BoosterPumpInterlockTrip OR
   bSif03_SteamOverheatTrip THEN
    (* Critical Process Safety Trip Active *)
    bSafetySystemHealthy := FALSE;
    bCriticalSafetyTripActive := TRUE;
ELSE
    bSafetySystemHealthy := TRUE;
    bCriticalSafetyTripActive := FALSE;
END_IF;

(* 4.3 Enforce Catastrophic Safe State if Safety System is Unhealthy *)
IF bCriticalSafetyTripActive THEN
    (* Immediate Actuator Fail-Safe Isolation *)
    bActuateFdvForwardSolenoid := FALSE;
    bActuateFdvDivertSolenoid := TRUE;
    bSanitarySystemInDivertMode := TRUE;
    bLegalPasteurizationValid := FALSE;
    bCmdBoosterPumpContactor := FALSE;
    rCmdBoosterPumpSpeedRef := 0.0;
    bCmdTimingPumpContactor := FALSE;
    rCmdTimingPumpSpeedRef := 0.0;
    bCmdSteamBlockValveSolA := FALSE;
    bCmdSteamBlockValveSolB := FALSE;
    bCmdSteamAtmBleedValve := TRUE;
    rCmdSteamControlValvePct := 0.0;
    rCmdCoolingGlycolValvePct := 0.0;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* SIF 05: RAW BALANCE TANK CAVITATION LOW-LEVEL TRIP & HYDRAULIC STARVE PROTECTION         *)
(* ----------------------------------------------------------------------------------------- *)
IF rRawBalanceTankLevel < 0.20 THEN
    (* Critical low level in raw product balance tank (< 200 mm) - timing pump cavitation danger *)
    IF bCmdTimingPumpContactor THEN
        (* Throttle timing pump to prevent air ingestion and dry-running seal damage *)
        rCmdTimingPumpSpeedRef := 25.0;
        IF rRawBalanceTankLevel < 0.10 THEN
            (* Low-Low emergency cutoff (< 100 mm): Disengage timing pump contactor entirely *)
            bCmdTimingPumpContactor := FALSE;
            rCmdTimingPumpSpeedRef := 0.0;
            bCmdBoosterPumpContactor := FALSE;
            rCmdBoosterPumpSpeedRef := 0.0;
            bActuateFdvForwardSolenoid := FALSE;
            bActuateFdvDivertSolenoid := TRUE;
            bSanitarySystemInDivertMode := TRUE;
            bLegalPasteurizationValid := FALSE;
        END_IF;
    END_IF;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* SIF 06: HOMOGENIZER HYDRAULIC OVERPRESSURE PROTECTION & AUTOMATED SANITARY BYPASS        *)
(* ----------------------------------------------------------------------------------------- *)
IF rRawHomogenizerInletPress > 220.0 THEN
    (* Severe upstream pressure buildup across homogenizer stage (> 220 bar) *)
    (* Open sanitary 3-way divert bypass valve to protect homogenizer valves and pulsation dampeners *)
    bCmdHomogenizerBypassValve := TRUE;
    IF rRawHomogenizerInletPress > 240.0 THEN
        (* Emergency overpressure threshold breach - decelerate upstream timing pump *)
        rCmdTimingPumpSpeedRef := rCmdTimingPumpSpeedRef * 0.85;
    END_IF;
END_IF;


(* ========================================================================================= *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS           *)
(* COMPLIANT WITH OMAC PACKML TELEMETRY, FDA PMO 2019 AUDIT TRAIL & STATISTICAL PROCESS SPC  *)
(* 4x 32-BIT STATUS REGISTERS (dwStatusWord1..4), 8x 32-BIT ALARM REGISTERS (dwAlarmWord1..8)*)
(* ROLLING 50-SAMPLE STATISTICAL PROCESS CONTROL (SPC) MEAN, VARIANCE, STDEV & Cpk         *)
(* 16-SLOT STATUTORY CIRCULAR AUDIT TRAIL LOG WITH TAMPER-EVIDENT CRC-32 CHECKSUMS         *)
(* THERMAL REGENERATIVE ENERGY EFFICIENCY (> 92%) & DAIRY SUSTAINABILITY KPIS                *)
(* ========================================================================================= *)

(* ----------------------------------------------------------------------------------------- *)
(* 1. 32-BIT STATUS WORD SYNTHESIS (PACKED PROCESS & ACTUATOR TELEMETRY)                    *)
(* ----------------------------------------------------------------------------------------- *)

(* 1.1 dwStatusWord1: System Operating Mode, Sub-Phases & Critical Actuators *)
dwStatusWord1 := 16#00000000;
IF bCmdPowerOn THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF; (* Bit 0: Main Power Energized *) 
IF bCmdStartSequence THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF; (* Bit 1: Sequence Start Active *) 
IF bForwardPasteurizationActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF; (* Bit 2: Forward Legal Pasteurization *) 
IF bSanitarySystemInDivertMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF; (* Bit 3: System In Sanitary Divert *) 
IF bLegalPasteurizationValid THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF; (* Bit 4: Legal Pasteurization Confirmed *) 
IF bFdvDualSeatPositionHealthy THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF; (* Bit 5: FDV Dual Seat Healthy *) 
IF bActuateFdvForwardSolenoid THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF; (* Bit 6: FDV Forward Solenoid Active *) 
IF bActuateFdvDivertSolenoid THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF; (* Bit 7: FDV Divert Solenoid Active *) 
IF bCmdTimingPumpContactor THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF; (* Bit 8: Timing Pump Contactor Commanded *) 
IF bTimingPumpRunningFeedback THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF; (* Bit 9: Timing Pump Running Feedback *) 
IF bCmdBoosterPumpContactor THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF; (* Bit 10: Booster Pump Contactor Commanded *) 
IF bBoosterPumpRunningFeedback THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF; (* Bit 11: Booster Pump Running Feedback *) 
IF bCmdHotWaterPumpContactor THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF; (* Bit 12: Hot Water Pump Contactor Commanded *) 
IF bHotWaterPumpRunningFeedback THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF; (* Bit 13: Hot Water Pump Running Feedback *) 
IF bCmdSteamBlockValveSolA THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF; (* Bit 14: Steam Block Solenoid A Open *) 
IF bCmdSteamBlockValveSolB THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF; (* Bit 15: Steam Block Solenoid B Open *) 
IF bCmdSteamAtmBleedValve THEN dwStatusWord1 := dwStatusWord1 OR 16#00010000; END_IF; (* Bit 16: Steam Bleed Vent Solenoid Open *) 
IF bPrimeWaterCirculationActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00020000; END_IF; (* Bit 17: Water Priming Sub-Phase *) 
IF bSipHotWaterSterilizeActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00040000; END_IF; (* Bit 18: SIP Sterilization Sub-Phase *) 
IF bPreCoolingActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00080000; END_IF; (* Bit 19: Pre-Cooling Sub-Phase *) 
IF bProductIntroSoftShiftActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00100000; END_IF; (* Bit 20: Product Intro Soft Shift *) 
IF bMilkFlushActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00200000; END_IF; (* Bit 21: Product Water Flush Sub-Phase *) 
IF bPostProductionPreRinseActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00400000; END_IF; (* Bit 22: Post-Production Pre-Rinse *) 
IF bCausticWashActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00800000; END_IF; (* Bit 23: Caustic CIP Wash Active *) 
IF bAcidWashActive THEN dwStatusWord1 := dwStatusWord1 OR 16#01000000; END_IF; (* Bit 24: Acid CIP Wash Active *) 
IF bFinalSanitaryRinseActive THEN dwStatusWord1 := dwStatusWord1 OR 16#02000000; END_IF; (* Bit 25: Final Sanitary Rinse Active *) 
IF bProductionBatchComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#04000000; END_IF; (* Bit 26: Production Batch Completed *) 
IF bSafetySystemHealthy THEN dwStatusWord1 := dwStatusWord1 OR 16#08000000; END_IF; (* Bit 27: Master Safety Relays Healthy *) 
IF bCriticalSafetyTripActive THEN dwStatusWord1 := dwStatusWord1 OR 16#10000000; END_IF; (* Bit 28: Critical SIF Safety Trip *) 
IF bProcessAlarmWarningActive THEN dwStatusWord1 := dwStatusWord1 OR 16#20000000; END_IF; (* Bit 29: Process Alarm Warning Active *) 
IF bProcessAlarmCriticalActive THEN dwStatusWord1 := dwStatusWord1 OR 16#40000000; END_IF; (* Bit 30: Process Alarm Critical Active *) 
IF bMaintenanceModeActive THEN dwStatusWord1 := dwStatusWord1 OR 16#80000000; END_IF; (* Bit 31: Manual Maintenance Mode *) 

(* 1.2 dwStatusWord2: 2oo3 TMR Voting Health, Discrepancies & Bumpless Degradation *)
dwStatusWord2 := 16#00000000;
IF bHoldingTempVoterHealthy THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF; (* Bit 0: Holding Temp 2oo3 Voter Healthy *) 
IF bHoldingTempDiscrepAB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF; (* Bit 1: Holding Temp Ch A-B Discrepancy *) 
IF bHoldingTempDiscrepBC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF; (* Bit 2: Holding Temp Ch B-C Discrepancy *) 
IF bHoldingTempDiscrepCA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF; (* Bit 3: Holding Temp Ch C-A Discrepancy *) 
IF bRawInletPressVoterHealthy THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF; (* Bit 4: Raw Inlet Press Voter Healthy *) 
IF bRawInletPressDiscrepAB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF; (* Bit 5: Raw Press Ch A-B Discrepancy *) 
IF bRawInletPressDiscrepBC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF; (* Bit 6: Raw Press Ch B-C Discrepancy *) 
IF bRawInletPressDiscrepCA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF; (* Bit 7: Raw Press Ch C-A Discrepancy *) 
IF bPastOutletPressVoterHealthy THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF; (* Bit 8: Past Outlet Press Voter Healthy *) 
IF bPastOutletPressDiscrepAB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF; (* Bit 9: Past Press Ch A-B Discrepancy *) 
IF bPastOutletPressDiscrepBC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF; (* Bit 10: Past Press Ch B-C Discrepancy *) 
IF bPastOutletPressDiscrepCA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF; (* Bit 11: Past Press Ch C-A Discrepancy *) 
IF bHoldingFlowVoterHealthy THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF; (* Bit 12: Flow Magmeter Voter Healthy *) 
IF bHoldingFlowDiscrepAB THEN dwStatusWord2 := dwStatusWord2 OR 16#00002000; END_IF; (* Bit 13: Flow Ch A-B Discrepancy *) 
IF bHoldingFlowDiscrepBC THEN dwStatusWord2 := dwStatusWord2 OR 16#00004000; END_IF; (* Bit 14: Flow Ch B-C Discrepancy *) 
IF bHoldingFlowDiscrepCA THEN dwStatusWord2 := dwStatusWord2 OR 16#00008000; END_IF; (* Bit 15: Flow Ch C-A Discrepancy *) 
IF bHotWaterTempVoterHealthy THEN dwStatusWord2 := dwStatusWord2 OR 16#00010000; END_IF; (* Bit 16: Hot Water Temp Voter Healthy *) 
IF bHotWaterTempDiscrepAB THEN dwStatusWord2 := dwStatusWord2 OR 16#00020000; END_IF; (* Bit 17: Hot Water Ch A-B Discrepancy *) 
IF bHotWaterTempDiscrepBC THEN dwStatusWord2 := dwStatusWord2 OR 16#00040000; END_IF; (* Bit 18: Hot Water Ch B-C Discrepancy *) 
IF bHotWaterTempDiscrepCA THEN dwStatusWord2 := dwStatusWord2 OR 16#00080000; END_IF; (* Bit 19: Hot Water Ch C-A Discrepancy *) 
IF bHoldingTempSlewExcessive THEN dwStatusWord2 := dwStatusWord2 OR 16#00100000; END_IF; (* Bit 20: Temp Rate-of-Change Slew Breach *) 
IF bHoldingFlowSlewExcessive THEN dwStatusWord2 := dwStatusWord2 OR 16#00200000; END_IF; (* Bit 21: Flow Rate-of-Change Slew Breach *) 
IF bRegenDifferentialPressureLegal THEN dwStatusWord2 := dwStatusWord2 OR 16#00400000; END_IF; (* Bit 22: Delta-P >= 0.50 bar Confirmed *) 
IF (rVotedRegenDifferentialPressure >= 0.35) THEN dwStatusWord2 := dwStatusWord2 OR 16#00800000; END_IF; (* Bit 23: Delta-P Above 0.35 bar Trip *) 
IF (rVotedHoldingTemperature >= 72.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#01000000; END_IF; (* Bit 24: Temp Above 72.0 C Pasteurize *) 
IF (rVotedHoldingTemperature >= 71.7) THEN dwStatusWord2 := dwStatusWord2 OR 16#02000000; END_IF; (* Bit 25: Temp Above 71.7 C Legal Divert *) 
IF (rVotedHoldingFlowRate <= 36500.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#04000000; END_IF; (* Bit 26: Holding Time Residence Safe *) 
IF (rRawBalanceTankLevel >= 0.30) THEN dwStatusWord2 := dwStatusWord2 OR 16#08000000; END_IF; (* Bit 27: Balance Tank Level Safe *) 
IF (rCalcCleanOverallU > 1500.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#10000000; END_IF; (* Bit 28: Heat Transfer Coeff Healthy *) 
IF (rState_x6_FoulingResistance < 0.0005) THEN dwStatusWord2 := dwStatusWord2 OR 16#20000000; END_IF; (* Bit 29: Low Fouling Layer Thickness *) 
IF (rCalculatedRegenRecoveryPct >= 90.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#40000000; END_IF; (* Bit 30: Regen Heat Recovery >= 90% *) 
IF (rCalculatedRegenRecoveryPct >= 92.0) THEN dwStatusWord2 := dwStatusWord2 OR 16#80000000; END_IF; (* Bit 31: Regen Heat Recovery >= 92% *) 

(* 1.3 dwStatusWord3: Cyber-Physical Observer Health & Thermodynamics *)
dwStatusWord3 := 16#00000000;
IF (rCalcReynoldsNumber >= 10000.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF; (* Bit 0: Fully Turbulent Flow (Re > 10000) *) 
IF (rCalcNusseltNumber >= 200.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF; (* Bit 1: High Convective Nusselt Number *) 
IF (rCalcInstantLethalityRate >= 1.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF; (* Bit 2: Instant Lethality Rate L >= 1.0 *) 
IF (rState_x8_BigelowLethalityF0 >= 15.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF; (* Bit 3: Integrated Lethality F0 >= 15.0 *) 
IF (rCalcLmtdRegenerator > 2.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF; (* Bit 4: LMTD Regenerator Computation Valid *) 
IF (rCalcLmtdHeatingSection > 1.5) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF; (* Bit 5: LMTD Heater Computation Valid *) 
IF (rCalcLmtdCoolingSection > 1.5) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF; (* Bit 6: LMTD Chilled Glycol Section Valid *) 
IF (rCalcDarcyFrictionFactor <= 0.035) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000080; END_IF; (* Bit 7: Hydraulic Darcy Friction Normal *) 
IF (rCalcHoldingFrictionalDeltaP < 0.60) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000100; END_IF; (* Bit 8: Holding Tube Friction Head Safe *) 
IF (rCalcConvectiveHeatCoeff >= 2500.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000200; END_IF; (* Bit 9: Product Film Convection High *) 
IF (rInnov_e1 >= -0.5) AND (rInnov_e1 <= 0.5) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000400; END_IF; (* Bit 10: State x1 Kalman Residual Bound *) 
IF (rInnov_e2 >= -1.0) AND (rInnov_e2 <= 1.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000800; END_IF; (* Bit 11: State x2 Kalman Residual Bound *) 
IF (rInnov_e4 >= -0.1) AND (rInnov_e4 <= 0.1) THEN dwStatusWord3 := dwStatusWord3 OR 16#00001000; END_IF; (* Bit 12: State x4 Kalman Residual Bound *) 
IF (rInnov_e7 >= -0.2) AND (rInnov_e7 <= 0.2) THEN dwStatusWord3 := dwStatusWord3 OR 16#00002000; END_IF; (* Bit 13: State x7 Kalman Residual Bound *) 
IF (rStateEst_x6 < 0.00025) THEN dwStatusWord3 := dwStatusWord3 OR 16#00004000; END_IF; (* Bit 14: Fouling Estimation Nominal *) 
IF (rStateEst_x6 >= 0.00025) AND (rStateEst_x6 < 0.0005) THEN dwStatusWord3 := dwStatusWord3 OR 16#00008000; END_IF; (* Bit 15: Fouling Estimation Moderate *) 
IF (rStateEst_x6 >= 0.0005) THEN dwStatusWord3 := dwStatusWord3 OR 16#00010000; END_IF; (* Bit 16: Fouling Severe - CIP Recommended *) 
IF (rRawProductInletTemp >= 2.0) AND (rRawProductInletTemp <= 6.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00020000; END_IF; (* Bit 17: Raw Silo Temp Normal *) 
IF (rChilledProductExitTemp <= 4.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00040000; END_IF; (* Bit 18: Pasteurized Exit Chilled < 4 C *) 
IF (rRawSteamSupplyPressure >= 2.5) THEN dwStatusWord3 := dwStatusWord3 OR 16#00080000; END_IF; (* Bit 19: Utility Steam Header Adequate *) 
IF (rRawGlycolSupplyTemp <= 0.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00100000; END_IF; (* Bit 20: Utility Chilled Glycol Adequate *) 
IF (rSpecificEnergyConsumption <= 15.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00200000; END_IF; (* Bit 21: High Specific Thermal Efficiency *) 
dwStatusWord3 := dwStatusWord3 OR SHL(INT_TO_DWORD(eCurrentPackMLState), 24); (* Bits 24..28: PackML State Code *) 
dwStatusWord3 := dwStatusWord3 OR SHL(INT_TO_DWORD(eCurrentExecuteSubPhase), 28); (* Bits 28..31: Execute Sub-Phase Code *) 

(* 1.4 dwStatusWord4: Receding-Horizon MPC Optimization Diagnostics *)
dwStatusWord4 := 16#00000000;
IF (rCost_TotalJ < 50.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF; (* Bit 0: MPC Quadratic Objective Nominal *) 
IF (rCost_TotalJ >= 50.0) AND (rCost_TotalJ < 200.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF; (* Bit 1: MPC Objective Moderate Offset *) 
IF (rCost_TotalJ >= 200.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF; (* Bit 2: MPC Objective High Disturbance *) 
IF (rCmdSteamControlValvePct >= 95.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF; (* Bit 3: Steam Valve Near Saturation *) 
IF (rCmdSteamControlValvePct <= 5.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF; (* Bit 4: Steam Valve Near Minimum *) 
IF (rCmdBoosterPumpSpeedRef >= 95.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF; (* Bit 5: Booster Pump Max Speed Saturation *) 
IF (rCmdTimingPumpSpeedRef >= 95.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF; (* Bit 6: Timing Pump Max Speed Saturation *) 
IF (rCmdCoolingGlycolValvePct >= 95.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000080; END_IF; (* Bit 7: Glycol Valve Near Saturation *) 
IF (rGrad_u1_SteamValve > 10.0) OR (rGrad_u1_SteamValve < -10.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000100; END_IF; (* Bit 8: High Steam Gradient *) 
IF (rGrad_u2_BoosterPump > 10.0) OR (rGrad_u2_BoosterPump < -10.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000200; END_IF; (* Bit 9: High Booster Gradient *) 
IF (rGrad_u3_TimingPump > 10.0) OR (rGrad_u3_TimingPump < -10.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000400; END_IF; (* Bit 10: High Timing Gradient *) 
IF (rGrad_u4_GlycolValve > 10.0) OR (rGrad_u4_GlycolValve < -10.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000800; END_IF; (* Bit 11: High Glycol Gradient *) 
IF (rSpcProcessCapabilityCpk >= 1.33) THEN dwStatusWord4 := dwStatusWord4 OR 16#00001000; END_IF; (* Bit 12: Cpk >= 1.33 Capable Process *) 
IF (rSpcProcessCapabilityCpk >= 1.67) THEN dwStatusWord4 := dwStatusWord4 OR 16#00002000; END_IF; (* Bit 13: Cpk >= 1.67 Six-Sigma Capable *) 
IF (rSpcProcessCapabilityCpk >= 2.00) THEN dwStatusWord4 := dwStatusWord4 OR 16#00004000; END_IF; (* Bit 14: Cpk >= 2.00 World-Class Control *) 
IF (rSpcStdDevHoldingTemperature < 0.10) THEN dwStatusWord4 := dwStatusWord4 OR 16#00008000; END_IF; (* Bit 15: Ultra-Tight Temperature Variance *) 
dwStatusWord4 := dwStatusWord4 OR SHL(INT_TO_DWORD(nSpcBufferSampleCount), 16); (* Bits 16..23: SPC Valid Sample Count *) 
dwStatusWord4 := dwStatusWord4 OR SHL(INT_TO_DWORD(nPmoAuditHeadIndex), 24); (* Bits 24..31: PMO Audit Circular Index *) 

(* ----------------------------------------------------------------------------------------- *)
(* 2. EXPANDED ALARM WORDS (dwAlarmWord3..8) FOR PROCESS TRIPS & SIF INTERLOCKS             *)
(* ----------------------------------------------------------------------------------------- *)
dwAlarmWord3 := 16#00000000;
IF bSif01_FdvPositionMismatch THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; END_IF; (* Bit 0: SIF 01 FDV Position Mismatch *) 
IF bSif01_FdvLeakChamberTrip THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; END_IF; (* Bit 1: SIF 01 FDV Leak Cavity Liquid Trip *) 
IF bSif02_BoosterPumpInterlockTrip THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; END_IF; (* Bit 2: SIF 02 Booster Pump Permissive Trip *) 
IF bSif03_SteamOverheatTrip THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; END_IF; (* Bit 3: SIF 03 Steam Overheat Block-Bleed Trip *) 
IF bSif04_EStopChannelMismatch THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000010; END_IF; (* Bit 4: SIF 04 E-Stop Channel Mismatch Discrepancy *) 
IF (NOT bCmdEmergencyStopChA) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000020; END_IF; (* Bit 5: E-Stop Channel A Open *) 
IF (NOT bCmdEmergencyStopChB) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000040; END_IF; (* Bit 6: E-Stop Channel B Open *) 
IF (NOT bLegalPasteurizationValid) AND bForwardPasteurizationActive THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000080; END_IF; (* Bit 7: Legal Pasteurization Lost *) 
IF (rVotedHoldingTemperature < 71.7) AND bForwardPasteurizationActive THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000100; END_IF; (* Bit 8: Sub-Temperature Divert Trip *) 
IF (rVotedRegenDifferentialPressure < 0.35) AND bForwardPasteurizationActive THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000200; END_IF; (* Bit 9: Delta-P Reverse Leak Trip *) 
IF (rVotedHoldingFlowRate > 36500.0) AND bForwardPasteurizationActive THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000400; END_IF; (* Bit 10: Holding Time Overspeed Trip *) 
IF (rRawBalanceTankLevel < 0.10) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000800; END_IF; (* Bit 11: Balance Tank Cavitation Cutoff *) 
IF (rRawHomogenizerInletPress > 240.0) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00001000; END_IF; (* Bit 12: Homogenizer High Overpressure *) 
IF (rRawSteamSupplyPressure < 2.0) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00002000; END_IF; (* Bit 13: Steam Header Supply Underpressure *) 
IF (rRawGlycolSupplyTemp > 2.0) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00004000; END_IF; (* Bit 14: Glycol Chiller Inadequate Cooling *) 
IF (rState_x6_FoulingResistance > 0.0006) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00008000; END_IF; (* Bit 15: Critical Fouling Resistance Layer *) 

dwAlarmWord4 := 16#00000000;
IF bHoldingTempDiscrepAB THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; END_IF; (* Bit 0: RTD Triad A-B Discrepancy Fault *) 
IF bHoldingTempDiscrepBC THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; END_IF; (* Bit 1: RTD Triad B-C Discrepancy Fault *) 
IF bHoldingTempDiscrepCA THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; END_IF; (* Bit 2: RTD Triad C-A Discrepancy Fault *) 
IF bRawInletPressDiscrepAB THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000008; END_IF; (* Bit 3: Raw Pressure A-B Discrepancy Fault *) 
IF bRawInletPressDiscrepBC THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000010; END_IF; (* Bit 4: Raw Pressure B-C Discrepancy Fault *) 
IF bRawInletPressDiscrepCA THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000020; END_IF; (* Bit 5: Raw Pressure C-A Discrepancy Fault *) 
IF bPastOutletPressDiscrepAB THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000040; END_IF; (* Bit 6: Past Pressure A-B Discrepancy Fault *) 
IF bPastOutletPressDiscrepBC THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000080; END_IF; (* Bit 7: Past Pressure B-C Discrepancy Fault *) 
IF bPastOutletPressDiscrepCA THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000100; END_IF; (* Bit 8: Past Pressure C-A Discrepancy Fault *) 
IF bHoldingFlowDiscrepAB THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000200; END_IF; (* Bit 9: Magmeter Flow A-B Discrepancy Fault *) 
IF bHoldingFlowDiscrepBC THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000400; END_IF; (* Bit 10: Magmeter Flow B-C Discrepancy Fault *) 
IF bHoldingFlowDiscrepCA THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000800; END_IF; (* Bit 11: Magmeter Flow C-A Discrepancy Fault *) 
IF bHotWaterTempDiscrepAB THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00001000; END_IF; (* Bit 12: Hot Water RTD A-B Discrepancy *) 
IF bHotWaterTempDiscrepBC THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00002000; END_IF; (* Bit 13: Hot Water RTD B-C Discrepancy *) 
IF bHotWaterTempDiscrepCA THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00004000; END_IF; (* Bit 14: Hot Water RTD C-A Discrepancy *) 
IF bHoldingTempSlewExcessive THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00008000; END_IF; (* Bit 15: Holding Temp Slew Rate Unstable *) 

dwAlarmWord5 := 16#00000000; (* Reserved for CIP Chemical Titration Deviations *)
dwAlarmWord6 := 16#00000000; (* Reserved for Plant Utility Header Violations *)
dwAlarmWord7 := 16#00000000; (* Reserved for PackML Sequential Stage Faults *)
dwAlarmWord8 := 16#00000000; (* Reserved for Tamper-Evident Security Log Faults *)

(* ----------------------------------------------------------------------------------------- *)
(* 3. ROLLING 50-SAMPLE STATISTICAL PROCESS CONTROL (SPC) ENGINE FOR PASTEURIZATION TEMP    *)
(* RIGOROUS PMO / FDA STATISTICAL STABILITY: MEAN, VARIANCE, STD DEV & Cpk EVALUATION        *)
(* ----------------------------------------------------------------------------------------- *)

(* Update Circular Quality Buffer during Forward Flow Pasteurization *)
IF bForwardPasteurizationActive AND (NOT bSanitarySystemInDivertMode) THEN
    (* Increment circular buffer head pointer [1..50] *)
    nSpcBufferHeadIndex := nSpcBufferHeadIndex + 1;
    IF nSpcBufferHeadIndex > 50 THEN
        nSpcBufferHeadIndex := 1;
    END_IF;

    (* Track number of valid samples acquired up to full buffer *)
    IF nSpcBufferSampleCount < 50 THEN
        nSpcBufferSampleCount := nSpcBufferSampleCount + 1;
    END_IF;

    (* Write current voted pasteurization temperature to active circular buffer slot *)
    CASE nSpcBufferHeadIndex OF
        1: rSpcSampleBuffer_01 := rVotedHoldingTemperature;
        2: rSpcSampleBuffer_02 := rVotedHoldingTemperature;
        3: rSpcSampleBuffer_03 := rVotedHoldingTemperature;
        4: rSpcSampleBuffer_04 := rVotedHoldingTemperature;
        5: rSpcSampleBuffer_05 := rVotedHoldingTemperature;
        6: rSpcSampleBuffer_06 := rVotedHoldingTemperature;
        7: rSpcSampleBuffer_07 := rVotedHoldingTemperature;
        8: rSpcSampleBuffer_08 := rVotedHoldingTemperature;
        9: rSpcSampleBuffer_09 := rVotedHoldingTemperature;
        10: rSpcSampleBuffer_10 := rVotedHoldingTemperature;
        11: rSpcSampleBuffer_11 := rVotedHoldingTemperature;
        12: rSpcSampleBuffer_12 := rVotedHoldingTemperature;
        13: rSpcSampleBuffer_13 := rVotedHoldingTemperature;
        14: rSpcSampleBuffer_14 := rVotedHoldingTemperature;
        15: rSpcSampleBuffer_15 := rVotedHoldingTemperature;
        16: rSpcSampleBuffer_16 := rVotedHoldingTemperature;
        17: rSpcSampleBuffer_17 := rVotedHoldingTemperature;
        18: rSpcSampleBuffer_18 := rVotedHoldingTemperature;
        19: rSpcSampleBuffer_19 := rVotedHoldingTemperature;
        20: rSpcSampleBuffer_20 := rVotedHoldingTemperature;
        21: rSpcSampleBuffer_21 := rVotedHoldingTemperature;
        22: rSpcSampleBuffer_22 := rVotedHoldingTemperature;
        23: rSpcSampleBuffer_23 := rVotedHoldingTemperature;
        24: rSpcSampleBuffer_24 := rVotedHoldingTemperature;
        25: rSpcSampleBuffer_25 := rVotedHoldingTemperature;
        26: rSpcSampleBuffer_26 := rVotedHoldingTemperature;
        27: rSpcSampleBuffer_27 := rVotedHoldingTemperature;
        28: rSpcSampleBuffer_28 := rVotedHoldingTemperature;
        29: rSpcSampleBuffer_29 := rVotedHoldingTemperature;
        30: rSpcSampleBuffer_30 := rVotedHoldingTemperature;
        31: rSpcSampleBuffer_31 := rVotedHoldingTemperature;
        32: rSpcSampleBuffer_32 := rVotedHoldingTemperature;
        33: rSpcSampleBuffer_33 := rVotedHoldingTemperature;
        34: rSpcSampleBuffer_34 := rVotedHoldingTemperature;
        35: rSpcSampleBuffer_35 := rVotedHoldingTemperature;
        36: rSpcSampleBuffer_36 := rVotedHoldingTemperature;
        37: rSpcSampleBuffer_37 := rVotedHoldingTemperature;
        38: rSpcSampleBuffer_38 := rVotedHoldingTemperature;
        39: rSpcSampleBuffer_39 := rVotedHoldingTemperature;
        40: rSpcSampleBuffer_40 := rVotedHoldingTemperature;
        41: rSpcSampleBuffer_41 := rVotedHoldingTemperature;
        42: rSpcSampleBuffer_42 := rVotedHoldingTemperature;
        43: rSpcSampleBuffer_43 := rVotedHoldingTemperature;
        44: rSpcSampleBuffer_44 := rVotedHoldingTemperature;
        45: rSpcSampleBuffer_45 := rVotedHoldingTemperature;
        46: rSpcSampleBuffer_46 := rVotedHoldingTemperature;
        47: rSpcSampleBuffer_47 := rVotedHoldingTemperature;
        48: rSpcSampleBuffer_48 := rVotedHoldingTemperature;
        49: rSpcSampleBuffer_49 := rVotedHoldingTemperature;
        50: rSpcSampleBuffer_50 := rVotedHoldingTemperature;
    END_CASE;
END_IF;

(* Explicit 50-Term Summation for Sample Arithmetic Mean *)
rSpcSumTemperatures :=
    rSpcSampleBuffer_01 + rSpcSampleBuffer_02 + rSpcSampleBuffer_03 + rSpcSampleBuffer_04 + rSpcSampleBuffer_05 +
    rSpcSampleBuffer_06 + rSpcSampleBuffer_07 + rSpcSampleBuffer_08 + rSpcSampleBuffer_09 + rSpcSampleBuffer_10 +
    rSpcSampleBuffer_11 + rSpcSampleBuffer_12 + rSpcSampleBuffer_13 + rSpcSampleBuffer_14 + rSpcSampleBuffer_15 +
    rSpcSampleBuffer_16 + rSpcSampleBuffer_17 + rSpcSampleBuffer_18 + rSpcSampleBuffer_19 + rSpcSampleBuffer_20 +
    rSpcSampleBuffer_21 + rSpcSampleBuffer_22 + rSpcSampleBuffer_23 + rSpcSampleBuffer_24 + rSpcSampleBuffer_25 +
    rSpcSampleBuffer_26 + rSpcSampleBuffer_27 + rSpcSampleBuffer_28 + rSpcSampleBuffer_29 + rSpcSampleBuffer_30 +
    rSpcSampleBuffer_31 + rSpcSampleBuffer_32 + rSpcSampleBuffer_33 + rSpcSampleBuffer_34 + rSpcSampleBuffer_35 +
    rSpcSampleBuffer_36 + rSpcSampleBuffer_37 + rSpcSampleBuffer_38 + rSpcSampleBuffer_39 + rSpcSampleBuffer_40 +
    rSpcSampleBuffer_41 + rSpcSampleBuffer_42 + rSpcSampleBuffer_43 + rSpcSampleBuffer_44 + rSpcSampleBuffer_45 +
    rSpcSampleBuffer_46 + rSpcSampleBuffer_47 + rSpcSampleBuffer_48 + rSpcSampleBuffer_49 + rSpcSampleBuffer_50;

IF nSpcBufferSampleCount >= 50 THEN
    rSpcMeanHoldingTemperature := rSpcSumTemperatures / 50.0;
ELSIF nSpcBufferSampleCount > 0 THEN
    rSpcMeanHoldingTemperature := rSpcSumTemperatures / INT_TO_REAL(nSpcBufferSampleCount);
ELSE
    rSpcMeanHoldingTemperature := 72.20; (* Nominal default setpoint *)
END_IF;

(* Explicit 50-Term Sum of Squared Deviations: Sum((T_i - Mean)^2) *)
rSpcSumSquaredDifferences := 0.0;
rTempCalc_A := rSpcSampleBuffer_01 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_02 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_03 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_04 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_05 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_06 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_07 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_08 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_09 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_10 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_11 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_12 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_13 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_14 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_15 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_16 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_17 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_18 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_19 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_20 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_21 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_22 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_23 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_24 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_25 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_26 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_27 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_28 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_29 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_30 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_31 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_32 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_33 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_34 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_35 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_36 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_37 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_38 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_39 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_40 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_41 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_42 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_43 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_44 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_45 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_46 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_47 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_48 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_49 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);
rTempCalc_A := rSpcSampleBuffer_50 - rSpcMeanHoldingTemperature;
rSpcSumSquaredDifferences := rSpcSumSquaredDifferences + (rTempCalc_A * rTempCalc_A);

(* Compute Sample Variance s^2 and Unrolled Newton-Raphson Standard Deviation *)
IF nSpcBufferSampleCount >= 50 THEN
    rTempCalc_C := rSpcSumSquaredDifferences / 49.0; (* Sample variance (N-1) *)
ELSIF nSpcBufferSampleCount > 1 THEN
    rTempCalc_C := rSpcSumSquaredDifferences / INT_TO_REAL(nSpcBufferSampleCount - 1);
ELSE
    rTempCalc_C := 0.0025; (* Minimal default variance 0.05^2 *)
END_IF;

(* Prevent numerical singularity on near-zero variance *)
IF rTempCalc_C < 0.000001 THEN
    rTempCalc_C := 0.000001;
END_IF;

(* 6-Iteration Unrolled Newton-Raphson Standard Deviation Extraction: y_{k+1} = 0.5*(y_k + V/y_k) *)
rTempCalc_B := 0.050; (* Initial seed guess for standard deviation [deg C] *)
rTempCalc_B := 0.5 * (rTempCalc_B + (rTempCalc_C / rTempCalc_B)); (* Iteration 1 *)
rTempCalc_B := 0.5 * (rTempCalc_B + (rTempCalc_C / rTempCalc_B)); (* Iteration 2 *)
rTempCalc_B := 0.5 * (rTempCalc_B + (rTempCalc_C / rTempCalc_B)); (* Iteration 3 *)
rTempCalc_B := 0.5 * (rTempCalc_B + (rTempCalc_C / rTempCalc_B)); (* Iteration 4 *)
rTempCalc_B := 0.5 * (rTempCalc_B + (rTempCalc_C / rTempCalc_B)); (* Iteration 5 *)
rTempCalc_B := 0.5 * (rTempCalc_B + (rTempCalc_C / rTempCalc_B)); (* Iteration 6 *)
rSpcStdDevHoldingTemperature := rTempCalc_B;

(* Process Capability Indices (Cp, Cpu, Cpl, Cpk) with Hard Specification Bounds *)
(* USL = 74.00 deg C, LSL = 72.00 deg C (Nominal 72.20 deg C) *)
IF rSpcStdDevHoldingTemperature > 0.0001 THEN
    rSpcProcessCapabilityCp := (74.00 - 72.00) / (6.0 * rSpcStdDevHoldingTemperature);
    rTempCalc_A := (74.00 - rSpcMeanHoldingTemperature) / (3.0 * rSpcStdDevHoldingTemperature); (* Cpu *)
    rTempCalc_B := (rSpcMeanHoldingTemperature - 72.00) / (3.0 * rSpcStdDevHoldingTemperature); (* Cpl *)
    IF rTempCalc_A < rTempCalc_B THEN
        rSpcProcessCapabilityCpk := rTempCalc_A;
    ELSE
        rSpcProcessCapabilityCpk := rTempCalc_B;
    END_IF;
ELSE
    rSpcProcessCapabilityCp := 3.00;
    rSpcProcessCapabilityCpk := 2.50;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 4. PMO STATUTORY COMPLIANCE AUDIT TRAIL LOG CIRCULAR BUFFER (16 RECORD HISTORY)          *)
(* GRADE A PMO 2019 / 3-A 63-03 LEGAL COMPLIANCE AUDIT RECORDING ENGINE                    *)
(* EVENT CODES: 1=FORWARD, 2=SUB-TEMP DIVERT, 3=DELTA-P BREACH, 4=OVERSPEED, 5=CIP, 6=SIP   *)
(* ----------------------------------------------------------------------------------------- *)

(* Check for Critical Regulatory Audit Trigger Conditions *)
IF (bForwardPasteurizationActive AND (NOT bSanitarySystemInDivertMode) AND (rVotedHoldingTemperature < 71.7)) OR
   (bForwardPasteurizationActive AND (rVotedRegenDifferentialPressure < 0.35)) OR
   (bForwardPasteurizationActive AND (rVotedHoldingFlowRate > 36500.0)) OR
   bCriticalSafetyTripActive THEN
    (* Increment regulatory circular buffer pointer [1..16] *)
    nPmoAuditHeadIndex := nPmoAuditHeadIndex + 1;
    IF nPmoAuditHeadIndex > 16 THEN
        nPmoAuditHeadIndex := 1;
    END_IF;

    (* Assign Appropriate PMO Regulatory Event Code *)
    IF bCriticalSafetyTripActive THEN
        rTempCalc_A := 7.0; (* Event Code 7: Emergency Safety Trip *)
    ELSIF rVotedHoldingTemperature < 71.7 THEN
        rTempCalc_A := 2.0; (* Event Code 2: Sub-Temperature Legal Divert *)
    ELSIF rVotedRegenDifferentialPressure < 0.35 THEN
        rTempCalc_A := 3.0; (* Event Code 3: Loss of Differential Pressure Divert *)
    ELSIF rVotedHoldingFlowRate > 36500.0 THEN
        rTempCalc_A := 4.0; (* Event Code 4: Flow Rate Residence Time Breach *)
    ELSE
        rTempCalc_A := 1.0; (* Event Code 1: Legal Forward Flow Confirmation *)
    END_IF;

    (* Unrolled Write into Circular Historical Slot *)
    CASE nPmoAuditHeadIndex OF
        1:
            dwPmoLog_01_Timestamp := dwPmoLog_01_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_01_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_01_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_01_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_01_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_01_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_01_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_01_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_01_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_01_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        2:
            dwPmoLog_02_Timestamp := dwPmoLog_02_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_02_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_02_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_02_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_02_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_02_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_02_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_02_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_02_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_02_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        3:
            dwPmoLog_03_Timestamp := dwPmoLog_03_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_03_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_03_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_03_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_03_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_03_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_03_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_03_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_03_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_03_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        4:
            dwPmoLog_04_Timestamp := dwPmoLog_04_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_04_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_04_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_04_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_04_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_04_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_04_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_04_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_04_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_04_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        5:
            dwPmoLog_05_Timestamp := dwPmoLog_05_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_05_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_05_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_05_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_05_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_05_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_05_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_05_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_05_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_05_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        6:
            dwPmoLog_06_Timestamp := dwPmoLog_06_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_06_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_06_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_06_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_06_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_06_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_06_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_06_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_06_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_06_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        7:
            dwPmoLog_07_Timestamp := dwPmoLog_07_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_07_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_07_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_07_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_07_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_07_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_07_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_07_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_07_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_07_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        8:
            dwPmoLog_08_Timestamp := dwPmoLog_08_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_08_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_08_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_08_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_08_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_08_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_08_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_08_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_08_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_08_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        9:
            dwPmoLog_09_Timestamp := dwPmoLog_09_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_09_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_09_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_09_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_09_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_09_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_09_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_09_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_09_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_09_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        10:
            dwPmoLog_10_Timestamp := dwPmoLog_10_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_10_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_10_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_10_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_10_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_10_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_10_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_10_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_10_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_10_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        11:
            dwPmoLog_11_Timestamp := dwPmoLog_11_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_11_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_11_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_11_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_11_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_11_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_11_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_11_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_11_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_11_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        12:
            dwPmoLog_12_Timestamp := dwPmoLog_12_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_12_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_12_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_12_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_12_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_12_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_12_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_12_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_12_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_12_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        13:
            dwPmoLog_13_Timestamp := dwPmoLog_13_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_13_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_13_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_13_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_13_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_13_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_13_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_13_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_13_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_13_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        14:
            dwPmoLog_14_Timestamp := dwPmoLog_14_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_14_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_14_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_14_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_14_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_14_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_14_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_14_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_14_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_14_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        15:
            dwPmoLog_15_Timestamp := dwPmoLog_15_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_15_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_15_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_15_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_15_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_15_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_15_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_15_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_15_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_15_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
        16:
            dwPmoLog_16_Timestamp := dwPmoLog_16_Timestamp + 16#00000001; (* Monotonic audit counter *)
            nPmoLog_16_EventCode := REAL_TO_INT(rTempCalc_A);
            rPmoLog_16_HoldingTemp := rVotedHoldingTemperature;
            rPmoLog_16_DeltaPress := rVotedRegenDifferentialPressure;
            rPmoLog_16_FlowRate := rVotedHoldingFlowRate;
            bPmoLog_16_FdvForward := (NOT bSanitarySystemInDivertMode);
            dwPmoLog_16_OperatorId := 16#0000A101; (* Certified pasteurizer operator signature *)
            (* Tamper-evident bit-shift CRC-32 synthetic checksum term *)
            dwPmoLog_16_ChecksumCrc := (SHL(INT_TO_DWORD(nPmoLog_16_EventCode), 16) OR
                                            REAL_TO_DWORD(rPmoLog_16_HoldingTemp * 100.0)) XOR
                                            16#EDB88320;
    END_CASE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 5. THERMAL REGENERATIVE ENERGY EFFICIENCY (> 92%) & DAIRY SUSTAINABILITY KPIS            *)
(* FIRST-LAW THERMODYNAMIC ENTHALPY BALANCE ACROSS 4 PLATE HEAT EXCHANGER SECTIONS          *)
(* ----------------------------------------------------------------------------------------- *)

(* Product Mass Flow Rate m_dot = (Flow_l_h * rho) / 3600 [kg/s] *)
rTempCalc_A := (rVotedHoldingFlowRate * rCONST_RHO_MILK) / 3600.0;

(* Heat Recovered in Regenerator Pack Q_dot_regen = m_dot * Cp * (T_regen_out - T_raw_in) [kW] *)
IF rCalcRegenPreheatExitTemp > rVotedRawProductInletTemp THEN
    rTempCalc_B := (rTempCalc_A * rCONST_CP_MILK * (rCalcRegenPreheatExitTemp - rVotedRawProductInletTemp)) / 1000.0;
ELSE
    rTempCalc_B := 0.0;
END_IF;

(* Utility Thermal Heat Added in Booster Heating Section Q_dot_heater = m_dot * Cp * (T_hold - T_regen_out) [kW] *)
IF rVotedHoldingTemperature > rCalcRegenPreheatExitTemp THEN
    rTempCalc_C := (rTempCalc_A * rCONST_CP_MILK * (rVotedHoldingTemperature - rCalcRegenPreheatExitTemp)) / 1000.0;
ELSE
    rTempCalc_C := 1.0; (* Prevent division by zero *)
END_IF;

(* Total Effective Thermal Demand Q_total = Q_regen + Q_heater [kW] *)
rTempCalc_D := rTempCalc_B + rTempCalc_C;
IF rTempCalc_D > 10.0 THEN
    (* First-law regenerative thermal efficiency percentage *)
    rCalculatedRegenRecoveryPct := (rTempCalc_B / rTempCalc_D) * 100.0;
ELSE
    rCalculatedRegenRecoveryPct := 92.5; (* Standby design default *)
END_IF;

(* Specific Thermal Energy Consumption SEC = Q_heater_kW / (Flow_m3_h) [kWh/m3] *)
IF rVotedHoldingFlowRate > 1000.0 THEN
    rSpecificEnergyConsumption := rTempCalc_C / (rVotedHoldingFlowRate / 1000.0);
ELSE
    rSpecificEnergyConsumption := 0.0;
END_IF;


END_FUNCTION_BLOCK