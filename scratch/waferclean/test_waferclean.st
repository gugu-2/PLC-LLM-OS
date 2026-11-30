FUNCTION_BLOCK FB_Semiconductor_300mmWafer_SingleWaferMegasonicClean
(*
=========================================================================================
  LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - ADVANCED SEMICONDUCTOR SYNTHETIC DATASET
  DOMAIN: ELECTRONICS & SEMICONDUCTOR MANUFACTURING (300 mm FRONT-END WET PROCESSING)
  ASSET: AUTOMATED 300 mm SINGLE-WAFER CHEMICAL WET CLEANING & MEGASONIC PREPARATION CHAMBER
  SUB-SYSTEMS:
    1. MAGNETIC LEVITATION HIGH-SPEED SPINDLE CHUCK (0 TO 4,500 [rpm], +/- 0.5 [rpm] STABILITY)
    2. DUAL-FREQUENCY MEGASONIC TRANSDUCER (0.9 [MHz] / 2.0 [MHz], CAVITATION STREAMING CONTROL)
    3. MULTI-CHEMICAL DISPENSE SWING ARMS (SC1, SC2, DHF 1:100, UPW, DIO3 OZONATED WATER)
    4. VON KARMAN BOUNDARY LAYER LIQUID FILM OBSERVER & MARANGONI SURFACE TENSION DRYING
    5. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8, 2 UNROLLED PGD ITERATIONS)
    6. MULTI-CHANNEL 2oo3 TMR SENSOR REDUNDANCY WITH BUMPLESS DEGRADATION (7 SENSOR TRIADS)
    7. DETERMINISTIC 17-STAGE PACKML FSM WITH 12 UNROLLED WAFER PROCESSING SEQUENCES
    8. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX (HH, H, L, LL WITH HYSTERESIS)
    9. ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED FUNCTIONS (SIF)
   10. 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, REAL-TIME SPC Cpk & CIRCULAR QUALITY LOG
=========================================================================================
*)

VAR_INPUT
    (* --- SYSTEM EXECUTION COMMANDS & PROCESS PERMISSIVES --- *)
    bMasterEnable                 : BOOL;        (* Chamber master execution enable command [1=Enable, 0=Inhibit] *)
    bMasterReset                  : BOOL;        (* System global fault and alarm acknowledge reset [pulse] *)
    bAutoModeSelected             : BOOL;        (* Operating mode selection [1=Automated Wet Clean, 0=Manual Service] *)
    bRecipeStartCommand           : BOOL;        (* MES or EFEM trigger to start 300 mm wafer cleaning recipe [pulse] *)
    bRecipeAbortCommand           : BOOL;        (* Immediate recipe abort command [pulse] *)
    bEmergencyStopChannelA        : BOOL;        (* Dual-channel hardware E-stop loop Channel A [0=Tripped, 1=Healthy] *)
    bEmergencyStopChannelB        : BOOL;        (* Dual-channel hardware E-stop loop Channel B [0=Tripped, 1=Healthy] *)
    bChamberDoorClosedChA         : BOOL;        (* Dual-channel chamber door safety interlock Ch A [0=Open, 1=Closed] *)
    bChamberDoorClosedChB         : BOOL;        (* Dual-channel chamber door safety interlock Ch B [0=Open, 1=Closed] *)
    bEFEM_RobotWaferPresent       : BOOL;        (* EFEM dual-arm atmospheric transfer robot wafer present [1=Present] *)
    bChuckVacuumGripPermissive    : BOOL;        (* Spindle chuck vacuum / Bernoulli grip safety permissive [1=Ready] *)
    bExhaustScrubberDuctHealthy   : BOOL;        (* Toxic acid & ozone scrubbed exhaust ventilation healthy [1=Normal] *)
    bUltraPureWaterSupplyPerm     : BOOL;        (* Deaerated UPW main manifold supply pressure permissive [1=Healthy] *)
    bChemicalSupplySupplyPerm     : BOOL;        (* Chemical delivery cabinet supply pressure permissive [1=Healthy] *)
    bOzoneGeneratorHealthyPerm    : BOOL;        (* Dissolved ozone generator ready and interlocked [1=Healthy] *)
    bNitrogenPurgeSupplyPerm      : BOOL;        (* High-purity N2 drying curtain line pressure permissive [1=Healthy] *)
    bIPASupplyPermissive          : BOOL;        (* Ultra-pure isopropyl alcohol vapor cabinet permissive [1=Healthy] *)

    (* --- SENSOR TRIAD 1: MAG-LEV CHUCK SPINDLE SPEED OPTICAL RESOLVERS (2oo3 TMR) [rpm] --- *)
    rChuckSpeed_ChA               : REAL;        (* Mag-lev high-speed spindle optical encoder resolver Ch A [rpm] *)
    rChuckSpeed_ChB               : REAL;        (* Mag-lev high-speed spindle optical encoder resolver Ch B [rpm] *)
    rChuckSpeed_ChC               : REAL;        (* Mag-lev high-speed spindle optical encoder resolver Ch C [rpm] *)
    bChuckSpeedSensorFault_ChA    : BOOL;        (* Spindle optical resolver hardware diagnostic fault Ch A [1=Fault] *)
    bChuckSpeedSensorFault_ChB    : BOOL;        (* Spindle optical resolver hardware diagnostic fault Ch B [1=Fault] *)
    bChuckSpeedSensorFault_ChC    : BOOL;        (* Spindle optical resolver hardware diagnostic fault Ch C [1=Fault] *)

    (* --- SENSOR TRIAD 2: WAFER SURFACE INFRARED PYROMETERS (2oo3 TMR) [deg C] --- *)
    rWaferPyrometerTemp_ChA       : REAL;        (* Fast response wafer surface IR optical pyrometer Ch A [deg C] *)
    rWaferPyrometerTemp_ChB       : REAL;        (* Fast response wafer surface IR optical pyrometer Ch B [deg C] *)
    rWaferPyrometerTemp_ChC       : REAL;        (* Fast response wafer surface IR optical pyrometer Ch C [deg C] *)
    rPyrometerOpticalSignal_ChA   : REAL;        (* Wafer IR pyrometer lens transmission optical signal Ch A [%] *)
    rPyrometerOpticalSignal_ChB   : REAL;        (* Wafer IR pyrometer lens transmission optical signal Ch B [%] *)
    rPyrometerOpticalSignal_ChC   : REAL;        (* Wafer IR pyrometer lens transmission optical signal Ch C [%] *)

    (* --- SENSOR TRIAD 3: MEGASONIC RF FORWARD POWER DIRECTIONAL COUPLERS (2oo3 TMR) [W] --- *)
    rMegasonic_ForwardPower_ChA   : REAL;        (* Megasonic RF generator forward power directional coupler Ch A [W] *)
    rMegasonic_ForwardPower_ChB   : REAL;        (* Megasonic RF generator forward power directional coupler Ch B [W] *)
    rMegasonic_ForwardPower_ChC   : REAL;        (* Megasonic RF generator forward power directional coupler Ch C [W] *)
    bMegasonic_RF_CouplerFault_ChA: BOOL;        (* RF forward power directional coupler diagnostic fault Ch A [1=Fault] *)
    bMegasonic_RF_CouplerFault_ChB: BOOL;        (* RF forward power directional coupler diagnostic fault Ch B [1=Fault] *)
    bMegasonic_RF_CouplerFault_ChC: BOOL;        (* RF forward power directional coupler diagnostic fault Ch C [1=Fault] *)

    (* --- SENSOR TRIAD 4: MEGASONIC RF REFLECTED POWER DIRECTIONAL COUPLERS (2oo3 TMR) [W] --- *)
    rMegasonic_ReflectedPower_ChA : REAL;        (* Megasonic RF matching network reflected power coupler Ch A [W] *)
    rMegasonic_ReflectedPower_ChB : REAL;        (* Megasonic RF matching network reflected power coupler Ch B [W] *)
    rMegasonic_ReflectedPower_ChC : REAL;        (* Megasonic RF matching network reflected power coupler Ch C [W] *)
    rMegasonic_MatchingPhase_deg  : REAL;        (* Auto-tuning impedance matching network phase angle [deg] *)

    (* --- SENSOR TRIAD 5: CHEMICAL LINE TURBINE FLOWMETERS (2oo3 TMR) [ml/min] --- *)
    rChemical_SC1_Flow_ChA        : REAL;        (* SC1 ammonium hydroxide / peroxide manifold flowmeter Ch A [ml/min] *)
    rChemical_SC1_Flow_ChB        : REAL;        (* SC1 ammonium hydroxide / peroxide manifold flowmeter Ch B [ml/min] *)
    rChemical_SC1_Flow_ChC        : REAL;        (* SC1 ammonium hydroxide / peroxide manifold flowmeter Ch C [ml/min] *)
    rChemical_DHF_Flow_ChA        : REAL;        (* DHF dilute hydrofluoric acid 1:100 flowmeter Ch A [ml/min] *)
    rChemical_DHF_Flow_ChB        : REAL;        (* DHF dilute hydrofluoric acid 1:100 flowmeter Ch B [ml/min] *)
    rChemical_DHF_Flow_ChC        : REAL;        (* DHF dilute hydrofluoric acid 1:100 flowmeter Ch C [ml/min] *)
    rChemical_UPW_Flow_ChA        : REAL;        (* Ultra-pure deaerated water high-speed rinse flowmeter Ch A [ml/min] *)
    rChemical_UPW_Flow_ChB        : REAL;        (* Ultra-pure deaerated water high-speed rinse flowmeter Ch B [ml/min] *)
    rChemical_UPW_Flow_ChC        : REAL;        (* Ultra-pure deaerated water high-speed rinse flowmeter Ch C [ml/min] *)
    rChemical_DIO3_Flow_ChA       : REAL;        (* Dissolved ozonated DI water chemical flowmeter Ch A [ml/min] *)
    rChemical_DIO3_Flow_ChB       : REAL;        (* Dissolved ozonated DI water chemical flowmeter Ch B [ml/min] *)
    rChemical_DIO3_Flow_ChC       : REAL;        (* Dissolved ozonated DI water chemical flowmeter Ch C [ml/min] *)

    (* --- SENSOR TRIAD 6: EXHAUST DUCT VOLATILE OZONE GAS ELECTROCHEMICAL SENSORS (2oo3 TMR) [ppm] --- *)
    rExhaust_OzoneGas_ChA         : REAL;        (* Chamber exhaust scrubbed duct ozone gas detector Ch A [ppm] *)
    rExhaust_OzoneGas_ChB         : REAL;        (* Chamber exhaust scrubbed duct ozone gas detector Ch B [ppm] *)
    rExhaust_OzoneGas_ChC         : REAL;        (* Chamber exhaust scrubbed duct ozone gas detector Ch C [ppm] *)
    bExhaust_OzoneSensorFault_ChA : BOOL;        (* Ozone electrochemical cell electrolyte depletion fault Ch A [1=Fault] *)
    bExhaust_OzoneSensorFault_ChB : BOOL;        (* Ozone electrochemical cell electrolyte depletion fault Ch B [1=Fault] *)
    bExhaust_OzoneSensorFault_ChC : BOOL;        (* Ozone electrochemical cell electrolyte depletion fault Ch C [1=Fault] *)

    (* --- SENSOR TRIAD 7: CHAMBER STATIC PRESSURE & VENTILATION VACUUM SENSORS (2oo3 TMR) [mbar] --- *)
    rChamber_StaticPress_ChA      : REAL;        (* Chamber sealed process bowl differential pressure Ch A [mbar] *)
    rChamber_StaticPress_ChB      : REAL;        (* Chamber sealed process bowl differential pressure Ch B [mbar] *)
    rChamber_StaticPress_ChC      : REAL;        (* Chamber sealed process bowl differential pressure Ch C [mbar] *)
    rExhaustDuct_DiffPress_mbar   : REAL;        (* Exhaust scrubber duct differential draft pressure [mbar] *)

    (* --- SENSOR TRIAD 8: MEGASONIC PIEZO TRANSDUCER PT100 RTD TEMPERATURE SENSORS (2oo3 TMR) [deg C] --- *)
    rPiezoTransducer_Temp_ChA     : REAL;        (* Megasonic lead-zirconate-titanate PZT crystal RTD Ch A [deg C] *)
    rPiezoTransducer_Temp_ChB     : REAL;        (* Megasonic lead-zirconate-titanate PZT crystal RTD Ch B [deg C] *)
    rPiezoTransducer_Temp_ChC     : REAL;        (* Megasonic lead-zirconate-titanate PZT crystal RTD Ch C [deg C] *)
    bPiezoTransducer_Burnout_ChA  : BOOL;        (* Megasonic PZT RTD sensor open circuit burnout Ch A [1=Alarm] *)
    bPiezoTransducer_Burnout_ChB  : BOOL;        (* Megasonic PZT RTD sensor open circuit burnout Ch B [1=Alarm] *)
    bPiezoTransducer_Burnout_ChC  : BOOL;        (* Megasonic PZT RTD sensor open circuit burnout Ch C [1=Alarm] *)

    (* --- SENSOR TRIAD 9: EXHAUST TOXIC ACID HF VAPOR SENSORS (2oo3 TMR) [ppm] --- *)
    rExhaust_AcidVapor_ChA        : REAL;        (* Exhaust plenum hydrofluoric acid vapor monitor Ch A [ppm] *)
    rExhaust_AcidVapor_ChB        : REAL;        (* Exhaust plenum hydrofluoric acid vapor monitor Ch B [ppm] *)
    rExhaust_AcidVapor_ChC        : REAL;        (* Exhaust plenum hydrofluoric acid vapor monitor Ch C [ppm] *)

    (* --- SPINDLE & DISPENSE SWING ARM KINEMATIC ENCODER FEEDBACKS --- *)
    rChuck_RadialVibration_um     : REAL;        (* Mag-lev active magnetic bearing radial displacement [um] *)
    rChuck_AxialLevitation_um     : REAL;        (* Mag-lev active magnetic bearing axial levitation gap [um] *)
    rChuck_MotorCurrent_A         : REAL;        (* Spindle synchronous brushless drive winding current [A] *)
    rArm1_ActualPosition_mm       : REAL;        (* Chemical Swing Arm 1 (SC1/DIO3) radial position scale [mm] *)
    rArm1_ActualVelocity_mm_s     : REAL;        (* Chemical Swing Arm 1 radial scanning velocity [mm/s] *)
    rArm2_ActualPosition_mm       : REAL;        (* Chemical Swing Arm 2 (DHF/SC2) radial position scale [mm] *)
    rArm2_ActualVelocity_mm_s     : REAL;        (* Chemical Swing Arm 2 radial scanning velocity [mm/s] *)
    rDryingArm_ActualPosition_mm  : REAL;        (* N2/IPA Marangoni Drying Arm radial position scale [mm] *)
    rDryingArm_ActualVelocity_mm_s: REAL;        (* N2/IPA Marangoni Drying Arm radial scanning velocity [mm/s] *)
    nCupDiverter_ActualPosition   : INT;         (* Multi-level exhaust & drain cup diverter position [1..3] *)

    (* --- IN-LINE CONCENTRATION & PROCESS MONITORING SENSORS --- *)
    rChemical_DHF_Conductivity_mS : REAL;        (* In-line toroidal conductivity sensor for DHF concentration [mS/cm] *)
    rChemical_SC1_RefractiveIndex : REAL;        (* In-line digital refractometer for SC1 NH4OH/H2O2 ratio [nD] *)
    rChemical_DIO3_Concentration  : REAL;        (* In-line deep-UV absorption dissolved ozone concentration [ppm] *)
    rIPA_Vapor_Concentration_pct  : REAL;        (* Optical non-dispersive infrared IPA vapor concentration [%] *)
    rN2_Drying_CurtainFlow_slm    : REAL;        (* High-purity nitrogen drying knife mass flow meter [slm] *)
    rDeIonizer_IonBalance_V       : REAL;        (* Electrostatic charge de-ionizer bar offset balance [V] *)
    rDeIonizer_Current_uA         : REAL;        (* Electrostatic charge de-ionizer bar ionization current [uA] *)

    (* --- 300 mm RECIPE SPECIFICATION PARAMETERS --- *)
    rRecipe_WaferDiameter_mm      : REAL := 300.0; (* Standard SEMI 300 mm wafer substrate diameter [mm] *)
    rRecipe_PreRinseSpeed_rpm     : REAL := 800.0; (* Pre-rinse deaerated UPW wetting chuck speed [rpm] *)
    rRecipe_SC1_CleanSpeed_rpm    : REAL := 1200.0;(* SC1 megasonic particle strip spin speed [rpm] *)
    rRecipe_SC1_FlowRate_ml_min   : REAL := 1500.0;(* SC1 chemical arm dispense flow rate setpoint [ml/min] *)
    rRecipe_SC1_ChemicalTemp_degC : REAL := 65.0;  (* SC1 chemical formulation target temperature [deg C] *)
    rRecipe_MegasonicPower_W      : REAL := 120.0; (* Dual-frequency megasonic RF power setpoint [W] *)
    rRecipe_MegasonicFreq_MHz     : REAL := 2.0;   (* Megasonic excitation fundamental frequency [MHz] *)
    rRecipe_CascadeRinseSpeed_rpm : REAL := 1500.0;(* Intermediate high-speed UPW cascade rinse speed [rpm] *)
    rRecipe_DHF_EtchSpeed_rpm     : REAL := 900.0; (* Dilute hydrofluoric oxide etch chuck speed [rpm] *)
    rRecipe_DHF_FlowRate_ml_min   : REAL := 1200.0;(* Dilute hydrofluoric acid dispense flow setpoint [ml/min] *)
    rRecipe_DHF_TargetEtchDepth_nm: REAL := 2.50;  (* Target native oxide removal film thickness depth [nm] *)
    rRecipe_DIO3_CleanSpeed_rpm   : REAL := 1000.0;(* Ozonated water chemical oxidation chuck speed [rpm] *)
    rRecipe_DIO3_Concentration_ppm: REAL := 25.0;  (* Dissolved ozone target chemical concentration [ppm] *)
    rRecipe_MarangoniDrySpeed_rpm : REAL := 300.0; (* Marangoni low-speed meniscus retraction chuck speed [rpm] *)
    rRecipe_SpinDrySpeed_rpm      : REAL := 3500.0;(* Final boundary layer centrifugal spin dry chuck speed [rpm] *)
    rRecipe_IPAVaporFlow_slm      : REAL := 18.0;  (* Isopropyl alcohol vapor delivery mass flow setpoint [slm] *)
    rRecipe_N2CurtainFlow_slm     : REAL := 120.0; (* High-velocity nitrogen drying curtain mass flow setpoint [slm] *)
    rRecipe_ChuckAccel_rpm_s      : REAL := 2500.0;(* Mag-lev chuck rotational acceleration rate [rpm/s] *)
    rRecipe_ChuckDecel_rpm_s      : REAL := 3000.0;(* Mag-lev chuck rotational deceleration rate [rpm/s] *)
    tRecipe_SC1_DwellTime         : TIME := T#45S; (* SC1 megasonic particle strip dwell duration [s] *)
    tRecipe_CascadeRinse_DwellTime: TIME := T#30S; (* UPW intermediate cascade rinse dwell duration [s] *)
    tRecipe_DHF_Etch_DwellTime    : TIME := T#25S; (* DHF native oxide chemical etch dwell duration [s] *)
    tRecipe_FinalRinse_DwellTime  : TIME := T#35S; (* Final deionized water decontamination dwell duration [s] *)
    tRecipe_DIO3_Oxid_DwellTime   : TIME := T#20S; (* Ozonated water surface passivation dwell duration [s] *)
    tRecipe_Marangoni_DwellTime   : TIME := T#22S; (* N2/IPA Marangoni surface tension dry scan duration [s] *)
    tRecipe_SpinDry_DwellTime     : TIME := T#25S; (* High-speed rotational dehydration spin dwell duration [s] *)
    tRecipe_DeIonize_DwellTime    : TIME := T#10S; (* Static neutralization air knife ionization dwell duration [s] *)
END_VAR

VAR_OUTPUT
    (* --- SYSTEM & PACKML SUPERVISORY STATUS OUTPUTS --- *)
    bChamberReady                 : BOOL;        (* Single-wafer wet chamber fully prepared for automated cycle *)
    bCycleExecuting               : BOOL;        (* PackML wafer cleaning sequence actively running *)
    bCycleCompleted               : BOOL;        (* Single 300 mm wafer cleaning sequence successfully finalized *)
    bGeneralFaultLatch            : BOOL;        (* Critical process or hardware safety interlock latch active *)
    bSafetySystemTripped          : BOOL;        (* ISO 13849-1 Cat 4 PL e emergency safety trip active *)
    nPackMLState_Current          : DINT;        (* Current PackML finite state machine numerical identifier *)
    nSubPhase_Current             : DINT;        (* Active single-wafer processing sub-phase sequence number [1..12] *)
    rPhaseProgress_pct            : REAL;        (* Active sub-phase elapsed execution progress percentage [%] *)

    (* --- ACTUATOR CONTROL COMMAND OUTPUTS --- *)
    rChuck_Speed_Setpoint_rpm     : REAL;        (* Mag-lev spindle synchronous motor closed-loop speed command [rpm] *)
    rChuck_MotorTorque_Cmd_Nm     : REAL;        (* Mag-lev spindle magnetic torque amplifier command [Nm] *)
    bChuck_VacuumSuction_ValveCmd : BOOL;        (* Spindle wafer underside vacuum retention solenoid command *)
    bChuck_BernoulliLift_ValveCmd : BOOL;        (* Spindle edge non-contact Bernoulli grip gas command *)
    rArm1_RadialPosition_Cmd_mm   : REAL;        (* Chemical Swing Arm 1 (SC1/DIO3) servo position setpoint [mm] *)
    rArm1_ScanningVelocity_Cmd    : REAL;        (* Chemical Swing Arm 1 servo scanning velocity setpoint [mm/s] *)
    rArm2_RadialPosition_Cmd_mm   : REAL;        (* Chemical Swing Arm 2 (DHF/SC2) servo position setpoint [mm] *)
    rArm2_ScanningVelocity_Cmd    : REAL;        (* Chemical Swing Arm 2 servo scanning velocity setpoint [mm/s] *)
    rDryingArm_Position_Cmd_mm    : REAL;        (* N2/IPA Marangoni Drying Arm servo position setpoint [mm] *)
    rDryingArm_Velocity_Cmd       : REAL;        (* N2/IPA Marangoni Drying Arm servo velocity setpoint [mm/s] *)
    rChemical_SC1_ControlValve_pct: REAL;        (* SC1 proportional chemical supply flow valve command [%] *)
    rChemical_DHF_ControlValve_pct: REAL;        (* DHF proportional acid etch flow control valve command [%] *)
    rChemical_UPW_ControlValve_pct: REAL;        (* Deaerated UPW cascade rinse high-speed valve command [%] *)
    rChemical_DIO3_ControlValve_pct: REAL;       (* Ozonated DI water chemical supply valve command [%] *)
    rMegasonic_RF_Power_Command_W : REAL;        (* Dual-frequency megasonic RF power amplifier setpoint [W] *)
    rMegasonic_RF_Frequency_Cmd   : REAL;        (* Megasonic RF frequency synthesizer command [MHz] *)
    bMegasonic_RF_EnableCommand   : BOOL;        (* Megasonic RF power output gate pulse enable command *)
    rIPA_Vapor_Valve_Command_pct  : REAL;        (* Isopropyl alcohol bubbler carrier gas mass flow valve [%] *)
    rN2_Drying_Valve_Command_pct  : REAL;        (* Nitrogen knife aerodynamic drying curtain valve [%] *)
    nCupDiverter_Command_Position : INT;         (* Waste recovery cup selector position [1=Acid, 2=Alkaline, 3=UPW] *)
    bStaticDeIonizer_EnableCmd    : BOOL;        (* Wafer static charge neutralization corona air knife enable *)

    (* --- REAL-TIME ESTIMATED PHYSICAL PROCESS STATES --- *)
    rEstimated_ChuckSpeed_Voted   : REAL;        (* 2oo3 TMR voted mag-lev spindle rotational speed [rpm] *)
    rEstimated_WaferTemp_Voted    : REAL;        (* 2oo3 TMR voted wafer surface optical pyrometer temp [deg C] *)
    rEstimated_MegasonicPower_Voted: REAL;       (* 2oo3 TMR voted megasonic RF forward acoustic power [W] *)
    rEstimated_ReflectedPower_Voted: REAL;       (* 2oo3 TMR voted megasonic RF reflected load power [W] *)
    rEstimated_SC1_Flow_Voted     : REAL;        (* 2oo3 TMR voted SC1 chemical line delivery flow [ml/min] *)
    rEstimated_DHF_Flow_Voted     : REAL;        (* 2oo3 TMR voted DHF acid line delivery flow [ml/min] *)
    rEstimated_UPW_Flow_Voted     : REAL;        (* 2oo3 TMR voted UPW rinse delivery flow rate [ml/min] *)
    rEstimated_DIO3_Flow_Voted    : REAL;        (* 2oo3 TMR voted DIO3 ozonated water delivery flow [ml/min] *)
    rEstimated_ExhaustOzone_Voted : REAL;        (* 2oo3 TMR voted chamber exhaust duct ozone gas level [ppm] *)
    rEstimated_ChamberPress_Voted : REAL;        (* 2oo3 TMR voted chamber differential static pressure [mbar] *)
    rEstimated_PiezoTemp_Voted    : REAL;        (* 2oo3 TMR voted megasonic PZT crystal body temperature [deg C] *)
    rEstimated_AcidVapor_Voted    : REAL;        (* 2oo3 TMR voted exhaust duct HF acid vapor concentration [ppm] *)
    rEstimated_LiquidFilmThickness: REAL;        (* Cyber-physical observed boundary layer liquid thickness [um] *)
    rEstimated_RadialFlowVelocity : REAL;        (* Cyber-physical observed centrifugal radial flow velocity [m/s] *)
    rEstimated_AcousticCavEnergy  : REAL;        (* Cyber-physical observed cavitation acoustic energy density [W/cm2] *)
    rEstimated_OxideEtchDepth_nm  : REAL;        (* Cyber-physical observed cumulative native oxide etch [nm] *)
    rEstimated_MarangoniForce_mN  : REAL;        (* Cyber-physical observed surface tension meniscus pull force [mN] *)
    rEstimated_IPAGradient_pct_mm : REAL;        (* Cyber-physical observed radial IPA concentration gradient [%/mm] *)
    rEstimated_DissolvedOzone_ppm : REAL;        (* Cyber-physical observed dissolved ozone concentration [ppm] *)

    (* --- STATISTICAL PROCESS CONTROL (SPC) CAPABILITY METRICS --- *)
    rSPC_OxideEtch_Mean_nm        : REAL;        (* Rolling 50-wafer statistical mean oxide etch depth [nm] *)
    rSPC_OxideEtch_StdDev_nm      : REAL;        (* Rolling 50-wafer statistical standard deviation etch [nm] *)
    rSPC_OxideEtch_Cpk            : REAL;        (* Real-time etch depth process capability index Cpk [-] *)
    rSPC_ParticleRemovalEff_pct   : REAL;        (* Real-time particle removal efficiency PRE > 99.2 [%] *)
    rSPC_ParticleAdders_DefectLog : REAL;        (* Residual post-clean defect adder particle count [count] *)
    rSPC_ChuckVibration_Peak_um   : REAL;        (* Maximum observed spindle radial vibration during cycle [um] *)
    rSPC_WaterMark_DefectCount    : DINT;        (* Post-drying optical inspection water-mark defect count [count] *)

    (* --- SAFETY & TELEMETRY REGISTERS (32-BIT BIT-PACKED) --- *)
    bSIF_ChamberDoorLock_Active   : BOOL;        (* ISO 13849-1 Cat 4 PL e chamber door safety interlock active *)
    bSIF_ChemicalEmergencyDumpAct : BOOL;        (* Emergency chemical dump manifold fail-closed valve tripped *)
    bSIF_OzoneCrowbarRelay_Tripped: BOOL;        (* Ozone generator high-voltage emergency crowbar trip active *)
    bSIF_SpindleSTO_Engaged       : BOOL;        (* Safe Torque Off (STO) mag-lev spindle drive interlock engaged *)
    dwStatusWord1                 : DWORD;       (* PackML operational state and cycle sequencing telemetry word *)
    dwStatusWord2                 : DWORD;       (* Mag-lev spindle, swing arms and kinematic telemetry word *)
    dwStatusWord3                 : DWORD;       (* Megasonic generator, RF matching and chemical manifold word *)
    dwStatusWord4                 : DWORD;       (* N2/IPA Marangoni drying, de-ionizer and cup diverter word *)
    dwAlarmWord1                  : DWORD;       (* ISA-18.2 Critical Emergency & Safety Interlock Alarms *)
    dwAlarmWord2                  : DWORD;       (* ISA-18.2 Mag-lev Spindle & Imbalance Vibration Alarms *)
    dwAlarmWord3                  : DWORD;       (* ISA-18.2 Megasonic Acoustic RF Power & Impedance Alarms *)
    dwAlarmWord4                  : DWORD;       (* ISA-18.2 SC1 & SC2 Chemical Flow / Thermal Runaway Alarms *)
    dwAlarmWord5                  : DWORD;       (* ISA-18.2 DHF Acid Delivery & Over-Concentration Alarms *)
    dwAlarmWord6                  : DWORD;       (* ISA-18.2 Exhaust Scrubber Vacuum & Toxic Vapor Alarms *)
    dwAlarmWord7                  : DWORD;       (* ISA-18.2 N2/IPA Drying Meniscus Rupture & Mark Alarms *)
    dwAlarmWord8                  : DWORD;       (* ISA-18.2 TMR Sensor Triad Discrepancy & Drift Alarms *)
END_VAR

VAR
    (* --- CYCLE TIMING & DETERMINISTIC SCAN VARIABLES --- *)
    rScanDeltaT                   : REAL := 0.001; (* Discrete PLC task execution period [s] (1.0 [ms]) *)
    tTaskScanTime                 : TIME := T#1MS; (* Discrete scan cycle time representation *)
    udiCycleCounter               : UDINT := 0;    (* Total processed 300 mm wafer counter [count] *)
    udiGoodWaferCounter           : UDINT := 0;    (* Conforming low-defect 300 mm wafer counter [count] *)
    udiScrapWaferCounter          : UDINT := 0;    (* Defective or aborted 300 mm wafer counter [count] *)
    tPhaseElapsedTime             : TIME := T#0S;  (* Active wafer processing sub-phase elapsed timer *)
    rPhaseElapsedSec              : REAL := 0.0;   (* Active wafer processing sub-phase elapsed duration [s] *)
    rTotalCycleTimeSec            : REAL := 0.0;   (* Total active single-wafer processing cycle time [s] *)

    (* --- MULTI-CHANNEL 2oo3 TMR SENSOR VOTING STRUCTURES & DISCREPANCY TIMERS --- *)
    rDelta_Spindle_AB             : REAL := 0.0;   (* Spindle speed resolver deviation Ch A-B [rpm] *)
    rDelta_Spindle_BC             : REAL := 0.0;   (* Spindle speed resolver deviation Ch B-C [rpm] *)
    rDelta_Spindle_CA             : REAL := 0.0;   (* Spindle speed resolver deviation Ch C-A [rpm] *)
    bDiscrepancy_Spindle_AB       : BOOL := FALSE; (* Spindle speed resolver Ch A-B discrepancy flag *)
    bDiscrepancy_Spindle_BC       : BOOL := FALSE; (* Spindle speed resolver Ch B-C discrepancy flag *)
    bDiscrepancy_Spindle_CA       : BOOL := FALSE; (* Spindle speed resolver Ch C-A discrepancy flag *)
    tTimer_Spindle_AB             : TIME := T#0S;  (* Debounce timer for Spindle A-B discrepancy *)
    tTimer_Spindle_BC             : TIME := T#0S;  (* Debounce timer for Spindle B-C discrepancy *)
    tTimer_Spindle_CA             : TIME := T#0S;  (* Debounce timer for Spindle C-A discrepancy *)
    bHealthy_Spindle_ChA          : BOOL := TRUE;  (* Health status flag Spindle Channel A *)
    bHealthy_Spindle_ChB          : BOOL := TRUE;  (* Health status flag Spindle Channel B *)
    bHealthy_Spindle_ChC          : BOOL := TRUE;  (* Health status flag Spindle Channel C *)
    rFiltered_ChuckSpeed          : REAL := 0.0;   (* Bumpless rate-limited voted spindle speed [rpm] *)

    rDelta_WaferTemp_AB           : REAL := 0.0;   (* Wafer pyrometer deviation Ch A-B [deg C] *)
    rDelta_WaferTemp_BC           : REAL := 0.0;   (* Wafer pyrometer deviation Ch B-C [deg C] *)
    rDelta_WaferTemp_CA           : REAL := 0.0;   (* Wafer pyrometer deviation Ch C-A [deg C] *)
    bDiscrepancy_WaferTemp_AB     : BOOL := FALSE; (* Wafer pyrometer Ch A-B discrepancy flag *)
    bDiscrepancy_WaferTemp_BC     : BOOL := FALSE; (* Wafer pyrometer Ch B-C discrepancy flag *)
    bDiscrepancy_WaferTemp_CA     : BOOL := FALSE; (* Wafer pyrometer Ch C-A discrepancy flag *)
    tTimer_WaferTemp_AB           : TIME := T#0S;  (* Debounce timer for Wafer Temp A-B *)
    tTimer_WaferTemp_BC           : TIME := T#0S;  (* Debounce timer for Wafer Temp B-C *)
    tTimer_WaferTemp_CA           : TIME := T#0S;  (* Debounce timer for Wafer Temp C-A *)
    bHealthy_WaferTemp_ChA        : BOOL := TRUE;  (* Health status flag Wafer Temp Ch A *)
    bHealthy_WaferTemp_ChB        : BOOL := TRUE;  (* Health status flag Wafer Temp Ch B *)
    bHealthy_WaferTemp_ChC        : BOOL := TRUE;  (* Health status flag Wafer Temp Ch C *)
    rFiltered_WaferTemp           : REAL := 25.0;  (* Bumpless rate-limited voted wafer temp [deg C] *)

    rDelta_RF_Fwd_AB              : REAL := 0.0;   (* Megasonic RF forward power deviation Ch A-B [W] *)
    rDelta_RF_Fwd_BC              : REAL := 0.0;   (* Megasonic RF forward power deviation Ch B-C [W] *)
    rDelta_RF_Fwd_CA              : REAL := 0.0;   (* Megasonic RF forward power deviation Ch C-A [W] *)
    bDiscrepancy_RF_Fwd_AB        : BOOL := FALSE; (* Megasonic RF forward power Ch A-B discrepancy flag *)
    bDiscrepancy_RF_Fwd_BC        : BOOL := FALSE; (* Megasonic RF forward power Ch B-C discrepancy flag *)
    bDiscrepancy_RF_Fwd_CA        : BOOL := FALSE; (* Megasonic RF forward power Ch C-A discrepancy flag *)
    tTimer_RF_Fwd_AB              : TIME := T#0S;  (* Debounce timer for RF Forward A-B *)
    tTimer_RF_Fwd_BC              : TIME := T#0S;  (* Debounce timer for RF Forward B-C *)
    tTimer_RF_Fwd_CA              : TIME := T#0S;  (* Debounce timer for RF Forward C-A *)
    bHealthy_RF_Fwd_ChA           : BOOL := TRUE;  (* Health status flag RF Forward Ch A *)
    bHealthy_RF_Fwd_ChB           : BOOL := TRUE;  (* Health status flag RF Forward Ch B *)
    bHealthy_RF_Fwd_ChC           : BOOL := TRUE;  (* Health status flag RF Forward Ch C *)
    rFiltered_RF_ForwardPower     : REAL := 0.0;   (* Bumpless rate-limited voted forward power [W] *)

    rDelta_RF_Refl_AB             : REAL := 0.0;   (* Megasonic RF reflected power deviation Ch A-B [W] *)
    rDelta_RF_Refl_BC             : REAL := 0.0;   (* Megasonic RF reflected power deviation Ch B-C [W] *)
    rDelta_RF_Refl_CA             : REAL := 0.0;   (* Megasonic RF reflected power deviation Ch C-A [W] *)
    bDiscrepancy_RF_Refl_AB       : BOOL := FALSE; (* Megasonic RF reflected power Ch A-B discrepancy flag *)
    bDiscrepancy_RF_Refl_BC       : BOOL := FALSE; (* Megasonic RF reflected power Ch B-C discrepancy flag *)
    bDiscrepancy_RF_Refl_CA       : BOOL := FALSE; (* Megasonic RF reflected power Ch C-A discrepancy flag *)
    tTimer_RF_Refl_AB             : TIME := T#0S;  (* Debounce timer for RF Reflected A-B *)
    tTimer_RF_Refl_BC             : TIME := T#0S;  (* Debounce timer for RF Reflected B-C *)
    tTimer_RF_Refl_CA             : TIME := T#0S;  (* Debounce timer for RF Reflected C-A *)
    bHealthy_RF_Refl_ChA          : BOOL := TRUE;  (* Health status flag RF Reflected Ch A *)
    bHealthy_RF_Refl_ChB          : BOOL := TRUE;  (* Health status flag RF Reflected Ch B *)
    bHealthy_RF_Refl_ChC          : BOOL := TRUE;  (* Health status flag RF Reflected Ch C *)
    rFiltered_RF_ReflectedPower   : REAL := 0.0;   (* Bumpless rate-limited voted reflected power [W] *)

    rDelta_SC1_Flow_AB            : REAL := 0.0;   (* SC1 chemical flow deviation Ch A-B [ml/min] *)
    rDelta_SC1_Flow_BC            : REAL := 0.0;   (* SC1 chemical flow deviation Ch B-C [ml/min] *)
    rDelta_SC1_Flow_CA            : REAL := 0.0;   (* SC1 chemical flow deviation Ch C-A [ml/min] *)
    bDiscrepancy_SC1_Flow_AB      : BOOL := FALSE; (* SC1 chemical flow Ch A-B discrepancy flag *)
    bDiscrepancy_SC1_Flow_BC      : BOOL := FALSE; (* SC1 chemical flow Ch B-C discrepancy flag *)
    bDiscrepancy_SC1_Flow_CA      : BOOL := FALSE; (* SC1 chemical flow Ch C-A discrepancy flag *)
    tTimer_SC1_Flow_AB            : TIME := T#0S;  (* Debounce timer for SC1 Flow A-B *)
    tTimer_SC1_Flow_BC            : TIME := T#0S;  (* Debounce timer for SC1 Flow B-C *)
    tTimer_SC1_Flow_CA            : TIME := T#0S;  (* Debounce timer for SC1 Flow C-A *)
    bHealthy_SC1_Flow_ChA         : BOOL := TRUE;  (* Health status flag SC1 Flow Ch A *)
    bHealthy_SC1_Flow_ChB         : BOOL := TRUE;  (* Health status flag SC1 Flow Ch B *)
    bHealthy_SC1_Flow_ChC         : BOOL := TRUE;  (* Health status flag SC1 Flow Ch C *)
    rFiltered_SC1_Flow            : REAL := 0.0;   (* Bumpless rate-limited voted SC1 flow [ml/min] *)

    rDelta_DHF_Flow_AB            : REAL := 0.0;   (* DHF acid flow deviation Ch A-B [ml/min] *)
    rDelta_DHF_Flow_BC            : REAL := 0.0;   (* DHF acid flow deviation Ch B-C [ml/min] *)
    rDelta_DHF_Flow_CA            : REAL := 0.0;   (* DHF acid flow deviation Ch C-A [ml/min] *)
    bHealthy_DHF_Flow_ChA         : BOOL := TRUE;  (* Health status flag DHF Flow Ch A *)
    bHealthy_DHF_Flow_ChB         : BOOL := TRUE;  (* Health status flag DHF Flow Ch B *)
    bHealthy_DHF_Flow_ChC         : BOOL := TRUE;  (* Health status flag DHF Flow Ch C *)
    rFiltered_DHF_Flow            : REAL := 0.0;   (* Bumpless rate-limited voted DHF flow [ml/min] *)

    rDelta_UPW_Flow_AB            : REAL := 0.0;   (* UPW rinse flow deviation Ch A-B [ml/min] *)
    rDelta_UPW_Flow_BC            : REAL := 0.0;   (* UPW rinse flow deviation Ch B-C [ml/min] *)
    rDelta_UPW_Flow_CA            : REAL := 0.0;   (* UPW rinse flow deviation Ch C-A [ml/min] *)
    bHealthy_UPW_Flow_ChA         : BOOL := TRUE;  (* Health status flag UPW Flow Ch A *)
    bHealthy_UPW_Flow_ChB         : BOOL := TRUE;  (* Health status flag UPW Flow Ch B *)
    bHealthy_UPW_Flow_ChC         : BOOL := TRUE;  (* Health status flag UPW Flow Ch C *)
    rFiltered_UPW_Flow            : REAL := 0.0;   (* Bumpless rate-limited voted UPW flow [ml/min] *)

    rDelta_Ozone_AB               : REAL := 0.0;   (* Exhaust ozone deviation Ch A-B [ppm] *)
    rDelta_Ozone_BC               : REAL := 0.0;   (* Exhaust ozone deviation Ch B-C [ppm] *)
    rDelta_Ozone_CA               : REAL := 0.0;   (* Exhaust ozone deviation Ch C-A [ppm] *)
    bDiscrepancy_Ozone_AB         : BOOL := FALSE; (* Exhaust ozone Ch A-B discrepancy flag *)
    bDiscrepancy_Ozone_BC         : BOOL := FALSE; (* Exhaust ozone Ch B-C discrepancy flag *)
    bDiscrepancy_Ozone_CA         : BOOL := FALSE; (* Exhaust ozone Ch C-A discrepancy flag *)
    tTimer_Ozone_AB               : TIME := T#0S;  (* Debounce timer for Ozone A-B *)
    tTimer_Ozone_BC               : TIME := T#0S;  (* Debounce timer for Ozone B-C *)
    tTimer_Ozone_CA               : TIME := T#0S;  (* Debounce timer for Ozone C-A *)
    bHealthy_Ozone_ChA            : BOOL := TRUE;  (* Health status flag Ozone Ch A *)
    bHealthy_Ozone_ChB            : BOOL := TRUE;  (* Health status flag Ozone Ch B *)
    bHealthy_Ozone_ChC            : BOOL := TRUE;  (* Health status flag Ozone Ch C *)
    rFiltered_ExhaustOzone        : REAL := 0.01;  (* Bumpless rate-limited voted exhaust ozone [ppm] *)

    rDelta_Press_AB               : REAL := 0.0;   (* Chamber pressure deviation Ch A-B [mbar] *)
    rDelta_Press_BC               : REAL := 0.0;   (* Chamber pressure deviation Ch B-C [mbar] *)
    rDelta_Press_CA               : REAL := 0.0;   (* Chamber pressure deviation Ch C-A [mbar] *)
    bDiscrepancy_Press_AB         : BOOL := FALSE; (* Chamber pressure Ch A-B discrepancy flag *)
    bDiscrepancy_Press_BC         : BOOL := FALSE; (* Chamber pressure Ch B-C discrepancy flag *)
    bDiscrepancy_Press_CA         : BOOL := FALSE; (* Chamber pressure Ch C-A discrepancy flag *)
    tTimer_Press_AB               : TIME := T#0S;  (* Debounce timer for Chamber Pressure A-B *)
    tTimer_Press_BC               : TIME := T#0S;  (* Debounce timer for Chamber Pressure B-C *)
    tTimer_Press_CA               : TIME := T#0S;  (* Debounce timer for Chamber Pressure C-A *)
    bHealthy_Press_ChA            : BOOL := TRUE;  (* Health status flag Chamber Pressure Ch A *)
    bHealthy_Press_ChB            : BOOL := TRUE;  (* Health status flag Chamber Pressure Ch B *)
    bHealthy_Press_ChC            : BOOL := TRUE;  (* Health status flag Chamber Pressure Ch C *)
    rFiltered_ChamberPress        : REAL := 0.0;   (* Bumpless rate-limited voted pressure [mbar] *)

    (* --- 8x8 DISCRETE STATE-SPACE OBSERVER VECTORS & MATRICES --- *)
    (* States: x[1]=LiquidFilmThickness [um], x[2]=RadialVelocity [m/s], x[3]=WaferTemp [deg C], *)
    (*         x[4]=DissolvedOzone [ppm], x[5]=EtchDepth [nm], x[6]=CavitationEnergy [W/cm2],    *)
    (*         x[7]=IPAGradient [%/mm], x[8]=MarangoniForce [mN]                              *)
    rX_Hat_1                    : REAL := 0.0;   (* Observed State x[1] *)
    rX_Prior_1                  : REAL := 0.0;   (* Prior State Prediction x_prior[1] *)
    rState_Reference_1          : REAL := 0.0;   (* Recipe Reference State r[1] *)
    rX_Hat_2                    : REAL := 0.0;   (* Observed State x[2] *)
    rX_Prior_2                  : REAL := 0.0;   (* Prior State Prediction x_prior[2] *)
    rState_Reference_2          : REAL := 0.0;   (* Recipe Reference State r[2] *)
    rX_Hat_3                    : REAL := 0.0;   (* Observed State x[3] *)
    rX_Prior_3                  : REAL := 0.0;   (* Prior State Prediction x_prior[3] *)
    rState_Reference_3          : REAL := 0.0;   (* Recipe Reference State r[3] *)
    rX_Hat_4                    : REAL := 0.0;   (* Observed State x[4] *)
    rX_Prior_4                  : REAL := 0.0;   (* Prior State Prediction x_prior[4] *)
    rState_Reference_4          : REAL := 0.0;   (* Recipe Reference State r[4] *)
    rX_Hat_5                    : REAL := 0.0;   (* Observed State x[5] *)
    rX_Prior_5                  : REAL := 0.0;   (* Prior State Prediction x_prior[5] *)
    rState_Reference_5          : REAL := 0.0;   (* Recipe Reference State r[5] *)
    rX_Hat_6                    : REAL := 0.0;   (* Observed State x[6] *)
    rX_Prior_6                  : REAL := 0.0;   (* Prior State Prediction x_prior[6] *)
    rState_Reference_6          : REAL := 0.0;   (* Recipe Reference State r[6] *)
    rX_Hat_7                    : REAL := 0.0;   (* Observed State x[7] *)
    rX_Prior_7                  : REAL := 0.0;   (* Prior State Prediction x_prior[7] *)
    rState_Reference_7          : REAL := 0.0;   (* Recipe Reference State r[7] *)
    rX_Hat_8                    : REAL := 0.0;   (* Observed State x[8] *)
    rX_Prior_8                  : REAL := 0.0;   (* Prior State Prediction x_prior[8] *)
    rState_Reference_8          : REAL := 0.0;   (* Recipe Reference State r[8] *)

    (* Inputs: u[1]=SpindleSpeed [rpm], u[2]=MegasonicPower [W], u[3]=ChemicalFlow [ml/min], *)
    (*         u[4]=ArmPosition [mm], u[5]=IPAVaporFlow [slm], u[6]=ExhaustVacuum [mbar]     *)
    rControl_u_1                : REAL := 0.0;   (* Physical Control Input u[1] *)
    rControl_u_opt_1            : REAL := 0.0;   (* MPC Optimal Control Input u_opt[1] *)
    rControl_u_prev_1           : REAL := 0.0;   (* Previous Control Input u_prev[1] *)
    rControl_u_2                : REAL := 0.0;   (* Physical Control Input u[2] *)
    rControl_u_opt_2            : REAL := 0.0;   (* MPC Optimal Control Input u_opt[2] *)
    rControl_u_prev_2           : REAL := 0.0;   (* Previous Control Input u_prev[2] *)
    rControl_u_3                : REAL := 0.0;   (* Physical Control Input u[3] *)
    rControl_u_opt_3            : REAL := 0.0;   (* MPC Optimal Control Input u_opt[3] *)
    rControl_u_prev_3           : REAL := 0.0;   (* Previous Control Input u_prev[3] *)
    rControl_u_4                : REAL := 0.0;   (* Physical Control Input u[4] *)
    rControl_u_opt_4            : REAL := 0.0;   (* MPC Optimal Control Input u_opt[4] *)
    rControl_u_prev_4           : REAL := 0.0;   (* Previous Control Input u_prev[4] *)
    rControl_u_5                : REAL := 0.0;   (* Physical Control Input u[5] *)
    rControl_u_opt_5            : REAL := 0.0;   (* MPC Optimal Control Input u_opt[5] *)
    rControl_u_prev_5           : REAL := 0.0;   (* Previous Control Input u_prev[5] *)
    rControl_u_6                : REAL := 0.0;   (* Physical Control Input u[6] *)
    rControl_u_opt_6            : REAL := 0.0;   (* MPC Optimal Control Input u_opt[6] *)
    rControl_u_prev_6           : REAL := 0.0;   (* Previous Control Input u_prev[6] *)

    (* Measurements: y[1]=SpindleSpeed [rpm], y[2]=WaferTemp [deg C], y[3]=MegasonicPower [W], *)
    (*               y[4]=ChemicalFlow [ml/min], y[5]=ExhaustOzone [ppm], y[6]=ChamberPress [mbar], *)
    (*               y[7]=PiezoTemp [deg C], y[8]=AcidVapor [ppm]                            *)
    rMeas_y_1                   : REAL := 0.0;   (* Physical Measurement y[1] *)
    rMeas_y_pred_1              : REAL := 0.0;   (* Predicted Measurement y_pred[1] *)
    rInnov_Residual_1           : REAL := 0.0;   (* Innovation Residual e_y[1] *)
    rMeas_y_2                   : REAL := 0.0;   (* Physical Measurement y[2] *)
    rMeas_y_pred_2              : REAL := 0.0;   (* Predicted Measurement y_pred[2] *)
    rInnov_Residual_2           : REAL := 0.0;   (* Innovation Residual e_y[2] *)
    rMeas_y_3                   : REAL := 0.0;   (* Physical Measurement y[3] *)
    rMeas_y_pred_3              : REAL := 0.0;   (* Predicted Measurement y_pred[3] *)
    rInnov_Residual_3           : REAL := 0.0;   (* Innovation Residual e_y[3] *)
    rMeas_y_4                   : REAL := 0.0;   (* Physical Measurement y[4] *)
    rMeas_y_pred_4              : REAL := 0.0;   (* Predicted Measurement y_pred[4] *)
    rInnov_Residual_4           : REAL := 0.0;   (* Innovation Residual e_y[4] *)
    rMeas_y_5                   : REAL := 0.0;   (* Physical Measurement y[5] *)
    rMeas_y_pred_5              : REAL := 0.0;   (* Predicted Measurement y_pred[5] *)
    rInnov_Residual_5           : REAL := 0.0;   (* Innovation Residual e_y[5] *)
    rMeas_y_6                   : REAL := 0.0;   (* Physical Measurement y[6] *)
    rMeas_y_pred_6              : REAL := 0.0;   (* Predicted Measurement y_pred[6] *)
    rInnov_Residual_6           : REAL := 0.0;   (* Innovation Residual e_y[6] *)
    rMeas_y_7                   : REAL := 0.0;   (* Physical Measurement y[7] *)
    rMeas_y_pred_7              : REAL := 0.0;   (* Predicted Measurement y_pred[7] *)
    rInnov_Residual_7           : REAL := 0.0;   (* Innovation Residual e_y[7] *)
    rMeas_y_8                   : REAL := 0.0;   (* Physical Measurement y[8] *)
    rMeas_y_pred_8              : REAL := 0.0;   (* Predicted Measurement y_pred[8] *)
    rInnov_Residual_8           : REAL := 0.0;   (* Innovation Residual e_y[8] *)

    (* State Transition Matrix A (8x8) Elements *)
    rMat_A_1_1                 : REAL := 0.0;   (* Discrete System Matrix A[1,1] *)
    rMat_A_1_2                 : REAL := 0.0;   (* Discrete System Matrix A[1,2] *)
    rMat_A_1_3                 : REAL := 0.0;   (* Discrete System Matrix A[1,3] *)
    rMat_A_1_4                 : REAL := 0.0;   (* Discrete System Matrix A[1,4] *)
    rMat_A_1_5                 : REAL := 0.0;   (* Discrete System Matrix A[1,5] *)
    rMat_A_1_6                 : REAL := 0.0;   (* Discrete System Matrix A[1,6] *)
    rMat_A_1_7                 : REAL := 0.0;   (* Discrete System Matrix A[1,7] *)
    rMat_A_1_8                 : REAL := 0.0;   (* Discrete System Matrix A[1,8] *)
    rMat_A_2_1                 : REAL := 0.0;   (* Discrete System Matrix A[2,1] *)
    rMat_A_2_2                 : REAL := 0.0;   (* Discrete System Matrix A[2,2] *)
    rMat_A_2_3                 : REAL := 0.0;   (* Discrete System Matrix A[2,3] *)
    rMat_A_2_4                 : REAL := 0.0;   (* Discrete System Matrix A[2,4] *)
    rMat_A_2_5                 : REAL := 0.0;   (* Discrete System Matrix A[2,5] *)
    rMat_A_2_6                 : REAL := 0.0;   (* Discrete System Matrix A[2,6] *)
    rMat_A_2_7                 : REAL := 0.0;   (* Discrete System Matrix A[2,7] *)
    rMat_A_2_8                 : REAL := 0.0;   (* Discrete System Matrix A[2,8] *)
    rMat_A_3_1                 : REAL := 0.0;   (* Discrete System Matrix A[3,1] *)
    rMat_A_3_2                 : REAL := 0.0;   (* Discrete System Matrix A[3,2] *)
    rMat_A_3_3                 : REAL := 0.0;   (* Discrete System Matrix A[3,3] *)
    rMat_A_3_4                 : REAL := 0.0;   (* Discrete System Matrix A[3,4] *)
    rMat_A_3_5                 : REAL := 0.0;   (* Discrete System Matrix A[3,5] *)
    rMat_A_3_6                 : REAL := 0.0;   (* Discrete System Matrix A[3,6] *)
    rMat_A_3_7                 : REAL := 0.0;   (* Discrete System Matrix A[3,7] *)
    rMat_A_3_8                 : REAL := 0.0;   (* Discrete System Matrix A[3,8] *)
    rMat_A_4_1                 : REAL := 0.0;   (* Discrete System Matrix A[4,1] *)
    rMat_A_4_2                 : REAL := 0.0;   (* Discrete System Matrix A[4,2] *)
    rMat_A_4_3                 : REAL := 0.0;   (* Discrete System Matrix A[4,3] *)
    rMat_A_4_4                 : REAL := 0.0;   (* Discrete System Matrix A[4,4] *)
    rMat_A_4_5                 : REAL := 0.0;   (* Discrete System Matrix A[4,5] *)
    rMat_A_4_6                 : REAL := 0.0;   (* Discrete System Matrix A[4,6] *)
    rMat_A_4_7                 : REAL := 0.0;   (* Discrete System Matrix A[4,7] *)
    rMat_A_4_8                 : REAL := 0.0;   (* Discrete System Matrix A[4,8] *)
    rMat_A_5_1                 : REAL := 0.0;   (* Discrete System Matrix A[5,1] *)
    rMat_A_5_2                 : REAL := 0.0;   (* Discrete System Matrix A[5,2] *)
    rMat_A_5_3                 : REAL := 0.0;   (* Discrete System Matrix A[5,3] *)
    rMat_A_5_4                 : REAL := 0.0;   (* Discrete System Matrix A[5,4] *)
    rMat_A_5_5                 : REAL := 0.0;   (* Discrete System Matrix A[5,5] *)
    rMat_A_5_6                 : REAL := 0.0;   (* Discrete System Matrix A[5,6] *)
    rMat_A_5_7                 : REAL := 0.0;   (* Discrete System Matrix A[5,7] *)
    rMat_A_5_8                 : REAL := 0.0;   (* Discrete System Matrix A[5,8] *)
    rMat_A_6_1                 : REAL := 0.0;   (* Discrete System Matrix A[6,1] *)
    rMat_A_6_2                 : REAL := 0.0;   (* Discrete System Matrix A[6,2] *)
    rMat_A_6_3                 : REAL := 0.0;   (* Discrete System Matrix A[6,3] *)
    rMat_A_6_4                 : REAL := 0.0;   (* Discrete System Matrix A[6,4] *)
    rMat_A_6_5                 : REAL := 0.0;   (* Discrete System Matrix A[6,5] *)
    rMat_A_6_6                 : REAL := 0.0;   (* Discrete System Matrix A[6,6] *)
    rMat_A_6_7                 : REAL := 0.0;   (* Discrete System Matrix A[6,7] *)
    rMat_A_6_8                 : REAL := 0.0;   (* Discrete System Matrix A[6,8] *)
    rMat_A_7_1                 : REAL := 0.0;   (* Discrete System Matrix A[7,1] *)
    rMat_A_7_2                 : REAL := 0.0;   (* Discrete System Matrix A[7,2] *)
    rMat_A_7_3                 : REAL := 0.0;   (* Discrete System Matrix A[7,3] *)
    rMat_A_7_4                 : REAL := 0.0;   (* Discrete System Matrix A[7,4] *)
    rMat_A_7_5                 : REAL := 0.0;   (* Discrete System Matrix A[7,5] *)
    rMat_A_7_6                 : REAL := 0.0;   (* Discrete System Matrix A[7,6] *)
    rMat_A_7_7                 : REAL := 0.0;   (* Discrete System Matrix A[7,7] *)
    rMat_A_7_8                 : REAL := 0.0;   (* Discrete System Matrix A[7,8] *)
    rMat_A_8_1                 : REAL := 0.0;   (* Discrete System Matrix A[8,1] *)
    rMat_A_8_2                 : REAL := 0.0;   (* Discrete System Matrix A[8,2] *)
    rMat_A_8_3                 : REAL := 0.0;   (* Discrete System Matrix A[8,3] *)
    rMat_A_8_4                 : REAL := 0.0;   (* Discrete System Matrix A[8,4] *)
    rMat_A_8_5                 : REAL := 0.0;   (* Discrete System Matrix A[8,5] *)
    rMat_A_8_6                 : REAL := 0.0;   (* Discrete System Matrix A[8,6] *)
    rMat_A_8_7                 : REAL := 0.0;   (* Discrete System Matrix A[8,7] *)
    rMat_A_8_8                 : REAL := 0.0;   (* Discrete System Matrix A[8,8] *)

    (* Input Coupling Matrix B (8x6) Elements *)
    rMat_B_1_1                 : REAL := 0.0;   (* Discrete Input Matrix B[1,1] *)
    rMat_B_1_2                 : REAL := 0.0;   (* Discrete Input Matrix B[1,2] *)
    rMat_B_1_3                 : REAL := 0.0;   (* Discrete Input Matrix B[1,3] *)
    rMat_B_1_4                 : REAL := 0.0;   (* Discrete Input Matrix B[1,4] *)
    rMat_B_1_5                 : REAL := 0.0;   (* Discrete Input Matrix B[1,5] *)
    rMat_B_1_6                 : REAL := 0.0;   (* Discrete Input Matrix B[1,6] *)
    rMat_B_2_1                 : REAL := 0.0;   (* Discrete Input Matrix B[2,1] *)
    rMat_B_2_2                 : REAL := 0.0;   (* Discrete Input Matrix B[2,2] *)
    rMat_B_2_3                 : REAL := 0.0;   (* Discrete Input Matrix B[2,3] *)
    rMat_B_2_4                 : REAL := 0.0;   (* Discrete Input Matrix B[2,4] *)
    rMat_B_2_5                 : REAL := 0.0;   (* Discrete Input Matrix B[2,5] *)
    rMat_B_2_6                 : REAL := 0.0;   (* Discrete Input Matrix B[2,6] *)
    rMat_B_3_1                 : REAL := 0.0;   (* Discrete Input Matrix B[3,1] *)
    rMat_B_3_2                 : REAL := 0.0;   (* Discrete Input Matrix B[3,2] *)
    rMat_B_3_3                 : REAL := 0.0;   (* Discrete Input Matrix B[3,3] *)
    rMat_B_3_4                 : REAL := 0.0;   (* Discrete Input Matrix B[3,4] *)
    rMat_B_3_5                 : REAL := 0.0;   (* Discrete Input Matrix B[3,5] *)
    rMat_B_3_6                 : REAL := 0.0;   (* Discrete Input Matrix B[3,6] *)
    rMat_B_4_1                 : REAL := 0.0;   (* Discrete Input Matrix B[4,1] *)
    rMat_B_4_2                 : REAL := 0.0;   (* Discrete Input Matrix B[4,2] *)
    rMat_B_4_3                 : REAL := 0.0;   (* Discrete Input Matrix B[4,3] *)
    rMat_B_4_4                 : REAL := 0.0;   (* Discrete Input Matrix B[4,4] *)
    rMat_B_4_5                 : REAL := 0.0;   (* Discrete Input Matrix B[4,5] *)
    rMat_B_4_6                 : REAL := 0.0;   (* Discrete Input Matrix B[4,6] *)
    rMat_B_5_1                 : REAL := 0.0;   (* Discrete Input Matrix B[5,1] *)
    rMat_B_5_2                 : REAL := 0.0;   (* Discrete Input Matrix B[5,2] *)
    rMat_B_5_3                 : REAL := 0.0;   (* Discrete Input Matrix B[5,3] *)
    rMat_B_5_4                 : REAL := 0.0;   (* Discrete Input Matrix B[5,4] *)
    rMat_B_5_5                 : REAL := 0.0;   (* Discrete Input Matrix B[5,5] *)
    rMat_B_5_6                 : REAL := 0.0;   (* Discrete Input Matrix B[5,6] *)
    rMat_B_6_1                 : REAL := 0.0;   (* Discrete Input Matrix B[6,1] *)
    rMat_B_6_2                 : REAL := 0.0;   (* Discrete Input Matrix B[6,2] *)
    rMat_B_6_3                 : REAL := 0.0;   (* Discrete Input Matrix B[6,3] *)
    rMat_B_6_4                 : REAL := 0.0;   (* Discrete Input Matrix B[6,4] *)
    rMat_B_6_5                 : REAL := 0.0;   (* Discrete Input Matrix B[6,5] *)
    rMat_B_6_6                 : REAL := 0.0;   (* Discrete Input Matrix B[6,6] *)
    rMat_B_7_1                 : REAL := 0.0;   (* Discrete Input Matrix B[7,1] *)
    rMat_B_7_2                 : REAL := 0.0;   (* Discrete Input Matrix B[7,2] *)
    rMat_B_7_3                 : REAL := 0.0;   (* Discrete Input Matrix B[7,3] *)
    rMat_B_7_4                 : REAL := 0.0;   (* Discrete Input Matrix B[7,4] *)
    rMat_B_7_5                 : REAL := 0.0;   (* Discrete Input Matrix B[7,5] *)
    rMat_B_7_6                 : REAL := 0.0;   (* Discrete Input Matrix B[7,6] *)
    rMat_B_8_1                 : REAL := 0.0;   (* Discrete Input Matrix B[8,1] *)
    rMat_B_8_2                 : REAL := 0.0;   (* Discrete Input Matrix B[8,2] *)
    rMat_B_8_3                 : REAL := 0.0;   (* Discrete Input Matrix B[8,3] *)
    rMat_B_8_4                 : REAL := 0.0;   (* Discrete Input Matrix B[8,4] *)
    rMat_B_8_5                 : REAL := 0.0;   (* Discrete Input Matrix B[8,5] *)
    rMat_B_8_6                 : REAL := 0.0;   (* Discrete Input Matrix B[8,6] *)

    (* Output Coupling Matrix C (8x8) Elements *)
    rMat_C_1_1                 : REAL := 0.0;   (* Discrete Output Matrix C[1,1] *)
    rMat_C_1_2                 : REAL := 0.0;   (* Discrete Output Matrix C[1,2] *)
    rMat_C_1_3                 : REAL := 0.0;   (* Discrete Output Matrix C[1,3] *)
    rMat_C_1_4                 : REAL := 0.0;   (* Discrete Output Matrix C[1,4] *)
    rMat_C_1_5                 : REAL := 0.0;   (* Discrete Output Matrix C[1,5] *)
    rMat_C_1_6                 : REAL := 0.0;   (* Discrete Output Matrix C[1,6] *)
    rMat_C_1_7                 : REAL := 0.0;   (* Discrete Output Matrix C[1,7] *)
    rMat_C_1_8                 : REAL := 0.0;   (* Discrete Output Matrix C[1,8] *)
    rMat_C_2_1                 : REAL := 0.0;   (* Discrete Output Matrix C[2,1] *)
    rMat_C_2_2                 : REAL := 0.0;   (* Discrete Output Matrix C[2,2] *)
    rMat_C_2_3                 : REAL := 0.0;   (* Discrete Output Matrix C[2,3] *)
    rMat_C_2_4                 : REAL := 0.0;   (* Discrete Output Matrix C[2,4] *)
    rMat_C_2_5                 : REAL := 0.0;   (* Discrete Output Matrix C[2,5] *)
    rMat_C_2_6                 : REAL := 0.0;   (* Discrete Output Matrix C[2,6] *)
    rMat_C_2_7                 : REAL := 0.0;   (* Discrete Output Matrix C[2,7] *)
    rMat_C_2_8                 : REAL := 0.0;   (* Discrete Output Matrix C[2,8] *)
    rMat_C_3_1                 : REAL := 0.0;   (* Discrete Output Matrix C[3,1] *)
    rMat_C_3_2                 : REAL := 0.0;   (* Discrete Output Matrix C[3,2] *)
    rMat_C_3_3                 : REAL := 0.0;   (* Discrete Output Matrix C[3,3] *)
    rMat_C_3_4                 : REAL := 0.0;   (* Discrete Output Matrix C[3,4] *)
    rMat_C_3_5                 : REAL := 0.0;   (* Discrete Output Matrix C[3,5] *)
    rMat_C_3_6                 : REAL := 0.0;   (* Discrete Output Matrix C[3,6] *)
    rMat_C_3_7                 : REAL := 0.0;   (* Discrete Output Matrix C[3,7] *)
    rMat_C_3_8                 : REAL := 0.0;   (* Discrete Output Matrix C[3,8] *)
    rMat_C_4_1                 : REAL := 0.0;   (* Discrete Output Matrix C[4,1] *)
    rMat_C_4_2                 : REAL := 0.0;   (* Discrete Output Matrix C[4,2] *)
    rMat_C_4_3                 : REAL := 0.0;   (* Discrete Output Matrix C[4,3] *)
    rMat_C_4_4                 : REAL := 0.0;   (* Discrete Output Matrix C[4,4] *)
    rMat_C_4_5                 : REAL := 0.0;   (* Discrete Output Matrix C[4,5] *)
    rMat_C_4_6                 : REAL := 0.0;   (* Discrete Output Matrix C[4,6] *)
    rMat_C_4_7                 : REAL := 0.0;   (* Discrete Output Matrix C[4,7] *)
    rMat_C_4_8                 : REAL := 0.0;   (* Discrete Output Matrix C[4,8] *)
    rMat_C_5_1                 : REAL := 0.0;   (* Discrete Output Matrix C[5,1] *)
    rMat_C_5_2                 : REAL := 0.0;   (* Discrete Output Matrix C[5,2] *)
    rMat_C_5_3                 : REAL := 0.0;   (* Discrete Output Matrix C[5,3] *)
    rMat_C_5_4                 : REAL := 0.0;   (* Discrete Output Matrix C[5,4] *)
    rMat_C_5_5                 : REAL := 0.0;   (* Discrete Output Matrix C[5,5] *)
    rMat_C_5_6                 : REAL := 0.0;   (* Discrete Output Matrix C[5,6] *)
    rMat_C_5_7                 : REAL := 0.0;   (* Discrete Output Matrix C[5,7] *)
    rMat_C_5_8                 : REAL := 0.0;   (* Discrete Output Matrix C[5,8] *)
    rMat_C_6_1                 : REAL := 0.0;   (* Discrete Output Matrix C[6,1] *)
    rMat_C_6_2                 : REAL := 0.0;   (* Discrete Output Matrix C[6,2] *)
    rMat_C_6_3                 : REAL := 0.0;   (* Discrete Output Matrix C[6,3] *)
    rMat_C_6_4                 : REAL := 0.0;   (* Discrete Output Matrix C[6,4] *)
    rMat_C_6_5                 : REAL := 0.0;   (* Discrete Output Matrix C[6,5] *)
    rMat_C_6_6                 : REAL := 0.0;   (* Discrete Output Matrix C[6,6] *)
    rMat_C_6_7                 : REAL := 0.0;   (* Discrete Output Matrix C[6,7] *)
    rMat_C_6_8                 : REAL := 0.0;   (* Discrete Output Matrix C[6,8] *)
    rMat_C_7_1                 : REAL := 0.0;   (* Discrete Output Matrix C[7,1] *)
    rMat_C_7_2                 : REAL := 0.0;   (* Discrete Output Matrix C[7,2] *)
    rMat_C_7_3                 : REAL := 0.0;   (* Discrete Output Matrix C[7,3] *)
    rMat_C_7_4                 : REAL := 0.0;   (* Discrete Output Matrix C[7,4] *)
    rMat_C_7_5                 : REAL := 0.0;   (* Discrete Output Matrix C[7,5] *)
    rMat_C_7_6                 : REAL := 0.0;   (* Discrete Output Matrix C[7,6] *)
    rMat_C_7_7                 : REAL := 0.0;   (* Discrete Output Matrix C[7,7] *)
    rMat_C_7_8                 : REAL := 0.0;   (* Discrete Output Matrix C[7,8] *)
    rMat_C_8_1                 : REAL := 0.0;   (* Discrete Output Matrix C[8,1] *)
    rMat_C_8_2                 : REAL := 0.0;   (* Discrete Output Matrix C[8,2] *)
    rMat_C_8_3                 : REAL := 0.0;   (* Discrete Output Matrix C[8,3] *)
    rMat_C_8_4                 : REAL := 0.0;   (* Discrete Output Matrix C[8,4] *)
    rMat_C_8_5                 : REAL := 0.0;   (* Discrete Output Matrix C[8,5] *)
    rMat_C_8_6                 : REAL := 0.0;   (* Discrete Output Matrix C[8,6] *)
    rMat_C_8_7                 : REAL := 0.0;   (* Discrete Output Matrix C[8,7] *)
    rMat_C_8_8                 : REAL := 0.0;   (* Discrete Output Matrix C[8,8] *)

    (* Luenberger Observer Gain Matrix L (8x8) Elements *)
    rMat_L_1_1                 : REAL := 0.0;   (* Luenberger Observer Gain L[1,1] *)
    rMat_L_1_2                 : REAL := 0.0;   (* Luenberger Observer Gain L[1,2] *)
    rMat_L_1_3                 : REAL := 0.0;   (* Luenberger Observer Gain L[1,3] *)
    rMat_L_1_4                 : REAL := 0.0;   (* Luenberger Observer Gain L[1,4] *)
    rMat_L_1_5                 : REAL := 0.0;   (* Luenberger Observer Gain L[1,5] *)
    rMat_L_1_6                 : REAL := 0.0;   (* Luenberger Observer Gain L[1,6] *)
    rMat_L_1_7                 : REAL := 0.0;   (* Luenberger Observer Gain L[1,7] *)
    rMat_L_1_8                 : REAL := 0.0;   (* Luenberger Observer Gain L[1,8] *)
    rMat_L_2_1                 : REAL := 0.0;   (* Luenberger Observer Gain L[2,1] *)
    rMat_L_2_2                 : REAL := 0.0;   (* Luenberger Observer Gain L[2,2] *)
    rMat_L_2_3                 : REAL := 0.0;   (* Luenberger Observer Gain L[2,3] *)
    rMat_L_2_4                 : REAL := 0.0;   (* Luenberger Observer Gain L[2,4] *)
    rMat_L_2_5                 : REAL := 0.0;   (* Luenberger Observer Gain L[2,5] *)
    rMat_L_2_6                 : REAL := 0.0;   (* Luenberger Observer Gain L[2,6] *)
    rMat_L_2_7                 : REAL := 0.0;   (* Luenberger Observer Gain L[2,7] *)
    rMat_L_2_8                 : REAL := 0.0;   (* Luenberger Observer Gain L[2,8] *)
    rMat_L_3_1                 : REAL := 0.0;   (* Luenberger Observer Gain L[3,1] *)
    rMat_L_3_2                 : REAL := 0.0;   (* Luenberger Observer Gain L[3,2] *)
    rMat_L_3_3                 : REAL := 0.0;   (* Luenberger Observer Gain L[3,3] *)
    rMat_L_3_4                 : REAL := 0.0;   (* Luenberger Observer Gain L[3,4] *)
    rMat_L_3_5                 : REAL := 0.0;   (* Luenberger Observer Gain L[3,5] *)
    rMat_L_3_6                 : REAL := 0.0;   (* Luenberger Observer Gain L[3,6] *)
    rMat_L_3_7                 : REAL := 0.0;   (* Luenberger Observer Gain L[3,7] *)
    rMat_L_3_8                 : REAL := 0.0;   (* Luenberger Observer Gain L[3,8] *)
    rMat_L_4_1                 : REAL := 0.0;   (* Luenberger Observer Gain L[4,1] *)
    rMat_L_4_2                 : REAL := 0.0;   (* Luenberger Observer Gain L[4,2] *)
    rMat_L_4_3                 : REAL := 0.0;   (* Luenberger Observer Gain L[4,3] *)
    rMat_L_4_4                 : REAL := 0.0;   (* Luenberger Observer Gain L[4,4] *)
    rMat_L_4_5                 : REAL := 0.0;   (* Luenberger Observer Gain L[4,5] *)
    rMat_L_4_6                 : REAL := 0.0;   (* Luenberger Observer Gain L[4,6] *)
    rMat_L_4_7                 : REAL := 0.0;   (* Luenberger Observer Gain L[4,7] *)
    rMat_L_4_8                 : REAL := 0.0;   (* Luenberger Observer Gain L[4,8] *)
    rMat_L_5_1                 : REAL := 0.0;   (* Luenberger Observer Gain L[5,1] *)
    rMat_L_5_2                 : REAL := 0.0;   (* Luenberger Observer Gain L[5,2] *)
    rMat_L_5_3                 : REAL := 0.0;   (* Luenberger Observer Gain L[5,3] *)
    rMat_L_5_4                 : REAL := 0.0;   (* Luenberger Observer Gain L[5,4] *)
    rMat_L_5_5                 : REAL := 0.0;   (* Luenberger Observer Gain L[5,5] *)
    rMat_L_5_6                 : REAL := 0.0;   (* Luenberger Observer Gain L[5,6] *)
    rMat_L_5_7                 : REAL := 0.0;   (* Luenberger Observer Gain L[5,7] *)
    rMat_L_5_8                 : REAL := 0.0;   (* Luenberger Observer Gain L[5,8] *)
    rMat_L_6_1                 : REAL := 0.0;   (* Luenberger Observer Gain L[6,1] *)
    rMat_L_6_2                 : REAL := 0.0;   (* Luenberger Observer Gain L[6,2] *)
    rMat_L_6_3                 : REAL := 0.0;   (* Luenberger Observer Gain L[6,3] *)
    rMat_L_6_4                 : REAL := 0.0;   (* Luenberger Observer Gain L[6,4] *)
    rMat_L_6_5                 : REAL := 0.0;   (* Luenberger Observer Gain L[6,5] *)
    rMat_L_6_6                 : REAL := 0.0;   (* Luenberger Observer Gain L[6,6] *)
    rMat_L_6_7                 : REAL := 0.0;   (* Luenberger Observer Gain L[6,7] *)
    rMat_L_6_8                 : REAL := 0.0;   (* Luenberger Observer Gain L[6,8] *)
    rMat_L_7_1                 : REAL := 0.0;   (* Luenberger Observer Gain L[7,1] *)
    rMat_L_7_2                 : REAL := 0.0;   (* Luenberger Observer Gain L[7,2] *)
    rMat_L_7_3                 : REAL := 0.0;   (* Luenberger Observer Gain L[7,3] *)
    rMat_L_7_4                 : REAL := 0.0;   (* Luenberger Observer Gain L[7,4] *)
    rMat_L_7_5                 : REAL := 0.0;   (* Luenberger Observer Gain L[7,5] *)
    rMat_L_7_6                 : REAL := 0.0;   (* Luenberger Observer Gain L[7,6] *)
    rMat_L_7_7                 : REAL := 0.0;   (* Luenberger Observer Gain L[7,7] *)
    rMat_L_7_8                 : REAL := 0.0;   (* Luenberger Observer Gain L[7,8] *)
    rMat_L_8_1                 : REAL := 0.0;   (* Luenberger Observer Gain L[8,1] *)
    rMat_L_8_2                 : REAL := 0.0;   (* Luenberger Observer Gain L[8,2] *)
    rMat_L_8_3                 : REAL := 0.0;   (* Luenberger Observer Gain L[8,3] *)
    rMat_L_8_4                 : REAL := 0.0;   (* Luenberger Observer Gain L[8,4] *)
    rMat_L_8_5                 : REAL := 0.0;   (* Luenberger Observer Gain L[8,5] *)
    rMat_L_8_6                 : REAL := 0.0;   (* Luenberger Observer Gain L[8,6] *)
    rMat_L_8_7                 : REAL := 0.0;   (* Luenberger Observer Gain L[8,7] *)
    rMat_L_8_8                 : REAL := 0.0;   (* Luenberger Observer Gain L[8,8] *)

    (* MPC State Penalty Matrix Q (8x8) Elements *)
    rMPC_Q_1_1                 : REAL := 0.0;   (* MPC State Weight Q[1,1] *)
    rMPC_Q_1_2                 : REAL := 0.0;   (* MPC State Weight Q[1,2] *)
    rMPC_Q_1_3                 : REAL := 0.0;   (* MPC State Weight Q[1,3] *)
    rMPC_Q_1_4                 : REAL := 0.0;   (* MPC State Weight Q[1,4] *)
    rMPC_Q_1_5                 : REAL := 0.0;   (* MPC State Weight Q[1,5] *)
    rMPC_Q_1_6                 : REAL := 0.0;   (* MPC State Weight Q[1,6] *)
    rMPC_Q_1_7                 : REAL := 0.0;   (* MPC State Weight Q[1,7] *)
    rMPC_Q_1_8                 : REAL := 0.0;   (* MPC State Weight Q[1,8] *)
    rMPC_Q_2_1                 : REAL := 0.0;   (* MPC State Weight Q[2,1] *)
    rMPC_Q_2_2                 : REAL := 0.0;   (* MPC State Weight Q[2,2] *)
    rMPC_Q_2_3                 : REAL := 0.0;   (* MPC State Weight Q[2,3] *)
    rMPC_Q_2_4                 : REAL := 0.0;   (* MPC State Weight Q[2,4] *)
    rMPC_Q_2_5                 : REAL := 0.0;   (* MPC State Weight Q[2,5] *)
    rMPC_Q_2_6                 : REAL := 0.0;   (* MPC State Weight Q[2,6] *)
    rMPC_Q_2_7                 : REAL := 0.0;   (* MPC State Weight Q[2,7] *)
    rMPC_Q_2_8                 : REAL := 0.0;   (* MPC State Weight Q[2,8] *)
    rMPC_Q_3_1                 : REAL := 0.0;   (* MPC State Weight Q[3,1] *)
    rMPC_Q_3_2                 : REAL := 0.0;   (* MPC State Weight Q[3,2] *)
    rMPC_Q_3_3                 : REAL := 0.0;   (* MPC State Weight Q[3,3] *)
    rMPC_Q_3_4                 : REAL := 0.0;   (* MPC State Weight Q[3,4] *)
    rMPC_Q_3_5                 : REAL := 0.0;   (* MPC State Weight Q[3,5] *)
    rMPC_Q_3_6                 : REAL := 0.0;   (* MPC State Weight Q[3,6] *)
    rMPC_Q_3_7                 : REAL := 0.0;   (* MPC State Weight Q[3,7] *)
    rMPC_Q_3_8                 : REAL := 0.0;   (* MPC State Weight Q[3,8] *)
    rMPC_Q_4_1                 : REAL := 0.0;   (* MPC State Weight Q[4,1] *)
    rMPC_Q_4_2                 : REAL := 0.0;   (* MPC State Weight Q[4,2] *)
    rMPC_Q_4_3                 : REAL := 0.0;   (* MPC State Weight Q[4,3] *)
    rMPC_Q_4_4                 : REAL := 0.0;   (* MPC State Weight Q[4,4] *)
    rMPC_Q_4_5                 : REAL := 0.0;   (* MPC State Weight Q[4,5] *)
    rMPC_Q_4_6                 : REAL := 0.0;   (* MPC State Weight Q[4,6] *)
    rMPC_Q_4_7                 : REAL := 0.0;   (* MPC State Weight Q[4,7] *)
    rMPC_Q_4_8                 : REAL := 0.0;   (* MPC State Weight Q[4,8] *)
    rMPC_Q_5_1                 : REAL := 0.0;   (* MPC State Weight Q[5,1] *)
    rMPC_Q_5_2                 : REAL := 0.0;   (* MPC State Weight Q[5,2] *)
    rMPC_Q_5_3                 : REAL := 0.0;   (* MPC State Weight Q[5,3] *)
    rMPC_Q_5_4                 : REAL := 0.0;   (* MPC State Weight Q[5,4] *)
    rMPC_Q_5_5                 : REAL := 0.0;   (* MPC State Weight Q[5,5] *)
    rMPC_Q_5_6                 : REAL := 0.0;   (* MPC State Weight Q[5,6] *)
    rMPC_Q_5_7                 : REAL := 0.0;   (* MPC State Weight Q[5,7] *)
    rMPC_Q_5_8                 : REAL := 0.0;   (* MPC State Weight Q[5,8] *)
    rMPC_Q_6_1                 : REAL := 0.0;   (* MPC State Weight Q[6,1] *)
    rMPC_Q_6_2                 : REAL := 0.0;   (* MPC State Weight Q[6,2] *)
    rMPC_Q_6_3                 : REAL := 0.0;   (* MPC State Weight Q[6,3] *)
    rMPC_Q_6_4                 : REAL := 0.0;   (* MPC State Weight Q[6,4] *)
    rMPC_Q_6_5                 : REAL := 0.0;   (* MPC State Weight Q[6,5] *)
    rMPC_Q_6_6                 : REAL := 0.0;   (* MPC State Weight Q[6,6] *)
    rMPC_Q_6_7                 : REAL := 0.0;   (* MPC State Weight Q[6,7] *)
    rMPC_Q_6_8                 : REAL := 0.0;   (* MPC State Weight Q[6,8] *)
    rMPC_Q_7_1                 : REAL := 0.0;   (* MPC State Weight Q[7,1] *)
    rMPC_Q_7_2                 : REAL := 0.0;   (* MPC State Weight Q[7,2] *)
    rMPC_Q_7_3                 : REAL := 0.0;   (* MPC State Weight Q[7,3] *)
    rMPC_Q_7_4                 : REAL := 0.0;   (* MPC State Weight Q[7,4] *)
    rMPC_Q_7_5                 : REAL := 0.0;   (* MPC State Weight Q[7,5] *)
    rMPC_Q_7_6                 : REAL := 0.0;   (* MPC State Weight Q[7,6] *)
    rMPC_Q_7_7                 : REAL := 0.0;   (* MPC State Weight Q[7,7] *)
    rMPC_Q_7_8                 : REAL := 0.0;   (* MPC State Weight Q[7,8] *)
    rMPC_Q_8_1                 : REAL := 0.0;   (* MPC State Weight Q[8,1] *)
    rMPC_Q_8_2                 : REAL := 0.0;   (* MPC State Weight Q[8,2] *)
    rMPC_Q_8_3                 : REAL := 0.0;   (* MPC State Weight Q[8,3] *)
    rMPC_Q_8_4                 : REAL := 0.0;   (* MPC State Weight Q[8,4] *)
    rMPC_Q_8_5                 : REAL := 0.0;   (* MPC State Weight Q[8,5] *)
    rMPC_Q_8_6                 : REAL := 0.0;   (* MPC State Weight Q[8,6] *)
    rMPC_Q_8_7                 : REAL := 0.0;   (* MPC State Weight Q[8,7] *)
    rMPC_Q_8_8                 : REAL := 0.0;   (* MPC State Weight Q[8,8] *)

    (* MPC Actuator Penalty Matrix R (6x6) Elements *)
    rMPC_R_1_1                 : REAL := 0.0;   (* MPC Actuator Weight R[1,1] *)
    rMPC_R_1_2                 : REAL := 0.0;   (* MPC Actuator Weight R[1,2] *)
    rMPC_R_1_3                 : REAL := 0.0;   (* MPC Actuator Weight R[1,3] *)
    rMPC_R_1_4                 : REAL := 0.0;   (* MPC Actuator Weight R[1,4] *)
    rMPC_R_1_5                 : REAL := 0.0;   (* MPC Actuator Weight R[1,5] *)
    rMPC_R_1_6                 : REAL := 0.0;   (* MPC Actuator Weight R[1,6] *)
    rMPC_R_2_1                 : REAL := 0.0;   (* MPC Actuator Weight R[2,1] *)
    rMPC_R_2_2                 : REAL := 0.0;   (* MPC Actuator Weight R[2,2] *)
    rMPC_R_2_3                 : REAL := 0.0;   (* MPC Actuator Weight R[2,3] *)
    rMPC_R_2_4                 : REAL := 0.0;   (* MPC Actuator Weight R[2,4] *)
    rMPC_R_2_5                 : REAL := 0.0;   (* MPC Actuator Weight R[2,5] *)
    rMPC_R_2_6                 : REAL := 0.0;   (* MPC Actuator Weight R[2,6] *)
    rMPC_R_3_1                 : REAL := 0.0;   (* MPC Actuator Weight R[3,1] *)
    rMPC_R_3_2                 : REAL := 0.0;   (* MPC Actuator Weight R[3,2] *)
    rMPC_R_3_3                 : REAL := 0.0;   (* MPC Actuator Weight R[3,3] *)
    rMPC_R_3_4                 : REAL := 0.0;   (* MPC Actuator Weight R[3,4] *)
    rMPC_R_3_5                 : REAL := 0.0;   (* MPC Actuator Weight R[3,5] *)
    rMPC_R_3_6                 : REAL := 0.0;   (* MPC Actuator Weight R[3,6] *)
    rMPC_R_4_1                 : REAL := 0.0;   (* MPC Actuator Weight R[4,1] *)
    rMPC_R_4_2                 : REAL := 0.0;   (* MPC Actuator Weight R[4,2] *)
    rMPC_R_4_3                 : REAL := 0.0;   (* MPC Actuator Weight R[4,3] *)
    rMPC_R_4_4                 : REAL := 0.0;   (* MPC Actuator Weight R[4,4] *)
    rMPC_R_4_5                 : REAL := 0.0;   (* MPC Actuator Weight R[4,5] *)
    rMPC_R_4_6                 : REAL := 0.0;   (* MPC Actuator Weight R[4,6] *)
    rMPC_R_5_1                 : REAL := 0.0;   (* MPC Actuator Weight R[5,1] *)
    rMPC_R_5_2                 : REAL := 0.0;   (* MPC Actuator Weight R[5,2] *)
    rMPC_R_5_3                 : REAL := 0.0;   (* MPC Actuator Weight R[5,3] *)
    rMPC_R_5_4                 : REAL := 0.0;   (* MPC Actuator Weight R[5,4] *)
    rMPC_R_5_5                 : REAL := 0.0;   (* MPC Actuator Weight R[5,5] *)
    rMPC_R_5_6                 : REAL := 0.0;   (* MPC Actuator Weight R[5,6] *)
    rMPC_R_6_1                 : REAL := 0.0;   (* MPC Actuator Weight R[6,1] *)
    rMPC_R_6_2                 : REAL := 0.0;   (* MPC Actuator Weight R[6,2] *)
    rMPC_R_6_3                 : REAL := 0.0;   (* MPC Actuator Weight R[6,3] *)
    rMPC_R_6_4                 : REAL := 0.0;   (* MPC Actuator Weight R[6,4] *)
    rMPC_R_6_5                 : REAL := 0.0;   (* MPC Actuator Weight R[6,5] *)
    rMPC_R_6_6                 : REAL := 0.0;   (* MPC Actuator Weight R[6,6] *)

    (* MPC Terminal Penalty Matrix P (8x8) Elements *)
    rMPC_P_1_1                 : REAL := 0.0;   (* MPC Terminal Weight P[1,1] *)
    rMPC_P_1_2                 : REAL := 0.0;   (* MPC Terminal Weight P[1,2] *)
    rMPC_P_1_3                 : REAL := 0.0;   (* MPC Terminal Weight P[1,3] *)
    rMPC_P_1_4                 : REAL := 0.0;   (* MPC Terminal Weight P[1,4] *)
    rMPC_P_1_5                 : REAL := 0.0;   (* MPC Terminal Weight P[1,5] *)
    rMPC_P_1_6                 : REAL := 0.0;   (* MPC Terminal Weight P[1,6] *)
    rMPC_P_1_7                 : REAL := 0.0;   (* MPC Terminal Weight P[1,7] *)
    rMPC_P_1_8                 : REAL := 0.0;   (* MPC Terminal Weight P[1,8] *)
    rMPC_P_2_1                 : REAL := 0.0;   (* MPC Terminal Weight P[2,1] *)
    rMPC_P_2_2                 : REAL := 0.0;   (* MPC Terminal Weight P[2,2] *)
    rMPC_P_2_3                 : REAL := 0.0;   (* MPC Terminal Weight P[2,3] *)
    rMPC_P_2_4                 : REAL := 0.0;   (* MPC Terminal Weight P[2,4] *)
    rMPC_P_2_5                 : REAL := 0.0;   (* MPC Terminal Weight P[2,5] *)
    rMPC_P_2_6                 : REAL := 0.0;   (* MPC Terminal Weight P[2,6] *)
    rMPC_P_2_7                 : REAL := 0.0;   (* MPC Terminal Weight P[2,7] *)
    rMPC_P_2_8                 : REAL := 0.0;   (* MPC Terminal Weight P[2,8] *)
    rMPC_P_3_1                 : REAL := 0.0;   (* MPC Terminal Weight P[3,1] *)
    rMPC_P_3_2                 : REAL := 0.0;   (* MPC Terminal Weight P[3,2] *)
    rMPC_P_3_3                 : REAL := 0.0;   (* MPC Terminal Weight P[3,3] *)
    rMPC_P_3_4                 : REAL := 0.0;   (* MPC Terminal Weight P[3,4] *)
    rMPC_P_3_5                 : REAL := 0.0;   (* MPC Terminal Weight P[3,5] *)
    rMPC_P_3_6                 : REAL := 0.0;   (* MPC Terminal Weight P[3,6] *)
    rMPC_P_3_7                 : REAL := 0.0;   (* MPC Terminal Weight P[3,7] *)
    rMPC_P_3_8                 : REAL := 0.0;   (* MPC Terminal Weight P[3,8] *)
    rMPC_P_4_1                 : REAL := 0.0;   (* MPC Terminal Weight P[4,1] *)
    rMPC_P_4_2                 : REAL := 0.0;   (* MPC Terminal Weight P[4,2] *)
    rMPC_P_4_3                 : REAL := 0.0;   (* MPC Terminal Weight P[4,3] *)
    rMPC_P_4_4                 : REAL := 0.0;   (* MPC Terminal Weight P[4,4] *)
    rMPC_P_4_5                 : REAL := 0.0;   (* MPC Terminal Weight P[4,5] *)
    rMPC_P_4_6                 : REAL := 0.0;   (* MPC Terminal Weight P[4,6] *)
    rMPC_P_4_7                 : REAL := 0.0;   (* MPC Terminal Weight P[4,7] *)
    rMPC_P_4_8                 : REAL := 0.0;   (* MPC Terminal Weight P[4,8] *)
    rMPC_P_5_1                 : REAL := 0.0;   (* MPC Terminal Weight P[5,1] *)
    rMPC_P_5_2                 : REAL := 0.0;   (* MPC Terminal Weight P[5,2] *)
    rMPC_P_5_3                 : REAL := 0.0;   (* MPC Terminal Weight P[5,3] *)
    rMPC_P_5_4                 : REAL := 0.0;   (* MPC Terminal Weight P[5,4] *)
    rMPC_P_5_5                 : REAL := 0.0;   (* MPC Terminal Weight P[5,5] *)
    rMPC_P_5_6                 : REAL := 0.0;   (* MPC Terminal Weight P[5,6] *)
    rMPC_P_5_7                 : REAL := 0.0;   (* MPC Terminal Weight P[5,7] *)
    rMPC_P_5_8                 : REAL := 0.0;   (* MPC Terminal Weight P[5,8] *)
    rMPC_P_6_1                 : REAL := 0.0;   (* MPC Terminal Weight P[6,1] *)
    rMPC_P_6_2                 : REAL := 0.0;   (* MPC Terminal Weight P[6,2] *)
    rMPC_P_6_3                 : REAL := 0.0;   (* MPC Terminal Weight P[6,3] *)
    rMPC_P_6_4                 : REAL := 0.0;   (* MPC Terminal Weight P[6,4] *)
    rMPC_P_6_5                 : REAL := 0.0;   (* MPC Terminal Weight P[6,5] *)
    rMPC_P_6_6                 : REAL := 0.0;   (* MPC Terminal Weight P[6,6] *)
    rMPC_P_6_7                 : REAL := 0.0;   (* MPC Terminal Weight P[6,7] *)
    rMPC_P_6_8                 : REAL := 0.0;   (* MPC Terminal Weight P[6,8] *)
    rMPC_P_7_1                 : REAL := 0.0;   (* MPC Terminal Weight P[7,1] *)
    rMPC_P_7_2                 : REAL := 0.0;   (* MPC Terminal Weight P[7,2] *)
    rMPC_P_7_3                 : REAL := 0.0;   (* MPC Terminal Weight P[7,3] *)
    rMPC_P_7_4                 : REAL := 0.0;   (* MPC Terminal Weight P[7,4] *)
    rMPC_P_7_5                 : REAL := 0.0;   (* MPC Terminal Weight P[7,5] *)
    rMPC_P_7_6                 : REAL := 0.0;   (* MPC Terminal Weight P[7,6] *)
    rMPC_P_7_7                 : REAL := 0.0;   (* MPC Terminal Weight P[7,7] *)
    rMPC_P_7_8                 : REAL := 0.0;   (* MPC Terminal Weight P[7,8] *)
    rMPC_P_8_1                 : REAL := 0.0;   (* MPC Terminal Weight P[8,1] *)
    rMPC_P_8_2                 : REAL := 0.0;   (* MPC Terminal Weight P[8,2] *)
    rMPC_P_8_3                 : REAL := 0.0;   (* MPC Terminal Weight P[8,3] *)
    rMPC_P_8_4                 : REAL := 0.0;   (* MPC Terminal Weight P[8,4] *)
    rMPC_P_8_5                 : REAL := 0.0;   (* MPC Terminal Weight P[8,5] *)
    rMPC_P_8_6                 : REAL := 0.0;   (* MPC Terminal Weight P[8,6] *)
    rMPC_P_8_7                 : REAL := 0.0;   (* MPC Terminal Weight P[8,7] *)
    rMPC_P_8_8                 : REAL := 0.0;   (* MPC Terminal Weight P[8,8] *)

    (* Unrolled MPC Horizon Trajectory Variables (Horizon N=8) *)
    rMPC_X_0_1                 : REAL := 0.0;   (* State x[1] at horizon step 0 *)
    rMPC_X_Ref_0_1             : REAL := 0.0;   (* Reference state r[1] at horizon step 0 *)
    rMPC_Lambda_0_1            : REAL := 0.0;   (* Adjoint costate lambda[1] at step 0 *)
    rMPC_X_0_2                 : REAL := 0.0;   (* State x[2] at horizon step 0 *)
    rMPC_X_Ref_0_2             : REAL := 0.0;   (* Reference state r[2] at horizon step 0 *)
    rMPC_Lambda_0_2            : REAL := 0.0;   (* Adjoint costate lambda[2] at step 0 *)
    rMPC_X_0_3                 : REAL := 0.0;   (* State x[3] at horizon step 0 *)
    rMPC_X_Ref_0_3             : REAL := 0.0;   (* Reference state r[3] at horizon step 0 *)
    rMPC_Lambda_0_3            : REAL := 0.0;   (* Adjoint costate lambda[3] at step 0 *)
    rMPC_X_0_4                 : REAL := 0.0;   (* State x[4] at horizon step 0 *)
    rMPC_X_Ref_0_4             : REAL := 0.0;   (* Reference state r[4] at horizon step 0 *)
    rMPC_Lambda_0_4            : REAL := 0.0;   (* Adjoint costate lambda[4] at step 0 *)
    rMPC_X_0_5                 : REAL := 0.0;   (* State x[5] at horizon step 0 *)
    rMPC_X_Ref_0_5             : REAL := 0.0;   (* Reference state r[5] at horizon step 0 *)
    rMPC_Lambda_0_5            : REAL := 0.0;   (* Adjoint costate lambda[5] at step 0 *)
    rMPC_X_0_6                 : REAL := 0.0;   (* State x[6] at horizon step 0 *)
    rMPC_X_Ref_0_6             : REAL := 0.0;   (* Reference state r[6] at horizon step 0 *)
    rMPC_Lambda_0_6            : REAL := 0.0;   (* Adjoint costate lambda[6] at step 0 *)
    rMPC_X_0_7                 : REAL := 0.0;   (* State x[7] at horizon step 0 *)
    rMPC_X_Ref_0_7             : REAL := 0.0;   (* Reference state r[7] at horizon step 0 *)
    rMPC_Lambda_0_7            : REAL := 0.0;   (* Adjoint costate lambda[7] at step 0 *)
    rMPC_X_0_8                 : REAL := 0.0;   (* State x[8] at horizon step 0 *)
    rMPC_X_Ref_0_8             : REAL := 0.0;   (* Reference state r[8] at horizon step 0 *)
    rMPC_Lambda_0_8            : REAL := 0.0;   (* Adjoint costate lambda[8] at step 0 *)
    rMPC_U_0_1             : REAL := 0.0;   (* Control u[1] at horizon step 0 *)
    rMPC_GradU_0_1         : REAL := 0.0;   (* Control gradient grad_u[1] at step 0 *)
    rMPC_U_0_2             : REAL := 0.0;   (* Control u[2] at horizon step 0 *)
    rMPC_GradU_0_2         : REAL := 0.0;   (* Control gradient grad_u[2] at step 0 *)
    rMPC_U_0_3             : REAL := 0.0;   (* Control u[3] at horizon step 0 *)
    rMPC_GradU_0_3         : REAL := 0.0;   (* Control gradient grad_u[3] at step 0 *)
    rMPC_U_0_4             : REAL := 0.0;   (* Control u[4] at horizon step 0 *)
    rMPC_GradU_0_4         : REAL := 0.0;   (* Control gradient grad_u[4] at step 0 *)
    rMPC_U_0_5             : REAL := 0.0;   (* Control u[5] at horizon step 0 *)
    rMPC_GradU_0_5         : REAL := 0.0;   (* Control gradient grad_u[5] at step 0 *)
    rMPC_U_0_6             : REAL := 0.0;   (* Control u[6] at horizon step 0 *)
    rMPC_GradU_0_6         : REAL := 0.0;   (* Control gradient grad_u[6] at step 0 *)
    rMPC_X_1_1                 : REAL := 0.0;   (* State x[1] at horizon step 1 *)
    rMPC_X_Ref_1_1             : REAL := 0.0;   (* Reference state r[1] at horizon step 1 *)
    rMPC_Lambda_1_1            : REAL := 0.0;   (* Adjoint costate lambda[1] at step 1 *)
    rMPC_X_1_2                 : REAL := 0.0;   (* State x[2] at horizon step 1 *)
    rMPC_X_Ref_1_2             : REAL := 0.0;   (* Reference state r[2] at horizon step 1 *)
    rMPC_Lambda_1_2            : REAL := 0.0;   (* Adjoint costate lambda[2] at step 1 *)
    rMPC_X_1_3                 : REAL := 0.0;   (* State x[3] at horizon step 1 *)
    rMPC_X_Ref_1_3             : REAL := 0.0;   (* Reference state r[3] at horizon step 1 *)
    rMPC_Lambda_1_3            : REAL := 0.0;   (* Adjoint costate lambda[3] at step 1 *)
    rMPC_X_1_4                 : REAL := 0.0;   (* State x[4] at horizon step 1 *)
    rMPC_X_Ref_1_4             : REAL := 0.0;   (* Reference state r[4] at horizon step 1 *)
    rMPC_Lambda_1_4            : REAL := 0.0;   (* Adjoint costate lambda[4] at step 1 *)
    rMPC_X_1_5                 : REAL := 0.0;   (* State x[5] at horizon step 1 *)
    rMPC_X_Ref_1_5             : REAL := 0.0;   (* Reference state r[5] at horizon step 1 *)
    rMPC_Lambda_1_5            : REAL := 0.0;   (* Adjoint costate lambda[5] at step 1 *)
    rMPC_X_1_6                 : REAL := 0.0;   (* State x[6] at horizon step 1 *)
    rMPC_X_Ref_1_6             : REAL := 0.0;   (* Reference state r[6] at horizon step 1 *)
    rMPC_Lambda_1_6            : REAL := 0.0;   (* Adjoint costate lambda[6] at step 1 *)
    rMPC_X_1_7                 : REAL := 0.0;   (* State x[7] at horizon step 1 *)
    rMPC_X_Ref_1_7             : REAL := 0.0;   (* Reference state r[7] at horizon step 1 *)
    rMPC_Lambda_1_7            : REAL := 0.0;   (* Adjoint costate lambda[7] at step 1 *)
    rMPC_X_1_8                 : REAL := 0.0;   (* State x[8] at horizon step 1 *)
    rMPC_X_Ref_1_8             : REAL := 0.0;   (* Reference state r[8] at horizon step 1 *)
    rMPC_Lambda_1_8            : REAL := 0.0;   (* Adjoint costate lambda[8] at step 1 *)
    rMPC_U_1_1             : REAL := 0.0;   (* Control u[1] at horizon step 1 *)
    rMPC_GradU_1_1         : REAL := 0.0;   (* Control gradient grad_u[1] at step 1 *)
    rMPC_U_1_2             : REAL := 0.0;   (* Control u[2] at horizon step 1 *)
    rMPC_GradU_1_2         : REAL := 0.0;   (* Control gradient grad_u[2] at step 1 *)
    rMPC_U_1_3             : REAL := 0.0;   (* Control u[3] at horizon step 1 *)
    rMPC_GradU_1_3         : REAL := 0.0;   (* Control gradient grad_u[3] at step 1 *)
    rMPC_U_1_4             : REAL := 0.0;   (* Control u[4] at horizon step 1 *)
    rMPC_GradU_1_4         : REAL := 0.0;   (* Control gradient grad_u[4] at step 1 *)
    rMPC_U_1_5             : REAL := 0.0;   (* Control u[5] at horizon step 1 *)
    rMPC_GradU_1_5         : REAL := 0.0;   (* Control gradient grad_u[5] at step 1 *)
    rMPC_U_1_6             : REAL := 0.0;   (* Control u[6] at horizon step 1 *)
    rMPC_GradU_1_6         : REAL := 0.0;   (* Control gradient grad_u[6] at step 1 *)
    rMPC_X_2_1                 : REAL := 0.0;   (* State x[1] at horizon step 2 *)
    rMPC_X_Ref_2_1             : REAL := 0.0;   (* Reference state r[1] at horizon step 2 *)
    rMPC_Lambda_2_1            : REAL := 0.0;   (* Adjoint costate lambda[1] at step 2 *)
    rMPC_X_2_2                 : REAL := 0.0;   (* State x[2] at horizon step 2 *)
    rMPC_X_Ref_2_2             : REAL := 0.0;   (* Reference state r[2] at horizon step 2 *)
    rMPC_Lambda_2_2            : REAL := 0.0;   (* Adjoint costate lambda[2] at step 2 *)
    rMPC_X_2_3                 : REAL := 0.0;   (* State x[3] at horizon step 2 *)
    rMPC_X_Ref_2_3             : REAL := 0.0;   (* Reference state r[3] at horizon step 2 *)
    rMPC_Lambda_2_3            : REAL := 0.0;   (* Adjoint costate lambda[3] at step 2 *)
    rMPC_X_2_4                 : REAL := 0.0;   (* State x[4] at horizon step 2 *)
    rMPC_X_Ref_2_4             : REAL := 0.0;   (* Reference state r[4] at horizon step 2 *)
    rMPC_Lambda_2_4            : REAL := 0.0;   (* Adjoint costate lambda[4] at step 2 *)
    rMPC_X_2_5                 : REAL := 0.0;   (* State x[5] at horizon step 2 *)
    rMPC_X_Ref_2_5             : REAL := 0.0;   (* Reference state r[5] at horizon step 2 *)
    rMPC_Lambda_2_5            : REAL := 0.0;   (* Adjoint costate lambda[5] at step 2 *)
    rMPC_X_2_6                 : REAL := 0.0;   (* State x[6] at horizon step 2 *)
    rMPC_X_Ref_2_6             : REAL := 0.0;   (* Reference state r[6] at horizon step 2 *)
    rMPC_Lambda_2_6            : REAL := 0.0;   (* Adjoint costate lambda[6] at step 2 *)
    rMPC_X_2_7                 : REAL := 0.0;   (* State x[7] at horizon step 2 *)
    rMPC_X_Ref_2_7             : REAL := 0.0;   (* Reference state r[7] at horizon step 2 *)
    rMPC_Lambda_2_7            : REAL := 0.0;   (* Adjoint costate lambda[7] at step 2 *)
    rMPC_X_2_8                 : REAL := 0.0;   (* State x[8] at horizon step 2 *)
    rMPC_X_Ref_2_8             : REAL := 0.0;   (* Reference state r[8] at horizon step 2 *)
    rMPC_Lambda_2_8            : REAL := 0.0;   (* Adjoint costate lambda[8] at step 2 *)
    rMPC_U_2_1             : REAL := 0.0;   (* Control u[1] at horizon step 2 *)
    rMPC_GradU_2_1         : REAL := 0.0;   (* Control gradient grad_u[1] at step 2 *)
    rMPC_U_2_2             : REAL := 0.0;   (* Control u[2] at horizon step 2 *)
    rMPC_GradU_2_2         : REAL := 0.0;   (* Control gradient grad_u[2] at step 2 *)
    rMPC_U_2_3             : REAL := 0.0;   (* Control u[3] at horizon step 2 *)
    rMPC_GradU_2_3         : REAL := 0.0;   (* Control gradient grad_u[3] at step 2 *)
    rMPC_U_2_4             : REAL := 0.0;   (* Control u[4] at horizon step 2 *)
    rMPC_GradU_2_4         : REAL := 0.0;   (* Control gradient grad_u[4] at step 2 *)
    rMPC_U_2_5             : REAL := 0.0;   (* Control u[5] at horizon step 2 *)
    rMPC_GradU_2_5         : REAL := 0.0;   (* Control gradient grad_u[5] at step 2 *)
    rMPC_U_2_6             : REAL := 0.0;   (* Control u[6] at horizon step 2 *)
    rMPC_GradU_2_6         : REAL := 0.0;   (* Control gradient grad_u[6] at step 2 *)
    rMPC_X_3_1                 : REAL := 0.0;   (* State x[1] at horizon step 3 *)
    rMPC_X_Ref_3_1             : REAL := 0.0;   (* Reference state r[1] at horizon step 3 *)
    rMPC_Lambda_3_1            : REAL := 0.0;   (* Adjoint costate lambda[1] at step 3 *)
    rMPC_X_3_2                 : REAL := 0.0;   (* State x[2] at horizon step 3 *)
    rMPC_X_Ref_3_2             : REAL := 0.0;   (* Reference state r[2] at horizon step 3 *)
    rMPC_Lambda_3_2            : REAL := 0.0;   (* Adjoint costate lambda[2] at step 3 *)
    rMPC_X_3_3                 : REAL := 0.0;   (* State x[3] at horizon step 3 *)
    rMPC_X_Ref_3_3             : REAL := 0.0;   (* Reference state r[3] at horizon step 3 *)
    rMPC_Lambda_3_3            : REAL := 0.0;   (* Adjoint costate lambda[3] at step 3 *)
    rMPC_X_3_4                 : REAL := 0.0;   (* State x[4] at horizon step 3 *)
    rMPC_X_Ref_3_4             : REAL := 0.0;   (* Reference state r[4] at horizon step 3 *)
    rMPC_Lambda_3_4            : REAL := 0.0;   (* Adjoint costate lambda[4] at step 3 *)
    rMPC_X_3_5                 : REAL := 0.0;   (* State x[5] at horizon step 3 *)
    rMPC_X_Ref_3_5             : REAL := 0.0;   (* Reference state r[5] at horizon step 3 *)
    rMPC_Lambda_3_5            : REAL := 0.0;   (* Adjoint costate lambda[5] at step 3 *)
    rMPC_X_3_6                 : REAL := 0.0;   (* State x[6] at horizon step 3 *)
    rMPC_X_Ref_3_6             : REAL := 0.0;   (* Reference state r[6] at horizon step 3 *)
    rMPC_Lambda_3_6            : REAL := 0.0;   (* Adjoint costate lambda[6] at step 3 *)
    rMPC_X_3_7                 : REAL := 0.0;   (* State x[7] at horizon step 3 *)
    rMPC_X_Ref_3_7             : REAL := 0.0;   (* Reference state r[7] at horizon step 3 *)
    rMPC_Lambda_3_7            : REAL := 0.0;   (* Adjoint costate lambda[7] at step 3 *)
    rMPC_X_3_8                 : REAL := 0.0;   (* State x[8] at horizon step 3 *)
    rMPC_X_Ref_3_8             : REAL := 0.0;   (* Reference state r[8] at horizon step 3 *)
    rMPC_Lambda_3_8            : REAL := 0.0;   (* Adjoint costate lambda[8] at step 3 *)
    rMPC_U_3_1             : REAL := 0.0;   (* Control u[1] at horizon step 3 *)
    rMPC_GradU_3_1         : REAL := 0.0;   (* Control gradient grad_u[1] at step 3 *)
    rMPC_U_3_2             : REAL := 0.0;   (* Control u[2] at horizon step 3 *)
    rMPC_GradU_3_2         : REAL := 0.0;   (* Control gradient grad_u[2] at step 3 *)
    rMPC_U_3_3             : REAL := 0.0;   (* Control u[3] at horizon step 3 *)
    rMPC_GradU_3_3         : REAL := 0.0;   (* Control gradient grad_u[3] at step 3 *)
    rMPC_U_3_4             : REAL := 0.0;   (* Control u[4] at horizon step 3 *)
    rMPC_GradU_3_4         : REAL := 0.0;   (* Control gradient grad_u[4] at step 3 *)
    rMPC_U_3_5             : REAL := 0.0;   (* Control u[5] at horizon step 3 *)
    rMPC_GradU_3_5         : REAL := 0.0;   (* Control gradient grad_u[5] at step 3 *)
    rMPC_U_3_6             : REAL := 0.0;   (* Control u[6] at horizon step 3 *)
    rMPC_GradU_3_6         : REAL := 0.0;   (* Control gradient grad_u[6] at step 3 *)
    rMPC_X_4_1                 : REAL := 0.0;   (* State x[1] at horizon step 4 *)
    rMPC_X_Ref_4_1             : REAL := 0.0;   (* Reference state r[1] at horizon step 4 *)
    rMPC_Lambda_4_1            : REAL := 0.0;   (* Adjoint costate lambda[1] at step 4 *)
    rMPC_X_4_2                 : REAL := 0.0;   (* State x[2] at horizon step 4 *)
    rMPC_X_Ref_4_2             : REAL := 0.0;   (* Reference state r[2] at horizon step 4 *)
    rMPC_Lambda_4_2            : REAL := 0.0;   (* Adjoint costate lambda[2] at step 4 *)
    rMPC_X_4_3                 : REAL := 0.0;   (* State x[3] at horizon step 4 *)
    rMPC_X_Ref_4_3             : REAL := 0.0;   (* Reference state r[3] at horizon step 4 *)
    rMPC_Lambda_4_3            : REAL := 0.0;   (* Adjoint costate lambda[3] at step 4 *)
    rMPC_X_4_4                 : REAL := 0.0;   (* State x[4] at horizon step 4 *)
    rMPC_X_Ref_4_4             : REAL := 0.0;   (* Reference state r[4] at horizon step 4 *)
    rMPC_Lambda_4_4            : REAL := 0.0;   (* Adjoint costate lambda[4] at step 4 *)
    rMPC_X_4_5                 : REAL := 0.0;   (* State x[5] at horizon step 4 *)
    rMPC_X_Ref_4_5             : REAL := 0.0;   (* Reference state r[5] at horizon step 4 *)
    rMPC_Lambda_4_5            : REAL := 0.0;   (* Adjoint costate lambda[5] at step 4 *)
    rMPC_X_4_6                 : REAL := 0.0;   (* State x[6] at horizon step 4 *)
    rMPC_X_Ref_4_6             : REAL := 0.0;   (* Reference state r[6] at horizon step 4 *)
    rMPC_Lambda_4_6            : REAL := 0.0;   (* Adjoint costate lambda[6] at step 4 *)
    rMPC_X_4_7                 : REAL := 0.0;   (* State x[7] at horizon step 4 *)
    rMPC_X_Ref_4_7             : REAL := 0.0;   (* Reference state r[7] at horizon step 4 *)
    rMPC_Lambda_4_7            : REAL := 0.0;   (* Adjoint costate lambda[7] at step 4 *)
    rMPC_X_4_8                 : REAL := 0.0;   (* State x[8] at horizon step 4 *)
    rMPC_X_Ref_4_8             : REAL := 0.0;   (* Reference state r[8] at horizon step 4 *)
    rMPC_Lambda_4_8            : REAL := 0.0;   (* Adjoint costate lambda[8] at step 4 *)
    rMPC_U_4_1             : REAL := 0.0;   (* Control u[1] at horizon step 4 *)
    rMPC_GradU_4_1         : REAL := 0.0;   (* Control gradient grad_u[1] at step 4 *)
    rMPC_U_4_2             : REAL := 0.0;   (* Control u[2] at horizon step 4 *)
    rMPC_GradU_4_2         : REAL := 0.0;   (* Control gradient grad_u[2] at step 4 *)
    rMPC_U_4_3             : REAL := 0.0;   (* Control u[3] at horizon step 4 *)
    rMPC_GradU_4_3         : REAL := 0.0;   (* Control gradient grad_u[3] at step 4 *)
    rMPC_U_4_4             : REAL := 0.0;   (* Control u[4] at horizon step 4 *)
    rMPC_GradU_4_4         : REAL := 0.0;   (* Control gradient grad_u[4] at step 4 *)
    rMPC_U_4_5             : REAL := 0.0;   (* Control u[5] at horizon step 4 *)
    rMPC_GradU_4_5         : REAL := 0.0;   (* Control gradient grad_u[5] at step 4 *)
    rMPC_U_4_6             : REAL := 0.0;   (* Control u[6] at horizon step 4 *)
    rMPC_GradU_4_6         : REAL := 0.0;   (* Control gradient grad_u[6] at step 4 *)
    rMPC_X_5_1                 : REAL := 0.0;   (* State x[1] at horizon step 5 *)
    rMPC_X_Ref_5_1             : REAL := 0.0;   (* Reference state r[1] at horizon step 5 *)
    rMPC_Lambda_5_1            : REAL := 0.0;   (* Adjoint costate lambda[1] at step 5 *)
    rMPC_X_5_2                 : REAL := 0.0;   (* State x[2] at horizon step 5 *)
    rMPC_X_Ref_5_2             : REAL := 0.0;   (* Reference state r[2] at horizon step 5 *)
    rMPC_Lambda_5_2            : REAL := 0.0;   (* Adjoint costate lambda[2] at step 5 *)
    rMPC_X_5_3                 : REAL := 0.0;   (* State x[3] at horizon step 5 *)
    rMPC_X_Ref_5_3             : REAL := 0.0;   (* Reference state r[3] at horizon step 5 *)
    rMPC_Lambda_5_3            : REAL := 0.0;   (* Adjoint costate lambda[3] at step 5 *)
    rMPC_X_5_4                 : REAL := 0.0;   (* State x[4] at horizon step 5 *)
    rMPC_X_Ref_5_4             : REAL := 0.0;   (* Reference state r[4] at horizon step 5 *)
    rMPC_Lambda_5_4            : REAL := 0.0;   (* Adjoint costate lambda[4] at step 5 *)
    rMPC_X_5_5                 : REAL := 0.0;   (* State x[5] at horizon step 5 *)
    rMPC_X_Ref_5_5             : REAL := 0.0;   (* Reference state r[5] at horizon step 5 *)
    rMPC_Lambda_5_5            : REAL := 0.0;   (* Adjoint costate lambda[5] at step 5 *)
    rMPC_X_5_6                 : REAL := 0.0;   (* State x[6] at horizon step 5 *)
    rMPC_X_Ref_5_6             : REAL := 0.0;   (* Reference state r[6] at horizon step 5 *)
    rMPC_Lambda_5_6            : REAL := 0.0;   (* Adjoint costate lambda[6] at step 5 *)
    rMPC_X_5_7                 : REAL := 0.0;   (* State x[7] at horizon step 5 *)
    rMPC_X_Ref_5_7             : REAL := 0.0;   (* Reference state r[7] at horizon step 5 *)
    rMPC_Lambda_5_7            : REAL := 0.0;   (* Adjoint costate lambda[7] at step 5 *)
    rMPC_X_5_8                 : REAL := 0.0;   (* State x[8] at horizon step 5 *)
    rMPC_X_Ref_5_8             : REAL := 0.0;   (* Reference state r[8] at horizon step 5 *)
    rMPC_Lambda_5_8            : REAL := 0.0;   (* Adjoint costate lambda[8] at step 5 *)
    rMPC_U_5_1             : REAL := 0.0;   (* Control u[1] at horizon step 5 *)
    rMPC_GradU_5_1         : REAL := 0.0;   (* Control gradient grad_u[1] at step 5 *)
    rMPC_U_5_2             : REAL := 0.0;   (* Control u[2] at horizon step 5 *)
    rMPC_GradU_5_2         : REAL := 0.0;   (* Control gradient grad_u[2] at step 5 *)
    rMPC_U_5_3             : REAL := 0.0;   (* Control u[3] at horizon step 5 *)
    rMPC_GradU_5_3         : REAL := 0.0;   (* Control gradient grad_u[3] at step 5 *)
    rMPC_U_5_4             : REAL := 0.0;   (* Control u[4] at horizon step 5 *)
    rMPC_GradU_5_4         : REAL := 0.0;   (* Control gradient grad_u[4] at step 5 *)
    rMPC_U_5_5             : REAL := 0.0;   (* Control u[5] at horizon step 5 *)
    rMPC_GradU_5_5         : REAL := 0.0;   (* Control gradient grad_u[5] at step 5 *)
    rMPC_U_5_6             : REAL := 0.0;   (* Control u[6] at horizon step 5 *)
    rMPC_GradU_5_6         : REAL := 0.0;   (* Control gradient grad_u[6] at step 5 *)
    rMPC_X_6_1                 : REAL := 0.0;   (* State x[1] at horizon step 6 *)
    rMPC_X_Ref_6_1             : REAL := 0.0;   (* Reference state r[1] at horizon step 6 *)
    rMPC_Lambda_6_1            : REAL := 0.0;   (* Adjoint costate lambda[1] at step 6 *)
    rMPC_X_6_2                 : REAL := 0.0;   (* State x[2] at horizon step 6 *)
    rMPC_X_Ref_6_2             : REAL := 0.0;   (* Reference state r[2] at horizon step 6 *)
    rMPC_Lambda_6_2            : REAL := 0.0;   (* Adjoint costate lambda[2] at step 6 *)
    rMPC_X_6_3                 : REAL := 0.0;   (* State x[3] at horizon step 6 *)
    rMPC_X_Ref_6_3             : REAL := 0.0;   (* Reference state r[3] at horizon step 6 *)
    rMPC_Lambda_6_3            : REAL := 0.0;   (* Adjoint costate lambda[3] at step 6 *)
    rMPC_X_6_4                 : REAL := 0.0;   (* State x[4] at horizon step 6 *)
    rMPC_X_Ref_6_4             : REAL := 0.0;   (* Reference state r[4] at horizon step 6 *)
    rMPC_Lambda_6_4            : REAL := 0.0;   (* Adjoint costate lambda[4] at step 6 *)
    rMPC_X_6_5                 : REAL := 0.0;   (* State x[5] at horizon step 6 *)
    rMPC_X_Ref_6_5             : REAL := 0.0;   (* Reference state r[5] at horizon step 6 *)
    rMPC_Lambda_6_5            : REAL := 0.0;   (* Adjoint costate lambda[5] at step 6 *)
    rMPC_X_6_6                 : REAL := 0.0;   (* State x[6] at horizon step 6 *)
    rMPC_X_Ref_6_6             : REAL := 0.0;   (* Reference state r[6] at horizon step 6 *)
    rMPC_Lambda_6_6            : REAL := 0.0;   (* Adjoint costate lambda[6] at step 6 *)
    rMPC_X_6_7                 : REAL := 0.0;   (* State x[7] at horizon step 6 *)
    rMPC_X_Ref_6_7             : REAL := 0.0;   (* Reference state r[7] at horizon step 6 *)
    rMPC_Lambda_6_7            : REAL := 0.0;   (* Adjoint costate lambda[7] at step 6 *)
    rMPC_X_6_8                 : REAL := 0.0;   (* State x[8] at horizon step 6 *)
    rMPC_X_Ref_6_8             : REAL := 0.0;   (* Reference state r[8] at horizon step 6 *)
    rMPC_Lambda_6_8            : REAL := 0.0;   (* Adjoint costate lambda[8] at step 6 *)
    rMPC_U_6_1             : REAL := 0.0;   (* Control u[1] at horizon step 6 *)
    rMPC_GradU_6_1         : REAL := 0.0;   (* Control gradient grad_u[1] at step 6 *)
    rMPC_U_6_2             : REAL := 0.0;   (* Control u[2] at horizon step 6 *)
    rMPC_GradU_6_2         : REAL := 0.0;   (* Control gradient grad_u[2] at step 6 *)
    rMPC_U_6_3             : REAL := 0.0;   (* Control u[3] at horizon step 6 *)
    rMPC_GradU_6_3         : REAL := 0.0;   (* Control gradient grad_u[3] at step 6 *)
    rMPC_U_6_4             : REAL := 0.0;   (* Control u[4] at horizon step 6 *)
    rMPC_GradU_6_4         : REAL := 0.0;   (* Control gradient grad_u[4] at step 6 *)
    rMPC_U_6_5             : REAL := 0.0;   (* Control u[5] at horizon step 6 *)
    rMPC_GradU_6_5         : REAL := 0.0;   (* Control gradient grad_u[5] at step 6 *)
    rMPC_U_6_6             : REAL := 0.0;   (* Control u[6] at horizon step 6 *)
    rMPC_GradU_6_6         : REAL := 0.0;   (* Control gradient grad_u[6] at step 6 *)
    rMPC_X_7_1                 : REAL := 0.0;   (* State x[1] at horizon step 7 *)
    rMPC_X_Ref_7_1             : REAL := 0.0;   (* Reference state r[1] at horizon step 7 *)
    rMPC_Lambda_7_1            : REAL := 0.0;   (* Adjoint costate lambda[1] at step 7 *)
    rMPC_X_7_2                 : REAL := 0.0;   (* State x[2] at horizon step 7 *)
    rMPC_X_Ref_7_2             : REAL := 0.0;   (* Reference state r[2] at horizon step 7 *)
    rMPC_Lambda_7_2            : REAL := 0.0;   (* Adjoint costate lambda[2] at step 7 *)
    rMPC_X_7_3                 : REAL := 0.0;   (* State x[3] at horizon step 7 *)
    rMPC_X_Ref_7_3             : REAL := 0.0;   (* Reference state r[3] at horizon step 7 *)
    rMPC_Lambda_7_3            : REAL := 0.0;   (* Adjoint costate lambda[3] at step 7 *)
    rMPC_X_7_4                 : REAL := 0.0;   (* State x[4] at horizon step 7 *)
    rMPC_X_Ref_7_4             : REAL := 0.0;   (* Reference state r[4] at horizon step 7 *)
    rMPC_Lambda_7_4            : REAL := 0.0;   (* Adjoint costate lambda[4] at step 7 *)
    rMPC_X_7_5                 : REAL := 0.0;   (* State x[5] at horizon step 7 *)
    rMPC_X_Ref_7_5             : REAL := 0.0;   (* Reference state r[5] at horizon step 7 *)
    rMPC_Lambda_7_5            : REAL := 0.0;   (* Adjoint costate lambda[5] at step 7 *)
    rMPC_X_7_6                 : REAL := 0.0;   (* State x[6] at horizon step 7 *)
    rMPC_X_Ref_7_6             : REAL := 0.0;   (* Reference state r[6] at horizon step 7 *)
    rMPC_Lambda_7_6            : REAL := 0.0;   (* Adjoint costate lambda[6] at step 7 *)
    rMPC_X_7_7                 : REAL := 0.0;   (* State x[7] at horizon step 7 *)
    rMPC_X_Ref_7_7             : REAL := 0.0;   (* Reference state r[7] at horizon step 7 *)
    rMPC_Lambda_7_7            : REAL := 0.0;   (* Adjoint costate lambda[7] at step 7 *)
    rMPC_X_7_8                 : REAL := 0.0;   (* State x[8] at horizon step 7 *)
    rMPC_X_Ref_7_8             : REAL := 0.0;   (* Reference state r[8] at horizon step 7 *)
    rMPC_Lambda_7_8            : REAL := 0.0;   (* Adjoint costate lambda[8] at step 7 *)
    rMPC_U_7_1             : REAL := 0.0;   (* Control u[1] at horizon step 7 *)
    rMPC_GradU_7_1         : REAL := 0.0;   (* Control gradient grad_u[1] at step 7 *)
    rMPC_U_7_2             : REAL := 0.0;   (* Control u[2] at horizon step 7 *)
    rMPC_GradU_7_2         : REAL := 0.0;   (* Control gradient grad_u[2] at step 7 *)
    rMPC_U_7_3             : REAL := 0.0;   (* Control u[3] at horizon step 7 *)
    rMPC_GradU_7_3         : REAL := 0.0;   (* Control gradient grad_u[3] at step 7 *)
    rMPC_U_7_4             : REAL := 0.0;   (* Control u[4] at horizon step 7 *)
    rMPC_GradU_7_4         : REAL := 0.0;   (* Control gradient grad_u[4] at step 7 *)
    rMPC_U_7_5             : REAL := 0.0;   (* Control u[5] at horizon step 7 *)
    rMPC_GradU_7_5         : REAL := 0.0;   (* Control gradient grad_u[5] at step 7 *)
    rMPC_U_7_6             : REAL := 0.0;   (* Control u[6] at horizon step 7 *)
    rMPC_GradU_7_6         : REAL := 0.0;   (* Control gradient grad_u[6] at step 7 *)
    rMPC_X_8_1                 : REAL := 0.0;   (* State x[1] at horizon step 8 *)
    rMPC_X_Ref_8_1             : REAL := 0.0;   (* Reference state r[1] at horizon step 8 *)
    rMPC_Lambda_8_1            : REAL := 0.0;   (* Adjoint costate lambda[1] at step 8 *)
    rMPC_X_8_2                 : REAL := 0.0;   (* State x[2] at horizon step 8 *)
    rMPC_X_Ref_8_2             : REAL := 0.0;   (* Reference state r[2] at horizon step 8 *)
    rMPC_Lambda_8_2            : REAL := 0.0;   (* Adjoint costate lambda[2] at step 8 *)
    rMPC_X_8_3                 : REAL := 0.0;   (* State x[3] at horizon step 8 *)
    rMPC_X_Ref_8_3             : REAL := 0.0;   (* Reference state r[3] at horizon step 8 *)
    rMPC_Lambda_8_3            : REAL := 0.0;   (* Adjoint costate lambda[3] at step 8 *)
    rMPC_X_8_4                 : REAL := 0.0;   (* State x[4] at horizon step 8 *)
    rMPC_X_Ref_8_4             : REAL := 0.0;   (* Reference state r[4] at horizon step 8 *)
    rMPC_Lambda_8_4            : REAL := 0.0;   (* Adjoint costate lambda[4] at step 8 *)
    rMPC_X_8_5                 : REAL := 0.0;   (* State x[5] at horizon step 8 *)
    rMPC_X_Ref_8_5             : REAL := 0.0;   (* Reference state r[5] at horizon step 8 *)
    rMPC_Lambda_8_5            : REAL := 0.0;   (* Adjoint costate lambda[5] at step 8 *)
    rMPC_X_8_6                 : REAL := 0.0;   (* State x[6] at horizon step 8 *)
    rMPC_X_Ref_8_6             : REAL := 0.0;   (* Reference state r[6] at horizon step 8 *)
    rMPC_Lambda_8_6            : REAL := 0.0;   (* Adjoint costate lambda[6] at step 8 *)
    rMPC_X_8_7                 : REAL := 0.0;   (* State x[7] at horizon step 8 *)
    rMPC_X_Ref_8_7             : REAL := 0.0;   (* Reference state r[7] at horizon step 8 *)
    rMPC_Lambda_8_7            : REAL := 0.0;   (* Adjoint costate lambda[7] at step 8 *)
    rMPC_X_8_8                 : REAL := 0.0;   (* State x[8] at horizon step 8 *)
    rMPC_X_Ref_8_8             : REAL := 0.0;   (* Reference state r[8] at horizon step 8 *)
    rMPC_Lambda_8_8            : REAL := 0.0;   (* Adjoint costate lambda[8] at step 8 *)

    (* --- PHYSICAL CONSTANTS & FLUID DYNAMICS PROPERTIES --- *)
    rConst_Pi                     : REAL := 3.14159265; (* Archimedes geometric constant Pi [-] *)
    rConst_KinematicVisc_UPW      : REAL := 1.004E-6;  (* UPW kinematic viscosity at 20 C [m2/s] *)
    rConst_Density_UPW            : REAL := 998.2;     (* Deaerated ultra-pure water density [kg/m3] *)
    rConst_SurfaceTension_UPW     : REAL := 72.8E-3;   (* Pure water surface tension at 20 C [N/m] *)
    rConst_SurfaceTension_IPA     : REAL := 21.7E-3;   (* Isopropyl alcohol surface tension at 20 C [N/m] *)
    rConst_SpeedOfSound_UPW       : REAL := 1482.0;    (* Acoustic speed of sound in water [m/s] *)
    rConst_CavitationThreshold_W  : REAL := 0.85;      (* Acoustic cavitation inception threshold [W/cm2] *)
    rConst_RayleighBubbleRadius0  : REAL := 3.5E-6;    (* Equilibrium micro-bubble initial radius [m] *)
    rConst_EtchRateCoeff_DHF      : REAL := 0.045;     (* 1:100 Dilute HF silicon oxide etch rate [nm/s] *)

    (* --- ROLLING 50-WAFER STATISTICAL PROCESS CONTROL (SPC) BUFFERS --- *)
    rSPC_EtchDepth_Buffer_1     : REAL := 2.50;  (* Wafer #1 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_1           : REAL := 99.5;  (* Wafer #1 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_1   : REAL := 3.0;   (* Wafer #1 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_2     : REAL := 2.50;  (* Wafer #2 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_2           : REAL := 99.5;  (* Wafer #2 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_2   : REAL := 3.0;   (* Wafer #2 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_3     : REAL := 2.50;  (* Wafer #3 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_3           : REAL := 99.5;  (* Wafer #3 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_3   : REAL := 3.0;   (* Wafer #3 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_4     : REAL := 2.50;  (* Wafer #4 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_4           : REAL := 99.5;  (* Wafer #4 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_4   : REAL := 3.0;   (* Wafer #4 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_5     : REAL := 2.50;  (* Wafer #5 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_5           : REAL := 99.5;  (* Wafer #5 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_5   : REAL := 3.0;   (* Wafer #5 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_6     : REAL := 2.50;  (* Wafer #6 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_6           : REAL := 99.5;  (* Wafer #6 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_6   : REAL := 3.0;   (* Wafer #6 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_7     : REAL := 2.50;  (* Wafer #7 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_7           : REAL := 99.5;  (* Wafer #7 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_7   : REAL := 3.0;   (* Wafer #7 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_8     : REAL := 2.50;  (* Wafer #8 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_8           : REAL := 99.5;  (* Wafer #8 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_8   : REAL := 3.0;   (* Wafer #8 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_9     : REAL := 2.50;  (* Wafer #9 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_9           : REAL := 99.5;  (* Wafer #9 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_9   : REAL := 3.0;   (* Wafer #9 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_10     : REAL := 2.50;  (* Wafer #10 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_10           : REAL := 99.5;  (* Wafer #10 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_10   : REAL := 3.0;   (* Wafer #10 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_11     : REAL := 2.50;  (* Wafer #11 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_11           : REAL := 99.5;  (* Wafer #11 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_11   : REAL := 3.0;   (* Wafer #11 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_12     : REAL := 2.50;  (* Wafer #12 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_12           : REAL := 99.5;  (* Wafer #12 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_12   : REAL := 3.0;   (* Wafer #12 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_13     : REAL := 2.50;  (* Wafer #13 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_13           : REAL := 99.5;  (* Wafer #13 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_13   : REAL := 3.0;   (* Wafer #13 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_14     : REAL := 2.50;  (* Wafer #14 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_14           : REAL := 99.5;  (* Wafer #14 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_14   : REAL := 3.0;   (* Wafer #14 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_15     : REAL := 2.50;  (* Wafer #15 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_15           : REAL := 99.5;  (* Wafer #15 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_15   : REAL := 3.0;   (* Wafer #15 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_16     : REAL := 2.50;  (* Wafer #16 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_16           : REAL := 99.5;  (* Wafer #16 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_16   : REAL := 3.0;   (* Wafer #16 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_17     : REAL := 2.50;  (* Wafer #17 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_17           : REAL := 99.5;  (* Wafer #17 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_17   : REAL := 3.0;   (* Wafer #17 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_18     : REAL := 2.50;  (* Wafer #18 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_18           : REAL := 99.5;  (* Wafer #18 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_18   : REAL := 3.0;   (* Wafer #18 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_19     : REAL := 2.50;  (* Wafer #19 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_19           : REAL := 99.5;  (* Wafer #19 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_19   : REAL := 3.0;   (* Wafer #19 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_20     : REAL := 2.50;  (* Wafer #20 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_20           : REAL := 99.5;  (* Wafer #20 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_20   : REAL := 3.0;   (* Wafer #20 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_21     : REAL := 2.50;  (* Wafer #21 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_21           : REAL := 99.5;  (* Wafer #21 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_21   : REAL := 3.0;   (* Wafer #21 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_22     : REAL := 2.50;  (* Wafer #22 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_22           : REAL := 99.5;  (* Wafer #22 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_22   : REAL := 3.0;   (* Wafer #22 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_23     : REAL := 2.50;  (* Wafer #23 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_23           : REAL := 99.5;  (* Wafer #23 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_23   : REAL := 3.0;   (* Wafer #23 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_24     : REAL := 2.50;  (* Wafer #24 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_24           : REAL := 99.5;  (* Wafer #24 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_24   : REAL := 3.0;   (* Wafer #24 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_25     : REAL := 2.50;  (* Wafer #25 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_25           : REAL := 99.5;  (* Wafer #25 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_25   : REAL := 3.0;   (* Wafer #25 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_26     : REAL := 2.50;  (* Wafer #26 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_26           : REAL := 99.5;  (* Wafer #26 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_26   : REAL := 3.0;   (* Wafer #26 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_27     : REAL := 2.50;  (* Wafer #27 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_27           : REAL := 99.5;  (* Wafer #27 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_27   : REAL := 3.0;   (* Wafer #27 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_28     : REAL := 2.50;  (* Wafer #28 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_28           : REAL := 99.5;  (* Wafer #28 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_28   : REAL := 3.0;   (* Wafer #28 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_29     : REAL := 2.50;  (* Wafer #29 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_29           : REAL := 99.5;  (* Wafer #29 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_29   : REAL := 3.0;   (* Wafer #29 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_30     : REAL := 2.50;  (* Wafer #30 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_30           : REAL := 99.5;  (* Wafer #30 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_30   : REAL := 3.0;   (* Wafer #30 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_31     : REAL := 2.50;  (* Wafer #31 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_31           : REAL := 99.5;  (* Wafer #31 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_31   : REAL := 3.0;   (* Wafer #31 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_32     : REAL := 2.50;  (* Wafer #32 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_32           : REAL := 99.5;  (* Wafer #32 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_32   : REAL := 3.0;   (* Wafer #32 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_33     : REAL := 2.50;  (* Wafer #33 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_33           : REAL := 99.5;  (* Wafer #33 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_33   : REAL := 3.0;   (* Wafer #33 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_34     : REAL := 2.50;  (* Wafer #34 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_34           : REAL := 99.5;  (* Wafer #34 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_34   : REAL := 3.0;   (* Wafer #34 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_35     : REAL := 2.50;  (* Wafer #35 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_35           : REAL := 99.5;  (* Wafer #35 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_35   : REAL := 3.0;   (* Wafer #35 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_36     : REAL := 2.50;  (* Wafer #36 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_36           : REAL := 99.5;  (* Wafer #36 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_36   : REAL := 3.0;   (* Wafer #36 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_37     : REAL := 2.50;  (* Wafer #37 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_37           : REAL := 99.5;  (* Wafer #37 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_37   : REAL := 3.0;   (* Wafer #37 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_38     : REAL := 2.50;  (* Wafer #38 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_38           : REAL := 99.5;  (* Wafer #38 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_38   : REAL := 3.0;   (* Wafer #38 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_39     : REAL := 2.50;  (* Wafer #39 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_39           : REAL := 99.5;  (* Wafer #39 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_39   : REAL := 3.0;   (* Wafer #39 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_40     : REAL := 2.50;  (* Wafer #40 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_40           : REAL := 99.5;  (* Wafer #40 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_40   : REAL := 3.0;   (* Wafer #40 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_41     : REAL := 2.50;  (* Wafer #41 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_41           : REAL := 99.5;  (* Wafer #41 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_41   : REAL := 3.0;   (* Wafer #41 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_42     : REAL := 2.50;  (* Wafer #42 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_42           : REAL := 99.5;  (* Wafer #42 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_42   : REAL := 3.0;   (* Wafer #42 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_43     : REAL := 2.50;  (* Wafer #43 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_43           : REAL := 99.5;  (* Wafer #43 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_43   : REAL := 3.0;   (* Wafer #43 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_44     : REAL := 2.50;  (* Wafer #44 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_44           : REAL := 99.5;  (* Wafer #44 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_44   : REAL := 3.0;   (* Wafer #44 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_45     : REAL := 2.50;  (* Wafer #45 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_45           : REAL := 99.5;  (* Wafer #45 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_45   : REAL := 3.0;   (* Wafer #45 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_46     : REAL := 2.50;  (* Wafer #46 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_46           : REAL := 99.5;  (* Wafer #46 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_46   : REAL := 3.0;   (* Wafer #46 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_47     : REAL := 2.50;  (* Wafer #47 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_47           : REAL := 99.5;  (* Wafer #47 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_47   : REAL := 3.0;   (* Wafer #47 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_48     : REAL := 2.50;  (* Wafer #48 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_48           : REAL := 99.5;  (* Wafer #48 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_48   : REAL := 3.0;   (* Wafer #48 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_49     : REAL := 2.50;  (* Wafer #49 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_49           : REAL := 99.5;  (* Wafer #49 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_49   : REAL := 3.0;   (* Wafer #49 post-clean particle adders [count] *)
    rSPC_EtchDepth_Buffer_50     : REAL := 2.50;  (* Wafer #50 oxide etch depth sample [nm] *)
    rSPC_PRE_Buffer_50           : REAL := 99.5;  (* Wafer #50 particle removal efficiency [%] *)
    rSPC_DefectAdder_Buffer_50   : REAL := 3.0;   (* Wafer #50 post-clean particle adders [count] *)
    nSPC_Buffer_WriteIndex        : INT := 1;      (* Circular buffer sample write pointer [1..50] *)
    udiSPC_TotalWafersSampled     : UDINT := 0;    (* Total wafer population counter for SPC *)
    rSPC_Sum_EtchDepth            : REAL := 125.0; (* Etch depth running accumulator [nm] *)
    rSPC_SumSq_EtchDepth          : REAL := 312.5; (* Etch depth sum of squares accumulator *)
    rSPC_Sum_PRE                  : REAL := 4975.0;(* Particle removal efficiency sum [%] *)
    rSPC_Sum_DefectAdders         : REAL := 150.0; (* Particle defect adders running sum [count] *)

    (* --- PACKML FSM ENUMERATIONS, REGISTERS & PHASE TIMERS --- *)
    ePackMLState                  : DINT := 1;     (* Active PackML machine state [1=STOPPED, 3=IDLE, 6=EXECUTE...] *)
    ePackMLState_Prev             : DINT := 1;     (* Previous cycle PackML machine state *)
    bStateEntry                   : BOOL := TRUE;  (* Rising-edge one-shot flag on state entry *)
    tStateDwellTimer              : TIME := T#0S;  (* Dwell timer accumulator for active PackML state *)
    tSubPhaseDwellTimer           : TIME := T#0S;  (* Dwell timer accumulator for single-wafer sub-phase *)
    bSubPhaseComplete             : BOOL := FALSE; (* Sub-phase target criteria satisfied handshake *)

    (* --- ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM THRESHOLDS & TIMERS --- *)
    rLimit_RF_Reflected_HH        : REAL := 25.0;  (* Megasonic high-high reflected RF power trip [W] *)
    rLimit_RF_Reflected_H         : REAL := 15.0;  (* Megasonic high reflected RF warning threshold [W] *)
    rLimit_WaferTemp_HH           : REAL := 75.0;  (* Wafer surface high-high over-temperature trip [deg C] *)
    rLimit_WaferTemp_H            : REAL := 68.0;  (* Wafer surface high temperature warning [deg C] *)
    rLimit_DHF_Flow_LL            : REAL := 800.0; (* DHF acid dispense low-low starvation trip [ml/min] *)
    rLimit_DHF_Flow_L             : REAL := 1000.0;(* DHF acid dispense low flow warning [ml/min] *)
    rLimit_ExhaustOzone_HH        : REAL := 0.100; (* Exhaust duct ozone high-high toxic leak trip [ppm] *)
    rLimit_ExhaustOzone_H         : REAL := 0.050; (* Exhaust duct ozone high warning threshold [ppm] *)
    rLimit_ChamberPress_HH        : REAL := 5.0;   (* Chamber static differential pressure high-high [mbar] *)
    rLimit_ChamberPress_LL        : REAL := -15.0; (* Chamber exhaust vacuum starvation low-low [mbar] *)
    rLimit_ChuckVibration_HH      : REAL := 15.0;  (* Spindle magnetic levitation radial vibration trip [um] *)
    rLimit_PiezoTemp_HH           : REAL := 60.0;  (* Megasonic PZT transducer body over-temp trip [deg C] *)
    rAlarmDeadband_pct            : REAL := 2.5;   (* Standard ISA-18.2 deadband hysteresis band [%] *)
    tAlarmDebounceTime            : TIME := T#200MS;(* Transient alarm rejection debounce filter duration *)

    tDebounce_RF_Reflected_HH                 : TIME := T#0S;  (* Debounce timer for RF_Reflected_HH *)
    bAlarmCondition_RF_Reflected_HH           : BOOL := FALSE; (* Raw instantaneous un-debounced condition RF_Reflected_HH *)
    bAlarmLatched_RF_Reflected_HH             : BOOL := FALSE; (* Latched ISA-18.2 alarm state RF_Reflected_HH *)
    tDebounce_RF_Reflected_H                 : TIME := T#0S;  (* Debounce timer for RF_Reflected_H *)
    bAlarmCondition_RF_Reflected_H           : BOOL := FALSE; (* Raw instantaneous un-debounced condition RF_Reflected_H *)
    bAlarmLatched_RF_Reflected_H             : BOOL := FALSE; (* Latched ISA-18.2 alarm state RF_Reflected_H *)
    tDebounce_WaferTemp_HH                 : TIME := T#0S;  (* Debounce timer for WaferTemp_HH *)
    bAlarmCondition_WaferTemp_HH           : BOOL := FALSE; (* Raw instantaneous un-debounced condition WaferTemp_HH *)
    bAlarmLatched_WaferTemp_HH             : BOOL := FALSE; (* Latched ISA-18.2 alarm state WaferTemp_HH *)
    tDebounce_WaferTemp_H                 : TIME := T#0S;  (* Debounce timer for WaferTemp_H *)
    bAlarmCondition_WaferTemp_H           : BOOL := FALSE; (* Raw instantaneous un-debounced condition WaferTemp_H *)
    bAlarmLatched_WaferTemp_H             : BOOL := FALSE; (* Latched ISA-18.2 alarm state WaferTemp_H *)
    tDebounce_DHF_Flow_LL                 : TIME := T#0S;  (* Debounce timer for DHF_Flow_LL *)
    bAlarmCondition_DHF_Flow_LL           : BOOL := FALSE; (* Raw instantaneous un-debounced condition DHF_Flow_LL *)
    bAlarmLatched_DHF_Flow_LL             : BOOL := FALSE; (* Latched ISA-18.2 alarm state DHF_Flow_LL *)
    tDebounce_DHF_Flow_L                 : TIME := T#0S;  (* Debounce timer for DHF_Flow_L *)
    bAlarmCondition_DHF_Flow_L           : BOOL := FALSE; (* Raw instantaneous un-debounced condition DHF_Flow_L *)
    bAlarmLatched_DHF_Flow_L             : BOOL := FALSE; (* Latched ISA-18.2 alarm state DHF_Flow_L *)
    tDebounce_ExhaustOzone_HH                 : TIME := T#0S;  (* Debounce timer for ExhaustOzone_HH *)
    bAlarmCondition_ExhaustOzone_HH           : BOOL := FALSE; (* Raw instantaneous un-debounced condition ExhaustOzone_HH *)
    bAlarmLatched_ExhaustOzone_HH             : BOOL := FALSE; (* Latched ISA-18.2 alarm state ExhaustOzone_HH *)
    tDebounce_ExhaustOzone_H                 : TIME := T#0S;  (* Debounce timer for ExhaustOzone_H *)
    bAlarmCondition_ExhaustOzone_H           : BOOL := FALSE; (* Raw instantaneous un-debounced condition ExhaustOzone_H *)
    bAlarmLatched_ExhaustOzone_H             : BOOL := FALSE; (* Latched ISA-18.2 alarm state ExhaustOzone_H *)
    tDebounce_ChamberPress_HH                 : TIME := T#0S;  (* Debounce timer for ChamberPress_HH *)
    bAlarmCondition_ChamberPress_HH           : BOOL := FALSE; (* Raw instantaneous un-debounced condition ChamberPress_HH *)
    bAlarmLatched_ChamberPress_HH             : BOOL := FALSE; (* Latched ISA-18.2 alarm state ChamberPress_HH *)
    tDebounce_ChamberPress_LL                 : TIME := T#0S;  (* Debounce timer for ChamberPress_LL *)
    bAlarmCondition_ChamberPress_LL           : BOOL := FALSE; (* Raw instantaneous un-debounced condition ChamberPress_LL *)
    bAlarmLatched_ChamberPress_LL             : BOOL := FALSE; (* Latched ISA-18.2 alarm state ChamberPress_LL *)
    tDebounce_ChuckVibration_HH                 : TIME := T#0S;  (* Debounce timer for ChuckVibration_HH *)
    bAlarmCondition_ChuckVibration_HH           : BOOL := FALSE; (* Raw instantaneous un-debounced condition ChuckVibration_HH *)
    bAlarmLatched_ChuckVibration_HH             : BOOL := FALSE; (* Latched ISA-18.2 alarm state ChuckVibration_HH *)
    tDebounce_PiezoTemp_HH                 : TIME := T#0S;  (* Debounce timer for PiezoTemp_HH *)
    bAlarmCondition_PiezoTemp_HH           : BOOL := FALSE; (* Raw instantaneous un-debounced condition PiezoTemp_HH *)
    bAlarmLatched_PiezoTemp_HH             : BOOL := FALSE; (* Latched ISA-18.2 alarm state PiezoTemp_HH *)
    tDebounce_AcidVapor_HH                 : TIME := T#0S;  (* Debounce timer for AcidVapor_HH *)
    bAlarmCondition_AcidVapor_HH           : BOOL := FALSE; (* Raw instantaneous un-debounced condition AcidVapor_HH *)
    bAlarmLatched_AcidVapor_HH             : BOOL := FALSE; (* Latched ISA-18.2 alarm state AcidVapor_HH *)
    tDebounce_FilmRupture_Risk                 : TIME := T#0S;  (* Debounce timer for FilmRupture_Risk *)
    bAlarmCondition_FilmRupture_Risk           : BOOL := FALSE; (* Raw instantaneous un-debounced condition FilmRupture_Risk *)
    bAlarmLatched_FilmRupture_Risk             : BOOL := FALSE; (* Latched ISA-18.2 alarm state FilmRupture_Risk *)
    tDebounce_Discrepancy_General                 : TIME := T#0S;  (* Debounce timer for Discrepancy_General *)
    bAlarmCondition_Discrepancy_General           : BOOL := FALSE; (* Raw instantaneous un-debounced condition Discrepancy_General *)
    bAlarmLatched_Discrepancy_General             : BOOL := FALSE; (* Latched ISA-18.2 alarm state Discrepancy_General *)

    (* --- ISO 13849-1 CATEGORY 4 PL e SAFETY INTERLOCK VARIABLES --- *)
    bSafeDualLoop_EStopHealthy    : BOOL := FALSE; (* Evaluated dual-channel emergency stop circuit *)
    bSafeDualLoop_DoorLocked      : BOOL := FALSE; (* Evaluated dual-channel chamber door lock safety *)
    tDoorDiscrepancyTimer         : TIME := T#0S;  (* Dual-channel door sensor discrepancy timer *)
    tEStopDiscrepancyTimer        : TIME := T#0S;  (* Dual-channel E-stop contact discrepancy timer *)
    bSafetyCriticalFaultTrip      : BOOL := FALSE; (* Latching SIL 3 / PL e safety shutdown flag *)
END_VAR

(*
=========================================================================================
  PHASE 1: COLD START INITIALIZATION & SYSTEM MATRICES PARAMETERIZATION
=========================================================================================
*)
IF bStateEntry AND (ePackMLState = 1 OR ePackMLState = 3) THEN
    (* Parameterize 8x8 State-Space Discrete System Matrix A (Ts = 0.001 s) *)
    (* States: 1:LiquidFilm [um], 2:RadialVel [m/s], 3:WaferTemp [C], 4:Ozone [ppm], *)
    (*         5:EtchDepth [nm], 6:CavEnergy [W/cm2], 7:IPAGradient [%/mm], 8:Marangoni [mN] *)
    rMat_A_1_1 := 0.9850;
    rMat_A_1_2 := -0.0150;
    rMat_A_1_3 := 0.0000;
    rMat_A_1_4 := 0.0000;
    rMat_A_1_5 := 0.0000;
    rMat_A_1_6 := 0.0000;
    rMat_A_1_7 := 0.0000;
    rMat_A_1_8 := -0.0065;
    rMat_A_2_1 := 0.0080;
    rMat_A_2_2 := 0.9620;
    rMat_A_2_3 := 0.0000;
    rMat_A_2_4 := 0.0000;
    rMat_A_2_5 := 0.0000;
    rMat_A_2_6 := 0.0000;
    rMat_A_2_7 := 0.0000;
    rMat_A_2_8 := 0.0000;
    rMat_A_3_1 := 0.0000;
    rMat_A_3_2 := 0.0000;
    rMat_A_3_3 := 0.9910;
    rMat_A_3_4 := 0.0000;
    rMat_A_3_5 := 0.0000;
    rMat_A_3_6 := 0.0240;
    rMat_A_3_7 := 0.0000;
    rMat_A_3_8 := 0.0000;
    rMat_A_4_1 := 0.0000;
    rMat_A_4_2 := 0.0000;
    rMat_A_4_3 := 0.0000;
    rMat_A_4_4 := 0.9780;
    rMat_A_4_5 := 0.0000;
    rMat_A_4_6 := 0.0000;
    rMat_A_4_7 := 0.0000;
    rMat_A_4_8 := 0.0000;
    rMat_A_5_1 := 0.0000;
    rMat_A_5_2 := 0.0000;
    rMat_A_5_3 := 0.0018;
    rMat_A_5_4 := 0.0000;
    rMat_A_5_5 := 1.0000;
    rMat_A_5_6 := 0.0000;
    rMat_A_5_7 := 0.0000;
    rMat_A_5_8 := 0.0000;
    rMat_A_6_1 := 0.0000;
    rMat_A_6_2 := 0.0000;
    rMat_A_6_3 := 0.0000;
    rMat_A_6_4 := 0.0000;
    rMat_A_6_5 := 0.0000;
    rMat_A_6_6 := 0.9450;
    rMat_A_6_7 := 0.0000;
    rMat_A_6_8 := 0.0000;
    rMat_A_7_1 := 0.0000;
    rMat_A_7_2 := 0.0000;
    rMat_A_7_3 := 0.0000;
    rMat_A_7_4 := 0.0000;
    rMat_A_7_5 := 0.0000;
    rMat_A_7_6 := 0.0000;
    rMat_A_7_7 := 0.9550;
    rMat_A_7_8 := 0.0000;
    rMat_A_8_1 := 0.0000;
    rMat_A_8_2 := 0.0000;
    rMat_A_8_3 := 0.0000;
    rMat_A_8_4 := 0.0000;
    rMat_A_8_5 := 0.0000;
    rMat_A_8_6 := 0.0000;
    rMat_A_8_7 := 0.1250;
    rMat_A_8_8 := 0.9680;

    (* Parameterize Discrete Input Coupling Matrix B (8x6) *)
    (* Inputs: 1:Spindle [rpm], 2:RF_Power [W], 3:ChemFlow [ml/min], 4:ArmPos [mm], 5:IPAFlow [slm], 6:ExhaustVac [mbar] *)
    rMat_B_1_1 := -0.00025;
    rMat_B_1_2 := 0.00000;
    rMat_B_1_3 := 0.00045;
    rMat_B_1_4 := 0.00000;
    rMat_B_1_5 := -0.00010;
    rMat_B_1_6 := 0.00000;
    rMat_B_2_1 := 0.00085;
    rMat_B_2_2 := 0.00000;
    rMat_B_2_3 := 0.00020;
    rMat_B_2_4 := 0.00000;
    rMat_B_2_5 := 0.00000;
    rMat_B_2_6 := 0.00000;
    rMat_B_3_1 := 0.00000;
    rMat_B_3_2 := 0.00550;
    rMat_B_3_3 := 0.00120;
    rMat_B_3_4 := 0.00000;
    rMat_B_3_5 := 0.00000;
    rMat_B_3_6 := 0.00000;
    rMat_B_4_1 := 0.00000;
    rMat_B_4_2 := 0.00000;
    rMat_B_4_3 := 0.00280;
    rMat_B_4_4 := 0.00000;
    rMat_B_4_5 := 0.00000;
    rMat_B_4_6 := 0.00000;
    rMat_B_5_1 := 0.00000;
    rMat_B_5_2 := 0.00000;
    rMat_B_5_3 := 0.00095;
    rMat_B_5_4 := 0.00015;
    rMat_B_5_5 := 0.00000;
    rMat_B_5_6 := 0.00000;
    rMat_B_6_1 := 0.00000;
    rMat_B_6_2 := 0.00820;
    rMat_B_6_3 := 0.00000;
    rMat_B_6_4 := 0.00000;
    rMat_B_6_5 := 0.00000;
    rMat_B_6_6 := 0.00000;
    rMat_B_7_1 := 0.00000;
    rMat_B_7_2 := 0.00000;
    rMat_B_7_3 := 0.00000;
    rMat_B_7_4 := -0.00080;
    rMat_B_7_5 := 0.01250;
    rMat_B_7_6 := 0.00000;
    rMat_B_8_1 := 0.00120;
    rMat_B_8_2 := 0.00000;
    rMat_B_8_3 := 0.00000;
    rMat_B_8_4 := 0.00000;
    rMat_B_8_5 := 0.04500;
    rMat_B_8_6 := 0.00000;

    (* Parameterize Discrete Output Measurement Matrix C (8x8) *)
    rMat_C_1_1 := 1.0000;
    rMat_C_1_2 := 0.0000;
    rMat_C_1_3 := 0.0000;
    rMat_C_1_4 := 0.0000;
    rMat_C_1_5 := 0.0000;
    rMat_C_1_6 := 0.0000;
    rMat_C_1_7 := 0.0000;
    rMat_C_1_8 := 0.0000;
    rMat_C_2_1 := 0.0000;
    rMat_C_2_2 := 1.0000;
    rMat_C_2_3 := 0.0000;
    rMat_C_2_4 := 0.0000;
    rMat_C_2_5 := 0.0000;
    rMat_C_2_6 := 0.0000;
    rMat_C_2_7 := 0.0000;
    rMat_C_2_8 := 0.0000;
    rMat_C_3_1 := 0.0000;
    rMat_C_3_2 := 0.0000;
    rMat_C_3_3 := 1.0000;
    rMat_C_3_4 := 0.0000;
    rMat_C_3_5 := 0.0000;
    rMat_C_3_6 := 0.0000;
    rMat_C_3_7 := 0.0000;
    rMat_C_3_8 := 0.0000;
    rMat_C_4_1 := 0.0000;
    rMat_C_4_2 := 0.0000;
    rMat_C_4_3 := 0.0000;
    rMat_C_4_4 := 1.0000;
    rMat_C_4_5 := 0.0000;
    rMat_C_4_6 := 0.0000;
    rMat_C_4_7 := 0.0000;
    rMat_C_4_8 := 0.0000;
    rMat_C_5_1 := 0.0000;
    rMat_C_5_2 := 0.0000;
    rMat_C_5_3 := 0.0000;
    rMat_C_5_4 := 0.0000;
    rMat_C_5_5 := 1.0000;
    rMat_C_5_6 := 0.0000;
    rMat_C_5_7 := 0.0000;
    rMat_C_5_8 := 0.0000;
    rMat_C_6_1 := 0.0000;
    rMat_C_6_2 := 0.0000;
    rMat_C_6_3 := 0.0000;
    rMat_C_6_4 := 0.0000;
    rMat_C_6_5 := 0.0000;
    rMat_C_6_6 := 1.0000;
    rMat_C_6_7 := 0.0000;
    rMat_C_6_8 := 0.0000;
    rMat_C_7_1 := 0.0000;
    rMat_C_7_2 := 0.0000;
    rMat_C_7_3 := 0.0000;
    rMat_C_7_4 := 0.0000;
    rMat_C_7_5 := 0.0000;
    rMat_C_7_6 := 0.0000;
    rMat_C_7_7 := 1.0000;
    rMat_C_7_8 := 0.0000;
    rMat_C_8_1 := 0.0000;
    rMat_C_8_2 := 0.0000;
    rMat_C_8_3 := 0.0000;
    rMat_C_8_4 := 0.0000;
    rMat_C_8_5 := 0.0000;
    rMat_C_8_6 := 0.0000;
    rMat_C_8_7 := 0.0000;
    rMat_C_8_8 := 1.0000;

    (* Parameterize Luenberger Observer Filter Gain Matrix L (8x8) *)
    rMat_L_1_1 := 0.1500;
    rMat_L_1_2 := 0.0000;
    rMat_L_1_3 := 0.0000;
    rMat_L_1_4 := 0.0000;
    rMat_L_1_5 := 0.0000;
    rMat_L_1_6 := 0.0000;
    rMat_L_1_7 := 0.0000;
    rMat_L_1_8 := 0.0000;
    rMat_L_2_1 := 0.0000;
    rMat_L_2_2 := 0.2200;
    rMat_L_2_3 := 0.0000;
    rMat_L_2_4 := 0.0000;
    rMat_L_2_5 := 0.0000;
    rMat_L_2_6 := 0.0000;
    rMat_L_2_7 := 0.0000;
    rMat_L_2_8 := 0.0000;
    rMat_L_3_1 := 0.0000;
    rMat_L_3_2 := 0.0000;
    rMat_L_3_3 := 0.1200;
    rMat_L_3_4 := 0.0000;
    rMat_L_3_5 := 0.0000;
    rMat_L_3_6 := 0.0000;
    rMat_L_3_7 := 0.0000;
    rMat_L_3_8 := 0.0000;
    rMat_L_4_1 := 0.0000;
    rMat_L_4_2 := 0.0000;
    rMat_L_4_3 := 0.0000;
    rMat_L_4_4 := 0.1800;
    rMat_L_4_5 := 0.0000;
    rMat_L_4_6 := 0.0000;
    rMat_L_4_7 := 0.0000;
    rMat_L_4_8 := 0.0000;
    rMat_L_5_1 := 0.0000;
    rMat_L_5_2 := 0.0000;
    rMat_L_5_3 := 0.0000;
    rMat_L_5_4 := 0.0000;
    rMat_L_5_5 := 0.0800;
    rMat_L_5_6 := 0.0000;
    rMat_L_5_7 := 0.0000;
    rMat_L_5_8 := 0.0000;
    rMat_L_6_1 := 0.0000;
    rMat_L_6_2 := 0.0000;
    rMat_L_6_3 := 0.0000;
    rMat_L_6_4 := 0.0000;
    rMat_L_6_5 := 0.0000;
    rMat_L_6_6 := 0.2500;
    rMat_L_6_7 := 0.0000;
    rMat_L_6_8 := 0.0000;
    rMat_L_7_1 := 0.0000;
    rMat_L_7_2 := 0.0000;
    rMat_L_7_3 := 0.0000;
    rMat_L_7_4 := 0.0000;
    rMat_L_7_5 := 0.0000;
    rMat_L_7_6 := 0.0000;
    rMat_L_7_7 := 0.2800;
    rMat_L_7_8 := 0.0000;
    rMat_L_8_1 := 0.0000;
    rMat_L_8_2 := 0.0000;
    rMat_L_8_3 := 0.0000;
    rMat_L_8_4 := 0.0000;
    rMat_L_8_5 := 0.0000;
    rMat_L_8_6 := 0.0000;
    rMat_L_8_7 := 0.0000;
    rMat_L_8_8 := 0.1900;

    (* Parameterize MPC Quadratic Penalty Matrix Q (8x8) *)
    rMPC_Q_1_1 := 18.00;
    rMPC_Q_1_2 := 0.00;
    rMPC_Q_1_3 := 0.00;
    rMPC_Q_1_4 := 0.00;
    rMPC_Q_1_5 := 0.00;
    rMPC_Q_1_6 := 0.00;
    rMPC_Q_1_7 := 0.00;
    rMPC_Q_1_8 := 0.00;
    rMPC_Q_2_1 := 0.00;
    rMPC_Q_2_2 := 8.50;
    rMPC_Q_2_3 := 0.00;
    rMPC_Q_2_4 := 0.00;
    rMPC_Q_2_5 := 0.00;
    rMPC_Q_2_6 := 0.00;
    rMPC_Q_2_7 := 0.00;
    rMPC_Q_2_8 := 0.00;
    rMPC_Q_3_1 := 0.00;
    rMPC_Q_3_2 := 0.00;
    rMPC_Q_3_3 := 15.00;
    rMPC_Q_3_4 := 0.00;
    rMPC_Q_3_5 := 0.00;
    rMPC_Q_3_6 := 0.00;
    rMPC_Q_3_7 := 0.00;
    rMPC_Q_3_8 := 0.00;
    rMPC_Q_4_1 := 0.00;
    rMPC_Q_4_2 := 0.00;
    rMPC_Q_4_3 := 0.00;
    rMPC_Q_4_4 := 12.00;
    rMPC_Q_4_5 := 0.00;
    rMPC_Q_4_6 := 0.00;
    rMPC_Q_4_7 := 0.00;
    rMPC_Q_4_8 := 0.00;
    rMPC_Q_5_1 := 0.00;
    rMPC_Q_5_2 := 0.00;
    rMPC_Q_5_3 := 0.00;
    rMPC_Q_5_4 := 0.00;
    rMPC_Q_5_5 := 35.00;
    rMPC_Q_5_6 := 0.00;
    rMPC_Q_5_7 := 0.00;
    rMPC_Q_5_8 := 0.00;
    rMPC_Q_6_1 := 0.00;
    rMPC_Q_6_2 := 0.00;
    rMPC_Q_6_3 := 0.00;
    rMPC_Q_6_4 := 0.00;
    rMPC_Q_6_5 := 0.00;
    rMPC_Q_6_6 := 22.00;
    rMPC_Q_6_7 := 0.00;
    rMPC_Q_6_8 := 0.00;
    rMPC_Q_7_1 := 0.00;
    rMPC_Q_7_2 := 0.00;
    rMPC_Q_7_3 := 0.00;
    rMPC_Q_7_4 := 0.00;
    rMPC_Q_7_5 := 0.00;
    rMPC_Q_7_6 := 0.00;
    rMPC_Q_7_7 := 28.00;
    rMPC_Q_7_8 := 0.00;
    rMPC_Q_8_1 := 0.00;
    rMPC_Q_8_2 := 0.00;
    rMPC_Q_8_3 := 0.00;
    rMPC_Q_8_4 := 0.00;
    rMPC_Q_8_5 := 0.00;
    rMPC_Q_8_6 := 0.00;
    rMPC_Q_8_7 := 0.00;
    rMPC_Q_8_8 := 30.00;

    (* Parameterize MPC Actuator Penalty Matrix R (6x6) *)
    rMPC_R_1_1 := 0.045;
    rMPC_R_1_2 := 0.000;
    rMPC_R_1_3 := 0.000;
    rMPC_R_1_4 := 0.000;
    rMPC_R_1_5 := 0.000;
    rMPC_R_1_6 := 0.000;
    rMPC_R_2_1 := 0.000;
    rMPC_R_2_2 := 0.080;
    rMPC_R_2_3 := 0.000;
    rMPC_R_2_4 := 0.000;
    rMPC_R_2_5 := 0.000;
    rMPC_R_2_6 := 0.000;
    rMPC_R_3_1 := 0.000;
    rMPC_R_3_2 := 0.000;
    rMPC_R_3_3 := 0.025;
    rMPC_R_3_4 := 0.000;
    rMPC_R_3_5 := 0.000;
    rMPC_R_3_6 := 0.000;
    rMPC_R_4_1 := 0.000;
    rMPC_R_4_2 := 0.000;
    rMPC_R_4_3 := 0.000;
    rMPC_R_4_4 := 0.050;
    rMPC_R_4_5 := 0.000;
    rMPC_R_4_6 := 0.000;
    rMPC_R_5_1 := 0.000;
    rMPC_R_5_2 := 0.000;
    rMPC_R_5_3 := 0.000;
    rMPC_R_5_4 := 0.000;
    rMPC_R_5_5 := 0.060;
    rMPC_R_5_6 := 0.000;
    rMPC_R_6_1 := 0.000;
    rMPC_R_6_2 := 0.000;
    rMPC_R_6_3 := 0.000;
    rMPC_R_6_4 := 0.000;
    rMPC_R_6_5 := 0.000;
    rMPC_R_6_6 := 0.035;

    (* Parameterize MPC Terminal Penalty Matrix P (8x8) *)
    rMPC_P_1_1 := 32.00;
    rMPC_P_1_2 := 0.00;
    rMPC_P_1_3 := 0.00;
    rMPC_P_1_4 := 0.00;
    rMPC_P_1_5 := 0.00;
    rMPC_P_1_6 := 0.00;
    rMPC_P_1_7 := 0.00;
    rMPC_P_1_8 := 0.00;
    rMPC_P_2_1 := 0.00;
    rMPC_P_2_2 := 14.00;
    rMPC_P_2_3 := 0.00;
    rMPC_P_2_4 := 0.00;
    rMPC_P_2_5 := 0.00;
    rMPC_P_2_6 := 0.00;
    rMPC_P_2_7 := 0.00;
    rMPC_P_2_8 := 0.00;
    rMPC_P_3_1 := 0.00;
    rMPC_P_3_2 := 0.00;
    rMPC_P_3_3 := 25.00;
    rMPC_P_3_4 := 0.00;
    rMPC_P_3_5 := 0.00;
    rMPC_P_3_6 := 0.00;
    rMPC_P_3_7 := 0.00;
    rMPC_P_3_8 := 0.00;
    rMPC_P_4_1 := 0.00;
    rMPC_P_4_2 := 0.00;
    rMPC_P_4_3 := 0.00;
    rMPC_P_4_4 := 20.00;
    rMPC_P_4_5 := 0.00;
    rMPC_P_4_6 := 0.00;
    rMPC_P_4_7 := 0.00;
    rMPC_P_4_8 := 0.00;
    rMPC_P_5_1 := 0.00;
    rMPC_P_5_2 := 0.00;
    rMPC_P_5_3 := 0.00;
    rMPC_P_5_4 := 0.00;
    rMPC_P_5_5 := 65.00;
    rMPC_P_5_6 := 0.00;
    rMPC_P_5_7 := 0.00;
    rMPC_P_5_8 := 0.00;
    rMPC_P_6_1 := 0.00;
    rMPC_P_6_2 := 0.00;
    rMPC_P_6_3 := 0.00;
    rMPC_P_6_4 := 0.00;
    rMPC_P_6_5 := 0.00;
    rMPC_P_6_6 := 38.00;
    rMPC_P_6_7 := 0.00;
    rMPC_P_6_8 := 0.00;
    rMPC_P_7_1 := 0.00;
    rMPC_P_7_2 := 0.00;
    rMPC_P_7_3 := 0.00;
    rMPC_P_7_4 := 0.00;
    rMPC_P_7_5 := 0.00;
    rMPC_P_7_6 := 0.00;
    rMPC_P_7_7 := 45.00;
    rMPC_P_7_8 := 0.00;
    rMPC_P_8_1 := 0.00;
    rMPC_P_8_2 := 0.00;
    rMPC_P_8_3 := 0.00;
    rMPC_P_8_4 := 0.00;
    rMPC_P_8_5 := 0.00;
    rMPC_P_8_6 := 0.00;
    rMPC_P_8_7 := 0.00;
    rMPC_P_8_8 := 52.00;

    (* Initialize Rolling SPC Buffers *)
    rSPC_EtchDepth_Buffer_1 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_1 := 99.5;
    rSPC_DefectAdder_Buffer_1 := 2.0;
    rSPC_EtchDepth_Buffer_2 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_2 := 99.5;
    rSPC_DefectAdder_Buffer_2 := 2.0;
    rSPC_EtchDepth_Buffer_3 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_3 := 99.5;
    rSPC_DefectAdder_Buffer_3 := 2.0;
    rSPC_EtchDepth_Buffer_4 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_4 := 99.5;
    rSPC_DefectAdder_Buffer_4 := 2.0;
    rSPC_EtchDepth_Buffer_5 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_5 := 99.5;
    rSPC_DefectAdder_Buffer_5 := 2.0;
    rSPC_EtchDepth_Buffer_6 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_6 := 99.5;
    rSPC_DefectAdder_Buffer_6 := 2.0;
    rSPC_EtchDepth_Buffer_7 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_7 := 99.5;
    rSPC_DefectAdder_Buffer_7 := 2.0;
    rSPC_EtchDepth_Buffer_8 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_8 := 99.5;
    rSPC_DefectAdder_Buffer_8 := 2.0;
    rSPC_EtchDepth_Buffer_9 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_9 := 99.5;
    rSPC_DefectAdder_Buffer_9 := 2.0;
    rSPC_EtchDepth_Buffer_10 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_10 := 99.5;
    rSPC_DefectAdder_Buffer_10 := 2.0;
    rSPC_EtchDepth_Buffer_11 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_11 := 99.5;
    rSPC_DefectAdder_Buffer_11 := 2.0;
    rSPC_EtchDepth_Buffer_12 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_12 := 99.5;
    rSPC_DefectAdder_Buffer_12 := 2.0;
    rSPC_EtchDepth_Buffer_13 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_13 := 99.5;
    rSPC_DefectAdder_Buffer_13 := 2.0;
    rSPC_EtchDepth_Buffer_14 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_14 := 99.5;
    rSPC_DefectAdder_Buffer_14 := 2.0;
    rSPC_EtchDepth_Buffer_15 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_15 := 99.5;
    rSPC_DefectAdder_Buffer_15 := 2.0;
    rSPC_EtchDepth_Buffer_16 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_16 := 99.5;
    rSPC_DefectAdder_Buffer_16 := 2.0;
    rSPC_EtchDepth_Buffer_17 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_17 := 99.5;
    rSPC_DefectAdder_Buffer_17 := 2.0;
    rSPC_EtchDepth_Buffer_18 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_18 := 99.5;
    rSPC_DefectAdder_Buffer_18 := 2.0;
    rSPC_EtchDepth_Buffer_19 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_19 := 99.5;
    rSPC_DefectAdder_Buffer_19 := 2.0;
    rSPC_EtchDepth_Buffer_20 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_20 := 99.5;
    rSPC_DefectAdder_Buffer_20 := 2.0;
    rSPC_EtchDepth_Buffer_21 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_21 := 99.5;
    rSPC_DefectAdder_Buffer_21 := 2.0;
    rSPC_EtchDepth_Buffer_22 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_22 := 99.5;
    rSPC_DefectAdder_Buffer_22 := 2.0;
    rSPC_EtchDepth_Buffer_23 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_23 := 99.5;
    rSPC_DefectAdder_Buffer_23 := 2.0;
    rSPC_EtchDepth_Buffer_24 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_24 := 99.5;
    rSPC_DefectAdder_Buffer_24 := 2.0;
    rSPC_EtchDepth_Buffer_25 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_25 := 99.5;
    rSPC_DefectAdder_Buffer_25 := 2.0;
    rSPC_EtchDepth_Buffer_26 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_26 := 99.5;
    rSPC_DefectAdder_Buffer_26 := 2.0;
    rSPC_EtchDepth_Buffer_27 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_27 := 99.5;
    rSPC_DefectAdder_Buffer_27 := 2.0;
    rSPC_EtchDepth_Buffer_28 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_28 := 99.5;
    rSPC_DefectAdder_Buffer_28 := 2.0;
    rSPC_EtchDepth_Buffer_29 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_29 := 99.5;
    rSPC_DefectAdder_Buffer_29 := 2.0;
    rSPC_EtchDepth_Buffer_30 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_30 := 99.5;
    rSPC_DefectAdder_Buffer_30 := 2.0;
    rSPC_EtchDepth_Buffer_31 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_31 := 99.5;
    rSPC_DefectAdder_Buffer_31 := 2.0;
    rSPC_EtchDepth_Buffer_32 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_32 := 99.5;
    rSPC_DefectAdder_Buffer_32 := 2.0;
    rSPC_EtchDepth_Buffer_33 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_33 := 99.5;
    rSPC_DefectAdder_Buffer_33 := 2.0;
    rSPC_EtchDepth_Buffer_34 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_34 := 99.5;
    rSPC_DefectAdder_Buffer_34 := 2.0;
    rSPC_EtchDepth_Buffer_35 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_35 := 99.5;
    rSPC_DefectAdder_Buffer_35 := 2.0;
    rSPC_EtchDepth_Buffer_36 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_36 := 99.5;
    rSPC_DefectAdder_Buffer_36 := 2.0;
    rSPC_EtchDepth_Buffer_37 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_37 := 99.5;
    rSPC_DefectAdder_Buffer_37 := 2.0;
    rSPC_EtchDepth_Buffer_38 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_38 := 99.5;
    rSPC_DefectAdder_Buffer_38 := 2.0;
    rSPC_EtchDepth_Buffer_39 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_39 := 99.5;
    rSPC_DefectAdder_Buffer_39 := 2.0;
    rSPC_EtchDepth_Buffer_40 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_40 := 99.5;
    rSPC_DefectAdder_Buffer_40 := 2.0;
    rSPC_EtchDepth_Buffer_41 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_41 := 99.5;
    rSPC_DefectAdder_Buffer_41 := 2.0;
    rSPC_EtchDepth_Buffer_42 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_42 := 99.5;
    rSPC_DefectAdder_Buffer_42 := 2.0;
    rSPC_EtchDepth_Buffer_43 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_43 := 99.5;
    rSPC_DefectAdder_Buffer_43 := 2.0;
    rSPC_EtchDepth_Buffer_44 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_44 := 99.5;
    rSPC_DefectAdder_Buffer_44 := 2.0;
    rSPC_EtchDepth_Buffer_45 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_45 := 99.5;
    rSPC_DefectAdder_Buffer_45 := 2.0;
    rSPC_EtchDepth_Buffer_46 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_46 := 99.5;
    rSPC_DefectAdder_Buffer_46 := 2.0;
    rSPC_EtchDepth_Buffer_47 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_47 := 99.5;
    rSPC_DefectAdder_Buffer_47 := 2.0;
    rSPC_EtchDepth_Buffer_48 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_48 := 99.5;
    rSPC_DefectAdder_Buffer_48 := 2.0;
    rSPC_EtchDepth_Buffer_49 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_49 := 99.5;
    rSPC_DefectAdder_Buffer_49 := 2.0;
    rSPC_EtchDepth_Buffer_50 := rRecipe_DHF_TargetEtchDepth_nm;
    rSPC_PRE_Buffer_50 := 99.5;
    rSPC_DefectAdder_Buffer_50 := 2.0;
    nSPC_Buffer_WriteIndex := 1;
    udiSPC_TotalWafersSampled := 50;
    rSPC_Sum_EtchDepth := rRecipe_DHF_TargetEtchDepth_nm * 50.0;
    rSPC_SumSq_EtchDepth := (rRecipe_DHF_TargetEtchDepth_nm * rRecipe_DHF_TargetEtchDepth_nm) * 50.0;
    rSPC_Sum_PRE := 99.5 * 50.0;
    rSPC_Sum_DefectAdders := 100.0;
END_IF;

(*
=========================================================================================
  PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION
=========================================================================================
*)
(*
  Architecture: Two-out-of-Three (2oo3) Triple Modular Redundancy Voting with dynamic
  discrepancy monitoring, time-accumulated debounce filters, bumpless degradation
  to dual-channel 1oo2 averaging upon first failure, and single-channel emergency fallback.
*)

(* --- TRIAD 1: MAG-LEV CHUCK SPINDLE SPEED OPTICAL RESOLVERS (2oo3 TMR) [rpm] --- *)
(* Calculate inter-channel absolute deviations *)
rDelta_Spindle_AB := ABS(rChuckSpeed_ChA - rChuckSpeed_ChB);
rDelta_Spindle_BC := ABS(rChuckSpeed_ChB - rChuckSpeed_ChC);
rDelta_Spindle_CA := ABS(rChuckSpeed_ChC - rChuckSpeed_ChA);

(* Tolerance threshold: 25.0 rpm dynamic resolver tracking limit *)
bDiscrepancy_Spindle_AB := (rDelta_Spindle_AB > 25.0) OR bChuckSpeedSensorFault_ChA OR bChuckSpeedSensorFault_ChB;
bDiscrepancy_Spindle_BC := (rDelta_Spindle_BC > 25.0) OR bChuckSpeedSensorFault_ChB OR bChuckSpeedSensorFault_ChC;
bDiscrepancy_Spindle_CA := (rDelta_Spindle_CA > 25.0) OR bChuckSpeedSensorFault_ChC OR bChuckSpeedSensorFault_ChA;

(* Discrepancy debounce timing (150 ms threshold) *)
IF bDiscrepancy_Spindle_AB THEN
    tTimer_Spindle_AB := tTimer_Spindle_AB + tTaskScanTime;
ELSE
    IF tTimer_Spindle_AB > tTaskScanTime THEN
        tTimer_Spindle_AB := tTimer_Spindle_AB - tTaskScanTime;
    ELSE
        tTimer_Spindle_AB := T#0S;
    END_IF;
END_IF;

IF bDiscrepancy_Spindle_BC THEN
    tTimer_Spindle_BC := tTimer_Spindle_BC + tTaskScanTime;
ELSE
    IF tTimer_Spindle_BC > tTaskScanTime THEN
        tTimer_Spindle_BC := tTimer_Spindle_BC - tTaskScanTime;
    ELSE
        tTimer_Spindle_BC := T#0S;
    END_IF;
END_IF;

IF bDiscrepancy_Spindle_CA THEN
    tTimer_Spindle_CA := tTimer_Spindle_CA + tTaskScanTime;
ELSE
    IF tTimer_Spindle_CA > tTaskScanTime THEN
        tTimer_Spindle_CA := tTimer_Spindle_CA - tTaskScanTime;
    ELSE
        tTimer_Spindle_CA := T#0S;
    END_IF;
END_IF;

(* Health evaluation based on dual discrepancy correlation *)
IF (tTimer_Spindle_AB > T#150MS) AND (tTimer_Spindle_CA > T#150MS) THEN
    bHealthy_Spindle_ChA := FALSE;
END_IF;
IF (tTimer_Spindle_AB > T#150MS) AND (tTimer_Spindle_BC > T#150MS) THEN
    bHealthy_Spindle_ChB := FALSE;
END_IF;
IF (tTimer_Spindle_BC > T#150MS) AND (tTimer_Spindle_CA > T#150MS) THEN
    bHealthy_Spindle_ChC := FALSE;
END_IF;

(* TMR Voting Logic with Bumpless Degradation *)
IF bHealthy_Spindle_ChA AND bHealthy_Spindle_ChB AND bHealthy_Spindle_ChC THEN
    (* All 3 channels healthy: exact median selection *)
    IF (rChuckSpeed_ChA <= rChuckSpeed_ChB AND rChuckSpeed_ChB <= rChuckSpeed_ChC) OR
       (rChuckSpeed_ChC <= rChuckSpeed_ChB AND rChuckSpeed_ChB <= rChuckSpeed_ChA) THEN
        rEstimated_ChuckSpeed_Voted := rChuckSpeed_ChB;
    ELSIF (rChuckSpeed_ChB <= rChuckSpeed_ChA AND rChuckSpeed_ChA <= rChuckSpeed_ChC) OR
          (rChuckSpeed_ChC <= rChuckSpeed_ChA AND rChuckSpeed_ChA <= rChuckSpeed_ChB) THEN
        rEstimated_ChuckSpeed_Voted := rChuckSpeed_ChA;
    ELSE
        rEstimated_ChuckSpeed_Voted := rChuckSpeed_ChC;
    END_IF;
ELSIF bHealthy_Spindle_ChA AND bHealthy_Spindle_ChB THEN
    (* Channel C failed: 1oo2 mean of A and B *)
    rEstimated_ChuckSpeed_Voted := (rChuckSpeed_ChA + rChuckSpeed_ChB) * 0.5;
ELSIF bHealthy_Spindle_ChB AND bHealthy_Spindle_ChC THEN
    (* Channel A failed: 1oo2 mean of B and C *)
    rEstimated_ChuckSpeed_Voted := (rChuckSpeed_ChB + rChuckSpeed_ChC) * 0.5;
ELSIF bHealthy_Spindle_ChA AND bHealthy_Spindle_ChC THEN
    (* Channel B failed: 1oo2 mean of A and C *)
    rEstimated_ChuckSpeed_Voted := (rChuckSpeed_ChA + rChuckSpeed_ChC) * 0.5;
ELSIF bHealthy_Spindle_ChA THEN
    rEstimated_ChuckSpeed_Voted := rChuckSpeed_ChA;
ELSIF bHealthy_Spindle_ChB THEN
    rEstimated_ChuckSpeed_Voted := rChuckSpeed_ChB;
ELSE
    rEstimated_ChuckSpeed_Voted := rChuckSpeed_ChC;
END_IF;

(* Slew rate filter for bumpless spindle speed signal: Max 4,000 rpm/s *)
IF ABS(rEstimated_ChuckSpeed_Voted - rFiltered_ChuckSpeed) > (4000.0 * rScanDeltaT) THEN
    IF rEstimated_ChuckSpeed_Voted > rFiltered_ChuckSpeed THEN
        rFiltered_ChuckSpeed := rFiltered_ChuckSpeed + (4000.0 * rScanDeltaT);
    ELSE
        rFiltered_ChuckSpeed := rFiltered_ChuckSpeed - (4000.0 * rScanDeltaT);
    END_IF;
ELSE
    rFiltered_ChuckSpeed := rEstimated_ChuckSpeed_Voted;
END_IF;

(* --- TRIAD 2: WAFER SURFACE INFRARED PYROMETERS (2oo3 TMR) [deg C] --- *)
rDelta_WaferTemp_AB := ABS(rWaferPyrometerTemp_ChA - rWaferPyrometerTemp_ChB);
rDelta_WaferTemp_BC := ABS(rWaferPyrometerTemp_ChB - rWaferPyrometerTemp_ChC);
rDelta_WaferTemp_CA := ABS(rWaferPyrometerTemp_ChC - rWaferPyrometerTemp_ChA);

(* Temperature discrepancy threshold: 2.5 deg C *)
bDiscrepancy_WaferTemp_AB := (rDelta_WaferTemp_AB > 2.5) OR (rPyrometerOpticalSignal_ChA < 20.0) OR (rPyrometerOpticalSignal_ChB < 20.0);
bDiscrepancy_WaferTemp_BC := (rDelta_WaferTemp_BC > 2.5) OR (rPyrometerOpticalSignal_ChB < 20.0) OR (rPyrometerOpticalSignal_ChC < 20.0);
bDiscrepancy_WaferTemp_CA := (rDelta_WaferTemp_CA > 2.5) OR (rPyrometerOpticalSignal_ChC < 20.0) OR (rPyrometerOpticalSignal_ChA < 20.0);

IF bDiscrepancy_WaferTemp_AB THEN
    tTimer_WaferTemp_AB := tTimer_WaferTemp_AB + tTaskScanTime;
ELSE
    IF tTimer_WaferTemp_AB > tTaskScanTime THEN
        tTimer_WaferTemp_AB := tTimer_WaferTemp_AB - tTaskScanTime;
    ELSE
        tTimer_WaferTemp_AB := T#0S;
    END_IF;
END_IF;

IF bDiscrepancy_WaferTemp_BC THEN
    tTimer_WaferTemp_BC := tTimer_WaferTemp_BC + tTaskScanTime;
ELSE
    IF tTimer_WaferTemp_BC > tTaskScanTime THEN
        tTimer_WaferTemp_BC := tTimer_WaferTemp_BC - tTaskScanTime;
    ELSE
        tTimer_WaferTemp_BC := T#0S;
    END_IF;
END_IF;

IF bDiscrepancy_WaferTemp_CA THEN
    tTimer_WaferTemp_CA := tTimer_WaferTemp_CA + tTaskScanTime;
ELSE
    IF tTimer_WaferTemp_CA > tTaskScanTime THEN
        tTimer_WaferTemp_CA := tTimer_WaferTemp_CA - tTaskScanTime;
    ELSE
        tTimer_WaferTemp_CA := T#0S;
    END_IF;
END_IF;

IF (tTimer_WaferTemp_AB > T#200MS) AND (tTimer_WaferTemp_CA > T#200MS) THEN
    bHealthy_WaferTemp_ChA := FALSE;
END_IF;
IF (tTimer_WaferTemp_AB > T#200MS) AND (tTimer_WaferTemp_BC > T#200MS) THEN
    bHealthy_WaferTemp_ChB := FALSE;
END_IF;
IF (tTimer_WaferTemp_BC > T#200MS) AND (tTimer_WaferTemp_CA > T#200MS) THEN
    bHealthy_WaferTemp_ChC := FALSE;
END_IF;

IF bHealthy_WaferTemp_ChA AND bHealthy_WaferTemp_ChB AND bHealthy_WaferTemp_ChC THEN
    IF (rWaferPyrometerTemp_ChA <= rWaferPyrometerTemp_ChB AND rWaferPyrometerTemp_ChB <= rWaferPyrometerTemp_ChC) OR
       (rWaferPyrometerTemp_ChC <= rWaferPyrometerTemp_ChB AND rWaferPyrometerTemp_ChB <= rWaferPyrometerTemp_ChA) THEN
        rEstimated_WaferTemp_Voted := rWaferPyrometerTemp_ChB;
    ELSIF (rWaferPyrometerTemp_ChB <= rWaferPyrometerTemp_ChA AND rWaferPyrometerTemp_ChA <= rWaferPyrometerTemp_ChC) OR
          (rWaferPyrometerTemp_ChC <= rWaferPyrometerTemp_ChA AND rWaferPyrometerTemp_ChA <= rWaferPyrometerTemp_ChB) THEN
        rEstimated_WaferTemp_Voted := rWaferPyrometerTemp_ChA;
    ELSE
        rEstimated_WaferTemp_Voted := rWaferPyrometerTemp_ChC;
    END_IF;
ELSIF bHealthy_WaferTemp_ChA AND bHealthy_WaferTemp_ChB THEN
    rEstimated_WaferTemp_Voted := (rWaferPyrometerTemp_ChA + rWaferPyrometerTemp_ChB) * 0.5;
ELSIF bHealthy_WaferTemp_ChB AND bHealthy_WaferTemp_ChC THEN
    rEstimated_WaferTemp_Voted := (rWaferPyrometerTemp_ChB + rWaferPyrometerTemp_ChC) * 0.5;
ELSIF bHealthy_WaferTemp_ChA AND bHealthy_WaferTemp_ChC THEN
    rEstimated_WaferTemp_Voted := (rWaferPyrometerTemp_ChA + rWaferPyrometerTemp_ChC) * 0.5;
ELSIF bHealthy_WaferTemp_ChA THEN
    rEstimated_WaferTemp_Voted := rWaferPyrometerTemp_ChA;
ELSIF bHealthy_WaferTemp_ChB THEN
    rEstimated_WaferTemp_Voted := rWaferPyrometerTemp_ChB;
ELSE
    rEstimated_WaferTemp_Voted := rWaferPyrometerTemp_ChC;
END_IF;

(* Slew rate filter for wafer surface temperature: Max 50.0 deg C/s *)
IF ABS(rEstimated_WaferTemp_Voted - rFiltered_WaferTemp) > (50.0 * rScanDeltaT) THEN
    IF rEstimated_WaferTemp_Voted > rFiltered_WaferTemp THEN
        rFiltered_WaferTemp := rFiltered_WaferTemp + (50.0 * rScanDeltaT);
    ELSE
        rFiltered_WaferTemp := rFiltered_WaferTemp - (50.0 * rScanDeltaT);
    END_IF;
ELSE
    rFiltered_WaferTemp := rEstimated_WaferTemp_Voted;
END_IF;

(* --- TRIAD 3: MEGASONIC RF FORWARD POWER DIRECTIONAL COUPLERS (2oo3 TMR) [W] --- *)
rDelta_RF_Fwd_AB := ABS(rMegasonic_ForwardPower_ChA - rMegasonic_ForwardPower_ChB);
rDelta_RF_Fwd_BC := ABS(rMegasonic_ForwardPower_ChB - rMegasonic_ForwardPower_ChC);
rDelta_RF_Fwd_CA := ABS(rMegasonic_ForwardPower_ChC - rMegasonic_ForwardPower_ChA);

(* RF Forward power tolerance threshold: 5.0 W *)
bDiscrepancy_RF_Fwd_AB := (rDelta_RF_Fwd_AB > 5.0) OR bMegasonic_RF_CouplerFault_ChA OR bMegasonic_RF_CouplerFault_ChB;
bDiscrepancy_RF_Fwd_BC := (rDelta_RF_Fwd_BC > 5.0) OR bMegasonic_RF_CouplerFault_ChB OR bMegasonic_RF_CouplerFault_ChC;
bDiscrepancy_RF_Fwd_CA := (rDelta_RF_Fwd_CA > 5.0) OR bMegasonic_RF_CouplerFault_ChC OR bMegasonic_RF_CouplerFault_ChA;

IF bDiscrepancy_RF_Fwd_AB THEN
    tTimer_RF_Fwd_AB := tTimer_RF_Fwd_AB + tTaskScanTime;
ELSE
    IF tTimer_RF_Fwd_AB > tTaskScanTime THEN
        tTimer_RF_Fwd_AB := tTimer_RF_Fwd_AB - tTaskScanTime;
    ELSE
        tTimer_RF_Fwd_AB := T#0S;
    END_IF;
END_IF;

IF bDiscrepancy_RF_Fwd_BC THEN
    tTimer_RF_Fwd_BC := tTimer_RF_Fwd_BC + tTaskScanTime;
ELSE
    IF tTimer_RF_Fwd_BC > tTaskScanTime THEN
        tTimer_RF_Fwd_BC := tTimer_RF_Fwd_BC - tTaskScanTime;
    ELSE
        tTimer_RF_Fwd_BC := T#0S;
    END_IF;
END_IF;

IF bDiscrepancy_RF_Fwd_CA THEN
    tTimer_RF_Fwd_CA := tTimer_RF_Fwd_CA + tTaskScanTime;
ELSE
    IF tTimer_RF_Fwd_CA > tTaskScanTime THEN
        tTimer_RF_Fwd_CA := tTimer_RF_Fwd_CA - tTaskScanTime;
    ELSE
        tTimer_RF_Fwd_CA := T#0S;
    END_IF;
END_IF;

IF (tTimer_RF_Fwd_AB > T#100MS) AND (tTimer_RF_Fwd_CA > T#100MS) THEN
    bHealthy_RF_Fwd_ChA := FALSE;
END_IF;
IF (tTimer_RF_Fwd_AB > T#100MS) AND (tTimer_RF_Fwd_BC > T#100MS) THEN
    bHealthy_RF_Fwd_ChB := FALSE;
END_IF;
IF (tTimer_RF_Fwd_BC > T#100MS) AND (tTimer_RF_Fwd_CA > T#100MS) THEN
    bHealthy_RF_Fwd_ChC := FALSE;
END_IF;

IF bHealthy_RF_Fwd_ChA AND bHealthy_RF_Fwd_ChB AND bHealthy_RF_Fwd_ChC THEN
    IF (rMegasonic_ForwardPower_ChA <= rMegasonic_ForwardPower_ChB AND rMegasonic_ForwardPower_ChB <= rMegasonic_ForwardPower_ChC) OR
       (rMegasonic_ForwardPower_ChC <= rMegasonic_ForwardPower_ChB AND rMegasonic_ForwardPower_ChB <= rMegasonic_ForwardPower_ChA) THEN
        rEstimated_MegasonicPower_Voted := rMegasonic_ForwardPower_ChB;
    ELSIF (rMegasonic_ForwardPower_ChB <= rMegasonic_ForwardPower_ChA AND rMegasonic_ForwardPower_ChA <= rMegasonic_ForwardPower_ChC) OR
          (rMegasonic_ForwardPower_ChC <= rMegasonic_ForwardPower_ChA AND rMegasonic_ForwardPower_ChA <= rMegasonic_ForwardPower_ChB) THEN
        rEstimated_MegasonicPower_Voted := rMegasonic_ForwardPower_ChA;
    ELSE
        rEstimated_MegasonicPower_Voted := rMegasonic_ForwardPower_ChC;
    END_IF;
ELSIF bHealthy_RF_Fwd_ChA AND bHealthy_RF_Fwd_ChB THEN
    rEstimated_MegasonicPower_Voted := (rMegasonic_ForwardPower_ChA + rMegasonic_ForwardPower_ChB) * 0.5;
ELSIF bHealthy_RF_Fwd_ChB AND bHealthy_RF_Fwd_ChC THEN
    rEstimated_MegasonicPower_Voted := (rMegasonic_ForwardPower_ChB + rMegasonic_ForwardPower_ChC) * 0.5;
ELSIF bHealthy_RF_Fwd_ChA AND bHealthy_RF_Fwd_ChC THEN
    rEstimated_MegasonicPower_Voted := (rMegasonic_ForwardPower_ChA + rMegasonic_ForwardPower_ChC) * 0.5;
ELSIF bHealthy_RF_Fwd_ChA THEN
    rEstimated_MegasonicPower_Voted := rMegasonic_ForwardPower_ChA;
ELSIF bHealthy_RF_Fwd_ChB THEN
    rEstimated_MegasonicPower_Voted := rMegasonic_ForwardPower_ChB;
ELSE
    rEstimated_MegasonicPower_Voted := rMegasonic_ForwardPower_ChC;
END_IF;

(* Slew rate filter for megasonic forward RF power: Max 500.0 W/s *)
IF ABS(rEstimated_MegasonicPower_Voted - rFiltered_RF_ForwardPower) > (500.0 * rScanDeltaT) THEN
    IF rEstimated_MegasonicPower_Voted > rFiltered_RF_ForwardPower THEN
        rFiltered_RF_ForwardPower := rFiltered_RF_ForwardPower + (500.0 * rScanDeltaT);
    ELSE
        rFiltered_RF_ForwardPower := rFiltered_RF_ForwardPower - (500.0 * rScanDeltaT);
    END_IF;
ELSE
    rFiltered_RF_ForwardPower := rEstimated_MegasonicPower_Voted;
END_IF;

(* --- TRIAD 4: MEGASONIC RF REFLECTED POWER DIRECTIONAL COUPLERS (2oo3 TMR) [W] --- *)
rDelta_RF_Refl_AB := ABS(rMegasonic_ReflectedPower_ChA - rMegasonic_ReflectedPower_ChB);
rDelta_RF_Refl_BC := ABS(rMegasonic_ReflectedPower_ChB - rMegasonic_ReflectedPower_ChC);
rDelta_RF_Refl_CA := ABS(rMegasonic_ReflectedPower_ChC - rMegasonic_ReflectedPower_ChA);

bDiscrepancy_RF_Refl_AB := (rDelta_RF_Refl_AB > 3.0);
bDiscrepancy_RF_Refl_BC := (rDelta_RF_Refl_BC > 3.0);
bDiscrepancy_RF_Refl_CA := (rDelta_RF_Refl_CA > 3.0);

IF bDiscrepancy_RF_Refl_AB THEN
    tTimer_RF_Refl_AB := tTimer_RF_Refl_AB + tTaskScanTime;
ELSE
    IF tTimer_RF_Refl_AB > tTaskScanTime THEN
        tTimer_RF_Refl_AB := tTimer_RF_Refl_AB - tTaskScanTime;
    ELSE
        tTimer_RF_Refl_AB := T#0S;
    END_IF;
END_IF;

IF bDiscrepancy_RF_Refl_BC THEN
    tTimer_RF_Refl_BC := tTimer_RF_Refl_BC + tTaskScanTime;
ELSE
    IF tTimer_RF_Refl_BC > tTaskScanTime THEN
        tTimer_RF_Refl_BC := tTimer_RF_Refl_BC - tTaskScanTime;
    ELSE
        tTimer_RF_Refl_BC := T#0S;
    END_IF;
END_IF;

IF bDiscrepancy_RF_Refl_CA THEN
    tTimer_RF_Refl_CA := tTimer_RF_Refl_CA + tTaskScanTime;
ELSE
    IF tTimer_RF_Refl_CA > tTaskScanTime THEN
        tTimer_RF_Refl_CA := tTimer_RF_Refl_CA - tTaskScanTime;
    ELSE
        tTimer_RF_Refl_CA := T#0S;
    END_IF;
END_IF;

IF (tTimer_RF_Refl_AB > T#100MS) AND (tTimer_RF_Refl_CA > T#100MS) THEN
    bHealthy_RF_Refl_ChA := FALSE;
END_IF;
IF (tTimer_RF_Refl_AB > T#100MS) AND (tTimer_RF_Refl_BC > T#100MS) THEN
    bHealthy_RF_Refl_ChB := FALSE;
END_IF;
IF (tTimer_RF_Refl_BC > T#100MS) AND (tTimer_RF_Refl_CA > T#100MS) THEN
    bHealthy_RF_Refl_ChC := FALSE;
END_IF;

IF bHealthy_RF_Refl_ChA AND bHealthy_RF_Refl_ChB AND bHealthy_RF_Refl_ChC THEN
    IF (rMegasonic_ReflectedPower_ChA <= rMegasonic_ReflectedPower_ChB AND rMegasonic_ReflectedPower_ChB <= rMegasonic_ReflectedPower_ChC) OR
       (rMegasonic_ReflectedPower_ChC <= rMegasonic_ReflectedPower_ChB AND rMegasonic_ReflectedPower_ChB <= rMegasonic_ReflectedPower_ChA) THEN
        rEstimated_ReflectedPower_Voted := rMegasonic_ReflectedPower_ChB;
    ELSIF (rMegasonic_ReflectedPower_ChB <= rMegasonic_ReflectedPower_ChA AND rMegasonic_ReflectedPower_ChA <= rMegasonic_ReflectedPower_ChC) OR
          (rMegasonic_ReflectedPower_ChC <= rMegasonic_ReflectedPower_ChA AND rMegasonic_ReflectedPower_ChA <= rMegasonic_ReflectedPower_ChB) THEN
        rEstimated_ReflectedPower_Voted := rMegasonic_ReflectedPower_ChA;
    ELSE
        rEstimated_ReflectedPower_Voted := rMegasonic_ReflectedPower_ChC;
    END_IF;
ELSIF bHealthy_RF_Refl_ChA AND bHealthy_RF_Refl_ChB THEN
    rEstimated_ReflectedPower_Voted := (rMegasonic_ReflectedPower_ChA + rMegasonic_ReflectedPower_ChB) * 0.5;
ELSIF bHealthy_RF_Refl_ChB AND bHealthy_RF_Refl_ChC THEN
    rEstimated_ReflectedPower_Voted := (rMegasonic_ReflectedPower_ChB + rMegasonic_ReflectedPower_ChC) * 0.5;
ELSIF bHealthy_RF_Refl_ChA AND bHealthy_RF_Refl_ChC THEN
    rEstimated_ReflectedPower_Voted := (rMegasonic_ReflectedPower_ChA + rMegasonic_ReflectedPower_ChC) * 0.5;
ELSIF bHealthy_RF_Refl_ChA THEN
    rEstimated_ReflectedPower_Voted := rMegasonic_ReflectedPower_ChA;
ELSIF bHealthy_RF_Refl_ChB THEN
    rEstimated_ReflectedPower_Voted := rMegasonic_ReflectedPower_ChB;
ELSE
    rEstimated_ReflectedPower_Voted := rMegasonic_ReflectedPower_ChC;
END_IF;

rFiltered_RF_ReflectedPower := rEstimated_ReflectedPower_Voted;

(* --- TRIAD 5: CHEMICAL LINE TURBINE FLOWMETERS (2oo3 TMR) [ml/min] --- *)
(* Sub-Triad 5A: SC1 Manifold Delivery Flow *)
rDelta_SC1_Flow_AB := ABS(rChemical_SC1_Flow_ChA - rChemical_SC1_Flow_ChB);
rDelta_SC1_Flow_BC := ABS(rChemical_SC1_Flow_ChB - rChemical_SC1_Flow_ChC);
rDelta_SC1_Flow_CA := ABS(rChemical_SC1_Flow_ChC - rChemical_SC1_Flow_ChA);
bDiscrepancy_SC1_Flow_AB := (rDelta_SC1_Flow_AB > 60.0);
bDiscrepancy_SC1_Flow_BC := (rDelta_SC1_Flow_BC > 60.0);
bDiscrepancy_SC1_Flow_CA := (rDelta_SC1_Flow_CA > 60.0);

IF bDiscrepancy_SC1_Flow_AB THEN
    tTimer_SC1_Flow_AB := tTimer_SC1_Flow_AB + tTaskScanTime;
ELSE
    IF tTimer_SC1_Flow_AB > tTaskScanTime THEN
        tTimer_SC1_Flow_AB := tTimer_SC1_Flow_AB - tTaskScanTime;
    ELSE
        tTimer_SC1_Flow_AB := T#0S;
    END_IF;
END_IF;

IF bDiscrepancy_SC1_Flow_BC THEN
    tTimer_SC1_Flow_BC := tTimer_SC1_Flow_BC + tTaskScanTime;
ELSE
    IF tTimer_SC1_Flow_BC > tTaskScanTime THEN
        tTimer_SC1_Flow_BC := tTimer_SC1_Flow_BC - tTaskScanTime;
    ELSE
        tTimer_SC1_Flow_BC := T#0S;
    END_IF;
END_IF;

IF bDiscrepancy_SC1_Flow_CA THEN
    tTimer_SC1_Flow_CA := tTimer_SC1_Flow_CA + tTaskScanTime;
ELSE
    IF tTimer_SC1_Flow_CA > tTaskScanTime THEN
        tTimer_SC1_Flow_CA := tTimer_SC1_Flow_CA - tTaskScanTime;
    ELSE
        tTimer_SC1_Flow_CA := T#0S;
    END_IF;
END_IF;

IF (tTimer_SC1_Flow_AB > T#250MS) AND (tTimer_SC1_Flow_CA > T#250MS) THEN
    bHealthy_SC1_Flow_ChA := FALSE;
END_IF;
IF (tTimer_SC1_Flow_AB > T#250MS) AND (tTimer_SC1_Flow_BC > T#250MS) THEN
    bHealthy_SC1_Flow_ChB := FALSE;
END_IF;
IF (tTimer_SC1_Flow_BC > T#250MS) AND (tTimer_SC1_Flow_CA > T#250MS) THEN
    bHealthy_SC1_Flow_ChC := FALSE;
END_IF;

IF bHealthy_SC1_Flow_ChA AND bHealthy_SC1_Flow_ChB AND bHealthy_SC1_Flow_ChC THEN
    IF (rChemical_SC1_Flow_ChA <= rChemical_SC1_Flow_ChB AND rChemical_SC1_Flow_ChB <= rChemical_SC1_Flow_ChC) OR
       (rChemical_SC1_Flow_ChC <= rChemical_SC1_Flow_ChB AND rChemical_SC1_Flow_ChB <= rChemical_SC1_Flow_ChA) THEN
        rEstimated_SC1_Flow_Voted := rChemical_SC1_Flow_ChB;
    ELSIF (rChemical_SC1_Flow_ChB <= rChemical_SC1_Flow_ChA AND rChemical_SC1_Flow_ChA <= rChemical_SC1_Flow_ChC) OR
          (rChemical_SC1_Flow_ChC <= rChemical_SC1_Flow_ChA AND rChemical_SC1_Flow_ChA <= rChemical_SC1_Flow_ChB) THEN
        rEstimated_SC1_Flow_Voted := rChemical_SC1_Flow_ChA;
    ELSE
        rEstimated_SC1_Flow_Voted := rChemical_SC1_Flow_ChC;
    END_IF;
ELSIF bHealthy_SC1_Flow_ChA AND bHealthy_SC1_Flow_ChB THEN
    rEstimated_SC1_Flow_Voted := (rChemical_SC1_Flow_ChA + rChemical_SC1_Flow_ChB) * 0.5;
ELSIF bHealthy_SC1_Flow_ChB AND bHealthy_SC1_Flow_ChC THEN
    rEstimated_SC1_Flow_Voted := (rChemical_SC1_Flow_ChB + rChemical_SC1_Flow_ChC) * 0.5;
ELSIF bHealthy_SC1_Flow_ChA AND bHealthy_SC1_Flow_ChC THEN
    rEstimated_SC1_Flow_Voted := (rChemical_SC1_Flow_ChA + rChemical_SC1_Flow_ChC) * 0.5;
ELSIF bHealthy_SC1_Flow_ChA THEN
    rEstimated_SC1_Flow_Voted := rChemical_SC1_Flow_ChA;
ELSIF bHealthy_SC1_Flow_ChB THEN
    rEstimated_SC1_Flow_Voted := rChemical_SC1_Flow_ChB;
ELSE
    rEstimated_SC1_Flow_Voted := rChemical_SC1_Flow_ChC;
END_IF;
rFiltered_SC1_Flow := rEstimated_SC1_Flow_Voted;

(* Sub-Triad 5B: DHF Dilute Acid Delivery Flow *)
rDelta_DHF_Flow_AB := ABS(rChemical_DHF_Flow_ChA - rChemical_DHF_Flow_ChB);
rDelta_DHF_Flow_BC := ABS(rChemical_DHF_Flow_ChB - rChemical_DHF_Flow_ChC);
rDelta_DHF_Flow_CA := ABS(rChemical_DHF_Flow_ChC - rChemical_DHF_Flow_ChA);
IF (rDelta_DHF_Flow_AB > 50.0) AND (rDelta_DHF_Flow_CA > 50.0) THEN
    bHealthy_DHF_Flow_ChA := FALSE;
END_IF;
IF (rDelta_DHF_Flow_AB > 50.0) AND (rDelta_DHF_Flow_BC > 50.0) THEN
    bHealthy_DHF_Flow_ChB := FALSE;
END_IF;
IF (rDelta_DHF_Flow_BC > 50.0) AND (rDelta_DHF_Flow_CA > 50.0) THEN
    bHealthy_DHF_Flow_ChC := FALSE;
END_IF;

IF bHealthy_DHF_Flow_ChA AND bHealthy_DHF_Flow_ChB AND bHealthy_DHF_Flow_ChC THEN
    IF (rChemical_DHF_Flow_ChA <= rChemical_DHF_Flow_ChB AND rChemical_DHF_Flow_ChB <= rChemical_DHF_Flow_ChC) OR
       (rChemical_DHF_Flow_ChC <= rChemical_DHF_Flow_ChB AND rChemical_DHF_Flow_ChB <= rChemical_DHF_Flow_ChA) THEN
        rEstimated_DHF_Flow_Voted := rChemical_DHF_Flow_ChB;
    ELSIF (rChemical_DHF_Flow_ChB <= rChemical_DHF_Flow_ChA AND rChemical_DHF_Flow_ChA <= rChemical_DHF_Flow_ChC) OR
          (rChemical_DHF_Flow_ChC <= rChemical_DHF_Flow_ChA AND rChemical_DHF_Flow_ChA <= rChemical_DHF_Flow_ChB) THEN
        rEstimated_DHF_Flow_Voted := rChemical_DHF_Flow_ChA;
    ELSE
        rEstimated_DHF_Flow_Voted := rChemical_DHF_Flow_ChC;
    END_IF;
ELSIF bHealthy_DHF_Flow_ChA AND bHealthy_DHF_Flow_ChB THEN
    rEstimated_DHF_Flow_Voted := (rChemical_DHF_Flow_ChA + rChemical_DHF_Flow_ChB) * 0.5;
ELSIF bHealthy_DHF_Flow_ChB AND bHealthy_DHF_Flow_ChC THEN
    rEstimated_DHF_Flow_Voted := (rChemical_DHF_Flow_ChB + rChemical_DHF_Flow_ChC) * 0.5;
ELSIF bHealthy_DHF_Flow_ChA AND bHealthy_DHF_Flow_ChC THEN
    rEstimated_DHF_Flow_Voted := (rChemical_DHF_Flow_ChA + rChemical_DHF_Flow_ChC) * 0.5;
ELSIF bHealthy_DHF_Flow_ChA THEN
    rEstimated_DHF_Flow_Voted := rChemical_DHF_Flow_ChA;
ELSIF bHealthy_DHF_Flow_ChB THEN
    rEstimated_DHF_Flow_Voted := rChemical_DHF_Flow_ChB;
ELSE
    rEstimated_DHF_Flow_Voted := rChemical_DHF_Flow_ChC;
END_IF;
rFiltered_DHF_Flow := rEstimated_DHF_Flow_Voted;

(* Sub-Triad 5C: UPW High-Speed Cascade Rinse Delivery Flow *)
rDelta_UPW_Flow_AB := ABS(rChemical_UPW_Flow_ChA - rChemical_UPW_Flow_ChB);
rDelta_UPW_Flow_BC := ABS(rChemical_UPW_Flow_ChB - rChemical_UPW_Flow_ChC);
rDelta_UPW_Flow_CA := ABS(rChemical_UPW_Flow_ChC - rChemical_UPW_Flow_ChA);
IF bHealthy_UPW_Flow_ChA AND bHealthy_UPW_Flow_ChB AND bHealthy_UPW_Flow_ChC THEN
    IF (rChemical_UPW_Flow_ChA <= rChemical_UPW_Flow_ChB AND rChemical_UPW_Flow_ChB <= rChemical_UPW_Flow_ChC) OR
       (rChemical_UPW_Flow_ChC <= rChemical_UPW_Flow_ChB AND rChemical_UPW_Flow_ChB <= rChemical_UPW_Flow_ChA) THEN
        rEstimated_UPW_Flow_Voted := rChemical_UPW_Flow_ChB;
    ELSIF (rChemical_UPW_Flow_ChB <= rChemical_UPW_Flow_ChA AND rChemical_UPW_Flow_ChA <= rChemical_UPW_Flow_ChC) OR
          (rChemical_UPW_Flow_ChC <= rChemical_UPW_Flow_ChA AND rChemical_UPW_Flow_ChA <= rChemical_UPW_Flow_ChB) THEN
        rEstimated_UPW_Flow_Voted := rChemical_UPW_Flow_ChA;
    ELSE
        rEstimated_UPW_Flow_Voted := rChemical_UPW_Flow_ChC;
    END_IF;
ELSE
    rEstimated_UPW_Flow_Voted := (rChemical_UPW_Flow_ChA + rChemical_UPW_Flow_ChB + rChemical_UPW_Flow_ChC) / 3.0;
END_IF;
rFiltered_UPW_Flow := rEstimated_UPW_Flow_Voted;

(* --- TRIAD 6: EXHAUST DUCT VOLATILE OZONE GAS SENSORS (2oo3 TMR) [ppm] --- *)
rDelta_Ozone_AB := ABS(rExhaust_OzoneGas_ChA - rExhaust_OzoneGas_ChB);
rDelta_Ozone_BC := ABS(rExhaust_OzoneGas_ChB - rExhaust_OzoneGas_ChC);
rDelta_Ozone_CA := ABS(rExhaust_OzoneGas_ChC - rExhaust_OzoneGas_ChA);

bDiscrepancy_Ozone_AB := (rDelta_Ozone_AB > 0.020) OR bExhaust_OzoneSensorFault_ChA OR bExhaust_OzoneSensorFault_ChB;
bDiscrepancy_Ozone_BC := (rDelta_Ozone_BC > 0.020) OR bExhaust_OzoneSensorFault_ChB OR bExhaust_OzoneSensorFault_ChC;
bDiscrepancy_Ozone_CA := (rDelta_Ozone_CA > 0.020) OR bExhaust_OzoneSensorFault_ChC OR bExhaust_OzoneSensorFault_ChA;

IF bDiscrepancy_Ozone_AB THEN
    tTimer_Ozone_AB := tTimer_Ozone_AB + tTaskScanTime;
ELSE
    IF tTimer_Ozone_AB > tTaskScanTime THEN
        tTimer_Ozone_AB := tTimer_Ozone_AB - tTaskScanTime;
    ELSE
        tTimer_Ozone_AB := T#0S;
    END_IF;
END_IF;

IF bDiscrepancy_Ozone_BC THEN
    tTimer_Ozone_BC := tTimer_Ozone_BC + tTaskScanTime;
ELSE
    IF tTimer_Ozone_BC > tTaskScanTime THEN
        tTimer_Ozone_BC := tTimer_Ozone_BC - tTaskScanTime;
    ELSE
        tTimer_Ozone_BC := T#0S;
    END_IF;
END_IF;

IF bDiscrepancy_Ozone_CA THEN
    tTimer_Ozone_CA := tTimer_Ozone_CA + tTaskScanTime;
ELSE
    IF tTimer_Ozone_CA > tTaskScanTime THEN
        tTimer_Ozone_CA := tTimer_Ozone_CA - tTaskScanTime;
    ELSE
        tTimer_Ozone_CA := T#0S;
    END_IF;
END_IF;

IF (tTimer_Ozone_AB > T#200MS) AND (tTimer_Ozone_CA > T#200MS) THEN
    bHealthy_Ozone_ChA := FALSE;
END_IF;
IF (tTimer_Ozone_AB > T#200MS) AND (tTimer_Ozone_BC > T#200MS) THEN
    bHealthy_Ozone_ChB := FALSE;
END_IF;
IF (tTimer_Ozone_BC > T#200MS) AND (tTimer_Ozone_CA > T#200MS) THEN
    bHealthy_Ozone_ChC := FALSE;
END_IF;

IF bHealthy_Ozone_ChA AND bHealthy_Ozone_ChB AND bHealthy_Ozone_ChC THEN
    IF (rExhaust_OzoneGas_ChA <= rExhaust_OzoneGas_ChB AND rExhaust_OzoneGas_ChB <= rExhaust_OzoneGas_ChC) OR
       (rExhaust_OzoneGas_ChC <= rExhaust_OzoneGas_ChB AND rExhaust_OzoneGas_ChB <= rExhaust_OzoneGas_ChA) THEN
        rEstimated_ExhaustOzone_Voted := rExhaust_OzoneGas_ChB;
    ELSIF (rExhaust_OzoneGas_ChB <= rExhaust_OzoneGas_ChA AND rExhaust_OzoneGas_ChA <= rExhaust_OzoneGas_ChC) OR
          (rExhaust_OzoneGas_ChC <= rExhaust_OzoneGas_ChA AND rExhaust_OzoneGas_ChA <= rExhaust_OzoneGas_ChB) THEN
        rEstimated_ExhaustOzone_Voted := rExhaust_OzoneGas_ChA;
    ELSE
        rEstimated_ExhaustOzone_Voted := rExhaust_OzoneGas_ChC;
    END_IF;
ELSIF bHealthy_Ozone_ChA AND bHealthy_Ozone_ChB THEN
    rEstimated_ExhaustOzone_Voted := (rExhaust_OzoneGas_ChA + rExhaust_OzoneGas_ChB) * 0.5;
ELSIF bHealthy_Ozone_ChB AND bHealthy_Ozone_ChC THEN
    rEstimated_ExhaustOzone_Voted := (rExhaust_OzoneGas_ChB + rExhaust_OzoneGas_ChC) * 0.5;
ELSIF bHealthy_Ozone_ChA AND bHealthy_Ozone_ChC THEN
    rEstimated_ExhaustOzone_Voted := (rExhaust_OzoneGas_ChA + rExhaust_OzoneGas_ChC) * 0.5;
ELSIF bHealthy_Ozone_ChA THEN
    rEstimated_ExhaustOzone_Voted := rExhaust_OzoneGas_ChA;
ELSIF bHealthy_Ozone_ChB THEN
    rEstimated_ExhaustOzone_Voted := rExhaust_OzoneGas_ChB;
ELSE
    rEstimated_ExhaustOzone_Voted := rExhaust_OzoneGas_ChC;
END_IF;
rFiltered_ExhaustOzone := rEstimated_ExhaustOzone_Voted;

(* --- TRIAD 7: CHAMBER STATIC PRESSURE & VENTILATION SENSORS (2oo3 TMR) [mbar] --- *)
rDelta_Press_AB := ABS(rChamber_StaticPress_ChA - rChamber_StaticPress_ChB);
rDelta_Press_BC := ABS(rChamber_StaticPress_ChB - rChamber_StaticPress_ChC);
rDelta_Press_CA := ABS(rChamber_StaticPress_ChC - rChamber_StaticPress_ChA);

bDiscrepancy_Press_AB := (rDelta_Press_AB > 1.5);
bDiscrepancy_Press_BC := (rDelta_Press_BC > 1.5);
bDiscrepancy_Press_CA := (rDelta_Press_CA > 1.5);

IF bHealthy_Press_ChA AND bHealthy_Press_ChB AND bHealthy_Press_ChC THEN
    IF (rChamber_StaticPress_ChA <= rChamber_StaticPress_ChB AND rChamber_StaticPress_ChB <= rChamber_StaticPress_ChC) OR
       (rChamber_StaticPress_ChC <= rChamber_StaticPress_ChB AND rChamber_StaticPress_ChB <= rChamber_StaticPress_ChA) THEN
        rEstimated_ChamberPress_Voted := rChamber_StaticPress_ChB;
    ELSIF (rChamber_StaticPress_ChB <= rChamber_StaticPress_ChA AND rChamber_StaticPress_ChA <= rChamber_StaticPress_ChC) OR
          (rChamber_StaticPress_ChC <= rChamber_StaticPress_ChA AND rChamber_StaticPress_ChA <= rChamber_StaticPress_ChB) THEN
        rEstimated_ChamberPress_Voted := rChamber_StaticPress_ChA;
    ELSE
        rEstimated_ChamberPress_Voted := rChamber_StaticPress_ChC;
    END_IF;
ELSE
    rEstimated_ChamberPress_Voted := (rChamber_StaticPress_ChA + rChamber_StaticPress_ChB + rChamber_StaticPress_ChC) / 3.0;
END_IF;
rFiltered_ChamberPress := rEstimated_ChamberPress_Voted;

(* Additional Auxiliary Sensor Evaluated Averages *)
rEstimated_PiezoTemp_Voted := (rPiezoTransducer_Temp_ChA + rPiezoTransducer_Temp_ChB + rPiezoTransducer_Temp_ChC) / 3.0;
rEstimated_AcidVapor_Voted := (rExhaust_AcidVapor_ChA + rExhaust_AcidVapor_ChB + rExhaust_AcidVapor_ChC) / 3.0;

(*
=========================================================================================
  PHASE 3: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE OBSERVER & HYDRODYNAMIC ACOUSTIC PHYSICS
=========================================================================================
*)
(* Step 3.1: Physical Control Input Vector u[1..6] Assignment *)
rControl_u_1 := rFiltered_ChuckSpeed;         (* u[1]: Spindle rotational speed [rpm] *)
rControl_u_2 := rFiltered_RF_ForwardPower;    (* u[2]: Megasonic RF acoustic power [W] *)
IF nSubPhase_Current = 3 THEN
    rControl_u_3 := rFiltered_SC1_Flow;       (* u[3]: Active chemical SC1 delivery flow [ml/min] *)
ELSIF nSubPhase_Current = 5 THEN
    rControl_u_3 := rFiltered_DHF_Flow;       (* u[3]: Active chemical DHF acid delivery flow [ml/min] *)
ELSE
    rControl_u_3 := rFiltered_UPW_Flow;       (* u[3]: Active chemical UPW rinse flow [ml/min] *)
END_IF;
rControl_u_4 := rArm1_ActualPosition_mm;      (* u[4]: Chemical dispense swing arm radial position [mm] *)
rControl_u_5 := rRecipe_IPAVaporFlow_slm;     (* u[5]: Isopropyl alcohol carrier vapor delivery flow [slm] *)
rControl_u_6 := rFiltered_ChamberPress;       (* u[6]: Sealed process bowl differential pressure [mbar] *)

(* Step 3.2: Physical Measurement Vector y[1..8] Assignment from Voted Sensor Triads *)
rMeas_y_1 := rEstimated_ChuckSpeed_Voted;     (* y[1]: Voted spindle speed resolver [rpm] *)
rMeas_y_2 := rEstimated_WaferTemp_Voted;      (* y[2]: Voted wafer surface pyrometer temperature [deg C] *)
rMeas_y_3 := rEstimated_MegasonicPower_Voted; (* y[3]: Voted forward RF power coupler [W] *)
IF nSubPhase_Current = 3 THEN
    rMeas_y_4 := rEstimated_SC1_Flow_Voted;   (* y[4]: Voted chemical delivery flowmeter [ml/min] *)
ELSIF nSubPhase_Current = 5 THEN
    rMeas_y_4 := rEstimated_DHF_Flow_Voted;   (* y[4]: Voted chemical delivery flowmeter [ml/min] *)
ELSE
    rMeas_y_4 := rEstimated_UPW_Flow_Voted;   (* y[4]: Voted chemical delivery flowmeter [ml/min] *)
END_IF;
rMeas_y_5 := rEstimated_ExhaustOzone_Voted;  (* y[5]: Voted exhaust duct ozone gas level [ppm] *)
rMeas_y_6 := rEstimated_ChamberPress_Voted;  (* y[6]: Voted chamber static differential pressure [mbar] *)
rMeas_y_7 := rEstimated_PiezoTemp_Voted;     (* y[7]: Voted megasonic PZT crystal temperature [deg C] *)
rMeas_y_8 := rEstimated_AcidVapor_Voted;     (* y[8]: Voted exhaust duct HF acid vapor [ppm] *)

(* Step 3.3: Discrete State-Space Prior Prediction: x_prior = A * x_hat + B * u *)
rX_Prior_1 :=
        (rMat_A_1_1 * rX_Hat_1) +
        (rMat_A_1_2 * rX_Hat_2) +
        (rMat_A_1_3 * rX_Hat_3) +
        (rMat_A_1_4 * rX_Hat_4) +
        (rMat_A_1_5 * rX_Hat_5) +
        (rMat_A_1_6 * rX_Hat_6) +
        (rMat_A_1_7 * rX_Hat_7) +
        (rMat_A_1_8 * rX_Hat_8) +
        (rMat_B_1_1 * rControl_u_1) +
        (rMat_B_1_2 * rControl_u_2) +
        (rMat_B_1_3 * rControl_u_3) +
        (rMat_B_1_4 * rControl_u_4) +
        (rMat_B_1_5 * rControl_u_5) +
        (rMat_B_1_6 * rControl_u_6);

rX_Prior_2 :=
        (rMat_A_2_1 * rX_Hat_1) +
        (rMat_A_2_2 * rX_Hat_2) +
        (rMat_A_2_3 * rX_Hat_3) +
        (rMat_A_2_4 * rX_Hat_4) +
        (rMat_A_2_5 * rX_Hat_5) +
        (rMat_A_2_6 * rX_Hat_6) +
        (rMat_A_2_7 * rX_Hat_7) +
        (rMat_A_2_8 * rX_Hat_8) +
        (rMat_B_2_1 * rControl_u_1) +
        (rMat_B_2_2 * rControl_u_2) +
        (rMat_B_2_3 * rControl_u_3) +
        (rMat_B_2_4 * rControl_u_4) +
        (rMat_B_2_5 * rControl_u_5) +
        (rMat_B_2_6 * rControl_u_6);

rX_Prior_3 :=
        (rMat_A_3_1 * rX_Hat_1) +
        (rMat_A_3_2 * rX_Hat_2) +
        (rMat_A_3_3 * rX_Hat_3) +
        (rMat_A_3_4 * rX_Hat_4) +
        (rMat_A_3_5 * rX_Hat_5) +
        (rMat_A_3_6 * rX_Hat_6) +
        (rMat_A_3_7 * rX_Hat_7) +
        (rMat_A_3_8 * rX_Hat_8) +
        (rMat_B_3_1 * rControl_u_1) +
        (rMat_B_3_2 * rControl_u_2) +
        (rMat_B_3_3 * rControl_u_3) +
        (rMat_B_3_4 * rControl_u_4) +
        (rMat_B_3_5 * rControl_u_5) +
        (rMat_B_3_6 * rControl_u_6);

rX_Prior_4 :=
        (rMat_A_4_1 * rX_Hat_1) +
        (rMat_A_4_2 * rX_Hat_2) +
        (rMat_A_4_3 * rX_Hat_3) +
        (rMat_A_4_4 * rX_Hat_4) +
        (rMat_A_4_5 * rX_Hat_5) +
        (rMat_A_4_6 * rX_Hat_6) +
        (rMat_A_4_7 * rX_Hat_7) +
        (rMat_A_4_8 * rX_Hat_8) +
        (rMat_B_4_1 * rControl_u_1) +
        (rMat_B_4_2 * rControl_u_2) +
        (rMat_B_4_3 * rControl_u_3) +
        (rMat_B_4_4 * rControl_u_4) +
        (rMat_B_4_5 * rControl_u_5) +
        (rMat_B_4_6 * rControl_u_6);

rX_Prior_5 :=
        (rMat_A_5_1 * rX_Hat_1) +
        (rMat_A_5_2 * rX_Hat_2) +
        (rMat_A_5_3 * rX_Hat_3) +
        (rMat_A_5_4 * rX_Hat_4) +
        (rMat_A_5_5 * rX_Hat_5) +
        (rMat_A_5_6 * rX_Hat_6) +
        (rMat_A_5_7 * rX_Hat_7) +
        (rMat_A_5_8 * rX_Hat_8) +
        (rMat_B_5_1 * rControl_u_1) +
        (rMat_B_5_2 * rControl_u_2) +
        (rMat_B_5_3 * rControl_u_3) +
        (rMat_B_5_4 * rControl_u_4) +
        (rMat_B_5_5 * rControl_u_5) +
        (rMat_B_5_6 * rControl_u_6);

rX_Prior_6 :=
        (rMat_A_6_1 * rX_Hat_1) +
        (rMat_A_6_2 * rX_Hat_2) +
        (rMat_A_6_3 * rX_Hat_3) +
        (rMat_A_6_4 * rX_Hat_4) +
        (rMat_A_6_5 * rX_Hat_5) +
        (rMat_A_6_6 * rX_Hat_6) +
        (rMat_A_6_7 * rX_Hat_7) +
        (rMat_A_6_8 * rX_Hat_8) +
        (rMat_B_6_1 * rControl_u_1) +
        (rMat_B_6_2 * rControl_u_2) +
        (rMat_B_6_3 * rControl_u_3) +
        (rMat_B_6_4 * rControl_u_4) +
        (rMat_B_6_5 * rControl_u_5) +
        (rMat_B_6_6 * rControl_u_6);

rX_Prior_7 :=
        (rMat_A_7_1 * rX_Hat_1) +
        (rMat_A_7_2 * rX_Hat_2) +
        (rMat_A_7_3 * rX_Hat_3) +
        (rMat_A_7_4 * rX_Hat_4) +
        (rMat_A_7_5 * rX_Hat_5) +
        (rMat_A_7_6 * rX_Hat_6) +
        (rMat_A_7_7 * rX_Hat_7) +
        (rMat_A_7_8 * rX_Hat_8) +
        (rMat_B_7_1 * rControl_u_1) +
        (rMat_B_7_2 * rControl_u_2) +
        (rMat_B_7_3 * rControl_u_3) +
        (rMat_B_7_4 * rControl_u_4) +
        (rMat_B_7_5 * rControl_u_5) +
        (rMat_B_7_6 * rControl_u_6);

rX_Prior_8 :=
        (rMat_A_8_1 * rX_Hat_1) +
        (rMat_A_8_2 * rX_Hat_2) +
        (rMat_A_8_3 * rX_Hat_3) +
        (rMat_A_8_4 * rX_Hat_4) +
        (rMat_A_8_5 * rX_Hat_5) +
        (rMat_A_8_6 * rX_Hat_6) +
        (rMat_A_8_7 * rX_Hat_7) +
        (rMat_A_8_8 * rX_Hat_8) +
        (rMat_B_8_1 * rControl_u_1) +
        (rMat_B_8_2 * rControl_u_2) +
        (rMat_B_8_3 * rControl_u_3) +
        (rMat_B_8_4 * rControl_u_4) +
        (rMat_B_8_5 * rControl_u_5) +
        (rMat_B_8_6 * rControl_u_6);

(* Step 3.4: Output Measurement Prediction: y_pred = C * x_prior *)
rMeas_y_pred_1 :=
        (rMat_C_1_1 * rX_Prior_1) +
        (rMat_C_1_2 * rX_Prior_2) +
        (rMat_C_1_3 * rX_Prior_3) +
        (rMat_C_1_4 * rX_Prior_4) +
        (rMat_C_1_5 * rX_Prior_5) +
        (rMat_C_1_6 * rX_Prior_6) +
        (rMat_C_1_7 * rX_Prior_7) +
        (rMat_C_1_8 * rX_Prior_8);

rMeas_y_pred_2 :=
        (rMat_C_2_1 * rX_Prior_1) +
        (rMat_C_2_2 * rX_Prior_2) +
        (rMat_C_2_3 * rX_Prior_3) +
        (rMat_C_2_4 * rX_Prior_4) +
        (rMat_C_2_5 * rX_Prior_5) +
        (rMat_C_2_6 * rX_Prior_6) +
        (rMat_C_2_7 * rX_Prior_7) +
        (rMat_C_2_8 * rX_Prior_8);

rMeas_y_pred_3 :=
        (rMat_C_3_1 * rX_Prior_1) +
        (rMat_C_3_2 * rX_Prior_2) +
        (rMat_C_3_3 * rX_Prior_3) +
        (rMat_C_3_4 * rX_Prior_4) +
        (rMat_C_3_5 * rX_Prior_5) +
        (rMat_C_3_6 * rX_Prior_6) +
        (rMat_C_3_7 * rX_Prior_7) +
        (rMat_C_3_8 * rX_Prior_8);

rMeas_y_pred_4 :=
        (rMat_C_4_1 * rX_Prior_1) +
        (rMat_C_4_2 * rX_Prior_2) +
        (rMat_C_4_3 * rX_Prior_3) +
        (rMat_C_4_4 * rX_Prior_4) +
        (rMat_C_4_5 * rX_Prior_5) +
        (rMat_C_4_6 * rX_Prior_6) +
        (rMat_C_4_7 * rX_Prior_7) +
        (rMat_C_4_8 * rX_Prior_8);

rMeas_y_pred_5 :=
        (rMat_C_5_1 * rX_Prior_1) +
        (rMat_C_5_2 * rX_Prior_2) +
        (rMat_C_5_3 * rX_Prior_3) +
        (rMat_C_5_4 * rX_Prior_4) +
        (rMat_C_5_5 * rX_Prior_5) +
        (rMat_C_5_6 * rX_Prior_6) +
        (rMat_C_5_7 * rX_Prior_7) +
        (rMat_C_5_8 * rX_Prior_8);

rMeas_y_pred_6 :=
        (rMat_C_6_1 * rX_Prior_1) +
        (rMat_C_6_2 * rX_Prior_2) +
        (rMat_C_6_3 * rX_Prior_3) +
        (rMat_C_6_4 * rX_Prior_4) +
        (rMat_C_6_5 * rX_Prior_5) +
        (rMat_C_6_6 * rX_Prior_6) +
        (rMat_C_6_7 * rX_Prior_7) +
        (rMat_C_6_8 * rX_Prior_8);

rMeas_y_pred_7 :=
        (rMat_C_7_1 * rX_Prior_1) +
        (rMat_C_7_2 * rX_Prior_2) +
        (rMat_C_7_3 * rX_Prior_3) +
        (rMat_C_7_4 * rX_Prior_4) +
        (rMat_C_7_5 * rX_Prior_5) +
        (rMat_C_7_6 * rX_Prior_6) +
        (rMat_C_7_7 * rX_Prior_7) +
        (rMat_C_7_8 * rX_Prior_8);

rMeas_y_pred_8 :=
        (rMat_C_8_1 * rX_Prior_1) +
        (rMat_C_8_2 * rX_Prior_2) +
        (rMat_C_8_3 * rX_Prior_3) +
        (rMat_C_8_4 * rX_Prior_4) +
        (rMat_C_8_5 * rX_Prior_5) +
        (rMat_C_8_6 * rX_Prior_6) +
        (rMat_C_8_7 * rX_Prior_7) +
        (rMat_C_8_8 * rX_Prior_8);

(* Step 3.5: Innovation Residual Vector Computation: e_y = y - y_pred *)
rInnov_Residual_1 := rMeas_y_1 - rMeas_y_pred_1;
rInnov_Residual_2 := rMeas_y_2 - rMeas_y_pred_2;
rInnov_Residual_3 := rMeas_y_3 - rMeas_y_pred_3;
rInnov_Residual_4 := rMeas_y_4 - rMeas_y_pred_4;
rInnov_Residual_5 := rMeas_y_5 - rMeas_y_pred_5;
rInnov_Residual_6 := rMeas_y_6 - rMeas_y_pred_6;
rInnov_Residual_7 := rMeas_y_7 - rMeas_y_pred_7;
rInnov_Residual_8 := rMeas_y_8 - rMeas_y_pred_8;

(* Step 3.6: Luenberger Observer Posterior State Update: x_post = x_prior + L * e_y *)
rX_Hat_1 := rX_Prior_1 +
        ((rMat_L_1_1 * rInnov_Residual_1) +
        (rMat_L_1_2 * rInnov_Residual_2) +
        (rMat_L_1_3 * rInnov_Residual_3) +
        (rMat_L_1_4 * rInnov_Residual_4) +
        (rMat_L_1_5 * rInnov_Residual_5) +
        (rMat_L_1_6 * rInnov_Residual_6) +
        (rMat_L_1_7 * rInnov_Residual_7) +
        (rMat_L_1_8 * rInnov_Residual_8));

rX_Hat_2 := rX_Prior_2 +
        ((rMat_L_2_1 * rInnov_Residual_1) +
        (rMat_L_2_2 * rInnov_Residual_2) +
        (rMat_L_2_3 * rInnov_Residual_3) +
        (rMat_L_2_4 * rInnov_Residual_4) +
        (rMat_L_2_5 * rInnov_Residual_5) +
        (rMat_L_2_6 * rInnov_Residual_6) +
        (rMat_L_2_7 * rInnov_Residual_7) +
        (rMat_L_2_8 * rInnov_Residual_8));

rX_Hat_3 := rX_Prior_3 +
        ((rMat_L_3_1 * rInnov_Residual_1) +
        (rMat_L_3_2 * rInnov_Residual_2) +
        (rMat_L_3_3 * rInnov_Residual_3) +
        (rMat_L_3_4 * rInnov_Residual_4) +
        (rMat_L_3_5 * rInnov_Residual_5) +
        (rMat_L_3_6 * rInnov_Residual_6) +
        (rMat_L_3_7 * rInnov_Residual_7) +
        (rMat_L_3_8 * rInnov_Residual_8));

rX_Hat_4 := rX_Prior_4 +
        ((rMat_L_4_1 * rInnov_Residual_1) +
        (rMat_L_4_2 * rInnov_Residual_2) +
        (rMat_L_4_3 * rInnov_Residual_3) +
        (rMat_L_4_4 * rInnov_Residual_4) +
        (rMat_L_4_5 * rInnov_Residual_5) +
        (rMat_L_4_6 * rInnov_Residual_6) +
        (rMat_L_4_7 * rInnov_Residual_7) +
        (rMat_L_4_8 * rInnov_Residual_8));

rX_Hat_5 := rX_Prior_5 +
        ((rMat_L_5_1 * rInnov_Residual_1) +
        (rMat_L_5_2 * rInnov_Residual_2) +
        (rMat_L_5_3 * rInnov_Residual_3) +
        (rMat_L_5_4 * rInnov_Residual_4) +
        (rMat_L_5_5 * rInnov_Residual_5) +
        (rMat_L_5_6 * rInnov_Residual_6) +
        (rMat_L_5_7 * rInnov_Residual_7) +
        (rMat_L_5_8 * rInnov_Residual_8));

rX_Hat_6 := rX_Prior_6 +
        ((rMat_L_6_1 * rInnov_Residual_1) +
        (rMat_L_6_2 * rInnov_Residual_2) +
        (rMat_L_6_3 * rInnov_Residual_3) +
        (rMat_L_6_4 * rInnov_Residual_4) +
        (rMat_L_6_5 * rInnov_Residual_5) +
        (rMat_L_6_6 * rInnov_Residual_6) +
        (rMat_L_6_7 * rInnov_Residual_7) +
        (rMat_L_6_8 * rInnov_Residual_8));

rX_Hat_7 := rX_Prior_7 +
        ((rMat_L_7_1 * rInnov_Residual_1) +
        (rMat_L_7_2 * rInnov_Residual_2) +
        (rMat_L_7_3 * rInnov_Residual_3) +
        (rMat_L_7_4 * rInnov_Residual_4) +
        (rMat_L_7_5 * rInnov_Residual_5) +
        (rMat_L_7_6 * rInnov_Residual_6) +
        (rMat_L_7_7 * rInnov_Residual_7) +
        (rMat_L_7_8 * rInnov_Residual_8));

rX_Hat_8 := rX_Prior_8 +
        ((rMat_L_8_1 * rInnov_Residual_1) +
        (rMat_L_8_2 * rInnov_Residual_2) +
        (rMat_L_8_3 * rInnov_Residual_3) +
        (rMat_L_8_4 * rInnov_Residual_4) +
        (rMat_L_8_5 * rInnov_Residual_5) +
        (rMat_L_8_6 * rInnov_Residual_6) +
        (rMat_L_8_7 * rInnov_Residual_7) +
        (rMat_L_8_8 * rInnov_Residual_8));

(*
-----------------------------------------------------------------------------------------
  Step 3.7: VON KARMAN SWIRLING BOUNDARY LAYER FILM DYNAMICS ON 300 mm ROTATING DISK
-----------------------------------------------------------------------------------------
*)
(* Angular velocity conversion: omega = 2 * pi * N / 60 [rad/s] *)
IF rFiltered_ChuckSpeed > 10.0 THEN
    (* Compute rotational speed in rad/s *)
    rState_Reference_1 := (2.0 * rConst_Pi * rFiltered_ChuckSpeed) / 60.0;
    (* Ekman boundary layer viscous diffusion scale: delta_Ekman = sqrt(nu / omega) [m] *)
    rState_Reference_2 := SQRT(rConst_KinematicVisc_UPW / rState_Reference_1);
    (* Theoretical asymptotic Von Karman liquid film thickness: h_f = (3*nu*Q / (2*pi*omega^2*r^2))^(1/3) *)
    (* At radius r = 0.150 m (wafer bevel edge) *)
    (* Viscous centrifugal shear equilibrium *)
    rEstimated_LiquidFilmThickness := (rX_Hat_1 * 0.85) + (rState_Reference_2 * 1.0E6 * 0.15);
    (* Radial surface convective velocity: v_r = omega^2 * r * h_f^2 / (3 * nu) [m/s] *)
    rEstimated_RadialFlowVelocity := (rState_Reference_1 * rState_Reference_1 * 0.150 * (rEstimated_LiquidFilmThickness * 1.0E-6) * (rEstimated_LiquidFilmThickness * 1.0E-6)) / (3.0 * rConst_KinematicVisc_UPW);
ELSE
    rEstimated_LiquidFilmThickness := 85.0; (* Static puddle wetting meniscus thickness [um] *)
    rEstimated_RadialFlowVelocity := 0.0;
END_IF;

(*
-----------------------------------------------------------------------------------------
  Step 3.8: RAYLEIGH-PLESSET ACOUSTIC CAVITATION DYNAMICS & SCHLICHTING STREAMING
-----------------------------------------------------------------------------------------
*)
(* Acoustic power density across active 300 mm wafer area (A_wafer = pi * (0.150)^2 = 0.07068 m2 = 706.8 cm2) *)
IF rFiltered_RF_ForwardPower > 5.0 THEN
    (* Acoustic intensity: I_ac = P_fwd / A_wafer [W/cm2] *)
    rEstimated_AcousticCavEnergy := rFiltered_RF_ForwardPower / 706.86;
    (* Acoustic pressure amplitude: P_A = sqrt(2 * rho * c * I_ac) [Pa] *)
    (* Schlichting boundary layer acoustic streaming velocity: v_streaming = (3/8) * P_A^2 / (rho0^2 * c0^3) *)
    (* Acoustic streaming drag on nano-particles removes sub-5 nm contaminants (PRE > 99.2%) *)
    IF rEstimated_AcousticCavEnergy > rConst_CavitationThreshold_W THEN
        (* Transient cavitation bubble collapse generates localized micro-jets *)
        rSPC_ParticleRemovalEff_pct := 99.2 + ((rEstimated_AcousticCavEnergy - rConst_CavitationThreshold_W) * 0.55);
        IF rSPC_ParticleRemovalEff_pct > 99.95 THEN
            rSPC_ParticleRemovalEff_pct := 99.95;
        END_IF;
    ELSE
        (* Sub-cavitation stable acoustic streaming regime *)
        rSPC_ParticleRemovalEff_pct := 97.5 + (rEstimated_AcousticCavEnergy * 1.8);
    END_IF;
ELSE
    rEstimated_AcousticCavEnergy := 0.0;
    rSPC_ParticleRemovalEff_pct := 85.0;
END_IF;

(*
-----------------------------------------------------------------------------------------
  Step 3.9: LANGMUIR-HINSHELWOOD NATIVE OXIDE ETCH KINETICS (1:100 DILUTE HF)
-----------------------------------------------------------------------------------------
*)
(* Reaction: SiO2 + 6 HF -> H2SiF6 + 2 H2O *)
IF (nSubPhase_Current = 5) AND (rFiltered_DHF_Flow > 200.0) THEN
    (* Surface etch rate dependency on temperature and chemical concentration *)
    (* Arrhenius acceleration factor: exp(-Ea / (R*T)) normalized around 23 deg C (296.15 K) *)
    (* Etch rate: R_etch ~ k_0 * (1 + 0.025 * (T_w - 23.0)) [nm/s] *)
    rState_Reference_3 := rConst_EtchRateCoeff_DHF * (1.0 + (0.025 * (rFiltered_WaferTemp - 23.0)));
    (* Euler integration of cumulative oxide etched depth *)
    rEstimated_OxideEtchDepth_nm := rEstimated_OxideEtchDepth_nm + (rState_Reference_3 * rScanDeltaT);
END_IF;

(*
-----------------------------------------------------------------------------------------
  Step 3.10: MARANGONI SURFACE TENSION GRADIENT & ZERO-WATERMARK DRYING MENISCUS
-----------------------------------------------------------------------------------------
*)
(* Surface tension differential: Delta_gamma = gamma_UPW (72.8 mN/m) - gamma_IPA (21.7 mN/m) = 51.1 mN/m *)
IF (nSubPhase_Current = 10) AND (rRecipe_IPAVaporFlow_slm > 2.0) THEN
    (* Concentration gradient dC_IPA/dr established by drying arm dispensing IPA vapor *)
    rEstimated_IPAGradient_pct_mm := (rRecipe_IPAVaporFlow_slm / 20.0) * 4.5;
    (* Marangoni force pulling liquid outward/inward away from drying boundary: F_M = 2*pi*r * dgamma/dr *)
    (* dgamma/dr = (dgamma/dC) * (dC/dr) *)
    rEstimated_MarangoniForce_mN := 2.0 * rConst_Pi * 0.150 * (51.1E-3 * rEstimated_IPAGradient_pct_mm * 1000.0);
ELSE
    rEstimated_IPAGradient_pct_mm := 0.0;
    rEstimated_MarangoniForce_mN := 0.0;
END_IF;

(* Step 3.11: Feed Observed States into Telemetry & Diagnostic Outputs *)
rEstimated_DissolvedOzone_ppm := rX_Hat_4;

(*
=========================================================================================
  PHASE 4: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8) WITH UNROLLED PGD OPTIMIZATION
=========================================================================================
*)
(*
  Horizon Length: N = 8 discrete steps | State Dimension: n_x = 8 | Control Dimension: n_u = 6
  Cost Functional: J = 0.5 * sum_{k=0}^{7} [ (x_k - x_ref)'*Q*(x_k - x_ref) + u_k'*R*u_k ]
                       + 0.5 * (x_8 - x_ref)'*P*(x_8 - x_ref)
  Backward Adjoint Costate Recursion: lambda_k = A^T * lambda_{k+1} + Q * (x_k - x_ref)
  Control Gradient: grad_{u_k}(J) = B^T * lambda_{k+1} + R * u_k
  Projection Operator: Bounds clamping on physical actuator limits and slew rates.
*)

(* Step 4.1: Parameterize Horizon Reference Trajectories x_ref[k, 1..8] based on Active Sub-Phase *)
(* Horizon Step 0 Reference Vector *)
IF nSubPhase_Current = 3 THEN (* SC1 Megasonic Particle Strip *)
    rMPC_X_Ref_0_1 := 45.0;                             (* Liquid film thickness: 45.0 um *)
    rMPC_X_Ref_0_2 := 0.35;                             (* Radial flow velocity: 0.35 m/s *)
    rMPC_X_Ref_0_3 := rRecipe_SC1_ChemicalTemp_degC;    (* Wafer surface temp: 65.0 C *)
    rMPC_X_Ref_0_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_0_5 := 0.0;                              (* Native oxide etch: 0.0 nm *)
    rMPC_X_Ref_0_6 := 0.17;                             (* Acoustic energy density: 0.17 W/cm2 *)
    rMPC_X_Ref_0_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_0_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 5 THEN (* DHF Native Oxide Etch *)
    rMPC_X_Ref_0_1 := 52.0;                             (* Liquid film thickness: 52.0 um *)
    rMPC_X_Ref_0_2 := 0.28;                             (* Radial flow velocity: 0.28 m/s *)
    rMPC_X_Ref_0_3 := 23.0;                             (* Wafer surface temp: 23.0 C *)
    rMPC_X_Ref_0_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_0_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Target oxide etch: 2.50 nm *)
    rMPC_X_Ref_0_6 := 0.0;                              (* Acoustic energy density: 0.0 W/cm2 *)
    rMPC_X_Ref_0_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_0_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 10 THEN (* N2/IPA Marangoni Drying *)
    rMPC_X_Ref_0_1 := 5.0;                              (* Ultra-thin boundary layer: 5.0 um *)
    rMPC_X_Ref_0_2 := 0.12;                             (* Radial flow velocity: 0.12 m/s *)
    rMPC_X_Ref_0_3 := 24.5;                             (* Wafer surface temp: 24.5 C *)
    rMPC_X_Ref_0_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_0_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_0_6 := 0.0;                              (* Acoustic energy: 0.0 W/cm2 *)
    rMPC_X_Ref_0_7 := 4.2;                              (* Target IPA gradient: 4.2 %/mm *)
    rMPC_X_Ref_0_8 := 18.5;                             (* Target Marangoni meniscus pull: 18.5 mN *)
ELSE (* Default Cascade Rinse / Passivation *)
    rMPC_X_Ref_0_1 := 65.0;                             (* Baseline UPW film thickness: 65.0 um *)
    rMPC_X_Ref_0_2 := 0.45;                             (* Radial flow velocity: 0.45 m/s *)
    rMPC_X_Ref_0_3 := 22.0;                             (* Baseline rinse temp: 22.0 C *)
    rMPC_X_Ref_0_4 := rRecipe_DIO3_Concentration_ppm;   (* Passivation ozone: 25.0 ppm *)
    rMPC_X_Ref_0_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_0_6 := 0.05;                             (* Gentle acoustic rinse energy: 0.05 W/cm2 *)
    rMPC_X_Ref_0_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_0_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
END_IF;

(* Horizon Step 1 Reference Vector *)
IF nSubPhase_Current = 3 THEN (* SC1 Megasonic Particle Strip *)
    rMPC_X_Ref_1_1 := 45.0;                             (* Liquid film thickness: 45.0 um *)
    rMPC_X_Ref_1_2 := 0.35;                             (* Radial flow velocity: 0.35 m/s *)
    rMPC_X_Ref_1_3 := rRecipe_SC1_ChemicalTemp_degC;    (* Wafer surface temp: 65.0 C *)
    rMPC_X_Ref_1_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_1_5 := 0.0;                              (* Native oxide etch: 0.0 nm *)
    rMPC_X_Ref_1_6 := 0.17;                             (* Acoustic energy density: 0.17 W/cm2 *)
    rMPC_X_Ref_1_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_1_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 5 THEN (* DHF Native Oxide Etch *)
    rMPC_X_Ref_1_1 := 52.0;                             (* Liquid film thickness: 52.0 um *)
    rMPC_X_Ref_1_2 := 0.28;                             (* Radial flow velocity: 0.28 m/s *)
    rMPC_X_Ref_1_3 := 23.0;                             (* Wafer surface temp: 23.0 C *)
    rMPC_X_Ref_1_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_1_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Target oxide etch: 2.50 nm *)
    rMPC_X_Ref_1_6 := 0.0;                              (* Acoustic energy density: 0.0 W/cm2 *)
    rMPC_X_Ref_1_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_1_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 10 THEN (* N2/IPA Marangoni Drying *)
    rMPC_X_Ref_1_1 := 5.0;                              (* Ultra-thin boundary layer: 5.0 um *)
    rMPC_X_Ref_1_2 := 0.12;                             (* Radial flow velocity: 0.12 m/s *)
    rMPC_X_Ref_1_3 := 24.5;                             (* Wafer surface temp: 24.5 C *)
    rMPC_X_Ref_1_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_1_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_1_6 := 0.0;                              (* Acoustic energy: 0.0 W/cm2 *)
    rMPC_X_Ref_1_7 := 4.2;                              (* Target IPA gradient: 4.2 %/mm *)
    rMPC_X_Ref_1_8 := 18.5;                             (* Target Marangoni meniscus pull: 18.5 mN *)
ELSE (* Default Cascade Rinse / Passivation *)
    rMPC_X_Ref_1_1 := 65.0;                             (* Baseline UPW film thickness: 65.0 um *)
    rMPC_X_Ref_1_2 := 0.45;                             (* Radial flow velocity: 0.45 m/s *)
    rMPC_X_Ref_1_3 := 22.0;                             (* Baseline rinse temp: 22.0 C *)
    rMPC_X_Ref_1_4 := rRecipe_DIO3_Concentration_ppm;   (* Passivation ozone: 25.0 ppm *)
    rMPC_X_Ref_1_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_1_6 := 0.05;                             (* Gentle acoustic rinse energy: 0.05 W/cm2 *)
    rMPC_X_Ref_1_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_1_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
END_IF;

(* Horizon Step 2 Reference Vector *)
IF nSubPhase_Current = 3 THEN (* SC1 Megasonic Particle Strip *)
    rMPC_X_Ref_2_1 := 45.0;                             (* Liquid film thickness: 45.0 um *)
    rMPC_X_Ref_2_2 := 0.35;                             (* Radial flow velocity: 0.35 m/s *)
    rMPC_X_Ref_2_3 := rRecipe_SC1_ChemicalTemp_degC;    (* Wafer surface temp: 65.0 C *)
    rMPC_X_Ref_2_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_2_5 := 0.0;                              (* Native oxide etch: 0.0 nm *)
    rMPC_X_Ref_2_6 := 0.17;                             (* Acoustic energy density: 0.17 W/cm2 *)
    rMPC_X_Ref_2_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_2_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 5 THEN (* DHF Native Oxide Etch *)
    rMPC_X_Ref_2_1 := 52.0;                             (* Liquid film thickness: 52.0 um *)
    rMPC_X_Ref_2_2 := 0.28;                             (* Radial flow velocity: 0.28 m/s *)
    rMPC_X_Ref_2_3 := 23.0;                             (* Wafer surface temp: 23.0 C *)
    rMPC_X_Ref_2_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_2_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Target oxide etch: 2.50 nm *)
    rMPC_X_Ref_2_6 := 0.0;                              (* Acoustic energy density: 0.0 W/cm2 *)
    rMPC_X_Ref_2_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_2_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 10 THEN (* N2/IPA Marangoni Drying *)
    rMPC_X_Ref_2_1 := 5.0;                              (* Ultra-thin boundary layer: 5.0 um *)
    rMPC_X_Ref_2_2 := 0.12;                             (* Radial flow velocity: 0.12 m/s *)
    rMPC_X_Ref_2_3 := 24.5;                             (* Wafer surface temp: 24.5 C *)
    rMPC_X_Ref_2_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_2_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_2_6 := 0.0;                              (* Acoustic energy: 0.0 W/cm2 *)
    rMPC_X_Ref_2_7 := 4.2;                              (* Target IPA gradient: 4.2 %/mm *)
    rMPC_X_Ref_2_8 := 18.5;                             (* Target Marangoni meniscus pull: 18.5 mN *)
ELSE (* Default Cascade Rinse / Passivation *)
    rMPC_X_Ref_2_1 := 65.0;                             (* Baseline UPW film thickness: 65.0 um *)
    rMPC_X_Ref_2_2 := 0.45;                             (* Radial flow velocity: 0.45 m/s *)
    rMPC_X_Ref_2_3 := 22.0;                             (* Baseline rinse temp: 22.0 C *)
    rMPC_X_Ref_2_4 := rRecipe_DIO3_Concentration_ppm;   (* Passivation ozone: 25.0 ppm *)
    rMPC_X_Ref_2_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_2_6 := 0.05;                             (* Gentle acoustic rinse energy: 0.05 W/cm2 *)
    rMPC_X_Ref_2_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_2_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
END_IF;

(* Horizon Step 3 Reference Vector *)
IF nSubPhase_Current = 3 THEN (* SC1 Megasonic Particle Strip *)
    rMPC_X_Ref_3_1 := 45.0;                             (* Liquid film thickness: 45.0 um *)
    rMPC_X_Ref_3_2 := 0.35;                             (* Radial flow velocity: 0.35 m/s *)
    rMPC_X_Ref_3_3 := rRecipe_SC1_ChemicalTemp_degC;    (* Wafer surface temp: 65.0 C *)
    rMPC_X_Ref_3_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_3_5 := 0.0;                              (* Native oxide etch: 0.0 nm *)
    rMPC_X_Ref_3_6 := 0.17;                             (* Acoustic energy density: 0.17 W/cm2 *)
    rMPC_X_Ref_3_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_3_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 5 THEN (* DHF Native Oxide Etch *)
    rMPC_X_Ref_3_1 := 52.0;                             (* Liquid film thickness: 52.0 um *)
    rMPC_X_Ref_3_2 := 0.28;                             (* Radial flow velocity: 0.28 m/s *)
    rMPC_X_Ref_3_3 := 23.0;                             (* Wafer surface temp: 23.0 C *)
    rMPC_X_Ref_3_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_3_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Target oxide etch: 2.50 nm *)
    rMPC_X_Ref_3_6 := 0.0;                              (* Acoustic energy density: 0.0 W/cm2 *)
    rMPC_X_Ref_3_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_3_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 10 THEN (* N2/IPA Marangoni Drying *)
    rMPC_X_Ref_3_1 := 5.0;                              (* Ultra-thin boundary layer: 5.0 um *)
    rMPC_X_Ref_3_2 := 0.12;                             (* Radial flow velocity: 0.12 m/s *)
    rMPC_X_Ref_3_3 := 24.5;                             (* Wafer surface temp: 24.5 C *)
    rMPC_X_Ref_3_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_3_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_3_6 := 0.0;                              (* Acoustic energy: 0.0 W/cm2 *)
    rMPC_X_Ref_3_7 := 4.2;                              (* Target IPA gradient: 4.2 %/mm *)
    rMPC_X_Ref_3_8 := 18.5;                             (* Target Marangoni meniscus pull: 18.5 mN *)
ELSE (* Default Cascade Rinse / Passivation *)
    rMPC_X_Ref_3_1 := 65.0;                             (* Baseline UPW film thickness: 65.0 um *)
    rMPC_X_Ref_3_2 := 0.45;                             (* Radial flow velocity: 0.45 m/s *)
    rMPC_X_Ref_3_3 := 22.0;                             (* Baseline rinse temp: 22.0 C *)
    rMPC_X_Ref_3_4 := rRecipe_DIO3_Concentration_ppm;   (* Passivation ozone: 25.0 ppm *)
    rMPC_X_Ref_3_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_3_6 := 0.05;                             (* Gentle acoustic rinse energy: 0.05 W/cm2 *)
    rMPC_X_Ref_3_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_3_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
END_IF;

(* Horizon Step 4 Reference Vector *)
IF nSubPhase_Current = 3 THEN (* SC1 Megasonic Particle Strip *)
    rMPC_X_Ref_4_1 := 45.0;                             (* Liquid film thickness: 45.0 um *)
    rMPC_X_Ref_4_2 := 0.35;                             (* Radial flow velocity: 0.35 m/s *)
    rMPC_X_Ref_4_3 := rRecipe_SC1_ChemicalTemp_degC;    (* Wafer surface temp: 65.0 C *)
    rMPC_X_Ref_4_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_4_5 := 0.0;                              (* Native oxide etch: 0.0 nm *)
    rMPC_X_Ref_4_6 := 0.17;                             (* Acoustic energy density: 0.17 W/cm2 *)
    rMPC_X_Ref_4_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_4_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 5 THEN (* DHF Native Oxide Etch *)
    rMPC_X_Ref_4_1 := 52.0;                             (* Liquid film thickness: 52.0 um *)
    rMPC_X_Ref_4_2 := 0.28;                             (* Radial flow velocity: 0.28 m/s *)
    rMPC_X_Ref_4_3 := 23.0;                             (* Wafer surface temp: 23.0 C *)
    rMPC_X_Ref_4_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_4_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Target oxide etch: 2.50 nm *)
    rMPC_X_Ref_4_6 := 0.0;                              (* Acoustic energy density: 0.0 W/cm2 *)
    rMPC_X_Ref_4_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_4_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 10 THEN (* N2/IPA Marangoni Drying *)
    rMPC_X_Ref_4_1 := 5.0;                              (* Ultra-thin boundary layer: 5.0 um *)
    rMPC_X_Ref_4_2 := 0.12;                             (* Radial flow velocity: 0.12 m/s *)
    rMPC_X_Ref_4_3 := 24.5;                             (* Wafer surface temp: 24.5 C *)
    rMPC_X_Ref_4_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_4_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_4_6 := 0.0;                              (* Acoustic energy: 0.0 W/cm2 *)
    rMPC_X_Ref_4_7 := 4.2;                              (* Target IPA gradient: 4.2 %/mm *)
    rMPC_X_Ref_4_8 := 18.5;                             (* Target Marangoni meniscus pull: 18.5 mN *)
ELSE (* Default Cascade Rinse / Passivation *)
    rMPC_X_Ref_4_1 := 65.0;                             (* Baseline UPW film thickness: 65.0 um *)
    rMPC_X_Ref_4_2 := 0.45;                             (* Radial flow velocity: 0.45 m/s *)
    rMPC_X_Ref_4_3 := 22.0;                             (* Baseline rinse temp: 22.0 C *)
    rMPC_X_Ref_4_4 := rRecipe_DIO3_Concentration_ppm;   (* Passivation ozone: 25.0 ppm *)
    rMPC_X_Ref_4_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_4_6 := 0.05;                             (* Gentle acoustic rinse energy: 0.05 W/cm2 *)
    rMPC_X_Ref_4_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_4_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
END_IF;

(* Horizon Step 5 Reference Vector *)
IF nSubPhase_Current = 3 THEN (* SC1 Megasonic Particle Strip *)
    rMPC_X_Ref_5_1 := 45.0;                             (* Liquid film thickness: 45.0 um *)
    rMPC_X_Ref_5_2 := 0.35;                             (* Radial flow velocity: 0.35 m/s *)
    rMPC_X_Ref_5_3 := rRecipe_SC1_ChemicalTemp_degC;    (* Wafer surface temp: 65.0 C *)
    rMPC_X_Ref_5_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_5_5 := 0.0;                              (* Native oxide etch: 0.0 nm *)
    rMPC_X_Ref_5_6 := 0.17;                             (* Acoustic energy density: 0.17 W/cm2 *)
    rMPC_X_Ref_5_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_5_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 5 THEN (* DHF Native Oxide Etch *)
    rMPC_X_Ref_5_1 := 52.0;                             (* Liquid film thickness: 52.0 um *)
    rMPC_X_Ref_5_2 := 0.28;                             (* Radial flow velocity: 0.28 m/s *)
    rMPC_X_Ref_5_3 := 23.0;                             (* Wafer surface temp: 23.0 C *)
    rMPC_X_Ref_5_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_5_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Target oxide etch: 2.50 nm *)
    rMPC_X_Ref_5_6 := 0.0;                              (* Acoustic energy density: 0.0 W/cm2 *)
    rMPC_X_Ref_5_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_5_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 10 THEN (* N2/IPA Marangoni Drying *)
    rMPC_X_Ref_5_1 := 5.0;                              (* Ultra-thin boundary layer: 5.0 um *)
    rMPC_X_Ref_5_2 := 0.12;                             (* Radial flow velocity: 0.12 m/s *)
    rMPC_X_Ref_5_3 := 24.5;                             (* Wafer surface temp: 24.5 C *)
    rMPC_X_Ref_5_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_5_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_5_6 := 0.0;                              (* Acoustic energy: 0.0 W/cm2 *)
    rMPC_X_Ref_5_7 := 4.2;                              (* Target IPA gradient: 4.2 %/mm *)
    rMPC_X_Ref_5_8 := 18.5;                             (* Target Marangoni meniscus pull: 18.5 mN *)
ELSE (* Default Cascade Rinse / Passivation *)
    rMPC_X_Ref_5_1 := 65.0;                             (* Baseline UPW film thickness: 65.0 um *)
    rMPC_X_Ref_5_2 := 0.45;                             (* Radial flow velocity: 0.45 m/s *)
    rMPC_X_Ref_5_3 := 22.0;                             (* Baseline rinse temp: 22.0 C *)
    rMPC_X_Ref_5_4 := rRecipe_DIO3_Concentration_ppm;   (* Passivation ozone: 25.0 ppm *)
    rMPC_X_Ref_5_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_5_6 := 0.05;                             (* Gentle acoustic rinse energy: 0.05 W/cm2 *)
    rMPC_X_Ref_5_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_5_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
END_IF;

(* Horizon Step 6 Reference Vector *)
IF nSubPhase_Current = 3 THEN (* SC1 Megasonic Particle Strip *)
    rMPC_X_Ref_6_1 := 45.0;                             (* Liquid film thickness: 45.0 um *)
    rMPC_X_Ref_6_2 := 0.35;                             (* Radial flow velocity: 0.35 m/s *)
    rMPC_X_Ref_6_3 := rRecipe_SC1_ChemicalTemp_degC;    (* Wafer surface temp: 65.0 C *)
    rMPC_X_Ref_6_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_6_5 := 0.0;                              (* Native oxide etch: 0.0 nm *)
    rMPC_X_Ref_6_6 := 0.17;                             (* Acoustic energy density: 0.17 W/cm2 *)
    rMPC_X_Ref_6_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_6_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 5 THEN (* DHF Native Oxide Etch *)
    rMPC_X_Ref_6_1 := 52.0;                             (* Liquid film thickness: 52.0 um *)
    rMPC_X_Ref_6_2 := 0.28;                             (* Radial flow velocity: 0.28 m/s *)
    rMPC_X_Ref_6_3 := 23.0;                             (* Wafer surface temp: 23.0 C *)
    rMPC_X_Ref_6_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_6_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Target oxide etch: 2.50 nm *)
    rMPC_X_Ref_6_6 := 0.0;                              (* Acoustic energy density: 0.0 W/cm2 *)
    rMPC_X_Ref_6_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_6_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 10 THEN (* N2/IPA Marangoni Drying *)
    rMPC_X_Ref_6_1 := 5.0;                              (* Ultra-thin boundary layer: 5.0 um *)
    rMPC_X_Ref_6_2 := 0.12;                             (* Radial flow velocity: 0.12 m/s *)
    rMPC_X_Ref_6_3 := 24.5;                             (* Wafer surface temp: 24.5 C *)
    rMPC_X_Ref_6_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_6_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_6_6 := 0.0;                              (* Acoustic energy: 0.0 W/cm2 *)
    rMPC_X_Ref_6_7 := 4.2;                              (* Target IPA gradient: 4.2 %/mm *)
    rMPC_X_Ref_6_8 := 18.5;                             (* Target Marangoni meniscus pull: 18.5 mN *)
ELSE (* Default Cascade Rinse / Passivation *)
    rMPC_X_Ref_6_1 := 65.0;                             (* Baseline UPW film thickness: 65.0 um *)
    rMPC_X_Ref_6_2 := 0.45;                             (* Radial flow velocity: 0.45 m/s *)
    rMPC_X_Ref_6_3 := 22.0;                             (* Baseline rinse temp: 22.0 C *)
    rMPC_X_Ref_6_4 := rRecipe_DIO3_Concentration_ppm;   (* Passivation ozone: 25.0 ppm *)
    rMPC_X_Ref_6_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_6_6 := 0.05;                             (* Gentle acoustic rinse energy: 0.05 W/cm2 *)
    rMPC_X_Ref_6_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_6_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
END_IF;

(* Horizon Step 7 Reference Vector *)
IF nSubPhase_Current = 3 THEN (* SC1 Megasonic Particle Strip *)
    rMPC_X_Ref_7_1 := 45.0;                             (* Liquid film thickness: 45.0 um *)
    rMPC_X_Ref_7_2 := 0.35;                             (* Radial flow velocity: 0.35 m/s *)
    rMPC_X_Ref_7_3 := rRecipe_SC1_ChemicalTemp_degC;    (* Wafer surface temp: 65.0 C *)
    rMPC_X_Ref_7_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_7_5 := 0.0;                              (* Native oxide etch: 0.0 nm *)
    rMPC_X_Ref_7_6 := 0.17;                             (* Acoustic energy density: 0.17 W/cm2 *)
    rMPC_X_Ref_7_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_7_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 5 THEN (* DHF Native Oxide Etch *)
    rMPC_X_Ref_7_1 := 52.0;                             (* Liquid film thickness: 52.0 um *)
    rMPC_X_Ref_7_2 := 0.28;                             (* Radial flow velocity: 0.28 m/s *)
    rMPC_X_Ref_7_3 := 23.0;                             (* Wafer surface temp: 23.0 C *)
    rMPC_X_Ref_7_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_7_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Target oxide etch: 2.50 nm *)
    rMPC_X_Ref_7_6 := 0.0;                              (* Acoustic energy density: 0.0 W/cm2 *)
    rMPC_X_Ref_7_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_7_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 10 THEN (* N2/IPA Marangoni Drying *)
    rMPC_X_Ref_7_1 := 5.0;                              (* Ultra-thin boundary layer: 5.0 um *)
    rMPC_X_Ref_7_2 := 0.12;                             (* Radial flow velocity: 0.12 m/s *)
    rMPC_X_Ref_7_3 := 24.5;                             (* Wafer surface temp: 24.5 C *)
    rMPC_X_Ref_7_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_7_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_7_6 := 0.0;                              (* Acoustic energy: 0.0 W/cm2 *)
    rMPC_X_Ref_7_7 := 4.2;                              (* Target IPA gradient: 4.2 %/mm *)
    rMPC_X_Ref_7_8 := 18.5;                             (* Target Marangoni meniscus pull: 18.5 mN *)
ELSE (* Default Cascade Rinse / Passivation *)
    rMPC_X_Ref_7_1 := 65.0;                             (* Baseline UPW film thickness: 65.0 um *)
    rMPC_X_Ref_7_2 := 0.45;                             (* Radial flow velocity: 0.45 m/s *)
    rMPC_X_Ref_7_3 := 22.0;                             (* Baseline rinse temp: 22.0 C *)
    rMPC_X_Ref_7_4 := rRecipe_DIO3_Concentration_ppm;   (* Passivation ozone: 25.0 ppm *)
    rMPC_X_Ref_7_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_7_6 := 0.05;                             (* Gentle acoustic rinse energy: 0.05 W/cm2 *)
    rMPC_X_Ref_7_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_7_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
END_IF;

(* Horizon Step 8 Reference Vector *)
IF nSubPhase_Current = 3 THEN (* SC1 Megasonic Particle Strip *)
    rMPC_X_Ref_8_1 := 45.0;                             (* Liquid film thickness: 45.0 um *)
    rMPC_X_Ref_8_2 := 0.35;                             (* Radial flow velocity: 0.35 m/s *)
    rMPC_X_Ref_8_3 := rRecipe_SC1_ChemicalTemp_degC;    (* Wafer surface temp: 65.0 C *)
    rMPC_X_Ref_8_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_8_5 := 0.0;                              (* Native oxide etch: 0.0 nm *)
    rMPC_X_Ref_8_6 := 0.17;                             (* Acoustic energy density: 0.17 W/cm2 *)
    rMPC_X_Ref_8_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_8_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 5 THEN (* DHF Native Oxide Etch *)
    rMPC_X_Ref_8_1 := 52.0;                             (* Liquid film thickness: 52.0 um *)
    rMPC_X_Ref_8_2 := 0.28;                             (* Radial flow velocity: 0.28 m/s *)
    rMPC_X_Ref_8_3 := 23.0;                             (* Wafer surface temp: 23.0 C *)
    rMPC_X_Ref_8_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_8_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Target oxide etch: 2.50 nm *)
    rMPC_X_Ref_8_6 := 0.0;                              (* Acoustic energy density: 0.0 W/cm2 *)
    rMPC_X_Ref_8_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_8_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
ELSIF nSubPhase_Current = 10 THEN (* N2/IPA Marangoni Drying *)
    rMPC_X_Ref_8_1 := 5.0;                              (* Ultra-thin boundary layer: 5.0 um *)
    rMPC_X_Ref_8_2 := 0.12;                             (* Radial flow velocity: 0.12 m/s *)
    rMPC_X_Ref_8_3 := 24.5;                             (* Wafer surface temp: 24.5 C *)
    rMPC_X_Ref_8_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)
    rMPC_X_Ref_8_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_8_6 := 0.0;                              (* Acoustic energy: 0.0 W/cm2 *)
    rMPC_X_Ref_8_7 := 4.2;                              (* Target IPA gradient: 4.2 %/mm *)
    rMPC_X_Ref_8_8 := 18.5;                             (* Target Marangoni meniscus pull: 18.5 mN *)
ELSE (* Default Cascade Rinse / Passivation *)
    rMPC_X_Ref_8_1 := 65.0;                             (* Baseline UPW film thickness: 65.0 um *)
    rMPC_X_Ref_8_2 := 0.45;                             (* Radial flow velocity: 0.45 m/s *)
    rMPC_X_Ref_8_3 := 22.0;                             (* Baseline rinse temp: 22.0 C *)
    rMPC_X_Ref_8_4 := rRecipe_DIO3_Concentration_ppm;   (* Passivation ozone: 25.0 ppm *)
    rMPC_X_Ref_8_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)
    rMPC_X_Ref_8_6 := 0.05;                             (* Gentle acoustic rinse energy: 0.05 W/cm2 *)
    rMPC_X_Ref_8_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)
    rMPC_X_Ref_8_8 := 0.0;                              (* Marangoni force: 0.0 mN *)
END_IF;

(* Step 4.2: Horizon Step 0 Initial State Initialization from Observer *)
rMPC_X_0_1 := rX_Hat_1;
rMPC_X_0_2 := rX_Hat_2;
rMPC_X_0_3 := rX_Hat_3;
rMPC_X_0_4 := rX_Hat_4;
rMPC_X_0_5 := rX_Hat_5;
rMPC_X_0_6 := rX_Hat_6;
rMPC_X_0_7 := rX_Hat_7;
rMPC_X_0_8 := rX_Hat_8;

(* ========================================================================= *)
(* MPC PGD ITERATION 1: TRAJECTORY OPTIMIZATION (Step Size alpha = 0.015) *)
(* ========================================================================= *)

(* Step 4.1.1: Forward State Trajectory Propagation (k=0..7) *)
(* Forward Propagation from Step 0 to Step 1 *)
rMPC_X_1_1 :=
        (rMat_A_1_1 * rMPC_X_0_1) +
        (rMat_A_1_2 * rMPC_X_0_2) +
        (rMat_A_1_3 * rMPC_X_0_3) +
        (rMat_A_1_4 * rMPC_X_0_4) +
        (rMat_A_1_5 * rMPC_X_0_5) +
        (rMat_A_1_6 * rMPC_X_0_6) +
        (rMat_A_1_7 * rMPC_X_0_7) +
        (rMat_A_1_8 * rMPC_X_0_8) +
        (rMat_B_1_1 * rMPC_U_0_1) +
        (rMat_B_1_2 * rMPC_U_0_2) +
        (rMat_B_1_3 * rMPC_U_0_3) +
        (rMat_B_1_4 * rMPC_U_0_4) +
        (rMat_B_1_5 * rMPC_U_0_5) +
        (rMat_B_1_6 * rMPC_U_0_6);
rMPC_X_1_2 :=
        (rMat_A_2_1 * rMPC_X_0_1) +
        (rMat_A_2_2 * rMPC_X_0_2) +
        (rMat_A_2_3 * rMPC_X_0_3) +
        (rMat_A_2_4 * rMPC_X_0_4) +
        (rMat_A_2_5 * rMPC_X_0_5) +
        (rMat_A_2_6 * rMPC_X_0_6) +
        (rMat_A_2_7 * rMPC_X_0_7) +
        (rMat_A_2_8 * rMPC_X_0_8) +
        (rMat_B_2_1 * rMPC_U_0_1) +
        (rMat_B_2_2 * rMPC_U_0_2) +
        (rMat_B_2_3 * rMPC_U_0_3) +
        (rMat_B_2_4 * rMPC_U_0_4) +
        (rMat_B_2_5 * rMPC_U_0_5) +
        (rMat_B_2_6 * rMPC_U_0_6);
rMPC_X_1_3 :=
        (rMat_A_3_1 * rMPC_X_0_1) +
        (rMat_A_3_2 * rMPC_X_0_2) +
        (rMat_A_3_3 * rMPC_X_0_3) +
        (rMat_A_3_4 * rMPC_X_0_4) +
        (rMat_A_3_5 * rMPC_X_0_5) +
        (rMat_A_3_6 * rMPC_X_0_6) +
        (rMat_A_3_7 * rMPC_X_0_7) +
        (rMat_A_3_8 * rMPC_X_0_8) +
        (rMat_B_3_1 * rMPC_U_0_1) +
        (rMat_B_3_2 * rMPC_U_0_2) +
        (rMat_B_3_3 * rMPC_U_0_3) +
        (rMat_B_3_4 * rMPC_U_0_4) +
        (rMat_B_3_5 * rMPC_U_0_5) +
        (rMat_B_3_6 * rMPC_U_0_6);
rMPC_X_1_4 :=
        (rMat_A_4_1 * rMPC_X_0_1) +
        (rMat_A_4_2 * rMPC_X_0_2) +
        (rMat_A_4_3 * rMPC_X_0_3) +
        (rMat_A_4_4 * rMPC_X_0_4) +
        (rMat_A_4_5 * rMPC_X_0_5) +
        (rMat_A_4_6 * rMPC_X_0_6) +
        (rMat_A_4_7 * rMPC_X_0_7) +
        (rMat_A_4_8 * rMPC_X_0_8) +
        (rMat_B_4_1 * rMPC_U_0_1) +
        (rMat_B_4_2 * rMPC_U_0_2) +
        (rMat_B_4_3 * rMPC_U_0_3) +
        (rMat_B_4_4 * rMPC_U_0_4) +
        (rMat_B_4_5 * rMPC_U_0_5) +
        (rMat_B_4_6 * rMPC_U_0_6);
rMPC_X_1_5 :=
        (rMat_A_5_1 * rMPC_X_0_1) +
        (rMat_A_5_2 * rMPC_X_0_2) +
        (rMat_A_5_3 * rMPC_X_0_3) +
        (rMat_A_5_4 * rMPC_X_0_4) +
        (rMat_A_5_5 * rMPC_X_0_5) +
        (rMat_A_5_6 * rMPC_X_0_6) +
        (rMat_A_5_7 * rMPC_X_0_7) +
        (rMat_A_5_8 * rMPC_X_0_8) +
        (rMat_B_5_1 * rMPC_U_0_1) +
        (rMat_B_5_2 * rMPC_U_0_2) +
        (rMat_B_5_3 * rMPC_U_0_3) +
        (rMat_B_5_4 * rMPC_U_0_4) +
        (rMat_B_5_5 * rMPC_U_0_5) +
        (rMat_B_5_6 * rMPC_U_0_6);
rMPC_X_1_6 :=
        (rMat_A_6_1 * rMPC_X_0_1) +
        (rMat_A_6_2 * rMPC_X_0_2) +
        (rMat_A_6_3 * rMPC_X_0_3) +
        (rMat_A_6_4 * rMPC_X_0_4) +
        (rMat_A_6_5 * rMPC_X_0_5) +
        (rMat_A_6_6 * rMPC_X_0_6) +
        (rMat_A_6_7 * rMPC_X_0_7) +
        (rMat_A_6_8 * rMPC_X_0_8) +
        (rMat_B_6_1 * rMPC_U_0_1) +
        (rMat_B_6_2 * rMPC_U_0_2) +
        (rMat_B_6_3 * rMPC_U_0_3) +
        (rMat_B_6_4 * rMPC_U_0_4) +
        (rMat_B_6_5 * rMPC_U_0_5) +
        (rMat_B_6_6 * rMPC_U_0_6);
rMPC_X_1_7 :=
        (rMat_A_7_1 * rMPC_X_0_1) +
        (rMat_A_7_2 * rMPC_X_0_2) +
        (rMat_A_7_3 * rMPC_X_0_3) +
        (rMat_A_7_4 * rMPC_X_0_4) +
        (rMat_A_7_5 * rMPC_X_0_5) +
        (rMat_A_7_6 * rMPC_X_0_6) +
        (rMat_A_7_7 * rMPC_X_0_7) +
        (rMat_A_7_8 * rMPC_X_0_8) +
        (rMat_B_7_1 * rMPC_U_0_1) +
        (rMat_B_7_2 * rMPC_U_0_2) +
        (rMat_B_7_3 * rMPC_U_0_3) +
        (rMat_B_7_4 * rMPC_U_0_4) +
        (rMat_B_7_5 * rMPC_U_0_5) +
        (rMat_B_7_6 * rMPC_U_0_6);
rMPC_X_1_8 :=
        (rMat_A_8_1 * rMPC_X_0_1) +
        (rMat_A_8_2 * rMPC_X_0_2) +
        (rMat_A_8_3 * rMPC_X_0_3) +
        (rMat_A_8_4 * rMPC_X_0_4) +
        (rMat_A_8_5 * rMPC_X_0_5) +
        (rMat_A_8_6 * rMPC_X_0_6) +
        (rMat_A_8_7 * rMPC_X_0_7) +
        (rMat_A_8_8 * rMPC_X_0_8) +
        (rMat_B_8_1 * rMPC_U_0_1) +
        (rMat_B_8_2 * rMPC_U_0_2) +
        (rMat_B_8_3 * rMPC_U_0_3) +
        (rMat_B_8_4 * rMPC_U_0_4) +
        (rMat_B_8_5 * rMPC_U_0_5) +
        (rMat_B_8_6 * rMPC_U_0_6);

(* Forward Propagation from Step 1 to Step 2 *)
rMPC_X_2_1 :=
        (rMat_A_1_1 * rMPC_X_1_1) +
        (rMat_A_1_2 * rMPC_X_1_2) +
        (rMat_A_1_3 * rMPC_X_1_3) +
        (rMat_A_1_4 * rMPC_X_1_4) +
        (rMat_A_1_5 * rMPC_X_1_5) +
        (rMat_A_1_6 * rMPC_X_1_6) +
        (rMat_A_1_7 * rMPC_X_1_7) +
        (rMat_A_1_8 * rMPC_X_1_8) +
        (rMat_B_1_1 * rMPC_U_1_1) +
        (rMat_B_1_2 * rMPC_U_1_2) +
        (rMat_B_1_3 * rMPC_U_1_3) +
        (rMat_B_1_4 * rMPC_U_1_4) +
        (rMat_B_1_5 * rMPC_U_1_5) +
        (rMat_B_1_6 * rMPC_U_1_6);
rMPC_X_2_2 :=
        (rMat_A_2_1 * rMPC_X_1_1) +
        (rMat_A_2_2 * rMPC_X_1_2) +
        (rMat_A_2_3 * rMPC_X_1_3) +
        (rMat_A_2_4 * rMPC_X_1_4) +
        (rMat_A_2_5 * rMPC_X_1_5) +
        (rMat_A_2_6 * rMPC_X_1_6) +
        (rMat_A_2_7 * rMPC_X_1_7) +
        (rMat_A_2_8 * rMPC_X_1_8) +
        (rMat_B_2_1 * rMPC_U_1_1) +
        (rMat_B_2_2 * rMPC_U_1_2) +
        (rMat_B_2_3 * rMPC_U_1_3) +
        (rMat_B_2_4 * rMPC_U_1_4) +
        (rMat_B_2_5 * rMPC_U_1_5) +
        (rMat_B_2_6 * rMPC_U_1_6);
rMPC_X_2_3 :=
        (rMat_A_3_1 * rMPC_X_1_1) +
        (rMat_A_3_2 * rMPC_X_1_2) +
        (rMat_A_3_3 * rMPC_X_1_3) +
        (rMat_A_3_4 * rMPC_X_1_4) +
        (rMat_A_3_5 * rMPC_X_1_5) +
        (rMat_A_3_6 * rMPC_X_1_6) +
        (rMat_A_3_7 * rMPC_X_1_7) +
        (rMat_A_3_8 * rMPC_X_1_8) +
        (rMat_B_3_1 * rMPC_U_1_1) +
        (rMat_B_3_2 * rMPC_U_1_2) +
        (rMat_B_3_3 * rMPC_U_1_3) +
        (rMat_B_3_4 * rMPC_U_1_4) +
        (rMat_B_3_5 * rMPC_U_1_5) +
        (rMat_B_3_6 * rMPC_U_1_6);
rMPC_X_2_4 :=
        (rMat_A_4_1 * rMPC_X_1_1) +
        (rMat_A_4_2 * rMPC_X_1_2) +
        (rMat_A_4_3 * rMPC_X_1_3) +
        (rMat_A_4_4 * rMPC_X_1_4) +
        (rMat_A_4_5 * rMPC_X_1_5) +
        (rMat_A_4_6 * rMPC_X_1_6) +
        (rMat_A_4_7 * rMPC_X_1_7) +
        (rMat_A_4_8 * rMPC_X_1_8) +
        (rMat_B_4_1 * rMPC_U_1_1) +
        (rMat_B_4_2 * rMPC_U_1_2) +
        (rMat_B_4_3 * rMPC_U_1_3) +
        (rMat_B_4_4 * rMPC_U_1_4) +
        (rMat_B_4_5 * rMPC_U_1_5) +
        (rMat_B_4_6 * rMPC_U_1_6);
rMPC_X_2_5 :=
        (rMat_A_5_1 * rMPC_X_1_1) +
        (rMat_A_5_2 * rMPC_X_1_2) +
        (rMat_A_5_3 * rMPC_X_1_3) +
        (rMat_A_5_4 * rMPC_X_1_4) +
        (rMat_A_5_5 * rMPC_X_1_5) +
        (rMat_A_5_6 * rMPC_X_1_6) +
        (rMat_A_5_7 * rMPC_X_1_7) +
        (rMat_A_5_8 * rMPC_X_1_8) +
        (rMat_B_5_1 * rMPC_U_1_1) +
        (rMat_B_5_2 * rMPC_U_1_2) +
        (rMat_B_5_3 * rMPC_U_1_3) +
        (rMat_B_5_4 * rMPC_U_1_4) +
        (rMat_B_5_5 * rMPC_U_1_5) +
        (rMat_B_5_6 * rMPC_U_1_6);
rMPC_X_2_6 :=
        (rMat_A_6_1 * rMPC_X_1_1) +
        (rMat_A_6_2 * rMPC_X_1_2) +
        (rMat_A_6_3 * rMPC_X_1_3) +
        (rMat_A_6_4 * rMPC_X_1_4) +
        (rMat_A_6_5 * rMPC_X_1_5) +
        (rMat_A_6_6 * rMPC_X_1_6) +
        (rMat_A_6_7 * rMPC_X_1_7) +
        (rMat_A_6_8 * rMPC_X_1_8) +
        (rMat_B_6_1 * rMPC_U_1_1) +
        (rMat_B_6_2 * rMPC_U_1_2) +
        (rMat_B_6_3 * rMPC_U_1_3) +
        (rMat_B_6_4 * rMPC_U_1_4) +
        (rMat_B_6_5 * rMPC_U_1_5) +
        (rMat_B_6_6 * rMPC_U_1_6);
rMPC_X_2_7 :=
        (rMat_A_7_1 * rMPC_X_1_1) +
        (rMat_A_7_2 * rMPC_X_1_2) +
        (rMat_A_7_3 * rMPC_X_1_3) +
        (rMat_A_7_4 * rMPC_X_1_4) +
        (rMat_A_7_5 * rMPC_X_1_5) +
        (rMat_A_7_6 * rMPC_X_1_6) +
        (rMat_A_7_7 * rMPC_X_1_7) +
        (rMat_A_7_8 * rMPC_X_1_8) +
        (rMat_B_7_1 * rMPC_U_1_1) +
        (rMat_B_7_2 * rMPC_U_1_2) +
        (rMat_B_7_3 * rMPC_U_1_3) +
        (rMat_B_7_4 * rMPC_U_1_4) +
        (rMat_B_7_5 * rMPC_U_1_5) +
        (rMat_B_7_6 * rMPC_U_1_6);
rMPC_X_2_8 :=
        (rMat_A_8_1 * rMPC_X_1_1) +
        (rMat_A_8_2 * rMPC_X_1_2) +
        (rMat_A_8_3 * rMPC_X_1_3) +
        (rMat_A_8_4 * rMPC_X_1_4) +
        (rMat_A_8_5 * rMPC_X_1_5) +
        (rMat_A_8_6 * rMPC_X_1_6) +
        (rMat_A_8_7 * rMPC_X_1_7) +
        (rMat_A_8_8 * rMPC_X_1_8) +
        (rMat_B_8_1 * rMPC_U_1_1) +
        (rMat_B_8_2 * rMPC_U_1_2) +
        (rMat_B_8_3 * rMPC_U_1_3) +
        (rMat_B_8_4 * rMPC_U_1_4) +
        (rMat_B_8_5 * rMPC_U_1_5) +
        (rMat_B_8_6 * rMPC_U_1_6);

(* Forward Propagation from Step 2 to Step 3 *)
rMPC_X_3_1 :=
        (rMat_A_1_1 * rMPC_X_2_1) +
        (rMat_A_1_2 * rMPC_X_2_2) +
        (rMat_A_1_3 * rMPC_X_2_3) +
        (rMat_A_1_4 * rMPC_X_2_4) +
        (rMat_A_1_5 * rMPC_X_2_5) +
        (rMat_A_1_6 * rMPC_X_2_6) +
        (rMat_A_1_7 * rMPC_X_2_7) +
        (rMat_A_1_8 * rMPC_X_2_8) +
        (rMat_B_1_1 * rMPC_U_2_1) +
        (rMat_B_1_2 * rMPC_U_2_2) +
        (rMat_B_1_3 * rMPC_U_2_3) +
        (rMat_B_1_4 * rMPC_U_2_4) +
        (rMat_B_1_5 * rMPC_U_2_5) +
        (rMat_B_1_6 * rMPC_U_2_6);
rMPC_X_3_2 :=
        (rMat_A_2_1 * rMPC_X_2_1) +
        (rMat_A_2_2 * rMPC_X_2_2) +
        (rMat_A_2_3 * rMPC_X_2_3) +
        (rMat_A_2_4 * rMPC_X_2_4) +
        (rMat_A_2_5 * rMPC_X_2_5) +
        (rMat_A_2_6 * rMPC_X_2_6) +
        (rMat_A_2_7 * rMPC_X_2_7) +
        (rMat_A_2_8 * rMPC_X_2_8) +
        (rMat_B_2_1 * rMPC_U_2_1) +
        (rMat_B_2_2 * rMPC_U_2_2) +
        (rMat_B_2_3 * rMPC_U_2_3) +
        (rMat_B_2_4 * rMPC_U_2_4) +
        (rMat_B_2_5 * rMPC_U_2_5) +
        (rMat_B_2_6 * rMPC_U_2_6);
rMPC_X_3_3 :=
        (rMat_A_3_1 * rMPC_X_2_1) +
        (rMat_A_3_2 * rMPC_X_2_2) +
        (rMat_A_3_3 * rMPC_X_2_3) +
        (rMat_A_3_4 * rMPC_X_2_4) +
        (rMat_A_3_5 * rMPC_X_2_5) +
        (rMat_A_3_6 * rMPC_X_2_6) +
        (rMat_A_3_7 * rMPC_X_2_7) +
        (rMat_A_3_8 * rMPC_X_2_8) +
        (rMat_B_3_1 * rMPC_U_2_1) +
        (rMat_B_3_2 * rMPC_U_2_2) +
        (rMat_B_3_3 * rMPC_U_2_3) +
        (rMat_B_3_4 * rMPC_U_2_4) +
        (rMat_B_3_5 * rMPC_U_2_5) +
        (rMat_B_3_6 * rMPC_U_2_6);
rMPC_X_3_4 :=
        (rMat_A_4_1 * rMPC_X_2_1) +
        (rMat_A_4_2 * rMPC_X_2_2) +
        (rMat_A_4_3 * rMPC_X_2_3) +
        (rMat_A_4_4 * rMPC_X_2_4) +
        (rMat_A_4_5 * rMPC_X_2_5) +
        (rMat_A_4_6 * rMPC_X_2_6) +
        (rMat_A_4_7 * rMPC_X_2_7) +
        (rMat_A_4_8 * rMPC_X_2_8) +
        (rMat_B_4_1 * rMPC_U_2_1) +
        (rMat_B_4_2 * rMPC_U_2_2) +
        (rMat_B_4_3 * rMPC_U_2_3) +
        (rMat_B_4_4 * rMPC_U_2_4) +
        (rMat_B_4_5 * rMPC_U_2_5) +
        (rMat_B_4_6 * rMPC_U_2_6);
rMPC_X_3_5 :=
        (rMat_A_5_1 * rMPC_X_2_1) +
        (rMat_A_5_2 * rMPC_X_2_2) +
        (rMat_A_5_3 * rMPC_X_2_3) +
        (rMat_A_5_4 * rMPC_X_2_4) +
        (rMat_A_5_5 * rMPC_X_2_5) +
        (rMat_A_5_6 * rMPC_X_2_6) +
        (rMat_A_5_7 * rMPC_X_2_7) +
        (rMat_A_5_8 * rMPC_X_2_8) +
        (rMat_B_5_1 * rMPC_U_2_1) +
        (rMat_B_5_2 * rMPC_U_2_2) +
        (rMat_B_5_3 * rMPC_U_2_3) +
        (rMat_B_5_4 * rMPC_U_2_4) +
        (rMat_B_5_5 * rMPC_U_2_5) +
        (rMat_B_5_6 * rMPC_U_2_6);
rMPC_X_3_6 :=
        (rMat_A_6_1 * rMPC_X_2_1) +
        (rMat_A_6_2 * rMPC_X_2_2) +
        (rMat_A_6_3 * rMPC_X_2_3) +
        (rMat_A_6_4 * rMPC_X_2_4) +
        (rMat_A_6_5 * rMPC_X_2_5) +
        (rMat_A_6_6 * rMPC_X_2_6) +
        (rMat_A_6_7 * rMPC_X_2_7) +
        (rMat_A_6_8 * rMPC_X_2_8) +
        (rMat_B_6_1 * rMPC_U_2_1) +
        (rMat_B_6_2 * rMPC_U_2_2) +
        (rMat_B_6_3 * rMPC_U_2_3) +
        (rMat_B_6_4 * rMPC_U_2_4) +
        (rMat_B_6_5 * rMPC_U_2_5) +
        (rMat_B_6_6 * rMPC_U_2_6);
rMPC_X_3_7 :=
        (rMat_A_7_1 * rMPC_X_2_1) +
        (rMat_A_7_2 * rMPC_X_2_2) +
        (rMat_A_7_3 * rMPC_X_2_3) +
        (rMat_A_7_4 * rMPC_X_2_4) +
        (rMat_A_7_5 * rMPC_X_2_5) +
        (rMat_A_7_6 * rMPC_X_2_6) +
        (rMat_A_7_7 * rMPC_X_2_7) +
        (rMat_A_7_8 * rMPC_X_2_8) +
        (rMat_B_7_1 * rMPC_U_2_1) +
        (rMat_B_7_2 * rMPC_U_2_2) +
        (rMat_B_7_3 * rMPC_U_2_3) +
        (rMat_B_7_4 * rMPC_U_2_4) +
        (rMat_B_7_5 * rMPC_U_2_5) +
        (rMat_B_7_6 * rMPC_U_2_6);
rMPC_X_3_8 :=
        (rMat_A_8_1 * rMPC_X_2_1) +
        (rMat_A_8_2 * rMPC_X_2_2) +
        (rMat_A_8_3 * rMPC_X_2_3) +
        (rMat_A_8_4 * rMPC_X_2_4) +
        (rMat_A_8_5 * rMPC_X_2_5) +
        (rMat_A_8_6 * rMPC_X_2_6) +
        (rMat_A_8_7 * rMPC_X_2_7) +
        (rMat_A_8_8 * rMPC_X_2_8) +
        (rMat_B_8_1 * rMPC_U_2_1) +
        (rMat_B_8_2 * rMPC_U_2_2) +
        (rMat_B_8_3 * rMPC_U_2_3) +
        (rMat_B_8_4 * rMPC_U_2_4) +
        (rMat_B_8_5 * rMPC_U_2_5) +
        (rMat_B_8_6 * rMPC_U_2_6);

(* Forward Propagation from Step 3 to Step 4 *)
rMPC_X_4_1 :=
        (rMat_A_1_1 * rMPC_X_3_1) +
        (rMat_A_1_2 * rMPC_X_3_2) +
        (rMat_A_1_3 * rMPC_X_3_3) +
        (rMat_A_1_4 * rMPC_X_3_4) +
        (rMat_A_1_5 * rMPC_X_3_5) +
        (rMat_A_1_6 * rMPC_X_3_6) +
        (rMat_A_1_7 * rMPC_X_3_7) +
        (rMat_A_1_8 * rMPC_X_3_8) +
        (rMat_B_1_1 * rMPC_U_3_1) +
        (rMat_B_1_2 * rMPC_U_3_2) +
        (rMat_B_1_3 * rMPC_U_3_3) +
        (rMat_B_1_4 * rMPC_U_3_4) +
        (rMat_B_1_5 * rMPC_U_3_5) +
        (rMat_B_1_6 * rMPC_U_3_6);
rMPC_X_4_2 :=
        (rMat_A_2_1 * rMPC_X_3_1) +
        (rMat_A_2_2 * rMPC_X_3_2) +
        (rMat_A_2_3 * rMPC_X_3_3) +
        (rMat_A_2_4 * rMPC_X_3_4) +
        (rMat_A_2_5 * rMPC_X_3_5) +
        (rMat_A_2_6 * rMPC_X_3_6) +
        (rMat_A_2_7 * rMPC_X_3_7) +
        (rMat_A_2_8 * rMPC_X_3_8) +
        (rMat_B_2_1 * rMPC_U_3_1) +
        (rMat_B_2_2 * rMPC_U_3_2) +
        (rMat_B_2_3 * rMPC_U_3_3) +
        (rMat_B_2_4 * rMPC_U_3_4) +
        (rMat_B_2_5 * rMPC_U_3_5) +
        (rMat_B_2_6 * rMPC_U_3_6);
rMPC_X_4_3 :=
        (rMat_A_3_1 * rMPC_X_3_1) +
        (rMat_A_3_2 * rMPC_X_3_2) +
        (rMat_A_3_3 * rMPC_X_3_3) +
        (rMat_A_3_4 * rMPC_X_3_4) +
        (rMat_A_3_5 * rMPC_X_3_5) +
        (rMat_A_3_6 * rMPC_X_3_6) +
        (rMat_A_3_7 * rMPC_X_3_7) +
        (rMat_A_3_8 * rMPC_X_3_8) +
        (rMat_B_3_1 * rMPC_U_3_1) +
        (rMat_B_3_2 * rMPC_U_3_2) +
        (rMat_B_3_3 * rMPC_U_3_3) +
        (rMat_B_3_4 * rMPC_U_3_4) +
        (rMat_B_3_5 * rMPC_U_3_5) +
        (rMat_B_3_6 * rMPC_U_3_6);
rMPC_X_4_4 :=
        (rMat_A_4_1 * rMPC_X_3_1) +
        (rMat_A_4_2 * rMPC_X_3_2) +
        (rMat_A_4_3 * rMPC_X_3_3) +
        (rMat_A_4_4 * rMPC_X_3_4) +
        (rMat_A_4_5 * rMPC_X_3_5) +
        (rMat_A_4_6 * rMPC_X_3_6) +
        (rMat_A_4_7 * rMPC_X_3_7) +
        (rMat_A_4_8 * rMPC_X_3_8) +
        (rMat_B_4_1 * rMPC_U_3_1) +
        (rMat_B_4_2 * rMPC_U_3_2) +
        (rMat_B_4_3 * rMPC_U_3_3) +
        (rMat_B_4_4 * rMPC_U_3_4) +
        (rMat_B_4_5 * rMPC_U_3_5) +
        (rMat_B_4_6 * rMPC_U_3_6);
rMPC_X_4_5 :=
        (rMat_A_5_1 * rMPC_X_3_1) +
        (rMat_A_5_2 * rMPC_X_3_2) +
        (rMat_A_5_3 * rMPC_X_3_3) +
        (rMat_A_5_4 * rMPC_X_3_4) +
        (rMat_A_5_5 * rMPC_X_3_5) +
        (rMat_A_5_6 * rMPC_X_3_6) +
        (rMat_A_5_7 * rMPC_X_3_7) +
        (rMat_A_5_8 * rMPC_X_3_8) +
        (rMat_B_5_1 * rMPC_U_3_1) +
        (rMat_B_5_2 * rMPC_U_3_2) +
        (rMat_B_5_3 * rMPC_U_3_3) +
        (rMat_B_5_4 * rMPC_U_3_4) +
        (rMat_B_5_5 * rMPC_U_3_5) +
        (rMat_B_5_6 * rMPC_U_3_6);
rMPC_X_4_6 :=
        (rMat_A_6_1 * rMPC_X_3_1) +
        (rMat_A_6_2 * rMPC_X_3_2) +
        (rMat_A_6_3 * rMPC_X_3_3) +
        (rMat_A_6_4 * rMPC_X_3_4) +
        (rMat_A_6_5 * rMPC_X_3_5) +
        (rMat_A_6_6 * rMPC_X_3_6) +
        (rMat_A_6_7 * rMPC_X_3_7) +
        (rMat_A_6_8 * rMPC_X_3_8) +
        (rMat_B_6_1 * rMPC_U_3_1) +
        (rMat_B_6_2 * rMPC_U_3_2) +
        (rMat_B_6_3 * rMPC_U_3_3) +
        (rMat_B_6_4 * rMPC_U_3_4) +
        (rMat_B_6_5 * rMPC_U_3_5) +
        (rMat_B_6_6 * rMPC_U_3_6);
rMPC_X_4_7 :=
        (rMat_A_7_1 * rMPC_X_3_1) +
        (rMat_A_7_2 * rMPC_X_3_2) +
        (rMat_A_7_3 * rMPC_X_3_3) +
        (rMat_A_7_4 * rMPC_X_3_4) +
        (rMat_A_7_5 * rMPC_X_3_5) +
        (rMat_A_7_6 * rMPC_X_3_6) +
        (rMat_A_7_7 * rMPC_X_3_7) +
        (rMat_A_7_8 * rMPC_X_3_8) +
        (rMat_B_7_1 * rMPC_U_3_1) +
        (rMat_B_7_2 * rMPC_U_3_2) +
        (rMat_B_7_3 * rMPC_U_3_3) +
        (rMat_B_7_4 * rMPC_U_3_4) +
        (rMat_B_7_5 * rMPC_U_3_5) +
        (rMat_B_7_6 * rMPC_U_3_6);
rMPC_X_4_8 :=
        (rMat_A_8_1 * rMPC_X_3_1) +
        (rMat_A_8_2 * rMPC_X_3_2) +
        (rMat_A_8_3 * rMPC_X_3_3) +
        (rMat_A_8_4 * rMPC_X_3_4) +
        (rMat_A_8_5 * rMPC_X_3_5) +
        (rMat_A_8_6 * rMPC_X_3_6) +
        (rMat_A_8_7 * rMPC_X_3_7) +
        (rMat_A_8_8 * rMPC_X_3_8) +
        (rMat_B_8_1 * rMPC_U_3_1) +
        (rMat_B_8_2 * rMPC_U_3_2) +
        (rMat_B_8_3 * rMPC_U_3_3) +
        (rMat_B_8_4 * rMPC_U_3_4) +
        (rMat_B_8_5 * rMPC_U_3_5) +
        (rMat_B_8_6 * rMPC_U_3_6);

(* Forward Propagation from Step 4 to Step 5 *)
rMPC_X_5_1 :=
        (rMat_A_1_1 * rMPC_X_4_1) +
        (rMat_A_1_2 * rMPC_X_4_2) +
        (rMat_A_1_3 * rMPC_X_4_3) +
        (rMat_A_1_4 * rMPC_X_4_4) +
        (rMat_A_1_5 * rMPC_X_4_5) +
        (rMat_A_1_6 * rMPC_X_4_6) +
        (rMat_A_1_7 * rMPC_X_4_7) +
        (rMat_A_1_8 * rMPC_X_4_8) +
        (rMat_B_1_1 * rMPC_U_4_1) +
        (rMat_B_1_2 * rMPC_U_4_2) +
        (rMat_B_1_3 * rMPC_U_4_3) +
        (rMat_B_1_4 * rMPC_U_4_4) +
        (rMat_B_1_5 * rMPC_U_4_5) +
        (rMat_B_1_6 * rMPC_U_4_6);
rMPC_X_5_2 :=
        (rMat_A_2_1 * rMPC_X_4_1) +
        (rMat_A_2_2 * rMPC_X_4_2) +
        (rMat_A_2_3 * rMPC_X_4_3) +
        (rMat_A_2_4 * rMPC_X_4_4) +
        (rMat_A_2_5 * rMPC_X_4_5) +
        (rMat_A_2_6 * rMPC_X_4_6) +
        (rMat_A_2_7 * rMPC_X_4_7) +
        (rMat_A_2_8 * rMPC_X_4_8) +
        (rMat_B_2_1 * rMPC_U_4_1) +
        (rMat_B_2_2 * rMPC_U_4_2) +
        (rMat_B_2_3 * rMPC_U_4_3) +
        (rMat_B_2_4 * rMPC_U_4_4) +
        (rMat_B_2_5 * rMPC_U_4_5) +
        (rMat_B_2_6 * rMPC_U_4_6);
rMPC_X_5_3 :=
        (rMat_A_3_1 * rMPC_X_4_1) +
        (rMat_A_3_2 * rMPC_X_4_2) +
        (rMat_A_3_3 * rMPC_X_4_3) +
        (rMat_A_3_4 * rMPC_X_4_4) +
        (rMat_A_3_5 * rMPC_X_4_5) +
        (rMat_A_3_6 * rMPC_X_4_6) +
        (rMat_A_3_7 * rMPC_X_4_7) +
        (rMat_A_3_8 * rMPC_X_4_8) +
        (rMat_B_3_1 * rMPC_U_4_1) +
        (rMat_B_3_2 * rMPC_U_4_2) +
        (rMat_B_3_3 * rMPC_U_4_3) +
        (rMat_B_3_4 * rMPC_U_4_4) +
        (rMat_B_3_5 * rMPC_U_4_5) +
        (rMat_B_3_6 * rMPC_U_4_6);
rMPC_X_5_4 :=
        (rMat_A_4_1 * rMPC_X_4_1) +
        (rMat_A_4_2 * rMPC_X_4_2) +
        (rMat_A_4_3 * rMPC_X_4_3) +
        (rMat_A_4_4 * rMPC_X_4_4) +
        (rMat_A_4_5 * rMPC_X_4_5) +
        (rMat_A_4_6 * rMPC_X_4_6) +
        (rMat_A_4_7 * rMPC_X_4_7) +
        (rMat_A_4_8 * rMPC_X_4_8) +
        (rMat_B_4_1 * rMPC_U_4_1) +
        (rMat_B_4_2 * rMPC_U_4_2) +
        (rMat_B_4_3 * rMPC_U_4_3) +
        (rMat_B_4_4 * rMPC_U_4_4) +
        (rMat_B_4_5 * rMPC_U_4_5) +
        (rMat_B_4_6 * rMPC_U_4_6);
rMPC_X_5_5 :=
        (rMat_A_5_1 * rMPC_X_4_1) +
        (rMat_A_5_2 * rMPC_X_4_2) +
        (rMat_A_5_3 * rMPC_X_4_3) +
        (rMat_A_5_4 * rMPC_X_4_4) +
        (rMat_A_5_5 * rMPC_X_4_5) +
        (rMat_A_5_6 * rMPC_X_4_6) +
        (rMat_A_5_7 * rMPC_X_4_7) +
        (rMat_A_5_8 * rMPC_X_4_8) +
        (rMat_B_5_1 * rMPC_U_4_1) +
        (rMat_B_5_2 * rMPC_U_4_2) +
        (rMat_B_5_3 * rMPC_U_4_3) +
        (rMat_B_5_4 * rMPC_U_4_4) +
        (rMat_B_5_5 * rMPC_U_4_5) +
        (rMat_B_5_6 * rMPC_U_4_6);
rMPC_X_5_6 :=
        (rMat_A_6_1 * rMPC_X_4_1) +
        (rMat_A_6_2 * rMPC_X_4_2) +
        (rMat_A_6_3 * rMPC_X_4_3) +
        (rMat_A_6_4 * rMPC_X_4_4) +
        (rMat_A_6_5 * rMPC_X_4_5) +
        (rMat_A_6_6 * rMPC_X_4_6) +
        (rMat_A_6_7 * rMPC_X_4_7) +
        (rMat_A_6_8 * rMPC_X_4_8) +
        (rMat_B_6_1 * rMPC_U_4_1) +
        (rMat_B_6_2 * rMPC_U_4_2) +
        (rMat_B_6_3 * rMPC_U_4_3) +
        (rMat_B_6_4 * rMPC_U_4_4) +
        (rMat_B_6_5 * rMPC_U_4_5) +
        (rMat_B_6_6 * rMPC_U_4_6);
rMPC_X_5_7 :=
        (rMat_A_7_1 * rMPC_X_4_1) +
        (rMat_A_7_2 * rMPC_X_4_2) +
        (rMat_A_7_3 * rMPC_X_4_3) +
        (rMat_A_7_4 * rMPC_X_4_4) +
        (rMat_A_7_5 * rMPC_X_4_5) +
        (rMat_A_7_6 * rMPC_X_4_6) +
        (rMat_A_7_7 * rMPC_X_4_7) +
        (rMat_A_7_8 * rMPC_X_4_8) +
        (rMat_B_7_1 * rMPC_U_4_1) +
        (rMat_B_7_2 * rMPC_U_4_2) +
        (rMat_B_7_3 * rMPC_U_4_3) +
        (rMat_B_7_4 * rMPC_U_4_4) +
        (rMat_B_7_5 * rMPC_U_4_5) +
        (rMat_B_7_6 * rMPC_U_4_6);
rMPC_X_5_8 :=
        (rMat_A_8_1 * rMPC_X_4_1) +
        (rMat_A_8_2 * rMPC_X_4_2) +
        (rMat_A_8_3 * rMPC_X_4_3) +
        (rMat_A_8_4 * rMPC_X_4_4) +
        (rMat_A_8_5 * rMPC_X_4_5) +
        (rMat_A_8_6 * rMPC_X_4_6) +
        (rMat_A_8_7 * rMPC_X_4_7) +
        (rMat_A_8_8 * rMPC_X_4_8) +
        (rMat_B_8_1 * rMPC_U_4_1) +
        (rMat_B_8_2 * rMPC_U_4_2) +
        (rMat_B_8_3 * rMPC_U_4_3) +
        (rMat_B_8_4 * rMPC_U_4_4) +
        (rMat_B_8_5 * rMPC_U_4_5) +
        (rMat_B_8_6 * rMPC_U_4_6);

(* Forward Propagation from Step 5 to Step 6 *)
rMPC_X_6_1 :=
        (rMat_A_1_1 * rMPC_X_5_1) +
        (rMat_A_1_2 * rMPC_X_5_2) +
        (rMat_A_1_3 * rMPC_X_5_3) +
        (rMat_A_1_4 * rMPC_X_5_4) +
        (rMat_A_1_5 * rMPC_X_5_5) +
        (rMat_A_1_6 * rMPC_X_5_6) +
        (rMat_A_1_7 * rMPC_X_5_7) +
        (rMat_A_1_8 * rMPC_X_5_8) +
        (rMat_B_1_1 * rMPC_U_5_1) +
        (rMat_B_1_2 * rMPC_U_5_2) +
        (rMat_B_1_3 * rMPC_U_5_3) +
        (rMat_B_1_4 * rMPC_U_5_4) +
        (rMat_B_1_5 * rMPC_U_5_5) +
        (rMat_B_1_6 * rMPC_U_5_6);
rMPC_X_6_2 :=
        (rMat_A_2_1 * rMPC_X_5_1) +
        (rMat_A_2_2 * rMPC_X_5_2) +
        (rMat_A_2_3 * rMPC_X_5_3) +
        (rMat_A_2_4 * rMPC_X_5_4) +
        (rMat_A_2_5 * rMPC_X_5_5) +
        (rMat_A_2_6 * rMPC_X_5_6) +
        (rMat_A_2_7 * rMPC_X_5_7) +
        (rMat_A_2_8 * rMPC_X_5_8) +
        (rMat_B_2_1 * rMPC_U_5_1) +
        (rMat_B_2_2 * rMPC_U_5_2) +
        (rMat_B_2_3 * rMPC_U_5_3) +
        (rMat_B_2_4 * rMPC_U_5_4) +
        (rMat_B_2_5 * rMPC_U_5_5) +
        (rMat_B_2_6 * rMPC_U_5_6);
rMPC_X_6_3 :=
        (rMat_A_3_1 * rMPC_X_5_1) +
        (rMat_A_3_2 * rMPC_X_5_2) +
        (rMat_A_3_3 * rMPC_X_5_3) +
        (rMat_A_3_4 * rMPC_X_5_4) +
        (rMat_A_3_5 * rMPC_X_5_5) +
        (rMat_A_3_6 * rMPC_X_5_6) +
        (rMat_A_3_7 * rMPC_X_5_7) +
        (rMat_A_3_8 * rMPC_X_5_8) +
        (rMat_B_3_1 * rMPC_U_5_1) +
        (rMat_B_3_2 * rMPC_U_5_2) +
        (rMat_B_3_3 * rMPC_U_5_3) +
        (rMat_B_3_4 * rMPC_U_5_4) +
        (rMat_B_3_5 * rMPC_U_5_5) +
        (rMat_B_3_6 * rMPC_U_5_6);
rMPC_X_6_4 :=
        (rMat_A_4_1 * rMPC_X_5_1) +
        (rMat_A_4_2 * rMPC_X_5_2) +
        (rMat_A_4_3 * rMPC_X_5_3) +
        (rMat_A_4_4 * rMPC_X_5_4) +
        (rMat_A_4_5 * rMPC_X_5_5) +
        (rMat_A_4_6 * rMPC_X_5_6) +
        (rMat_A_4_7 * rMPC_X_5_7) +
        (rMat_A_4_8 * rMPC_X_5_8) +
        (rMat_B_4_1 * rMPC_U_5_1) +
        (rMat_B_4_2 * rMPC_U_5_2) +
        (rMat_B_4_3 * rMPC_U_5_3) +
        (rMat_B_4_4 * rMPC_U_5_4) +
        (rMat_B_4_5 * rMPC_U_5_5) +
        (rMat_B_4_6 * rMPC_U_5_6);
rMPC_X_6_5 :=
        (rMat_A_5_1 * rMPC_X_5_1) +
        (rMat_A_5_2 * rMPC_X_5_2) +
        (rMat_A_5_3 * rMPC_X_5_3) +
        (rMat_A_5_4 * rMPC_X_5_4) +
        (rMat_A_5_5 * rMPC_X_5_5) +
        (rMat_A_5_6 * rMPC_X_5_6) +
        (rMat_A_5_7 * rMPC_X_5_7) +
        (rMat_A_5_8 * rMPC_X_5_8) +
        (rMat_B_5_1 * rMPC_U_5_1) +
        (rMat_B_5_2 * rMPC_U_5_2) +
        (rMat_B_5_3 * rMPC_U_5_3) +
        (rMat_B_5_4 * rMPC_U_5_4) +
        (rMat_B_5_5 * rMPC_U_5_5) +
        (rMat_B_5_6 * rMPC_U_5_6);
rMPC_X_6_6 :=
        (rMat_A_6_1 * rMPC_X_5_1) +
        (rMat_A_6_2 * rMPC_X_5_2) +
        (rMat_A_6_3 * rMPC_X_5_3) +
        (rMat_A_6_4 * rMPC_X_5_4) +
        (rMat_A_6_5 * rMPC_X_5_5) +
        (rMat_A_6_6 * rMPC_X_5_6) +
        (rMat_A_6_7 * rMPC_X_5_7) +
        (rMat_A_6_8 * rMPC_X_5_8) +
        (rMat_B_6_1 * rMPC_U_5_1) +
        (rMat_B_6_2 * rMPC_U_5_2) +
        (rMat_B_6_3 * rMPC_U_5_3) +
        (rMat_B_6_4 * rMPC_U_5_4) +
        (rMat_B_6_5 * rMPC_U_5_5) +
        (rMat_B_6_6 * rMPC_U_5_6);
rMPC_X_6_7 :=
        (rMat_A_7_1 * rMPC_X_5_1) +
        (rMat_A_7_2 * rMPC_X_5_2) +
        (rMat_A_7_3 * rMPC_X_5_3) +
        (rMat_A_7_4 * rMPC_X_5_4) +
        (rMat_A_7_5 * rMPC_X_5_5) +
        (rMat_A_7_6 * rMPC_X_5_6) +
        (rMat_A_7_7 * rMPC_X_5_7) +
        (rMat_A_7_8 * rMPC_X_5_8) +
        (rMat_B_7_1 * rMPC_U_5_1) +
        (rMat_B_7_2 * rMPC_U_5_2) +
        (rMat_B_7_3 * rMPC_U_5_3) +
        (rMat_B_7_4 * rMPC_U_5_4) +
        (rMat_B_7_5 * rMPC_U_5_5) +
        (rMat_B_7_6 * rMPC_U_5_6);
rMPC_X_6_8 :=
        (rMat_A_8_1 * rMPC_X_5_1) +
        (rMat_A_8_2 * rMPC_X_5_2) +
        (rMat_A_8_3 * rMPC_X_5_3) +
        (rMat_A_8_4 * rMPC_X_5_4) +
        (rMat_A_8_5 * rMPC_X_5_5) +
        (rMat_A_8_6 * rMPC_X_5_6) +
        (rMat_A_8_7 * rMPC_X_5_7) +
        (rMat_A_8_8 * rMPC_X_5_8) +
        (rMat_B_8_1 * rMPC_U_5_1) +
        (rMat_B_8_2 * rMPC_U_5_2) +
        (rMat_B_8_3 * rMPC_U_5_3) +
        (rMat_B_8_4 * rMPC_U_5_4) +
        (rMat_B_8_5 * rMPC_U_5_5) +
        (rMat_B_8_6 * rMPC_U_5_6);

(* Forward Propagation from Step 6 to Step 7 *)
rMPC_X_7_1 :=
        (rMat_A_1_1 * rMPC_X_6_1) +
        (rMat_A_1_2 * rMPC_X_6_2) +
        (rMat_A_1_3 * rMPC_X_6_3) +
        (rMat_A_1_4 * rMPC_X_6_4) +
        (rMat_A_1_5 * rMPC_X_6_5) +
        (rMat_A_1_6 * rMPC_X_6_6) +
        (rMat_A_1_7 * rMPC_X_6_7) +
        (rMat_A_1_8 * rMPC_X_6_8) +
        (rMat_B_1_1 * rMPC_U_6_1) +
        (rMat_B_1_2 * rMPC_U_6_2) +
        (rMat_B_1_3 * rMPC_U_6_3) +
        (rMat_B_1_4 * rMPC_U_6_4) +
        (rMat_B_1_5 * rMPC_U_6_5) +
        (rMat_B_1_6 * rMPC_U_6_6);
rMPC_X_7_2 :=
        (rMat_A_2_1 * rMPC_X_6_1) +
        (rMat_A_2_2 * rMPC_X_6_2) +
        (rMat_A_2_3 * rMPC_X_6_3) +
        (rMat_A_2_4 * rMPC_X_6_4) +
        (rMat_A_2_5 * rMPC_X_6_5) +
        (rMat_A_2_6 * rMPC_X_6_6) +
        (rMat_A_2_7 * rMPC_X_6_7) +
        (rMat_A_2_8 * rMPC_X_6_8) +
        (rMat_B_2_1 * rMPC_U_6_1) +
        (rMat_B_2_2 * rMPC_U_6_2) +
        (rMat_B_2_3 * rMPC_U_6_3) +
        (rMat_B_2_4 * rMPC_U_6_4) +
        (rMat_B_2_5 * rMPC_U_6_5) +
        (rMat_B_2_6 * rMPC_U_6_6);
rMPC_X_7_3 :=
        (rMat_A_3_1 * rMPC_X_6_1) +
        (rMat_A_3_2 * rMPC_X_6_2) +
        (rMat_A_3_3 * rMPC_X_6_3) +
        (rMat_A_3_4 * rMPC_X_6_4) +
        (rMat_A_3_5 * rMPC_X_6_5) +
        (rMat_A_3_6 * rMPC_X_6_6) +
        (rMat_A_3_7 * rMPC_X_6_7) +
        (rMat_A_3_8 * rMPC_X_6_8) +
        (rMat_B_3_1 * rMPC_U_6_1) +
        (rMat_B_3_2 * rMPC_U_6_2) +
        (rMat_B_3_3 * rMPC_U_6_3) +
        (rMat_B_3_4 * rMPC_U_6_4) +
        (rMat_B_3_5 * rMPC_U_6_5) +
        (rMat_B_3_6 * rMPC_U_6_6);
rMPC_X_7_4 :=
        (rMat_A_4_1 * rMPC_X_6_1) +
        (rMat_A_4_2 * rMPC_X_6_2) +
        (rMat_A_4_3 * rMPC_X_6_3) +
        (rMat_A_4_4 * rMPC_X_6_4) +
        (rMat_A_4_5 * rMPC_X_6_5) +
        (rMat_A_4_6 * rMPC_X_6_6) +
        (rMat_A_4_7 * rMPC_X_6_7) +
        (rMat_A_4_8 * rMPC_X_6_8) +
        (rMat_B_4_1 * rMPC_U_6_1) +
        (rMat_B_4_2 * rMPC_U_6_2) +
        (rMat_B_4_3 * rMPC_U_6_3) +
        (rMat_B_4_4 * rMPC_U_6_4) +
        (rMat_B_4_5 * rMPC_U_6_5) +
        (rMat_B_4_6 * rMPC_U_6_6);
rMPC_X_7_5 :=
        (rMat_A_5_1 * rMPC_X_6_1) +
        (rMat_A_5_2 * rMPC_X_6_2) +
        (rMat_A_5_3 * rMPC_X_6_3) +
        (rMat_A_5_4 * rMPC_X_6_4) +
        (rMat_A_5_5 * rMPC_X_6_5) +
        (rMat_A_5_6 * rMPC_X_6_6) +
        (rMat_A_5_7 * rMPC_X_6_7) +
        (rMat_A_5_8 * rMPC_X_6_8) +
        (rMat_B_5_1 * rMPC_U_6_1) +
        (rMat_B_5_2 * rMPC_U_6_2) +
        (rMat_B_5_3 * rMPC_U_6_3) +
        (rMat_B_5_4 * rMPC_U_6_4) +
        (rMat_B_5_5 * rMPC_U_6_5) +
        (rMat_B_5_6 * rMPC_U_6_6);
rMPC_X_7_6 :=
        (rMat_A_6_1 * rMPC_X_6_1) +
        (rMat_A_6_2 * rMPC_X_6_2) +
        (rMat_A_6_3 * rMPC_X_6_3) +
        (rMat_A_6_4 * rMPC_X_6_4) +
        (rMat_A_6_5 * rMPC_X_6_5) +
        (rMat_A_6_6 * rMPC_X_6_6) +
        (rMat_A_6_7 * rMPC_X_6_7) +
        (rMat_A_6_8 * rMPC_X_6_8) +
        (rMat_B_6_1 * rMPC_U_6_1) +
        (rMat_B_6_2 * rMPC_U_6_2) +
        (rMat_B_6_3 * rMPC_U_6_3) +
        (rMat_B_6_4 * rMPC_U_6_4) +
        (rMat_B_6_5 * rMPC_U_6_5) +
        (rMat_B_6_6 * rMPC_U_6_6);
rMPC_X_7_7 :=
        (rMat_A_7_1 * rMPC_X_6_1) +
        (rMat_A_7_2 * rMPC_X_6_2) +
        (rMat_A_7_3 * rMPC_X_6_3) +
        (rMat_A_7_4 * rMPC_X_6_4) +
        (rMat_A_7_5 * rMPC_X_6_5) +
        (rMat_A_7_6 * rMPC_X_6_6) +
        (rMat_A_7_7 * rMPC_X_6_7) +
        (rMat_A_7_8 * rMPC_X_6_8) +
        (rMat_B_7_1 * rMPC_U_6_1) +
        (rMat_B_7_2 * rMPC_U_6_2) +
        (rMat_B_7_3 * rMPC_U_6_3) +
        (rMat_B_7_4 * rMPC_U_6_4) +
        (rMat_B_7_5 * rMPC_U_6_5) +
        (rMat_B_7_6 * rMPC_U_6_6);
rMPC_X_7_8 :=
        (rMat_A_8_1 * rMPC_X_6_1) +
        (rMat_A_8_2 * rMPC_X_6_2) +
        (rMat_A_8_3 * rMPC_X_6_3) +
        (rMat_A_8_4 * rMPC_X_6_4) +
        (rMat_A_8_5 * rMPC_X_6_5) +
        (rMat_A_8_6 * rMPC_X_6_6) +
        (rMat_A_8_7 * rMPC_X_6_7) +
        (rMat_A_8_8 * rMPC_X_6_8) +
        (rMat_B_8_1 * rMPC_U_6_1) +
        (rMat_B_8_2 * rMPC_U_6_2) +
        (rMat_B_8_3 * rMPC_U_6_3) +
        (rMat_B_8_4 * rMPC_U_6_4) +
        (rMat_B_8_5 * rMPC_U_6_5) +
        (rMat_B_8_6 * rMPC_U_6_6);

(* Forward Propagation from Step 7 to Step 8 *)
rMPC_X_8_1 :=
        (rMat_A_1_1 * rMPC_X_7_1) +
        (rMat_A_1_2 * rMPC_X_7_2) +
        (rMat_A_1_3 * rMPC_X_7_3) +
        (rMat_A_1_4 * rMPC_X_7_4) +
        (rMat_A_1_5 * rMPC_X_7_5) +
        (rMat_A_1_6 * rMPC_X_7_6) +
        (rMat_A_1_7 * rMPC_X_7_7) +
        (rMat_A_1_8 * rMPC_X_7_8) +
        (rMat_B_1_1 * rMPC_U_7_1) +
        (rMat_B_1_2 * rMPC_U_7_2) +
        (rMat_B_1_3 * rMPC_U_7_3) +
        (rMat_B_1_4 * rMPC_U_7_4) +
        (rMat_B_1_5 * rMPC_U_7_5) +
        (rMat_B_1_6 * rMPC_U_7_6);
rMPC_X_8_2 :=
        (rMat_A_2_1 * rMPC_X_7_1) +
        (rMat_A_2_2 * rMPC_X_7_2) +
        (rMat_A_2_3 * rMPC_X_7_3) +
        (rMat_A_2_4 * rMPC_X_7_4) +
        (rMat_A_2_5 * rMPC_X_7_5) +
        (rMat_A_2_6 * rMPC_X_7_6) +
        (rMat_A_2_7 * rMPC_X_7_7) +
        (rMat_A_2_8 * rMPC_X_7_8) +
        (rMat_B_2_1 * rMPC_U_7_1) +
        (rMat_B_2_2 * rMPC_U_7_2) +
        (rMat_B_2_3 * rMPC_U_7_3) +
        (rMat_B_2_4 * rMPC_U_7_4) +
        (rMat_B_2_5 * rMPC_U_7_5) +
        (rMat_B_2_6 * rMPC_U_7_6);
rMPC_X_8_3 :=
        (rMat_A_3_1 * rMPC_X_7_1) +
        (rMat_A_3_2 * rMPC_X_7_2) +
        (rMat_A_3_3 * rMPC_X_7_3) +
        (rMat_A_3_4 * rMPC_X_7_4) +
        (rMat_A_3_5 * rMPC_X_7_5) +
        (rMat_A_3_6 * rMPC_X_7_6) +
        (rMat_A_3_7 * rMPC_X_7_7) +
        (rMat_A_3_8 * rMPC_X_7_8) +
        (rMat_B_3_1 * rMPC_U_7_1) +
        (rMat_B_3_2 * rMPC_U_7_2) +
        (rMat_B_3_3 * rMPC_U_7_3) +
        (rMat_B_3_4 * rMPC_U_7_4) +
        (rMat_B_3_5 * rMPC_U_7_5) +
        (rMat_B_3_6 * rMPC_U_7_6);
rMPC_X_8_4 :=
        (rMat_A_4_1 * rMPC_X_7_1) +
        (rMat_A_4_2 * rMPC_X_7_2) +
        (rMat_A_4_3 * rMPC_X_7_3) +
        (rMat_A_4_4 * rMPC_X_7_4) +
        (rMat_A_4_5 * rMPC_X_7_5) +
        (rMat_A_4_6 * rMPC_X_7_6) +
        (rMat_A_4_7 * rMPC_X_7_7) +
        (rMat_A_4_8 * rMPC_X_7_8) +
        (rMat_B_4_1 * rMPC_U_7_1) +
        (rMat_B_4_2 * rMPC_U_7_2) +
        (rMat_B_4_3 * rMPC_U_7_3) +
        (rMat_B_4_4 * rMPC_U_7_4) +
        (rMat_B_4_5 * rMPC_U_7_5) +
        (rMat_B_4_6 * rMPC_U_7_6);
rMPC_X_8_5 :=
        (rMat_A_5_1 * rMPC_X_7_1) +
        (rMat_A_5_2 * rMPC_X_7_2) +
        (rMat_A_5_3 * rMPC_X_7_3) +
        (rMat_A_5_4 * rMPC_X_7_4) +
        (rMat_A_5_5 * rMPC_X_7_5) +
        (rMat_A_5_6 * rMPC_X_7_6) +
        (rMat_A_5_7 * rMPC_X_7_7) +
        (rMat_A_5_8 * rMPC_X_7_8) +
        (rMat_B_5_1 * rMPC_U_7_1) +
        (rMat_B_5_2 * rMPC_U_7_2) +
        (rMat_B_5_3 * rMPC_U_7_3) +
        (rMat_B_5_4 * rMPC_U_7_4) +
        (rMat_B_5_5 * rMPC_U_7_5) +
        (rMat_B_5_6 * rMPC_U_7_6);
rMPC_X_8_6 :=
        (rMat_A_6_1 * rMPC_X_7_1) +
        (rMat_A_6_2 * rMPC_X_7_2) +
        (rMat_A_6_3 * rMPC_X_7_3) +
        (rMat_A_6_4 * rMPC_X_7_4) +
        (rMat_A_6_5 * rMPC_X_7_5) +
        (rMat_A_6_6 * rMPC_X_7_6) +
        (rMat_A_6_7 * rMPC_X_7_7) +
        (rMat_A_6_8 * rMPC_X_7_8) +
        (rMat_B_6_1 * rMPC_U_7_1) +
        (rMat_B_6_2 * rMPC_U_7_2) +
        (rMat_B_6_3 * rMPC_U_7_3) +
        (rMat_B_6_4 * rMPC_U_7_4) +
        (rMat_B_6_5 * rMPC_U_7_5) +
        (rMat_B_6_6 * rMPC_U_7_6);
rMPC_X_8_7 :=
        (rMat_A_7_1 * rMPC_X_7_1) +
        (rMat_A_7_2 * rMPC_X_7_2) +
        (rMat_A_7_3 * rMPC_X_7_3) +
        (rMat_A_7_4 * rMPC_X_7_4) +
        (rMat_A_7_5 * rMPC_X_7_5) +
        (rMat_A_7_6 * rMPC_X_7_6) +
        (rMat_A_7_7 * rMPC_X_7_7) +
        (rMat_A_7_8 * rMPC_X_7_8) +
        (rMat_B_7_1 * rMPC_U_7_1) +
        (rMat_B_7_2 * rMPC_U_7_2) +
        (rMat_B_7_3 * rMPC_U_7_3) +
        (rMat_B_7_4 * rMPC_U_7_4) +
        (rMat_B_7_5 * rMPC_U_7_5) +
        (rMat_B_7_6 * rMPC_U_7_6);
rMPC_X_8_8 :=
        (rMat_A_8_1 * rMPC_X_7_1) +
        (rMat_A_8_2 * rMPC_X_7_2) +
        (rMat_A_8_3 * rMPC_X_7_3) +
        (rMat_A_8_4 * rMPC_X_7_4) +
        (rMat_A_8_5 * rMPC_X_7_5) +
        (rMat_A_8_6 * rMPC_X_7_6) +
        (rMat_A_8_7 * rMPC_X_7_7) +
        (rMat_A_8_8 * rMPC_X_7_8) +
        (rMat_B_8_1 * rMPC_U_7_1) +
        (rMat_B_8_2 * rMPC_U_7_2) +
        (rMat_B_8_3 * rMPC_U_7_3) +
        (rMat_B_8_4 * rMPC_U_7_4) +
        (rMat_B_8_5 * rMPC_U_7_5) +
        (rMat_B_8_6 * rMPC_U_7_6);

(* Step 4.1.2: Terminal Costate Initialization at Step 8: lambda[8] = P * e[8] *)
rMPC_Lambda_8_1 :=
        (rMPC_P_1_1 * (rMPC_X_8_1 - rMPC_X_Ref_8_1)) +
        (rMPC_P_1_2 * (rMPC_X_8_2 - rMPC_X_Ref_8_2)) +
        (rMPC_P_1_3 * (rMPC_X_8_3 - rMPC_X_Ref_8_3)) +
        (rMPC_P_1_4 * (rMPC_X_8_4 - rMPC_X_Ref_8_4)) +
        (rMPC_P_1_5 * (rMPC_X_8_5 - rMPC_X_Ref_8_5)) +
        (rMPC_P_1_6 * (rMPC_X_8_6 - rMPC_X_Ref_8_6)) +
        (rMPC_P_1_7 * (rMPC_X_8_7 - rMPC_X_Ref_8_7)) +
        (rMPC_P_1_8 * (rMPC_X_8_8 - rMPC_X_Ref_8_8));
rMPC_Lambda_8_2 :=
        (rMPC_P_2_1 * (rMPC_X_8_1 - rMPC_X_Ref_8_1)) +
        (rMPC_P_2_2 * (rMPC_X_8_2 - rMPC_X_Ref_8_2)) +
        (rMPC_P_2_3 * (rMPC_X_8_3 - rMPC_X_Ref_8_3)) +
        (rMPC_P_2_4 * (rMPC_X_8_4 - rMPC_X_Ref_8_4)) +
        (rMPC_P_2_5 * (rMPC_X_8_5 - rMPC_X_Ref_8_5)) +
        (rMPC_P_2_6 * (rMPC_X_8_6 - rMPC_X_Ref_8_6)) +
        (rMPC_P_2_7 * (rMPC_X_8_7 - rMPC_X_Ref_8_7)) +
        (rMPC_P_2_8 * (rMPC_X_8_8 - rMPC_X_Ref_8_8));
rMPC_Lambda_8_3 :=
        (rMPC_P_3_1 * (rMPC_X_8_1 - rMPC_X_Ref_8_1)) +
        (rMPC_P_3_2 * (rMPC_X_8_2 - rMPC_X_Ref_8_2)) +
        (rMPC_P_3_3 * (rMPC_X_8_3 - rMPC_X_Ref_8_3)) +
        (rMPC_P_3_4 * (rMPC_X_8_4 - rMPC_X_Ref_8_4)) +
        (rMPC_P_3_5 * (rMPC_X_8_5 - rMPC_X_Ref_8_5)) +
        (rMPC_P_3_6 * (rMPC_X_8_6 - rMPC_X_Ref_8_6)) +
        (rMPC_P_3_7 * (rMPC_X_8_7 - rMPC_X_Ref_8_7)) +
        (rMPC_P_3_8 * (rMPC_X_8_8 - rMPC_X_Ref_8_8));
rMPC_Lambda_8_4 :=
        (rMPC_P_4_1 * (rMPC_X_8_1 - rMPC_X_Ref_8_1)) +
        (rMPC_P_4_2 * (rMPC_X_8_2 - rMPC_X_Ref_8_2)) +
        (rMPC_P_4_3 * (rMPC_X_8_3 - rMPC_X_Ref_8_3)) +
        (rMPC_P_4_4 * (rMPC_X_8_4 - rMPC_X_Ref_8_4)) +
        (rMPC_P_4_5 * (rMPC_X_8_5 - rMPC_X_Ref_8_5)) +
        (rMPC_P_4_6 * (rMPC_X_8_6 - rMPC_X_Ref_8_6)) +
        (rMPC_P_4_7 * (rMPC_X_8_7 - rMPC_X_Ref_8_7)) +
        (rMPC_P_4_8 * (rMPC_X_8_8 - rMPC_X_Ref_8_8));
rMPC_Lambda_8_5 :=
        (rMPC_P_5_1 * (rMPC_X_8_1 - rMPC_X_Ref_8_1)) +
        (rMPC_P_5_2 * (rMPC_X_8_2 - rMPC_X_Ref_8_2)) +
        (rMPC_P_5_3 * (rMPC_X_8_3 - rMPC_X_Ref_8_3)) +
        (rMPC_P_5_4 * (rMPC_X_8_4 - rMPC_X_Ref_8_4)) +
        (rMPC_P_5_5 * (rMPC_X_8_5 - rMPC_X_Ref_8_5)) +
        (rMPC_P_5_6 * (rMPC_X_8_6 - rMPC_X_Ref_8_6)) +
        (rMPC_P_5_7 * (rMPC_X_8_7 - rMPC_X_Ref_8_7)) +
        (rMPC_P_5_8 * (rMPC_X_8_8 - rMPC_X_Ref_8_8));
rMPC_Lambda_8_6 :=
        (rMPC_P_6_1 * (rMPC_X_8_1 - rMPC_X_Ref_8_1)) +
        (rMPC_P_6_2 * (rMPC_X_8_2 - rMPC_X_Ref_8_2)) +
        (rMPC_P_6_3 * (rMPC_X_8_3 - rMPC_X_Ref_8_3)) +
        (rMPC_P_6_4 * (rMPC_X_8_4 - rMPC_X_Ref_8_4)) +
        (rMPC_P_6_5 * (rMPC_X_8_5 - rMPC_X_Ref_8_5)) +
        (rMPC_P_6_6 * (rMPC_X_8_6 - rMPC_X_Ref_8_6)) +
        (rMPC_P_6_7 * (rMPC_X_8_7 - rMPC_X_Ref_8_7)) +
        (rMPC_P_6_8 * (rMPC_X_8_8 - rMPC_X_Ref_8_8));
rMPC_Lambda_8_7 :=
        (rMPC_P_7_1 * (rMPC_X_8_1 - rMPC_X_Ref_8_1)) +
        (rMPC_P_7_2 * (rMPC_X_8_2 - rMPC_X_Ref_8_2)) +
        (rMPC_P_7_3 * (rMPC_X_8_3 - rMPC_X_Ref_8_3)) +
        (rMPC_P_7_4 * (rMPC_X_8_4 - rMPC_X_Ref_8_4)) +
        (rMPC_P_7_5 * (rMPC_X_8_5 - rMPC_X_Ref_8_5)) +
        (rMPC_P_7_6 * (rMPC_X_8_6 - rMPC_X_Ref_8_6)) +
        (rMPC_P_7_7 * (rMPC_X_8_7 - rMPC_X_Ref_8_7)) +
        (rMPC_P_7_8 * (rMPC_X_8_8 - rMPC_X_Ref_8_8));
rMPC_Lambda_8_8 :=
        (rMPC_P_8_1 * (rMPC_X_8_1 - rMPC_X_Ref_8_1)) +
        (rMPC_P_8_2 * (rMPC_X_8_2 - rMPC_X_Ref_8_2)) +
        (rMPC_P_8_3 * (rMPC_X_8_3 - rMPC_X_Ref_8_3)) +
        (rMPC_P_8_4 * (rMPC_X_8_4 - rMPC_X_Ref_8_4)) +
        (rMPC_P_8_5 * (rMPC_X_8_5 - rMPC_X_Ref_8_5)) +
        (rMPC_P_8_6 * (rMPC_X_8_6 - rMPC_X_Ref_8_6)) +
        (rMPC_P_8_7 * (rMPC_X_8_7 - rMPC_X_Ref_8_7)) +
        (rMPC_P_8_8 * (rMPC_X_8_8 - rMPC_X_Ref_8_8));

(* Step 4.1.3: Backward Adjoint Costate Recursion (k=7 down to 0) *)
(* Costate at Horizon Step 7 from Adjoint at Step 8 *)
rMPC_Lambda_7_1 :=
        (rMat_A_1_1 * rMPC_Lambda_8_1) +
        (rMat_A_2_1 * rMPC_Lambda_8_2) +
        (rMat_A_3_1 * rMPC_Lambda_8_3) +
        (rMat_A_4_1 * rMPC_Lambda_8_4) +
        (rMat_A_5_1 * rMPC_Lambda_8_5) +
        (rMat_A_6_1 * rMPC_Lambda_8_6) +
        (rMat_A_7_1 * rMPC_Lambda_8_7) +
        (rMat_A_8_1 * rMPC_Lambda_8_8) +
        (rMPC_Q_1_1 * (rMPC_X_7_1 - rMPC_X_Ref_7_1)) +
        (rMPC_Q_1_2 * (rMPC_X_7_2 - rMPC_X_Ref_7_2)) +
        (rMPC_Q_1_3 * (rMPC_X_7_3 - rMPC_X_Ref_7_3)) +
        (rMPC_Q_1_4 * (rMPC_X_7_4 - rMPC_X_Ref_7_4)) +
        (rMPC_Q_1_5 * (rMPC_X_7_5 - rMPC_X_Ref_7_5)) +
        (rMPC_Q_1_6 * (rMPC_X_7_6 - rMPC_X_Ref_7_6)) +
        (rMPC_Q_1_7 * (rMPC_X_7_7 - rMPC_X_Ref_7_7)) +
        (rMPC_Q_1_8 * (rMPC_X_7_8 - rMPC_X_Ref_7_8));
rMPC_Lambda_7_2 :=
        (rMat_A_1_2 * rMPC_Lambda_8_1) +
        (rMat_A_2_2 * rMPC_Lambda_8_2) +
        (rMat_A_3_2 * rMPC_Lambda_8_3) +
        (rMat_A_4_2 * rMPC_Lambda_8_4) +
        (rMat_A_5_2 * rMPC_Lambda_8_5) +
        (rMat_A_6_2 * rMPC_Lambda_8_6) +
        (rMat_A_7_2 * rMPC_Lambda_8_7) +
        (rMat_A_8_2 * rMPC_Lambda_8_8) +
        (rMPC_Q_2_1 * (rMPC_X_7_1 - rMPC_X_Ref_7_1)) +
        (rMPC_Q_2_2 * (rMPC_X_7_2 - rMPC_X_Ref_7_2)) +
        (rMPC_Q_2_3 * (rMPC_X_7_3 - rMPC_X_Ref_7_3)) +
        (rMPC_Q_2_4 * (rMPC_X_7_4 - rMPC_X_Ref_7_4)) +
        (rMPC_Q_2_5 * (rMPC_X_7_5 - rMPC_X_Ref_7_5)) +
        (rMPC_Q_2_6 * (rMPC_X_7_6 - rMPC_X_Ref_7_6)) +
        (rMPC_Q_2_7 * (rMPC_X_7_7 - rMPC_X_Ref_7_7)) +
        (rMPC_Q_2_8 * (rMPC_X_7_8 - rMPC_X_Ref_7_8));
rMPC_Lambda_7_3 :=
        (rMat_A_1_3 * rMPC_Lambda_8_1) +
        (rMat_A_2_3 * rMPC_Lambda_8_2) +
        (rMat_A_3_3 * rMPC_Lambda_8_3) +
        (rMat_A_4_3 * rMPC_Lambda_8_4) +
        (rMat_A_5_3 * rMPC_Lambda_8_5) +
        (rMat_A_6_3 * rMPC_Lambda_8_6) +
        (rMat_A_7_3 * rMPC_Lambda_8_7) +
        (rMat_A_8_3 * rMPC_Lambda_8_8) +
        (rMPC_Q_3_1 * (rMPC_X_7_1 - rMPC_X_Ref_7_1)) +
        (rMPC_Q_3_2 * (rMPC_X_7_2 - rMPC_X_Ref_7_2)) +
        (rMPC_Q_3_3 * (rMPC_X_7_3 - rMPC_X_Ref_7_3)) +
        (rMPC_Q_3_4 * (rMPC_X_7_4 - rMPC_X_Ref_7_4)) +
        (rMPC_Q_3_5 * (rMPC_X_7_5 - rMPC_X_Ref_7_5)) +
        (rMPC_Q_3_6 * (rMPC_X_7_6 - rMPC_X_Ref_7_6)) +
        (rMPC_Q_3_7 * (rMPC_X_7_7 - rMPC_X_Ref_7_7)) +
        (rMPC_Q_3_8 * (rMPC_X_7_8 - rMPC_X_Ref_7_8));
rMPC_Lambda_7_4 :=
        (rMat_A_1_4 * rMPC_Lambda_8_1) +
        (rMat_A_2_4 * rMPC_Lambda_8_2) +
        (rMat_A_3_4 * rMPC_Lambda_8_3) +
        (rMat_A_4_4 * rMPC_Lambda_8_4) +
        (rMat_A_5_4 * rMPC_Lambda_8_5) +
        (rMat_A_6_4 * rMPC_Lambda_8_6) +
        (rMat_A_7_4 * rMPC_Lambda_8_7) +
        (rMat_A_8_4 * rMPC_Lambda_8_8) +
        (rMPC_Q_4_1 * (rMPC_X_7_1 - rMPC_X_Ref_7_1)) +
        (rMPC_Q_4_2 * (rMPC_X_7_2 - rMPC_X_Ref_7_2)) +
        (rMPC_Q_4_3 * (rMPC_X_7_3 - rMPC_X_Ref_7_3)) +
        (rMPC_Q_4_4 * (rMPC_X_7_4 - rMPC_X_Ref_7_4)) +
        (rMPC_Q_4_5 * (rMPC_X_7_5 - rMPC_X_Ref_7_5)) +
        (rMPC_Q_4_6 * (rMPC_X_7_6 - rMPC_X_Ref_7_6)) +
        (rMPC_Q_4_7 * (rMPC_X_7_7 - rMPC_X_Ref_7_7)) +
        (rMPC_Q_4_8 * (rMPC_X_7_8 - rMPC_X_Ref_7_8));
rMPC_Lambda_7_5 :=
        (rMat_A_1_5 * rMPC_Lambda_8_1) +
        (rMat_A_2_5 * rMPC_Lambda_8_2) +
        (rMat_A_3_5 * rMPC_Lambda_8_3) +
        (rMat_A_4_5 * rMPC_Lambda_8_4) +
        (rMat_A_5_5 * rMPC_Lambda_8_5) +
        (rMat_A_6_5 * rMPC_Lambda_8_6) +
        (rMat_A_7_5 * rMPC_Lambda_8_7) +
        (rMat_A_8_5 * rMPC_Lambda_8_8) +
        (rMPC_Q_5_1 * (rMPC_X_7_1 - rMPC_X_Ref_7_1)) +
        (rMPC_Q_5_2 * (rMPC_X_7_2 - rMPC_X_Ref_7_2)) +
        (rMPC_Q_5_3 * (rMPC_X_7_3 - rMPC_X_Ref_7_3)) +
        (rMPC_Q_5_4 * (rMPC_X_7_4 - rMPC_X_Ref_7_4)) +
        (rMPC_Q_5_5 * (rMPC_X_7_5 - rMPC_X_Ref_7_5)) +
        (rMPC_Q_5_6 * (rMPC_X_7_6 - rMPC_X_Ref_7_6)) +
        (rMPC_Q_5_7 * (rMPC_X_7_7 - rMPC_X_Ref_7_7)) +
        (rMPC_Q_5_8 * (rMPC_X_7_8 - rMPC_X_Ref_7_8));
rMPC_Lambda_7_6 :=
        (rMat_A_1_6 * rMPC_Lambda_8_1) +
        (rMat_A_2_6 * rMPC_Lambda_8_2) +
        (rMat_A_3_6 * rMPC_Lambda_8_3) +
        (rMat_A_4_6 * rMPC_Lambda_8_4) +
        (rMat_A_5_6 * rMPC_Lambda_8_5) +
        (rMat_A_6_6 * rMPC_Lambda_8_6) +
        (rMat_A_7_6 * rMPC_Lambda_8_7) +
        (rMat_A_8_6 * rMPC_Lambda_8_8) +
        (rMPC_Q_6_1 * (rMPC_X_7_1 - rMPC_X_Ref_7_1)) +
        (rMPC_Q_6_2 * (rMPC_X_7_2 - rMPC_X_Ref_7_2)) +
        (rMPC_Q_6_3 * (rMPC_X_7_3 - rMPC_X_Ref_7_3)) +
        (rMPC_Q_6_4 * (rMPC_X_7_4 - rMPC_X_Ref_7_4)) +
        (rMPC_Q_6_5 * (rMPC_X_7_5 - rMPC_X_Ref_7_5)) +
        (rMPC_Q_6_6 * (rMPC_X_7_6 - rMPC_X_Ref_7_6)) +
        (rMPC_Q_6_7 * (rMPC_X_7_7 - rMPC_X_Ref_7_7)) +
        (rMPC_Q_6_8 * (rMPC_X_7_8 - rMPC_X_Ref_7_8));
rMPC_Lambda_7_7 :=
        (rMat_A_1_7 * rMPC_Lambda_8_1) +
        (rMat_A_2_7 * rMPC_Lambda_8_2) +
        (rMat_A_3_7 * rMPC_Lambda_8_3) +
        (rMat_A_4_7 * rMPC_Lambda_8_4) +
        (rMat_A_5_7 * rMPC_Lambda_8_5) +
        (rMat_A_6_7 * rMPC_Lambda_8_6) +
        (rMat_A_7_7 * rMPC_Lambda_8_7) +
        (rMat_A_8_7 * rMPC_Lambda_8_8) +
        (rMPC_Q_7_1 * (rMPC_X_7_1 - rMPC_X_Ref_7_1)) +
        (rMPC_Q_7_2 * (rMPC_X_7_2 - rMPC_X_Ref_7_2)) +
        (rMPC_Q_7_3 * (rMPC_X_7_3 - rMPC_X_Ref_7_3)) +
        (rMPC_Q_7_4 * (rMPC_X_7_4 - rMPC_X_Ref_7_4)) +
        (rMPC_Q_7_5 * (rMPC_X_7_5 - rMPC_X_Ref_7_5)) +
        (rMPC_Q_7_6 * (rMPC_X_7_6 - rMPC_X_Ref_7_6)) +
        (rMPC_Q_7_7 * (rMPC_X_7_7 - rMPC_X_Ref_7_7)) +
        (rMPC_Q_7_8 * (rMPC_X_7_8 - rMPC_X_Ref_7_8));
rMPC_Lambda_7_8 :=
        (rMat_A_1_8 * rMPC_Lambda_8_1) +
        (rMat_A_2_8 * rMPC_Lambda_8_2) +
        (rMat_A_3_8 * rMPC_Lambda_8_3) +
        (rMat_A_4_8 * rMPC_Lambda_8_4) +
        (rMat_A_5_8 * rMPC_Lambda_8_5) +
        (rMat_A_6_8 * rMPC_Lambda_8_6) +
        (rMat_A_7_8 * rMPC_Lambda_8_7) +
        (rMat_A_8_8 * rMPC_Lambda_8_8) +
        (rMPC_Q_8_1 * (rMPC_X_7_1 - rMPC_X_Ref_7_1)) +
        (rMPC_Q_8_2 * (rMPC_X_7_2 - rMPC_X_Ref_7_2)) +
        (rMPC_Q_8_3 * (rMPC_X_7_3 - rMPC_X_Ref_7_3)) +
        (rMPC_Q_8_4 * (rMPC_X_7_4 - rMPC_X_Ref_7_4)) +
        (rMPC_Q_8_5 * (rMPC_X_7_5 - rMPC_X_Ref_7_5)) +
        (rMPC_Q_8_6 * (rMPC_X_7_6 - rMPC_X_Ref_7_6)) +
        (rMPC_Q_8_7 * (rMPC_X_7_7 - rMPC_X_Ref_7_7)) +
        (rMPC_Q_8_8 * (rMPC_X_7_8 - rMPC_X_Ref_7_8));

(* Costate at Horizon Step 6 from Adjoint at Step 7 *)
rMPC_Lambda_6_1 :=
        (rMat_A_1_1 * rMPC_Lambda_7_1) +
        (rMat_A_2_1 * rMPC_Lambda_7_2) +
        (rMat_A_3_1 * rMPC_Lambda_7_3) +
        (rMat_A_4_1 * rMPC_Lambda_7_4) +
        (rMat_A_5_1 * rMPC_Lambda_7_5) +
        (rMat_A_6_1 * rMPC_Lambda_7_6) +
        (rMat_A_7_1 * rMPC_Lambda_7_7) +
        (rMat_A_8_1 * rMPC_Lambda_7_8) +
        (rMPC_Q_1_1 * (rMPC_X_6_1 - rMPC_X_Ref_6_1)) +
        (rMPC_Q_1_2 * (rMPC_X_6_2 - rMPC_X_Ref_6_2)) +
        (rMPC_Q_1_3 * (rMPC_X_6_3 - rMPC_X_Ref_6_3)) +
        (rMPC_Q_1_4 * (rMPC_X_6_4 - rMPC_X_Ref_6_4)) +
        (rMPC_Q_1_5 * (rMPC_X_6_5 - rMPC_X_Ref_6_5)) +
        (rMPC_Q_1_6 * (rMPC_X_6_6 - rMPC_X_Ref_6_6)) +
        (rMPC_Q_1_7 * (rMPC_X_6_7 - rMPC_X_Ref_6_7)) +
        (rMPC_Q_1_8 * (rMPC_X_6_8 - rMPC_X_Ref_6_8));
rMPC_Lambda_6_2 :=
        (rMat_A_1_2 * rMPC_Lambda_7_1) +
        (rMat_A_2_2 * rMPC_Lambda_7_2) +
        (rMat_A_3_2 * rMPC_Lambda_7_3) +
        (rMat_A_4_2 * rMPC_Lambda_7_4) +
        (rMat_A_5_2 * rMPC_Lambda_7_5) +
        (rMat_A_6_2 * rMPC_Lambda_7_6) +
        (rMat_A_7_2 * rMPC_Lambda_7_7) +
        (rMat_A_8_2 * rMPC_Lambda_7_8) +
        (rMPC_Q_2_1 * (rMPC_X_6_1 - rMPC_X_Ref_6_1)) +
        (rMPC_Q_2_2 * (rMPC_X_6_2 - rMPC_X_Ref_6_2)) +
        (rMPC_Q_2_3 * (rMPC_X_6_3 - rMPC_X_Ref_6_3)) +
        (rMPC_Q_2_4 * (rMPC_X_6_4 - rMPC_X_Ref_6_4)) +
        (rMPC_Q_2_5 * (rMPC_X_6_5 - rMPC_X_Ref_6_5)) +
        (rMPC_Q_2_6 * (rMPC_X_6_6 - rMPC_X_Ref_6_6)) +
        (rMPC_Q_2_7 * (rMPC_X_6_7 - rMPC_X_Ref_6_7)) +
        (rMPC_Q_2_8 * (rMPC_X_6_8 - rMPC_X_Ref_6_8));
rMPC_Lambda_6_3 :=
        (rMat_A_1_3 * rMPC_Lambda_7_1) +
        (rMat_A_2_3 * rMPC_Lambda_7_2) +
        (rMat_A_3_3 * rMPC_Lambda_7_3) +
        (rMat_A_4_3 * rMPC_Lambda_7_4) +
        (rMat_A_5_3 * rMPC_Lambda_7_5) +
        (rMat_A_6_3 * rMPC_Lambda_7_6) +
        (rMat_A_7_3 * rMPC_Lambda_7_7) +
        (rMat_A_8_3 * rMPC_Lambda_7_8) +
        (rMPC_Q_3_1 * (rMPC_X_6_1 - rMPC_X_Ref_6_1)) +
        (rMPC_Q_3_2 * (rMPC_X_6_2 - rMPC_X_Ref_6_2)) +
        (rMPC_Q_3_3 * (rMPC_X_6_3 - rMPC_X_Ref_6_3)) +
        (rMPC_Q_3_4 * (rMPC_X_6_4 - rMPC_X_Ref_6_4)) +
        (rMPC_Q_3_5 * (rMPC_X_6_5 - rMPC_X_Ref_6_5)) +
        (rMPC_Q_3_6 * (rMPC_X_6_6 - rMPC_X_Ref_6_6)) +
        (rMPC_Q_3_7 * (rMPC_X_6_7 - rMPC_X_Ref_6_7)) +
        (rMPC_Q_3_8 * (rMPC_X_6_8 - rMPC_X_Ref_6_8));
rMPC_Lambda_6_4 :=
        (rMat_A_1_4 * rMPC_Lambda_7_1) +
        (rMat_A_2_4 * rMPC_Lambda_7_2) +
        (rMat_A_3_4 * rMPC_Lambda_7_3) +
        (rMat_A_4_4 * rMPC_Lambda_7_4) +
        (rMat_A_5_4 * rMPC_Lambda_7_5) +
        (rMat_A_6_4 * rMPC_Lambda_7_6) +
        (rMat_A_7_4 * rMPC_Lambda_7_7) +
        (rMat_A_8_4 * rMPC_Lambda_7_8) +
        (rMPC_Q_4_1 * (rMPC_X_6_1 - rMPC_X_Ref_6_1)) +
        (rMPC_Q_4_2 * (rMPC_X_6_2 - rMPC_X_Ref_6_2)) +
        (rMPC_Q_4_3 * (rMPC_X_6_3 - rMPC_X_Ref_6_3)) +
        (rMPC_Q_4_4 * (rMPC_X_6_4 - rMPC_X_Ref_6_4)) +
        (rMPC_Q_4_5 * (rMPC_X_6_5 - rMPC_X_Ref_6_5)) +
        (rMPC_Q_4_6 * (rMPC_X_6_6 - rMPC_X_Ref_6_6)) +
        (rMPC_Q_4_7 * (rMPC_X_6_7 - rMPC_X_Ref_6_7)) +
        (rMPC_Q_4_8 * (rMPC_X_6_8 - rMPC_X_Ref_6_8));
rMPC_Lambda_6_5 :=
        (rMat_A_1_5 * rMPC_Lambda_7_1) +
        (rMat_A_2_5 * rMPC_Lambda_7_2) +
        (rMat_A_3_5 * rMPC_Lambda_7_3) +
        (rMat_A_4_5 * rMPC_Lambda_7_4) +
        (rMat_A_5_5 * rMPC_Lambda_7_5) +
        (rMat_A_6_5 * rMPC_Lambda_7_6) +
        (rMat_A_7_5 * rMPC_Lambda_7_7) +
        (rMat_A_8_5 * rMPC_Lambda_7_8) +
        (rMPC_Q_5_1 * (rMPC_X_6_1 - rMPC_X_Ref_6_1)) +
        (rMPC_Q_5_2 * (rMPC_X_6_2 - rMPC_X_Ref_6_2)) +
        (rMPC_Q_5_3 * (rMPC_X_6_3 - rMPC_X_Ref_6_3)) +
        (rMPC_Q_5_4 * (rMPC_X_6_4 - rMPC_X_Ref_6_4)) +
        (rMPC_Q_5_5 * (rMPC_X_6_5 - rMPC_X_Ref_6_5)) +
        (rMPC_Q_5_6 * (rMPC_X_6_6 - rMPC_X_Ref_6_6)) +
        (rMPC_Q_5_7 * (rMPC_X_6_7 - rMPC_X_Ref_6_7)) +
        (rMPC_Q_5_8 * (rMPC_X_6_8 - rMPC_X_Ref_6_8));
rMPC_Lambda_6_6 :=
        (rMat_A_1_6 * rMPC_Lambda_7_1) +
        (rMat_A_2_6 * rMPC_Lambda_7_2) +
        (rMat_A_3_6 * rMPC_Lambda_7_3) +
        (rMat_A_4_6 * rMPC_Lambda_7_4) +
        (rMat_A_5_6 * rMPC_Lambda_7_5) +
        (rMat_A_6_6 * rMPC_Lambda_7_6) +
        (rMat_A_7_6 * rMPC_Lambda_7_7) +
        (rMat_A_8_6 * rMPC_Lambda_7_8) +
        (rMPC_Q_6_1 * (rMPC_X_6_1 - rMPC_X_Ref_6_1)) +
        (rMPC_Q_6_2 * (rMPC_X_6_2 - rMPC_X_Ref_6_2)) +
        (rMPC_Q_6_3 * (rMPC_X_6_3 - rMPC_X_Ref_6_3)) +
        (rMPC_Q_6_4 * (rMPC_X_6_4 - rMPC_X_Ref_6_4)) +
        (rMPC_Q_6_5 * (rMPC_X_6_5 - rMPC_X_Ref_6_5)) +
        (rMPC_Q_6_6 * (rMPC_X_6_6 - rMPC_X_Ref_6_6)) +
        (rMPC_Q_6_7 * (rMPC_X_6_7 - rMPC_X_Ref_6_7)) +
        (rMPC_Q_6_8 * (rMPC_X_6_8 - rMPC_X_Ref_6_8));
rMPC_Lambda_6_7 :=
        (rMat_A_1_7 * rMPC_Lambda_7_1) +
        (rMat_A_2_7 * rMPC_Lambda_7_2) +
        (rMat_A_3_7 * rMPC_Lambda_7_3) +
        (rMat_A_4_7 * rMPC_Lambda_7_4) +
        (rMat_A_5_7 * rMPC_Lambda_7_5) +
        (rMat_A_6_7 * rMPC_Lambda_7_6) +
        (rMat_A_7_7 * rMPC_Lambda_7_7) +
        (rMat_A_8_7 * rMPC_Lambda_7_8) +
        (rMPC_Q_7_1 * (rMPC_X_6_1 - rMPC_X_Ref_6_1)) +
        (rMPC_Q_7_2 * (rMPC_X_6_2 - rMPC_X_Ref_6_2)) +
        (rMPC_Q_7_3 * (rMPC_X_6_3 - rMPC_X_Ref_6_3)) +
        (rMPC_Q_7_4 * (rMPC_X_6_4 - rMPC_X_Ref_6_4)) +
        (rMPC_Q_7_5 * (rMPC_X_6_5 - rMPC_X_Ref_6_5)) +
        (rMPC_Q_7_6 * (rMPC_X_6_6 - rMPC_X_Ref_6_6)) +
        (rMPC_Q_7_7 * (rMPC_X_6_7 - rMPC_X_Ref_6_7)) +
        (rMPC_Q_7_8 * (rMPC_X_6_8 - rMPC_X_Ref_6_8));
rMPC_Lambda_6_8 :=
        (rMat_A_1_8 * rMPC_Lambda_7_1) +
        (rMat_A_2_8 * rMPC_Lambda_7_2) +
        (rMat_A_3_8 * rMPC_Lambda_7_3) +
        (rMat_A_4_8 * rMPC_Lambda_7_4) +
        (rMat_A_5_8 * rMPC_Lambda_7_5) +
        (rMat_A_6_8 * rMPC_Lambda_7_6) +
        (rMat_A_7_8 * rMPC_Lambda_7_7) +
        (rMat_A_8_8 * rMPC_Lambda_7_8) +
        (rMPC_Q_8_1 * (rMPC_X_6_1 - rMPC_X_Ref_6_1)) +
        (rMPC_Q_8_2 * (rMPC_X_6_2 - rMPC_X_Ref_6_2)) +
        (rMPC_Q_8_3 * (rMPC_X_6_3 - rMPC_X_Ref_6_3)) +
        (rMPC_Q_8_4 * (rMPC_X_6_4 - rMPC_X_Ref_6_4)) +
        (rMPC_Q_8_5 * (rMPC_X_6_5 - rMPC_X_Ref_6_5)) +
        (rMPC_Q_8_6 * (rMPC_X_6_6 - rMPC_X_Ref_6_6)) +
        (rMPC_Q_8_7 * (rMPC_X_6_7 - rMPC_X_Ref_6_7)) +
        (rMPC_Q_8_8 * (rMPC_X_6_8 - rMPC_X_Ref_6_8));

(* Costate at Horizon Step 5 from Adjoint at Step 6 *)
rMPC_Lambda_5_1 :=
        (rMat_A_1_1 * rMPC_Lambda_6_1) +
        (rMat_A_2_1 * rMPC_Lambda_6_2) +
        (rMat_A_3_1 * rMPC_Lambda_6_3) +
        (rMat_A_4_1 * rMPC_Lambda_6_4) +
        (rMat_A_5_1 * rMPC_Lambda_6_5) +
        (rMat_A_6_1 * rMPC_Lambda_6_6) +
        (rMat_A_7_1 * rMPC_Lambda_6_7) +
        (rMat_A_8_1 * rMPC_Lambda_6_8) +
        (rMPC_Q_1_1 * (rMPC_X_5_1 - rMPC_X_Ref_5_1)) +
        (rMPC_Q_1_2 * (rMPC_X_5_2 - rMPC_X_Ref_5_2)) +
        (rMPC_Q_1_3 * (rMPC_X_5_3 - rMPC_X_Ref_5_3)) +
        (rMPC_Q_1_4 * (rMPC_X_5_4 - rMPC_X_Ref_5_4)) +
        (rMPC_Q_1_5 * (rMPC_X_5_5 - rMPC_X_Ref_5_5)) +
        (rMPC_Q_1_6 * (rMPC_X_5_6 - rMPC_X_Ref_5_6)) +
        (rMPC_Q_1_7 * (rMPC_X_5_7 - rMPC_X_Ref_5_7)) +
        (rMPC_Q_1_8 * (rMPC_X_5_8 - rMPC_X_Ref_5_8));
rMPC_Lambda_5_2 :=
        (rMat_A_1_2 * rMPC_Lambda_6_1) +
        (rMat_A_2_2 * rMPC_Lambda_6_2) +
        (rMat_A_3_2 * rMPC_Lambda_6_3) +
        (rMat_A_4_2 * rMPC_Lambda_6_4) +
        (rMat_A_5_2 * rMPC_Lambda_6_5) +
        (rMat_A_6_2 * rMPC_Lambda_6_6) +
        (rMat_A_7_2 * rMPC_Lambda_6_7) +
        (rMat_A_8_2 * rMPC_Lambda_6_8) +
        (rMPC_Q_2_1 * (rMPC_X_5_1 - rMPC_X_Ref_5_1)) +
        (rMPC_Q_2_2 * (rMPC_X_5_2 - rMPC_X_Ref_5_2)) +
        (rMPC_Q_2_3 * (rMPC_X_5_3 - rMPC_X_Ref_5_3)) +
        (rMPC_Q_2_4 * (rMPC_X_5_4 - rMPC_X_Ref_5_4)) +
        (rMPC_Q_2_5 * (rMPC_X_5_5 - rMPC_X_Ref_5_5)) +
        (rMPC_Q_2_6 * (rMPC_X_5_6 - rMPC_X_Ref_5_6)) +
        (rMPC_Q_2_7 * (rMPC_X_5_7 - rMPC_X_Ref_5_7)) +
        (rMPC_Q_2_8 * (rMPC_X_5_8 - rMPC_X_Ref_5_8));
rMPC_Lambda_5_3 :=
        (rMat_A_1_3 * rMPC_Lambda_6_1) +
        (rMat_A_2_3 * rMPC_Lambda_6_2) +
        (rMat_A_3_3 * rMPC_Lambda_6_3) +
        (rMat_A_4_3 * rMPC_Lambda_6_4) +
        (rMat_A_5_3 * rMPC_Lambda_6_5) +
        (rMat_A_6_3 * rMPC_Lambda_6_6) +
        (rMat_A_7_3 * rMPC_Lambda_6_7) +
        (rMat_A_8_3 * rMPC_Lambda_6_8) +
        (rMPC_Q_3_1 * (rMPC_X_5_1 - rMPC_X_Ref_5_1)) +
        (rMPC_Q_3_2 * (rMPC_X_5_2 - rMPC_X_Ref_5_2)) +
        (rMPC_Q_3_3 * (rMPC_X_5_3 - rMPC_X_Ref_5_3)) +
        (rMPC_Q_3_4 * (rMPC_X_5_4 - rMPC_X_Ref_5_4)) +
        (rMPC_Q_3_5 * (rMPC_X_5_5 - rMPC_X_Ref_5_5)) +
        (rMPC_Q_3_6 * (rMPC_X_5_6 - rMPC_X_Ref_5_6)) +
        (rMPC_Q_3_7 * (rMPC_X_5_7 - rMPC_X_Ref_5_7)) +
        (rMPC_Q_3_8 * (rMPC_X_5_8 - rMPC_X_Ref_5_8));
rMPC_Lambda_5_4 :=
        (rMat_A_1_4 * rMPC_Lambda_6_1) +
        (rMat_A_2_4 * rMPC_Lambda_6_2) +
        (rMat_A_3_4 * rMPC_Lambda_6_3) +
        (rMat_A_4_4 * rMPC_Lambda_6_4) +
        (rMat_A_5_4 * rMPC_Lambda_6_5) +
        (rMat_A_6_4 * rMPC_Lambda_6_6) +
        (rMat_A_7_4 * rMPC_Lambda_6_7) +
        (rMat_A_8_4 * rMPC_Lambda_6_8) +
        (rMPC_Q_4_1 * (rMPC_X_5_1 - rMPC_X_Ref_5_1)) +
        (rMPC_Q_4_2 * (rMPC_X_5_2 - rMPC_X_Ref_5_2)) +
        (rMPC_Q_4_3 * (rMPC_X_5_3 - rMPC_X_Ref_5_3)) +
        (rMPC_Q_4_4 * (rMPC_X_5_4 - rMPC_X_Ref_5_4)) +
        (rMPC_Q_4_5 * (rMPC_X_5_5 - rMPC_X_Ref_5_5)) +
        (rMPC_Q_4_6 * (rMPC_X_5_6 - rMPC_X_Ref_5_6)) +
        (rMPC_Q_4_7 * (rMPC_X_5_7 - rMPC_X_Ref_5_7)) +
        (rMPC_Q_4_8 * (rMPC_X_5_8 - rMPC_X_Ref_5_8));
rMPC_Lambda_5_5 :=
        (rMat_A_1_5 * rMPC_Lambda_6_1) +
        (rMat_A_2_5 * rMPC_Lambda_6_2) +
        (rMat_A_3_5 * rMPC_Lambda_6_3) +
        (rMat_A_4_5 * rMPC_Lambda_6_4) +
        (rMat_A_5_5 * rMPC_Lambda_6_5) +
        (rMat_A_6_5 * rMPC_Lambda_6_6) +
        (rMat_A_7_5 * rMPC_Lambda_6_7) +
        (rMat_A_8_5 * rMPC_Lambda_6_8) +
        (rMPC_Q_5_1 * (rMPC_X_5_1 - rMPC_X_Ref_5_1)) +
        (rMPC_Q_5_2 * (rMPC_X_5_2 - rMPC_X_Ref_5_2)) +
        (rMPC_Q_5_3 * (rMPC_X_5_3 - rMPC_X_Ref_5_3)) +
        (rMPC_Q_5_4 * (rMPC_X_5_4 - rMPC_X_Ref_5_4)) +
        (rMPC_Q_5_5 * (rMPC_X_5_5 - rMPC_X_Ref_5_5)) +
        (rMPC_Q_5_6 * (rMPC_X_5_6 - rMPC_X_Ref_5_6)) +
        (rMPC_Q_5_7 * (rMPC_X_5_7 - rMPC_X_Ref_5_7)) +
        (rMPC_Q_5_8 * (rMPC_X_5_8 - rMPC_X_Ref_5_8));
rMPC_Lambda_5_6 :=
        (rMat_A_1_6 * rMPC_Lambda_6_1) +
        (rMat_A_2_6 * rMPC_Lambda_6_2) +
        (rMat_A_3_6 * rMPC_Lambda_6_3) +
        (rMat_A_4_6 * rMPC_Lambda_6_4) +
        (rMat_A_5_6 * rMPC_Lambda_6_5) +
        (rMat_A_6_6 * rMPC_Lambda_6_6) +
        (rMat_A_7_6 * rMPC_Lambda_6_7) +
        (rMat_A_8_6 * rMPC_Lambda_6_8) +
        (rMPC_Q_6_1 * (rMPC_X_5_1 - rMPC_X_Ref_5_1)) +
        (rMPC_Q_6_2 * (rMPC_X_5_2 - rMPC_X_Ref_5_2)) +
        (rMPC_Q_6_3 * (rMPC_X_5_3 - rMPC_X_Ref_5_3)) +
        (rMPC_Q_6_4 * (rMPC_X_5_4 - rMPC_X_Ref_5_4)) +
        (rMPC_Q_6_5 * (rMPC_X_5_5 - rMPC_X_Ref_5_5)) +
        (rMPC_Q_6_6 * (rMPC_X_5_6 - rMPC_X_Ref_5_6)) +
        (rMPC_Q_6_7 * (rMPC_X_5_7 - rMPC_X_Ref_5_7)) +
        (rMPC_Q_6_8 * (rMPC_X_5_8 - rMPC_X_Ref_5_8));
rMPC_Lambda_5_7 :=
        (rMat_A_1_7 * rMPC_Lambda_6_1) +
        (rMat_A_2_7 * rMPC_Lambda_6_2) +
        (rMat_A_3_7 * rMPC_Lambda_6_3) +
        (rMat_A_4_7 * rMPC_Lambda_6_4) +
        (rMat_A_5_7 * rMPC_Lambda_6_5) +
        (rMat_A_6_7 * rMPC_Lambda_6_6) +
        (rMat_A_7_7 * rMPC_Lambda_6_7) +
        (rMat_A_8_7 * rMPC_Lambda_6_8) +
        (rMPC_Q_7_1 * (rMPC_X_5_1 - rMPC_X_Ref_5_1)) +
        (rMPC_Q_7_2 * (rMPC_X_5_2 - rMPC_X_Ref_5_2)) +
        (rMPC_Q_7_3 * (rMPC_X_5_3 - rMPC_X_Ref_5_3)) +
        (rMPC_Q_7_4 * (rMPC_X_5_4 - rMPC_X_Ref_5_4)) +
        (rMPC_Q_7_5 * (rMPC_X_5_5 - rMPC_X_Ref_5_5)) +
        (rMPC_Q_7_6 * (rMPC_X_5_6 - rMPC_X_Ref_5_6)) +
        (rMPC_Q_7_7 * (rMPC_X_5_7 - rMPC_X_Ref_5_7)) +
        (rMPC_Q_7_8 * (rMPC_X_5_8 - rMPC_X_Ref_5_8));
rMPC_Lambda_5_8 :=
        (rMat_A_1_8 * rMPC_Lambda_6_1) +
        (rMat_A_2_8 * rMPC_Lambda_6_2) +
        (rMat_A_3_8 * rMPC_Lambda_6_3) +
        (rMat_A_4_8 * rMPC_Lambda_6_4) +
        (rMat_A_5_8 * rMPC_Lambda_6_5) +
        (rMat_A_6_8 * rMPC_Lambda_6_6) +
        (rMat_A_7_8 * rMPC_Lambda_6_7) +
        (rMat_A_8_8 * rMPC_Lambda_6_8) +
        (rMPC_Q_8_1 * (rMPC_X_5_1 - rMPC_X_Ref_5_1)) +
        (rMPC_Q_8_2 * (rMPC_X_5_2 - rMPC_X_Ref_5_2)) +
        (rMPC_Q_8_3 * (rMPC_X_5_3 - rMPC_X_Ref_5_3)) +
        (rMPC_Q_8_4 * (rMPC_X_5_4 - rMPC_X_Ref_5_4)) +
        (rMPC_Q_8_5 * (rMPC_X_5_5 - rMPC_X_Ref_5_5)) +
        (rMPC_Q_8_6 * (rMPC_X_5_6 - rMPC_X_Ref_5_6)) +
        (rMPC_Q_8_7 * (rMPC_X_5_7 - rMPC_X_Ref_5_7)) +
        (rMPC_Q_8_8 * (rMPC_X_5_8 - rMPC_X_Ref_5_8));

(* Costate at Horizon Step 4 from Adjoint at Step 5 *)
rMPC_Lambda_4_1 :=
        (rMat_A_1_1 * rMPC_Lambda_5_1) +
        (rMat_A_2_1 * rMPC_Lambda_5_2) +
        (rMat_A_3_1 * rMPC_Lambda_5_3) +
        (rMat_A_4_1 * rMPC_Lambda_5_4) +
        (rMat_A_5_1 * rMPC_Lambda_5_5) +
        (rMat_A_6_1 * rMPC_Lambda_5_6) +
        (rMat_A_7_1 * rMPC_Lambda_5_7) +
        (rMat_A_8_1 * rMPC_Lambda_5_8) +
        (rMPC_Q_1_1 * (rMPC_X_4_1 - rMPC_X_Ref_4_1)) +
        (rMPC_Q_1_2 * (rMPC_X_4_2 - rMPC_X_Ref_4_2)) +
        (rMPC_Q_1_3 * (rMPC_X_4_3 - rMPC_X_Ref_4_3)) +
        (rMPC_Q_1_4 * (rMPC_X_4_4 - rMPC_X_Ref_4_4)) +
        (rMPC_Q_1_5 * (rMPC_X_4_5 - rMPC_X_Ref_4_5)) +
        (rMPC_Q_1_6 * (rMPC_X_4_6 - rMPC_X_Ref_4_6)) +
        (rMPC_Q_1_7 * (rMPC_X_4_7 - rMPC_X_Ref_4_7)) +
        (rMPC_Q_1_8 * (rMPC_X_4_8 - rMPC_X_Ref_4_8));
rMPC_Lambda_4_2 :=
        (rMat_A_1_2 * rMPC_Lambda_5_1) +
        (rMat_A_2_2 * rMPC_Lambda_5_2) +
        (rMat_A_3_2 * rMPC_Lambda_5_3) +
        (rMat_A_4_2 * rMPC_Lambda_5_4) +
        (rMat_A_5_2 * rMPC_Lambda_5_5) +
        (rMat_A_6_2 * rMPC_Lambda_5_6) +
        (rMat_A_7_2 * rMPC_Lambda_5_7) +
        (rMat_A_8_2 * rMPC_Lambda_5_8) +
        (rMPC_Q_2_1 * (rMPC_X_4_1 - rMPC_X_Ref_4_1)) +
        (rMPC_Q_2_2 * (rMPC_X_4_2 - rMPC_X_Ref_4_2)) +
        (rMPC_Q_2_3 * (rMPC_X_4_3 - rMPC_X_Ref_4_3)) +
        (rMPC_Q_2_4 * (rMPC_X_4_4 - rMPC_X_Ref_4_4)) +
        (rMPC_Q_2_5 * (rMPC_X_4_5 - rMPC_X_Ref_4_5)) +
        (rMPC_Q_2_6 * (rMPC_X_4_6 - rMPC_X_Ref_4_6)) +
        (rMPC_Q_2_7 * (rMPC_X_4_7 - rMPC_X_Ref_4_7)) +
        (rMPC_Q_2_8 * (rMPC_X_4_8 - rMPC_X_Ref_4_8));
rMPC_Lambda_4_3 :=
        (rMat_A_1_3 * rMPC_Lambda_5_1) +
        (rMat_A_2_3 * rMPC_Lambda_5_2) +
        (rMat_A_3_3 * rMPC_Lambda_5_3) +
        (rMat_A_4_3 * rMPC_Lambda_5_4) +
        (rMat_A_5_3 * rMPC_Lambda_5_5) +
        (rMat_A_6_3 * rMPC_Lambda_5_6) +
        (rMat_A_7_3 * rMPC_Lambda_5_7) +
        (rMat_A_8_3 * rMPC_Lambda_5_8) +
        (rMPC_Q_3_1 * (rMPC_X_4_1 - rMPC_X_Ref_4_1)) +
        (rMPC_Q_3_2 * (rMPC_X_4_2 - rMPC_X_Ref_4_2)) +
        (rMPC_Q_3_3 * (rMPC_X_4_3 - rMPC_X_Ref_4_3)) +
        (rMPC_Q_3_4 * (rMPC_X_4_4 - rMPC_X_Ref_4_4)) +
        (rMPC_Q_3_5 * (rMPC_X_4_5 - rMPC_X_Ref_4_5)) +
        (rMPC_Q_3_6 * (rMPC_X_4_6 - rMPC_X_Ref_4_6)) +
        (rMPC_Q_3_7 * (rMPC_X_4_7 - rMPC_X_Ref_4_7)) +
        (rMPC_Q_3_8 * (rMPC_X_4_8 - rMPC_X_Ref_4_8));
rMPC_Lambda_4_4 :=
        (rMat_A_1_4 * rMPC_Lambda_5_1) +
        (rMat_A_2_4 * rMPC_Lambda_5_2) +
        (rMat_A_3_4 * rMPC_Lambda_5_3) +
        (rMat_A_4_4 * rMPC_Lambda_5_4) +
        (rMat_A_5_4 * rMPC_Lambda_5_5) +
        (rMat_A_6_4 * rMPC_Lambda_5_6) +
        (rMat_A_7_4 * rMPC_Lambda_5_7) +
        (rMat_A_8_4 * rMPC_Lambda_5_8) +
        (rMPC_Q_4_1 * (rMPC_X_4_1 - rMPC_X_Ref_4_1)) +
        (rMPC_Q_4_2 * (rMPC_X_4_2 - rMPC_X_Ref_4_2)) +
        (rMPC_Q_4_3 * (rMPC_X_4_3 - rMPC_X_Ref_4_3)) +
        (rMPC_Q_4_4 * (rMPC_X_4_4 - rMPC_X_Ref_4_4)) +
        (rMPC_Q_4_5 * (rMPC_X_4_5 - rMPC_X_Ref_4_5)) +
        (rMPC_Q_4_6 * (rMPC_X_4_6 - rMPC_X_Ref_4_6)) +
        (rMPC_Q_4_7 * (rMPC_X_4_7 - rMPC_X_Ref_4_7)) +
        (rMPC_Q_4_8 * (rMPC_X_4_8 - rMPC_X_Ref_4_8));
rMPC_Lambda_4_5 :=
        (rMat_A_1_5 * rMPC_Lambda_5_1) +
        (rMat_A_2_5 * rMPC_Lambda_5_2) +
        (rMat_A_3_5 * rMPC_Lambda_5_3) +
        (rMat_A_4_5 * rMPC_Lambda_5_4) +
        (rMat_A_5_5 * rMPC_Lambda_5_5) +
        (rMat_A_6_5 * rMPC_Lambda_5_6) +
        (rMat_A_7_5 * rMPC_Lambda_5_7) +
        (rMat_A_8_5 * rMPC_Lambda_5_8) +
        (rMPC_Q_5_1 * (rMPC_X_4_1 - rMPC_X_Ref_4_1)) +
        (rMPC_Q_5_2 * (rMPC_X_4_2 - rMPC_X_Ref_4_2)) +
        (rMPC_Q_5_3 * (rMPC_X_4_3 - rMPC_X_Ref_4_3)) +
        (rMPC_Q_5_4 * (rMPC_X_4_4 - rMPC_X_Ref_4_4)) +
        (rMPC_Q_5_5 * (rMPC_X_4_5 - rMPC_X_Ref_4_5)) +
        (rMPC_Q_5_6 * (rMPC_X_4_6 - rMPC_X_Ref_4_6)) +
        (rMPC_Q_5_7 * (rMPC_X_4_7 - rMPC_X_Ref_4_7)) +
        (rMPC_Q_5_8 * (rMPC_X_4_8 - rMPC_X_Ref_4_8));
rMPC_Lambda_4_6 :=
        (rMat_A_1_6 * rMPC_Lambda_5_1) +
        (rMat_A_2_6 * rMPC_Lambda_5_2) +
        (rMat_A_3_6 * rMPC_Lambda_5_3) +
        (rMat_A_4_6 * rMPC_Lambda_5_4) +
        (rMat_A_5_6 * rMPC_Lambda_5_5) +
        (rMat_A_6_6 * rMPC_Lambda_5_6) +
        (rMat_A_7_6 * rMPC_Lambda_5_7) +
        (rMat_A_8_6 * rMPC_Lambda_5_8) +
        (rMPC_Q_6_1 * (rMPC_X_4_1 - rMPC_X_Ref_4_1)) +
        (rMPC_Q_6_2 * (rMPC_X_4_2 - rMPC_X_Ref_4_2)) +
        (rMPC_Q_6_3 * (rMPC_X_4_3 - rMPC_X_Ref_4_3)) +
        (rMPC_Q_6_4 * (rMPC_X_4_4 - rMPC_X_Ref_4_4)) +
        (rMPC_Q_6_5 * (rMPC_X_4_5 - rMPC_X_Ref_4_5)) +
        (rMPC_Q_6_6 * (rMPC_X_4_6 - rMPC_X_Ref_4_6)) +
        (rMPC_Q_6_7 * (rMPC_X_4_7 - rMPC_X_Ref_4_7)) +
        (rMPC_Q_6_8 * (rMPC_X_4_8 - rMPC_X_Ref_4_8));
rMPC_Lambda_4_7 :=
        (rMat_A_1_7 * rMPC_Lambda_5_1) +
        (rMat_A_2_7 * rMPC_Lambda_5_2) +
        (rMat_A_3_7 * rMPC_Lambda_5_3) +
        (rMat_A_4_7 * rMPC_Lambda_5_4) +
        (rMat_A_5_7 * rMPC_Lambda_5_5) +
        (rMat_A_6_7 * rMPC_Lambda_5_6) +
        (rMat_A_7_7 * rMPC_Lambda_5_7) +
        (rMat_A_8_7 * rMPC_Lambda_5_8) +
        (rMPC_Q_7_1 * (rMPC_X_4_1 - rMPC_X_Ref_4_1)) +
        (rMPC_Q_7_2 * (rMPC_X_4_2 - rMPC_X_Ref_4_2)) +
        (rMPC_Q_7_3 * (rMPC_X_4_3 - rMPC_X_Ref_4_3)) +
        (rMPC_Q_7_4 * (rMPC_X_4_4 - rMPC_X_Ref_4_4)) +
        (rMPC_Q_7_5 * (rMPC_X_4_5 - rMPC_X_Ref_4_5)) +
        (rMPC_Q_7_6 * (rMPC_X_4_6 - rMPC_X_Ref_4_6)) +
        (rMPC_Q_7_7 * (rMPC_X_4_7 - rMPC_X_Ref_4_7)) +
        (rMPC_Q_7_8 * (rMPC_X_4_8 - rMPC_X_Ref_4_8));
rMPC_Lambda_4_8 :=
        (rMat_A_1_8 * rMPC_Lambda_5_1) +
        (rMat_A_2_8 * rMPC_Lambda_5_2) +
        (rMat_A_3_8 * rMPC_Lambda_5_3) +
        (rMat_A_4_8 * rMPC_Lambda_5_4) +
        (rMat_A_5_8 * rMPC_Lambda_5_5) +
        (rMat_A_6_8 * rMPC_Lambda_5_6) +
        (rMat_A_7_8 * rMPC_Lambda_5_7) +
        (rMat_A_8_8 * rMPC_Lambda_5_8) +
        (rMPC_Q_8_1 * (rMPC_X_4_1 - rMPC_X_Ref_4_1)) +
        (rMPC_Q_8_2 * (rMPC_X_4_2 - rMPC_X_Ref_4_2)) +
        (rMPC_Q_8_3 * (rMPC_X_4_3 - rMPC_X_Ref_4_3)) +
        (rMPC_Q_8_4 * (rMPC_X_4_4 - rMPC_X_Ref_4_4)) +
        (rMPC_Q_8_5 * (rMPC_X_4_5 - rMPC_X_Ref_4_5)) +
        (rMPC_Q_8_6 * (rMPC_X_4_6 - rMPC_X_Ref_4_6)) +
        (rMPC_Q_8_7 * (rMPC_X_4_7 - rMPC_X_Ref_4_7)) +
        (rMPC_Q_8_8 * (rMPC_X_4_8 - rMPC_X_Ref_4_8));

(* Costate at Horizon Step 3 from Adjoint at Step 4 *)
rMPC_Lambda_3_1 :=
        (rMat_A_1_1 * rMPC_Lambda_4_1) +
        (rMat_A_2_1 * rMPC_Lambda_4_2) +
        (rMat_A_3_1 * rMPC_Lambda_4_3) +
        (rMat_A_4_1 * rMPC_Lambda_4_4) +
        (rMat_A_5_1 * rMPC_Lambda_4_5) +
        (rMat_A_6_1 * rMPC_Lambda_4_6) +
        (rMat_A_7_1 * rMPC_Lambda_4_7) +
        (rMat_A_8_1 * rMPC_Lambda_4_8) +
        (rMPC_Q_1_1 * (rMPC_X_3_1 - rMPC_X_Ref_3_1)) +
        (rMPC_Q_1_2 * (rMPC_X_3_2 - rMPC_X_Ref_3_2)) +
        (rMPC_Q_1_3 * (rMPC_X_3_3 - rMPC_X_Ref_3_3)) +
        (rMPC_Q_1_4 * (rMPC_X_3_4 - rMPC_X_Ref_3_4)) +
        (rMPC_Q_1_5 * (rMPC_X_3_5 - rMPC_X_Ref_3_5)) +
        (rMPC_Q_1_6 * (rMPC_X_3_6 - rMPC_X_Ref_3_6)) +
        (rMPC_Q_1_7 * (rMPC_X_3_7 - rMPC_X_Ref_3_7)) +
        (rMPC_Q_1_8 * (rMPC_X_3_8 - rMPC_X_Ref_3_8));
rMPC_Lambda_3_2 :=
        (rMat_A_1_2 * rMPC_Lambda_4_1) +
        (rMat_A_2_2 * rMPC_Lambda_4_2) +
        (rMat_A_3_2 * rMPC_Lambda_4_3) +
        (rMat_A_4_2 * rMPC_Lambda_4_4) +
        (rMat_A_5_2 * rMPC_Lambda_4_5) +
        (rMat_A_6_2 * rMPC_Lambda_4_6) +
        (rMat_A_7_2 * rMPC_Lambda_4_7) +
        (rMat_A_8_2 * rMPC_Lambda_4_8) +
        (rMPC_Q_2_1 * (rMPC_X_3_1 - rMPC_X_Ref_3_1)) +
        (rMPC_Q_2_2 * (rMPC_X_3_2 - rMPC_X_Ref_3_2)) +
        (rMPC_Q_2_3 * (rMPC_X_3_3 - rMPC_X_Ref_3_3)) +
        (rMPC_Q_2_4 * (rMPC_X_3_4 - rMPC_X_Ref_3_4)) +
        (rMPC_Q_2_5 * (rMPC_X_3_5 - rMPC_X_Ref_3_5)) +
        (rMPC_Q_2_6 * (rMPC_X_3_6 - rMPC_X_Ref_3_6)) +
        (rMPC_Q_2_7 * (rMPC_X_3_7 - rMPC_X_Ref_3_7)) +
        (rMPC_Q_2_8 * (rMPC_X_3_8 - rMPC_X_Ref_3_8));
rMPC_Lambda_3_3 :=
        (rMat_A_1_3 * rMPC_Lambda_4_1) +
        (rMat_A_2_3 * rMPC_Lambda_4_2) +
        (rMat_A_3_3 * rMPC_Lambda_4_3) +
        (rMat_A_4_3 * rMPC_Lambda_4_4) +
        (rMat_A_5_3 * rMPC_Lambda_4_5) +
        (rMat_A_6_3 * rMPC_Lambda_4_6) +
        (rMat_A_7_3 * rMPC_Lambda_4_7) +
        (rMat_A_8_3 * rMPC_Lambda_4_8) +
        (rMPC_Q_3_1 * (rMPC_X_3_1 - rMPC_X_Ref_3_1)) +
        (rMPC_Q_3_2 * (rMPC_X_3_2 - rMPC_X_Ref_3_2)) +
        (rMPC_Q_3_3 * (rMPC_X_3_3 - rMPC_X_Ref_3_3)) +
        (rMPC_Q_3_4 * (rMPC_X_3_4 - rMPC_X_Ref_3_4)) +
        (rMPC_Q_3_5 * (rMPC_X_3_5 - rMPC_X_Ref_3_5)) +
        (rMPC_Q_3_6 * (rMPC_X_3_6 - rMPC_X_Ref_3_6)) +
        (rMPC_Q_3_7 * (rMPC_X_3_7 - rMPC_X_Ref_3_7)) +
        (rMPC_Q_3_8 * (rMPC_X_3_8 - rMPC_X_Ref_3_8));
rMPC_Lambda_3_4 :=
        (rMat_A_1_4 * rMPC_Lambda_4_1) +
        (rMat_A_2_4 * rMPC_Lambda_4_2) +
        (rMat_A_3_4 * rMPC_Lambda_4_3) +
        (rMat_A_4_4 * rMPC_Lambda_4_4) +
        (rMat_A_5_4 * rMPC_Lambda_4_5) +
        (rMat_A_6_4 * rMPC_Lambda_4_6) +
        (rMat_A_7_4 * rMPC_Lambda_4_7) +
        (rMat_A_8_4 * rMPC_Lambda_4_8) +
        (rMPC_Q_4_1 * (rMPC_X_3_1 - rMPC_X_Ref_3_1)) +
        (rMPC_Q_4_2 * (rMPC_X_3_2 - rMPC_X_Ref_3_2)) +
        (rMPC_Q_4_3 * (rMPC_X_3_3 - rMPC_X_Ref_3_3)) +
        (rMPC_Q_4_4 * (rMPC_X_3_4 - rMPC_X_Ref_3_4)) +
        (rMPC_Q_4_5 * (rMPC_X_3_5 - rMPC_X_Ref_3_5)) +
        (rMPC_Q_4_6 * (rMPC_X_3_6 - rMPC_X_Ref_3_6)) +
        (rMPC_Q_4_7 * (rMPC_X_3_7 - rMPC_X_Ref_3_7)) +
        (rMPC_Q_4_8 * (rMPC_X_3_8 - rMPC_X_Ref_3_8));
rMPC_Lambda_3_5 :=
        (rMat_A_1_5 * rMPC_Lambda_4_1) +
        (rMat_A_2_5 * rMPC_Lambda_4_2) +
        (rMat_A_3_5 * rMPC_Lambda_4_3) +
        (rMat_A_4_5 * rMPC_Lambda_4_4) +
        (rMat_A_5_5 * rMPC_Lambda_4_5) +
        (rMat_A_6_5 * rMPC_Lambda_4_6) +
        (rMat_A_7_5 * rMPC_Lambda_4_7) +
        (rMat_A_8_5 * rMPC_Lambda_4_8) +
        (rMPC_Q_5_1 * (rMPC_X_3_1 - rMPC_X_Ref_3_1)) +
        (rMPC_Q_5_2 * (rMPC_X_3_2 - rMPC_X_Ref_3_2)) +
        (rMPC_Q_5_3 * (rMPC_X_3_3 - rMPC_X_Ref_3_3)) +
        (rMPC_Q_5_4 * (rMPC_X_3_4 - rMPC_X_Ref_3_4)) +
        (rMPC_Q_5_5 * (rMPC_X_3_5 - rMPC_X_Ref_3_5)) +
        (rMPC_Q_5_6 * (rMPC_X_3_6 - rMPC_X_Ref_3_6)) +
        (rMPC_Q_5_7 * (rMPC_X_3_7 - rMPC_X_Ref_3_7)) +
        (rMPC_Q_5_8 * (rMPC_X_3_8 - rMPC_X_Ref_3_8));
rMPC_Lambda_3_6 :=
        (rMat_A_1_6 * rMPC_Lambda_4_1) +
        (rMat_A_2_6 * rMPC_Lambda_4_2) +
        (rMat_A_3_6 * rMPC_Lambda_4_3) +
        (rMat_A_4_6 * rMPC_Lambda_4_4) +
        (rMat_A_5_6 * rMPC_Lambda_4_5) +
        (rMat_A_6_6 * rMPC_Lambda_4_6) +
        (rMat_A_7_6 * rMPC_Lambda_4_7) +
        (rMat_A_8_6 * rMPC_Lambda_4_8) +
        (rMPC_Q_6_1 * (rMPC_X_3_1 - rMPC_X_Ref_3_1)) +
        (rMPC_Q_6_2 * (rMPC_X_3_2 - rMPC_X_Ref_3_2)) +
        (rMPC_Q_6_3 * (rMPC_X_3_3 - rMPC_X_Ref_3_3)) +
        (rMPC_Q_6_4 * (rMPC_X_3_4 - rMPC_X_Ref_3_4)) +
        (rMPC_Q_6_5 * (rMPC_X_3_5 - rMPC_X_Ref_3_5)) +
        (rMPC_Q_6_6 * (rMPC_X_3_6 - rMPC_X_Ref_3_6)) +
        (rMPC_Q_6_7 * (rMPC_X_3_7 - rMPC_X_Ref_3_7)) +
        (rMPC_Q_6_8 * (rMPC_X_3_8 - rMPC_X_Ref_3_8));
rMPC_Lambda_3_7 :=
        (rMat_A_1_7 * rMPC_Lambda_4_1) +
        (rMat_A_2_7 * rMPC_Lambda_4_2) +
        (rMat_A_3_7 * rMPC_Lambda_4_3) +
        (rMat_A_4_7 * rMPC_Lambda_4_4) +
        (rMat_A_5_7 * rMPC_Lambda_4_5) +
        (rMat_A_6_7 * rMPC_Lambda_4_6) +
        (rMat_A_7_7 * rMPC_Lambda_4_7) +
        (rMat_A_8_7 * rMPC_Lambda_4_8) +
        (rMPC_Q_7_1 * (rMPC_X_3_1 - rMPC_X_Ref_3_1)) +
        (rMPC_Q_7_2 * (rMPC_X_3_2 - rMPC_X_Ref_3_2)) +
        (rMPC_Q_7_3 * (rMPC_X_3_3 - rMPC_X_Ref_3_3)) +
        (rMPC_Q_7_4 * (rMPC_X_3_4 - rMPC_X_Ref_3_4)) +
        (rMPC_Q_7_5 * (rMPC_X_3_5 - rMPC_X_Ref_3_5)) +
        (rMPC_Q_7_6 * (rMPC_X_3_6 - rMPC_X_Ref_3_6)) +
        (rMPC_Q_7_7 * (rMPC_X_3_7 - rMPC_X_Ref_3_7)) +
        (rMPC_Q_7_8 * (rMPC_X_3_8 - rMPC_X_Ref_3_8));
rMPC_Lambda_3_8 :=
        (rMat_A_1_8 * rMPC_Lambda_4_1) +
        (rMat_A_2_8 * rMPC_Lambda_4_2) +
        (rMat_A_3_8 * rMPC_Lambda_4_3) +
        (rMat_A_4_8 * rMPC_Lambda_4_4) +
        (rMat_A_5_8 * rMPC_Lambda_4_5) +
        (rMat_A_6_8 * rMPC_Lambda_4_6) +
        (rMat_A_7_8 * rMPC_Lambda_4_7) +
        (rMat_A_8_8 * rMPC_Lambda_4_8) +
        (rMPC_Q_8_1 * (rMPC_X_3_1 - rMPC_X_Ref_3_1)) +
        (rMPC_Q_8_2 * (rMPC_X_3_2 - rMPC_X_Ref_3_2)) +
        (rMPC_Q_8_3 * (rMPC_X_3_3 - rMPC_X_Ref_3_3)) +
        (rMPC_Q_8_4 * (rMPC_X_3_4 - rMPC_X_Ref_3_4)) +
        (rMPC_Q_8_5 * (rMPC_X_3_5 - rMPC_X_Ref_3_5)) +
        (rMPC_Q_8_6 * (rMPC_X_3_6 - rMPC_X_Ref_3_6)) +
        (rMPC_Q_8_7 * (rMPC_X_3_7 - rMPC_X_Ref_3_7)) +
        (rMPC_Q_8_8 * (rMPC_X_3_8 - rMPC_X_Ref_3_8));

(* Costate at Horizon Step 2 from Adjoint at Step 3 *)
rMPC_Lambda_2_1 :=
        (rMat_A_1_1 * rMPC_Lambda_3_1) +
        (rMat_A_2_1 * rMPC_Lambda_3_2) +
        (rMat_A_3_1 * rMPC_Lambda_3_3) +
        (rMat_A_4_1 * rMPC_Lambda_3_4) +
        (rMat_A_5_1 * rMPC_Lambda_3_5) +
        (rMat_A_6_1 * rMPC_Lambda_3_6) +
        (rMat_A_7_1 * rMPC_Lambda_3_7) +
        (rMat_A_8_1 * rMPC_Lambda_3_8) +
        (rMPC_Q_1_1 * (rMPC_X_2_1 - rMPC_X_Ref_2_1)) +
        (rMPC_Q_1_2 * (rMPC_X_2_2 - rMPC_X_Ref_2_2)) +
        (rMPC_Q_1_3 * (rMPC_X_2_3 - rMPC_X_Ref_2_3)) +
        (rMPC_Q_1_4 * (rMPC_X_2_4 - rMPC_X_Ref_2_4)) +
        (rMPC_Q_1_5 * (rMPC_X_2_5 - rMPC_X_Ref_2_5)) +
        (rMPC_Q_1_6 * (rMPC_X_2_6 - rMPC_X_Ref_2_6)) +
        (rMPC_Q_1_7 * (rMPC_X_2_7 - rMPC_X_Ref_2_7)) +
        (rMPC_Q_1_8 * (rMPC_X_2_8 - rMPC_X_Ref_2_8));
rMPC_Lambda_2_2 :=
        (rMat_A_1_2 * rMPC_Lambda_3_1) +
        (rMat_A_2_2 * rMPC_Lambda_3_2) +
        (rMat_A_3_2 * rMPC_Lambda_3_3) +
        (rMat_A_4_2 * rMPC_Lambda_3_4) +
        (rMat_A_5_2 * rMPC_Lambda_3_5) +
        (rMat_A_6_2 * rMPC_Lambda_3_6) +
        (rMat_A_7_2 * rMPC_Lambda_3_7) +
        (rMat_A_8_2 * rMPC_Lambda_3_8) +
        (rMPC_Q_2_1 * (rMPC_X_2_1 - rMPC_X_Ref_2_1)) +
        (rMPC_Q_2_2 * (rMPC_X_2_2 - rMPC_X_Ref_2_2)) +
        (rMPC_Q_2_3 * (rMPC_X_2_3 - rMPC_X_Ref_2_3)) +
        (rMPC_Q_2_4 * (rMPC_X_2_4 - rMPC_X_Ref_2_4)) +
        (rMPC_Q_2_5 * (rMPC_X_2_5 - rMPC_X_Ref_2_5)) +
        (rMPC_Q_2_6 * (rMPC_X_2_6 - rMPC_X_Ref_2_6)) +
        (rMPC_Q_2_7 * (rMPC_X_2_7 - rMPC_X_Ref_2_7)) +
        (rMPC_Q_2_8 * (rMPC_X_2_8 - rMPC_X_Ref_2_8));
rMPC_Lambda_2_3 :=
        (rMat_A_1_3 * rMPC_Lambda_3_1) +
        (rMat_A_2_3 * rMPC_Lambda_3_2) +
        (rMat_A_3_3 * rMPC_Lambda_3_3) +
        (rMat_A_4_3 * rMPC_Lambda_3_4) +
        (rMat_A_5_3 * rMPC_Lambda_3_5) +
        (rMat_A_6_3 * rMPC_Lambda_3_6) +
        (rMat_A_7_3 * rMPC_Lambda_3_7) +
        (rMat_A_8_3 * rMPC_Lambda_3_8) +
        (rMPC_Q_3_1 * (rMPC_X_2_1 - rMPC_X_Ref_2_1)) +
        (rMPC_Q_3_2 * (rMPC_X_2_2 - rMPC_X_Ref_2_2)) +
        (rMPC_Q_3_3 * (rMPC_X_2_3 - rMPC_X_Ref_2_3)) +
        (rMPC_Q_3_4 * (rMPC_X_2_4 - rMPC_X_Ref_2_4)) +
        (rMPC_Q_3_5 * (rMPC_X_2_5 - rMPC_X_Ref_2_5)) +
        (rMPC_Q_3_6 * (rMPC_X_2_6 - rMPC_X_Ref_2_6)) +
        (rMPC_Q_3_7 * (rMPC_X_2_7 - rMPC_X_Ref_2_7)) +
        (rMPC_Q_3_8 * (rMPC_X_2_8 - rMPC_X_Ref_2_8));
rMPC_Lambda_2_4 :=
        (rMat_A_1_4 * rMPC_Lambda_3_1) +
        (rMat_A_2_4 * rMPC_Lambda_3_2) +
        (rMat_A_3_4 * rMPC_Lambda_3_3) +
        (rMat_A_4_4 * rMPC_Lambda_3_4) +
        (rMat_A_5_4 * rMPC_Lambda_3_5) +
        (rMat_A_6_4 * rMPC_Lambda_3_6) +
        (rMat_A_7_4 * rMPC_Lambda_3_7) +
        (rMat_A_8_4 * rMPC_Lambda_3_8) +
        (rMPC_Q_4_1 * (rMPC_X_2_1 - rMPC_X_Ref_2_1)) +
        (rMPC_Q_4_2 * (rMPC_X_2_2 - rMPC_X_Ref_2_2)) +
        (rMPC_Q_4_3 * (rMPC_X_2_3 - rMPC_X_Ref_2_3)) +
        (rMPC_Q_4_4 * (rMPC_X_2_4 - rMPC_X_Ref_2_4)) +
        (rMPC_Q_4_5 * (rMPC_X_2_5 - rMPC_X_Ref_2_5)) +
        (rMPC_Q_4_6 * (rMPC_X_2_6 - rMPC_X_Ref_2_6)) +
        (rMPC_Q_4_7 * (rMPC_X_2_7 - rMPC_X_Ref_2_7)) +
        (rMPC_Q_4_8 * (rMPC_X_2_8 - rMPC_X_Ref_2_8));
rMPC_Lambda_2_5 :=
        (rMat_A_1_5 * rMPC_Lambda_3_1) +
        (rMat_A_2_5 * rMPC_Lambda_3_2) +
        (rMat_A_3_5 * rMPC_Lambda_3_3) +
        (rMat_A_4_5 * rMPC_Lambda_3_4) +
        (rMat_A_5_5 * rMPC_Lambda_3_5) +
        (rMat_A_6_5 * rMPC_Lambda_3_6) +
        (rMat_A_7_5 * rMPC_Lambda_3_7) +
        (rMat_A_8_5 * rMPC_Lambda_3_8) +
        (rMPC_Q_5_1 * (rMPC_X_2_1 - rMPC_X_Ref_2_1)) +
        (rMPC_Q_5_2 * (rMPC_X_2_2 - rMPC_X_Ref_2_2)) +
        (rMPC_Q_5_3 * (rMPC_X_2_3 - rMPC_X_Ref_2_3)) +
        (rMPC_Q_5_4 * (rMPC_X_2_4 - rMPC_X_Ref_2_4)) +
        (rMPC_Q_5_5 * (rMPC_X_2_5 - rMPC_X_Ref_2_5)) +
        (rMPC_Q_5_6 * (rMPC_X_2_6 - rMPC_X_Ref_2_6)) +
        (rMPC_Q_5_7 * (rMPC_X_2_7 - rMPC_X_Ref_2_7)) +
        (rMPC_Q_5_8 * (rMPC_X_2_8 - rMPC_X_Ref_2_8));
rMPC_Lambda_2_6 :=
        (rMat_A_1_6 * rMPC_Lambda_3_1) +
        (rMat_A_2_6 * rMPC_Lambda_3_2) +
        (rMat_A_3_6 * rMPC_Lambda_3_3) +
        (rMat_A_4_6 * rMPC_Lambda_3_4) +
        (rMat_A_5_6 * rMPC_Lambda_3_5) +
        (rMat_A_6_6 * rMPC_Lambda_3_6) +
        (rMat_A_7_6 * rMPC_Lambda_3_7) +
        (rMat_A_8_6 * rMPC_Lambda_3_8) +
        (rMPC_Q_6_1 * (rMPC_X_2_1 - rMPC_X_Ref_2_1)) +
        (rMPC_Q_6_2 * (rMPC_X_2_2 - rMPC_X_Ref_2_2)) +
        (rMPC_Q_6_3 * (rMPC_X_2_3 - rMPC_X_Ref_2_3)) +
        (rMPC_Q_6_4 * (rMPC_X_2_4 - rMPC_X_Ref_2_4)) +
        (rMPC_Q_6_5 * (rMPC_X_2_5 - rMPC_X_Ref_2_5)) +
        (rMPC_Q_6_6 * (rMPC_X_2_6 - rMPC_X_Ref_2_6)) +
        (rMPC_Q_6_7 * (rMPC_X_2_7 - rMPC_X_Ref_2_7)) +
        (rMPC_Q_6_8 * (rMPC_X_2_8 - rMPC_X_Ref_2_8));
rMPC_Lambda_2_7 :=
        (rMat_A_1_7 * rMPC_Lambda_3_1) +
        (rMat_A_2_7 * rMPC_Lambda_3_2) +
        (rMat_A_3_7 * rMPC_Lambda_3_3) +
        (rMat_A_4_7 * rMPC_Lambda_3_4) +
        (rMat_A_5_7 * rMPC_Lambda_3_5) +
        (rMat_A_6_7 * rMPC_Lambda_3_6) +
        (rMat_A_7_7 * rMPC_Lambda_3_7) +
        (rMat_A_8_7 * rMPC_Lambda_3_8) +
        (rMPC_Q_7_1 * (rMPC_X_2_1 - rMPC_X_Ref_2_1)) +
        (rMPC_Q_7_2 * (rMPC_X_2_2 - rMPC_X_Ref_2_2)) +
        (rMPC_Q_7_3 * (rMPC_X_2_3 - rMPC_X_Ref_2_3)) +
        (rMPC_Q_7_4 * (rMPC_X_2_4 - rMPC_X_Ref_2_4)) +
        (rMPC_Q_7_5 * (rMPC_X_2_5 - rMPC_X_Ref_2_5)) +
        (rMPC_Q_7_6 * (rMPC_X_2_6 - rMPC_X_Ref_2_6)) +
        (rMPC_Q_7_7 * (rMPC_X_2_7 - rMPC_X_Ref_2_7)) +
        (rMPC_Q_7_8 * (rMPC_X_2_8 - rMPC_X_Ref_2_8));
rMPC_Lambda_2_8 :=
        (rMat_A_1_8 * rMPC_Lambda_3_1) +
        (rMat_A_2_8 * rMPC_Lambda_3_2) +
        (rMat_A_3_8 * rMPC_Lambda_3_3) +
        (rMat_A_4_8 * rMPC_Lambda_3_4) +
        (rMat_A_5_8 * rMPC_Lambda_3_5) +
        (rMat_A_6_8 * rMPC_Lambda_3_6) +
        (rMat_A_7_8 * rMPC_Lambda_3_7) +
        (rMat_A_8_8 * rMPC_Lambda_3_8) +
        (rMPC_Q_8_1 * (rMPC_X_2_1 - rMPC_X_Ref_2_1)) +
        (rMPC_Q_8_2 * (rMPC_X_2_2 - rMPC_X_Ref_2_2)) +
        (rMPC_Q_8_3 * (rMPC_X_2_3 - rMPC_X_Ref_2_3)) +
        (rMPC_Q_8_4 * (rMPC_X_2_4 - rMPC_X_Ref_2_4)) +
        (rMPC_Q_8_5 * (rMPC_X_2_5 - rMPC_X_Ref_2_5)) +
        (rMPC_Q_8_6 * (rMPC_X_2_6 - rMPC_X_Ref_2_6)) +
        (rMPC_Q_8_7 * (rMPC_X_2_7 - rMPC_X_Ref_2_7)) +
        (rMPC_Q_8_8 * (rMPC_X_2_8 - rMPC_X_Ref_2_8));

(* Costate at Horizon Step 1 from Adjoint at Step 2 *)
rMPC_Lambda_1_1 :=
        (rMat_A_1_1 * rMPC_Lambda_2_1) +
        (rMat_A_2_1 * rMPC_Lambda_2_2) +
        (rMat_A_3_1 * rMPC_Lambda_2_3) +
        (rMat_A_4_1 * rMPC_Lambda_2_4) +
        (rMat_A_5_1 * rMPC_Lambda_2_5) +
        (rMat_A_6_1 * rMPC_Lambda_2_6) +
        (rMat_A_7_1 * rMPC_Lambda_2_7) +
        (rMat_A_8_1 * rMPC_Lambda_2_8) +
        (rMPC_Q_1_1 * (rMPC_X_1_1 - rMPC_X_Ref_1_1)) +
        (rMPC_Q_1_2 * (rMPC_X_1_2 - rMPC_X_Ref_1_2)) +
        (rMPC_Q_1_3 * (rMPC_X_1_3 - rMPC_X_Ref_1_3)) +
        (rMPC_Q_1_4 * (rMPC_X_1_4 - rMPC_X_Ref_1_4)) +
        (rMPC_Q_1_5 * (rMPC_X_1_5 - rMPC_X_Ref_1_5)) +
        (rMPC_Q_1_6 * (rMPC_X_1_6 - rMPC_X_Ref_1_6)) +
        (rMPC_Q_1_7 * (rMPC_X_1_7 - rMPC_X_Ref_1_7)) +
        (rMPC_Q_1_8 * (rMPC_X_1_8 - rMPC_X_Ref_1_8));
rMPC_Lambda_1_2 :=
        (rMat_A_1_2 * rMPC_Lambda_2_1) +
        (rMat_A_2_2 * rMPC_Lambda_2_2) +
        (rMat_A_3_2 * rMPC_Lambda_2_3) +
        (rMat_A_4_2 * rMPC_Lambda_2_4) +
        (rMat_A_5_2 * rMPC_Lambda_2_5) +
        (rMat_A_6_2 * rMPC_Lambda_2_6) +
        (rMat_A_7_2 * rMPC_Lambda_2_7) +
        (rMat_A_8_2 * rMPC_Lambda_2_8) +
        (rMPC_Q_2_1 * (rMPC_X_1_1 - rMPC_X_Ref_1_1)) +
        (rMPC_Q_2_2 * (rMPC_X_1_2 - rMPC_X_Ref_1_2)) +
        (rMPC_Q_2_3 * (rMPC_X_1_3 - rMPC_X_Ref_1_3)) +
        (rMPC_Q_2_4 * (rMPC_X_1_4 - rMPC_X_Ref_1_4)) +
        (rMPC_Q_2_5 * (rMPC_X_1_5 - rMPC_X_Ref_1_5)) +
        (rMPC_Q_2_6 * (rMPC_X_1_6 - rMPC_X_Ref_1_6)) +
        (rMPC_Q_2_7 * (rMPC_X_1_7 - rMPC_X_Ref_1_7)) +
        (rMPC_Q_2_8 * (rMPC_X_1_8 - rMPC_X_Ref_1_8));
rMPC_Lambda_1_3 :=
        (rMat_A_1_3 * rMPC_Lambda_2_1) +
        (rMat_A_2_3 * rMPC_Lambda_2_2) +
        (rMat_A_3_3 * rMPC_Lambda_2_3) +
        (rMat_A_4_3 * rMPC_Lambda_2_4) +
        (rMat_A_5_3 * rMPC_Lambda_2_5) +
        (rMat_A_6_3 * rMPC_Lambda_2_6) +
        (rMat_A_7_3 * rMPC_Lambda_2_7) +
        (rMat_A_8_3 * rMPC_Lambda_2_8) +
        (rMPC_Q_3_1 * (rMPC_X_1_1 - rMPC_X_Ref_1_1)) +
        (rMPC_Q_3_2 * (rMPC_X_1_2 - rMPC_X_Ref_1_2)) +
        (rMPC_Q_3_3 * (rMPC_X_1_3 - rMPC_X_Ref_1_3)) +
        (rMPC_Q_3_4 * (rMPC_X_1_4 - rMPC_X_Ref_1_4)) +
        (rMPC_Q_3_5 * (rMPC_X_1_5 - rMPC_X_Ref_1_5)) +
        (rMPC_Q_3_6 * (rMPC_X_1_6 - rMPC_X_Ref_1_6)) +
        (rMPC_Q_3_7 * (rMPC_X_1_7 - rMPC_X_Ref_1_7)) +
        (rMPC_Q_3_8 * (rMPC_X_1_8 - rMPC_X_Ref_1_8));
rMPC_Lambda_1_4 :=
        (rMat_A_1_4 * rMPC_Lambda_2_1) +
        (rMat_A_2_4 * rMPC_Lambda_2_2) +
        (rMat_A_3_4 * rMPC_Lambda_2_3) +
        (rMat_A_4_4 * rMPC_Lambda_2_4) +
        (rMat_A_5_4 * rMPC_Lambda_2_5) +
        (rMat_A_6_4 * rMPC_Lambda_2_6) +
        (rMat_A_7_4 * rMPC_Lambda_2_7) +
        (rMat_A_8_4 * rMPC_Lambda_2_8) +
        (rMPC_Q_4_1 * (rMPC_X_1_1 - rMPC_X_Ref_1_1)) +
        (rMPC_Q_4_2 * (rMPC_X_1_2 - rMPC_X_Ref_1_2)) +
        (rMPC_Q_4_3 * (rMPC_X_1_3 - rMPC_X_Ref_1_3)) +
        (rMPC_Q_4_4 * (rMPC_X_1_4 - rMPC_X_Ref_1_4)) +
        (rMPC_Q_4_5 * (rMPC_X_1_5 - rMPC_X_Ref_1_5)) +
        (rMPC_Q_4_6 * (rMPC_X_1_6 - rMPC_X_Ref_1_6)) +
        (rMPC_Q_4_7 * (rMPC_X_1_7 - rMPC_X_Ref_1_7)) +
        (rMPC_Q_4_8 * (rMPC_X_1_8 - rMPC_X_Ref_1_8));
rMPC_Lambda_1_5 :=
        (rMat_A_1_5 * rMPC_Lambda_2_1) +
        (rMat_A_2_5 * rMPC_Lambda_2_2) +
        (rMat_A_3_5 * rMPC_Lambda_2_3) +
        (rMat_A_4_5 * rMPC_Lambda_2_4) +
        (rMat_A_5_5 * rMPC_Lambda_2_5) +
        (rMat_A_6_5 * rMPC_Lambda_2_6) +
        (rMat_A_7_5 * rMPC_Lambda_2_7) +
        (rMat_A_8_5 * rMPC_Lambda_2_8) +
        (rMPC_Q_5_1 * (rMPC_X_1_1 - rMPC_X_Ref_1_1)) +
        (rMPC_Q_5_2 * (rMPC_X_1_2 - rMPC_X_Ref_1_2)) +
        (rMPC_Q_5_3 * (rMPC_X_1_3 - rMPC_X_Ref_1_3)) +
        (rMPC_Q_5_4 * (rMPC_X_1_4 - rMPC_X_Ref_1_4)) +
        (rMPC_Q_5_5 * (rMPC_X_1_5 - rMPC_X_Ref_1_5)) +
        (rMPC_Q_5_6 * (rMPC_X_1_6 - rMPC_X_Ref_1_6)) +
        (rMPC_Q_5_7 * (rMPC_X_1_7 - rMPC_X_Ref_1_7)) +
        (rMPC_Q_5_8 * (rMPC_X_1_8 - rMPC_X_Ref_1_8));
rMPC_Lambda_1_6 :=
        (rMat_A_1_6 * rMPC_Lambda_2_1) +
        (rMat_A_2_6 * rMPC_Lambda_2_2) +
        (rMat_A_3_6 * rMPC_Lambda_2_3) +
        (rMat_A_4_6 * rMPC_Lambda_2_4) +
        (rMat_A_5_6 * rMPC_Lambda_2_5) +
        (rMat_A_6_6 * rMPC_Lambda_2_6) +
        (rMat_A_7_6 * rMPC_Lambda_2_7) +
        (rMat_A_8_6 * rMPC_Lambda_2_8) +
        (rMPC_Q_6_1 * (rMPC_X_1_1 - rMPC_X_Ref_1_1)) +
        (rMPC_Q_6_2 * (rMPC_X_1_2 - rMPC_X_Ref_1_2)) +
        (rMPC_Q_6_3 * (rMPC_X_1_3 - rMPC_X_Ref_1_3)) +
        (rMPC_Q_6_4 * (rMPC_X_1_4 - rMPC_X_Ref_1_4)) +
        (rMPC_Q_6_5 * (rMPC_X_1_5 - rMPC_X_Ref_1_5)) +
        (rMPC_Q_6_6 * (rMPC_X_1_6 - rMPC_X_Ref_1_6)) +
        (rMPC_Q_6_7 * (rMPC_X_1_7 - rMPC_X_Ref_1_7)) +
        (rMPC_Q_6_8 * (rMPC_X_1_8 - rMPC_X_Ref_1_8));
rMPC_Lambda_1_7 :=
        (rMat_A_1_7 * rMPC_Lambda_2_1) +
        (rMat_A_2_7 * rMPC_Lambda_2_2) +
        (rMat_A_3_7 * rMPC_Lambda_2_3) +
        (rMat_A_4_7 * rMPC_Lambda_2_4) +
        (rMat_A_5_7 * rMPC_Lambda_2_5) +
        (rMat_A_6_7 * rMPC_Lambda_2_6) +
        (rMat_A_7_7 * rMPC_Lambda_2_7) +
        (rMat_A_8_7 * rMPC_Lambda_2_8) +
        (rMPC_Q_7_1 * (rMPC_X_1_1 - rMPC_X_Ref_1_1)) +
        (rMPC_Q_7_2 * (rMPC_X_1_2 - rMPC_X_Ref_1_2)) +
        (rMPC_Q_7_3 * (rMPC_X_1_3 - rMPC_X_Ref_1_3)) +
        (rMPC_Q_7_4 * (rMPC_X_1_4 - rMPC_X_Ref_1_4)) +
        (rMPC_Q_7_5 * (rMPC_X_1_5 - rMPC_X_Ref_1_5)) +
        (rMPC_Q_7_6 * (rMPC_X_1_6 - rMPC_X_Ref_1_6)) +
        (rMPC_Q_7_7 * (rMPC_X_1_7 - rMPC_X_Ref_1_7)) +
        (rMPC_Q_7_8 * (rMPC_X_1_8 - rMPC_X_Ref_1_8));
rMPC_Lambda_1_8 :=
        (rMat_A_1_8 * rMPC_Lambda_2_1) +
        (rMat_A_2_8 * rMPC_Lambda_2_2) +
        (rMat_A_3_8 * rMPC_Lambda_2_3) +
        (rMat_A_4_8 * rMPC_Lambda_2_4) +
        (rMat_A_5_8 * rMPC_Lambda_2_5) +
        (rMat_A_6_8 * rMPC_Lambda_2_6) +
        (rMat_A_7_8 * rMPC_Lambda_2_7) +
        (rMat_A_8_8 * rMPC_Lambda_2_8) +
        (rMPC_Q_8_1 * (rMPC_X_1_1 - rMPC_X_Ref_1_1)) +
        (rMPC_Q_8_2 * (rMPC_X_1_2 - rMPC_X_Ref_1_2)) +
        (rMPC_Q_8_3 * (rMPC_X_1_3 - rMPC_X_Ref_1_3)) +
        (rMPC_Q_8_4 * (rMPC_X_1_4 - rMPC_X_Ref_1_4)) +
        (rMPC_Q_8_5 * (rMPC_X_1_5 - rMPC_X_Ref_1_5)) +
        (rMPC_Q_8_6 * (rMPC_X_1_6 - rMPC_X_Ref_1_6)) +
        (rMPC_Q_8_7 * (rMPC_X_1_7 - rMPC_X_Ref_1_7)) +
        (rMPC_Q_8_8 * (rMPC_X_1_8 - rMPC_X_Ref_1_8));

(* Costate at Horizon Step 0 from Adjoint at Step 1 *)
rMPC_Lambda_0_1 :=
        (rMat_A_1_1 * rMPC_Lambda_1_1) +
        (rMat_A_2_1 * rMPC_Lambda_1_2) +
        (rMat_A_3_1 * rMPC_Lambda_1_3) +
        (rMat_A_4_1 * rMPC_Lambda_1_4) +
        (rMat_A_5_1 * rMPC_Lambda_1_5) +
        (rMat_A_6_1 * rMPC_Lambda_1_6) +
        (rMat_A_7_1 * rMPC_Lambda_1_7) +
        (rMat_A_8_1 * rMPC_Lambda_1_8) +
        (rMPC_Q_1_1 * (rMPC_X_0_1 - rMPC_X_Ref_0_1)) +
        (rMPC_Q_1_2 * (rMPC_X_0_2 - rMPC_X_Ref_0_2)) +
        (rMPC_Q_1_3 * (rMPC_X_0_3 - rMPC_X_Ref_0_3)) +
        (rMPC_Q_1_4 * (rMPC_X_0_4 - rMPC_X_Ref_0_4)) +
        (rMPC_Q_1_5 * (rMPC_X_0_5 - rMPC_X_Ref_0_5)) +
        (rMPC_Q_1_6 * (rMPC_X_0_6 - rMPC_X_Ref_0_6)) +
        (rMPC_Q_1_7 * (rMPC_X_0_7 - rMPC_X_Ref_0_7)) +
        (rMPC_Q_1_8 * (rMPC_X_0_8 - rMPC_X_Ref_0_8));
rMPC_Lambda_0_2 :=
        (rMat_A_1_2 * rMPC_Lambda_1_1) +
        (rMat_A_2_2 * rMPC_Lambda_1_2) +
        (rMat_A_3_2 * rMPC_Lambda_1_3) +
        (rMat_A_4_2 * rMPC_Lambda_1_4) +
        (rMat_A_5_2 * rMPC_Lambda_1_5) +
        (rMat_A_6_2 * rMPC_Lambda_1_6) +
        (rMat_A_7_2 * rMPC_Lambda_1_7) +
        (rMat_A_8_2 * rMPC_Lambda_1_8) +
        (rMPC_Q_2_1 * (rMPC_X_0_1 - rMPC_X_Ref_0_1)) +
        (rMPC_Q_2_2 * (rMPC_X_0_2 - rMPC_X_Ref_0_2)) +
        (rMPC_Q_2_3 * (rMPC_X_0_3 - rMPC_X_Ref_0_3)) +
        (rMPC_Q_2_4 * (rMPC_X_0_4 - rMPC_X_Ref_0_4)) +
        (rMPC_Q_2_5 * (rMPC_X_0_5 - rMPC_X_Ref_0_5)) +
        (rMPC_Q_2_6 * (rMPC_X_0_6 - rMPC_X_Ref_0_6)) +
        (rMPC_Q_2_7 * (rMPC_X_0_7 - rMPC_X_Ref_0_7)) +
        (rMPC_Q_2_8 * (rMPC_X_0_8 - rMPC_X_Ref_0_8));
rMPC_Lambda_0_3 :=
        (rMat_A_1_3 * rMPC_Lambda_1_1) +
        (rMat_A_2_3 * rMPC_Lambda_1_2) +
        (rMat_A_3_3 * rMPC_Lambda_1_3) +
        (rMat_A_4_3 * rMPC_Lambda_1_4) +
        (rMat_A_5_3 * rMPC_Lambda_1_5) +
        (rMat_A_6_3 * rMPC_Lambda_1_6) +
        (rMat_A_7_3 * rMPC_Lambda_1_7) +
        (rMat_A_8_3 * rMPC_Lambda_1_8) +
        (rMPC_Q_3_1 * (rMPC_X_0_1 - rMPC_X_Ref_0_1)) +
        (rMPC_Q_3_2 * (rMPC_X_0_2 - rMPC_X_Ref_0_2)) +
        (rMPC_Q_3_3 * (rMPC_X_0_3 - rMPC_X_Ref_0_3)) +
        (rMPC_Q_3_4 * (rMPC_X_0_4 - rMPC_X_Ref_0_4)) +
        (rMPC_Q_3_5 * (rMPC_X_0_5 - rMPC_X_Ref_0_5)) +
        (rMPC_Q_3_6 * (rMPC_X_0_6 - rMPC_X_Ref_0_6)) +
        (rMPC_Q_3_7 * (rMPC_X_0_7 - rMPC_X_Ref_0_7)) +
        (rMPC_Q_3_8 * (rMPC_X_0_8 - rMPC_X_Ref_0_8));
rMPC_Lambda_0_4 :=
        (rMat_A_1_4 * rMPC_Lambda_1_1) +
        (rMat_A_2_4 * rMPC_Lambda_1_2) +
        (rMat_A_3_4 * rMPC_Lambda_1_3) +
        (rMat_A_4_4 * rMPC_Lambda_1_4) +
        (rMat_A_5_4 * rMPC_Lambda_1_5) +
        (rMat_A_6_4 * rMPC_Lambda_1_6) +
        (rMat_A_7_4 * rMPC_Lambda_1_7) +
        (rMat_A_8_4 * rMPC_Lambda_1_8) +
        (rMPC_Q_4_1 * (rMPC_X_0_1 - rMPC_X_Ref_0_1)) +
        (rMPC_Q_4_2 * (rMPC_X_0_2 - rMPC_X_Ref_0_2)) +
        (rMPC_Q_4_3 * (rMPC_X_0_3 - rMPC_X_Ref_0_3)) +
        (rMPC_Q_4_4 * (rMPC_X_0_4 - rMPC_X_Ref_0_4)) +
        (rMPC_Q_4_5 * (rMPC_X_0_5 - rMPC_X_Ref_0_5)) +
        (rMPC_Q_4_6 * (rMPC_X_0_6 - rMPC_X_Ref_0_6)) +
        (rMPC_Q_4_7 * (rMPC_X_0_7 - rMPC_X_Ref_0_7)) +
        (rMPC_Q_4_8 * (rMPC_X_0_8 - rMPC_X_Ref_0_8));
rMPC_Lambda_0_5 :=
        (rMat_A_1_5 * rMPC_Lambda_1_1) +
        (rMat_A_2_5 * rMPC_Lambda_1_2) +
        (rMat_A_3_5 * rMPC_Lambda_1_3) +
        (rMat_A_4_5 * rMPC_Lambda_1_4) +
        (rMat_A_5_5 * rMPC_Lambda_1_5) +
        (rMat_A_6_5 * rMPC_Lambda_1_6) +
        (rMat_A_7_5 * rMPC_Lambda_1_7) +
        (rMat_A_8_5 * rMPC_Lambda_1_8) +
        (rMPC_Q_5_1 * (rMPC_X_0_1 - rMPC_X_Ref_0_1)) +
        (rMPC_Q_5_2 * (rMPC_X_0_2 - rMPC_X_Ref_0_2)) +
        (rMPC_Q_5_3 * (rMPC_X_0_3 - rMPC_X_Ref_0_3)) +
        (rMPC_Q_5_4 * (rMPC_X_0_4 - rMPC_X_Ref_0_4)) +
        (rMPC_Q_5_5 * (rMPC_X_0_5 - rMPC_X_Ref_0_5)) +
        (rMPC_Q_5_6 * (rMPC_X_0_6 - rMPC_X_Ref_0_6)) +
        (rMPC_Q_5_7 * (rMPC_X_0_7 - rMPC_X_Ref_0_7)) +
        (rMPC_Q_5_8 * (rMPC_X_0_8 - rMPC_X_Ref_0_8));
rMPC_Lambda_0_6 :=
        (rMat_A_1_6 * rMPC_Lambda_1_1) +
        (rMat_A_2_6 * rMPC_Lambda_1_2) +
        (rMat_A_3_6 * rMPC_Lambda_1_3) +
        (rMat_A_4_6 * rMPC_Lambda_1_4) +
        (rMat_A_5_6 * rMPC_Lambda_1_5) +
        (rMat_A_6_6 * rMPC_Lambda_1_6) +
        (rMat_A_7_6 * rMPC_Lambda_1_7) +
        (rMat_A_8_6 * rMPC_Lambda_1_8) +
        (rMPC_Q_6_1 * (rMPC_X_0_1 - rMPC_X_Ref_0_1)) +
        (rMPC_Q_6_2 * (rMPC_X_0_2 - rMPC_X_Ref_0_2)) +
        (rMPC_Q_6_3 * (rMPC_X_0_3 - rMPC_X_Ref_0_3)) +
        (rMPC_Q_6_4 * (rMPC_X_0_4 - rMPC_X_Ref_0_4)) +
        (rMPC_Q_6_5 * (rMPC_X_0_5 - rMPC_X_Ref_0_5)) +
        (rMPC_Q_6_6 * (rMPC_X_0_6 - rMPC_X_Ref_0_6)) +
        (rMPC_Q_6_7 * (rMPC_X_0_7 - rMPC_X_Ref_0_7)) +
        (rMPC_Q_6_8 * (rMPC_X_0_8 - rMPC_X_Ref_0_8));
rMPC_Lambda_0_7 :=
        (rMat_A_1_7 * rMPC_Lambda_1_1) +
        (rMat_A_2_7 * rMPC_Lambda_1_2) +
        (rMat_A_3_7 * rMPC_Lambda_1_3) +
        (rMat_A_4_7 * rMPC_Lambda_1_4) +
        (rMat_A_5_7 * rMPC_Lambda_1_5) +
        (rMat_A_6_7 * rMPC_Lambda_1_6) +
        (rMat_A_7_7 * rMPC_Lambda_1_7) +
        (rMat_A_8_7 * rMPC_Lambda_1_8) +
        (rMPC_Q_7_1 * (rMPC_X_0_1 - rMPC_X_Ref_0_1)) +
        (rMPC_Q_7_2 * (rMPC_X_0_2 - rMPC_X_Ref_0_2)) +
        (rMPC_Q_7_3 * (rMPC_X_0_3 - rMPC_X_Ref_0_3)) +
        (rMPC_Q_7_4 * (rMPC_X_0_4 - rMPC_X_Ref_0_4)) +
        (rMPC_Q_7_5 * (rMPC_X_0_5 - rMPC_X_Ref_0_5)) +
        (rMPC_Q_7_6 * (rMPC_X_0_6 - rMPC_X_Ref_0_6)) +
        (rMPC_Q_7_7 * (rMPC_X_0_7 - rMPC_X_Ref_0_7)) +
        (rMPC_Q_7_8 * (rMPC_X_0_8 - rMPC_X_Ref_0_8));
rMPC_Lambda_0_8 :=
        (rMat_A_1_8 * rMPC_Lambda_1_1) +
        (rMat_A_2_8 * rMPC_Lambda_1_2) +
        (rMat_A_3_8 * rMPC_Lambda_1_3) +
        (rMat_A_4_8 * rMPC_Lambda_1_4) +
        (rMat_A_5_8 * rMPC_Lambda_1_5) +
        (rMat_A_6_8 * rMPC_Lambda_1_6) +
        (rMat_A_7_8 * rMPC_Lambda_1_7) +
        (rMat_A_8_8 * rMPC_Lambda_1_8) +
        (rMPC_Q_8_1 * (rMPC_X_0_1 - rMPC_X_Ref_0_1)) +
        (rMPC_Q_8_2 * (rMPC_X_0_2 - rMPC_X_Ref_0_2)) +
        (rMPC_Q_8_3 * (rMPC_X_0_3 - rMPC_X_Ref_0_3)) +
        (rMPC_Q_8_4 * (rMPC_X_0_4 - rMPC_X_Ref_0_4)) +
        (rMPC_Q_8_5 * (rMPC_X_0_5 - rMPC_X_Ref_0_5)) +
        (rMPC_Q_8_6 * (rMPC_X_0_6 - rMPC_X_Ref_0_6)) +
        (rMPC_Q_8_7 * (rMPC_X_0_7 - rMPC_X_Ref_0_7)) +
        (rMPC_Q_8_8 * (rMPC_X_0_8 - rMPC_X_Ref_0_8));

(* Step 4.1.4: Control Trajectory Gradient Computation (k=0..7) *)
(* Gradient Vector at Horizon Step 0 *)
rMPC_GradU_0_1 :=
        (rMat_B_1_1 * rMPC_Lambda_1_1) +
        (rMat_B_2_1 * rMPC_Lambda_1_2) +
        (rMat_B_3_1 * rMPC_Lambda_1_3) +
        (rMat_B_4_1 * rMPC_Lambda_1_4) +
        (rMat_B_5_1 * rMPC_Lambda_1_5) +
        (rMat_B_6_1 * rMPC_Lambda_1_6) +
        (rMat_B_7_1 * rMPC_Lambda_1_7) +
        (rMat_B_8_1 * rMPC_Lambda_1_8) +
        (rMPC_R_1_1 * rMPC_U_0_1) +
        (rMPC_R_1_2 * rMPC_U_0_2) +
        (rMPC_R_1_3 * rMPC_U_0_3) +
        (rMPC_R_1_4 * rMPC_U_0_4) +
        (rMPC_R_1_5 * rMPC_U_0_5) +
        (rMPC_R_1_6 * rMPC_U_0_6);
rMPC_GradU_0_2 :=
        (rMat_B_1_2 * rMPC_Lambda_1_1) +
        (rMat_B_2_2 * rMPC_Lambda_1_2) +
        (rMat_B_3_2 * rMPC_Lambda_1_3) +
        (rMat_B_4_2 * rMPC_Lambda_1_4) +
        (rMat_B_5_2 * rMPC_Lambda_1_5) +
        (rMat_B_6_2 * rMPC_Lambda_1_6) +
        (rMat_B_7_2 * rMPC_Lambda_1_7) +
        (rMat_B_8_2 * rMPC_Lambda_1_8) +
        (rMPC_R_2_1 * rMPC_U_0_1) +
        (rMPC_R_2_2 * rMPC_U_0_2) +
        (rMPC_R_2_3 * rMPC_U_0_3) +
        (rMPC_R_2_4 * rMPC_U_0_4) +
        (rMPC_R_2_5 * rMPC_U_0_5) +
        (rMPC_R_2_6 * rMPC_U_0_6);
rMPC_GradU_0_3 :=
        (rMat_B_1_3 * rMPC_Lambda_1_1) +
        (rMat_B_2_3 * rMPC_Lambda_1_2) +
        (rMat_B_3_3 * rMPC_Lambda_1_3) +
        (rMat_B_4_3 * rMPC_Lambda_1_4) +
        (rMat_B_5_3 * rMPC_Lambda_1_5) +
        (rMat_B_6_3 * rMPC_Lambda_1_6) +
        (rMat_B_7_3 * rMPC_Lambda_1_7) +
        (rMat_B_8_3 * rMPC_Lambda_1_8) +
        (rMPC_R_3_1 * rMPC_U_0_1) +
        (rMPC_R_3_2 * rMPC_U_0_2) +
        (rMPC_R_3_3 * rMPC_U_0_3) +
        (rMPC_R_3_4 * rMPC_U_0_4) +
        (rMPC_R_3_5 * rMPC_U_0_5) +
        (rMPC_R_3_6 * rMPC_U_0_6);
rMPC_GradU_0_4 :=
        (rMat_B_1_4 * rMPC_Lambda_1_1) +
        (rMat_B_2_4 * rMPC_Lambda_1_2) +
        (rMat_B_3_4 * rMPC_Lambda_1_3) +
        (rMat_B_4_4 * rMPC_Lambda_1_4) +
        (rMat_B_5_4 * rMPC_Lambda_1_5) +
        (rMat_B_6_4 * rMPC_Lambda_1_6) +
        (rMat_B_7_4 * rMPC_Lambda_1_7) +
        (rMat_B_8_4 * rMPC_Lambda_1_8) +
        (rMPC_R_4_1 * rMPC_U_0_1) +
        (rMPC_R_4_2 * rMPC_U_0_2) +
        (rMPC_R_4_3 * rMPC_U_0_3) +
        (rMPC_R_4_4 * rMPC_U_0_4) +
        (rMPC_R_4_5 * rMPC_U_0_5) +
        (rMPC_R_4_6 * rMPC_U_0_6);
rMPC_GradU_0_5 :=
        (rMat_B_1_5 * rMPC_Lambda_1_1) +
        (rMat_B_2_5 * rMPC_Lambda_1_2) +
        (rMat_B_3_5 * rMPC_Lambda_1_3) +
        (rMat_B_4_5 * rMPC_Lambda_1_4) +
        (rMat_B_5_5 * rMPC_Lambda_1_5) +
        (rMat_B_6_5 * rMPC_Lambda_1_6) +
        (rMat_B_7_5 * rMPC_Lambda_1_7) +
        (rMat_B_8_5 * rMPC_Lambda_1_8) +
        (rMPC_R_5_1 * rMPC_U_0_1) +
        (rMPC_R_5_2 * rMPC_U_0_2) +
        (rMPC_R_5_3 * rMPC_U_0_3) +
        (rMPC_R_5_4 * rMPC_U_0_4) +
        (rMPC_R_5_5 * rMPC_U_0_5) +
        (rMPC_R_5_6 * rMPC_U_0_6);
rMPC_GradU_0_6 :=
        (rMat_B_1_6 * rMPC_Lambda_1_1) +
        (rMat_B_2_6 * rMPC_Lambda_1_2) +
        (rMat_B_3_6 * rMPC_Lambda_1_3) +
        (rMat_B_4_6 * rMPC_Lambda_1_4) +
        (rMat_B_5_6 * rMPC_Lambda_1_5) +
        (rMat_B_6_6 * rMPC_Lambda_1_6) +
        (rMat_B_7_6 * rMPC_Lambda_1_7) +
        (rMat_B_8_6 * rMPC_Lambda_1_8) +
        (rMPC_R_6_1 * rMPC_U_0_1) +
        (rMPC_R_6_2 * rMPC_U_0_2) +
        (rMPC_R_6_3 * rMPC_U_0_3) +
        (rMPC_R_6_4 * rMPC_U_0_4) +
        (rMPC_R_6_5 * rMPC_U_0_5) +
        (rMPC_R_6_6 * rMPC_U_0_6);

(* Gradient Vector at Horizon Step 1 *)
rMPC_GradU_1_1 :=
        (rMat_B_1_1 * rMPC_Lambda_2_1) +
        (rMat_B_2_1 * rMPC_Lambda_2_2) +
        (rMat_B_3_1 * rMPC_Lambda_2_3) +
        (rMat_B_4_1 * rMPC_Lambda_2_4) +
        (rMat_B_5_1 * rMPC_Lambda_2_5) +
        (rMat_B_6_1 * rMPC_Lambda_2_6) +
        (rMat_B_7_1 * rMPC_Lambda_2_7) +
        (rMat_B_8_1 * rMPC_Lambda_2_8) +
        (rMPC_R_1_1 * rMPC_U_1_1) +
        (rMPC_R_1_2 * rMPC_U_1_2) +
        (rMPC_R_1_3 * rMPC_U_1_3) +
        (rMPC_R_1_4 * rMPC_U_1_4) +
        (rMPC_R_1_5 * rMPC_U_1_5) +
        (rMPC_R_1_6 * rMPC_U_1_6);
rMPC_GradU_1_2 :=
        (rMat_B_1_2 * rMPC_Lambda_2_1) +
        (rMat_B_2_2 * rMPC_Lambda_2_2) +
        (rMat_B_3_2 * rMPC_Lambda_2_3) +
        (rMat_B_4_2 * rMPC_Lambda_2_4) +
        (rMat_B_5_2 * rMPC_Lambda_2_5) +
        (rMat_B_6_2 * rMPC_Lambda_2_6) +
        (rMat_B_7_2 * rMPC_Lambda_2_7) +
        (rMat_B_8_2 * rMPC_Lambda_2_8) +
        (rMPC_R_2_1 * rMPC_U_1_1) +
        (rMPC_R_2_2 * rMPC_U_1_2) +
        (rMPC_R_2_3 * rMPC_U_1_3) +
        (rMPC_R_2_4 * rMPC_U_1_4) +
        (rMPC_R_2_5 * rMPC_U_1_5) +
        (rMPC_R_2_6 * rMPC_U_1_6);
rMPC_GradU_1_3 :=
        (rMat_B_1_3 * rMPC_Lambda_2_1) +
        (rMat_B_2_3 * rMPC_Lambda_2_2) +
        (rMat_B_3_3 * rMPC_Lambda_2_3) +
        (rMat_B_4_3 * rMPC_Lambda_2_4) +
        (rMat_B_5_3 * rMPC_Lambda_2_5) +
        (rMat_B_6_3 * rMPC_Lambda_2_6) +
        (rMat_B_7_3 * rMPC_Lambda_2_7) +
        (rMat_B_8_3 * rMPC_Lambda_2_8) +
        (rMPC_R_3_1 * rMPC_U_1_1) +
        (rMPC_R_3_2 * rMPC_U_1_2) +
        (rMPC_R_3_3 * rMPC_U_1_3) +
        (rMPC_R_3_4 * rMPC_U_1_4) +
        (rMPC_R_3_5 * rMPC_U_1_5) +
        (rMPC_R_3_6 * rMPC_U_1_6);
rMPC_GradU_1_4 :=
        (rMat_B_1_4 * rMPC_Lambda_2_1) +
        (rMat_B_2_4 * rMPC_Lambda_2_2) +
        (rMat_B_3_4 * rMPC_Lambda_2_3) +
        (rMat_B_4_4 * rMPC_Lambda_2_4) +
        (rMat_B_5_4 * rMPC_Lambda_2_5) +
        (rMat_B_6_4 * rMPC_Lambda_2_6) +
        (rMat_B_7_4 * rMPC_Lambda_2_7) +
        (rMat_B_8_4 * rMPC_Lambda_2_8) +
        (rMPC_R_4_1 * rMPC_U_1_1) +
        (rMPC_R_4_2 * rMPC_U_1_2) +
        (rMPC_R_4_3 * rMPC_U_1_3) +
        (rMPC_R_4_4 * rMPC_U_1_4) +
        (rMPC_R_4_5 * rMPC_U_1_5) +
        (rMPC_R_4_6 * rMPC_U_1_6);
rMPC_GradU_1_5 :=
        (rMat_B_1_5 * rMPC_Lambda_2_1) +
        (rMat_B_2_5 * rMPC_Lambda_2_2) +
        (rMat_B_3_5 * rMPC_Lambda_2_3) +
        (rMat_B_4_5 * rMPC_Lambda_2_4) +
        (rMat_B_5_5 * rMPC_Lambda_2_5) +
        (rMat_B_6_5 * rMPC_Lambda_2_6) +
        (rMat_B_7_5 * rMPC_Lambda_2_7) +
        (rMat_B_8_5 * rMPC_Lambda_2_8) +
        (rMPC_R_5_1 * rMPC_U_1_1) +
        (rMPC_R_5_2 * rMPC_U_1_2) +
        (rMPC_R_5_3 * rMPC_U_1_3) +
        (rMPC_R_5_4 * rMPC_U_1_4) +
        (rMPC_R_5_5 * rMPC_U_1_5) +
        (rMPC_R_5_6 * rMPC_U_1_6);
rMPC_GradU_1_6 :=
        (rMat_B_1_6 * rMPC_Lambda_2_1) +
        (rMat_B_2_6 * rMPC_Lambda_2_2) +
        (rMat_B_3_6 * rMPC_Lambda_2_3) +
        (rMat_B_4_6 * rMPC_Lambda_2_4) +
        (rMat_B_5_6 * rMPC_Lambda_2_5) +
        (rMat_B_6_6 * rMPC_Lambda_2_6) +
        (rMat_B_7_6 * rMPC_Lambda_2_7) +
        (rMat_B_8_6 * rMPC_Lambda_2_8) +
        (rMPC_R_6_1 * rMPC_U_1_1) +
        (rMPC_R_6_2 * rMPC_U_1_2) +
        (rMPC_R_6_3 * rMPC_U_1_3) +
        (rMPC_R_6_4 * rMPC_U_1_4) +
        (rMPC_R_6_5 * rMPC_U_1_5) +
        (rMPC_R_6_6 * rMPC_U_1_6);

(* Gradient Vector at Horizon Step 2 *)
rMPC_GradU_2_1 :=
        (rMat_B_1_1 * rMPC_Lambda_3_1) +
        (rMat_B_2_1 * rMPC_Lambda_3_2) +
        (rMat_B_3_1 * rMPC_Lambda_3_3) +
        (rMat_B_4_1 * rMPC_Lambda_3_4) +
        (rMat_B_5_1 * rMPC_Lambda_3_5) +
        (rMat_B_6_1 * rMPC_Lambda_3_6) +
        (rMat_B_7_1 * rMPC_Lambda_3_7) +
        (rMat_B_8_1 * rMPC_Lambda_3_8) +
        (rMPC_R_1_1 * rMPC_U_2_1) +
        (rMPC_R_1_2 * rMPC_U_2_2) +
        (rMPC_R_1_3 * rMPC_U_2_3) +
        (rMPC_R_1_4 * rMPC_U_2_4) +
        (rMPC_R_1_5 * rMPC_U_2_5) +
        (rMPC_R_1_6 * rMPC_U_2_6);
rMPC_GradU_2_2 :=
        (rMat_B_1_2 * rMPC_Lambda_3_1) +
        (rMat_B_2_2 * rMPC_Lambda_3_2) +
        (rMat_B_3_2 * rMPC_Lambda_3_3) +
        (rMat_B_4_2 * rMPC_Lambda_3_4) +
        (rMat_B_5_2 * rMPC_Lambda_3_5) +
        (rMat_B_6_2 * rMPC_Lambda_3_6) +
        (rMat_B_7_2 * rMPC_Lambda_3_7) +
        (rMat_B_8_2 * rMPC_Lambda_3_8) +
        (rMPC_R_2_1 * rMPC_U_2_1) +
        (rMPC_R_2_2 * rMPC_U_2_2) +
        (rMPC_R_2_3 * rMPC_U_2_3) +
        (rMPC_R_2_4 * rMPC_U_2_4) +
        (rMPC_R_2_5 * rMPC_U_2_5) +
        (rMPC_R_2_6 * rMPC_U_2_6);
rMPC_GradU_2_3 :=
        (rMat_B_1_3 * rMPC_Lambda_3_1) +
        (rMat_B_2_3 * rMPC_Lambda_3_2) +
        (rMat_B_3_3 * rMPC_Lambda_3_3) +
        (rMat_B_4_3 * rMPC_Lambda_3_4) +
        (rMat_B_5_3 * rMPC_Lambda_3_5) +
        (rMat_B_6_3 * rMPC_Lambda_3_6) +
        (rMat_B_7_3 * rMPC_Lambda_3_7) +
        (rMat_B_8_3 * rMPC_Lambda_3_8) +
        (rMPC_R_3_1 * rMPC_U_2_1) +
        (rMPC_R_3_2 * rMPC_U_2_2) +
        (rMPC_R_3_3 * rMPC_U_2_3) +
        (rMPC_R_3_4 * rMPC_U_2_4) +
        (rMPC_R_3_5 * rMPC_U_2_5) +
        (rMPC_R_3_6 * rMPC_U_2_6);
rMPC_GradU_2_4 :=
        (rMat_B_1_4 * rMPC_Lambda_3_1) +
        (rMat_B_2_4 * rMPC_Lambda_3_2) +
        (rMat_B_3_4 * rMPC_Lambda_3_3) +
        (rMat_B_4_4 * rMPC_Lambda_3_4) +
        (rMat_B_5_4 * rMPC_Lambda_3_5) +
        (rMat_B_6_4 * rMPC_Lambda_3_6) +
        (rMat_B_7_4 * rMPC_Lambda_3_7) +
        (rMat_B_8_4 * rMPC_Lambda_3_8) +
        (rMPC_R_4_1 * rMPC_U_2_1) +
        (rMPC_R_4_2 * rMPC_U_2_2) +
        (rMPC_R_4_3 * rMPC_U_2_3) +
        (rMPC_R_4_4 * rMPC_U_2_4) +
        (rMPC_R_4_5 * rMPC_U_2_5) +
        (rMPC_R_4_6 * rMPC_U_2_6);
rMPC_GradU_2_5 :=
        (rMat_B_1_5 * rMPC_Lambda_3_1) +
        (rMat_B_2_5 * rMPC_Lambda_3_2) +
        (rMat_B_3_5 * rMPC_Lambda_3_3) +
        (rMat_B_4_5 * rMPC_Lambda_3_4) +
        (rMat_B_5_5 * rMPC_Lambda_3_5) +
        (rMat_B_6_5 * rMPC_Lambda_3_6) +
        (rMat_B_7_5 * rMPC_Lambda_3_7) +
        (rMat_B_8_5 * rMPC_Lambda_3_8) +
        (rMPC_R_5_1 * rMPC_U_2_1) +
        (rMPC_R_5_2 * rMPC_U_2_2) +
        (rMPC_R_5_3 * rMPC_U_2_3) +
        (rMPC_R_5_4 * rMPC_U_2_4) +
        (rMPC_R_5_5 * rMPC_U_2_5) +
        (rMPC_R_5_6 * rMPC_U_2_6);
rMPC_GradU_2_6 :=
        (rMat_B_1_6 * rMPC_Lambda_3_1) +
        (rMat_B_2_6 * rMPC_Lambda_3_2) +
        (rMat_B_3_6 * rMPC_Lambda_3_3) +
        (rMat_B_4_6 * rMPC_Lambda_3_4) +
        (rMat_B_5_6 * rMPC_Lambda_3_5) +
        (rMat_B_6_6 * rMPC_Lambda_3_6) +
        (rMat_B_7_6 * rMPC_Lambda_3_7) +
        (rMat_B_8_6 * rMPC_Lambda_3_8) +
        (rMPC_R_6_1 * rMPC_U_2_1) +
        (rMPC_R_6_2 * rMPC_U_2_2) +
        (rMPC_R_6_3 * rMPC_U_2_3) +
        (rMPC_R_6_4 * rMPC_U_2_4) +
        (rMPC_R_6_5 * rMPC_U_2_5) +
        (rMPC_R_6_6 * rMPC_U_2_6);

(* Gradient Vector at Horizon Step 3 *)
rMPC_GradU_3_1 :=
        (rMat_B_1_1 * rMPC_Lambda_4_1) +
        (rMat_B_2_1 * rMPC_Lambda_4_2) +
        (rMat_B_3_1 * rMPC_Lambda_4_3) +
        (rMat_B_4_1 * rMPC_Lambda_4_4) +
        (rMat_B_5_1 * rMPC_Lambda_4_5) +
        (rMat_B_6_1 * rMPC_Lambda_4_6) +
        (rMat_B_7_1 * rMPC_Lambda_4_7) +
        (rMat_B_8_1 * rMPC_Lambda_4_8) +
        (rMPC_R_1_1 * rMPC_U_3_1) +
        (rMPC_R_1_2 * rMPC_U_3_2) +
        (rMPC_R_1_3 * rMPC_U_3_3) +
        (rMPC_R_1_4 * rMPC_U_3_4) +
        (rMPC_R_1_5 * rMPC_U_3_5) +
        (rMPC_R_1_6 * rMPC_U_3_6);
rMPC_GradU_3_2 :=
        (rMat_B_1_2 * rMPC_Lambda_4_1) +
        (rMat_B_2_2 * rMPC_Lambda_4_2) +
        (rMat_B_3_2 * rMPC_Lambda_4_3) +
        (rMat_B_4_2 * rMPC_Lambda_4_4) +
        (rMat_B_5_2 * rMPC_Lambda_4_5) +
        (rMat_B_6_2 * rMPC_Lambda_4_6) +
        (rMat_B_7_2 * rMPC_Lambda_4_7) +
        (rMat_B_8_2 * rMPC_Lambda_4_8) +
        (rMPC_R_2_1 * rMPC_U_3_1) +
        (rMPC_R_2_2 * rMPC_U_3_2) +
        (rMPC_R_2_3 * rMPC_U_3_3) +
        (rMPC_R_2_4 * rMPC_U_3_4) +
        (rMPC_R_2_5 * rMPC_U_3_5) +
        (rMPC_R_2_6 * rMPC_U_3_6);
rMPC_GradU_3_3 :=
        (rMat_B_1_3 * rMPC_Lambda_4_1) +
        (rMat_B_2_3 * rMPC_Lambda_4_2) +
        (rMat_B_3_3 * rMPC_Lambda_4_3) +
        (rMat_B_4_3 * rMPC_Lambda_4_4) +
        (rMat_B_5_3 * rMPC_Lambda_4_5) +
        (rMat_B_6_3 * rMPC_Lambda_4_6) +
        (rMat_B_7_3 * rMPC_Lambda_4_7) +
        (rMat_B_8_3 * rMPC_Lambda_4_8) +
        (rMPC_R_3_1 * rMPC_U_3_1) +
        (rMPC_R_3_2 * rMPC_U_3_2) +
        (rMPC_R_3_3 * rMPC_U_3_3) +
        (rMPC_R_3_4 * rMPC_U_3_4) +
        (rMPC_R_3_5 * rMPC_U_3_5) +
        (rMPC_R_3_6 * rMPC_U_3_6);
rMPC_GradU_3_4 :=
        (rMat_B_1_4 * rMPC_Lambda_4_1) +
        (rMat_B_2_4 * rMPC_Lambda_4_2) +
        (rMat_B_3_4 * rMPC_Lambda_4_3) +
        (rMat_B_4_4 * rMPC_Lambda_4_4) +
        (rMat_B_5_4 * rMPC_Lambda_4_5) +
        (rMat_B_6_4 * rMPC_Lambda_4_6) +
        (rMat_B_7_4 * rMPC_Lambda_4_7) +
        (rMat_B_8_4 * rMPC_Lambda_4_8) +
        (rMPC_R_4_1 * rMPC_U_3_1) +
        (rMPC_R_4_2 * rMPC_U_3_2) +
        (rMPC_R_4_3 * rMPC_U_3_3) +
        (rMPC_R_4_4 * rMPC_U_3_4) +
        (rMPC_R_4_5 * rMPC_U_3_5) +
        (rMPC_R_4_6 * rMPC_U_3_6);
rMPC_GradU_3_5 :=
        (rMat_B_1_5 * rMPC_Lambda_4_1) +
        (rMat_B_2_5 * rMPC_Lambda_4_2) +
        (rMat_B_3_5 * rMPC_Lambda_4_3) +
        (rMat_B_4_5 * rMPC_Lambda_4_4) +
        (rMat_B_5_5 * rMPC_Lambda_4_5) +
        (rMat_B_6_5 * rMPC_Lambda_4_6) +
        (rMat_B_7_5 * rMPC_Lambda_4_7) +
        (rMat_B_8_5 * rMPC_Lambda_4_8) +
        (rMPC_R_5_1 * rMPC_U_3_1) +
        (rMPC_R_5_2 * rMPC_U_3_2) +
        (rMPC_R_5_3 * rMPC_U_3_3) +
        (rMPC_R_5_4 * rMPC_U_3_4) +
        (rMPC_R_5_5 * rMPC_U_3_5) +
        (rMPC_R_5_6 * rMPC_U_3_6);
rMPC_GradU_3_6 :=
        (rMat_B_1_6 * rMPC_Lambda_4_1) +
        (rMat_B_2_6 * rMPC_Lambda_4_2) +
        (rMat_B_3_6 * rMPC_Lambda_4_3) +
        (rMat_B_4_6 * rMPC_Lambda_4_4) +
        (rMat_B_5_6 * rMPC_Lambda_4_5) +
        (rMat_B_6_6 * rMPC_Lambda_4_6) +
        (rMat_B_7_6 * rMPC_Lambda_4_7) +
        (rMat_B_8_6 * rMPC_Lambda_4_8) +
        (rMPC_R_6_1 * rMPC_U_3_1) +
        (rMPC_R_6_2 * rMPC_U_3_2) +
        (rMPC_R_6_3 * rMPC_U_3_3) +
        (rMPC_R_6_4 * rMPC_U_3_4) +
        (rMPC_R_6_5 * rMPC_U_3_5) +
        (rMPC_R_6_6 * rMPC_U_3_6);

(* Gradient Vector at Horizon Step 4 *)
rMPC_GradU_4_1 :=
        (rMat_B_1_1 * rMPC_Lambda_5_1) +
        (rMat_B_2_1 * rMPC_Lambda_5_2) +
        (rMat_B_3_1 * rMPC_Lambda_5_3) +
        (rMat_B_4_1 * rMPC_Lambda_5_4) +
        (rMat_B_5_1 * rMPC_Lambda_5_5) +
        (rMat_B_6_1 * rMPC_Lambda_5_6) +
        (rMat_B_7_1 * rMPC_Lambda_5_7) +
        (rMat_B_8_1 * rMPC_Lambda_5_8) +
        (rMPC_R_1_1 * rMPC_U_4_1) +
        (rMPC_R_1_2 * rMPC_U_4_2) +
        (rMPC_R_1_3 * rMPC_U_4_3) +
        (rMPC_R_1_4 * rMPC_U_4_4) +
        (rMPC_R_1_5 * rMPC_U_4_5) +
        (rMPC_R_1_6 * rMPC_U_4_6);
rMPC_GradU_4_2 :=
        (rMat_B_1_2 * rMPC_Lambda_5_1) +
        (rMat_B_2_2 * rMPC_Lambda_5_2) +
        (rMat_B_3_2 * rMPC_Lambda_5_3) +
        (rMat_B_4_2 * rMPC_Lambda_5_4) +
        (rMat_B_5_2 * rMPC_Lambda_5_5) +
        (rMat_B_6_2 * rMPC_Lambda_5_6) +
        (rMat_B_7_2 * rMPC_Lambda_5_7) +
        (rMat_B_8_2 * rMPC_Lambda_5_8) +
        (rMPC_R_2_1 * rMPC_U_4_1) +
        (rMPC_R_2_2 * rMPC_U_4_2) +
        (rMPC_R_2_3 * rMPC_U_4_3) +
        (rMPC_R_2_4 * rMPC_U_4_4) +
        (rMPC_R_2_5 * rMPC_U_4_5) +
        (rMPC_R_2_6 * rMPC_U_4_6);
rMPC_GradU_4_3 :=
        (rMat_B_1_3 * rMPC_Lambda_5_1) +
        (rMat_B_2_3 * rMPC_Lambda_5_2) +
        (rMat_B_3_3 * rMPC_Lambda_5_3) +
        (rMat_B_4_3 * rMPC_Lambda_5_4) +
        (rMat_B_5_3 * rMPC_Lambda_5_5) +
        (rMat_B_6_3 * rMPC_Lambda_5_6) +
        (rMat_B_7_3 * rMPC_Lambda_5_7) +
        (rMat_B_8_3 * rMPC_Lambda_5_8) +
        (rMPC_R_3_1 * rMPC_U_4_1) +
        (rMPC_R_3_2 * rMPC_U_4_2) +
        (rMPC_R_3_3 * rMPC_U_4_3) +
        (rMPC_R_3_4 * rMPC_U_4_4) +
        (rMPC_R_3_5 * rMPC_U_4_5) +
        (rMPC_R_3_6 * rMPC_U_4_6);
rMPC_GradU_4_4 :=
        (rMat_B_1_4 * rMPC_Lambda_5_1) +
        (rMat_B_2_4 * rMPC_Lambda_5_2) +
        (rMat_B_3_4 * rMPC_Lambda_5_3) +
        (rMat_B_4_4 * rMPC_Lambda_5_4) +
        (rMat_B_5_4 * rMPC_Lambda_5_5) +
        (rMat_B_6_4 * rMPC_Lambda_5_6) +
        (rMat_B_7_4 * rMPC_Lambda_5_7) +
        (rMat_B_8_4 * rMPC_Lambda_5_8) +
        (rMPC_R_4_1 * rMPC_U_4_1) +
        (rMPC_R_4_2 * rMPC_U_4_2) +
        (rMPC_R_4_3 * rMPC_U_4_3) +
        (rMPC_R_4_4 * rMPC_U_4_4) +
        (rMPC_R_4_5 * rMPC_U_4_5) +
        (rMPC_R_4_6 * rMPC_U_4_6);
rMPC_GradU_4_5 :=
        (rMat_B_1_5 * rMPC_Lambda_5_1) +
        (rMat_B_2_5 * rMPC_Lambda_5_2) +
        (rMat_B_3_5 * rMPC_Lambda_5_3) +
        (rMat_B_4_5 * rMPC_Lambda_5_4) +
        (rMat_B_5_5 * rMPC_Lambda_5_5) +
        (rMat_B_6_5 * rMPC_Lambda_5_6) +
        (rMat_B_7_5 * rMPC_Lambda_5_7) +
        (rMat_B_8_5 * rMPC_Lambda_5_8) +
        (rMPC_R_5_1 * rMPC_U_4_1) +
        (rMPC_R_5_2 * rMPC_U_4_2) +
        (rMPC_R_5_3 * rMPC_U_4_3) +
        (rMPC_R_5_4 * rMPC_U_4_4) +
        (rMPC_R_5_5 * rMPC_U_4_5) +
        (rMPC_R_5_6 * rMPC_U_4_6);
rMPC_GradU_4_6 :=
        (rMat_B_1_6 * rMPC_Lambda_5_1) +
        (rMat_B_2_6 * rMPC_Lambda_5_2) +
        (rMat_B_3_6 * rMPC_Lambda_5_3) +
        (rMat_B_4_6 * rMPC_Lambda_5_4) +
        (rMat_B_5_6 * rMPC_Lambda_5_5) +
        (rMat_B_6_6 * rMPC_Lambda_5_6) +
        (rMat_B_7_6 * rMPC_Lambda_5_7) +
        (rMat_B_8_6 * rMPC_Lambda_5_8) +
        (rMPC_R_6_1 * rMPC_U_4_1) +
        (rMPC_R_6_2 * rMPC_U_4_2) +
        (rMPC_R_6_3 * rMPC_U_4_3) +
        (rMPC_R_6_4 * rMPC_U_4_4) +
        (rMPC_R_6_5 * rMPC_U_4_5) +
        (rMPC_R_6_6 * rMPC_U_4_6);

(* Gradient Vector at Horizon Step 5 *)
rMPC_GradU_5_1 :=
        (rMat_B_1_1 * rMPC_Lambda_6_1) +
        (rMat_B_2_1 * rMPC_Lambda_6_2) +
        (rMat_B_3_1 * rMPC_Lambda_6_3) +
        (rMat_B_4_1 * rMPC_Lambda_6_4) +
        (rMat_B_5_1 * rMPC_Lambda_6_5) +
        (rMat_B_6_1 * rMPC_Lambda_6_6) +
        (rMat_B_7_1 * rMPC_Lambda_6_7) +
        (rMat_B_8_1 * rMPC_Lambda_6_8) +
        (rMPC_R_1_1 * rMPC_U_5_1) +
        (rMPC_R_1_2 * rMPC_U_5_2) +
        (rMPC_R_1_3 * rMPC_U_5_3) +
        (rMPC_R_1_4 * rMPC_U_5_4) +
        (rMPC_R_1_5 * rMPC_U_5_5) +
        (rMPC_R_1_6 * rMPC_U_5_6);
rMPC_GradU_5_2 :=
        (rMat_B_1_2 * rMPC_Lambda_6_1) +
        (rMat_B_2_2 * rMPC_Lambda_6_2) +
        (rMat_B_3_2 * rMPC_Lambda_6_3) +
        (rMat_B_4_2 * rMPC_Lambda_6_4) +
        (rMat_B_5_2 * rMPC_Lambda_6_5) +
        (rMat_B_6_2 * rMPC_Lambda_6_6) +
        (rMat_B_7_2 * rMPC_Lambda_6_7) +
        (rMat_B_8_2 * rMPC_Lambda_6_8) +
        (rMPC_R_2_1 * rMPC_U_5_1) +
        (rMPC_R_2_2 * rMPC_U_5_2) +
        (rMPC_R_2_3 * rMPC_U_5_3) +
        (rMPC_R_2_4 * rMPC_U_5_4) +
        (rMPC_R_2_5 * rMPC_U_5_5) +
        (rMPC_R_2_6 * rMPC_U_5_6);
rMPC_GradU_5_3 :=
        (rMat_B_1_3 * rMPC_Lambda_6_1) +
        (rMat_B_2_3 * rMPC_Lambda_6_2) +
        (rMat_B_3_3 * rMPC_Lambda_6_3) +
        (rMat_B_4_3 * rMPC_Lambda_6_4) +
        (rMat_B_5_3 * rMPC_Lambda_6_5) +
        (rMat_B_6_3 * rMPC_Lambda_6_6) +
        (rMat_B_7_3 * rMPC_Lambda_6_7) +
        (rMat_B_8_3 * rMPC_Lambda_6_8) +
        (rMPC_R_3_1 * rMPC_U_5_1) +
        (rMPC_R_3_2 * rMPC_U_5_2) +
        (rMPC_R_3_3 * rMPC_U_5_3) +
        (rMPC_R_3_4 * rMPC_U_5_4) +
        (rMPC_R_3_5 * rMPC_U_5_5) +
        (rMPC_R_3_6 * rMPC_U_5_6);
rMPC_GradU_5_4 :=
        (rMat_B_1_4 * rMPC_Lambda_6_1) +
        (rMat_B_2_4 * rMPC_Lambda_6_2) +
        (rMat_B_3_4 * rMPC_Lambda_6_3) +
        (rMat_B_4_4 * rMPC_Lambda_6_4) +
        (rMat_B_5_4 * rMPC_Lambda_6_5) +
        (rMat_B_6_4 * rMPC_Lambda_6_6) +
        (rMat_B_7_4 * rMPC_Lambda_6_7) +
        (rMat_B_8_4 * rMPC_Lambda_6_8) +
        (rMPC_R_4_1 * rMPC_U_5_1) +
        (rMPC_R_4_2 * rMPC_U_5_2) +
        (rMPC_R_4_3 * rMPC_U_5_3) +
        (rMPC_R_4_4 * rMPC_U_5_4) +
        (rMPC_R_4_5 * rMPC_U_5_5) +
        (rMPC_R_4_6 * rMPC_U_5_6);
rMPC_GradU_5_5 :=
        (rMat_B_1_5 * rMPC_Lambda_6_1) +
        (rMat_B_2_5 * rMPC_Lambda_6_2) +
        (rMat_B_3_5 * rMPC_Lambda_6_3) +
        (rMat_B_4_5 * rMPC_Lambda_6_4) +
        (rMat_B_5_5 * rMPC_Lambda_6_5) +
        (rMat_B_6_5 * rMPC_Lambda_6_6) +
        (rMat_B_7_5 * rMPC_Lambda_6_7) +
        (rMat_B_8_5 * rMPC_Lambda_6_8) +
        (rMPC_R_5_1 * rMPC_U_5_1) +
        (rMPC_R_5_2 * rMPC_U_5_2) +
        (rMPC_R_5_3 * rMPC_U_5_3) +
        (rMPC_R_5_4 * rMPC_U_5_4) +
        (rMPC_R_5_5 * rMPC_U_5_5) +
        (rMPC_R_5_6 * rMPC_U_5_6);
rMPC_GradU_5_6 :=
        (rMat_B_1_6 * rMPC_Lambda_6_1) +
        (rMat_B_2_6 * rMPC_Lambda_6_2) +
        (rMat_B_3_6 * rMPC_Lambda_6_3) +
        (rMat_B_4_6 * rMPC_Lambda_6_4) +
        (rMat_B_5_6 * rMPC_Lambda_6_5) +
        (rMat_B_6_6 * rMPC_Lambda_6_6) +
        (rMat_B_7_6 * rMPC_Lambda_6_7) +
        (rMat_B_8_6 * rMPC_Lambda_6_8) +
        (rMPC_R_6_1 * rMPC_U_5_1) +
        (rMPC_R_6_2 * rMPC_U_5_2) +
        (rMPC_R_6_3 * rMPC_U_5_3) +
        (rMPC_R_6_4 * rMPC_U_5_4) +
        (rMPC_R_6_5 * rMPC_U_5_5) +
        (rMPC_R_6_6 * rMPC_U_5_6);

(* Gradient Vector at Horizon Step 6 *)
rMPC_GradU_6_1 :=
        (rMat_B_1_1 * rMPC_Lambda_7_1) +
        (rMat_B_2_1 * rMPC_Lambda_7_2) +
        (rMat_B_3_1 * rMPC_Lambda_7_3) +
        (rMat_B_4_1 * rMPC_Lambda_7_4) +
        (rMat_B_5_1 * rMPC_Lambda_7_5) +
        (rMat_B_6_1 * rMPC_Lambda_7_6) +
        (rMat_B_7_1 * rMPC_Lambda_7_7) +
        (rMat_B_8_1 * rMPC_Lambda_7_8) +
        (rMPC_R_1_1 * rMPC_U_6_1) +
        (rMPC_R_1_2 * rMPC_U_6_2) +
        (rMPC_R_1_3 * rMPC_U_6_3) +
        (rMPC_R_1_4 * rMPC_U_6_4) +
        (rMPC_R_1_5 * rMPC_U_6_5) +
        (rMPC_R_1_6 * rMPC_U_6_6);
rMPC_GradU_6_2 :=
        (rMat_B_1_2 * rMPC_Lambda_7_1) +
        (rMat_B_2_2 * rMPC_Lambda_7_2) +
        (rMat_B_3_2 * rMPC_Lambda_7_3) +
        (rMat_B_4_2 * rMPC_Lambda_7_4) +
        (rMat_B_5_2 * rMPC_Lambda_7_5) +
        (rMat_B_6_2 * rMPC_Lambda_7_6) +
        (rMat_B_7_2 * rMPC_Lambda_7_7) +
        (rMat_B_8_2 * rMPC_Lambda_7_8) +
        (rMPC_R_2_1 * rMPC_U_6_1) +
        (rMPC_R_2_2 * rMPC_U_6_2) +
        (rMPC_R_2_3 * rMPC_U_6_3) +
        (rMPC_R_2_4 * rMPC_U_6_4) +
        (rMPC_R_2_5 * rMPC_U_6_5) +
        (rMPC_R_2_6 * rMPC_U_6_6);
rMPC_GradU_6_3 :=
        (rMat_B_1_3 * rMPC_Lambda_7_1) +
        (rMat_B_2_3 * rMPC_Lambda_7_2) +
        (rMat_B_3_3 * rMPC_Lambda_7_3) +
        (rMat_B_4_3 * rMPC_Lambda_7_4) +
        (rMat_B_5_3 * rMPC_Lambda_7_5) +
        (rMat_B_6_3 * rMPC_Lambda_7_6) +
        (rMat_B_7_3 * rMPC_Lambda_7_7) +
        (rMat_B_8_3 * rMPC_Lambda_7_8) +
        (rMPC_R_3_1 * rMPC_U_6_1) +
        (rMPC_R_3_2 * rMPC_U_6_2) +
        (rMPC_R_3_3 * rMPC_U_6_3) +
        (rMPC_R_3_4 * rMPC_U_6_4) +
        (rMPC_R_3_5 * rMPC_U_6_5) +
        (rMPC_R_3_6 * rMPC_U_6_6);
rMPC_GradU_6_4 :=
        (rMat_B_1_4 * rMPC_Lambda_7_1) +
        (rMat_B_2_4 * rMPC_Lambda_7_2) +
        (rMat_B_3_4 * rMPC_Lambda_7_3) +
        (rMat_B_4_4 * rMPC_Lambda_7_4) +
        (rMat_B_5_4 * rMPC_Lambda_7_5) +
        (rMat_B_6_4 * rMPC_Lambda_7_6) +
        (rMat_B_7_4 * rMPC_Lambda_7_7) +
        (rMat_B_8_4 * rMPC_Lambda_7_8) +
        (rMPC_R_4_1 * rMPC_U_6_1) +
        (rMPC_R_4_2 * rMPC_U_6_2) +
        (rMPC_R_4_3 * rMPC_U_6_3) +
        (rMPC_R_4_4 * rMPC_U_6_4) +
        (rMPC_R_4_5 * rMPC_U_6_5) +
        (rMPC_R_4_6 * rMPC_U_6_6);
rMPC_GradU_6_5 :=
        (rMat_B_1_5 * rMPC_Lambda_7_1) +
        (rMat_B_2_5 * rMPC_Lambda_7_2) +
        (rMat_B_3_5 * rMPC_Lambda_7_3) +
        (rMat_B_4_5 * rMPC_Lambda_7_4) +
        (rMat_B_5_5 * rMPC_Lambda_7_5) +
        (rMat_B_6_5 * rMPC_Lambda_7_6) +
        (rMat_B_7_5 * rMPC_Lambda_7_7) +
        (rMat_B_8_5 * rMPC_Lambda_7_8) +
        (rMPC_R_5_1 * rMPC_U_6_1) +
        (rMPC_R_5_2 * rMPC_U_6_2) +
        (rMPC_R_5_3 * rMPC_U_6_3) +
        (rMPC_R_5_4 * rMPC_U_6_4) +
        (rMPC_R_5_5 * rMPC_U_6_5) +
        (rMPC_R_5_6 * rMPC_U_6_6);
rMPC_GradU_6_6 :=
        (rMat_B_1_6 * rMPC_Lambda_7_1) +
        (rMat_B_2_6 * rMPC_Lambda_7_2) +
        (rMat_B_3_6 * rMPC_Lambda_7_3) +
        (rMat_B_4_6 * rMPC_Lambda_7_4) +
        (rMat_B_5_6 * rMPC_Lambda_7_5) +
        (rMat_B_6_6 * rMPC_Lambda_7_6) +
        (rMat_B_7_6 * rMPC_Lambda_7_7) +
        (rMat_B_8_6 * rMPC_Lambda_7_8) +
        (rMPC_R_6_1 * rMPC_U_6_1) +
        (rMPC_R_6_2 * rMPC_U_6_2) +
        (rMPC_R_6_3 * rMPC_U_6_3) +
        (rMPC_R_6_4 * rMPC_U_6_4) +
        (rMPC_R_6_5 * rMPC_U_6_5) +
        (rMPC_R_6_6 * rMPC_U_6_6);

(* Gradient Vector at Horizon Step 7 *)
rMPC_GradU_7_1 :=
        (rMat_B_1_1 * rMPC_Lambda_8_1) +
        (rMat_B_2_1 * rMPC_Lambda_8_2) +
        (rMat_B_3_1 * rMPC_Lambda_8_3) +
        (rMat_B_4_1 * rMPC_Lambda_8_4) +
        (rMat_B_5_1 * rMPC_Lambda_8_5) +
        (rMat_B_6_1 * rMPC_Lambda_8_6) +
        (rMat_B_7_1 * rMPC_Lambda_8_7) +
        (rMat_B_8_1 * rMPC_Lambda_8_8) +
        (rMPC_R_1_1 * rMPC_U_7_1) +
        (rMPC_R_1_2 * rMPC_U_7_2) +
        (rMPC_R_1_3 * rMPC_U_7_3) +
        (rMPC_R_1_4 * rMPC_U_7_4) +
        (rMPC_R_1_5 * rMPC_U_7_5) +
        (rMPC_R_1_6 * rMPC_U_7_6);
rMPC_GradU_7_2 :=
        (rMat_B_1_2 * rMPC_Lambda_8_1) +
        (rMat_B_2_2 * rMPC_Lambda_8_2) +
        (rMat_B_3_2 * rMPC_Lambda_8_3) +
        (rMat_B_4_2 * rMPC_Lambda_8_4) +
        (rMat_B_5_2 * rMPC_Lambda_8_5) +
        (rMat_B_6_2 * rMPC_Lambda_8_6) +
        (rMat_B_7_2 * rMPC_Lambda_8_7) +
        (rMat_B_8_2 * rMPC_Lambda_8_8) +
        (rMPC_R_2_1 * rMPC_U_7_1) +
        (rMPC_R_2_2 * rMPC_U_7_2) +
        (rMPC_R_2_3 * rMPC_U_7_3) +
        (rMPC_R_2_4 * rMPC_U_7_4) +
        (rMPC_R_2_5 * rMPC_U_7_5) +
        (rMPC_R_2_6 * rMPC_U_7_6);
rMPC_GradU_7_3 :=
        (rMat_B_1_3 * rMPC_Lambda_8_1) +
        (rMat_B_2_3 * rMPC_Lambda_8_2) +
        (rMat_B_3_3 * rMPC_Lambda_8_3) +
        (rMat_B_4_3 * rMPC_Lambda_8_4) +
        (rMat_B_5_3 * rMPC_Lambda_8_5) +
        (rMat_B_6_3 * rMPC_Lambda_8_6) +
        (rMat_B_7_3 * rMPC_Lambda_8_7) +
        (rMat_B_8_3 * rMPC_Lambda_8_8) +
        (rMPC_R_3_1 * rMPC_U_7_1) +
        (rMPC_R_3_2 * rMPC_U_7_2) +
        (rMPC_R_3_3 * rMPC_U_7_3) +
        (rMPC_R_3_4 * rMPC_U_7_4) +
        (rMPC_R_3_5 * rMPC_U_7_5) +
        (rMPC_R_3_6 * rMPC_U_7_6);
rMPC_GradU_7_4 :=
        (rMat_B_1_4 * rMPC_Lambda_8_1) +
        (rMat_B_2_4 * rMPC_Lambda_8_2) +
        (rMat_B_3_4 * rMPC_Lambda_8_3) +
        (rMat_B_4_4 * rMPC_Lambda_8_4) +
        (rMat_B_5_4 * rMPC_Lambda_8_5) +
        (rMat_B_6_4 * rMPC_Lambda_8_6) +
        (rMat_B_7_4 * rMPC_Lambda_8_7) +
        (rMat_B_8_4 * rMPC_Lambda_8_8) +
        (rMPC_R_4_1 * rMPC_U_7_1) +
        (rMPC_R_4_2 * rMPC_U_7_2) +
        (rMPC_R_4_3 * rMPC_U_7_3) +
        (rMPC_R_4_4 * rMPC_U_7_4) +
        (rMPC_R_4_5 * rMPC_U_7_5) +
        (rMPC_R_4_6 * rMPC_U_7_6);
rMPC_GradU_7_5 :=
        (rMat_B_1_5 * rMPC_Lambda_8_1) +
        (rMat_B_2_5 * rMPC_Lambda_8_2) +
        (rMat_B_3_5 * rMPC_Lambda_8_3) +
        (rMat_B_4_5 * rMPC_Lambda_8_4) +
        (rMat_B_5_5 * rMPC_Lambda_8_5) +
        (rMat_B_6_5 * rMPC_Lambda_8_6) +
        (rMat_B_7_5 * rMPC_Lambda_8_7) +
        (rMat_B_8_5 * rMPC_Lambda_8_8) +
        (rMPC_R_5_1 * rMPC_U_7_1) +
        (rMPC_R_5_2 * rMPC_U_7_2) +
        (rMPC_R_5_3 * rMPC_U_7_3) +
        (rMPC_R_5_4 * rMPC_U_7_4) +
        (rMPC_R_5_5 * rMPC_U_7_5) +
        (rMPC_R_5_6 * rMPC_U_7_6);
rMPC_GradU_7_6 :=
        (rMat_B_1_6 * rMPC_Lambda_8_1) +
        (rMat_B_2_6 * rMPC_Lambda_8_2) +
        (rMat_B_3_6 * rMPC_Lambda_8_3) +
        (rMat_B_4_6 * rMPC_Lambda_8_4) +
        (rMat_B_5_6 * rMPC_Lambda_8_5) +
        (rMat_B_6_6 * rMPC_Lambda_8_6) +
        (rMat_B_7_6 * rMPC_Lambda_8_7) +
        (rMat_B_8_6 * rMPC_Lambda_8_8) +
        (rMPC_R_6_1 * rMPC_U_7_1) +
        (rMPC_R_6_2 * rMPC_U_7_2) +
        (rMPC_R_6_3 * rMPC_U_7_3) +
        (rMPC_R_6_4 * rMPC_U_7_4) +
        (rMPC_R_6_5 * rMPC_U_7_5) +
        (rMPC_R_6_6 * rMPC_U_7_6);

(* Step 4.1.5: Projected Gradient Descent Update with Physical Clamping (k=0..7) *)
(* Update Control Inputs at Horizon Step 0 *)
rMPC_U_0_1 := rMPC_U_0_1 - (0.015 * rMPC_GradU_0_1); (* Spindle Speed [rpm] *)
IF rMPC_U_0_1 < 0.0 THEN
    rMPC_U_0_1 := 0.0;
ELSIF rMPC_U_0_1 > 4500.0 THEN
    rMPC_U_0_1 := 4500.0;
END_IF;
rMPC_U_0_2 := rMPC_U_0_2 - (0.015 * rMPC_GradU_0_2); (* Megasonic RF Power [W] *)
IF rMPC_U_0_2 < 0.0 THEN
    rMPC_U_0_2 := 0.0;
ELSIF rMPC_U_0_2 > 250.0 THEN
    rMPC_U_0_2 := 250.0;
END_IF;
rMPC_U_0_3 := rMPC_U_0_3 - (0.015 * rMPC_GradU_0_3); (* Chemical Dispense Flow [ml/min] *)
IF rMPC_U_0_3 < 0.0 THEN
    rMPC_U_0_3 := 0.0;
ELSIF rMPC_U_0_3 > 2500.0 THEN
    rMPC_U_0_3 := 2500.0;
END_IF;
rMPC_U_0_4 := rMPC_U_0_4 - (0.015 * rMPC_GradU_0_4); (* Arm Radial Position [mm] *)
IF rMPC_U_0_4 < 0.0 THEN
    rMPC_U_0_4 := 0.0;
ELSIF rMPC_U_0_4 > 160.0 THEN
    rMPC_U_0_4 := 160.0;
END_IF;
rMPC_U_0_5 := rMPC_U_0_5 - (0.015 * rMPC_GradU_0_5); (* IPA Vapor Mass Flow [slm] *)
IF rMPC_U_0_5 < 0.0 THEN
    rMPC_U_0_5 := 0.0;
ELSIF rMPC_U_0_5 > 30.0 THEN
    rMPC_U_0_5 := 30.0;
END_IF;
rMPC_U_0_6 := rMPC_U_0_6 - (0.015 * rMPC_GradU_0_6); (* Chamber Exhaust Differential [mbar] *)
IF rMPC_U_0_6 < -25.0 THEN
    rMPC_U_0_6 := -25.0;
ELSIF rMPC_U_0_6 > 0.0 THEN
    rMPC_U_0_6 := 0.0;
END_IF;

(* Update Control Inputs at Horizon Step 1 *)
rMPC_U_1_1 := rMPC_U_1_1 - (0.015 * rMPC_GradU_1_1); (* Spindle Speed [rpm] *)
IF rMPC_U_1_1 < 0.0 THEN
    rMPC_U_1_1 := 0.0;
ELSIF rMPC_U_1_1 > 4500.0 THEN
    rMPC_U_1_1 := 4500.0;
END_IF;
rMPC_U_1_2 := rMPC_U_1_2 - (0.015 * rMPC_GradU_1_2); (* Megasonic RF Power [W] *)
IF rMPC_U_1_2 < 0.0 THEN
    rMPC_U_1_2 := 0.0;
ELSIF rMPC_U_1_2 > 250.0 THEN
    rMPC_U_1_2 := 250.0;
END_IF;
rMPC_U_1_3 := rMPC_U_1_3 - (0.015 * rMPC_GradU_1_3); (* Chemical Dispense Flow [ml/min] *)
IF rMPC_U_1_3 < 0.0 THEN
    rMPC_U_1_3 := 0.0;
ELSIF rMPC_U_1_3 > 2500.0 THEN
    rMPC_U_1_3 := 2500.0;
END_IF;
rMPC_U_1_4 := rMPC_U_1_4 - (0.015 * rMPC_GradU_1_4); (* Arm Radial Position [mm] *)
IF rMPC_U_1_4 < 0.0 THEN
    rMPC_U_1_4 := 0.0;
ELSIF rMPC_U_1_4 > 160.0 THEN
    rMPC_U_1_4 := 160.0;
END_IF;
rMPC_U_1_5 := rMPC_U_1_5 - (0.015 * rMPC_GradU_1_5); (* IPA Vapor Mass Flow [slm] *)
IF rMPC_U_1_5 < 0.0 THEN
    rMPC_U_1_5 := 0.0;
ELSIF rMPC_U_1_5 > 30.0 THEN
    rMPC_U_1_5 := 30.0;
END_IF;
rMPC_U_1_6 := rMPC_U_1_6 - (0.015 * rMPC_GradU_1_6); (* Chamber Exhaust Differential [mbar] *)
IF rMPC_U_1_6 < -25.0 THEN
    rMPC_U_1_6 := -25.0;
ELSIF rMPC_U_1_6 > 0.0 THEN
    rMPC_U_1_6 := 0.0;
END_IF;

(* Update Control Inputs at Horizon Step 2 *)
rMPC_U_2_1 := rMPC_U_2_1 - (0.015 * rMPC_GradU_2_1); (* Spindle Speed [rpm] *)
IF rMPC_U_2_1 < 0.0 THEN
    rMPC_U_2_1 := 0.0;
ELSIF rMPC_U_2_1 > 4500.0 THEN
    rMPC_U_2_1 := 4500.0;
END_IF;
rMPC_U_2_2 := rMPC_U_2_2 - (0.015 * rMPC_GradU_2_2); (* Megasonic RF Power [W] *)
IF rMPC_U_2_2 < 0.0 THEN
    rMPC_U_2_2 := 0.0;
ELSIF rMPC_U_2_2 > 250.0 THEN
    rMPC_U_2_2 := 250.0;
END_IF;
rMPC_U_2_3 := rMPC_U_2_3 - (0.015 * rMPC_GradU_2_3); (* Chemical Dispense Flow [ml/min] *)
IF rMPC_U_2_3 < 0.0 THEN
    rMPC_U_2_3 := 0.0;
ELSIF rMPC_U_2_3 > 2500.0 THEN
    rMPC_U_2_3 := 2500.0;
END_IF;
rMPC_U_2_4 := rMPC_U_2_4 - (0.015 * rMPC_GradU_2_4); (* Arm Radial Position [mm] *)
IF rMPC_U_2_4 < 0.0 THEN
    rMPC_U_2_4 := 0.0;
ELSIF rMPC_U_2_4 > 160.0 THEN
    rMPC_U_2_4 := 160.0;
END_IF;
rMPC_U_2_5 := rMPC_U_2_5 - (0.015 * rMPC_GradU_2_5); (* IPA Vapor Mass Flow [slm] *)
IF rMPC_U_2_5 < 0.0 THEN
    rMPC_U_2_5 := 0.0;
ELSIF rMPC_U_2_5 > 30.0 THEN
    rMPC_U_2_5 := 30.0;
END_IF;
rMPC_U_2_6 := rMPC_U_2_6 - (0.015 * rMPC_GradU_2_6); (* Chamber Exhaust Differential [mbar] *)
IF rMPC_U_2_6 < -25.0 THEN
    rMPC_U_2_6 := -25.0;
ELSIF rMPC_U_2_6 > 0.0 THEN
    rMPC_U_2_6 := 0.0;
END_IF;

(* Update Control Inputs at Horizon Step 3 *)
rMPC_U_3_1 := rMPC_U_3_1 - (0.015 * rMPC_GradU_3_1); (* Spindle Speed [rpm] *)
IF rMPC_U_3_1 < 0.0 THEN
    rMPC_U_3_1 := 0.0;
ELSIF rMPC_U_3_1 > 4500.0 THEN
    rMPC_U_3_1 := 4500.0;
END_IF;
rMPC_U_3_2 := rMPC_U_3_2 - (0.015 * rMPC_GradU_3_2); (* Megasonic RF Power [W] *)
IF rMPC_U_3_2 < 0.0 THEN
    rMPC_U_3_2 := 0.0;
ELSIF rMPC_U_3_2 > 250.0 THEN
    rMPC_U_3_2 := 250.0;
END_IF;
rMPC_U_3_3 := rMPC_U_3_3 - (0.015 * rMPC_GradU_3_3); (* Chemical Dispense Flow [ml/min] *)
IF rMPC_U_3_3 < 0.0 THEN
    rMPC_U_3_3 := 0.0;
ELSIF rMPC_U_3_3 > 2500.0 THEN
    rMPC_U_3_3 := 2500.0;
END_IF;
rMPC_U_3_4 := rMPC_U_3_4 - (0.015 * rMPC_GradU_3_4); (* Arm Radial Position [mm] *)
IF rMPC_U_3_4 < 0.0 THEN
    rMPC_U_3_4 := 0.0;
ELSIF rMPC_U_3_4 > 160.0 THEN
    rMPC_U_3_4 := 160.0;
END_IF;
rMPC_U_3_5 := rMPC_U_3_5 - (0.015 * rMPC_GradU_3_5); (* IPA Vapor Mass Flow [slm] *)
IF rMPC_U_3_5 < 0.0 THEN
    rMPC_U_3_5 := 0.0;
ELSIF rMPC_U_3_5 > 30.0 THEN
    rMPC_U_3_5 := 30.0;
END_IF;
rMPC_U_3_6 := rMPC_U_3_6 - (0.015 * rMPC_GradU_3_6); (* Chamber Exhaust Differential [mbar] *)
IF rMPC_U_3_6 < -25.0 THEN
    rMPC_U_3_6 := -25.0;
ELSIF rMPC_U_3_6 > 0.0 THEN
    rMPC_U_3_6 := 0.0;
END_IF;

(* Update Control Inputs at Horizon Step 4 *)
rMPC_U_4_1 := rMPC_U_4_1 - (0.015 * rMPC_GradU_4_1); (* Spindle Speed [rpm] *)
IF rMPC_U_4_1 < 0.0 THEN
    rMPC_U_4_1 := 0.0;
ELSIF rMPC_U_4_1 > 4500.0 THEN
    rMPC_U_4_1 := 4500.0;
END_IF;
rMPC_U_4_2 := rMPC_U_4_2 - (0.015 * rMPC_GradU_4_2); (* Megasonic RF Power [W] *)
IF rMPC_U_4_2 < 0.0 THEN
    rMPC_U_4_2 := 0.0;
ELSIF rMPC_U_4_2 > 250.0 THEN
    rMPC_U_4_2 := 250.0;
END_IF;
rMPC_U_4_3 := rMPC_U_4_3 - (0.015 * rMPC_GradU_4_3); (* Chemical Dispense Flow [ml/min] *)
IF rMPC_U_4_3 < 0.0 THEN
    rMPC_U_4_3 := 0.0;
ELSIF rMPC_U_4_3 > 2500.0 THEN
    rMPC_U_4_3 := 2500.0;
END_IF;
rMPC_U_4_4 := rMPC_U_4_4 - (0.015 * rMPC_GradU_4_4); (* Arm Radial Position [mm] *)
IF rMPC_U_4_4 < 0.0 THEN
    rMPC_U_4_4 := 0.0;
ELSIF rMPC_U_4_4 > 160.0 THEN
    rMPC_U_4_4 := 160.0;
END_IF;
rMPC_U_4_5 := rMPC_U_4_5 - (0.015 * rMPC_GradU_4_5); (* IPA Vapor Mass Flow [slm] *)
IF rMPC_U_4_5 < 0.0 THEN
    rMPC_U_4_5 := 0.0;
ELSIF rMPC_U_4_5 > 30.0 THEN
    rMPC_U_4_5 := 30.0;
END_IF;
rMPC_U_4_6 := rMPC_U_4_6 - (0.015 * rMPC_GradU_4_6); (* Chamber Exhaust Differential [mbar] *)
IF rMPC_U_4_6 < -25.0 THEN
    rMPC_U_4_6 := -25.0;
ELSIF rMPC_U_4_6 > 0.0 THEN
    rMPC_U_4_6 := 0.0;
END_IF;

(* Update Control Inputs at Horizon Step 5 *)
rMPC_U_5_1 := rMPC_U_5_1 - (0.015 * rMPC_GradU_5_1); (* Spindle Speed [rpm] *)
IF rMPC_U_5_1 < 0.0 THEN
    rMPC_U_5_1 := 0.0;
ELSIF rMPC_U_5_1 > 4500.0 THEN
    rMPC_U_5_1 := 4500.0;
END_IF;
rMPC_U_5_2 := rMPC_U_5_2 - (0.015 * rMPC_GradU_5_2); (* Megasonic RF Power [W] *)
IF rMPC_U_5_2 < 0.0 THEN
    rMPC_U_5_2 := 0.0;
ELSIF rMPC_U_5_2 > 250.0 THEN
    rMPC_U_5_2 := 250.0;
END_IF;
rMPC_U_5_3 := rMPC_U_5_3 - (0.015 * rMPC_GradU_5_3); (* Chemical Dispense Flow [ml/min] *)
IF rMPC_U_5_3 < 0.0 THEN
    rMPC_U_5_3 := 0.0;
ELSIF rMPC_U_5_3 > 2500.0 THEN
    rMPC_U_5_3 := 2500.0;
END_IF;
rMPC_U_5_4 := rMPC_U_5_4 - (0.015 * rMPC_GradU_5_4); (* Arm Radial Position [mm] *)
IF rMPC_U_5_4 < 0.0 THEN
    rMPC_U_5_4 := 0.0;
ELSIF rMPC_U_5_4 > 160.0 THEN
    rMPC_U_5_4 := 160.0;
END_IF;
rMPC_U_5_5 := rMPC_U_5_5 - (0.015 * rMPC_GradU_5_5); (* IPA Vapor Mass Flow [slm] *)
IF rMPC_U_5_5 < 0.0 THEN
    rMPC_U_5_5 := 0.0;
ELSIF rMPC_U_5_5 > 30.0 THEN
    rMPC_U_5_5 := 30.0;
END_IF;
rMPC_U_5_6 := rMPC_U_5_6 - (0.015 * rMPC_GradU_5_6); (* Chamber Exhaust Differential [mbar] *)
IF rMPC_U_5_6 < -25.0 THEN
    rMPC_U_5_6 := -25.0;
ELSIF rMPC_U_5_6 > 0.0 THEN
    rMPC_U_5_6 := 0.0;
END_IF;

(* Update Control Inputs at Horizon Step 6 *)
rMPC_U_6_1 := rMPC_U_6_1 - (0.015 * rMPC_GradU_6_1); (* Spindle Speed [rpm] *)
IF rMPC_U_6_1 < 0.0 THEN
    rMPC_U_6_1 := 0.0;
ELSIF rMPC_U_6_1 > 4500.0 THEN
    rMPC_U_6_1 := 4500.0;
END_IF;
rMPC_U_6_2 := rMPC_U_6_2 - (0.015 * rMPC_GradU_6_2); (* Megasonic RF Power [W] *)
IF rMPC_U_6_2 < 0.0 THEN
    rMPC_U_6_2 := 0.0;
ELSIF rMPC_U_6_2 > 250.0 THEN
    rMPC_U_6_2 := 250.0;
END_IF;
rMPC_U_6_3 := rMPC_U_6_3 - (0.015 * rMPC_GradU_6_3); (* Chemical Dispense Flow [ml/min] *)
IF rMPC_U_6_3 < 0.0 THEN
    rMPC_U_6_3 := 0.0;
ELSIF rMPC_U_6_3 > 2500.0 THEN
    rMPC_U_6_3 := 2500.0;
END_IF;
rMPC_U_6_4 := rMPC_U_6_4 - (0.015 * rMPC_GradU_6_4); (* Arm Radial Position [mm] *)
IF rMPC_U_6_4 < 0.0 THEN
    rMPC_U_6_4 := 0.0;
ELSIF rMPC_U_6_4 > 160.0 THEN
    rMPC_U_6_4 := 160.0;
END_IF;
rMPC_U_6_5 := rMPC_U_6_5 - (0.015 * rMPC_GradU_6_5); (* IPA Vapor Mass Flow [slm] *)
IF rMPC_U_6_5 < 0.0 THEN
    rMPC_U_6_5 := 0.0;
ELSIF rMPC_U_6_5 > 30.0 THEN
    rMPC_U_6_5 := 30.0;
END_IF;
rMPC_U_6_6 := rMPC_U_6_6 - (0.015 * rMPC_GradU_6_6); (* Chamber Exhaust Differential [mbar] *)
IF rMPC_U_6_6 < -25.0 THEN
    rMPC_U_6_6 := -25.0;
ELSIF rMPC_U_6_6 > 0.0 THEN
    rMPC_U_6_6 := 0.0;
END_IF;

(* Update Control Inputs at Horizon Step 7 *)
rMPC_U_7_1 := rMPC_U_7_1 - (0.015 * rMPC_GradU_7_1); (* Spindle Speed [rpm] *)
IF rMPC_U_7_1 < 0.0 THEN
    rMPC_U_7_1 := 0.0;
ELSIF rMPC_U_7_1 > 4500.0 THEN
    rMPC_U_7_1 := 4500.0;
END_IF;
rMPC_U_7_2 := rMPC_U_7_2 - (0.015 * rMPC_GradU_7_2); (* Megasonic RF Power [W] *)
IF rMPC_U_7_2 < 0.0 THEN
    rMPC_U_7_2 := 0.0;
ELSIF rMPC_U_7_2 > 250.0 THEN
    rMPC_U_7_2 := 250.0;
END_IF;
rMPC_U_7_3 := rMPC_U_7_3 - (0.015 * rMPC_GradU_7_3); (* Chemical Dispense Flow [ml/min] *)
IF rMPC_U_7_3 < 0.0 THEN
    rMPC_U_7_3 := 0.0;
ELSIF rMPC_U_7_3 > 2500.0 THEN
    rMPC_U_7_3 := 2500.0;
END_IF;
rMPC_U_7_4 := rMPC_U_7_4 - (0.015 * rMPC_GradU_7_4); (* Arm Radial Position [mm] *)
IF rMPC_U_7_4 < 0.0 THEN
    rMPC_U_7_4 := 0.0;
ELSIF rMPC_U_7_4 > 160.0 THEN
    rMPC_U_7_4 := 160.0;
END_IF;
rMPC_U_7_5 := rMPC_U_7_5 - (0.015 * rMPC_GradU_7_5); (* IPA Vapor Mass Flow [slm] *)
IF rMPC_U_7_5 < 0.0 THEN
    rMPC_U_7_5 := 0.0;
ELSIF rMPC_U_7_5 > 30.0 THEN
    rMPC_U_7_5 := 30.0;
END_IF;
rMPC_U_7_6 := rMPC_U_7_6 - (0.015 * rMPC_GradU_7_6); (* Chamber Exhaust Differential [mbar] *)
IF rMPC_U_7_6 < -25.0 THEN
    rMPC_U_7_6 := -25.0;
ELSIF rMPC_U_7_6 > 0.0 THEN
    rMPC_U_7_6 := 0.0;
END_IF;

(*
=========================================================================================
  Step 4.3: REAL-TIME ACTUATOR COMMITMENT FROM u[0] WITH HARDWARE SLEW RATE LIMITING
=========================================================================================
*)
rControl_u_opt_1 := rMPC_U_0_1;
rControl_u_opt_2 := rMPC_U_0_2;
rControl_u_opt_3 := rMPC_U_0_3;
rControl_u_opt_4 := rMPC_U_0_4;
rControl_u_opt_5 := rMPC_U_0_5;
rControl_u_opt_6 := rMPC_U_0_6;

(* 1. Spindle Rotational Speed Setpoint with Acceleration/Deceleration Clamping *)
IF (rControl_u_opt_1 - rChuck_Speed_Setpoint_rpm) > (rRecipe_ChuckAccel_rpm_s * rScanDeltaT) THEN
    rChuck_Speed_Setpoint_rpm := rChuck_Speed_Setpoint_rpm + (rRecipe_ChuckAccel_rpm_s * rScanDeltaT);
ELSIF (rChuck_Speed_Setpoint_rpm - rControl_u_opt_1) > (rRecipe_ChuckDecel_rpm_s * rScanDeltaT) THEN
    rChuck_Speed_Setpoint_rpm := rChuck_Speed_Setpoint_rpm - (rRecipe_ChuckDecel_rpm_s * rScanDeltaT);
ELSE
    rChuck_Speed_Setpoint_rpm := rControl_u_opt_1;
END_IF;
(* Spindle motor torque command proportional to acceleration and viscous hydrodynamic drag *)
rChuck_MotorTorque_Cmd_Nm := ((rChuck_Speed_Setpoint_rpm - rFiltered_ChuckSpeed) * 0.0085) + (rEstimated_LiquidFilmThickness * 0.00015);

(* 2. Megasonic RF Forward Power Setpoint Clamping: Max 150.0 W/s slew rate *)
IF (rControl_u_opt_2 - rMegasonic_RF_Power_Command_W) > (150.0 * rScanDeltaT) THEN
    rMegasonic_RF_Power_Command_W := rMegasonic_RF_Power_Command_W + (150.0 * rScanDeltaT);
ELSIF (rMegasonic_RF_Power_Command_W - rControl_u_opt_2) > (200.0 * rScanDeltaT) THEN
    rMegasonic_RF_Power_Command_W := rMegasonic_RF_Power_Command_W - (200.0 * rScanDeltaT);
ELSE
    rMegasonic_RF_Power_Command_W := rControl_u_opt_2;
END_IF;
bMegasonic_RF_EnableCommand := (rMegasonic_RF_Power_Command_W > 2.0);
rMegasonic_RF_Frequency_Cmd := rRecipe_MegasonicFreq_MHz;

(* 3. Chemical Proportional Flow Control Valve Assignment *)
IF nSubPhase_Current = 3 THEN (* SC1 Megasonic Clean *)
    rChemical_SC1_ControlValve_pct := (rControl_u_opt_3 / 2500.0) * 100.0;
    rChemical_DHF_ControlValve_pct := 0.0;
    rChemical_UPW_ControlValve_pct := 0.0;
    rChemical_DIO3_ControlValve_pct := 0.0;
ELSIF nSubPhase_Current = 5 THEN (* DHF Native Oxide Etch *)
    rChemical_SC1_ControlValve_pct := 0.0;
    rChemical_DHF_ControlValve_pct := (rControl_u_opt_3 / 2000.0) * 100.0;
    rChemical_UPW_ControlValve_pct := 0.0;
    rChemical_DIO3_ControlValve_pct := 0.0;
ELSIF nSubPhase_Current = 7 THEN (* DIO3 Passivation *)
    rChemical_SC1_ControlValve_pct := 0.0;
    rChemical_DHF_ControlValve_pct := 0.0;
    rChemical_UPW_ControlValve_pct := 0.0;
    rChemical_DIO3_ControlValve_pct := (rControl_u_opt_3 / 2000.0) * 100.0;
ELSE (* Cascade and Final Decontamination Rinse *)
    rChemical_SC1_ControlValve_pct := 0.0;
    rChemical_DHF_ControlValve_pct := 0.0;
    rChemical_UPW_ControlValve_pct := (rControl_u_opt_3 / 2500.0) * 100.0;
    rChemical_DIO3_ControlValve_pct := 0.0;
END_IF;

(* 4. Chemical Dispense Swing Arm Radial Positioning *)
IF nSubPhase_Current = 3 OR nSubPhase_Current = 7 THEN
    rArm1_RadialPosition_Cmd_mm := rControl_u_opt_4;
    rArm1_ScanningVelocity_Cmd := 15.0;
    rArm2_RadialPosition_Cmd_mm := 0.0; (* Retracted home *)
ELSIF nSubPhase_Current = 5 THEN
    rArm1_RadialPosition_Cmd_mm := 0.0; (* Retracted home *)
    rArm2_RadialPosition_Cmd_mm := rControl_u_opt_4;
    rArm2_ScanningVelocity_Cmd := 12.0;
ELSE
    rArm1_RadialPosition_Cmd_mm := 0.0;
    rArm2_RadialPosition_Cmd_mm := 0.0;
END_IF;

(* 5. N2 / IPA Marangoni Drying Delivery Actuators *)
IF nSubPhase_Current = 10 THEN
    rIPA_Vapor_Valve_Command_pct := (rControl_u_opt_5 / 30.0) * 100.0;
    rN2_Drying_Valve_Command_pct := (rRecipe_N2CurtainFlow_slm / 150.0) * 100.0;
    rDryingArm_Position_Cmd_mm := 150.0 - (rPhaseProgress_pct * 1.50); (* Radial inward sweep *)
    rDryingArm_Velocity_Cmd := 6.5;
ELSE
    rIPA_Vapor_Valve_Command_pct := 0.0;
    rN2_Drying_Valve_Command_pct := 0.0;
    rDryingArm_Position_Cmd_mm := 0.0;
END_IF;

(*
=========================================================================================
  PHASE 5: DETERMINISTIC 17-STAGE PACKML FSM WITH 12 UNROLLED WAFER PROCESSING SUB-PHASES
=========================================================================================
*)
(* Update Master FSM Timers *)
IF ePackMLState = ePackMLState_Prev THEN
    tStateDwellTimer := tStateDwellTimer + tTaskScanTime;
    bStateEntry := FALSE;
ELSE
    tStateDwellTimer := T#0S;
    bStateEntry := TRUE;
    ePackMLState_Prev := ePackMLState;
END_IF;
nPackMLState_Current := ePackMLState;

(* Deterministic PackML Finite State Machine Transitions *)
CASE ePackMLState OF
    1: (* --- 1: STOPPED --- *)
        bChamberReady := FALSE;
        bCycleExecuting := FALSE;
        bCycleCompleted := FALSE;
        rChuck_Speed_Setpoint_rpm := 0.0;
        rMegasonic_RF_Power_Command_W := 0.0;
        rChemical_SC1_ControlValve_pct := 0.0;
        rChemical_DHF_ControlValve_pct := 0.0;
        rChemical_UPW_ControlValve_pct := 0.0;
        rChemical_DIO3_ControlValve_pct := 0.0;
        rIPA_Vapor_Valve_Command_pct := 0.0;
        rN2_Drying_Valve_Command_pct := 0.0;
        bStaticDeIonizer_EnableCmd := FALSE;
        IF bMasterReset AND bSafeDualLoop_EStopHealthy THEN
            ePackMLState := 13; (* Transition to RESETTING *)
        END_IF;

    13: (* --- 13: RESETTING --- *)
        IF tStateDwellTimer > T#1S THEN
            bGeneralFaultLatch := FALSE;
            bSafetyCriticalFaultTrip := FALSE;
            ePackMLState := 3; (* Transition to IDLE *)
        END_IF;

    3: (* --- 3: IDLE --- *)
        bChamberReady := bChamberDoorClosedChA AND bChamberDoorClosedChB AND bUltraPureWaterSupplyPerm AND bChemicalSupplySupplyPerm;
        bCycleExecuting := FALSE;
        bCycleCompleted := FALSE;
        nSubPhase_Current := 1;
        tPhaseElapsedTime := T#0S;
        rPhaseElapsedSec := 0.0;
        rTotalCycleTimeSec := 0.0;
        IF bRecipeStartCommand AND bChamberReady AND bAutoModeSelected THEN
            ePackMLState := 2; (* Transition to STARTING *)
        ELSIF NOT bSafeDualLoop_EStopHealthy THEN
            ePackMLState := 15; (* Transition to ABORTING *)
        END_IF;

    2: (* --- 2: STARTING --- *)
        bChamberReady := FALSE;
        bCycleExecuting := TRUE;
        (* Verify Exhaust Scrubber & Vacuum Sealing *)
        IF bExhaustScrubberDuctHealthy AND (tStateDwellTimer > T#500MS) THEN
            ePackMLState := 10; (* Transition to EXECUTE *)
        END_IF;

    10: (* --- 10: EXECUTE: 12-STAGE SINGLE-WAFER CHEMICAL WET CLEANING & MEGASONIC CYCLE --- *)
        bCycleExecuting := TRUE;
        tPhaseElapsedTime := tPhaseElapsedTime + tTaskScanTime;
        rPhaseElapsedSec := rPhaseElapsedSec + rScanDeltaT;
        rTotalCycleTimeSec := rTotalCycleTimeSec + rScanDeltaT;

        (* 12-Stage Single-Wafer Wet Cleaning Sub-Phase Machine *)
        CASE nSubPhase_Current OF
            1: (* Sub-Phase 1: FOUP Wafer Transfer & Chuck Vacuum Lock Handshake *)
                rChuck_Speed_Setpoint_rpm := 0.0;
                bChuck_VacuumSuction_ValveCmd := TRUE;
                bChuck_BernoulliLift_ValveCmd := FALSE;
                nCupDiverter_Command_Position := 3; (* UPW Drain *)
                rPhaseProgress_pct := (rPhaseElapsedSec / 4.0) * 100.0;
                IF (rPhaseElapsedSec >= 4.0) AND bChuckVacuumGripPermissive THEN
                    nSubPhase_Current := 2;
                    tPhaseElapsedTime := T#0S;
                    rPhaseElapsedSec := 0.0;
                END_IF;

            2: (* Sub-Phase 2: Pre-Rinse UPW Wetting & Surface Degas *)
                rChuck_Speed_Setpoint_rpm := rRecipe_PreRinseSpeed_rpm; (* 800.0 rpm *)
                rChemical_UPW_ControlValve_pct := 60.0; (* 1,500 ml/min *)
                rArm1_RadialPosition_Cmd_mm := 0.0; (* Wafer center *)
                nCupDiverter_Command_Position := 3; (* UPW Drain *)
                rPhaseProgress_pct := (rPhaseElapsedSec / 5.0) * 100.0;
                IF rPhaseElapsedSec >= 5.0 THEN
                    nSubPhase_Current := 3;
                    tPhaseElapsedTime := T#0S;
                    rPhaseElapsedSec := 0.0;
                END_IF;

            3: (* Sub-Phase 3: Chemical Arm 1 SC1 Megasonic Particle Strip *)
                rChuck_Speed_Setpoint_rpm := rRecipe_SC1_CleanSpeed_rpm; (* 1,200.0 rpm *)
                rChemical_SC1_ControlValve_pct := 65.0; (* 1,500 ml/min at 65 C *)
                rMegasonic_RF_Power_Command_W := rRecipe_MegasonicPower_W; (* 120.0 W *)
                bMegasonic_RF_EnableCommand := TRUE;
                nCupDiverter_Command_Position := 2; (* Alkaline recovery *)
                (* Oscillate chemical arm 1 across wafer radius (0 to 145 mm) *)
                rArm1_RadialPosition_Cmd_mm := 72.5 + (72.5 * SIN(rPhaseElapsedSec * 0.8));
                rPhaseProgress_pct := (rPhaseElapsedSec / 45.0) * 100.0;
                IF rPhaseElapsedSec >= 45.0 THEN
                    rChemical_SC1_ControlValve_pct := 0.0;
                    bMegasonic_RF_EnableCommand := FALSE;
                    nSubPhase_Current := 4;
                    tPhaseElapsedTime := T#0S;
                    rPhaseElapsedSec := 0.0;
                END_IF;

            4: (* Sub-Phase 4: UPW Intermediate High-Speed Cascade Rinse *)
                rChuck_Speed_Setpoint_rpm := rRecipe_CascadeRinseSpeed_rpm; (* 1,500.0 rpm *)
                rChemical_UPW_ControlValve_pct := 85.0; (* 2,200 ml/min cascade rinse *)
                rMegasonic_RF_Power_Command_W := 25.0; (* Gentle acoustic cascade *)
                bMegasonic_RF_EnableCommand := TRUE;
                nCupDiverter_Command_Position := 3; (* UPW Drain *)
                rPhaseProgress_pct := (rPhaseElapsedSec / 30.0) * 100.0;
                IF rPhaseElapsedSec >= 30.0 THEN
                    rChemical_UPW_ControlValve_pct := 0.0;
                    bMegasonic_RF_EnableCommand := FALSE;
                    nSubPhase_Current := 5;
                    tPhaseElapsedTime := T#0S;
                    rPhaseElapsedSec := 0.0;
                END_IF;

            5: (* Sub-Phase 5: Chemical Arm 2 DHF Native Oxide Etch *)
                rChuck_Speed_Setpoint_rpm := rRecipe_DHF_EtchSpeed_rpm; (* 900.0 rpm *)
                rChemical_DHF_ControlValve_pct := 60.0; (* 1,200 ml/min 1:100 HF *)
                nCupDiverter_Command_Position := 1; (* Acid recovery *)
                rArm2_RadialPosition_Cmd_mm := 72.5 + (72.5 * SIN(rPhaseElapsedSec * 0.6));
                rPhaseProgress_pct := (rPhaseElapsedSec / 25.0) * 100.0;
                IF (rPhaseElapsedSec >= 25.0) OR (rEstimated_OxideEtchDepth_nm >= rRecipe_DHF_TargetEtchDepth_nm) THEN
                    rChemical_DHF_ControlValve_pct := 0.0;
                    nSubPhase_Current := 6;
                    tPhaseElapsedTime := T#0S;
                    rPhaseElapsedSec := 0.0;
                END_IF;

            6: (* Sub-Phase 6: UPW Final Acid Decontamination Rinse *)
                rChuck_Speed_Setpoint_rpm := 1800.0; (* High speed acid decontamination *)
                rChemical_UPW_ControlValve_pct := 95.0; (* 2,500 ml/min *)
                nCupDiverter_Command_Position := 3; (* UPW Drain *)
                rPhaseProgress_pct := (rPhaseElapsedSec / 35.0) * 100.0;
                IF rPhaseElapsedSec >= 35.0 THEN
                    rChemical_UPW_ControlValve_pct := 0.0;
                    nSubPhase_Current := 7;
                    tPhaseElapsedTime := T#0S;
                    rPhaseElapsedSec := 0.0;
                END_IF;

            7: (* Sub-Phase 7: Ozonated Water (DIO3) Chemical Oxide Passivation *)
                rChuck_Speed_Setpoint_rpm := rRecipe_DIO3_CleanSpeed_rpm; (* 1,000.0 rpm *)
                rChemical_DIO3_ControlValve_pct := 60.0; (* 1,200 ml/min at 25 ppm O3 *)
                nCupDiverter_Command_Position := 3; (* UPW Drain *)
                rPhaseProgress_pct := (rPhaseElapsedSec / 20.0) * 100.0;
                IF rPhaseElapsedSec >= 20.0 THEN
                    rChemical_DIO3_ControlValve_pct := 0.0;
                    nSubPhase_Current := 8;
                    tPhaseElapsedTime := T#0S;
                    rPhaseElapsedSec := 0.0;
                END_IF;

            8: (* Sub-Phase 8: Arm Retract & Multi-Cup Diverter Waste Separation Shift *)
                rArm1_RadialPosition_Cmd_mm := 0.0; (* Retracted home *)
                rArm2_RadialPosition_Cmd_mm := 0.0; (* Retracted home *)
                nCupDiverter_Command_Position := 3; (* Solvent/UPW drain *)
                rPhaseProgress_pct := (rPhaseElapsedSec / 3.0) * 100.0;
                IF rPhaseElapsedSec >= 3.0 THEN
                    nSubPhase_Current := 9;
                    tPhaseElapsedTime := T#0S;
                    rPhaseElapsedSec := 0.0;
                END_IF;

            9: (* Sub-Phase 9: High-Speed Spin Acceleration (3,500 rpm) *)
                rChuck_Speed_Setpoint_rpm := rRecipe_SpinDrySpeed_rpm; (* 3,500.0 rpm *)
                nCupDiverter_Command_Position := 3;
                rPhaseProgress_pct := (rPhaseElapsedSec / 25.0) * 100.0;
                IF rPhaseElapsedSec >= 25.0 THEN
                    nSubPhase_Current := 10;
                    tPhaseElapsedTime := T#0S;
                    rPhaseElapsedSec := 0.0;
                END_IF;

            10: (* Sub-Phase 10: N2 / IPA Marangoni Drying Surface Sweep *)
                rChuck_Speed_Setpoint_rpm := rRecipe_MarangoniDrySpeed_rpm; (* 300.0 rpm *)
                rIPA_Vapor_Valve_Command_pct := 60.0; (* 18.0 slm IPA carrier *)
                rN2_Drying_Valve_Command_pct := 80.0; (* 120.0 slm N2 curtain *)
                (* Inward drying arm sweep from 150 mm to wafer center *)
                rDryingArm_Position_Cmd_mm := 150.0 - ((rPhaseElapsedSec / 22.0) * 150.0);
                rPhaseProgress_pct := (rPhaseElapsedSec / 22.0) * 100.0;
                IF rPhaseElapsedSec >= 22.0 THEN
                    rIPA_Vapor_Valve_Command_pct := 0.0;
                    rN2_Drying_Valve_Command_pct := 40.0; (* Residual purge *)
                    nSubPhase_Current := 11;
                    tPhaseElapsedTime := T#0S;
                    rPhaseElapsedSec := 0.0;
                END_IF;

            11: (* Sub-Phase 11: Wafer Static Charge De-Ionization Air Knife *)
                rChuck_Speed_Setpoint_rpm := 100.0; (* Slow spin de-ionization *)
                bStaticDeIonizer_EnableCmd := TRUE;
                rN2_Drying_Valve_Command_pct := 30.0;
                rPhaseProgress_pct := (rPhaseElapsedSec / 10.0) * 100.0;
                IF rPhaseElapsedSec >= 10.0 THEN
                    bStaticDeIonizer_EnableCmd := FALSE;
                    rN2_Drying_Valve_Command_pct := 0.0;
                    nSubPhase_Current := 12;
                    tPhaseElapsedTime := T#0S;
                    rPhaseElapsedSec := 0.0;
                END_IF;

            12: (* Sub-Phase 12: Chuck Decel & Robotic Transfer Outfeed Handshake *)
                rChuck_Speed_Setpoint_rpm := 0.0;
                IF rFiltered_ChuckSpeed < 5.0 THEN
                    bChuck_VacuumSuction_ValveCmd := FALSE;
                    bChuck_BernoulliLift_ValveCmd := TRUE; (* Lift pins extend *)
                    bCycleCompleted := TRUE;
                    ePackMLState := 11; (* Transition to COMPLETING *)
                END_IF;
        END_CASE;

        (* Supervisory Abort or Stop Interruption during EXECUTE *)
        IF bRecipeAbortCommand OR (NOT bSafeDualLoop_EStopHealthy) OR bSafetyCriticalFaultTrip THEN
            ePackMLState := 15; (* Transition to ABORTING *)
        END_IF;

    11: (* --- 11: COMPLETING --- *)
        IF tStateDwellTimer > T#500MS THEN
            udiCycleCounter := udiCycleCounter + 1;
            IF rEstimated_OxideEtchDepth_nm >= (rRecipe_DHF_TargetEtchDepth_nm * 0.90) AND
               rEstimated_OxideEtchDepth_nm <= (rRecipe_DHF_TargetEtchDepth_nm * 1.10) THEN
                udiGoodWaferCounter := udiGoodWaferCounter + 1;
            ELSE
                udiScrapWaferCounter := udiScrapWaferCounter + 1;
            END_IF;
            ePackMLState := 12; (* Transition to COMPLETE *)
        END_IF;

    12: (* --- 12: COMPLETE --- *)
        bCycleExecuting := FALSE;
        bCycleCompleted := TRUE;
        IF bRecipeStartCommand THEN
            ePackMLState := 13; (* Transition to RESETTING *)
        ELSIF bMasterReset THEN
            ePackMLState := 3;  (* Transition to IDLE *)
        END_IF;

    15: (* --- 15: ABORTING --- *)
        bCycleExecuting := FALSE;
        bGeneralFaultLatch := TRUE;
        rChuck_Speed_Setpoint_rpm := 0.0;
        rMegasonic_RF_Power_Command_W := 0.0;
        bMegasonic_RF_EnableCommand := FALSE;
        rChemical_SC1_ControlValve_pct := 0.0;
        rChemical_DHF_ControlValve_pct := 0.0;
        rChemical_UPW_ControlValve_pct := 0.0;
        rChemical_DIO3_ControlValve_pct := 0.0;
        rIPA_Vapor_Valve_Command_pct := 0.0;
        rN2_Drying_Valve_Command_pct := 0.0;
        bStaticDeIonizer_EnableCmd := FALSE;
        IF tStateDwellTimer > T#1S THEN
            ePackMLState := 16; (* Transition to ABORTED *)
        END_IF;

    16: (* --- 16: ABORTED --- *)
        bGeneralFaultLatch := TRUE;
        IF bMasterReset AND bSafeDualLoop_EStopHealthy THEN
            ePackMLState := 17; (* Transition to CLEARING *)
        END_IF;

    17: (* --- 17: CLEARING --- *)
        IF tStateDwellTimer > T#1S THEN
            bGeneralFaultLatch := FALSE;
            ePackMLState := 1; (* Transition to STOPPED *)
        END_IF;

    ELSE
        ePackMLState := 1; (* Fallback safe state *)
END_CASE;

(*
=========================================================================================
  PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE
=========================================================================================
*)
(* Deadband hysteresis calculation (2.5% span) *)

(* Alarm: RF_Reflected_HH — Critical RF Impedance Mismatch *)
IF rEstimated_ReflectedPower_Voted >= rLimit_RF_Reflected_HH THEN
    bAlarmCondition_RF_Reflected_HH := TRUE;
ELSIF rEstimated_ReflectedPower_Voted < (rLimit_RF_Reflected_HH - 0.6250) THEN
    bAlarmCondition_RF_Reflected_HH := FALSE;
END_IF;
IF bAlarmCondition_RF_Reflected_HH THEN
    tDebounce_RF_Reflected_HH := tDebounce_RF_Reflected_HH + tTaskScanTime;
ELSE
    IF tDebounce_RF_Reflected_HH > tTaskScanTime THEN
        tDebounce_RF_Reflected_HH := tDebounce_RF_Reflected_HH - tTaskScanTime;
    ELSE
        tDebounce_RF_Reflected_HH := T#0S;
    END_IF;
END_IF;
IF tDebounce_RF_Reflected_HH >= tAlarmDebounceTime THEN
    bAlarmLatched_RF_Reflected_HH := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_RF_Reflected_HH) THEN
    bAlarmLatched_RF_Reflected_HH := FALSE;
END_IF;

(* Alarm: RF_Reflected_H — High Reflected RF Warning *)
IF rEstimated_ReflectedPower_Voted >= rLimit_RF_Reflected_H THEN
    bAlarmCondition_RF_Reflected_H := TRUE;
ELSIF rEstimated_ReflectedPower_Voted < (rLimit_RF_Reflected_H - 0.3750) THEN
    bAlarmCondition_RF_Reflected_H := FALSE;
END_IF;
IF bAlarmCondition_RF_Reflected_H THEN
    tDebounce_RF_Reflected_H := tDebounce_RF_Reflected_H + tTaskScanTime;
ELSE
    IF tDebounce_RF_Reflected_H > tTaskScanTime THEN
        tDebounce_RF_Reflected_H := tDebounce_RF_Reflected_H - tTaskScanTime;
    ELSE
        tDebounce_RF_Reflected_H := T#0S;
    END_IF;
END_IF;
IF tDebounce_RF_Reflected_H >= tAlarmDebounceTime THEN
    bAlarmLatched_RF_Reflected_H := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_RF_Reflected_H) THEN
    bAlarmLatched_RF_Reflected_H := FALSE;
END_IF;

(* Alarm: WaferTemp_HH — Wafer Surface Thermal Runaway Trip *)
IF rEstimated_WaferTemp_Voted >= rLimit_WaferTemp_HH THEN
    bAlarmCondition_WaferTemp_HH := TRUE;
ELSIF rEstimated_WaferTemp_Voted < (rLimit_WaferTemp_HH - 1.8750) THEN
    bAlarmCondition_WaferTemp_HH := FALSE;
END_IF;
IF bAlarmCondition_WaferTemp_HH THEN
    tDebounce_WaferTemp_HH := tDebounce_WaferTemp_HH + tTaskScanTime;
ELSE
    IF tDebounce_WaferTemp_HH > tTaskScanTime THEN
        tDebounce_WaferTemp_HH := tDebounce_WaferTemp_HH - tTaskScanTime;
    ELSE
        tDebounce_WaferTemp_HH := T#0S;
    END_IF;
END_IF;
IF tDebounce_WaferTemp_HH >= tAlarmDebounceTime THEN
    bAlarmLatched_WaferTemp_HH := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_WaferTemp_HH) THEN
    bAlarmLatched_WaferTemp_HH := FALSE;
END_IF;

(* Alarm: WaferTemp_H — Wafer Surface High Temperature Warning *)
IF rEstimated_WaferTemp_Voted >= rLimit_WaferTemp_H THEN
    bAlarmCondition_WaferTemp_H := TRUE;
ELSIF rEstimated_WaferTemp_Voted < (rLimit_WaferTemp_H - 1.7000) THEN
    bAlarmCondition_WaferTemp_H := FALSE;
END_IF;
IF bAlarmCondition_WaferTemp_H THEN
    tDebounce_WaferTemp_H := tDebounce_WaferTemp_H + tTaskScanTime;
ELSE
    IF tDebounce_WaferTemp_H > tTaskScanTime THEN
        tDebounce_WaferTemp_H := tDebounce_WaferTemp_H - tTaskScanTime;
    ELSE
        tDebounce_WaferTemp_H := T#0S;
    END_IF;
END_IF;
IF tDebounce_WaferTemp_H >= tAlarmDebounceTime THEN
    bAlarmLatched_WaferTemp_H := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_WaferTemp_H) THEN
    bAlarmLatched_WaferTemp_H := FALSE;
END_IF;

(* Alarm: DHF_Flow_LL — DHF Acid Starvation Low-Low Trip *)
IF rEstimated_DHF_Flow_Voted <= rLimit_DHF_Flow_LL THEN
    bAlarmCondition_DHF_Flow_LL := TRUE;
ELSIF rEstimated_DHF_Flow_Voted > (rLimit_DHF_Flow_LL + 20.0000) THEN
    bAlarmCondition_DHF_Flow_LL := FALSE;
END_IF;
IF bAlarmCondition_DHF_Flow_LL THEN
    tDebounce_DHF_Flow_LL := tDebounce_DHF_Flow_LL + tTaskScanTime;
ELSE
    IF tDebounce_DHF_Flow_LL > tTaskScanTime THEN
        tDebounce_DHF_Flow_LL := tDebounce_DHF_Flow_LL - tTaskScanTime;
    ELSE
        tDebounce_DHF_Flow_LL := T#0S;
    END_IF;
END_IF;
IF tDebounce_DHF_Flow_LL >= tAlarmDebounceTime THEN
    bAlarmLatched_DHF_Flow_LL := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_DHF_Flow_LL) THEN
    bAlarmLatched_DHF_Flow_LL := FALSE;
END_IF;

(* Alarm: DHF_Flow_L — DHF Acid Low Flow Delivery Warning *)
IF rEstimated_DHF_Flow_Voted <= rLimit_DHF_Flow_L THEN
    bAlarmCondition_DHF_Flow_L := TRUE;
ELSIF rEstimated_DHF_Flow_Voted > (rLimit_DHF_Flow_L + 25.0000) THEN
    bAlarmCondition_DHF_Flow_L := FALSE;
END_IF;
IF bAlarmCondition_DHF_Flow_L THEN
    tDebounce_DHF_Flow_L := tDebounce_DHF_Flow_L + tTaskScanTime;
ELSE
    IF tDebounce_DHF_Flow_L > tTaskScanTime THEN
        tDebounce_DHF_Flow_L := tDebounce_DHF_Flow_L - tTaskScanTime;
    ELSE
        tDebounce_DHF_Flow_L := T#0S;
    END_IF;
END_IF;
IF tDebounce_DHF_Flow_L >= tAlarmDebounceTime THEN
    bAlarmLatched_DHF_Flow_L := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_DHF_Flow_L) THEN
    bAlarmLatched_DHF_Flow_L := FALSE;
END_IF;

(* Alarm: ExhaustOzone_HH — Exhaust Ozone Toxic Leak High-High Trip *)
IF rEstimated_ExhaustOzone_Voted >= rLimit_ExhaustOzone_HH THEN
    bAlarmCondition_ExhaustOzone_HH := TRUE;
ELSIF rEstimated_ExhaustOzone_Voted < (rLimit_ExhaustOzone_HH - 0.0025) THEN
    bAlarmCondition_ExhaustOzone_HH := FALSE;
END_IF;
IF bAlarmCondition_ExhaustOzone_HH THEN
    tDebounce_ExhaustOzone_HH := tDebounce_ExhaustOzone_HH + tTaskScanTime;
ELSE
    IF tDebounce_ExhaustOzone_HH > tTaskScanTime THEN
        tDebounce_ExhaustOzone_HH := tDebounce_ExhaustOzone_HH - tTaskScanTime;
    ELSE
        tDebounce_ExhaustOzone_HH := T#0S;
    END_IF;
END_IF;
IF tDebounce_ExhaustOzone_HH >= tAlarmDebounceTime THEN
    bAlarmLatched_ExhaustOzone_HH := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_ExhaustOzone_HH) THEN
    bAlarmLatched_ExhaustOzone_HH := FALSE;
END_IF;

(* Alarm: ExhaustOzone_H — Exhaust Ozone Concentration High Warning *)
IF rEstimated_ExhaustOzone_Voted >= rLimit_ExhaustOzone_H THEN
    bAlarmCondition_ExhaustOzone_H := TRUE;
ELSIF rEstimated_ExhaustOzone_Voted < (rLimit_ExhaustOzone_H - 0.0012) THEN
    bAlarmCondition_ExhaustOzone_H := FALSE;
END_IF;
IF bAlarmCondition_ExhaustOzone_H THEN
    tDebounce_ExhaustOzone_H := tDebounce_ExhaustOzone_H + tTaskScanTime;
ELSE
    IF tDebounce_ExhaustOzone_H > tTaskScanTime THEN
        tDebounce_ExhaustOzone_H := tDebounce_ExhaustOzone_H - tTaskScanTime;
    ELSE
        tDebounce_ExhaustOzone_H := T#0S;
    END_IF;
END_IF;
IF tDebounce_ExhaustOzone_H >= tAlarmDebounceTime THEN
    bAlarmLatched_ExhaustOzone_H := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_ExhaustOzone_H) THEN
    bAlarmLatched_ExhaustOzone_H := FALSE;
END_IF;

(* Alarm: ChamberPress_HH — Process Bowl Over-Pressure High-High Trip *)
IF rEstimated_ChamberPress_Voted >= rLimit_ChamberPress_HH THEN
    bAlarmCondition_ChamberPress_HH := TRUE;
ELSIF rEstimated_ChamberPress_Voted < (rLimit_ChamberPress_HH - 0.1250) THEN
    bAlarmCondition_ChamberPress_HH := FALSE;
END_IF;
IF bAlarmCondition_ChamberPress_HH THEN
    tDebounce_ChamberPress_HH := tDebounce_ChamberPress_HH + tTaskScanTime;
ELSE
    IF tDebounce_ChamberPress_HH > tTaskScanTime THEN
        tDebounce_ChamberPress_HH := tDebounce_ChamberPress_HH - tTaskScanTime;
    ELSE
        tDebounce_ChamberPress_HH := T#0S;
    END_IF;
END_IF;
IF tDebounce_ChamberPress_HH >= tAlarmDebounceTime THEN
    bAlarmLatched_ChamberPress_HH := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_ChamberPress_HH) THEN
    bAlarmLatched_ChamberPress_HH := FALSE;
END_IF;

(* Alarm: ChamberPress_LL — Exhaust Scrubber Vacuum Deficit Low-Low Trip *)
IF rEstimated_ChamberPress_Voted <= rLimit_ChamberPress_LL THEN
    bAlarmCondition_ChamberPress_LL := TRUE;
ELSIF rEstimated_ChamberPress_Voted > (rLimit_ChamberPress_LL + 0.3750) THEN
    bAlarmCondition_ChamberPress_LL := FALSE;
END_IF;
IF bAlarmCondition_ChamberPress_LL THEN
    tDebounce_ChamberPress_LL := tDebounce_ChamberPress_LL + tTaskScanTime;
ELSE
    IF tDebounce_ChamberPress_LL > tTaskScanTime THEN
        tDebounce_ChamberPress_LL := tDebounce_ChamberPress_LL - tTaskScanTime;
    ELSE
        tDebounce_ChamberPress_LL := T#0S;
    END_IF;
END_IF;
IF tDebounce_ChamberPress_LL >= tAlarmDebounceTime THEN
    bAlarmLatched_ChamberPress_LL := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_ChamberPress_LL) THEN
    bAlarmLatched_ChamberPress_LL := FALSE;
END_IF;

(* Alarm: ChuckVibration_HH — Mag-Lev Spindle Imbalance Vibration High-High Trip *)
IF rChuck_RadialVibration_um >= rLimit_ChuckVibration_HH THEN
    bAlarmCondition_ChuckVibration_HH := TRUE;
ELSIF rChuck_RadialVibration_um < (rLimit_ChuckVibration_HH - 0.3750) THEN
    bAlarmCondition_ChuckVibration_HH := FALSE;
END_IF;
IF bAlarmCondition_ChuckVibration_HH THEN
    tDebounce_ChuckVibration_HH := tDebounce_ChuckVibration_HH + tTaskScanTime;
ELSE
    IF tDebounce_ChuckVibration_HH > tTaskScanTime THEN
        tDebounce_ChuckVibration_HH := tDebounce_ChuckVibration_HH - tTaskScanTime;
    ELSE
        tDebounce_ChuckVibration_HH := T#0S;
    END_IF;
END_IF;
IF tDebounce_ChuckVibration_HH >= tAlarmDebounceTime THEN
    bAlarmLatched_ChuckVibration_HH := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_ChuckVibration_HH) THEN
    bAlarmLatched_ChuckVibration_HH := FALSE;
END_IF;

(* Alarm: PiezoTemp_HH — Megasonic PZT Crystal Over-Temperature Trip *)
IF rEstimated_PiezoTemp_Voted >= rLimit_PiezoTemp_HH THEN
    bAlarmCondition_PiezoTemp_HH := TRUE;
ELSIF rEstimated_PiezoTemp_Voted < (rLimit_PiezoTemp_HH - 1.5000) THEN
    bAlarmCondition_PiezoTemp_HH := FALSE;
END_IF;
IF bAlarmCondition_PiezoTemp_HH THEN
    tDebounce_PiezoTemp_HH := tDebounce_PiezoTemp_HH + tTaskScanTime;
ELSE
    IF tDebounce_PiezoTemp_HH > tTaskScanTime THEN
        tDebounce_PiezoTemp_HH := tDebounce_PiezoTemp_HH - tTaskScanTime;
    ELSE
        tDebounce_PiezoTemp_HH := T#0S;
    END_IF;
END_IF;
IF tDebounce_PiezoTemp_HH >= tAlarmDebounceTime THEN
    bAlarmLatched_PiezoTemp_HH := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_PiezoTemp_HH) THEN
    bAlarmLatched_PiezoTemp_HH := FALSE;
END_IF;

(* Alarm: AcidVapor_HH — Exhaust Plenum HF Toxic Acid Vapor High-High Trip *)
IF rEstimated_AcidVapor_Voted >= 1.50 THEN
    bAlarmCondition_AcidVapor_HH := TRUE;
ELSIF rEstimated_AcidVapor_Voted < (1.50 - 0.0375) THEN
    bAlarmCondition_AcidVapor_HH := FALSE;
END_IF;
IF bAlarmCondition_AcidVapor_HH THEN
    tDebounce_AcidVapor_HH := tDebounce_AcidVapor_HH + tTaskScanTime;
ELSE
    IF tDebounce_AcidVapor_HH > tTaskScanTime THEN
        tDebounce_AcidVapor_HH := tDebounce_AcidVapor_HH - tTaskScanTime;
    ELSE
        tDebounce_AcidVapor_HH := T#0S;
    END_IF;
END_IF;
IF tDebounce_AcidVapor_HH >= tAlarmDebounceTime THEN
    bAlarmLatched_AcidVapor_HH := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_AcidVapor_HH) THEN
    bAlarmLatched_AcidVapor_HH := FALSE;
END_IF;

(* Alarm: FilmRupture_Risk — Boundary Layer Dewetting & Dry-Spot Hazard *)
IF (ePackMLState = 10) AND (nSubPhase_Current >= 2) AND (nSubPhase_Current <= 7) AND (rEstimated_LiquidFilmThickness < 8.0) AND (rFiltered_ChuckSpeed > 1000.0) THEN
    bAlarmCondition_FilmRupture_Risk := TRUE;
ELSIF rEstimated_LiquidFilmThickness > 15.0 THEN
    bAlarmCondition_FilmRupture_Risk := FALSE;
END_IF;
IF bAlarmCondition_FilmRupture_Risk THEN
    tDebounce_FilmRupture_Risk := tDebounce_FilmRupture_Risk + tTaskScanTime;
ELSE
    tDebounce_FilmRupture_Risk := T#0S;
END_IF;
IF tDebounce_FilmRupture_Risk >= T#100MS THEN
    bAlarmLatched_FilmRupture_Risk := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_FilmRupture_Risk) THEN
    bAlarmLatched_FilmRupture_Risk := FALSE;
END_IF;

(* Alarm: Discrepancy_General — TMR Channel Discrepancy & Health Degradation *)
bAlarmCondition_Discrepancy_General := (NOT bHealthy_Spindle_ChA) OR (NOT bHealthy_Spindle_ChB) OR (NOT bHealthy_Spindle_ChC) OR
                                       (NOT bHealthy_WaferTemp_ChA) OR (NOT bHealthy_WaferTemp_ChB) OR (NOT bHealthy_WaferTemp_ChC) OR
                                       (NOT bHealthy_RF_Fwd_ChA) OR (NOT bHealthy_RF_Fwd_ChB) OR (NOT bHealthy_RF_Fwd_ChC) OR
                                       (NOT bHealthy_Ozone_ChA) OR (NOT bHealthy_Ozone_ChB) OR (NOT bHealthy_Ozone_ChC);
IF bAlarmCondition_Discrepancy_General THEN
    tDebounce_Discrepancy_General := tDebounce_Discrepancy_General + tTaskScanTime;
ELSE
    tDebounce_Discrepancy_General := T#0S;
END_IF;
IF tDebounce_Discrepancy_General >= T#500MS THEN
    bAlarmLatched_Discrepancy_General := TRUE;
END_IF;
IF bMasterReset AND (NOT bAlarmCondition_Discrepancy_General) THEN
    bAlarmLatched_Discrepancy_General := FALSE;
END_IF;

(* Global Alarm Latched Summary & Severity Escalation *)
IF bAlarmLatched_RF_Reflected_HH OR bAlarmLatched_WaferTemp_HH OR bAlarmLatched_DHF_Flow_LL OR
   bAlarmLatched_ExhaustOzone_HH OR bAlarmLatched_ChamberPress_HH OR bAlarmLatched_ChuckVibration_HH OR
   bAlarmLatched_PiezoTemp_HH OR bAlarmLatched_AcidVapor_HH THEN
    bGeneralFaultLatch := TRUE;
    IF ePackMLState = 10 THEN
        ePackMLState := 15; (* Immediate Abort *)
    END_IF;
END_IF;

(*
=========================================================================================
  PHASE 7: ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED FUNCTIONS (SIF)
=========================================================================================
*)
(* 1. Dual-Channel Hardware Emergency Stop Loop Evaluation *)
IF bEmergencyStopChannelA <> bEmergencyStopChannelB THEN
    tEStopDiscrepancyTimer := tEStopDiscrepancyTimer + tTaskScanTime;
ELSE
    tEStopDiscrepancyTimer := T#0S;
END_IF;

IF (tEStopDiscrepancyTimer > T#20MS) OR (NOT bEmergencyStopChannelA) OR (NOT bEmergencyStopChannelB) THEN
    bSafeDualLoop_EStopHealthy := FALSE;
    bSafetyCriticalFaultTrip := TRUE;
ELSE
    bSafeDualLoop_EStopHealthy := TRUE;
END_IF;

(* 2. Dual-Channel Process Chamber Door Safety Interlock Evaluation *)
IF bChamberDoorClosedChA <> bChamberDoorClosedChB THEN
    tDoorDiscrepancyTimer := tDoorDiscrepancyTimer + tTaskScanTime;
ELSE
    tDoorDiscrepancyTimer := T#0S;
END_IF;

IF (tDoorDiscrepancyTimer > T#30MS) OR (NOT bChamberDoorClosedChA) OR (NOT bChamberDoorClosedChB) THEN
    bSafeDualLoop_DoorLocked := FALSE;
    IF ePackMLState = 10 THEN (* Door opened during high-speed chemical spin *)
        bSafetyCriticalFaultTrip := TRUE;
    END_IF;
ELSE
    bSafeDualLoop_DoorLocked := TRUE;
END_IF;
bSIF_ChamberDoorLock_Active := (ePackMLState = 10) OR (rFiltered_ChuckSpeed > 10.0);

(* 3. Chemical Manifold Emergency Fail-Closed Dump Valves (< 30 ms response) *)
IF bSafetyCriticalFaultTrip OR (NOT bSafeDualLoop_EStopHealthy) OR bAlarmLatched_ExhaustOzone_HH OR bAlarmLatched_AcidVapor_HH THEN
    bSIF_ChemicalEmergencyDumpAct := TRUE;
    rChemical_SC1_ControlValve_pct := 0.0;
    rChemical_DHF_ControlValve_pct := 0.0;
    rChemical_UPW_ControlValve_pct := 0.0;
    rChemical_DIO3_ControlValve_pct := 0.0;
ELSE
    bSIF_ChemicalEmergencyDumpAct := FALSE;
END_IF;

(* 4. Ozone Generator High-Voltage Emergency Crowbar Trip Relay *)
IF bAlarmLatched_ExhaustOzone_HH OR (NOT bExhaustScrubberDuctHealthy) OR bSafetyCriticalFaultTrip THEN
    bSIF_OzoneCrowbarRelay_Tripped := TRUE;
ELSE
    bSIF_OzoneCrowbarRelay_Tripped := FALSE;
END_IF;

(* 5. Safe Torque Off (STO) Mag-Lev Spindle Drive Hardware Pulse Inhibit *)
IF (NOT bSafeDualLoop_EStopHealthy) OR (NOT bSafeDualLoop_DoorLocked AND (ePackMLState = 10)) OR bAlarmLatched_ChuckVibration_HH THEN
    bSIF_SpindleSTO_Engaged := TRUE;
    rChuck_Speed_Setpoint_rpm := 0.0;
    rChuck_MotorTorque_Cmd_Nm := 0.0;
ELSE
    bSIF_SpindleSTO_Engaged := FALSE;
END_IF;

(* 6. Latching Category 4 Trip & Supervisory Reset Permissive *)
bSafetySystemTripped := bSafetyCriticalFaultTrip OR (NOT bSafeDualLoop_EStopHealthy);
IF bMasterReset AND bSafeDualLoop_EStopHealthy AND bSafeDualLoop_DoorLocked AND (NOT bAlarmLatched_ExhaustOzone_HH) THEN
    bSafetyCriticalFaultTrip := FALSE;
END_IF;

(*
=========================================================================================
  PHASE 8: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, SPC BUFFERING & OEE TOTALIZATION
=========================================================================================
*)
(* 1. Status Word 1: PackML & Master Supervisory States *)
dwStatusWord1 := 16#0000_0000;
IF bChamberReady THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0001; END_IF;
IF bCycleExecuting THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0002; END_IF;
IF bCycleCompleted THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0004; END_IF;
IF bGeneralFaultLatch THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0008; END_IF;
IF bSafetySystemTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0010; END_IF;
IF bAutoModeSelected THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0020; END_IF;
IF ePackMLState = 1 THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0100; END_IF; (* STOPPED *)
IF ePackMLState = 3 THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0200; END_IF; (* IDLE *)
IF ePackMLState = 10 THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0400; END_IF; (* EXECUTE *)
IF ePackMLState = 12 THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0800; END_IF; (* COMPLETE *)
IF ePackMLState = 15 THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_1000; END_IF; (* ABORTING *)
IF ePackMLState = 16 THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_2000; END_IF; (* ABORTED *)

(* 2. Status Word 2: Mag-Lev Spindle & Swing Arm Kinematics *)
dwStatusWord2 := 16#0000_0000;
IF rFiltered_ChuckSpeed > 10.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0001; END_IF;
IF bChuck_VacuumSuction_ValveCmd THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0002; END_IF;
IF bChuck_BernoulliLift_ValveCmd THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0004; END_IF;
IF rArm1_ActualPosition_mm > 5.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0010; END_IF;
IF rArm2_ActualPosition_mm > 5.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0020; END_IF;
IF rDryingArm_ActualPosition_mm > 5.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0040; END_IF;
IF nCupDiverter_Command_Position = 1 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0100; END_IF; (* Acid Cup *)
IF nCupDiverter_Command_Position = 2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0200; END_IF; (* Alkaline Cup *)
IF nCupDiverter_Command_Position = 3 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0400; END_IF; (* UPW/Solvent Cup *)

(* 3. Status Word 3: Megasonic Transducer & Chemical Delivery Systems *)
dwStatusWord3 := 16#0000_0000;
IF bMegasonic_RF_EnableCommand THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0001; END_IF;
IF rChemical_SC1_ControlValve_pct > 1.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0002; END_IF;
IF rChemical_DHF_ControlValve_pct > 1.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0004; END_IF;
IF rChemical_UPW_ControlValve_pct > 1.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0008; END_IF;
IF rChemical_DIO3_ControlValve_pct > 1.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0010; END_IF;
IF bOzoneGeneratorHealthyPerm THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0020; END_IF;
IF rRecipe_MegasonicFreq_MHz > 1.5 THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0100; END_IF; (* 2.0 MHz mode *)

(* 4. Status Word 4: N2/IPA Drying, Neutralization & Safety Enclosure *)
dwStatusWord4 := 16#0000_0000;
IF rIPA_Vapor_Valve_Command_pct > 1.0 THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0001; END_IF;
IF rN2_Drying_Valve_Command_pct > 1.0 THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0002; END_IF;
IF bStaticDeIonizer_EnableCmd THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0004; END_IF;
IF bSafeDualLoop_DoorLocked THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0010; END_IF;
IF bSafeDualLoop_EStopHealthy THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0020; END_IF;
IF bSIF_ChamberDoorLock_Active THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0040; END_IF;

(* 5. Alarm Words 1..8: Bit-Packed ANSI/ISA-18.2 Active Alarms *)
dwAlarmWord1 := 16#0000_0000;
IF bSafetyCriticalFaultTrip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0001; END_IF;
IF NOT bSafeDualLoop_EStopHealthy THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0002; END_IF;
IF NOT bSafeDualLoop_DoorLocked THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0004; END_IF;
IF bSIF_ChemicalEmergencyDumpAct THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0008; END_IF;
IF bSIF_OzoneCrowbarRelay_Tripped THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0010; END_IF;
IF bSIF_SpindleSTO_Engaged THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0020; END_IF;

dwAlarmWord2 := 16#0000_0000;
IF bAlarmLatched_ChuckVibration_HH THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0001; END_IF;
IF bChuckSpeedSensorFault_ChA THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0002; END_IF;
IF bChuckSpeedSensorFault_ChB THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0004; END_IF;
IF bChuckSpeedSensorFault_ChC THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0008; END_IF;

dwAlarmWord3 := 16#0000_0000;
IF bAlarmLatched_RF_Reflected_HH THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0001; END_IF;
IF bAlarmLatched_RF_Reflected_H THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0002; END_IF;
IF bMegasonic_RF_CouplerFault_ChA THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0004; END_IF;
IF bMegasonic_RF_CouplerFault_ChB THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0008; END_IF;
IF bMegasonic_RF_CouplerFault_ChC THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0010; END_IF;
IF bAlarmLatched_PiezoTemp_HH THEN dwAlarmWord3 := dwAlarmWord3 OR 16#0000_0020; END_IF;

dwAlarmWord4 := 16#0000_0000;
IF bAlarmLatched_WaferTemp_HH THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0001; END_IF;
IF bAlarmLatched_WaferTemp_H THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0002; END_IF;
IF rPyrometerOpticalSignal_ChA < 20.0 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0004; END_IF;
IF rPyrometerOpticalSignal_ChB < 20.0 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0008; END_IF;
IF rPyrometerOpticalSignal_ChC < 20.0 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#0000_0010; END_IF;

dwAlarmWord5 := 16#0000_0000;
IF bAlarmLatched_DHF_Flow_LL THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0001; END_IF;
IF bAlarmLatched_DHF_Flow_L THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0002; END_IF;
IF NOT bHealthy_SC1_Flow_ChA THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0004; END_IF;
IF NOT bHealthy_DHF_Flow_ChA THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0008; END_IF;

dwAlarmWord6 := 16#0000_0000;
IF bAlarmLatched_ExhaustOzone_HH THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0001; END_IF;
IF bAlarmLatched_ExhaustOzone_H THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0002; END_IF;
IF bAlarmLatched_AcidVapor_HH THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0004; END_IF;
IF bExhaust_OzoneSensorFault_ChA THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0008; END_IF;

dwAlarmWord7 := 16#0000_0000;
IF bAlarmLatched_ChamberPress_HH THEN dwAlarmWord7 := dwAlarmWord7 OR 16#0000_0001; END_IF;
IF bAlarmLatched_ChamberPress_LL THEN dwAlarmWord7 := dwAlarmWord7 OR 16#0000_0002; END_IF;
IF bAlarmLatched_FilmRupture_Risk THEN dwAlarmWord7 := dwAlarmWord7 OR 16#0000_0004; END_IF;

dwAlarmWord8 := 16#0000_0000;
IF bAlarmLatched_Discrepancy_General THEN dwAlarmWord8 := dwAlarmWord8 OR 16#0000_0001; END_IF;
IF NOT bHealthy_Spindle_ChA THEN dwAlarmWord8 := dwAlarmWord8 OR 16#0000_0002; END_IF;
IF NOT bHealthy_WaferTemp_ChA THEN dwAlarmWord8 := dwAlarmWord8 OR 16#0000_0004; END_IF;
IF NOT bHealthy_RF_Fwd_ChA THEN dwAlarmWord8 := dwAlarmWord8 OR 16#0000_0008; END_IF;
IF NOT bHealthy_Ozone_ChA THEN dwAlarmWord8 := dwAlarmWord8 OR 16#0000_0010; END_IF;

(* 6. Rolling 50-Wafer Statistical Process Control (SPC) Capability Calculations *)
IF bCycleCompleted AND (ePackMLState = 11) AND (tStateDwellTimer = tTaskScanTime) THEN
    (* Subtract oldest sample from running sums *)
    IF nSPC_Buffer_WriteIndex = 1 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_1;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_1 * rSPC_EtchDepth_Buffer_1);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_1;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_1;
        rSPC_EtchDepth_Buffer_1 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_1 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_1 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 2 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_2;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_2 * rSPC_EtchDepth_Buffer_2);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_2;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_2;
        rSPC_EtchDepth_Buffer_2 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_2 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_2 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 3 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_3;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_3 * rSPC_EtchDepth_Buffer_3);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_3;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_3;
        rSPC_EtchDepth_Buffer_3 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_3 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_3 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 4 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_4;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_4 * rSPC_EtchDepth_Buffer_4);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_4;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_4;
        rSPC_EtchDepth_Buffer_4 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_4 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_4 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 5 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_5;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_5 * rSPC_EtchDepth_Buffer_5);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_5;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_5;
        rSPC_EtchDepth_Buffer_5 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_5 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_5 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 6 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_6;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_6 * rSPC_EtchDepth_Buffer_6);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_6;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_6;
        rSPC_EtchDepth_Buffer_6 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_6 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_6 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 7 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_7;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_7 * rSPC_EtchDepth_Buffer_7);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_7;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_7;
        rSPC_EtchDepth_Buffer_7 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_7 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_7 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 8 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_8;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_8 * rSPC_EtchDepth_Buffer_8);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_8;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_8;
        rSPC_EtchDepth_Buffer_8 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_8 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_8 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 9 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_9;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_9 * rSPC_EtchDepth_Buffer_9);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_9;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_9;
        rSPC_EtchDepth_Buffer_9 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_9 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_9 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 10 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_10;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_10 * rSPC_EtchDepth_Buffer_10);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_10;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_10;
        rSPC_EtchDepth_Buffer_10 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_10 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_10 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 11 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_11;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_11 * rSPC_EtchDepth_Buffer_11);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_11;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_11;
        rSPC_EtchDepth_Buffer_11 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_11 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_11 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 12 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_12;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_12 * rSPC_EtchDepth_Buffer_12);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_12;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_12;
        rSPC_EtchDepth_Buffer_12 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_12 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_12 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 13 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_13;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_13 * rSPC_EtchDepth_Buffer_13);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_13;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_13;
        rSPC_EtchDepth_Buffer_13 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_13 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_13 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 14 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_14;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_14 * rSPC_EtchDepth_Buffer_14);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_14;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_14;
        rSPC_EtchDepth_Buffer_14 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_14 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_14 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 15 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_15;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_15 * rSPC_EtchDepth_Buffer_15);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_15;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_15;
        rSPC_EtchDepth_Buffer_15 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_15 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_15 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 16 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_16;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_16 * rSPC_EtchDepth_Buffer_16);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_16;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_16;
        rSPC_EtchDepth_Buffer_16 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_16 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_16 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 17 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_17;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_17 * rSPC_EtchDepth_Buffer_17);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_17;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_17;
        rSPC_EtchDepth_Buffer_17 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_17 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_17 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 18 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_18;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_18 * rSPC_EtchDepth_Buffer_18);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_18;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_18;
        rSPC_EtchDepth_Buffer_18 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_18 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_18 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 19 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_19;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_19 * rSPC_EtchDepth_Buffer_19);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_19;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_19;
        rSPC_EtchDepth_Buffer_19 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_19 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_19 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 20 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_20;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_20 * rSPC_EtchDepth_Buffer_20);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_20;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_20;
        rSPC_EtchDepth_Buffer_20 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_20 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_20 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 21 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_21;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_21 * rSPC_EtchDepth_Buffer_21);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_21;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_21;
        rSPC_EtchDepth_Buffer_21 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_21 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_21 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 22 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_22;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_22 * rSPC_EtchDepth_Buffer_22);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_22;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_22;
        rSPC_EtchDepth_Buffer_22 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_22 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_22 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 23 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_23;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_23 * rSPC_EtchDepth_Buffer_23);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_23;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_23;
        rSPC_EtchDepth_Buffer_23 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_23 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_23 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 24 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_24;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_24 * rSPC_EtchDepth_Buffer_24);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_24;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_24;
        rSPC_EtchDepth_Buffer_24 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_24 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_24 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 25 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_25;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_25 * rSPC_EtchDepth_Buffer_25);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_25;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_25;
        rSPC_EtchDepth_Buffer_25 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_25 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_25 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 26 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_26;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_26 * rSPC_EtchDepth_Buffer_26);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_26;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_26;
        rSPC_EtchDepth_Buffer_26 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_26 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_26 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 27 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_27;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_27 * rSPC_EtchDepth_Buffer_27);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_27;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_27;
        rSPC_EtchDepth_Buffer_27 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_27 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_27 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 28 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_28;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_28 * rSPC_EtchDepth_Buffer_28);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_28;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_28;
        rSPC_EtchDepth_Buffer_28 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_28 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_28 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 29 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_29;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_29 * rSPC_EtchDepth_Buffer_29);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_29;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_29;
        rSPC_EtchDepth_Buffer_29 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_29 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_29 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 30 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_30;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_30 * rSPC_EtchDepth_Buffer_30);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_30;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_30;
        rSPC_EtchDepth_Buffer_30 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_30 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_30 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 31 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_31;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_31 * rSPC_EtchDepth_Buffer_31);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_31;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_31;
        rSPC_EtchDepth_Buffer_31 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_31 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_31 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 32 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_32;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_32 * rSPC_EtchDepth_Buffer_32);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_32;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_32;
        rSPC_EtchDepth_Buffer_32 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_32 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_32 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 33 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_33;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_33 * rSPC_EtchDepth_Buffer_33);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_33;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_33;
        rSPC_EtchDepth_Buffer_33 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_33 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_33 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 34 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_34;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_34 * rSPC_EtchDepth_Buffer_34);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_34;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_34;
        rSPC_EtchDepth_Buffer_34 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_34 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_34 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 35 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_35;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_35 * rSPC_EtchDepth_Buffer_35);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_35;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_35;
        rSPC_EtchDepth_Buffer_35 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_35 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_35 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 36 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_36;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_36 * rSPC_EtchDepth_Buffer_36);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_36;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_36;
        rSPC_EtchDepth_Buffer_36 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_36 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_36 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 37 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_37;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_37 * rSPC_EtchDepth_Buffer_37);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_37;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_37;
        rSPC_EtchDepth_Buffer_37 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_37 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_37 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 38 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_38;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_38 * rSPC_EtchDepth_Buffer_38);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_38;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_38;
        rSPC_EtchDepth_Buffer_38 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_38 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_38 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 39 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_39;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_39 * rSPC_EtchDepth_Buffer_39);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_39;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_39;
        rSPC_EtchDepth_Buffer_39 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_39 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_39 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 40 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_40;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_40 * rSPC_EtchDepth_Buffer_40);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_40;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_40;
        rSPC_EtchDepth_Buffer_40 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_40 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_40 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 41 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_41;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_41 * rSPC_EtchDepth_Buffer_41);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_41;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_41;
        rSPC_EtchDepth_Buffer_41 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_41 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_41 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 42 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_42;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_42 * rSPC_EtchDepth_Buffer_42);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_42;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_42;
        rSPC_EtchDepth_Buffer_42 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_42 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_42 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 43 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_43;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_43 * rSPC_EtchDepth_Buffer_43);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_43;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_43;
        rSPC_EtchDepth_Buffer_43 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_43 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_43 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 44 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_44;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_44 * rSPC_EtchDepth_Buffer_44);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_44;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_44;
        rSPC_EtchDepth_Buffer_44 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_44 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_44 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 45 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_45;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_45 * rSPC_EtchDepth_Buffer_45);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_45;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_45;
        rSPC_EtchDepth_Buffer_45 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_45 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_45 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 46 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_46;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_46 * rSPC_EtchDepth_Buffer_46);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_46;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_46;
        rSPC_EtchDepth_Buffer_46 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_46 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_46 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 47 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_47;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_47 * rSPC_EtchDepth_Buffer_47);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_47;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_47;
        rSPC_EtchDepth_Buffer_47 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_47 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_47 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 48 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_48;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_48 * rSPC_EtchDepth_Buffer_48);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_48;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_48;
        rSPC_EtchDepth_Buffer_48 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_48 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_48 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 49 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_49;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_49 * rSPC_EtchDepth_Buffer_49);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_49;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_49;
        rSPC_EtchDepth_Buffer_49 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_49 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_49 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    IF nSPC_Buffer_WriteIndex = 50 THEN
        rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth - rSPC_EtchDepth_Buffer_50;
        rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth - (rSPC_EtchDepth_Buffer_50 * rSPC_EtchDepth_Buffer_50);
        rSPC_Sum_PRE := rSPC_Sum_PRE - rSPC_PRE_Buffer_50;
        rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders - rSPC_DefectAdder_Buffer_50;
        rSPC_EtchDepth_Buffer_50 := rEstimated_OxideEtchDepth_nm;
        rSPC_PRE_Buffer_50 := rSPC_ParticleRemovalEff_pct;
        rSPC_DefectAdder_Buffer_50 := rSPC_ParticleAdders_DefectLog;
    END_IF;
    (* Add newest sample to running accumulators *)
    rSPC_Sum_EtchDepth := rSPC_Sum_EtchDepth + rEstimated_OxideEtchDepth_nm;
    rSPC_SumSq_EtchDepth := rSPC_SumSq_EtchDepth + (rEstimated_OxideEtchDepth_nm * rEstimated_OxideEtchDepth_nm);
    rSPC_Sum_PRE := rSPC_Sum_PRE + rSPC_ParticleRemovalEff_pct;
    rSPC_Sum_DefectAdders := rSPC_Sum_DefectAdders + rSPC_ParticleAdders_DefectLog;
    nSPC_Buffer_WriteIndex := nSPC_Buffer_WriteIndex + 1;
    IF nSPC_Buffer_WriteIndex > 50 THEN
        nSPC_Buffer_WriteIndex := 1;
    END_IF;
    udiSPC_TotalWafersSampled := udiSPC_TotalWafersSampled + 1;
END_IF;

(* Continuous Evaluation of Mean, Standard Deviation, and Cpk *)
rSPC_OxideEtch_Mean_nm := rSPC_Sum_EtchDepth / 50.0;
rSPC_OxideEtch_StdDev_nm := SQRT(ABS(rSPC_SumSq_EtchDepth - ((rSPC_Sum_EtchDepth * rSPC_Sum_EtchDepth) / 50.0)) / 49.0);
IF rSPC_OxideEtch_StdDev_nm > 0.0001 THEN
    (* Cpk calculation: USL = 1.15 * SP, LSL = 0.85 * SP *)
    rSPC_OxideEtch_Cpk := MIN(((rRecipe_DHF_TargetEtchDepth_nm * 1.15) - rSPC_OxideEtch_Mean_nm) / (3.0 * rSPC_OxideEtch_StdDev_nm),
                              (rSPC_OxideEtch_Mean_nm - (rRecipe_DHF_TargetEtchDepth_nm * 0.85)) / (3.0 * rSPC_OxideEtch_StdDev_nm));
ELSE
    rSPC_OxideEtch_Cpk := 2.50; (* Ideal capability *)
END_IF;
rSPC_ChuckVibration_Peak_um := rChuck_RadialVibration_um;

END_FUNCTION_BLOCK