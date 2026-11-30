"""
scratch/waferclean/waferclean_p1_vars.py
Generates Phase 1: Header, VAR_INPUT, VAR_OUTPUT, VAR declarations, and
Phase 1 cold start parameterization for FB_Semiconductor_300mmWafer_SingleWaferMegasonicClean.
Ensures > 350 typed variables with explicit bracketed engineering units.
"""

def generate_phase1_vars() -> str:
    lines = []
    
    # 1. Function Block Declaration & Header
    lines.append("FUNCTION_BLOCK FB_Semiconductor_300mmWafer_SingleWaferMegasonicClean")
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - ADVANCED SEMICONDUCTOR SYNTHETIC DATASET")
    lines.append("  DOMAIN: ELECTRONICS & SEMICONDUCTOR MANUFACTURING (300 mm FRONT-END WET PROCESSING)")
    lines.append("  ASSET: AUTOMATED 300 mm SINGLE-WAFER CHEMICAL WET CLEANING & MEGASONIC PREPARATION CHAMBER")
    lines.append("  SUB-SYSTEMS:")
    lines.append("    1. MAGNETIC LEVITATION HIGH-SPEED SPINDLE CHUCK (0 TO 4,500 [rpm], +/- 0.5 [rpm] STABILITY)")
    lines.append("    2. DUAL-FREQUENCY MEGASONIC TRANSDUCER (0.9 [MHz] / 2.0 [MHz], CAVITATION STREAMING CONTROL)")
    lines.append("    3. MULTI-CHEMICAL DISPENSE SWING ARMS (SC1, SC2, DHF 1:100, UPW, DIO3 OZONATED WATER)")
    lines.append("    4. VON KARMAN BOUNDARY LAYER LIQUID FILM OBSERVER & MARANGONI SURFACE TENSION DRYING")
    lines.append("    5. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8, 2 UNROLLED PGD ITERATIONS)")
    lines.append("    6. MULTI-CHANNEL 2oo3 TMR SENSOR REDUNDANCY WITH BUMPLESS DEGRADATION (7 SENSOR TRIADS)")
    lines.append("    7. DETERMINISTIC 17-STAGE PACKML FSM WITH 12 UNROLLED WAFER PROCESSING SEQUENCES")
    lines.append("    8. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX (HH, H, L, LL WITH HYSTERESIS)")
    lines.append("    9. ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED FUNCTIONS (SIF)")
    lines.append("   10. 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, REAL-TIME SPC Cpk & CIRCULAR QUALITY LOG")
    lines.append("=========================================================================================")
    lines.append("*)")
    lines.append("")
    
    # 2. VAR_INPUT
    lines.append("VAR_INPUT")
    lines.append("    (* --- SYSTEM EXECUTION COMMANDS & PROCESS PERMISSIVES --- *)")
    lines.append("    bMasterEnable                 : BOOL;        (* Chamber master execution enable command [1=Enable, 0=Inhibit] *)")
    lines.append("    bMasterReset                  : BOOL;        (* System global fault and alarm acknowledge reset [pulse] *)")
    lines.append("    bAutoModeSelected             : BOOL;        (* Operating mode selection [1=Automated Wet Clean, 0=Manual Service] *)")
    lines.append("    bRecipeStartCommand           : BOOL;        (* MES or EFEM trigger to start 300 mm wafer cleaning recipe [pulse] *)")
    lines.append("    bRecipeAbortCommand           : BOOL;        (* Immediate recipe abort command [pulse] *)")
    lines.append("    bEmergencyStopChannelA        : BOOL;        (* Dual-channel hardware E-stop loop Channel A [0=Tripped, 1=Healthy] *)")
    lines.append("    bEmergencyStopChannelB        : BOOL;        (* Dual-channel hardware E-stop loop Channel B [0=Tripped, 1=Healthy] *)")
    lines.append("    bChamberDoorClosedChA         : BOOL;        (* Dual-channel chamber door safety interlock Ch A [0=Open, 1=Closed] *)")
    lines.append("    bChamberDoorClosedChB         : BOOL;        (* Dual-channel chamber door safety interlock Ch B [0=Open, 1=Closed] *)")
    lines.append("    bEFEM_RobotWaferPresent       : BOOL;        (* EFEM dual-arm atmospheric transfer robot wafer present [1=Present] *)")
    lines.append("    bChuckVacuumGripPermissive    : BOOL;        (* Spindle chuck vacuum / Bernoulli grip safety permissive [1=Ready] *)")
    lines.append("    bExhaustScrubberDuctHealthy   : BOOL;        (* Toxic acid & ozone scrubbed exhaust ventilation healthy [1=Normal] *)")
    lines.append("    bUltraPureWaterSupplyPerm     : BOOL;        (* Deaerated UPW main manifold supply pressure permissive [1=Healthy] *)")
    lines.append("    bChemicalSupplySupplyPerm     : BOOL;        (* Chemical delivery cabinet supply pressure permissive [1=Healthy] *)")
    lines.append("    bOzoneGeneratorHealthyPerm    : BOOL;        (* Dissolved ozone generator ready and interlocked [1=Healthy] *)")
    lines.append("    bNitrogenPurgeSupplyPerm      : BOOL;        (* High-purity N2 drying curtain line pressure permissive [1=Healthy] *)")
    lines.append("    bIPASupplyPermissive          : BOOL;        (* Ultra-pure isopropyl alcohol vapor cabinet permissive [1=Healthy] *)")
    lines.append("")
    
    lines.append("    (* --- SENSOR TRIAD 1: MAG-LEV CHUCK SPINDLE SPEED OPTICAL RESOLVERS (2oo3 TMR) [rpm] --- *)")
    lines.append("    rChuckSpeed_ChA               : REAL;        (* Mag-lev high-speed spindle optical encoder resolver Ch A [rpm] *)")
    lines.append("    rChuckSpeed_ChB               : REAL;        (* Mag-lev high-speed spindle optical encoder resolver Ch B [rpm] *)")
    lines.append("    rChuckSpeed_ChC               : REAL;        (* Mag-lev high-speed spindle optical encoder resolver Ch C [rpm] *)")
    lines.append("    bChuckSpeedSensorFault_ChA    : BOOL;        (* Spindle optical resolver hardware diagnostic fault Ch A [1=Fault] *)")
    lines.append("    bChuckSpeedSensorFault_ChB    : BOOL;        (* Spindle optical resolver hardware diagnostic fault Ch B [1=Fault] *)")
    lines.append("    bChuckSpeedSensorFault_ChC    : BOOL;        (* Spindle optical resolver hardware diagnostic fault Ch C [1=Fault] *)")
    lines.append("")
    
    lines.append("    (* --- SENSOR TRIAD 2: WAFER SURFACE INFRARED PYROMETERS (2oo3 TMR) [deg C] --- *)")
    lines.append("    rWaferPyrometerTemp_ChA       : REAL;        (* Fast response wafer surface IR optical pyrometer Ch A [deg C] *)")
    lines.append("    rWaferPyrometerTemp_ChB       : REAL;        (* Fast response wafer surface IR optical pyrometer Ch B [deg C] *)")
    lines.append("    rWaferPyrometerTemp_ChC       : REAL;        (* Fast response wafer surface IR optical pyrometer Ch C [deg C] *)")
    lines.append("    rPyrometerOpticalSignal_ChA   : REAL;        (* Wafer IR pyrometer lens transmission optical signal Ch A [%] *)")
    lines.append("    rPyrometerOpticalSignal_ChB   : REAL;        (* Wafer IR pyrometer lens transmission optical signal Ch B [%] *)")
    lines.append("    rPyrometerOpticalSignal_ChC   : REAL;        (* Wafer IR pyrometer lens transmission optical signal Ch C [%] *)")
    lines.append("")
    
    lines.append("    (* --- SENSOR TRIAD 3: MEGASONIC RF FORWARD POWER DIRECTIONAL COUPLERS (2oo3 TMR) [W] --- *)")
    lines.append("    rMegasonic_ForwardPower_ChA   : REAL;        (* Megasonic RF generator forward power directional coupler Ch A [W] *)")
    lines.append("    rMegasonic_ForwardPower_ChB   : REAL;        (* Megasonic RF generator forward power directional coupler Ch B [W] *)")
    lines.append("    rMegasonic_ForwardPower_ChC   : REAL;        (* Megasonic RF generator forward power directional coupler Ch C [W] *)")
    lines.append("    bMegasonic_RF_CouplerFault_ChA: BOOL;        (* RF forward power directional coupler diagnostic fault Ch A [1=Fault] *)")
    lines.append("    bMegasonic_RF_CouplerFault_ChB: BOOL;        (* RF forward power directional coupler diagnostic fault Ch B [1=Fault] *)")
    lines.append("    bMegasonic_RF_CouplerFault_ChC: BOOL;        (* RF forward power directional coupler diagnostic fault Ch C [1=Fault] *)")
    lines.append("")
    
    lines.append("    (* --- SENSOR TRIAD 4: MEGASONIC RF REFLECTED POWER DIRECTIONAL COUPLERS (2oo3 TMR) [W] --- *)")
    lines.append("    rMegasonic_ReflectedPower_ChA : REAL;        (* Megasonic RF matching network reflected power coupler Ch A [W] *)")
    lines.append("    rMegasonic_ReflectedPower_ChB : REAL;        (* Megasonic RF matching network reflected power coupler Ch B [W] *)")
    lines.append("    rMegasonic_ReflectedPower_ChC : REAL;        (* Megasonic RF matching network reflected power coupler Ch C [W] *)")
    lines.append("    rMegasonic_MatchingPhase_deg  : REAL;        (* Auto-tuning impedance matching network phase angle [deg] *)")
    lines.append("")
    
    lines.append("    (* --- SENSOR TRIAD 5: CHEMICAL LINE TURBINE FLOWMETERS (2oo3 TMR) [ml/min] --- *)")
    lines.append("    rChemical_SC1_Flow_ChA        : REAL;        (* SC1 ammonium hydroxide / peroxide manifold flowmeter Ch A [ml/min] *)")
    lines.append("    rChemical_SC1_Flow_ChB        : REAL;        (* SC1 ammonium hydroxide / peroxide manifold flowmeter Ch B [ml/min] *)")
    lines.append("    rChemical_SC1_Flow_ChC        : REAL;        (* SC1 ammonium hydroxide / peroxide manifold flowmeter Ch C [ml/min] *)")
    lines.append("    rChemical_DHF_Flow_ChA        : REAL;        (* DHF dilute hydrofluoric acid 1:100 flowmeter Ch A [ml/min] *)")
    lines.append("    rChemical_DHF_Flow_ChB        : REAL;        (* DHF dilute hydrofluoric acid 1:100 flowmeter Ch B [ml/min] *)")
    lines.append("    rChemical_DHF_Flow_ChC        : REAL;        (* DHF dilute hydrofluoric acid 1:100 flowmeter Ch C [ml/min] *)")
    lines.append("    rChemical_UPW_Flow_ChA        : REAL;        (* Ultra-pure deaerated water high-speed rinse flowmeter Ch A [ml/min] *)")
    lines.append("    rChemical_UPW_Flow_ChB        : REAL;        (* Ultra-pure deaerated water high-speed rinse flowmeter Ch B [ml/min] *)")
    lines.append("    rChemical_UPW_Flow_ChC        : REAL;        (* Ultra-pure deaerated water high-speed rinse flowmeter Ch C [ml/min] *)")
    lines.append("    rChemical_DIO3_Flow_ChA       : REAL;        (* Dissolved ozonated DI water chemical flowmeter Ch A [ml/min] *)")
    lines.append("    rChemical_DIO3_Flow_ChB       : REAL;        (* Dissolved ozonated DI water chemical flowmeter Ch B [ml/min] *)")
    lines.append("    rChemical_DIO3_Flow_ChC       : REAL;        (* Dissolved ozonated DI water chemical flowmeter Ch C [ml/min] *)")
    lines.append("")
    
    lines.append("    (* --- SENSOR TRIAD 6: EXHAUST DUCT VOLATILE OZONE GAS ELECTROCHEMICAL SENSORS (2oo3 TMR) [ppm] --- *)")
    lines.append("    rExhaust_OzoneGas_ChA         : REAL;        (* Chamber exhaust scrubbed duct ozone gas detector Ch A [ppm] *)")
    lines.append("    rExhaust_OzoneGas_ChB         : REAL;        (* Chamber exhaust scrubbed duct ozone gas detector Ch B [ppm] *)")
    lines.append("    rExhaust_OzoneGas_ChC         : REAL;        (* Chamber exhaust scrubbed duct ozone gas detector Ch C [ppm] *)")
    lines.append("    bExhaust_OzoneSensorFault_ChA : BOOL;        (* Ozone electrochemical cell electrolyte depletion fault Ch A [1=Fault] *)")
    lines.append("    bExhaust_OzoneSensorFault_ChB : BOOL;        (* Ozone electrochemical cell electrolyte depletion fault Ch B [1=Fault] *)")
    lines.append("    bExhaust_OzoneSensorFault_ChC : BOOL;        (* Ozone electrochemical cell electrolyte depletion fault Ch C [1=Fault] *)")
    lines.append("")
    
    lines.append("    (* --- SENSOR TRIAD 7: CHAMBER STATIC PRESSURE & VENTILATION VACUUM SENSORS (2oo3 TMR) [mbar] --- *)")
    lines.append("    rChamber_StaticPress_ChA      : REAL;        (* Chamber sealed process bowl differential pressure Ch A [mbar] *)")
    lines.append("    rChamber_StaticPress_ChB      : REAL;        (* Chamber sealed process bowl differential pressure Ch B [mbar] *)")
    lines.append("    rChamber_StaticPress_ChC      : REAL;        (* Chamber sealed process bowl differential pressure Ch C [mbar] *)")
    lines.append("    rExhaustDuct_DiffPress_mbar   : REAL;        (* Exhaust scrubber duct differential draft pressure [mbar] *)")
    lines.append("")
    
    lines.append("    (* --- SENSOR TRIAD 8: MEGASONIC PIEZO TRANSDUCER PT100 RTD TEMPERATURE SENSORS (2oo3 TMR) [deg C] --- *)")
    lines.append("    rPiezoTransducer_Temp_ChA     : REAL;        (* Megasonic lead-zirconate-titanate PZT crystal RTD Ch A [deg C] *)")
    lines.append("    rPiezoTransducer_Temp_ChB     : REAL;        (* Megasonic lead-zirconate-titanate PZT crystal RTD Ch B [deg C] *)")
    lines.append("    rPiezoTransducer_Temp_ChC     : REAL;        (* Megasonic lead-zirconate-titanate PZT crystal RTD Ch C [deg C] *)")
    lines.append("    bPiezoTransducer_Burnout_ChA  : BOOL;        (* Megasonic PZT RTD sensor open circuit burnout Ch A [1=Alarm] *)")
    lines.append("    bPiezoTransducer_Burnout_ChB  : BOOL;        (* Megasonic PZT RTD sensor open circuit burnout Ch B [1=Alarm] *)")
    lines.append("    bPiezoTransducer_Burnout_ChC  : BOOL;        (* Megasonic PZT RTD sensor open circuit burnout Ch C [1=Alarm] *)")
    lines.append("")
    
    lines.append("    (* --- SENSOR TRIAD 9: EXHAUST TOXIC ACID HF VAPOR SENSORS (2oo3 TMR) [ppm] --- *)")
    lines.append("    rExhaust_AcidVapor_ChA        : REAL;        (* Exhaust plenum hydrofluoric acid vapor monitor Ch A [ppm] *)")
    lines.append("    rExhaust_AcidVapor_ChB        : REAL;        (* Exhaust plenum hydrofluoric acid vapor monitor Ch B [ppm] *)")
    lines.append("    rExhaust_AcidVapor_ChC        : REAL;        (* Exhaust plenum hydrofluoric acid vapor monitor Ch C [ppm] *)")
    lines.append("")
    
    lines.append("    (* --- SPINDLE & DISPENSE SWING ARM KINEMATIC ENCODER FEEDBACKS --- *)")
    lines.append("    rChuck_RadialVibration_um     : REAL;        (* Mag-lev active magnetic bearing radial displacement [um] *)")
    lines.append("    rChuck_AxialLevitation_um     : REAL;        (* Mag-lev active magnetic bearing axial levitation gap [um] *)")
    lines.append("    rChuck_MotorCurrent_A         : REAL;        (* Spindle synchronous brushless drive winding current [A] *)")
    lines.append("    rArm1_ActualPosition_mm       : REAL;        (* Chemical Swing Arm 1 (SC1/DIO3) radial position scale [mm] *)")
    lines.append("    rArm1_ActualVelocity_mm_s     : REAL;        (* Chemical Swing Arm 1 radial scanning velocity [mm/s] *)")
    lines.append("    rArm2_ActualPosition_mm       : REAL;        (* Chemical Swing Arm 2 (DHF/SC2) radial position scale [mm] *)")
    lines.append("    rArm2_ActualVelocity_mm_s     : REAL;        (* Chemical Swing Arm 2 radial scanning velocity [mm/s] *)")
    lines.append("    rDryingArm_ActualPosition_mm  : REAL;        (* N2/IPA Marangoni Drying Arm radial position scale [mm] *)")
    lines.append("    rDryingArm_ActualVelocity_mm_s: REAL;        (* N2/IPA Marangoni Drying Arm radial scanning velocity [mm/s] *)")
    lines.append("    nCupDiverter_ActualPosition   : INT;         (* Multi-level exhaust & drain cup diverter position [1..3] *)")
    lines.append("")
    
    lines.append("    (* --- IN-LINE CONCENTRATION & PROCESS MONITORING SENSORS --- *)")
    lines.append("    rChemical_DHF_Conductivity_mS : REAL;        (* In-line toroidal conductivity sensor for DHF concentration [mS/cm] *)")
    lines.append("    rChemical_SC1_RefractiveIndex : REAL;        (* In-line digital refractometer for SC1 NH4OH/H2O2 ratio [nD] *)")
    lines.append("    rChemical_DIO3_Concentration  : REAL;        (* In-line deep-UV absorption dissolved ozone concentration [ppm] *)")
    lines.append("    rIPA_Vapor_Concentration_pct  : REAL;        (* Optical non-dispersive infrared IPA vapor concentration [%] *)")
    lines.append("    rN2_Drying_CurtainFlow_slm    : REAL;        (* High-purity nitrogen drying knife mass flow meter [slm] *)")
    lines.append("    rDeIonizer_IonBalance_V       : REAL;        (* Electrostatic charge de-ionizer bar offset balance [V] *)")
    lines.append("    rDeIonizer_Current_uA         : REAL;        (* Electrostatic charge de-ionizer bar ionization current [uA] *)")
    lines.append("")
    
    lines.append("    (* --- 300 mm RECIPE SPECIFICATION PARAMETERS --- *)")
    lines.append("    rRecipe_WaferDiameter_mm      : REAL := 300.0; (* Standard SEMI 300 mm wafer substrate diameter [mm] *)")
    lines.append("    rRecipe_PreRinseSpeed_rpm     : REAL := 800.0; (* Pre-rinse deaerated UPW wetting chuck speed [rpm] *)")
    lines.append("    rRecipe_SC1_CleanSpeed_rpm    : REAL := 1200.0;(* SC1 megasonic particle strip spin speed [rpm] *)")
    lines.append("    rRecipe_SC1_FlowRate_ml_min   : REAL := 1500.0;(* SC1 chemical arm dispense flow rate setpoint [ml/min] *)")
    lines.append("    rRecipe_SC1_ChemicalTemp_degC : REAL := 65.0;  (* SC1 chemical formulation target temperature [deg C] *)")
    lines.append("    rRecipe_MegasonicPower_W      : REAL := 120.0; (* Dual-frequency megasonic RF power setpoint [W] *)")
    lines.append("    rRecipe_MegasonicFreq_MHz     : REAL := 2.0;   (* Megasonic excitation fundamental frequency [MHz] *)")
    lines.append("    rRecipe_CascadeRinseSpeed_rpm : REAL := 1500.0;(* Intermediate high-speed UPW cascade rinse speed [rpm] *)")
    lines.append("    rRecipe_DHF_EtchSpeed_rpm     : REAL := 900.0; (* Dilute hydrofluoric oxide etch chuck speed [rpm] *)")
    lines.append("    rRecipe_DHF_FlowRate_ml_min   : REAL := 1200.0;(* Dilute hydrofluoric acid dispense flow setpoint [ml/min] *)")
    lines.append("    rRecipe_DHF_TargetEtchDepth_nm: REAL := 2.50;  (* Target native oxide removal film thickness depth [nm] *)")
    lines.append("    rRecipe_DIO3_CleanSpeed_rpm   : REAL := 1000.0;(* Ozonated water chemical oxidation chuck speed [rpm] *)")
    lines.append("    rRecipe_DIO3_Concentration_ppm: REAL := 25.0;  (* Dissolved ozone target chemical concentration [ppm] *)")
    lines.append("    rRecipe_MarangoniDrySpeed_rpm : REAL := 300.0; (* Marangoni low-speed meniscus retraction chuck speed [rpm] *)")
    lines.append("    rRecipe_SpinDrySpeed_rpm      : REAL := 3500.0;(* Final boundary layer centrifugal spin dry chuck speed [rpm] *)")
    lines.append("    rRecipe_IPAVaporFlow_slm      : REAL := 18.0;  (* Isopropyl alcohol vapor delivery mass flow setpoint [slm] *)")
    lines.append("    rRecipe_N2CurtainFlow_slm     : REAL := 120.0; (* High-velocity nitrogen drying curtain mass flow setpoint [slm] *)")
    lines.append("    rRecipe_ChuckAccel_rpm_s      : REAL := 2500.0;(* Mag-lev chuck rotational acceleration rate [rpm/s] *)")
    lines.append("    rRecipe_ChuckDecel_rpm_s      : REAL := 3000.0;(* Mag-lev chuck rotational deceleration rate [rpm/s] *)")
    lines.append("    tRecipe_SC1_DwellTime         : TIME := T#45S; (* SC1 megasonic particle strip dwell duration [s] *)")
    lines.append("    tRecipe_CascadeRinse_DwellTime: TIME := T#30S; (* UPW intermediate cascade rinse dwell duration [s] *)")
    lines.append("    tRecipe_DHF_Etch_DwellTime    : TIME := T#25S; (* DHF native oxide chemical etch dwell duration [s] *)")
    lines.append("    tRecipe_FinalRinse_DwellTime  : TIME := T#35S; (* Final deionized water decontamination dwell duration [s] *)")
    lines.append("    tRecipe_DIO3_Oxid_DwellTime   : TIME := T#20S; (* Ozonated water surface passivation dwell duration [s] *)")
    lines.append("    tRecipe_Marangoni_DwellTime   : TIME := T#22S; (* N2/IPA Marangoni surface tension dry scan duration [s] *)")
    lines.append("    tRecipe_SpinDry_DwellTime     : TIME := T#25S; (* High-speed rotational dehydration spin dwell duration [s] *)")
    lines.append("    tRecipe_DeIonize_DwellTime    : TIME := T#10S; (* Static neutralization air knife ionization dwell duration [s] *)")
    lines.append("END_VAR")
    lines.append("")
    
    # 3. VAR_OUTPUT
    lines.append("VAR_OUTPUT")
    lines.append("    (* --- SYSTEM & PACKML SUPERVISORY STATUS OUTPUTS --- *)")
    lines.append("    bChamberReady                 : BOOL;        (* Single-wafer wet chamber fully prepared for automated cycle *)")
    lines.append("    bCycleExecuting               : BOOL;        (* PackML wafer cleaning sequence actively running *)")
    lines.append("    bCycleCompleted               : BOOL;        (* Single 300 mm wafer cleaning sequence successfully finalized *)")
    lines.append("    bGeneralFaultLatch            : BOOL;        (* Critical process or hardware safety interlock latch active *)")
    lines.append("    bSafetySystemTripped          : BOOL;        (* ISO 13849-1 Cat 4 PL e emergency safety trip active *)")
    lines.append("    nPackMLState_Current          : DINT;        (* Current PackML finite state machine numerical identifier *)")
    lines.append("    nSubPhase_Current             : DINT;        (* Active single-wafer processing sub-phase sequence number [1..12] *)")
    lines.append("    rPhaseProgress_pct            : REAL;        (* Active sub-phase elapsed execution progress percentage [%] *)")
    lines.append("")
    
    lines.append("    (* --- ACTUATOR CONTROL COMMAND OUTPUTS --- *)")
    lines.append("    rChuck_Speed_Setpoint_rpm     : REAL;        (* Mag-lev spindle synchronous motor closed-loop speed command [rpm] *)")
    lines.append("    rChuck_MotorTorque_Cmd_Nm     : REAL;        (* Mag-lev spindle magnetic torque amplifier command [Nm] *)")
    lines.append("    bChuck_VacuumSuction_ValveCmd : BOOL;        (* Spindle wafer underside vacuum retention solenoid command *)")
    lines.append("    bChuck_BernoulliLift_ValveCmd : BOOL;        (* Spindle edge non-contact Bernoulli grip gas command *)")
    lines.append("    rArm1_RadialPosition_Cmd_mm   : REAL;        (* Chemical Swing Arm 1 (SC1/DIO3) servo position setpoint [mm] *)")
    lines.append("    rArm1_ScanningVelocity_Cmd    : REAL;        (* Chemical Swing Arm 1 servo scanning velocity setpoint [mm/s] *)")
    lines.append("    rArm2_RadialPosition_Cmd_mm   : REAL;        (* Chemical Swing Arm 2 (DHF/SC2) servo position setpoint [mm] *)")
    lines.append("    rArm2_ScanningVelocity_Cmd    : REAL;        (* Chemical Swing Arm 2 servo scanning velocity setpoint [mm/s] *)")
    lines.append("    rDryingArm_Position_Cmd_mm    : REAL;        (* N2/IPA Marangoni Drying Arm servo position setpoint [mm] *)")
    lines.append("    rDryingArm_Velocity_Cmd       : REAL;        (* N2/IPA Marangoni Drying Arm servo velocity setpoint [mm/s] *)")
    lines.append("    rChemical_SC1_ControlValve_pct: REAL;        (* SC1 proportional chemical supply flow valve command [%] *)")
    lines.append("    rChemical_DHF_ControlValve_pct: REAL;        (* DHF proportional acid etch flow control valve command [%] *)")
    lines.append("    rChemical_UPW_ControlValve_pct: REAL;        (* Deaerated UPW cascade rinse high-speed valve command [%] *)")
    lines.append("    rChemical_DIO3_ControlValve_pct: REAL;       (* Ozonated DI water chemical supply valve command [%] *)")
    lines.append("    rMegasonic_RF_Power_Command_W : REAL;        (* Dual-frequency megasonic RF power amplifier setpoint [W] *)")
    lines.append("    rMegasonic_RF_Frequency_Cmd   : REAL;        (* Megasonic RF frequency synthesizer command [MHz] *)")
    lines.append("    bMegasonic_RF_EnableCommand   : BOOL;        (* Megasonic RF power output gate pulse enable command *)")
    lines.append("    rIPA_Vapor_Valve_Command_pct  : REAL;        (* Isopropyl alcohol bubbler carrier gas mass flow valve [%] *)")
    lines.append("    rN2_Drying_Valve_Command_pct  : REAL;        (* Nitrogen knife aerodynamic drying curtain valve [%] *)")
    lines.append("    nCupDiverter_Command_Position : INT;         (* Waste recovery cup selector position [1=Acid, 2=Alkaline, 3=UPW] *)")
    lines.append("    bStaticDeIonizer_EnableCmd    : BOOL;        (* Wafer static charge neutralization corona air knife enable *)")
    lines.append("")
    
    lines.append("    (* --- REAL-TIME ESTIMATED PHYSICAL PROCESS STATES --- *)")
    lines.append("    rEstimated_ChuckSpeed_Voted   : REAL;        (* 2oo3 TMR voted mag-lev spindle rotational speed [rpm] *)")
    lines.append("    rEstimated_WaferTemp_Voted    : REAL;        (* 2oo3 TMR voted wafer surface optical pyrometer temp [deg C] *)")
    lines.append("    rEstimated_MegasonicPower_Voted: REAL;       (* 2oo3 TMR voted megasonic RF forward acoustic power [W] *)")
    lines.append("    rEstimated_ReflectedPower_Voted: REAL;       (* 2oo3 TMR voted megasonic RF reflected load power [W] *)")
    lines.append("    rEstimated_SC1_Flow_Voted     : REAL;        (* 2oo3 TMR voted SC1 chemical line delivery flow [ml/min] *)")
    lines.append("    rEstimated_DHF_Flow_Voted     : REAL;        (* 2oo3 TMR voted DHF acid line delivery flow [ml/min] *)")
    lines.append("    rEstimated_UPW_Flow_Voted     : REAL;        (* 2oo3 TMR voted UPW rinse delivery flow rate [ml/min] *)")
    lines.append("    rEstimated_DIO3_Flow_Voted    : REAL;        (* 2oo3 TMR voted DIO3 ozonated water delivery flow [ml/min] *)")
    lines.append("    rEstimated_ExhaustOzone_Voted : REAL;        (* 2oo3 TMR voted chamber exhaust duct ozone gas level [ppm] *)")
    lines.append("    rEstimated_ChamberPress_Voted : REAL;        (* 2oo3 TMR voted chamber differential static pressure [mbar] *)")
    lines.append("    rEstimated_PiezoTemp_Voted    : REAL;        (* 2oo3 TMR voted megasonic PZT crystal body temperature [deg C] *)")
    lines.append("    rEstimated_AcidVapor_Voted    : REAL;        (* 2oo3 TMR voted exhaust duct HF acid vapor concentration [ppm] *)")
    lines.append("    rEstimated_LiquidFilmThickness: REAL;        (* Cyber-physical observed boundary layer liquid thickness [um] *)")
    lines.append("    rEstimated_RadialFlowVelocity : REAL;        (* Cyber-physical observed centrifugal radial flow velocity [m/s] *)")
    lines.append("    rEstimated_AcousticCavEnergy  : REAL;        (* Cyber-physical observed cavitation acoustic energy density [W/cm2] *)")
    lines.append("    rEstimated_OxideEtchDepth_nm  : REAL;        (* Cyber-physical observed cumulative native oxide etch [nm] *)")
    lines.append("    rEstimated_MarangoniForce_mN  : REAL;        (* Cyber-physical observed surface tension meniscus pull force [mN] *)")
    lines.append("    rEstimated_IPAGradient_pct_mm : REAL;        (* Cyber-physical observed radial IPA concentration gradient [%/mm] *)")
    lines.append("    rEstimated_DissolvedOzone_ppm : REAL;        (* Cyber-physical observed dissolved ozone concentration [ppm] *)")
    lines.append("")
    
    lines.append("    (* --- STATISTICAL PROCESS CONTROL (SPC) CAPABILITY METRICS --- *)")
    lines.append("    rSPC_OxideEtch_Mean_nm        : REAL;        (* Rolling 50-wafer statistical mean oxide etch depth [nm] *)")
    lines.append("    rSPC_OxideEtch_StdDev_nm      : REAL;        (* Rolling 50-wafer statistical standard deviation etch [nm] *)")
    lines.append("    rSPC_OxideEtch_Cpk            : REAL;        (* Real-time etch depth process capability index Cpk [-] *)")
    lines.append("    rSPC_ParticleRemovalEff_pct   : REAL;        (* Real-time particle removal efficiency PRE > 99.2 [%] *)")
    lines.append("    rSPC_ParticleAdders_DefectLog : REAL;        (* Residual post-clean defect adder particle count [count] *)")
    lines.append("    rSPC_ChuckVibration_Peak_um   : REAL;        (* Maximum observed spindle radial vibration during cycle [um] *)")
    lines.append("    rSPC_WaterMark_DefectCount    : DINT;        (* Post-drying optical inspection water-mark defect count [count] *)")
    lines.append("")
    
    lines.append("    (* --- SAFETY & TELEMETRY REGISTERS (32-BIT BIT-PACKED) --- *)")
    lines.append("    bSIF_ChamberDoorLock_Active   : BOOL;        (* ISO 13849-1 Cat 4 PL e chamber door safety interlock active *)")
    lines.append("    bSIF_ChemicalEmergencyDumpAct : BOOL;        (* Emergency chemical dump manifold fail-closed valve tripped *)")
    lines.append("    bSIF_OzoneCrowbarRelay_Tripped: BOOL;        (* Ozone generator high-voltage emergency crowbar trip active *)")
    lines.append("    bSIF_SpindleSTO_Engaged       : BOOL;        (* Safe Torque Off (STO) mag-lev spindle drive interlock engaged *)")
    lines.append("    dwStatusWord1                 : DWORD;       (* PackML operational state and cycle sequencing telemetry word *)")
    lines.append("    dwStatusWord2                 : DWORD;       (* Mag-lev spindle, swing arms and kinematic telemetry word *)")
    lines.append("    dwStatusWord3                 : DWORD;       (* Megasonic generator, RF matching and chemical manifold word *)")
    lines.append("    dwStatusWord4                 : DWORD;       (* N2/IPA Marangoni drying, de-ionizer and cup diverter word *)")
    lines.append("    dwAlarmWord1                  : DWORD;       (* ISA-18.2 Critical Emergency & Safety Interlock Alarms *)")
    lines.append("    dwAlarmWord2                  : DWORD;       (* ISA-18.2 Mag-lev Spindle & Imbalance Vibration Alarms *)")
    lines.append("    dwAlarmWord3                  : DWORD;       (* ISA-18.2 Megasonic Acoustic RF Power & Impedance Alarms *)")
    lines.append("    dwAlarmWord4                  : DWORD;       (* ISA-18.2 SC1 & SC2 Chemical Flow / Thermal Runaway Alarms *)")
    lines.append("    dwAlarmWord5                  : DWORD;       (* ISA-18.2 DHF Acid Delivery & Over-Concentration Alarms *)")
    lines.append("    dwAlarmWord6                  : DWORD;       (* ISA-18.2 Exhaust Scrubber Vacuum & Toxic Vapor Alarms *)")
    lines.append("    dwAlarmWord7                  : DWORD;       (* ISA-18.2 N2/IPA Drying Meniscus Rupture & Mark Alarms *)")
    lines.append("    dwAlarmWord8                  : DWORD;       (* ISA-18.2 TMR Sensor Triad Discrepancy & Drift Alarms *)")
    lines.append("END_VAR")
    lines.append("")
    
    # 4. VAR (Internal state variables, matrices, timers, buffers)
    lines.append("VAR")
    lines.append("    (* --- CYCLE TIMING & DETERMINISTIC SCAN VARIABLES --- *)")
    lines.append("    rScanDeltaT                   : REAL := 0.001; (* Discrete PLC task execution period [s] (1.0 [ms]) *)")
    lines.append("    tTaskScanTime                 : TIME := T#1MS; (* Discrete scan cycle time representation *)")
    lines.append("    udiCycleCounter               : UDINT := 0;    (* Total processed 300 mm wafer counter [count] *)")
    lines.append("    udiGoodWaferCounter           : UDINT := 0;    (* Conforming low-defect 300 mm wafer counter [count] *)")
    lines.append("    udiScrapWaferCounter          : UDINT := 0;    (* Defective or aborted 300 mm wafer counter [count] *)")
    lines.append("    tPhaseElapsedTime             : TIME := T#0S;  (* Active wafer processing sub-phase elapsed timer *)")
    lines.append("    rPhaseElapsedSec              : REAL := 0.0;   (* Active wafer processing sub-phase elapsed duration [s] *)")
    lines.append("    rTotalCycleTimeSec            : REAL := 0.0;   (* Total active single-wafer processing cycle time [s] *)")
    lines.append("")
    
    lines.append("    (* --- MULTI-CHANNEL 2oo3 TMR SENSOR VOTING STRUCTURES & DISCREPANCY TIMERS --- *)")
    # Triad 1: Spindle
    lines.append("    rDelta_Spindle_AB             : REAL := 0.0;   (* Spindle speed resolver deviation Ch A-B [rpm] *)")
    lines.append("    rDelta_Spindle_BC             : REAL := 0.0;   (* Spindle speed resolver deviation Ch B-C [rpm] *)")
    lines.append("    rDelta_Spindle_CA             : REAL := 0.0;   (* Spindle speed resolver deviation Ch C-A [rpm] *)")
    lines.append("    bDiscrepancy_Spindle_AB       : BOOL := FALSE; (* Spindle speed resolver Ch A-B discrepancy flag *)")
    lines.append("    bDiscrepancy_Spindle_BC       : BOOL := FALSE; (* Spindle speed resolver Ch B-C discrepancy flag *)")
    lines.append("    bDiscrepancy_Spindle_CA       : BOOL := FALSE; (* Spindle speed resolver Ch C-A discrepancy flag *)")
    lines.append("    tTimer_Spindle_AB             : TIME := T#0S;  (* Debounce timer for Spindle A-B discrepancy *)")
    lines.append("    tTimer_Spindle_BC             : TIME := T#0S;  (* Debounce timer for Spindle B-C discrepancy *)")
    lines.append("    tTimer_Spindle_CA             : TIME := T#0S;  (* Debounce timer for Spindle C-A discrepancy *)")
    lines.append("    bHealthy_Spindle_ChA          : BOOL := TRUE;  (* Health status flag Spindle Channel A *)")
    lines.append("    bHealthy_Spindle_ChB          : BOOL := TRUE;  (* Health status flag Spindle Channel B *)")
    lines.append("    bHealthy_Spindle_ChC          : BOOL := TRUE;  (* Health status flag Spindle Channel C *)")
    lines.append("    rFiltered_ChuckSpeed          : REAL := 0.0;   (* Bumpless rate-limited voted spindle speed [rpm] *)")
    lines.append("")
    
    # Triad 2: Wafer Temp Pyrometer
    lines.append("    rDelta_WaferTemp_AB           : REAL := 0.0;   (* Wafer pyrometer deviation Ch A-B [deg C] *)")
    lines.append("    rDelta_WaferTemp_BC           : REAL := 0.0;   (* Wafer pyrometer deviation Ch B-C [deg C] *)")
    lines.append("    rDelta_WaferTemp_CA           : REAL := 0.0;   (* Wafer pyrometer deviation Ch C-A [deg C] *)")
    lines.append("    bDiscrepancy_WaferTemp_AB     : BOOL := FALSE; (* Wafer pyrometer Ch A-B discrepancy flag *)")
    lines.append("    bDiscrepancy_WaferTemp_BC     : BOOL := FALSE; (* Wafer pyrometer Ch B-C discrepancy flag *)")
    lines.append("    bDiscrepancy_WaferTemp_CA     : BOOL := FALSE; (* Wafer pyrometer Ch C-A discrepancy flag *)")
    lines.append("    tTimer_WaferTemp_AB           : TIME := T#0S;  (* Debounce timer for Wafer Temp A-B *)")
    lines.append("    tTimer_WaferTemp_BC           : TIME := T#0S;  (* Debounce timer for Wafer Temp B-C *)")
    lines.append("    tTimer_WaferTemp_CA           : TIME := T#0S;  (* Debounce timer for Wafer Temp C-A *)")
    lines.append("    bHealthy_WaferTemp_ChA        : BOOL := TRUE;  (* Health status flag Wafer Temp Ch A *)")
    lines.append("    bHealthy_WaferTemp_ChB        : BOOL := TRUE;  (* Health status flag Wafer Temp Ch B *)")
    lines.append("    bHealthy_WaferTemp_ChC        : BOOL := TRUE;  (* Health status flag Wafer Temp Ch C *)")
    lines.append("    rFiltered_WaferTemp           : REAL := 25.0;  (* Bumpless rate-limited voted wafer temp [deg C] *)")
    lines.append("")
    
    # Triad 3: Megasonic Forward Power
    lines.append("    rDelta_RF_Fwd_AB              : REAL := 0.0;   (* Megasonic RF forward power deviation Ch A-B [W] *)")
    lines.append("    rDelta_RF_Fwd_BC              : REAL := 0.0;   (* Megasonic RF forward power deviation Ch B-C [W] *)")
    lines.append("    rDelta_RF_Fwd_CA              : REAL := 0.0;   (* Megasonic RF forward power deviation Ch C-A [W] *)")
    lines.append("    bDiscrepancy_RF_Fwd_AB        : BOOL := FALSE; (* Megasonic RF forward power Ch A-B discrepancy flag *)")
    lines.append("    bDiscrepancy_RF_Fwd_BC        : BOOL := FALSE; (* Megasonic RF forward power Ch B-C discrepancy flag *)")
    lines.append("    bDiscrepancy_RF_Fwd_CA        : BOOL := FALSE; (* Megasonic RF forward power Ch C-A discrepancy flag *)")
    lines.append("    tTimer_RF_Fwd_AB              : TIME := T#0S;  (* Debounce timer for RF Forward A-B *)")
    lines.append("    tTimer_RF_Fwd_BC              : TIME := T#0S;  (* Debounce timer for RF Forward B-C *)")
    lines.append("    tTimer_RF_Fwd_CA              : TIME := T#0S;  (* Debounce timer for RF Forward C-A *)")
    lines.append("    bHealthy_RF_Fwd_ChA           : BOOL := TRUE;  (* Health status flag RF Forward Ch A *)")
    lines.append("    bHealthy_RF_Fwd_ChB           : BOOL := TRUE;  (* Health status flag RF Forward Ch B *)")
    lines.append("    bHealthy_RF_Fwd_ChC           : BOOL := TRUE;  (* Health status flag RF Forward Ch C *)")
    lines.append("    rFiltered_RF_ForwardPower     : REAL := 0.0;   (* Bumpless rate-limited voted forward power [W] *)")
    lines.append("")
    
    # Triad 4: Megasonic Reflected Power
    lines.append("    rDelta_RF_Refl_AB             : REAL := 0.0;   (* Megasonic RF reflected power deviation Ch A-B [W] *)")
    lines.append("    rDelta_RF_Refl_BC             : REAL := 0.0;   (* Megasonic RF reflected power deviation Ch B-C [W] *)")
    lines.append("    rDelta_RF_Refl_CA             : REAL := 0.0;   (* Megasonic RF reflected power deviation Ch C-A [W] *)")
    lines.append("    bDiscrepancy_RF_Refl_AB       : BOOL := FALSE; (* Megasonic RF reflected power Ch A-B discrepancy flag *)")
    lines.append("    bDiscrepancy_RF_Refl_BC       : BOOL := FALSE; (* Megasonic RF reflected power Ch B-C discrepancy flag *)")
    lines.append("    bDiscrepancy_RF_Refl_CA       : BOOL := FALSE; (* Megasonic RF reflected power Ch C-A discrepancy flag *)")
    lines.append("    tTimer_RF_Refl_AB             : TIME := T#0S;  (* Debounce timer for RF Reflected A-B *)")
    lines.append("    tTimer_RF_Refl_BC             : TIME := T#0S;  (* Debounce timer for RF Reflected B-C *)")
    lines.append("    tTimer_RF_Refl_CA             : TIME := T#0S;  (* Debounce timer for RF Reflected C-A *)")
    lines.append("    bHealthy_RF_Refl_ChA          : BOOL := TRUE;  (* Health status flag RF Reflected Ch A *)")
    lines.append("    bHealthy_RF_Refl_ChB          : BOOL := TRUE;  (* Health status flag RF Reflected Ch B *)")
    lines.append("    bHealthy_RF_Refl_ChC          : BOOL := TRUE;  (* Health status flag RF Reflected Ch C *)")
    lines.append("    rFiltered_RF_ReflectedPower   : REAL := 0.0;   (* Bumpless rate-limited voted reflected power [W] *)")
    lines.append("")
    
    # Triad 5: Chemical Flow (SC1, DHF, UPW)
    lines.append("    rDelta_SC1_Flow_AB            : REAL := 0.0;   (* SC1 chemical flow deviation Ch A-B [ml/min] *)")
    lines.append("    rDelta_SC1_Flow_BC            : REAL := 0.0;   (* SC1 chemical flow deviation Ch B-C [ml/min] *)")
    lines.append("    rDelta_SC1_Flow_CA            : REAL := 0.0;   (* SC1 chemical flow deviation Ch C-A [ml/min] *)")
    lines.append("    bDiscrepancy_SC1_Flow_AB      : BOOL := FALSE; (* SC1 chemical flow Ch A-B discrepancy flag *)")
    lines.append("    bDiscrepancy_SC1_Flow_BC      : BOOL := FALSE; (* SC1 chemical flow Ch B-C discrepancy flag *)")
    lines.append("    bDiscrepancy_SC1_Flow_CA      : BOOL := FALSE; (* SC1 chemical flow Ch C-A discrepancy flag *)")
    lines.append("    tTimer_SC1_Flow_AB            : TIME := T#0S;  (* Debounce timer for SC1 Flow A-B *)")
    lines.append("    tTimer_SC1_Flow_BC            : TIME := T#0S;  (* Debounce timer for SC1 Flow B-C *)")
    lines.append("    tTimer_SC1_Flow_CA            : TIME := T#0S;  (* Debounce timer for SC1 Flow C-A *)")
    lines.append("    bHealthy_SC1_Flow_ChA         : BOOL := TRUE;  (* Health status flag SC1 Flow Ch A *)")
    lines.append("    bHealthy_SC1_Flow_ChB         : BOOL := TRUE;  (* Health status flag SC1 Flow Ch B *)")
    lines.append("    bHealthy_SC1_Flow_ChC         : BOOL := TRUE;  (* Health status flag SC1 Flow Ch C *)")
    lines.append("    rFiltered_SC1_Flow            : REAL := 0.0;   (* Bumpless rate-limited voted SC1 flow [ml/min] *)")
    lines.append("")
    lines.append("    rDelta_DHF_Flow_AB            : REAL := 0.0;   (* DHF acid flow deviation Ch A-B [ml/min] *)")
    lines.append("    rDelta_DHF_Flow_BC            : REAL := 0.0;   (* DHF acid flow deviation Ch B-C [ml/min] *)")
    lines.append("    rDelta_DHF_Flow_CA            : REAL := 0.0;   (* DHF acid flow deviation Ch C-A [ml/min] *)")
    lines.append("    bHealthy_DHF_Flow_ChA         : BOOL := TRUE;  (* Health status flag DHF Flow Ch A *)")
    lines.append("    bHealthy_DHF_Flow_ChB         : BOOL := TRUE;  (* Health status flag DHF Flow Ch B *)")
    lines.append("    bHealthy_DHF_Flow_ChC         : BOOL := TRUE;  (* Health status flag DHF Flow Ch C *)")
    lines.append("    rFiltered_DHF_Flow            : REAL := 0.0;   (* Bumpless rate-limited voted DHF flow [ml/min] *)")
    lines.append("")
    lines.append("    rDelta_UPW_Flow_AB            : REAL := 0.0;   (* UPW rinse flow deviation Ch A-B [ml/min] *)")
    lines.append("    rDelta_UPW_Flow_BC            : REAL := 0.0;   (* UPW rinse flow deviation Ch B-C [ml/min] *)")
    lines.append("    rDelta_UPW_Flow_CA            : REAL := 0.0;   (* UPW rinse flow deviation Ch C-A [ml/min] *)")
    lines.append("    bHealthy_UPW_Flow_ChA         : BOOL := TRUE;  (* Health status flag UPW Flow Ch A *)")
    lines.append("    bHealthy_UPW_Flow_ChB         : BOOL := TRUE;  (* Health status flag UPW Flow Ch B *)")
    lines.append("    bHealthy_UPW_Flow_ChC         : BOOL := TRUE;  (* Health status flag UPW Flow Ch C *)")
    lines.append("    rFiltered_UPW_Flow            : REAL := 0.0;   (* Bumpless rate-limited voted UPW flow [ml/min] *)")
    lines.append("")
    
    # Triad 6: Exhaust Ozone
    lines.append("    rDelta_Ozone_AB               : REAL := 0.0;   (* Exhaust ozone deviation Ch A-B [ppm] *)")
    lines.append("    rDelta_Ozone_BC               : REAL := 0.0;   (* Exhaust ozone deviation Ch B-C [ppm] *)")
    lines.append("    rDelta_Ozone_CA               : REAL := 0.0;   (* Exhaust ozone deviation Ch C-A [ppm] *)")
    lines.append("    bDiscrepancy_Ozone_AB         : BOOL := FALSE; (* Exhaust ozone Ch A-B discrepancy flag *)")
    lines.append("    bDiscrepancy_Ozone_BC         : BOOL := FALSE; (* Exhaust ozone Ch B-C discrepancy flag *)")
    lines.append("    bDiscrepancy_Ozone_CA         : BOOL := FALSE; (* Exhaust ozone Ch C-A discrepancy flag *)")
    lines.append("    tTimer_Ozone_AB               : TIME := T#0S;  (* Debounce timer for Ozone A-B *)")
    lines.append("    tTimer_Ozone_BC               : TIME := T#0S;  (* Debounce timer for Ozone B-C *)")
    lines.append("    tTimer_Ozone_CA               : TIME := T#0S;  (* Debounce timer for Ozone C-A *)")
    lines.append("    bHealthy_Ozone_ChA            : BOOL := TRUE;  (* Health status flag Ozone Ch A *)")
    lines.append("    bHealthy_Ozone_ChB            : BOOL := TRUE;  (* Health status flag Ozone Ch B *)")
    lines.append("    bHealthy_Ozone_ChC            : BOOL := TRUE;  (* Health status flag Ozone Ch C *)")
    lines.append("    rFiltered_ExhaustOzone        : REAL := 0.01;  (* Bumpless rate-limited voted exhaust ozone [ppm] *)")
    lines.append("")
    
    # Triad 7: Chamber Pressure & Vacuum
    lines.append("    rDelta_Press_AB               : REAL := 0.0;   (* Chamber pressure deviation Ch A-B [mbar] *)")
    lines.append("    rDelta_Press_BC               : REAL := 0.0;   (* Chamber pressure deviation Ch B-C [mbar] *)")
    lines.append("    rDelta_Press_CA               : REAL := 0.0;   (* Chamber pressure deviation Ch C-A [mbar] *)")
    lines.append("    bDiscrepancy_Press_AB         : BOOL := FALSE; (* Chamber pressure Ch A-B discrepancy flag *)")
    lines.append("    bDiscrepancy_Press_BC         : BOOL := FALSE; (* Chamber pressure Ch B-C discrepancy flag *)")
    lines.append("    bDiscrepancy_Press_CA         : BOOL := FALSE; (* Chamber pressure Ch C-A discrepancy flag *)")
    lines.append("    tTimer_Press_AB               : TIME := T#0S;  (* Debounce timer for Chamber Pressure A-B *)")
    lines.append("    tTimer_Press_BC               : TIME := T#0S;  (* Debounce timer for Chamber Pressure B-C *)")
    lines.append("    tTimer_Press_CA               : TIME := T#0S;  (* Debounce timer for Chamber Pressure C-A *)")
    lines.append("    bHealthy_Press_ChA            : BOOL := TRUE;  (* Health status flag Chamber Pressure Ch A *)")
    lines.append("    bHealthy_Press_ChB            : BOOL := TRUE;  (* Health status flag Chamber Pressure Ch B *)")
    lines.append("    bHealthy_Press_ChC            : BOOL := TRUE;  (* Health status flag Chamber Pressure Ch C *)")
    lines.append("    rFiltered_ChamberPress        : REAL := 0.0;   (* Bumpless rate-limited voted pressure [mbar] *)")
    lines.append("")
    
    # 8x8 State-Space Observer Vectors & Matrices
    lines.append("    (* --- 8x8 DISCRETE STATE-SPACE OBSERVER VECTORS & MATRICES --- *)")
    lines.append("    (* States: x[1]=LiquidFilmThickness [um], x[2]=RadialVelocity [m/s], x[3]=WaferTemp [deg C], *)")
    lines.append("    (*         x[4]=DissolvedOzone [ppm], x[5]=EtchDepth [nm], x[6]=CavitationEnergy [W/cm2],    *)")
    lines.append("    (*         x[7]=IPAGradient [%/mm], x[8]=MarangoniForce [mN]                              *)")
    for s in range(1, 9):
        lines.append(f"    rX_Hat_{s}                    : REAL := 0.0;   (* Observed State x[{s}] *)")
        lines.append(f"    rX_Prior_{s}                  : REAL := 0.0;   (* Prior State Prediction x_prior[{s}] *)")
        lines.append(f"    rState_Reference_{s}          : REAL := 0.0;   (* Recipe Reference State r[{s}] *)")
    lines.append("")
    
    lines.append("    (* Inputs: u[1]=SpindleSpeed [rpm], u[2]=MegasonicPower [W], u[3]=ChemicalFlow [ml/min], *)")
    lines.append("    (*         u[4]=ArmPosition [mm], u[5]=IPAVaporFlow [slm], u[6]=ExhaustVacuum [mbar]     *)")
    for m in range(1, 7):
        lines.append(f"    rControl_u_{m}                : REAL := 0.0;   (* Physical Control Input u[{m}] *)")
        lines.append(f"    rControl_u_opt_{m}            : REAL := 0.0;   (* MPC Optimal Control Input u_opt[{m}] *)")
        lines.append(f"    rControl_u_prev_{m}           : REAL := 0.0;   (* Previous Control Input u_prev[{m}] *)")
    lines.append("")
    
    lines.append("    (* Measurements: y[1]=SpindleSpeed [rpm], y[2]=WaferTemp [deg C], y[3]=MegasonicPower [W], *)")
    lines.append("    (*               y[4]=ChemicalFlow [ml/min], y[5]=ExhaustOzone [ppm], y[6]=ChamberPress [mbar], *)")
    lines.append("    (*               y[7]=PiezoTemp [deg C], y[8]=AcidVapor [ppm]                            *)")
    for y in range(1, 9):
        lines.append(f"    rMeas_y_{y}                   : REAL := 0.0;   (* Physical Measurement y[{y}] *)")
        lines.append(f"    rMeas_y_pred_{y}              : REAL := 0.0;   (* Predicted Measurement y_pred[{y}] *)")
        lines.append(f"    rInnov_Residual_{y}           : REAL := 0.0;   (* Innovation Residual e_y[{y}] *)")
    lines.append("")
    
    # State-Space Matrix A (8x8)
    lines.append("    (* State Transition Matrix A (8x8) Elements *)")
    for r in range(1, 9):
        for c in range(1, 9):
            lines.append(f"    rMat_A_{r}_{c}                 : REAL := 0.0;   (* Discrete System Matrix A[{r},{c}] *)")
    lines.append("")
    
    # Input Matrix B (8x6)
    lines.append("    (* Input Coupling Matrix B (8x6) Elements *)")
    for r in range(1, 9):
        for c in range(1, 7):
            lines.append(f"    rMat_B_{r}_{c}                 : REAL := 0.0;   (* Discrete Input Matrix B[{r},{c}] *)")
    lines.append("")
    
    # Output Matrix C (8x8)
    lines.append("    (* Output Coupling Matrix C (8x8) Elements *)")
    for r in range(1, 9):
        for c in range(1, 9):
            lines.append(f"    rMat_C_{r}_{c}                 : REAL := 0.0;   (* Discrete Output Matrix C[{r},{c}] *)")
    lines.append("")
    
    # Observer Gain Matrix L (8x8)
    lines.append("    (* Luenberger Observer Gain Matrix L (8x8) Elements *)")
    for r in range(1, 9):
        for c in range(1, 9):
            lines.append(f"    rMat_L_{r}_{c}                 : REAL := 0.0;   (* Luenberger Observer Gain L[{r},{c}] *)")
    lines.append("")
    
    # MPC Quadratic Matrices Q (8x8), R (6x6), P (8x8)
    lines.append("    (* MPC State Penalty Matrix Q (8x8) Elements *)")
    for r in range(1, 9):
        for c in range(1, 9):
            lines.append(f"    rMPC_Q_{r}_{c}                 : REAL := 0.0;   (* MPC State Weight Q[{r},{c}] *)")
    lines.append("")
    lines.append("    (* MPC Actuator Penalty Matrix R (6x6) Elements *)")
    for r in range(1, 7):
        for c in range(1, 7):
            lines.append(f"    rMPC_R_{r}_{c}                 : REAL := 0.0;   (* MPC Actuator Weight R[{r},{c}] *)")
    lines.append("")
    lines.append("    (* MPC Terminal Penalty Matrix P (8x8) Elements *)")
    for r in range(1, 9):
        for c in range(1, 9):
            lines.append(f"    rMPC_P_{r}_{c}                 : REAL := 0.0;   (* MPC Terminal Weight P[{r},{c}] *)")
    lines.append("")
    
    # Unrolled MPC Horizon Variables (N=8, k=0..8)
    lines.append("    (* Unrolled MPC Horizon Trajectory Variables (Horizon N=8) *)")
    for k in range(0, 9):
        for s in range(1, 9):
            lines.append(f"    rMPC_X_{k}_{s}                 : REAL := 0.0;   (* State x[{s}] at horizon step {k} *)")
            lines.append(f"    rMPC_X_Ref_{k}_{s}             : REAL := 0.0;   (* Reference state r[{s}] at horizon step {k} *)")
            lines.append(f"    rMPC_Lambda_{k}_{s}            : REAL := 0.0;   (* Adjoint costate lambda[{s}] at step {k} *)")
        if k < 8:
            for m in range(1, 7):
                lines.append(f"    rMPC_U_{k}_{m}             : REAL := 0.0;   (* Control u[{m}] at horizon step {k} *)")
                lines.append(f"    rMPC_GradU_{k}_{m}         : REAL := 0.0;   (* Control gradient grad_u[{m}] at step {k} *)")
    lines.append("")
    
    # Physical Constants & Fluid Properties
    lines.append("    (* --- PHYSICAL CONSTANTS & FLUID DYNAMICS PROPERTIES --- *)")
    lines.append("    rConst_Pi                     : REAL := 3.14159265; (* Archimedes geometric constant Pi [-] *)")
    lines.append("    rConst_KinematicVisc_UPW      : REAL := 1.004E-6;  (* UPW kinematic viscosity at 20 C [m2/s] *)")
    lines.append("    rConst_Density_UPW            : REAL := 998.2;     (* Deaerated ultra-pure water density [kg/m3] *)")
    lines.append("    rConst_SurfaceTension_UPW     : REAL := 72.8E-3;   (* Pure water surface tension at 20 C [N/m] *)")
    lines.append("    rConst_SurfaceTension_IPA     : REAL := 21.7E-3;   (* Isopropyl alcohol surface tension at 20 C [N/m] *)")
    lines.append("    rConst_SpeedOfSound_UPW       : REAL := 1482.0;    (* Acoustic speed of sound in water [m/s] *)")
    lines.append("    rConst_CavitationThreshold_W  : REAL := 0.85;      (* Acoustic cavitation inception threshold [W/cm2] *)")
    lines.append("    rConst_RayleighBubbleRadius0  : REAL := 3.5E-6;    (* Equilibrium micro-bubble initial radius [m] *)")
    lines.append("    rConst_EtchRateCoeff_DHF      : REAL := 0.045;     (* 1:100 Dilute HF silicon oxide etch rate [nm/s] *)")
    lines.append("")
    
    # Rolling SPC Circular Buffers
    lines.append("    (* --- ROLLING 50-WAFER STATISTICAL PROCESS CONTROL (SPC) BUFFERS --- *)")
    for b in range(1, 51):
        lines.append(f"    rSPC_EtchDepth_Buffer_{b}     : REAL := 2.50;  (* Wafer #{b} oxide etch depth sample [nm] *)")
        lines.append(f"    rSPC_PRE_Buffer_{b}           : REAL := 99.5;  (* Wafer #{b} particle removal efficiency [%] *)")
        lines.append(f"    rSPC_DefectAdder_Buffer_{b}   : REAL := 3.0;   (* Wafer #{b} post-clean particle adders [count] *)")
    lines.append("    nSPC_Buffer_WriteIndex        : INT := 1;      (* Circular buffer sample write pointer [1..50] *)")
    lines.append("    udiSPC_TotalWafersSampled     : UDINT := 0;    (* Total wafer population counter for SPC *)")
    lines.append("    rSPC_Sum_EtchDepth            : REAL := 125.0; (* Etch depth running accumulator [nm] *)")
    lines.append("    rSPC_SumSq_EtchDepth          : REAL := 312.5; (* Etch depth sum of squares accumulator *)")
    lines.append("    rSPC_Sum_PRE                  : REAL := 4975.0;(* Particle removal efficiency sum [%] *)")
    lines.append("    rSPC_Sum_DefectAdders         : REAL := 150.0; (* Particle defect adders running sum [count] *)")
    lines.append("")
    
    # PackML FSM State Enums & Timers
    lines.append("    (* --- PACKML FSM ENUMERATIONS, REGISTERS & PHASE TIMERS --- *)")
    lines.append("    ePackMLState                  : DINT := 1;     (* Active PackML machine state [1=STOPPED, 3=IDLE, 6=EXECUTE...] *)")
    lines.append("    ePackMLState_Prev             : DINT := 1;     (* Previous cycle PackML machine state *)")
    lines.append("    bStateEntry                   : BOOL := TRUE;  (* Rising-edge one-shot flag on state entry *)")
    lines.append("    tStateDwellTimer              : TIME := T#0S;  (* Dwell timer accumulator for active PackML state *)")
    lines.append("    tSubPhaseDwellTimer           : TIME := T#0S;  (* Dwell timer accumulator for single-wafer sub-phase *)")
    lines.append("    bSubPhaseComplete             : BOOL := FALSE; (* Sub-phase target criteria satisfied handshake *)")
    lines.append("")
    
    # ISA-18.2 Alarm Limits, Deadbands and Debounce Timers
    lines.append("    (* --- ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM THRESHOLDS & TIMERS --- *)")
    lines.append("    rLimit_RF_Reflected_HH        : REAL := 25.0;  (* Megasonic high-high reflected RF power trip [W] *)")
    lines.append("    rLimit_RF_Reflected_H         : REAL := 15.0;  (* Megasonic high reflected RF warning threshold [W] *)")
    lines.append("    rLimit_WaferTemp_HH           : REAL := 75.0;  (* Wafer surface high-high over-temperature trip [deg C] *)")
    lines.append("    rLimit_WaferTemp_H            : REAL := 68.0;  (* Wafer surface high temperature warning [deg C] *)")
    lines.append("    rLimit_DHF_Flow_LL            : REAL := 800.0; (* DHF acid dispense low-low starvation trip [ml/min] *)")
    lines.append("    rLimit_DHF_Flow_L             : REAL := 1000.0;(* DHF acid dispense low flow warning [ml/min] *)")
    lines.append("    rLimit_ExhaustOzone_HH        : REAL := 0.100; (* Exhaust duct ozone high-high toxic leak trip [ppm] *)")
    lines.append("    rLimit_ExhaustOzone_H         : REAL := 0.050; (* Exhaust duct ozone high warning threshold [ppm] *)")
    lines.append("    rLimit_ChamberPress_HH        : REAL := 5.0;   (* Chamber static differential pressure high-high [mbar] *)")
    lines.append("    rLimit_ChamberPress_LL        : REAL := -15.0; (* Chamber exhaust vacuum starvation low-low [mbar] *)")
    lines.append("    rLimit_ChuckVibration_HH      : REAL := 15.0;  (* Spindle magnetic levitation radial vibration trip [um] *)")
    lines.append("    rLimit_PiezoTemp_HH           : REAL := 60.0;  (* Megasonic PZT transducer body over-temp trip [deg C] *)")
    lines.append("    rAlarmDeadband_pct            : REAL := 2.5;   (* Standard ISA-18.2 deadband hysteresis band [%] *)")
    lines.append("    tAlarmDebounceTime            : TIME := T#200MS;(* Transient alarm rejection debounce filter duration *)")
    lines.append("")
    
    # Debounce timers for alarms
    alarm_names = [
        "RF_Reflected_HH", "RF_Reflected_H", "WaferTemp_HH", "WaferTemp_H",
        "DHF_Flow_LL", "DHF_Flow_L", "ExhaustOzone_HH", "ExhaustOzone_H",
        "ChamberPress_HH", "ChamberPress_LL", "ChuckVibration_HH", "PiezoTemp_HH",
        "AcidVapor_HH", "FilmRupture_Risk", "Discrepancy_General"
    ]
    for an in alarm_names:
        lines.append(f"    tDebounce_{an}                 : TIME := T#0S;  (* Debounce timer for {an} *)")
        lines.append(f"    bAlarmCondition_{an}           : BOOL := FALSE; (* Raw instantaneous un-debounced condition {an} *)")
        lines.append(f"    bAlarmLatched_{an}             : BOOL := FALSE; (* Latched ISA-18.2 alarm state {an} *)")
    lines.append("")
    
    # Safety SIF PL e Variables
    lines.append("    (* --- ISO 13849-1 CATEGORY 4 PL e SAFETY INTERLOCK VARIABLES --- *)")
    lines.append("    bSafeDualLoop_EStopHealthy    : BOOL := FALSE; (* Evaluated dual-channel emergency stop circuit *)")
    lines.append("    bSafeDualLoop_DoorLocked      : BOOL := FALSE; (* Evaluated dual-channel chamber door lock safety *)")
    lines.append("    tDoorDiscrepancyTimer         : TIME := T#0S;  (* Dual-channel door sensor discrepancy timer *)")
    lines.append("    tEStopDiscrepancyTimer        : TIME := T#0S;  (* Dual-channel E-stop contact discrepancy timer *)")
    lines.append("    bSafetyCriticalFaultTrip      : BOOL := FALSE; (* Latching SIL 3 / PL e safety shutdown flag *)")
    lines.append("END_VAR")
    lines.append("")
    
    # 5. Phase 1 ST Code: Initialization of System Matrices & Variables
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 1: COLD START INITIALIZATION & SYSTEM MATRICES PARAMETERIZATION")
    lines.append("=========================================================================================")
    lines.append("*)")
    lines.append("IF bStateEntry AND (ePackMLState = 1 OR ePackMLState = 3) THEN")
    lines.append("    (* Parameterize 8x8 State-Space Discrete System Matrix A (Ts = 0.001 s) *)")
    lines.append("    (* States: 1:LiquidFilm [um], 2:RadialVel [m/s], 3:WaferTemp [C], 4:Ozone [ppm], *)")
    lines.append("    (*         5:EtchDepth [nm], 6:CavEnergy [W/cm2], 7:IPAGradient [%/mm], 8:Marangoni [mN] *)")
    
    # Matrix A values (8x8)
    a_diag = [0.9850, 0.9620, 0.9910, 0.9780, 1.0000, 0.9450, 0.9550, 0.9680]
    for r in range(1, 9):
        for c in range(1, 9):
            if r == c:
                val = a_diag[r-1]
            elif r == 1 and c == 2:
                val = -0.0150 # thinning due to radial speed
            elif r == 2 and c == 1:
                val = 0.0080  # centrifugal shear acceleration
            elif r == 3 and c == 6:
                val = 0.0240  # acoustic heating from megasonic energy
            elif r == 5 and c == 3:
                val = 0.0018  # Arrhenius etch acceleration with temperature
            elif r == 8 and c == 7:
                val = 0.1250  # Marangoni pull force proportional to IPA gradient
            elif r == 1 and c == 8:
                val = -0.0065 # boundary layer thinning under Marangoni pull
            else:
                val = 0.0000
            lines.append(f"    rMat_A_{r}_{c} := {val:.4f};")
    lines.append("")
    
    lines.append("    (* Parameterize Discrete Input Coupling Matrix B (8x6) *)")
    lines.append("    (* Inputs: 1:Spindle [rpm], 2:RF_Power [W], 3:ChemFlow [ml/min], 4:ArmPos [mm], 5:IPAFlow [slm], 6:ExhaustVac [mbar] *)")
    # Matrix B values (8x6)
    b_vals = {
        (1, 1): -0.00025, (1, 3): 0.00045, (1, 5): -0.00010,
        (2, 1): 0.00085,  (2, 3): 0.00020,
        (3, 2): 0.00550,  (3, 3): 0.00120,
        (4, 3): 0.00280,
        (5, 3): 0.00095,  (5, 4): 0.00015,
        (6, 2): 0.00820,
        (7, 5): 0.01250,  (7, 4): -0.00080,
        (8, 5): 0.04500,  (8, 1): 0.00120
    }
    for r in range(1, 9):
        for c in range(1, 7):
            val = b_vals.get((r, c), 0.0000)
            lines.append(f"    rMat_B_{r}_{c} := {val:.5f};")
    lines.append("")
    
    lines.append("    (* Parameterize Discrete Output Measurement Matrix C (8x8) *)")
    for r in range(1, 9):
        for c in range(1, 9):
            val = 1.0000 if r == c else 0.0000
            lines.append(f"    rMat_C_{r}_{c} := {val:.4f};")
    lines.append("")
    
    lines.append("    (* Parameterize Luenberger Observer Filter Gain Matrix L (8x8) *)")
    # Luenberger observer gains
    l_diag = [0.1500, 0.2200, 0.1200, 0.1800, 0.0800, 0.2500, 0.2800, 0.1900]
    for r in range(1, 9):
        for c in range(1, 9):
            val = l_diag[r-1] if r == c else 0.0000
            lines.append(f"    rMat_L_{r}_{c} := {val:.4f};")
    lines.append("")
    
    lines.append("    (* Parameterize MPC Quadratic Penalty Matrix Q (8x8) *)")
    q_diag = [18.00, 8.50, 15.00, 12.00, 35.00, 22.00, 28.00, 30.00]
    for r in range(1, 9):
        for c in range(1, 9):
            val = q_diag[r-1] if r == c else 0.0000
            lines.append(f"    rMPC_Q_{r}_{c} := {val:.2f};")
    lines.append("")
    
    lines.append("    (* Parameterize MPC Actuator Penalty Matrix R (6x6) *)")
    r_diag = [0.045, 0.080, 0.025, 0.050, 0.060, 0.035]
    for r in range(1, 7):
        for c in range(1, 7):
            val = r_diag[r-1] if r == c else 0.0000
            lines.append(f"    rMPC_R_{r}_{c} := {val:.3f};")
    lines.append("")
    
    lines.append("    (* Parameterize MPC Terminal Penalty Matrix P (8x8) *)")
    p_diag = [32.00, 14.00, 25.00, 20.00, 65.00, 38.00, 45.00, 52.00]
    for r in range(1, 9):
        for c in range(1, 9):
            val = p_diag[r-1] if r == c else 0.0000
            lines.append(f"    rMPC_P_{r}_{c} := {val:.2f};")
    lines.append("")
    
    lines.append("    (* Initialize Rolling SPC Buffers *)")
    for b in range(1, 51):
        lines.append(f"    rSPC_EtchDepth_Buffer_{b} := rRecipe_DHF_TargetEtchDepth_nm;")
        lines.append(f"    rSPC_PRE_Buffer_{b} := 99.5;")
        lines.append(f"    rSPC_DefectAdder_Buffer_{b} := 2.0;")
    lines.append("    nSPC_Buffer_WriteIndex := 1;")
    lines.append("    udiSPC_TotalWafersSampled := 50;")
    lines.append("    rSPC_Sum_EtchDepth := rRecipe_DHF_TargetEtchDepth_nm * 50.0;")
    lines.append("    rSPC_SumSq_EtchDepth := (rRecipe_DHF_TargetEtchDepth_nm * rRecipe_DHF_TargetEtchDepth_nm) * 50.0;")
    lines.append("    rSPC_Sum_PRE := 99.5 * 50.0;")
    lines.append("    rSPC_Sum_DefectAdders := 100.0;")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase1_vars()
    print(f"Generated Phase 1 length: {len(code):,} chars, {len(code.splitlines()):,} lines")
