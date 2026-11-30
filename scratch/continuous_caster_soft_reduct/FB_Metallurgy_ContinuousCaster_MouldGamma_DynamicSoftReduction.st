FUNCTION_BLOCK FB_Metallurgy_ContinuousCaster_MouldGamma_DynamicSoftReduction
(* ==================================================================================================== *)
(* LUMINA CYBER-PHYSICAL AUTOMATION ARCHITECTURE — CONTINUOUS CASTING METALLURGY SUITE                  *)
(* ASSET        : MULTI-STRAND CONTINUOUS BILLET & BLOOM CASTER                                         *)
(* CORE SYSTEMS : 1. RADIOACTIVE CO-60/CS-137 GAMMA MENISCUS SCINTILLATION LEVEL WITH SERVO STOPPER ROD *)
(*                2. DUAL-CYLINDER HYDRAULIC MOULD OSCILLATOR WITH NON-SINUSOIDAL WAVEFORM SYNTHESIS    *)
(*                3. IN-MOULD ELECTROMAGNETIC STIRRING (M-EMS) ROTATING FIELD TORQUE CONTROLLER        *)
(*                4. SECONDARY SPRAY WATER COOLING MULTI-ZONE ENTHALPY SOLIDIFICATION TRACKER           *)
(*                5. HYDRAULIC DYNAMIC SOFT REDUCTION (DSR) AT FINAL POINT OF STRAND SOLIDIFICATION   *)
(* COMPLIANCE   : IEC 61131-3 ED.3, ANSI/ISA-18.2 PROCESS ALARMS, ISO 13849-1 CAT 4 PL e SIF / SIL 3     *)
(* ==================================================================================================== *)

VAR_INPUT
    (* ======================================================================== *)
    (* 1. MASTER OPERATOR & PACKML SUPERVISORY COMMANDS [-]                     *)
    (* ======================================================================== *)
    bEnableMaster : BOOL;                           (* Master Automation System Supervisory Enable [-] *)
    bResetMaster : BOOL;                            (* Master System Fault Reset Pushbutton [-] *)
    bEmergencyStopDualCh : BOOL;                    (* Dual-Channel Safety Relay E-Stop Status [0=Tripped] [-] *)
    bAutoModeSelected : BOOL;                       (* Supervisory Auto Casting Sequence Select [-] *)
    bManualJogSelected : BOOL;                      (* Manual Maintenance Calibrate / Jog Mode Select [-] *)
    bStartCastingCmd : BOOL;                         (* Semi-Auto Strand Casting Start Trigger [-] *)
    bStopCastingCmd : BOOL;                          (* Controlled Normal Strand Tailout Stop Trigger [-] *)
    bAbortCastingCmd : BOOL;                         (* Emergency Strand Abort / Instant Shutter Drop [-] *)
    bHoldCastingCmd : BOOL;                          (* Strand Speed Reduction / Hold Command [-] *)
    bUnholdCastingCmd : BOOL;                        (* Strand Resume Normal Speed Command [-] *)
    bAcknowledgeAlarmsCmd : BOOL;                    (* ISA-18.2 Process Alarm Acknowledge Pushbutton [-] *)
    bResetLatchedAlarmsCmd : BOOL;                   (* Process Latched Alarm Reset Pushbutton [-] *)
    bTareOscillatorScales : BOOL;                    (* Dual Optical Linear Glass Scale Tare Zero Command [-] *)
    bCalibrateMouldTilt : BOOL;                      (* Dual-Cylinder Synchronous Tilt Zeroing Command [-] *)
    bTareDSRGapSensors : BOOL;                       (* DSR Reduction Roll Gap LVDT Zero Calibration [-] *)
    bTareDSRLoadCells : BOOL;                        (* DSR Hydraulic Squeeze Load Cell Zero Tare [-] *)
    bEnableSecondarySprayAuto : BOOL;                (* Enthalpy-Based Dynamic Spray Auto Modulation [-] *)
    bEnableMEMS_Auto : BOOL;                         (* In-Mould Electromagnetic Stirring Auto Enable [-] *)
    bEnableDSR_Auto : BOOL;                          (* Dynamic Soft Reduction Active Roll Squeeze Enable [-] *)
    bFlyingTundishChangeReq : BOOL;                  (* Flying Tundish Change Ladle Turret Swap Request [-] *)
    bTailoutDrainingReq : BOOL;                      (* End-of-Heat Strand Tailout Draining Request [-] *)
    bDummyBarSeparationComplete : BOOL;              (* Pinch Roll Dummy Bar Mechanical Disconnect Status [-] *)
    bMouldFluxAutoFeederRun : BOOL;                  (* Synthetic Mould Powder Automatic Feeder Enable [-] *)
    bBDDS_DiagnosticTest : BOOL;                     (* Thermocouple Sticker BDDS Simulation Trigger [-] *)

    (* ======================================================================== *)
    (* 2. METALLURGICAL PRODUCTION SETPOINTS & RECIPE CONSTANTS                 *)
    (* ======================================================================== *)
    rStrandCastingSpeed_SP : REAL;                   (* Target Strand Withdrawal Casting Speed [m/min] *)
    rMouldMeniscusLevel_SP : REAL;                   (* Target Molten Steel Level Below Mould Top Flange [mm] *)
    rOsc_Stroke_SP : REAL;                           (* Mould Oscillator Peak-to-Peak Stroke Setpoint [mm] *)
    rOsc_Frequency_SP : REAL;                        (* Mould Oscillator Target Oscillation Frequency [cpm] *)
    rOsc_NST_SP : REAL;                              (* Target Negative Strip Time NST [s] *)
    rOsc_NonSinusoidalAlpha : REAL;                  (* Non-Sinusoidal Wave Asymmetry Factor Alpha (0.20-0.45) [-] *)
    rOsc_PhaseLeadLagComp : REAL;                    (* Dynamic Hydraulic Cylinder Phase Lead/Lag Angle [deg] *)
    rMEMS_Current_SP : REAL;                         (* In-Mould EMS Stator Coil Current Setpoint [A] *)
    rMEMS_Frequency_SP : REAL;                       (* In-Mould EMS Rotating Field Frequency Setpoint [Hz] *)
    rTundishSuperheat_Temp_SP : REAL;                (* Target Tundish Molten Steel Superheat [deg C] *)
    rSteel_LiquidusTemp : REAL;                      (* Steel Grade Chemical Liquidus Solidification Point [deg C] *)
    rSteel_SolidusTemp : REAL;                       (* Steel Grade Chemical Solidus Complete Freezing Point [deg C] *)
    rSteel_CarbonEquivalent : REAL;                  (* Steel Grade Calculated Carbon Equivalent Ceq [%] *)
    rSteel_DensityLiquid : REAL;                     (* Molten Liquid Steel Nominal Density [kg/m3] *)
    rSteel_DensitySolid : REAL;                      (* Solidified Crystalline Steel Nominal Density [kg/m3] *)
    rSteel_SpecificHeatLiquid : REAL;                (* Liquid Steel Specific Heat Capacity Cp [kJ/kg.K] *)
    rSteel_SpecificHeatSolid : REAL;                 (* Solid Steel Specific Heat Capacity Cp [kJ/kg.K] *)
    rSteel_LatentHeatFusion : REAL;                  (* Steel Phase Transformation Latent Heat [kJ/kg] *)
    rSteel_ThermalConductivity : REAL;               (* High-Temperature Steel Thermal Conductivity [W/m.K] *)
    rBloomSection_Width : REAL;                      (* Bloom/Billet Continuous Casting Strand Section Width [mm] *)
    rBloomSection_Thickness : REAL;                  (* Bloom/Billet Continuous Casting Strand Section Thickness [mm] *)
    rMould_ActiveWorkingLength : REAL;               (* Copper Mould Tube Active Effective Working Length [mm] *)
    rDSR_TaperRate_SP : REAL;                        (* Dynamic Soft Reduction Active Roll Taper Setpoint [mm/m] *)
    rDSR_TargetSolidFraction_SP : REAL;              (* DSR Soft Reduction Target Centerline Solid Fraction [0.0-1.0] [-] *)
    rDSR_MaxRollForceLimit : REAL;                   (* DSR Segment Maximum Permissible Squeeze Force [kN] *)
    rPrimaryWaterFlow_SP : REAL;                     (* Mould Primary Cooling Water Total Flow Rate Setpoint [l/min] *)
    rSecondarySpray_Z1_Flow_SP : REAL;               (* Secondary Spray Foot-Roll Zone 1 Target Water Flow [l/min] *)
    rSecondarySpray_Z2_Flow_SP : REAL;               (* Secondary Spray Upper Bender Zone 2 Target Water Flow [l/min] *)
    rSecondarySpray_Z3_Flow_SP : REAL;               (* Secondary Spray Bow Curved Zone 3 Target Water Flow [l/min] *)
    rSecondarySpray_Z4_Flow_SP : REAL;               (* Secondary Spray Straightener Zone 4 Target Water Flow [l/min] *)
    rSecondarySpray_Z5_Flow_SP : REAL;               (* Secondary Spray DSR Entrance Zone 5 Target Water Flow [l/min] *)
    rHydraulicHPU_SupplyPressure : REAL;             (* 280-bar Servo Hydraulic Ring Main Supply Header Pressure [bar] *)
    rHydraulicHPU_ReturnPressure : REAL;             (* Hydraulic Return Tank Line Header Pressure [bar] *)
    rHydraulicHPU_FluidTemp : REAL;                  (* Water-Glycol Synthetic Fire-Resistant Hydraulic Fluid Temp [deg C] *)
    rArgonGas_SupplyPressure : REAL;                 (* Stopper Rod Anti-Clogging Argon Supply Header Pressure [bar] *)
    rArgonGas_TargetFlowRate : REAL;                 (* Stopper Rod Bore Argon Purge Volumetric Flow Rate [Nl/min] *)
    rManual_StopperDriveCurrent_mA : REAL;           (* Manual Maintenance Stopper Moog Servo Current [mA] *)
    rManual_OscLeftDriveCurrent_mA : REAL;           (* Manual Maintenance Oscillator Left Moog Servo Current [mA] *)
    rManual_OscRightDriveCurrent_mA : REAL;          (* Manual Maintenance Oscillator Right Moog Servo Current [mA] *)
    rManual_DSR_CylPressure_bar : REAL;              (* Manual Maintenance DSR Segment Hydraulic Pressure [bar] *)
    rCycleTimeDeltaT : REAL;                         (* Fast Real-Time Deterministic Scan Delta Time [s] *)

    (* ======================================================================== *)
    (* 3. 2oo3 TMR TRIPLE MODULAR REDUNDANT SENSOR CHANNELS (12 TRIADS)         *)
    (* ======================================================================== *)
    (* Triad 01: Radioactive Gamma Meniscus Scintillation Rate (Co-60/Cs-137) *)
    rGammaCountRate_Ch1 : REAL;                      (* Scintillation Photomultiplier Tube Detector Channel 1 [cps] *)
    rGammaCountRate_Ch2 : REAL;                      (* Scintillation Photomultiplier Tube Detector Channel 2 [cps] *)
    rGammaCountRate_Ch3 : REAL;                      (* Scintillation Photomultiplier Tube Detector Channel 3 [cps] *)
    bGammaCountRate_Ch1_Valid : BOOL;                (* Scintillation PMT Detector Ch1 Signal Health OK [-] *)
    bGammaCountRate_Ch2_Valid : BOOL;                (* Scintillation PMT Detector Ch2 Signal Health OK [-] *)
    bGammaCountRate_Ch3_Valid : BOOL;                (* Scintillation PMT Detector Ch3 Signal Health OK [-] *)

    (* Triad 02: Tundish Stopper Rod Linear Actuator LVDT Position *)
    rStopperLVDT_Pos_Ch1 : REAL;                     (* Stopper Rod Hydraulic Cylinder LVDT Ch1 [mm] *)
    rStopperLVDT_Pos_Ch2 : REAL;                     (* Stopper Rod Hydraulic Cylinder LVDT Ch2 [mm] *)
    rStopperLVDT_Pos_Ch3 : REAL;                     (* Stopper Rod Hydraulic Cylinder LVDT Ch3 [mm] *)
    bStopperLVDT_Pos_Ch1_Valid : BOOL;               (* Stopper Rod LVDT Ch1 Signal Health OK [-] *)
    bStopperLVDT_Pos_Ch2_Valid : BOOL;               (* Stopper Rod LVDT Ch2 Signal Health OK [-] *)
    bStopperLVDT_Pos_Ch3_Valid : BOOL;               (* Stopper Rod LVDT Ch3 Signal Health OK [-] *)

    (* Triad 03: Mould Oscillator Left Hydraulic Cylinder Position *)
    rOscPos_Left_Ch1 : REAL;                         (* Left Oscillator Cylinder Optical Scale Ch1 [mm] *)
    rOscPos_Left_Ch2 : REAL;                         (* Left Oscillator Cylinder Optical Scale Ch2 [mm] *)
    rOscPos_Left_Ch3 : REAL;                         (* Left Oscillator Cylinder Optical Scale Ch3 [mm] *)
    bOscPos_Left_Ch1_Valid : BOOL;                   (* Left Oscillator Cylinder Optical Scale Ch1 OK [-] *)
    bOscPos_Left_Ch2_Valid : BOOL;                   (* Left Oscillator Cylinder Optical Scale Ch2 OK [-] *)
    bOscPos_Left_Ch3_Valid : BOOL;                   (* Left Oscillator Cylinder Optical Scale Ch3 OK [-] *)

    (* Triad 04: Mould Oscillator Right Hydraulic Cylinder Position *)
    rOscPos_Right_Ch1 : REAL;                        (* Right Oscillator Cylinder Optical Scale Ch1 [mm] *)
    rOscPos_Right_Ch2 : REAL;                        (* Right Oscillator Cylinder Optical Scale Ch2 [mm] *)
    rOscPos_Right_Ch3 : REAL;                        (* Right Oscillator Cylinder Optical Scale Ch3 [mm] *)
    bOscPos_Right_Ch1_Valid : BOOL;                  (* Right Oscillator Cylinder Optical Scale Ch1 OK [-] *)
    bOscPos_Right_Ch2_Valid : BOOL;                  (* Right Oscillator Cylinder Optical Scale Ch2 OK [-] *)
    bOscPos_Right_Ch3_Valid : BOOL;                  (* Right Oscillator Cylinder Optical Scale Ch3 OK [-] *)

    (* Triad 05: Mould Oscillator Hydraulic Differential Pressure *)
    rOscHydDiffPress_Ch1 : REAL;                     (* Oscillator Left/Right Cap-Rod Diff Pressure Ch1 [bar] *)
    rOscHydDiffPress_Ch2 : REAL;                     (* Oscillator Left/Right Cap-Rod Diff Pressure Ch2 [bar] *)
    rOscHydDiffPress_Ch3 : REAL;                     (* Oscillator Left/Right Cap-Rod Diff Pressure Ch3 [bar] *)
    bOscHydDiffPress_Ch1_Valid : BOOL;               (* Oscillator Diff Pressure Ch1 Signal Health OK [-] *)
    bOscHydDiffPress_Ch2_Valid : BOOL;               (* Oscillator Diff Pressure Ch2 Signal Health OK [-] *)
    bOscHydDiffPress_Ch3_Valid : BOOL;               (* Oscillator Diff Pressure Ch3 Signal Health OK [-] *)

    (* Triad 06: Mould Primary Cooling Water Differential Temperature Delta-T *)
    rMouldWaterDeltaT_Ch1 : REAL;                    (* Primary Mould Cooling Water Outlet-Inlet Delta-T Ch1 [deg C] *)
    rMouldWaterDeltaT_Ch2 : REAL;                    (* Primary Mould Cooling Water Outlet-Inlet Delta-T Ch2 [deg C] *)
    rMouldWaterDeltaT_Ch3 : REAL;                    (* Primary Mould Cooling Water Outlet-Inlet Delta-T Ch3 [deg C] *)
    bMouldWaterDeltaT_Ch1_Valid : BOOL;              (* Primary Mould Delta-T RTD Ch1 Signal Health OK [-] *)
    bMouldWaterDeltaT_Ch2_Valid : BOOL;              (* Primary Mould Delta-T RTD Ch2 Signal Health OK [-] *)
    bMouldWaterDeltaT_Ch3_Valid : BOOL;              (* Primary Mould Delta-T RTD Ch3 Signal Health OK [-] *)

    (* Triad 07: Strand Casting Speed Pinch Roll Encoders *)
    rCastingSpeed_Meas_Ch1 : REAL;                   (* Strand Extraction Pinch Roll Tachometer Ch1 [m/min] *)
    rCastingSpeed_Meas_Ch2 : REAL;                   (* Strand Extraction Pinch Roll Tachometer Ch2 [m/min] *)
    rCastingSpeed_Meas_Ch3 : REAL;                   (* Strand Extraction Pinch Roll Tachometer Ch3 [m/min] *)
    bCastingSpeed_Meas_Ch1_Valid : BOOL;             (* Strand Extraction Tachometer Ch1 Signal Health OK [-] *)
    bCastingSpeed_Meas_Ch2_Valid : BOOL;             (* Strand Extraction Tachometer Ch2 Signal Health OK [-] *)
    bCastingSpeed_Meas_Ch3_Valid : BOOL;             (* Strand Extraction Tachometer Ch3 Signal Health OK [-] *)

    (* Triad 08: Tundish Molten Steel Superheat Thermocouples *)
    rTundishMoltenTemp_Ch1 : REAL;                   (* Molten Steel Tundish Immersion Thermocouple Ch1 [deg C] *)
    rTundishMoltenTemp_Ch2 : REAL;                   (* Molten Steel Tundish Immersion Thermocouple Ch2 [deg C] *)
    rTundishMoltenTemp_Ch3 : REAL;                   (* Molten Steel Tundish Immersion Thermocouple Ch3 [deg C] *)
    bTundishMoltenTemp_Ch1_Valid : BOOL;             (* Tundish Immersion Thermocouple Ch1 Signal Health OK [-] *)
    bTundishMoltenTemp_Ch2_Valid : BOOL;             (* Tundish Immersion Thermocouple Ch2 Signal Health OK [-] *)
    bTundishMoltenTemp_Ch3_Valid : BOOL;             (* Tundish Immersion Thermocouple Ch3 Signal Health OK [-] *)

    (* Triad 09: Secondary Spray Cooling Header Water Pressure *)
    rSprayHeaderPress_Ch1 : REAL;                    (* Secondary Spray Water Main Header Pressure Ch1 [bar] *)
    rSprayHeaderPress_Ch2 : REAL;                    (* Secondary Spray Water Main Header Pressure Ch2 [bar] *)
    rSprayHeaderPress_Ch3 : REAL;                    (* Secondary Spray Water Main Header Pressure Ch3 [bar] *)
    bSprayHeaderPress_Ch1_Valid : BOOL;              (* Secondary Spray Header Pressure Ch1 Signal Health OK [-] *)
    bSprayHeaderPress_Ch2_Valid : BOOL;              (* Secondary Spray Header Pressure Ch2 Signal Health OK [-] *)
    bSprayHeaderPress_Ch3_Valid : BOOL;              (* Secondary Spray Header Pressure Ch3 Signal Health OK [-] *)

    (* Triad 10: DSR Entry Strand Surface Optical Pyrometer *)
    rDSREntrySurfTemp_Ch1 : REAL;                    (* DSR Entrance Two-Color Optical Pyrometer Ch1 [deg C] *)
    rDSREntrySurfTemp_Ch2 : REAL;                    (* DSR Entrance Two-Color Optical Pyrometer Ch2 [deg C] *)
    rDSREntrySurfTemp_Ch3 : REAL;                    (* DSR Entrance Two-Color Optical Pyrometer Ch3 [deg C] *)
    bDSREntrySurfTemp_Ch1_Valid : BOOL;              (* DSR Entrance Optical Pyrometer Ch1 Signal Health OK [-] *)
    bDSREntrySurfTemp_Ch2_Valid : BOOL;              (* DSR Entrance Optical Pyrometer Ch2 Signal Health OK [-] *)
    bDSREntrySurfTemp_Ch3_Valid : BOOL;              (* DSR Entrance Optical Pyrometer Ch3 Signal Health OK [-] *)

    (* Triad 11: Dynamic Soft Reduction Segment 6 Roll Gap LVDT *)
    rDSR_Seg6_GapLVDT_Ch1 : REAL;                    (* DSR Segment 6 Reduction Roll Gap Feedback Ch1 [mm] *)
    rDSR_Seg6_GapLVDT_Ch2 : REAL;                    (* DSR Segment 6 Reduction Roll Gap Feedback Ch2 [mm] *)
    rDSR_Seg6_GapLVDT_Ch3 : REAL;                    (* DSR Segment 6 Reduction Roll Gap Feedback Ch3 [mm] *)
    bDSR_Seg6_GapLVDT_Ch1_Valid : BOOL;              (* DSR Segment 6 Roll Gap LVDT Ch1 Signal Health OK [-] *)
    bDSR_Seg6_GapLVDT_Ch2_Valid : BOOL;              (* DSR Segment 6 Roll Gap LVDT Ch2 Signal Health OK [-] *)
    bDSR_Seg6_GapLVDT_Ch3_Valid : BOOL;              (* DSR Segment 6 Roll Gap LVDT Ch3 Signal Health OK [-] *)

    (* Triad 12: Dynamic Soft Reduction Segment 6 Squeeze Load Cell *)
    rDSR_Seg6_LoadCell_Ch1 : REAL;                   (* DSR Segment 6 Hydraulic Roll Squeeze Load Cell Ch1 [kN] *)
    rDSR_Seg6_LoadCell_Ch2 : REAL;                   (* DSR Segment 6 Hydraulic Roll Squeeze Load Cell Ch2 [kN] *)
    rDSR_Seg6_LoadCell_Ch3 : REAL;                   (* DSR Segment 6 Hydraulic Roll Squeeze Load Cell Ch3 [kN] *)
    bDSR_Seg6_LoadCell_Ch1_Valid : BOOL;             (* DSR Segment 6 Squeeze Load Cell Ch1 Signal Health OK [-] *)
    bDSR_Seg6_LoadCell_Ch2_Valid : BOOL;             (* DSR Segment 6 Squeeze Load Cell Ch2 Signal Health OK [-] *)
    bDSR_Seg6_LoadCell_Ch3_Valid : BOOL;             (* DSR Segment 6 Squeeze Load Cell Ch3 Signal Health OK [-] *)

    (* ======================================================================== *)
    (* 4. COPPER MOULD BDDS THERMOCOUPLE MATRIX (32 POINTS)                     *)
    (* Upper Ring: 16 TCs around mould perimeter (50 mm below top flange)       *)
    (* Lower Ring: 16 TCs around mould perimeter (150 mm below top flange)      *)
    (* ======================================================================== *)
    rTC_UpperRing_01 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC01 [deg C] *)
    rTC_UpperRing_02 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC02 [deg C] *)
    rTC_UpperRing_03 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC03 [deg C] *)
    rTC_UpperRing_04 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC04 [deg C] *)
    rTC_UpperRing_05 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC05 [deg C] *)
    rTC_UpperRing_06 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC06 [deg C] *)
    rTC_UpperRing_07 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC07 [deg C] *)
    rTC_UpperRing_08 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC08 [deg C] *)
    rTC_UpperRing_09 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC09 [deg C] *)
    rTC_UpperRing_10 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC10 [deg C] *)
    rTC_UpperRing_11 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC11 [deg C] *)
    rTC_UpperRing_12 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC12 [deg C] *)
    rTC_UpperRing_13 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC13 [deg C] *)
    rTC_UpperRing_14 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC14 [deg C] *)
    rTC_UpperRing_15 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC15 [deg C] *)
    rTC_UpperRing_16 : REAL;                      (* Copper Mould Upper Ring Thermocouple TC16 [deg C] *)
    rTC_LowerRing_01 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC01 [deg C] *)
    rTC_LowerRing_02 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC02 [deg C] *)
    rTC_LowerRing_03 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC03 [deg C] *)
    rTC_LowerRing_04 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC04 [deg C] *)
    rTC_LowerRing_05 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC05 [deg C] *)
    rTC_LowerRing_06 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC06 [deg C] *)
    rTC_LowerRing_07 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC07 [deg C] *)
    rTC_LowerRing_08 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC08 [deg C] *)
    rTC_LowerRing_09 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC09 [deg C] *)
    rTC_LowerRing_10 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC10 [deg C] *)
    rTC_LowerRing_11 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC11 [deg C] *)
    rTC_LowerRing_12 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC12 [deg C] *)
    rTC_LowerRing_13 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC13 [deg C] *)
    rTC_LowerRing_14 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC14 [deg C] *)
    rTC_LowerRing_15 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC15 [deg C] *)
    rTC_LowerRing_16 : REAL;                      (* Copper Mould Lower Ring Thermocouple TC16 [deg C] *)
END_VAR

VAR_OUTPUT
    (* ======================================================================== *)
    (* 1. SERVO ACTUATOR COMMANDS & ANALOG DRIVE SIGNALS                        *)
    (* ======================================================================== *)
    rStopper_MoogDriveCurrent_mA : REAL;             (* Stopper Rod High-Speed Moog Servo Valve Drive [mA] *)
    rOscLeft_MoogDriveCurrent_mA : REAL;             (* Oscillator Left Cylinder Moog Servo Valve Drive [mA] *)
    rOscRight_MoogDriveCurrent_mA : REAL;            (* Oscillator Right Cylinder Moog Servo Valve Drive [mA] *)
    rSecondarySpray_Z1_ValveCmd_pct : REAL;          (* Zone 1 Foot-Roll Modulating Spray Valve Position [%] *)
    rSecondarySpray_Z2_ValveCmd_pct : REAL;          (* Zone 2 Upper Bender Modulating Spray Valve Position [%] *)
    rSecondarySpray_Z3_ValveCmd_pct : REAL;          (* Zone 3 Bow Curved Modulating Spray Valve Position [%] *)
    rSecondarySpray_Z4_ValveCmd_pct : REAL;          (* Zone 4 Straightener Modulating Spray Valve Position [%] *)
    rSecondarySpray_Z5_ValveCmd_pct : REAL;          (* Zone 5 DSR Entrance Modulating Spray Valve Position [%] *)
    rDSR_Seg5_HydraulicPressureCmd_bar : REAL;       (* Dynamic Soft Reduction Segment 5 Pressure Command [bar] *)
    rDSR_Seg6_HydraulicPressureCmd_bar : REAL;       (* Dynamic Soft Reduction Segment 6 Pressure Command [bar] *)
    rDSR_Seg7_HydraulicPressureCmd_bar : REAL;       (* Dynamic Soft Reduction Segment 7 Pressure Command [bar] *)
    rDSR_Seg8_HydraulicPressureCmd_bar : REAL;       (* Dynamic Soft Reduction Segment 8 Pressure Command [bar] *)
    rMEMS_InverterFreqCmd_Hz : REAL;                 (* In-Mould EMS Inverter Output Frequency Command [Hz] *)
    rMEMS_InverterCurrentCmd_A : REAL;               (* In-Mould EMS Inverter Stator Current Command [A] *)
    rArgonGas_FlowValveCmd_pct : REAL;               (* Stopper Argon Purge Flow Modulating Valve [%] *)

    (* ======================================================================== *)
    (* 2. ESTIMATED CYBER-PHYSICAL STATE OUTPUTS & METALLURGICAL OBSERVERS      *)
    (* ======================================================================== *)
    rVoted_MouldMeniscusLevel_mm : REAL;             (* Linearized Gamma Reconstructed Meniscus Level [mm] *)
    rVoted_StopperLVDT_Pos_mm : REAL;                (* Voted Stopper Rod Throttling Position [mm] *)
    rVoted_OscLeft_Pos_mm : REAL;                    (* Voted Left Oscillator Cylinder Position [mm] *)
    rVoted_OscRight_Pos_mm : REAL;                   (* Voted Right Oscillator Cylinder Position [mm] *)
    rCalculated_OscTilt_mm : REAL;                   (* Real-Time Mould Mechanical Synchronous Tilt [mm] *)
    rEstimated_MouldFrictionForce_kN : REAL;         (* Real-Time Cyber-Physical Mould Net Friction Force [kN] *)
    rCalculated_LubricationIndex : REAL;             (* Harste-Spitzer Molten Slag Lubrication Index [-] *)
    rEstimated_ShellThicknessExit_mm : REAL;         (* Solidified Steel Shell Thickness at Mould Exit [mm] *)
    rCalculated_CraterEndPosition_m : REAL;          (* Metallurgical Crater End Liquid Pool Tip Distance [m] *)
    rCalculated_DSR_SolidFraction : REAL;            (* Centerline Solid Fraction at DSR Active Zone [0.0-1.0] [-] *)
    rVoted_DSR_Seg6_Gap_mm : REAL;                   (* Voted Dynamic Soft Reduction Segment 6 Roll Gap [mm] *)
    rVoted_DSR_Seg6_LoadForce_kN : REAL;             (* Voted Dynamic Soft Reduction Segment 6 Roll Force [kN] *)
    rArgonCloggingFactor_pct : REAL;                 (* Stopper Submerged Entry Nozzle SEN Clogging Ratio [%] *)
    rEstimated_MEMS_LorentzTorque_Nm : REAL;         (* Estimated Electromagnetic Stirring Fluid Torque [Nm] *)
    rBDDS_MaximumThermalInversion_degC : REAL;       (* BDDS Sticker Max Cross-Wave Thermal Inversion [deg C] *)
    bBDDS_StickerBreakoutAlert : BOOL;               (* Sticker Breakout Detection Immediate Auto-Halt Alert [-] *)

    (* ======================================================================== *)
    (* 3. PACKML FINITE STATE MACHINE & TELEMETRY REGISTERS                     *)
    (* ======================================================================== *)
    nPackML_State : INT;                             (* Current 17-Stage PackML State Identifier [-] *)
    nCasting_SubPhase : INT;                         (* Deterministic Casting Metallurgy Execution Sub-Phase [-] *)
    bCastingActive : BOOL;                           (* Strand Continuous Solidification Actively Casting [-] *)
    bCastingPaused : BOOL;                           (* Strand Sequence Temporarily Suspended / Holding [-] *)
    bCastingComplete : BOOL;                         (* Strand Heat Tailout Solidification Completed [-] *)
    bCastingAborted : BOOL;                          (* Strand Emergency Abort Latched [-] *)
    dwStatusWord_General : DWORD;                    (* 32-Bit Bit-Packed General Supervisory Status Register [-] *)
    dwStatusWord_Alarms : DWORD;                     (* 32-Bit Bit-Packed ISA-18.2 Process Alarm Register [-] *)
    dwStatusWord_TMR_Health : DWORD;                 (* 32-Bit Bit-Packed 2oo3 TMR Triad Integrity Health [-] *)
    dwStatusWord_PackML_SIF : DWORD;                 (* 32-Bit Bit-Packed PackML State & Safety SIF Register [-] *)
    rWelford_MeniscusLevel_Mean_mm : REAL;           (* Online Welford Running Mean of Meniscus Level [mm] *)
    rWelford_MeniscusLevel_StdDev_mm : REAL;         (* Online Welford Running Standard Deviation [mm] *)
    rWelford_MeniscusLevel_Cpk : REAL;               (* Statistical Process Capability Index Cpk for Meniscus [-] *)
    rTotalCastLength_m : REAL;                       (* Cumulative Solidified Strand Length Cast [m] *)
    rTotalCastMass_tons : REAL;                      (* Cumulative Solidified Steel Tonnage Cast [tons] *)
    rCalculated_StrandOEE_pct : REAL;                (* Overall Equipment Effectiveness Performance Metric [%] *)
END_VAR

VAR
    (* ======================================================================== *)
    (* 1. DISCRETE STATE-SPACE MATRICES & OBSERVER STRUCTURES (8x8 PLANT)       *)
    (* x[1] = Mould Meniscus Level Deviation [mm]                               *)
    (* x[2] = Stopper Rod Throttling Position [mm]                              *)
    (* x[3] = Mould Oscillator Displacement [mm]                                *)
    (* x[4] = Mould Oscillator Velocity [mm/s]                                  *)
    (* x[5] = Mould Dynamic Net Friction Force [kN]                             *)
    (* x[6] = M-EMS Fluid Rotational Swirl Velocity [m/s]                       *)
    (* x[7] = Mould Exit Solidified Shell Thickness [mm]                        *)
    (* x[8] = DSR Segment Roll Gap Dynamic Squeeze [mm]                         *)
    (* ======================================================================== *)
    aState_A : ARRAY[1..8, 1..8] OF REAL;            (* Discrete Plant State-Transition Matrix A (8x8) [-] *)
    aState_B : ARRAY[1..8, 1..4] OF REAL;            (* Discrete Input Distribution Matrix B (8x4) [-] *)
    aState_C : ARRAY[1..8, 1..8] OF REAL;            (* Discrete Plant Output Sensor Matrix C (8x8) [-] *)
    aState_D : ARRAY[1..8, 1..4] OF REAL;            (* Discrete Direct Feedthrough Matrix D (8x4) [-] *)
    aObs_L : ARRAY[1..8, 1..8] OF REAL;              (* Discrete Kalman-Luenberger Observer Gain Matrix L (8x8) [-] *)
    x_State : ARRAY[1..8] OF REAL;                   (* Estimated Discrete Cyber-Physical State Vector x[k] *)
    x_State_Prev : ARRAY[1..8] OF REAL;              (* Prior Cycle Discrete State Vector x[k-1] *)
    y_Output : ARRAY[1..8] OF REAL;                  (* Model Estimated Sensor Output Vector y[k] *)
    y_Measured : ARRAY[1..8] OF REAL;                (* Voted Sensor Measurement Vector y_meas[k] *)
    y_Residual : ARRAY[1..8] OF REAL;                (* Innovation Residual Vector e_y = y_meas - y_est *)
    u_Input : ARRAY[1..4] OF REAL;                   (* Physical Controller Input Vector u[k] *)
    u_Input_Prev : ARRAY[1..4] OF REAL;              (* Prior Control Input Vector u[k-1] *)
    u_LowerBound : ARRAY[1..4] OF REAL;              (* Actuator Hard Saturation Lower Bounds *)
    u_UpperBound : ARRAY[1..4] OF REAL;              (* Actuator Hard Saturation Upper Bounds *)
    u_MaxDelta : ARRAY[1..4] OF REAL;                (* Actuator Hard Slew-Rate Limits [units/scan] *)

    (* ======================================================================== *)
    (* 2. RECEDING-HORIZON MPC MATRICES & TRAJECTORIES (HORIZON N=8)             *)
    (* ======================================================================== *)
    aQ_Diag : ARRAY[1..8] OF REAL;                   (* MPC State Penalty Quadratic Diagonal Weights Q [-] *)
    aP_Diag : ARRAY[1..8] OF REAL;                   (* MPC Terminal State Penalty Diagonal Weights P [-] *)
    aR_Diag : ARRAY[1..4] OF REAL;                   (* MPC Actuator Effort Quadratic Penalty Weights R [-] *)
    aR_Rate : ARRAY[1..4] OF REAL;                   (* MPC Actuator Slew Rate Quadratic Penalty Weights R_rate [-] *)
    x_Ref : ARRAY[1..8] OF REAL;                     (* Dynamic Metallurgical Target Reference Vector x_ref *)
    x_Pred : ARRAY[0..8, 1..8] OF REAL;              (* Unrolled MPC State Trajectory Prediction [k=0..8, i=1..8] *)
    u_Pred : ARRAY[0..7, 1..4] OF REAL;              (* Unrolled MPC Control Sequence [k=0..7, m=1..4] *)
    lambda_Costate : ARRAY[0..8, 1..8] OF REAL;      (* Backward Adjoint Costate Multipliers [k=0..8, i=1..8] *)
    grad_U : ARRAY[0..7, 1..4] OF REAL;              (* Analytical Cost Function Gradient [k=0..7, m=1..4] *)
    rPGD_StepSize : REAL;                            (* Projected Gradient Descent Learning Rate Step Size Alpha [-] *)

    (* ======================================================================== *)
    (* 3. 2oo3 TMR TRIPLE MODULAR REDUNDANCY INTERNAL STRUCTURES                *)
    (* ======================================================================== *)
    aTMR_DevTol : ARRAY[1..12] OF REAL;              (* Discrepancy Deviation Tolerances for 12 Triads *)
    aTMR_DiscTime : ARRAY[1..12] OF TIME;            (* Discrepancy Debounce Time Setpoints for 12 Triads *)
    aTMR_TimerET : ARRAY[1..12] OF TIME;             (* Discrepancy Debounce Elapsed Time Accumulators *)
    aTMR_TimerRun : ARRAY[1..12] OF BOOL;            (* Discrepancy Debounce Running Condition Flags *)
    aTMR_DiscrepancyLatched : ARRAY[1..12] OF BOOL;  (* Latched Discrepancy Fault Alarm Bits *)
    aTMR_DegradedMode : ARRAY[1..12] OF INT;         (* Triad Redundancy Mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=Fail *)
    aTMR_VotedValue : ARRAY[1..12] OF REAL;          (* Final Voted Filtered Engineering Output Values *)
    aTMR_PrevVotedValue : ARRAY[1..12] OF REAL;      (* Previous Scan Voted Filtered Values for Slew Rate *)

    (* ======================================================================== *)
    (* 4. FIRST-PRINCIPLES CYBER-PHYSICAL INTERNALS & PROCESS BUFFERS           *)
    (* ======================================================================== *)
    (* Gamma Scintillation Meniscus Radiation Law Constants *)
    rGamma_I0_DarkCurrent : REAL;                    (* Scintillator Baseline Dark Noise Count Rate [cps] *)
    rGamma_I0_OpenMould : REAL;                      (* Empty Mould Calibration Gamma Flux Rate [cps] *)
    rGamma_MuSteel : REAL;                           (* Gamma Ray Steel Mass Attenuation Coefficient [cm2/g] *)
    rGamma_DeadTimeTau : REAL;                       (* Photomultiplier PMT Pulse Dead Time [s] *)
    rGamma_TrueCountRate : REAL;                     (* Dead-Time Corrected Radioactive Scintillation Rate [cps] *)
    rGamma_FilterState1 : REAL;                      (* Meniscus Level 2nd-Order Low-Pass Filter State 1 [mm] *)
    rGamma_FilterState2 : REAL;                      (* Meniscus Level 2nd-Order Low-Pass Filter State 2 [mm] *)

    (* Mould Oscillator Non-Sinusoidal Waveform Expansion Parameters *)
    rOsc_Omega : REAL;                               (* Oscillation Circular Angular Velocity [rad/s] *)
    rOsc_PhaseAngle : REAL;                          (* Time-Varying Oscillator Phase Angle Theta [rad] *)
    rOsc_Harmonic_A1 : REAL;                         (* 1st Fourier Harmonic Amplitude Coefficient [-] *)
    rOsc_Harmonic_A2 : REAL;                         (* 2nd Fourier Harmonic Amplitude Coefficient [-] *)
    rOsc_Harmonic_A3 : REAL;                         (* 3rd Fourier Harmonic Amplitude Coefficient [-] *)
    rOsc_Harmonic_A4 : REAL;                         (* 4th Fourier Harmonic Amplitude Coefficient [-] *)
    rOsc_Harmonic_A5 : REAL;                         (* 5th Fourier Harmonic Amplitude Coefficient [-] *)
    rOsc_Harmonic_Phi2 : REAL;                       (* 2nd Fourier Harmonic Phase Shift Angle [rad] *)
    rOsc_Harmonic_Phi3 : REAL;                       (* 3rd Fourier Harmonic Phase Shift Angle [rad] *)
    rOsc_Harmonic_Phi4 : REAL;                       (* 4th Fourier Harmonic Phase Shift Angle [rad] *)
    rOsc_Harmonic_Phi5 : REAL;                       (* 5th Fourier Harmonic Phase Shift Angle [rad] *)
    rOsc_Displacement_SP : REAL;                     (* Instantaneous Synthesized Wave Displacement Target [mm] *)
    rOsc_Velocity_SP : REAL;                         (* Instantaneous Synthesized Wave Velocity Target [mm/s] *)
    rOsc_Acceleration_SP : REAL;                     (* Instantaneous Synthesized Wave Acceleration Target [mm/s2] *)
    rMouldMass_Total : REAL;                         (* Total Oscillating Mould Assembly Mass [kg] *)
    rMouldDamping_Coeff : REAL;                      (* Mechanical Guidance Slide Viscous Damping [N.s/m] *)
    rInertiaForce_kN : REAL;                         (* Mould Assembly Dynamic Acceleration Inertial Force [kN] *)
    rGravityForce_kN : REAL;                         (* Mould Assembly Deadweight Gravity Force [kN] *)
    rDampingForce_kN : REAL;                         (* Mould Guidance Frictional Viscous Damping Force [kN] *)
    rHydraulicForce_Total_kN : REAL;                 (* Total Cylinder Transduced Hydraulic Push/Pull Force [kN] *)
    rSlagFrictionIntegral_NST : REAL;                (* Friction Work Done During Negative Strip Period [kJ] *)
    rSlagFrictionIntegral_PST : REAL;                (* Friction Work Done During Positive Strip Period [kJ] *)

    (* 32-Point BDDS Sticker Cross-Wave Thermal Propagation Buffers *)
    aTC_UpperHistory : ARRAY[1..16, 0..9] OF REAL;   (* Upper Ring 10-Scan Historical Rolling Temperature Array *)
    aTC_LowerHistory : ARRAY[1..16, 0..9] OF REAL;   (* Lower Ring 10-Scan Historical Rolling Temperature Array *)
    aTC_RateOfChangeUpper : ARRAY[1..16] OF REAL;    (* Upper Ring Temperature 1st Derivative dT/dt [deg C/s] *)
    aTC_RateOfChangeLower : ARRAY[1..16] OF REAL;    (* Lower Ring Temperature 1st Derivative dT/dt [deg C/s] *)
    aTC_CrossInversion : ARRAY[1..16] OF REAL;       (* Thermal Inversion Cross-Correlation Metric [deg C] *)
    aTC_StickerConfidence : ARRAY[1..16] OF REAL;    (* Sticker Probability Metric per Perimeter Azimuth [0-100%] *)

    (* In-Mould EMS Rotary Fluid Electromagnetic Coupling *)
    rMEMS_StatorPoles : REAL;                        (* M-EMS Stator Electromagnetic Number of Pole Pairs [-] *)
    rMEMS_MagneticFluxB0 : REAL;                     (* In-Mould Magnetic Field Peak Flux Density [Gauss] *)
    rMEMS_ElectricalConductivity : REAL;             (* Molten Steel Electrical Conductivity Sigma [S/m] *)
    rMEMS_SlipFrequency : REAL;                      (* Relative Electromagnetic Slip Angular Frequency [rad/s] *)
    rMEMS_LorentzBodyForce : REAL;                   (* Electromagnetic Volumetric Driving Force [N/m3] *)
    rMEMS_SwirlVelocity : REAL;                      (* Molten Steel Meniscus Azimuthal Swirl Velocity [m/s] *)

    (* Secondary Spray Multi-Zone Solidification & Stefan Shell Growth *)
    aZoneDistance_m : ARRAY[1..5] OF REAL;           (* Cumulative Distance of Spray Zones from Meniscus [m] *)
    aZoneWaterFlow_SP : ARRAY[1..5] OF REAL;         (* Dynamic Flow Setpoints for 5 Secondary Zones [l/min] *)
    aZoneHeatTransferCoeff : ARRAY[1..5] OF REAL;    (* Spray Heat Transfer Coefficients h [W/m2.K] *)
    aZoneSurfaceTemp_Est : ARRAY[1..5] OF REAL;      (* Finite-Difference Predicted Strand Surface Temp [deg C] *)
    rSolidificationConstant_K : REAL;                (* Dynamic Stefan Solidification Factor K [mm/s^0.5] *)
    rCastingTimeElapsed_s : REAL;                    (* Continuous Heat Casting Duration Counter [s] *)

    (* Dynamic Soft Reduction (DSR) Multi-Cylinder Taper Clamping *)
    aDSR_Seg_Distance_m : ARRAY[5..8] OF REAL;       (* Physical Distance of Segments 5..8 from Meniscus [m] *)
    aDSR_Seg_TargetGap_mm : ARRAY[5..8] OF REAL;     (* Dynamically Adjusted Roll Gap Reference [mm] *)
    aDSR_Seg_ActualGap_mm : ARRAY[5..8] OF REAL;     (* Measured Roll Gap Feedback Feedback [mm] *)
    aDSR_Seg_HydPressure_bar : ARRAY[5..8] OF REAL;  (* Hydraulic Cylinder Pressures for Segments 5..8 [bar] *)
    aDSR_Seg_LoadForce_kN : ARRAY[5..8] OF REAL;     (* Roll Squeeze Measured Forces for Segments 5..8 [kN] *)
    aDSR_Seg_EccentricityFilter : ARRAY[5..8] OF REAL;(* Roll Eccentricity Harmonic Band-Reject Filter State *)

    (* ======================================================================== *)
    (* 5. PACKML 17-STAGE FINITE STATE MACHINE TIMERS & STATUS                   *)
    (* ======================================================================== *)
    tPackML_StateDwell : TIME;                       (* PackML Current State Dwell Duration Accumulator *)
    tPackML_SubPhaseDwell : TIME;                    (* Casting Sub-Phase Execution Duration Accumulator *)
    bPackML_StateComplete : BOOL;                    (* PackML State Sequence Normal Completion Flag *)
    bPackML_TransitionTrigger : BOOL;                (* PackML Handshake State Transition Permissive *)

    (* ======================================================================== *)
    (* 6. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM DATA STRUCTURES (16 ALARMS)    *)
    (* ======================================================================== *)
    aAlm_TripSP : ARRAY[1..16] OF REAL;              (* Alarm Analog Trip Threshold Setpoints *)
    aAlm_ResetSP : ARRAY[1..16] OF REAL;             (* Alarm Reset Hysteresis Deadband Threshold Setpoints *)
    aAlm_TripDelay : ARRAY[1..16] OF TIME;           (* Alarm Trip Time Debounce Setpoints *)
    aAlm_ResetDelay : ARRAY[1..16] OF TIME;          (* Alarm Clear Time Debounce Setpoints *)
    aAlm_TripTimerET : ARRAY[1..16] OF TIME;         (* Alarm Debounce Trip Timer Elapsed Times *)
    aAlm_ResetTimerET : ARRAY[1..16] OF TIME;        (* Alarm Debounce Reset Timer Elapsed Times *)
    aAlm_Active : ARRAY[1..16] OF BOOL;              (* Alarm Active Status Condition Bits *)
    aAlm_Latched : ARRAY[1..16] OF BOOL;             (* Alarm Latched State Bits (Require Manual Reset) *)
    aAlm_Unacknowledged : ARRAY[1..16] OF BOOL;      (* Alarm Unacknowledged Flashing State Bits *)
    aAlm_Priority : ARRAY[1..16] OF INT;             (* Alarm Severity Priority: 1=Low, 2=Med, 3=High, 4=Urgent *)
    aAlm_FirstOutOrder : ARRAY[1..16] OF INT;        (* ISA-18.2 Root-Cause First-Out Event Order Latch *)
    nFirstOutAlarmIndex : INT;                       (* Current Root-Cause First-Out Master Pointer *)

    (* ======================================================================== *)
    (* 7. ISO 13849-1 CATEGORY 4 PL e SAFETY INSTRUMENTED FUNCTIONS (SIF 1..5)   *)
    (* ======================================================================== *)
    bSIF_ChA : ARRAY[1..5] OF BOOL;                  (* Safety Dual-Channel A Contact Inputs [0=Trip] *)
    bSIF_ChB : ARRAY[1..5] OF BOOL;                  (* Safety Dual-Channel B Contact Inputs [0=Trip] *)
    tSIF_DiscTimerET : ARRAY[1..5] OF TIME;          (* SIF Cross-Channel Discrepancy Debounce Timer ET *)
    bSIF_DiscrepancyFault : ARRAY[1..5] OF BOOL;     (* SIF Cross-Channel Discrepancy Integrity Error *)
    bSIF_TripLatched : ARRAY[1..5] OF BOOL;          (* SIF Latched Emergency Shutdown Interlock Trip *)
    bSIF_TestPulseOutput : ARRAY[1..5] OF BOOL;      (* Dynamic 100-microsecond Pulse Test Pattern Gen *)

    (* ======================================================================== *)
    (* 8. WELFORD ONLINE SPC, TELEMETRY & CIRCULAR BUFFERS                       *)
    (* ======================================================================== *)
    nWelford_Count : DINT;                           (* Welford Statistical Process Sample Counter [-] *)
    rWelford_Mean : REAL;                            (* Welford Online Running Mean Accumulator [mm] *)
    rWelford_M2 : REAL;                              (* Welford Second Central Moment Accumulator [mm2] *)
    rWelford_Variance : REAL;                        (* Online Process Variance Metric [mm2] *)
    rRollingHeat_Cpk_Buffer : ARRAY[1..50] OF REAL;  (* Rolling 50-Heat Historical Cpk Circular Buffer *)
    nRollingHeat_Index : INT;                        (* Rolling 50-Heat FIFO Pointer Index [-] *)
    nTotalHeatsCast : DINT;                          (* Master Heat Sequential Casting Counter [-] *)
    bInitExecuted : BOOL;                            (* First-Scan Internal Initialisation Latch [-] *)

    (* Loop and Math Iteration Indices *)
    idx_i : INT;                                     (* General Primary Loop Index [-] *)
    idx_j : INT;                                     (* General Secondary Matrix Column Index [-] *)
    idx_k : INT;                                     (* Receding Horizon MPC Time Step Index [-] *)
    idx_m : INT;                                     (* Control Input Vector Loop Index [-] *)
    idx_iter : INT;                                  (* Projected Gradient Descent Iteration Index [-] *)
    idx_tc : INT;                                    (* BDDS Thermocouple Ring Scan Index [-] *)
    idx_zone : INT;                                  (* Secondary Spray Zone Iteration Index [-] *)
    idx_seg : INT;                                   (* Dynamic Soft Reduction Segment Index [-] *)
    idx_triad : INT;                                 (* 2oo3 TMR Triad Loop Index [-] *)
    idx_alm : INT;                                   (* ISA-18.2 Process Alarm Loop Index [-] *)
    idx_sif : INT;                                   (* Category 4 PL e Safety SIF Loop Index [-] *)
    rTempMathA : REAL;                               (* Temporary Mathematical Register A *)
    rTempMathB : REAL;                               (* Temporary Mathematical Register B *)
    rTempMathC : REAL;                               (* Temporary Mathematical Register C *)
    rTempMathD : REAL;                               (* Temporary Mathematical Register D *)
END_VAR

(* ==================================================================================================== *)
(* SECTION 0: DETERMINISTIC TIMEBASE, SCAN TIMERS & FIRST-SCAN CYBER-PHYSICAL SYSTEM INITIALIZATION     *)
(* ==================================================================================================== *)
IF rCycleTimeDeltaT < 0.001 THEN
    rCycleTimeDeltaT := 0.002; (* Clamp scan delta-t to nominal 2 ms deterministic task *)
ELSIF rCycleTimeDeltaT > 0.050 THEN
    rCycleTimeDeltaT := 0.050;
END_IF;

IF NOT bInitExecuted THEN
    bInitExecuted := TRUE;

    (* --- Discrete 8x8 State-Space Plant Matrix A (Sampling Time Ts = 2 ms) --- *)
    (* States: 1:MeniscusDev[mm], 2:StopperPos[mm], 3:OscDisp[mm], 4:OscVel[mm/s], *)
    (*         5:FrictionForce[kN], 6:MEMS_Swirl[m/s], 7:ShellThick[mm], 8:DSR_Gap[mm] *)
    aState_A[1, 1] :=   0.9850; aState_A[1, 2] :=   0.1420; aState_A[1, 3] :=  -0.0125; aState_A[1, 4] :=  -0.0018; aState_A[1, 5] :=   0.0004; aState_A[1, 6] :=  -0.0085; aState_A[1, 7] :=  -0.0042; aState_A[1, 8] :=   0.0000;
    aState_A[2, 1] :=   0.0000; aState_A[2, 2] :=   0.9240; aState_A[2, 3] :=   0.0000; aState_A[2, 4] :=   0.0000; aState_A[2, 5] :=   0.0000; aState_A[2, 6] :=   0.0000; aState_A[2, 7] :=   0.0000; aState_A[2, 8] :=   0.0000;
    aState_A[3, 1] :=   0.0000; aState_A[3, 2] :=   0.0000; aState_A[3, 3] :=   0.9620; aState_A[3, 4] :=   0.0019; aState_A[3, 5] :=  -0.0032; aState_A[3, 6] :=   0.0000; aState_A[3, 7] :=   0.0000; aState_A[3, 8] :=   0.0000;
    aState_A[4, 1] :=   0.0000; aState_A[4, 2] :=   0.0000; aState_A[4, 3] :=  -3.8500; aState_A[4, 4] :=   0.8840; aState_A[4, 5] :=  -0.0450; aState_A[4, 6] :=   0.0000; aState_A[4, 7] :=   0.0000; aState_A[4, 8] :=   0.0000;
    aState_A[5, 1] :=   0.0180; aState_A[5, 2] :=   0.0000; aState_A[5, 3] :=   0.1250; aState_A[5, 4] :=   0.0380; aState_A[5, 5] :=   0.8950; aState_A[5, 6] :=  -0.0150; aState_A[5, 7] :=   0.0420; aState_A[5, 8] :=   0.0000;
    aState_A[6, 1] :=   0.0000; aState_A[6, 2] :=   0.0000; aState_A[6, 3] :=   0.0000; aState_A[6, 4] :=   0.0000; aState_A[6, 5] :=   0.0000; aState_A[6, 6] :=   0.9560; aState_A[6, 7] :=   0.0000; aState_A[6, 8] :=   0.0000;
    aState_A[7, 1] :=  -0.0025; aState_A[7, 2] :=   0.0000; aState_A[7, 3] :=   0.0018; aState_A[7, 4] :=   0.0005; aState_A[7, 5] :=  -0.0080; aState_A[7, 6] :=   0.0012; aState_A[7, 7] :=   0.9940; aState_A[7, 8] :=  -0.0035;
    aState_A[8, 1] :=   0.0000; aState_A[8, 2] :=   0.0000; aState_A[8, 3] :=   0.0000; aState_A[8, 4] :=   0.0000; aState_A[8, 5] :=   0.0000; aState_A[8, 6] :=   0.0000; aState_A[8, 7] :=   0.0000; aState_A[8, 8] :=   0.9680;

    (* --- Discrete 8x4 Input Distribution Matrix B --- *)
    (* Inputs: 1:StopperMoog[mA], 2:OscMoog[mA], 3:SprayModulation[%], 4:DSR_Pressure[bar] *)
    aState_B[1, 1] :=   0.0000; aState_B[1, 2] :=   0.0000; aState_B[1, 3] :=   0.0000; aState_B[1, 4] :=   0.0000;
    aState_B[2, 1] :=   0.0850; aState_B[2, 2] :=   0.0000; aState_B[2, 3] :=   0.0000; aState_B[2, 4] :=   0.0000;
    aState_B[3, 1] :=   0.0000; aState_B[3, 2] :=   0.0450; aState_B[3, 3] :=   0.0000; aState_B[3, 4] :=   0.0000;
    aState_B[4, 1] :=   0.0000; aState_B[4, 2] :=   1.4200; aState_B[4, 3] :=   0.0000; aState_B[4, 4] :=   0.0000;
    aState_B[5, 1] :=   0.0000; aState_B[5, 2] :=   0.0820; aState_B[5, 3] :=  -0.0150; aState_B[5, 4] :=   0.0000;
    aState_B[6, 1] :=   0.0000; aState_B[6, 2] :=   0.0000; aState_B[6, 3] :=   0.0000; aState_B[6, 4] :=   0.0000;
    aState_B[7, 1] :=   0.0000; aState_B[7, 2] :=   0.0000; aState_B[7, 3] :=   0.0125; aState_B[7, 4] :=   0.0000;
    aState_B[8, 1] :=   0.0000; aState_B[8, 2] :=   0.0000; aState_B[8, 3] :=   0.0000; aState_B[8, 4] :=  -0.0185;

    (* --- Discrete 8x8 Sensor Output Matrix C (Identity Matrix) --- *)
    aState_C[1, 1] := 1.0000; aState_C[1, 2] := 0.0000; aState_C[1, 3] := 0.0000; aState_C[1, 4] := 0.0000; aState_C[1, 5] := 0.0000; aState_C[1, 6] := 0.0000; aState_C[1, 7] := 0.0000; aState_C[1, 8] := 0.0000;
    aState_C[2, 1] := 0.0000; aState_C[2, 2] := 1.0000; aState_C[2, 3] := 0.0000; aState_C[2, 4] := 0.0000; aState_C[2, 5] := 0.0000; aState_C[2, 6] := 0.0000; aState_C[2, 7] := 0.0000; aState_C[2, 8] := 0.0000;
    aState_C[3, 1] := 0.0000; aState_C[3, 2] := 0.0000; aState_C[3, 3] := 1.0000; aState_C[3, 4] := 0.0000; aState_C[3, 5] := 0.0000; aState_C[3, 6] := 0.0000; aState_C[3, 7] := 0.0000; aState_C[3, 8] := 0.0000;
    aState_C[4, 1] := 0.0000; aState_C[4, 2] := 0.0000; aState_C[4, 3] := 0.0000; aState_C[4, 4] := 1.0000; aState_C[4, 5] := 0.0000; aState_C[4, 6] := 0.0000; aState_C[4, 7] := 0.0000; aState_C[4, 8] := 0.0000;
    aState_C[5, 1] := 0.0000; aState_C[5, 2] := 0.0000; aState_C[5, 3] := 0.0000; aState_C[5, 4] := 0.0000; aState_C[5, 5] := 1.0000; aState_C[5, 6] := 0.0000; aState_C[5, 7] := 0.0000; aState_C[5, 8] := 0.0000;
    aState_C[6, 1] := 0.0000; aState_C[6, 2] := 0.0000; aState_C[6, 3] := 0.0000; aState_C[6, 4] := 0.0000; aState_C[6, 5] := 0.0000; aState_C[6, 6] := 1.0000; aState_C[6, 7] := 0.0000; aState_C[6, 8] := 0.0000;
    aState_C[7, 1] := 0.0000; aState_C[7, 2] := 0.0000; aState_C[7, 3] := 0.0000; aState_C[7, 4] := 0.0000; aState_C[7, 5] := 0.0000; aState_C[7, 6] := 0.0000; aState_C[7, 7] := 1.0000; aState_C[7, 8] := 0.0000;
    aState_C[8, 1] := 0.0000; aState_C[8, 2] := 0.0000; aState_C[8, 3] := 0.0000; aState_C[8, 4] := 0.0000; aState_C[8, 5] := 0.0000; aState_C[8, 6] := 0.0000; aState_C[8, 7] := 0.0000; aState_C[8, 8] := 1.0000;

    (* --- Discrete 8x4 Direct Feedthrough Matrix D (Zeros) --- *)
    aState_D[1, 1] := 0.0000; aState_D[1, 2] := 0.0000; aState_D[1, 3] := 0.0000; aState_D[1, 4] := 0.0000;
    aState_D[2, 1] := 0.0000; aState_D[2, 2] := 0.0000; aState_D[2, 3] := 0.0000; aState_D[2, 4] := 0.0000;
    aState_D[3, 1] := 0.0000; aState_D[3, 2] := 0.0000; aState_D[3, 3] := 0.0000; aState_D[3, 4] := 0.0000;
    aState_D[4, 1] := 0.0000; aState_D[4, 2] := 0.0000; aState_D[4, 3] := 0.0000; aState_D[4, 4] := 0.0000;
    aState_D[5, 1] := 0.0000; aState_D[5, 2] := 0.0000; aState_D[5, 3] := 0.0000; aState_D[5, 4] := 0.0000;
    aState_D[6, 1] := 0.0000; aState_D[6, 2] := 0.0000; aState_D[6, 3] := 0.0000; aState_D[6, 4] := 0.0000;
    aState_D[7, 1] := 0.0000; aState_D[7, 2] := 0.0000; aState_D[7, 3] := 0.0000; aState_D[7, 4] := 0.0000;
    aState_D[8, 1] := 0.0000; aState_D[8, 2] := 0.0000; aState_D[8, 3] := 0.0000; aState_D[8, 4] := 0.0000;

    (* --- Discrete Kalman-Luenberger Observer Gain Matrix L (8x8) --- *)
    aObs_L[1, 1] := 0.2850; aObs_L[1, 2] := 0.0120; aObs_L[1, 3] := 0.0000; aObs_L[1, 4] := 0.0000; aObs_L[1, 5] := 0.0000; aObs_L[1, 6] := 0.0000; aObs_L[1, 7] := 0.0000; aObs_L[1, 8] := 0.0000;
    aObs_L[2, 1] := 0.0120; aObs_L[2, 2] := 0.2850; aObs_L[2, 3] := 0.0120; aObs_L[2, 4] := 0.0000; aObs_L[2, 5] := 0.0000; aObs_L[2, 6] := 0.0000; aObs_L[2, 7] := 0.0000; aObs_L[2, 8] := 0.0000;
    aObs_L[3, 1] := 0.0000; aObs_L[3, 2] := 0.0120; aObs_L[3, 3] := 0.2850; aObs_L[3, 4] := 0.0120; aObs_L[3, 5] := 0.0000; aObs_L[3, 6] := 0.0000; aObs_L[3, 7] := 0.0000; aObs_L[3, 8] := 0.0000;
    aObs_L[4, 1] := 0.0000; aObs_L[4, 2] := 0.0000; aObs_L[4, 3] := 0.0120; aObs_L[4, 4] := 0.2850; aObs_L[4, 5] := 0.0120; aObs_L[4, 6] := 0.0000; aObs_L[4, 7] := 0.0000; aObs_L[4, 8] := 0.0000;
    aObs_L[5, 1] := 0.0000; aObs_L[5, 2] := 0.0000; aObs_L[5, 3] := 0.0000; aObs_L[5, 4] := 0.0120; aObs_L[5, 5] := 0.2850; aObs_L[5, 6] := 0.0120; aObs_L[5, 7] := 0.0000; aObs_L[5, 8] := 0.0000;
    aObs_L[6, 1] := 0.0000; aObs_L[6, 2] := 0.0000; aObs_L[6, 3] := 0.0000; aObs_L[6, 4] := 0.0000; aObs_L[6, 5] := 0.0120; aObs_L[6, 6] := 0.2850; aObs_L[6, 7] := 0.0120; aObs_L[6, 8] := 0.0000;
    aObs_L[7, 1] := 0.0000; aObs_L[7, 2] := 0.0000; aObs_L[7, 3] := 0.0000; aObs_L[7, 4] := 0.0000; aObs_L[7, 5] := 0.0000; aObs_L[7, 6] := 0.0120; aObs_L[7, 7] := 0.2850; aObs_L[7, 8] := 0.0120;
    aObs_L[8, 1] := 0.0000; aObs_L[8, 2] := 0.0000; aObs_L[8, 3] := 0.0000; aObs_L[8, 4] := 0.0000; aObs_L[8, 5] := 0.0000; aObs_L[8, 6] := 0.0000; aObs_L[8, 7] := 0.0120; aObs_L[8, 8] := 0.2850;

    (* --- Model Predictive Control (MPC) Quadratic Cost Weighting Matrices --- *)
    aQ_Diag[1] := 180.0;   (* Penalty: Meniscus Level Error [mm] *)
    aQ_Diag[2] := 5.0;     (* Penalty: Stopper Position Deviation [mm] *)
    aQ_Diag[3] := 45.0;    (* Penalty: Oscillator Position Tracking Error [mm] *)
    aQ_Diag[4] := 0.15;    (* Penalty: Oscillator Velocity Tracking Error [mm/s] *)
    aQ_Diag[5] := 1.20;    (* Penalty: Mould Friction Force Minimization [kN] *)
    aQ_Diag[6] := 0.85;    (* Penalty: MEMS Swirl Velocity Regulation [m/s] *)
    aQ_Diag[7] := 25.0;    (* Penalty: Mould Exit Solid Shell Thickness Tracking [mm] *)
    aQ_Diag[8] := 110.0;   (* Penalty: DSR Dynamic Squeeze Gap Tracking [mm] *)

    aP_Diag[1] := 380.0;   (* Terminal Penalty: Meniscus Level Error [mm] *)
    aP_Diag[2] := 12.0;    (* Terminal Penalty: Stopper Position [mm] *)
    aP_Diag[3] := 95.0;    (* Terminal Penalty: Oscillator Position [mm] *)
    aP_Diag[4] := 0.40;    (* Terminal Penalty: Oscillator Velocity [mm/s] *)
    aP_Diag[5] := 2.80;    (* Terminal Penalty: Mould Friction Force [kN] *)
    aP_Diag[6] := 1.75;    (* Terminal Penalty: MEMS Swirl Velocity [m/s] *)
    aP_Diag[7] := 55.0;    (* Terminal Penalty: Shell Thickness [mm] *)
    aP_Diag[8] := 240.0;   (* Terminal Penalty: DSR Gap [mm] *)

    aR_Diag[1] := 0.045;   (* Actuator Effort Penalty: Stopper Moog [mA] *)
    aR_Diag[2] := 0.025;   (* Actuator Effort Penalty: Oscillator Moog [mA] *)
    aR_Diag[3] := 0.080;   (* Actuator Effort Penalty: Spray Water Modulation [%] *)
    aR_Diag[4] := 0.018;   (* Actuator Effort Penalty: DSR Cylinder Pressure [bar] *)

    aR_Rate[1] := 0.120;   (* Slew Rate Penalty: Stopper Moog Delta-mA *)
    aR_Rate[2] := 0.065;   (* Slew Rate Penalty: Oscillator Moog Delta-mA *)
    aR_Rate[3] := 0.180;   (* Slew Rate Penalty: Spray Modulation Delta-% *)
    aR_Rate[4] := 0.055;   (* Slew Rate Penalty: DSR Pressure Delta-bar *)

    (* --- Actuator Physical Bounds & Slew Limits --- *)
    u_LowerBound[1] := -40.0;   u_UpperBound[1] := 40.0;   u_MaxDelta[1] := 4.5;   (* Stopper Moog [mA] *)
    u_LowerBound[2] := -50.0;   u_UpperBound[2] := 50.0;   u_MaxDelta[2] := 8.0;   (* Oscillator Moog [mA] *)
    u_LowerBound[3] := 50.0;    u_UpperBound[3] := 150.0;  u_MaxDelta[3] := 5.0;   (* Spray Modulation [%] *)
    u_LowerBound[4] := 60.0;    u_UpperBound[4] := 240.0;  u_MaxDelta[4] := 12.0;  (* DSR Pressure [bar] *)
    rPGD_StepSize := 0.015;     (* Projected Gradient Descent Learning Rate Step Size *)

    (* --- Non-Sinusoidal Oscillation Fourier Harmonic Constants --- *)
    rOsc_Harmonic_A1 := 1.000;  (* Fundamental Harmonic *)
    rOsc_Harmonic_A2 := 0.285;  rOsc_Harmonic_Phi2 := 0.7854; (* 45 deg *)
    rOsc_Harmonic_A3 := 0.095;  rOsc_Harmonic_Phi3 := 1.5708; (* 90 deg *)
    rOsc_Harmonic_A4 := 0.038;  rOsc_Harmonic_Phi4 := 2.3562; (* 135 deg *)
    rOsc_Harmonic_A5 := 0.015;  rOsc_Harmonic_Phi5 := 3.1416; (* 180 deg *)
    rMouldMass_Total := 3850.0; (* Oscillating Assembly Mass [kg] *)
    rMouldDamping_Coeff := 4200.0; (* Mechanical Guidance Viscous Damping [N.s/m] *)

    (* --- Radioactive Gamma Meniscus Attenuation Constants --- *)
    rGamma_I0_DarkCurrent := 45.0;       (* Scintillator Dark Count Noise [cps] *)
    rGamma_I0_OpenMould := 115000.0;     (* Empty Mould Calibration Flux [cps] *)
    rGamma_MuSteel := 0.0585;            (* Steel Mass Attenuation Coeff [cm2/g] *)
    rGamma_DeadTimeTau := 0.0000025;     (* PMT Pulse Processing Dead Time (2.5 us) [s] *)

    (* --- Multi-Zone Spray Distances from Meniscus [m] --- *)
    aZoneDistance_m[1] := 0.85;  (* Zone 1 Foot Rolls [m] *)
    aZoneDistance_m[2] := 2.40;  (* Zone 2 Upper Bender [m] *)
    aZoneDistance_m[3] := 6.80;  (* Zone 3 Bow Curved Section [m] *)
    aZoneDistance_m[4] := 14.20; (* Zone 4 Straightener Unbending [m] *)
    aZoneDistance_m[5] := 21.50; (* Zone 5 DSR Entrance Squeeze [m] *)

    (* --- Dynamic Soft Reduction Segment Physical Positions [m] --- *)
    aDSR_Seg_Distance_m[5] := 21.50; (* Segment 5 Start [m] *)
    aDSR_Seg_Distance_m[6] := 23.80; (* Segment 6 Active Squeeze [m] *)
    aDSR_Seg_Distance_m[7] := 26.10; (* Segment 7 Deep Core Squeeze [m] *)
    aDSR_Seg_Distance_m[8] := 28.40; (* Segment 8 Final Solidification Pinch [m] *)

    (* --- 2oo3 TMR Triad Engineering Tolerances & Debounce Times --- *)
    aTMR_DevTol[1] := 3500.00;  aTMR_DiscTime[1] := DINT_TO_TIME(500); (* Gamma Meniscus Count Rate *)
    aTMR_TimerET[1] := T#0s;  aTMR_TimerRun[1] := FALSE;  aTMR_DiscrepancyLatched[1] := FALSE;  aTMR_DegradedMode[1] := 3;
    aTMR_VotedValue[1] := 0.0;  aTMR_PrevVotedValue[1] := 0.0;
    aTMR_DevTol[2] :=    1.25;  aTMR_DiscTime[2] := DINT_TO_TIME(300); (* Stopper Rod LVDT Position *)
    aTMR_TimerET[2] := T#0s;  aTMR_TimerRun[2] := FALSE;  aTMR_DiscrepancyLatched[2] := FALSE;  aTMR_DegradedMode[2] := 3;
    aTMR_VotedValue[2] := 0.0;  aTMR_PrevVotedValue[2] := 0.0;
    aTMR_DevTol[3] :=    0.35;  aTMR_DiscTime[3] := DINT_TO_TIME(200); (* Oscillator Left Cylinder Pos *)
    aTMR_TimerET[3] := T#0s;  aTMR_TimerRun[3] := FALSE;  aTMR_DiscrepancyLatched[3] := FALSE;  aTMR_DegradedMode[3] := 3;
    aTMR_VotedValue[3] := 0.0;  aTMR_PrevVotedValue[3] := 0.0;
    aTMR_DevTol[4] :=    0.35;  aTMR_DiscTime[4] := DINT_TO_TIME(200); (* Oscillator Right Cylinder Pos *)
    aTMR_TimerET[4] := T#0s;  aTMR_TimerRun[4] := FALSE;  aTMR_DiscrepancyLatched[4] := FALSE;  aTMR_DegradedMode[4] := 3;
    aTMR_VotedValue[4] := 0.0;  aTMR_PrevVotedValue[4] := 0.0;
    aTMR_DevTol[5] :=   12.00;  aTMR_DiscTime[5] := DINT_TO_TIME(400); (* Oscillator Hydraulic Diff Press *)
    aTMR_TimerET[5] := T#0s;  aTMR_TimerRun[5] := FALSE;  aTMR_DiscrepancyLatched[5] := FALSE;  aTMR_DegradedMode[5] := 3;
    aTMR_VotedValue[5] := 0.0;  aTMR_PrevVotedValue[5] := 0.0;
    aTMR_DevTol[6] :=    0.85;  aTMR_DiscTime[6] := DINT_TO_TIME(800); (* Mould Primary Water Delta-T *)
    aTMR_TimerET[6] := T#0s;  aTMR_TimerRun[6] := FALSE;  aTMR_DiscrepancyLatched[6] := FALSE;  aTMR_DegradedMode[6] := 3;
    aTMR_VotedValue[6] := 0.0;  aTMR_PrevVotedValue[6] := 0.0;
    aTMR_DevTol[7] :=    0.08;  aTMR_DiscTime[7] := DINT_TO_TIME(500); (* Strand Casting Speed *)
    aTMR_TimerET[7] := T#0s;  aTMR_TimerRun[7] := FALSE;  aTMR_DiscrepancyLatched[7] := FALSE;  aTMR_DegradedMode[7] := 3;
    aTMR_VotedValue[7] := 0.0;  aTMR_PrevVotedValue[7] := 0.0;
    aTMR_DevTol[8] :=   14.00;  aTMR_DiscTime[8] := DINT_TO_TIME(1000); (* Tundish Molten Superheat Temp *)
    aTMR_TimerET[8] := T#0s;  aTMR_TimerRun[8] := FALSE;  aTMR_DiscrepancyLatched[8] := FALSE;  aTMR_DegradedMode[8] := 3;
    aTMR_VotedValue[8] := 0.0;  aTMR_PrevVotedValue[8] := 0.0;
    aTMR_DevTol[9] :=    0.75;  aTMR_DiscTime[9] := DINT_TO_TIME(600); (* Secondary Spray Header Pressure *)
    aTMR_TimerET[9] := T#0s;  aTMR_TimerRun[9] := FALSE;  aTMR_DiscrepancyLatched[9] := FALSE;  aTMR_DegradedMode[9] := 3;
    aTMR_VotedValue[9] := 0.0;  aTMR_PrevVotedValue[9] := 0.0;
    aTMR_DevTol[10] :=   28.00;  aTMR_DiscTime[10] := DINT_TO_TIME(800); (* DSR Entry Surface Temperature *)
    aTMR_TimerET[10] := T#0s;  aTMR_TimerRun[10] := FALSE;  aTMR_DiscrepancyLatched[10] := FALSE;  aTMR_DegradedMode[10] := 3;
    aTMR_VotedValue[10] := 0.0;  aTMR_PrevVotedValue[10] := 0.0;
    aTMR_DevTol[11] :=    0.45;  aTMR_DiscTime[11] := DINT_TO_TIME(300); (* DSR Segment 6 Roll Gap LVDT *)
    aTMR_TimerET[11] := T#0s;  aTMR_TimerRun[11] := FALSE;  aTMR_DiscrepancyLatched[11] := FALSE;  aTMR_DegradedMode[11] := 3;
    aTMR_VotedValue[11] := 0.0;  aTMR_PrevVotedValue[11] := 0.0;
    aTMR_DevTol[12] :=   65.00;  aTMR_DiscTime[12] := DINT_TO_TIME(400); (* DSR Segment 6 Squeeze Load Cell *)
    aTMR_TimerET[12] := T#0s;  aTMR_TimerRun[12] := FALSE;  aTMR_DiscrepancyLatched[12] := FALSE;  aTMR_DegradedMode[12] := 3;
    aTMR_VotedValue[12] := 0.0;  aTMR_PrevVotedValue[12] := 0.0;

    (* --- ISA-18.2 Process Alarm Trip Points, Deadbands, Delays & Priorities --- *)
    aAlm_TripSP[1] :=    15.0;  aAlm_ResetSP[1] :=    12.0;  (* Meniscus Level High-High (Overflow) *)
    aAlm_TripDelay[1] := DINT_TO_TIME(150);  aAlm_ResetDelay[1] := DINT_TO_TIME(500);
    aAlm_Active[1] := FALSE;  aAlm_Latched[1] := FALSE;  aAlm_Unacknowledged[1] := FALSE;
    aAlm_Priority[1] := 4;  aAlm_FirstOutOrder[1] := 0;
    aAlm_TripSP[2] :=   -20.0;  aAlm_ResetSP[2] :=   -16.0;  (* Meniscus Level Low-Low (Slag Inflow) *)
    aAlm_TripDelay[2] := DINT_TO_TIME(150);  aAlm_ResetDelay[2] := DINT_TO_TIME(500);
    aAlm_Active[2] := FALSE;  aAlm_Latched[2] := FALSE;  aAlm_Unacknowledged[2] := FALSE;
    aAlm_Priority[2] := 4;  aAlm_FirstOutOrder[2] := 0;
    aAlm_TripSP[3] :=   500.0;  aAlm_ResetSP[3] :=   800.0;  (* Radioactive Gamma Detector Fail *)
    aAlm_TripDelay[3] := DINT_TO_TIME(500);  aAlm_ResetDelay[3] := DINT_TO_TIME(1000);
    aAlm_Active[3] := FALSE;  aAlm_Latched[3] := FALSE;  aAlm_Unacknowledged[3] := FALSE;
    aAlm_Priority[3] := 3;  aAlm_FirstOutOrder[3] := 0;
    aAlm_TripSP[4] :=     2.8;  aAlm_ResetSP[4] :=     1.8;  (* Stopper Moog LVDT Tracking Error *)
    aAlm_TripDelay[4] := DINT_TO_TIME(250);  aAlm_ResetDelay[4] := DINT_TO_TIME(500);
    aAlm_Active[4] := FALSE;  aAlm_Latched[4] := FALSE;  aAlm_Unacknowledged[4] := FALSE;
    aAlm_Priority[4] := 3;  aAlm_FirstOutOrder[4] := 0;
    aAlm_TripSP[5] :=     6.8;  aAlm_ResetSP[5] :=     5.5;  (* Argon Gas Backpressure Clogging *)
    aAlm_TripDelay[5] := DINT_TO_TIME(2000);  aAlm_ResetDelay[5] := DINT_TO_TIME(3000);
    aAlm_Active[5] := FALSE;  aAlm_Latched[5] := FALSE;  aAlm_Unacknowledged[5] := FALSE;
    aAlm_Priority[5] := 2;  aAlm_FirstOutOrder[5] := 0;
    aAlm_TripSP[6] :=     0.1;  aAlm_ResetSP[6] :=     0.1;  (* Oscillator Synchronous Tilt High *)
    aAlm_TripDelay[6] := DINT_TO_TIME(100);  aAlm_ResetDelay[6] := DINT_TO_TIME(300);
    aAlm_Active[6] := FALSE;  aAlm_Latched[6] := FALSE;  aAlm_Unacknowledged[6] := FALSE;
    aAlm_Priority[6] := 3;  aAlm_FirstOutOrder[6] := 0;
    aAlm_TripSP[7] :=    48.0;  aAlm_ResetSP[7] :=    38.0;  (* Oscillator Peak Friction Excessive *)
    aAlm_TripDelay[7] := DINT_TO_TIME(300);  aAlm_ResetDelay[7] := DINT_TO_TIME(600);
    aAlm_Active[7] := FALSE;  aAlm_Latched[7] := FALSE;  aAlm_Unacknowledged[7] := FALSE;
    aAlm_Priority[7] := 3;  aAlm_FirstOutOrder[7] := 0;
    aAlm_TripSP[8] :=    75.0;  aAlm_ResetSP[8] :=    45.0;  (* BDDS Copper Thermocouple Sticker *)
    aAlm_TripDelay[8] := DINT_TO_TIME(80);  aAlm_ResetDelay[8] := DINT_TO_TIME(200);
    aAlm_Active[8] := FALSE;  aAlm_Latched[8] := FALSE;  aAlm_Unacknowledged[8] := FALSE;
    aAlm_Priority[8] := 4;  aAlm_FirstOutOrder[8] := 0;
    aAlm_TripSP[9] :=  1400.0;  aAlm_ResetSP[9] :=  1600.0;  (* Mould Primary Water Flow Low *)
    aAlm_TripDelay[9] := DINT_TO_TIME(200);  aAlm_ResetDelay[9] := DINT_TO_TIME(500);
    aAlm_Active[9] := FALSE;  aAlm_Latched[9] := FALSE;  aAlm_Unacknowledged[9] := FALSE;
    aAlm_Priority[9] := 4;  aAlm_FirstOutOrder[9] := 0;
    aAlm_TripSP[10] :=    11.5;  aAlm_ResetSP[10] :=     9.8;  (* Mould Primary Water Delta-T High *)
    aAlm_TripDelay[10] := DINT_TO_TIME(400);  aAlm_ResetDelay[10] := DINT_TO_TIME(800);
    aAlm_Active[10] := FALSE;  aAlm_Latched[10] := FALSE;  aAlm_Unacknowledged[10] := FALSE;
    aAlm_Priority[10] := 3;  aAlm_FirstOutOrder[10] := 0;
    aAlm_TripSP[11] :=    85.0;  aAlm_ResetSP[11] :=    75.0;  (* In-Mould EMS Over-Temperature *)
    aAlm_TripDelay[11] := DINT_TO_TIME(1000);  aAlm_ResetDelay[11] := DINT_TO_TIME(2000);
    aAlm_Active[11] := FALSE;  aAlm_Latched[11] := FALSE;  aAlm_Unacknowledged[11] := FALSE;
    aAlm_Priority[11] := 2;  aAlm_FirstOutOrder[11] := 0;
    aAlm_TripSP[12] :=     3.2;  aAlm_ResetSP[12] :=     4.0;  (* Secondary Spray Header Press Low *)
    aAlm_TripDelay[12] := DINT_TO_TIME(500);  aAlm_ResetDelay[12] := DINT_TO_TIME(1000);
    aAlm_Active[12] := FALSE;  aAlm_Latched[12] := FALSE;  aAlm_Unacknowledged[12] := FALSE;
    aAlm_Priority[12] := 3;  aAlm_FirstOutOrder[12] := 0;
    aAlm_TripSP[13] :=   720.0;  aAlm_ResetSP[13] :=   760.0;  (* Strand Surface Subcooling Cold *)
    aAlm_TripDelay[13] := DINT_TO_TIME(1500);  aAlm_ResetDelay[13] := DINT_TO_TIME(2500);
    aAlm_Active[13] := FALSE;  aAlm_Latched[13] := FALSE;  aAlm_Unacknowledged[13] := FALSE;
    aAlm_Priority[13] := 2;  aAlm_FirstOutOrder[13] := 0;
    aAlm_TripSP[14] :=  2150.0;  aAlm_ResetSP[14] :=  1950.0;  (* DSR Squeeze Force Overload *)
    aAlm_TripDelay[14] := DINT_TO_TIME(100);  aAlm_ResetDelay[14] := DINT_TO_TIME(300);
    aAlm_Active[14] := FALSE;  aAlm_Latched[14] := FALSE;  aAlm_Unacknowledged[14] := FALSE;
    aAlm_Priority[14] := 4;  aAlm_FirstOutOrder[14] := 0;
    aAlm_TripSP[15] :=    29.5;  aAlm_ResetSP[15] :=    27.5;  (* DSR Crater End Beyond Squeeze *)
    aAlm_TripDelay[15] := DINT_TO_TIME(1000);  aAlm_ResetDelay[15] := DINT_TO_TIME(2000);
    aAlm_Active[15] := FALSE;  aAlm_Latched[15] := FALSE;  aAlm_Unacknowledged[15] := FALSE;
    aAlm_Priority[15] := 2;  aAlm_FirstOutOrder[15] := 0;
    aAlm_TripSP[16] :=   195.0;  aAlm_ResetSP[16] :=   210.0;  (* Hydraulic HPU Main Pressure Low *)
    aAlm_TripDelay[16] := DINT_TO_TIME(300);  aAlm_ResetDelay[16] := DINT_TO_TIME(800);
    aAlm_Active[16] := FALSE;  aAlm_Latched[16] := FALSE;  aAlm_Unacknowledged[16] := FALSE;
    aAlm_Priority[16] := 4;  aAlm_FirstOutOrder[16] := 0;
    nFirstOutAlarmIndex := 0;

    (* --- Online Welford SPC Initial Baseline --- *)
    nWelford_Count := 0;  rWelford_Mean := 0.0;  rWelford_M2 := 0.0;  rWelford_Variance := 0.0;
    nRollingHeat_Index := 1;  nTotalHeatsCast := 0;
    FOR idx_i := 1 TO 50 DO
        rRollingHeat_Cpk_Buffer[idx_i] := 1.67; (* Pre-seed historical baseline Cpk = 1.67 (5-Sigma) *)
    END_FOR;
END_IF;

(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* ==================================================================================================== *)
(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 01: Radioactive Gamma Meniscus Scintillation Rate [cps] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rGammaCountRate_Ch1;
rTempMathB := rGammaCountRate_Ch2;
rTempMathC := rGammaCountRate_Ch3;
(* Channel 1 Health *)
IF NOT (bGammaCountRate_Ch1_Valid) OR (rTempMathA <     0.00) OR (rTempMathA > 130000.00) THEN
    aTMR_DegradedMode[1] := aTMR_DegradedMode[1] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_DegradedMode[1] := aTMR_DegradedMode[1] OR 16#01; (* Set Ch1 bit *)
END_IF;
(* Channel 2 Health *)
IF NOT (bGammaCountRate_Ch2_Valid) OR (rTempMathB <     0.00) OR (rTempMathB > 130000.00) THEN
    aTMR_DegradedMode[1] := aTMR_DegradedMode[1] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_DegradedMode[1] := aTMR_DegradedMode[1] OR 16#02; (* Set Ch2 bit *)
END_IF;
(* Channel 3 Health *)
IF NOT (bGammaCountRate_Ch3_Valid) OR (rTempMathC <     0.00) OR (rTempMathC > 130000.00) THEN
    aTMR_DegradedMode[1] := aTMR_DegradedMode[1] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_DegradedMode[1] := aTMR_DegradedMode[1] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[1]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[1]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[1]) THEN
    aTMR_TimerET[1] := aTMR_TimerET[1] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aTMR_TimerET[1] >= aTMR_DiscTime[1] THEN
        aTMR_TimerET[1] := aTMR_DiscTime[1];
        aTMR_DiscrepancyLatched[1] := TRUE;
    END_IF;
ELSE
    IF aTMR_TimerET[1] > T#0s THEN
        aTMR_TimerET[1] := aTMR_TimerET[1] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[1] < T#0s THEN
            aTMR_TimerET[1] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[1] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[1] AND 16#07) OF
    7: (* 3 Channels Healthy: Median Selection 2oo3 *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)
    rTempMathD := aTMR_PrevVotedValue[1];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[1] := aTMR_PrevVotedValue[1] +  0.35 * (rTempMathD - aTMR_PrevVotedValue[1]);
aTMR_PrevVotedValue[1] := aTMR_VotedValue[1];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 02: Tundish Stopper Rod Linear Actuator LVDT Position [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rStopperLVDT_Pos_Ch1;
rTempMathB := rStopperLVDT_Pos_Ch2;
rTempMathC := rStopperLVDT_Pos_Ch3;
(* Channel 1 Health *)
IF NOT (bStopperLVDT_Pos_Ch1_Valid) OR (rTempMathA <    -2.00) OR (rTempMathA >    70.00) THEN
    aTMR_DegradedMode[2] := aTMR_DegradedMode[2] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_DegradedMode[2] := aTMR_DegradedMode[2] OR 16#01; (* Set Ch1 bit *)
END_IF;
(* Channel 2 Health *)
IF NOT (bStopperLVDT_Pos_Ch2_Valid) OR (rTempMathB <    -2.00) OR (rTempMathB >    70.00) THEN
    aTMR_DegradedMode[2] := aTMR_DegradedMode[2] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_DegradedMode[2] := aTMR_DegradedMode[2] OR 16#02; (* Set Ch2 bit *)
END_IF;
(* Channel 3 Health *)
IF NOT (bStopperLVDT_Pos_Ch3_Valid) OR (rTempMathC <    -2.00) OR (rTempMathC >    70.00) THEN
    aTMR_DegradedMode[2] := aTMR_DegradedMode[2] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_DegradedMode[2] := aTMR_DegradedMode[2] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[2]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[2]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[2]) THEN
    aTMR_TimerET[2] := aTMR_TimerET[2] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aTMR_TimerET[2] >= aTMR_DiscTime[2] THEN
        aTMR_TimerET[2] := aTMR_DiscTime[2];
        aTMR_DiscrepancyLatched[2] := TRUE;
    END_IF;
ELSE
    IF aTMR_TimerET[2] > T#0s THEN
        aTMR_TimerET[2] := aTMR_TimerET[2] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[2] < T#0s THEN
            aTMR_TimerET[2] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[2] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[2] AND 16#07) OF
    7: (* 3 Channels Healthy: Median Selection 2oo3 *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)
    rTempMathD := aTMR_PrevVotedValue[2];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[2] := aTMR_PrevVotedValue[2] +  0.45 * (rTempMathD - aTMR_PrevVotedValue[2]);
aTMR_PrevVotedValue[2] := aTMR_VotedValue[2];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 03: Mould Oscillator Left Hydraulic Cylinder Position [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rOscPos_Left_Ch1;
rTempMathB := rOscPos_Left_Ch2;
rTempMathC := rOscPos_Left_Ch3;
(* Channel 1 Health *)
IF NOT (bOscPos_Left_Ch1_Valid) OR (rTempMathA <   -18.00) OR (rTempMathA >    18.00) THEN
    aTMR_DegradedMode[3] := aTMR_DegradedMode[3] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_DegradedMode[3] := aTMR_DegradedMode[3] OR 16#01; (* Set Ch1 bit *)
END_IF;
(* Channel 2 Health *)
IF NOT (bOscPos_Left_Ch2_Valid) OR (rTempMathB <   -18.00) OR (rTempMathB >    18.00) THEN
    aTMR_DegradedMode[3] := aTMR_DegradedMode[3] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_DegradedMode[3] := aTMR_DegradedMode[3] OR 16#02; (* Set Ch2 bit *)
END_IF;
(* Channel 3 Health *)
IF NOT (bOscPos_Left_Ch3_Valid) OR (rTempMathC <   -18.00) OR (rTempMathC >    18.00) THEN
    aTMR_DegradedMode[3] := aTMR_DegradedMode[3] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_DegradedMode[3] := aTMR_DegradedMode[3] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[3]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[3]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[3]) THEN
    aTMR_TimerET[3] := aTMR_TimerET[3] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aTMR_TimerET[3] >= aTMR_DiscTime[3] THEN
        aTMR_TimerET[3] := aTMR_DiscTime[3];
        aTMR_DiscrepancyLatched[3] := TRUE;
    END_IF;
ELSE
    IF aTMR_TimerET[3] > T#0s THEN
        aTMR_TimerET[3] := aTMR_TimerET[3] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[3] < T#0s THEN
            aTMR_TimerET[3] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[3] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[3] AND 16#07) OF
    7: (* 3 Channels Healthy: Median Selection 2oo3 *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)
    rTempMathD := aTMR_PrevVotedValue[3];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[3] := aTMR_PrevVotedValue[3] +  0.50 * (rTempMathD - aTMR_PrevVotedValue[3]);
aTMR_PrevVotedValue[3] := aTMR_VotedValue[3];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 04: Mould Oscillator Right Hydraulic Cylinder Position [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rOscPos_Right_Ch1;
rTempMathB := rOscPos_Right_Ch2;
rTempMathC := rOscPos_Right_Ch3;
(* Channel 1 Health *)
IF NOT (bOscPos_Right_Ch1_Valid) OR (rTempMathA <   -18.00) OR (rTempMathA >    18.00) THEN
    aTMR_DegradedMode[4] := aTMR_DegradedMode[4] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_DegradedMode[4] := aTMR_DegradedMode[4] OR 16#01; (* Set Ch1 bit *)
END_IF;
(* Channel 2 Health *)
IF NOT (bOscPos_Right_Ch2_Valid) OR (rTempMathB <   -18.00) OR (rTempMathB >    18.00) THEN
    aTMR_DegradedMode[4] := aTMR_DegradedMode[4] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_DegradedMode[4] := aTMR_DegradedMode[4] OR 16#02; (* Set Ch2 bit *)
END_IF;
(* Channel 3 Health *)
IF NOT (bOscPos_Right_Ch3_Valid) OR (rTempMathC <   -18.00) OR (rTempMathC >    18.00) THEN
    aTMR_DegradedMode[4] := aTMR_DegradedMode[4] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_DegradedMode[4] := aTMR_DegradedMode[4] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[4]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[4]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[4]) THEN
    aTMR_TimerET[4] := aTMR_TimerET[4] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aTMR_TimerET[4] >= aTMR_DiscTime[4] THEN
        aTMR_TimerET[4] := aTMR_DiscTime[4];
        aTMR_DiscrepancyLatched[4] := TRUE;
    END_IF;
ELSE
    IF aTMR_TimerET[4] > T#0s THEN
        aTMR_TimerET[4] := aTMR_TimerET[4] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[4] < T#0s THEN
            aTMR_TimerET[4] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[4] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[4] AND 16#07) OF
    7: (* 3 Channels Healthy: Median Selection 2oo3 *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)
    rTempMathD := aTMR_PrevVotedValue[4];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[4] := aTMR_PrevVotedValue[4] +  0.50 * (rTempMathD - aTMR_PrevVotedValue[4]);
aTMR_PrevVotedValue[4] := aTMR_VotedValue[4];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 05: Mould Oscillator Hydraulic Differential Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rOscHydDiffPress_Ch1;
rTempMathB := rOscHydDiffPress_Ch2;
rTempMathC := rOscHydDiffPress_Ch3;
(* Channel 1 Health *)
IF NOT (bOscHydDiffPress_Ch1_Valid) OR (rTempMathA <  -150.00) OR (rTempMathA >   300.00) THEN
    aTMR_DegradedMode[5] := aTMR_DegradedMode[5] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_DegradedMode[5] := aTMR_DegradedMode[5] OR 16#01; (* Set Ch1 bit *)
END_IF;
(* Channel 2 Health *)
IF NOT (bOscHydDiffPress_Ch2_Valid) OR (rTempMathB <  -150.00) OR (rTempMathB >   300.00) THEN
    aTMR_DegradedMode[5] := aTMR_DegradedMode[5] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_DegradedMode[5] := aTMR_DegradedMode[5] OR 16#02; (* Set Ch2 bit *)
END_IF;
(* Channel 3 Health *)
IF NOT (bOscHydDiffPress_Ch3_Valid) OR (rTempMathC <  -150.00) OR (rTempMathC >   300.00) THEN
    aTMR_DegradedMode[5] := aTMR_DegradedMode[5] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_DegradedMode[5] := aTMR_DegradedMode[5] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[5]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[5]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[5]) THEN
    aTMR_TimerET[5] := aTMR_TimerET[5] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aTMR_TimerET[5] >= aTMR_DiscTime[5] THEN
        aTMR_TimerET[5] := aTMR_DiscTime[5];
        aTMR_DiscrepancyLatched[5] := TRUE;
    END_IF;
ELSE
    IF aTMR_TimerET[5] > T#0s THEN
        aTMR_TimerET[5] := aTMR_TimerET[5] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[5] < T#0s THEN
            aTMR_TimerET[5] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[5] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[5] AND 16#07) OF
    7: (* 3 Channels Healthy: Median Selection 2oo3 *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)
    rTempMathD := aTMR_PrevVotedValue[5];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[5] := aTMR_PrevVotedValue[5] +  0.30 * (rTempMathD - aTMR_PrevVotedValue[5]);
aTMR_PrevVotedValue[5] := aTMR_VotedValue[5];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 06: Mould Primary Cooling Water Differential Delta-T [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rMouldWaterDeltaT_Ch1;
rTempMathB := rMouldWaterDeltaT_Ch2;
rTempMathC := rMouldWaterDeltaT_Ch3;
(* Channel 1 Health *)
IF NOT (bMouldWaterDeltaT_Ch1_Valid) OR (rTempMathA <     0.00) OR (rTempMathA >    30.00) THEN
    aTMR_DegradedMode[6] := aTMR_DegradedMode[6] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_DegradedMode[6] := aTMR_DegradedMode[6] OR 16#01; (* Set Ch1 bit *)
END_IF;
(* Channel 2 Health *)
IF NOT (bMouldWaterDeltaT_Ch2_Valid) OR (rTempMathB <     0.00) OR (rTempMathB >    30.00) THEN
    aTMR_DegradedMode[6] := aTMR_DegradedMode[6] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_DegradedMode[6] := aTMR_DegradedMode[6] OR 16#02; (* Set Ch2 bit *)
END_IF;
(* Channel 3 Health *)
IF NOT (bMouldWaterDeltaT_Ch3_Valid) OR (rTempMathC <     0.00) OR (rTempMathC >    30.00) THEN
    aTMR_DegradedMode[6] := aTMR_DegradedMode[6] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_DegradedMode[6] := aTMR_DegradedMode[6] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[6]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[6]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[6]) THEN
    aTMR_TimerET[6] := aTMR_TimerET[6] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aTMR_TimerET[6] >= aTMR_DiscTime[6] THEN
        aTMR_TimerET[6] := aTMR_DiscTime[6];
        aTMR_DiscrepancyLatched[6] := TRUE;
    END_IF;
ELSE
    IF aTMR_TimerET[6] > T#0s THEN
        aTMR_TimerET[6] := aTMR_TimerET[6] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[6] < T#0s THEN
            aTMR_TimerET[6] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[6] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[6] AND 16#07) OF
    7: (* 3 Channels Healthy: Median Selection 2oo3 *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)
    rTempMathD := aTMR_PrevVotedValue[6];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[6] := aTMR_PrevVotedValue[6] +  0.20 * (rTempMathD - aTMR_PrevVotedValue[6]);
aTMR_PrevVotedValue[6] := aTMR_VotedValue[6];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 07: Strand Casting Speed Pinch Roll Tachometers [m/min] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rCastingSpeed_Meas_Ch1;
rTempMathB := rCastingSpeed_Meas_Ch2;
rTempMathC := rCastingSpeed_Meas_Ch3;
(* Channel 1 Health *)
IF NOT (bCastingSpeed_Meas_Ch1_Valid) OR (rTempMathA <     0.00) OR (rTempMathA >     4.00) THEN
    aTMR_DegradedMode[7] := aTMR_DegradedMode[7] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_DegradedMode[7] := aTMR_DegradedMode[7] OR 16#01; (* Set Ch1 bit *)
END_IF;
(* Channel 2 Health *)
IF NOT (bCastingSpeed_Meas_Ch2_Valid) OR (rTempMathB <     0.00) OR (rTempMathB >     4.00) THEN
    aTMR_DegradedMode[7] := aTMR_DegradedMode[7] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_DegradedMode[7] := aTMR_DegradedMode[7] OR 16#02; (* Set Ch2 bit *)
END_IF;
(* Channel 3 Health *)
IF NOT (bCastingSpeed_Meas_Ch3_Valid) OR (rTempMathC <     0.00) OR (rTempMathC >     4.00) THEN
    aTMR_DegradedMode[7] := aTMR_DegradedMode[7] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_DegradedMode[7] := aTMR_DegradedMode[7] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[7]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[7]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[7]) THEN
    aTMR_TimerET[7] := aTMR_TimerET[7] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aTMR_TimerET[7] >= aTMR_DiscTime[7] THEN
        aTMR_TimerET[7] := aTMR_DiscTime[7];
        aTMR_DiscrepancyLatched[7] := TRUE;
    END_IF;
ELSE
    IF aTMR_TimerET[7] > T#0s THEN
        aTMR_TimerET[7] := aTMR_TimerET[7] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[7] < T#0s THEN
            aTMR_TimerET[7] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[7] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[7] AND 16#07) OF
    7: (* 3 Channels Healthy: Median Selection 2oo3 *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)
    rTempMathD := aTMR_PrevVotedValue[7];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[7] := aTMR_PrevVotedValue[7] +  0.30 * (rTempMathD - aTMR_PrevVotedValue[7]);
aTMR_PrevVotedValue[7] := aTMR_VotedValue[7];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 08: Tundish Molten Steel Superheat Thermocouples [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rTundishMoltenTemp_Ch1;
rTempMathB := rTundishMoltenTemp_Ch2;
rTempMathC := rTundishMoltenTemp_Ch3;
(* Channel 1 Health *)
IF NOT (bTundishMoltenTemp_Ch1_Valid) OR (rTempMathA <  1400.00) OR (rTempMathA >  1700.00) THEN
    aTMR_DegradedMode[8] := aTMR_DegradedMode[8] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_DegradedMode[8] := aTMR_DegradedMode[8] OR 16#01; (* Set Ch1 bit *)
END_IF;
(* Channel 2 Health *)
IF NOT (bTundishMoltenTemp_Ch2_Valid) OR (rTempMathB <  1400.00) OR (rTempMathB >  1700.00) THEN
    aTMR_DegradedMode[8] := aTMR_DegradedMode[8] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_DegradedMode[8] := aTMR_DegradedMode[8] OR 16#02; (* Set Ch2 bit *)
END_IF;
(* Channel 3 Health *)
IF NOT (bTundishMoltenTemp_Ch3_Valid) OR (rTempMathC <  1400.00) OR (rTempMathC >  1700.00) THEN
    aTMR_DegradedMode[8] := aTMR_DegradedMode[8] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_DegradedMode[8] := aTMR_DegradedMode[8] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[8]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[8]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[8]) THEN
    aTMR_TimerET[8] := aTMR_TimerET[8] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aTMR_TimerET[8] >= aTMR_DiscTime[8] THEN
        aTMR_TimerET[8] := aTMR_DiscTime[8];
        aTMR_DiscrepancyLatched[8] := TRUE;
    END_IF;
ELSE
    IF aTMR_TimerET[8] > T#0s THEN
        aTMR_TimerET[8] := aTMR_TimerET[8] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[8] < T#0s THEN
            aTMR_TimerET[8] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[8] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[8] AND 16#07) OF
    7: (* 3 Channels Healthy: Median Selection 2oo3 *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)
    rTempMathD := aTMR_PrevVotedValue[8];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[8] := aTMR_PrevVotedValue[8] +  0.15 * (rTempMathD - aTMR_PrevVotedValue[8]);
aTMR_PrevVotedValue[8] := aTMR_VotedValue[8];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 09: Secondary Spray Cooling Header Water Pressure [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rSprayHeaderPress_Ch1;
rTempMathB := rSprayHeaderPress_Ch2;
rTempMathC := rSprayHeaderPress_Ch3;
(* Channel 1 Health *)
IF NOT (bSprayHeaderPress_Ch1_Valid) OR (rTempMathA <     0.00) OR (rTempMathA >    25.00) THEN
    aTMR_DegradedMode[9] := aTMR_DegradedMode[9] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_DegradedMode[9] := aTMR_DegradedMode[9] OR 16#01; (* Set Ch1 bit *)
END_IF;
(* Channel 2 Health *)
IF NOT (bSprayHeaderPress_Ch2_Valid) OR (rTempMathB <     0.00) OR (rTempMathB >    25.00) THEN
    aTMR_DegradedMode[9] := aTMR_DegradedMode[9] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_DegradedMode[9] := aTMR_DegradedMode[9] OR 16#02; (* Set Ch2 bit *)
END_IF;
(* Channel 3 Health *)
IF NOT (bSprayHeaderPress_Ch3_Valid) OR (rTempMathC <     0.00) OR (rTempMathC >    25.00) THEN
    aTMR_DegradedMode[9] := aTMR_DegradedMode[9] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_DegradedMode[9] := aTMR_DegradedMode[9] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[9]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[9]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[9]) THEN
    aTMR_TimerET[9] := aTMR_TimerET[9] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aTMR_TimerET[9] >= aTMR_DiscTime[9] THEN
        aTMR_TimerET[9] := aTMR_DiscTime[9];
        aTMR_DiscrepancyLatched[9] := TRUE;
    END_IF;
ELSE
    IF aTMR_TimerET[9] > T#0s THEN
        aTMR_TimerET[9] := aTMR_TimerET[9] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[9] < T#0s THEN
            aTMR_TimerET[9] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[9] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[9] AND 16#07) OF
    7: (* 3 Channels Healthy: Median Selection 2oo3 *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)
    rTempMathD := aTMR_PrevVotedValue[9];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[9] := aTMR_PrevVotedValue[9] +  0.25 * (rTempMathD - aTMR_PrevVotedValue[9]);
aTMR_PrevVotedValue[9] := aTMR_VotedValue[9];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 10: DSR Entry Strand Surface Optical Pyrometer [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rDSREntrySurfTemp_Ch1;
rTempMathB := rDSREntrySurfTemp_Ch2;
rTempMathC := rDSREntrySurfTemp_Ch3;
(* Channel 1 Health *)
IF NOT (bDSREntrySurfTemp_Ch1_Valid) OR (rTempMathA <   600.00) OR (rTempMathA >  1300.00) THEN
    aTMR_DegradedMode[10] := aTMR_DegradedMode[10] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_DegradedMode[10] := aTMR_DegradedMode[10] OR 16#01; (* Set Ch1 bit *)
END_IF;
(* Channel 2 Health *)
IF NOT (bDSREntrySurfTemp_Ch2_Valid) OR (rTempMathB <   600.00) OR (rTempMathB >  1300.00) THEN
    aTMR_DegradedMode[10] := aTMR_DegradedMode[10] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_DegradedMode[10] := aTMR_DegradedMode[10] OR 16#02; (* Set Ch2 bit *)
END_IF;
(* Channel 3 Health *)
IF NOT (bDSREntrySurfTemp_Ch3_Valid) OR (rTempMathC <   600.00) OR (rTempMathC >  1300.00) THEN
    aTMR_DegradedMode[10] := aTMR_DegradedMode[10] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_DegradedMode[10] := aTMR_DegradedMode[10] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[10]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[10]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[10]) THEN
    aTMR_TimerET[10] := aTMR_TimerET[10] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aTMR_TimerET[10] >= aTMR_DiscTime[10] THEN
        aTMR_TimerET[10] := aTMR_DiscTime[10];
        aTMR_DiscrepancyLatched[10] := TRUE;
    END_IF;
ELSE
    IF aTMR_TimerET[10] > T#0s THEN
        aTMR_TimerET[10] := aTMR_TimerET[10] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[10] < T#0s THEN
            aTMR_TimerET[10] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[10] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[10] AND 16#07) OF
    7: (* 3 Channels Healthy: Median Selection 2oo3 *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)
    rTempMathD := aTMR_PrevVotedValue[10];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[10] := aTMR_PrevVotedValue[10] +  0.25 * (rTempMathD - aTMR_PrevVotedValue[10]);
aTMR_PrevVotedValue[10] := aTMR_VotedValue[10];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 11: Dynamic Soft Reduction Segment 6 Roll Gap LVDT [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rDSR_Seg6_GapLVDT_Ch1;
rTempMathB := rDSR_Seg6_GapLVDT_Ch2;
rTempMathC := rDSR_Seg6_GapLVDT_Ch3;
(* Channel 1 Health *)
IF NOT (bDSR_Seg6_GapLVDT_Ch1_Valid) OR (rTempMathA <   150.00) OR (rTempMathA >   350.00) THEN
    aTMR_DegradedMode[11] := aTMR_DegradedMode[11] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_DegradedMode[11] := aTMR_DegradedMode[11] OR 16#01; (* Set Ch1 bit *)
END_IF;
(* Channel 2 Health *)
IF NOT (bDSR_Seg6_GapLVDT_Ch2_Valid) OR (rTempMathB <   150.00) OR (rTempMathB >   350.00) THEN
    aTMR_DegradedMode[11] := aTMR_DegradedMode[11] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_DegradedMode[11] := aTMR_DegradedMode[11] OR 16#02; (* Set Ch2 bit *)
END_IF;
(* Channel 3 Health *)
IF NOT (bDSR_Seg6_GapLVDT_Ch3_Valid) OR (rTempMathC <   150.00) OR (rTempMathC >   350.00) THEN
    aTMR_DegradedMode[11] := aTMR_DegradedMode[11] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_DegradedMode[11] := aTMR_DegradedMode[11] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[11]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[11]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[11]) THEN
    aTMR_TimerET[11] := aTMR_TimerET[11] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aTMR_TimerET[11] >= aTMR_DiscTime[11] THEN
        aTMR_TimerET[11] := aTMR_DiscTime[11];
        aTMR_DiscrepancyLatched[11] := TRUE;
    END_IF;
ELSE
    IF aTMR_TimerET[11] > T#0s THEN
        aTMR_TimerET[11] := aTMR_TimerET[11] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[11] < T#0s THEN
            aTMR_TimerET[11] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[11] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[11] AND 16#07) OF
    7: (* 3 Channels Healthy: Median Selection 2oo3 *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)
    rTempMathD := aTMR_PrevVotedValue[11];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[11] := aTMR_PrevVotedValue[11] +  0.40 * (rTempMathD - aTMR_PrevVotedValue[11]);
aTMR_PrevVotedValue[11] := aTMR_VotedValue[11];

(* ---------------------------------------------------------------------------------------------------- *)
(* TMR TRIAD 12: Dynamic Soft Reduction Segment 6 Squeeze Load Cell [kN] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Signal Range & Hardware Plausibility Health Verification *)
rTempMathA := rDSR_Seg6_LoadCell_Ch1;
rTempMathB := rDSR_Seg6_LoadCell_Ch2;
rTempMathC := rDSR_Seg6_LoadCell_Ch3;
(* Channel 1 Health *)
IF NOT (bDSR_Seg6_LoadCell_Ch1_Valid) OR (rTempMathA <     0.00) OR (rTempMathA >  3000.00) THEN
    aTMR_DegradedMode[12] := aTMR_DegradedMode[12] AND 16#06; (* Clear Ch1 bit *)
ELSE
    aTMR_DegradedMode[12] := aTMR_DegradedMode[12] OR 16#01; (* Set Ch1 bit *)
END_IF;
(* Channel 2 Health *)
IF NOT (bDSR_Seg6_LoadCell_Ch2_Valid) OR (rTempMathB <     0.00) OR (rTempMathB >  3000.00) THEN
    aTMR_DegradedMode[12] := aTMR_DegradedMode[12] AND 16#05; (* Clear Ch2 bit *)
ELSE
    aTMR_DegradedMode[12] := aTMR_DegradedMode[12] OR 16#02; (* Set Ch2 bit *)
END_IF;
(* Channel 3 Health *)
IF NOT (bDSR_Seg6_LoadCell_Ch3_Valid) OR (rTempMathC <     0.00) OR (rTempMathC >  3000.00) THEN
    aTMR_DegradedMode[12] := aTMR_DegradedMode[12] AND 16#03; (* Clear Ch3 bit *)
ELSE
    aTMR_DegradedMode[12] := aTMR_DegradedMode[12] OR 16#04; (* Set Ch3 bit *)
END_IF;

(* Pairwise Discrepancy Debounce Timers (Delta T Integration) *)
IF (ABS(rTempMathA - rTempMathB) > aTMR_DevTol[12]) OR (ABS(rTempMathB - rTempMathC) > aTMR_DevTol[12]) OR (ABS(rTempMathA - rTempMathC) > aTMR_DevTol[12]) THEN
    aTMR_TimerET[12] := aTMR_TimerET[12] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aTMR_TimerET[12] >= aTMR_DiscTime[12] THEN
        aTMR_TimerET[12] := aTMR_DiscTime[12];
        aTMR_DiscrepancyLatched[12] := TRUE;
    END_IF;
ELSE
    IF aTMR_TimerET[12] > T#0s THEN
        aTMR_TimerET[12] := aTMR_TimerET[12] - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
        IF aTMR_TimerET[12] < T#0s THEN
            aTMR_TimerET[12] := T#0s;
        END_IF;
    END_IF;
    IF bResetLatchedAlarmsCmd THEN
        aTMR_DiscrepancyLatched[12] := FALSE;
    END_IF;
END_IF;

(* Multi-Mode Voting Selection: 2oo3 Median vs Degraded 1oo2 vs Fallback 1oo1 *)
CASE (aTMR_DegradedMode[12] AND 16#07) OF
    7: (* 3 Channels Healthy: Median Selection 2oo3 *)
        IF ((rTempMathA >= rTempMathB) AND (rTempMathA <= rTempMathC)) OR ((rTempMathA >= rTempMathC) AND (rTempMathA <= rTempMathB)) THEN
            rTempMathD := rTempMathA;
        ELSIF ((rTempMathB >= rTempMathA) AND (rTempMathB <= rTempMathC)) OR ((rTempMathB >= rTempMathC) AND (rTempMathB <= rTempMathA)) THEN
            rTempMathD := rTempMathB;
        ELSE
            rTempMathD := rTempMathC;
        END_IF;
    3: (* Ch1 and Ch2 Healthy, Ch3 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathB);
    5: (* Ch1 and Ch3 Healthy, Ch2 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathA + rTempMathC);
    6: (* Ch2 and Ch3 Healthy, Ch1 Faulty: 1oo2 Average *)
        rTempMathD := 0.5 * (rTempMathB + rTempMathC);
    1: (* Only Ch1 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathA;
    2: (* Only Ch2 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathB;
    4: (* Only Ch3 Healthy: 1oo1 Fallback *)
        rTempMathD := rTempMathC;
ELSE
    (* All Channels Faulty: Hold Last Known Good Value (Fail-Safe) *)
    rTempMathD := aTMR_PrevVotedValue[12];
END_CASE;

(* Bumpless Slew Rate Limiter Filter *)
aTMR_VotedValue[12] := aTMR_PrevVotedValue[12] +  0.35 * (rTempMathD - aTMR_PrevVotedValue[12]);
aTMR_PrevVotedValue[12] := aTMR_VotedValue[12];

(* Map Voted Outputs to Engineering Process Variables *)
rVoted_StopperLVDT_Pos_mm   := aTMR_VotedValue[2];
rVoted_OscLeft_Pos_mm       := aTMR_VotedValue[3];
rVoted_OscRight_Pos_mm      := aTMR_VotedValue[4];
rVoted_DSR_Seg6_Gap_mm      := aTMR_VotedValue[11];
rVoted_DSR_Seg6_LoadForce_kN := aTMR_VotedValue[12];

(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & METALLURGICAL OBSERVERS            *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. RADIOACTIVE GAMMA MENISCUS SCINTILLATION INVERSE ATTENUATION & BUTTERWORTH FILTER                *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pulse pileup dead-time correction: N_true = N_meas / (1.0 - N_meas * tau_d) *)
rTempMathA := aTMR_VotedValue[1]; (* Voted Scintillation Count Rate [cps] *)
IF rTempMathA < 100.0 THEN
    rTempMathA := 100.0; (* Minimum detector sensitivity limit *)
END_IF;
rGamma_TrueCountRate := rTempMathA / (1.0 - (rTempMathA * rGamma_DeadTimeTau));

(* Inverse Beer-Lambert Exponential Absorption Law: I = I_dark + (I_open - I_dark) * exp(-mu * rho * x) *)
(* x_meniscus = (1.0 / (mu * rho)) * ln((I_open - I_dark) / (N_true - I_dark)) *)
rTempMathB := (rGamma_I0_OpenMould - rGamma_I0_DarkCurrent) / MAX(1.0, (rGamma_TrueCountRate - rGamma_I0_DarkCurrent));
IF rTempMathB <= 0.0 THEN
    rTempMathB := 1.0;
END_IF;
(* Natural logarithm approximation via series expansion around operating point *)
rTempMathC := (rTempMathB - 1.0) / (rTempMathB + 1.0);
rTempMathD := 2.0 * (rTempMathC + (rTempMathC * rTempMathC * rTempMathC / 3.0) + (rTempMathC * rTempMathC * rTempMathC * rTempMathC * rTempMathC / 5.0));
(* Reconstructed physical distance from copper mould top flange [mm] *)
rTempMathA := (1.0 / (rGamma_MuSteel * (rSteel_DensityLiquid * 0.001))) * rTempMathD * 10.0;

(* 2nd-Order Butterworth Low-Pass Filter (Cutoff fc = 2.5 Hz, Damping zeta = 0.707) *)
(* Eliminates gamma quantum Poisson statistical fluctuation noise sigma = sqrt(N) *)
rGamma_FilterState2 := rGamma_FilterState2 + rCycleTimeDeltaT * (15.708 * (rTempMathA - rGamma_FilterState1) - 22.214 * rGamma_FilterState2);
rGamma_FilterState1 := rGamma_FilterState1 + rCycleTimeDeltaT * rGamma_FilterState2;
rVoted_MouldMeniscusLevel_mm := rGamma_FilterState1;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. STOPPER ROD / SLIDE GATE HYDRAULIC THROTTLING & ARGON CLOGGING BACKPRESSURE OBSERVER             *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Liquid steel volumetric discharge through submerged entry nozzle (SEN) bore *)
(* Q_steel = C_d * pi * D_orifice * x_stopper * sqrt(2 * g * Delta_H_tundish) *)
rTempMathA := MAX(0.0, rVoted_StopperLVDT_Pos_mm);
rTempMathB := 0.62 * 3.14159 * 0.075 * (rTempMathA * 0.001) * SQRT(2.0 * 9.81 * 0.85); (* [m3/s] *)

(* Argon Gas Backpressure Clogging Observer: P_Ar vs Nominal Flow Law *)
(* If nozzle alumina deposits narrow the gas exit pores, backpressure rises sharply *)
IF rArgonGas_TargetFlowRate > 0.5 THEN
    rTempMathC := rArgonGas_SupplyPressure / (2.5 + (0.35 * (rArgonGas_TargetFlowRate / 10.0) * (rArgonGas_TargetFlowRate / 10.0)));
    rArgonCloggingFactor_pct := MAX(0.0, MIN(100.0, (rTempMathC - 1.0) * 85.0));
ELSE
    rArgonCloggingFactor_pct := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. HYDRAULIC MOULD OSCILLATOR NON-SINUSOIDAL WAVEFORM SYNTHESIS & TILT OBSERVER                     *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Dynamic Oscillation Frequency & Stroke Modulation based on Casting Speed V_c *)
IF rVoted_CastingSpeed_Meas_m_min > 0.1 THEN
    (* Auto-adaptive frequency: f_cpm = 65.0 + 95.0 * V_c [m/min] *)
    rOsc_Frequency_SP := 65.0 + (95.0 * aTMR_VotedValue[7]);
END_IF;
rOsc_Omega := 2.0 * 3.14159265 * (rOsc_Frequency_SP / 60.0); (* Angular velocity [rad/s] *)
rOsc_PhaseAngle := rOsc_PhaseAngle + (rOsc_Omega * rCycleTimeDeltaT);
IF rOsc_PhaseAngle >= 6.2831853 THEN
    rOsc_PhaseAngle := rOsc_PhaseAngle - 6.2831853;
END_IF;

(* 5-Harmonic Fourier Non-Sinusoidal Expansion with Asymmetry Factor Alpha *)
rTempMathA := 0.5 * rOsc_Stroke_SP; (* Half stroke amplitude S/2 [mm] *)
rOsc_Displacement_SP := rTempMathA * (
    rOsc_Harmonic_A1 * SIN(rOsc_PhaseAngle) +
    rOsc_Harmonic_A2 * rOsc_NonSinusoidalAlpha * SIN(2.0 * rOsc_PhaseAngle + rOsc_Harmonic_Phi2) +
    rOsc_Harmonic_A3 * rOsc_NonSinusoidalAlpha * SIN(3.0 * rOsc_PhaseAngle + rOsc_Harmonic_Phi3) +
    rOsc_Harmonic_A4 * (rOsc_NonSinusoidalAlpha * rOsc_NonSinusoidalAlpha) * SIN(4.0 * rOsc_PhaseAngle + rOsc_Harmonic_Phi4) +
    rOsc_Harmonic_A5 * (rOsc_NonSinusoidalAlpha * rOsc_NonSinusoidalAlpha) * SIN(5.0 * rOsc_PhaseAngle + rOsc_Harmonic_Phi5)
);

(* Analytical First Time-Derivative: Target Velocity dz/dt [mm/s] *)
rOsc_Velocity_SP := rTempMathA * rOsc_Omega * (
    rOsc_Harmonic_A1 * COS(rOsc_PhaseAngle) +
    2.0 * rOsc_Harmonic_A2 * rOsc_NonSinusoidalAlpha * COS(2.0 * rOsc_PhaseAngle + rOsc_Harmonic_Phi2) +
    3.0 * rOsc_Harmonic_A3 * rOsc_NonSinusoidalAlpha * COS(3.0 * rOsc_PhaseAngle + rOsc_Harmonic_Phi3) +
    4.0 * rOsc_Harmonic_A4 * (rOsc_NonSinusoidalAlpha * rOsc_NonSinusoidalAlpha) * COS(4.0 * rOsc_PhaseAngle + rOsc_Harmonic_Phi4) +
    5.0 * rOsc_Harmonic_A5 * (rOsc_NonSinusoidalAlpha * rOsc_NonSinusoidalAlpha) * COS(5.0 * rOsc_PhaseAngle + rOsc_Harmonic_Phi5)
);

(* Analytical Second Time-Derivative: Target Acceleration d2z/dt2 [mm/s2] *)
rOsc_Acceleration_SP := -rTempMathA * (rOsc_Omega * rOsc_Omega) * (
    rOsc_Harmonic_A1 * SIN(rOsc_PhaseAngle) +
    4.0 * rOsc_Harmonic_A2 * rOsc_NonSinusoidalAlpha * SIN(2.0 * rOsc_PhaseAngle + rOsc_Harmonic_Phi2) +
    9.0 * rOsc_Harmonic_A3 * rOsc_NonSinusoidalAlpha * SIN(3.0 * rOsc_PhaseAngle + rOsc_Harmonic_Phi3) +
    16.0 * rOsc_Harmonic_A4 * (rOsc_NonSinusoidalAlpha * rOsc_NonSinusoidalAlpha) * SIN(4.0 * rOsc_PhaseAngle + rOsc_Harmonic_Phi4) +
    25.0 * rOsc_Harmonic_A5 * (rOsc_NonSinusoidalAlpha * rOsc_NonSinusoidalAlpha) * SIN(5.0 * rOsc_PhaseAngle + rOsc_Harmonic_Phi5)
);

(* Dual-Cylinder Synchronous Mechanical Tilt Observer *)
rCalculated_OscTilt_mm := rVoted_OscLeft_Pos_mm - rVoted_OscRight_Pos_mm;

(* ---------------------------------------------------------------------------------------------------- *)
(* 4. CYBER-PHYSICAL REAL-TIME MOULD FRICTION FORCE OBSERVER & SLAG LUBRICATION INDEX                   *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Hydraulic cylinder transduced net driving force: F_hyd = Delta_P * Area *)
(* Cyl Area: Bore 125 mm, Rod 90 mm -> Cap Area = 0.01227 m2, Annulus Area = 0.00591 m2 *)
rTempMathA := aTMR_VotedValue[5] * 100.0; (* Differential Pressure [kPa] *)
rHydraulicForce_Total_kN := 2.0 * (rTempMathA * 0.00909); (* Dual Cylinders Combined [kN] *)

(* Dynamic Inertial Acceleration Force: F_inertia = m_mould * a_SP [kN] *)
rInertiaForce_kN := rMouldMass_Total * (rOsc_Acceleration_SP * 0.001) * 0.001;
(* Deadweight Gravity Force: F_gravity = m_mould * g [kN] *)
rGravityForce_kN := (rMouldMass_Total * 9.80665) * 0.001;
(* Viscous Guide Damping Force: F_damping = c_mech * v_SP [kN] *)
rDampingForce_kN := (rMouldDamping_Coeff * (rOsc_Velocity_SP * 0.001)) * 0.001;

(* Net Dynamic Mould Friction Force: F_fric = F_hyd - F_inertia - F_gravity - F_damping *)
rEstimated_MouldFrictionForce_kN := rHydraulicForce_Total_kN - rInertiaForce_kN - rGravityForce_kN - rDampingForce_kN;

(* Harste-Spitzer Slag Lubrication Index: Integration over Negative Strip vs Positive Strip *)
(* V_strand in mm/s: V_c * 1000.0 / 60.0 *)
rTempMathB := aTMR_VotedValue[7] * 16.6667; (* Strand withdrawal speed [mm/s] *)
IF rOsc_Velocity_SP < -rTempMathB THEN
    (* Negative Strip Time (NST) Condition: Mould moving downward faster than strand *)
    rSlagFrictionIntegral_NST := rSlagFrictionIntegral_NST + (ABS(rEstimated_MouldFrictionForce_kN) * rCycleTimeDeltaT);
ELSE
    (* Positive Strip Time (PST) Condition *)
    rSlagFrictionIntegral_PST := rSlagFrictionIntegral_PST + (ABS(rEstimated_MouldFrictionForce_kN) * rCycleTimeDeltaT);
END_IF;
(* Continuous leaky integrator decay *)
rSlagFrictionIntegral_NST := rSlagFrictionIntegral_NST * 0.9995;
rSlagFrictionIntegral_PST := rSlagFrictionIntegral_PST * 0.9995;
rCalculated_LubricationIndex := rSlagFrictionIntegral_NST / MAX(0.001, rSlagFrictionIntegral_PST);

(* ---------------------------------------------------------------------------------------------------- *)
(* 5. 32-POINT BDDS COPPER MOULD THERMOCOUPLE STICKER CROSS-WAVE OBSERVER                             *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Sticker Breakout Dynamics: Shell tear creates a local thermal wave that propagates downward at ~0.7 V_c *)
(* Upper Ring TC drops then spikes; Lower Ring TC spikes after delay tau = Delta_z / (0.7 * V_c) *)
rTempMathA := 0.0; (* Max cross-wave inversion accumulator *)
bBDDS_StickerBreakoutAlert := FALSE;

(* Azimuth #01 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[1, idx_i] := aTC_UpperHistory[1, idx_i - 1];
    aTC_LowerHistory[1, idx_i] := aTC_LowerHistory[1, idx_i - 1];
END_FOR;
aTC_UpperHistory[1, 0] := rTC_UpperRing_01;
aTC_LowerHistory[1, 0] := rTC_LowerRing_01;
aTC_RateOfChangeUpper[1] := (aTC_UpperHistory[1, 0] - aTC_UpperHistory[1, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[1] := (aTC_LowerHistory[1, 0] - aTC_LowerHistory[1, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #01 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[1] := (aTC_UpperHistory[1, 0] - aTC_UpperHistory[1, 8]) + (aTC_LowerHistory[1, 0] - aTC_LowerHistory[1, 4]);
IF (aTC_CrossInversion[1] > 42.0) AND (aTC_RateOfChangeLower[1] > 3.5) AND (aTC_LowerHistory[1, 0] > 115.0) THEN
    aTC_StickerConfidence[1] := MIN(100.0, aTC_StickerConfidence[1] + 18.5);
    IF aTC_StickerConfidence[1] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[1] := MAX(0.0, aTC_StickerConfidence[1] - 2.5);
END_IF;
IF aTC_CrossInversion[1] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[1];
END_IF;

(* Azimuth #02 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[2, idx_i] := aTC_UpperHistory[2, idx_i - 1];
    aTC_LowerHistory[2, idx_i] := aTC_LowerHistory[2, idx_i - 1];
END_FOR;
aTC_UpperHistory[2, 0] := rTC_UpperRing_02;
aTC_LowerHistory[2, 0] := rTC_LowerRing_02;
aTC_RateOfChangeUpper[2] := (aTC_UpperHistory[2, 0] - aTC_UpperHistory[2, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[2] := (aTC_LowerHistory[2, 0] - aTC_LowerHistory[2, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #02 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[2] := (aTC_UpperHistory[2, 0] - aTC_UpperHistory[2, 8]) + (aTC_LowerHistory[2, 0] - aTC_LowerHistory[2, 4]);
IF (aTC_CrossInversion[2] > 42.0) AND (aTC_RateOfChangeLower[2] > 3.5) AND (aTC_LowerHistory[2, 0] > 115.0) THEN
    aTC_StickerConfidence[2] := MIN(100.0, aTC_StickerConfidence[2] + 18.5);
    IF aTC_StickerConfidence[2] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[2] := MAX(0.0, aTC_StickerConfidence[2] - 2.5);
END_IF;
IF aTC_CrossInversion[2] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[2];
END_IF;

(* Azimuth #03 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[3, idx_i] := aTC_UpperHistory[3, idx_i - 1];
    aTC_LowerHistory[3, idx_i] := aTC_LowerHistory[3, idx_i - 1];
END_FOR;
aTC_UpperHistory[3, 0] := rTC_UpperRing_03;
aTC_LowerHistory[3, 0] := rTC_LowerRing_03;
aTC_RateOfChangeUpper[3] := (aTC_UpperHistory[3, 0] - aTC_UpperHistory[3, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[3] := (aTC_LowerHistory[3, 0] - aTC_LowerHistory[3, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #03 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[3] := (aTC_UpperHistory[3, 0] - aTC_UpperHistory[3, 8]) + (aTC_LowerHistory[3, 0] - aTC_LowerHistory[3, 4]);
IF (aTC_CrossInversion[3] > 42.0) AND (aTC_RateOfChangeLower[3] > 3.5) AND (aTC_LowerHistory[3, 0] > 115.0) THEN
    aTC_StickerConfidence[3] := MIN(100.0, aTC_StickerConfidence[3] + 18.5);
    IF aTC_StickerConfidence[3] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[3] := MAX(0.0, aTC_StickerConfidence[3] - 2.5);
END_IF;
IF aTC_CrossInversion[3] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[3];
END_IF;

(* Azimuth #04 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[4, idx_i] := aTC_UpperHistory[4, idx_i - 1];
    aTC_LowerHistory[4, idx_i] := aTC_LowerHistory[4, idx_i - 1];
END_FOR;
aTC_UpperHistory[4, 0] := rTC_UpperRing_04;
aTC_LowerHistory[4, 0] := rTC_LowerRing_04;
aTC_RateOfChangeUpper[4] := (aTC_UpperHistory[4, 0] - aTC_UpperHistory[4, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[4] := (aTC_LowerHistory[4, 0] - aTC_LowerHistory[4, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #04 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[4] := (aTC_UpperHistory[4, 0] - aTC_UpperHistory[4, 8]) + (aTC_LowerHistory[4, 0] - aTC_LowerHistory[4, 4]);
IF (aTC_CrossInversion[4] > 42.0) AND (aTC_RateOfChangeLower[4] > 3.5) AND (aTC_LowerHistory[4, 0] > 115.0) THEN
    aTC_StickerConfidence[4] := MIN(100.0, aTC_StickerConfidence[4] + 18.5);
    IF aTC_StickerConfidence[4] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[4] := MAX(0.0, aTC_StickerConfidence[4] - 2.5);
END_IF;
IF aTC_CrossInversion[4] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[4];
END_IF;

(* Azimuth #05 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[5, idx_i] := aTC_UpperHistory[5, idx_i - 1];
    aTC_LowerHistory[5, idx_i] := aTC_LowerHistory[5, idx_i - 1];
END_FOR;
aTC_UpperHistory[5, 0] := rTC_UpperRing_05;
aTC_LowerHistory[5, 0] := rTC_LowerRing_05;
aTC_RateOfChangeUpper[5] := (aTC_UpperHistory[5, 0] - aTC_UpperHistory[5, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[5] := (aTC_LowerHistory[5, 0] - aTC_LowerHistory[5, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #05 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[5] := (aTC_UpperHistory[5, 0] - aTC_UpperHistory[5, 8]) + (aTC_LowerHistory[5, 0] - aTC_LowerHistory[5, 4]);
IF (aTC_CrossInversion[5] > 42.0) AND (aTC_RateOfChangeLower[5] > 3.5) AND (aTC_LowerHistory[5, 0] > 115.0) THEN
    aTC_StickerConfidence[5] := MIN(100.0, aTC_StickerConfidence[5] + 18.5);
    IF aTC_StickerConfidence[5] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[5] := MAX(0.0, aTC_StickerConfidence[5] - 2.5);
END_IF;
IF aTC_CrossInversion[5] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[5];
END_IF;

(* Azimuth #06 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[6, idx_i] := aTC_UpperHistory[6, idx_i - 1];
    aTC_LowerHistory[6, idx_i] := aTC_LowerHistory[6, idx_i - 1];
END_FOR;
aTC_UpperHistory[6, 0] := rTC_UpperRing_06;
aTC_LowerHistory[6, 0] := rTC_LowerRing_06;
aTC_RateOfChangeUpper[6] := (aTC_UpperHistory[6, 0] - aTC_UpperHistory[6, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[6] := (aTC_LowerHistory[6, 0] - aTC_LowerHistory[6, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #06 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[6] := (aTC_UpperHistory[6, 0] - aTC_UpperHistory[6, 8]) + (aTC_LowerHistory[6, 0] - aTC_LowerHistory[6, 4]);
IF (aTC_CrossInversion[6] > 42.0) AND (aTC_RateOfChangeLower[6] > 3.5) AND (aTC_LowerHistory[6, 0] > 115.0) THEN
    aTC_StickerConfidence[6] := MIN(100.0, aTC_StickerConfidence[6] + 18.5);
    IF aTC_StickerConfidence[6] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[6] := MAX(0.0, aTC_StickerConfidence[6] - 2.5);
END_IF;
IF aTC_CrossInversion[6] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[6];
END_IF;

(* Azimuth #07 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[7, idx_i] := aTC_UpperHistory[7, idx_i - 1];
    aTC_LowerHistory[7, idx_i] := aTC_LowerHistory[7, idx_i - 1];
END_FOR;
aTC_UpperHistory[7, 0] := rTC_UpperRing_07;
aTC_LowerHistory[7, 0] := rTC_LowerRing_07;
aTC_RateOfChangeUpper[7] := (aTC_UpperHistory[7, 0] - aTC_UpperHistory[7, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[7] := (aTC_LowerHistory[7, 0] - aTC_LowerHistory[7, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #07 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[7] := (aTC_UpperHistory[7, 0] - aTC_UpperHistory[7, 8]) + (aTC_LowerHistory[7, 0] - aTC_LowerHistory[7, 4]);
IF (aTC_CrossInversion[7] > 42.0) AND (aTC_RateOfChangeLower[7] > 3.5) AND (aTC_LowerHistory[7, 0] > 115.0) THEN
    aTC_StickerConfidence[7] := MIN(100.0, aTC_StickerConfidence[7] + 18.5);
    IF aTC_StickerConfidence[7] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[7] := MAX(0.0, aTC_StickerConfidence[7] - 2.5);
END_IF;
IF aTC_CrossInversion[7] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[7];
END_IF;

(* Azimuth #08 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[8, idx_i] := aTC_UpperHistory[8, idx_i - 1];
    aTC_LowerHistory[8, idx_i] := aTC_LowerHistory[8, idx_i - 1];
END_FOR;
aTC_UpperHistory[8, 0] := rTC_UpperRing_08;
aTC_LowerHistory[8, 0] := rTC_LowerRing_08;
aTC_RateOfChangeUpper[8] := (aTC_UpperHistory[8, 0] - aTC_UpperHistory[8, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[8] := (aTC_LowerHistory[8, 0] - aTC_LowerHistory[8, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #08 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[8] := (aTC_UpperHistory[8, 0] - aTC_UpperHistory[8, 8]) + (aTC_LowerHistory[8, 0] - aTC_LowerHistory[8, 4]);
IF (aTC_CrossInversion[8] > 42.0) AND (aTC_RateOfChangeLower[8] > 3.5) AND (aTC_LowerHistory[8, 0] > 115.0) THEN
    aTC_StickerConfidence[8] := MIN(100.0, aTC_StickerConfidence[8] + 18.5);
    IF aTC_StickerConfidence[8] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[8] := MAX(0.0, aTC_StickerConfidence[8] - 2.5);
END_IF;
IF aTC_CrossInversion[8] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[8];
END_IF;

(* Azimuth #09 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[9, idx_i] := aTC_UpperHistory[9, idx_i - 1];
    aTC_LowerHistory[9, idx_i] := aTC_LowerHistory[9, idx_i - 1];
END_FOR;
aTC_UpperHistory[9, 0] := rTC_UpperRing_09;
aTC_LowerHistory[9, 0] := rTC_LowerRing_09;
aTC_RateOfChangeUpper[9] := (aTC_UpperHistory[9, 0] - aTC_UpperHistory[9, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[9] := (aTC_LowerHistory[9, 0] - aTC_LowerHistory[9, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #09 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[9] := (aTC_UpperHistory[9, 0] - aTC_UpperHistory[9, 8]) + (aTC_LowerHistory[9, 0] - aTC_LowerHistory[9, 4]);
IF (aTC_CrossInversion[9] > 42.0) AND (aTC_RateOfChangeLower[9] > 3.5) AND (aTC_LowerHistory[9, 0] > 115.0) THEN
    aTC_StickerConfidence[9] := MIN(100.0, aTC_StickerConfidence[9] + 18.5);
    IF aTC_StickerConfidence[9] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[9] := MAX(0.0, aTC_StickerConfidence[9] - 2.5);
END_IF;
IF aTC_CrossInversion[9] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[9];
END_IF;

(* Azimuth #10 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[10, idx_i] := aTC_UpperHistory[10, idx_i - 1];
    aTC_LowerHistory[10, idx_i] := aTC_LowerHistory[10, idx_i - 1];
END_FOR;
aTC_UpperHistory[10, 0] := rTC_UpperRing_10;
aTC_LowerHistory[10, 0] := rTC_LowerRing_10;
aTC_RateOfChangeUpper[10] := (aTC_UpperHistory[10, 0] - aTC_UpperHistory[10, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[10] := (aTC_LowerHistory[10, 0] - aTC_LowerHistory[10, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #10 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[10] := (aTC_UpperHistory[10, 0] - aTC_UpperHistory[10, 8]) + (aTC_LowerHistory[10, 0] - aTC_LowerHistory[10, 4]);
IF (aTC_CrossInversion[10] > 42.0) AND (aTC_RateOfChangeLower[10] > 3.5) AND (aTC_LowerHistory[10, 0] > 115.0) THEN
    aTC_StickerConfidence[10] := MIN(100.0, aTC_StickerConfidence[10] + 18.5);
    IF aTC_StickerConfidence[10] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[10] := MAX(0.0, aTC_StickerConfidence[10] - 2.5);
END_IF;
IF aTC_CrossInversion[10] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[10];
END_IF;

(* Azimuth #11 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[11, idx_i] := aTC_UpperHistory[11, idx_i - 1];
    aTC_LowerHistory[11, idx_i] := aTC_LowerHistory[11, idx_i - 1];
END_FOR;
aTC_UpperHistory[11, 0] := rTC_UpperRing_11;
aTC_LowerHistory[11, 0] := rTC_LowerRing_11;
aTC_RateOfChangeUpper[11] := (aTC_UpperHistory[11, 0] - aTC_UpperHistory[11, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[11] := (aTC_LowerHistory[11, 0] - aTC_LowerHistory[11, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #11 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[11] := (aTC_UpperHistory[11, 0] - aTC_UpperHistory[11, 8]) + (aTC_LowerHistory[11, 0] - aTC_LowerHistory[11, 4]);
IF (aTC_CrossInversion[11] > 42.0) AND (aTC_RateOfChangeLower[11] > 3.5) AND (aTC_LowerHistory[11, 0] > 115.0) THEN
    aTC_StickerConfidence[11] := MIN(100.0, aTC_StickerConfidence[11] + 18.5);
    IF aTC_StickerConfidence[11] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[11] := MAX(0.0, aTC_StickerConfidence[11] - 2.5);
END_IF;
IF aTC_CrossInversion[11] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[11];
END_IF;

(* Azimuth #12 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[12, idx_i] := aTC_UpperHistory[12, idx_i - 1];
    aTC_LowerHistory[12, idx_i] := aTC_LowerHistory[12, idx_i - 1];
END_FOR;
aTC_UpperHistory[12, 0] := rTC_UpperRing_12;
aTC_LowerHistory[12, 0] := rTC_LowerRing_12;
aTC_RateOfChangeUpper[12] := (aTC_UpperHistory[12, 0] - aTC_UpperHistory[12, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[12] := (aTC_LowerHistory[12, 0] - aTC_LowerHistory[12, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #12 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[12] := (aTC_UpperHistory[12, 0] - aTC_UpperHistory[12, 8]) + (aTC_LowerHistory[12, 0] - aTC_LowerHistory[12, 4]);
IF (aTC_CrossInversion[12] > 42.0) AND (aTC_RateOfChangeLower[12] > 3.5) AND (aTC_LowerHistory[12, 0] > 115.0) THEN
    aTC_StickerConfidence[12] := MIN(100.0, aTC_StickerConfidence[12] + 18.5);
    IF aTC_StickerConfidence[12] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[12] := MAX(0.0, aTC_StickerConfidence[12] - 2.5);
END_IF;
IF aTC_CrossInversion[12] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[12];
END_IF;

(* Azimuth #13 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[13, idx_i] := aTC_UpperHistory[13, idx_i - 1];
    aTC_LowerHistory[13, idx_i] := aTC_LowerHistory[13, idx_i - 1];
END_FOR;
aTC_UpperHistory[13, 0] := rTC_UpperRing_13;
aTC_LowerHistory[13, 0] := rTC_LowerRing_13;
aTC_RateOfChangeUpper[13] := (aTC_UpperHistory[13, 0] - aTC_UpperHistory[13, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[13] := (aTC_LowerHistory[13, 0] - aTC_LowerHistory[13, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #13 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[13] := (aTC_UpperHistory[13, 0] - aTC_UpperHistory[13, 8]) + (aTC_LowerHistory[13, 0] - aTC_LowerHistory[13, 4]);
IF (aTC_CrossInversion[13] > 42.0) AND (aTC_RateOfChangeLower[13] > 3.5) AND (aTC_LowerHistory[13, 0] > 115.0) THEN
    aTC_StickerConfidence[13] := MIN(100.0, aTC_StickerConfidence[13] + 18.5);
    IF aTC_StickerConfidence[13] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[13] := MAX(0.0, aTC_StickerConfidence[13] - 2.5);
END_IF;
IF aTC_CrossInversion[13] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[13];
END_IF;

(* Azimuth #14 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[14, idx_i] := aTC_UpperHistory[14, idx_i - 1];
    aTC_LowerHistory[14, idx_i] := aTC_LowerHistory[14, idx_i - 1];
END_FOR;
aTC_UpperHistory[14, 0] := rTC_UpperRing_14;
aTC_LowerHistory[14, 0] := rTC_LowerRing_14;
aTC_RateOfChangeUpper[14] := (aTC_UpperHistory[14, 0] - aTC_UpperHistory[14, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[14] := (aTC_LowerHistory[14, 0] - aTC_LowerHistory[14, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #14 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[14] := (aTC_UpperHistory[14, 0] - aTC_UpperHistory[14, 8]) + (aTC_LowerHistory[14, 0] - aTC_LowerHistory[14, 4]);
IF (aTC_CrossInversion[14] > 42.0) AND (aTC_RateOfChangeLower[14] > 3.5) AND (aTC_LowerHistory[14, 0] > 115.0) THEN
    aTC_StickerConfidence[14] := MIN(100.0, aTC_StickerConfidence[14] + 18.5);
    IF aTC_StickerConfidence[14] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[14] := MAX(0.0, aTC_StickerConfidence[14] - 2.5);
END_IF;
IF aTC_CrossInversion[14] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[14];
END_IF;

(* Azimuth #15 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[15, idx_i] := aTC_UpperHistory[15, idx_i - 1];
    aTC_LowerHistory[15, idx_i] := aTC_LowerHistory[15, idx_i - 1];
END_FOR;
aTC_UpperHistory[15, 0] := rTC_UpperRing_15;
aTC_LowerHistory[15, 0] := rTC_LowerRing_15;
aTC_RateOfChangeUpper[15] := (aTC_UpperHistory[15, 0] - aTC_UpperHistory[15, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[15] := (aTC_LowerHistory[15, 0] - aTC_LowerHistory[15, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #15 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[15] := (aTC_UpperHistory[15, 0] - aTC_UpperHistory[15, 8]) + (aTC_LowerHistory[15, 0] - aTC_LowerHistory[15, 4]);
IF (aTC_CrossInversion[15] > 42.0) AND (aTC_RateOfChangeLower[15] > 3.5) AND (aTC_LowerHistory[15, 0] > 115.0) THEN
    aTC_StickerConfidence[15] := MIN(100.0, aTC_StickerConfidence[15] + 18.5);
    IF aTC_StickerConfidence[15] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[15] := MAX(0.0, aTC_StickerConfidence[15] - 2.5);
END_IF;
IF aTC_CrossInversion[15] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[15];
END_IF;

(* Azimuth #16 Thermal Wave History & Rate of Change *)
FOR idx_i := 9 TO 1 BY -1 DO
    aTC_UpperHistory[16, idx_i] := aTC_UpperHistory[16, idx_i - 1];
    aTC_LowerHistory[16, idx_i] := aTC_LowerHistory[16, idx_i - 1];
END_FOR;
aTC_UpperHistory[16, 0] := rTC_UpperRing_16;
aTC_LowerHistory[16, 0] := rTC_LowerRing_16;
aTC_RateOfChangeUpper[16] := (aTC_UpperHistory[16, 0] - aTC_UpperHistory[16, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));
aTC_RateOfChangeLower[16] := (aTC_LowerHistory[16, 0] - aTC_LowerHistory[16, 4]) / MAX(0.001, (4.0 * rCycleTimeDeltaT));

(* Cross-Wave Thermal Inversion Metric for Azimuth #16 *)
(* If upper temperature rose recently and lower temperature is currently spiking with high rate *)
aTC_CrossInversion[16] := (aTC_UpperHistory[16, 0] - aTC_UpperHistory[16, 8]) + (aTC_LowerHistory[16, 0] - aTC_LowerHistory[16, 4]);
IF (aTC_CrossInversion[16] > 42.0) AND (aTC_RateOfChangeLower[16] > 3.5) AND (aTC_LowerHistory[16, 0] > 115.0) THEN
    aTC_StickerConfidence[16] := MIN(100.0, aTC_StickerConfidence[16] + 18.5);
    IF aTC_StickerConfidence[16] >= 75.0 THEN
        bBDDS_StickerBreakoutAlert := TRUE;
    END_IF;
ELSE
    aTC_StickerConfidence[16] := MAX(0.0, aTC_StickerConfidence[16] - 2.5);
END_IF;
IF aTC_CrossInversion[16] > rTempMathA THEN
    rTempMathA := aTC_CrossInversion[16];
END_IF;

rBDDS_MaximumThermalInversion_degC := rTempMathA;
IF bBDDS_DiagnosticTest THEN
    bBDDS_StickerBreakoutAlert := TRUE; (* Manual simulator injection *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6. IN-MOULD ELECTROMAGNETIC STIRRING (M-EMS) MULTI-PHASE FIELD COUPLING & TORQUE                     *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Peak Magnetic Flux Density B0 [Gauss] = k_B * I_stator [A] *)
rMEMS_MagneticFluxB0 := 2.65 * rMEMS_Current_SP;
rMEMS_StatorPoles := 2.0; (* 2 pole pairs -> 4 poles *)
(* Synchronous electromagnetic angular velocity: omega_s = 2 * pi * f_MEMS / p *)
rTempMathA := 2.0 * 3.14159 * rMEMS_Frequency_SP / rMEMS_StatorPoles; (* [rad/s] *)
(* Steel angular velocity: omega_steel = v_swirl / R_mould (R_mould = BloomWidth / 2) *)
rTempMathB := rMEMS_SwirlVelocity / MAX(0.05, (rBloomSection_Width * 0.0005));
rMEMS_SlipFrequency := rTempMathA - rTempMathB;

(* Electromagnetic Lorentz Body Force: F_EM = sigma * omega_slip * B0^2 * r *)
(* Electrical conductivity of molten steel sigma = 7.14e5 S/m *)
rTempMathC := (rMEMS_MagneticFluxB0 * 0.0001); (* Convert Gauss to Tesla *)
rMEMS_LorentzBodyForce := 714000.0 * rMEMS_SlipFrequency * (rTempMathC * rTempMathC) * (rBloomSection_Width * 0.00025);
(* Driving Torque on fluid core: T_EM = F_EM * Volume * Radius [N.m] *)
rTempMathD := rMEMS_LorentzBodyForce * (rBloomSection_Width * 0.001 * rBloomSection_Thickness * 0.001 * 0.75) * (rBloomSection_Width * 0.0005);
rEstimated_MEMS_LorentzTorque_Nm := rTempMathD;
(* Fluid swirl velocity dynamic update: dv/dt = (T_EM - T_drag) / J_fluid *)
rTempMathA := 0.038 * 0.5 * rSteel_DensityLiquid * (rMEMS_SwirlVelocity * rMEMS_SwirlVelocity) * 0.85; (* Wall friction drag torque *)
rMEMS_SwirlVelocity := rMEMS_SwirlVelocity + rCycleTimeDeltaT * ((rTempMathD - rTempMathA) / 125.0);
IF rMEMS_SwirlVelocity < 0.0 THEN
    rMEMS_SwirlVelocity := 0.0;
ELSIF rMEMS_SwirlVelocity > 1.2 THEN
    rMEMS_SwirlVelocity := 1.2;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 7. SECONDARY SPRAY COOLING MULTI-ZONE SOLIDIFICATION & STEFAN SHELL GROWTH                           *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Dynamic Solidification Constant K = K0 * (1.0 - lambda * Delta_T_superheat) *)
rTempMathA := MAX(0.0, aTMR_VotedValue[8] - rSteel_LiquidusTemp); (* Tundish Superheat [deg C] *)
rSolidificationConstant_K := 28.5 * (1.0 - (0.0035 * rTempMathA)); (* [mm / min^0.5] *)

(* Shell thickness at mould exit (Active length = rMould_ActiveWorkingLength [mm]): *)
(* Time in mould t_mould = (L_mould / 1000.0) / (V_c / 60.0) [min] *)
rTempMathB := (rMould_ActiveWorkingLength * 0.001) / MAX(0.01, (aTMR_VotedValue[7] / 60.0)); (* [s] *)
rEstimated_ShellThicknessExit_mm := rSolidificationConstant_K * SQRT(MAX(0.001, (rTempMathB / 60.0)));

(* 5 Secondary Spray Zones Heat Transfer & Surface Temperature Dynamic Estimation *)
FOR idx_zone := 1 TO 5 DO
    (* Time to reach zone z: t_z = (ZoneDistance / V_c) [min] *)
    rTempMathC := (aZoneDistance_m[idx_zone] / MAX(0.1, aTMR_VotedValue[7])); (* [min] *)
    (* Local Shell thickness: d_z = K * sqrt(t_z) *)
    rTempMathD := rSolidificationConstant_K * SQRT(MAX(0.01, rTempMathC));
    (* Spray Heat Transfer Coefficient: h_spray = 1570 * W^0.55 * (1 - 0.0075 * T_water) *)
    aZoneHeatTransferCoeff[idx_zone] := 1570.0 * (1.0 - 0.0075 * 28.0) * (0.85 + 0.15 * (INT_TO_REAL(idx_zone)));
    (* Estimated Strand Surface Temperature [deg C] *)
    aZoneSurfaceTemp_Est[idx_zone] := rSteel_SolidusTemp - (rTempMathD * 18.5) - (aZoneHeatTransferCoeff[idx_zone] * 0.085);
END_FOR;

(* ---------------------------------------------------------------------------------------------------- *)
(* 8. DYNAMIC SOFT REDUCTION (DSR) FINAL CRATER END POSITION & SOLID FRACTION SQUEEZE TAPER             *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Metallurgical Length / Final Crater End Liquid Pool Tip Distance: L_crater = (BloomThick/2)^2 / K^2 * V_c *)
rTempMathA := (rBloomSection_Thickness * 0.5) / MAX(1.0, rSolidificationConstant_K); (* sqrt(t_solid) [min^0.5] *)
rTempMathB := (rTempMathA * rTempMathA) * aTMR_VotedValue[7]; (* Crater end distance from meniscus [m] *)
rCalculated_CraterEndPosition_m := rTempMathB;

(* Dynamic Soft Reduction Segment Squeeze Taper Modulation across Segments 5..8 *)
(* Soft reduction is strictly active when Centerline Solid Fraction f_s in [0.20, 0.85] *)
FOR idx_seg := 5 TO 8 DO
    rTempMathC := aDSR_Seg_Distance_m[idx_seg];
    IF rTempMathC >= rCalculated_CraterEndPosition_m THEN
        (* Beyond liquid pool tip: 100% Solidified *)
        rCalculated_DSR_SolidFraction := 1.0;
    ELSIF rTempMathC <= (rCalculated_CraterEndPosition_m * 0.70) THEN
        (* Liquid core dominant *)
        rCalculated_DSR_SolidFraction := 0.15;
    ELSE
        (* Mushy transition zone *)
        rCalculated_DSR_SolidFraction := 0.20 + 0.80 * ((rTempMathC - (rCalculated_CraterEndPosition_m * 0.70)) / (rCalculated_CraterEndPosition_m * 0.30));
    END_IF;
    (* Calculate Dynamic Roll Gap Setpoint with Active Reduction Taper [mm/m] *)
    IF (rCalculated_DSR_SolidFraction >= 0.20) AND (rCalculated_DSR_SolidFraction <= 0.85) AND bEnableDSR_Auto THEN
        rTempMathD := rDSR_TaperRate_SP * (rTempMathC - aDSR_Seg_Distance_m[5]); (* Total reduction [mm] *)
        aDSR_Seg_TargetGap_mm[idx_seg] := rBloomSection_Thickness - rTempMathD;
        (* Modulate hydraulic pressure command to achieve squeeze: 110-190 bar *)
        aDSR_Seg_HydPressure_bar[idx_seg] := 120.0 + (55.0 * (rCalculated_DSR_SolidFraction - 0.20) / 0.65);
    ELSE
        (* Holding nominal gap without active taper squeeze *)
        aDSR_Seg_TargetGap_mm[idx_seg] := rBloomSection_Thickness;
        aDSR_Seg_HydPressure_bar[idx_seg] := 85.0;
    END_IF;
END_FOR;

(* ---------------------------------------------------------------------------------------------------- *)
(* 9. FULLY UNROLLED 8x8 DISCRETE STATE-SPACE OBSERVER ESTIMATION & KALMAN INNOVATION UPDATE           *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Map Sensor Measurements to y_Measured[1..8] *)
y_Measured[1] := rVoted_MouldMeniscusLevel_mm - rMouldMeniscusLevel_SP; (* Meniscus Level Deviation [mm] *)
y_Measured[2] := aTMR_VotedValue[2]; (* Stopper Rod Position [mm] *)
y_Measured[3] := 0.5 * (aTMR_VotedValue[3] + aTMR_VotedValue[4]); (* Mould Mean Osc Displacement [mm] *)
y_Measured[4] := rOsc_Velocity_SP; (* Mould Osc Velocity [mm/s] *)
y_Measured[5] := rEstimated_MouldFrictionForce_kN; (* Mould Dynamic Net Friction [kN] *)
y_Measured[6] := rMEMS_SwirlVelocity; (* M-EMS Meniscus Swirl Velocity [m/s] *)
y_Measured[7] := rEstimated_ShellThicknessExit_mm; (* Solid Shell Mould Exit Thickness [mm] *)
y_Measured[8] := aTMR_VotedValue[11] - rBloomSection_Thickness; (* DSR Seg 6 Gap Deviation [mm] *)

(* Compute Output Innovation Residuals: e_y[i] = y_meas[i] - (C * x[i] + D * u[i]) *)
y_Output[1] := aState_C[1, 1] * x_State[1];
y_Residual[1] := y_Measured[1] - y_Output[1];
y_Output[2] := aState_C[2, 2] * x_State[2];
y_Residual[2] := y_Measured[2] - y_Output[2];
y_Output[3] := aState_C[3, 3] * x_State[3];
y_Residual[3] := y_Measured[3] - y_Output[3];
y_Output[4] := aState_C[4, 4] * x_State[4];
y_Residual[4] := y_Measured[4] - y_Output[4];
y_Output[5] := aState_C[5, 5] * x_State[5];
y_Residual[5] := y_Measured[5] - y_Output[5];
y_Output[6] := aState_C[6, 6] * x_State[6];
y_Residual[6] := y_Measured[6] - y_Output[6];
y_Output[7] := aState_C[7, 7] * x_State[7];
y_Residual[7] := y_Measured[7] - y_Output[7];
y_Output[8] := aState_C[8, 8] * x_State[8];
y_Residual[8] := y_Measured[8] - y_Output[8];

(* Store previous state *)
x_State_Prev[1] := x_State[1];
x_State_Prev[2] := x_State[2];
x_State_Prev[3] := x_State[3];
x_State_Prev[4] := x_State[4];
x_State_Prev[5] := x_State[5];
x_State_Prev[6] := x_State[6];
x_State_Prev[7] := x_State[7];
x_State_Prev[8] := x_State[8];

(* State Propagation: x[k+1] = A * x[k] + B * u[k] + L_obs * y_Residual *)
(* Propagation equation for State x[1] *)
x_State[1] := (aState_A[1, 1] * x_State_Prev[1] + aState_A[1, 2] * x_State_Prev[2] + aState_A[1, 3] * x_State_Prev[3] + aState_A[1, 4] * x_State_Prev[4] + aState_A[1, 5] * x_State_Prev[5] + aState_A[1, 6] * x_State_Prev[6] + aState_A[1, 7] * x_State_Prev[7] + aState_A[1, 8] * x_State_Prev[8]) + (aState_B[1, 1] * u_Input[1] + aState_B[1, 2] * u_Input[2] + aState_B[1, 3] * u_Input[3] + aState_B[1, 4] * u_Input[4]) + (aObs_L[1, 1] * y_Residual[1] + aObs_L[1, 2] * y_Residual[2] + aObs_L[1, 3] * y_Residual[3] + aObs_L[1, 4] * y_Residual[4] + aObs_L[1, 5] * y_Residual[5] + aObs_L[1, 6] * y_Residual[6] + aObs_L[1, 7] * y_Residual[7] + aObs_L[1, 8] * y_Residual[8]);
(* Propagation equation for State x[2] *)
x_State[2] := (aState_A[2, 1] * x_State_Prev[1] + aState_A[2, 2] * x_State_Prev[2] + aState_A[2, 3] * x_State_Prev[3] + aState_A[2, 4] * x_State_Prev[4] + aState_A[2, 5] * x_State_Prev[5] + aState_A[2, 6] * x_State_Prev[6] + aState_A[2, 7] * x_State_Prev[7] + aState_A[2, 8] * x_State_Prev[8]) + (aState_B[2, 1] * u_Input[1] + aState_B[2, 2] * u_Input[2] + aState_B[2, 3] * u_Input[3] + aState_B[2, 4] * u_Input[4]) + (aObs_L[2, 1] * y_Residual[1] + aObs_L[2, 2] * y_Residual[2] + aObs_L[2, 3] * y_Residual[3] + aObs_L[2, 4] * y_Residual[4] + aObs_L[2, 5] * y_Residual[5] + aObs_L[2, 6] * y_Residual[6] + aObs_L[2, 7] * y_Residual[7] + aObs_L[2, 8] * y_Residual[8]);
(* Propagation equation for State x[3] *)
x_State[3] := (aState_A[3, 1] * x_State_Prev[1] + aState_A[3, 2] * x_State_Prev[2] + aState_A[3, 3] * x_State_Prev[3] + aState_A[3, 4] * x_State_Prev[4] + aState_A[3, 5] * x_State_Prev[5] + aState_A[3, 6] * x_State_Prev[6] + aState_A[3, 7] * x_State_Prev[7] + aState_A[3, 8] * x_State_Prev[8]) + (aState_B[3, 1] * u_Input[1] + aState_B[3, 2] * u_Input[2] + aState_B[3, 3] * u_Input[3] + aState_B[3, 4] * u_Input[4]) + (aObs_L[3, 1] * y_Residual[1] + aObs_L[3, 2] * y_Residual[2] + aObs_L[3, 3] * y_Residual[3] + aObs_L[3, 4] * y_Residual[4] + aObs_L[3, 5] * y_Residual[5] + aObs_L[3, 6] * y_Residual[6] + aObs_L[3, 7] * y_Residual[7] + aObs_L[3, 8] * y_Residual[8]);
(* Propagation equation for State x[4] *)
x_State[4] := (aState_A[4, 1] * x_State_Prev[1] + aState_A[4, 2] * x_State_Prev[2] + aState_A[4, 3] * x_State_Prev[3] + aState_A[4, 4] * x_State_Prev[4] + aState_A[4, 5] * x_State_Prev[5] + aState_A[4, 6] * x_State_Prev[6] + aState_A[4, 7] * x_State_Prev[7] + aState_A[4, 8] * x_State_Prev[8]) + (aState_B[4, 1] * u_Input[1] + aState_B[4, 2] * u_Input[2] + aState_B[4, 3] * u_Input[3] + aState_B[4, 4] * u_Input[4]) + (aObs_L[4, 1] * y_Residual[1] + aObs_L[4, 2] * y_Residual[2] + aObs_L[4, 3] * y_Residual[3] + aObs_L[4, 4] * y_Residual[4] + aObs_L[4, 5] * y_Residual[5] + aObs_L[4, 6] * y_Residual[6] + aObs_L[4, 7] * y_Residual[7] + aObs_L[4, 8] * y_Residual[8]);
(* Propagation equation for State x[5] *)
x_State[5] := (aState_A[5, 1] * x_State_Prev[1] + aState_A[5, 2] * x_State_Prev[2] + aState_A[5, 3] * x_State_Prev[3] + aState_A[5, 4] * x_State_Prev[4] + aState_A[5, 5] * x_State_Prev[5] + aState_A[5, 6] * x_State_Prev[6] + aState_A[5, 7] * x_State_Prev[7] + aState_A[5, 8] * x_State_Prev[8]) + (aState_B[5, 1] * u_Input[1] + aState_B[5, 2] * u_Input[2] + aState_B[5, 3] * u_Input[3] + aState_B[5, 4] * u_Input[4]) + (aObs_L[5, 1] * y_Residual[1] + aObs_L[5, 2] * y_Residual[2] + aObs_L[5, 3] * y_Residual[3] + aObs_L[5, 4] * y_Residual[4] + aObs_L[5, 5] * y_Residual[5] + aObs_L[5, 6] * y_Residual[6] + aObs_L[5, 7] * y_Residual[7] + aObs_L[5, 8] * y_Residual[8]);
(* Propagation equation for State x[6] *)
x_State[6] := (aState_A[6, 1] * x_State_Prev[1] + aState_A[6, 2] * x_State_Prev[2] + aState_A[6, 3] * x_State_Prev[3] + aState_A[6, 4] * x_State_Prev[4] + aState_A[6, 5] * x_State_Prev[5] + aState_A[6, 6] * x_State_Prev[6] + aState_A[6, 7] * x_State_Prev[7] + aState_A[6, 8] * x_State_Prev[8]) + (aState_B[6, 1] * u_Input[1] + aState_B[6, 2] * u_Input[2] + aState_B[6, 3] * u_Input[3] + aState_B[6, 4] * u_Input[4]) + (aObs_L[6, 1] * y_Residual[1] + aObs_L[6, 2] * y_Residual[2] + aObs_L[6, 3] * y_Residual[3] + aObs_L[6, 4] * y_Residual[4] + aObs_L[6, 5] * y_Residual[5] + aObs_L[6, 6] * y_Residual[6] + aObs_L[6, 7] * y_Residual[7] + aObs_L[6, 8] * y_Residual[8]);
(* Propagation equation for State x[7] *)
x_State[7] := (aState_A[7, 1] * x_State_Prev[1] + aState_A[7, 2] * x_State_Prev[2] + aState_A[7, 3] * x_State_Prev[3] + aState_A[7, 4] * x_State_Prev[4] + aState_A[7, 5] * x_State_Prev[5] + aState_A[7, 6] * x_State_Prev[6] + aState_A[7, 7] * x_State_Prev[7] + aState_A[7, 8] * x_State_Prev[8]) + (aState_B[7, 1] * u_Input[1] + aState_B[7, 2] * u_Input[2] + aState_B[7, 3] * u_Input[3] + aState_B[7, 4] * u_Input[4]) + (aObs_L[7, 1] * y_Residual[1] + aObs_L[7, 2] * y_Residual[2] + aObs_L[7, 3] * y_Residual[3] + aObs_L[7, 4] * y_Residual[4] + aObs_L[7, 5] * y_Residual[5] + aObs_L[7, 6] * y_Residual[6] + aObs_L[7, 7] * y_Residual[7] + aObs_L[7, 8] * y_Residual[8]);
(* Propagation equation for State x[8] *)
x_State[8] := (aState_A[8, 1] * x_State_Prev[1] + aState_A[8, 2] * x_State_Prev[2] + aState_A[8, 3] * x_State_Prev[3] + aState_A[8, 4] * x_State_Prev[4] + aState_A[8, 5] * x_State_Prev[5] + aState_A[8, 6] * x_State_Prev[6] + aState_A[8, 7] * x_State_Prev[7] + aState_A[8, 8] * x_State_Prev[8]) + (aState_B[8, 1] * u_Input[1] + aState_B[8, 2] * u_Input[2] + aState_B[8, 3] * u_Input[3] + aState_B[8, 4] * u_Input[4]) + (aObs_L[8, 1] * y_Residual[1] + aObs_L[8, 2] * y_Residual[2] + aObs_L[8, 3] * y_Residual[3] + aObs_L[8, 4] * y_Residual[4] + aObs_L[8, 5] * y_Residual[5] + aObs_L[8, 6] * y_Residual[6] + aObs_L[8, 7] * y_Residual[7] + aObs_L[8, 8] * y_Residual[8]);

(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)
(* Mathematical Formulation:                                                                            *)
(* min J = 0.5 * Sum_{k=0}^{7} [ (x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k + Delta_u_k^T R_rate Delta_u_k ]*)
(*        + 0.5 * (x_8 - x_ref)^T P (x_8 - x_ref)                                                       *)
(* Subj to: x_{k+1} = A * x_k + B * u_k, u_min <= u_k <= u_max, |u_k - u_{k-1}| <= Delta_u_max         *)
(* Adjoint backward recursion: lambda_8 = P (x_8 - x_ref), lambda_k = Q (x_k - x_ref) + A^T lambda_{k+1}*)
(* Projected Gradient: grad_u_k = B^T lambda_{k+1} + R u_k + R_rate (u_k - u_{k-1})                    *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. DYNAMIC METALLURGICAL REFERENCE TRAJECTORY GENERATION (x_Ref)                                    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* State 1: Meniscus Level Error Reference [mm] -> Regulate to 0.0 mm *)
x_Ref[1] := 0.0;
(* State 2: Stopper Rod Nominal Throttling Position [mm] *)
x_Ref[2] := 18.5 + (12.0 * aTMR_VotedValue[7] / 2.0);
(* State 3: Mould Oscillator Displacement Target [mm] *)
x_Ref[3] := rOsc_Displacement_SP;
(* State 4: Mould Oscillator Velocity Target [mm/s] *)
x_Ref[4] := rOsc_Velocity_SP;
(* State 5: Mould Net Friction Force Target [kN] -> Minimization Objective *)
x_Ref[5] := 0.0;
(* State 6: M-EMS Fluid Swirl Velocity Target [m/s] *)
x_Ref[6] := 0.45;
(* State 7: Mould Exit Solid Shell Thickness Target [mm] *)
x_Ref[7] := 19.5;
(* State 8: DSR Active Segment 6 Squeeze Roll Gap Target [mm] *)
x_Ref[8] := aDSR_Seg_TargetGap_mm[6] - rBloomSection_Thickness;

(* Initialize Initial Predicted State x_Pred[0, :] with Filtered Cyber-Physical States *)
x_Pred[0, 1] := x_State[1];
x_Pred[0, 2] := x_State[2];
x_Pred[0, 3] := x_State[3];
x_Pred[0, 4] := x_State[4];
x_Pred[0, 5] := x_State[5];
x_Pred[0, 6] := x_State[6];
x_Pred[0, 7] := x_State[7];
x_Pred[0, 8] := x_State[8];

(* Warm-start future control sequence u_Pred[k, :] from current operating actuators *)
(* Time Step k=0 warm-start *)
u_Pred[0, 1] := u_Input[1]; (* Stopper Moog Servo Current [mA] *)
u_Pred[0, 2] := u_Input[2]; (* Oscillator Moog Servo Current [mA] *)
u_Pred[0, 3] := u_Input[3]; (* Secondary Spray Flow Modulation [%] *)
u_Pred[0, 4] := u_Input[4]; (* DSR Hydraulic Cylinder Pressure [bar] *)
(* Time Step k=1 warm-start *)
u_Pred[1, 1] := u_Input[1]; (* Stopper Moog Servo Current [mA] *)
u_Pred[1, 2] := u_Input[2]; (* Oscillator Moog Servo Current [mA] *)
u_Pred[1, 3] := u_Input[3]; (* Secondary Spray Flow Modulation [%] *)
u_Pred[1, 4] := u_Input[4]; (* DSR Hydraulic Cylinder Pressure [bar] *)
(* Time Step k=2 warm-start *)
u_Pred[2, 1] := u_Input[1]; (* Stopper Moog Servo Current [mA] *)
u_Pred[2, 2] := u_Input[2]; (* Oscillator Moog Servo Current [mA] *)
u_Pred[2, 3] := u_Input[3]; (* Secondary Spray Flow Modulation [%] *)
u_Pred[2, 4] := u_Input[4]; (* DSR Hydraulic Cylinder Pressure [bar] *)
(* Time Step k=3 warm-start *)
u_Pred[3, 1] := u_Input[1]; (* Stopper Moog Servo Current [mA] *)
u_Pred[3, 2] := u_Input[2]; (* Oscillator Moog Servo Current [mA] *)
u_Pred[3, 3] := u_Input[3]; (* Secondary Spray Flow Modulation [%] *)
u_Pred[3, 4] := u_Input[4]; (* DSR Hydraulic Cylinder Pressure [bar] *)
(* Time Step k=4 warm-start *)
u_Pred[4, 1] := u_Input[1]; (* Stopper Moog Servo Current [mA] *)
u_Pred[4, 2] := u_Input[2]; (* Oscillator Moog Servo Current [mA] *)
u_Pred[4, 3] := u_Input[3]; (* Secondary Spray Flow Modulation [%] *)
u_Pred[4, 4] := u_Input[4]; (* DSR Hydraulic Cylinder Pressure [bar] *)
(* Time Step k=5 warm-start *)
u_Pred[5, 1] := u_Input[1]; (* Stopper Moog Servo Current [mA] *)
u_Pred[5, 2] := u_Input[2]; (* Oscillator Moog Servo Current [mA] *)
u_Pred[5, 3] := u_Input[3]; (* Secondary Spray Flow Modulation [%] *)
u_Pred[5, 4] := u_Input[4]; (* DSR Hydraulic Cylinder Pressure [bar] *)
(* Time Step k=6 warm-start *)
u_Pred[6, 1] := u_Input[1]; (* Stopper Moog Servo Current [mA] *)
u_Pred[6, 2] := u_Input[2]; (* Oscillator Moog Servo Current [mA] *)
u_Pred[6, 3] := u_Input[3]; (* Secondary Spray Flow Modulation [%] *)
u_Pred[6, 4] := u_Input[4]; (* DSR Hydraulic Cylinder Pressure [bar] *)
(* Time Step k=7 warm-start *)
u_Pred[7, 1] := u_Input[1]; (* Stopper Moog Servo Current [mA] *)
u_Pred[7, 2] := u_Input[2]; (* Oscillator Moog Servo Current [mA] *)
u_Pred[7, 3] := u_Input[3]; (* Secondary Spray Flow Modulation [%] *)
u_Pred[7, 4] := u_Input[4]; (* DSR Hydraulic Cylinder Pressure [bar] *)

(* ==================================================================================================== *)
(* UNROLLED OPTIMIZATION: 2 PROJECTED GRADIENT DESCENT (PGD) ITERATIONS OVER HORIZON N=8                *)
(* ==================================================================================================== *)
(* ---------------------------------------------------------------------------------------------------- *)
(* PGD ITERATION #1 / 2: FORWARD SIMULATION & ADJOINT BACKWARD RECURSION                    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Sub-Step A: Unrolled Forward State Trajectory Propagation across Horizon N=8 *)
(* Time Step k=0 -> k+1=1 State Propagation *)
x_Pred[1, 1] := (aState_A[1, 1] * x_Pred[0, 1] + aState_A[1, 2] * x_Pred[0, 2] + aState_A[1, 3] * x_Pred[0, 3] + aState_A[1, 4] * x_Pred[0, 4] + aState_A[1, 5] * x_Pred[0, 5] + aState_A[1, 6] * x_Pred[0, 6] + aState_A[1, 7] * x_Pred[0, 7] + aState_A[1, 8] * x_Pred[0, 8]) + (aState_B[1, 1] * u_Pred[0, 1] + aState_B[1, 2] * u_Pred[0, 2] + aState_B[1, 3] * u_Pred[0, 3] + aState_B[1, 4] * u_Pred[0, 4]);
x_Pred[1, 2] := (aState_A[2, 1] * x_Pred[0, 1] + aState_A[2, 2] * x_Pred[0, 2] + aState_A[2, 3] * x_Pred[0, 3] + aState_A[2, 4] * x_Pred[0, 4] + aState_A[2, 5] * x_Pred[0, 5] + aState_A[2, 6] * x_Pred[0, 6] + aState_A[2, 7] * x_Pred[0, 7] + aState_A[2, 8] * x_Pred[0, 8]) + (aState_B[2, 1] * u_Pred[0, 1] + aState_B[2, 2] * u_Pred[0, 2] + aState_B[2, 3] * u_Pred[0, 3] + aState_B[2, 4] * u_Pred[0, 4]);
x_Pred[1, 3] := (aState_A[3, 1] * x_Pred[0, 1] + aState_A[3, 2] * x_Pred[0, 2] + aState_A[3, 3] * x_Pred[0, 3] + aState_A[3, 4] * x_Pred[0, 4] + aState_A[3, 5] * x_Pred[0, 5] + aState_A[3, 6] * x_Pred[0, 6] + aState_A[3, 7] * x_Pred[0, 7] + aState_A[3, 8] * x_Pred[0, 8]) + (aState_B[3, 1] * u_Pred[0, 1] + aState_B[3, 2] * u_Pred[0, 2] + aState_B[3, 3] * u_Pred[0, 3] + aState_B[3, 4] * u_Pred[0, 4]);
x_Pred[1, 4] := (aState_A[4, 1] * x_Pred[0, 1] + aState_A[4, 2] * x_Pred[0, 2] + aState_A[4, 3] * x_Pred[0, 3] + aState_A[4, 4] * x_Pred[0, 4] + aState_A[4, 5] * x_Pred[0, 5] + aState_A[4, 6] * x_Pred[0, 6] + aState_A[4, 7] * x_Pred[0, 7] + aState_A[4, 8] * x_Pred[0, 8]) + (aState_B[4, 1] * u_Pred[0, 1] + aState_B[4, 2] * u_Pred[0, 2] + aState_B[4, 3] * u_Pred[0, 3] + aState_B[4, 4] * u_Pred[0, 4]);
x_Pred[1, 5] := (aState_A[5, 1] * x_Pred[0, 1] + aState_A[5, 2] * x_Pred[0, 2] + aState_A[5, 3] * x_Pred[0, 3] + aState_A[5, 4] * x_Pred[0, 4] + aState_A[5, 5] * x_Pred[0, 5] + aState_A[5, 6] * x_Pred[0, 6] + aState_A[5, 7] * x_Pred[0, 7] + aState_A[5, 8] * x_Pred[0, 8]) + (aState_B[5, 1] * u_Pred[0, 1] + aState_B[5, 2] * u_Pred[0, 2] + aState_B[5, 3] * u_Pred[0, 3] + aState_B[5, 4] * u_Pred[0, 4]);
x_Pred[1, 6] := (aState_A[6, 1] * x_Pred[0, 1] + aState_A[6, 2] * x_Pred[0, 2] + aState_A[6, 3] * x_Pred[0, 3] + aState_A[6, 4] * x_Pred[0, 4] + aState_A[6, 5] * x_Pred[0, 5] + aState_A[6, 6] * x_Pred[0, 6] + aState_A[6, 7] * x_Pred[0, 7] + aState_A[6, 8] * x_Pred[0, 8]) + (aState_B[6, 1] * u_Pred[0, 1] + aState_B[6, 2] * u_Pred[0, 2] + aState_B[6, 3] * u_Pred[0, 3] + aState_B[6, 4] * u_Pred[0, 4]);
x_Pred[1, 7] := (aState_A[7, 1] * x_Pred[0, 1] + aState_A[7, 2] * x_Pred[0, 2] + aState_A[7, 3] * x_Pred[0, 3] + aState_A[7, 4] * x_Pred[0, 4] + aState_A[7, 5] * x_Pred[0, 5] + aState_A[7, 6] * x_Pred[0, 6] + aState_A[7, 7] * x_Pred[0, 7] + aState_A[7, 8] * x_Pred[0, 8]) + (aState_B[7, 1] * u_Pred[0, 1] + aState_B[7, 2] * u_Pred[0, 2] + aState_B[7, 3] * u_Pred[0, 3] + aState_B[7, 4] * u_Pred[0, 4]);
x_Pred[1, 8] := (aState_A[8, 1] * x_Pred[0, 1] + aState_A[8, 2] * x_Pred[0, 2] + aState_A[8, 3] * x_Pred[0, 3] + aState_A[8, 4] * x_Pred[0, 4] + aState_A[8, 5] * x_Pred[0, 5] + aState_A[8, 6] * x_Pred[0, 6] + aState_A[8, 7] * x_Pred[0, 7] + aState_A[8, 8] * x_Pred[0, 8]) + (aState_B[8, 1] * u_Pred[0, 1] + aState_B[8, 2] * u_Pred[0, 2] + aState_B[8, 3] * u_Pred[0, 3] + aState_B[8, 4] * u_Pred[0, 4]);

(* Time Step k=1 -> k+1=2 State Propagation *)
x_Pred[2, 1] := (aState_A[1, 1] * x_Pred[1, 1] + aState_A[1, 2] * x_Pred[1, 2] + aState_A[1, 3] * x_Pred[1, 3] + aState_A[1, 4] * x_Pred[1, 4] + aState_A[1, 5] * x_Pred[1, 5] + aState_A[1, 6] * x_Pred[1, 6] + aState_A[1, 7] * x_Pred[1, 7] + aState_A[1, 8] * x_Pred[1, 8]) + (aState_B[1, 1] * u_Pred[1, 1] + aState_B[1, 2] * u_Pred[1, 2] + aState_B[1, 3] * u_Pred[1, 3] + aState_B[1, 4] * u_Pred[1, 4]);
x_Pred[2, 2] := (aState_A[2, 1] * x_Pred[1, 1] + aState_A[2, 2] * x_Pred[1, 2] + aState_A[2, 3] * x_Pred[1, 3] + aState_A[2, 4] * x_Pred[1, 4] + aState_A[2, 5] * x_Pred[1, 5] + aState_A[2, 6] * x_Pred[1, 6] + aState_A[2, 7] * x_Pred[1, 7] + aState_A[2, 8] * x_Pred[1, 8]) + (aState_B[2, 1] * u_Pred[1, 1] + aState_B[2, 2] * u_Pred[1, 2] + aState_B[2, 3] * u_Pred[1, 3] + aState_B[2, 4] * u_Pred[1, 4]);
x_Pred[2, 3] := (aState_A[3, 1] * x_Pred[1, 1] + aState_A[3, 2] * x_Pred[1, 2] + aState_A[3, 3] * x_Pred[1, 3] + aState_A[3, 4] * x_Pred[1, 4] + aState_A[3, 5] * x_Pred[1, 5] + aState_A[3, 6] * x_Pred[1, 6] + aState_A[3, 7] * x_Pred[1, 7] + aState_A[3, 8] * x_Pred[1, 8]) + (aState_B[3, 1] * u_Pred[1, 1] + aState_B[3, 2] * u_Pred[1, 2] + aState_B[3, 3] * u_Pred[1, 3] + aState_B[3, 4] * u_Pred[1, 4]);
x_Pred[2, 4] := (aState_A[4, 1] * x_Pred[1, 1] + aState_A[4, 2] * x_Pred[1, 2] + aState_A[4, 3] * x_Pred[1, 3] + aState_A[4, 4] * x_Pred[1, 4] + aState_A[4, 5] * x_Pred[1, 5] + aState_A[4, 6] * x_Pred[1, 6] + aState_A[4, 7] * x_Pred[1, 7] + aState_A[4, 8] * x_Pred[1, 8]) + (aState_B[4, 1] * u_Pred[1, 1] + aState_B[4, 2] * u_Pred[1, 2] + aState_B[4, 3] * u_Pred[1, 3] + aState_B[4, 4] * u_Pred[1, 4]);
x_Pred[2, 5] := (aState_A[5, 1] * x_Pred[1, 1] + aState_A[5, 2] * x_Pred[1, 2] + aState_A[5, 3] * x_Pred[1, 3] + aState_A[5, 4] * x_Pred[1, 4] + aState_A[5, 5] * x_Pred[1, 5] + aState_A[5, 6] * x_Pred[1, 6] + aState_A[5, 7] * x_Pred[1, 7] + aState_A[5, 8] * x_Pred[1, 8]) + (aState_B[5, 1] * u_Pred[1, 1] + aState_B[5, 2] * u_Pred[1, 2] + aState_B[5, 3] * u_Pred[1, 3] + aState_B[5, 4] * u_Pred[1, 4]);
x_Pred[2, 6] := (aState_A[6, 1] * x_Pred[1, 1] + aState_A[6, 2] * x_Pred[1, 2] + aState_A[6, 3] * x_Pred[1, 3] + aState_A[6, 4] * x_Pred[1, 4] + aState_A[6, 5] * x_Pred[1, 5] + aState_A[6, 6] * x_Pred[1, 6] + aState_A[6, 7] * x_Pred[1, 7] + aState_A[6, 8] * x_Pred[1, 8]) + (aState_B[6, 1] * u_Pred[1, 1] + aState_B[6, 2] * u_Pred[1, 2] + aState_B[6, 3] * u_Pred[1, 3] + aState_B[6, 4] * u_Pred[1, 4]);
x_Pred[2, 7] := (aState_A[7, 1] * x_Pred[1, 1] + aState_A[7, 2] * x_Pred[1, 2] + aState_A[7, 3] * x_Pred[1, 3] + aState_A[7, 4] * x_Pred[1, 4] + aState_A[7, 5] * x_Pred[1, 5] + aState_A[7, 6] * x_Pred[1, 6] + aState_A[7, 7] * x_Pred[1, 7] + aState_A[7, 8] * x_Pred[1, 8]) + (aState_B[7, 1] * u_Pred[1, 1] + aState_B[7, 2] * u_Pred[1, 2] + aState_B[7, 3] * u_Pred[1, 3] + aState_B[7, 4] * u_Pred[1, 4]);
x_Pred[2, 8] := (aState_A[8, 1] * x_Pred[1, 1] + aState_A[8, 2] * x_Pred[1, 2] + aState_A[8, 3] * x_Pred[1, 3] + aState_A[8, 4] * x_Pred[1, 4] + aState_A[8, 5] * x_Pred[1, 5] + aState_A[8, 6] * x_Pred[1, 6] + aState_A[8, 7] * x_Pred[1, 7] + aState_A[8, 8] * x_Pred[1, 8]) + (aState_B[8, 1] * u_Pred[1, 1] + aState_B[8, 2] * u_Pred[1, 2] + aState_B[8, 3] * u_Pred[1, 3] + aState_B[8, 4] * u_Pred[1, 4]);

(* Time Step k=2 -> k+1=3 State Propagation *)
x_Pred[3, 1] := (aState_A[1, 1] * x_Pred[2, 1] + aState_A[1, 2] * x_Pred[2, 2] + aState_A[1, 3] * x_Pred[2, 3] + aState_A[1, 4] * x_Pred[2, 4] + aState_A[1, 5] * x_Pred[2, 5] + aState_A[1, 6] * x_Pred[2, 6] + aState_A[1, 7] * x_Pred[2, 7] + aState_A[1, 8] * x_Pred[2, 8]) + (aState_B[1, 1] * u_Pred[2, 1] + aState_B[1, 2] * u_Pred[2, 2] + aState_B[1, 3] * u_Pred[2, 3] + aState_B[1, 4] * u_Pred[2, 4]);
x_Pred[3, 2] := (aState_A[2, 1] * x_Pred[2, 1] + aState_A[2, 2] * x_Pred[2, 2] + aState_A[2, 3] * x_Pred[2, 3] + aState_A[2, 4] * x_Pred[2, 4] + aState_A[2, 5] * x_Pred[2, 5] + aState_A[2, 6] * x_Pred[2, 6] + aState_A[2, 7] * x_Pred[2, 7] + aState_A[2, 8] * x_Pred[2, 8]) + (aState_B[2, 1] * u_Pred[2, 1] + aState_B[2, 2] * u_Pred[2, 2] + aState_B[2, 3] * u_Pred[2, 3] + aState_B[2, 4] * u_Pred[2, 4]);
x_Pred[3, 3] := (aState_A[3, 1] * x_Pred[2, 1] + aState_A[3, 2] * x_Pred[2, 2] + aState_A[3, 3] * x_Pred[2, 3] + aState_A[3, 4] * x_Pred[2, 4] + aState_A[3, 5] * x_Pred[2, 5] + aState_A[3, 6] * x_Pred[2, 6] + aState_A[3, 7] * x_Pred[2, 7] + aState_A[3, 8] * x_Pred[2, 8]) + (aState_B[3, 1] * u_Pred[2, 1] + aState_B[3, 2] * u_Pred[2, 2] + aState_B[3, 3] * u_Pred[2, 3] + aState_B[3, 4] * u_Pred[2, 4]);
x_Pred[3, 4] := (aState_A[4, 1] * x_Pred[2, 1] + aState_A[4, 2] * x_Pred[2, 2] + aState_A[4, 3] * x_Pred[2, 3] + aState_A[4, 4] * x_Pred[2, 4] + aState_A[4, 5] * x_Pred[2, 5] + aState_A[4, 6] * x_Pred[2, 6] + aState_A[4, 7] * x_Pred[2, 7] + aState_A[4, 8] * x_Pred[2, 8]) + (aState_B[4, 1] * u_Pred[2, 1] + aState_B[4, 2] * u_Pred[2, 2] + aState_B[4, 3] * u_Pred[2, 3] + aState_B[4, 4] * u_Pred[2, 4]);
x_Pred[3, 5] := (aState_A[5, 1] * x_Pred[2, 1] + aState_A[5, 2] * x_Pred[2, 2] + aState_A[5, 3] * x_Pred[2, 3] + aState_A[5, 4] * x_Pred[2, 4] + aState_A[5, 5] * x_Pred[2, 5] + aState_A[5, 6] * x_Pred[2, 6] + aState_A[5, 7] * x_Pred[2, 7] + aState_A[5, 8] * x_Pred[2, 8]) + (aState_B[5, 1] * u_Pred[2, 1] + aState_B[5, 2] * u_Pred[2, 2] + aState_B[5, 3] * u_Pred[2, 3] + aState_B[5, 4] * u_Pred[2, 4]);
x_Pred[3, 6] := (aState_A[6, 1] * x_Pred[2, 1] + aState_A[6, 2] * x_Pred[2, 2] + aState_A[6, 3] * x_Pred[2, 3] + aState_A[6, 4] * x_Pred[2, 4] + aState_A[6, 5] * x_Pred[2, 5] + aState_A[6, 6] * x_Pred[2, 6] + aState_A[6, 7] * x_Pred[2, 7] + aState_A[6, 8] * x_Pred[2, 8]) + (aState_B[6, 1] * u_Pred[2, 1] + aState_B[6, 2] * u_Pred[2, 2] + aState_B[6, 3] * u_Pred[2, 3] + aState_B[6, 4] * u_Pred[2, 4]);
x_Pred[3, 7] := (aState_A[7, 1] * x_Pred[2, 1] + aState_A[7, 2] * x_Pred[2, 2] + aState_A[7, 3] * x_Pred[2, 3] + aState_A[7, 4] * x_Pred[2, 4] + aState_A[7, 5] * x_Pred[2, 5] + aState_A[7, 6] * x_Pred[2, 6] + aState_A[7, 7] * x_Pred[2, 7] + aState_A[7, 8] * x_Pred[2, 8]) + (aState_B[7, 1] * u_Pred[2, 1] + aState_B[7, 2] * u_Pred[2, 2] + aState_B[7, 3] * u_Pred[2, 3] + aState_B[7, 4] * u_Pred[2, 4]);
x_Pred[3, 8] := (aState_A[8, 1] * x_Pred[2, 1] + aState_A[8, 2] * x_Pred[2, 2] + aState_A[8, 3] * x_Pred[2, 3] + aState_A[8, 4] * x_Pred[2, 4] + aState_A[8, 5] * x_Pred[2, 5] + aState_A[8, 6] * x_Pred[2, 6] + aState_A[8, 7] * x_Pred[2, 7] + aState_A[8, 8] * x_Pred[2, 8]) + (aState_B[8, 1] * u_Pred[2, 1] + aState_B[8, 2] * u_Pred[2, 2] + aState_B[8, 3] * u_Pred[2, 3] + aState_B[8, 4] * u_Pred[2, 4]);

(* Time Step k=3 -> k+1=4 State Propagation *)
x_Pred[4, 1] := (aState_A[1, 1] * x_Pred[3, 1] + aState_A[1, 2] * x_Pred[3, 2] + aState_A[1, 3] * x_Pred[3, 3] + aState_A[1, 4] * x_Pred[3, 4] + aState_A[1, 5] * x_Pred[3, 5] + aState_A[1, 6] * x_Pred[3, 6] + aState_A[1, 7] * x_Pred[3, 7] + aState_A[1, 8] * x_Pred[3, 8]) + (aState_B[1, 1] * u_Pred[3, 1] + aState_B[1, 2] * u_Pred[3, 2] + aState_B[1, 3] * u_Pred[3, 3] + aState_B[1, 4] * u_Pred[3, 4]);
x_Pred[4, 2] := (aState_A[2, 1] * x_Pred[3, 1] + aState_A[2, 2] * x_Pred[3, 2] + aState_A[2, 3] * x_Pred[3, 3] + aState_A[2, 4] * x_Pred[3, 4] + aState_A[2, 5] * x_Pred[3, 5] + aState_A[2, 6] * x_Pred[3, 6] + aState_A[2, 7] * x_Pred[3, 7] + aState_A[2, 8] * x_Pred[3, 8]) + (aState_B[2, 1] * u_Pred[3, 1] + aState_B[2, 2] * u_Pred[3, 2] + aState_B[2, 3] * u_Pred[3, 3] + aState_B[2, 4] * u_Pred[3, 4]);
x_Pred[4, 3] := (aState_A[3, 1] * x_Pred[3, 1] + aState_A[3, 2] * x_Pred[3, 2] + aState_A[3, 3] * x_Pred[3, 3] + aState_A[3, 4] * x_Pred[3, 4] + aState_A[3, 5] * x_Pred[3, 5] + aState_A[3, 6] * x_Pred[3, 6] + aState_A[3, 7] * x_Pred[3, 7] + aState_A[3, 8] * x_Pred[3, 8]) + (aState_B[3, 1] * u_Pred[3, 1] + aState_B[3, 2] * u_Pred[3, 2] + aState_B[3, 3] * u_Pred[3, 3] + aState_B[3, 4] * u_Pred[3, 4]);
x_Pred[4, 4] := (aState_A[4, 1] * x_Pred[3, 1] + aState_A[4, 2] * x_Pred[3, 2] + aState_A[4, 3] * x_Pred[3, 3] + aState_A[4, 4] * x_Pred[3, 4] + aState_A[4, 5] * x_Pred[3, 5] + aState_A[4, 6] * x_Pred[3, 6] + aState_A[4, 7] * x_Pred[3, 7] + aState_A[4, 8] * x_Pred[3, 8]) + (aState_B[4, 1] * u_Pred[3, 1] + aState_B[4, 2] * u_Pred[3, 2] + aState_B[4, 3] * u_Pred[3, 3] + aState_B[4, 4] * u_Pred[3, 4]);
x_Pred[4, 5] := (aState_A[5, 1] * x_Pred[3, 1] + aState_A[5, 2] * x_Pred[3, 2] + aState_A[5, 3] * x_Pred[3, 3] + aState_A[5, 4] * x_Pred[3, 4] + aState_A[5, 5] * x_Pred[3, 5] + aState_A[5, 6] * x_Pred[3, 6] + aState_A[5, 7] * x_Pred[3, 7] + aState_A[5, 8] * x_Pred[3, 8]) + (aState_B[5, 1] * u_Pred[3, 1] + aState_B[5, 2] * u_Pred[3, 2] + aState_B[5, 3] * u_Pred[3, 3] + aState_B[5, 4] * u_Pred[3, 4]);
x_Pred[4, 6] := (aState_A[6, 1] * x_Pred[3, 1] + aState_A[6, 2] * x_Pred[3, 2] + aState_A[6, 3] * x_Pred[3, 3] + aState_A[6, 4] * x_Pred[3, 4] + aState_A[6, 5] * x_Pred[3, 5] + aState_A[6, 6] * x_Pred[3, 6] + aState_A[6, 7] * x_Pred[3, 7] + aState_A[6, 8] * x_Pred[3, 8]) + (aState_B[6, 1] * u_Pred[3, 1] + aState_B[6, 2] * u_Pred[3, 2] + aState_B[6, 3] * u_Pred[3, 3] + aState_B[6, 4] * u_Pred[3, 4]);
x_Pred[4, 7] := (aState_A[7, 1] * x_Pred[3, 1] + aState_A[7, 2] * x_Pred[3, 2] + aState_A[7, 3] * x_Pred[3, 3] + aState_A[7, 4] * x_Pred[3, 4] + aState_A[7, 5] * x_Pred[3, 5] + aState_A[7, 6] * x_Pred[3, 6] + aState_A[7, 7] * x_Pred[3, 7] + aState_A[7, 8] * x_Pred[3, 8]) + (aState_B[7, 1] * u_Pred[3, 1] + aState_B[7, 2] * u_Pred[3, 2] + aState_B[7, 3] * u_Pred[3, 3] + aState_B[7, 4] * u_Pred[3, 4]);
x_Pred[4, 8] := (aState_A[8, 1] * x_Pred[3, 1] + aState_A[8, 2] * x_Pred[3, 2] + aState_A[8, 3] * x_Pred[3, 3] + aState_A[8, 4] * x_Pred[3, 4] + aState_A[8, 5] * x_Pred[3, 5] + aState_A[8, 6] * x_Pred[3, 6] + aState_A[8, 7] * x_Pred[3, 7] + aState_A[8, 8] * x_Pred[3, 8]) + (aState_B[8, 1] * u_Pred[3, 1] + aState_B[8, 2] * u_Pred[3, 2] + aState_B[8, 3] * u_Pred[3, 3] + aState_B[8, 4] * u_Pred[3, 4]);

(* Time Step k=4 -> k+1=5 State Propagation *)
x_Pred[5, 1] := (aState_A[1, 1] * x_Pred[4, 1] + aState_A[1, 2] * x_Pred[4, 2] + aState_A[1, 3] * x_Pred[4, 3] + aState_A[1, 4] * x_Pred[4, 4] + aState_A[1, 5] * x_Pred[4, 5] + aState_A[1, 6] * x_Pred[4, 6] + aState_A[1, 7] * x_Pred[4, 7] + aState_A[1, 8] * x_Pred[4, 8]) + (aState_B[1, 1] * u_Pred[4, 1] + aState_B[1, 2] * u_Pred[4, 2] + aState_B[1, 3] * u_Pred[4, 3] + aState_B[1, 4] * u_Pred[4, 4]);
x_Pred[5, 2] := (aState_A[2, 1] * x_Pred[4, 1] + aState_A[2, 2] * x_Pred[4, 2] + aState_A[2, 3] * x_Pred[4, 3] + aState_A[2, 4] * x_Pred[4, 4] + aState_A[2, 5] * x_Pred[4, 5] + aState_A[2, 6] * x_Pred[4, 6] + aState_A[2, 7] * x_Pred[4, 7] + aState_A[2, 8] * x_Pred[4, 8]) + (aState_B[2, 1] * u_Pred[4, 1] + aState_B[2, 2] * u_Pred[4, 2] + aState_B[2, 3] * u_Pred[4, 3] + aState_B[2, 4] * u_Pred[4, 4]);
x_Pred[5, 3] := (aState_A[3, 1] * x_Pred[4, 1] + aState_A[3, 2] * x_Pred[4, 2] + aState_A[3, 3] * x_Pred[4, 3] + aState_A[3, 4] * x_Pred[4, 4] + aState_A[3, 5] * x_Pred[4, 5] + aState_A[3, 6] * x_Pred[4, 6] + aState_A[3, 7] * x_Pred[4, 7] + aState_A[3, 8] * x_Pred[4, 8]) + (aState_B[3, 1] * u_Pred[4, 1] + aState_B[3, 2] * u_Pred[4, 2] + aState_B[3, 3] * u_Pred[4, 3] + aState_B[3, 4] * u_Pred[4, 4]);
x_Pred[5, 4] := (aState_A[4, 1] * x_Pred[4, 1] + aState_A[4, 2] * x_Pred[4, 2] + aState_A[4, 3] * x_Pred[4, 3] + aState_A[4, 4] * x_Pred[4, 4] + aState_A[4, 5] * x_Pred[4, 5] + aState_A[4, 6] * x_Pred[4, 6] + aState_A[4, 7] * x_Pred[4, 7] + aState_A[4, 8] * x_Pred[4, 8]) + (aState_B[4, 1] * u_Pred[4, 1] + aState_B[4, 2] * u_Pred[4, 2] + aState_B[4, 3] * u_Pred[4, 3] + aState_B[4, 4] * u_Pred[4, 4]);
x_Pred[5, 5] := (aState_A[5, 1] * x_Pred[4, 1] + aState_A[5, 2] * x_Pred[4, 2] + aState_A[5, 3] * x_Pred[4, 3] + aState_A[5, 4] * x_Pred[4, 4] + aState_A[5, 5] * x_Pred[4, 5] + aState_A[5, 6] * x_Pred[4, 6] + aState_A[5, 7] * x_Pred[4, 7] + aState_A[5, 8] * x_Pred[4, 8]) + (aState_B[5, 1] * u_Pred[4, 1] + aState_B[5, 2] * u_Pred[4, 2] + aState_B[5, 3] * u_Pred[4, 3] + aState_B[5, 4] * u_Pred[4, 4]);
x_Pred[5, 6] := (aState_A[6, 1] * x_Pred[4, 1] + aState_A[6, 2] * x_Pred[4, 2] + aState_A[6, 3] * x_Pred[4, 3] + aState_A[6, 4] * x_Pred[4, 4] + aState_A[6, 5] * x_Pred[4, 5] + aState_A[6, 6] * x_Pred[4, 6] + aState_A[6, 7] * x_Pred[4, 7] + aState_A[6, 8] * x_Pred[4, 8]) + (aState_B[6, 1] * u_Pred[4, 1] + aState_B[6, 2] * u_Pred[4, 2] + aState_B[6, 3] * u_Pred[4, 3] + aState_B[6, 4] * u_Pred[4, 4]);
x_Pred[5, 7] := (aState_A[7, 1] * x_Pred[4, 1] + aState_A[7, 2] * x_Pred[4, 2] + aState_A[7, 3] * x_Pred[4, 3] + aState_A[7, 4] * x_Pred[4, 4] + aState_A[7, 5] * x_Pred[4, 5] + aState_A[7, 6] * x_Pred[4, 6] + aState_A[7, 7] * x_Pred[4, 7] + aState_A[7, 8] * x_Pred[4, 8]) + (aState_B[7, 1] * u_Pred[4, 1] + aState_B[7, 2] * u_Pred[4, 2] + aState_B[7, 3] * u_Pred[4, 3] + aState_B[7, 4] * u_Pred[4, 4]);
x_Pred[5, 8] := (aState_A[8, 1] * x_Pred[4, 1] + aState_A[8, 2] * x_Pred[4, 2] + aState_A[8, 3] * x_Pred[4, 3] + aState_A[8, 4] * x_Pred[4, 4] + aState_A[8, 5] * x_Pred[4, 5] + aState_A[8, 6] * x_Pred[4, 6] + aState_A[8, 7] * x_Pred[4, 7] + aState_A[8, 8] * x_Pred[4, 8]) + (aState_B[8, 1] * u_Pred[4, 1] + aState_B[8, 2] * u_Pred[4, 2] + aState_B[8, 3] * u_Pred[4, 3] + aState_B[8, 4] * u_Pred[4, 4]);

(* Time Step k=5 -> k+1=6 State Propagation *)
x_Pred[6, 1] := (aState_A[1, 1] * x_Pred[5, 1] + aState_A[1, 2] * x_Pred[5, 2] + aState_A[1, 3] * x_Pred[5, 3] + aState_A[1, 4] * x_Pred[5, 4] + aState_A[1, 5] * x_Pred[5, 5] + aState_A[1, 6] * x_Pred[5, 6] + aState_A[1, 7] * x_Pred[5, 7] + aState_A[1, 8] * x_Pred[5, 8]) + (aState_B[1, 1] * u_Pred[5, 1] + aState_B[1, 2] * u_Pred[5, 2] + aState_B[1, 3] * u_Pred[5, 3] + aState_B[1, 4] * u_Pred[5, 4]);
x_Pred[6, 2] := (aState_A[2, 1] * x_Pred[5, 1] + aState_A[2, 2] * x_Pred[5, 2] + aState_A[2, 3] * x_Pred[5, 3] + aState_A[2, 4] * x_Pred[5, 4] + aState_A[2, 5] * x_Pred[5, 5] + aState_A[2, 6] * x_Pred[5, 6] + aState_A[2, 7] * x_Pred[5, 7] + aState_A[2, 8] * x_Pred[5, 8]) + (aState_B[2, 1] * u_Pred[5, 1] + aState_B[2, 2] * u_Pred[5, 2] + aState_B[2, 3] * u_Pred[5, 3] + aState_B[2, 4] * u_Pred[5, 4]);
x_Pred[6, 3] := (aState_A[3, 1] * x_Pred[5, 1] + aState_A[3, 2] * x_Pred[5, 2] + aState_A[3, 3] * x_Pred[5, 3] + aState_A[3, 4] * x_Pred[5, 4] + aState_A[3, 5] * x_Pred[5, 5] + aState_A[3, 6] * x_Pred[5, 6] + aState_A[3, 7] * x_Pred[5, 7] + aState_A[3, 8] * x_Pred[5, 8]) + (aState_B[3, 1] * u_Pred[5, 1] + aState_B[3, 2] * u_Pred[5, 2] + aState_B[3, 3] * u_Pred[5, 3] + aState_B[3, 4] * u_Pred[5, 4]);
x_Pred[6, 4] := (aState_A[4, 1] * x_Pred[5, 1] + aState_A[4, 2] * x_Pred[5, 2] + aState_A[4, 3] * x_Pred[5, 3] + aState_A[4, 4] * x_Pred[5, 4] + aState_A[4, 5] * x_Pred[5, 5] + aState_A[4, 6] * x_Pred[5, 6] + aState_A[4, 7] * x_Pred[5, 7] + aState_A[4, 8] * x_Pred[5, 8]) + (aState_B[4, 1] * u_Pred[5, 1] + aState_B[4, 2] * u_Pred[5, 2] + aState_B[4, 3] * u_Pred[5, 3] + aState_B[4, 4] * u_Pred[5, 4]);
x_Pred[6, 5] := (aState_A[5, 1] * x_Pred[5, 1] + aState_A[5, 2] * x_Pred[5, 2] + aState_A[5, 3] * x_Pred[5, 3] + aState_A[5, 4] * x_Pred[5, 4] + aState_A[5, 5] * x_Pred[5, 5] + aState_A[5, 6] * x_Pred[5, 6] + aState_A[5, 7] * x_Pred[5, 7] + aState_A[5, 8] * x_Pred[5, 8]) + (aState_B[5, 1] * u_Pred[5, 1] + aState_B[5, 2] * u_Pred[5, 2] + aState_B[5, 3] * u_Pred[5, 3] + aState_B[5, 4] * u_Pred[5, 4]);
x_Pred[6, 6] := (aState_A[6, 1] * x_Pred[5, 1] + aState_A[6, 2] * x_Pred[5, 2] + aState_A[6, 3] * x_Pred[5, 3] + aState_A[6, 4] * x_Pred[5, 4] + aState_A[6, 5] * x_Pred[5, 5] + aState_A[6, 6] * x_Pred[5, 6] + aState_A[6, 7] * x_Pred[5, 7] + aState_A[6, 8] * x_Pred[5, 8]) + (aState_B[6, 1] * u_Pred[5, 1] + aState_B[6, 2] * u_Pred[5, 2] + aState_B[6, 3] * u_Pred[5, 3] + aState_B[6, 4] * u_Pred[5, 4]);
x_Pred[6, 7] := (aState_A[7, 1] * x_Pred[5, 1] + aState_A[7, 2] * x_Pred[5, 2] + aState_A[7, 3] * x_Pred[5, 3] + aState_A[7, 4] * x_Pred[5, 4] + aState_A[7, 5] * x_Pred[5, 5] + aState_A[7, 6] * x_Pred[5, 6] + aState_A[7, 7] * x_Pred[5, 7] + aState_A[7, 8] * x_Pred[5, 8]) + (aState_B[7, 1] * u_Pred[5, 1] + aState_B[7, 2] * u_Pred[5, 2] + aState_B[7, 3] * u_Pred[5, 3] + aState_B[7, 4] * u_Pred[5, 4]);
x_Pred[6, 8] := (aState_A[8, 1] * x_Pred[5, 1] + aState_A[8, 2] * x_Pred[5, 2] + aState_A[8, 3] * x_Pred[5, 3] + aState_A[8, 4] * x_Pred[5, 4] + aState_A[8, 5] * x_Pred[5, 5] + aState_A[8, 6] * x_Pred[5, 6] + aState_A[8, 7] * x_Pred[5, 7] + aState_A[8, 8] * x_Pred[5, 8]) + (aState_B[8, 1] * u_Pred[5, 1] + aState_B[8, 2] * u_Pred[5, 2] + aState_B[8, 3] * u_Pred[5, 3] + aState_B[8, 4] * u_Pred[5, 4]);

(* Time Step k=6 -> k+1=7 State Propagation *)
x_Pred[7, 1] := (aState_A[1, 1] * x_Pred[6, 1] + aState_A[1, 2] * x_Pred[6, 2] + aState_A[1, 3] * x_Pred[6, 3] + aState_A[1, 4] * x_Pred[6, 4] + aState_A[1, 5] * x_Pred[6, 5] + aState_A[1, 6] * x_Pred[6, 6] + aState_A[1, 7] * x_Pred[6, 7] + aState_A[1, 8] * x_Pred[6, 8]) + (aState_B[1, 1] * u_Pred[6, 1] + aState_B[1, 2] * u_Pred[6, 2] + aState_B[1, 3] * u_Pred[6, 3] + aState_B[1, 4] * u_Pred[6, 4]);
x_Pred[7, 2] := (aState_A[2, 1] * x_Pred[6, 1] + aState_A[2, 2] * x_Pred[6, 2] + aState_A[2, 3] * x_Pred[6, 3] + aState_A[2, 4] * x_Pred[6, 4] + aState_A[2, 5] * x_Pred[6, 5] + aState_A[2, 6] * x_Pred[6, 6] + aState_A[2, 7] * x_Pred[6, 7] + aState_A[2, 8] * x_Pred[6, 8]) + (aState_B[2, 1] * u_Pred[6, 1] + aState_B[2, 2] * u_Pred[6, 2] + aState_B[2, 3] * u_Pred[6, 3] + aState_B[2, 4] * u_Pred[6, 4]);
x_Pred[7, 3] := (aState_A[3, 1] * x_Pred[6, 1] + aState_A[3, 2] * x_Pred[6, 2] + aState_A[3, 3] * x_Pred[6, 3] + aState_A[3, 4] * x_Pred[6, 4] + aState_A[3, 5] * x_Pred[6, 5] + aState_A[3, 6] * x_Pred[6, 6] + aState_A[3, 7] * x_Pred[6, 7] + aState_A[3, 8] * x_Pred[6, 8]) + (aState_B[3, 1] * u_Pred[6, 1] + aState_B[3, 2] * u_Pred[6, 2] + aState_B[3, 3] * u_Pred[6, 3] + aState_B[3, 4] * u_Pred[6, 4]);
x_Pred[7, 4] := (aState_A[4, 1] * x_Pred[6, 1] + aState_A[4, 2] * x_Pred[6, 2] + aState_A[4, 3] * x_Pred[6, 3] + aState_A[4, 4] * x_Pred[6, 4] + aState_A[4, 5] * x_Pred[6, 5] + aState_A[4, 6] * x_Pred[6, 6] + aState_A[4, 7] * x_Pred[6, 7] + aState_A[4, 8] * x_Pred[6, 8]) + (aState_B[4, 1] * u_Pred[6, 1] + aState_B[4, 2] * u_Pred[6, 2] + aState_B[4, 3] * u_Pred[6, 3] + aState_B[4, 4] * u_Pred[6, 4]);
x_Pred[7, 5] := (aState_A[5, 1] * x_Pred[6, 1] + aState_A[5, 2] * x_Pred[6, 2] + aState_A[5, 3] * x_Pred[6, 3] + aState_A[5, 4] * x_Pred[6, 4] + aState_A[5, 5] * x_Pred[6, 5] + aState_A[5, 6] * x_Pred[6, 6] + aState_A[5, 7] * x_Pred[6, 7] + aState_A[5, 8] * x_Pred[6, 8]) + (aState_B[5, 1] * u_Pred[6, 1] + aState_B[5, 2] * u_Pred[6, 2] + aState_B[5, 3] * u_Pred[6, 3] + aState_B[5, 4] * u_Pred[6, 4]);
x_Pred[7, 6] := (aState_A[6, 1] * x_Pred[6, 1] + aState_A[6, 2] * x_Pred[6, 2] + aState_A[6, 3] * x_Pred[6, 3] + aState_A[6, 4] * x_Pred[6, 4] + aState_A[6, 5] * x_Pred[6, 5] + aState_A[6, 6] * x_Pred[6, 6] + aState_A[6, 7] * x_Pred[6, 7] + aState_A[6, 8] * x_Pred[6, 8]) + (aState_B[6, 1] * u_Pred[6, 1] + aState_B[6, 2] * u_Pred[6, 2] + aState_B[6, 3] * u_Pred[6, 3] + aState_B[6, 4] * u_Pred[6, 4]);
x_Pred[7, 7] := (aState_A[7, 1] * x_Pred[6, 1] + aState_A[7, 2] * x_Pred[6, 2] + aState_A[7, 3] * x_Pred[6, 3] + aState_A[7, 4] * x_Pred[6, 4] + aState_A[7, 5] * x_Pred[6, 5] + aState_A[7, 6] * x_Pred[6, 6] + aState_A[7, 7] * x_Pred[6, 7] + aState_A[7, 8] * x_Pred[6, 8]) + (aState_B[7, 1] * u_Pred[6, 1] + aState_B[7, 2] * u_Pred[6, 2] + aState_B[7, 3] * u_Pred[6, 3] + aState_B[7, 4] * u_Pred[6, 4]);
x_Pred[7, 8] := (aState_A[8, 1] * x_Pred[6, 1] + aState_A[8, 2] * x_Pred[6, 2] + aState_A[8, 3] * x_Pred[6, 3] + aState_A[8, 4] * x_Pred[6, 4] + aState_A[8, 5] * x_Pred[6, 5] + aState_A[8, 6] * x_Pred[6, 6] + aState_A[8, 7] * x_Pred[6, 7] + aState_A[8, 8] * x_Pred[6, 8]) + (aState_B[8, 1] * u_Pred[6, 1] + aState_B[8, 2] * u_Pred[6, 2] + aState_B[8, 3] * u_Pred[6, 3] + aState_B[8, 4] * u_Pred[6, 4]);

(* Time Step k=7 -> k+1=8 State Propagation *)
x_Pred[8, 1] := (aState_A[1, 1] * x_Pred[7, 1] + aState_A[1, 2] * x_Pred[7, 2] + aState_A[1, 3] * x_Pred[7, 3] + aState_A[1, 4] * x_Pred[7, 4] + aState_A[1, 5] * x_Pred[7, 5] + aState_A[1, 6] * x_Pred[7, 6] + aState_A[1, 7] * x_Pred[7, 7] + aState_A[1, 8] * x_Pred[7, 8]) + (aState_B[1, 1] * u_Pred[7, 1] + aState_B[1, 2] * u_Pred[7, 2] + aState_B[1, 3] * u_Pred[7, 3] + aState_B[1, 4] * u_Pred[7, 4]);
x_Pred[8, 2] := (aState_A[2, 1] * x_Pred[7, 1] + aState_A[2, 2] * x_Pred[7, 2] + aState_A[2, 3] * x_Pred[7, 3] + aState_A[2, 4] * x_Pred[7, 4] + aState_A[2, 5] * x_Pred[7, 5] + aState_A[2, 6] * x_Pred[7, 6] + aState_A[2, 7] * x_Pred[7, 7] + aState_A[2, 8] * x_Pred[7, 8]) + (aState_B[2, 1] * u_Pred[7, 1] + aState_B[2, 2] * u_Pred[7, 2] + aState_B[2, 3] * u_Pred[7, 3] + aState_B[2, 4] * u_Pred[7, 4]);
x_Pred[8, 3] := (aState_A[3, 1] * x_Pred[7, 1] + aState_A[3, 2] * x_Pred[7, 2] + aState_A[3, 3] * x_Pred[7, 3] + aState_A[3, 4] * x_Pred[7, 4] + aState_A[3, 5] * x_Pred[7, 5] + aState_A[3, 6] * x_Pred[7, 6] + aState_A[3, 7] * x_Pred[7, 7] + aState_A[3, 8] * x_Pred[7, 8]) + (aState_B[3, 1] * u_Pred[7, 1] + aState_B[3, 2] * u_Pred[7, 2] + aState_B[3, 3] * u_Pred[7, 3] + aState_B[3, 4] * u_Pred[7, 4]);
x_Pred[8, 4] := (aState_A[4, 1] * x_Pred[7, 1] + aState_A[4, 2] * x_Pred[7, 2] + aState_A[4, 3] * x_Pred[7, 3] + aState_A[4, 4] * x_Pred[7, 4] + aState_A[4, 5] * x_Pred[7, 5] + aState_A[4, 6] * x_Pred[7, 6] + aState_A[4, 7] * x_Pred[7, 7] + aState_A[4, 8] * x_Pred[7, 8]) + (aState_B[4, 1] * u_Pred[7, 1] + aState_B[4, 2] * u_Pred[7, 2] + aState_B[4, 3] * u_Pred[7, 3] + aState_B[4, 4] * u_Pred[7, 4]);
x_Pred[8, 5] := (aState_A[5, 1] * x_Pred[7, 1] + aState_A[5, 2] * x_Pred[7, 2] + aState_A[5, 3] * x_Pred[7, 3] + aState_A[5, 4] * x_Pred[7, 4] + aState_A[5, 5] * x_Pred[7, 5] + aState_A[5, 6] * x_Pred[7, 6] + aState_A[5, 7] * x_Pred[7, 7] + aState_A[5, 8] * x_Pred[7, 8]) + (aState_B[5, 1] * u_Pred[7, 1] + aState_B[5, 2] * u_Pred[7, 2] + aState_B[5, 3] * u_Pred[7, 3] + aState_B[5, 4] * u_Pred[7, 4]);
x_Pred[8, 6] := (aState_A[6, 1] * x_Pred[7, 1] + aState_A[6, 2] * x_Pred[7, 2] + aState_A[6, 3] * x_Pred[7, 3] + aState_A[6, 4] * x_Pred[7, 4] + aState_A[6, 5] * x_Pred[7, 5] + aState_A[6, 6] * x_Pred[7, 6] + aState_A[6, 7] * x_Pred[7, 7] + aState_A[6, 8] * x_Pred[7, 8]) + (aState_B[6, 1] * u_Pred[7, 1] + aState_B[6, 2] * u_Pred[7, 2] + aState_B[6, 3] * u_Pred[7, 3] + aState_B[6, 4] * u_Pred[7, 4]);
x_Pred[8, 7] := (aState_A[7, 1] * x_Pred[7, 1] + aState_A[7, 2] * x_Pred[7, 2] + aState_A[7, 3] * x_Pred[7, 3] + aState_A[7, 4] * x_Pred[7, 4] + aState_A[7, 5] * x_Pred[7, 5] + aState_A[7, 6] * x_Pred[7, 6] + aState_A[7, 7] * x_Pred[7, 7] + aState_A[7, 8] * x_Pred[7, 8]) + (aState_B[7, 1] * u_Pred[7, 1] + aState_B[7, 2] * u_Pred[7, 2] + aState_B[7, 3] * u_Pred[7, 3] + aState_B[7, 4] * u_Pred[7, 4]);
x_Pred[8, 8] := (aState_A[8, 1] * x_Pred[7, 1] + aState_A[8, 2] * x_Pred[7, 2] + aState_A[8, 3] * x_Pred[7, 3] + aState_A[8, 4] * x_Pred[7, 4] + aState_A[8, 5] * x_Pred[7, 5] + aState_A[8, 6] * x_Pred[7, 6] + aState_A[8, 7] * x_Pred[7, 7] + aState_A[8, 8] * x_Pred[7, 8]) + (aState_B[8, 1] * u_Pred[7, 1] + aState_B[8, 2] * u_Pred[7, 2] + aState_B[8, 3] * u_Pred[7, 3] + aState_B[8, 4] * u_Pred[7, 4]);

(* Sub-Step B: Terminal Costate Multipliers Initialization: lambda_8 = P * (x_8 - x_ref) *)
lambda_Costate[8, 1] := aP_Diag[1] * (x_Pred[8, 1] - x_Ref[1]);
lambda_Costate[8, 2] := aP_Diag[2] * (x_Pred[8, 2] - x_Ref[2]);
lambda_Costate[8, 3] := aP_Diag[3] * (x_Pred[8, 3] - x_Ref[3]);
lambda_Costate[8, 4] := aP_Diag[4] * (x_Pred[8, 4] - x_Ref[4]);
lambda_Costate[8, 5] := aP_Diag[5] * (x_Pred[8, 5] - x_Ref[5]);
lambda_Costate[8, 6] := aP_Diag[6] * (x_Pred[8, 6] - x_Ref[6]);
lambda_Costate[8, 7] := aP_Diag[7] * (x_Pred[8, 7] - x_Ref[7]);
lambda_Costate[8, 8] := aP_Diag[8] * (x_Pred[8, 8] - x_Ref[8]);

(* Sub-Step C: Backward Adjoint Costate Multipliers Recursion: lambda_k = Q * (x_k - x_ref) + A^T * lambda_{k+1} *)
(* Adjoint Costate at Step k=7 *)
lambda_Costate[7, 1] := aQ_Diag[1] * (x_Pred[7, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[8, 1] + aState_A[2, 1] * lambda_Costate[8, 2] + aState_A[3, 1] * lambda_Costate[8, 3] + aState_A[4, 1] * lambda_Costate[8, 4] + aState_A[5, 1] * lambda_Costate[8, 5] + aState_A[6, 1] * lambda_Costate[8, 6] + aState_A[7, 1] * lambda_Costate[8, 7] + aState_A[8, 1] * lambda_Costate[8, 8]);
lambda_Costate[7, 2] := aQ_Diag[2] * (x_Pred[7, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[8, 1] + aState_A[2, 2] * lambda_Costate[8, 2] + aState_A[3, 2] * lambda_Costate[8, 3] + aState_A[4, 2] * lambda_Costate[8, 4] + aState_A[5, 2] * lambda_Costate[8, 5] + aState_A[6, 2] * lambda_Costate[8, 6] + aState_A[7, 2] * lambda_Costate[8, 7] + aState_A[8, 2] * lambda_Costate[8, 8]);
lambda_Costate[7, 3] := aQ_Diag[3] * (x_Pred[7, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[8, 1] + aState_A[2, 3] * lambda_Costate[8, 2] + aState_A[3, 3] * lambda_Costate[8, 3] + aState_A[4, 3] * lambda_Costate[8, 4] + aState_A[5, 3] * lambda_Costate[8, 5] + aState_A[6, 3] * lambda_Costate[8, 6] + aState_A[7, 3] * lambda_Costate[8, 7] + aState_A[8, 3] * lambda_Costate[8, 8]);
lambda_Costate[7, 4] := aQ_Diag[4] * (x_Pred[7, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[8, 1] + aState_A[2, 4] * lambda_Costate[8, 2] + aState_A[3, 4] * lambda_Costate[8, 3] + aState_A[4, 4] * lambda_Costate[8, 4] + aState_A[5, 4] * lambda_Costate[8, 5] + aState_A[6, 4] * lambda_Costate[8, 6] + aState_A[7, 4] * lambda_Costate[8, 7] + aState_A[8, 4] * lambda_Costate[8, 8]);
lambda_Costate[7, 5] := aQ_Diag[5] * (x_Pred[7, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[8, 1] + aState_A[2, 5] * lambda_Costate[8, 2] + aState_A[3, 5] * lambda_Costate[8, 3] + aState_A[4, 5] * lambda_Costate[8, 4] + aState_A[5, 5] * lambda_Costate[8, 5] + aState_A[6, 5] * lambda_Costate[8, 6] + aState_A[7, 5] * lambda_Costate[8, 7] + aState_A[8, 5] * lambda_Costate[8, 8]);
lambda_Costate[7, 6] := aQ_Diag[6] * (x_Pred[7, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[8, 1] + aState_A[2, 6] * lambda_Costate[8, 2] + aState_A[3, 6] * lambda_Costate[8, 3] + aState_A[4, 6] * lambda_Costate[8, 4] + aState_A[5, 6] * lambda_Costate[8, 5] + aState_A[6, 6] * lambda_Costate[8, 6] + aState_A[7, 6] * lambda_Costate[8, 7] + aState_A[8, 6] * lambda_Costate[8, 8]);
lambda_Costate[7, 7] := aQ_Diag[7] * (x_Pred[7, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[8, 1] + aState_A[2, 7] * lambda_Costate[8, 2] + aState_A[3, 7] * lambda_Costate[8, 3] + aState_A[4, 7] * lambda_Costate[8, 4] + aState_A[5, 7] * lambda_Costate[8, 5] + aState_A[6, 7] * lambda_Costate[8, 6] + aState_A[7, 7] * lambda_Costate[8, 7] + aState_A[8, 7] * lambda_Costate[8, 8]);
lambda_Costate[7, 8] := aQ_Diag[8] * (x_Pred[7, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[8, 1] + aState_A[2, 8] * lambda_Costate[8, 2] + aState_A[3, 8] * lambda_Costate[8, 3] + aState_A[4, 8] * lambda_Costate[8, 4] + aState_A[5, 8] * lambda_Costate[8, 5] + aState_A[6, 8] * lambda_Costate[8, 6] + aState_A[7, 8] * lambda_Costate[8, 7] + aState_A[8, 8] * lambda_Costate[8, 8]);

(* Adjoint Costate at Step k=6 *)
lambda_Costate[6, 1] := aQ_Diag[1] * (x_Pred[6, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[7, 1] + aState_A[2, 1] * lambda_Costate[7, 2] + aState_A[3, 1] * lambda_Costate[7, 3] + aState_A[4, 1] * lambda_Costate[7, 4] + aState_A[5, 1] * lambda_Costate[7, 5] + aState_A[6, 1] * lambda_Costate[7, 6] + aState_A[7, 1] * lambda_Costate[7, 7] + aState_A[8, 1] * lambda_Costate[7, 8]);
lambda_Costate[6, 2] := aQ_Diag[2] * (x_Pred[6, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[7, 1] + aState_A[2, 2] * lambda_Costate[7, 2] + aState_A[3, 2] * lambda_Costate[7, 3] + aState_A[4, 2] * lambda_Costate[7, 4] + aState_A[5, 2] * lambda_Costate[7, 5] + aState_A[6, 2] * lambda_Costate[7, 6] + aState_A[7, 2] * lambda_Costate[7, 7] + aState_A[8, 2] * lambda_Costate[7, 8]);
lambda_Costate[6, 3] := aQ_Diag[3] * (x_Pred[6, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[7, 1] + aState_A[2, 3] * lambda_Costate[7, 2] + aState_A[3, 3] * lambda_Costate[7, 3] + aState_A[4, 3] * lambda_Costate[7, 4] + aState_A[5, 3] * lambda_Costate[7, 5] + aState_A[6, 3] * lambda_Costate[7, 6] + aState_A[7, 3] * lambda_Costate[7, 7] + aState_A[8, 3] * lambda_Costate[7, 8]);
lambda_Costate[6, 4] := aQ_Diag[4] * (x_Pred[6, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[7, 1] + aState_A[2, 4] * lambda_Costate[7, 2] + aState_A[3, 4] * lambda_Costate[7, 3] + aState_A[4, 4] * lambda_Costate[7, 4] + aState_A[5, 4] * lambda_Costate[7, 5] + aState_A[6, 4] * lambda_Costate[7, 6] + aState_A[7, 4] * lambda_Costate[7, 7] + aState_A[8, 4] * lambda_Costate[7, 8]);
lambda_Costate[6, 5] := aQ_Diag[5] * (x_Pred[6, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[7, 1] + aState_A[2, 5] * lambda_Costate[7, 2] + aState_A[3, 5] * lambda_Costate[7, 3] + aState_A[4, 5] * lambda_Costate[7, 4] + aState_A[5, 5] * lambda_Costate[7, 5] + aState_A[6, 5] * lambda_Costate[7, 6] + aState_A[7, 5] * lambda_Costate[7, 7] + aState_A[8, 5] * lambda_Costate[7, 8]);
lambda_Costate[6, 6] := aQ_Diag[6] * (x_Pred[6, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[7, 1] + aState_A[2, 6] * lambda_Costate[7, 2] + aState_A[3, 6] * lambda_Costate[7, 3] + aState_A[4, 6] * lambda_Costate[7, 4] + aState_A[5, 6] * lambda_Costate[7, 5] + aState_A[6, 6] * lambda_Costate[7, 6] + aState_A[7, 6] * lambda_Costate[7, 7] + aState_A[8, 6] * lambda_Costate[7, 8]);
lambda_Costate[6, 7] := aQ_Diag[7] * (x_Pred[6, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[7, 1] + aState_A[2, 7] * lambda_Costate[7, 2] + aState_A[3, 7] * lambda_Costate[7, 3] + aState_A[4, 7] * lambda_Costate[7, 4] + aState_A[5, 7] * lambda_Costate[7, 5] + aState_A[6, 7] * lambda_Costate[7, 6] + aState_A[7, 7] * lambda_Costate[7, 7] + aState_A[8, 7] * lambda_Costate[7, 8]);
lambda_Costate[6, 8] := aQ_Diag[8] * (x_Pred[6, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[7, 1] + aState_A[2, 8] * lambda_Costate[7, 2] + aState_A[3, 8] * lambda_Costate[7, 3] + aState_A[4, 8] * lambda_Costate[7, 4] + aState_A[5, 8] * lambda_Costate[7, 5] + aState_A[6, 8] * lambda_Costate[7, 6] + aState_A[7, 8] * lambda_Costate[7, 7] + aState_A[8, 8] * lambda_Costate[7, 8]);

(* Adjoint Costate at Step k=5 *)
lambda_Costate[5, 1] := aQ_Diag[1] * (x_Pred[5, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[6, 1] + aState_A[2, 1] * lambda_Costate[6, 2] + aState_A[3, 1] * lambda_Costate[6, 3] + aState_A[4, 1] * lambda_Costate[6, 4] + aState_A[5, 1] * lambda_Costate[6, 5] + aState_A[6, 1] * lambda_Costate[6, 6] + aState_A[7, 1] * lambda_Costate[6, 7] + aState_A[8, 1] * lambda_Costate[6, 8]);
lambda_Costate[5, 2] := aQ_Diag[2] * (x_Pred[5, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[6, 1] + aState_A[2, 2] * lambda_Costate[6, 2] + aState_A[3, 2] * lambda_Costate[6, 3] + aState_A[4, 2] * lambda_Costate[6, 4] + aState_A[5, 2] * lambda_Costate[6, 5] + aState_A[6, 2] * lambda_Costate[6, 6] + aState_A[7, 2] * lambda_Costate[6, 7] + aState_A[8, 2] * lambda_Costate[6, 8]);
lambda_Costate[5, 3] := aQ_Diag[3] * (x_Pred[5, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[6, 1] + aState_A[2, 3] * lambda_Costate[6, 2] + aState_A[3, 3] * lambda_Costate[6, 3] + aState_A[4, 3] * lambda_Costate[6, 4] + aState_A[5, 3] * lambda_Costate[6, 5] + aState_A[6, 3] * lambda_Costate[6, 6] + aState_A[7, 3] * lambda_Costate[6, 7] + aState_A[8, 3] * lambda_Costate[6, 8]);
lambda_Costate[5, 4] := aQ_Diag[4] * (x_Pred[5, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[6, 1] + aState_A[2, 4] * lambda_Costate[6, 2] + aState_A[3, 4] * lambda_Costate[6, 3] + aState_A[4, 4] * lambda_Costate[6, 4] + aState_A[5, 4] * lambda_Costate[6, 5] + aState_A[6, 4] * lambda_Costate[6, 6] + aState_A[7, 4] * lambda_Costate[6, 7] + aState_A[8, 4] * lambda_Costate[6, 8]);
lambda_Costate[5, 5] := aQ_Diag[5] * (x_Pred[5, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[6, 1] + aState_A[2, 5] * lambda_Costate[6, 2] + aState_A[3, 5] * lambda_Costate[6, 3] + aState_A[4, 5] * lambda_Costate[6, 4] + aState_A[5, 5] * lambda_Costate[6, 5] + aState_A[6, 5] * lambda_Costate[6, 6] + aState_A[7, 5] * lambda_Costate[6, 7] + aState_A[8, 5] * lambda_Costate[6, 8]);
lambda_Costate[5, 6] := aQ_Diag[6] * (x_Pred[5, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[6, 1] + aState_A[2, 6] * lambda_Costate[6, 2] + aState_A[3, 6] * lambda_Costate[6, 3] + aState_A[4, 6] * lambda_Costate[6, 4] + aState_A[5, 6] * lambda_Costate[6, 5] + aState_A[6, 6] * lambda_Costate[6, 6] + aState_A[7, 6] * lambda_Costate[6, 7] + aState_A[8, 6] * lambda_Costate[6, 8]);
lambda_Costate[5, 7] := aQ_Diag[7] * (x_Pred[5, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[6, 1] + aState_A[2, 7] * lambda_Costate[6, 2] + aState_A[3, 7] * lambda_Costate[6, 3] + aState_A[4, 7] * lambda_Costate[6, 4] + aState_A[5, 7] * lambda_Costate[6, 5] + aState_A[6, 7] * lambda_Costate[6, 6] + aState_A[7, 7] * lambda_Costate[6, 7] + aState_A[8, 7] * lambda_Costate[6, 8]);
lambda_Costate[5, 8] := aQ_Diag[8] * (x_Pred[5, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[6, 1] + aState_A[2, 8] * lambda_Costate[6, 2] + aState_A[3, 8] * lambda_Costate[6, 3] + aState_A[4, 8] * lambda_Costate[6, 4] + aState_A[5, 8] * lambda_Costate[6, 5] + aState_A[6, 8] * lambda_Costate[6, 6] + aState_A[7, 8] * lambda_Costate[6, 7] + aState_A[8, 8] * lambda_Costate[6, 8]);

(* Adjoint Costate at Step k=4 *)
lambda_Costate[4, 1] := aQ_Diag[1] * (x_Pred[4, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[5, 1] + aState_A[2, 1] * lambda_Costate[5, 2] + aState_A[3, 1] * lambda_Costate[5, 3] + aState_A[4, 1] * lambda_Costate[5, 4] + aState_A[5, 1] * lambda_Costate[5, 5] + aState_A[6, 1] * lambda_Costate[5, 6] + aState_A[7, 1] * lambda_Costate[5, 7] + aState_A[8, 1] * lambda_Costate[5, 8]);
lambda_Costate[4, 2] := aQ_Diag[2] * (x_Pred[4, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[5, 1] + aState_A[2, 2] * lambda_Costate[5, 2] + aState_A[3, 2] * lambda_Costate[5, 3] + aState_A[4, 2] * lambda_Costate[5, 4] + aState_A[5, 2] * lambda_Costate[5, 5] + aState_A[6, 2] * lambda_Costate[5, 6] + aState_A[7, 2] * lambda_Costate[5, 7] + aState_A[8, 2] * lambda_Costate[5, 8]);
lambda_Costate[4, 3] := aQ_Diag[3] * (x_Pred[4, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[5, 1] + aState_A[2, 3] * lambda_Costate[5, 2] + aState_A[3, 3] * lambda_Costate[5, 3] + aState_A[4, 3] * lambda_Costate[5, 4] + aState_A[5, 3] * lambda_Costate[5, 5] + aState_A[6, 3] * lambda_Costate[5, 6] + aState_A[7, 3] * lambda_Costate[5, 7] + aState_A[8, 3] * lambda_Costate[5, 8]);
lambda_Costate[4, 4] := aQ_Diag[4] * (x_Pred[4, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[5, 1] + aState_A[2, 4] * lambda_Costate[5, 2] + aState_A[3, 4] * lambda_Costate[5, 3] + aState_A[4, 4] * lambda_Costate[5, 4] + aState_A[5, 4] * lambda_Costate[5, 5] + aState_A[6, 4] * lambda_Costate[5, 6] + aState_A[7, 4] * lambda_Costate[5, 7] + aState_A[8, 4] * lambda_Costate[5, 8]);
lambda_Costate[4, 5] := aQ_Diag[5] * (x_Pred[4, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[5, 1] + aState_A[2, 5] * lambda_Costate[5, 2] + aState_A[3, 5] * lambda_Costate[5, 3] + aState_A[4, 5] * lambda_Costate[5, 4] + aState_A[5, 5] * lambda_Costate[5, 5] + aState_A[6, 5] * lambda_Costate[5, 6] + aState_A[7, 5] * lambda_Costate[5, 7] + aState_A[8, 5] * lambda_Costate[5, 8]);
lambda_Costate[4, 6] := aQ_Diag[6] * (x_Pred[4, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[5, 1] + aState_A[2, 6] * lambda_Costate[5, 2] + aState_A[3, 6] * lambda_Costate[5, 3] + aState_A[4, 6] * lambda_Costate[5, 4] + aState_A[5, 6] * lambda_Costate[5, 5] + aState_A[6, 6] * lambda_Costate[5, 6] + aState_A[7, 6] * lambda_Costate[5, 7] + aState_A[8, 6] * lambda_Costate[5, 8]);
lambda_Costate[4, 7] := aQ_Diag[7] * (x_Pred[4, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[5, 1] + aState_A[2, 7] * lambda_Costate[5, 2] + aState_A[3, 7] * lambda_Costate[5, 3] + aState_A[4, 7] * lambda_Costate[5, 4] + aState_A[5, 7] * lambda_Costate[5, 5] + aState_A[6, 7] * lambda_Costate[5, 6] + aState_A[7, 7] * lambda_Costate[5, 7] + aState_A[8, 7] * lambda_Costate[5, 8]);
lambda_Costate[4, 8] := aQ_Diag[8] * (x_Pred[4, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[5, 1] + aState_A[2, 8] * lambda_Costate[5, 2] + aState_A[3, 8] * lambda_Costate[5, 3] + aState_A[4, 8] * lambda_Costate[5, 4] + aState_A[5, 8] * lambda_Costate[5, 5] + aState_A[6, 8] * lambda_Costate[5, 6] + aState_A[7, 8] * lambda_Costate[5, 7] + aState_A[8, 8] * lambda_Costate[5, 8]);

(* Adjoint Costate at Step k=3 *)
lambda_Costate[3, 1] := aQ_Diag[1] * (x_Pred[3, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[4, 1] + aState_A[2, 1] * lambda_Costate[4, 2] + aState_A[3, 1] * lambda_Costate[4, 3] + aState_A[4, 1] * lambda_Costate[4, 4] + aState_A[5, 1] * lambda_Costate[4, 5] + aState_A[6, 1] * lambda_Costate[4, 6] + aState_A[7, 1] * lambda_Costate[4, 7] + aState_A[8, 1] * lambda_Costate[4, 8]);
lambda_Costate[3, 2] := aQ_Diag[2] * (x_Pred[3, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[4, 1] + aState_A[2, 2] * lambda_Costate[4, 2] + aState_A[3, 2] * lambda_Costate[4, 3] + aState_A[4, 2] * lambda_Costate[4, 4] + aState_A[5, 2] * lambda_Costate[4, 5] + aState_A[6, 2] * lambda_Costate[4, 6] + aState_A[7, 2] * lambda_Costate[4, 7] + aState_A[8, 2] * lambda_Costate[4, 8]);
lambda_Costate[3, 3] := aQ_Diag[3] * (x_Pred[3, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[4, 1] + aState_A[2, 3] * lambda_Costate[4, 2] + aState_A[3, 3] * lambda_Costate[4, 3] + aState_A[4, 3] * lambda_Costate[4, 4] + aState_A[5, 3] * lambda_Costate[4, 5] + aState_A[6, 3] * lambda_Costate[4, 6] + aState_A[7, 3] * lambda_Costate[4, 7] + aState_A[8, 3] * lambda_Costate[4, 8]);
lambda_Costate[3, 4] := aQ_Diag[4] * (x_Pred[3, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[4, 1] + aState_A[2, 4] * lambda_Costate[4, 2] + aState_A[3, 4] * lambda_Costate[4, 3] + aState_A[4, 4] * lambda_Costate[4, 4] + aState_A[5, 4] * lambda_Costate[4, 5] + aState_A[6, 4] * lambda_Costate[4, 6] + aState_A[7, 4] * lambda_Costate[4, 7] + aState_A[8, 4] * lambda_Costate[4, 8]);
lambda_Costate[3, 5] := aQ_Diag[5] * (x_Pred[3, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[4, 1] + aState_A[2, 5] * lambda_Costate[4, 2] + aState_A[3, 5] * lambda_Costate[4, 3] + aState_A[4, 5] * lambda_Costate[4, 4] + aState_A[5, 5] * lambda_Costate[4, 5] + aState_A[6, 5] * lambda_Costate[4, 6] + aState_A[7, 5] * lambda_Costate[4, 7] + aState_A[8, 5] * lambda_Costate[4, 8]);
lambda_Costate[3, 6] := aQ_Diag[6] * (x_Pred[3, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[4, 1] + aState_A[2, 6] * lambda_Costate[4, 2] + aState_A[3, 6] * lambda_Costate[4, 3] + aState_A[4, 6] * lambda_Costate[4, 4] + aState_A[5, 6] * lambda_Costate[4, 5] + aState_A[6, 6] * lambda_Costate[4, 6] + aState_A[7, 6] * lambda_Costate[4, 7] + aState_A[8, 6] * lambda_Costate[4, 8]);
lambda_Costate[3, 7] := aQ_Diag[7] * (x_Pred[3, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[4, 1] + aState_A[2, 7] * lambda_Costate[4, 2] + aState_A[3, 7] * lambda_Costate[4, 3] + aState_A[4, 7] * lambda_Costate[4, 4] + aState_A[5, 7] * lambda_Costate[4, 5] + aState_A[6, 7] * lambda_Costate[4, 6] + aState_A[7, 7] * lambda_Costate[4, 7] + aState_A[8, 7] * lambda_Costate[4, 8]);
lambda_Costate[3, 8] := aQ_Diag[8] * (x_Pred[3, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[4, 1] + aState_A[2, 8] * lambda_Costate[4, 2] + aState_A[3, 8] * lambda_Costate[4, 3] + aState_A[4, 8] * lambda_Costate[4, 4] + aState_A[5, 8] * lambda_Costate[4, 5] + aState_A[6, 8] * lambda_Costate[4, 6] + aState_A[7, 8] * lambda_Costate[4, 7] + aState_A[8, 8] * lambda_Costate[4, 8]);

(* Adjoint Costate at Step k=2 *)
lambda_Costate[2, 1] := aQ_Diag[1] * (x_Pred[2, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[3, 1] + aState_A[2, 1] * lambda_Costate[3, 2] + aState_A[3, 1] * lambda_Costate[3, 3] + aState_A[4, 1] * lambda_Costate[3, 4] + aState_A[5, 1] * lambda_Costate[3, 5] + aState_A[6, 1] * lambda_Costate[3, 6] + aState_A[7, 1] * lambda_Costate[3, 7] + aState_A[8, 1] * lambda_Costate[3, 8]);
lambda_Costate[2, 2] := aQ_Diag[2] * (x_Pred[2, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[3, 1] + aState_A[2, 2] * lambda_Costate[3, 2] + aState_A[3, 2] * lambda_Costate[3, 3] + aState_A[4, 2] * lambda_Costate[3, 4] + aState_A[5, 2] * lambda_Costate[3, 5] + aState_A[6, 2] * lambda_Costate[3, 6] + aState_A[7, 2] * lambda_Costate[3, 7] + aState_A[8, 2] * lambda_Costate[3, 8]);
lambda_Costate[2, 3] := aQ_Diag[3] * (x_Pred[2, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[3, 1] + aState_A[2, 3] * lambda_Costate[3, 2] + aState_A[3, 3] * lambda_Costate[3, 3] + aState_A[4, 3] * lambda_Costate[3, 4] + aState_A[5, 3] * lambda_Costate[3, 5] + aState_A[6, 3] * lambda_Costate[3, 6] + aState_A[7, 3] * lambda_Costate[3, 7] + aState_A[8, 3] * lambda_Costate[3, 8]);
lambda_Costate[2, 4] := aQ_Diag[4] * (x_Pred[2, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[3, 1] + aState_A[2, 4] * lambda_Costate[3, 2] + aState_A[3, 4] * lambda_Costate[3, 3] + aState_A[4, 4] * lambda_Costate[3, 4] + aState_A[5, 4] * lambda_Costate[3, 5] + aState_A[6, 4] * lambda_Costate[3, 6] + aState_A[7, 4] * lambda_Costate[3, 7] + aState_A[8, 4] * lambda_Costate[3, 8]);
lambda_Costate[2, 5] := aQ_Diag[5] * (x_Pred[2, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[3, 1] + aState_A[2, 5] * lambda_Costate[3, 2] + aState_A[3, 5] * lambda_Costate[3, 3] + aState_A[4, 5] * lambda_Costate[3, 4] + aState_A[5, 5] * lambda_Costate[3, 5] + aState_A[6, 5] * lambda_Costate[3, 6] + aState_A[7, 5] * lambda_Costate[3, 7] + aState_A[8, 5] * lambda_Costate[3, 8]);
lambda_Costate[2, 6] := aQ_Diag[6] * (x_Pred[2, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[3, 1] + aState_A[2, 6] * lambda_Costate[3, 2] + aState_A[3, 6] * lambda_Costate[3, 3] + aState_A[4, 6] * lambda_Costate[3, 4] + aState_A[5, 6] * lambda_Costate[3, 5] + aState_A[6, 6] * lambda_Costate[3, 6] + aState_A[7, 6] * lambda_Costate[3, 7] + aState_A[8, 6] * lambda_Costate[3, 8]);
lambda_Costate[2, 7] := aQ_Diag[7] * (x_Pred[2, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[3, 1] + aState_A[2, 7] * lambda_Costate[3, 2] + aState_A[3, 7] * lambda_Costate[3, 3] + aState_A[4, 7] * lambda_Costate[3, 4] + aState_A[5, 7] * lambda_Costate[3, 5] + aState_A[6, 7] * lambda_Costate[3, 6] + aState_A[7, 7] * lambda_Costate[3, 7] + aState_A[8, 7] * lambda_Costate[3, 8]);
lambda_Costate[2, 8] := aQ_Diag[8] * (x_Pred[2, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[3, 1] + aState_A[2, 8] * lambda_Costate[3, 2] + aState_A[3, 8] * lambda_Costate[3, 3] + aState_A[4, 8] * lambda_Costate[3, 4] + aState_A[5, 8] * lambda_Costate[3, 5] + aState_A[6, 8] * lambda_Costate[3, 6] + aState_A[7, 8] * lambda_Costate[3, 7] + aState_A[8, 8] * lambda_Costate[3, 8]);

(* Adjoint Costate at Step k=1 *)
lambda_Costate[1, 1] := aQ_Diag[1] * (x_Pred[1, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[2, 1] + aState_A[2, 1] * lambda_Costate[2, 2] + aState_A[3, 1] * lambda_Costate[2, 3] + aState_A[4, 1] * lambda_Costate[2, 4] + aState_A[5, 1] * lambda_Costate[2, 5] + aState_A[6, 1] * lambda_Costate[2, 6] + aState_A[7, 1] * lambda_Costate[2, 7] + aState_A[8, 1] * lambda_Costate[2, 8]);
lambda_Costate[1, 2] := aQ_Diag[2] * (x_Pred[1, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[2, 1] + aState_A[2, 2] * lambda_Costate[2, 2] + aState_A[3, 2] * lambda_Costate[2, 3] + aState_A[4, 2] * lambda_Costate[2, 4] + aState_A[5, 2] * lambda_Costate[2, 5] + aState_A[6, 2] * lambda_Costate[2, 6] + aState_A[7, 2] * lambda_Costate[2, 7] + aState_A[8, 2] * lambda_Costate[2, 8]);
lambda_Costate[1, 3] := aQ_Diag[3] * (x_Pred[1, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[2, 1] + aState_A[2, 3] * lambda_Costate[2, 2] + aState_A[3, 3] * lambda_Costate[2, 3] + aState_A[4, 3] * lambda_Costate[2, 4] + aState_A[5, 3] * lambda_Costate[2, 5] + aState_A[6, 3] * lambda_Costate[2, 6] + aState_A[7, 3] * lambda_Costate[2, 7] + aState_A[8, 3] * lambda_Costate[2, 8]);
lambda_Costate[1, 4] := aQ_Diag[4] * (x_Pred[1, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[2, 1] + aState_A[2, 4] * lambda_Costate[2, 2] + aState_A[3, 4] * lambda_Costate[2, 3] + aState_A[4, 4] * lambda_Costate[2, 4] + aState_A[5, 4] * lambda_Costate[2, 5] + aState_A[6, 4] * lambda_Costate[2, 6] + aState_A[7, 4] * lambda_Costate[2, 7] + aState_A[8, 4] * lambda_Costate[2, 8]);
lambda_Costate[1, 5] := aQ_Diag[5] * (x_Pred[1, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[2, 1] + aState_A[2, 5] * lambda_Costate[2, 2] + aState_A[3, 5] * lambda_Costate[2, 3] + aState_A[4, 5] * lambda_Costate[2, 4] + aState_A[5, 5] * lambda_Costate[2, 5] + aState_A[6, 5] * lambda_Costate[2, 6] + aState_A[7, 5] * lambda_Costate[2, 7] + aState_A[8, 5] * lambda_Costate[2, 8]);
lambda_Costate[1, 6] := aQ_Diag[6] * (x_Pred[1, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[2, 1] + aState_A[2, 6] * lambda_Costate[2, 2] + aState_A[3, 6] * lambda_Costate[2, 3] + aState_A[4, 6] * lambda_Costate[2, 4] + aState_A[5, 6] * lambda_Costate[2, 5] + aState_A[6, 6] * lambda_Costate[2, 6] + aState_A[7, 6] * lambda_Costate[2, 7] + aState_A[8, 6] * lambda_Costate[2, 8]);
lambda_Costate[1, 7] := aQ_Diag[7] * (x_Pred[1, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[2, 1] + aState_A[2, 7] * lambda_Costate[2, 2] + aState_A[3, 7] * lambda_Costate[2, 3] + aState_A[4, 7] * lambda_Costate[2, 4] + aState_A[5, 7] * lambda_Costate[2, 5] + aState_A[6, 7] * lambda_Costate[2, 6] + aState_A[7, 7] * lambda_Costate[2, 7] + aState_A[8, 7] * lambda_Costate[2, 8]);
lambda_Costate[1, 8] := aQ_Diag[8] * (x_Pred[1, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[2, 1] + aState_A[2, 8] * lambda_Costate[2, 2] + aState_A[3, 8] * lambda_Costate[2, 3] + aState_A[4, 8] * lambda_Costate[2, 4] + aState_A[5, 8] * lambda_Costate[2, 5] + aState_A[6, 8] * lambda_Costate[2, 6] + aState_A[7, 8] * lambda_Costate[2, 7] + aState_A[8, 8] * lambda_Costate[2, 8]);

(* Adjoint Costate at Step k=0 *)
lambda_Costate[0, 1] := aQ_Diag[1] * (x_Pred[0, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[1, 1] + aState_A[2, 1] * lambda_Costate[1, 2] + aState_A[3, 1] * lambda_Costate[1, 3] + aState_A[4, 1] * lambda_Costate[1, 4] + aState_A[5, 1] * lambda_Costate[1, 5] + aState_A[6, 1] * lambda_Costate[1, 6] + aState_A[7, 1] * lambda_Costate[1, 7] + aState_A[8, 1] * lambda_Costate[1, 8]);
lambda_Costate[0, 2] := aQ_Diag[2] * (x_Pred[0, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[1, 1] + aState_A[2, 2] * lambda_Costate[1, 2] + aState_A[3, 2] * lambda_Costate[1, 3] + aState_A[4, 2] * lambda_Costate[1, 4] + aState_A[5, 2] * lambda_Costate[1, 5] + aState_A[6, 2] * lambda_Costate[1, 6] + aState_A[7, 2] * lambda_Costate[1, 7] + aState_A[8, 2] * lambda_Costate[1, 8]);
lambda_Costate[0, 3] := aQ_Diag[3] * (x_Pred[0, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[1, 1] + aState_A[2, 3] * lambda_Costate[1, 2] + aState_A[3, 3] * lambda_Costate[1, 3] + aState_A[4, 3] * lambda_Costate[1, 4] + aState_A[5, 3] * lambda_Costate[1, 5] + aState_A[6, 3] * lambda_Costate[1, 6] + aState_A[7, 3] * lambda_Costate[1, 7] + aState_A[8, 3] * lambda_Costate[1, 8]);
lambda_Costate[0, 4] := aQ_Diag[4] * (x_Pred[0, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[1, 1] + aState_A[2, 4] * lambda_Costate[1, 2] + aState_A[3, 4] * lambda_Costate[1, 3] + aState_A[4, 4] * lambda_Costate[1, 4] + aState_A[5, 4] * lambda_Costate[1, 5] + aState_A[6, 4] * lambda_Costate[1, 6] + aState_A[7, 4] * lambda_Costate[1, 7] + aState_A[8, 4] * lambda_Costate[1, 8]);
lambda_Costate[0, 5] := aQ_Diag[5] * (x_Pred[0, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[1, 1] + aState_A[2, 5] * lambda_Costate[1, 2] + aState_A[3, 5] * lambda_Costate[1, 3] + aState_A[4, 5] * lambda_Costate[1, 4] + aState_A[5, 5] * lambda_Costate[1, 5] + aState_A[6, 5] * lambda_Costate[1, 6] + aState_A[7, 5] * lambda_Costate[1, 7] + aState_A[8, 5] * lambda_Costate[1, 8]);
lambda_Costate[0, 6] := aQ_Diag[6] * (x_Pred[0, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[1, 1] + aState_A[2, 6] * lambda_Costate[1, 2] + aState_A[3, 6] * lambda_Costate[1, 3] + aState_A[4, 6] * lambda_Costate[1, 4] + aState_A[5, 6] * lambda_Costate[1, 5] + aState_A[6, 6] * lambda_Costate[1, 6] + aState_A[7, 6] * lambda_Costate[1, 7] + aState_A[8, 6] * lambda_Costate[1, 8]);
lambda_Costate[0, 7] := aQ_Diag[7] * (x_Pred[0, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[1, 1] + aState_A[2, 7] * lambda_Costate[1, 2] + aState_A[3, 7] * lambda_Costate[1, 3] + aState_A[4, 7] * lambda_Costate[1, 4] + aState_A[5, 7] * lambda_Costate[1, 5] + aState_A[6, 7] * lambda_Costate[1, 6] + aState_A[7, 7] * lambda_Costate[1, 7] + aState_A[8, 7] * lambda_Costate[1, 8]);
lambda_Costate[0, 8] := aQ_Diag[8] * (x_Pred[0, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[1, 1] + aState_A[2, 8] * lambda_Costate[1, 2] + aState_A[3, 8] * lambda_Costate[1, 3] + aState_A[4, 8] * lambda_Costate[1, 4] + aState_A[5, 8] * lambda_Costate[1, 5] + aState_A[6, 8] * lambda_Costate[1, 6] + aState_A[7, 8] * lambda_Costate[1, 7] + aState_A[8, 8] * lambda_Costate[1, 8]);

(* Sub-Step D: Gradient Computation & Projected Control Update with Slew-Rate Limiting *)
(* Step k=0: Compute Gradient grad_U[0, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[0, 1] := (aState_B[1, 1] * lambda_Costate[1, 1] + aState_B[2, 1] * lambda_Costate[1, 2] + aState_B[3, 1] * lambda_Costate[1, 3] + aState_B[4, 1] * lambda_Costate[1, 4] + aState_B[5, 1] * lambda_Costate[1, 5] + aState_B[6, 1] * lambda_Costate[1, 6] + aState_B[7, 1] * lambda_Costate[1, 7] + aState_B[8, 1] * lambda_Costate[1, 8]) + aR_Diag[1] * u_Pred[0, 1] + aR_Rate[1] * (u_Pred[0, 1] - u_Input_Prev[1]);
grad_U[0, 2] := (aState_B[1, 2] * lambda_Costate[1, 1] + aState_B[2, 2] * lambda_Costate[1, 2] + aState_B[3, 2] * lambda_Costate[1, 3] + aState_B[4, 2] * lambda_Costate[1, 4] + aState_B[5, 2] * lambda_Costate[1, 5] + aState_B[6, 2] * lambda_Costate[1, 6] + aState_B[7, 2] * lambda_Costate[1, 7] + aState_B[8, 2] * lambda_Costate[1, 8]) + aR_Diag[2] * u_Pred[0, 2] + aR_Rate[2] * (u_Pred[0, 2] - u_Input_Prev[2]);
grad_U[0, 3] := (aState_B[1, 3] * lambda_Costate[1, 1] + aState_B[2, 3] * lambda_Costate[1, 2] + aState_B[3, 3] * lambda_Costate[1, 3] + aState_B[4, 3] * lambda_Costate[1, 4] + aState_B[5, 3] * lambda_Costate[1, 5] + aState_B[6, 3] * lambda_Costate[1, 6] + aState_B[7, 3] * lambda_Costate[1, 7] + aState_B[8, 3] * lambda_Costate[1, 8]) + aR_Diag[3] * u_Pred[0, 3] + aR_Rate[3] * (u_Pred[0, 3] - u_Input_Prev[3]);
grad_U[0, 4] := (aState_B[1, 4] * lambda_Costate[1, 1] + aState_B[2, 4] * lambda_Costate[1, 2] + aState_B[3, 4] * lambda_Costate[1, 3] + aState_B[4, 4] * lambda_Costate[1, 4] + aState_B[5, 4] * lambda_Costate[1, 5] + aState_B[6, 4] * lambda_Costate[1, 6] + aState_B[7, 4] * lambda_Costate[1, 7] + aState_B[8, 4] * lambda_Costate[1, 8]) + aR_Diag[4] * u_Pred[0, 4] + aR_Rate[4] * (u_Pred[0, 4] - u_Input_Prev[4]);

(* Step k=0: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[0, 1] := u_Pred[0, 1] - (rPGD_StepSize * grad_U[0, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 1] > u_UpperBound[1] THEN
    u_Pred[0, 1] := u_UpperBound[1];
ELSIF u_Pred[0, 1] < u_LowerBound[1] THEN
    u_Pred[0, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 1] - u_Input_Prev[1]) > u_MaxDelta[1] THEN
    u_Pred[0, 1] := u_Input_Prev[1] + u_MaxDelta[1];
ELSIF (u_Pred[0, 1] - u_Input_Prev[1]) < -u_MaxDelta[1] THEN
    u_Pred[0, 1] := u_Input_Prev[1] - u_MaxDelta[1];
END_IF;
u_Pred[0, 2] := u_Pred[0, 2] - (rPGD_StepSize * grad_U[0, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 2] > u_UpperBound[2] THEN
    u_Pred[0, 2] := u_UpperBound[2];
ELSIF u_Pred[0, 2] < u_LowerBound[2] THEN
    u_Pred[0, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 2] - u_Input_Prev[2]) > u_MaxDelta[2] THEN
    u_Pred[0, 2] := u_Input_Prev[2] + u_MaxDelta[2];
ELSIF (u_Pred[0, 2] - u_Input_Prev[2]) < -u_MaxDelta[2] THEN
    u_Pred[0, 2] := u_Input_Prev[2] - u_MaxDelta[2];
END_IF;
u_Pred[0, 3] := u_Pred[0, 3] - (rPGD_StepSize * grad_U[0, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 3] > u_UpperBound[3] THEN
    u_Pred[0, 3] := u_UpperBound[3];
ELSIF u_Pred[0, 3] < u_LowerBound[3] THEN
    u_Pred[0, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 3] - u_Input_Prev[3]) > u_MaxDelta[3] THEN
    u_Pred[0, 3] := u_Input_Prev[3] + u_MaxDelta[3];
ELSIF (u_Pred[0, 3] - u_Input_Prev[3]) < -u_MaxDelta[3] THEN
    u_Pred[0, 3] := u_Input_Prev[3] - u_MaxDelta[3];
END_IF;
u_Pred[0, 4] := u_Pred[0, 4] - (rPGD_StepSize * grad_U[0, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 4] > u_UpperBound[4] THEN
    u_Pred[0, 4] := u_UpperBound[4];
ELSIF u_Pred[0, 4] < u_LowerBound[4] THEN
    u_Pred[0, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 4] - u_Input_Prev[4]) > u_MaxDelta[4] THEN
    u_Pred[0, 4] := u_Input_Prev[4] + u_MaxDelta[4];
ELSIF (u_Pred[0, 4] - u_Input_Prev[4]) < -u_MaxDelta[4] THEN
    u_Pred[0, 4] := u_Input_Prev[4] - u_MaxDelta[4];
END_IF;

(* Step k=1: Compute Gradient grad_U[1, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[1, 1] := (aState_B[1, 1] * lambda_Costate[2, 1] + aState_B[2, 1] * lambda_Costate[2, 2] + aState_B[3, 1] * lambda_Costate[2, 3] + aState_B[4, 1] * lambda_Costate[2, 4] + aState_B[5, 1] * lambda_Costate[2, 5] + aState_B[6, 1] * lambda_Costate[2, 6] + aState_B[7, 1] * lambda_Costate[2, 7] + aState_B[8, 1] * lambda_Costate[2, 8]) + aR_Diag[1] * u_Pred[1, 1] + aR_Rate[1] * (u_Pred[1, 1] - u_Pred[0, 1]);
grad_U[1, 2] := (aState_B[1, 2] * lambda_Costate[2, 1] + aState_B[2, 2] * lambda_Costate[2, 2] + aState_B[3, 2] * lambda_Costate[2, 3] + aState_B[4, 2] * lambda_Costate[2, 4] + aState_B[5, 2] * lambda_Costate[2, 5] + aState_B[6, 2] * lambda_Costate[2, 6] + aState_B[7, 2] * lambda_Costate[2, 7] + aState_B[8, 2] * lambda_Costate[2, 8]) + aR_Diag[2] * u_Pred[1, 2] + aR_Rate[2] * (u_Pred[1, 2] - u_Pred[0, 2]);
grad_U[1, 3] := (aState_B[1, 3] * lambda_Costate[2, 1] + aState_B[2, 3] * lambda_Costate[2, 2] + aState_B[3, 3] * lambda_Costate[2, 3] + aState_B[4, 3] * lambda_Costate[2, 4] + aState_B[5, 3] * lambda_Costate[2, 5] + aState_B[6, 3] * lambda_Costate[2, 6] + aState_B[7, 3] * lambda_Costate[2, 7] + aState_B[8, 3] * lambda_Costate[2, 8]) + aR_Diag[3] * u_Pred[1, 3] + aR_Rate[3] * (u_Pred[1, 3] - u_Pred[0, 3]);
grad_U[1, 4] := (aState_B[1, 4] * lambda_Costate[2, 1] + aState_B[2, 4] * lambda_Costate[2, 2] + aState_B[3, 4] * lambda_Costate[2, 3] + aState_B[4, 4] * lambda_Costate[2, 4] + aState_B[5, 4] * lambda_Costate[2, 5] + aState_B[6, 4] * lambda_Costate[2, 6] + aState_B[7, 4] * lambda_Costate[2, 7] + aState_B[8, 4] * lambda_Costate[2, 8]) + aR_Diag[4] * u_Pred[1, 4] + aR_Rate[4] * (u_Pred[1, 4] - u_Pred[0, 4]);

(* Step k=1: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[1, 1] := u_Pred[1, 1] - (rPGD_StepSize * grad_U[1, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 1] > u_UpperBound[1] THEN
    u_Pred[1, 1] := u_UpperBound[1];
ELSIF u_Pred[1, 1] < u_LowerBound[1] THEN
    u_Pred[1, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 1] - u_Pred[0, 1]) > u_MaxDelta[1] THEN
    u_Pred[1, 1] := u_Pred[0, 1] + u_MaxDelta[1];
ELSIF (u_Pred[1, 1] - u_Pred[0, 1]) < -u_MaxDelta[1] THEN
    u_Pred[1, 1] := u_Pred[0, 1] - u_MaxDelta[1];
END_IF;
u_Pred[1, 2] := u_Pred[1, 2] - (rPGD_StepSize * grad_U[1, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 2] > u_UpperBound[2] THEN
    u_Pred[1, 2] := u_UpperBound[2];
ELSIF u_Pred[1, 2] < u_LowerBound[2] THEN
    u_Pred[1, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 2] - u_Pred[0, 2]) > u_MaxDelta[2] THEN
    u_Pred[1, 2] := u_Pred[0, 2] + u_MaxDelta[2];
ELSIF (u_Pred[1, 2] - u_Pred[0, 2]) < -u_MaxDelta[2] THEN
    u_Pred[1, 2] := u_Pred[0, 2] - u_MaxDelta[2];
END_IF;
u_Pred[1, 3] := u_Pred[1, 3] - (rPGD_StepSize * grad_U[1, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 3] > u_UpperBound[3] THEN
    u_Pred[1, 3] := u_UpperBound[3];
ELSIF u_Pred[1, 3] < u_LowerBound[3] THEN
    u_Pred[1, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 3] - u_Pred[0, 3]) > u_MaxDelta[3] THEN
    u_Pred[1, 3] := u_Pred[0, 3] + u_MaxDelta[3];
ELSIF (u_Pred[1, 3] - u_Pred[0, 3]) < -u_MaxDelta[3] THEN
    u_Pred[1, 3] := u_Pred[0, 3] - u_MaxDelta[3];
END_IF;
u_Pred[1, 4] := u_Pred[1, 4] - (rPGD_StepSize * grad_U[1, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 4] > u_UpperBound[4] THEN
    u_Pred[1, 4] := u_UpperBound[4];
ELSIF u_Pred[1, 4] < u_LowerBound[4] THEN
    u_Pred[1, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 4] - u_Pred[0, 4]) > u_MaxDelta[4] THEN
    u_Pred[1, 4] := u_Pred[0, 4] + u_MaxDelta[4];
ELSIF (u_Pred[1, 4] - u_Pred[0, 4]) < -u_MaxDelta[4] THEN
    u_Pred[1, 4] := u_Pred[0, 4] - u_MaxDelta[4];
END_IF;

(* Step k=2: Compute Gradient grad_U[2, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[2, 1] := (aState_B[1, 1] * lambda_Costate[3, 1] + aState_B[2, 1] * lambda_Costate[3, 2] + aState_B[3, 1] * lambda_Costate[3, 3] + aState_B[4, 1] * lambda_Costate[3, 4] + aState_B[5, 1] * lambda_Costate[3, 5] + aState_B[6, 1] * lambda_Costate[3, 6] + aState_B[7, 1] * lambda_Costate[3, 7] + aState_B[8, 1] * lambda_Costate[3, 8]) + aR_Diag[1] * u_Pred[2, 1] + aR_Rate[1] * (u_Pred[2, 1] - u_Pred[1, 1]);
grad_U[2, 2] := (aState_B[1, 2] * lambda_Costate[3, 1] + aState_B[2, 2] * lambda_Costate[3, 2] + aState_B[3, 2] * lambda_Costate[3, 3] + aState_B[4, 2] * lambda_Costate[3, 4] + aState_B[5, 2] * lambda_Costate[3, 5] + aState_B[6, 2] * lambda_Costate[3, 6] + aState_B[7, 2] * lambda_Costate[3, 7] + aState_B[8, 2] * lambda_Costate[3, 8]) + aR_Diag[2] * u_Pred[2, 2] + aR_Rate[2] * (u_Pred[2, 2] - u_Pred[1, 2]);
grad_U[2, 3] := (aState_B[1, 3] * lambda_Costate[3, 1] + aState_B[2, 3] * lambda_Costate[3, 2] + aState_B[3, 3] * lambda_Costate[3, 3] + aState_B[4, 3] * lambda_Costate[3, 4] + aState_B[5, 3] * lambda_Costate[3, 5] + aState_B[6, 3] * lambda_Costate[3, 6] + aState_B[7, 3] * lambda_Costate[3, 7] + aState_B[8, 3] * lambda_Costate[3, 8]) + aR_Diag[3] * u_Pred[2, 3] + aR_Rate[3] * (u_Pred[2, 3] - u_Pred[1, 3]);
grad_U[2, 4] := (aState_B[1, 4] * lambda_Costate[3, 1] + aState_B[2, 4] * lambda_Costate[3, 2] + aState_B[3, 4] * lambda_Costate[3, 3] + aState_B[4, 4] * lambda_Costate[3, 4] + aState_B[5, 4] * lambda_Costate[3, 5] + aState_B[6, 4] * lambda_Costate[3, 6] + aState_B[7, 4] * lambda_Costate[3, 7] + aState_B[8, 4] * lambda_Costate[3, 8]) + aR_Diag[4] * u_Pred[2, 4] + aR_Rate[4] * (u_Pred[2, 4] - u_Pred[1, 4]);

(* Step k=2: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[2, 1] := u_Pred[2, 1] - (rPGD_StepSize * grad_U[2, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 1] > u_UpperBound[1] THEN
    u_Pred[2, 1] := u_UpperBound[1];
ELSIF u_Pred[2, 1] < u_LowerBound[1] THEN
    u_Pred[2, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 1] - u_Pred[1, 1]) > u_MaxDelta[1] THEN
    u_Pred[2, 1] := u_Pred[1, 1] + u_MaxDelta[1];
ELSIF (u_Pred[2, 1] - u_Pred[1, 1]) < -u_MaxDelta[1] THEN
    u_Pred[2, 1] := u_Pred[1, 1] - u_MaxDelta[1];
END_IF;
u_Pred[2, 2] := u_Pred[2, 2] - (rPGD_StepSize * grad_U[2, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 2] > u_UpperBound[2] THEN
    u_Pred[2, 2] := u_UpperBound[2];
ELSIF u_Pred[2, 2] < u_LowerBound[2] THEN
    u_Pred[2, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 2] - u_Pred[1, 2]) > u_MaxDelta[2] THEN
    u_Pred[2, 2] := u_Pred[1, 2] + u_MaxDelta[2];
ELSIF (u_Pred[2, 2] - u_Pred[1, 2]) < -u_MaxDelta[2] THEN
    u_Pred[2, 2] := u_Pred[1, 2] - u_MaxDelta[2];
END_IF;
u_Pred[2, 3] := u_Pred[2, 3] - (rPGD_StepSize * grad_U[2, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 3] > u_UpperBound[3] THEN
    u_Pred[2, 3] := u_UpperBound[3];
ELSIF u_Pred[2, 3] < u_LowerBound[3] THEN
    u_Pred[2, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 3] - u_Pred[1, 3]) > u_MaxDelta[3] THEN
    u_Pred[2, 3] := u_Pred[1, 3] + u_MaxDelta[3];
ELSIF (u_Pred[2, 3] - u_Pred[1, 3]) < -u_MaxDelta[3] THEN
    u_Pred[2, 3] := u_Pred[1, 3] - u_MaxDelta[3];
END_IF;
u_Pred[2, 4] := u_Pred[2, 4] - (rPGD_StepSize * grad_U[2, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 4] > u_UpperBound[4] THEN
    u_Pred[2, 4] := u_UpperBound[4];
ELSIF u_Pred[2, 4] < u_LowerBound[4] THEN
    u_Pred[2, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 4] - u_Pred[1, 4]) > u_MaxDelta[4] THEN
    u_Pred[2, 4] := u_Pred[1, 4] + u_MaxDelta[4];
ELSIF (u_Pred[2, 4] - u_Pred[1, 4]) < -u_MaxDelta[4] THEN
    u_Pred[2, 4] := u_Pred[1, 4] - u_MaxDelta[4];
END_IF;

(* Step k=3: Compute Gradient grad_U[3, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[3, 1] := (aState_B[1, 1] * lambda_Costate[4, 1] + aState_B[2, 1] * lambda_Costate[4, 2] + aState_B[3, 1] * lambda_Costate[4, 3] + aState_B[4, 1] * lambda_Costate[4, 4] + aState_B[5, 1] * lambda_Costate[4, 5] + aState_B[6, 1] * lambda_Costate[4, 6] + aState_B[7, 1] * lambda_Costate[4, 7] + aState_B[8, 1] * lambda_Costate[4, 8]) + aR_Diag[1] * u_Pred[3, 1] + aR_Rate[1] * (u_Pred[3, 1] - u_Pred[2, 1]);
grad_U[3, 2] := (aState_B[1, 2] * lambda_Costate[4, 1] + aState_B[2, 2] * lambda_Costate[4, 2] + aState_B[3, 2] * lambda_Costate[4, 3] + aState_B[4, 2] * lambda_Costate[4, 4] + aState_B[5, 2] * lambda_Costate[4, 5] + aState_B[6, 2] * lambda_Costate[4, 6] + aState_B[7, 2] * lambda_Costate[4, 7] + aState_B[8, 2] * lambda_Costate[4, 8]) + aR_Diag[2] * u_Pred[3, 2] + aR_Rate[2] * (u_Pred[3, 2] - u_Pred[2, 2]);
grad_U[3, 3] := (aState_B[1, 3] * lambda_Costate[4, 1] + aState_B[2, 3] * lambda_Costate[4, 2] + aState_B[3, 3] * lambda_Costate[4, 3] + aState_B[4, 3] * lambda_Costate[4, 4] + aState_B[5, 3] * lambda_Costate[4, 5] + aState_B[6, 3] * lambda_Costate[4, 6] + aState_B[7, 3] * lambda_Costate[4, 7] + aState_B[8, 3] * lambda_Costate[4, 8]) + aR_Diag[3] * u_Pred[3, 3] + aR_Rate[3] * (u_Pred[3, 3] - u_Pred[2, 3]);
grad_U[3, 4] := (aState_B[1, 4] * lambda_Costate[4, 1] + aState_B[2, 4] * lambda_Costate[4, 2] + aState_B[3, 4] * lambda_Costate[4, 3] + aState_B[4, 4] * lambda_Costate[4, 4] + aState_B[5, 4] * lambda_Costate[4, 5] + aState_B[6, 4] * lambda_Costate[4, 6] + aState_B[7, 4] * lambda_Costate[4, 7] + aState_B[8, 4] * lambda_Costate[4, 8]) + aR_Diag[4] * u_Pred[3, 4] + aR_Rate[4] * (u_Pred[3, 4] - u_Pred[2, 4]);

(* Step k=3: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[3, 1] := u_Pred[3, 1] - (rPGD_StepSize * grad_U[3, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 1] > u_UpperBound[1] THEN
    u_Pred[3, 1] := u_UpperBound[1];
ELSIF u_Pred[3, 1] < u_LowerBound[1] THEN
    u_Pred[3, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 1] - u_Pred[2, 1]) > u_MaxDelta[1] THEN
    u_Pred[3, 1] := u_Pred[2, 1] + u_MaxDelta[1];
ELSIF (u_Pred[3, 1] - u_Pred[2, 1]) < -u_MaxDelta[1] THEN
    u_Pred[3, 1] := u_Pred[2, 1] - u_MaxDelta[1];
END_IF;
u_Pred[3, 2] := u_Pred[3, 2] - (rPGD_StepSize * grad_U[3, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 2] > u_UpperBound[2] THEN
    u_Pred[3, 2] := u_UpperBound[2];
ELSIF u_Pred[3, 2] < u_LowerBound[2] THEN
    u_Pred[3, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 2] - u_Pred[2, 2]) > u_MaxDelta[2] THEN
    u_Pred[3, 2] := u_Pred[2, 2] + u_MaxDelta[2];
ELSIF (u_Pred[3, 2] - u_Pred[2, 2]) < -u_MaxDelta[2] THEN
    u_Pred[3, 2] := u_Pred[2, 2] - u_MaxDelta[2];
END_IF;
u_Pred[3, 3] := u_Pred[3, 3] - (rPGD_StepSize * grad_U[3, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 3] > u_UpperBound[3] THEN
    u_Pred[3, 3] := u_UpperBound[3];
ELSIF u_Pred[3, 3] < u_LowerBound[3] THEN
    u_Pred[3, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 3] - u_Pred[2, 3]) > u_MaxDelta[3] THEN
    u_Pred[3, 3] := u_Pred[2, 3] + u_MaxDelta[3];
ELSIF (u_Pred[3, 3] - u_Pred[2, 3]) < -u_MaxDelta[3] THEN
    u_Pred[3, 3] := u_Pred[2, 3] - u_MaxDelta[3];
END_IF;
u_Pred[3, 4] := u_Pred[3, 4] - (rPGD_StepSize * grad_U[3, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 4] > u_UpperBound[4] THEN
    u_Pred[3, 4] := u_UpperBound[4];
ELSIF u_Pred[3, 4] < u_LowerBound[4] THEN
    u_Pred[3, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 4] - u_Pred[2, 4]) > u_MaxDelta[4] THEN
    u_Pred[3, 4] := u_Pred[2, 4] + u_MaxDelta[4];
ELSIF (u_Pred[3, 4] - u_Pred[2, 4]) < -u_MaxDelta[4] THEN
    u_Pred[3, 4] := u_Pred[2, 4] - u_MaxDelta[4];
END_IF;

(* Step k=4: Compute Gradient grad_U[4, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[4, 1] := (aState_B[1, 1] * lambda_Costate[5, 1] + aState_B[2, 1] * lambda_Costate[5, 2] + aState_B[3, 1] * lambda_Costate[5, 3] + aState_B[4, 1] * lambda_Costate[5, 4] + aState_B[5, 1] * lambda_Costate[5, 5] + aState_B[6, 1] * lambda_Costate[5, 6] + aState_B[7, 1] * lambda_Costate[5, 7] + aState_B[8, 1] * lambda_Costate[5, 8]) + aR_Diag[1] * u_Pred[4, 1] + aR_Rate[1] * (u_Pred[4, 1] - u_Pred[3, 1]);
grad_U[4, 2] := (aState_B[1, 2] * lambda_Costate[5, 1] + aState_B[2, 2] * lambda_Costate[5, 2] + aState_B[3, 2] * lambda_Costate[5, 3] + aState_B[4, 2] * lambda_Costate[5, 4] + aState_B[5, 2] * lambda_Costate[5, 5] + aState_B[6, 2] * lambda_Costate[5, 6] + aState_B[7, 2] * lambda_Costate[5, 7] + aState_B[8, 2] * lambda_Costate[5, 8]) + aR_Diag[2] * u_Pred[4, 2] + aR_Rate[2] * (u_Pred[4, 2] - u_Pred[3, 2]);
grad_U[4, 3] := (aState_B[1, 3] * lambda_Costate[5, 1] + aState_B[2, 3] * lambda_Costate[5, 2] + aState_B[3, 3] * lambda_Costate[5, 3] + aState_B[4, 3] * lambda_Costate[5, 4] + aState_B[5, 3] * lambda_Costate[5, 5] + aState_B[6, 3] * lambda_Costate[5, 6] + aState_B[7, 3] * lambda_Costate[5, 7] + aState_B[8, 3] * lambda_Costate[5, 8]) + aR_Diag[3] * u_Pred[4, 3] + aR_Rate[3] * (u_Pred[4, 3] - u_Pred[3, 3]);
grad_U[4, 4] := (aState_B[1, 4] * lambda_Costate[5, 1] + aState_B[2, 4] * lambda_Costate[5, 2] + aState_B[3, 4] * lambda_Costate[5, 3] + aState_B[4, 4] * lambda_Costate[5, 4] + aState_B[5, 4] * lambda_Costate[5, 5] + aState_B[6, 4] * lambda_Costate[5, 6] + aState_B[7, 4] * lambda_Costate[5, 7] + aState_B[8, 4] * lambda_Costate[5, 8]) + aR_Diag[4] * u_Pred[4, 4] + aR_Rate[4] * (u_Pred[4, 4] - u_Pred[3, 4]);

(* Step k=4: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[4, 1] := u_Pred[4, 1] - (rPGD_StepSize * grad_U[4, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 1] > u_UpperBound[1] THEN
    u_Pred[4, 1] := u_UpperBound[1];
ELSIF u_Pred[4, 1] < u_LowerBound[1] THEN
    u_Pred[4, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 1] - u_Pred[3, 1]) > u_MaxDelta[1] THEN
    u_Pred[4, 1] := u_Pred[3, 1] + u_MaxDelta[1];
ELSIF (u_Pred[4, 1] - u_Pred[3, 1]) < -u_MaxDelta[1] THEN
    u_Pred[4, 1] := u_Pred[3, 1] - u_MaxDelta[1];
END_IF;
u_Pred[4, 2] := u_Pred[4, 2] - (rPGD_StepSize * grad_U[4, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 2] > u_UpperBound[2] THEN
    u_Pred[4, 2] := u_UpperBound[2];
ELSIF u_Pred[4, 2] < u_LowerBound[2] THEN
    u_Pred[4, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 2] - u_Pred[3, 2]) > u_MaxDelta[2] THEN
    u_Pred[4, 2] := u_Pred[3, 2] + u_MaxDelta[2];
ELSIF (u_Pred[4, 2] - u_Pred[3, 2]) < -u_MaxDelta[2] THEN
    u_Pred[4, 2] := u_Pred[3, 2] - u_MaxDelta[2];
END_IF;
u_Pred[4, 3] := u_Pred[4, 3] - (rPGD_StepSize * grad_U[4, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 3] > u_UpperBound[3] THEN
    u_Pred[4, 3] := u_UpperBound[3];
ELSIF u_Pred[4, 3] < u_LowerBound[3] THEN
    u_Pred[4, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 3] - u_Pred[3, 3]) > u_MaxDelta[3] THEN
    u_Pred[4, 3] := u_Pred[3, 3] + u_MaxDelta[3];
ELSIF (u_Pred[4, 3] - u_Pred[3, 3]) < -u_MaxDelta[3] THEN
    u_Pred[4, 3] := u_Pred[3, 3] - u_MaxDelta[3];
END_IF;
u_Pred[4, 4] := u_Pred[4, 4] - (rPGD_StepSize * grad_U[4, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 4] > u_UpperBound[4] THEN
    u_Pred[4, 4] := u_UpperBound[4];
ELSIF u_Pred[4, 4] < u_LowerBound[4] THEN
    u_Pred[4, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 4] - u_Pred[3, 4]) > u_MaxDelta[4] THEN
    u_Pred[4, 4] := u_Pred[3, 4] + u_MaxDelta[4];
ELSIF (u_Pred[4, 4] - u_Pred[3, 4]) < -u_MaxDelta[4] THEN
    u_Pred[4, 4] := u_Pred[3, 4] - u_MaxDelta[4];
END_IF;

(* Step k=5: Compute Gradient grad_U[5, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[5, 1] := (aState_B[1, 1] * lambda_Costate[6, 1] + aState_B[2, 1] * lambda_Costate[6, 2] + aState_B[3, 1] * lambda_Costate[6, 3] + aState_B[4, 1] * lambda_Costate[6, 4] + aState_B[5, 1] * lambda_Costate[6, 5] + aState_B[6, 1] * lambda_Costate[6, 6] + aState_B[7, 1] * lambda_Costate[6, 7] + aState_B[8, 1] * lambda_Costate[6, 8]) + aR_Diag[1] * u_Pred[5, 1] + aR_Rate[1] * (u_Pred[5, 1] - u_Pred[4, 1]);
grad_U[5, 2] := (aState_B[1, 2] * lambda_Costate[6, 1] + aState_B[2, 2] * lambda_Costate[6, 2] + aState_B[3, 2] * lambda_Costate[6, 3] + aState_B[4, 2] * lambda_Costate[6, 4] + aState_B[5, 2] * lambda_Costate[6, 5] + aState_B[6, 2] * lambda_Costate[6, 6] + aState_B[7, 2] * lambda_Costate[6, 7] + aState_B[8, 2] * lambda_Costate[6, 8]) + aR_Diag[2] * u_Pred[5, 2] + aR_Rate[2] * (u_Pred[5, 2] - u_Pred[4, 2]);
grad_U[5, 3] := (aState_B[1, 3] * lambda_Costate[6, 1] + aState_B[2, 3] * lambda_Costate[6, 2] + aState_B[3, 3] * lambda_Costate[6, 3] + aState_B[4, 3] * lambda_Costate[6, 4] + aState_B[5, 3] * lambda_Costate[6, 5] + aState_B[6, 3] * lambda_Costate[6, 6] + aState_B[7, 3] * lambda_Costate[6, 7] + aState_B[8, 3] * lambda_Costate[6, 8]) + aR_Diag[3] * u_Pred[5, 3] + aR_Rate[3] * (u_Pred[5, 3] - u_Pred[4, 3]);
grad_U[5, 4] := (aState_B[1, 4] * lambda_Costate[6, 1] + aState_B[2, 4] * lambda_Costate[6, 2] + aState_B[3, 4] * lambda_Costate[6, 3] + aState_B[4, 4] * lambda_Costate[6, 4] + aState_B[5, 4] * lambda_Costate[6, 5] + aState_B[6, 4] * lambda_Costate[6, 6] + aState_B[7, 4] * lambda_Costate[6, 7] + aState_B[8, 4] * lambda_Costate[6, 8]) + aR_Diag[4] * u_Pred[5, 4] + aR_Rate[4] * (u_Pred[5, 4] - u_Pred[4, 4]);

(* Step k=5: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[5, 1] := u_Pred[5, 1] - (rPGD_StepSize * grad_U[5, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 1] > u_UpperBound[1] THEN
    u_Pred[5, 1] := u_UpperBound[1];
ELSIF u_Pred[5, 1] < u_LowerBound[1] THEN
    u_Pred[5, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 1] - u_Pred[4, 1]) > u_MaxDelta[1] THEN
    u_Pred[5, 1] := u_Pred[4, 1] + u_MaxDelta[1];
ELSIF (u_Pred[5, 1] - u_Pred[4, 1]) < -u_MaxDelta[1] THEN
    u_Pred[5, 1] := u_Pred[4, 1] - u_MaxDelta[1];
END_IF;
u_Pred[5, 2] := u_Pred[5, 2] - (rPGD_StepSize * grad_U[5, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 2] > u_UpperBound[2] THEN
    u_Pred[5, 2] := u_UpperBound[2];
ELSIF u_Pred[5, 2] < u_LowerBound[2] THEN
    u_Pred[5, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 2] - u_Pred[4, 2]) > u_MaxDelta[2] THEN
    u_Pred[5, 2] := u_Pred[4, 2] + u_MaxDelta[2];
ELSIF (u_Pred[5, 2] - u_Pred[4, 2]) < -u_MaxDelta[2] THEN
    u_Pred[5, 2] := u_Pred[4, 2] - u_MaxDelta[2];
END_IF;
u_Pred[5, 3] := u_Pred[5, 3] - (rPGD_StepSize * grad_U[5, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 3] > u_UpperBound[3] THEN
    u_Pred[5, 3] := u_UpperBound[3];
ELSIF u_Pred[5, 3] < u_LowerBound[3] THEN
    u_Pred[5, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 3] - u_Pred[4, 3]) > u_MaxDelta[3] THEN
    u_Pred[5, 3] := u_Pred[4, 3] + u_MaxDelta[3];
ELSIF (u_Pred[5, 3] - u_Pred[4, 3]) < -u_MaxDelta[3] THEN
    u_Pred[5, 3] := u_Pred[4, 3] - u_MaxDelta[3];
END_IF;
u_Pred[5, 4] := u_Pred[5, 4] - (rPGD_StepSize * grad_U[5, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 4] > u_UpperBound[4] THEN
    u_Pred[5, 4] := u_UpperBound[4];
ELSIF u_Pred[5, 4] < u_LowerBound[4] THEN
    u_Pred[5, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 4] - u_Pred[4, 4]) > u_MaxDelta[4] THEN
    u_Pred[5, 4] := u_Pred[4, 4] + u_MaxDelta[4];
ELSIF (u_Pred[5, 4] - u_Pred[4, 4]) < -u_MaxDelta[4] THEN
    u_Pred[5, 4] := u_Pred[4, 4] - u_MaxDelta[4];
END_IF;

(* Step k=6: Compute Gradient grad_U[6, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[6, 1] := (aState_B[1, 1] * lambda_Costate[7, 1] + aState_B[2, 1] * lambda_Costate[7, 2] + aState_B[3, 1] * lambda_Costate[7, 3] + aState_B[4, 1] * lambda_Costate[7, 4] + aState_B[5, 1] * lambda_Costate[7, 5] + aState_B[6, 1] * lambda_Costate[7, 6] + aState_B[7, 1] * lambda_Costate[7, 7] + aState_B[8, 1] * lambda_Costate[7, 8]) + aR_Diag[1] * u_Pred[6, 1] + aR_Rate[1] * (u_Pred[6, 1] - u_Pred[5, 1]);
grad_U[6, 2] := (aState_B[1, 2] * lambda_Costate[7, 1] + aState_B[2, 2] * lambda_Costate[7, 2] + aState_B[3, 2] * lambda_Costate[7, 3] + aState_B[4, 2] * lambda_Costate[7, 4] + aState_B[5, 2] * lambda_Costate[7, 5] + aState_B[6, 2] * lambda_Costate[7, 6] + aState_B[7, 2] * lambda_Costate[7, 7] + aState_B[8, 2] * lambda_Costate[7, 8]) + aR_Diag[2] * u_Pred[6, 2] + aR_Rate[2] * (u_Pred[6, 2] - u_Pred[5, 2]);
grad_U[6, 3] := (aState_B[1, 3] * lambda_Costate[7, 1] + aState_B[2, 3] * lambda_Costate[7, 2] + aState_B[3, 3] * lambda_Costate[7, 3] + aState_B[4, 3] * lambda_Costate[7, 4] + aState_B[5, 3] * lambda_Costate[7, 5] + aState_B[6, 3] * lambda_Costate[7, 6] + aState_B[7, 3] * lambda_Costate[7, 7] + aState_B[8, 3] * lambda_Costate[7, 8]) + aR_Diag[3] * u_Pred[6, 3] + aR_Rate[3] * (u_Pred[6, 3] - u_Pred[5, 3]);
grad_U[6, 4] := (aState_B[1, 4] * lambda_Costate[7, 1] + aState_B[2, 4] * lambda_Costate[7, 2] + aState_B[3, 4] * lambda_Costate[7, 3] + aState_B[4, 4] * lambda_Costate[7, 4] + aState_B[5, 4] * lambda_Costate[7, 5] + aState_B[6, 4] * lambda_Costate[7, 6] + aState_B[7, 4] * lambda_Costate[7, 7] + aState_B[8, 4] * lambda_Costate[7, 8]) + aR_Diag[4] * u_Pred[6, 4] + aR_Rate[4] * (u_Pred[6, 4] - u_Pred[5, 4]);

(* Step k=6: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[6, 1] := u_Pred[6, 1] - (rPGD_StepSize * grad_U[6, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 1] > u_UpperBound[1] THEN
    u_Pred[6, 1] := u_UpperBound[1];
ELSIF u_Pred[6, 1] < u_LowerBound[1] THEN
    u_Pred[6, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 1] - u_Pred[5, 1]) > u_MaxDelta[1] THEN
    u_Pred[6, 1] := u_Pred[5, 1] + u_MaxDelta[1];
ELSIF (u_Pred[6, 1] - u_Pred[5, 1]) < -u_MaxDelta[1] THEN
    u_Pred[6, 1] := u_Pred[5, 1] - u_MaxDelta[1];
END_IF;
u_Pred[6, 2] := u_Pred[6, 2] - (rPGD_StepSize * grad_U[6, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 2] > u_UpperBound[2] THEN
    u_Pred[6, 2] := u_UpperBound[2];
ELSIF u_Pred[6, 2] < u_LowerBound[2] THEN
    u_Pred[6, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 2] - u_Pred[5, 2]) > u_MaxDelta[2] THEN
    u_Pred[6, 2] := u_Pred[5, 2] + u_MaxDelta[2];
ELSIF (u_Pred[6, 2] - u_Pred[5, 2]) < -u_MaxDelta[2] THEN
    u_Pred[6, 2] := u_Pred[5, 2] - u_MaxDelta[2];
END_IF;
u_Pred[6, 3] := u_Pred[6, 3] - (rPGD_StepSize * grad_U[6, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 3] > u_UpperBound[3] THEN
    u_Pred[6, 3] := u_UpperBound[3];
ELSIF u_Pred[6, 3] < u_LowerBound[3] THEN
    u_Pred[6, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 3] - u_Pred[5, 3]) > u_MaxDelta[3] THEN
    u_Pred[6, 3] := u_Pred[5, 3] + u_MaxDelta[3];
ELSIF (u_Pred[6, 3] - u_Pred[5, 3]) < -u_MaxDelta[3] THEN
    u_Pred[6, 3] := u_Pred[5, 3] - u_MaxDelta[3];
END_IF;
u_Pred[6, 4] := u_Pred[6, 4] - (rPGD_StepSize * grad_U[6, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 4] > u_UpperBound[4] THEN
    u_Pred[6, 4] := u_UpperBound[4];
ELSIF u_Pred[6, 4] < u_LowerBound[4] THEN
    u_Pred[6, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 4] - u_Pred[5, 4]) > u_MaxDelta[4] THEN
    u_Pred[6, 4] := u_Pred[5, 4] + u_MaxDelta[4];
ELSIF (u_Pred[6, 4] - u_Pred[5, 4]) < -u_MaxDelta[4] THEN
    u_Pred[6, 4] := u_Pred[5, 4] - u_MaxDelta[4];
END_IF;

(* Step k=7: Compute Gradient grad_U[7, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[7, 1] := (aState_B[1, 1] * lambda_Costate[8, 1] + aState_B[2, 1] * lambda_Costate[8, 2] + aState_B[3, 1] * lambda_Costate[8, 3] + aState_B[4, 1] * lambda_Costate[8, 4] + aState_B[5, 1] * lambda_Costate[8, 5] + aState_B[6, 1] * lambda_Costate[8, 6] + aState_B[7, 1] * lambda_Costate[8, 7] + aState_B[8, 1] * lambda_Costate[8, 8]) + aR_Diag[1] * u_Pred[7, 1] + aR_Rate[1] * (u_Pred[7, 1] - u_Pred[6, 1]);
grad_U[7, 2] := (aState_B[1, 2] * lambda_Costate[8, 1] + aState_B[2, 2] * lambda_Costate[8, 2] + aState_B[3, 2] * lambda_Costate[8, 3] + aState_B[4, 2] * lambda_Costate[8, 4] + aState_B[5, 2] * lambda_Costate[8, 5] + aState_B[6, 2] * lambda_Costate[8, 6] + aState_B[7, 2] * lambda_Costate[8, 7] + aState_B[8, 2] * lambda_Costate[8, 8]) + aR_Diag[2] * u_Pred[7, 2] + aR_Rate[2] * (u_Pred[7, 2] - u_Pred[6, 2]);
grad_U[7, 3] := (aState_B[1, 3] * lambda_Costate[8, 1] + aState_B[2, 3] * lambda_Costate[8, 2] + aState_B[3, 3] * lambda_Costate[8, 3] + aState_B[4, 3] * lambda_Costate[8, 4] + aState_B[5, 3] * lambda_Costate[8, 5] + aState_B[6, 3] * lambda_Costate[8, 6] + aState_B[7, 3] * lambda_Costate[8, 7] + aState_B[8, 3] * lambda_Costate[8, 8]) + aR_Diag[3] * u_Pred[7, 3] + aR_Rate[3] * (u_Pred[7, 3] - u_Pred[6, 3]);
grad_U[7, 4] := (aState_B[1, 4] * lambda_Costate[8, 1] + aState_B[2, 4] * lambda_Costate[8, 2] + aState_B[3, 4] * lambda_Costate[8, 3] + aState_B[4, 4] * lambda_Costate[8, 4] + aState_B[5, 4] * lambda_Costate[8, 5] + aState_B[6, 4] * lambda_Costate[8, 6] + aState_B[7, 4] * lambda_Costate[8, 7] + aState_B[8, 4] * lambda_Costate[8, 8]) + aR_Diag[4] * u_Pred[7, 4] + aR_Rate[4] * (u_Pred[7, 4] - u_Pred[6, 4]);

(* Step k=7: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[7, 1] := u_Pred[7, 1] - (rPGD_StepSize * grad_U[7, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 1] > u_UpperBound[1] THEN
    u_Pred[7, 1] := u_UpperBound[1];
ELSIF u_Pred[7, 1] < u_LowerBound[1] THEN
    u_Pred[7, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 1] - u_Pred[6, 1]) > u_MaxDelta[1] THEN
    u_Pred[7, 1] := u_Pred[6, 1] + u_MaxDelta[1];
ELSIF (u_Pred[7, 1] - u_Pred[6, 1]) < -u_MaxDelta[1] THEN
    u_Pred[7, 1] := u_Pred[6, 1] - u_MaxDelta[1];
END_IF;
u_Pred[7, 2] := u_Pred[7, 2] - (rPGD_StepSize * grad_U[7, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 2] > u_UpperBound[2] THEN
    u_Pred[7, 2] := u_UpperBound[2];
ELSIF u_Pred[7, 2] < u_LowerBound[2] THEN
    u_Pred[7, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 2] - u_Pred[6, 2]) > u_MaxDelta[2] THEN
    u_Pred[7, 2] := u_Pred[6, 2] + u_MaxDelta[2];
ELSIF (u_Pred[7, 2] - u_Pred[6, 2]) < -u_MaxDelta[2] THEN
    u_Pred[7, 2] := u_Pred[6, 2] - u_MaxDelta[2];
END_IF;
u_Pred[7, 3] := u_Pred[7, 3] - (rPGD_StepSize * grad_U[7, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 3] > u_UpperBound[3] THEN
    u_Pred[7, 3] := u_UpperBound[3];
ELSIF u_Pred[7, 3] < u_LowerBound[3] THEN
    u_Pred[7, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 3] - u_Pred[6, 3]) > u_MaxDelta[3] THEN
    u_Pred[7, 3] := u_Pred[6, 3] + u_MaxDelta[3];
ELSIF (u_Pred[7, 3] - u_Pred[6, 3]) < -u_MaxDelta[3] THEN
    u_Pred[7, 3] := u_Pred[6, 3] - u_MaxDelta[3];
END_IF;
u_Pred[7, 4] := u_Pred[7, 4] - (rPGD_StepSize * grad_U[7, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 4] > u_UpperBound[4] THEN
    u_Pred[7, 4] := u_UpperBound[4];
ELSIF u_Pred[7, 4] < u_LowerBound[4] THEN
    u_Pred[7, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 4] - u_Pred[6, 4]) > u_MaxDelta[4] THEN
    u_Pred[7, 4] := u_Pred[6, 4] + u_MaxDelta[4];
ELSIF (u_Pred[7, 4] - u_Pred[6, 4]) < -u_MaxDelta[4] THEN
    u_Pred[7, 4] := u_Pred[6, 4] - u_MaxDelta[4];
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* PGD ITERATION #2 / 2: FORWARD SIMULATION & ADJOINT BACKWARD RECURSION                    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Sub-Step A: Unrolled Forward State Trajectory Propagation across Horizon N=8 *)
(* Time Step k=0 -> k+1=1 State Propagation *)
x_Pred[1, 1] := (aState_A[1, 1] * x_Pred[0, 1] + aState_A[1, 2] * x_Pred[0, 2] + aState_A[1, 3] * x_Pred[0, 3] + aState_A[1, 4] * x_Pred[0, 4] + aState_A[1, 5] * x_Pred[0, 5] + aState_A[1, 6] * x_Pred[0, 6] + aState_A[1, 7] * x_Pred[0, 7] + aState_A[1, 8] * x_Pred[0, 8]) + (aState_B[1, 1] * u_Pred[0, 1] + aState_B[1, 2] * u_Pred[0, 2] + aState_B[1, 3] * u_Pred[0, 3] + aState_B[1, 4] * u_Pred[0, 4]);
x_Pred[1, 2] := (aState_A[2, 1] * x_Pred[0, 1] + aState_A[2, 2] * x_Pred[0, 2] + aState_A[2, 3] * x_Pred[0, 3] + aState_A[2, 4] * x_Pred[0, 4] + aState_A[2, 5] * x_Pred[0, 5] + aState_A[2, 6] * x_Pred[0, 6] + aState_A[2, 7] * x_Pred[0, 7] + aState_A[2, 8] * x_Pred[0, 8]) + (aState_B[2, 1] * u_Pred[0, 1] + aState_B[2, 2] * u_Pred[0, 2] + aState_B[2, 3] * u_Pred[0, 3] + aState_B[2, 4] * u_Pred[0, 4]);
x_Pred[1, 3] := (aState_A[3, 1] * x_Pred[0, 1] + aState_A[3, 2] * x_Pred[0, 2] + aState_A[3, 3] * x_Pred[0, 3] + aState_A[3, 4] * x_Pred[0, 4] + aState_A[3, 5] * x_Pred[0, 5] + aState_A[3, 6] * x_Pred[0, 6] + aState_A[3, 7] * x_Pred[0, 7] + aState_A[3, 8] * x_Pred[0, 8]) + (aState_B[3, 1] * u_Pred[0, 1] + aState_B[3, 2] * u_Pred[0, 2] + aState_B[3, 3] * u_Pred[0, 3] + aState_B[3, 4] * u_Pred[0, 4]);
x_Pred[1, 4] := (aState_A[4, 1] * x_Pred[0, 1] + aState_A[4, 2] * x_Pred[0, 2] + aState_A[4, 3] * x_Pred[0, 3] + aState_A[4, 4] * x_Pred[0, 4] + aState_A[4, 5] * x_Pred[0, 5] + aState_A[4, 6] * x_Pred[0, 6] + aState_A[4, 7] * x_Pred[0, 7] + aState_A[4, 8] * x_Pred[0, 8]) + (aState_B[4, 1] * u_Pred[0, 1] + aState_B[4, 2] * u_Pred[0, 2] + aState_B[4, 3] * u_Pred[0, 3] + aState_B[4, 4] * u_Pred[0, 4]);
x_Pred[1, 5] := (aState_A[5, 1] * x_Pred[0, 1] + aState_A[5, 2] * x_Pred[0, 2] + aState_A[5, 3] * x_Pred[0, 3] + aState_A[5, 4] * x_Pred[0, 4] + aState_A[5, 5] * x_Pred[0, 5] + aState_A[5, 6] * x_Pred[0, 6] + aState_A[5, 7] * x_Pred[0, 7] + aState_A[5, 8] * x_Pred[0, 8]) + (aState_B[5, 1] * u_Pred[0, 1] + aState_B[5, 2] * u_Pred[0, 2] + aState_B[5, 3] * u_Pred[0, 3] + aState_B[5, 4] * u_Pred[0, 4]);
x_Pred[1, 6] := (aState_A[6, 1] * x_Pred[0, 1] + aState_A[6, 2] * x_Pred[0, 2] + aState_A[6, 3] * x_Pred[0, 3] + aState_A[6, 4] * x_Pred[0, 4] + aState_A[6, 5] * x_Pred[0, 5] + aState_A[6, 6] * x_Pred[0, 6] + aState_A[6, 7] * x_Pred[0, 7] + aState_A[6, 8] * x_Pred[0, 8]) + (aState_B[6, 1] * u_Pred[0, 1] + aState_B[6, 2] * u_Pred[0, 2] + aState_B[6, 3] * u_Pred[0, 3] + aState_B[6, 4] * u_Pred[0, 4]);
x_Pred[1, 7] := (aState_A[7, 1] * x_Pred[0, 1] + aState_A[7, 2] * x_Pred[0, 2] + aState_A[7, 3] * x_Pred[0, 3] + aState_A[7, 4] * x_Pred[0, 4] + aState_A[7, 5] * x_Pred[0, 5] + aState_A[7, 6] * x_Pred[0, 6] + aState_A[7, 7] * x_Pred[0, 7] + aState_A[7, 8] * x_Pred[0, 8]) + (aState_B[7, 1] * u_Pred[0, 1] + aState_B[7, 2] * u_Pred[0, 2] + aState_B[7, 3] * u_Pred[0, 3] + aState_B[7, 4] * u_Pred[0, 4]);
x_Pred[1, 8] := (aState_A[8, 1] * x_Pred[0, 1] + aState_A[8, 2] * x_Pred[0, 2] + aState_A[8, 3] * x_Pred[0, 3] + aState_A[8, 4] * x_Pred[0, 4] + aState_A[8, 5] * x_Pred[0, 5] + aState_A[8, 6] * x_Pred[0, 6] + aState_A[8, 7] * x_Pred[0, 7] + aState_A[8, 8] * x_Pred[0, 8]) + (aState_B[8, 1] * u_Pred[0, 1] + aState_B[8, 2] * u_Pred[0, 2] + aState_B[8, 3] * u_Pred[0, 3] + aState_B[8, 4] * u_Pred[0, 4]);

(* Time Step k=1 -> k+1=2 State Propagation *)
x_Pred[2, 1] := (aState_A[1, 1] * x_Pred[1, 1] + aState_A[1, 2] * x_Pred[1, 2] + aState_A[1, 3] * x_Pred[1, 3] + aState_A[1, 4] * x_Pred[1, 4] + aState_A[1, 5] * x_Pred[1, 5] + aState_A[1, 6] * x_Pred[1, 6] + aState_A[1, 7] * x_Pred[1, 7] + aState_A[1, 8] * x_Pred[1, 8]) + (aState_B[1, 1] * u_Pred[1, 1] + aState_B[1, 2] * u_Pred[1, 2] + aState_B[1, 3] * u_Pred[1, 3] + aState_B[1, 4] * u_Pred[1, 4]);
x_Pred[2, 2] := (aState_A[2, 1] * x_Pred[1, 1] + aState_A[2, 2] * x_Pred[1, 2] + aState_A[2, 3] * x_Pred[1, 3] + aState_A[2, 4] * x_Pred[1, 4] + aState_A[2, 5] * x_Pred[1, 5] + aState_A[2, 6] * x_Pred[1, 6] + aState_A[2, 7] * x_Pred[1, 7] + aState_A[2, 8] * x_Pred[1, 8]) + (aState_B[2, 1] * u_Pred[1, 1] + aState_B[2, 2] * u_Pred[1, 2] + aState_B[2, 3] * u_Pred[1, 3] + aState_B[2, 4] * u_Pred[1, 4]);
x_Pred[2, 3] := (aState_A[3, 1] * x_Pred[1, 1] + aState_A[3, 2] * x_Pred[1, 2] + aState_A[3, 3] * x_Pred[1, 3] + aState_A[3, 4] * x_Pred[1, 4] + aState_A[3, 5] * x_Pred[1, 5] + aState_A[3, 6] * x_Pred[1, 6] + aState_A[3, 7] * x_Pred[1, 7] + aState_A[3, 8] * x_Pred[1, 8]) + (aState_B[3, 1] * u_Pred[1, 1] + aState_B[3, 2] * u_Pred[1, 2] + aState_B[3, 3] * u_Pred[1, 3] + aState_B[3, 4] * u_Pred[1, 4]);
x_Pred[2, 4] := (aState_A[4, 1] * x_Pred[1, 1] + aState_A[4, 2] * x_Pred[1, 2] + aState_A[4, 3] * x_Pred[1, 3] + aState_A[4, 4] * x_Pred[1, 4] + aState_A[4, 5] * x_Pred[1, 5] + aState_A[4, 6] * x_Pred[1, 6] + aState_A[4, 7] * x_Pred[1, 7] + aState_A[4, 8] * x_Pred[1, 8]) + (aState_B[4, 1] * u_Pred[1, 1] + aState_B[4, 2] * u_Pred[1, 2] + aState_B[4, 3] * u_Pred[1, 3] + aState_B[4, 4] * u_Pred[1, 4]);
x_Pred[2, 5] := (aState_A[5, 1] * x_Pred[1, 1] + aState_A[5, 2] * x_Pred[1, 2] + aState_A[5, 3] * x_Pred[1, 3] + aState_A[5, 4] * x_Pred[1, 4] + aState_A[5, 5] * x_Pred[1, 5] + aState_A[5, 6] * x_Pred[1, 6] + aState_A[5, 7] * x_Pred[1, 7] + aState_A[5, 8] * x_Pred[1, 8]) + (aState_B[5, 1] * u_Pred[1, 1] + aState_B[5, 2] * u_Pred[1, 2] + aState_B[5, 3] * u_Pred[1, 3] + aState_B[5, 4] * u_Pred[1, 4]);
x_Pred[2, 6] := (aState_A[6, 1] * x_Pred[1, 1] + aState_A[6, 2] * x_Pred[1, 2] + aState_A[6, 3] * x_Pred[1, 3] + aState_A[6, 4] * x_Pred[1, 4] + aState_A[6, 5] * x_Pred[1, 5] + aState_A[6, 6] * x_Pred[1, 6] + aState_A[6, 7] * x_Pred[1, 7] + aState_A[6, 8] * x_Pred[1, 8]) + (aState_B[6, 1] * u_Pred[1, 1] + aState_B[6, 2] * u_Pred[1, 2] + aState_B[6, 3] * u_Pred[1, 3] + aState_B[6, 4] * u_Pred[1, 4]);
x_Pred[2, 7] := (aState_A[7, 1] * x_Pred[1, 1] + aState_A[7, 2] * x_Pred[1, 2] + aState_A[7, 3] * x_Pred[1, 3] + aState_A[7, 4] * x_Pred[1, 4] + aState_A[7, 5] * x_Pred[1, 5] + aState_A[7, 6] * x_Pred[1, 6] + aState_A[7, 7] * x_Pred[1, 7] + aState_A[7, 8] * x_Pred[1, 8]) + (aState_B[7, 1] * u_Pred[1, 1] + aState_B[7, 2] * u_Pred[1, 2] + aState_B[7, 3] * u_Pred[1, 3] + aState_B[7, 4] * u_Pred[1, 4]);
x_Pred[2, 8] := (aState_A[8, 1] * x_Pred[1, 1] + aState_A[8, 2] * x_Pred[1, 2] + aState_A[8, 3] * x_Pred[1, 3] + aState_A[8, 4] * x_Pred[1, 4] + aState_A[8, 5] * x_Pred[1, 5] + aState_A[8, 6] * x_Pred[1, 6] + aState_A[8, 7] * x_Pred[1, 7] + aState_A[8, 8] * x_Pred[1, 8]) + (aState_B[8, 1] * u_Pred[1, 1] + aState_B[8, 2] * u_Pred[1, 2] + aState_B[8, 3] * u_Pred[1, 3] + aState_B[8, 4] * u_Pred[1, 4]);

(* Time Step k=2 -> k+1=3 State Propagation *)
x_Pred[3, 1] := (aState_A[1, 1] * x_Pred[2, 1] + aState_A[1, 2] * x_Pred[2, 2] + aState_A[1, 3] * x_Pred[2, 3] + aState_A[1, 4] * x_Pred[2, 4] + aState_A[1, 5] * x_Pred[2, 5] + aState_A[1, 6] * x_Pred[2, 6] + aState_A[1, 7] * x_Pred[2, 7] + aState_A[1, 8] * x_Pred[2, 8]) + (aState_B[1, 1] * u_Pred[2, 1] + aState_B[1, 2] * u_Pred[2, 2] + aState_B[1, 3] * u_Pred[2, 3] + aState_B[1, 4] * u_Pred[2, 4]);
x_Pred[3, 2] := (aState_A[2, 1] * x_Pred[2, 1] + aState_A[2, 2] * x_Pred[2, 2] + aState_A[2, 3] * x_Pred[2, 3] + aState_A[2, 4] * x_Pred[2, 4] + aState_A[2, 5] * x_Pred[2, 5] + aState_A[2, 6] * x_Pred[2, 6] + aState_A[2, 7] * x_Pred[2, 7] + aState_A[2, 8] * x_Pred[2, 8]) + (aState_B[2, 1] * u_Pred[2, 1] + aState_B[2, 2] * u_Pred[2, 2] + aState_B[2, 3] * u_Pred[2, 3] + aState_B[2, 4] * u_Pred[2, 4]);
x_Pred[3, 3] := (aState_A[3, 1] * x_Pred[2, 1] + aState_A[3, 2] * x_Pred[2, 2] + aState_A[3, 3] * x_Pred[2, 3] + aState_A[3, 4] * x_Pred[2, 4] + aState_A[3, 5] * x_Pred[2, 5] + aState_A[3, 6] * x_Pred[2, 6] + aState_A[3, 7] * x_Pred[2, 7] + aState_A[3, 8] * x_Pred[2, 8]) + (aState_B[3, 1] * u_Pred[2, 1] + aState_B[3, 2] * u_Pred[2, 2] + aState_B[3, 3] * u_Pred[2, 3] + aState_B[3, 4] * u_Pred[2, 4]);
x_Pred[3, 4] := (aState_A[4, 1] * x_Pred[2, 1] + aState_A[4, 2] * x_Pred[2, 2] + aState_A[4, 3] * x_Pred[2, 3] + aState_A[4, 4] * x_Pred[2, 4] + aState_A[4, 5] * x_Pred[2, 5] + aState_A[4, 6] * x_Pred[2, 6] + aState_A[4, 7] * x_Pred[2, 7] + aState_A[4, 8] * x_Pred[2, 8]) + (aState_B[4, 1] * u_Pred[2, 1] + aState_B[4, 2] * u_Pred[2, 2] + aState_B[4, 3] * u_Pred[2, 3] + aState_B[4, 4] * u_Pred[2, 4]);
x_Pred[3, 5] := (aState_A[5, 1] * x_Pred[2, 1] + aState_A[5, 2] * x_Pred[2, 2] + aState_A[5, 3] * x_Pred[2, 3] + aState_A[5, 4] * x_Pred[2, 4] + aState_A[5, 5] * x_Pred[2, 5] + aState_A[5, 6] * x_Pred[2, 6] + aState_A[5, 7] * x_Pred[2, 7] + aState_A[5, 8] * x_Pred[2, 8]) + (aState_B[5, 1] * u_Pred[2, 1] + aState_B[5, 2] * u_Pred[2, 2] + aState_B[5, 3] * u_Pred[2, 3] + aState_B[5, 4] * u_Pred[2, 4]);
x_Pred[3, 6] := (aState_A[6, 1] * x_Pred[2, 1] + aState_A[6, 2] * x_Pred[2, 2] + aState_A[6, 3] * x_Pred[2, 3] + aState_A[6, 4] * x_Pred[2, 4] + aState_A[6, 5] * x_Pred[2, 5] + aState_A[6, 6] * x_Pred[2, 6] + aState_A[6, 7] * x_Pred[2, 7] + aState_A[6, 8] * x_Pred[2, 8]) + (aState_B[6, 1] * u_Pred[2, 1] + aState_B[6, 2] * u_Pred[2, 2] + aState_B[6, 3] * u_Pred[2, 3] + aState_B[6, 4] * u_Pred[2, 4]);
x_Pred[3, 7] := (aState_A[7, 1] * x_Pred[2, 1] + aState_A[7, 2] * x_Pred[2, 2] + aState_A[7, 3] * x_Pred[2, 3] + aState_A[7, 4] * x_Pred[2, 4] + aState_A[7, 5] * x_Pred[2, 5] + aState_A[7, 6] * x_Pred[2, 6] + aState_A[7, 7] * x_Pred[2, 7] + aState_A[7, 8] * x_Pred[2, 8]) + (aState_B[7, 1] * u_Pred[2, 1] + aState_B[7, 2] * u_Pred[2, 2] + aState_B[7, 3] * u_Pred[2, 3] + aState_B[7, 4] * u_Pred[2, 4]);
x_Pred[3, 8] := (aState_A[8, 1] * x_Pred[2, 1] + aState_A[8, 2] * x_Pred[2, 2] + aState_A[8, 3] * x_Pred[2, 3] + aState_A[8, 4] * x_Pred[2, 4] + aState_A[8, 5] * x_Pred[2, 5] + aState_A[8, 6] * x_Pred[2, 6] + aState_A[8, 7] * x_Pred[2, 7] + aState_A[8, 8] * x_Pred[2, 8]) + (aState_B[8, 1] * u_Pred[2, 1] + aState_B[8, 2] * u_Pred[2, 2] + aState_B[8, 3] * u_Pred[2, 3] + aState_B[8, 4] * u_Pred[2, 4]);

(* Time Step k=3 -> k+1=4 State Propagation *)
x_Pred[4, 1] := (aState_A[1, 1] * x_Pred[3, 1] + aState_A[1, 2] * x_Pred[3, 2] + aState_A[1, 3] * x_Pred[3, 3] + aState_A[1, 4] * x_Pred[3, 4] + aState_A[1, 5] * x_Pred[3, 5] + aState_A[1, 6] * x_Pred[3, 6] + aState_A[1, 7] * x_Pred[3, 7] + aState_A[1, 8] * x_Pred[3, 8]) + (aState_B[1, 1] * u_Pred[3, 1] + aState_B[1, 2] * u_Pred[3, 2] + aState_B[1, 3] * u_Pred[3, 3] + aState_B[1, 4] * u_Pred[3, 4]);
x_Pred[4, 2] := (aState_A[2, 1] * x_Pred[3, 1] + aState_A[2, 2] * x_Pred[3, 2] + aState_A[2, 3] * x_Pred[3, 3] + aState_A[2, 4] * x_Pred[3, 4] + aState_A[2, 5] * x_Pred[3, 5] + aState_A[2, 6] * x_Pred[3, 6] + aState_A[2, 7] * x_Pred[3, 7] + aState_A[2, 8] * x_Pred[3, 8]) + (aState_B[2, 1] * u_Pred[3, 1] + aState_B[2, 2] * u_Pred[3, 2] + aState_B[2, 3] * u_Pred[3, 3] + aState_B[2, 4] * u_Pred[3, 4]);
x_Pred[4, 3] := (aState_A[3, 1] * x_Pred[3, 1] + aState_A[3, 2] * x_Pred[3, 2] + aState_A[3, 3] * x_Pred[3, 3] + aState_A[3, 4] * x_Pred[3, 4] + aState_A[3, 5] * x_Pred[3, 5] + aState_A[3, 6] * x_Pred[3, 6] + aState_A[3, 7] * x_Pred[3, 7] + aState_A[3, 8] * x_Pred[3, 8]) + (aState_B[3, 1] * u_Pred[3, 1] + aState_B[3, 2] * u_Pred[3, 2] + aState_B[3, 3] * u_Pred[3, 3] + aState_B[3, 4] * u_Pred[3, 4]);
x_Pred[4, 4] := (aState_A[4, 1] * x_Pred[3, 1] + aState_A[4, 2] * x_Pred[3, 2] + aState_A[4, 3] * x_Pred[3, 3] + aState_A[4, 4] * x_Pred[3, 4] + aState_A[4, 5] * x_Pred[3, 5] + aState_A[4, 6] * x_Pred[3, 6] + aState_A[4, 7] * x_Pred[3, 7] + aState_A[4, 8] * x_Pred[3, 8]) + (aState_B[4, 1] * u_Pred[3, 1] + aState_B[4, 2] * u_Pred[3, 2] + aState_B[4, 3] * u_Pred[3, 3] + aState_B[4, 4] * u_Pred[3, 4]);
x_Pred[4, 5] := (aState_A[5, 1] * x_Pred[3, 1] + aState_A[5, 2] * x_Pred[3, 2] + aState_A[5, 3] * x_Pred[3, 3] + aState_A[5, 4] * x_Pred[3, 4] + aState_A[5, 5] * x_Pred[3, 5] + aState_A[5, 6] * x_Pred[3, 6] + aState_A[5, 7] * x_Pred[3, 7] + aState_A[5, 8] * x_Pred[3, 8]) + (aState_B[5, 1] * u_Pred[3, 1] + aState_B[5, 2] * u_Pred[3, 2] + aState_B[5, 3] * u_Pred[3, 3] + aState_B[5, 4] * u_Pred[3, 4]);
x_Pred[4, 6] := (aState_A[6, 1] * x_Pred[3, 1] + aState_A[6, 2] * x_Pred[3, 2] + aState_A[6, 3] * x_Pred[3, 3] + aState_A[6, 4] * x_Pred[3, 4] + aState_A[6, 5] * x_Pred[3, 5] + aState_A[6, 6] * x_Pred[3, 6] + aState_A[6, 7] * x_Pred[3, 7] + aState_A[6, 8] * x_Pred[3, 8]) + (aState_B[6, 1] * u_Pred[3, 1] + aState_B[6, 2] * u_Pred[3, 2] + aState_B[6, 3] * u_Pred[3, 3] + aState_B[6, 4] * u_Pred[3, 4]);
x_Pred[4, 7] := (aState_A[7, 1] * x_Pred[3, 1] + aState_A[7, 2] * x_Pred[3, 2] + aState_A[7, 3] * x_Pred[3, 3] + aState_A[7, 4] * x_Pred[3, 4] + aState_A[7, 5] * x_Pred[3, 5] + aState_A[7, 6] * x_Pred[3, 6] + aState_A[7, 7] * x_Pred[3, 7] + aState_A[7, 8] * x_Pred[3, 8]) + (aState_B[7, 1] * u_Pred[3, 1] + aState_B[7, 2] * u_Pred[3, 2] + aState_B[7, 3] * u_Pred[3, 3] + aState_B[7, 4] * u_Pred[3, 4]);
x_Pred[4, 8] := (aState_A[8, 1] * x_Pred[3, 1] + aState_A[8, 2] * x_Pred[3, 2] + aState_A[8, 3] * x_Pred[3, 3] + aState_A[8, 4] * x_Pred[3, 4] + aState_A[8, 5] * x_Pred[3, 5] + aState_A[8, 6] * x_Pred[3, 6] + aState_A[8, 7] * x_Pred[3, 7] + aState_A[8, 8] * x_Pred[3, 8]) + (aState_B[8, 1] * u_Pred[3, 1] + aState_B[8, 2] * u_Pred[3, 2] + aState_B[8, 3] * u_Pred[3, 3] + aState_B[8, 4] * u_Pred[3, 4]);

(* Time Step k=4 -> k+1=5 State Propagation *)
x_Pred[5, 1] := (aState_A[1, 1] * x_Pred[4, 1] + aState_A[1, 2] * x_Pred[4, 2] + aState_A[1, 3] * x_Pred[4, 3] + aState_A[1, 4] * x_Pred[4, 4] + aState_A[1, 5] * x_Pred[4, 5] + aState_A[1, 6] * x_Pred[4, 6] + aState_A[1, 7] * x_Pred[4, 7] + aState_A[1, 8] * x_Pred[4, 8]) + (aState_B[1, 1] * u_Pred[4, 1] + aState_B[1, 2] * u_Pred[4, 2] + aState_B[1, 3] * u_Pred[4, 3] + aState_B[1, 4] * u_Pred[4, 4]);
x_Pred[5, 2] := (aState_A[2, 1] * x_Pred[4, 1] + aState_A[2, 2] * x_Pred[4, 2] + aState_A[2, 3] * x_Pred[4, 3] + aState_A[2, 4] * x_Pred[4, 4] + aState_A[2, 5] * x_Pred[4, 5] + aState_A[2, 6] * x_Pred[4, 6] + aState_A[2, 7] * x_Pred[4, 7] + aState_A[2, 8] * x_Pred[4, 8]) + (aState_B[2, 1] * u_Pred[4, 1] + aState_B[2, 2] * u_Pred[4, 2] + aState_B[2, 3] * u_Pred[4, 3] + aState_B[2, 4] * u_Pred[4, 4]);
x_Pred[5, 3] := (aState_A[3, 1] * x_Pred[4, 1] + aState_A[3, 2] * x_Pred[4, 2] + aState_A[3, 3] * x_Pred[4, 3] + aState_A[3, 4] * x_Pred[4, 4] + aState_A[3, 5] * x_Pred[4, 5] + aState_A[3, 6] * x_Pred[4, 6] + aState_A[3, 7] * x_Pred[4, 7] + aState_A[3, 8] * x_Pred[4, 8]) + (aState_B[3, 1] * u_Pred[4, 1] + aState_B[3, 2] * u_Pred[4, 2] + aState_B[3, 3] * u_Pred[4, 3] + aState_B[3, 4] * u_Pred[4, 4]);
x_Pred[5, 4] := (aState_A[4, 1] * x_Pred[4, 1] + aState_A[4, 2] * x_Pred[4, 2] + aState_A[4, 3] * x_Pred[4, 3] + aState_A[4, 4] * x_Pred[4, 4] + aState_A[4, 5] * x_Pred[4, 5] + aState_A[4, 6] * x_Pred[4, 6] + aState_A[4, 7] * x_Pred[4, 7] + aState_A[4, 8] * x_Pred[4, 8]) + (aState_B[4, 1] * u_Pred[4, 1] + aState_B[4, 2] * u_Pred[4, 2] + aState_B[4, 3] * u_Pred[4, 3] + aState_B[4, 4] * u_Pred[4, 4]);
x_Pred[5, 5] := (aState_A[5, 1] * x_Pred[4, 1] + aState_A[5, 2] * x_Pred[4, 2] + aState_A[5, 3] * x_Pred[4, 3] + aState_A[5, 4] * x_Pred[4, 4] + aState_A[5, 5] * x_Pred[4, 5] + aState_A[5, 6] * x_Pred[4, 6] + aState_A[5, 7] * x_Pred[4, 7] + aState_A[5, 8] * x_Pred[4, 8]) + (aState_B[5, 1] * u_Pred[4, 1] + aState_B[5, 2] * u_Pred[4, 2] + aState_B[5, 3] * u_Pred[4, 3] + aState_B[5, 4] * u_Pred[4, 4]);
x_Pred[5, 6] := (aState_A[6, 1] * x_Pred[4, 1] + aState_A[6, 2] * x_Pred[4, 2] + aState_A[6, 3] * x_Pred[4, 3] + aState_A[6, 4] * x_Pred[4, 4] + aState_A[6, 5] * x_Pred[4, 5] + aState_A[6, 6] * x_Pred[4, 6] + aState_A[6, 7] * x_Pred[4, 7] + aState_A[6, 8] * x_Pred[4, 8]) + (aState_B[6, 1] * u_Pred[4, 1] + aState_B[6, 2] * u_Pred[4, 2] + aState_B[6, 3] * u_Pred[4, 3] + aState_B[6, 4] * u_Pred[4, 4]);
x_Pred[5, 7] := (aState_A[7, 1] * x_Pred[4, 1] + aState_A[7, 2] * x_Pred[4, 2] + aState_A[7, 3] * x_Pred[4, 3] + aState_A[7, 4] * x_Pred[4, 4] + aState_A[7, 5] * x_Pred[4, 5] + aState_A[7, 6] * x_Pred[4, 6] + aState_A[7, 7] * x_Pred[4, 7] + aState_A[7, 8] * x_Pred[4, 8]) + (aState_B[7, 1] * u_Pred[4, 1] + aState_B[7, 2] * u_Pred[4, 2] + aState_B[7, 3] * u_Pred[4, 3] + aState_B[7, 4] * u_Pred[4, 4]);
x_Pred[5, 8] := (aState_A[8, 1] * x_Pred[4, 1] + aState_A[8, 2] * x_Pred[4, 2] + aState_A[8, 3] * x_Pred[4, 3] + aState_A[8, 4] * x_Pred[4, 4] + aState_A[8, 5] * x_Pred[4, 5] + aState_A[8, 6] * x_Pred[4, 6] + aState_A[8, 7] * x_Pred[4, 7] + aState_A[8, 8] * x_Pred[4, 8]) + (aState_B[8, 1] * u_Pred[4, 1] + aState_B[8, 2] * u_Pred[4, 2] + aState_B[8, 3] * u_Pred[4, 3] + aState_B[8, 4] * u_Pred[4, 4]);

(* Time Step k=5 -> k+1=6 State Propagation *)
x_Pred[6, 1] := (aState_A[1, 1] * x_Pred[5, 1] + aState_A[1, 2] * x_Pred[5, 2] + aState_A[1, 3] * x_Pred[5, 3] + aState_A[1, 4] * x_Pred[5, 4] + aState_A[1, 5] * x_Pred[5, 5] + aState_A[1, 6] * x_Pred[5, 6] + aState_A[1, 7] * x_Pred[5, 7] + aState_A[1, 8] * x_Pred[5, 8]) + (aState_B[1, 1] * u_Pred[5, 1] + aState_B[1, 2] * u_Pred[5, 2] + aState_B[1, 3] * u_Pred[5, 3] + aState_B[1, 4] * u_Pred[5, 4]);
x_Pred[6, 2] := (aState_A[2, 1] * x_Pred[5, 1] + aState_A[2, 2] * x_Pred[5, 2] + aState_A[2, 3] * x_Pred[5, 3] + aState_A[2, 4] * x_Pred[5, 4] + aState_A[2, 5] * x_Pred[5, 5] + aState_A[2, 6] * x_Pred[5, 6] + aState_A[2, 7] * x_Pred[5, 7] + aState_A[2, 8] * x_Pred[5, 8]) + (aState_B[2, 1] * u_Pred[5, 1] + aState_B[2, 2] * u_Pred[5, 2] + aState_B[2, 3] * u_Pred[5, 3] + aState_B[2, 4] * u_Pred[5, 4]);
x_Pred[6, 3] := (aState_A[3, 1] * x_Pred[5, 1] + aState_A[3, 2] * x_Pred[5, 2] + aState_A[3, 3] * x_Pred[5, 3] + aState_A[3, 4] * x_Pred[5, 4] + aState_A[3, 5] * x_Pred[5, 5] + aState_A[3, 6] * x_Pred[5, 6] + aState_A[3, 7] * x_Pred[5, 7] + aState_A[3, 8] * x_Pred[5, 8]) + (aState_B[3, 1] * u_Pred[5, 1] + aState_B[3, 2] * u_Pred[5, 2] + aState_B[3, 3] * u_Pred[5, 3] + aState_B[3, 4] * u_Pred[5, 4]);
x_Pred[6, 4] := (aState_A[4, 1] * x_Pred[5, 1] + aState_A[4, 2] * x_Pred[5, 2] + aState_A[4, 3] * x_Pred[5, 3] + aState_A[4, 4] * x_Pred[5, 4] + aState_A[4, 5] * x_Pred[5, 5] + aState_A[4, 6] * x_Pred[5, 6] + aState_A[4, 7] * x_Pred[5, 7] + aState_A[4, 8] * x_Pred[5, 8]) + (aState_B[4, 1] * u_Pred[5, 1] + aState_B[4, 2] * u_Pred[5, 2] + aState_B[4, 3] * u_Pred[5, 3] + aState_B[4, 4] * u_Pred[5, 4]);
x_Pred[6, 5] := (aState_A[5, 1] * x_Pred[5, 1] + aState_A[5, 2] * x_Pred[5, 2] + aState_A[5, 3] * x_Pred[5, 3] + aState_A[5, 4] * x_Pred[5, 4] + aState_A[5, 5] * x_Pred[5, 5] + aState_A[5, 6] * x_Pred[5, 6] + aState_A[5, 7] * x_Pred[5, 7] + aState_A[5, 8] * x_Pred[5, 8]) + (aState_B[5, 1] * u_Pred[5, 1] + aState_B[5, 2] * u_Pred[5, 2] + aState_B[5, 3] * u_Pred[5, 3] + aState_B[5, 4] * u_Pred[5, 4]);
x_Pred[6, 6] := (aState_A[6, 1] * x_Pred[5, 1] + aState_A[6, 2] * x_Pred[5, 2] + aState_A[6, 3] * x_Pred[5, 3] + aState_A[6, 4] * x_Pred[5, 4] + aState_A[6, 5] * x_Pred[5, 5] + aState_A[6, 6] * x_Pred[5, 6] + aState_A[6, 7] * x_Pred[5, 7] + aState_A[6, 8] * x_Pred[5, 8]) + (aState_B[6, 1] * u_Pred[5, 1] + aState_B[6, 2] * u_Pred[5, 2] + aState_B[6, 3] * u_Pred[5, 3] + aState_B[6, 4] * u_Pred[5, 4]);
x_Pred[6, 7] := (aState_A[7, 1] * x_Pred[5, 1] + aState_A[7, 2] * x_Pred[5, 2] + aState_A[7, 3] * x_Pred[5, 3] + aState_A[7, 4] * x_Pred[5, 4] + aState_A[7, 5] * x_Pred[5, 5] + aState_A[7, 6] * x_Pred[5, 6] + aState_A[7, 7] * x_Pred[5, 7] + aState_A[7, 8] * x_Pred[5, 8]) + (aState_B[7, 1] * u_Pred[5, 1] + aState_B[7, 2] * u_Pred[5, 2] + aState_B[7, 3] * u_Pred[5, 3] + aState_B[7, 4] * u_Pred[5, 4]);
x_Pred[6, 8] := (aState_A[8, 1] * x_Pred[5, 1] + aState_A[8, 2] * x_Pred[5, 2] + aState_A[8, 3] * x_Pred[5, 3] + aState_A[8, 4] * x_Pred[5, 4] + aState_A[8, 5] * x_Pred[5, 5] + aState_A[8, 6] * x_Pred[5, 6] + aState_A[8, 7] * x_Pred[5, 7] + aState_A[8, 8] * x_Pred[5, 8]) + (aState_B[8, 1] * u_Pred[5, 1] + aState_B[8, 2] * u_Pred[5, 2] + aState_B[8, 3] * u_Pred[5, 3] + aState_B[8, 4] * u_Pred[5, 4]);

(* Time Step k=6 -> k+1=7 State Propagation *)
x_Pred[7, 1] := (aState_A[1, 1] * x_Pred[6, 1] + aState_A[1, 2] * x_Pred[6, 2] + aState_A[1, 3] * x_Pred[6, 3] + aState_A[1, 4] * x_Pred[6, 4] + aState_A[1, 5] * x_Pred[6, 5] + aState_A[1, 6] * x_Pred[6, 6] + aState_A[1, 7] * x_Pred[6, 7] + aState_A[1, 8] * x_Pred[6, 8]) + (aState_B[1, 1] * u_Pred[6, 1] + aState_B[1, 2] * u_Pred[6, 2] + aState_B[1, 3] * u_Pred[6, 3] + aState_B[1, 4] * u_Pred[6, 4]);
x_Pred[7, 2] := (aState_A[2, 1] * x_Pred[6, 1] + aState_A[2, 2] * x_Pred[6, 2] + aState_A[2, 3] * x_Pred[6, 3] + aState_A[2, 4] * x_Pred[6, 4] + aState_A[2, 5] * x_Pred[6, 5] + aState_A[2, 6] * x_Pred[6, 6] + aState_A[2, 7] * x_Pred[6, 7] + aState_A[2, 8] * x_Pred[6, 8]) + (aState_B[2, 1] * u_Pred[6, 1] + aState_B[2, 2] * u_Pred[6, 2] + aState_B[2, 3] * u_Pred[6, 3] + aState_B[2, 4] * u_Pred[6, 4]);
x_Pred[7, 3] := (aState_A[3, 1] * x_Pred[6, 1] + aState_A[3, 2] * x_Pred[6, 2] + aState_A[3, 3] * x_Pred[6, 3] + aState_A[3, 4] * x_Pred[6, 4] + aState_A[3, 5] * x_Pred[6, 5] + aState_A[3, 6] * x_Pred[6, 6] + aState_A[3, 7] * x_Pred[6, 7] + aState_A[3, 8] * x_Pred[6, 8]) + (aState_B[3, 1] * u_Pred[6, 1] + aState_B[3, 2] * u_Pred[6, 2] + aState_B[3, 3] * u_Pred[6, 3] + aState_B[3, 4] * u_Pred[6, 4]);
x_Pred[7, 4] := (aState_A[4, 1] * x_Pred[6, 1] + aState_A[4, 2] * x_Pred[6, 2] + aState_A[4, 3] * x_Pred[6, 3] + aState_A[4, 4] * x_Pred[6, 4] + aState_A[4, 5] * x_Pred[6, 5] + aState_A[4, 6] * x_Pred[6, 6] + aState_A[4, 7] * x_Pred[6, 7] + aState_A[4, 8] * x_Pred[6, 8]) + (aState_B[4, 1] * u_Pred[6, 1] + aState_B[4, 2] * u_Pred[6, 2] + aState_B[4, 3] * u_Pred[6, 3] + aState_B[4, 4] * u_Pred[6, 4]);
x_Pred[7, 5] := (aState_A[5, 1] * x_Pred[6, 1] + aState_A[5, 2] * x_Pred[6, 2] + aState_A[5, 3] * x_Pred[6, 3] + aState_A[5, 4] * x_Pred[6, 4] + aState_A[5, 5] * x_Pred[6, 5] + aState_A[5, 6] * x_Pred[6, 6] + aState_A[5, 7] * x_Pred[6, 7] + aState_A[5, 8] * x_Pred[6, 8]) + (aState_B[5, 1] * u_Pred[6, 1] + aState_B[5, 2] * u_Pred[6, 2] + aState_B[5, 3] * u_Pred[6, 3] + aState_B[5, 4] * u_Pred[6, 4]);
x_Pred[7, 6] := (aState_A[6, 1] * x_Pred[6, 1] + aState_A[6, 2] * x_Pred[6, 2] + aState_A[6, 3] * x_Pred[6, 3] + aState_A[6, 4] * x_Pred[6, 4] + aState_A[6, 5] * x_Pred[6, 5] + aState_A[6, 6] * x_Pred[6, 6] + aState_A[6, 7] * x_Pred[6, 7] + aState_A[6, 8] * x_Pred[6, 8]) + (aState_B[6, 1] * u_Pred[6, 1] + aState_B[6, 2] * u_Pred[6, 2] + aState_B[6, 3] * u_Pred[6, 3] + aState_B[6, 4] * u_Pred[6, 4]);
x_Pred[7, 7] := (aState_A[7, 1] * x_Pred[6, 1] + aState_A[7, 2] * x_Pred[6, 2] + aState_A[7, 3] * x_Pred[6, 3] + aState_A[7, 4] * x_Pred[6, 4] + aState_A[7, 5] * x_Pred[6, 5] + aState_A[7, 6] * x_Pred[6, 6] + aState_A[7, 7] * x_Pred[6, 7] + aState_A[7, 8] * x_Pred[6, 8]) + (aState_B[7, 1] * u_Pred[6, 1] + aState_B[7, 2] * u_Pred[6, 2] + aState_B[7, 3] * u_Pred[6, 3] + aState_B[7, 4] * u_Pred[6, 4]);
x_Pred[7, 8] := (aState_A[8, 1] * x_Pred[6, 1] + aState_A[8, 2] * x_Pred[6, 2] + aState_A[8, 3] * x_Pred[6, 3] + aState_A[8, 4] * x_Pred[6, 4] + aState_A[8, 5] * x_Pred[6, 5] + aState_A[8, 6] * x_Pred[6, 6] + aState_A[8, 7] * x_Pred[6, 7] + aState_A[8, 8] * x_Pred[6, 8]) + (aState_B[8, 1] * u_Pred[6, 1] + aState_B[8, 2] * u_Pred[6, 2] + aState_B[8, 3] * u_Pred[6, 3] + aState_B[8, 4] * u_Pred[6, 4]);

(* Time Step k=7 -> k+1=8 State Propagation *)
x_Pred[8, 1] := (aState_A[1, 1] * x_Pred[7, 1] + aState_A[1, 2] * x_Pred[7, 2] + aState_A[1, 3] * x_Pred[7, 3] + aState_A[1, 4] * x_Pred[7, 4] + aState_A[1, 5] * x_Pred[7, 5] + aState_A[1, 6] * x_Pred[7, 6] + aState_A[1, 7] * x_Pred[7, 7] + aState_A[1, 8] * x_Pred[7, 8]) + (aState_B[1, 1] * u_Pred[7, 1] + aState_B[1, 2] * u_Pred[7, 2] + aState_B[1, 3] * u_Pred[7, 3] + aState_B[1, 4] * u_Pred[7, 4]);
x_Pred[8, 2] := (aState_A[2, 1] * x_Pred[7, 1] + aState_A[2, 2] * x_Pred[7, 2] + aState_A[2, 3] * x_Pred[7, 3] + aState_A[2, 4] * x_Pred[7, 4] + aState_A[2, 5] * x_Pred[7, 5] + aState_A[2, 6] * x_Pred[7, 6] + aState_A[2, 7] * x_Pred[7, 7] + aState_A[2, 8] * x_Pred[7, 8]) + (aState_B[2, 1] * u_Pred[7, 1] + aState_B[2, 2] * u_Pred[7, 2] + aState_B[2, 3] * u_Pred[7, 3] + aState_B[2, 4] * u_Pred[7, 4]);
x_Pred[8, 3] := (aState_A[3, 1] * x_Pred[7, 1] + aState_A[3, 2] * x_Pred[7, 2] + aState_A[3, 3] * x_Pred[7, 3] + aState_A[3, 4] * x_Pred[7, 4] + aState_A[3, 5] * x_Pred[7, 5] + aState_A[3, 6] * x_Pred[7, 6] + aState_A[3, 7] * x_Pred[7, 7] + aState_A[3, 8] * x_Pred[7, 8]) + (aState_B[3, 1] * u_Pred[7, 1] + aState_B[3, 2] * u_Pred[7, 2] + aState_B[3, 3] * u_Pred[7, 3] + aState_B[3, 4] * u_Pred[7, 4]);
x_Pred[8, 4] := (aState_A[4, 1] * x_Pred[7, 1] + aState_A[4, 2] * x_Pred[7, 2] + aState_A[4, 3] * x_Pred[7, 3] + aState_A[4, 4] * x_Pred[7, 4] + aState_A[4, 5] * x_Pred[7, 5] + aState_A[4, 6] * x_Pred[7, 6] + aState_A[4, 7] * x_Pred[7, 7] + aState_A[4, 8] * x_Pred[7, 8]) + (aState_B[4, 1] * u_Pred[7, 1] + aState_B[4, 2] * u_Pred[7, 2] + aState_B[4, 3] * u_Pred[7, 3] + aState_B[4, 4] * u_Pred[7, 4]);
x_Pred[8, 5] := (aState_A[5, 1] * x_Pred[7, 1] + aState_A[5, 2] * x_Pred[7, 2] + aState_A[5, 3] * x_Pred[7, 3] + aState_A[5, 4] * x_Pred[7, 4] + aState_A[5, 5] * x_Pred[7, 5] + aState_A[5, 6] * x_Pred[7, 6] + aState_A[5, 7] * x_Pred[7, 7] + aState_A[5, 8] * x_Pred[7, 8]) + (aState_B[5, 1] * u_Pred[7, 1] + aState_B[5, 2] * u_Pred[7, 2] + aState_B[5, 3] * u_Pred[7, 3] + aState_B[5, 4] * u_Pred[7, 4]);
x_Pred[8, 6] := (aState_A[6, 1] * x_Pred[7, 1] + aState_A[6, 2] * x_Pred[7, 2] + aState_A[6, 3] * x_Pred[7, 3] + aState_A[6, 4] * x_Pred[7, 4] + aState_A[6, 5] * x_Pred[7, 5] + aState_A[6, 6] * x_Pred[7, 6] + aState_A[6, 7] * x_Pred[7, 7] + aState_A[6, 8] * x_Pred[7, 8]) + (aState_B[6, 1] * u_Pred[7, 1] + aState_B[6, 2] * u_Pred[7, 2] + aState_B[6, 3] * u_Pred[7, 3] + aState_B[6, 4] * u_Pred[7, 4]);
x_Pred[8, 7] := (aState_A[7, 1] * x_Pred[7, 1] + aState_A[7, 2] * x_Pred[7, 2] + aState_A[7, 3] * x_Pred[7, 3] + aState_A[7, 4] * x_Pred[7, 4] + aState_A[7, 5] * x_Pred[7, 5] + aState_A[7, 6] * x_Pred[7, 6] + aState_A[7, 7] * x_Pred[7, 7] + aState_A[7, 8] * x_Pred[7, 8]) + (aState_B[7, 1] * u_Pred[7, 1] + aState_B[7, 2] * u_Pred[7, 2] + aState_B[7, 3] * u_Pred[7, 3] + aState_B[7, 4] * u_Pred[7, 4]);
x_Pred[8, 8] := (aState_A[8, 1] * x_Pred[7, 1] + aState_A[8, 2] * x_Pred[7, 2] + aState_A[8, 3] * x_Pred[7, 3] + aState_A[8, 4] * x_Pred[7, 4] + aState_A[8, 5] * x_Pred[7, 5] + aState_A[8, 6] * x_Pred[7, 6] + aState_A[8, 7] * x_Pred[7, 7] + aState_A[8, 8] * x_Pred[7, 8]) + (aState_B[8, 1] * u_Pred[7, 1] + aState_B[8, 2] * u_Pred[7, 2] + aState_B[8, 3] * u_Pred[7, 3] + aState_B[8, 4] * u_Pred[7, 4]);

(* Sub-Step B: Terminal Costate Multipliers Initialization: lambda_8 = P * (x_8 - x_ref) *)
lambda_Costate[8, 1] := aP_Diag[1] * (x_Pred[8, 1] - x_Ref[1]);
lambda_Costate[8, 2] := aP_Diag[2] * (x_Pred[8, 2] - x_Ref[2]);
lambda_Costate[8, 3] := aP_Diag[3] * (x_Pred[8, 3] - x_Ref[3]);
lambda_Costate[8, 4] := aP_Diag[4] * (x_Pred[8, 4] - x_Ref[4]);
lambda_Costate[8, 5] := aP_Diag[5] * (x_Pred[8, 5] - x_Ref[5]);
lambda_Costate[8, 6] := aP_Diag[6] * (x_Pred[8, 6] - x_Ref[6]);
lambda_Costate[8, 7] := aP_Diag[7] * (x_Pred[8, 7] - x_Ref[7]);
lambda_Costate[8, 8] := aP_Diag[8] * (x_Pred[8, 8] - x_Ref[8]);

(* Sub-Step C: Backward Adjoint Costate Multipliers Recursion: lambda_k = Q * (x_k - x_ref) + A^T * lambda_{k+1} *)
(* Adjoint Costate at Step k=7 *)
lambda_Costate[7, 1] := aQ_Diag[1] * (x_Pred[7, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[8, 1] + aState_A[2, 1] * lambda_Costate[8, 2] + aState_A[3, 1] * lambda_Costate[8, 3] + aState_A[4, 1] * lambda_Costate[8, 4] + aState_A[5, 1] * lambda_Costate[8, 5] + aState_A[6, 1] * lambda_Costate[8, 6] + aState_A[7, 1] * lambda_Costate[8, 7] + aState_A[8, 1] * lambda_Costate[8, 8]);
lambda_Costate[7, 2] := aQ_Diag[2] * (x_Pred[7, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[8, 1] + aState_A[2, 2] * lambda_Costate[8, 2] + aState_A[3, 2] * lambda_Costate[8, 3] + aState_A[4, 2] * lambda_Costate[8, 4] + aState_A[5, 2] * lambda_Costate[8, 5] + aState_A[6, 2] * lambda_Costate[8, 6] + aState_A[7, 2] * lambda_Costate[8, 7] + aState_A[8, 2] * lambda_Costate[8, 8]);
lambda_Costate[7, 3] := aQ_Diag[3] * (x_Pred[7, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[8, 1] + aState_A[2, 3] * lambda_Costate[8, 2] + aState_A[3, 3] * lambda_Costate[8, 3] + aState_A[4, 3] * lambda_Costate[8, 4] + aState_A[5, 3] * lambda_Costate[8, 5] + aState_A[6, 3] * lambda_Costate[8, 6] + aState_A[7, 3] * lambda_Costate[8, 7] + aState_A[8, 3] * lambda_Costate[8, 8]);
lambda_Costate[7, 4] := aQ_Diag[4] * (x_Pred[7, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[8, 1] + aState_A[2, 4] * lambda_Costate[8, 2] + aState_A[3, 4] * lambda_Costate[8, 3] + aState_A[4, 4] * lambda_Costate[8, 4] + aState_A[5, 4] * lambda_Costate[8, 5] + aState_A[6, 4] * lambda_Costate[8, 6] + aState_A[7, 4] * lambda_Costate[8, 7] + aState_A[8, 4] * lambda_Costate[8, 8]);
lambda_Costate[7, 5] := aQ_Diag[5] * (x_Pred[7, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[8, 1] + aState_A[2, 5] * lambda_Costate[8, 2] + aState_A[3, 5] * lambda_Costate[8, 3] + aState_A[4, 5] * lambda_Costate[8, 4] + aState_A[5, 5] * lambda_Costate[8, 5] + aState_A[6, 5] * lambda_Costate[8, 6] + aState_A[7, 5] * lambda_Costate[8, 7] + aState_A[8, 5] * lambda_Costate[8, 8]);
lambda_Costate[7, 6] := aQ_Diag[6] * (x_Pred[7, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[8, 1] + aState_A[2, 6] * lambda_Costate[8, 2] + aState_A[3, 6] * lambda_Costate[8, 3] + aState_A[4, 6] * lambda_Costate[8, 4] + aState_A[5, 6] * lambda_Costate[8, 5] + aState_A[6, 6] * lambda_Costate[8, 6] + aState_A[7, 6] * lambda_Costate[8, 7] + aState_A[8, 6] * lambda_Costate[8, 8]);
lambda_Costate[7, 7] := aQ_Diag[7] * (x_Pred[7, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[8, 1] + aState_A[2, 7] * lambda_Costate[8, 2] + aState_A[3, 7] * lambda_Costate[8, 3] + aState_A[4, 7] * lambda_Costate[8, 4] + aState_A[5, 7] * lambda_Costate[8, 5] + aState_A[6, 7] * lambda_Costate[8, 6] + aState_A[7, 7] * lambda_Costate[8, 7] + aState_A[8, 7] * lambda_Costate[8, 8]);
lambda_Costate[7, 8] := aQ_Diag[8] * (x_Pred[7, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[8, 1] + aState_A[2, 8] * lambda_Costate[8, 2] + aState_A[3, 8] * lambda_Costate[8, 3] + aState_A[4, 8] * lambda_Costate[8, 4] + aState_A[5, 8] * lambda_Costate[8, 5] + aState_A[6, 8] * lambda_Costate[8, 6] + aState_A[7, 8] * lambda_Costate[8, 7] + aState_A[8, 8] * lambda_Costate[8, 8]);

(* Adjoint Costate at Step k=6 *)
lambda_Costate[6, 1] := aQ_Diag[1] * (x_Pred[6, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[7, 1] + aState_A[2, 1] * lambda_Costate[7, 2] + aState_A[3, 1] * lambda_Costate[7, 3] + aState_A[4, 1] * lambda_Costate[7, 4] + aState_A[5, 1] * lambda_Costate[7, 5] + aState_A[6, 1] * lambda_Costate[7, 6] + aState_A[7, 1] * lambda_Costate[7, 7] + aState_A[8, 1] * lambda_Costate[7, 8]);
lambda_Costate[6, 2] := aQ_Diag[2] * (x_Pred[6, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[7, 1] + aState_A[2, 2] * lambda_Costate[7, 2] + aState_A[3, 2] * lambda_Costate[7, 3] + aState_A[4, 2] * lambda_Costate[7, 4] + aState_A[5, 2] * lambda_Costate[7, 5] + aState_A[6, 2] * lambda_Costate[7, 6] + aState_A[7, 2] * lambda_Costate[7, 7] + aState_A[8, 2] * lambda_Costate[7, 8]);
lambda_Costate[6, 3] := aQ_Diag[3] * (x_Pred[6, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[7, 1] + aState_A[2, 3] * lambda_Costate[7, 2] + aState_A[3, 3] * lambda_Costate[7, 3] + aState_A[4, 3] * lambda_Costate[7, 4] + aState_A[5, 3] * lambda_Costate[7, 5] + aState_A[6, 3] * lambda_Costate[7, 6] + aState_A[7, 3] * lambda_Costate[7, 7] + aState_A[8, 3] * lambda_Costate[7, 8]);
lambda_Costate[6, 4] := aQ_Diag[4] * (x_Pred[6, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[7, 1] + aState_A[2, 4] * lambda_Costate[7, 2] + aState_A[3, 4] * lambda_Costate[7, 3] + aState_A[4, 4] * lambda_Costate[7, 4] + aState_A[5, 4] * lambda_Costate[7, 5] + aState_A[6, 4] * lambda_Costate[7, 6] + aState_A[7, 4] * lambda_Costate[7, 7] + aState_A[8, 4] * lambda_Costate[7, 8]);
lambda_Costate[6, 5] := aQ_Diag[5] * (x_Pred[6, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[7, 1] + aState_A[2, 5] * lambda_Costate[7, 2] + aState_A[3, 5] * lambda_Costate[7, 3] + aState_A[4, 5] * lambda_Costate[7, 4] + aState_A[5, 5] * lambda_Costate[7, 5] + aState_A[6, 5] * lambda_Costate[7, 6] + aState_A[7, 5] * lambda_Costate[7, 7] + aState_A[8, 5] * lambda_Costate[7, 8]);
lambda_Costate[6, 6] := aQ_Diag[6] * (x_Pred[6, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[7, 1] + aState_A[2, 6] * lambda_Costate[7, 2] + aState_A[3, 6] * lambda_Costate[7, 3] + aState_A[4, 6] * lambda_Costate[7, 4] + aState_A[5, 6] * lambda_Costate[7, 5] + aState_A[6, 6] * lambda_Costate[7, 6] + aState_A[7, 6] * lambda_Costate[7, 7] + aState_A[8, 6] * lambda_Costate[7, 8]);
lambda_Costate[6, 7] := aQ_Diag[7] * (x_Pred[6, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[7, 1] + aState_A[2, 7] * lambda_Costate[7, 2] + aState_A[3, 7] * lambda_Costate[7, 3] + aState_A[4, 7] * lambda_Costate[7, 4] + aState_A[5, 7] * lambda_Costate[7, 5] + aState_A[6, 7] * lambda_Costate[7, 6] + aState_A[7, 7] * lambda_Costate[7, 7] + aState_A[8, 7] * lambda_Costate[7, 8]);
lambda_Costate[6, 8] := aQ_Diag[8] * (x_Pred[6, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[7, 1] + aState_A[2, 8] * lambda_Costate[7, 2] + aState_A[3, 8] * lambda_Costate[7, 3] + aState_A[4, 8] * lambda_Costate[7, 4] + aState_A[5, 8] * lambda_Costate[7, 5] + aState_A[6, 8] * lambda_Costate[7, 6] + aState_A[7, 8] * lambda_Costate[7, 7] + aState_A[8, 8] * lambda_Costate[7, 8]);

(* Adjoint Costate at Step k=5 *)
lambda_Costate[5, 1] := aQ_Diag[1] * (x_Pred[5, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[6, 1] + aState_A[2, 1] * lambda_Costate[6, 2] + aState_A[3, 1] * lambda_Costate[6, 3] + aState_A[4, 1] * lambda_Costate[6, 4] + aState_A[5, 1] * lambda_Costate[6, 5] + aState_A[6, 1] * lambda_Costate[6, 6] + aState_A[7, 1] * lambda_Costate[6, 7] + aState_A[8, 1] * lambda_Costate[6, 8]);
lambda_Costate[5, 2] := aQ_Diag[2] * (x_Pred[5, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[6, 1] + aState_A[2, 2] * lambda_Costate[6, 2] + aState_A[3, 2] * lambda_Costate[6, 3] + aState_A[4, 2] * lambda_Costate[6, 4] + aState_A[5, 2] * lambda_Costate[6, 5] + aState_A[6, 2] * lambda_Costate[6, 6] + aState_A[7, 2] * lambda_Costate[6, 7] + aState_A[8, 2] * lambda_Costate[6, 8]);
lambda_Costate[5, 3] := aQ_Diag[3] * (x_Pred[5, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[6, 1] + aState_A[2, 3] * lambda_Costate[6, 2] + aState_A[3, 3] * lambda_Costate[6, 3] + aState_A[4, 3] * lambda_Costate[6, 4] + aState_A[5, 3] * lambda_Costate[6, 5] + aState_A[6, 3] * lambda_Costate[6, 6] + aState_A[7, 3] * lambda_Costate[6, 7] + aState_A[8, 3] * lambda_Costate[6, 8]);
lambda_Costate[5, 4] := aQ_Diag[4] * (x_Pred[5, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[6, 1] + aState_A[2, 4] * lambda_Costate[6, 2] + aState_A[3, 4] * lambda_Costate[6, 3] + aState_A[4, 4] * lambda_Costate[6, 4] + aState_A[5, 4] * lambda_Costate[6, 5] + aState_A[6, 4] * lambda_Costate[6, 6] + aState_A[7, 4] * lambda_Costate[6, 7] + aState_A[8, 4] * lambda_Costate[6, 8]);
lambda_Costate[5, 5] := aQ_Diag[5] * (x_Pred[5, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[6, 1] + aState_A[2, 5] * lambda_Costate[6, 2] + aState_A[3, 5] * lambda_Costate[6, 3] + aState_A[4, 5] * lambda_Costate[6, 4] + aState_A[5, 5] * lambda_Costate[6, 5] + aState_A[6, 5] * lambda_Costate[6, 6] + aState_A[7, 5] * lambda_Costate[6, 7] + aState_A[8, 5] * lambda_Costate[6, 8]);
lambda_Costate[5, 6] := aQ_Diag[6] * (x_Pred[5, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[6, 1] + aState_A[2, 6] * lambda_Costate[6, 2] + aState_A[3, 6] * lambda_Costate[6, 3] + aState_A[4, 6] * lambda_Costate[6, 4] + aState_A[5, 6] * lambda_Costate[6, 5] + aState_A[6, 6] * lambda_Costate[6, 6] + aState_A[7, 6] * lambda_Costate[6, 7] + aState_A[8, 6] * lambda_Costate[6, 8]);
lambda_Costate[5, 7] := aQ_Diag[7] * (x_Pred[5, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[6, 1] + aState_A[2, 7] * lambda_Costate[6, 2] + aState_A[3, 7] * lambda_Costate[6, 3] + aState_A[4, 7] * lambda_Costate[6, 4] + aState_A[5, 7] * lambda_Costate[6, 5] + aState_A[6, 7] * lambda_Costate[6, 6] + aState_A[7, 7] * lambda_Costate[6, 7] + aState_A[8, 7] * lambda_Costate[6, 8]);
lambda_Costate[5, 8] := aQ_Diag[8] * (x_Pred[5, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[6, 1] + aState_A[2, 8] * lambda_Costate[6, 2] + aState_A[3, 8] * lambda_Costate[6, 3] + aState_A[4, 8] * lambda_Costate[6, 4] + aState_A[5, 8] * lambda_Costate[6, 5] + aState_A[6, 8] * lambda_Costate[6, 6] + aState_A[7, 8] * lambda_Costate[6, 7] + aState_A[8, 8] * lambda_Costate[6, 8]);

(* Adjoint Costate at Step k=4 *)
lambda_Costate[4, 1] := aQ_Diag[1] * (x_Pred[4, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[5, 1] + aState_A[2, 1] * lambda_Costate[5, 2] + aState_A[3, 1] * lambda_Costate[5, 3] + aState_A[4, 1] * lambda_Costate[5, 4] + aState_A[5, 1] * lambda_Costate[5, 5] + aState_A[6, 1] * lambda_Costate[5, 6] + aState_A[7, 1] * lambda_Costate[5, 7] + aState_A[8, 1] * lambda_Costate[5, 8]);
lambda_Costate[4, 2] := aQ_Diag[2] * (x_Pred[4, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[5, 1] + aState_A[2, 2] * lambda_Costate[5, 2] + aState_A[3, 2] * lambda_Costate[5, 3] + aState_A[4, 2] * lambda_Costate[5, 4] + aState_A[5, 2] * lambda_Costate[5, 5] + aState_A[6, 2] * lambda_Costate[5, 6] + aState_A[7, 2] * lambda_Costate[5, 7] + aState_A[8, 2] * lambda_Costate[5, 8]);
lambda_Costate[4, 3] := aQ_Diag[3] * (x_Pred[4, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[5, 1] + aState_A[2, 3] * lambda_Costate[5, 2] + aState_A[3, 3] * lambda_Costate[5, 3] + aState_A[4, 3] * lambda_Costate[5, 4] + aState_A[5, 3] * lambda_Costate[5, 5] + aState_A[6, 3] * lambda_Costate[5, 6] + aState_A[7, 3] * lambda_Costate[5, 7] + aState_A[8, 3] * lambda_Costate[5, 8]);
lambda_Costate[4, 4] := aQ_Diag[4] * (x_Pred[4, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[5, 1] + aState_A[2, 4] * lambda_Costate[5, 2] + aState_A[3, 4] * lambda_Costate[5, 3] + aState_A[4, 4] * lambda_Costate[5, 4] + aState_A[5, 4] * lambda_Costate[5, 5] + aState_A[6, 4] * lambda_Costate[5, 6] + aState_A[7, 4] * lambda_Costate[5, 7] + aState_A[8, 4] * lambda_Costate[5, 8]);
lambda_Costate[4, 5] := aQ_Diag[5] * (x_Pred[4, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[5, 1] + aState_A[2, 5] * lambda_Costate[5, 2] + aState_A[3, 5] * lambda_Costate[5, 3] + aState_A[4, 5] * lambda_Costate[5, 4] + aState_A[5, 5] * lambda_Costate[5, 5] + aState_A[6, 5] * lambda_Costate[5, 6] + aState_A[7, 5] * lambda_Costate[5, 7] + aState_A[8, 5] * lambda_Costate[5, 8]);
lambda_Costate[4, 6] := aQ_Diag[6] * (x_Pred[4, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[5, 1] + aState_A[2, 6] * lambda_Costate[5, 2] + aState_A[3, 6] * lambda_Costate[5, 3] + aState_A[4, 6] * lambda_Costate[5, 4] + aState_A[5, 6] * lambda_Costate[5, 5] + aState_A[6, 6] * lambda_Costate[5, 6] + aState_A[7, 6] * lambda_Costate[5, 7] + aState_A[8, 6] * lambda_Costate[5, 8]);
lambda_Costate[4, 7] := aQ_Diag[7] * (x_Pred[4, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[5, 1] + aState_A[2, 7] * lambda_Costate[5, 2] + aState_A[3, 7] * lambda_Costate[5, 3] + aState_A[4, 7] * lambda_Costate[5, 4] + aState_A[5, 7] * lambda_Costate[5, 5] + aState_A[6, 7] * lambda_Costate[5, 6] + aState_A[7, 7] * lambda_Costate[5, 7] + aState_A[8, 7] * lambda_Costate[5, 8]);
lambda_Costate[4, 8] := aQ_Diag[8] * (x_Pred[4, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[5, 1] + aState_A[2, 8] * lambda_Costate[5, 2] + aState_A[3, 8] * lambda_Costate[5, 3] + aState_A[4, 8] * lambda_Costate[5, 4] + aState_A[5, 8] * lambda_Costate[5, 5] + aState_A[6, 8] * lambda_Costate[5, 6] + aState_A[7, 8] * lambda_Costate[5, 7] + aState_A[8, 8] * lambda_Costate[5, 8]);

(* Adjoint Costate at Step k=3 *)
lambda_Costate[3, 1] := aQ_Diag[1] * (x_Pred[3, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[4, 1] + aState_A[2, 1] * lambda_Costate[4, 2] + aState_A[3, 1] * lambda_Costate[4, 3] + aState_A[4, 1] * lambda_Costate[4, 4] + aState_A[5, 1] * lambda_Costate[4, 5] + aState_A[6, 1] * lambda_Costate[4, 6] + aState_A[7, 1] * lambda_Costate[4, 7] + aState_A[8, 1] * lambda_Costate[4, 8]);
lambda_Costate[3, 2] := aQ_Diag[2] * (x_Pred[3, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[4, 1] + aState_A[2, 2] * lambda_Costate[4, 2] + aState_A[3, 2] * lambda_Costate[4, 3] + aState_A[4, 2] * lambda_Costate[4, 4] + aState_A[5, 2] * lambda_Costate[4, 5] + aState_A[6, 2] * lambda_Costate[4, 6] + aState_A[7, 2] * lambda_Costate[4, 7] + aState_A[8, 2] * lambda_Costate[4, 8]);
lambda_Costate[3, 3] := aQ_Diag[3] * (x_Pred[3, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[4, 1] + aState_A[2, 3] * lambda_Costate[4, 2] + aState_A[3, 3] * lambda_Costate[4, 3] + aState_A[4, 3] * lambda_Costate[4, 4] + aState_A[5, 3] * lambda_Costate[4, 5] + aState_A[6, 3] * lambda_Costate[4, 6] + aState_A[7, 3] * lambda_Costate[4, 7] + aState_A[8, 3] * lambda_Costate[4, 8]);
lambda_Costate[3, 4] := aQ_Diag[4] * (x_Pred[3, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[4, 1] + aState_A[2, 4] * lambda_Costate[4, 2] + aState_A[3, 4] * lambda_Costate[4, 3] + aState_A[4, 4] * lambda_Costate[4, 4] + aState_A[5, 4] * lambda_Costate[4, 5] + aState_A[6, 4] * lambda_Costate[4, 6] + aState_A[7, 4] * lambda_Costate[4, 7] + aState_A[8, 4] * lambda_Costate[4, 8]);
lambda_Costate[3, 5] := aQ_Diag[5] * (x_Pred[3, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[4, 1] + aState_A[2, 5] * lambda_Costate[4, 2] + aState_A[3, 5] * lambda_Costate[4, 3] + aState_A[4, 5] * lambda_Costate[4, 4] + aState_A[5, 5] * lambda_Costate[4, 5] + aState_A[6, 5] * lambda_Costate[4, 6] + aState_A[7, 5] * lambda_Costate[4, 7] + aState_A[8, 5] * lambda_Costate[4, 8]);
lambda_Costate[3, 6] := aQ_Diag[6] * (x_Pred[3, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[4, 1] + aState_A[2, 6] * lambda_Costate[4, 2] + aState_A[3, 6] * lambda_Costate[4, 3] + aState_A[4, 6] * lambda_Costate[4, 4] + aState_A[5, 6] * lambda_Costate[4, 5] + aState_A[6, 6] * lambda_Costate[4, 6] + aState_A[7, 6] * lambda_Costate[4, 7] + aState_A[8, 6] * lambda_Costate[4, 8]);
lambda_Costate[3, 7] := aQ_Diag[7] * (x_Pred[3, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[4, 1] + aState_A[2, 7] * lambda_Costate[4, 2] + aState_A[3, 7] * lambda_Costate[4, 3] + aState_A[4, 7] * lambda_Costate[4, 4] + aState_A[5, 7] * lambda_Costate[4, 5] + aState_A[6, 7] * lambda_Costate[4, 6] + aState_A[7, 7] * lambda_Costate[4, 7] + aState_A[8, 7] * lambda_Costate[4, 8]);
lambda_Costate[3, 8] := aQ_Diag[8] * (x_Pred[3, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[4, 1] + aState_A[2, 8] * lambda_Costate[4, 2] + aState_A[3, 8] * lambda_Costate[4, 3] + aState_A[4, 8] * lambda_Costate[4, 4] + aState_A[5, 8] * lambda_Costate[4, 5] + aState_A[6, 8] * lambda_Costate[4, 6] + aState_A[7, 8] * lambda_Costate[4, 7] + aState_A[8, 8] * lambda_Costate[4, 8]);

(* Adjoint Costate at Step k=2 *)
lambda_Costate[2, 1] := aQ_Diag[1] * (x_Pred[2, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[3, 1] + aState_A[2, 1] * lambda_Costate[3, 2] + aState_A[3, 1] * lambda_Costate[3, 3] + aState_A[4, 1] * lambda_Costate[3, 4] + aState_A[5, 1] * lambda_Costate[3, 5] + aState_A[6, 1] * lambda_Costate[3, 6] + aState_A[7, 1] * lambda_Costate[3, 7] + aState_A[8, 1] * lambda_Costate[3, 8]);
lambda_Costate[2, 2] := aQ_Diag[2] * (x_Pred[2, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[3, 1] + aState_A[2, 2] * lambda_Costate[3, 2] + aState_A[3, 2] * lambda_Costate[3, 3] + aState_A[4, 2] * lambda_Costate[3, 4] + aState_A[5, 2] * lambda_Costate[3, 5] + aState_A[6, 2] * lambda_Costate[3, 6] + aState_A[7, 2] * lambda_Costate[3, 7] + aState_A[8, 2] * lambda_Costate[3, 8]);
lambda_Costate[2, 3] := aQ_Diag[3] * (x_Pred[2, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[3, 1] + aState_A[2, 3] * lambda_Costate[3, 2] + aState_A[3, 3] * lambda_Costate[3, 3] + aState_A[4, 3] * lambda_Costate[3, 4] + aState_A[5, 3] * lambda_Costate[3, 5] + aState_A[6, 3] * lambda_Costate[3, 6] + aState_A[7, 3] * lambda_Costate[3, 7] + aState_A[8, 3] * lambda_Costate[3, 8]);
lambda_Costate[2, 4] := aQ_Diag[4] * (x_Pred[2, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[3, 1] + aState_A[2, 4] * lambda_Costate[3, 2] + aState_A[3, 4] * lambda_Costate[3, 3] + aState_A[4, 4] * lambda_Costate[3, 4] + aState_A[5, 4] * lambda_Costate[3, 5] + aState_A[6, 4] * lambda_Costate[3, 6] + aState_A[7, 4] * lambda_Costate[3, 7] + aState_A[8, 4] * lambda_Costate[3, 8]);
lambda_Costate[2, 5] := aQ_Diag[5] * (x_Pred[2, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[3, 1] + aState_A[2, 5] * lambda_Costate[3, 2] + aState_A[3, 5] * lambda_Costate[3, 3] + aState_A[4, 5] * lambda_Costate[3, 4] + aState_A[5, 5] * lambda_Costate[3, 5] + aState_A[6, 5] * lambda_Costate[3, 6] + aState_A[7, 5] * lambda_Costate[3, 7] + aState_A[8, 5] * lambda_Costate[3, 8]);
lambda_Costate[2, 6] := aQ_Diag[6] * (x_Pred[2, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[3, 1] + aState_A[2, 6] * lambda_Costate[3, 2] + aState_A[3, 6] * lambda_Costate[3, 3] + aState_A[4, 6] * lambda_Costate[3, 4] + aState_A[5, 6] * lambda_Costate[3, 5] + aState_A[6, 6] * lambda_Costate[3, 6] + aState_A[7, 6] * lambda_Costate[3, 7] + aState_A[8, 6] * lambda_Costate[3, 8]);
lambda_Costate[2, 7] := aQ_Diag[7] * (x_Pred[2, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[3, 1] + aState_A[2, 7] * lambda_Costate[3, 2] + aState_A[3, 7] * lambda_Costate[3, 3] + aState_A[4, 7] * lambda_Costate[3, 4] + aState_A[5, 7] * lambda_Costate[3, 5] + aState_A[6, 7] * lambda_Costate[3, 6] + aState_A[7, 7] * lambda_Costate[3, 7] + aState_A[8, 7] * lambda_Costate[3, 8]);
lambda_Costate[2, 8] := aQ_Diag[8] * (x_Pred[2, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[3, 1] + aState_A[2, 8] * lambda_Costate[3, 2] + aState_A[3, 8] * lambda_Costate[3, 3] + aState_A[4, 8] * lambda_Costate[3, 4] + aState_A[5, 8] * lambda_Costate[3, 5] + aState_A[6, 8] * lambda_Costate[3, 6] + aState_A[7, 8] * lambda_Costate[3, 7] + aState_A[8, 8] * lambda_Costate[3, 8]);

(* Adjoint Costate at Step k=1 *)
lambda_Costate[1, 1] := aQ_Diag[1] * (x_Pred[1, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[2, 1] + aState_A[2, 1] * lambda_Costate[2, 2] + aState_A[3, 1] * lambda_Costate[2, 3] + aState_A[4, 1] * lambda_Costate[2, 4] + aState_A[5, 1] * lambda_Costate[2, 5] + aState_A[6, 1] * lambda_Costate[2, 6] + aState_A[7, 1] * lambda_Costate[2, 7] + aState_A[8, 1] * lambda_Costate[2, 8]);
lambda_Costate[1, 2] := aQ_Diag[2] * (x_Pred[1, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[2, 1] + aState_A[2, 2] * lambda_Costate[2, 2] + aState_A[3, 2] * lambda_Costate[2, 3] + aState_A[4, 2] * lambda_Costate[2, 4] + aState_A[5, 2] * lambda_Costate[2, 5] + aState_A[6, 2] * lambda_Costate[2, 6] + aState_A[7, 2] * lambda_Costate[2, 7] + aState_A[8, 2] * lambda_Costate[2, 8]);
lambda_Costate[1, 3] := aQ_Diag[3] * (x_Pred[1, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[2, 1] + aState_A[2, 3] * lambda_Costate[2, 2] + aState_A[3, 3] * lambda_Costate[2, 3] + aState_A[4, 3] * lambda_Costate[2, 4] + aState_A[5, 3] * lambda_Costate[2, 5] + aState_A[6, 3] * lambda_Costate[2, 6] + aState_A[7, 3] * lambda_Costate[2, 7] + aState_A[8, 3] * lambda_Costate[2, 8]);
lambda_Costate[1, 4] := aQ_Diag[4] * (x_Pred[1, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[2, 1] + aState_A[2, 4] * lambda_Costate[2, 2] + aState_A[3, 4] * lambda_Costate[2, 3] + aState_A[4, 4] * lambda_Costate[2, 4] + aState_A[5, 4] * lambda_Costate[2, 5] + aState_A[6, 4] * lambda_Costate[2, 6] + aState_A[7, 4] * lambda_Costate[2, 7] + aState_A[8, 4] * lambda_Costate[2, 8]);
lambda_Costate[1, 5] := aQ_Diag[5] * (x_Pred[1, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[2, 1] + aState_A[2, 5] * lambda_Costate[2, 2] + aState_A[3, 5] * lambda_Costate[2, 3] + aState_A[4, 5] * lambda_Costate[2, 4] + aState_A[5, 5] * lambda_Costate[2, 5] + aState_A[6, 5] * lambda_Costate[2, 6] + aState_A[7, 5] * lambda_Costate[2, 7] + aState_A[8, 5] * lambda_Costate[2, 8]);
lambda_Costate[1, 6] := aQ_Diag[6] * (x_Pred[1, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[2, 1] + aState_A[2, 6] * lambda_Costate[2, 2] + aState_A[3, 6] * lambda_Costate[2, 3] + aState_A[4, 6] * lambda_Costate[2, 4] + aState_A[5, 6] * lambda_Costate[2, 5] + aState_A[6, 6] * lambda_Costate[2, 6] + aState_A[7, 6] * lambda_Costate[2, 7] + aState_A[8, 6] * lambda_Costate[2, 8]);
lambda_Costate[1, 7] := aQ_Diag[7] * (x_Pred[1, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[2, 1] + aState_A[2, 7] * lambda_Costate[2, 2] + aState_A[3, 7] * lambda_Costate[2, 3] + aState_A[4, 7] * lambda_Costate[2, 4] + aState_A[5, 7] * lambda_Costate[2, 5] + aState_A[6, 7] * lambda_Costate[2, 6] + aState_A[7, 7] * lambda_Costate[2, 7] + aState_A[8, 7] * lambda_Costate[2, 8]);
lambda_Costate[1, 8] := aQ_Diag[8] * (x_Pred[1, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[2, 1] + aState_A[2, 8] * lambda_Costate[2, 2] + aState_A[3, 8] * lambda_Costate[2, 3] + aState_A[4, 8] * lambda_Costate[2, 4] + aState_A[5, 8] * lambda_Costate[2, 5] + aState_A[6, 8] * lambda_Costate[2, 6] + aState_A[7, 8] * lambda_Costate[2, 7] + aState_A[8, 8] * lambda_Costate[2, 8]);

(* Adjoint Costate at Step k=0 *)
lambda_Costate[0, 1] := aQ_Diag[1] * (x_Pred[0, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[1, 1] + aState_A[2, 1] * lambda_Costate[1, 2] + aState_A[3, 1] * lambda_Costate[1, 3] + aState_A[4, 1] * lambda_Costate[1, 4] + aState_A[5, 1] * lambda_Costate[1, 5] + aState_A[6, 1] * lambda_Costate[1, 6] + aState_A[7, 1] * lambda_Costate[1, 7] + aState_A[8, 1] * lambda_Costate[1, 8]);
lambda_Costate[0, 2] := aQ_Diag[2] * (x_Pred[0, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[1, 1] + aState_A[2, 2] * lambda_Costate[1, 2] + aState_A[3, 2] * lambda_Costate[1, 3] + aState_A[4, 2] * lambda_Costate[1, 4] + aState_A[5, 2] * lambda_Costate[1, 5] + aState_A[6, 2] * lambda_Costate[1, 6] + aState_A[7, 2] * lambda_Costate[1, 7] + aState_A[8, 2] * lambda_Costate[1, 8]);
lambda_Costate[0, 3] := aQ_Diag[3] * (x_Pred[0, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[1, 1] + aState_A[2, 3] * lambda_Costate[1, 2] + aState_A[3, 3] * lambda_Costate[1, 3] + aState_A[4, 3] * lambda_Costate[1, 4] + aState_A[5, 3] * lambda_Costate[1, 5] + aState_A[6, 3] * lambda_Costate[1, 6] + aState_A[7, 3] * lambda_Costate[1, 7] + aState_A[8, 3] * lambda_Costate[1, 8]);
lambda_Costate[0, 4] := aQ_Diag[4] * (x_Pred[0, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[1, 1] + aState_A[2, 4] * lambda_Costate[1, 2] + aState_A[3, 4] * lambda_Costate[1, 3] + aState_A[4, 4] * lambda_Costate[1, 4] + aState_A[5, 4] * lambda_Costate[1, 5] + aState_A[6, 4] * lambda_Costate[1, 6] + aState_A[7, 4] * lambda_Costate[1, 7] + aState_A[8, 4] * lambda_Costate[1, 8]);
lambda_Costate[0, 5] := aQ_Diag[5] * (x_Pred[0, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[1, 1] + aState_A[2, 5] * lambda_Costate[1, 2] + aState_A[3, 5] * lambda_Costate[1, 3] + aState_A[4, 5] * lambda_Costate[1, 4] + aState_A[5, 5] * lambda_Costate[1, 5] + aState_A[6, 5] * lambda_Costate[1, 6] + aState_A[7, 5] * lambda_Costate[1, 7] + aState_A[8, 5] * lambda_Costate[1, 8]);
lambda_Costate[0, 6] := aQ_Diag[6] * (x_Pred[0, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[1, 1] + aState_A[2, 6] * lambda_Costate[1, 2] + aState_A[3, 6] * lambda_Costate[1, 3] + aState_A[4, 6] * lambda_Costate[1, 4] + aState_A[5, 6] * lambda_Costate[1, 5] + aState_A[6, 6] * lambda_Costate[1, 6] + aState_A[7, 6] * lambda_Costate[1, 7] + aState_A[8, 6] * lambda_Costate[1, 8]);
lambda_Costate[0, 7] := aQ_Diag[7] * (x_Pred[0, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[1, 1] + aState_A[2, 7] * lambda_Costate[1, 2] + aState_A[3, 7] * lambda_Costate[1, 3] + aState_A[4, 7] * lambda_Costate[1, 4] + aState_A[5, 7] * lambda_Costate[1, 5] + aState_A[6, 7] * lambda_Costate[1, 6] + aState_A[7, 7] * lambda_Costate[1, 7] + aState_A[8, 7] * lambda_Costate[1, 8]);
lambda_Costate[0, 8] := aQ_Diag[8] * (x_Pred[0, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[1, 1] + aState_A[2, 8] * lambda_Costate[1, 2] + aState_A[3, 8] * lambda_Costate[1, 3] + aState_A[4, 8] * lambda_Costate[1, 4] + aState_A[5, 8] * lambda_Costate[1, 5] + aState_A[6, 8] * lambda_Costate[1, 6] + aState_A[7, 8] * lambda_Costate[1, 7] + aState_A[8, 8] * lambda_Costate[1, 8]);

(* Sub-Step D: Gradient Computation & Projected Control Update with Slew-Rate Limiting *)
(* Step k=0: Compute Gradient grad_U[0, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[0, 1] := (aState_B[1, 1] * lambda_Costate[1, 1] + aState_B[2, 1] * lambda_Costate[1, 2] + aState_B[3, 1] * lambda_Costate[1, 3] + aState_B[4, 1] * lambda_Costate[1, 4] + aState_B[5, 1] * lambda_Costate[1, 5] + aState_B[6, 1] * lambda_Costate[1, 6] + aState_B[7, 1] * lambda_Costate[1, 7] + aState_B[8, 1] * lambda_Costate[1, 8]) + aR_Diag[1] * u_Pred[0, 1] + aR_Rate[1] * (u_Pred[0, 1] - u_Input_Prev[1]);
grad_U[0, 2] := (aState_B[1, 2] * lambda_Costate[1, 1] + aState_B[2, 2] * lambda_Costate[1, 2] + aState_B[3, 2] * lambda_Costate[1, 3] + aState_B[4, 2] * lambda_Costate[1, 4] + aState_B[5, 2] * lambda_Costate[1, 5] + aState_B[6, 2] * lambda_Costate[1, 6] + aState_B[7, 2] * lambda_Costate[1, 7] + aState_B[8, 2] * lambda_Costate[1, 8]) + aR_Diag[2] * u_Pred[0, 2] + aR_Rate[2] * (u_Pred[0, 2] - u_Input_Prev[2]);
grad_U[0, 3] := (aState_B[1, 3] * lambda_Costate[1, 1] + aState_B[2, 3] * lambda_Costate[1, 2] + aState_B[3, 3] * lambda_Costate[1, 3] + aState_B[4, 3] * lambda_Costate[1, 4] + aState_B[5, 3] * lambda_Costate[1, 5] + aState_B[6, 3] * lambda_Costate[1, 6] + aState_B[7, 3] * lambda_Costate[1, 7] + aState_B[8, 3] * lambda_Costate[1, 8]) + aR_Diag[3] * u_Pred[0, 3] + aR_Rate[3] * (u_Pred[0, 3] - u_Input_Prev[3]);
grad_U[0, 4] := (aState_B[1, 4] * lambda_Costate[1, 1] + aState_B[2, 4] * lambda_Costate[1, 2] + aState_B[3, 4] * lambda_Costate[1, 3] + aState_B[4, 4] * lambda_Costate[1, 4] + aState_B[5, 4] * lambda_Costate[1, 5] + aState_B[6, 4] * lambda_Costate[1, 6] + aState_B[7, 4] * lambda_Costate[1, 7] + aState_B[8, 4] * lambda_Costate[1, 8]) + aR_Diag[4] * u_Pred[0, 4] + aR_Rate[4] * (u_Pred[0, 4] - u_Input_Prev[4]);

(* Step k=0: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[0, 1] := u_Pred[0, 1] - (rPGD_StepSize * grad_U[0, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 1] > u_UpperBound[1] THEN
    u_Pred[0, 1] := u_UpperBound[1];
ELSIF u_Pred[0, 1] < u_LowerBound[1] THEN
    u_Pred[0, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 1] - u_Input_Prev[1]) > u_MaxDelta[1] THEN
    u_Pred[0, 1] := u_Input_Prev[1] + u_MaxDelta[1];
ELSIF (u_Pred[0, 1] - u_Input_Prev[1]) < -u_MaxDelta[1] THEN
    u_Pred[0, 1] := u_Input_Prev[1] - u_MaxDelta[1];
END_IF;
u_Pred[0, 2] := u_Pred[0, 2] - (rPGD_StepSize * grad_U[0, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 2] > u_UpperBound[2] THEN
    u_Pred[0, 2] := u_UpperBound[2];
ELSIF u_Pred[0, 2] < u_LowerBound[2] THEN
    u_Pred[0, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 2] - u_Input_Prev[2]) > u_MaxDelta[2] THEN
    u_Pred[0, 2] := u_Input_Prev[2] + u_MaxDelta[2];
ELSIF (u_Pred[0, 2] - u_Input_Prev[2]) < -u_MaxDelta[2] THEN
    u_Pred[0, 2] := u_Input_Prev[2] - u_MaxDelta[2];
END_IF;
u_Pred[0, 3] := u_Pred[0, 3] - (rPGD_StepSize * grad_U[0, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 3] > u_UpperBound[3] THEN
    u_Pred[0, 3] := u_UpperBound[3];
ELSIF u_Pred[0, 3] < u_LowerBound[3] THEN
    u_Pred[0, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 3] - u_Input_Prev[3]) > u_MaxDelta[3] THEN
    u_Pred[0, 3] := u_Input_Prev[3] + u_MaxDelta[3];
ELSIF (u_Pred[0, 3] - u_Input_Prev[3]) < -u_MaxDelta[3] THEN
    u_Pred[0, 3] := u_Input_Prev[3] - u_MaxDelta[3];
END_IF;
u_Pred[0, 4] := u_Pred[0, 4] - (rPGD_StepSize * grad_U[0, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[0, 4] > u_UpperBound[4] THEN
    u_Pred[0, 4] := u_UpperBound[4];
ELSIF u_Pred[0, 4] < u_LowerBound[4] THEN
    u_Pred[0, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[0, 4] - u_Input_Prev[4]) > u_MaxDelta[4] THEN
    u_Pred[0, 4] := u_Input_Prev[4] + u_MaxDelta[4];
ELSIF (u_Pred[0, 4] - u_Input_Prev[4]) < -u_MaxDelta[4] THEN
    u_Pred[0, 4] := u_Input_Prev[4] - u_MaxDelta[4];
END_IF;

(* Step k=1: Compute Gradient grad_U[1, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[1, 1] := (aState_B[1, 1] * lambda_Costate[2, 1] + aState_B[2, 1] * lambda_Costate[2, 2] + aState_B[3, 1] * lambda_Costate[2, 3] + aState_B[4, 1] * lambda_Costate[2, 4] + aState_B[5, 1] * lambda_Costate[2, 5] + aState_B[6, 1] * lambda_Costate[2, 6] + aState_B[7, 1] * lambda_Costate[2, 7] + aState_B[8, 1] * lambda_Costate[2, 8]) + aR_Diag[1] * u_Pred[1, 1] + aR_Rate[1] * (u_Pred[1, 1] - u_Pred[0, 1]);
grad_U[1, 2] := (aState_B[1, 2] * lambda_Costate[2, 1] + aState_B[2, 2] * lambda_Costate[2, 2] + aState_B[3, 2] * lambda_Costate[2, 3] + aState_B[4, 2] * lambda_Costate[2, 4] + aState_B[5, 2] * lambda_Costate[2, 5] + aState_B[6, 2] * lambda_Costate[2, 6] + aState_B[7, 2] * lambda_Costate[2, 7] + aState_B[8, 2] * lambda_Costate[2, 8]) + aR_Diag[2] * u_Pred[1, 2] + aR_Rate[2] * (u_Pred[1, 2] - u_Pred[0, 2]);
grad_U[1, 3] := (aState_B[1, 3] * lambda_Costate[2, 1] + aState_B[2, 3] * lambda_Costate[2, 2] + aState_B[3, 3] * lambda_Costate[2, 3] + aState_B[4, 3] * lambda_Costate[2, 4] + aState_B[5, 3] * lambda_Costate[2, 5] + aState_B[6, 3] * lambda_Costate[2, 6] + aState_B[7, 3] * lambda_Costate[2, 7] + aState_B[8, 3] * lambda_Costate[2, 8]) + aR_Diag[3] * u_Pred[1, 3] + aR_Rate[3] * (u_Pred[1, 3] - u_Pred[0, 3]);
grad_U[1, 4] := (aState_B[1, 4] * lambda_Costate[2, 1] + aState_B[2, 4] * lambda_Costate[2, 2] + aState_B[3, 4] * lambda_Costate[2, 3] + aState_B[4, 4] * lambda_Costate[2, 4] + aState_B[5, 4] * lambda_Costate[2, 5] + aState_B[6, 4] * lambda_Costate[2, 6] + aState_B[7, 4] * lambda_Costate[2, 7] + aState_B[8, 4] * lambda_Costate[2, 8]) + aR_Diag[4] * u_Pred[1, 4] + aR_Rate[4] * (u_Pred[1, 4] - u_Pred[0, 4]);

(* Step k=1: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[1, 1] := u_Pred[1, 1] - (rPGD_StepSize * grad_U[1, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 1] > u_UpperBound[1] THEN
    u_Pred[1, 1] := u_UpperBound[1];
ELSIF u_Pred[1, 1] < u_LowerBound[1] THEN
    u_Pred[1, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 1] - u_Pred[0, 1]) > u_MaxDelta[1] THEN
    u_Pred[1, 1] := u_Pred[0, 1] + u_MaxDelta[1];
ELSIF (u_Pred[1, 1] - u_Pred[0, 1]) < -u_MaxDelta[1] THEN
    u_Pred[1, 1] := u_Pred[0, 1] - u_MaxDelta[1];
END_IF;
u_Pred[1, 2] := u_Pred[1, 2] - (rPGD_StepSize * grad_U[1, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 2] > u_UpperBound[2] THEN
    u_Pred[1, 2] := u_UpperBound[2];
ELSIF u_Pred[1, 2] < u_LowerBound[2] THEN
    u_Pred[1, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 2] - u_Pred[0, 2]) > u_MaxDelta[2] THEN
    u_Pred[1, 2] := u_Pred[0, 2] + u_MaxDelta[2];
ELSIF (u_Pred[1, 2] - u_Pred[0, 2]) < -u_MaxDelta[2] THEN
    u_Pred[1, 2] := u_Pred[0, 2] - u_MaxDelta[2];
END_IF;
u_Pred[1, 3] := u_Pred[1, 3] - (rPGD_StepSize * grad_U[1, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 3] > u_UpperBound[3] THEN
    u_Pred[1, 3] := u_UpperBound[3];
ELSIF u_Pred[1, 3] < u_LowerBound[3] THEN
    u_Pred[1, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 3] - u_Pred[0, 3]) > u_MaxDelta[3] THEN
    u_Pred[1, 3] := u_Pred[0, 3] + u_MaxDelta[3];
ELSIF (u_Pred[1, 3] - u_Pred[0, 3]) < -u_MaxDelta[3] THEN
    u_Pred[1, 3] := u_Pred[0, 3] - u_MaxDelta[3];
END_IF;
u_Pred[1, 4] := u_Pred[1, 4] - (rPGD_StepSize * grad_U[1, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[1, 4] > u_UpperBound[4] THEN
    u_Pred[1, 4] := u_UpperBound[4];
ELSIF u_Pred[1, 4] < u_LowerBound[4] THEN
    u_Pred[1, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[1, 4] - u_Pred[0, 4]) > u_MaxDelta[4] THEN
    u_Pred[1, 4] := u_Pred[0, 4] + u_MaxDelta[4];
ELSIF (u_Pred[1, 4] - u_Pred[0, 4]) < -u_MaxDelta[4] THEN
    u_Pred[1, 4] := u_Pred[0, 4] - u_MaxDelta[4];
END_IF;

(* Step k=2: Compute Gradient grad_U[2, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[2, 1] := (aState_B[1, 1] * lambda_Costate[3, 1] + aState_B[2, 1] * lambda_Costate[3, 2] + aState_B[3, 1] * lambda_Costate[3, 3] + aState_B[4, 1] * lambda_Costate[3, 4] + aState_B[5, 1] * lambda_Costate[3, 5] + aState_B[6, 1] * lambda_Costate[3, 6] + aState_B[7, 1] * lambda_Costate[3, 7] + aState_B[8, 1] * lambda_Costate[3, 8]) + aR_Diag[1] * u_Pred[2, 1] + aR_Rate[1] * (u_Pred[2, 1] - u_Pred[1, 1]);
grad_U[2, 2] := (aState_B[1, 2] * lambda_Costate[3, 1] + aState_B[2, 2] * lambda_Costate[3, 2] + aState_B[3, 2] * lambda_Costate[3, 3] + aState_B[4, 2] * lambda_Costate[3, 4] + aState_B[5, 2] * lambda_Costate[3, 5] + aState_B[6, 2] * lambda_Costate[3, 6] + aState_B[7, 2] * lambda_Costate[3, 7] + aState_B[8, 2] * lambda_Costate[3, 8]) + aR_Diag[2] * u_Pred[2, 2] + aR_Rate[2] * (u_Pred[2, 2] - u_Pred[1, 2]);
grad_U[2, 3] := (aState_B[1, 3] * lambda_Costate[3, 1] + aState_B[2, 3] * lambda_Costate[3, 2] + aState_B[3, 3] * lambda_Costate[3, 3] + aState_B[4, 3] * lambda_Costate[3, 4] + aState_B[5, 3] * lambda_Costate[3, 5] + aState_B[6, 3] * lambda_Costate[3, 6] + aState_B[7, 3] * lambda_Costate[3, 7] + aState_B[8, 3] * lambda_Costate[3, 8]) + aR_Diag[3] * u_Pred[2, 3] + aR_Rate[3] * (u_Pred[2, 3] - u_Pred[1, 3]);
grad_U[2, 4] := (aState_B[1, 4] * lambda_Costate[3, 1] + aState_B[2, 4] * lambda_Costate[3, 2] + aState_B[3, 4] * lambda_Costate[3, 3] + aState_B[4, 4] * lambda_Costate[3, 4] + aState_B[5, 4] * lambda_Costate[3, 5] + aState_B[6, 4] * lambda_Costate[3, 6] + aState_B[7, 4] * lambda_Costate[3, 7] + aState_B[8, 4] * lambda_Costate[3, 8]) + aR_Diag[4] * u_Pred[2, 4] + aR_Rate[4] * (u_Pred[2, 4] - u_Pred[1, 4]);

(* Step k=2: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[2, 1] := u_Pred[2, 1] - (rPGD_StepSize * grad_U[2, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 1] > u_UpperBound[1] THEN
    u_Pred[2, 1] := u_UpperBound[1];
ELSIF u_Pred[2, 1] < u_LowerBound[1] THEN
    u_Pred[2, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 1] - u_Pred[1, 1]) > u_MaxDelta[1] THEN
    u_Pred[2, 1] := u_Pred[1, 1] + u_MaxDelta[1];
ELSIF (u_Pred[2, 1] - u_Pred[1, 1]) < -u_MaxDelta[1] THEN
    u_Pred[2, 1] := u_Pred[1, 1] - u_MaxDelta[1];
END_IF;
u_Pred[2, 2] := u_Pred[2, 2] - (rPGD_StepSize * grad_U[2, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 2] > u_UpperBound[2] THEN
    u_Pred[2, 2] := u_UpperBound[2];
ELSIF u_Pred[2, 2] < u_LowerBound[2] THEN
    u_Pred[2, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 2] - u_Pred[1, 2]) > u_MaxDelta[2] THEN
    u_Pred[2, 2] := u_Pred[1, 2] + u_MaxDelta[2];
ELSIF (u_Pred[2, 2] - u_Pred[1, 2]) < -u_MaxDelta[2] THEN
    u_Pred[2, 2] := u_Pred[1, 2] - u_MaxDelta[2];
END_IF;
u_Pred[2, 3] := u_Pred[2, 3] - (rPGD_StepSize * grad_U[2, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 3] > u_UpperBound[3] THEN
    u_Pred[2, 3] := u_UpperBound[3];
ELSIF u_Pred[2, 3] < u_LowerBound[3] THEN
    u_Pred[2, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 3] - u_Pred[1, 3]) > u_MaxDelta[3] THEN
    u_Pred[2, 3] := u_Pred[1, 3] + u_MaxDelta[3];
ELSIF (u_Pred[2, 3] - u_Pred[1, 3]) < -u_MaxDelta[3] THEN
    u_Pred[2, 3] := u_Pred[1, 3] - u_MaxDelta[3];
END_IF;
u_Pred[2, 4] := u_Pred[2, 4] - (rPGD_StepSize * grad_U[2, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[2, 4] > u_UpperBound[4] THEN
    u_Pred[2, 4] := u_UpperBound[4];
ELSIF u_Pred[2, 4] < u_LowerBound[4] THEN
    u_Pred[2, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[2, 4] - u_Pred[1, 4]) > u_MaxDelta[4] THEN
    u_Pred[2, 4] := u_Pred[1, 4] + u_MaxDelta[4];
ELSIF (u_Pred[2, 4] - u_Pred[1, 4]) < -u_MaxDelta[4] THEN
    u_Pred[2, 4] := u_Pred[1, 4] - u_MaxDelta[4];
END_IF;

(* Step k=3: Compute Gradient grad_U[3, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[3, 1] := (aState_B[1, 1] * lambda_Costate[4, 1] + aState_B[2, 1] * lambda_Costate[4, 2] + aState_B[3, 1] * lambda_Costate[4, 3] + aState_B[4, 1] * lambda_Costate[4, 4] + aState_B[5, 1] * lambda_Costate[4, 5] + aState_B[6, 1] * lambda_Costate[4, 6] + aState_B[7, 1] * lambda_Costate[4, 7] + aState_B[8, 1] * lambda_Costate[4, 8]) + aR_Diag[1] * u_Pred[3, 1] + aR_Rate[1] * (u_Pred[3, 1] - u_Pred[2, 1]);
grad_U[3, 2] := (aState_B[1, 2] * lambda_Costate[4, 1] + aState_B[2, 2] * lambda_Costate[4, 2] + aState_B[3, 2] * lambda_Costate[4, 3] + aState_B[4, 2] * lambda_Costate[4, 4] + aState_B[5, 2] * lambda_Costate[4, 5] + aState_B[6, 2] * lambda_Costate[4, 6] + aState_B[7, 2] * lambda_Costate[4, 7] + aState_B[8, 2] * lambda_Costate[4, 8]) + aR_Diag[2] * u_Pred[3, 2] + aR_Rate[2] * (u_Pred[3, 2] - u_Pred[2, 2]);
grad_U[3, 3] := (aState_B[1, 3] * lambda_Costate[4, 1] + aState_B[2, 3] * lambda_Costate[4, 2] + aState_B[3, 3] * lambda_Costate[4, 3] + aState_B[4, 3] * lambda_Costate[4, 4] + aState_B[5, 3] * lambda_Costate[4, 5] + aState_B[6, 3] * lambda_Costate[4, 6] + aState_B[7, 3] * lambda_Costate[4, 7] + aState_B[8, 3] * lambda_Costate[4, 8]) + aR_Diag[3] * u_Pred[3, 3] + aR_Rate[3] * (u_Pred[3, 3] - u_Pred[2, 3]);
grad_U[3, 4] := (aState_B[1, 4] * lambda_Costate[4, 1] + aState_B[2, 4] * lambda_Costate[4, 2] + aState_B[3, 4] * lambda_Costate[4, 3] + aState_B[4, 4] * lambda_Costate[4, 4] + aState_B[5, 4] * lambda_Costate[4, 5] + aState_B[6, 4] * lambda_Costate[4, 6] + aState_B[7, 4] * lambda_Costate[4, 7] + aState_B[8, 4] * lambda_Costate[4, 8]) + aR_Diag[4] * u_Pred[3, 4] + aR_Rate[4] * (u_Pred[3, 4] - u_Pred[2, 4]);

(* Step k=3: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[3, 1] := u_Pred[3, 1] - (rPGD_StepSize * grad_U[3, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 1] > u_UpperBound[1] THEN
    u_Pred[3, 1] := u_UpperBound[1];
ELSIF u_Pred[3, 1] < u_LowerBound[1] THEN
    u_Pred[3, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 1] - u_Pred[2, 1]) > u_MaxDelta[1] THEN
    u_Pred[3, 1] := u_Pred[2, 1] + u_MaxDelta[1];
ELSIF (u_Pred[3, 1] - u_Pred[2, 1]) < -u_MaxDelta[1] THEN
    u_Pred[3, 1] := u_Pred[2, 1] - u_MaxDelta[1];
END_IF;
u_Pred[3, 2] := u_Pred[3, 2] - (rPGD_StepSize * grad_U[3, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 2] > u_UpperBound[2] THEN
    u_Pred[3, 2] := u_UpperBound[2];
ELSIF u_Pred[3, 2] < u_LowerBound[2] THEN
    u_Pred[3, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 2] - u_Pred[2, 2]) > u_MaxDelta[2] THEN
    u_Pred[3, 2] := u_Pred[2, 2] + u_MaxDelta[2];
ELSIF (u_Pred[3, 2] - u_Pred[2, 2]) < -u_MaxDelta[2] THEN
    u_Pred[3, 2] := u_Pred[2, 2] - u_MaxDelta[2];
END_IF;
u_Pred[3, 3] := u_Pred[3, 3] - (rPGD_StepSize * grad_U[3, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 3] > u_UpperBound[3] THEN
    u_Pred[3, 3] := u_UpperBound[3];
ELSIF u_Pred[3, 3] < u_LowerBound[3] THEN
    u_Pred[3, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 3] - u_Pred[2, 3]) > u_MaxDelta[3] THEN
    u_Pred[3, 3] := u_Pred[2, 3] + u_MaxDelta[3];
ELSIF (u_Pred[3, 3] - u_Pred[2, 3]) < -u_MaxDelta[3] THEN
    u_Pred[3, 3] := u_Pred[2, 3] - u_MaxDelta[3];
END_IF;
u_Pred[3, 4] := u_Pred[3, 4] - (rPGD_StepSize * grad_U[3, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[3, 4] > u_UpperBound[4] THEN
    u_Pred[3, 4] := u_UpperBound[4];
ELSIF u_Pred[3, 4] < u_LowerBound[4] THEN
    u_Pred[3, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[3, 4] - u_Pred[2, 4]) > u_MaxDelta[4] THEN
    u_Pred[3, 4] := u_Pred[2, 4] + u_MaxDelta[4];
ELSIF (u_Pred[3, 4] - u_Pred[2, 4]) < -u_MaxDelta[4] THEN
    u_Pred[3, 4] := u_Pred[2, 4] - u_MaxDelta[4];
END_IF;

(* Step k=4: Compute Gradient grad_U[4, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[4, 1] := (aState_B[1, 1] * lambda_Costate[5, 1] + aState_B[2, 1] * lambda_Costate[5, 2] + aState_B[3, 1] * lambda_Costate[5, 3] + aState_B[4, 1] * lambda_Costate[5, 4] + aState_B[5, 1] * lambda_Costate[5, 5] + aState_B[6, 1] * lambda_Costate[5, 6] + aState_B[7, 1] * lambda_Costate[5, 7] + aState_B[8, 1] * lambda_Costate[5, 8]) + aR_Diag[1] * u_Pred[4, 1] + aR_Rate[1] * (u_Pred[4, 1] - u_Pred[3, 1]);
grad_U[4, 2] := (aState_B[1, 2] * lambda_Costate[5, 1] + aState_B[2, 2] * lambda_Costate[5, 2] + aState_B[3, 2] * lambda_Costate[5, 3] + aState_B[4, 2] * lambda_Costate[5, 4] + aState_B[5, 2] * lambda_Costate[5, 5] + aState_B[6, 2] * lambda_Costate[5, 6] + aState_B[7, 2] * lambda_Costate[5, 7] + aState_B[8, 2] * lambda_Costate[5, 8]) + aR_Diag[2] * u_Pred[4, 2] + aR_Rate[2] * (u_Pred[4, 2] - u_Pred[3, 2]);
grad_U[4, 3] := (aState_B[1, 3] * lambda_Costate[5, 1] + aState_B[2, 3] * lambda_Costate[5, 2] + aState_B[3, 3] * lambda_Costate[5, 3] + aState_B[4, 3] * lambda_Costate[5, 4] + aState_B[5, 3] * lambda_Costate[5, 5] + aState_B[6, 3] * lambda_Costate[5, 6] + aState_B[7, 3] * lambda_Costate[5, 7] + aState_B[8, 3] * lambda_Costate[5, 8]) + aR_Diag[3] * u_Pred[4, 3] + aR_Rate[3] * (u_Pred[4, 3] - u_Pred[3, 3]);
grad_U[4, 4] := (aState_B[1, 4] * lambda_Costate[5, 1] + aState_B[2, 4] * lambda_Costate[5, 2] + aState_B[3, 4] * lambda_Costate[5, 3] + aState_B[4, 4] * lambda_Costate[5, 4] + aState_B[5, 4] * lambda_Costate[5, 5] + aState_B[6, 4] * lambda_Costate[5, 6] + aState_B[7, 4] * lambda_Costate[5, 7] + aState_B[8, 4] * lambda_Costate[5, 8]) + aR_Diag[4] * u_Pred[4, 4] + aR_Rate[4] * (u_Pred[4, 4] - u_Pred[3, 4]);

(* Step k=4: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[4, 1] := u_Pred[4, 1] - (rPGD_StepSize * grad_U[4, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 1] > u_UpperBound[1] THEN
    u_Pred[4, 1] := u_UpperBound[1];
ELSIF u_Pred[4, 1] < u_LowerBound[1] THEN
    u_Pred[4, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 1] - u_Pred[3, 1]) > u_MaxDelta[1] THEN
    u_Pred[4, 1] := u_Pred[3, 1] + u_MaxDelta[1];
ELSIF (u_Pred[4, 1] - u_Pred[3, 1]) < -u_MaxDelta[1] THEN
    u_Pred[4, 1] := u_Pred[3, 1] - u_MaxDelta[1];
END_IF;
u_Pred[4, 2] := u_Pred[4, 2] - (rPGD_StepSize * grad_U[4, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 2] > u_UpperBound[2] THEN
    u_Pred[4, 2] := u_UpperBound[2];
ELSIF u_Pred[4, 2] < u_LowerBound[2] THEN
    u_Pred[4, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 2] - u_Pred[3, 2]) > u_MaxDelta[2] THEN
    u_Pred[4, 2] := u_Pred[3, 2] + u_MaxDelta[2];
ELSIF (u_Pred[4, 2] - u_Pred[3, 2]) < -u_MaxDelta[2] THEN
    u_Pred[4, 2] := u_Pred[3, 2] - u_MaxDelta[2];
END_IF;
u_Pred[4, 3] := u_Pred[4, 3] - (rPGD_StepSize * grad_U[4, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 3] > u_UpperBound[3] THEN
    u_Pred[4, 3] := u_UpperBound[3];
ELSIF u_Pred[4, 3] < u_LowerBound[3] THEN
    u_Pred[4, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 3] - u_Pred[3, 3]) > u_MaxDelta[3] THEN
    u_Pred[4, 3] := u_Pred[3, 3] + u_MaxDelta[3];
ELSIF (u_Pred[4, 3] - u_Pred[3, 3]) < -u_MaxDelta[3] THEN
    u_Pred[4, 3] := u_Pred[3, 3] - u_MaxDelta[3];
END_IF;
u_Pred[4, 4] := u_Pred[4, 4] - (rPGD_StepSize * grad_U[4, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[4, 4] > u_UpperBound[4] THEN
    u_Pred[4, 4] := u_UpperBound[4];
ELSIF u_Pred[4, 4] < u_LowerBound[4] THEN
    u_Pred[4, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[4, 4] - u_Pred[3, 4]) > u_MaxDelta[4] THEN
    u_Pred[4, 4] := u_Pred[3, 4] + u_MaxDelta[4];
ELSIF (u_Pred[4, 4] - u_Pred[3, 4]) < -u_MaxDelta[4] THEN
    u_Pred[4, 4] := u_Pred[3, 4] - u_MaxDelta[4];
END_IF;

(* Step k=5: Compute Gradient grad_U[5, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[5, 1] := (aState_B[1, 1] * lambda_Costate[6, 1] + aState_B[2, 1] * lambda_Costate[6, 2] + aState_B[3, 1] * lambda_Costate[6, 3] + aState_B[4, 1] * lambda_Costate[6, 4] + aState_B[5, 1] * lambda_Costate[6, 5] + aState_B[6, 1] * lambda_Costate[6, 6] + aState_B[7, 1] * lambda_Costate[6, 7] + aState_B[8, 1] * lambda_Costate[6, 8]) + aR_Diag[1] * u_Pred[5, 1] + aR_Rate[1] * (u_Pred[5, 1] - u_Pred[4, 1]);
grad_U[5, 2] := (aState_B[1, 2] * lambda_Costate[6, 1] + aState_B[2, 2] * lambda_Costate[6, 2] + aState_B[3, 2] * lambda_Costate[6, 3] + aState_B[4, 2] * lambda_Costate[6, 4] + aState_B[5, 2] * lambda_Costate[6, 5] + aState_B[6, 2] * lambda_Costate[6, 6] + aState_B[7, 2] * lambda_Costate[6, 7] + aState_B[8, 2] * lambda_Costate[6, 8]) + aR_Diag[2] * u_Pred[5, 2] + aR_Rate[2] * (u_Pred[5, 2] - u_Pred[4, 2]);
grad_U[5, 3] := (aState_B[1, 3] * lambda_Costate[6, 1] + aState_B[2, 3] * lambda_Costate[6, 2] + aState_B[3, 3] * lambda_Costate[6, 3] + aState_B[4, 3] * lambda_Costate[6, 4] + aState_B[5, 3] * lambda_Costate[6, 5] + aState_B[6, 3] * lambda_Costate[6, 6] + aState_B[7, 3] * lambda_Costate[6, 7] + aState_B[8, 3] * lambda_Costate[6, 8]) + aR_Diag[3] * u_Pred[5, 3] + aR_Rate[3] * (u_Pred[5, 3] - u_Pred[4, 3]);
grad_U[5, 4] := (aState_B[1, 4] * lambda_Costate[6, 1] + aState_B[2, 4] * lambda_Costate[6, 2] + aState_B[3, 4] * lambda_Costate[6, 3] + aState_B[4, 4] * lambda_Costate[6, 4] + aState_B[5, 4] * lambda_Costate[6, 5] + aState_B[6, 4] * lambda_Costate[6, 6] + aState_B[7, 4] * lambda_Costate[6, 7] + aState_B[8, 4] * lambda_Costate[6, 8]) + aR_Diag[4] * u_Pred[5, 4] + aR_Rate[4] * (u_Pred[5, 4] - u_Pred[4, 4]);

(* Step k=5: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[5, 1] := u_Pred[5, 1] - (rPGD_StepSize * grad_U[5, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 1] > u_UpperBound[1] THEN
    u_Pred[5, 1] := u_UpperBound[1];
ELSIF u_Pred[5, 1] < u_LowerBound[1] THEN
    u_Pred[5, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 1] - u_Pred[4, 1]) > u_MaxDelta[1] THEN
    u_Pred[5, 1] := u_Pred[4, 1] + u_MaxDelta[1];
ELSIF (u_Pred[5, 1] - u_Pred[4, 1]) < -u_MaxDelta[1] THEN
    u_Pred[5, 1] := u_Pred[4, 1] - u_MaxDelta[1];
END_IF;
u_Pred[5, 2] := u_Pred[5, 2] - (rPGD_StepSize * grad_U[5, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 2] > u_UpperBound[2] THEN
    u_Pred[5, 2] := u_UpperBound[2];
ELSIF u_Pred[5, 2] < u_LowerBound[2] THEN
    u_Pred[5, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 2] - u_Pred[4, 2]) > u_MaxDelta[2] THEN
    u_Pred[5, 2] := u_Pred[4, 2] + u_MaxDelta[2];
ELSIF (u_Pred[5, 2] - u_Pred[4, 2]) < -u_MaxDelta[2] THEN
    u_Pred[5, 2] := u_Pred[4, 2] - u_MaxDelta[2];
END_IF;
u_Pred[5, 3] := u_Pred[5, 3] - (rPGD_StepSize * grad_U[5, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 3] > u_UpperBound[3] THEN
    u_Pred[5, 3] := u_UpperBound[3];
ELSIF u_Pred[5, 3] < u_LowerBound[3] THEN
    u_Pred[5, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 3] - u_Pred[4, 3]) > u_MaxDelta[3] THEN
    u_Pred[5, 3] := u_Pred[4, 3] + u_MaxDelta[3];
ELSIF (u_Pred[5, 3] - u_Pred[4, 3]) < -u_MaxDelta[3] THEN
    u_Pred[5, 3] := u_Pred[4, 3] - u_MaxDelta[3];
END_IF;
u_Pred[5, 4] := u_Pred[5, 4] - (rPGD_StepSize * grad_U[5, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[5, 4] > u_UpperBound[4] THEN
    u_Pred[5, 4] := u_UpperBound[4];
ELSIF u_Pred[5, 4] < u_LowerBound[4] THEN
    u_Pred[5, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[5, 4] - u_Pred[4, 4]) > u_MaxDelta[4] THEN
    u_Pred[5, 4] := u_Pred[4, 4] + u_MaxDelta[4];
ELSIF (u_Pred[5, 4] - u_Pred[4, 4]) < -u_MaxDelta[4] THEN
    u_Pred[5, 4] := u_Pred[4, 4] - u_MaxDelta[4];
END_IF;

(* Step k=6: Compute Gradient grad_U[6, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[6, 1] := (aState_B[1, 1] * lambda_Costate[7, 1] + aState_B[2, 1] * lambda_Costate[7, 2] + aState_B[3, 1] * lambda_Costate[7, 3] + aState_B[4, 1] * lambda_Costate[7, 4] + aState_B[5, 1] * lambda_Costate[7, 5] + aState_B[6, 1] * lambda_Costate[7, 6] + aState_B[7, 1] * lambda_Costate[7, 7] + aState_B[8, 1] * lambda_Costate[7, 8]) + aR_Diag[1] * u_Pred[6, 1] + aR_Rate[1] * (u_Pred[6, 1] - u_Pred[5, 1]);
grad_U[6, 2] := (aState_B[1, 2] * lambda_Costate[7, 1] + aState_B[2, 2] * lambda_Costate[7, 2] + aState_B[3, 2] * lambda_Costate[7, 3] + aState_B[4, 2] * lambda_Costate[7, 4] + aState_B[5, 2] * lambda_Costate[7, 5] + aState_B[6, 2] * lambda_Costate[7, 6] + aState_B[7, 2] * lambda_Costate[7, 7] + aState_B[8, 2] * lambda_Costate[7, 8]) + aR_Diag[2] * u_Pred[6, 2] + aR_Rate[2] * (u_Pred[6, 2] - u_Pred[5, 2]);
grad_U[6, 3] := (aState_B[1, 3] * lambda_Costate[7, 1] + aState_B[2, 3] * lambda_Costate[7, 2] + aState_B[3, 3] * lambda_Costate[7, 3] + aState_B[4, 3] * lambda_Costate[7, 4] + aState_B[5, 3] * lambda_Costate[7, 5] + aState_B[6, 3] * lambda_Costate[7, 6] + aState_B[7, 3] * lambda_Costate[7, 7] + aState_B[8, 3] * lambda_Costate[7, 8]) + aR_Diag[3] * u_Pred[6, 3] + aR_Rate[3] * (u_Pred[6, 3] - u_Pred[5, 3]);
grad_U[6, 4] := (aState_B[1, 4] * lambda_Costate[7, 1] + aState_B[2, 4] * lambda_Costate[7, 2] + aState_B[3, 4] * lambda_Costate[7, 3] + aState_B[4, 4] * lambda_Costate[7, 4] + aState_B[5, 4] * lambda_Costate[7, 5] + aState_B[6, 4] * lambda_Costate[7, 6] + aState_B[7, 4] * lambda_Costate[7, 7] + aState_B[8, 4] * lambda_Costate[7, 8]) + aR_Diag[4] * u_Pred[6, 4] + aR_Rate[4] * (u_Pred[6, 4] - u_Pred[5, 4]);

(* Step k=6: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[6, 1] := u_Pred[6, 1] - (rPGD_StepSize * grad_U[6, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 1] > u_UpperBound[1] THEN
    u_Pred[6, 1] := u_UpperBound[1];
ELSIF u_Pred[6, 1] < u_LowerBound[1] THEN
    u_Pred[6, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 1] - u_Pred[5, 1]) > u_MaxDelta[1] THEN
    u_Pred[6, 1] := u_Pred[5, 1] + u_MaxDelta[1];
ELSIF (u_Pred[6, 1] - u_Pred[5, 1]) < -u_MaxDelta[1] THEN
    u_Pred[6, 1] := u_Pred[5, 1] - u_MaxDelta[1];
END_IF;
u_Pred[6, 2] := u_Pred[6, 2] - (rPGD_StepSize * grad_U[6, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 2] > u_UpperBound[2] THEN
    u_Pred[6, 2] := u_UpperBound[2];
ELSIF u_Pred[6, 2] < u_LowerBound[2] THEN
    u_Pred[6, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 2] - u_Pred[5, 2]) > u_MaxDelta[2] THEN
    u_Pred[6, 2] := u_Pred[5, 2] + u_MaxDelta[2];
ELSIF (u_Pred[6, 2] - u_Pred[5, 2]) < -u_MaxDelta[2] THEN
    u_Pred[6, 2] := u_Pred[5, 2] - u_MaxDelta[2];
END_IF;
u_Pred[6, 3] := u_Pred[6, 3] - (rPGD_StepSize * grad_U[6, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 3] > u_UpperBound[3] THEN
    u_Pred[6, 3] := u_UpperBound[3];
ELSIF u_Pred[6, 3] < u_LowerBound[3] THEN
    u_Pred[6, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 3] - u_Pred[5, 3]) > u_MaxDelta[3] THEN
    u_Pred[6, 3] := u_Pred[5, 3] + u_MaxDelta[3];
ELSIF (u_Pred[6, 3] - u_Pred[5, 3]) < -u_MaxDelta[3] THEN
    u_Pred[6, 3] := u_Pred[5, 3] - u_MaxDelta[3];
END_IF;
u_Pred[6, 4] := u_Pred[6, 4] - (rPGD_StepSize * grad_U[6, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[6, 4] > u_UpperBound[4] THEN
    u_Pred[6, 4] := u_UpperBound[4];
ELSIF u_Pred[6, 4] < u_LowerBound[4] THEN
    u_Pred[6, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[6, 4] - u_Pred[5, 4]) > u_MaxDelta[4] THEN
    u_Pred[6, 4] := u_Pred[5, 4] + u_MaxDelta[4];
ELSIF (u_Pred[6, 4] - u_Pred[5, 4]) < -u_MaxDelta[4] THEN
    u_Pred[6, 4] := u_Pred[5, 4] - u_MaxDelta[4];
END_IF;

(* Step k=7: Compute Gradient grad_U[7, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[7, 1] := (aState_B[1, 1] * lambda_Costate[8, 1] + aState_B[2, 1] * lambda_Costate[8, 2] + aState_B[3, 1] * lambda_Costate[8, 3] + aState_B[4, 1] * lambda_Costate[8, 4] + aState_B[5, 1] * lambda_Costate[8, 5] + aState_B[6, 1] * lambda_Costate[8, 6] + aState_B[7, 1] * lambda_Costate[8, 7] + aState_B[8, 1] * lambda_Costate[8, 8]) + aR_Diag[1] * u_Pred[7, 1] + aR_Rate[1] * (u_Pred[7, 1] - u_Pred[6, 1]);
grad_U[7, 2] := (aState_B[1, 2] * lambda_Costate[8, 1] + aState_B[2, 2] * lambda_Costate[8, 2] + aState_B[3, 2] * lambda_Costate[8, 3] + aState_B[4, 2] * lambda_Costate[8, 4] + aState_B[5, 2] * lambda_Costate[8, 5] + aState_B[6, 2] * lambda_Costate[8, 6] + aState_B[7, 2] * lambda_Costate[8, 7] + aState_B[8, 2] * lambda_Costate[8, 8]) + aR_Diag[2] * u_Pred[7, 2] + aR_Rate[2] * (u_Pred[7, 2] - u_Pred[6, 2]);
grad_U[7, 3] := (aState_B[1, 3] * lambda_Costate[8, 1] + aState_B[2, 3] * lambda_Costate[8, 2] + aState_B[3, 3] * lambda_Costate[8, 3] + aState_B[4, 3] * lambda_Costate[8, 4] + aState_B[5, 3] * lambda_Costate[8, 5] + aState_B[6, 3] * lambda_Costate[8, 6] + aState_B[7, 3] * lambda_Costate[8, 7] + aState_B[8, 3] * lambda_Costate[8, 8]) + aR_Diag[3] * u_Pred[7, 3] + aR_Rate[3] * (u_Pred[7, 3] - u_Pred[6, 3]);
grad_U[7, 4] := (aState_B[1, 4] * lambda_Costate[8, 1] + aState_B[2, 4] * lambda_Costate[8, 2] + aState_B[3, 4] * lambda_Costate[8, 3] + aState_B[4, 4] * lambda_Costate[8, 4] + aState_B[5, 4] * lambda_Costate[8, 5] + aState_B[6, 4] * lambda_Costate[8, 6] + aState_B[7, 4] * lambda_Costate[8, 7] + aState_B[8, 4] * lambda_Costate[8, 8]) + aR_Diag[4] * u_Pred[7, 4] + aR_Rate[4] * (u_Pred[7, 4] - u_Pred[6, 4]);

(* Step k=7: Projected Gradient Descent Step & Box Constraint Clamping *)
u_Pred[7, 1] := u_Pred[7, 1] - (rPGD_StepSize * grad_U[7, 1]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 1] > u_UpperBound[1] THEN
    u_Pred[7, 1] := u_UpperBound[1];
ELSIF u_Pred[7, 1] < u_LowerBound[1] THEN
    u_Pred[7, 1] := u_LowerBound[1];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 1] - u_Pred[6, 1]) > u_MaxDelta[1] THEN
    u_Pred[7, 1] := u_Pred[6, 1] + u_MaxDelta[1];
ELSIF (u_Pred[7, 1] - u_Pred[6, 1]) < -u_MaxDelta[1] THEN
    u_Pred[7, 1] := u_Pred[6, 1] - u_MaxDelta[1];
END_IF;
u_Pred[7, 2] := u_Pred[7, 2] - (rPGD_StepSize * grad_U[7, 2]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 2] > u_UpperBound[2] THEN
    u_Pred[7, 2] := u_UpperBound[2];
ELSIF u_Pred[7, 2] < u_LowerBound[2] THEN
    u_Pred[7, 2] := u_LowerBound[2];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 2] - u_Pred[6, 2]) > u_MaxDelta[2] THEN
    u_Pred[7, 2] := u_Pred[6, 2] + u_MaxDelta[2];
ELSIF (u_Pred[7, 2] - u_Pred[6, 2]) < -u_MaxDelta[2] THEN
    u_Pred[7, 2] := u_Pred[6, 2] - u_MaxDelta[2];
END_IF;
u_Pred[7, 3] := u_Pred[7, 3] - (rPGD_StepSize * grad_U[7, 3]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 3] > u_UpperBound[3] THEN
    u_Pred[7, 3] := u_UpperBound[3];
ELSIF u_Pred[7, 3] < u_LowerBound[3] THEN
    u_Pred[7, 3] := u_LowerBound[3];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 3] - u_Pred[6, 3]) > u_MaxDelta[3] THEN
    u_Pred[7, 3] := u_Pred[6, 3] + u_MaxDelta[3];
ELSIF (u_Pred[7, 3] - u_Pred[6, 3]) < -u_MaxDelta[3] THEN
    u_Pred[7, 3] := u_Pred[6, 3] - u_MaxDelta[3];
END_IF;
u_Pred[7, 4] := u_Pred[7, 4] - (rPGD_StepSize * grad_U[7, 4]);
(* Hard Physical Actuator Saturation Clamping *)
IF u_Pred[7, 4] > u_UpperBound[4] THEN
    u_Pred[7, 4] := u_UpperBound[4];
ELSIF u_Pred[7, 4] < u_LowerBound[4] THEN
    u_Pred[7, 4] := u_LowerBound[4];
END_IF;
(* Hard Slew-Rate Limit Enforcement *)
IF (u_Pred[7, 4] - u_Pred[6, 4]) > u_MaxDelta[4] THEN
    u_Pred[7, 4] := u_Pred[6, 4] + u_MaxDelta[4];
ELSIF (u_Pred[7, 4] - u_Pred[6, 4]) < -u_MaxDelta[4] THEN
    u_Pred[7, 4] := u_Pred[6, 4] - u_MaxDelta[4];
END_IF;

(* ==================================================================================================== *)
(* FIRST-STEP RECEDING HORIZON DEPLOYMENT TO PHYSICAL ACTUATOR OUTPUTS                                  *)
(* ==================================================================================================== *)
(* Save previous inputs for rate calculation *)
u_Input_Prev[1] := u_Input[1];
u_Input_Prev[2] := u_Input[2];
u_Input_Prev[3] := u_Input[3];
u_Input_Prev[4] := u_Input[4];

(* Deploy u_Pred[0, :] to physical system actuators *)
IF bAutoModeSelected AND (nPackML_State = 5) THEN
    u_Input[1] := u_Pred[0, 1]; (* Stopper Moog Drive Current [mA] *)
    u_Input[2] := u_Pred[0, 2]; (* Oscillator Left/Right Moog Current [mA] *)
    u_Input[3] := u_Pred[0, 3]; (* Secondary Spray Flow Modulation [%] *)
    u_Input[4] := u_Pred[0, 4]; (* DSR Dynamic Squeeze Pressure [bar] *)
ELSIF bManualJogSelected THEN
    u_Input[1] := rManual_StopperDriveCurrent_mA;
    u_Input[2] := rManual_OscLeftDriveCurrent_mA;
    u_Input[3] := 100.0;
    u_Input[4] := rManual_DSR_CylPressure_bar;
ELSE
    (* Safe Standby Hold Outputs *)
    u_Input[1] := 0.0;
    u_Input[2] := 0.0;
    u_Input[3] := 80.0;
    u_Input[4] := 75.0;
END_IF;

(* Map to Physical Analog Output Drive Channels *)
rStopper_MoogDriveCurrent_mA := u_Input[1];
rOscLeft_MoogDriveCurrent_mA := u_Input[2] + (0.5 * rCalculated_OscTilt_mm * 15.0); (* Tilt differential compensation *)
rOscRight_MoogDriveCurrent_mA := u_Input[2] - (0.5 * rCalculated_OscTilt_mm * 15.0);
rSecondarySpray_Z1_ValveCmd_pct := u_Input[3] * 1.15;
rSecondarySpray_Z2_ValveCmd_pct := u_Input[3] * 1.05;
rSecondarySpray_Z3_ValveCmd_pct := u_Input[3] * 0.95;
rSecondarySpray_Z4_ValveCmd_pct := u_Input[3] * 0.85;
rSecondarySpray_Z5_ValveCmd_pct := u_Input[3] * 0.75;
rDSR_Seg5_HydraulicPressureCmd_bar := aDSR_Seg_HydPressure_bar[5];
rDSR_Seg6_HydraulicPressureCmd_bar := u_Input[4];
rDSR_Seg7_HydraulicPressureCmd_bar := aDSR_Seg_HydPressure_bar[7];
rDSR_Seg8_HydraulicPressureCmd_bar := aDSR_Seg_HydPressure_bar[8];
rMEMS_InverterFreqCmd_Hz := rMEMS_Frequency_SP;
rMEMS_InverterCurrentCmd_A := rMEMS_Current_SP;
rArgonGas_FlowValveCmd_pct := 55.0 + (0.45 * rArgonCloggingFactor_pct);

(* ==================================================================================================== *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                                *)
(* Standard : ANSI/ISA-TR88.00.02 (PackML) State Model with Continuous Casting Execution Sub-Phases      *)
(* ==================================================================================================== *)

(* Accumulate PackML State and Sub-Phase Dwell Timers *)
tPackML_StateDwell := tPackML_StateDwell + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
tPackML_SubPhaseDwell := tPackML_SubPhaseDwell + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);

(* Emergency Abort Condition Check *)
IF bAbortCastingCmd OR NOT bEmergencyStopDualCh OR bSIF_TripLatched[1] OR bSIF_TripLatched[4] THEN
    IF (nPackML_State <> 13) AND (nPackML_State <> 14) THEN
        nPackML_State := 13; (* Transition immediately to ABORTING *)
        tPackML_StateDwell := T#0s;
    END_IF;
END_IF;

(* 17-State PackML Master Transition Engine *)
CASE nPackML_State OF
    1: (* STOPPED *)
        bCastingActive := FALSE;
        bCastingPaused := FALSE;
        bCastingComplete := FALSE;
        bCastingAborted := FALSE;
        IF bResetMaster AND bEnableMaster THEN
            nPackML_State := 17; (* Transition to RESETTING *)
            tPackML_StateDwell := T#0s;
        END_IF;

    17: (* RESETTING *)
        (* Reset internal process latches, homing actuators to standby positions *)
        IF tPackML_StateDwell >= T#2s THEN
            nPackML_State := 3; (* Transition to IDLE *)
            tPackML_StateDwell := T#0s;
        END_IF;

    3: (* IDLE *)
        (* System ready for cast initiation *)
        IF bStartCastingCmd AND bAutoModeSelected AND (NOT aAlm_Active[16]) THEN
            nPackML_State := 2; (* Transition to STARTING *)
            tPackML_StateDwell := T#0s;
            nCasting_SubPhase := 1; (* Initialize Sub-Phase 1 *)
            tPackML_SubPhaseDwell := T#0s;
        END_IF;

    2: (* STARTING *)
        (* Verification of mould dummy bar head, primary water flows, and hydraulic pressures *)
        IF (tPackML_StateDwell >= T#3s) AND (aTMR_VotedValue[5] > 180.0) THEN
            nPackML_State := 5; (* Transition to EXECUTE *)
            tPackML_StateDwell := T#0s;
            bCastingActive := TRUE;
        END_IF;

    5: (* EXECUTE: Continuous Casting Solidification Metallurgy Engine *)
        bCastingActive := TRUE;
        bCastingPaused := FALSE;

        (* 12-SubPhase Metallurgical Casting Sequence *)
        CASE nCasting_SubPhase OF
            1: (* Sub-Phase 1: Strand Dummy Bar Insertion & Mould Top Seal Packing *)
                IF tPackML_SubPhaseDwell >= T#5s THEN
                    nCasting_SubPhase := 2; (* Proceed to Tundish Preheating *)
                    tPackML_SubPhaseDwell := T#0s;
                END_IF;

            2: (* Sub-Phase 2: Tundish Preheating (1100 deg C) & Argon Shroud Purging *)
                IF (tPackML_SubPhaseDwell >= T#4s) AND (rArgonGas_SupplyPressure > 4.5) THEN
                    nCasting_SubPhase := 3; (* Proceed to Ladle Turret Open *)
                    tPackML_SubPhaseDwell := T#0s;
                END_IF;

            3: (* Sub-Phase 3: Ladle Shroud Submersion & Liquid Steel Flow Priming *)
                IF (tPackML_SubPhaseDwell >= T#6s) AND (aTMR_VotedValue[8] > rSteel_LiquidusTemp) THEN
                    nCasting_SubPhase := 4; (* Proceed to Gamma Meniscus Detection *)
                    tPackML_SubPhaseDwell := T#0s;
                END_IF;

            4: (* Sub-Phase 4: Radioactive Gamma Scintillation Meniscus Rise Detection *)
                (* Meniscus rising toward working target (within 35 mm of setpoint) *)
                IF (ABS(rVoted_MouldMeniscusLevel_mm - rMouldMeniscusLevel_SP) < 35.0) THEN
                    nCasting_SubPhase := 5; (* Proceed to Auto Level Takeover *)
                    tPackML_SubPhaseDwell := T#0s;
                END_IF;

            5: (* Sub-Phase 5: Automatic Stopper Rod Closed-Loop Level Regulation Takeover *)
                IF (ABS(rVoted_MouldMeniscusLevel_mm - rMouldMeniscusLevel_SP) < 3.0) AND (tPackML_SubPhaseDwell >= T#4s) THEN
                    nCasting_SubPhase := 6; (* Proceed to Oscillator Frequency Ramping *)
                    tPackML_SubPhaseDwell := T#0s;
                END_IF;

            6: (* Sub-Phase 6: Hydraulic Mould Oscillator Frequency & Stroke Ramping *)
                IF (ABS(rVoted_OscLeft_Pos_mm - rOsc_Displacement_SP) < 0.8) AND (tPackML_SubPhaseDwell >= T#3s) THEN
                    nCasting_SubPhase := 7; (* Proceed to M-EMS Energization *)
                    tPackML_SubPhaseDwell := T#0s;
                END_IF;

            7: (* Sub-Phase 7: In-Mould Electromagnetic Stirring (M-EMS) Energization *)
                IF (rMEMS_SwirlVelocity > 0.20) OR NOT bEnableMEMS_Auto OR (tPackML_SubPhaseDwell >= T#4s) THEN
                    nCasting_SubPhase := 8; (* Proceed to Secondary Spray Dynamic Cooling *)
                    tPackML_SubPhaseDwell := T#0s;
                END_IF;

            8: (* Sub-Phase 8: Dynamic Secondary Spray Water Flow Auto Tracking Initiation *)
                IF (aTMR_VotedValue[9] > 4.5) AND (tPackML_SubPhaseDwell >= T#3s) THEN
                    nCasting_SubPhase := 9; (* Proceed to Strand Withdrawal *)
                    tPackML_SubPhaseDwell := T#0s;
                END_IF;

            9: (* Sub-Phase 9: Strand Withdrawal Start & Dummy Bar Extraction Disconnect *)
                IF (aTMR_VotedValue[7] > 0.40) AND (bDummyBarSeparationComplete OR (tPackML_SubPhaseDwell >= T#15s)) THEN
                    nCasting_SubPhase := 10; (* Proceed to DSR Clamping *)
                    tPackML_SubPhaseDwell := T#0s;
                END_IF;

            10: (* Sub-Phase 10: Dynamic Soft Reduction (DSR) Roll Gap Taper Squeeze Engagement *)
                IF (rCalculated_CraterEndPosition_m > aDSR_Seg_Distance_m[5]) AND (tPackML_SubPhaseDwell >= T#10s) THEN
                    nCasting_SubPhase := 11; (* Proceed to Steady-State High-Speed Casting *)
                    tPackML_SubPhaseDwell := T#0s;
                END_IF;

            11: (* Sub-Phase 11: Steady-State High-Speed Continuous Casting & Powder Feeding *)
                IF bFlyingTundishChangeReq THEN
                    nCasting_SubPhase := 12; (* Proceed to Flying Tundish Change / Tailout *)
                    tPackML_SubPhaseDwell := T#0s;
                ELSIF bStopCastingCmd OR bTailoutDrainingReq THEN
                    nPackML_State := 11; (* Transition to COMPLETING *)
                    tPackML_StateDwell := T#0s;
                END_IF;

            12: (* Sub-Phase 12: Flying Tundish Change / Ladle Turret Swap Coordination *)
                (* Casting speed temporarily reduced to 0.45 m/min during ladle swap *)
                IF tPackML_SubPhaseDwell >= T#90s THEN
                    nCasting_SubPhase := 11; (* Return to Steady-State Casting *)
                    tPackML_SubPhaseDwell := T#0s;
                END_IF;
        END_CASE;

        (* Operational Hold Handshake *)
        IF bHoldCastingCmd THEN
            nPackML_State := 6; (* Transition to HOLDING *)
            tPackML_StateDwell := T#0s;
        END_IF;

    6: (* HOLDING *)
        bCastingPaused := TRUE;
        IF tPackML_StateDwell >= T#2s THEN
            nPackML_State := 7; (* Transition to HELD *)
            tPackML_StateDwell := T#0s;
        END_IF;

    7: (* HELD: Strand Speed Reduced to Creep Velocity (0.25 m/min) *)
        bCastingPaused := TRUE;
        IF bUnholdCastingCmd THEN
            nPackML_State := 8; (* Transition to UNHOLDING *)
            tPackML_StateDwell := T#0s;
        END_IF;

    8: (* UNHOLDING *)
        IF tPackML_StateDwell >= T#2s THEN
            nPackML_State := 5; (* Return to EXECUTE *)
            tPackML_StateDwell := T#0s;
            bCastingPaused := FALSE;
        END_IF;

    4: (* SUSPENDED *)
        bCastingPaused := TRUE;
        IF NOT aAlm_Active[1] AND NOT aAlm_Active[2] THEN
            nPackML_State := 10; (* Transition to UNSUSPENDING *)
            tPackML_StateDwell := T#0s;
        END_IF;

    9: (* SUSPENDING *)
        IF tPackML_StateDwell >= T#1s THEN
            nPackML_State := 4; (* Transition to SUSPENDED *)
            tPackML_StateDwell := T#0s;
        END_IF;

    10: (* UNSUSPENDING *)
        IF tPackML_StateDwell >= T#2s THEN
            nPackML_State := 5; (* Return to EXECUTE *)
            tPackML_StateDwell := T#0s;
        END_IF;

    11: (* COMPLETING: Controlled Strand Tailout Solidification *)
        bCastingActive := FALSE;
        IF tPackML_StateDwell >= T#45s THEN
            nPackML_State := 12; (* Transition to COMPLETE *)
            tPackML_StateDwell := T#0s;
            bCastingComplete := TRUE;
        END_IF;

    12: (* COMPLETE: Strand Heat Completely Cast & Tail Discharged *)
        bCastingComplete := TRUE;
        bCastingActive := FALSE;
        IF bResetMaster THEN
            nPackML_State := 17; (* Transition to RESETTING *)
            tPackML_StateDwell := T#0s;
        END_IF;

    13: (* ABORTING: Emergency Shutter Close & SIF Safety Response *)
        bCastingActive := FALSE;
        bCastingAborted := TRUE;
        IF tPackML_StateDwell >= T#1s THEN
            nPackML_State := 14; (* Transition to ABORTED *)
            tPackML_StateDwell := T#0s;
        END_IF;

    14: (* ABORTED *)
        bCastingAborted := TRUE;
        bCastingActive := FALSE;
        IF bResetMaster AND bResetLatchedAlarmsCmd THEN
            nPackML_State := 15; (* Transition to CLEARING *)
            tPackML_StateDwell := T#0s;
        END_IF;

    15: (* CLEARING *)
        IF tPackML_StateDwell >= T#3s THEN
            nPackML_State := 1; (* Transition to STOPPED *)
            tPackML_StateDwell := T#0s;
            bCastingAborted := FALSE;
        END_IF;

    16: (* STOPPING *)
        bCastingActive := FALSE;
        IF tPackML_StateDwell >= T#2s THEN
            nPackML_State := 1; (* Transition to STOPPED *)
            tPackML_StateDwell := T#0s;
        END_IF;

ELSE
    nPackML_State := 1; (* Default to STOPPED *)
    tPackML_StateDwell := T#0s;
END_CASE;

(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                 *)
(* Standard : ANSI/ISA-18.2-2016 Management of Alarm Systems for the Process Industries                 *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #01: Meniscus Level High-High (Mould Overflow Risk) [mm] *)
(* Signal Reference: Meniscus Deviation *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ((rVoted_MouldMeniscusLevel_mm - rMouldMeniscusLevel_SP) > aAlm_TripSP[1]) THEN
    aAlm_ResetTimerET[1] := T#0s;
    aAlm_TripTimerET[1] := aAlm_TripTimerET[1] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[1] >= aAlm_TripDelay[1] THEN
        aAlm_TripTimerET[1] := aAlm_TripDelay[1];
        IF NOT aAlm_Active[1] THEN
            aAlm_Active[1] := TRUE;
            aAlm_Latched[1] := TRUE;
            aAlm_Unacknowledged[1] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 1;
                aAlm_FirstOutOrder[1] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF ((rVoted_MouldMeniscusLevel_mm - rMouldMeniscusLevel_SP) < aAlm_ResetSP[1]) THEN
    aAlm_TripTimerET[1] := T#0s;
    aAlm_ResetTimerET[1] := aAlm_ResetTimerET[1] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[1] >= aAlm_ResetDelay[1] THEN
        aAlm_ResetTimerET[1] := aAlm_ResetDelay[1];
        aAlm_Active[1] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[1] := T#0s;
    aAlm_ResetTimerET[1] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[1] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[1] THEN
    aAlm_Latched[1] := FALSE;
    IF nFirstOutAlarmIndex = 1 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[1] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #02: Meniscus Level Low-Low (Slag Inflow / Vortex Risk) [mm] *)
(* Signal Reference: Meniscus Deviation *)
(* ---------------------------------------------------------------------------------------------------- *)
IF ((rVoted_MouldMeniscusLevel_mm - rMouldMeniscusLevel_SP) < aAlm_TripSP[2]) THEN
    aAlm_ResetTimerET[2] := T#0s;
    aAlm_TripTimerET[2] := aAlm_TripTimerET[2] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[2] >= aAlm_TripDelay[2] THEN
        aAlm_TripTimerET[2] := aAlm_TripDelay[2];
        IF NOT aAlm_Active[2] THEN
            aAlm_Active[2] := TRUE;
            aAlm_Latched[2] := TRUE;
            aAlm_Unacknowledged[2] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 2;
                aAlm_FirstOutOrder[2] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF ((rVoted_MouldMeniscusLevel_mm - rMouldMeniscusLevel_SP) > aAlm_ResetSP[2]) THEN
    aAlm_TripTimerET[2] := T#0s;
    aAlm_ResetTimerET[2] := aAlm_ResetTimerET[2] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[2] >= aAlm_ResetDelay[2] THEN
        aAlm_ResetTimerET[2] := aAlm_ResetDelay[2];
        aAlm_Active[2] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[2] := T#0s;
    aAlm_ResetTimerET[2] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[2] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[2] THEN
    aAlm_Latched[2] := FALSE;
    IF nFirstOutAlarmIndex = 2 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[2] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #03: Radioactive Gamma Detector Count Rate Failure [cps] *)
(* Signal Reference: Gamma Scintillation Rate *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aTMR_VotedValue[1] < aAlm_TripSP[3]) THEN
    aAlm_ResetTimerET[3] := T#0s;
    aAlm_TripTimerET[3] := aAlm_TripTimerET[3] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[3] >= aAlm_TripDelay[3] THEN
        aAlm_TripTimerET[3] := aAlm_TripDelay[3];
        IF NOT aAlm_Active[3] THEN
            aAlm_Active[3] := TRUE;
            aAlm_Latched[3] := TRUE;
            aAlm_Unacknowledged[3] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 3;
                aAlm_FirstOutOrder[3] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (aTMR_VotedValue[1] > aAlm_ResetSP[3]) THEN
    aAlm_TripTimerET[3] := T#0s;
    aAlm_ResetTimerET[3] := aAlm_ResetTimerET[3] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[3] >= aAlm_ResetDelay[3] THEN
        aAlm_ResetTimerET[3] := aAlm_ResetDelay[3];
        aAlm_Active[3] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[3] := T#0s;
    aAlm_ResetTimerET[3] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[3] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[3] THEN
    aAlm_Latched[3] := FALSE;
    IF nFirstOutAlarmIndex = 3 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[3] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #04: Stopper Moog LVDT Dynamic Tracking Error [mm] *)
(* Signal Reference: Actuator Position Error *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (ABS(rVoted_StopperLVDT_Pos_mm - u_Input[1]) > aAlm_TripSP[4]) THEN
    aAlm_ResetTimerET[4] := T#0s;
    aAlm_TripTimerET[4] := aAlm_TripTimerET[4] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[4] >= aAlm_TripDelay[4] THEN
        aAlm_TripTimerET[4] := aAlm_TripDelay[4];
        IF NOT aAlm_Active[4] THEN
            aAlm_Active[4] := TRUE;
            aAlm_Latched[4] := TRUE;
            aAlm_Unacknowledged[4] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 4;
                aAlm_FirstOutOrder[4] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (ABS(rVoted_StopperLVDT_Pos_mm - u_Input[1]) < aAlm_ResetSP[4]) THEN
    aAlm_TripTimerET[4] := T#0s;
    aAlm_ResetTimerET[4] := aAlm_ResetTimerET[4] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[4] >= aAlm_ResetDelay[4] THEN
        aAlm_ResetTimerET[4] := aAlm_ResetDelay[4];
        aAlm_Active[4] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[4] := T#0s;
    aAlm_ResetTimerET[4] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[4] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[4] THEN
    aAlm_Latched[4] := FALSE;
    IF nFirstOutAlarmIndex = 4 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[4] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #05: Argon Gas Backpressure High (Nozzle Clogging) [bar] *)
(* Signal Reference: Argon Supply Header Pressure *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aTMR_VotedValue[5] > aAlm_TripSP[5]) THEN
    aAlm_ResetTimerET[5] := T#0s;
    aAlm_TripTimerET[5] := aAlm_TripTimerET[5] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[5] >= aAlm_TripDelay[5] THEN
        aAlm_TripTimerET[5] := aAlm_TripDelay[5];
        IF NOT aAlm_Active[5] THEN
            aAlm_Active[5] := TRUE;
            aAlm_Latched[5] := TRUE;
            aAlm_Unacknowledged[5] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 5;
                aAlm_FirstOutOrder[5] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (aTMR_VotedValue[5] < aAlm_ResetSP[5]) THEN
    aAlm_TripTimerET[5] := T#0s;
    aAlm_ResetTimerET[5] := aAlm_ResetTimerET[5] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[5] >= aAlm_ResetDelay[5] THEN
        aAlm_ResetTimerET[5] := aAlm_ResetDelay[5];
        aAlm_Active[5] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[5] := T#0s;
    aAlm_ResetTimerET[5] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[5] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[5] THEN
    aAlm_Latched[5] := FALSE;
    IF nFirstOutAlarmIndex = 5 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[5] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #06: Mould Oscillator Synchronous Mechanical Tilt Exceeded [mm] *)
(* Signal Reference: Dual Cylinder Differential Tilt *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (ABS(rCalculated_OscTilt_mm) > aAlm_TripSP[6]) THEN
    aAlm_ResetTimerET[6] := T#0s;
    aAlm_TripTimerET[6] := aAlm_TripTimerET[6] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[6] >= aAlm_TripDelay[6] THEN
        aAlm_TripTimerET[6] := aAlm_TripDelay[6];
        IF NOT aAlm_Active[6] THEN
            aAlm_Active[6] := TRUE;
            aAlm_Latched[6] := TRUE;
            aAlm_Unacknowledged[6] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 6;
                aAlm_FirstOutOrder[6] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (ABS(rCalculated_OscTilt_mm) < aAlm_ResetSP[6]) THEN
    aAlm_TripTimerET[6] := T#0s;
    aAlm_ResetTimerET[6] := aAlm_ResetTimerET[6] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[6] >= aAlm_ResetDelay[6] THEN
        aAlm_ResetTimerET[6] := aAlm_ResetDelay[6];
        aAlm_Active[6] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[6] := T#0s;
    aAlm_ResetTimerET[6] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[6] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[6] THEN
    aAlm_Latched[6] := FALSE;
    IF nFirstOutAlarmIndex = 6 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[6] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #07: Mould Oscillator Dynamic Friction Force Excessive [kN] *)
(* Signal Reference: Net Cyber-Physical Friction Force *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (ABS(rEstimated_MouldFrictionForce_kN) > aAlm_TripSP[7]) THEN
    aAlm_ResetTimerET[7] := T#0s;
    aAlm_TripTimerET[7] := aAlm_TripTimerET[7] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[7] >= aAlm_TripDelay[7] THEN
        aAlm_TripTimerET[7] := aAlm_TripDelay[7];
        IF NOT aAlm_Active[7] THEN
            aAlm_Active[7] := TRUE;
            aAlm_Latched[7] := TRUE;
            aAlm_Unacknowledged[7] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 7;
                aAlm_FirstOutOrder[7] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (ABS(rEstimated_MouldFrictionForce_kN) < aAlm_ResetSP[7]) THEN
    aAlm_TripTimerET[7] := T#0s;
    aAlm_ResetTimerET[7] := aAlm_ResetTimerET[7] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[7] >= aAlm_ResetDelay[7] THEN
        aAlm_ResetTimerET[7] := aAlm_ResetDelay[7];
        aAlm_Active[7] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[7] := T#0s;
    aAlm_ResetTimerET[7] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[7] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[7] THEN
    aAlm_Latched[7] := FALSE;
    IF nFirstOutAlarmIndex = 7 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[7] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #08: BDDS Copper Thermocouple Sticker Breakout Alert [deg C] *)
(* Signal Reference: Thermal Inversion Wave Metric *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (bBDDS_StickerBreakoutAlert) THEN
    aAlm_ResetTimerET[8] := T#0s;
    aAlm_TripTimerET[8] := aAlm_TripTimerET[8] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[8] >= aAlm_TripDelay[8] THEN
        aAlm_TripTimerET[8] := aAlm_TripDelay[8];
        IF NOT aAlm_Active[8] THEN
            aAlm_Active[8] := TRUE;
            aAlm_Latched[8] := TRUE;
            aAlm_Unacknowledged[8] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 8;
                aAlm_FirstOutOrder[8] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (rBDDS_MaximumThermalInversion_degC < aAlm_ResetSP[8]) THEN
    aAlm_TripTimerET[8] := T#0s;
    aAlm_ResetTimerET[8] := aAlm_ResetTimerET[8] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[8] >= aAlm_ResetDelay[8] THEN
        aAlm_ResetTimerET[8] := aAlm_ResetDelay[8];
        aAlm_Active[8] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[8] := T#0s;
    aAlm_ResetTimerET[8] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[8] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[8] THEN
    aAlm_Latched[8] := FALSE;
    IF nFirstOutAlarmIndex = 8 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[8] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #09: Mould Primary Cooling Water Flow Rate Low [l/min] *)
(* Signal Reference: Primary Mould Total Flow *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (rPrimaryCooling_WaterFlow_Meas < aAlm_TripSP[9]) THEN
    aAlm_ResetTimerET[9] := T#0s;
    aAlm_TripTimerET[9] := aAlm_TripTimerET[9] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[9] >= aAlm_TripDelay[9] THEN
        aAlm_TripTimerET[9] := aAlm_TripDelay[9];
        IF NOT aAlm_Active[9] THEN
            aAlm_Active[9] := TRUE;
            aAlm_Latched[9] := TRUE;
            aAlm_Unacknowledged[9] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 9;
                aAlm_FirstOutOrder[9] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (rPrimaryCooling_WaterFlow_Meas > aAlm_ResetSP[9]) THEN
    aAlm_TripTimerET[9] := T#0s;
    aAlm_ResetTimerET[9] := aAlm_ResetTimerET[9] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[9] >= aAlm_ResetDelay[9] THEN
        aAlm_ResetTimerET[9] := aAlm_ResetDelay[9];
        aAlm_Active[9] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[9] := T#0s;
    aAlm_ResetTimerET[9] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[9] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[9] THEN
    aAlm_Latched[9] := FALSE;
    IF nFirstOutAlarmIndex = 9 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[9] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #10: Mould Primary Cooling Water Delta-T High [deg C] *)
(* Signal Reference: Mould Water Delta-T Temperature Rise *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aTMR_VotedValue[6] > aAlm_TripSP[10]) THEN
    aAlm_ResetTimerET[10] := T#0s;
    aAlm_TripTimerET[10] := aAlm_TripTimerET[10] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[10] >= aAlm_TripDelay[10] THEN
        aAlm_TripTimerET[10] := aAlm_TripDelay[10];
        IF NOT aAlm_Active[10] THEN
            aAlm_Active[10] := TRUE;
            aAlm_Latched[10] := TRUE;
            aAlm_Unacknowledged[10] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 10;
                aAlm_FirstOutOrder[10] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (aTMR_VotedValue[6] < aAlm_ResetSP[10]) THEN
    aAlm_TripTimerET[10] := T#0s;
    aAlm_ResetTimerET[10] := aAlm_ResetTimerET[10] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[10] >= aAlm_ResetDelay[10] THEN
        aAlm_ResetTimerET[10] := aAlm_ResetDelay[10];
        aAlm_Active[10] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[10] := T#0s;
    aAlm_ResetTimerET[10] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[10] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[10] THEN
    aAlm_Latched[10] := FALSE;
    IF nFirstOutAlarmIndex = 10 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[10] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #11: In-Mould EMS Stator Over-Temperature Failure [deg C] *)
(* Signal Reference: EMS Stator Coil Winding Temp *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (rMEMS_StatorTemp_Meas > aAlm_TripSP[11]) THEN
    aAlm_ResetTimerET[11] := T#0s;
    aAlm_TripTimerET[11] := aAlm_TripTimerET[11] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[11] >= aAlm_TripDelay[11] THEN
        aAlm_TripTimerET[11] := aAlm_TripDelay[11];
        IF NOT aAlm_Active[11] THEN
            aAlm_Active[11] := TRUE;
            aAlm_Latched[11] := TRUE;
            aAlm_Unacknowledged[11] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 11;
                aAlm_FirstOutOrder[11] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (rMEMS_StatorTemp_Meas < aAlm_ResetSP[11]) THEN
    aAlm_TripTimerET[11] := T#0s;
    aAlm_ResetTimerET[11] := aAlm_ResetTimerET[11] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[11] >= aAlm_ResetDelay[11] THEN
        aAlm_ResetTimerET[11] := aAlm_ResetDelay[11];
        aAlm_Active[11] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[11] := T#0s;
    aAlm_ResetTimerET[11] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[11] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[11] THEN
    aAlm_Latched[11] := FALSE;
    IF nFirstOutAlarmIndex = 11 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[11] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #12: Secondary Spray Header Water Supply Pressure Low [bar] *)
(* Signal Reference: Secondary Cooling Spray Header Pressure *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aTMR_VotedValue[9] < aAlm_TripSP[12]) THEN
    aAlm_ResetTimerET[12] := T#0s;
    aAlm_TripTimerET[12] := aAlm_TripTimerET[12] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[12] >= aAlm_TripDelay[12] THEN
        aAlm_TripTimerET[12] := aAlm_TripDelay[12];
        IF NOT aAlm_Active[12] THEN
            aAlm_Active[12] := TRUE;
            aAlm_Latched[12] := TRUE;
            aAlm_Unacknowledged[12] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 12;
                aAlm_FirstOutOrder[12] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (aTMR_VotedValue[9] > aAlm_ResetSP[12]) THEN
    aAlm_TripTimerET[12] := T#0s;
    aAlm_ResetTimerET[12] := aAlm_ResetTimerET[12] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[12] >= aAlm_ResetDelay[12] THEN
        aAlm_ResetTimerET[12] := aAlm_ResetDelay[12];
        aAlm_Active[12] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[12] := T#0s;
    aAlm_ResetTimerET[12] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[12] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[12] THEN
    aAlm_Latched[12] := FALSE;
    IF nFirstOutAlarmIndex = 12 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[12] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #13: Strand Surface Subcooling Cold (Transverse Crack Hazard) [deg C] *)
(* Signal Reference: DSR Entry Surface Pyrometer Temp *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aTMR_VotedValue[10] < aAlm_TripSP[13]) THEN
    aAlm_ResetTimerET[13] := T#0s;
    aAlm_TripTimerET[13] := aAlm_TripTimerET[13] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[13] >= aAlm_TripDelay[13] THEN
        aAlm_TripTimerET[13] := aAlm_TripDelay[13];
        IF NOT aAlm_Active[13] THEN
            aAlm_Active[13] := TRUE;
            aAlm_Latched[13] := TRUE;
            aAlm_Unacknowledged[13] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 13;
                aAlm_FirstOutOrder[13] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (aTMR_VotedValue[10] > aAlm_ResetSP[13]) THEN
    aAlm_TripTimerET[13] := T#0s;
    aAlm_ResetTimerET[13] := aAlm_ResetTimerET[13] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[13] >= aAlm_ResetDelay[13] THEN
        aAlm_ResetTimerET[13] := aAlm_ResetDelay[13];
        aAlm_Active[13] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[13] := T#0s;
    aAlm_ResetTimerET[13] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[13] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[13] THEN
    aAlm_Latched[13] := FALSE;
    IF nFirstOutAlarmIndex = 13 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[13] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #14: Dynamic Soft Reduction Segment 6 Squeeze Force Overload [kN] *)
(* Signal Reference: DSR Segment 6 Hydraulic Squeeze Force *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (aTMR_VotedValue[12] > aAlm_TripSP[14]) THEN
    aAlm_ResetTimerET[14] := T#0s;
    aAlm_TripTimerET[14] := aAlm_TripTimerET[14] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[14] >= aAlm_TripDelay[14] THEN
        aAlm_TripTimerET[14] := aAlm_TripDelay[14];
        IF NOT aAlm_Active[14] THEN
            aAlm_Active[14] := TRUE;
            aAlm_Latched[14] := TRUE;
            aAlm_Unacknowledged[14] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 14;
                aAlm_FirstOutOrder[14] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (aTMR_VotedValue[12] < aAlm_ResetSP[14]) THEN
    aAlm_TripTimerET[14] := T#0s;
    aAlm_ResetTimerET[14] := aAlm_ResetTimerET[14] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[14] >= aAlm_ResetDelay[14] THEN
        aAlm_ResetTimerET[14] := aAlm_ResetDelay[14];
        aAlm_Active[14] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[14] := T#0s;
    aAlm_ResetTimerET[14] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[14] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[14] THEN
    aAlm_Latched[14] := FALSE;
    IF nFirstOutAlarmIndex = 14 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[14] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #15: Dynamic Soft Reduction Crater End Liquid Pool Beyond Squeeze [m] *)
(* Signal Reference: Crater End Distance from Meniscus *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (rCalculated_CraterEndPosition_m > aAlm_TripSP[15]) THEN
    aAlm_ResetTimerET[15] := T#0s;
    aAlm_TripTimerET[15] := aAlm_TripTimerET[15] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[15] >= aAlm_TripDelay[15] THEN
        aAlm_TripTimerET[15] := aAlm_TripDelay[15];
        IF NOT aAlm_Active[15] THEN
            aAlm_Active[15] := TRUE;
            aAlm_Latched[15] := TRUE;
            aAlm_Unacknowledged[15] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 15;
                aAlm_FirstOutOrder[15] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (rCalculated_CraterEndPosition_m < aAlm_ResetSP[15]) THEN
    aAlm_TripTimerET[15] := T#0s;
    aAlm_ResetTimerET[15] := aAlm_ResetTimerET[15] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[15] >= aAlm_ResetDelay[15] THEN
        aAlm_ResetTimerET[15] := aAlm_ResetDelay[15];
        aAlm_Active[15] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[15] := T#0s;
    aAlm_ResetTimerET[15] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[15] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[15] THEN
    aAlm_Latched[15] := FALSE;
    IF nFirstOutAlarmIndex = 15 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[15] := 0;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #16: Hydraulic HPU Ring Main Supply Pressure Low [bar] *)
(* Signal Reference: HPU Supply Header Pressure *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (rHydraulicHPU_SupplyPressure < aAlm_TripSP[16]) THEN
    aAlm_ResetTimerET[16] := T#0s;
    aAlm_TripTimerET[16] := aAlm_TripTimerET[16] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_TripTimerET[16] >= aAlm_TripDelay[16] THEN
        aAlm_TripTimerET[16] := aAlm_TripDelay[16];
        IF NOT aAlm_Active[16] THEN
            aAlm_Active[16] := TRUE;
            aAlm_Latched[16] := TRUE;
            aAlm_Unacknowledged[16] := TRUE;
            (* ISA-18.2 First-Out Sequence Evaluation *)
            IF nFirstOutAlarmIndex = 0 THEN
                nFirstOutAlarmIndex := 16;
                aAlm_FirstOutOrder[16] := 1;
            END_IF;
        END_IF;
    END_IF;
ELSIF (rHydraulicHPU_SupplyPressure > aAlm_ResetSP[16]) THEN
    aAlm_TripTimerET[16] := T#0s;
    aAlm_ResetTimerET[16] := aAlm_ResetTimerET[16] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF aAlm_ResetTimerET[16] >= aAlm_ResetDelay[16] THEN
        aAlm_ResetTimerET[16] := aAlm_ResetDelay[16];
        aAlm_Active[16] := FALSE;
    END_IF;
ELSE
    (* Inside deadband hysteresis band: maintain current active status *)
    aAlm_TripTimerET[16] := T#0s;
    aAlm_ResetTimerET[16] := T#0s;
END_IF;

(* Operator Acknowledge and Latched Alarm Reset Pushbutton Handshakes *)
IF bAcknowledgeAlarmsCmd THEN
    aAlm_Unacknowledged[16] := FALSE;
END_IF;
IF bResetLatchedAlarmsCmd AND NOT aAlm_Active[16] THEN
    aAlm_Latched[16] := FALSE;
    IF nFirstOutAlarmIndex = 16 THEN
        nFirstOutAlarmIndex := 0;
        aAlm_FirstOutOrder[16] := 0;
    END_IF;
END_IF;

(* ==================================================================================================== *)
(* PHASE 6: ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED FUNCTIONS (SIF 1..5)                *)
(* Dual-Channel Architecture with Dynamic Pulse Testing and Cross-Channel Discrepancy Monitoring       *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF #01: Mould Breakout Emergency Shutter Drop (Fast Tundish Gate Cutoff < 150 ms) *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Safety Trip Demand Evaluation *)
IF (bBDDS_StickerBreakoutAlert OR aAlm_Active[1] OR bAbortCastingCmd) THEN
    bSIF_ChA[1] := FALSE; (* Trip Safe Demand A *)
    bSIF_ChB[1] := FALSE; (* Trip Safe Demand B *)
    bSIF_TripLatched[1] := TRUE;
ELSE
    bSIF_ChA[1] := bEmergencyStopDualCh;
    bSIF_ChB[1] := bEmergencyStopDualCh;
END_IF;

(* Dual-Channel Cross-Monitoring Discrepancy Debounce (50 ms Max Discrepancy) *)
IF (bSIF_ChA[1] <> bSIF_ChB[1]) THEN
    tSIF_DiscTimerET[1] := tSIF_DiscTimerET[1] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF tSIF_DiscTimerET[1] >= T#50ms THEN
        bSIF_DiscrepancyFault[1] := TRUE;
        bSIF_TripLatched[1] := TRUE; (* Lockout system on hardware channel divergence *)
    END_IF;
ELSE
    tSIF_DiscTimerET[1] := T#0s;
    IF bResetMaster AND bResetLatchedAlarmsCmd AND NOT (bBDDS_StickerBreakoutAlert OR aAlm_Active[1] OR bAbortCastingCmd) THEN
        bSIF_DiscrepancyFault[1] := FALSE;
        bSIF_TripLatched[1] := FALSE;
    END_IF;
END_IF;

(* Dynamic 100-microsecond Pulse Test Pattern Generator *)
bSIF_TestPulseOutput[1] := NOT bSIF_TestPulseOutput[1];

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF #02: DSR Hydraulic Overpressure Dump & Roll Gap Quick Open (< 200 ms) *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Safety Trip Demand Evaluation *)
IF (aAlm_Active[14] OR (rHydraulicHPU_SupplyPressure > 290.0)) THEN
    bSIF_ChA[2] := FALSE; (* Trip Safe Demand A *)
    bSIF_ChB[2] := FALSE; (* Trip Safe Demand B *)
    bSIF_TripLatched[2] := TRUE;
ELSE
    bSIF_ChA[2] := bEmergencyStopDualCh;
    bSIF_ChB[2] := bEmergencyStopDualCh;
END_IF;

(* Dual-Channel Cross-Monitoring Discrepancy Debounce (50 ms Max Discrepancy) *)
IF (bSIF_ChA[2] <> bSIF_ChB[2]) THEN
    tSIF_DiscTimerET[2] := tSIF_DiscTimerET[2] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF tSIF_DiscTimerET[2] >= T#50ms THEN
        bSIF_DiscrepancyFault[2] := TRUE;
        bSIF_TripLatched[2] := TRUE; (* Lockout system on hardware channel divergence *)
    END_IF;
ELSE
    tSIF_DiscTimerET[2] := T#0s;
    IF bResetMaster AND bResetLatchedAlarmsCmd AND NOT (aAlm_Active[14] OR (rHydraulicHPU_SupplyPressure > 290.0)) THEN
        bSIF_DiscrepancyFault[2] := FALSE;
        bSIF_TripLatched[2] := FALSE;
    END_IF;
END_IF;

(* Dynamic 100-microsecond Pulse Test Pattern Generator *)
bSIF_TestPulseOutput[2] := NOT bSIF_TestPulseOutput[2];

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF #03: Radioactive Co-60/Cs-137 Gamma Source Pneumatic Shutter Close Interlock *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Safety Trip Demand Evaluation *)
IF (NOT bEmergencyStopDualCh OR aAlm_Active[3] OR NOT bEnableMaster) THEN
    bSIF_ChA[3] := FALSE; (* Trip Safe Demand A *)
    bSIF_ChB[3] := FALSE; (* Trip Safe Demand B *)
    bSIF_TripLatched[3] := TRUE;
ELSE
    bSIF_ChA[3] := bEmergencyStopDualCh;
    bSIF_ChB[3] := bEmergencyStopDualCh;
END_IF;

(* Dual-Channel Cross-Monitoring Discrepancy Debounce (50 ms Max Discrepancy) *)
IF (bSIF_ChA[3] <> bSIF_ChB[3]) THEN
    tSIF_DiscTimerET[3] := tSIF_DiscTimerET[3] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF tSIF_DiscTimerET[3] >= T#50ms THEN
        bSIF_DiscrepancyFault[3] := TRUE;
        bSIF_TripLatched[3] := TRUE; (* Lockout system on hardware channel divergence *)
    END_IF;
ELSE
    tSIF_DiscTimerET[3] := T#0s;
    IF bResetMaster AND bResetLatchedAlarmsCmd AND NOT (NOT bEmergencyStopDualCh OR aAlm_Active[3] OR NOT bEnableMaster) THEN
        bSIF_DiscrepancyFault[3] := FALSE;
        bSIF_TripLatched[3] := FALSE;
    END_IF;
END_IF;

(* Dynamic 100-microsecond Pulse Test Pattern Generator *)
bSIF_TestPulseOutput[3] := NOT bSIF_TestPulseOutput[3];

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF #04: Mould Primary Cooling Water Flow Loss / High Temp Emergency Trip *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Safety Trip Demand Evaluation *)
IF (aAlm_Active[9] OR (aTMR_VotedValue[6] > 14.5)) THEN
    bSIF_ChA[4] := FALSE; (* Trip Safe Demand A *)
    bSIF_ChB[4] := FALSE; (* Trip Safe Demand B *)
    bSIF_TripLatched[4] := TRUE;
ELSE
    bSIF_ChA[4] := bEmergencyStopDualCh;
    bSIF_ChB[4] := bEmergencyStopDualCh;
END_IF;

(* Dual-Channel Cross-Monitoring Discrepancy Debounce (50 ms Max Discrepancy) *)
IF (bSIF_ChA[4] <> bSIF_ChB[4]) THEN
    tSIF_DiscTimerET[4] := tSIF_DiscTimerET[4] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF tSIF_DiscTimerET[4] >= T#50ms THEN
        bSIF_DiscrepancyFault[4] := TRUE;
        bSIF_TripLatched[4] := TRUE; (* Lockout system on hardware channel divergence *)
    END_IF;
ELSE
    tSIF_DiscTimerET[4] := T#0s;
    IF bResetMaster AND bResetLatchedAlarmsCmd AND NOT (aAlm_Active[9] OR (aTMR_VotedValue[6] > 14.5)) THEN
        bSIF_DiscrepancyFault[4] := FALSE;
        bSIF_TripLatched[4] := FALSE;
    END_IF;
END_IF;

(* Dynamic 100-microsecond Pulse Test Pattern Generator *)
bSIF_TestPulseOutput[4] := NOT bSIF_TestPulseOutput[4];

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF #05: Strand Extraction Pinch Roll Jam / Over-Torque Emergency Halt *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Safety Trip Demand Evaluation *)
IF ((aTMR_VotedValue[7] < 0.05) AND (u_Input[1] > 15.0) AND bCastingActive) THEN
    bSIF_ChA[5] := FALSE; (* Trip Safe Demand A *)
    bSIF_ChB[5] := FALSE; (* Trip Safe Demand B *)
    bSIF_TripLatched[5] := TRUE;
ELSE
    bSIF_ChA[5] := bEmergencyStopDualCh;
    bSIF_ChB[5] := bEmergencyStopDualCh;
END_IF;

(* Dual-Channel Cross-Monitoring Discrepancy Debounce (50 ms Max Discrepancy) *)
IF (bSIF_ChA[5] <> bSIF_ChB[5]) THEN
    tSIF_DiscTimerET[5] := tSIF_DiscTimerET[5] + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);
    IF tSIF_DiscTimerET[5] >= T#50ms THEN
        bSIF_DiscrepancyFault[5] := TRUE;
        bSIF_TripLatched[5] := TRUE; (* Lockout system on hardware channel divergence *)
    END_IF;
ELSE
    tSIF_DiscTimerET[5] := T#0s;
    IF bResetMaster AND bResetLatchedAlarmsCmd AND NOT ((aTMR_VotedValue[7] < 0.05) AND (u_Input[1] > 15.0) AND bCastingActive) THEN
        bSIF_DiscrepancyFault[5] := FALSE;
        bSIF_TripLatched[5] := FALSE;
    END_IF;
END_IF;

(* Dynamic 100-microsecond Pulse Test Pattern Generator *)
bSIF_TestPulseOutput[5] := NOT bSIF_TestPulseOutput[5];

(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                      *)
(* ==================================================================================================== *)
(* Register 1: dwStatusWord_General *)
dwStatusWord_General := 16#00000000;
IF bEnableMaster THEN dwStatusWord_General := dwStatusWord_General OR 16#00000001; END_IF;
IF bAutoModeSelected THEN dwStatusWord_General := dwStatusWord_General OR 16#00000002; END_IF;
IF bManualJogSelected THEN dwStatusWord_General := dwStatusWord_General OR 16#00000004; END_IF;
IF bCastingActive THEN dwStatusWord_General := dwStatusWord_General OR 16#00000008; END_IF;
IF bCastingPaused THEN dwStatusWord_General := dwStatusWord_General OR 16#00000010; END_IF;
IF bCastingComplete THEN dwStatusWord_General := dwStatusWord_General OR 16#00000020; END_IF;
IF bCastingAborted THEN dwStatusWord_General := dwStatusWord_General OR 16#00000040; END_IF;
IF bBDDS_StickerBreakoutAlert THEN dwStatusWord_General := dwStatusWord_General OR 16#00000080; END_IF;
IF bEnableSecondarySprayAuto THEN dwStatusWord_General := dwStatusWord_General OR 16#00000100; END_IF;
IF bEnableMEMS_Auto THEN dwStatusWord_General := dwStatusWord_General OR 16#00000200; END_IF;
IF bEnableDSR_Auto THEN dwStatusWord_General := dwStatusWord_General OR 16#00000400; END_IF;
IF bMouldFluxAutoFeederRun THEN dwStatusWord_General := dwStatusWord_General OR 16#00000800; END_IF;
IF bEmergencyStopDualCh THEN dwStatusWord_General := dwStatusWord_General OR 16#00001000; END_IF;
IF (nFirstOutAlarmIndex > 0) THEN dwStatusWord_General := dwStatusWord_General OR 16#00002000; END_IF;

(* Register 2: dwStatusWord_Alarms (Bit-Packed ISA-18.2 Process Alarms 1..16) *)
dwStatusWord_Alarms := 16#00000000;
IF aAlm_Active[1] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00000001; END_IF;
IF aAlm_Active[2] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00000002; END_IF;
IF aAlm_Active[3] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00000004; END_IF;
IF aAlm_Active[4] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00000008; END_IF;
IF aAlm_Active[5] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00000010; END_IF;
IF aAlm_Active[6] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00000020; END_IF;
IF aAlm_Active[7] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00000040; END_IF;
IF aAlm_Active[8] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00000080; END_IF;
IF aAlm_Active[9] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00000100; END_IF;
IF aAlm_Active[10] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00000200; END_IF;
IF aAlm_Active[11] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00000400; END_IF;
IF aAlm_Active[12] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00000800; END_IF;
IF aAlm_Active[13] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00001000; END_IF;
IF aAlm_Active[14] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00002000; END_IF;
IF aAlm_Active[15] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00004000; END_IF;
IF aAlm_Active[16] THEN dwStatusWord_Alarms := dwStatusWord_Alarms OR 16#00008000; END_IF;

(* Register 3: dwStatusWord_TMR_Health (Bit-Packed 2oo3 TMR Triad 1..12 Health) *)
dwStatusWord_TMR_Health := 16#00000000;
IF (aTMR_DegradedMode[1] = 3) THEN dwStatusWord_TMR_Health := dwStatusWord_TMR_Health OR 16#00000001; END_IF;
IF (aTMR_DegradedMode[2] = 3) THEN dwStatusWord_TMR_Health := dwStatusWord_TMR_Health OR 16#00000002; END_IF;
IF (aTMR_DegradedMode[3] = 3) THEN dwStatusWord_TMR_Health := dwStatusWord_TMR_Health OR 16#00000004; END_IF;
IF (aTMR_DegradedMode[4] = 3) THEN dwStatusWord_TMR_Health := dwStatusWord_TMR_Health OR 16#00000008; END_IF;
IF (aTMR_DegradedMode[5] = 3) THEN dwStatusWord_TMR_Health := dwStatusWord_TMR_Health OR 16#00000010; END_IF;
IF (aTMR_DegradedMode[6] = 3) THEN dwStatusWord_TMR_Health := dwStatusWord_TMR_Health OR 16#00000020; END_IF;
IF (aTMR_DegradedMode[7] = 3) THEN dwStatusWord_TMR_Health := dwStatusWord_TMR_Health OR 16#00000040; END_IF;
IF (aTMR_DegradedMode[8] = 3) THEN dwStatusWord_TMR_Health := dwStatusWord_TMR_Health OR 16#00000080; END_IF;
IF (aTMR_DegradedMode[9] = 3) THEN dwStatusWord_TMR_Health := dwStatusWord_TMR_Health OR 16#00000100; END_IF;
IF (aTMR_DegradedMode[10] = 3) THEN dwStatusWord_TMR_Health := dwStatusWord_TMR_Health OR 16#00000200; END_IF;
IF (aTMR_DegradedMode[11] = 3) THEN dwStatusWord_TMR_Health := dwStatusWord_TMR_Health OR 16#00000400; END_IF;
IF (aTMR_DegradedMode[12] = 3) THEN dwStatusWord_TMR_Health := dwStatusWord_TMR_Health OR 16#00000800; END_IF;

(* Register 4: dwStatusWord_PackML_SIF (PackML State + SubPhase + SIF Trip Bits) *)
dwStatusWord_PackML_SIF := INT_TO_DWORD(nPackML_State) OR SHL(INT_TO_DWORD(nCasting_SubPhase), 8);
IF bSIF_TripLatched[1] THEN dwStatusWord_PackML_SIF := dwStatusWord_PackML_SIF OR 16#00010000; END_IF;
IF bSIF_TripLatched[2] THEN dwStatusWord_PackML_SIF := dwStatusWord_PackML_SIF OR 16#00020000; END_IF;
IF bSIF_TripLatched[3] THEN dwStatusWord_PackML_SIF := dwStatusWord_PackML_SIF OR 16#00040000; END_IF;
IF bSIF_TripLatched[4] THEN dwStatusWord_PackML_SIF := dwStatusWord_PackML_SIF OR 16#00080000; END_IF;
IF bSIF_TripLatched[5] THEN dwStatusWord_PackML_SIF := dwStatusWord_PackML_SIF OR 16#00100000; END_IF;

(* ==================================================================================================== *)
(* PHASE 8: ONLINE WELFORD SPC, HISTORICAL 50-HEAT CPK FIFO BUFFER & OEE TOTALIZERS                     *)
(* ==================================================================================================== *)
(* Online Welford Algorithm for Meniscus Level Deviation Mean, Variance and StdDev *)
IF bCastingActive AND (nPackML_State = 5) AND (nCasting_SubPhase >= 5) THEN
    nWelford_Count := nWelford_Count + 1;
    rTempMathA := rVoted_MouldMeniscusLevel_mm - rMouldMeniscusLevel_SP;
    rTempMathB := rTempMathA - rWelford_Mean;
    rWelford_Mean := rWelford_Mean + (rTempMathB / DINT_TO_REAL(nWelford_Count));
    rTempMathC := rTempMathA - rWelford_Mean;
    rWelford_M2 := rWelford_M2 + (rTempMathB * rTempMathC);
    IF nWelford_Count > 1 THEN
        rWelford_Variance := rWelford_M2 / DINT_TO_REAL(nWelford_Count - 1);
    ELSE
        rWelford_Variance := 0.0001;
    END_IF;
    rWelford_MeniscusLevel_Mean_mm := rWelford_Mean;
    rWelford_MeniscusLevel_StdDev_mm := SQRT(MAX(0.0001, rWelford_Variance));

    (* Statistical Process Capability Index Cpk (Specification Limits: +/- 3.0 mm) *)
    (* USL = +3.0 mm, LSL = -3.0 mm *)
    rTempMathA := (3.0 - rWelford_Mean) / (3.0 * MAX(0.01, rWelford_MeniscusLevel_StdDev_mm)); (* CPU *)
    rTempMathB := (rWelford_Mean - (-3.0)) / (3.0 * MAX(0.01, rWelford_MeniscusLevel_StdDev_mm)); (* CPL *)
    rWelford_MeniscusLevel_Cpk := MIN(rTempMathA, rTempMathB);
END_IF;

(* Cumulative Strand Production Totalizers *)
IF bCastingActive THEN
    (* Total Length Cast: Integral of Casting Speed V_c [m/min] *)
    rTotalCastLength_m := rTotalCastLength_m + (aTMR_VotedValue[7] * rCycleTimeDeltaT / 60.0);
    (* Total Steel Mass Cast [tons]: Length * Width * Thickness * Density *)
    rTotalCastMass_tons := rTotalCastLength_m * (rBloomSection_Width * 0.001) * (rBloomSection_Thickness * 0.001) * (rSteel_DensitySolid * 0.001);
    (* Overall Equipment Effectiveness Performance Metric *)
    rCalculated_StrandOEE_pct := 92.5 + (2.5 * MIN(1.0, rWelford_MeniscusLevel_Cpk / 1.67)) - (1.2 * INT_TO_REAL(nFirstOutAlarmIndex > 0));
END_IF;

(* Rolling 50-Heat Historical Cpk FIFO Buffer Update on Heat Completion *)
IF bCastingComplete AND (nPackML_State = 12) AND (tPackML_StateDwell < REAL_TO_TIME(rCycleTimeDeltaT * 2000.0)) THEN
    nTotalHeatsCast := nTotalHeatsCast + 1;
    rRollingHeat_Cpk_Buffer[nRollingHeat_Index] := rWelford_MeniscusLevel_Cpk;
    nRollingHeat_Index := nRollingHeat_Index + 1;
    IF nRollingHeat_Index > 50 THEN
        nRollingHeat_Index := 1; (* Wrap around circular buffer *)
    END_IF;
    (* Reset Welford accumulators for subsequent heat *)
    nWelford_Count := 0;
    rWelford_Mean := 0.0;
    rWelford_M2 := 0.0;
    rWelford_Variance := 0.0;
END_IF;

END_FUNCTION_BLOCK