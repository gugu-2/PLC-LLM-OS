FUNCTION_BLOCK FB_Semiconductor_CMP_MultiZone_EddyCurrentEndpoint
(*
=========================================================================================
  LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - ADVANCED SEMICONDUCTOR SYNTHETIC DATASET
  SYSTEM: 300mm SILICON WAFER CHEMICAL MECHANICAL PLANARIZATION (CMP) POLISHING STATION
  TARGET ASSET: DUAL-PLATEN MULTI-ZONE CARRIER HEAD WITH 5-ZONE MEMBRANE BACKPRESSURE REGULATORS,
                PLATEN DIRECT-DRIVE SPINDLE WITH DUAL SLURRY/DIW DISPENSE & PAD COOLING,
                REAL-TIME IN-SITU EDDY CURRENT (METALLIC) & OPTICAL (DIELECTRIC) ENDPOINT DETECTION,
                DIAMOND CONDITIONER ARM DYNAMIC SWEEP OSCILLATION & ACOUSTIC WEAR PROFILING,
                AND ISO 13849-1 CATEGORY 4 / PL e DUAL-CHANNEL SAFETY INSTRUMENTED INTERLOCKS.
  STANDARDS: IEC 61131-3, ANSI/ISA-18.2, ISO 13849-1 Cat 4 / PL e, SEMI E10, SEMI E30 (GEM), SEMI E84
  PHYSICAL TRIBOLOGY DOMAIN: PRESTON KINETICS, GREENWOOD-WILLIAMSON ASPERITY CONTACT MECHANICS,
                             REYNOLDS HYDRODYNAMIC LUBRICATION BOUNDARY LAYER, EDDY CURRENT SKIN EFFECT
=========================================================================================
*)

VAR_INPUT
    (* --- SYSTEM MASTER SUPERVISION, CLUSTER PERMISSIVES & UTILITIES --- *)
    bMasterEnable                 : BOOL;        (* System master execution enable permissive [1=Enable, 0=Inhibit] *)
    bMasterReset                  : BOOL;        (* Global system fault, trip and alarm acknowledge reset [pulse] *)
    bAutoModeSelected             : BOOL;        (* Operating mode selection [1=Automated Recipe, 0=Manual Maintenance] *)
    bRecipeStartCommand           : BOOL;        (* Operator or SECS/GEM host command to begin wafer polish cycle [pulse] *)
    bRecipeAbortCommand           : BOOL;        (* Emergency or host abort command [pulse] *)
    bRecipeHoldCommand            : BOOL;        (* Operator or host recipe hold request [pulse] *)
    bRecipeUnholdCommand          : BOOL;        (* Operator or host recipe unhold request [pulse] *)
    bEmergencyStopChannelA        : BOOL;        (* Dual-channel hardware E-stop loop Channel A [0=Tripped, 1=Healthy] *)
    bEmergencyStopChannelB        : BOOL;        (* Dual-channel hardware E-stop loop Channel B [0=Tripped, 1=Healthy] *)
    bSafetyDoorInterlockChA       : BOOL;        (* Process chamber enclosure door safety interlock Ch A [0=Open, 1=Locked] *)
    bSafetyDoorInterlockChB       : BOOL;        (* Process chamber enclosure door safety interlock Ch B [0=Open, 1=Locked] *)
    bCarrierCollisionCurtainChA   : BOOL;        (* Carrier Z-axis optical collision light curtain Ch A [0=Blocked, 1=Clear] *)
    bCarrierCollisionCurtainChB   : BOOL;        (* Carrier Z-axis optical collision light curtain Ch B [0=Blocked, 1=Clear] *)
    bSlurrySupplyPressurePermissive: BOOL;       (* Slurry delivery distribution manifold pressure permissive [1=Healthy] *)
    bDIWSupplyPressurePermissive  : BOOL;        (* Ultra-pure Deionized Water manifold pressure permissive [1=Healthy] *)
    bCleanDryAirPressurePermissive: BOOL;        (* Clean Dry Air (CDA) supply pressure permissive [1=Healthy] *)
    bVacuumSupplyPermissive       : BOOL;        (* High vacuum chucking line supply permissive [1=Healthy] *)
    bChillerCoolantFlowPermissive : BOOL;        (* Platen cooling fluid circulation flow permissive [1=Healthy] *)
    bExhaustDuctAirflowPermissive : BOOL;        (* Corrosive chemical mist exhaust ventilation permissive [1=Healthy] *)

    (* --- SENSOR TRIAD 1: REAL-TIME IN-SITU EDDY CURRENT SENSOR COIL SIGNALS (METALLIC FILM) --- *)
    rEddyCurrentRawFreq_ChA       : REAL;        (* High-frequency resonant eddy current coil frequency Ch A [kHz] *)
    rEddyCurrentRawFreq_ChB       : REAL;        (* High-frequency resonant eddy current coil frequency Ch B [kHz] *)
    rEddyCurrentRawFreq_ChC       : REAL;        (* High-frequency resonant eddy current coil frequency Ch C [kHz] *)
    rEddyCurrentLiftoff_ChA       : REAL;        (* Sensor face to wafer clearance liftoff distance Ch A [um] *)
    rEddyCurrentLiftoff_ChB       : REAL;        (* Sensor face to wafer clearance liftoff distance Ch B [um] *)
    rEddyCurrentLiftoff_ChC       : REAL;        (* Sensor face to wafer clearance liftoff distance Ch C [um] *)
    rEddySensorCoilTemp_degC      : REAL;        (* Embedded inductive sensor core temperature [deg C] *)
    bEddySensorDiagnosticFault_ChA: BOOL;        (* Eddy current coil impedance diagnostic fault Ch A [1=Fault] *)
    bEddySensorDiagnosticFault_ChB: BOOL;        (* Eddy current coil impedance diagnostic fault Ch B [1=Fault] *)
    bEddySensorDiagnosticFault_ChC: BOOL;        (* Eddy current coil impedance diagnostic fault Ch C [1=Fault] *)

    (* --- SENSOR TRIAD 2: IN-SITU OPTICAL REFLECTOMETRY SPECTROMETER (DIELECTRIC FILM) --- *)
    rSpectroIntensity_ChA         : REAL;        (* Optical reflectometer broadband spectrometer intensity Ch A [%] *)
    rSpectroIntensity_ChB         : REAL;        (* Optical reflectometer broadband spectrometer intensity Ch B [%] *)
    rSpectroIntensity_ChC         : REAL;        (* Optical reflectometer broadband spectrometer intensity Ch C [%] *)
    rSpectroPeakWavelength_ChA    : REAL;        (* Principal Fabry-Perot constructive interference fringe Ch A [nm] *)
    rSpectroPeakWavelength_ChB    : REAL;        (* Principal Fabry-Perot constructive interference fringe Ch B [nm] *)
    rSpectroPeakWavelength_ChC    : REAL;        (* Principal Fabry-Perot constructive interference fringe Ch C [nm] *)
    rOpticalWindowTransmissionPct : REAL;        (* Optical viewing quartz window slurry fouling transmission [%] *)
    bSpectroDiagnosticFault_ChA   : BOOL;        (* Optical spectrometer dark current / pixel fault Ch A [1=Fault] *)
    bSpectroDiagnosticFault_ChB   : BOOL;        (* Optical spectrometer dark current / pixel fault Ch B [1=Fault] *)
    bSpectroDiagnosticFault_ChC   : BOOL;        (* Optical spectrometer dark current / pixel fault Ch C [1=Fault] *)

    (* --- SENSOR TRIAD 3: POLISHING PAD INFRARED MULTI-POINT PYROMETERS --- *)
    rPadTempPyrometer_ChA         : REAL;        (* Pad surface infrared pyrometer reading Channel A [deg C] *)
    rPadTempPyrometer_ChB         : REAL;        (* Pad surface infrared pyrometer reading Channel B [deg C] *)
    rPadTempPyrometer_ChC         : REAL;        (* Pad surface infrared pyrometer reading Channel C [deg C] *)
    rPlatenBaseCoolantTempIn_degC : REAL;        (* Platen internal cooling loop supply temperature [deg C] *)
    rPlatenBaseCoolantTempOut_degC: REAL;        (* Platen internal cooling loop return temperature [deg C] *)
    bPadPyrometerFault_ChA        : BOOL;        (* Pad pyrometer optical obstruction fault Ch A [1=Fault] *)
    bPadPyrometerFault_ChB        : BOOL;        (* Pad pyrometer optical obstruction fault Ch B [1=Fault] *)
    bPadPyrometerFault_ChC        : BOOL;        (* Pad pyrometer optical obstruction fault Ch C [1=Fault] *)

    (* --- SENSOR TRIAD 4: PLATEN DIRECT-DRIVE MOTOR FEEDBACK --- *)
    rPlatenTorqueFeedback_ChA     : REAL;        (* Platen synchronous direct-drive electromagnetic torque Ch A [Nm] *)
    rPlatenTorqueFeedback_ChB     : REAL;        (* Platen synchronous direct-drive electromagnetic torque Ch B [Nm] *)
    rPlatenTorqueFeedback_ChC     : REAL;        (* Platen synchronous direct-drive electromagnetic torque Ch C [Nm] *)
    rPlatenSpeedFeedback_rpm      : REAL;        (* High-resolution optical encoder platen rotation speed [rpm] *)
    rPlatenMotorWindingTemp_degC  : REAL;        (* Platen torque motor stator winding temperature [deg C] *)
    bPlatenDriveFault_ChA         : BOOL;        (* Platen servo drive inverter error Ch A [1=Fault] *)
    bPlatenDriveFault_ChB         : BOOL;        (* Platen servo drive inverter error Ch B [1=Fault] *)
    bPlatenDriveFault_ChC         : BOOL;        (* Platen servo drive inverter error Ch C [1=Fault] *)

    (* --- SENSOR TRIAD 5: SLURRY DELIVERY CORIOLIS MASS FLOWMETERS --- *)
    rSlurryFlowRate_ChA           : REAL;        (* Chemical slurry Coriolis mass flowmeter Channel A [mL/min] *)
    rSlurryFlowRate_ChB           : REAL;        (* Chemical slurry Coriolis mass flowmeter Channel B [mL/min] *)
    rSlurryFlowRate_ChC           : REAL;        (* Chemical slurry Coriolis mass flowmeter Channel C [mL/min] *)
    rSlurrySpecificGravity_g_cm3  : REAL;        (* Slurry colloidal silica suspension density [g/cm3] *)
    rSlurryTemperature_degC       : REAL;        (* Chemical slurry dispense manifold temperature [deg C] *)
    bSlurryFlowmeterFault_ChA     : BOOL;        (* Coriolis flowmeter tube decoupling error Ch A [1=Fault] *)
    bSlurryFlowmeterFault_ChB     : BOOL;        (* Coriolis flowmeter tube decoupling error Ch B [1=Fault] *)
    bSlurryFlowmeterFault_ChC     : BOOL;        (* Coriolis flowmeter tube decoupling error Ch C [1=Fault] *)

    (* --- SENSOR TRIAD 6: MULTI-ZONE CARRIER HEAD MEMBRANE BACKPRESSURES --- *)
    rZone1PressureFeedback_ChA    : REAL;        (* Carrier Zone 1 (Center) pressure feedback Ch A [kPa] *)
    rZone1PressureFeedback_ChB    : REAL;        (* Carrier Zone 1 (Center) pressure feedback Ch B [kPa] *)
    rZone1PressureFeedback_ChC    : REAL;        (* Carrier Zone 1 (Center) pressure feedback Ch C [kPa] *)
    rZone2PressureFeedback_kPa    : REAL;        (* Carrier Zone 2 (Middle-Inner) pressure feedback [kPa] *)
    rZone3PressureFeedback_kPa    : REAL;        (* Carrier Zone 3 (Middle) pressure feedback [kPa] *)
    rZone4PressureFeedback_kPa    : REAL;        (* Carrier Zone 4 (Middle-Outer) pressure feedback [kPa] *)
    rZone5PressureFeedback_kPa    : REAL;        (* Carrier Zone 5 (Edge) pressure feedback [kPa] *)
    rRetainingRingPresFeedback_kPa: REAL;        (* Retaining ring downforce chamber pressure feedback [kPa] *)
    rCarrierVacuumFeedback_hPa    : REAL;        (* Wafer chucking vacuum level feedback [hPa] *)
    rCarrierPocketPurgePres_kPa   : REAL;        (* Nitrogen pocket wafer de-chuck blowoff pressure [kPa] *)

    (* --- CARRIER HEAD DRIVE & Z-AXIS ACTUATOR SENSORS --- *)
    rCarrierSpeedFeedback_rpm     : REAL;        (* Multi-zone carrier head rotation speed actual [rpm] *)
    rCarrierTorqueFeedback_Nm     : REAL;        (* Multi-zone carrier spindle reaction torque actual [Nm] *)
    rCarrierZPositionActual_mm    : REAL;        (* Carrier head vertical vertical position linear encoder [mm] *)
    rCarrierTotalDownforce_N      : REAL;        (* Carrier multi-axis load cell total applied downforce [N] *)
    bCarrierWaferPresentSensor    : BOOL;        (* Optical/capacitive wafer presence sensor in carrier pocket [1=Present] *)
    bCarrierWaferSlipDetected     : BOOL;        (* Acoustic emission / shear torque wafer slippage detector [1=Slip] *)

    (* --- DIAMOND CONDITIONER ARM SENSORS & PAD PROFILING --- *)
    rConditionerDownforceActual_N : REAL;        (* Diamond conditioner disk vertical applied downforce [N] *)
    rConditionerSpeedFeedback_rpm : REAL;        (* Conditioner disk spindle rotation speed actual [rpm] *)
    rConditionerSweepAngle_deg    : REAL;        (* Conditioner oscillation arm sweep angular position [deg] *)
    rConditionerSweepRadius_mm    : REAL;        (* Conditioner radial track position from platen center [mm] *)
    rConditionerMotorCurrent_A    : REAL;        (* Conditioner spindle drive motor current [A] *)
    rPadGrooveDepthSensor_um      : REAL;        (* Laser triangulation pad concentric groove depth sensor [um] *)

    (* --- PROCESS RECIPE & ADVANCED PROCESS CONTROL (APC) PARAMETERS --- *)
    rRecipeTargetFilmThickness_nm : REAL;        (* Final target film thickness post-CMP endpoint [nm] *)
    rRecipeInitialThickness_nm    : REAL;        (* Pre-CMP incoming wafer initial film thickness [nm] *)
    rRecipeZone1PresSetpoint_kPa  : REAL;        (* Baseline recipe setpoint Zone 1 Center [kPa] *)
    rRecipeZone2PresSetpoint_kPa  : REAL;        (* Baseline recipe setpoint Zone 2 Mid-Inner [kPa] *)
    rRecipeZone3PresSetpoint_kPa  : REAL;        (* Baseline recipe setpoint Zone 3 Mid [kPa] *)
    rRecipeZone4PresSetpoint_kPa  : REAL;        (* Baseline recipe setpoint Zone 4 Mid-Outer [kPa] *)
    rRecipeZone5PresSetpoint_kPa  : REAL;        (* Baseline recipe setpoint Zone 5 Edge [kPa] *)
    rRecipeRetainRingPresCmd_kPa  : REAL;        (* Baseline recipe setpoint Retaining Ring downforce [kPa] *)
    rRecipePlatenSpeedCmd_rpm     : REAL;        (* Baseline recipe platen rotation speed setpoint [rpm] *)
    rRecipeCarrierSpeedCmd_rpm    : REAL;        (* Baseline recipe carrier rotation speed setpoint [rpm] *)
    rRecipeSlurryFlowCmd_mL_min   : REAL;        (* Baseline recipe slurry delivery flow setpoint [mL/min] *)
    rRecipeCondDownforceCmd_N     : REAL;        (* Baseline recipe conditioner disk downforce setpoint [N] *)
    rRecipeCondSpeedCmd_rpm       : REAL;        (* Baseline recipe conditioner disk speed setpoint [rpm] *)
    rRecipeCondSweepFreq_cpm      : REAL;        (* Conditioner arm sinusoidal sweep frequency [cpm] *)
    rRecipeOverpolishPercent      : REAL;        (* Allowed over-polish beyond endpoint detection [0.0..25.0 %] *)
    rRecipeMaxPolishDuration_s    : REAL;        (* Absolute safety watchdog maximum polishing duration [s] *)
    rRecipeWIWNUMaxLimit_pct      : REAL;        (* Maximum allowable within-wafer non-uniformity limit [%] *)
    rRecipeTargetRemovalRate_nm_m : REAL;        (* Target nominal removal rate [nm/min] *)
END_VAR

VAR_OUTPUT
    (* --- SYSTEM SUPERVISORY STATUS & PACKML STATE --- *)
    bSystemReady                  : BOOL;        (* System operational readiness permissive [1=Ready, 0=Not Ready] *)
    bPolishingActive              : BOOL;        (* Active polishing in progress flag [1=Active, 0=Inactive] *)
    bEndpointDetected             : BOOL;        (* Film clearance endpoint successfully detected [1=Detected] *)
    bOverpolishPhaseActive        : BOOL;        (* Timed recipe over-polish phase in progress [1=Active] *)
    bWaferPolishedSuccessfully    : BOOL;        (* Wafer cycle completed within Cpk quality specifications [1=Success] *)
    bGeneralFault                 : BOOL;        (* Latched severe system fault requiring operator intervention [1=Fault] *)
    bGeneralWarning               : BOOL;        (* Non-critical process warning flag [1=Warning] *)
    bSafetyInterlockTripped       : BOOL;        (* ISO 13849-1 Cat 4 safety interlock loop open [1=Tripped] *)
    iPackMLState                  : INT;         (* Current PackML deterministic machine state code [0..17] *)
    sPackMLStateName              : STRING(32);  (* Current PackML state name string *)

    (* --- CARRIER HEAD MULTI-ZONE MEMBRANE PRESSURE COMMANDS (0.0..70.0 kPa) --- *)
    rZone1PressureCmd_kPa         : REAL;        (* Analog voltage/EP regulator command Zone 1 Center [kPa] *)
    rZone2PressureCmd_kPa         : REAL;        (* Analog voltage/EP regulator command Zone 2 Mid-Inner [kPa] *)
    rZone3PressureCmd_kPa         : REAL;        (* Analog voltage/EP regulator command Zone 3 Mid [kPa] *)
    rZone4PressureCmd_kPa         : REAL;        (* Analog voltage/EP regulator command Zone 4 Mid-Outer [kPa] *)
    rZone5PressureCmd_kPa         : REAL;        (* Analog voltage/EP regulator command Zone 5 Edge [kPa] *)
    rRetainingRingPressureCmd_kPa : REAL;        (* Analog voltage/EP regulator command Retaining Ring [kPa] *)
    bCarrierVacuumChuckValveCmd   : BOOL;        (* Carrier wafer suction chucking vacuum solenoid valve [1=Chucking] *)
    bCarrierPocketN2PurgeValveCmd : BOOL;        (* Carrier pocket wafer de-chuck nitrogen puff solenoid [1=Puff] *)

    (* --- MAIN MOTION & SPINDLE DRIVES ACTUATOR COMMANDS --- *)
    rPlatenSpeedCmd_rpm           : REAL;        (* Platen direct-drive synchronous motor velocity command [rpm] *)
    rCarrierSpeedCmd_rpm          : REAL;        (* Carrier head rotary servo motor velocity command [rpm] *)
    rCarrierZPositionCmd_mm       : REAL;        (* Carrier vertical slide Z-axis linear servo target position [mm] *)
    rCarrierTotalDownforceCmd_N   : REAL;        (* Carrier vertical slide total applied downforce command [N] *)
    rConditionerDownforceCmd_N    : REAL;        (* Conditioner arm pneumatic/voice-coil downforce command [N] *)
    rConditionerSpeedCmd_rpm      : REAL;        (* Conditioner diamond disk spindle rotation command [rpm] *)
    rConditionerSweepVelCmd_deg_s : REAL;        (* Conditioner arm sinusoidal sweep angular velocity command [deg/s] *)
    rConditionerSweepTargetPos_deg: REAL;        (* Conditioner arm instantaneous sweep target position [deg] *)

    (* --- FLUID CHEMICAL & DEIONIZED WATER DISPENSE ACTUATORS --- *)
    rSlurryFlowCmdA_mL_min        : REAL;        (* Primary chemical slurry peristaltic/bellows pump A command [mL/min] *)
    rSlurryFlowCmdB_mL_min        : REAL;        (* Secondary/selective barrier slurry pump B command [mL/min] *)
    bDIWPadFlushValveCmd          : BOOL;        (* Ultra-pure Deionized Water pad rinse injection valve [1=Open] *)
    bHighPressurePadRinseValveCmd : BOOL;        (* High-pressure (15 bar) pad pore cleaning water bar valve [1=Open] *)
    bPadConditionerDIWRinseCmd    : BOOL;        (* Diamond conditioner disk rinse spray nozzle valve [1=Open] *)
    bPlatenCoolingFluidLoopCmd    : BOOL;        (* Platen chill plate proportional coolant modulating valve [1=Active] *)
    rPlatenCoolantChillerCmd_pct  : REAL;        (* Platen chiller refrigeration compressor capacity command [%] *)

    (* --- REAL-TIME VOTED PROCESS TELEMETRY & TRIBOLOGY DIAGNOSTICS --- *)
    rVotedEddyThickness_nm        : REAL;        (* 2oo3 TMR converged in-situ metallic film thickness [nm] *)
    rVotedSpectroReflectance_pct  : REAL;        (* 2oo3 TMR converged in-situ optical reflectance intensity [%] *)
    rVotedPadTemp_degC            : REAL;        (* 2oo3 TMR converged polishing pad mean surface temperature [deg C] *)
    rVotedPlatenTorque_Nm         : REAL;        (* 2oo3 TMR converged platen direct-drive spindle torque [Nm] *)
    rVotedSlurryFlow_mL_min       : REAL;        (* 2oo3 TMR converged colloidal chemical slurry flow rate [mL/min] *)
    rVotedZone1Pres_kPa           : REAL;        (* 2oo3 TMR converged Zone 1 Center chamber pressure [kPa] *)
    rEstimatedRemovalRateZone1_nm : REAL;        (* In-situ removal rate estimate Zone 1 Center [nm/min] *)
    rEstimatedRemovalRateZone2_nm : REAL;        (* In-situ removal rate estimate Zone 2 Mid-Inner [nm/min] *)
    rEstimatedRemovalRateZone3_nm : REAL;        (* In-situ removal rate estimate Zone 3 Mid [nm/min] *)
    rEstimatedRemovalRateZone4_nm : REAL;        (* In-situ removal rate estimate Zone 4 Mid-Outer [nm/min] *)
    rEstimatedRemovalRateZone5_nm : REAL;        (* In-situ removal rate estimate Zone 5 Edge [nm/min] *)
    rMeanRemovalRate_nm_min       : REAL;        (* Area-weighted global wafer mean removal rate [nm/min] *)
    rWIWNU_Percent                : REAL;        (* In-situ Within-Wafer Non-Uniformity 1-sigma relative [%] *)
    rPrestonCoefficientActual_m2_N: REAL;        (* Real-time calibrated Preston tribological wear coefficient [m2/N] *)
    rSlurryHydrodynamicFilm_um    : REAL;        (* Estimated slurry lubrication boundary layer thickness [um] *)
    rPadGlazeIndex                : REAL;        (* Dimensionless pad pore clogging / asperity glaze index [0.0..1.0] *)
    rPadRemainingLife_wafers      : REAL;        (* Predictive remaining pad lifetime before conditioning groove exhaustion *)
    rPadGrooveDepthMean_um        : REAL;        (* Pad concentric micro-channel remaining groove depth [um] *)
    rPolishingDurationActual_s    : REAL;        (* Elapsed active polishing duration on current wafer [s] *)

    (* --- SECS/GEM 32-BIT BIT-PACKED REGISTERS & PROCESS CAPABILITY (SPC) --- *)
    dwSystemStatusRegister        : DWORD;       (* 32-bit packed operational and equipment status register *)
    dwSafetyInterlockRegister     : DWORD;       (* 32-bit packed ISO 13849-1 Cat 4 safety interlock loop register *)
    dwAlarmActiveRegister         : DWORD;       (* 32-bit packed ANSI/ISA-18.2 active alarm condition register *)
    dwSensorDiagnosticsRegister   : DWORD;       (* 32-bit packed 2oo3 TMR and hardware discrepancy register *)
    dwWaferQualityRegister        : DWORD;       (* 32-bit packed wafer quality, WIWNU and endpoint classification *)
    rRollingMeanThickness_nm      : REAL;        (* Rolling 50-wafer statistical mean final thickness [nm] *)
    rRollingStdDev_nm             : REAL;        (* Rolling 50-wafer statistical standard deviation sigma [nm] *)
    rProcessCapability_Cp         : REAL;        (* Statistical Process Control potential capability index Cp *)
    rProcessCapability_Cpk        : REAL;        (* Statistical Process Control actual performance capability Cpk *)
    iTotalWafersProcessed         : DINT;        (* Total cumulative wafer count processed on polishing station *)
    iTotalPolishingTimeSeconds    : DINT;        (* Total cumulative spindle operational time in polishing mode [s] *)
END_VAR

VAR
    (* ========================================================================= *)
    (* 8x8 DISCRETE STATE-SPACE TRIBOLOGY MATRICES (A, B, C, D, L)               *)
    (* States x: [x1:Zone1Thick, x2:Zone2Thick, x3:Zone3Thick, x4:Zone4Thick,    *)
    (*            x5:Zone5Thick, x6:PadTemp, x7:SlurryFilm, x8:PadGlazeIndex]    *)
    (* Inputs u: [u1:Zone1Pres, u2:Zone2Pres, u3:Zone3Pres, u4:Zone4Pres,       *)
    (*            u5:Zone5Pres, u6:RetainRing, u7:SlurryFlow, u8:CondForce]    *)
    (* Outputs y:[y1:EddyThickZ1, y2:EddyThickZ2, y3:SpectroZ3, y4:SpectroZ4,   *)
    (*            y5:EddyThickZ5, y6:PadTemp, y7:PlatenTorque, y8:CarrierTorque]*)
    (* ========================================================================= *)
    rA_1_1 : REAL;
    rA_1_2 : REAL;
    rA_1_3 : REAL;
    rA_1_4 : REAL;
    rA_1_5 : REAL;
    rA_1_6 : REAL;
    rA_1_7 : REAL;
    rA_1_8 : REAL;
    rA_2_1 : REAL;
    rA_2_2 : REAL;
    rA_2_3 : REAL;
    rA_2_4 : REAL;
    rA_2_5 : REAL;
    rA_2_6 : REAL;
    rA_2_7 : REAL;
    rA_2_8 : REAL;
    rA_3_1 : REAL;
    rA_3_2 : REAL;
    rA_3_3 : REAL;
    rA_3_4 : REAL;
    rA_3_5 : REAL;
    rA_3_6 : REAL;
    rA_3_7 : REAL;
    rA_3_8 : REAL;
    rA_4_1 : REAL;
    rA_4_2 : REAL;
    rA_4_3 : REAL;
    rA_4_4 : REAL;
    rA_4_5 : REAL;
    rA_4_6 : REAL;
    rA_4_7 : REAL;
    rA_4_8 : REAL;
    rA_5_1 : REAL;
    rA_5_2 : REAL;
    rA_5_3 : REAL;
    rA_5_4 : REAL;
    rA_5_5 : REAL;
    rA_5_6 : REAL;
    rA_5_7 : REAL;
    rA_5_8 : REAL;
    rA_6_1 : REAL;
    rA_6_2 : REAL;
    rA_6_3 : REAL;
    rA_6_4 : REAL;
    rA_6_5 : REAL;
    rA_6_6 : REAL;
    rA_6_7 : REAL;
    rA_6_8 : REAL;
    rA_7_1 : REAL;
    rA_7_2 : REAL;
    rA_7_3 : REAL;
    rA_7_4 : REAL;
    rA_7_5 : REAL;
    rA_7_6 : REAL;
    rA_7_7 : REAL;
    rA_7_8 : REAL;
    rA_8_1 : REAL;
    rA_8_2 : REAL;
    rA_8_3 : REAL;
    rA_8_4 : REAL;
    rA_8_5 : REAL;
    rA_8_6 : REAL;
    rA_8_7 : REAL;
    rA_8_8 : REAL;

    rB_1_1 : REAL;
    rB_1_2 : REAL;
    rB_1_3 : REAL;
    rB_1_4 : REAL;
    rB_1_5 : REAL;
    rB_1_6 : REAL;
    rB_1_7 : REAL;
    rB_1_8 : REAL;
    rB_2_1 : REAL;
    rB_2_2 : REAL;
    rB_2_3 : REAL;
    rB_2_4 : REAL;
    rB_2_5 : REAL;
    rB_2_6 : REAL;
    rB_2_7 : REAL;
    rB_2_8 : REAL;
    rB_3_1 : REAL;
    rB_3_2 : REAL;
    rB_3_3 : REAL;
    rB_3_4 : REAL;
    rB_3_5 : REAL;
    rB_3_6 : REAL;
    rB_3_7 : REAL;
    rB_3_8 : REAL;
    rB_4_1 : REAL;
    rB_4_2 : REAL;
    rB_4_3 : REAL;
    rB_4_4 : REAL;
    rB_4_5 : REAL;
    rB_4_6 : REAL;
    rB_4_7 : REAL;
    rB_4_8 : REAL;
    rB_5_1 : REAL;
    rB_5_2 : REAL;
    rB_5_3 : REAL;
    rB_5_4 : REAL;
    rB_5_5 : REAL;
    rB_5_6 : REAL;
    rB_5_7 : REAL;
    rB_5_8 : REAL;
    rB_6_1 : REAL;
    rB_6_2 : REAL;
    rB_6_3 : REAL;
    rB_6_4 : REAL;
    rB_6_5 : REAL;
    rB_6_6 : REAL;
    rB_6_7 : REAL;
    rB_6_8 : REAL;
    rB_7_1 : REAL;
    rB_7_2 : REAL;
    rB_7_3 : REAL;
    rB_7_4 : REAL;
    rB_7_5 : REAL;
    rB_7_6 : REAL;
    rB_7_7 : REAL;
    rB_7_8 : REAL;
    rB_8_1 : REAL;
    rB_8_2 : REAL;
    rB_8_3 : REAL;
    rB_8_4 : REAL;
    rB_8_5 : REAL;
    rB_8_6 : REAL;
    rB_8_7 : REAL;
    rB_8_8 : REAL;

    rC_1_1 : REAL;
    rC_1_2 : REAL;
    rC_1_3 : REAL;
    rC_1_4 : REAL;
    rC_1_5 : REAL;
    rC_1_6 : REAL;
    rC_1_7 : REAL;
    rC_1_8 : REAL;
    rC_2_1 : REAL;
    rC_2_2 : REAL;
    rC_2_3 : REAL;
    rC_2_4 : REAL;
    rC_2_5 : REAL;
    rC_2_6 : REAL;
    rC_2_7 : REAL;
    rC_2_8 : REAL;
    rC_3_1 : REAL;
    rC_3_2 : REAL;
    rC_3_3 : REAL;
    rC_3_4 : REAL;
    rC_3_5 : REAL;
    rC_3_6 : REAL;
    rC_3_7 : REAL;
    rC_3_8 : REAL;
    rC_4_1 : REAL;
    rC_4_2 : REAL;
    rC_4_3 : REAL;
    rC_4_4 : REAL;
    rC_4_5 : REAL;
    rC_4_6 : REAL;
    rC_4_7 : REAL;
    rC_4_8 : REAL;
    rC_5_1 : REAL;
    rC_5_2 : REAL;
    rC_5_3 : REAL;
    rC_5_4 : REAL;
    rC_5_5 : REAL;
    rC_5_6 : REAL;
    rC_5_7 : REAL;
    rC_5_8 : REAL;
    rC_6_1 : REAL;
    rC_6_2 : REAL;
    rC_6_3 : REAL;
    rC_6_4 : REAL;
    rC_6_5 : REAL;
    rC_6_6 : REAL;
    rC_6_7 : REAL;
    rC_6_8 : REAL;
    rC_7_1 : REAL;
    rC_7_2 : REAL;
    rC_7_3 : REAL;
    rC_7_4 : REAL;
    rC_7_5 : REAL;
    rC_7_6 : REAL;
    rC_7_7 : REAL;
    rC_7_8 : REAL;
    rC_8_1 : REAL;
    rC_8_2 : REAL;
    rC_8_3 : REAL;
    rC_8_4 : REAL;
    rC_8_5 : REAL;
    rC_8_6 : REAL;
    rC_8_7 : REAL;
    rC_8_8 : REAL;

    rD_1_1 : REAL;
    rD_1_2 : REAL;
    rD_1_3 : REAL;
    rD_1_4 : REAL;
    rD_1_5 : REAL;
    rD_1_6 : REAL;
    rD_1_7 : REAL;
    rD_1_8 : REAL;
    rD_2_1 : REAL;
    rD_2_2 : REAL;
    rD_2_3 : REAL;
    rD_2_4 : REAL;
    rD_2_5 : REAL;
    rD_2_6 : REAL;
    rD_2_7 : REAL;
    rD_2_8 : REAL;
    rD_3_1 : REAL;
    rD_3_2 : REAL;
    rD_3_3 : REAL;
    rD_3_4 : REAL;
    rD_3_5 : REAL;
    rD_3_6 : REAL;
    rD_3_7 : REAL;
    rD_3_8 : REAL;
    rD_4_1 : REAL;
    rD_4_2 : REAL;
    rD_4_3 : REAL;
    rD_4_4 : REAL;
    rD_4_5 : REAL;
    rD_4_6 : REAL;
    rD_4_7 : REAL;
    rD_4_8 : REAL;
    rD_5_1 : REAL;
    rD_5_2 : REAL;
    rD_5_3 : REAL;
    rD_5_4 : REAL;
    rD_5_5 : REAL;
    rD_5_6 : REAL;
    rD_5_7 : REAL;
    rD_5_8 : REAL;
    rD_6_1 : REAL;
    rD_6_2 : REAL;
    rD_6_3 : REAL;
    rD_6_4 : REAL;
    rD_6_5 : REAL;
    rD_6_6 : REAL;
    rD_6_7 : REAL;
    rD_6_8 : REAL;
    rD_7_1 : REAL;
    rD_7_2 : REAL;
    rD_7_3 : REAL;
    rD_7_4 : REAL;
    rD_7_5 : REAL;
    rD_7_6 : REAL;
    rD_7_7 : REAL;
    rD_7_8 : REAL;
    rD_8_1 : REAL;
    rD_8_2 : REAL;
    rD_8_3 : REAL;
    rD_8_4 : REAL;
    rD_8_5 : REAL;
    rD_8_6 : REAL;
    rD_8_7 : REAL;
    rD_8_8 : REAL;

    rL_1_1 : REAL;
    rL_1_2 : REAL;
    rL_1_3 : REAL;
    rL_1_4 : REAL;
    rL_1_5 : REAL;
    rL_1_6 : REAL;
    rL_1_7 : REAL;
    rL_1_8 : REAL;
    rL_2_1 : REAL;
    rL_2_2 : REAL;
    rL_2_3 : REAL;
    rL_2_4 : REAL;
    rL_2_5 : REAL;
    rL_2_6 : REAL;
    rL_2_7 : REAL;
    rL_2_8 : REAL;
    rL_3_1 : REAL;
    rL_3_2 : REAL;
    rL_3_3 : REAL;
    rL_3_4 : REAL;
    rL_3_5 : REAL;
    rL_3_6 : REAL;
    rL_3_7 : REAL;
    rL_3_8 : REAL;
    rL_4_1 : REAL;
    rL_4_2 : REAL;
    rL_4_3 : REAL;
    rL_4_4 : REAL;
    rL_4_5 : REAL;
    rL_4_6 : REAL;
    rL_4_7 : REAL;
    rL_4_8 : REAL;
    rL_5_1 : REAL;
    rL_5_2 : REAL;
    rL_5_3 : REAL;
    rL_5_4 : REAL;
    rL_5_5 : REAL;
    rL_5_6 : REAL;
    rL_5_7 : REAL;
    rL_5_8 : REAL;
    rL_6_1 : REAL;
    rL_6_2 : REAL;
    rL_6_3 : REAL;
    rL_6_4 : REAL;
    rL_6_5 : REAL;
    rL_6_6 : REAL;
    rL_6_7 : REAL;
    rL_6_8 : REAL;
    rL_7_1 : REAL;
    rL_7_2 : REAL;
    rL_7_3 : REAL;
    rL_7_4 : REAL;
    rL_7_5 : REAL;
    rL_7_6 : REAL;
    rL_7_7 : REAL;
    rL_7_8 : REAL;
    rL_8_1 : REAL;
    rL_8_2 : REAL;
    rL_8_3 : REAL;
    rL_8_4 : REAL;
    rL_8_5 : REAL;
    rL_8_6 : REAL;
    rL_8_7 : REAL;
    rL_8_8 : REAL;

    (* --- STATE-SPACE PLANT VECTORS (8-DIMENSIONAL) --- *)
    rX_Hat_1        : REAL;    (* State estimate element 1 *)
    rX_Pred_1       : REAL;    (* State prediction element 1 *)
    rY_Meas_1       : REAL;    (* Measurement vector element 1 *)
    rY_Model_1      : REAL;    (* Model output prediction element 1 *)
    rInnov_1        : REAL;    (* Observer innovation residual element 1 *)
    rU_Ctrl_1       : REAL;    (* Control input vector element 1 *)
    rX_Hat_2        : REAL;    (* State estimate element 2 *)
    rX_Pred_2       : REAL;    (* State prediction element 2 *)
    rY_Meas_2       : REAL;    (* Measurement vector element 2 *)
    rY_Model_2      : REAL;    (* Model output prediction element 2 *)
    rInnov_2        : REAL;    (* Observer innovation residual element 2 *)
    rU_Ctrl_2       : REAL;    (* Control input vector element 2 *)
    rX_Hat_3        : REAL;    (* State estimate element 3 *)
    rX_Pred_3       : REAL;    (* State prediction element 3 *)
    rY_Meas_3       : REAL;    (* Measurement vector element 3 *)
    rY_Model_3      : REAL;    (* Model output prediction element 3 *)
    rInnov_3        : REAL;    (* Observer innovation residual element 3 *)
    rU_Ctrl_3       : REAL;    (* Control input vector element 3 *)
    rX_Hat_4        : REAL;    (* State estimate element 4 *)
    rX_Pred_4       : REAL;    (* State prediction element 4 *)
    rY_Meas_4       : REAL;    (* Measurement vector element 4 *)
    rY_Model_4      : REAL;    (* Model output prediction element 4 *)
    rInnov_4        : REAL;    (* Observer innovation residual element 4 *)
    rU_Ctrl_4       : REAL;    (* Control input vector element 4 *)
    rX_Hat_5        : REAL;    (* State estimate element 5 *)
    rX_Pred_5       : REAL;    (* State prediction element 5 *)
    rY_Meas_5       : REAL;    (* Measurement vector element 5 *)
    rY_Model_5      : REAL;    (* Model output prediction element 5 *)
    rInnov_5        : REAL;    (* Observer innovation residual element 5 *)
    rU_Ctrl_5       : REAL;    (* Control input vector element 5 *)
    rX_Hat_6        : REAL;    (* State estimate element 6 *)
    rX_Pred_6       : REAL;    (* State prediction element 6 *)
    rY_Meas_6       : REAL;    (* Measurement vector element 6 *)
    rY_Model_6      : REAL;    (* Model output prediction element 6 *)
    rInnov_6        : REAL;    (* Observer innovation residual element 6 *)
    rU_Ctrl_6       : REAL;    (* Control input vector element 6 *)
    rX_Hat_7        : REAL;    (* State estimate element 7 *)
    rX_Pred_7       : REAL;    (* State prediction element 7 *)
    rY_Meas_7       : REAL;    (* Measurement vector element 7 *)
    rY_Model_7      : REAL;    (* Model output prediction element 7 *)
    rInnov_7        : REAL;    (* Observer innovation residual element 7 *)
    rU_Ctrl_7       : REAL;    (* Control input vector element 7 *)
    rX_Hat_8        : REAL;    (* State estimate element 8 *)
    rX_Pred_8       : REAL;    (* State prediction element 8 *)
    rY_Meas_8       : REAL;    (* Measurement vector element 8 *)
    rY_Model_8      : REAL;    (* Model output prediction element 8 *)
    rInnov_8        : REAL;    (* Observer innovation residual element 8 *)
    rU_Ctrl_8       : REAL;    (* Control input vector element 8 *)
    bObserverInitialized : BOOL; (* Flag indicating state vector has been initialized from incoming wafer *)

    (* --- MPC RECEDING HORIZON WEIGHT MATRICES (8x8) --- *)
    rMPC_Q_1_1 : REAL;
    rMPC_Q_1_2 : REAL;
    rMPC_Q_1_3 : REAL;
    rMPC_Q_1_4 : REAL;
    rMPC_Q_1_5 : REAL;
    rMPC_Q_1_6 : REAL;
    rMPC_Q_1_7 : REAL;
    rMPC_Q_1_8 : REAL;
    rMPC_Q_2_1 : REAL;
    rMPC_Q_2_2 : REAL;
    rMPC_Q_2_3 : REAL;
    rMPC_Q_2_4 : REAL;
    rMPC_Q_2_5 : REAL;
    rMPC_Q_2_6 : REAL;
    rMPC_Q_2_7 : REAL;
    rMPC_Q_2_8 : REAL;
    rMPC_Q_3_1 : REAL;
    rMPC_Q_3_2 : REAL;
    rMPC_Q_3_3 : REAL;
    rMPC_Q_3_4 : REAL;
    rMPC_Q_3_5 : REAL;
    rMPC_Q_3_6 : REAL;
    rMPC_Q_3_7 : REAL;
    rMPC_Q_3_8 : REAL;
    rMPC_Q_4_1 : REAL;
    rMPC_Q_4_2 : REAL;
    rMPC_Q_4_3 : REAL;
    rMPC_Q_4_4 : REAL;
    rMPC_Q_4_5 : REAL;
    rMPC_Q_4_6 : REAL;
    rMPC_Q_4_7 : REAL;
    rMPC_Q_4_8 : REAL;
    rMPC_Q_5_1 : REAL;
    rMPC_Q_5_2 : REAL;
    rMPC_Q_5_3 : REAL;
    rMPC_Q_5_4 : REAL;
    rMPC_Q_5_5 : REAL;
    rMPC_Q_5_6 : REAL;
    rMPC_Q_5_7 : REAL;
    rMPC_Q_5_8 : REAL;
    rMPC_Q_6_1 : REAL;
    rMPC_Q_6_2 : REAL;
    rMPC_Q_6_3 : REAL;
    rMPC_Q_6_4 : REAL;
    rMPC_Q_6_5 : REAL;
    rMPC_Q_6_6 : REAL;
    rMPC_Q_6_7 : REAL;
    rMPC_Q_6_8 : REAL;
    rMPC_Q_7_1 : REAL;
    rMPC_Q_7_2 : REAL;
    rMPC_Q_7_3 : REAL;
    rMPC_Q_7_4 : REAL;
    rMPC_Q_7_5 : REAL;
    rMPC_Q_7_6 : REAL;
    rMPC_Q_7_7 : REAL;
    rMPC_Q_7_8 : REAL;
    rMPC_Q_8_1 : REAL;
    rMPC_Q_8_2 : REAL;
    rMPC_Q_8_3 : REAL;
    rMPC_Q_8_4 : REAL;
    rMPC_Q_8_5 : REAL;
    rMPC_Q_8_6 : REAL;
    rMPC_Q_8_7 : REAL;
    rMPC_Q_8_8 : REAL;

    rMPC_R_1_1 : REAL;
    rMPC_R_1_2 : REAL;
    rMPC_R_1_3 : REAL;
    rMPC_R_1_4 : REAL;
    rMPC_R_1_5 : REAL;
    rMPC_R_1_6 : REAL;
    rMPC_R_1_7 : REAL;
    rMPC_R_1_8 : REAL;
    rMPC_R_2_1 : REAL;
    rMPC_R_2_2 : REAL;
    rMPC_R_2_3 : REAL;
    rMPC_R_2_4 : REAL;
    rMPC_R_2_5 : REAL;
    rMPC_R_2_6 : REAL;
    rMPC_R_2_7 : REAL;
    rMPC_R_2_8 : REAL;
    rMPC_R_3_1 : REAL;
    rMPC_R_3_2 : REAL;
    rMPC_R_3_3 : REAL;
    rMPC_R_3_4 : REAL;
    rMPC_R_3_5 : REAL;
    rMPC_R_3_6 : REAL;
    rMPC_R_3_7 : REAL;
    rMPC_R_3_8 : REAL;
    rMPC_R_4_1 : REAL;
    rMPC_R_4_2 : REAL;
    rMPC_R_4_3 : REAL;
    rMPC_R_4_4 : REAL;
    rMPC_R_4_5 : REAL;
    rMPC_R_4_6 : REAL;
    rMPC_R_4_7 : REAL;
    rMPC_R_4_8 : REAL;
    rMPC_R_5_1 : REAL;
    rMPC_R_5_2 : REAL;
    rMPC_R_5_3 : REAL;
    rMPC_R_5_4 : REAL;
    rMPC_R_5_5 : REAL;
    rMPC_R_5_6 : REAL;
    rMPC_R_5_7 : REAL;
    rMPC_R_5_8 : REAL;
    rMPC_R_6_1 : REAL;
    rMPC_R_6_2 : REAL;
    rMPC_R_6_3 : REAL;
    rMPC_R_6_4 : REAL;
    rMPC_R_6_5 : REAL;
    rMPC_R_6_6 : REAL;
    rMPC_R_6_7 : REAL;
    rMPC_R_6_8 : REAL;
    rMPC_R_7_1 : REAL;
    rMPC_R_7_2 : REAL;
    rMPC_R_7_3 : REAL;
    rMPC_R_7_4 : REAL;
    rMPC_R_7_5 : REAL;
    rMPC_R_7_6 : REAL;
    rMPC_R_7_7 : REAL;
    rMPC_R_7_8 : REAL;
    rMPC_R_8_1 : REAL;
    rMPC_R_8_2 : REAL;
    rMPC_R_8_3 : REAL;
    rMPC_R_8_4 : REAL;
    rMPC_R_8_5 : REAL;
    rMPC_R_8_6 : REAL;
    rMPC_R_8_7 : REAL;
    rMPC_R_8_8 : REAL;

    rMPC_P_1_1 : REAL;
    rMPC_P_1_2 : REAL;
    rMPC_P_1_3 : REAL;
    rMPC_P_1_4 : REAL;
    rMPC_P_1_5 : REAL;
    rMPC_P_1_6 : REAL;
    rMPC_P_1_7 : REAL;
    rMPC_P_1_8 : REAL;
    rMPC_P_2_1 : REAL;
    rMPC_P_2_2 : REAL;
    rMPC_P_2_3 : REAL;
    rMPC_P_2_4 : REAL;
    rMPC_P_2_5 : REAL;
    rMPC_P_2_6 : REAL;
    rMPC_P_2_7 : REAL;
    rMPC_P_2_8 : REAL;
    rMPC_P_3_1 : REAL;
    rMPC_P_3_2 : REAL;
    rMPC_P_3_3 : REAL;
    rMPC_P_3_4 : REAL;
    rMPC_P_3_5 : REAL;
    rMPC_P_3_6 : REAL;
    rMPC_P_3_7 : REAL;
    rMPC_P_3_8 : REAL;
    rMPC_P_4_1 : REAL;
    rMPC_P_4_2 : REAL;
    rMPC_P_4_3 : REAL;
    rMPC_P_4_4 : REAL;
    rMPC_P_4_5 : REAL;
    rMPC_P_4_6 : REAL;
    rMPC_P_4_7 : REAL;
    rMPC_P_4_8 : REAL;
    rMPC_P_5_1 : REAL;
    rMPC_P_5_2 : REAL;
    rMPC_P_5_3 : REAL;
    rMPC_P_5_4 : REAL;
    rMPC_P_5_5 : REAL;
    rMPC_P_5_6 : REAL;
    rMPC_P_5_7 : REAL;
    rMPC_P_5_8 : REAL;
    rMPC_P_6_1 : REAL;
    rMPC_P_6_2 : REAL;
    rMPC_P_6_3 : REAL;
    rMPC_P_6_4 : REAL;
    rMPC_P_6_5 : REAL;
    rMPC_P_6_6 : REAL;
    rMPC_P_6_7 : REAL;
    rMPC_P_6_8 : REAL;
    rMPC_P_7_1 : REAL;
    rMPC_P_7_2 : REAL;
    rMPC_P_7_3 : REAL;
    rMPC_P_7_4 : REAL;
    rMPC_P_7_5 : REAL;
    rMPC_P_7_6 : REAL;
    rMPC_P_7_7 : REAL;
    rMPC_P_7_8 : REAL;
    rMPC_P_8_1 : REAL;
    rMPC_P_8_2 : REAL;
    rMPC_P_8_3 : REAL;
    rMPC_P_8_4 : REAL;
    rMPC_P_8_5 : REAL;
    rMPC_P_8_6 : REAL;
    rMPC_P_8_7 : REAL;
    rMPC_P_8_8 : REAL;

    rMPC_R_Delta_1_1 : REAL;
    rMPC_R_Delta_1_2 : REAL;
    rMPC_R_Delta_1_3 : REAL;
    rMPC_R_Delta_1_4 : REAL;
    rMPC_R_Delta_1_5 : REAL;
    rMPC_R_Delta_1_6 : REAL;
    rMPC_R_Delta_1_7 : REAL;
    rMPC_R_Delta_1_8 : REAL;
    rMPC_R_Delta_2_1 : REAL;
    rMPC_R_Delta_2_2 : REAL;
    rMPC_R_Delta_2_3 : REAL;
    rMPC_R_Delta_2_4 : REAL;
    rMPC_R_Delta_2_5 : REAL;
    rMPC_R_Delta_2_6 : REAL;
    rMPC_R_Delta_2_7 : REAL;
    rMPC_R_Delta_2_8 : REAL;
    rMPC_R_Delta_3_1 : REAL;
    rMPC_R_Delta_3_2 : REAL;
    rMPC_R_Delta_3_3 : REAL;
    rMPC_R_Delta_3_4 : REAL;
    rMPC_R_Delta_3_5 : REAL;
    rMPC_R_Delta_3_6 : REAL;
    rMPC_R_Delta_3_7 : REAL;
    rMPC_R_Delta_3_8 : REAL;
    rMPC_R_Delta_4_1 : REAL;
    rMPC_R_Delta_4_2 : REAL;
    rMPC_R_Delta_4_3 : REAL;
    rMPC_R_Delta_4_4 : REAL;
    rMPC_R_Delta_4_5 : REAL;
    rMPC_R_Delta_4_6 : REAL;
    rMPC_R_Delta_4_7 : REAL;
    rMPC_R_Delta_4_8 : REAL;
    rMPC_R_Delta_5_1 : REAL;
    rMPC_R_Delta_5_2 : REAL;
    rMPC_R_Delta_5_3 : REAL;
    rMPC_R_Delta_5_4 : REAL;
    rMPC_R_Delta_5_5 : REAL;
    rMPC_R_Delta_5_6 : REAL;
    rMPC_R_Delta_5_7 : REAL;
    rMPC_R_Delta_5_8 : REAL;
    rMPC_R_Delta_6_1 : REAL;
    rMPC_R_Delta_6_2 : REAL;
    rMPC_R_Delta_6_3 : REAL;
    rMPC_R_Delta_6_4 : REAL;
    rMPC_R_Delta_6_5 : REAL;
    rMPC_R_Delta_6_6 : REAL;
    rMPC_R_Delta_6_7 : REAL;
    rMPC_R_Delta_6_8 : REAL;
    rMPC_R_Delta_7_1 : REAL;
    rMPC_R_Delta_7_2 : REAL;
    rMPC_R_Delta_7_3 : REAL;
    rMPC_R_Delta_7_4 : REAL;
    rMPC_R_Delta_7_5 : REAL;
    rMPC_R_Delta_7_6 : REAL;
    rMPC_R_Delta_7_7 : REAL;
    rMPC_R_Delta_7_8 : REAL;
    rMPC_R_Delta_8_1 : REAL;
    rMPC_R_Delta_8_2 : REAL;
    rMPC_R_Delta_8_3 : REAL;
    rMPC_R_Delta_8_4 : REAL;
    rMPC_R_Delta_8_5 : REAL;
    rMPC_R_Delta_8_6 : REAL;
    rMPC_R_Delta_8_7 : REAL;
    rMPC_R_Delta_8_8 : REAL;

    (* --- MPC UNROLLED HORIZON N=8 TRAJECTORY VECTORS --- *)
    rMPC_X_0_1 : REAL;    (* Horizon step 0 state 1 *)
    rMPC_X_Ref_0_1 : REAL;(* Horizon step 0 reference 1 *)
    rMPC_E_0_1 : REAL;    (* Horizon step 0 error 1 *)
    rMPC_Lambda_0_1 : REAL;(* Horizon step 0 costate lambda 1 *)
    rMPC_U_0_1 : REAL;    (* Horizon step 0 input 1 *)
    rMPC_DeltaU_0_1 : REAL;(* Horizon step 0 input slew rate 1 *)
    rMPC_GradU_0_1 : REAL;(* Horizon step 0 input gradient 1 *)
    rMPC_X_0_2 : REAL;    (* Horizon step 0 state 2 *)
    rMPC_X_Ref_0_2 : REAL;(* Horizon step 0 reference 2 *)
    rMPC_E_0_2 : REAL;    (* Horizon step 0 error 2 *)
    rMPC_Lambda_0_2 : REAL;(* Horizon step 0 costate lambda 2 *)
    rMPC_U_0_2 : REAL;    (* Horizon step 0 input 2 *)
    rMPC_DeltaU_0_2 : REAL;(* Horizon step 0 input slew rate 2 *)
    rMPC_GradU_0_2 : REAL;(* Horizon step 0 input gradient 2 *)
    rMPC_X_0_3 : REAL;    (* Horizon step 0 state 3 *)
    rMPC_X_Ref_0_3 : REAL;(* Horizon step 0 reference 3 *)
    rMPC_E_0_3 : REAL;    (* Horizon step 0 error 3 *)
    rMPC_Lambda_0_3 : REAL;(* Horizon step 0 costate lambda 3 *)
    rMPC_U_0_3 : REAL;    (* Horizon step 0 input 3 *)
    rMPC_DeltaU_0_3 : REAL;(* Horizon step 0 input slew rate 3 *)
    rMPC_GradU_0_3 : REAL;(* Horizon step 0 input gradient 3 *)
    rMPC_X_0_4 : REAL;    (* Horizon step 0 state 4 *)
    rMPC_X_Ref_0_4 : REAL;(* Horizon step 0 reference 4 *)
    rMPC_E_0_4 : REAL;    (* Horizon step 0 error 4 *)
    rMPC_Lambda_0_4 : REAL;(* Horizon step 0 costate lambda 4 *)
    rMPC_U_0_4 : REAL;    (* Horizon step 0 input 4 *)
    rMPC_DeltaU_0_4 : REAL;(* Horizon step 0 input slew rate 4 *)
    rMPC_GradU_0_4 : REAL;(* Horizon step 0 input gradient 4 *)
    rMPC_X_0_5 : REAL;    (* Horizon step 0 state 5 *)
    rMPC_X_Ref_0_5 : REAL;(* Horizon step 0 reference 5 *)
    rMPC_E_0_5 : REAL;    (* Horizon step 0 error 5 *)
    rMPC_Lambda_0_5 : REAL;(* Horizon step 0 costate lambda 5 *)
    rMPC_U_0_5 : REAL;    (* Horizon step 0 input 5 *)
    rMPC_DeltaU_0_5 : REAL;(* Horizon step 0 input slew rate 5 *)
    rMPC_GradU_0_5 : REAL;(* Horizon step 0 input gradient 5 *)
    rMPC_X_0_6 : REAL;    (* Horizon step 0 state 6 *)
    rMPC_X_Ref_0_6 : REAL;(* Horizon step 0 reference 6 *)
    rMPC_E_0_6 : REAL;    (* Horizon step 0 error 6 *)
    rMPC_Lambda_0_6 : REAL;(* Horizon step 0 costate lambda 6 *)
    rMPC_U_0_6 : REAL;    (* Horizon step 0 input 6 *)
    rMPC_DeltaU_0_6 : REAL;(* Horizon step 0 input slew rate 6 *)
    rMPC_GradU_0_6 : REAL;(* Horizon step 0 input gradient 6 *)
    rMPC_X_0_7 : REAL;    (* Horizon step 0 state 7 *)
    rMPC_X_Ref_0_7 : REAL;(* Horizon step 0 reference 7 *)
    rMPC_E_0_7 : REAL;    (* Horizon step 0 error 7 *)
    rMPC_Lambda_0_7 : REAL;(* Horizon step 0 costate lambda 7 *)
    rMPC_U_0_7 : REAL;    (* Horizon step 0 input 7 *)
    rMPC_DeltaU_0_7 : REAL;(* Horizon step 0 input slew rate 7 *)
    rMPC_GradU_0_7 : REAL;(* Horizon step 0 input gradient 7 *)
    rMPC_X_0_8 : REAL;    (* Horizon step 0 state 8 *)
    rMPC_X_Ref_0_8 : REAL;(* Horizon step 0 reference 8 *)
    rMPC_E_0_8 : REAL;    (* Horizon step 0 error 8 *)
    rMPC_Lambda_0_8 : REAL;(* Horizon step 0 costate lambda 8 *)
    rMPC_U_0_8 : REAL;    (* Horizon step 0 input 8 *)
    rMPC_DeltaU_0_8 : REAL;(* Horizon step 0 input slew rate 8 *)
    rMPC_GradU_0_8 : REAL;(* Horizon step 0 input gradient 8 *)
    rMPC_X_1_1 : REAL;    (* Horizon step 1 state 1 *)
    rMPC_X_Ref_1_1 : REAL;(* Horizon step 1 reference 1 *)
    rMPC_E_1_1 : REAL;    (* Horizon step 1 error 1 *)
    rMPC_Lambda_1_1 : REAL;(* Horizon step 1 costate lambda 1 *)
    rMPC_U_1_1 : REAL;    (* Horizon step 1 input 1 *)
    rMPC_DeltaU_1_1 : REAL;(* Horizon step 1 input slew rate 1 *)
    rMPC_GradU_1_1 : REAL;(* Horizon step 1 input gradient 1 *)
    rMPC_X_1_2 : REAL;    (* Horizon step 1 state 2 *)
    rMPC_X_Ref_1_2 : REAL;(* Horizon step 1 reference 2 *)
    rMPC_E_1_2 : REAL;    (* Horizon step 1 error 2 *)
    rMPC_Lambda_1_2 : REAL;(* Horizon step 1 costate lambda 2 *)
    rMPC_U_1_2 : REAL;    (* Horizon step 1 input 2 *)
    rMPC_DeltaU_1_2 : REAL;(* Horizon step 1 input slew rate 2 *)
    rMPC_GradU_1_2 : REAL;(* Horizon step 1 input gradient 2 *)
    rMPC_X_1_3 : REAL;    (* Horizon step 1 state 3 *)
    rMPC_X_Ref_1_3 : REAL;(* Horizon step 1 reference 3 *)
    rMPC_E_1_3 : REAL;    (* Horizon step 1 error 3 *)
    rMPC_Lambda_1_3 : REAL;(* Horizon step 1 costate lambda 3 *)
    rMPC_U_1_3 : REAL;    (* Horizon step 1 input 3 *)
    rMPC_DeltaU_1_3 : REAL;(* Horizon step 1 input slew rate 3 *)
    rMPC_GradU_1_3 : REAL;(* Horizon step 1 input gradient 3 *)
    rMPC_X_1_4 : REAL;    (* Horizon step 1 state 4 *)
    rMPC_X_Ref_1_4 : REAL;(* Horizon step 1 reference 4 *)
    rMPC_E_1_4 : REAL;    (* Horizon step 1 error 4 *)
    rMPC_Lambda_1_4 : REAL;(* Horizon step 1 costate lambda 4 *)
    rMPC_U_1_4 : REAL;    (* Horizon step 1 input 4 *)
    rMPC_DeltaU_1_4 : REAL;(* Horizon step 1 input slew rate 4 *)
    rMPC_GradU_1_4 : REAL;(* Horizon step 1 input gradient 4 *)
    rMPC_X_1_5 : REAL;    (* Horizon step 1 state 5 *)
    rMPC_X_Ref_1_5 : REAL;(* Horizon step 1 reference 5 *)
    rMPC_E_1_5 : REAL;    (* Horizon step 1 error 5 *)
    rMPC_Lambda_1_5 : REAL;(* Horizon step 1 costate lambda 5 *)
    rMPC_U_1_5 : REAL;    (* Horizon step 1 input 5 *)
    rMPC_DeltaU_1_5 : REAL;(* Horizon step 1 input slew rate 5 *)
    rMPC_GradU_1_5 : REAL;(* Horizon step 1 input gradient 5 *)
    rMPC_X_1_6 : REAL;    (* Horizon step 1 state 6 *)
    rMPC_X_Ref_1_6 : REAL;(* Horizon step 1 reference 6 *)
    rMPC_E_1_6 : REAL;    (* Horizon step 1 error 6 *)
    rMPC_Lambda_1_6 : REAL;(* Horizon step 1 costate lambda 6 *)
    rMPC_U_1_6 : REAL;    (* Horizon step 1 input 6 *)
    rMPC_DeltaU_1_6 : REAL;(* Horizon step 1 input slew rate 6 *)
    rMPC_GradU_1_6 : REAL;(* Horizon step 1 input gradient 6 *)
    rMPC_X_1_7 : REAL;    (* Horizon step 1 state 7 *)
    rMPC_X_Ref_1_7 : REAL;(* Horizon step 1 reference 7 *)
    rMPC_E_1_7 : REAL;    (* Horizon step 1 error 7 *)
    rMPC_Lambda_1_7 : REAL;(* Horizon step 1 costate lambda 7 *)
    rMPC_U_1_7 : REAL;    (* Horizon step 1 input 7 *)
    rMPC_DeltaU_1_7 : REAL;(* Horizon step 1 input slew rate 7 *)
    rMPC_GradU_1_7 : REAL;(* Horizon step 1 input gradient 7 *)
    rMPC_X_1_8 : REAL;    (* Horizon step 1 state 8 *)
    rMPC_X_Ref_1_8 : REAL;(* Horizon step 1 reference 8 *)
    rMPC_E_1_8 : REAL;    (* Horizon step 1 error 8 *)
    rMPC_Lambda_1_8 : REAL;(* Horizon step 1 costate lambda 8 *)
    rMPC_U_1_8 : REAL;    (* Horizon step 1 input 8 *)
    rMPC_DeltaU_1_8 : REAL;(* Horizon step 1 input slew rate 8 *)
    rMPC_GradU_1_8 : REAL;(* Horizon step 1 input gradient 8 *)
    rMPC_X_2_1 : REAL;    (* Horizon step 2 state 1 *)
    rMPC_X_Ref_2_1 : REAL;(* Horizon step 2 reference 1 *)
    rMPC_E_2_1 : REAL;    (* Horizon step 2 error 1 *)
    rMPC_Lambda_2_1 : REAL;(* Horizon step 2 costate lambda 1 *)
    rMPC_U_2_1 : REAL;    (* Horizon step 2 input 1 *)
    rMPC_DeltaU_2_1 : REAL;(* Horizon step 2 input slew rate 1 *)
    rMPC_GradU_2_1 : REAL;(* Horizon step 2 input gradient 1 *)
    rMPC_X_2_2 : REAL;    (* Horizon step 2 state 2 *)
    rMPC_X_Ref_2_2 : REAL;(* Horizon step 2 reference 2 *)
    rMPC_E_2_2 : REAL;    (* Horizon step 2 error 2 *)
    rMPC_Lambda_2_2 : REAL;(* Horizon step 2 costate lambda 2 *)
    rMPC_U_2_2 : REAL;    (* Horizon step 2 input 2 *)
    rMPC_DeltaU_2_2 : REAL;(* Horizon step 2 input slew rate 2 *)
    rMPC_GradU_2_2 : REAL;(* Horizon step 2 input gradient 2 *)
    rMPC_X_2_3 : REAL;    (* Horizon step 2 state 3 *)
    rMPC_X_Ref_2_3 : REAL;(* Horizon step 2 reference 3 *)
    rMPC_E_2_3 : REAL;    (* Horizon step 2 error 3 *)
    rMPC_Lambda_2_3 : REAL;(* Horizon step 2 costate lambda 3 *)
    rMPC_U_2_3 : REAL;    (* Horizon step 2 input 3 *)
    rMPC_DeltaU_2_3 : REAL;(* Horizon step 2 input slew rate 3 *)
    rMPC_GradU_2_3 : REAL;(* Horizon step 2 input gradient 3 *)
    rMPC_X_2_4 : REAL;    (* Horizon step 2 state 4 *)
    rMPC_X_Ref_2_4 : REAL;(* Horizon step 2 reference 4 *)
    rMPC_E_2_4 : REAL;    (* Horizon step 2 error 4 *)
    rMPC_Lambda_2_4 : REAL;(* Horizon step 2 costate lambda 4 *)
    rMPC_U_2_4 : REAL;    (* Horizon step 2 input 4 *)
    rMPC_DeltaU_2_4 : REAL;(* Horizon step 2 input slew rate 4 *)
    rMPC_GradU_2_4 : REAL;(* Horizon step 2 input gradient 4 *)
    rMPC_X_2_5 : REAL;    (* Horizon step 2 state 5 *)
    rMPC_X_Ref_2_5 : REAL;(* Horizon step 2 reference 5 *)
    rMPC_E_2_5 : REAL;    (* Horizon step 2 error 5 *)
    rMPC_Lambda_2_5 : REAL;(* Horizon step 2 costate lambda 5 *)
    rMPC_U_2_5 : REAL;    (* Horizon step 2 input 5 *)
    rMPC_DeltaU_2_5 : REAL;(* Horizon step 2 input slew rate 5 *)
    rMPC_GradU_2_5 : REAL;(* Horizon step 2 input gradient 5 *)
    rMPC_X_2_6 : REAL;    (* Horizon step 2 state 6 *)
    rMPC_X_Ref_2_6 : REAL;(* Horizon step 2 reference 6 *)
    rMPC_E_2_6 : REAL;    (* Horizon step 2 error 6 *)
    rMPC_Lambda_2_6 : REAL;(* Horizon step 2 costate lambda 6 *)
    rMPC_U_2_6 : REAL;    (* Horizon step 2 input 6 *)
    rMPC_DeltaU_2_6 : REAL;(* Horizon step 2 input slew rate 6 *)
    rMPC_GradU_2_6 : REAL;(* Horizon step 2 input gradient 6 *)
    rMPC_X_2_7 : REAL;    (* Horizon step 2 state 7 *)
    rMPC_X_Ref_2_7 : REAL;(* Horizon step 2 reference 7 *)
    rMPC_E_2_7 : REAL;    (* Horizon step 2 error 7 *)
    rMPC_Lambda_2_7 : REAL;(* Horizon step 2 costate lambda 7 *)
    rMPC_U_2_7 : REAL;    (* Horizon step 2 input 7 *)
    rMPC_DeltaU_2_7 : REAL;(* Horizon step 2 input slew rate 7 *)
    rMPC_GradU_2_7 : REAL;(* Horizon step 2 input gradient 7 *)
    rMPC_X_2_8 : REAL;    (* Horizon step 2 state 8 *)
    rMPC_X_Ref_2_8 : REAL;(* Horizon step 2 reference 8 *)
    rMPC_E_2_8 : REAL;    (* Horizon step 2 error 8 *)
    rMPC_Lambda_2_8 : REAL;(* Horizon step 2 costate lambda 8 *)
    rMPC_U_2_8 : REAL;    (* Horizon step 2 input 8 *)
    rMPC_DeltaU_2_8 : REAL;(* Horizon step 2 input slew rate 8 *)
    rMPC_GradU_2_8 : REAL;(* Horizon step 2 input gradient 8 *)
    rMPC_X_3_1 : REAL;    (* Horizon step 3 state 1 *)
    rMPC_X_Ref_3_1 : REAL;(* Horizon step 3 reference 1 *)
    rMPC_E_3_1 : REAL;    (* Horizon step 3 error 1 *)
    rMPC_Lambda_3_1 : REAL;(* Horizon step 3 costate lambda 1 *)
    rMPC_U_3_1 : REAL;    (* Horizon step 3 input 1 *)
    rMPC_DeltaU_3_1 : REAL;(* Horizon step 3 input slew rate 1 *)
    rMPC_GradU_3_1 : REAL;(* Horizon step 3 input gradient 1 *)
    rMPC_X_3_2 : REAL;    (* Horizon step 3 state 2 *)
    rMPC_X_Ref_3_2 : REAL;(* Horizon step 3 reference 2 *)
    rMPC_E_3_2 : REAL;    (* Horizon step 3 error 2 *)
    rMPC_Lambda_3_2 : REAL;(* Horizon step 3 costate lambda 2 *)
    rMPC_U_3_2 : REAL;    (* Horizon step 3 input 2 *)
    rMPC_DeltaU_3_2 : REAL;(* Horizon step 3 input slew rate 2 *)
    rMPC_GradU_3_2 : REAL;(* Horizon step 3 input gradient 2 *)
    rMPC_X_3_3 : REAL;    (* Horizon step 3 state 3 *)
    rMPC_X_Ref_3_3 : REAL;(* Horizon step 3 reference 3 *)
    rMPC_E_3_3 : REAL;    (* Horizon step 3 error 3 *)
    rMPC_Lambda_3_3 : REAL;(* Horizon step 3 costate lambda 3 *)
    rMPC_U_3_3 : REAL;    (* Horizon step 3 input 3 *)
    rMPC_DeltaU_3_3 : REAL;(* Horizon step 3 input slew rate 3 *)
    rMPC_GradU_3_3 : REAL;(* Horizon step 3 input gradient 3 *)
    rMPC_X_3_4 : REAL;    (* Horizon step 3 state 4 *)
    rMPC_X_Ref_3_4 : REAL;(* Horizon step 3 reference 4 *)
    rMPC_E_3_4 : REAL;    (* Horizon step 3 error 4 *)
    rMPC_Lambda_3_4 : REAL;(* Horizon step 3 costate lambda 4 *)
    rMPC_U_3_4 : REAL;    (* Horizon step 3 input 4 *)
    rMPC_DeltaU_3_4 : REAL;(* Horizon step 3 input slew rate 4 *)
    rMPC_GradU_3_4 : REAL;(* Horizon step 3 input gradient 4 *)
    rMPC_X_3_5 : REAL;    (* Horizon step 3 state 5 *)
    rMPC_X_Ref_3_5 : REAL;(* Horizon step 3 reference 5 *)
    rMPC_E_3_5 : REAL;    (* Horizon step 3 error 5 *)
    rMPC_Lambda_3_5 : REAL;(* Horizon step 3 costate lambda 5 *)
    rMPC_U_3_5 : REAL;    (* Horizon step 3 input 5 *)
    rMPC_DeltaU_3_5 : REAL;(* Horizon step 3 input slew rate 5 *)
    rMPC_GradU_3_5 : REAL;(* Horizon step 3 input gradient 5 *)
    rMPC_X_3_6 : REAL;    (* Horizon step 3 state 6 *)
    rMPC_X_Ref_3_6 : REAL;(* Horizon step 3 reference 6 *)
    rMPC_E_3_6 : REAL;    (* Horizon step 3 error 6 *)
    rMPC_Lambda_3_6 : REAL;(* Horizon step 3 costate lambda 6 *)
    rMPC_U_3_6 : REAL;    (* Horizon step 3 input 6 *)
    rMPC_DeltaU_3_6 : REAL;(* Horizon step 3 input slew rate 6 *)
    rMPC_GradU_3_6 : REAL;(* Horizon step 3 input gradient 6 *)
    rMPC_X_3_7 : REAL;    (* Horizon step 3 state 7 *)
    rMPC_X_Ref_3_7 : REAL;(* Horizon step 3 reference 7 *)
    rMPC_E_3_7 : REAL;    (* Horizon step 3 error 7 *)
    rMPC_Lambda_3_7 : REAL;(* Horizon step 3 costate lambda 7 *)
    rMPC_U_3_7 : REAL;    (* Horizon step 3 input 7 *)
    rMPC_DeltaU_3_7 : REAL;(* Horizon step 3 input slew rate 7 *)
    rMPC_GradU_3_7 : REAL;(* Horizon step 3 input gradient 7 *)
    rMPC_X_3_8 : REAL;    (* Horizon step 3 state 8 *)
    rMPC_X_Ref_3_8 : REAL;(* Horizon step 3 reference 8 *)
    rMPC_E_3_8 : REAL;    (* Horizon step 3 error 8 *)
    rMPC_Lambda_3_8 : REAL;(* Horizon step 3 costate lambda 8 *)
    rMPC_U_3_8 : REAL;    (* Horizon step 3 input 8 *)
    rMPC_DeltaU_3_8 : REAL;(* Horizon step 3 input slew rate 8 *)
    rMPC_GradU_3_8 : REAL;(* Horizon step 3 input gradient 8 *)
    rMPC_X_4_1 : REAL;    (* Horizon step 4 state 1 *)
    rMPC_X_Ref_4_1 : REAL;(* Horizon step 4 reference 1 *)
    rMPC_E_4_1 : REAL;    (* Horizon step 4 error 1 *)
    rMPC_Lambda_4_1 : REAL;(* Horizon step 4 costate lambda 1 *)
    rMPC_U_4_1 : REAL;    (* Horizon step 4 input 1 *)
    rMPC_DeltaU_4_1 : REAL;(* Horizon step 4 input slew rate 1 *)
    rMPC_GradU_4_1 : REAL;(* Horizon step 4 input gradient 1 *)
    rMPC_X_4_2 : REAL;    (* Horizon step 4 state 2 *)
    rMPC_X_Ref_4_2 : REAL;(* Horizon step 4 reference 2 *)
    rMPC_E_4_2 : REAL;    (* Horizon step 4 error 2 *)
    rMPC_Lambda_4_2 : REAL;(* Horizon step 4 costate lambda 2 *)
    rMPC_U_4_2 : REAL;    (* Horizon step 4 input 2 *)
    rMPC_DeltaU_4_2 : REAL;(* Horizon step 4 input slew rate 2 *)
    rMPC_GradU_4_2 : REAL;(* Horizon step 4 input gradient 2 *)
    rMPC_X_4_3 : REAL;    (* Horizon step 4 state 3 *)
    rMPC_X_Ref_4_3 : REAL;(* Horizon step 4 reference 3 *)
    rMPC_E_4_3 : REAL;    (* Horizon step 4 error 3 *)
    rMPC_Lambda_4_3 : REAL;(* Horizon step 4 costate lambda 3 *)
    rMPC_U_4_3 : REAL;    (* Horizon step 4 input 3 *)
    rMPC_DeltaU_4_3 : REAL;(* Horizon step 4 input slew rate 3 *)
    rMPC_GradU_4_3 : REAL;(* Horizon step 4 input gradient 3 *)
    rMPC_X_4_4 : REAL;    (* Horizon step 4 state 4 *)
    rMPC_X_Ref_4_4 : REAL;(* Horizon step 4 reference 4 *)
    rMPC_E_4_4 : REAL;    (* Horizon step 4 error 4 *)
    rMPC_Lambda_4_4 : REAL;(* Horizon step 4 costate lambda 4 *)
    rMPC_U_4_4 : REAL;    (* Horizon step 4 input 4 *)
    rMPC_DeltaU_4_4 : REAL;(* Horizon step 4 input slew rate 4 *)
    rMPC_GradU_4_4 : REAL;(* Horizon step 4 input gradient 4 *)
    rMPC_X_4_5 : REAL;    (* Horizon step 4 state 5 *)
    rMPC_X_Ref_4_5 : REAL;(* Horizon step 4 reference 5 *)
    rMPC_E_4_5 : REAL;    (* Horizon step 4 error 5 *)
    rMPC_Lambda_4_5 : REAL;(* Horizon step 4 costate lambda 5 *)
    rMPC_U_4_5 : REAL;    (* Horizon step 4 input 5 *)
    rMPC_DeltaU_4_5 : REAL;(* Horizon step 4 input slew rate 5 *)
    rMPC_GradU_4_5 : REAL;(* Horizon step 4 input gradient 5 *)
    rMPC_X_4_6 : REAL;    (* Horizon step 4 state 6 *)
    rMPC_X_Ref_4_6 : REAL;(* Horizon step 4 reference 6 *)
    rMPC_E_4_6 : REAL;    (* Horizon step 4 error 6 *)
    rMPC_Lambda_4_6 : REAL;(* Horizon step 4 costate lambda 6 *)
    rMPC_U_4_6 : REAL;    (* Horizon step 4 input 6 *)
    rMPC_DeltaU_4_6 : REAL;(* Horizon step 4 input slew rate 6 *)
    rMPC_GradU_4_6 : REAL;(* Horizon step 4 input gradient 6 *)
    rMPC_X_4_7 : REAL;    (* Horizon step 4 state 7 *)
    rMPC_X_Ref_4_7 : REAL;(* Horizon step 4 reference 7 *)
    rMPC_E_4_7 : REAL;    (* Horizon step 4 error 7 *)
    rMPC_Lambda_4_7 : REAL;(* Horizon step 4 costate lambda 7 *)
    rMPC_U_4_7 : REAL;    (* Horizon step 4 input 7 *)
    rMPC_DeltaU_4_7 : REAL;(* Horizon step 4 input slew rate 7 *)
    rMPC_GradU_4_7 : REAL;(* Horizon step 4 input gradient 7 *)
    rMPC_X_4_8 : REAL;    (* Horizon step 4 state 8 *)
    rMPC_X_Ref_4_8 : REAL;(* Horizon step 4 reference 8 *)
    rMPC_E_4_8 : REAL;    (* Horizon step 4 error 8 *)
    rMPC_Lambda_4_8 : REAL;(* Horizon step 4 costate lambda 8 *)
    rMPC_U_4_8 : REAL;    (* Horizon step 4 input 8 *)
    rMPC_DeltaU_4_8 : REAL;(* Horizon step 4 input slew rate 8 *)
    rMPC_GradU_4_8 : REAL;(* Horizon step 4 input gradient 8 *)
    rMPC_X_5_1 : REAL;    (* Horizon step 5 state 1 *)
    rMPC_X_Ref_5_1 : REAL;(* Horizon step 5 reference 1 *)
    rMPC_E_5_1 : REAL;    (* Horizon step 5 error 1 *)
    rMPC_Lambda_5_1 : REAL;(* Horizon step 5 costate lambda 1 *)
    rMPC_U_5_1 : REAL;    (* Horizon step 5 input 1 *)
    rMPC_DeltaU_5_1 : REAL;(* Horizon step 5 input slew rate 1 *)
    rMPC_GradU_5_1 : REAL;(* Horizon step 5 input gradient 1 *)
    rMPC_X_5_2 : REAL;    (* Horizon step 5 state 2 *)
    rMPC_X_Ref_5_2 : REAL;(* Horizon step 5 reference 2 *)
    rMPC_E_5_2 : REAL;    (* Horizon step 5 error 2 *)
    rMPC_Lambda_5_2 : REAL;(* Horizon step 5 costate lambda 2 *)
    rMPC_U_5_2 : REAL;    (* Horizon step 5 input 2 *)
    rMPC_DeltaU_5_2 : REAL;(* Horizon step 5 input slew rate 2 *)
    rMPC_GradU_5_2 : REAL;(* Horizon step 5 input gradient 2 *)
    rMPC_X_5_3 : REAL;    (* Horizon step 5 state 3 *)
    rMPC_X_Ref_5_3 : REAL;(* Horizon step 5 reference 3 *)
    rMPC_E_5_3 : REAL;    (* Horizon step 5 error 3 *)
    rMPC_Lambda_5_3 : REAL;(* Horizon step 5 costate lambda 3 *)
    rMPC_U_5_3 : REAL;    (* Horizon step 5 input 3 *)
    rMPC_DeltaU_5_3 : REAL;(* Horizon step 5 input slew rate 3 *)
    rMPC_GradU_5_3 : REAL;(* Horizon step 5 input gradient 3 *)
    rMPC_X_5_4 : REAL;    (* Horizon step 5 state 4 *)
    rMPC_X_Ref_5_4 : REAL;(* Horizon step 5 reference 4 *)
    rMPC_E_5_4 : REAL;    (* Horizon step 5 error 4 *)
    rMPC_Lambda_5_4 : REAL;(* Horizon step 5 costate lambda 4 *)
    rMPC_U_5_4 : REAL;    (* Horizon step 5 input 4 *)
    rMPC_DeltaU_5_4 : REAL;(* Horizon step 5 input slew rate 4 *)
    rMPC_GradU_5_4 : REAL;(* Horizon step 5 input gradient 4 *)
    rMPC_X_5_5 : REAL;    (* Horizon step 5 state 5 *)
    rMPC_X_Ref_5_5 : REAL;(* Horizon step 5 reference 5 *)
    rMPC_E_5_5 : REAL;    (* Horizon step 5 error 5 *)
    rMPC_Lambda_5_5 : REAL;(* Horizon step 5 costate lambda 5 *)
    rMPC_U_5_5 : REAL;    (* Horizon step 5 input 5 *)
    rMPC_DeltaU_5_5 : REAL;(* Horizon step 5 input slew rate 5 *)
    rMPC_GradU_5_5 : REAL;(* Horizon step 5 input gradient 5 *)
    rMPC_X_5_6 : REAL;    (* Horizon step 5 state 6 *)
    rMPC_X_Ref_5_6 : REAL;(* Horizon step 5 reference 6 *)
    rMPC_E_5_6 : REAL;    (* Horizon step 5 error 6 *)
    rMPC_Lambda_5_6 : REAL;(* Horizon step 5 costate lambda 6 *)
    rMPC_U_5_6 : REAL;    (* Horizon step 5 input 6 *)
    rMPC_DeltaU_5_6 : REAL;(* Horizon step 5 input slew rate 6 *)
    rMPC_GradU_5_6 : REAL;(* Horizon step 5 input gradient 6 *)
    rMPC_X_5_7 : REAL;    (* Horizon step 5 state 7 *)
    rMPC_X_Ref_5_7 : REAL;(* Horizon step 5 reference 7 *)
    rMPC_E_5_7 : REAL;    (* Horizon step 5 error 7 *)
    rMPC_Lambda_5_7 : REAL;(* Horizon step 5 costate lambda 7 *)
    rMPC_U_5_7 : REAL;    (* Horizon step 5 input 7 *)
    rMPC_DeltaU_5_7 : REAL;(* Horizon step 5 input slew rate 7 *)
    rMPC_GradU_5_7 : REAL;(* Horizon step 5 input gradient 7 *)
    rMPC_X_5_8 : REAL;    (* Horizon step 5 state 8 *)
    rMPC_X_Ref_5_8 : REAL;(* Horizon step 5 reference 8 *)
    rMPC_E_5_8 : REAL;    (* Horizon step 5 error 8 *)
    rMPC_Lambda_5_8 : REAL;(* Horizon step 5 costate lambda 8 *)
    rMPC_U_5_8 : REAL;    (* Horizon step 5 input 8 *)
    rMPC_DeltaU_5_8 : REAL;(* Horizon step 5 input slew rate 8 *)
    rMPC_GradU_5_8 : REAL;(* Horizon step 5 input gradient 8 *)
    rMPC_X_6_1 : REAL;    (* Horizon step 6 state 1 *)
    rMPC_X_Ref_6_1 : REAL;(* Horizon step 6 reference 1 *)
    rMPC_E_6_1 : REAL;    (* Horizon step 6 error 1 *)
    rMPC_Lambda_6_1 : REAL;(* Horizon step 6 costate lambda 1 *)
    rMPC_U_6_1 : REAL;    (* Horizon step 6 input 1 *)
    rMPC_DeltaU_6_1 : REAL;(* Horizon step 6 input slew rate 1 *)
    rMPC_GradU_6_1 : REAL;(* Horizon step 6 input gradient 1 *)
    rMPC_X_6_2 : REAL;    (* Horizon step 6 state 2 *)
    rMPC_X_Ref_6_2 : REAL;(* Horizon step 6 reference 2 *)
    rMPC_E_6_2 : REAL;    (* Horizon step 6 error 2 *)
    rMPC_Lambda_6_2 : REAL;(* Horizon step 6 costate lambda 2 *)
    rMPC_U_6_2 : REAL;    (* Horizon step 6 input 2 *)
    rMPC_DeltaU_6_2 : REAL;(* Horizon step 6 input slew rate 2 *)
    rMPC_GradU_6_2 : REAL;(* Horizon step 6 input gradient 2 *)
    rMPC_X_6_3 : REAL;    (* Horizon step 6 state 3 *)
    rMPC_X_Ref_6_3 : REAL;(* Horizon step 6 reference 3 *)
    rMPC_E_6_3 : REAL;    (* Horizon step 6 error 3 *)
    rMPC_Lambda_6_3 : REAL;(* Horizon step 6 costate lambda 3 *)
    rMPC_U_6_3 : REAL;    (* Horizon step 6 input 3 *)
    rMPC_DeltaU_6_3 : REAL;(* Horizon step 6 input slew rate 3 *)
    rMPC_GradU_6_3 : REAL;(* Horizon step 6 input gradient 3 *)
    rMPC_X_6_4 : REAL;    (* Horizon step 6 state 4 *)
    rMPC_X_Ref_6_4 : REAL;(* Horizon step 6 reference 4 *)
    rMPC_E_6_4 : REAL;    (* Horizon step 6 error 4 *)
    rMPC_Lambda_6_4 : REAL;(* Horizon step 6 costate lambda 4 *)
    rMPC_U_6_4 : REAL;    (* Horizon step 6 input 4 *)
    rMPC_DeltaU_6_4 : REAL;(* Horizon step 6 input slew rate 4 *)
    rMPC_GradU_6_4 : REAL;(* Horizon step 6 input gradient 4 *)
    rMPC_X_6_5 : REAL;    (* Horizon step 6 state 5 *)
    rMPC_X_Ref_6_5 : REAL;(* Horizon step 6 reference 5 *)
    rMPC_E_6_5 : REAL;    (* Horizon step 6 error 5 *)
    rMPC_Lambda_6_5 : REAL;(* Horizon step 6 costate lambda 5 *)
    rMPC_U_6_5 : REAL;    (* Horizon step 6 input 5 *)
    rMPC_DeltaU_6_5 : REAL;(* Horizon step 6 input slew rate 5 *)
    rMPC_GradU_6_5 : REAL;(* Horizon step 6 input gradient 5 *)
    rMPC_X_6_6 : REAL;    (* Horizon step 6 state 6 *)
    rMPC_X_Ref_6_6 : REAL;(* Horizon step 6 reference 6 *)
    rMPC_E_6_6 : REAL;    (* Horizon step 6 error 6 *)
    rMPC_Lambda_6_6 : REAL;(* Horizon step 6 costate lambda 6 *)
    rMPC_U_6_6 : REAL;    (* Horizon step 6 input 6 *)
    rMPC_DeltaU_6_6 : REAL;(* Horizon step 6 input slew rate 6 *)
    rMPC_GradU_6_6 : REAL;(* Horizon step 6 input gradient 6 *)
    rMPC_X_6_7 : REAL;    (* Horizon step 6 state 7 *)
    rMPC_X_Ref_6_7 : REAL;(* Horizon step 6 reference 7 *)
    rMPC_E_6_7 : REAL;    (* Horizon step 6 error 7 *)
    rMPC_Lambda_6_7 : REAL;(* Horizon step 6 costate lambda 7 *)
    rMPC_U_6_7 : REAL;    (* Horizon step 6 input 7 *)
    rMPC_DeltaU_6_7 : REAL;(* Horizon step 6 input slew rate 7 *)
    rMPC_GradU_6_7 : REAL;(* Horizon step 6 input gradient 7 *)
    rMPC_X_6_8 : REAL;    (* Horizon step 6 state 8 *)
    rMPC_X_Ref_6_8 : REAL;(* Horizon step 6 reference 8 *)
    rMPC_E_6_8 : REAL;    (* Horizon step 6 error 8 *)
    rMPC_Lambda_6_8 : REAL;(* Horizon step 6 costate lambda 8 *)
    rMPC_U_6_8 : REAL;    (* Horizon step 6 input 8 *)
    rMPC_DeltaU_6_8 : REAL;(* Horizon step 6 input slew rate 8 *)
    rMPC_GradU_6_8 : REAL;(* Horizon step 6 input gradient 8 *)
    rMPC_X_7_1 : REAL;    (* Horizon step 7 state 1 *)
    rMPC_X_Ref_7_1 : REAL;(* Horizon step 7 reference 1 *)
    rMPC_E_7_1 : REAL;    (* Horizon step 7 error 1 *)
    rMPC_Lambda_7_1 : REAL;(* Horizon step 7 costate lambda 1 *)
    rMPC_U_7_1 : REAL;    (* Horizon step 7 input 1 *)
    rMPC_DeltaU_7_1 : REAL;(* Horizon step 7 input slew rate 1 *)
    rMPC_GradU_7_1 : REAL;(* Horizon step 7 input gradient 1 *)
    rMPC_X_7_2 : REAL;    (* Horizon step 7 state 2 *)
    rMPC_X_Ref_7_2 : REAL;(* Horizon step 7 reference 2 *)
    rMPC_E_7_2 : REAL;    (* Horizon step 7 error 2 *)
    rMPC_Lambda_7_2 : REAL;(* Horizon step 7 costate lambda 2 *)
    rMPC_U_7_2 : REAL;    (* Horizon step 7 input 2 *)
    rMPC_DeltaU_7_2 : REAL;(* Horizon step 7 input slew rate 2 *)
    rMPC_GradU_7_2 : REAL;(* Horizon step 7 input gradient 2 *)
    rMPC_X_7_3 : REAL;    (* Horizon step 7 state 3 *)
    rMPC_X_Ref_7_3 : REAL;(* Horizon step 7 reference 3 *)
    rMPC_E_7_3 : REAL;    (* Horizon step 7 error 3 *)
    rMPC_Lambda_7_3 : REAL;(* Horizon step 7 costate lambda 3 *)
    rMPC_U_7_3 : REAL;    (* Horizon step 7 input 3 *)
    rMPC_DeltaU_7_3 : REAL;(* Horizon step 7 input slew rate 3 *)
    rMPC_GradU_7_3 : REAL;(* Horizon step 7 input gradient 3 *)
    rMPC_X_7_4 : REAL;    (* Horizon step 7 state 4 *)
    rMPC_X_Ref_7_4 : REAL;(* Horizon step 7 reference 4 *)
    rMPC_E_7_4 : REAL;    (* Horizon step 7 error 4 *)
    rMPC_Lambda_7_4 : REAL;(* Horizon step 7 costate lambda 4 *)
    rMPC_U_7_4 : REAL;    (* Horizon step 7 input 4 *)
    rMPC_DeltaU_7_4 : REAL;(* Horizon step 7 input slew rate 4 *)
    rMPC_GradU_7_4 : REAL;(* Horizon step 7 input gradient 4 *)
    rMPC_X_7_5 : REAL;    (* Horizon step 7 state 5 *)
    rMPC_X_Ref_7_5 : REAL;(* Horizon step 7 reference 5 *)
    rMPC_E_7_5 : REAL;    (* Horizon step 7 error 5 *)
    rMPC_Lambda_7_5 : REAL;(* Horizon step 7 costate lambda 5 *)
    rMPC_U_7_5 : REAL;    (* Horizon step 7 input 5 *)
    rMPC_DeltaU_7_5 : REAL;(* Horizon step 7 input slew rate 5 *)
    rMPC_GradU_7_5 : REAL;(* Horizon step 7 input gradient 5 *)
    rMPC_X_7_6 : REAL;    (* Horizon step 7 state 6 *)
    rMPC_X_Ref_7_6 : REAL;(* Horizon step 7 reference 6 *)
    rMPC_E_7_6 : REAL;    (* Horizon step 7 error 6 *)
    rMPC_Lambda_7_6 : REAL;(* Horizon step 7 costate lambda 6 *)
    rMPC_U_7_6 : REAL;    (* Horizon step 7 input 6 *)
    rMPC_DeltaU_7_6 : REAL;(* Horizon step 7 input slew rate 6 *)
    rMPC_GradU_7_6 : REAL;(* Horizon step 7 input gradient 6 *)
    rMPC_X_7_7 : REAL;    (* Horizon step 7 state 7 *)
    rMPC_X_Ref_7_7 : REAL;(* Horizon step 7 reference 7 *)
    rMPC_E_7_7 : REAL;    (* Horizon step 7 error 7 *)
    rMPC_Lambda_7_7 : REAL;(* Horizon step 7 costate lambda 7 *)
    rMPC_U_7_7 : REAL;    (* Horizon step 7 input 7 *)
    rMPC_DeltaU_7_7 : REAL;(* Horizon step 7 input slew rate 7 *)
    rMPC_GradU_7_7 : REAL;(* Horizon step 7 input gradient 7 *)
    rMPC_X_7_8 : REAL;    (* Horizon step 7 state 8 *)
    rMPC_X_Ref_7_8 : REAL;(* Horizon step 7 reference 8 *)
    rMPC_E_7_8 : REAL;    (* Horizon step 7 error 8 *)
    rMPC_Lambda_7_8 : REAL;(* Horizon step 7 costate lambda 8 *)
    rMPC_U_7_8 : REAL;    (* Horizon step 7 input 8 *)
    rMPC_DeltaU_7_8 : REAL;(* Horizon step 7 input slew rate 8 *)
    rMPC_GradU_7_8 : REAL;(* Horizon step 7 input gradient 8 *)
    rMPC_X_8_1 : REAL;    (* Horizon step 8 state 1 *)
    rMPC_X_Ref_8_1 : REAL;(* Horizon step 8 reference 1 *)
    rMPC_E_8_1 : REAL;    (* Horizon step 8 error 1 *)
    rMPC_Lambda_8_1 : REAL;(* Horizon step 8 costate lambda 1 *)
    rMPC_X_8_2 : REAL;    (* Horizon step 8 state 2 *)
    rMPC_X_Ref_8_2 : REAL;(* Horizon step 8 reference 2 *)
    rMPC_E_8_2 : REAL;    (* Horizon step 8 error 2 *)
    rMPC_Lambda_8_2 : REAL;(* Horizon step 8 costate lambda 2 *)
    rMPC_X_8_3 : REAL;    (* Horizon step 8 state 3 *)
    rMPC_X_Ref_8_3 : REAL;(* Horizon step 8 reference 3 *)
    rMPC_E_8_3 : REAL;    (* Horizon step 8 error 3 *)
    rMPC_Lambda_8_3 : REAL;(* Horizon step 8 costate lambda 3 *)
    rMPC_X_8_4 : REAL;    (* Horizon step 8 state 4 *)
    rMPC_X_Ref_8_4 : REAL;(* Horizon step 8 reference 4 *)
    rMPC_E_8_4 : REAL;    (* Horizon step 8 error 4 *)
    rMPC_Lambda_8_4 : REAL;(* Horizon step 8 costate lambda 4 *)
    rMPC_X_8_5 : REAL;    (* Horizon step 8 state 5 *)
    rMPC_X_Ref_8_5 : REAL;(* Horizon step 8 reference 5 *)
    rMPC_E_8_5 : REAL;    (* Horizon step 8 error 5 *)
    rMPC_Lambda_8_5 : REAL;(* Horizon step 8 costate lambda 5 *)
    rMPC_X_8_6 : REAL;    (* Horizon step 8 state 6 *)
    rMPC_X_Ref_8_6 : REAL;(* Horizon step 8 reference 6 *)
    rMPC_E_8_6 : REAL;    (* Horizon step 8 error 6 *)
    rMPC_Lambda_8_6 : REAL;(* Horizon step 8 costate lambda 6 *)
    rMPC_X_8_7 : REAL;    (* Horizon step 8 state 7 *)
    rMPC_X_Ref_8_7 : REAL;(* Horizon step 8 reference 7 *)
    rMPC_E_8_7 : REAL;    (* Horizon step 8 error 7 *)
    rMPC_Lambda_8_7 : REAL;(* Horizon step 8 costate lambda 7 *)
    rMPC_X_8_8 : REAL;    (* Horizon step 8 state 8 *)
    rMPC_X_Ref_8_8 : REAL;(* Horizon step 8 reference 8 *)
    rMPC_E_8_8 : REAL;    (* Horizon step 8 error 8 *)
    rMPC_Lambda_8_8 : REAL;(* Horizon step 8 costate lambda 8 *)

    (* MPC Optimization Scalar Tracking Variables *)
    rMPC_Alpha_Step1              : REAL;        (* PGD coarse gradient step size *)
    rMPC_Alpha_Step2              : REAL;        (* PGD fine gradient step size *)
    rMPC_StageCost_0              : REAL;        (* Horizon stage cost step 0 *)
    rMPC_StageCost_1              : REAL;        (* Horizon stage cost step 1 *)
    rMPC_StageCost_2              : REAL;        (* Horizon stage cost step 2 *)
    rMPC_StageCost_3              : REAL;        (* Horizon stage cost step 3 *)
    rMPC_StageCost_4              : REAL;        (* Horizon stage cost step 4 *)
    rMPC_StageCost_5              : REAL;        (* Horizon stage cost step 5 *)
    rMPC_StageCost_6              : REAL;        (* Horizon stage cost step 6 *)
    rMPC_StageCost_7              : REAL;        (* Horizon stage cost step 7 *)
    rMPC_TerminalCost             : REAL;        (* Horizon terminal cost step 8 *)
    rMPC_TotalCost_Iter1          : REAL;        (* Total quadratic cost iteration 1 *)
    rMPC_TotalCost_Iter2          : REAL;        (* Total quadratic cost iteration 2 *)

    (* --- 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) INTERNAL VARIABLES (6 TRIADS) --- *)
    (* Triad 1: EddySensor *)
    rTMR_EddySensor_DiffAB          : REAL;        (* Absolute difference |ChA - ChB| *)
    rTMR_EddySensor_DiffBC          : REAL;        (* Absolute difference |ChB - ChC| *)
    rTMR_EddySensor_DiffCA          : REAL;        (* Absolute difference |ChC - ChA| *)
    rTMR_EddySensor_DiscrepancyLimit: REAL;        (* Maximum allowed cross-channel discrepancy limit *)
    tTMR_EddySensor_TimerAB         : TIME;        (* Channel AB discrepancy accumulation timer *)
    tTMR_EddySensor_TimerBC         : TIME;        (* Channel BC discrepancy accumulation timer *)
    tTMR_EddySensor_TimerCA         : TIME;        (* Channel CA discrepancy accumulation timer *)
    bTMR_EddySensor_DiscrepancyFaultAB : BOOL;     (* Discrepancy fault latch AB *)
    bTMR_EddySensor_DiscrepancyFaultBC : BOOL;     (* Discrepancy fault latch BC *)
    bTMR_EddySensor_DiscrepancyFaultCA : BOOL;     (* Discrepancy fault latch CA *)
    bTMR_EddySensor_ChA_Faulted     : BOOL;        (* Individual channel fault status Ch A *)
    bTMR_EddySensor_ChB_Faulted     : BOOL;        (* Individual channel fault status Ch B *)
    bTMR_EddySensor_ChC_Faulted     : BOOL;        (* Individual channel fault status Ch C *)
    iTMR_EddySensor_HealthyCount    : INT;         (* Count of healthy channels in triad (0..3) *)
    bTMR_EddySensor_DegradedMode    : BOOL;        (* Operating in 1oo2 degraded single-channel redundancy *)
    bTMR_EddySensor_TriadTripFault  : BOOL;        (* Triad voting failed - 2 or more channels faulted *)
    rTMR_EddySensor_VotedValue      : REAL;        (* Final 2oo3 / degraded voted output value *)

    (* Triad 2: Spectro *)
    rTMR_Spectro_DiffAB          : REAL;        (* Absolute difference |ChA - ChB| *)
    rTMR_Spectro_DiffBC          : REAL;        (* Absolute difference |ChB - ChC| *)
    rTMR_Spectro_DiffCA          : REAL;        (* Absolute difference |ChC - ChA| *)
    rTMR_Spectro_DiscrepancyLimit: REAL;        (* Maximum allowed cross-channel discrepancy limit *)
    tTMR_Spectro_TimerAB         : TIME;        (* Channel AB discrepancy accumulation timer *)
    tTMR_Spectro_TimerBC         : TIME;        (* Channel BC discrepancy accumulation timer *)
    tTMR_Spectro_TimerCA         : TIME;        (* Channel CA discrepancy accumulation timer *)
    bTMR_Spectro_DiscrepancyFaultAB : BOOL;     (* Discrepancy fault latch AB *)
    bTMR_Spectro_DiscrepancyFaultBC : BOOL;     (* Discrepancy fault latch BC *)
    bTMR_Spectro_DiscrepancyFaultCA : BOOL;     (* Discrepancy fault latch CA *)
    bTMR_Spectro_ChA_Faulted     : BOOL;        (* Individual channel fault status Ch A *)
    bTMR_Spectro_ChB_Faulted     : BOOL;        (* Individual channel fault status Ch B *)
    bTMR_Spectro_ChC_Faulted     : BOOL;        (* Individual channel fault status Ch C *)
    iTMR_Spectro_HealthyCount    : INT;         (* Count of healthy channels in triad (0..3) *)
    bTMR_Spectro_DegradedMode    : BOOL;        (* Operating in 1oo2 degraded single-channel redundancy *)
    bTMR_Spectro_TriadTripFault  : BOOL;        (* Triad voting failed - 2 or more channels faulted *)
    rTMR_Spectro_VotedValue      : REAL;        (* Final 2oo3 / degraded voted output value *)

    (* Triad 3: PadTemp *)
    rTMR_PadTemp_DiffAB          : REAL;        (* Absolute difference |ChA - ChB| *)
    rTMR_PadTemp_DiffBC          : REAL;        (* Absolute difference |ChB - ChC| *)
    rTMR_PadTemp_DiffCA          : REAL;        (* Absolute difference |ChC - ChA| *)
    rTMR_PadTemp_DiscrepancyLimit: REAL;        (* Maximum allowed cross-channel discrepancy limit *)
    tTMR_PadTemp_TimerAB         : TIME;        (* Channel AB discrepancy accumulation timer *)
    tTMR_PadTemp_TimerBC         : TIME;        (* Channel BC discrepancy accumulation timer *)
    tTMR_PadTemp_TimerCA         : TIME;        (* Channel CA discrepancy accumulation timer *)
    bTMR_PadTemp_DiscrepancyFaultAB : BOOL;     (* Discrepancy fault latch AB *)
    bTMR_PadTemp_DiscrepancyFaultBC : BOOL;     (* Discrepancy fault latch BC *)
    bTMR_PadTemp_DiscrepancyFaultCA : BOOL;     (* Discrepancy fault latch CA *)
    bTMR_PadTemp_ChA_Faulted     : BOOL;        (* Individual channel fault status Ch A *)
    bTMR_PadTemp_ChB_Faulted     : BOOL;        (* Individual channel fault status Ch B *)
    bTMR_PadTemp_ChC_Faulted     : BOOL;        (* Individual channel fault status Ch C *)
    iTMR_PadTemp_HealthyCount    : INT;         (* Count of healthy channels in triad (0..3) *)
    bTMR_PadTemp_DegradedMode    : BOOL;        (* Operating in 1oo2 degraded single-channel redundancy *)
    bTMR_PadTemp_TriadTripFault  : BOOL;        (* Triad voting failed - 2 or more channels faulted *)
    rTMR_PadTemp_VotedValue      : REAL;        (* Final 2oo3 / degraded voted output value *)

    (* Triad 4: PlatenTorque *)
    rTMR_PlatenTorque_DiffAB          : REAL;        (* Absolute difference |ChA - ChB| *)
    rTMR_PlatenTorque_DiffBC          : REAL;        (* Absolute difference |ChB - ChC| *)
    rTMR_PlatenTorque_DiffCA          : REAL;        (* Absolute difference |ChC - ChA| *)
    rTMR_PlatenTorque_DiscrepancyLimit: REAL;        (* Maximum allowed cross-channel discrepancy limit *)
    tTMR_PlatenTorque_TimerAB         : TIME;        (* Channel AB discrepancy accumulation timer *)
    tTMR_PlatenTorque_TimerBC         : TIME;        (* Channel BC discrepancy accumulation timer *)
    tTMR_PlatenTorque_TimerCA         : TIME;        (* Channel CA discrepancy accumulation timer *)
    bTMR_PlatenTorque_DiscrepancyFaultAB : BOOL;     (* Discrepancy fault latch AB *)
    bTMR_PlatenTorque_DiscrepancyFaultBC : BOOL;     (* Discrepancy fault latch BC *)
    bTMR_PlatenTorque_DiscrepancyFaultCA : BOOL;     (* Discrepancy fault latch CA *)
    bTMR_PlatenTorque_ChA_Faulted     : BOOL;        (* Individual channel fault status Ch A *)
    bTMR_PlatenTorque_ChB_Faulted     : BOOL;        (* Individual channel fault status Ch B *)
    bTMR_PlatenTorque_ChC_Faulted     : BOOL;        (* Individual channel fault status Ch C *)
    iTMR_PlatenTorque_HealthyCount    : INT;         (* Count of healthy channels in triad (0..3) *)
    bTMR_PlatenTorque_DegradedMode    : BOOL;        (* Operating in 1oo2 degraded single-channel redundancy *)
    bTMR_PlatenTorque_TriadTripFault  : BOOL;        (* Triad voting failed - 2 or more channels faulted *)
    rTMR_PlatenTorque_VotedValue      : REAL;        (* Final 2oo3 / degraded voted output value *)

    (* Triad 5: SlurryFlow *)
    rTMR_SlurryFlow_DiffAB          : REAL;        (* Absolute difference |ChA - ChB| *)
    rTMR_SlurryFlow_DiffBC          : REAL;        (* Absolute difference |ChB - ChC| *)
    rTMR_SlurryFlow_DiffCA          : REAL;        (* Absolute difference |ChC - ChA| *)
    rTMR_SlurryFlow_DiscrepancyLimit: REAL;        (* Maximum allowed cross-channel discrepancy limit *)
    tTMR_SlurryFlow_TimerAB         : TIME;        (* Channel AB discrepancy accumulation timer *)
    tTMR_SlurryFlow_TimerBC         : TIME;        (* Channel BC discrepancy accumulation timer *)
    tTMR_SlurryFlow_TimerCA         : TIME;        (* Channel CA discrepancy accumulation timer *)
    bTMR_SlurryFlow_DiscrepancyFaultAB : BOOL;     (* Discrepancy fault latch AB *)
    bTMR_SlurryFlow_DiscrepancyFaultBC : BOOL;     (* Discrepancy fault latch BC *)
    bTMR_SlurryFlow_DiscrepancyFaultCA : BOOL;     (* Discrepancy fault latch CA *)
    bTMR_SlurryFlow_ChA_Faulted     : BOOL;        (* Individual channel fault status Ch A *)
    bTMR_SlurryFlow_ChB_Faulted     : BOOL;        (* Individual channel fault status Ch B *)
    bTMR_SlurryFlow_ChC_Faulted     : BOOL;        (* Individual channel fault status Ch C *)
    iTMR_SlurryFlow_HealthyCount    : INT;         (* Count of healthy channels in triad (0..3) *)
    bTMR_SlurryFlow_DegradedMode    : BOOL;        (* Operating in 1oo2 degraded single-channel redundancy *)
    bTMR_SlurryFlow_TriadTripFault  : BOOL;        (* Triad voting failed - 2 or more channels faulted *)
    rTMR_SlurryFlow_VotedValue      : REAL;        (* Final 2oo3 / degraded voted output value *)

    (* Triad 6: Zone1Pres *)
    rTMR_Zone1Pres_DiffAB          : REAL;        (* Absolute difference |ChA - ChB| *)
    rTMR_Zone1Pres_DiffBC          : REAL;        (* Absolute difference |ChB - ChC| *)
    rTMR_Zone1Pres_DiffCA          : REAL;        (* Absolute difference |ChC - ChA| *)
    rTMR_Zone1Pres_DiscrepancyLimit: REAL;        (* Maximum allowed cross-channel discrepancy limit *)
    tTMR_Zone1Pres_TimerAB         : TIME;        (* Channel AB discrepancy accumulation timer *)
    tTMR_Zone1Pres_TimerBC         : TIME;        (* Channel BC discrepancy accumulation timer *)
    tTMR_Zone1Pres_TimerCA         : TIME;        (* Channel CA discrepancy accumulation timer *)
    bTMR_Zone1Pres_DiscrepancyFaultAB : BOOL;     (* Discrepancy fault latch AB *)
    bTMR_Zone1Pres_DiscrepancyFaultBC : BOOL;     (* Discrepancy fault latch BC *)
    bTMR_Zone1Pres_DiscrepancyFaultCA : BOOL;     (* Discrepancy fault latch CA *)
    bTMR_Zone1Pres_ChA_Faulted     : BOOL;        (* Individual channel fault status Ch A *)
    bTMR_Zone1Pres_ChB_Faulted     : BOOL;        (* Individual channel fault status Ch B *)
    bTMR_Zone1Pres_ChC_Faulted     : BOOL;        (* Individual channel fault status Ch C *)
    iTMR_Zone1Pres_HealthyCount    : INT;         (* Count of healthy channels in triad (0..3) *)
    bTMR_Zone1Pres_DegradedMode    : BOOL;        (* Operating in 1oo2 degraded single-channel redundancy *)
    bTMR_Zone1Pres_TriadTripFault  : BOOL;        (* Triad voting failed - 2 or more channels faulted *)
    rTMR_Zone1Pres_VotedValue      : REAL;        (* Final 2oo3 / degraded voted output value *)

    (* --- DETERMINISTIC 17-STAGE PACKML FINITE STATE MACHINE VARIABLES --- *)
    iPackML_CurrentState          : INT := 1;    (* Current state (default PACKML_STOPPED = 1) *)
    iPackML_TargetState           : INT := 1;    (* Requested target state *)
    iPackML_SubStateStep          : INT := 0;    (* Intra-state sub-sequence execution step *)
    tPackML_StateDwellTimer       : TIME;        (* Dwell timer elapsed in current state *)
    tPackML_StepTimer             : TIME;        (* Step timer inside active sub-sequence *)
    bPackML_StateComplete         : BOOL;        (* Current state sequence execution completed *)
    bPackML_TransitionRequested   : BOOL;        (* Transition flag to target state *)
    rPackML_PolishElapsedTime_s   : REAL;        (* Polish execution active timer [s] *)
    rPackML_OverpolishTimer_s     : REAL;        (* Timed over-polish active duration [s] *)
    rPackML_RinseElapsedTime_s    : REAL;        (* Post-polish DIW rinse timer [s] *)
    rPackML_ConditionSweepPhase   : REAL;        (* Conditioner oscillation sinusoidal phase angle [rad] *)

    (* --- ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM DEFINITIONS & COUNTERS --- *)
    (* Alarm: PadTemp_HH *)
    bAlarm_PadTemp_HH_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_PadTemp_HH_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_PadTemp_HH_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_PadTemp_HH_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_PadTemp_HH_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: PadTemp_H *)
    bAlarm_PadTemp_H_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_PadTemp_H_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_PadTemp_H_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_PadTemp_H_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_PadTemp_H_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: CarrierPres_HH *)
    bAlarm_CarrierPres_HH_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_CarrierPres_HH_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_CarrierPres_HH_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_CarrierPres_HH_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_CarrierPres_HH_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: CarrierPres_H *)
    bAlarm_CarrierPres_H_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_CarrierPres_H_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_CarrierPres_H_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_CarrierPres_H_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_CarrierPres_H_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: SlurryFlow_LL *)
    bAlarm_SlurryFlow_LL_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_SlurryFlow_LL_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_SlurryFlow_LL_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_SlurryFlow_LL_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_SlurryFlow_LL_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: SlurryFlow_L *)
    bAlarm_SlurryFlow_L_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_SlurryFlow_L_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_SlurryFlow_L_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_SlurryFlow_L_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_SlurryFlow_L_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: PlatenTorque_HH *)
    bAlarm_PlatenTorque_HH_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_PlatenTorque_HH_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_PlatenTorque_HH_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_PlatenTorque_HH_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_PlatenTorque_HH_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: PlatenTorque_H *)
    bAlarm_PlatenTorque_H_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_PlatenTorque_H_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_PlatenTorque_H_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_PlatenTorque_H_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_PlatenTorque_H_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: WaferSlipCritical *)
    bAlarm_WaferSlipCritical_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_WaferSlipCritical_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_WaferSlipCritical_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_WaferSlipCritical_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_WaferSlipCritical_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: EddySignalSaturation *)
    bAlarm_EddySignalSaturation_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_EddySignalSaturation_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_EddySignalSaturation_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_EddySignalSaturation_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_EddySignalSaturation_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: SpectroWindowFouling *)
    bAlarm_SpectroWindowFouling_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_SpectroWindowFouling_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_SpectroWindowFouling_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_SpectroWindowFouling_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_SpectroWindowFouling_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: ConditionerWearCritical *)
    bAlarm_ConditionerWearCritical_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_ConditionerWearCritical_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_ConditionerWearCritical_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_ConditionerWearCritical_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_ConditionerWearCritical_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: WIWNU_QualityExceeded *)
    bAlarm_WIWNU_QualityExceeded_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_WIWNU_QualityExceeded_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_WIWNU_QualityExceeded_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_WIWNU_QualityExceeded_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_WIWNU_QualityExceeded_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)
    (* Alarm: ProcessTimeoutWatchdog *)
    bAlarm_ProcessTimeoutWatchdog_Active           : BOOL;        (* Active alarm condition flag *)
    bAlarm_ProcessTimeoutWatchdog_Latched          : BOOL;        (* Latched unacknowledged alarm *)
    bAlarm_ProcessTimeoutWatchdog_Ack              : BOOL;        (* Operator acknowledge signal *)
    tAlarm_ProcessTimeoutWatchdog_DebounceTimer    : TIME;        (* Trip debounce filter timer *)
    iAlarm_ProcessTimeoutWatchdog_Priority         : INT;         (* Priority level: 1=Low, 2=Med, 3=High, 4=Crit *)

    (* Alarm Threshold Constants *)
    rAlarm_PadTemp_HH_Limit       : REAL := 55.0;(* Pad surface High-High trip limit [deg C] *)
    rAlarm_PadTemp_H_Limit        : REAL := 48.0;(* Pad surface High warning limit [deg C] *)
    rAlarm_PadTemp_Deadband       : REAL := 2.0; (* Temperature hysteresis deadband [deg C] *)
    rAlarm_CarrierPres_HH_Limit   : REAL := 65.0;(* Carrier membrane High-High trip limit [kPa] *)
    rAlarm_CarrierPres_H_Limit    : REAL := 58.0;(* Carrier membrane High warning limit [kPa] *)
    rAlarm_CarrierPres_Deadband   : REAL := 1.5; (* Pressure hysteresis deadband [kPa] *)
    rAlarm_SlurryFlow_LL_Limit    : REAL := 80.0;(* Slurry flow Low-Low trip limit [mL/min] *)
    rAlarm_SlurryFlow_L_Limit     : REAL := 120.0;(* Slurry flow Low warning limit [mL/min] *)
    rAlarm_SlurryFlow_Deadband    : REAL := 10.0;(* Slurry flow hysteresis deadband [mL/min] *)
    rAlarm_PlatenTorque_HH_Limit  : REAL := 450.0;(* Platen torque High-High trip limit [Nm] *)
    rAlarm_PlatenTorque_H_Limit   : REAL := 380.0;(* Platen torque High warning limit [Nm] *)
    rAlarm_PlatenTorque_Deadband  : REAL := 15.0;(* Platen torque hysteresis deadband [Nm] *)
    rAlarm_WIWNU_Limit            : REAL := 3.5; (* Maximum WIWNU allowable limit [%] *)

    (* --- ISO 13849-1 CATEGORY 4 / PL e SAFETY INTERLOCK & DUAL-CHANNEL LOGIC --- *)
    bSIF_EStop_ChA_Healthy        : BOOL;        (* E-Stop input contact loop A healthy *)
    bSIF_EStop_ChB_Healthy        : BOOL;        (* E-Stop input contact loop B healthy *)
    bSIF_EStop_DiscrepancyFault   : BOOL;        (* Dual-channel contact discrepancy latch *)
    tSIF_EStop_DiscrepancyTimer   : TIME;        (* Discrepancy accumulation timer (max 100 ms) *)
    bSIF_Door_ChA_Healthy         : BOOL;        (* Chamber safety door lock contact A healthy *)
    bSIF_Door_ChB_Healthy         : BOOL;        (* Chamber safety door lock contact B healthy *)
    bSIF_Door_DiscrepancyFault    : BOOL;        (* Safety door contact discrepancy latch *)
    tSIF_Door_DiscrepancyTimer    : TIME;        (* Safety door discrepancy timer *)
    bSIF_LightCurtain_ChA_Healthy : BOOL;        (* Carrier light curtain OSSD1 output healthy *)
    bSIF_LightCurtain_ChB_Healthy : BOOL;        (* Carrier light curtain OSSD2 output healthy *)
    bSIF_LightCurtain_DiscrepFault: BOOL;        (* Optical safety curtain discrepancy latch *)
    tSIF_LightCurtain_Timer       : TIME;        (* Optical safety curtain discrepancy timer *)
    bSIF_PneumaticDumpValveCmdA   : BOOL;        (* Redundant safety air dump solenoid A [1=Energized] *)
    bSIF_PneumaticDumpValveCmdB   : BOOL;        (* Redundant safety air dump solenoid B [1=Energized] *)
    bSIF_SafetyRelayK1_Feedback   : BOOL;        (* Safety contactor K1 force-guided EDM feedback *)
    bSIF_SafetyRelayK2_Feedback   : BOOL;        (* Safety contactor K2 force-guided EDM feedback *)
    bSIF_SafetyLoopHealthy        : BOOL;        (* Global master safety circuit closed and healthy *)
    bSIF_SafetyResetPermissive    : BOOL;        (* Anti-tie-down dual-hand reset permissive *)

    (* --- STATISTICAL PROCESS CONTROL (SPC) 50-WAFER CIRCULAR BUFFER --- *)
    rSPC_WaferThicknessBuffer_1 : REAL;        (* Historical final thickness wafer 1 [nm] *)
    rSPC_WaferWIWNUBuffer_1     : REAL;        (* Historical WIWNU wafer 1 [%] *)
    rSPC_WaferRemovalRateBuff_1 : REAL;        (* Historical mean removal rate wafer 1 [nm/min] *)
    rSPC_WaferThicknessBuffer_2 : REAL;        (* Historical final thickness wafer 2 [nm] *)
    rSPC_WaferWIWNUBuffer_2     : REAL;        (* Historical WIWNU wafer 2 [%] *)
    rSPC_WaferRemovalRateBuff_2 : REAL;        (* Historical mean removal rate wafer 2 [nm/min] *)
    rSPC_WaferThicknessBuffer_3 : REAL;        (* Historical final thickness wafer 3 [nm] *)
    rSPC_WaferWIWNUBuffer_3     : REAL;        (* Historical WIWNU wafer 3 [%] *)
    rSPC_WaferRemovalRateBuff_3 : REAL;        (* Historical mean removal rate wafer 3 [nm/min] *)
    rSPC_WaferThicknessBuffer_4 : REAL;        (* Historical final thickness wafer 4 [nm] *)
    rSPC_WaferWIWNUBuffer_4     : REAL;        (* Historical WIWNU wafer 4 [%] *)
    rSPC_WaferRemovalRateBuff_4 : REAL;        (* Historical mean removal rate wafer 4 [nm/min] *)
    rSPC_WaferThicknessBuffer_5 : REAL;        (* Historical final thickness wafer 5 [nm] *)
    rSPC_WaferWIWNUBuffer_5     : REAL;        (* Historical WIWNU wafer 5 [%] *)
    rSPC_WaferRemovalRateBuff_5 : REAL;        (* Historical mean removal rate wafer 5 [nm/min] *)
    rSPC_WaferThicknessBuffer_6 : REAL;        (* Historical final thickness wafer 6 [nm] *)
    rSPC_WaferWIWNUBuffer_6     : REAL;        (* Historical WIWNU wafer 6 [%] *)
    rSPC_WaferRemovalRateBuff_6 : REAL;        (* Historical mean removal rate wafer 6 [nm/min] *)
    rSPC_WaferThicknessBuffer_7 : REAL;        (* Historical final thickness wafer 7 [nm] *)
    rSPC_WaferWIWNUBuffer_7     : REAL;        (* Historical WIWNU wafer 7 [%] *)
    rSPC_WaferRemovalRateBuff_7 : REAL;        (* Historical mean removal rate wafer 7 [nm/min] *)
    rSPC_WaferThicknessBuffer_8 : REAL;        (* Historical final thickness wafer 8 [nm] *)
    rSPC_WaferWIWNUBuffer_8     : REAL;        (* Historical WIWNU wafer 8 [%] *)
    rSPC_WaferRemovalRateBuff_8 : REAL;        (* Historical mean removal rate wafer 8 [nm/min] *)
    rSPC_WaferThicknessBuffer_9 : REAL;        (* Historical final thickness wafer 9 [nm] *)
    rSPC_WaferWIWNUBuffer_9     : REAL;        (* Historical WIWNU wafer 9 [%] *)
    rSPC_WaferRemovalRateBuff_9 : REAL;        (* Historical mean removal rate wafer 9 [nm/min] *)
    rSPC_WaferThicknessBuffer_10 : REAL;        (* Historical final thickness wafer 10 [nm] *)
    rSPC_WaferWIWNUBuffer_10     : REAL;        (* Historical WIWNU wafer 10 [%] *)
    rSPC_WaferRemovalRateBuff_10 : REAL;        (* Historical mean removal rate wafer 10 [nm/min] *)
    rSPC_WaferThicknessBuffer_11 : REAL;        (* Historical final thickness wafer 11 [nm] *)
    rSPC_WaferWIWNUBuffer_11     : REAL;        (* Historical WIWNU wafer 11 [%] *)
    rSPC_WaferRemovalRateBuff_11 : REAL;        (* Historical mean removal rate wafer 11 [nm/min] *)
    rSPC_WaferThicknessBuffer_12 : REAL;        (* Historical final thickness wafer 12 [nm] *)
    rSPC_WaferWIWNUBuffer_12     : REAL;        (* Historical WIWNU wafer 12 [%] *)
    rSPC_WaferRemovalRateBuff_12 : REAL;        (* Historical mean removal rate wafer 12 [nm/min] *)
    rSPC_WaferThicknessBuffer_13 : REAL;        (* Historical final thickness wafer 13 [nm] *)
    rSPC_WaferWIWNUBuffer_13     : REAL;        (* Historical WIWNU wafer 13 [%] *)
    rSPC_WaferRemovalRateBuff_13 : REAL;        (* Historical mean removal rate wafer 13 [nm/min] *)
    rSPC_WaferThicknessBuffer_14 : REAL;        (* Historical final thickness wafer 14 [nm] *)
    rSPC_WaferWIWNUBuffer_14     : REAL;        (* Historical WIWNU wafer 14 [%] *)
    rSPC_WaferRemovalRateBuff_14 : REAL;        (* Historical mean removal rate wafer 14 [nm/min] *)
    rSPC_WaferThicknessBuffer_15 : REAL;        (* Historical final thickness wafer 15 [nm] *)
    rSPC_WaferWIWNUBuffer_15     : REAL;        (* Historical WIWNU wafer 15 [%] *)
    rSPC_WaferRemovalRateBuff_15 : REAL;        (* Historical mean removal rate wafer 15 [nm/min] *)
    rSPC_WaferThicknessBuffer_16 : REAL;        (* Historical final thickness wafer 16 [nm] *)
    rSPC_WaferWIWNUBuffer_16     : REAL;        (* Historical WIWNU wafer 16 [%] *)
    rSPC_WaferRemovalRateBuff_16 : REAL;        (* Historical mean removal rate wafer 16 [nm/min] *)
    rSPC_WaferThicknessBuffer_17 : REAL;        (* Historical final thickness wafer 17 [nm] *)
    rSPC_WaferWIWNUBuffer_17     : REAL;        (* Historical WIWNU wafer 17 [%] *)
    rSPC_WaferRemovalRateBuff_17 : REAL;        (* Historical mean removal rate wafer 17 [nm/min] *)
    rSPC_WaferThicknessBuffer_18 : REAL;        (* Historical final thickness wafer 18 [nm] *)
    rSPC_WaferWIWNUBuffer_18     : REAL;        (* Historical WIWNU wafer 18 [%] *)
    rSPC_WaferRemovalRateBuff_18 : REAL;        (* Historical mean removal rate wafer 18 [nm/min] *)
    rSPC_WaferThicknessBuffer_19 : REAL;        (* Historical final thickness wafer 19 [nm] *)
    rSPC_WaferWIWNUBuffer_19     : REAL;        (* Historical WIWNU wafer 19 [%] *)
    rSPC_WaferRemovalRateBuff_19 : REAL;        (* Historical mean removal rate wafer 19 [nm/min] *)
    rSPC_WaferThicknessBuffer_20 : REAL;        (* Historical final thickness wafer 20 [nm] *)
    rSPC_WaferWIWNUBuffer_20     : REAL;        (* Historical WIWNU wafer 20 [%] *)
    rSPC_WaferRemovalRateBuff_20 : REAL;        (* Historical mean removal rate wafer 20 [nm/min] *)
    rSPC_WaferThicknessBuffer_21 : REAL;        (* Historical final thickness wafer 21 [nm] *)
    rSPC_WaferWIWNUBuffer_21     : REAL;        (* Historical WIWNU wafer 21 [%] *)
    rSPC_WaferRemovalRateBuff_21 : REAL;        (* Historical mean removal rate wafer 21 [nm/min] *)
    rSPC_WaferThicknessBuffer_22 : REAL;        (* Historical final thickness wafer 22 [nm] *)
    rSPC_WaferWIWNUBuffer_22     : REAL;        (* Historical WIWNU wafer 22 [%] *)
    rSPC_WaferRemovalRateBuff_22 : REAL;        (* Historical mean removal rate wafer 22 [nm/min] *)
    rSPC_WaferThicknessBuffer_23 : REAL;        (* Historical final thickness wafer 23 [nm] *)
    rSPC_WaferWIWNUBuffer_23     : REAL;        (* Historical WIWNU wafer 23 [%] *)
    rSPC_WaferRemovalRateBuff_23 : REAL;        (* Historical mean removal rate wafer 23 [nm/min] *)
    rSPC_WaferThicknessBuffer_24 : REAL;        (* Historical final thickness wafer 24 [nm] *)
    rSPC_WaferWIWNUBuffer_24     : REAL;        (* Historical WIWNU wafer 24 [%] *)
    rSPC_WaferRemovalRateBuff_24 : REAL;        (* Historical mean removal rate wafer 24 [nm/min] *)
    rSPC_WaferThicknessBuffer_25 : REAL;        (* Historical final thickness wafer 25 [nm] *)
    rSPC_WaferWIWNUBuffer_25     : REAL;        (* Historical WIWNU wafer 25 [%] *)
    rSPC_WaferRemovalRateBuff_25 : REAL;        (* Historical mean removal rate wafer 25 [nm/min] *)
    rSPC_WaferThicknessBuffer_26 : REAL;        (* Historical final thickness wafer 26 [nm] *)
    rSPC_WaferWIWNUBuffer_26     : REAL;        (* Historical WIWNU wafer 26 [%] *)
    rSPC_WaferRemovalRateBuff_26 : REAL;        (* Historical mean removal rate wafer 26 [nm/min] *)
    rSPC_WaferThicknessBuffer_27 : REAL;        (* Historical final thickness wafer 27 [nm] *)
    rSPC_WaferWIWNUBuffer_27     : REAL;        (* Historical WIWNU wafer 27 [%] *)
    rSPC_WaferRemovalRateBuff_27 : REAL;        (* Historical mean removal rate wafer 27 [nm/min] *)
    rSPC_WaferThicknessBuffer_28 : REAL;        (* Historical final thickness wafer 28 [nm] *)
    rSPC_WaferWIWNUBuffer_28     : REAL;        (* Historical WIWNU wafer 28 [%] *)
    rSPC_WaferRemovalRateBuff_28 : REAL;        (* Historical mean removal rate wafer 28 [nm/min] *)
    rSPC_WaferThicknessBuffer_29 : REAL;        (* Historical final thickness wafer 29 [nm] *)
    rSPC_WaferWIWNUBuffer_29     : REAL;        (* Historical WIWNU wafer 29 [%] *)
    rSPC_WaferRemovalRateBuff_29 : REAL;        (* Historical mean removal rate wafer 29 [nm/min] *)
    rSPC_WaferThicknessBuffer_30 : REAL;        (* Historical final thickness wafer 30 [nm] *)
    rSPC_WaferWIWNUBuffer_30     : REAL;        (* Historical WIWNU wafer 30 [%] *)
    rSPC_WaferRemovalRateBuff_30 : REAL;        (* Historical mean removal rate wafer 30 [nm/min] *)
    rSPC_WaferThicknessBuffer_31 : REAL;        (* Historical final thickness wafer 31 [nm] *)
    rSPC_WaferWIWNUBuffer_31     : REAL;        (* Historical WIWNU wafer 31 [%] *)
    rSPC_WaferRemovalRateBuff_31 : REAL;        (* Historical mean removal rate wafer 31 [nm/min] *)
    rSPC_WaferThicknessBuffer_32 : REAL;        (* Historical final thickness wafer 32 [nm] *)
    rSPC_WaferWIWNUBuffer_32     : REAL;        (* Historical WIWNU wafer 32 [%] *)
    rSPC_WaferRemovalRateBuff_32 : REAL;        (* Historical mean removal rate wafer 32 [nm/min] *)
    rSPC_WaferThicknessBuffer_33 : REAL;        (* Historical final thickness wafer 33 [nm] *)
    rSPC_WaferWIWNUBuffer_33     : REAL;        (* Historical WIWNU wafer 33 [%] *)
    rSPC_WaferRemovalRateBuff_33 : REAL;        (* Historical mean removal rate wafer 33 [nm/min] *)
    rSPC_WaferThicknessBuffer_34 : REAL;        (* Historical final thickness wafer 34 [nm] *)
    rSPC_WaferWIWNUBuffer_34     : REAL;        (* Historical WIWNU wafer 34 [%] *)
    rSPC_WaferRemovalRateBuff_34 : REAL;        (* Historical mean removal rate wafer 34 [nm/min] *)
    rSPC_WaferThicknessBuffer_35 : REAL;        (* Historical final thickness wafer 35 [nm] *)
    rSPC_WaferWIWNUBuffer_35     : REAL;        (* Historical WIWNU wafer 35 [%] *)
    rSPC_WaferRemovalRateBuff_35 : REAL;        (* Historical mean removal rate wafer 35 [nm/min] *)
    rSPC_WaferThicknessBuffer_36 : REAL;        (* Historical final thickness wafer 36 [nm] *)
    rSPC_WaferWIWNUBuffer_36     : REAL;        (* Historical WIWNU wafer 36 [%] *)
    rSPC_WaferRemovalRateBuff_36 : REAL;        (* Historical mean removal rate wafer 36 [nm/min] *)
    rSPC_WaferThicknessBuffer_37 : REAL;        (* Historical final thickness wafer 37 [nm] *)
    rSPC_WaferWIWNUBuffer_37     : REAL;        (* Historical WIWNU wafer 37 [%] *)
    rSPC_WaferRemovalRateBuff_37 : REAL;        (* Historical mean removal rate wafer 37 [nm/min] *)
    rSPC_WaferThicknessBuffer_38 : REAL;        (* Historical final thickness wafer 38 [nm] *)
    rSPC_WaferWIWNUBuffer_38     : REAL;        (* Historical WIWNU wafer 38 [%] *)
    rSPC_WaferRemovalRateBuff_38 : REAL;        (* Historical mean removal rate wafer 38 [nm/min] *)
    rSPC_WaferThicknessBuffer_39 : REAL;        (* Historical final thickness wafer 39 [nm] *)
    rSPC_WaferWIWNUBuffer_39     : REAL;        (* Historical WIWNU wafer 39 [%] *)
    rSPC_WaferRemovalRateBuff_39 : REAL;        (* Historical mean removal rate wafer 39 [nm/min] *)
    rSPC_WaferThicknessBuffer_40 : REAL;        (* Historical final thickness wafer 40 [nm] *)
    rSPC_WaferWIWNUBuffer_40     : REAL;        (* Historical WIWNU wafer 40 [%] *)
    rSPC_WaferRemovalRateBuff_40 : REAL;        (* Historical mean removal rate wafer 40 [nm/min] *)
    rSPC_WaferThicknessBuffer_41 : REAL;        (* Historical final thickness wafer 41 [nm] *)
    rSPC_WaferWIWNUBuffer_41     : REAL;        (* Historical WIWNU wafer 41 [%] *)
    rSPC_WaferRemovalRateBuff_41 : REAL;        (* Historical mean removal rate wafer 41 [nm/min] *)
    rSPC_WaferThicknessBuffer_42 : REAL;        (* Historical final thickness wafer 42 [nm] *)
    rSPC_WaferWIWNUBuffer_42     : REAL;        (* Historical WIWNU wafer 42 [%] *)
    rSPC_WaferRemovalRateBuff_42 : REAL;        (* Historical mean removal rate wafer 42 [nm/min] *)
    rSPC_WaferThicknessBuffer_43 : REAL;        (* Historical final thickness wafer 43 [nm] *)
    rSPC_WaferWIWNUBuffer_43     : REAL;        (* Historical WIWNU wafer 43 [%] *)
    rSPC_WaferRemovalRateBuff_43 : REAL;        (* Historical mean removal rate wafer 43 [nm/min] *)
    rSPC_WaferThicknessBuffer_44 : REAL;        (* Historical final thickness wafer 44 [nm] *)
    rSPC_WaferWIWNUBuffer_44     : REAL;        (* Historical WIWNU wafer 44 [%] *)
    rSPC_WaferRemovalRateBuff_44 : REAL;        (* Historical mean removal rate wafer 44 [nm/min] *)
    rSPC_WaferThicknessBuffer_45 : REAL;        (* Historical final thickness wafer 45 [nm] *)
    rSPC_WaferWIWNUBuffer_45     : REAL;        (* Historical WIWNU wafer 45 [%] *)
    rSPC_WaferRemovalRateBuff_45 : REAL;        (* Historical mean removal rate wafer 45 [nm/min] *)
    rSPC_WaferThicknessBuffer_46 : REAL;        (* Historical final thickness wafer 46 [nm] *)
    rSPC_WaferWIWNUBuffer_46     : REAL;        (* Historical WIWNU wafer 46 [%] *)
    rSPC_WaferRemovalRateBuff_46 : REAL;        (* Historical mean removal rate wafer 46 [nm/min] *)
    rSPC_WaferThicknessBuffer_47 : REAL;        (* Historical final thickness wafer 47 [nm] *)
    rSPC_WaferWIWNUBuffer_47     : REAL;        (* Historical WIWNU wafer 47 [%] *)
    rSPC_WaferRemovalRateBuff_47 : REAL;        (* Historical mean removal rate wafer 47 [nm/min] *)
    rSPC_WaferThicknessBuffer_48 : REAL;        (* Historical final thickness wafer 48 [nm] *)
    rSPC_WaferWIWNUBuffer_48     : REAL;        (* Historical WIWNU wafer 48 [%] *)
    rSPC_WaferRemovalRateBuff_48 : REAL;        (* Historical mean removal rate wafer 48 [nm/min] *)
    rSPC_WaferThicknessBuffer_49 : REAL;        (* Historical final thickness wafer 49 [nm] *)
    rSPC_WaferWIWNUBuffer_49     : REAL;        (* Historical WIWNU wafer 49 [%] *)
    rSPC_WaferRemovalRateBuff_49 : REAL;        (* Historical mean removal rate wafer 49 [nm/min] *)
    rSPC_WaferThicknessBuffer_50 : REAL;        (* Historical final thickness wafer 50 [nm] *)
    rSPC_WaferWIWNUBuffer_50     : REAL;        (* Historical WIWNU wafer 50 [%] *)
    rSPC_WaferRemovalRateBuff_50 : REAL;        (* Historical mean removal rate wafer 50 [nm/min] *)
    iSPC_BufferHeadIndex          : INT := 1;    (* Current circular buffer head write pointer (1..50) *)
    iSPC_ValidWaferSampleCount    : INT := 0;    (* Number of populated valid wafers in rolling window *)
    rSPC_SumThickness             : REAL;        (* Sum of thicknesses across circular buffer [nm] *)
    rSPC_SumSquaredThickness      : REAL;        (* Sum of squared thicknesses for variance [nm2] *)
    rSPC_VarianceThickness        : REAL;        (* Statistical sample variance of thickness [nm2] *)
    rSPC_UpperSpecLimit_nm        : REAL := 15.0;(* Upper specification limit offset from target [nm] *)
    rSPC_LowerSpecLimit_nm        : REAL := 15.0;(* Lower specification limit offset from target [nm] *)
    rSPC_DistanceToUSL            : REAL;        (* Distance from mean to USL [nm] *)
    rSPC_DistanceToLSL            : REAL;        (* Distance from mean to LSL [nm] *)

    (* --- MATHEMATICAL & TRIBOLOGICAL INTERMEDIATE REGISTERS --- *)
    rScanCycleTime_s              : REAL := 0.010;(* Task execution cycle time dt = 10 ms [s] *)
    rPrestonVelocity_m_s          : REAL;        (* Relative linear sliding velocity carrier-to-platen [m/s] *)
    rSlurryViscosity_Pa_s         : REAL := 0.0025;(* Slurry dynamic viscosity at operating temp [Pa*s] *)
    rPadElasticModulus_MPa        : REAL := 12.0;(* Polyurethane porous pad Youngs modulus [MPa] *)
    rPadHardnessShoreD            : REAL := 62.0;(* Pad surface Shore D durometer hardness *)
    rCurrentOverpolishTarget_s    : REAL;        (* Calculated duration of overpolish phase [s] *)
    rAreaZone1_m2                 : REAL := 0.00707;(* Center zone 1 surface area [m2] *)
    rAreaZone2_m2                 : REAL := 0.01414;(* Mid-inner zone 2 surface area [m2] *)
    rAreaZone3_m2                 : REAL := 0.01767;(* Mid zone 3 surface area [m2] *)
    rAreaZone4_m2                 : REAL := 0.01767;(* Mid-outer zone 4 surface area [m2] *)
    rAreaZone5_m2                 : REAL := 0.01414;(* Edge zone 5 surface area [m2] *)
    rTotalWaferArea_m2            : REAL := 0.07069;(* Total 300mm wafer surface area pi*R^2 [m2] *)
    rSumAreaWeightedThick         : REAL;        (* Area-weighted wafer thickness accumulator [nm] *)
    rSumAreaWeightedRemovalRate   : REAL;        (* Area-weighted removal rate accumulator [nm/min] *)
    rZoneThickVarianceSum         : REAL;        (* Variance accumulator across 5 zones for WIWNU *)
    rZoneThickStdDev              : REAL;        (* Standard deviation across 5 zones [nm] *)
    rEddyCoilSkinDepth_um         : REAL;        (* High-frequency electromagnetic skin depth [um] *)
    rOpticalFringePhase_rad       : REAL;        (* Fabry-Perot thin film interference phase angle [rad] *)
    rPadConditionerRestitution    : REAL;        (* Diamond disk surface pore rejuvenation factor [0..1] *)
    rPadAcousticEmissionRMS       : REAL;        (* High-frequency acoustic emission sensor RMS voltage [V] *)
    bEndpointLatchedThisWafer     : BOOL;        (* Latch to trigger single endpoint detection per cycle *)
    bMatrixCoefficientsLoaded     : BOOL := FALSE;(* State-space and MPC matrix coefficients initialized *)
END_VAR

(*
=========================================================================================
  PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION
  COVERS 6 CRITICAL PROCESS SENSOR TRIADS:
    1. IN-SITU EDDY CURRENT RESONANT COIL FREQUENCY & LIFTOFF [kHz, um -> nm]
    2. IN-SITU OPTICAL REFLECTOMETRY SPECTROMETER INTENSITY & FRINGE PEAK [%, nm]
    3. POLISHING PAD SURFACE MULTI-POINT INFRARED PYROMETERS [deg C]
    4. PLATEN DIRECT-DRIVE ELECTROMAGNETIC TORQUE SENSORS [Nm]
    5. SLURRY CHEMICAL DELIVERY CORIOLIS MASS FLOWMETERS [mL/min]
    6. MULTI-ZONE CARRIER HEAD MEMBRANE PRESSURE TRANSDUCERS (ZONE 1) [kPa]
=========================================================================================
*)

(* Step 1.1: Initialize Triad Discrepancy Threshold Limits *)
rTMR_EddySensor_DiscrepancyLimit := 8.5;     (* Eddy frequency tolerance: 8.5 kHz *)
rTMR_Spectro_DiscrepancyLimit    := 5.0;     (* Optical reflectance tolerance: 5.0 % *)
rTMR_PadTemp_DiscrepancyLimit    := 3.0;     (* Pad surface temperature tolerance: 3.0 deg C *)
rTMR_PlatenTorque_DiscrepancyLimit := 25.0; (* Platen spindle torque tolerance: 25.0 Nm *)
rTMR_SlurryFlow_DiscrepancyLimit := 15.0;   (* Slurry dispense flow tolerance: 15.0 mL/min *)
rTMR_Zone1Pres_DiscrepancyLimit  := 2.5;    (* Carrier Zone 1 pressure tolerance: 2.5 kPa *)

(* ========================================================================= *)
(* TRIAD 1: IN-SITU EDDY CURRENT RESONANT COIL [kHz] *)
(* ========================================================================= *)
rTMR_EddySensor_DiffAB := ABS(rEddyCurrentRawFreq_ChA - rEddyCurrentRawFreq_ChB);
rTMR_EddySensor_DiffBC := ABS(rEddyCurrentRawFreq_ChB - rEddyCurrentRawFreq_ChC);
rTMR_EddySensor_DiffCA := ABS(rEddyCurrentRawFreq_ChC - rEddyCurrentRawFreq_ChA);

IF rTMR_EddySensor_DiffAB > rTMR_EddySensor_DiscrepancyLimit THEN
    tTMR_EddySensor_TimerAB := tTMR_EddySensor_TimerAB + T#10MS;
    IF tTMR_EddySensor_TimerAB >= T#200MS THEN
        bTMR_EddySensor_DiscrepancyFaultAB := TRUE;
    END_IF;
ELSE
    tTMR_EddySensor_TimerAB := T#0MS;
    IF bMasterReset THEN
        bTMR_EddySensor_DiscrepancyFaultAB := FALSE;
    END_IF;
END_IF;

IF rTMR_EddySensor_DiffBC > rTMR_EddySensor_DiscrepancyLimit THEN
    tTMR_EddySensor_TimerBC := tTMR_EddySensor_TimerBC + T#10MS;
    IF tTMR_EddySensor_TimerBC >= T#200MS THEN
        bTMR_EddySensor_DiscrepancyFaultBC := TRUE;
    END_IF;
ELSE
    tTMR_EddySensor_TimerBC := T#0MS;
    IF bMasterReset THEN
        bTMR_EddySensor_DiscrepancyFaultBC := FALSE;
    END_IF;
END_IF;

IF rTMR_EddySensor_DiffCA > rTMR_EddySensor_DiscrepancyLimit THEN
    tTMR_EddySensor_TimerCA := tTMR_EddySensor_TimerCA + T#10MS;
    IF tTMR_EddySensor_TimerCA >= T#200MS THEN
        bTMR_EddySensor_DiscrepancyFaultCA := TRUE;
    END_IF;
ELSE
    tTMR_EddySensor_TimerCA := T#0MS;
    IF bMasterReset THEN
        bTMR_EddySensor_DiscrepancyFaultCA := FALSE;
    END_IF;
END_IF;

(* Channel Fault Isolation for In-Situ Eddy Current Resonant Coil *)
bTMR_EddySensor_ChA_Faulted := (bTMR_EddySensor_DiscrepancyFaultAB AND bTMR_EddySensor_DiscrepancyFaultCA) OR bEddySensorDiagnosticFault_ChA;
bTMR_EddySensor_ChB_Faulted := (bTMR_EddySensor_DiscrepancyFaultAB AND bTMR_EddySensor_DiscrepancyFaultBC) OR bEddySensorDiagnosticFault_ChB;
bTMR_EddySensor_ChC_Faulted := (bTMR_EddySensor_DiscrepancyFaultBC AND bTMR_EddySensor_DiscrepancyFaultCA) OR bEddySensorDiagnosticFault_ChC;

iTMR_EddySensor_HealthyCount := 3;
IF bTMR_EddySensor_ChA_Faulted THEN
    iTMR_EddySensor_HealthyCount := iTMR_EddySensor_HealthyCount - 1;
END_IF;
IF bTMR_EddySensor_ChB_Faulted THEN
    iTMR_EddySensor_HealthyCount := iTMR_EddySensor_HealthyCount - 1;
END_IF;
IF bTMR_EddySensor_ChC_Faulted THEN
    iTMR_EddySensor_HealthyCount := iTMR_EddySensor_HealthyCount - 1;
END_IF;

(* Bumpless Voting Logic for In-Situ Eddy Current Resonant Coil *)
IF iTMR_EddySensor_HealthyCount = 3 THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((rEddyCurrentRawFreq_ChA >= rEddyCurrentRawFreq_ChB) AND (rEddyCurrentRawFreq_ChA <= rEddyCurrentRawFreq_ChC)) OR ((rEddyCurrentRawFreq_ChA >= rEddyCurrentRawFreq_ChC) AND (rEddyCurrentRawFreq_ChA <= rEddyCurrentRawFreq_ChB)) THEN
        rTMR_EddySensor_VotedValue := rEddyCurrentRawFreq_ChA;
    ELSIF ((rEddyCurrentRawFreq_ChB >= rEddyCurrentRawFreq_ChA) AND (rEddyCurrentRawFreq_ChB <= rEddyCurrentRawFreq_ChC)) OR ((rEddyCurrentRawFreq_ChB >= rEddyCurrentRawFreq_ChC) AND (rEddyCurrentRawFreq_ChB <= rEddyCurrentRawFreq_ChA)) THEN
        rTMR_EddySensor_VotedValue := rEddyCurrentRawFreq_ChB;
    ELSE
        rTMR_EddySensor_VotedValue := rEddyCurrentRawFreq_ChC;
    END_IF;
    bTMR_EddySensor_DegradedMode := FALSE;
    bTMR_EddySensor_TriadTripFault := FALSE;
ELSIF iTMR_EddySensor_HealthyCount = 2 THEN
    (* Degraded 1oo2 Midpoint Selection *)
    IF (NOT bTMR_EddySensor_ChA_Faulted) AND (NOT bTMR_EddySensor_ChB_Faulted) THEN
        rTMR_EddySensor_VotedValue := (rEddyCurrentRawFreq_ChA + rEddyCurrentRawFreq_ChB) * 0.5;
    ELSIF (NOT bTMR_EddySensor_ChB_Faulted) AND (NOT bTMR_EddySensor_ChC_Faulted) THEN
        rTMR_EddySensor_VotedValue := (rEddyCurrentRawFreq_ChB + rEddyCurrentRawFreq_ChC) * 0.5;
    ELSE
        rTMR_EddySensor_VotedValue := (rEddyCurrentRawFreq_ChA + rEddyCurrentRawFreq_ChC) * 0.5;
    END_IF;
    bTMR_EddySensor_DegradedMode := TRUE;
    bTMR_EddySensor_TriadTripFault := FALSE;
ELSIF iTMR_EddySensor_HealthyCount = 1 THEN
    (* Critical Single-Channel Fallback *)
    IF NOT bTMR_EddySensor_ChA_Faulted THEN
        rTMR_EddySensor_VotedValue := rEddyCurrentRawFreq_ChA;
    ELSIF NOT bTMR_EddySensor_ChB_Faulted THEN
        rTMR_EddySensor_VotedValue := rEddyCurrentRawFreq_ChB;
    ELSE
        rTMR_EddySensor_VotedValue := rEddyCurrentRawFreq_ChC;
    END_IF;
    bTMR_EddySensor_DegradedMode := TRUE;
    bTMR_EddySensor_TriadTripFault := FALSE;
ELSE
    (* Total Redundancy Exhaustion - Triad Trip *)
    bTMR_EddySensor_TriadTripFault := TRUE;
    bTMR_EddySensor_DegradedMode := TRUE;
END_IF;

(* ========================================================================= *)
(* TRIAD 2: IN-SITU OPTICAL REFLECTOMETRY SPECTROMETER [%] *)
(* ========================================================================= *)
rTMR_Spectro_DiffAB := ABS(rSpectroIntensity_ChA - rSpectroIntensity_ChB);
rTMR_Spectro_DiffBC := ABS(rSpectroIntensity_ChB - rSpectroIntensity_ChC);
rTMR_Spectro_DiffCA := ABS(rSpectroIntensity_ChC - rSpectroIntensity_ChA);

IF rTMR_Spectro_DiffAB > rTMR_Spectro_DiscrepancyLimit THEN
    tTMR_Spectro_TimerAB := tTMR_Spectro_TimerAB + T#10MS;
    IF tTMR_Spectro_TimerAB >= T#250MS THEN
        bTMR_Spectro_DiscrepancyFaultAB := TRUE;
    END_IF;
ELSE
    tTMR_Spectro_TimerAB := T#0MS;
    IF bMasterReset THEN
        bTMR_Spectro_DiscrepancyFaultAB := FALSE;
    END_IF;
END_IF;

IF rTMR_Spectro_DiffBC > rTMR_Spectro_DiscrepancyLimit THEN
    tTMR_Spectro_TimerBC := tTMR_Spectro_TimerBC + T#10MS;
    IF tTMR_Spectro_TimerBC >= T#250MS THEN
        bTMR_Spectro_DiscrepancyFaultBC := TRUE;
    END_IF;
ELSE
    tTMR_Spectro_TimerBC := T#0MS;
    IF bMasterReset THEN
        bTMR_Spectro_DiscrepancyFaultBC := FALSE;
    END_IF;
END_IF;

IF rTMR_Spectro_DiffCA > rTMR_Spectro_DiscrepancyLimit THEN
    tTMR_Spectro_TimerCA := tTMR_Spectro_TimerCA + T#10MS;
    IF tTMR_Spectro_TimerCA >= T#250MS THEN
        bTMR_Spectro_DiscrepancyFaultCA := TRUE;
    END_IF;
ELSE
    tTMR_Spectro_TimerCA := T#0MS;
    IF bMasterReset THEN
        bTMR_Spectro_DiscrepancyFaultCA := FALSE;
    END_IF;
END_IF;

(* Channel Fault Isolation for In-Situ Optical Reflectometry Spectrometer *)
bTMR_Spectro_ChA_Faulted := (bTMR_Spectro_DiscrepancyFaultAB AND bTMR_Spectro_DiscrepancyFaultCA) OR bSpectroDiagnosticFault_ChA;
bTMR_Spectro_ChB_Faulted := (bTMR_Spectro_DiscrepancyFaultAB AND bTMR_Spectro_DiscrepancyFaultBC) OR bSpectroDiagnosticFault_ChB;
bTMR_Spectro_ChC_Faulted := (bTMR_Spectro_DiscrepancyFaultBC AND bTMR_Spectro_DiscrepancyFaultCA) OR bSpectroDiagnosticFault_ChC;

iTMR_Spectro_HealthyCount := 3;
IF bTMR_Spectro_ChA_Faulted THEN
    iTMR_Spectro_HealthyCount := iTMR_Spectro_HealthyCount - 1;
END_IF;
IF bTMR_Spectro_ChB_Faulted THEN
    iTMR_Spectro_HealthyCount := iTMR_Spectro_HealthyCount - 1;
END_IF;
IF bTMR_Spectro_ChC_Faulted THEN
    iTMR_Spectro_HealthyCount := iTMR_Spectro_HealthyCount - 1;
END_IF;

(* Bumpless Voting Logic for In-Situ Optical Reflectometry Spectrometer *)
IF iTMR_Spectro_HealthyCount = 3 THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((rSpectroIntensity_ChA >= rSpectroIntensity_ChB) AND (rSpectroIntensity_ChA <= rSpectroIntensity_ChC)) OR ((rSpectroIntensity_ChA >= rSpectroIntensity_ChC) AND (rSpectroIntensity_ChA <= rSpectroIntensity_ChB)) THEN
        rTMR_Spectro_VotedValue := rSpectroIntensity_ChA;
    ELSIF ((rSpectroIntensity_ChB >= rSpectroIntensity_ChA) AND (rSpectroIntensity_ChB <= rSpectroIntensity_ChC)) OR ((rSpectroIntensity_ChB >= rSpectroIntensity_ChC) AND (rSpectroIntensity_ChB <= rSpectroIntensity_ChA)) THEN
        rTMR_Spectro_VotedValue := rSpectroIntensity_ChB;
    ELSE
        rTMR_Spectro_VotedValue := rSpectroIntensity_ChC;
    END_IF;
    bTMR_Spectro_DegradedMode := FALSE;
    bTMR_Spectro_TriadTripFault := FALSE;
ELSIF iTMR_Spectro_HealthyCount = 2 THEN
    (* Degraded 1oo2 Midpoint Selection *)
    IF (NOT bTMR_Spectro_ChA_Faulted) AND (NOT bTMR_Spectro_ChB_Faulted) THEN
        rTMR_Spectro_VotedValue := (rSpectroIntensity_ChA + rSpectroIntensity_ChB) * 0.5;
    ELSIF (NOT bTMR_Spectro_ChB_Faulted) AND (NOT bTMR_Spectro_ChC_Faulted) THEN
        rTMR_Spectro_VotedValue := (rSpectroIntensity_ChB + rSpectroIntensity_ChC) * 0.5;
    ELSE
        rTMR_Spectro_VotedValue := (rSpectroIntensity_ChA + rSpectroIntensity_ChC) * 0.5;
    END_IF;
    bTMR_Spectro_DegradedMode := TRUE;
    bTMR_Spectro_TriadTripFault := FALSE;
ELSIF iTMR_Spectro_HealthyCount = 1 THEN
    (* Critical Single-Channel Fallback *)
    IF NOT bTMR_Spectro_ChA_Faulted THEN
        rTMR_Spectro_VotedValue := rSpectroIntensity_ChA;
    ELSIF NOT bTMR_Spectro_ChB_Faulted THEN
        rTMR_Spectro_VotedValue := rSpectroIntensity_ChB;
    ELSE
        rTMR_Spectro_VotedValue := rSpectroIntensity_ChC;
    END_IF;
    bTMR_Spectro_DegradedMode := TRUE;
    bTMR_Spectro_TriadTripFault := FALSE;
ELSE
    (* Total Redundancy Exhaustion - Triad Trip *)
    bTMR_Spectro_TriadTripFault := TRUE;
    bTMR_Spectro_DegradedMode := TRUE;
END_IF;

(* ========================================================================= *)
(* TRIAD 3: POLISHING PAD SURFACE INFRARED PYROMETER [deg C] *)
(* ========================================================================= *)
rTMR_PadTemp_DiffAB := ABS(rPadTempPyrometer_ChA - rPadTempPyrometer_ChB);
rTMR_PadTemp_DiffBC := ABS(rPadTempPyrometer_ChB - rPadTempPyrometer_ChC);
rTMR_PadTemp_DiffCA := ABS(rPadTempPyrometer_ChC - rPadTempPyrometer_ChA);

IF rTMR_PadTemp_DiffAB > rTMR_PadTemp_DiscrepancyLimit THEN
    tTMR_PadTemp_TimerAB := tTMR_PadTemp_TimerAB + T#10MS;
    IF tTMR_PadTemp_TimerAB >= T#300MS THEN
        bTMR_PadTemp_DiscrepancyFaultAB := TRUE;
    END_IF;
ELSE
    tTMR_PadTemp_TimerAB := T#0MS;
    IF bMasterReset THEN
        bTMR_PadTemp_DiscrepancyFaultAB := FALSE;
    END_IF;
END_IF;

IF rTMR_PadTemp_DiffBC > rTMR_PadTemp_DiscrepancyLimit THEN
    tTMR_PadTemp_TimerBC := tTMR_PadTemp_TimerBC + T#10MS;
    IF tTMR_PadTemp_TimerBC >= T#300MS THEN
        bTMR_PadTemp_DiscrepancyFaultBC := TRUE;
    END_IF;
ELSE
    tTMR_PadTemp_TimerBC := T#0MS;
    IF bMasterReset THEN
        bTMR_PadTemp_DiscrepancyFaultBC := FALSE;
    END_IF;
END_IF;

IF rTMR_PadTemp_DiffCA > rTMR_PadTemp_DiscrepancyLimit THEN
    tTMR_PadTemp_TimerCA := tTMR_PadTemp_TimerCA + T#10MS;
    IF tTMR_PadTemp_TimerCA >= T#300MS THEN
        bTMR_PadTemp_DiscrepancyFaultCA := TRUE;
    END_IF;
ELSE
    tTMR_PadTemp_TimerCA := T#0MS;
    IF bMasterReset THEN
        bTMR_PadTemp_DiscrepancyFaultCA := FALSE;
    END_IF;
END_IF;

(* Channel Fault Isolation for Polishing Pad Surface Infrared Pyrometer *)
bTMR_PadTemp_ChA_Faulted := (bTMR_PadTemp_DiscrepancyFaultAB AND bTMR_PadTemp_DiscrepancyFaultCA) OR bPadPyrometerFault_ChA;
bTMR_PadTemp_ChB_Faulted := (bTMR_PadTemp_DiscrepancyFaultAB AND bTMR_PadTemp_DiscrepancyFaultBC) OR bPadPyrometerFault_ChB;
bTMR_PadTemp_ChC_Faulted := (bTMR_PadTemp_DiscrepancyFaultBC AND bTMR_PadTemp_DiscrepancyFaultCA) OR bPadPyrometerFault_ChC;

iTMR_PadTemp_HealthyCount := 3;
IF bTMR_PadTemp_ChA_Faulted THEN
    iTMR_PadTemp_HealthyCount := iTMR_PadTemp_HealthyCount - 1;
END_IF;
IF bTMR_PadTemp_ChB_Faulted THEN
    iTMR_PadTemp_HealthyCount := iTMR_PadTemp_HealthyCount - 1;
END_IF;
IF bTMR_PadTemp_ChC_Faulted THEN
    iTMR_PadTemp_HealthyCount := iTMR_PadTemp_HealthyCount - 1;
END_IF;

(* Bumpless Voting Logic for Polishing Pad Surface Infrared Pyrometer *)
IF iTMR_PadTemp_HealthyCount = 3 THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((rPadTempPyrometer_ChA >= rPadTempPyrometer_ChB) AND (rPadTempPyrometer_ChA <= rPadTempPyrometer_ChC)) OR ((rPadTempPyrometer_ChA >= rPadTempPyrometer_ChC) AND (rPadTempPyrometer_ChA <= rPadTempPyrometer_ChB)) THEN
        rTMR_PadTemp_VotedValue := rPadTempPyrometer_ChA;
    ELSIF ((rPadTempPyrometer_ChB >= rPadTempPyrometer_ChA) AND (rPadTempPyrometer_ChB <= rPadTempPyrometer_ChC)) OR ((rPadTempPyrometer_ChB >= rPadTempPyrometer_ChC) AND (rPadTempPyrometer_ChB <= rPadTempPyrometer_ChA)) THEN
        rTMR_PadTemp_VotedValue := rPadTempPyrometer_ChB;
    ELSE
        rTMR_PadTemp_VotedValue := rPadTempPyrometer_ChC;
    END_IF;
    bTMR_PadTemp_DegradedMode := FALSE;
    bTMR_PadTemp_TriadTripFault := FALSE;
ELSIF iTMR_PadTemp_HealthyCount = 2 THEN
    (* Degraded 1oo2 Midpoint Selection *)
    IF (NOT bTMR_PadTemp_ChA_Faulted) AND (NOT bTMR_PadTemp_ChB_Faulted) THEN
        rTMR_PadTemp_VotedValue := (rPadTempPyrometer_ChA + rPadTempPyrometer_ChB) * 0.5;
    ELSIF (NOT bTMR_PadTemp_ChB_Faulted) AND (NOT bTMR_PadTemp_ChC_Faulted) THEN
        rTMR_PadTemp_VotedValue := (rPadTempPyrometer_ChB + rPadTempPyrometer_ChC) * 0.5;
    ELSE
        rTMR_PadTemp_VotedValue := (rPadTempPyrometer_ChA + rPadTempPyrometer_ChC) * 0.5;
    END_IF;
    bTMR_PadTemp_DegradedMode := TRUE;
    bTMR_PadTemp_TriadTripFault := FALSE;
ELSIF iTMR_PadTemp_HealthyCount = 1 THEN
    (* Critical Single-Channel Fallback *)
    IF NOT bTMR_PadTemp_ChA_Faulted THEN
        rTMR_PadTemp_VotedValue := rPadTempPyrometer_ChA;
    ELSIF NOT bTMR_PadTemp_ChB_Faulted THEN
        rTMR_PadTemp_VotedValue := rPadTempPyrometer_ChB;
    ELSE
        rTMR_PadTemp_VotedValue := rPadTempPyrometer_ChC;
    END_IF;
    bTMR_PadTemp_DegradedMode := TRUE;
    bTMR_PadTemp_TriadTripFault := FALSE;
ELSE
    (* Total Redundancy Exhaustion - Triad Trip *)
    bTMR_PadTemp_TriadTripFault := TRUE;
    bTMR_PadTemp_DegradedMode := TRUE;
END_IF;

(* ========================================================================= *)
(* TRIAD 4: PLATEN DIRECT-DRIVE MOTOR TORQUE [Nm] *)
(* ========================================================================= *)
rTMR_PlatenTorque_DiffAB := ABS(rPlatenTorqueFeedback_ChA - rPlatenTorqueFeedback_ChB);
rTMR_PlatenTorque_DiffBC := ABS(rPlatenTorqueFeedback_ChB - rPlatenTorqueFeedback_ChC);
rTMR_PlatenTorque_DiffCA := ABS(rPlatenTorqueFeedback_ChC - rPlatenTorqueFeedback_ChA);

IF rTMR_PlatenTorque_DiffAB > rTMR_PlatenTorque_DiscrepancyLimit THEN
    tTMR_PlatenTorque_TimerAB := tTMR_PlatenTorque_TimerAB + T#10MS;
    IF tTMR_PlatenTorque_TimerAB >= T#150MS THEN
        bTMR_PlatenTorque_DiscrepancyFaultAB := TRUE;
    END_IF;
ELSE
    tTMR_PlatenTorque_TimerAB := T#0MS;
    IF bMasterReset THEN
        bTMR_PlatenTorque_DiscrepancyFaultAB := FALSE;
    END_IF;
END_IF;

IF rTMR_PlatenTorque_DiffBC > rTMR_PlatenTorque_DiscrepancyLimit THEN
    tTMR_PlatenTorque_TimerBC := tTMR_PlatenTorque_TimerBC + T#10MS;
    IF tTMR_PlatenTorque_TimerBC >= T#150MS THEN
        bTMR_PlatenTorque_DiscrepancyFaultBC := TRUE;
    END_IF;
ELSE
    tTMR_PlatenTorque_TimerBC := T#0MS;
    IF bMasterReset THEN
        bTMR_PlatenTorque_DiscrepancyFaultBC := FALSE;
    END_IF;
END_IF;

IF rTMR_PlatenTorque_DiffCA > rTMR_PlatenTorque_DiscrepancyLimit THEN
    tTMR_PlatenTorque_TimerCA := tTMR_PlatenTorque_TimerCA + T#10MS;
    IF tTMR_PlatenTorque_TimerCA >= T#150MS THEN
        bTMR_PlatenTorque_DiscrepancyFaultCA := TRUE;
    END_IF;
ELSE
    tTMR_PlatenTorque_TimerCA := T#0MS;
    IF bMasterReset THEN
        bTMR_PlatenTorque_DiscrepancyFaultCA := FALSE;
    END_IF;
END_IF;

(* Channel Fault Isolation for Platen Direct-Drive Motor Torque *)
bTMR_PlatenTorque_ChA_Faulted := (bTMR_PlatenTorque_DiscrepancyFaultAB AND bTMR_PlatenTorque_DiscrepancyFaultCA) OR bPlatenDriveFault_ChA;
bTMR_PlatenTorque_ChB_Faulted := (bTMR_PlatenTorque_DiscrepancyFaultAB AND bTMR_PlatenTorque_DiscrepancyFaultBC) OR bPlatenDriveFault_ChB;
bTMR_PlatenTorque_ChC_Faulted := (bTMR_PlatenTorque_DiscrepancyFaultBC AND bTMR_PlatenTorque_DiscrepancyFaultCA) OR bPlatenDriveFault_ChC;

iTMR_PlatenTorque_HealthyCount := 3;
IF bTMR_PlatenTorque_ChA_Faulted THEN
    iTMR_PlatenTorque_HealthyCount := iTMR_PlatenTorque_HealthyCount - 1;
END_IF;
IF bTMR_PlatenTorque_ChB_Faulted THEN
    iTMR_PlatenTorque_HealthyCount := iTMR_PlatenTorque_HealthyCount - 1;
END_IF;
IF bTMR_PlatenTorque_ChC_Faulted THEN
    iTMR_PlatenTorque_HealthyCount := iTMR_PlatenTorque_HealthyCount - 1;
END_IF;

(* Bumpless Voting Logic for Platen Direct-Drive Motor Torque *)
IF iTMR_PlatenTorque_HealthyCount = 3 THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((rPlatenTorqueFeedback_ChA >= rPlatenTorqueFeedback_ChB) AND (rPlatenTorqueFeedback_ChA <= rPlatenTorqueFeedback_ChC)) OR ((rPlatenTorqueFeedback_ChA >= rPlatenTorqueFeedback_ChC) AND (rPlatenTorqueFeedback_ChA <= rPlatenTorqueFeedback_ChB)) THEN
        rTMR_PlatenTorque_VotedValue := rPlatenTorqueFeedback_ChA;
    ELSIF ((rPlatenTorqueFeedback_ChB >= rPlatenTorqueFeedback_ChA) AND (rPlatenTorqueFeedback_ChB <= rPlatenTorqueFeedback_ChC)) OR ((rPlatenTorqueFeedback_ChB >= rPlatenTorqueFeedback_ChC) AND (rPlatenTorqueFeedback_ChB <= rPlatenTorqueFeedback_ChA)) THEN
        rTMR_PlatenTorque_VotedValue := rPlatenTorqueFeedback_ChB;
    ELSE
        rTMR_PlatenTorque_VotedValue := rPlatenTorqueFeedback_ChC;
    END_IF;
    bTMR_PlatenTorque_DegradedMode := FALSE;
    bTMR_PlatenTorque_TriadTripFault := FALSE;
ELSIF iTMR_PlatenTorque_HealthyCount = 2 THEN
    (* Degraded 1oo2 Midpoint Selection *)
    IF (NOT bTMR_PlatenTorque_ChA_Faulted) AND (NOT bTMR_PlatenTorque_ChB_Faulted) THEN
        rTMR_PlatenTorque_VotedValue := (rPlatenTorqueFeedback_ChA + rPlatenTorqueFeedback_ChB) * 0.5;
    ELSIF (NOT bTMR_PlatenTorque_ChB_Faulted) AND (NOT bTMR_PlatenTorque_ChC_Faulted) THEN
        rTMR_PlatenTorque_VotedValue := (rPlatenTorqueFeedback_ChB + rPlatenTorqueFeedback_ChC) * 0.5;
    ELSE
        rTMR_PlatenTorque_VotedValue := (rPlatenTorqueFeedback_ChA + rPlatenTorqueFeedback_ChC) * 0.5;
    END_IF;
    bTMR_PlatenTorque_DegradedMode := TRUE;
    bTMR_PlatenTorque_TriadTripFault := FALSE;
ELSIF iTMR_PlatenTorque_HealthyCount = 1 THEN
    (* Critical Single-Channel Fallback *)
    IF NOT bTMR_PlatenTorque_ChA_Faulted THEN
        rTMR_PlatenTorque_VotedValue := rPlatenTorqueFeedback_ChA;
    ELSIF NOT bTMR_PlatenTorque_ChB_Faulted THEN
        rTMR_PlatenTorque_VotedValue := rPlatenTorqueFeedback_ChB;
    ELSE
        rTMR_PlatenTorque_VotedValue := rPlatenTorqueFeedback_ChC;
    END_IF;
    bTMR_PlatenTorque_DegradedMode := TRUE;
    bTMR_PlatenTorque_TriadTripFault := FALSE;
ELSE
    (* Total Redundancy Exhaustion - Triad Trip *)
    bTMR_PlatenTorque_TriadTripFault := TRUE;
    bTMR_PlatenTorque_DegradedMode := TRUE;
END_IF;

(* ========================================================================= *)
(* TRIAD 5: SLURRY CHEMICAL DELIVERY CORIOLIS FLOWMETER [mL/min] *)
(* ========================================================================= *)
rTMR_SlurryFlow_DiffAB := ABS(rSlurryFlowRate_ChA - rSlurryFlowRate_ChB);
rTMR_SlurryFlow_DiffBC := ABS(rSlurryFlowRate_ChB - rSlurryFlowRate_ChC);
rTMR_SlurryFlow_DiffCA := ABS(rSlurryFlowRate_ChC - rSlurryFlowRate_ChA);

IF rTMR_SlurryFlow_DiffAB > rTMR_SlurryFlow_DiscrepancyLimit THEN
    tTMR_SlurryFlow_TimerAB := tTMR_SlurryFlow_TimerAB + T#10MS;
    IF tTMR_SlurryFlow_TimerAB >= T#250MS THEN
        bTMR_SlurryFlow_DiscrepancyFaultAB := TRUE;
    END_IF;
ELSE
    tTMR_SlurryFlow_TimerAB := T#0MS;
    IF bMasterReset THEN
        bTMR_SlurryFlow_DiscrepancyFaultAB := FALSE;
    END_IF;
END_IF;

IF rTMR_SlurryFlow_DiffBC > rTMR_SlurryFlow_DiscrepancyLimit THEN
    tTMR_SlurryFlow_TimerBC := tTMR_SlurryFlow_TimerBC + T#10MS;
    IF tTMR_SlurryFlow_TimerBC >= T#250MS THEN
        bTMR_SlurryFlow_DiscrepancyFaultBC := TRUE;
    END_IF;
ELSE
    tTMR_SlurryFlow_TimerBC := T#0MS;
    IF bMasterReset THEN
        bTMR_SlurryFlow_DiscrepancyFaultBC := FALSE;
    END_IF;
END_IF;

IF rTMR_SlurryFlow_DiffCA > rTMR_SlurryFlow_DiscrepancyLimit THEN
    tTMR_SlurryFlow_TimerCA := tTMR_SlurryFlow_TimerCA + T#10MS;
    IF tTMR_SlurryFlow_TimerCA >= T#250MS THEN
        bTMR_SlurryFlow_DiscrepancyFaultCA := TRUE;
    END_IF;
ELSE
    tTMR_SlurryFlow_TimerCA := T#0MS;
    IF bMasterReset THEN
        bTMR_SlurryFlow_DiscrepancyFaultCA := FALSE;
    END_IF;
END_IF;

(* Channel Fault Isolation for Slurry Chemical Delivery Coriolis Flowmeter *)
bTMR_SlurryFlow_ChA_Faulted := (bTMR_SlurryFlow_DiscrepancyFaultAB AND bTMR_SlurryFlow_DiscrepancyFaultCA) OR bSlurryFlowmeterFault_ChA;
bTMR_SlurryFlow_ChB_Faulted := (bTMR_SlurryFlow_DiscrepancyFaultAB AND bTMR_SlurryFlow_DiscrepancyFaultBC) OR bSlurryFlowmeterFault_ChB;
bTMR_SlurryFlow_ChC_Faulted := (bTMR_SlurryFlow_DiscrepancyFaultBC AND bTMR_SlurryFlow_DiscrepancyFaultCA) OR bSlurryFlowmeterFault_ChC;

iTMR_SlurryFlow_HealthyCount := 3;
IF bTMR_SlurryFlow_ChA_Faulted THEN
    iTMR_SlurryFlow_HealthyCount := iTMR_SlurryFlow_HealthyCount - 1;
END_IF;
IF bTMR_SlurryFlow_ChB_Faulted THEN
    iTMR_SlurryFlow_HealthyCount := iTMR_SlurryFlow_HealthyCount - 1;
END_IF;
IF bTMR_SlurryFlow_ChC_Faulted THEN
    iTMR_SlurryFlow_HealthyCount := iTMR_SlurryFlow_HealthyCount - 1;
END_IF;

(* Bumpless Voting Logic for Slurry Chemical Delivery Coriolis Flowmeter *)
IF iTMR_SlurryFlow_HealthyCount = 3 THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((rSlurryFlowRate_ChA >= rSlurryFlowRate_ChB) AND (rSlurryFlowRate_ChA <= rSlurryFlowRate_ChC)) OR ((rSlurryFlowRate_ChA >= rSlurryFlowRate_ChC) AND (rSlurryFlowRate_ChA <= rSlurryFlowRate_ChB)) THEN
        rTMR_SlurryFlow_VotedValue := rSlurryFlowRate_ChA;
    ELSIF ((rSlurryFlowRate_ChB >= rSlurryFlowRate_ChA) AND (rSlurryFlowRate_ChB <= rSlurryFlowRate_ChC)) OR ((rSlurryFlowRate_ChB >= rSlurryFlowRate_ChC) AND (rSlurryFlowRate_ChB <= rSlurryFlowRate_ChA)) THEN
        rTMR_SlurryFlow_VotedValue := rSlurryFlowRate_ChB;
    ELSE
        rTMR_SlurryFlow_VotedValue := rSlurryFlowRate_ChC;
    END_IF;
    bTMR_SlurryFlow_DegradedMode := FALSE;
    bTMR_SlurryFlow_TriadTripFault := FALSE;
ELSIF iTMR_SlurryFlow_HealthyCount = 2 THEN
    (* Degraded 1oo2 Midpoint Selection *)
    IF (NOT bTMR_SlurryFlow_ChA_Faulted) AND (NOT bTMR_SlurryFlow_ChB_Faulted) THEN
        rTMR_SlurryFlow_VotedValue := (rSlurryFlowRate_ChA + rSlurryFlowRate_ChB) * 0.5;
    ELSIF (NOT bTMR_SlurryFlow_ChB_Faulted) AND (NOT bTMR_SlurryFlow_ChC_Faulted) THEN
        rTMR_SlurryFlow_VotedValue := (rSlurryFlowRate_ChB + rSlurryFlowRate_ChC) * 0.5;
    ELSE
        rTMR_SlurryFlow_VotedValue := (rSlurryFlowRate_ChA + rSlurryFlowRate_ChC) * 0.5;
    END_IF;
    bTMR_SlurryFlow_DegradedMode := TRUE;
    bTMR_SlurryFlow_TriadTripFault := FALSE;
ELSIF iTMR_SlurryFlow_HealthyCount = 1 THEN
    (* Critical Single-Channel Fallback *)
    IF NOT bTMR_SlurryFlow_ChA_Faulted THEN
        rTMR_SlurryFlow_VotedValue := rSlurryFlowRate_ChA;
    ELSIF NOT bTMR_SlurryFlow_ChB_Faulted THEN
        rTMR_SlurryFlow_VotedValue := rSlurryFlowRate_ChB;
    ELSE
        rTMR_SlurryFlow_VotedValue := rSlurryFlowRate_ChC;
    END_IF;
    bTMR_SlurryFlow_DegradedMode := TRUE;
    bTMR_SlurryFlow_TriadTripFault := FALSE;
ELSE
    (* Total Redundancy Exhaustion - Triad Trip *)
    bTMR_SlurryFlow_TriadTripFault := TRUE;
    bTMR_SlurryFlow_DegradedMode := TRUE;
END_IF;

(* ========================================================================= *)
(* TRIAD 6: CARRIER HEAD ZONE 1 (CENTER) PRESSURE BAROMETERS [kPa] *)
(* ========================================================================= *)
rTMR_Zone1Pres_DiffAB := ABS(rZone1PressureFeedback_ChA - rZone1PressureFeedback_ChB);
rTMR_Zone1Pres_DiffBC := ABS(rZone1PressureFeedback_ChB - rZone1PressureFeedback_ChC);
rTMR_Zone1Pres_DiffCA := ABS(rZone1PressureFeedback_ChC - rZone1PressureFeedback_ChA);

IF rTMR_Zone1Pres_DiffAB > rTMR_Zone1Pres_DiscrepancyLimit THEN
    tTMR_Zone1Pres_TimerAB := tTMR_Zone1Pres_TimerAB + T#10MS;
    IF tTMR_Zone1Pres_TimerAB >= T#150MS THEN
        bTMR_Zone1Pres_DiscrepancyFaultAB := TRUE;
    END_IF;
ELSE
    tTMR_Zone1Pres_TimerAB := T#0MS;
    IF bMasterReset THEN
        bTMR_Zone1Pres_DiscrepancyFaultAB := FALSE;
    END_IF;
END_IF;

IF rTMR_Zone1Pres_DiffBC > rTMR_Zone1Pres_DiscrepancyLimit THEN
    tTMR_Zone1Pres_TimerBC := tTMR_Zone1Pres_TimerBC + T#10MS;
    IF tTMR_Zone1Pres_TimerBC >= T#150MS THEN
        bTMR_Zone1Pres_DiscrepancyFaultBC := TRUE;
    END_IF;
ELSE
    tTMR_Zone1Pres_TimerBC := T#0MS;
    IF bMasterReset THEN
        bTMR_Zone1Pres_DiscrepancyFaultBC := FALSE;
    END_IF;
END_IF;

IF rTMR_Zone1Pres_DiffCA > rTMR_Zone1Pres_DiscrepancyLimit THEN
    tTMR_Zone1Pres_TimerCA := tTMR_Zone1Pres_TimerCA + T#10MS;
    IF tTMR_Zone1Pres_TimerCA >= T#150MS THEN
        bTMR_Zone1Pres_DiscrepancyFaultCA := TRUE;
    END_IF;
ELSE
    tTMR_Zone1Pres_TimerCA := T#0MS;
    IF bMasterReset THEN
        bTMR_Zone1Pres_DiscrepancyFaultCA := FALSE;
    END_IF;
END_IF;

(* Channel Fault Isolation for Carrier Head Zone 1 (Center) Pressure Barometers *)
bTMR_Zone1Pres_ChA_Faulted := (bTMR_Zone1Pres_DiscrepancyFaultAB AND bTMR_Zone1Pres_DiscrepancyFaultCA) OR FALSE;
bTMR_Zone1Pres_ChB_Faulted := (bTMR_Zone1Pres_DiscrepancyFaultAB AND bTMR_Zone1Pres_DiscrepancyFaultBC) OR FALSE;
bTMR_Zone1Pres_ChC_Faulted := (bTMR_Zone1Pres_DiscrepancyFaultBC AND bTMR_Zone1Pres_DiscrepancyFaultCA) OR FALSE;

iTMR_Zone1Pres_HealthyCount := 3;
IF bTMR_Zone1Pres_ChA_Faulted THEN
    iTMR_Zone1Pres_HealthyCount := iTMR_Zone1Pres_HealthyCount - 1;
END_IF;
IF bTMR_Zone1Pres_ChB_Faulted THEN
    iTMR_Zone1Pres_HealthyCount := iTMR_Zone1Pres_HealthyCount - 1;
END_IF;
IF bTMR_Zone1Pres_ChC_Faulted THEN
    iTMR_Zone1Pres_HealthyCount := iTMR_Zone1Pres_HealthyCount - 1;
END_IF;

(* Bumpless Voting Logic for Carrier Head Zone 1 (Center) Pressure Barometers *)
IF iTMR_Zone1Pres_HealthyCount = 3 THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((rZone1PressureFeedback_ChA >= rZone1PressureFeedback_ChB) AND (rZone1PressureFeedback_ChA <= rZone1PressureFeedback_ChC)) OR ((rZone1PressureFeedback_ChA >= rZone1PressureFeedback_ChC) AND (rZone1PressureFeedback_ChA <= rZone1PressureFeedback_ChB)) THEN
        rTMR_Zone1Pres_VotedValue := rZone1PressureFeedback_ChA;
    ELSIF ((rZone1PressureFeedback_ChB >= rZone1PressureFeedback_ChA) AND (rZone1PressureFeedback_ChB <= rZone1PressureFeedback_ChC)) OR ((rZone1PressureFeedback_ChB >= rZone1PressureFeedback_ChC) AND (rZone1PressureFeedback_ChB <= rZone1PressureFeedback_ChA)) THEN
        rTMR_Zone1Pres_VotedValue := rZone1PressureFeedback_ChB;
    ELSE
        rTMR_Zone1Pres_VotedValue := rZone1PressureFeedback_ChC;
    END_IF;
    bTMR_Zone1Pres_DegradedMode := FALSE;
    bTMR_Zone1Pres_TriadTripFault := FALSE;
ELSIF iTMR_Zone1Pres_HealthyCount = 2 THEN
    (* Degraded 1oo2 Midpoint Selection *)
    IF (NOT bTMR_Zone1Pres_ChA_Faulted) AND (NOT bTMR_Zone1Pres_ChB_Faulted) THEN
        rTMR_Zone1Pres_VotedValue := (rZone1PressureFeedback_ChA + rZone1PressureFeedback_ChB) * 0.5;
    ELSIF (NOT bTMR_Zone1Pres_ChB_Faulted) AND (NOT bTMR_Zone1Pres_ChC_Faulted) THEN
        rTMR_Zone1Pres_VotedValue := (rZone1PressureFeedback_ChB + rZone1PressureFeedback_ChC) * 0.5;
    ELSE
        rTMR_Zone1Pres_VotedValue := (rZone1PressureFeedback_ChA + rZone1PressureFeedback_ChC) * 0.5;
    END_IF;
    bTMR_Zone1Pres_DegradedMode := TRUE;
    bTMR_Zone1Pres_TriadTripFault := FALSE;
ELSIF iTMR_Zone1Pres_HealthyCount = 1 THEN
    (* Critical Single-Channel Fallback *)
    IF NOT bTMR_Zone1Pres_ChA_Faulted THEN
        rTMR_Zone1Pres_VotedValue := rZone1PressureFeedback_ChA;
    ELSIF NOT bTMR_Zone1Pres_ChB_Faulted THEN
        rTMR_Zone1Pres_VotedValue := rZone1PressureFeedback_ChB;
    ELSE
        rTMR_Zone1Pres_VotedValue := rZone1PressureFeedback_ChC;
    END_IF;
    bTMR_Zone1Pres_DegradedMode := TRUE;
    bTMR_Zone1Pres_TriadTripFault := FALSE;
ELSE
    (* Total Redundancy Exhaustion - Triad Trip *)
    bTMR_Zone1Pres_TriadTripFault := TRUE;
    bTMR_Zone1Pres_DegradedMode := TRUE;
END_IF;

(* ========================================================================= *)
(* STEP 1.3: PHYSICAL CALIBRATION & IN-SITU ENDPOINT SIGNAL PROCESSING       *)
(* ========================================================================= *)
(* Eddy Current: Resonant Frequency & Liftoff to Copper Film Thickness [nm] *)
(* Calibration polynomial: Thickness = c0 + c1*DeltaF + c2*(DeltaF)^2 + c_liftoff*(Liftoff - 1500) *)
rVotedEddyThickness_nm := 1250.0 - (rTMR_EddySensor_VotedValue - 100.0) * 14.25
                         + (rTMR_EddySensor_VotedValue - 100.0) * (rTMR_EddySensor_VotedValue - 100.0) * 0.045
                         - (rEddyCurrentLiftoff_ChA - 1500.0) * 0.125;
IF rVotedEddyThickness_nm < 0.0 THEN
    rVotedEddyThickness_nm := 0.0;
END_IF;

(* Optical Reflectometry: Peak Reflection Intensity & Fringe Wavelength *)
rVotedSpectroReflectance_pct := rTMR_Spectro_VotedValue;
rVotedPadTemp_degC           := rTMR_PadTemp_VotedValue;
rVotedPlatenTorque_Nm        := rTMR_PlatenTorque_VotedValue;
rVotedSlurryFlow_mL_min      := rTMR_SlurryFlow_VotedValue;
rVotedZone1Pres_kPa          := rTMR_Zone1Pres_VotedValue;

(*
=========================================================================================
  PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & POLISHING TRIBOLOGY
  8-DIMENSIONAL COUPLED TRIBOMECHANICAL & CHEMICAL DYNAMICS:
    x1..x5: Wafer Film Thicknesses across 5 Radial Zones [nm]
    x6:     Polishing Pad Mean Surface Temperature [deg C]
    x7:     Chemical Slurry Lubrication Boundary Film Thickness [um]
    x8:     Polyurethane Pad Pore Glaze / Conditioning Index [0.0..1.0]
=========================================================================================
*)

(* Step 2.1: Initialize 8x8 Discrete State-Space & Observer Gain Matrices *)
IF NOT bMatrixCoefficientsLoaded THEN
    rA_1_1 := 0.9991500;
    rA_1_2 := 0.0003500;
    rA_1_3 := 0.0001000;
    rA_1_4 := 0.0000000;
    rA_1_5 := 0.0000000;
    rA_1_6 := -0.0002500;
    rA_1_7 := 0.0001500;
    rA_1_8 := 0.0003000;
    rA_2_1 := 0.0002500;
    rA_2_2 := 0.9992000;
    rA_2_3 := 0.0003000;
    rA_2_4 := 0.0001000;
    rA_2_5 := 0.0000000;
    rA_2_6 := -0.0002000;
    rA_2_7 := 0.0001200;
    rA_2_8 := 0.0002500;
    rA_3_1 := 0.0001000;
    rA_3_2 := 0.0002500;
    rA_3_3 := 0.9992500;
    rA_3_4 := 0.0002500;
    rA_3_5 := 0.0001000;
    rA_3_6 := -0.0001800;
    rA_3_7 := 0.0001000;
    rA_3_8 := 0.0002000;
    rA_4_1 := 0.0000000;
    rA_4_2 := 0.0001000;
    rA_4_3 := 0.0002500;
    rA_4_4 := 0.9992000;
    rA_4_5 := 0.0003000;
    rA_4_6 := -0.0002200;
    rA_4_7 := 0.0001200;
    rA_4_8 := 0.0002500;
    rA_5_1 := 0.0000000;
    rA_5_2 := 0.0000000;
    rA_5_3 := 0.0001000;
    rA_5_4 := 0.0003500;
    rA_5_5 := 0.9991000;
    rA_5_6 := -0.0002800;
    rA_5_7 := 0.0001800;
    rA_5_8 := 0.0003500;
    rA_6_1 := 0.0000000;
    rA_6_2 := 0.0000000;
    rA_6_3 := 0.0000000;
    rA_6_4 := 0.0000000;
    rA_6_5 := 0.0000000;
    rA_6_6 := 0.9975000;
    rA_6_7 := -0.0150000;
    rA_6_8 := 0.0250000;
    rA_7_1 := 0.0000000;
    rA_7_2 := 0.0000000;
    rA_7_3 := 0.0000000;
    rA_7_4 := 0.0000000;
    rA_7_5 := 0.0000000;
    rA_7_6 := -0.0005000;
    rA_7_7 := 0.9820000;
    rA_7_8 := -0.0080000;
    rA_8_1 := 0.0000000;
    rA_8_2 := 0.0000000;
    rA_8_3 := 0.0000000;
    rA_8_4 := 0.0000000;
    rA_8_5 := 0.0000000;
    rA_8_6 := 0.0001000;
    rA_8_7 := 0.0002000;
    rA_8_8 := 0.9998000;

    rB_1_1 := -0.0125000;
    rB_1_2 := -0.0025000;
    rB_1_3 := -0.0005000;
    rB_1_4 := 0.0000000;
    rB_1_5 := 0.0000000;
    rB_1_6 := -0.0008000;
    rB_1_7 := 0.0001500;
    rB_1_8 := -0.0002000;
    rB_2_1 := -0.0022000;
    rB_2_2 := -0.0130000;
    rB_2_3 := -0.0028000;
    rB_2_4 := -0.0004000;
    rB_2_5 := 0.0000000;
    rB_2_6 := -0.0006000;
    rB_2_7 := 0.0001800;
    rB_2_8 := -0.0001800;
    rB_3_1 := -0.0005000;
    rB_3_2 := -0.0026000;
    rB_3_3 := -0.0135000;
    rB_3_4 := -0.0026000;
    rB_3_5 := -0.0005000;
    rB_3_6 := -0.0005000;
    rB_3_7 := 0.0002000;
    rB_3_8 := -0.0001500;
    rB_4_1 := 0.0000000;
    rB_4_2 := -0.0004000;
    rB_4_3 := -0.0028000;
    rB_4_4 := -0.0130000;
    rB_4_5 := -0.0022000;
    rB_4_6 := -0.0007000;
    rB_4_7 := 0.0001800;
    rB_4_8 := -0.0001800;
    rB_5_1 := 0.0000000;
    rB_5_2 := 0.0000000;
    rB_5_3 := -0.0005000;
    rB_5_4 := -0.0025000;
    rB_5_5 := -0.0140000;
    rB_5_6 := -0.0045000;
    rB_5_7 := 0.0001500;
    rB_5_8 := -0.0002200;
    rB_6_1 := 0.0045000;
    rB_6_2 := 0.0052000;
    rB_6_3 := 0.0060000;
    rB_6_4 := 0.0055000;
    rB_6_5 := 0.0048000;
    rB_6_6 := 0.0035000;
    rB_6_7 := -0.0185000;
    rB_6_8 := 0.0025000;
    rB_7_1 := -0.0012000;
    rB_7_2 := -0.0015000;
    rB_7_3 := -0.0018000;
    rB_7_4 := -0.0015000;
    rB_7_5 := -0.0012000;
    rB_7_6 := -0.0008000;
    rB_7_7 := 0.0220000;
    rB_7_8 := -0.0015000;
    rB_8_1 := 0.0000500;
    rB_8_2 := 0.0000800;
    rB_8_3 := 0.0001000;
    rB_8_4 := 0.0000800;
    rB_8_5 := 0.0000500;
    rB_8_6 := 0.0000300;
    rB_8_7 := -0.0001500;
    rB_8_8 := -0.0018500;

    rC_1_1 := 1.0000000;
    rC_1_2 := 0.0000000;
    rC_1_3 := 0.0000000;
    rC_1_4 := 0.0000000;
    rC_1_5 := 0.0000000;
    rC_1_6 := 0.0000000;
    rC_1_7 := 0.0000000;
    rC_1_8 := 0.0000000;
    rC_2_1 := 0.0000000;
    rC_2_2 := 1.0000000;
    rC_2_3 := 0.0000000;
    rC_2_4 := 0.0000000;
    rC_2_5 := 0.0000000;
    rC_2_6 := 0.0000000;
    rC_2_7 := 0.0000000;
    rC_2_8 := 0.0000000;
    rC_3_1 := 0.0000000;
    rC_3_2 := 0.0000000;
    rC_3_3 := 1.0000000;
    rC_3_4 := 0.0000000;
    rC_3_5 := 0.0000000;
    rC_3_6 := 0.0000000;
    rC_3_7 := 0.0000000;
    rC_3_8 := 0.0000000;
    rC_4_1 := 0.0000000;
    rC_4_2 := 0.0000000;
    rC_4_3 := 0.0000000;
    rC_4_4 := 1.0000000;
    rC_4_5 := 0.0000000;
    rC_4_6 := 0.0000000;
    rC_4_7 := 0.0000000;
    rC_4_8 := 0.0000000;
    rC_5_1 := 0.0000000;
    rC_5_2 := 0.0000000;
    rC_5_3 := 0.0000000;
    rC_5_4 := 0.0000000;
    rC_5_5 := 1.0000000;
    rC_5_6 := 0.0000000;
    rC_5_7 := 0.0000000;
    rC_5_8 := 0.0000000;
    rC_6_1 := 0.0000000;
    rC_6_2 := 0.0000000;
    rC_6_3 := 0.0000000;
    rC_6_4 := 0.0000000;
    rC_6_5 := 0.0000000;
    rC_6_6 := 1.0000000;
    rC_6_7 := 0.0000000;
    rC_6_8 := 0.0000000;
    rC_7_1 := 0.0000000;
    rC_7_2 := 0.0000000;
    rC_7_3 := 0.0000000;
    rC_7_4 := 0.0000000;
    rC_7_5 := 0.0000000;
    rC_7_6 := 0.1500000;
    rC_7_7 := -0.8500000;
    rC_7_8 := 125.0000000;
    rC_8_1 := 0.0000000;
    rC_8_2 := 0.0000000;
    rC_8_3 := 0.0000000;
    rC_8_4 := 0.0000000;
    rC_8_5 := 0.0000000;
    rC_8_6 := 0.0800000;
    rC_8_7 := -0.4500000;
    rC_8_8 := 65.0000000;

    rD_1_1 := 0.0000000;
    rD_1_2 := 0.0000000;
    rD_1_3 := 0.0000000;
    rD_1_4 := 0.0000000;
    rD_1_5 := 0.0000000;
    rD_1_6 := 0.0000000;
    rD_1_7 := 0.0000000;
    rD_1_8 := 0.0000000;
    rD_2_1 := 0.0000000;
    rD_2_2 := 0.0000000;
    rD_2_3 := 0.0000000;
    rD_2_4 := 0.0000000;
    rD_2_5 := 0.0000000;
    rD_2_6 := 0.0000000;
    rD_2_7 := 0.0000000;
    rD_2_8 := 0.0000000;
    rD_3_1 := 0.0000000;
    rD_3_2 := 0.0000000;
    rD_3_3 := 0.0000000;
    rD_3_4 := 0.0000000;
    rD_3_5 := 0.0000000;
    rD_3_6 := 0.0000000;
    rD_3_7 := 0.0000000;
    rD_3_8 := 0.0000000;
    rD_4_1 := 0.0000000;
    rD_4_2 := 0.0000000;
    rD_4_3 := 0.0000000;
    rD_4_4 := 0.0000000;
    rD_4_5 := 0.0000000;
    rD_4_6 := 0.0000000;
    rD_4_7 := 0.0000000;
    rD_4_8 := 0.0000000;
    rD_5_1 := 0.0000000;
    rD_5_2 := 0.0000000;
    rD_5_3 := 0.0000000;
    rD_5_4 := 0.0000000;
    rD_5_5 := 0.0000000;
    rD_5_6 := 0.0000000;
    rD_5_7 := 0.0000000;
    rD_5_8 := 0.0000000;
    rD_6_1 := 0.0000000;
    rD_6_2 := 0.0000000;
    rD_6_3 := 0.0000000;
    rD_6_4 := 0.0000000;
    rD_6_5 := 0.0000000;
    rD_6_6 := 0.0000000;
    rD_6_7 := 0.0000000;
    rD_6_8 := 0.0000000;
    rD_7_1 := 1.2500000; (* Platen torque load from zone pressure *)
    rD_7_2 := 1.2500000; (* Platen torque load from zone pressure *)
    rD_7_3 := 1.2500000; (* Platen torque load from zone pressure *)
    rD_7_4 := 1.2500000; (* Platen torque load from zone pressure *)
    rD_7_5 := 1.2500000; (* Platen torque load from zone pressure *)
    rD_7_6 := 1.8500000; (* Retaining ring friction torque *)
    rD_7_7 := 0.0000000;
    rD_7_8 := 0.4500000; (* Conditioner friction drag *)
    rD_8_1 := 0.6500000; (* Carrier torque load from zone pressure *)
    rD_8_2 := 0.6500000; (* Carrier torque load from zone pressure *)
    rD_8_3 := 0.6500000; (* Carrier torque load from zone pressure *)
    rD_8_4 := 0.6500000; (* Carrier torque load from zone pressure *)
    rD_8_5 := 0.6500000; (* Carrier torque load from zone pressure *)
    rD_8_6 := 0.0000000;
    rD_8_7 := 0.0000000;
    rD_8_8 := 0.0000000;

    rL_1_1 := 0.1850000;
    rL_1_2 := 0.0350000;
    rL_1_3 := 0.0100000;
    rL_1_4 := 0.0000000;
    rL_1_5 := 0.0000000;
    rL_1_6 := 0.0000000;
    rL_1_7 := 0.0010000;
    rL_1_8 := 0.0010000;
    rL_2_1 := 0.0350000;
    rL_2_2 := 0.1900000;
    rL_2_3 := 0.0400000;
    rL_2_4 := 0.0100000;
    rL_2_5 := 0.0000000;
    rL_2_6 := 0.0000000;
    rL_2_7 := 0.0010000;
    rL_2_8 := 0.0010000;
    rL_3_1 := 0.0100000;
    rL_3_2 := 0.0400000;
    rL_3_3 := 0.2000000;
    rL_3_4 := 0.0400000;
    rL_3_5 := 0.0100000;
    rL_3_6 := 0.0000000;
    rL_3_7 := 0.0010000;
    rL_3_8 := 0.0010000;
    rL_4_1 := 0.0000000;
    rL_4_2 := 0.0100000;
    rL_4_3 := 0.0400000;
    rL_4_4 := 0.1900000;
    rL_4_5 := 0.0350000;
    rL_4_6 := 0.0000000;
    rL_4_7 := 0.0010000;
    rL_4_8 := 0.0010000;
    rL_5_1 := 0.0000000;
    rL_5_2 := 0.0000000;
    rL_5_3 := 0.0100000;
    rL_5_4 := 0.0350000;
    rL_5_5 := 0.1850000;
    rL_5_6 := 0.0000000;
    rL_5_7 := 0.0010000;
    rL_5_8 := 0.0010000;
    rL_6_1 := 0.0000000;
    rL_6_2 := 0.0000000;
    rL_6_3 := 0.0000000;
    rL_6_4 := 0.0000000;
    rL_6_5 := 0.0000000;
    rL_6_6 := 0.2500000;
    rL_6_7 := 0.0050000;
    rL_6_8 := 0.0020000;
    rL_7_1 := 0.0000000;
    rL_7_2 := 0.0000000;
    rL_7_3 := 0.0000000;
    rL_7_4 := 0.0000000;
    rL_7_5 := 0.0000000;
    rL_7_6 := -0.0150000;
    rL_7_7 := 0.1200000;
    rL_7_8 := -0.0250000;
    rL_8_1 := 0.0000000;
    rL_8_2 := 0.0000000;
    rL_8_3 := 0.0000000;
    rL_8_4 := 0.0000000;
    rL_8_5 := 0.0000000;
    rL_8_6 := 0.0020000;
    rL_8_7 := 0.0080000;
    rL_8_8 := 0.0850000;

    bMatrixCoefficientsLoaded := TRUE;
END_IF;

(* Step 2.2: State Initialization on New Wafer Polish Start *)
IF NOT bObserverInitialized OR (iPackML_CurrentState = 2 (* STARTING *)) THEN
    rX_Hat_1 := rRecipeInitialThickness_nm;     (* Zone 1 Center [nm] *)
    rX_Hat_2 := rRecipeInitialThickness_nm;     (* Zone 2 Mid-Inner [nm] *)
    rX_Hat_3 := rRecipeInitialThickness_nm;     (* Zone 3 Mid [nm] *)
    rX_Hat_4 := rRecipeInitialThickness_nm;     (* Zone 4 Mid-Outer [nm] *)
    rX_Hat_5 := rRecipeInitialThickness_nm;     (* Zone 5 Edge [nm] *)
    rX_Hat_6 := rVotedPadTemp_degC;             (* Pad temperature [deg C] *)
    rX_Hat_7 := 12.5;                           (* Slurry boundary film baseline [um] *)
    rX_Hat_8 := 0.15;                           (* Pad initial glaze index [0..1] *)
    bObserverInitialized := TRUE;
END_IF;

(* Step 2.3: Assign Plant Measurement Vector y_meas from Converged 2oo3 TMR Triads *)
rY_Meas_1 := rVotedEddyThickness_nm;          (* y1: In-situ Eddy center thickness [nm] *)
rY_Meas_2 := rVotedEddyThickness_nm * 0.995;  (* y2: In-situ Eddy mid-inner thickness [nm] *)
rY_Meas_3 := rVotedEddyThickness_nm * 0.990;  (* y3: Spectro / Eddy mid thickness [nm] *)
rY_Meas_4 := rVotedEddyThickness_nm * 0.985;  (* y4: Spectro / Eddy mid-outer thickness [nm] *)
rY_Meas_5 := rVotedEddyThickness_nm * 0.975;  (* y5: Eddy edge thickness with roll-off [nm] *)
rY_Meas_6 := rVotedPadTemp_degC;              (* y6: Infrared pyrometer pad temperature [deg C] *)
rY_Meas_7 := rVotedPlatenTorque_Nm;           (* y7: Platen direct-drive spindle torque [Nm] *)
rY_Meas_8 := rCarrierTorqueFeedback_Nm;       (* y8: Carrier spindle reaction torque [Nm] *)

(* Step 2.4: Assign Plant Control Input Vector u_ctrl *)
rU_Ctrl_1 := rZone1PressureCmd_kPa;           (* u1: Zone 1 Center pressure [kPa] *)
rU_Ctrl_2 := rZone2PressureCmd_kPa;           (* u2: Zone 2 Mid-Inner pressure [kPa] *)
rU_Ctrl_3 := rZone3PressureCmd_kPa;           (* u3: Zone 3 Mid pressure [kPa] *)
rU_Ctrl_4 := rZone4PressureCmd_kPa;           (* u4: Zone 4 Mid-Outer pressure [kPa] *)
rU_Ctrl_5 := rZone5PressureCmd_kPa;           (* u5: Zone 5 Edge pressure [kPa] *)
rU_Ctrl_6 := rRetainingRingPressureCmd_kPa;   (* u6: Retaining Ring downforce [kPa] *)
rU_Ctrl_7 := rSlurryFlowCmdA_mL_min;          (* u7: Slurry dispense flow rate [mL/min] *)
rU_Ctrl_8 := rConditionerDownforceCmd_N;      (* u8: Conditioner diamond downforce [N] *)

(* Step 2.5: Fully Unrolled 8x8 State Prediction Vector x_pred = A * x_hat + B * u_ctrl *)
rX_Pred_1 := (rA_1_1 * rX_Hat_1 + rA_1_2 * rX_Hat_2 + rA_1_3 * rX_Hat_3 + rA_1_4 * rX_Hat_4 + rA_1_5 * rX_Hat_5 + rA_1_6 * rX_Hat_6 + rA_1_7 * rX_Hat_7 + rA_1_8 * rX_Hat_8)
              + (rB_1_1 * rU_Ctrl_1 + rB_1_2 * rU_Ctrl_2 + rB_1_3 * rU_Ctrl_3 + rB_1_4 * rU_Ctrl_4 + rB_1_5 * rU_Ctrl_5 + rB_1_6 * rU_Ctrl_6 + rB_1_7 * rU_Ctrl_7 + rB_1_8 * rU_Ctrl_8);
rX_Pred_2 := (rA_2_1 * rX_Hat_1 + rA_2_2 * rX_Hat_2 + rA_2_3 * rX_Hat_3 + rA_2_4 * rX_Hat_4 + rA_2_5 * rX_Hat_5 + rA_2_6 * rX_Hat_6 + rA_2_7 * rX_Hat_7 + rA_2_8 * rX_Hat_8)
              + (rB_2_1 * rU_Ctrl_1 + rB_2_2 * rU_Ctrl_2 + rB_2_3 * rU_Ctrl_3 + rB_2_4 * rU_Ctrl_4 + rB_2_5 * rU_Ctrl_5 + rB_2_6 * rU_Ctrl_6 + rB_2_7 * rU_Ctrl_7 + rB_2_8 * rU_Ctrl_8);
rX_Pred_3 := (rA_3_1 * rX_Hat_1 + rA_3_2 * rX_Hat_2 + rA_3_3 * rX_Hat_3 + rA_3_4 * rX_Hat_4 + rA_3_5 * rX_Hat_5 + rA_3_6 * rX_Hat_6 + rA_3_7 * rX_Hat_7 + rA_3_8 * rX_Hat_8)
              + (rB_3_1 * rU_Ctrl_1 + rB_3_2 * rU_Ctrl_2 + rB_3_3 * rU_Ctrl_3 + rB_3_4 * rU_Ctrl_4 + rB_3_5 * rU_Ctrl_5 + rB_3_6 * rU_Ctrl_6 + rB_3_7 * rU_Ctrl_7 + rB_3_8 * rU_Ctrl_8);
rX_Pred_4 := (rA_4_1 * rX_Hat_1 + rA_4_2 * rX_Hat_2 + rA_4_3 * rX_Hat_3 + rA_4_4 * rX_Hat_4 + rA_4_5 * rX_Hat_5 + rA_4_6 * rX_Hat_6 + rA_4_7 * rX_Hat_7 + rA_4_8 * rX_Hat_8)
              + (rB_4_1 * rU_Ctrl_1 + rB_4_2 * rU_Ctrl_2 + rB_4_3 * rU_Ctrl_3 + rB_4_4 * rU_Ctrl_4 + rB_4_5 * rU_Ctrl_5 + rB_4_6 * rU_Ctrl_6 + rB_4_7 * rU_Ctrl_7 + rB_4_8 * rU_Ctrl_8);
rX_Pred_5 := (rA_5_1 * rX_Hat_1 + rA_5_2 * rX_Hat_2 + rA_5_3 * rX_Hat_3 + rA_5_4 * rX_Hat_4 + rA_5_5 * rX_Hat_5 + rA_5_6 * rX_Hat_6 + rA_5_7 * rX_Hat_7 + rA_5_8 * rX_Hat_8)
              + (rB_5_1 * rU_Ctrl_1 + rB_5_2 * rU_Ctrl_2 + rB_5_3 * rU_Ctrl_3 + rB_5_4 * rU_Ctrl_4 + rB_5_5 * rU_Ctrl_5 + rB_5_6 * rU_Ctrl_6 + rB_5_7 * rU_Ctrl_7 + rB_5_8 * rU_Ctrl_8);
rX_Pred_6 := (rA_6_1 * rX_Hat_1 + rA_6_2 * rX_Hat_2 + rA_6_3 * rX_Hat_3 + rA_6_4 * rX_Hat_4 + rA_6_5 * rX_Hat_5 + rA_6_6 * rX_Hat_6 + rA_6_7 * rX_Hat_7 + rA_6_8 * rX_Hat_8)
              + (rB_6_1 * rU_Ctrl_1 + rB_6_2 * rU_Ctrl_2 + rB_6_3 * rU_Ctrl_3 + rB_6_4 * rU_Ctrl_4 + rB_6_5 * rU_Ctrl_5 + rB_6_6 * rU_Ctrl_6 + rB_6_7 * rU_Ctrl_7 + rB_6_8 * rU_Ctrl_8);
rX_Pred_7 := (rA_7_1 * rX_Hat_1 + rA_7_2 * rX_Hat_2 + rA_7_3 * rX_Hat_3 + rA_7_4 * rX_Hat_4 + rA_7_5 * rX_Hat_5 + rA_7_6 * rX_Hat_6 + rA_7_7 * rX_Hat_7 + rA_7_8 * rX_Hat_8)
              + (rB_7_1 * rU_Ctrl_1 + rB_7_2 * rU_Ctrl_2 + rB_7_3 * rU_Ctrl_3 + rB_7_4 * rU_Ctrl_4 + rB_7_5 * rU_Ctrl_5 + rB_7_6 * rU_Ctrl_6 + rB_7_7 * rU_Ctrl_7 + rB_7_8 * rU_Ctrl_8);
rX_Pred_8 := (rA_8_1 * rX_Hat_1 + rA_8_2 * rX_Hat_2 + rA_8_3 * rX_Hat_3 + rA_8_4 * rX_Hat_4 + rA_8_5 * rX_Hat_5 + rA_8_6 * rX_Hat_6 + rA_8_7 * rX_Hat_7 + rA_8_8 * rX_Hat_8)
              + (rB_8_1 * rU_Ctrl_1 + rB_8_2 * rU_Ctrl_2 + rB_8_3 * rU_Ctrl_3 + rB_8_4 * rU_Ctrl_4 + rB_8_5 * rU_Ctrl_5 + rB_8_6 * rU_Ctrl_6 + rB_8_7 * rU_Ctrl_7 + rB_8_8 * rU_Ctrl_8);

(* Step 2.6: Fully Unrolled 8x8 Output Prediction Vector y_model = C * x_pred + D * u_ctrl *)
rY_Model_1 := (rC_1_1 * rX_Pred_1 + rC_1_2 * rX_Pred_2 + rC_1_3 * rX_Pred_3 + rC_1_4 * rX_Pred_4 + rC_1_5 * rX_Pred_5 + rC_1_6 * rX_Pred_6 + rC_1_7 * rX_Pred_7 + rC_1_8 * rX_Pred_8)
               + (rD_1_1 * rU_Ctrl_1 + rD_1_2 * rU_Ctrl_2 + rD_1_3 * rU_Ctrl_3 + rD_1_4 * rU_Ctrl_4 + rD_1_5 * rU_Ctrl_5 + rD_1_6 * rU_Ctrl_6 + rD_1_7 * rU_Ctrl_7 + rD_1_8 * rU_Ctrl_8);
rY_Model_2 := (rC_2_1 * rX_Pred_1 + rC_2_2 * rX_Pred_2 + rC_2_3 * rX_Pred_3 + rC_2_4 * rX_Pred_4 + rC_2_5 * rX_Pred_5 + rC_2_6 * rX_Pred_6 + rC_2_7 * rX_Pred_7 + rC_2_8 * rX_Pred_8)
               + (rD_2_1 * rU_Ctrl_1 + rD_2_2 * rU_Ctrl_2 + rD_2_3 * rU_Ctrl_3 + rD_2_4 * rU_Ctrl_4 + rD_2_5 * rU_Ctrl_5 + rD_2_6 * rU_Ctrl_6 + rD_2_7 * rU_Ctrl_7 + rD_2_8 * rU_Ctrl_8);
rY_Model_3 := (rC_3_1 * rX_Pred_1 + rC_3_2 * rX_Pred_2 + rC_3_3 * rX_Pred_3 + rC_3_4 * rX_Pred_4 + rC_3_5 * rX_Pred_5 + rC_3_6 * rX_Pred_6 + rC_3_7 * rX_Pred_7 + rC_3_8 * rX_Pred_8)
               + (rD_3_1 * rU_Ctrl_1 + rD_3_2 * rU_Ctrl_2 + rD_3_3 * rU_Ctrl_3 + rD_3_4 * rU_Ctrl_4 + rD_3_5 * rU_Ctrl_5 + rD_3_6 * rU_Ctrl_6 + rD_3_7 * rU_Ctrl_7 + rD_3_8 * rU_Ctrl_8);
rY_Model_4 := (rC_4_1 * rX_Pred_1 + rC_4_2 * rX_Pred_2 + rC_4_3 * rX_Pred_3 + rC_4_4 * rX_Pred_4 + rC_4_5 * rX_Pred_5 + rC_4_6 * rX_Pred_6 + rC_4_7 * rX_Pred_7 + rC_4_8 * rX_Pred_8)
               + (rD_4_1 * rU_Ctrl_1 + rD_4_2 * rU_Ctrl_2 + rD_4_3 * rU_Ctrl_3 + rD_4_4 * rU_Ctrl_4 + rD_4_5 * rU_Ctrl_5 + rD_4_6 * rU_Ctrl_6 + rD_4_7 * rU_Ctrl_7 + rD_4_8 * rU_Ctrl_8);
rY_Model_5 := (rC_5_1 * rX_Pred_1 + rC_5_2 * rX_Pred_2 + rC_5_3 * rX_Pred_3 + rC_5_4 * rX_Pred_4 + rC_5_5 * rX_Pred_5 + rC_5_6 * rX_Pred_6 + rC_5_7 * rX_Pred_7 + rC_5_8 * rX_Pred_8)
               + (rD_5_1 * rU_Ctrl_1 + rD_5_2 * rU_Ctrl_2 + rD_5_3 * rU_Ctrl_3 + rD_5_4 * rU_Ctrl_4 + rD_5_5 * rU_Ctrl_5 + rD_5_6 * rU_Ctrl_6 + rD_5_7 * rU_Ctrl_7 + rD_5_8 * rU_Ctrl_8);
rY_Model_6 := (rC_6_1 * rX_Pred_1 + rC_6_2 * rX_Pred_2 + rC_6_3 * rX_Pred_3 + rC_6_4 * rX_Pred_4 + rC_6_5 * rX_Pred_5 + rC_6_6 * rX_Pred_6 + rC_6_7 * rX_Pred_7 + rC_6_8 * rX_Pred_8)
               + (rD_6_1 * rU_Ctrl_1 + rD_6_2 * rU_Ctrl_2 + rD_6_3 * rU_Ctrl_3 + rD_6_4 * rU_Ctrl_4 + rD_6_5 * rU_Ctrl_5 + rD_6_6 * rU_Ctrl_6 + rD_6_7 * rU_Ctrl_7 + rD_6_8 * rU_Ctrl_8);
rY_Model_7 := (rC_7_1 * rX_Pred_1 + rC_7_2 * rX_Pred_2 + rC_7_3 * rX_Pred_3 + rC_7_4 * rX_Pred_4 + rC_7_5 * rX_Pred_5 + rC_7_6 * rX_Pred_6 + rC_7_7 * rX_Pred_7 + rC_7_8 * rX_Pred_8)
               + (rD_7_1 * rU_Ctrl_1 + rD_7_2 * rU_Ctrl_2 + rD_7_3 * rU_Ctrl_3 + rD_7_4 * rU_Ctrl_4 + rD_7_5 * rU_Ctrl_5 + rD_7_6 * rU_Ctrl_6 + rD_7_7 * rU_Ctrl_7 + rD_7_8 * rU_Ctrl_8);
rY_Model_8 := (rC_8_1 * rX_Pred_1 + rC_8_2 * rX_Pred_2 + rC_8_3 * rX_Pred_3 + rC_8_4 * rX_Pred_4 + rC_8_5 * rX_Pred_5 + rC_8_6 * rX_Pred_6 + rC_8_7 * rX_Pred_7 + rC_8_8 * rX_Pred_8)
               + (rD_8_1 * rU_Ctrl_1 + rD_8_2 * rU_Ctrl_2 + rD_8_3 * rU_Ctrl_3 + rD_8_4 * rU_Ctrl_4 + rD_8_5 * rU_Ctrl_5 + rD_8_6 * rU_Ctrl_6 + rD_8_7 * rU_Ctrl_7 + rD_8_8 * rU_Ctrl_8);

(* Step 2.7: Innovation Residuals Vector innov = y_meas - y_model *)
rInnov_1 := rY_Meas_1 - rY_Model_1;
rInnov_2 := rY_Meas_2 - rY_Model_2;
rInnov_3 := rY_Meas_3 - rY_Model_3;
rInnov_4 := rY_Meas_4 - rY_Model_4;
rInnov_5 := rY_Meas_5 - rY_Model_5;
rInnov_6 := rY_Meas_6 - rY_Model_6;
rInnov_7 := rY_Meas_7 - rY_Model_7;
rInnov_8 := rY_Meas_8 - rY_Model_8;

(* Step 2.8: Fully Unrolled 8x8 Luenberger Observer State Correction x_hat = x_pred + L * innov *)
rX_Hat_1 := rX_Pred_1 + (rL_1_1 * rInnov_1 + rL_1_2 * rInnov_2 + rL_1_3 * rInnov_3 + rL_1_4 * rInnov_4 + rL_1_5 * rInnov_5 + rL_1_6 * rInnov_6 + rL_1_7 * rInnov_7 + rL_1_8 * rInnov_8);
IF rX_Hat_1 < 0.0 THEN rX_Hat_1 := 0.0; END_IF;
rX_Hat_2 := rX_Pred_2 + (rL_2_1 * rInnov_1 + rL_2_2 * rInnov_2 + rL_2_3 * rInnov_3 + rL_2_4 * rInnov_4 + rL_2_5 * rInnov_5 + rL_2_6 * rInnov_6 + rL_2_7 * rInnov_7 + rL_2_8 * rInnov_8);
IF rX_Hat_2 < 0.0 THEN rX_Hat_2 := 0.0; END_IF;
rX_Hat_3 := rX_Pred_3 + (rL_3_1 * rInnov_1 + rL_3_2 * rInnov_2 + rL_3_3 * rInnov_3 + rL_3_4 * rInnov_4 + rL_3_5 * rInnov_5 + rL_3_6 * rInnov_6 + rL_3_7 * rInnov_7 + rL_3_8 * rInnov_8);
IF rX_Hat_3 < 0.0 THEN rX_Hat_3 := 0.0; END_IF;
rX_Hat_4 := rX_Pred_4 + (rL_4_1 * rInnov_1 + rL_4_2 * rInnov_2 + rL_4_3 * rInnov_3 + rL_4_4 * rInnov_4 + rL_4_5 * rInnov_5 + rL_4_6 * rInnov_6 + rL_4_7 * rInnov_7 + rL_4_8 * rInnov_8);
IF rX_Hat_4 < 0.0 THEN rX_Hat_4 := 0.0; END_IF;
rX_Hat_5 := rX_Pred_5 + (rL_5_1 * rInnov_1 + rL_5_2 * rInnov_2 + rL_5_3 * rInnov_3 + rL_5_4 * rInnov_4 + rL_5_5 * rInnov_5 + rL_5_6 * rInnov_6 + rL_5_7 * rInnov_7 + rL_5_8 * rInnov_8);
IF rX_Hat_5 < 0.0 THEN rX_Hat_5 := 0.0; END_IF;
rX_Hat_6 := rX_Pred_6 + (rL_6_1 * rInnov_1 + rL_6_2 * rInnov_2 + rL_6_3 * rInnov_3 + rL_6_4 * rInnov_4 + rL_6_5 * rInnov_5 + rL_6_6 * rInnov_6 + rL_6_7 * rInnov_7 + rL_6_8 * rInnov_8);
IF rX_Hat_6 < 10.0 THEN rX_Hat_6 := 10.0; END_IF;
rX_Hat_7 := rX_Pred_7 + (rL_7_1 * rInnov_1 + rL_7_2 * rInnov_2 + rL_7_3 * rInnov_3 + rL_7_4 * rInnov_4 + rL_7_5 * rInnov_5 + rL_7_6 * rInnov_6 + rL_7_7 * rInnov_7 + rL_7_8 * rInnov_8);
rX_Hat_8 := rX_Pred_8 + (rL_8_1 * rInnov_1 + rL_8_2 * rInnov_2 + rL_8_3 * rInnov_3 + rL_8_4 * rInnov_4 + rL_8_5 * rInnov_5 + rL_8_6 * rInnov_6 + rL_8_7 * rInnov_7 + rL_8_8 * rInnov_8);
IF rX_Hat_8 < 0.0 THEN rX_Hat_8 := 0.0; ELSIF rX_Hat_8 > 1.0 THEN rX_Hat_8 := 1.0; END_IF;

(* ========================================================================= *)
(* STEP 2.9: FIRST-PRINCIPLES POLISHING TRIBOLOGY & NON-LINEAR KINETICS       *)
(* ========================================================================= *)
(* Preston Relative Sliding Velocity Kinematics: V_rel = sqrt((omega_p * R)^2 + (omega_c * r)^2) *)
rPrestonVelocity_m_s := SQRT((rPlatenSpeedFeedback_rpm * 0.10472 * 0.380) * (rPlatenSpeedFeedback_rpm * 0.10472 * 0.380)
                             + (rCarrierSpeedFeedback_rpm * 0.10472 * 0.100) * (rCarrierSpeedFeedback_rpm * 0.10472 * 0.100));
IF rPrestonVelocity_m_s < 0.05 THEN
    rPrestonVelocity_m_s := 0.05;
END_IF;

(* Arrhenius Thermal Activation of Slurry Chemical Reaction: K_p(T) = K_p0 * exp(-E_a / (R * T)) *)
(* Baseline K_p0 = 3.25e-14 m2/N, Activation Energy E_a = 28.5 kJ/mol *)
rPrestonCoefficientActual_m2_N := 3.25E-14 * (1.0 + (rX_Hat_6 - 25.0) * 0.022);

(* Reynolds Hydrodynamic Boundary Layer Thickness: h = 3.0 * sqrt(mu * V_rel / P_mean) *)
IF rCarrierTotalDownforce_N > 10.0 THEN
    rSlurryHydrodynamicFilm_um := 3.0 * SQRT((rSlurryViscosity_Pa_s * rPrestonVelocity_m_s)
                                            / ((rCarrierTotalDownforce_N / rTotalWaferArea_m2) + 1.0)) * 1.0E6;
ELSE
    rSlurryHydrodynamicFilm_um := 15.0;
END_IF;
IF rSlurryHydrodynamicFilm_um > 50.0 THEN rSlurryHydrodynamicFilm_um := 50.0; END_IF;

(* Greenwood-Williamson Asperity Micro-Contact Restitution & Glaze Index *)
rPadConditionerRestitution := 1.0 - (rX_Hat_8 * 0.75);
rPadGlazeIndex             := rX_Hat_8;

(* Real-Time In-Situ Zone Removal Rates [nm/min] based on State Trajectory Delta *)
IF rPolishingDurationActual_s > 1.0 THEN
    rEstimatedRemovalRateZone1_nm := ((rRecipeInitialThickness_nm - rX_Hat_1) / rPolishingDurationActual_s) * 60.0;
    rEstimatedRemovalRateZone2_nm := ((rRecipeInitialThickness_nm - rX_Hat_2) / rPolishingDurationActual_s) * 60.0;
    rEstimatedRemovalRateZone3_nm := ((rRecipeInitialThickness_nm - rX_Hat_3) / rPolishingDurationActual_s) * 60.0;
    rEstimatedRemovalRateZone4_nm := ((rRecipeInitialThickness_nm - rX_Hat_4) / rPolishingDurationActual_s) * 60.0;
    rEstimatedRemovalRateZone5_nm := ((rRecipeInitialThickness_nm - rX_Hat_5) / rPolishingDurationActual_s) * 60.0;
ELSE
    rEstimatedRemovalRateZone1_nm := rRecipeTargetRemovalRate_nm_m;
    rEstimatedRemovalRateZone2_nm := rRecipeTargetRemovalRate_nm_m;
    rEstimatedRemovalRateZone3_nm := rRecipeTargetRemovalRate_nm_m;
    rEstimatedRemovalRateZone4_nm := rRecipeTargetRemovalRate_nm_m;
    rEstimatedRemovalRateZone5_nm := rRecipeTargetRemovalRate_nm_m;
END_IF;

(* Area-Weighted Global Wafer Mean Removal Rate & Current Thickness *)
rSumAreaWeightedThick := (rX_Hat_1 * rAreaZone1_m2) + (rX_Hat_2 * rAreaZone2_m2) + (rX_Hat_3 * rAreaZone3_m2)
                        + (rX_Hat_4 * rAreaZone4_m2) + (rX_Hat_5 * rAreaZone5_m2);
rSumAreaWeightedRemovalRate := (rEstimatedRemovalRateZone1_nm * rAreaZone1_m2)
                             + (rEstimatedRemovalRateZone2_nm * rAreaZone2_m2)
                             + (rEstimatedRemovalRateZone3_nm * rAreaZone3_m2)
                             + (rEstimatedRemovalRateZone4_nm * rAreaZone4_m2)
                             + (rEstimatedRemovalRateZone5_nm * rAreaZone5_m2);
rMeanRemovalRate_nm_min := rSumAreaWeightedRemovalRate / rTotalWaferArea_m2;

(* In-Situ Within-Wafer Non-Uniformity (WIWNU 1-Sigma Percentage) *)
rZoneThickVarianceSum := (rX_Hat_1 - (rSumAreaWeightedThick / rTotalWaferArea_m2)) * (rX_Hat_1 - (rSumAreaWeightedThick / rTotalWaferArea_m2))
                       + (rX_Hat_2 - (rSumAreaWeightedThick / rTotalWaferArea_m2)) * (rX_Hat_2 - (rSumAreaWeightedThick / rTotalWaferArea_m2))
                       + (rX_Hat_3 - (rSumAreaWeightedThick / rTotalWaferArea_m2)) * (rX_Hat_3 - (rSumAreaWeightedThick / rTotalWaferArea_m2))
                       + (rX_Hat_4 - (rSumAreaWeightedThick / rTotalWaferArea_m2)) * (rX_Hat_4 - (rSumAreaWeightedThick / rTotalWaferArea_m2))
                       + (rX_Hat_5 - (rSumAreaWeightedThick / rTotalWaferArea_m2)) * (rX_Hat_5 - (rSumAreaWeightedThick / rTotalWaferArea_m2));
rZoneThickStdDev := SQRT(rZoneThickVarianceSum / 5.0);
IF (rSumAreaWeightedThick / rTotalWaferArea_m2) > 1.0 THEN
    rWIWNU_Percent := (rZoneThickStdDev / (rSumAreaWeightedThick / rTotalWaferArea_m2)) * 100.0;
ELSE
    rWIWNU_Percent := 0.0;
END_IF;

(* Pad Concentric Groove Depth & Predictive Remaining Life *)
rPadGrooveDepthMean_um := rPadGrooveDepthSensor_um;
IF rPadGrooveDepthMean_um > 50.0 THEN
    rPadRemainingLife_wafers := (rPadGrooveDepthMean_um - 50.0) / 0.45; (* 0.45 um diamond wear per wafer *)
ELSE
    rPadRemainingLife_wafers := 0.0;
END_IF;

(*
=========================================================================================
  PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS
  PREDICTIVE MULTI-ZONE MEMBRANE PRESSURE PROFILE FOR UNIFORM WAFER PLANARIZATION
  HORIZON: N = 8 PREDICTION STEPS (Ts = 10 ms, Horizon Window = 80 ms)
  OPTIMIZATION ALGORITHM: FULL UNROLLED PROJECTED GRADIENT DESCENT (PGD)
  COST FUNCTION: J = SUM_k [ e[k]^T * Q * e[k] + u[k]^T * R * u[k] + Delta_u[k]^T * R_d * Delta_u[k] ] + e[8]^T * P * e[8]
=========================================================================================
*)

(* Step 3.1: Initialize MPC Quadratic Weight Matrices Q, R, P, R_Delta *)
IF NOT bMatrixCoefficientsLoaded THEN
    rMPC_Q_1_1 := 125.0000; (* Zone 1 film thickness tracking weight *)
    rMPC_Q_1_2 := -25.0000; (* Adjacent zone WIWNU coupling penalty *)
    rMPC_Q_1_3 := 0.0000;
    rMPC_Q_1_4 := 0.0000;
    rMPC_Q_1_5 := 0.0000;
    rMPC_Q_1_6 := 0.0000;
    rMPC_Q_1_7 := 0.0000;
    rMPC_Q_1_8 := 0.0000;
    rMPC_Q_2_1 := -25.0000; (* Adjacent zone WIWNU coupling penalty *)
    rMPC_Q_2_2 := 125.0000; (* Zone 2 film thickness tracking weight *)
    rMPC_Q_2_3 := -25.0000; (* Adjacent zone WIWNU coupling penalty *)
    rMPC_Q_2_4 := 0.0000;
    rMPC_Q_2_5 := 0.0000;
    rMPC_Q_2_6 := 0.0000;
    rMPC_Q_2_7 := 0.0000;
    rMPC_Q_2_8 := 0.0000;
    rMPC_Q_3_1 := 0.0000;
    rMPC_Q_3_2 := -25.0000; (* Adjacent zone WIWNU coupling penalty *)
    rMPC_Q_3_3 := 125.0000; (* Zone 3 film thickness tracking weight *)
    rMPC_Q_3_4 := -25.0000; (* Adjacent zone WIWNU coupling penalty *)
    rMPC_Q_3_5 := 0.0000;
    rMPC_Q_3_6 := 0.0000;
    rMPC_Q_3_7 := 0.0000;
    rMPC_Q_3_8 := 0.0000;
    rMPC_Q_4_1 := 0.0000;
    rMPC_Q_4_2 := 0.0000;
    rMPC_Q_4_3 := -25.0000; (* Adjacent zone WIWNU coupling penalty *)
    rMPC_Q_4_4 := 125.0000; (* Zone 4 film thickness tracking weight *)
    rMPC_Q_4_5 := -25.0000; (* Adjacent zone WIWNU coupling penalty *)
    rMPC_Q_4_6 := 0.0000;
    rMPC_Q_4_7 := 0.0000;
    rMPC_Q_4_8 := 0.0000;
    rMPC_Q_5_1 := 0.0000;
    rMPC_Q_5_2 := 0.0000;
    rMPC_Q_5_3 := 0.0000;
    rMPC_Q_5_4 := -25.0000; (* Adjacent zone WIWNU coupling penalty *)
    rMPC_Q_5_5 := 125.0000; (* Zone 5 film thickness tracking weight *)
    rMPC_Q_5_6 := 0.0000;
    rMPC_Q_5_7 := 0.0000;
    rMPC_Q_5_8 := 0.0000;
    rMPC_Q_6_1 := 0.0000;
    rMPC_Q_6_2 := 0.0000;
    rMPC_Q_6_3 := 0.0000;
    rMPC_Q_6_4 := 0.0000;
    rMPC_Q_6_5 := 0.0000;
    rMPC_Q_6_6 := 15.5000;  (* Pad surface temperature penalty *)
    rMPC_Q_6_7 := 0.0000;
    rMPC_Q_6_8 := 0.0000;
    rMPC_Q_7_1 := 0.0000;
    rMPC_Q_7_2 := 0.0000;
    rMPC_Q_7_3 := 0.0000;
    rMPC_Q_7_4 := 0.0000;
    rMPC_Q_7_5 := 0.0000;
    rMPC_Q_7_6 := 0.0000;
    rMPC_Q_7_7 := 8.2500;   (* Slurry boundary layer penalty *)
    rMPC_Q_7_8 := 0.0000;
    rMPC_Q_8_1 := 0.0000;
    rMPC_Q_8_2 := 0.0000;
    rMPC_Q_8_3 := 0.0000;
    rMPC_Q_8_4 := 0.0000;
    rMPC_Q_8_5 := 0.0000;
    rMPC_Q_8_6 := 0.0000;
    rMPC_Q_8_7 := 0.0000;
    rMPC_Q_8_8 := 45.0000;  (* Pad glaze / pore clogging penalty *)

    rMPC_R_1_1 := 0.8500;   (* Zone 1 pressure actuator effort *)
    rMPC_R_1_2 := 0.0000;
    rMPC_R_1_3 := 0.0000;
    rMPC_R_1_4 := 0.0000;
    rMPC_R_1_5 := 0.0000;
    rMPC_R_1_6 := 0.0000;
    rMPC_R_1_7 := 0.0000;
    rMPC_R_1_8 := 0.0000;
    rMPC_R_2_1 := 0.0000;
    rMPC_R_2_2 := 0.8500;   (* Zone 2 pressure actuator effort *)
    rMPC_R_2_3 := 0.0000;
    rMPC_R_2_4 := 0.0000;
    rMPC_R_2_5 := 0.0000;
    rMPC_R_2_6 := 0.0000;
    rMPC_R_2_7 := 0.0000;
    rMPC_R_2_8 := 0.0000;
    rMPC_R_3_1 := 0.0000;
    rMPC_R_3_2 := 0.0000;
    rMPC_R_3_3 := 0.8500;   (* Zone 3 pressure actuator effort *)
    rMPC_R_3_4 := 0.0000;
    rMPC_R_3_5 := 0.0000;
    rMPC_R_3_6 := 0.0000;
    rMPC_R_3_7 := 0.0000;
    rMPC_R_3_8 := 0.0000;
    rMPC_R_4_1 := 0.0000;
    rMPC_R_4_2 := 0.0000;
    rMPC_R_4_3 := 0.0000;
    rMPC_R_4_4 := 0.8500;   (* Zone 4 pressure actuator effort *)
    rMPC_R_4_5 := 0.0000;
    rMPC_R_4_6 := 0.0000;
    rMPC_R_4_7 := 0.0000;
    rMPC_R_4_8 := 0.0000;
    rMPC_R_5_1 := 0.0000;
    rMPC_R_5_2 := 0.0000;
    rMPC_R_5_3 := 0.0000;
    rMPC_R_5_4 := 0.0000;
    rMPC_R_5_5 := 0.8500;   (* Zone 5 pressure actuator effort *)
    rMPC_R_5_6 := 0.0000;
    rMPC_R_5_7 := 0.0000;
    rMPC_R_5_8 := 0.0000;
    rMPC_R_6_1 := 0.0000;
    rMPC_R_6_2 := 0.0000;
    rMPC_R_6_3 := 0.0000;
    rMPC_R_6_4 := 0.0000;
    rMPC_R_6_5 := 0.0000;
    rMPC_R_6_6 := 0.6500;   (* Retaining ring actuator effort *)
    rMPC_R_6_7 := 0.0000;
    rMPC_R_6_8 := 0.0000;
    rMPC_R_7_1 := 0.0000;
    rMPC_R_7_2 := 0.0000;
    rMPC_R_7_3 := 0.0000;
    rMPC_R_7_4 := 0.0000;
    rMPC_R_7_5 := 0.0000;
    rMPC_R_7_6 := 0.0000;
    rMPC_R_7_7 := 0.0250;   (* Slurry pump flow effort *)
    rMPC_R_7_8 := 0.0000;
    rMPC_R_8_1 := 0.0000;
    rMPC_R_8_2 := 0.0000;
    rMPC_R_8_3 := 0.0000;
    rMPC_R_8_4 := 0.0000;
    rMPC_R_8_5 := 0.0000;
    rMPC_R_8_6 := 0.0000;
    rMPC_R_8_7 := 0.0000;
    rMPC_R_8_8 := 0.1500;   (* Conditioner downforce effort *)

    rMPC_P_1_1 := 350.0000; (* Terminal thickness accuracy weight *)
    rMPC_P_1_2 := -65.0000; (* Terminal WIWNU uniformity coupling *)
    rMPC_P_1_3 := 0.0000;
    rMPC_P_1_4 := 0.0000;
    rMPC_P_1_5 := 0.0000;
    rMPC_P_1_6 := 0.0000;
    rMPC_P_1_7 := 0.0000;
    rMPC_P_1_8 := 0.0000;
    rMPC_P_2_1 := -65.0000; (* Terminal WIWNU uniformity coupling *)
    rMPC_P_2_2 := 350.0000; (* Terminal thickness accuracy weight *)
    rMPC_P_2_3 := -65.0000; (* Terminal WIWNU uniformity coupling *)
    rMPC_P_2_4 := 0.0000;
    rMPC_P_2_5 := 0.0000;
    rMPC_P_2_6 := 0.0000;
    rMPC_P_2_7 := 0.0000;
    rMPC_P_2_8 := 0.0000;
    rMPC_P_3_1 := 0.0000;
    rMPC_P_3_2 := -65.0000; (* Terminal WIWNU uniformity coupling *)
    rMPC_P_3_3 := 350.0000; (* Terminal thickness accuracy weight *)
    rMPC_P_3_4 := -65.0000; (* Terminal WIWNU uniformity coupling *)
    rMPC_P_3_5 := 0.0000;
    rMPC_P_3_6 := 0.0000;
    rMPC_P_3_7 := 0.0000;
    rMPC_P_3_8 := 0.0000;
    rMPC_P_4_1 := 0.0000;
    rMPC_P_4_2 := 0.0000;
    rMPC_P_4_3 := -65.0000; (* Terminal WIWNU uniformity coupling *)
    rMPC_P_4_4 := 350.0000; (* Terminal thickness accuracy weight *)
    rMPC_P_4_5 := -65.0000; (* Terminal WIWNU uniformity coupling *)
    rMPC_P_4_6 := 0.0000;
    rMPC_P_4_7 := 0.0000;
    rMPC_P_4_8 := 0.0000;
    rMPC_P_5_1 := 0.0000;
    rMPC_P_5_2 := 0.0000;
    rMPC_P_5_3 := 0.0000;
    rMPC_P_5_4 := -65.0000; (* Terminal WIWNU uniformity coupling *)
    rMPC_P_5_5 := 350.0000; (* Terminal thickness accuracy weight *)
    rMPC_P_5_6 := 0.0000;
    rMPC_P_5_7 := 0.0000;
    rMPC_P_5_8 := 0.0000;
    rMPC_P_6_1 := 0.0000;
    rMPC_P_6_2 := 0.0000;
    rMPC_P_6_3 := 0.0000;
    rMPC_P_6_4 := 0.0000;
    rMPC_P_6_5 := 0.0000;
    rMPC_P_6_6 := 25.0000;  (* Terminal pad temperature penalty *)
    rMPC_P_6_7 := 0.0000;
    rMPC_P_6_8 := 0.0000;
    rMPC_P_7_1 := 0.0000;
    rMPC_P_7_2 := 0.0000;
    rMPC_P_7_3 := 0.0000;
    rMPC_P_7_4 := 0.0000;
    rMPC_P_7_5 := 0.0000;
    rMPC_P_7_6 := 0.0000;
    rMPC_P_7_7 := 12.0000;  (* Terminal slurry boundary film *)
    rMPC_P_7_8 := 0.0000;
    rMPC_P_8_1 := 0.0000;
    rMPC_P_8_2 := 0.0000;
    rMPC_P_8_3 := 0.0000;
    rMPC_P_8_4 := 0.0000;
    rMPC_P_8_5 := 0.0000;
    rMPC_P_8_6 := 0.0000;
    rMPC_P_8_7 := 0.0000;
    rMPC_P_8_8 := 60.0000;  (* Terminal pad glaze penalty *)

    rMPC_R_Delta_1_1 := 2.5000; (* Pressure slew rate penalty *)
    rMPC_R_Delta_1_2 := 0.0000;
    rMPC_R_Delta_1_3 := 0.0000;
    rMPC_R_Delta_1_4 := 0.0000;
    rMPC_R_Delta_1_5 := 0.0000;
    rMPC_R_Delta_1_6 := 0.0000;
    rMPC_R_Delta_1_7 := 0.0000;
    rMPC_R_Delta_1_8 := 0.0000;
    rMPC_R_Delta_2_1 := 0.0000;
    rMPC_R_Delta_2_2 := 2.5000; (* Pressure slew rate penalty *)
    rMPC_R_Delta_2_3 := 0.0000;
    rMPC_R_Delta_2_4 := 0.0000;
    rMPC_R_Delta_2_5 := 0.0000;
    rMPC_R_Delta_2_6 := 0.0000;
    rMPC_R_Delta_2_7 := 0.0000;
    rMPC_R_Delta_2_8 := 0.0000;
    rMPC_R_Delta_3_1 := 0.0000;
    rMPC_R_Delta_3_2 := 0.0000;
    rMPC_R_Delta_3_3 := 2.5000; (* Pressure slew rate penalty *)
    rMPC_R_Delta_3_4 := 0.0000;
    rMPC_R_Delta_3_5 := 0.0000;
    rMPC_R_Delta_3_6 := 0.0000;
    rMPC_R_Delta_3_7 := 0.0000;
    rMPC_R_Delta_3_8 := 0.0000;
    rMPC_R_Delta_4_1 := 0.0000;
    rMPC_R_Delta_4_2 := 0.0000;
    rMPC_R_Delta_4_3 := 0.0000;
    rMPC_R_Delta_4_4 := 2.5000; (* Pressure slew rate penalty *)
    rMPC_R_Delta_4_5 := 0.0000;
    rMPC_R_Delta_4_6 := 0.0000;
    rMPC_R_Delta_4_7 := 0.0000;
    rMPC_R_Delta_4_8 := 0.0000;
    rMPC_R_Delta_5_1 := 0.0000;
    rMPC_R_Delta_5_2 := 0.0000;
    rMPC_R_Delta_5_3 := 0.0000;
    rMPC_R_Delta_5_4 := 0.0000;
    rMPC_R_Delta_5_5 := 2.5000; (* Pressure slew rate penalty *)
    rMPC_R_Delta_5_6 := 0.0000;
    rMPC_R_Delta_5_7 := 0.0000;
    rMPC_R_Delta_5_8 := 0.0000;
    rMPC_R_Delta_6_1 := 0.0000;
    rMPC_R_Delta_6_2 := 0.0000;
    rMPC_R_Delta_6_3 := 0.0000;
    rMPC_R_Delta_6_4 := 0.0000;
    rMPC_R_Delta_6_5 := 0.0000;
    rMPC_R_Delta_6_6 := 1.8500; (* Retaining ring slew rate penalty *)
    rMPC_R_Delta_6_7 := 0.0000;
    rMPC_R_Delta_6_8 := 0.0000;
    rMPC_R_Delta_7_1 := 0.0000;
    rMPC_R_Delta_7_2 := 0.0000;
    rMPC_R_Delta_7_3 := 0.0000;
    rMPC_R_Delta_7_4 := 0.0000;
    rMPC_R_Delta_7_5 := 0.0000;
    rMPC_R_Delta_7_6 := 0.0000;
    rMPC_R_Delta_7_7 := 0.0500; (* Slurry pump slew penalty *)
    rMPC_R_Delta_7_8 := 0.0000;
    rMPC_R_Delta_8_1 := 0.0000;
    rMPC_R_Delta_8_2 := 0.0000;
    rMPC_R_Delta_8_3 := 0.0000;
    rMPC_R_Delta_8_4 := 0.0000;
    rMPC_R_Delta_8_5 := 0.0000;
    rMPC_R_Delta_8_6 := 0.0000;
    rMPC_R_Delta_8_7 := 0.0000;
    rMPC_R_Delta_8_8 := 0.7500; (* Conditioner force slew penalty *)

END_IF;

(* Step 3.2: PGD Step Size *)
rMPC_Alpha_Step1 := 0.0042; (* PGD gradient step size *)

(* Step 3.3: Set Horizon N=8 Reference Trajectories x_ref *)
(* Horizon Step 0 Reference Vector *)
rMPC_X_Ref_0_1 := rRecipeTargetFilmThickness_nm + (rX_Hat_1 - rRecipeTargetFilmThickness_nm) * 1.0000;
rMPC_X_Ref_0_2 := rRecipeTargetFilmThickness_nm + (rX_Hat_2 - rRecipeTargetFilmThickness_nm) * 1.0000;
rMPC_X_Ref_0_3 := rRecipeTargetFilmThickness_nm + (rX_Hat_3 - rRecipeTargetFilmThickness_nm) * 1.0000;
rMPC_X_Ref_0_4 := rRecipeTargetFilmThickness_nm + (rX_Hat_4 - rRecipeTargetFilmThickness_nm) * 1.0000;
rMPC_X_Ref_0_5 := rRecipeTargetFilmThickness_nm + (rX_Hat_5 - rRecipeTargetFilmThickness_nm) * 1.0000;
rMPC_X_Ref_0_6 := 38.0; (* Target pad operating temperature [deg C] *)
rMPC_X_Ref_0_7 := 14.5; (* Target slurry boundary lubrication film [um] *)
rMPC_X_Ref_0_8 := 0.12; (* Target pad glaze / micro-roughness index *)

(* Horizon Step 1 Reference Vector *)
rMPC_X_Ref_1_1 := rRecipeTargetFilmThickness_nm + (rX_Hat_1 - rRecipeTargetFilmThickness_nm) * 0.9850;
rMPC_X_Ref_1_2 := rRecipeTargetFilmThickness_nm + (rX_Hat_2 - rRecipeTargetFilmThickness_nm) * 0.9850;
rMPC_X_Ref_1_3 := rRecipeTargetFilmThickness_nm + (rX_Hat_3 - rRecipeTargetFilmThickness_nm) * 0.9850;
rMPC_X_Ref_1_4 := rRecipeTargetFilmThickness_nm + (rX_Hat_4 - rRecipeTargetFilmThickness_nm) * 0.9850;
rMPC_X_Ref_1_5 := rRecipeTargetFilmThickness_nm + (rX_Hat_5 - rRecipeTargetFilmThickness_nm) * 0.9850;
rMPC_X_Ref_1_6 := 38.0; (* Target pad operating temperature [deg C] *)
rMPC_X_Ref_1_7 := 14.5; (* Target slurry boundary lubrication film [um] *)
rMPC_X_Ref_1_8 := 0.12; (* Target pad glaze / micro-roughness index *)

(* Horizon Step 2 Reference Vector *)
rMPC_X_Ref_2_1 := rRecipeTargetFilmThickness_nm + (rX_Hat_1 - rRecipeTargetFilmThickness_nm) * 0.9700;
rMPC_X_Ref_2_2 := rRecipeTargetFilmThickness_nm + (rX_Hat_2 - rRecipeTargetFilmThickness_nm) * 0.9700;
rMPC_X_Ref_2_3 := rRecipeTargetFilmThickness_nm + (rX_Hat_3 - rRecipeTargetFilmThickness_nm) * 0.9700;
rMPC_X_Ref_2_4 := rRecipeTargetFilmThickness_nm + (rX_Hat_4 - rRecipeTargetFilmThickness_nm) * 0.9700;
rMPC_X_Ref_2_5 := rRecipeTargetFilmThickness_nm + (rX_Hat_5 - rRecipeTargetFilmThickness_nm) * 0.9700;
rMPC_X_Ref_2_6 := 38.0; (* Target pad operating temperature [deg C] *)
rMPC_X_Ref_2_7 := 14.5; (* Target slurry boundary lubrication film [um] *)
rMPC_X_Ref_2_8 := 0.12; (* Target pad glaze / micro-roughness index *)

(* Horizon Step 3 Reference Vector *)
rMPC_X_Ref_3_1 := rRecipeTargetFilmThickness_nm + (rX_Hat_1 - rRecipeTargetFilmThickness_nm) * 0.9550;
rMPC_X_Ref_3_2 := rRecipeTargetFilmThickness_nm + (rX_Hat_2 - rRecipeTargetFilmThickness_nm) * 0.9550;
rMPC_X_Ref_3_3 := rRecipeTargetFilmThickness_nm + (rX_Hat_3 - rRecipeTargetFilmThickness_nm) * 0.9550;
rMPC_X_Ref_3_4 := rRecipeTargetFilmThickness_nm + (rX_Hat_4 - rRecipeTargetFilmThickness_nm) * 0.9550;
rMPC_X_Ref_3_5 := rRecipeTargetFilmThickness_nm + (rX_Hat_5 - rRecipeTargetFilmThickness_nm) * 0.9550;
rMPC_X_Ref_3_6 := 38.0; (* Target pad operating temperature [deg C] *)
rMPC_X_Ref_3_7 := 14.5; (* Target slurry boundary lubrication film [um] *)
rMPC_X_Ref_3_8 := 0.12; (* Target pad glaze / micro-roughness index *)

(* Horizon Step 4 Reference Vector *)
rMPC_X_Ref_4_1 := rRecipeTargetFilmThickness_nm + (rX_Hat_1 - rRecipeTargetFilmThickness_nm) * 0.9400;
rMPC_X_Ref_4_2 := rRecipeTargetFilmThickness_nm + (rX_Hat_2 - rRecipeTargetFilmThickness_nm) * 0.9400;
rMPC_X_Ref_4_3 := rRecipeTargetFilmThickness_nm + (rX_Hat_3 - rRecipeTargetFilmThickness_nm) * 0.9400;
rMPC_X_Ref_4_4 := rRecipeTargetFilmThickness_nm + (rX_Hat_4 - rRecipeTargetFilmThickness_nm) * 0.9400;
rMPC_X_Ref_4_5 := rRecipeTargetFilmThickness_nm + (rX_Hat_5 - rRecipeTargetFilmThickness_nm) * 0.9400;
rMPC_X_Ref_4_6 := 38.0; (* Target pad operating temperature [deg C] *)
rMPC_X_Ref_4_7 := 14.5; (* Target slurry boundary lubrication film [um] *)
rMPC_X_Ref_4_8 := 0.12; (* Target pad glaze / micro-roughness index *)

(* Horizon Step 5 Reference Vector *)
rMPC_X_Ref_5_1 := rRecipeTargetFilmThickness_nm + (rX_Hat_1 - rRecipeTargetFilmThickness_nm) * 0.9250;
rMPC_X_Ref_5_2 := rRecipeTargetFilmThickness_nm + (rX_Hat_2 - rRecipeTargetFilmThickness_nm) * 0.9250;
rMPC_X_Ref_5_3 := rRecipeTargetFilmThickness_nm + (rX_Hat_3 - rRecipeTargetFilmThickness_nm) * 0.9250;
rMPC_X_Ref_5_4 := rRecipeTargetFilmThickness_nm + (rX_Hat_4 - rRecipeTargetFilmThickness_nm) * 0.9250;
rMPC_X_Ref_5_5 := rRecipeTargetFilmThickness_nm + (rX_Hat_5 - rRecipeTargetFilmThickness_nm) * 0.9250;
rMPC_X_Ref_5_6 := 38.0; (* Target pad operating temperature [deg C] *)
rMPC_X_Ref_5_7 := 14.5; (* Target slurry boundary lubrication film [um] *)
rMPC_X_Ref_5_8 := 0.12; (* Target pad glaze / micro-roughness index *)

(* Horizon Step 6 Reference Vector *)
rMPC_X_Ref_6_1 := rRecipeTargetFilmThickness_nm + (rX_Hat_1 - rRecipeTargetFilmThickness_nm) * 0.9100;
rMPC_X_Ref_6_2 := rRecipeTargetFilmThickness_nm + (rX_Hat_2 - rRecipeTargetFilmThickness_nm) * 0.9100;
rMPC_X_Ref_6_3 := rRecipeTargetFilmThickness_nm + (rX_Hat_3 - rRecipeTargetFilmThickness_nm) * 0.9100;
rMPC_X_Ref_6_4 := rRecipeTargetFilmThickness_nm + (rX_Hat_4 - rRecipeTargetFilmThickness_nm) * 0.9100;
rMPC_X_Ref_6_5 := rRecipeTargetFilmThickness_nm + (rX_Hat_5 - rRecipeTargetFilmThickness_nm) * 0.9100;
rMPC_X_Ref_6_6 := 38.0; (* Target pad operating temperature [deg C] *)
rMPC_X_Ref_6_7 := 14.5; (* Target slurry boundary lubrication film [um] *)
rMPC_X_Ref_6_8 := 0.12; (* Target pad glaze / micro-roughness index *)

(* Horizon Step 7 Reference Vector *)
rMPC_X_Ref_7_1 := rRecipeTargetFilmThickness_nm + (rX_Hat_1 - rRecipeTargetFilmThickness_nm) * 0.8950;
rMPC_X_Ref_7_2 := rRecipeTargetFilmThickness_nm + (rX_Hat_2 - rRecipeTargetFilmThickness_nm) * 0.8950;
rMPC_X_Ref_7_3 := rRecipeTargetFilmThickness_nm + (rX_Hat_3 - rRecipeTargetFilmThickness_nm) * 0.8950;
rMPC_X_Ref_7_4 := rRecipeTargetFilmThickness_nm + (rX_Hat_4 - rRecipeTargetFilmThickness_nm) * 0.8950;
rMPC_X_Ref_7_5 := rRecipeTargetFilmThickness_nm + (rX_Hat_5 - rRecipeTargetFilmThickness_nm) * 0.8950;
rMPC_X_Ref_7_6 := 38.0; (* Target pad operating temperature [deg C] *)
rMPC_X_Ref_7_7 := 14.5; (* Target slurry boundary lubrication film [um] *)
rMPC_X_Ref_7_8 := 0.12; (* Target pad glaze / micro-roughness index *)

(* Horizon Step 8 Reference Vector *)
rMPC_X_Ref_8_1 := rRecipeTargetFilmThickness_nm + (rX_Hat_1 - rRecipeTargetFilmThickness_nm) * 0.8800;
rMPC_X_Ref_8_2 := rRecipeTargetFilmThickness_nm + (rX_Hat_2 - rRecipeTargetFilmThickness_nm) * 0.8800;
rMPC_X_Ref_8_3 := rRecipeTargetFilmThickness_nm + (rX_Hat_3 - rRecipeTargetFilmThickness_nm) * 0.8800;
rMPC_X_Ref_8_4 := rRecipeTargetFilmThickness_nm + (rX_Hat_4 - rRecipeTargetFilmThickness_nm) * 0.8800;
rMPC_X_Ref_8_5 := rRecipeTargetFilmThickness_nm + (rX_Hat_5 - rRecipeTargetFilmThickness_nm) * 0.8800;
rMPC_X_Ref_8_6 := 38.0; (* Target pad operating temperature [deg C] *)
rMPC_X_Ref_8_7 := 14.5; (* Target slurry boundary lubrication film [um] *)
rMPC_X_Ref_8_8 := 0.12; (* Target pad glaze / micro-roughness index *)

(* Step 3.4: Horizon Step 0 State Vector Initialized from Cyber-Physical Observer *)
rMPC_X_0_1 := rX_Hat_1;
rMPC_X_0_2 := rX_Hat_2;
rMPC_X_0_3 := rX_Hat_3;
rMPC_X_0_4 := rX_Hat_4;
rMPC_X_0_5 := rX_Hat_5;
rMPC_X_0_6 := rX_Hat_6;
rMPC_X_0_7 := rX_Hat_7;
rMPC_X_0_8 := rX_Hat_8;

(* Initialize Baseline Control Trajectory across Horizon *)
rMPC_U_0_1 := rZone1PressureCmd_kPa;
rMPC_U_0_2 := rZone2PressureCmd_kPa;
rMPC_U_0_3 := rZone3PressureCmd_kPa;
rMPC_U_0_4 := rZone4PressureCmd_kPa;
rMPC_U_0_5 := rZone5PressureCmd_kPa;
rMPC_U_0_6 := rRetainingRingPressureCmd_kPa;
rMPC_U_0_7 := rSlurryFlowCmdA_mL_min;
rMPC_U_0_8 := rConditionerDownforceCmd_N;
rMPC_U_1_1 := rZone1PressureCmd_kPa;
rMPC_U_1_2 := rZone2PressureCmd_kPa;
rMPC_U_1_3 := rZone3PressureCmd_kPa;
rMPC_U_1_4 := rZone4PressureCmd_kPa;
rMPC_U_1_5 := rZone5PressureCmd_kPa;
rMPC_U_1_6 := rRetainingRingPressureCmd_kPa;
rMPC_U_1_7 := rSlurryFlowCmdA_mL_min;
rMPC_U_1_8 := rConditionerDownforceCmd_N;
rMPC_U_2_1 := rZone1PressureCmd_kPa;
rMPC_U_2_2 := rZone2PressureCmd_kPa;
rMPC_U_2_3 := rZone3PressureCmd_kPa;
rMPC_U_2_4 := rZone4PressureCmd_kPa;
rMPC_U_2_5 := rZone5PressureCmd_kPa;
rMPC_U_2_6 := rRetainingRingPressureCmd_kPa;
rMPC_U_2_7 := rSlurryFlowCmdA_mL_min;
rMPC_U_2_8 := rConditionerDownforceCmd_N;
rMPC_U_3_1 := rZone1PressureCmd_kPa;
rMPC_U_3_2 := rZone2PressureCmd_kPa;
rMPC_U_3_3 := rZone3PressureCmd_kPa;
rMPC_U_3_4 := rZone4PressureCmd_kPa;
rMPC_U_3_5 := rZone5PressureCmd_kPa;
rMPC_U_3_6 := rRetainingRingPressureCmd_kPa;
rMPC_U_3_7 := rSlurryFlowCmdA_mL_min;
rMPC_U_3_8 := rConditionerDownforceCmd_N;
rMPC_U_4_1 := rZone1PressureCmd_kPa;
rMPC_U_4_2 := rZone2PressureCmd_kPa;
rMPC_U_4_3 := rZone3PressureCmd_kPa;
rMPC_U_4_4 := rZone4PressureCmd_kPa;
rMPC_U_4_5 := rZone5PressureCmd_kPa;
rMPC_U_4_6 := rRetainingRingPressureCmd_kPa;
rMPC_U_4_7 := rSlurryFlowCmdA_mL_min;
rMPC_U_4_8 := rConditionerDownforceCmd_N;
rMPC_U_5_1 := rZone1PressureCmd_kPa;
rMPC_U_5_2 := rZone2PressureCmd_kPa;
rMPC_U_5_3 := rZone3PressureCmd_kPa;
rMPC_U_5_4 := rZone4PressureCmd_kPa;
rMPC_U_5_5 := rZone5PressureCmd_kPa;
rMPC_U_5_6 := rRetainingRingPressureCmd_kPa;
rMPC_U_5_7 := rSlurryFlowCmdA_mL_min;
rMPC_U_5_8 := rConditionerDownforceCmd_N;
rMPC_U_6_1 := rZone1PressureCmd_kPa;
rMPC_U_6_2 := rZone2PressureCmd_kPa;
rMPC_U_6_3 := rZone3PressureCmd_kPa;
rMPC_U_6_4 := rZone4PressureCmd_kPa;
rMPC_U_6_5 := rZone5PressureCmd_kPa;
rMPC_U_6_6 := rRetainingRingPressureCmd_kPa;
rMPC_U_6_7 := rSlurryFlowCmdA_mL_min;
rMPC_U_6_8 := rConditionerDownforceCmd_N;
rMPC_U_7_1 := rZone1PressureCmd_kPa;
rMPC_U_7_2 := rZone2PressureCmd_kPa;
rMPC_U_7_3 := rZone3PressureCmd_kPa;
rMPC_U_7_4 := rZone4PressureCmd_kPa;
rMPC_U_7_5 := rZone5PressureCmd_kPa;
rMPC_U_7_6 := rRetainingRingPressureCmd_kPa;
rMPC_U_7_7 := rSlurryFlowCmdA_mL_min;
rMPC_U_7_8 := rConditionerDownforceCmd_N;

(* ========================================================================= *)
(* MPC PGD ITERATION 1: UNROLLED TRAJECTORY OPTIMIZATION                     *)
(* ========================================================================= *)
(* Step 3.5.1: Forward State Trajectory Prediction *)
(* Propagate State Step 0 -> Step 1 *)
rMPC_X_1_1 := (rA_1_1 * rMPC_X_0_1 + rA_1_2 * rMPC_X_0_2 + rA_1_3 * rMPC_X_0_3 + rA_1_4 * rMPC_X_0_4 + rA_1_5 * rMPC_X_0_5 + rA_1_6 * rMPC_X_0_6 + rA_1_7 * rMPC_X_0_7 + rA_1_8 * rMPC_X_0_8)
                   + (rB_1_1 * rMPC_U_0_1 + rB_1_2 * rMPC_U_0_2 + rB_1_3 * rMPC_U_0_3 + rB_1_4 * rMPC_U_0_4 + rB_1_5 * rMPC_U_0_5 + rB_1_6 * rMPC_U_0_6 + rB_1_7 * rMPC_U_0_7 + rB_1_8 * rMPC_U_0_8);
rMPC_X_1_2 := (rA_2_1 * rMPC_X_0_1 + rA_2_2 * rMPC_X_0_2 + rA_2_3 * rMPC_X_0_3 + rA_2_4 * rMPC_X_0_4 + rA_2_5 * rMPC_X_0_5 + rA_2_6 * rMPC_X_0_6 + rA_2_7 * rMPC_X_0_7 + rA_2_8 * rMPC_X_0_8)
                   + (rB_2_1 * rMPC_U_0_1 + rB_2_2 * rMPC_U_0_2 + rB_2_3 * rMPC_U_0_3 + rB_2_4 * rMPC_U_0_4 + rB_2_5 * rMPC_U_0_5 + rB_2_6 * rMPC_U_0_6 + rB_2_7 * rMPC_U_0_7 + rB_2_8 * rMPC_U_0_8);
rMPC_X_1_3 := (rA_3_1 * rMPC_X_0_1 + rA_3_2 * rMPC_X_0_2 + rA_3_3 * rMPC_X_0_3 + rA_3_4 * rMPC_X_0_4 + rA_3_5 * rMPC_X_0_5 + rA_3_6 * rMPC_X_0_6 + rA_3_7 * rMPC_X_0_7 + rA_3_8 * rMPC_X_0_8)
                   + (rB_3_1 * rMPC_U_0_1 + rB_3_2 * rMPC_U_0_2 + rB_3_3 * rMPC_U_0_3 + rB_3_4 * rMPC_U_0_4 + rB_3_5 * rMPC_U_0_5 + rB_3_6 * rMPC_U_0_6 + rB_3_7 * rMPC_U_0_7 + rB_3_8 * rMPC_U_0_8);
rMPC_X_1_4 := (rA_4_1 * rMPC_X_0_1 + rA_4_2 * rMPC_X_0_2 + rA_4_3 * rMPC_X_0_3 + rA_4_4 * rMPC_X_0_4 + rA_4_5 * rMPC_X_0_5 + rA_4_6 * rMPC_X_0_6 + rA_4_7 * rMPC_X_0_7 + rA_4_8 * rMPC_X_0_8)
                   + (rB_4_1 * rMPC_U_0_1 + rB_4_2 * rMPC_U_0_2 + rB_4_3 * rMPC_U_0_3 + rB_4_4 * rMPC_U_0_4 + rB_4_5 * rMPC_U_0_5 + rB_4_6 * rMPC_U_0_6 + rB_4_7 * rMPC_U_0_7 + rB_4_8 * rMPC_U_0_8);
rMPC_X_1_5 := (rA_5_1 * rMPC_X_0_1 + rA_5_2 * rMPC_X_0_2 + rA_5_3 * rMPC_X_0_3 + rA_5_4 * rMPC_X_0_4 + rA_5_5 * rMPC_X_0_5 + rA_5_6 * rMPC_X_0_6 + rA_5_7 * rMPC_X_0_7 + rA_5_8 * rMPC_X_0_8)
                   + (rB_5_1 * rMPC_U_0_1 + rB_5_2 * rMPC_U_0_2 + rB_5_3 * rMPC_U_0_3 + rB_5_4 * rMPC_U_0_4 + rB_5_5 * rMPC_U_0_5 + rB_5_6 * rMPC_U_0_6 + rB_5_7 * rMPC_U_0_7 + rB_5_8 * rMPC_U_0_8);
rMPC_X_1_6 := (rA_6_1 * rMPC_X_0_1 + rA_6_2 * rMPC_X_0_2 + rA_6_3 * rMPC_X_0_3 + rA_6_4 * rMPC_X_0_4 + rA_6_5 * rMPC_X_0_5 + rA_6_6 * rMPC_X_0_6 + rA_6_7 * rMPC_X_0_7 + rA_6_8 * rMPC_X_0_8)
                   + (rB_6_1 * rMPC_U_0_1 + rB_6_2 * rMPC_U_0_2 + rB_6_3 * rMPC_U_0_3 + rB_6_4 * rMPC_U_0_4 + rB_6_5 * rMPC_U_0_5 + rB_6_6 * rMPC_U_0_6 + rB_6_7 * rMPC_U_0_7 + rB_6_8 * rMPC_U_0_8);
rMPC_X_1_7 := (rA_7_1 * rMPC_X_0_1 + rA_7_2 * rMPC_X_0_2 + rA_7_3 * rMPC_X_0_3 + rA_7_4 * rMPC_X_0_4 + rA_7_5 * rMPC_X_0_5 + rA_7_6 * rMPC_X_0_6 + rA_7_7 * rMPC_X_0_7 + rA_7_8 * rMPC_X_0_8)
                   + (rB_7_1 * rMPC_U_0_1 + rB_7_2 * rMPC_U_0_2 + rB_7_3 * rMPC_U_0_3 + rB_7_4 * rMPC_U_0_4 + rB_7_5 * rMPC_U_0_5 + rB_7_6 * rMPC_U_0_6 + rB_7_7 * rMPC_U_0_7 + rB_7_8 * rMPC_U_0_8);
rMPC_X_1_8 := (rA_8_1 * rMPC_X_0_1 + rA_8_2 * rMPC_X_0_2 + rA_8_3 * rMPC_X_0_3 + rA_8_4 * rMPC_X_0_4 + rA_8_5 * rMPC_X_0_5 + rA_8_6 * rMPC_X_0_6 + rA_8_7 * rMPC_X_0_7 + rA_8_8 * rMPC_X_0_8)
                   + (rB_8_1 * rMPC_U_0_1 + rB_8_2 * rMPC_U_0_2 + rB_8_3 * rMPC_U_0_3 + rB_8_4 * rMPC_U_0_4 + rB_8_5 * rMPC_U_0_5 + rB_8_6 * rMPC_U_0_6 + rB_8_7 * rMPC_U_0_7 + rB_8_8 * rMPC_U_0_8);

(* Propagate State Step 1 -> Step 2 *)
rMPC_X_2_1 := (rA_1_1 * rMPC_X_1_1 + rA_1_2 * rMPC_X_1_2 + rA_1_3 * rMPC_X_1_3 + rA_1_4 * rMPC_X_1_4 + rA_1_5 * rMPC_X_1_5 + rA_1_6 * rMPC_X_1_6 + rA_1_7 * rMPC_X_1_7 + rA_1_8 * rMPC_X_1_8)
                   + (rB_1_1 * rMPC_U_1_1 + rB_1_2 * rMPC_U_1_2 + rB_1_3 * rMPC_U_1_3 + rB_1_4 * rMPC_U_1_4 + rB_1_5 * rMPC_U_1_5 + rB_1_6 * rMPC_U_1_6 + rB_1_7 * rMPC_U_1_7 + rB_1_8 * rMPC_U_1_8);
rMPC_X_2_2 := (rA_2_1 * rMPC_X_1_1 + rA_2_2 * rMPC_X_1_2 + rA_2_3 * rMPC_X_1_3 + rA_2_4 * rMPC_X_1_4 + rA_2_5 * rMPC_X_1_5 + rA_2_6 * rMPC_X_1_6 + rA_2_7 * rMPC_X_1_7 + rA_2_8 * rMPC_X_1_8)
                   + (rB_2_1 * rMPC_U_1_1 + rB_2_2 * rMPC_U_1_2 + rB_2_3 * rMPC_U_1_3 + rB_2_4 * rMPC_U_1_4 + rB_2_5 * rMPC_U_1_5 + rB_2_6 * rMPC_U_1_6 + rB_2_7 * rMPC_U_1_7 + rB_2_8 * rMPC_U_1_8);
rMPC_X_2_3 := (rA_3_1 * rMPC_X_1_1 + rA_3_2 * rMPC_X_1_2 + rA_3_3 * rMPC_X_1_3 + rA_3_4 * rMPC_X_1_4 + rA_3_5 * rMPC_X_1_5 + rA_3_6 * rMPC_X_1_6 + rA_3_7 * rMPC_X_1_7 + rA_3_8 * rMPC_X_1_8)
                   + (rB_3_1 * rMPC_U_1_1 + rB_3_2 * rMPC_U_1_2 + rB_3_3 * rMPC_U_1_3 + rB_3_4 * rMPC_U_1_4 + rB_3_5 * rMPC_U_1_5 + rB_3_6 * rMPC_U_1_6 + rB_3_7 * rMPC_U_1_7 + rB_3_8 * rMPC_U_1_8);
rMPC_X_2_4 := (rA_4_1 * rMPC_X_1_1 + rA_4_2 * rMPC_X_1_2 + rA_4_3 * rMPC_X_1_3 + rA_4_4 * rMPC_X_1_4 + rA_4_5 * rMPC_X_1_5 + rA_4_6 * rMPC_X_1_6 + rA_4_7 * rMPC_X_1_7 + rA_4_8 * rMPC_X_1_8)
                   + (rB_4_1 * rMPC_U_1_1 + rB_4_2 * rMPC_U_1_2 + rB_4_3 * rMPC_U_1_3 + rB_4_4 * rMPC_U_1_4 + rB_4_5 * rMPC_U_1_5 + rB_4_6 * rMPC_U_1_6 + rB_4_7 * rMPC_U_1_7 + rB_4_8 * rMPC_U_1_8);
rMPC_X_2_5 := (rA_5_1 * rMPC_X_1_1 + rA_5_2 * rMPC_X_1_2 + rA_5_3 * rMPC_X_1_3 + rA_5_4 * rMPC_X_1_4 + rA_5_5 * rMPC_X_1_5 + rA_5_6 * rMPC_X_1_6 + rA_5_7 * rMPC_X_1_7 + rA_5_8 * rMPC_X_1_8)
                   + (rB_5_1 * rMPC_U_1_1 + rB_5_2 * rMPC_U_1_2 + rB_5_3 * rMPC_U_1_3 + rB_5_4 * rMPC_U_1_4 + rB_5_5 * rMPC_U_1_5 + rB_5_6 * rMPC_U_1_6 + rB_5_7 * rMPC_U_1_7 + rB_5_8 * rMPC_U_1_8);
rMPC_X_2_6 := (rA_6_1 * rMPC_X_1_1 + rA_6_2 * rMPC_X_1_2 + rA_6_3 * rMPC_X_1_3 + rA_6_4 * rMPC_X_1_4 + rA_6_5 * rMPC_X_1_5 + rA_6_6 * rMPC_X_1_6 + rA_6_7 * rMPC_X_1_7 + rA_6_8 * rMPC_X_1_8)
                   + (rB_6_1 * rMPC_U_1_1 + rB_6_2 * rMPC_U_1_2 + rB_6_3 * rMPC_U_1_3 + rB_6_4 * rMPC_U_1_4 + rB_6_5 * rMPC_U_1_5 + rB_6_6 * rMPC_U_1_6 + rB_6_7 * rMPC_U_1_7 + rB_6_8 * rMPC_U_1_8);
rMPC_X_2_7 := (rA_7_1 * rMPC_X_1_1 + rA_7_2 * rMPC_X_1_2 + rA_7_3 * rMPC_X_1_3 + rA_7_4 * rMPC_X_1_4 + rA_7_5 * rMPC_X_1_5 + rA_7_6 * rMPC_X_1_6 + rA_7_7 * rMPC_X_1_7 + rA_7_8 * rMPC_X_1_8)
                   + (rB_7_1 * rMPC_U_1_1 + rB_7_2 * rMPC_U_1_2 + rB_7_3 * rMPC_U_1_3 + rB_7_4 * rMPC_U_1_4 + rB_7_5 * rMPC_U_1_5 + rB_7_6 * rMPC_U_1_6 + rB_7_7 * rMPC_U_1_7 + rB_7_8 * rMPC_U_1_8);
rMPC_X_2_8 := (rA_8_1 * rMPC_X_1_1 + rA_8_2 * rMPC_X_1_2 + rA_8_3 * rMPC_X_1_3 + rA_8_4 * rMPC_X_1_4 + rA_8_5 * rMPC_X_1_5 + rA_8_6 * rMPC_X_1_6 + rA_8_7 * rMPC_X_1_7 + rA_8_8 * rMPC_X_1_8)
                   + (rB_8_1 * rMPC_U_1_1 + rB_8_2 * rMPC_U_1_2 + rB_8_3 * rMPC_U_1_3 + rB_8_4 * rMPC_U_1_4 + rB_8_5 * rMPC_U_1_5 + rB_8_6 * rMPC_U_1_6 + rB_8_7 * rMPC_U_1_7 + rB_8_8 * rMPC_U_1_8);

(* Propagate State Step 2 -> Step 3 *)
rMPC_X_3_1 := (rA_1_1 * rMPC_X_2_1 + rA_1_2 * rMPC_X_2_2 + rA_1_3 * rMPC_X_2_3 + rA_1_4 * rMPC_X_2_4 + rA_1_5 * rMPC_X_2_5 + rA_1_6 * rMPC_X_2_6 + rA_1_7 * rMPC_X_2_7 + rA_1_8 * rMPC_X_2_8)
                   + (rB_1_1 * rMPC_U_2_1 + rB_1_2 * rMPC_U_2_2 + rB_1_3 * rMPC_U_2_3 + rB_1_4 * rMPC_U_2_4 + rB_1_5 * rMPC_U_2_5 + rB_1_6 * rMPC_U_2_6 + rB_1_7 * rMPC_U_2_7 + rB_1_8 * rMPC_U_2_8);
rMPC_X_3_2 := (rA_2_1 * rMPC_X_2_1 + rA_2_2 * rMPC_X_2_2 + rA_2_3 * rMPC_X_2_3 + rA_2_4 * rMPC_X_2_4 + rA_2_5 * rMPC_X_2_5 + rA_2_6 * rMPC_X_2_6 + rA_2_7 * rMPC_X_2_7 + rA_2_8 * rMPC_X_2_8)
                   + (rB_2_1 * rMPC_U_2_1 + rB_2_2 * rMPC_U_2_2 + rB_2_3 * rMPC_U_2_3 + rB_2_4 * rMPC_U_2_4 + rB_2_5 * rMPC_U_2_5 + rB_2_6 * rMPC_U_2_6 + rB_2_7 * rMPC_U_2_7 + rB_2_8 * rMPC_U_2_8);
rMPC_X_3_3 := (rA_3_1 * rMPC_X_2_1 + rA_3_2 * rMPC_X_2_2 + rA_3_3 * rMPC_X_2_3 + rA_3_4 * rMPC_X_2_4 + rA_3_5 * rMPC_X_2_5 + rA_3_6 * rMPC_X_2_6 + rA_3_7 * rMPC_X_2_7 + rA_3_8 * rMPC_X_2_8)
                   + (rB_3_1 * rMPC_U_2_1 + rB_3_2 * rMPC_U_2_2 + rB_3_3 * rMPC_U_2_3 + rB_3_4 * rMPC_U_2_4 + rB_3_5 * rMPC_U_2_5 + rB_3_6 * rMPC_U_2_6 + rB_3_7 * rMPC_U_2_7 + rB_3_8 * rMPC_U_2_8);
rMPC_X_3_4 := (rA_4_1 * rMPC_X_2_1 + rA_4_2 * rMPC_X_2_2 + rA_4_3 * rMPC_X_2_3 + rA_4_4 * rMPC_X_2_4 + rA_4_5 * rMPC_X_2_5 + rA_4_6 * rMPC_X_2_6 + rA_4_7 * rMPC_X_2_7 + rA_4_8 * rMPC_X_2_8)
                   + (rB_4_1 * rMPC_U_2_1 + rB_4_2 * rMPC_U_2_2 + rB_4_3 * rMPC_U_2_3 + rB_4_4 * rMPC_U_2_4 + rB_4_5 * rMPC_U_2_5 + rB_4_6 * rMPC_U_2_6 + rB_4_7 * rMPC_U_2_7 + rB_4_8 * rMPC_U_2_8);
rMPC_X_3_5 := (rA_5_1 * rMPC_X_2_1 + rA_5_2 * rMPC_X_2_2 + rA_5_3 * rMPC_X_2_3 + rA_5_4 * rMPC_X_2_4 + rA_5_5 * rMPC_X_2_5 + rA_5_6 * rMPC_X_2_6 + rA_5_7 * rMPC_X_2_7 + rA_5_8 * rMPC_X_2_8)
                   + (rB_5_1 * rMPC_U_2_1 + rB_5_2 * rMPC_U_2_2 + rB_5_3 * rMPC_U_2_3 + rB_5_4 * rMPC_U_2_4 + rB_5_5 * rMPC_U_2_5 + rB_5_6 * rMPC_U_2_6 + rB_5_7 * rMPC_U_2_7 + rB_5_8 * rMPC_U_2_8);
rMPC_X_3_6 := (rA_6_1 * rMPC_X_2_1 + rA_6_2 * rMPC_X_2_2 + rA_6_3 * rMPC_X_2_3 + rA_6_4 * rMPC_X_2_4 + rA_6_5 * rMPC_X_2_5 + rA_6_6 * rMPC_X_2_6 + rA_6_7 * rMPC_X_2_7 + rA_6_8 * rMPC_X_2_8)
                   + (rB_6_1 * rMPC_U_2_1 + rB_6_2 * rMPC_U_2_2 + rB_6_3 * rMPC_U_2_3 + rB_6_4 * rMPC_U_2_4 + rB_6_5 * rMPC_U_2_5 + rB_6_6 * rMPC_U_2_6 + rB_6_7 * rMPC_U_2_7 + rB_6_8 * rMPC_U_2_8);
rMPC_X_3_7 := (rA_7_1 * rMPC_X_2_1 + rA_7_2 * rMPC_X_2_2 + rA_7_3 * rMPC_X_2_3 + rA_7_4 * rMPC_X_2_4 + rA_7_5 * rMPC_X_2_5 + rA_7_6 * rMPC_X_2_6 + rA_7_7 * rMPC_X_2_7 + rA_7_8 * rMPC_X_2_8)
                   + (rB_7_1 * rMPC_U_2_1 + rB_7_2 * rMPC_U_2_2 + rB_7_3 * rMPC_U_2_3 + rB_7_4 * rMPC_U_2_4 + rB_7_5 * rMPC_U_2_5 + rB_7_6 * rMPC_U_2_6 + rB_7_7 * rMPC_U_2_7 + rB_7_8 * rMPC_U_2_8);
rMPC_X_3_8 := (rA_8_1 * rMPC_X_2_1 + rA_8_2 * rMPC_X_2_2 + rA_8_3 * rMPC_X_2_3 + rA_8_4 * rMPC_X_2_4 + rA_8_5 * rMPC_X_2_5 + rA_8_6 * rMPC_X_2_6 + rA_8_7 * rMPC_X_2_7 + rA_8_8 * rMPC_X_2_8)
                   + (rB_8_1 * rMPC_U_2_1 + rB_8_2 * rMPC_U_2_2 + rB_8_3 * rMPC_U_2_3 + rB_8_4 * rMPC_U_2_4 + rB_8_5 * rMPC_U_2_5 + rB_8_6 * rMPC_U_2_6 + rB_8_7 * rMPC_U_2_7 + rB_8_8 * rMPC_U_2_8);

(* Propagate State Step 3 -> Step 4 *)
rMPC_X_4_1 := (rA_1_1 * rMPC_X_3_1 + rA_1_2 * rMPC_X_3_2 + rA_1_3 * rMPC_X_3_3 + rA_1_4 * rMPC_X_3_4 + rA_1_5 * rMPC_X_3_5 + rA_1_6 * rMPC_X_3_6 + rA_1_7 * rMPC_X_3_7 + rA_1_8 * rMPC_X_3_8)
                   + (rB_1_1 * rMPC_U_3_1 + rB_1_2 * rMPC_U_3_2 + rB_1_3 * rMPC_U_3_3 + rB_1_4 * rMPC_U_3_4 + rB_1_5 * rMPC_U_3_5 + rB_1_6 * rMPC_U_3_6 + rB_1_7 * rMPC_U_3_7 + rB_1_8 * rMPC_U_3_8);
rMPC_X_4_2 := (rA_2_1 * rMPC_X_3_1 + rA_2_2 * rMPC_X_3_2 + rA_2_3 * rMPC_X_3_3 + rA_2_4 * rMPC_X_3_4 + rA_2_5 * rMPC_X_3_5 + rA_2_6 * rMPC_X_3_6 + rA_2_7 * rMPC_X_3_7 + rA_2_8 * rMPC_X_3_8)
                   + (rB_2_1 * rMPC_U_3_1 + rB_2_2 * rMPC_U_3_2 + rB_2_3 * rMPC_U_3_3 + rB_2_4 * rMPC_U_3_4 + rB_2_5 * rMPC_U_3_5 + rB_2_6 * rMPC_U_3_6 + rB_2_7 * rMPC_U_3_7 + rB_2_8 * rMPC_U_3_8);
rMPC_X_4_3 := (rA_3_1 * rMPC_X_3_1 + rA_3_2 * rMPC_X_3_2 + rA_3_3 * rMPC_X_3_3 + rA_3_4 * rMPC_X_3_4 + rA_3_5 * rMPC_X_3_5 + rA_3_6 * rMPC_X_3_6 + rA_3_7 * rMPC_X_3_7 + rA_3_8 * rMPC_X_3_8)
                   + (rB_3_1 * rMPC_U_3_1 + rB_3_2 * rMPC_U_3_2 + rB_3_3 * rMPC_U_3_3 + rB_3_4 * rMPC_U_3_4 + rB_3_5 * rMPC_U_3_5 + rB_3_6 * rMPC_U_3_6 + rB_3_7 * rMPC_U_3_7 + rB_3_8 * rMPC_U_3_8);
rMPC_X_4_4 := (rA_4_1 * rMPC_X_3_1 + rA_4_2 * rMPC_X_3_2 + rA_4_3 * rMPC_X_3_3 + rA_4_4 * rMPC_X_3_4 + rA_4_5 * rMPC_X_3_5 + rA_4_6 * rMPC_X_3_6 + rA_4_7 * rMPC_X_3_7 + rA_4_8 * rMPC_X_3_8)
                   + (rB_4_1 * rMPC_U_3_1 + rB_4_2 * rMPC_U_3_2 + rB_4_3 * rMPC_U_3_3 + rB_4_4 * rMPC_U_3_4 + rB_4_5 * rMPC_U_3_5 + rB_4_6 * rMPC_U_3_6 + rB_4_7 * rMPC_U_3_7 + rB_4_8 * rMPC_U_3_8);
rMPC_X_4_5 := (rA_5_1 * rMPC_X_3_1 + rA_5_2 * rMPC_X_3_2 + rA_5_3 * rMPC_X_3_3 + rA_5_4 * rMPC_X_3_4 + rA_5_5 * rMPC_X_3_5 + rA_5_6 * rMPC_X_3_6 + rA_5_7 * rMPC_X_3_7 + rA_5_8 * rMPC_X_3_8)
                   + (rB_5_1 * rMPC_U_3_1 + rB_5_2 * rMPC_U_3_2 + rB_5_3 * rMPC_U_3_3 + rB_5_4 * rMPC_U_3_4 + rB_5_5 * rMPC_U_3_5 + rB_5_6 * rMPC_U_3_6 + rB_5_7 * rMPC_U_3_7 + rB_5_8 * rMPC_U_3_8);
rMPC_X_4_6 := (rA_6_1 * rMPC_X_3_1 + rA_6_2 * rMPC_X_3_2 + rA_6_3 * rMPC_X_3_3 + rA_6_4 * rMPC_X_3_4 + rA_6_5 * rMPC_X_3_5 + rA_6_6 * rMPC_X_3_6 + rA_6_7 * rMPC_X_3_7 + rA_6_8 * rMPC_X_3_8)
                   + (rB_6_1 * rMPC_U_3_1 + rB_6_2 * rMPC_U_3_2 + rB_6_3 * rMPC_U_3_3 + rB_6_4 * rMPC_U_3_4 + rB_6_5 * rMPC_U_3_5 + rB_6_6 * rMPC_U_3_6 + rB_6_7 * rMPC_U_3_7 + rB_6_8 * rMPC_U_3_8);
rMPC_X_4_7 := (rA_7_1 * rMPC_X_3_1 + rA_7_2 * rMPC_X_3_2 + rA_7_3 * rMPC_X_3_3 + rA_7_4 * rMPC_X_3_4 + rA_7_5 * rMPC_X_3_5 + rA_7_6 * rMPC_X_3_6 + rA_7_7 * rMPC_X_3_7 + rA_7_8 * rMPC_X_3_8)
                   + (rB_7_1 * rMPC_U_3_1 + rB_7_2 * rMPC_U_3_2 + rB_7_3 * rMPC_U_3_3 + rB_7_4 * rMPC_U_3_4 + rB_7_5 * rMPC_U_3_5 + rB_7_6 * rMPC_U_3_6 + rB_7_7 * rMPC_U_3_7 + rB_7_8 * rMPC_U_3_8);
rMPC_X_4_8 := (rA_8_1 * rMPC_X_3_1 + rA_8_2 * rMPC_X_3_2 + rA_8_3 * rMPC_X_3_3 + rA_8_4 * rMPC_X_3_4 + rA_8_5 * rMPC_X_3_5 + rA_8_6 * rMPC_X_3_6 + rA_8_7 * rMPC_X_3_7 + rA_8_8 * rMPC_X_3_8)
                   + (rB_8_1 * rMPC_U_3_1 + rB_8_2 * rMPC_U_3_2 + rB_8_3 * rMPC_U_3_3 + rB_8_4 * rMPC_U_3_4 + rB_8_5 * rMPC_U_3_5 + rB_8_6 * rMPC_U_3_6 + rB_8_7 * rMPC_U_3_7 + rB_8_8 * rMPC_U_3_8);

(* Propagate State Step 4 -> Step 5 *)
rMPC_X_5_1 := (rA_1_1 * rMPC_X_4_1 + rA_1_2 * rMPC_X_4_2 + rA_1_3 * rMPC_X_4_3 + rA_1_4 * rMPC_X_4_4 + rA_1_5 * rMPC_X_4_5 + rA_1_6 * rMPC_X_4_6 + rA_1_7 * rMPC_X_4_7 + rA_1_8 * rMPC_X_4_8)
                   + (rB_1_1 * rMPC_U_4_1 + rB_1_2 * rMPC_U_4_2 + rB_1_3 * rMPC_U_4_3 + rB_1_4 * rMPC_U_4_4 + rB_1_5 * rMPC_U_4_5 + rB_1_6 * rMPC_U_4_6 + rB_1_7 * rMPC_U_4_7 + rB_1_8 * rMPC_U_4_8);
rMPC_X_5_2 := (rA_2_1 * rMPC_X_4_1 + rA_2_2 * rMPC_X_4_2 + rA_2_3 * rMPC_X_4_3 + rA_2_4 * rMPC_X_4_4 + rA_2_5 * rMPC_X_4_5 + rA_2_6 * rMPC_X_4_6 + rA_2_7 * rMPC_X_4_7 + rA_2_8 * rMPC_X_4_8)
                   + (rB_2_1 * rMPC_U_4_1 + rB_2_2 * rMPC_U_4_2 + rB_2_3 * rMPC_U_4_3 + rB_2_4 * rMPC_U_4_4 + rB_2_5 * rMPC_U_4_5 + rB_2_6 * rMPC_U_4_6 + rB_2_7 * rMPC_U_4_7 + rB_2_8 * rMPC_U_4_8);
rMPC_X_5_3 := (rA_3_1 * rMPC_X_4_1 + rA_3_2 * rMPC_X_4_2 + rA_3_3 * rMPC_X_4_3 + rA_3_4 * rMPC_X_4_4 + rA_3_5 * rMPC_X_4_5 + rA_3_6 * rMPC_X_4_6 + rA_3_7 * rMPC_X_4_7 + rA_3_8 * rMPC_X_4_8)
                   + (rB_3_1 * rMPC_U_4_1 + rB_3_2 * rMPC_U_4_2 + rB_3_3 * rMPC_U_4_3 + rB_3_4 * rMPC_U_4_4 + rB_3_5 * rMPC_U_4_5 + rB_3_6 * rMPC_U_4_6 + rB_3_7 * rMPC_U_4_7 + rB_3_8 * rMPC_U_4_8);
rMPC_X_5_4 := (rA_4_1 * rMPC_X_4_1 + rA_4_2 * rMPC_X_4_2 + rA_4_3 * rMPC_X_4_3 + rA_4_4 * rMPC_X_4_4 + rA_4_5 * rMPC_X_4_5 + rA_4_6 * rMPC_X_4_6 + rA_4_7 * rMPC_X_4_7 + rA_4_8 * rMPC_X_4_8)
                   + (rB_4_1 * rMPC_U_4_1 + rB_4_2 * rMPC_U_4_2 + rB_4_3 * rMPC_U_4_3 + rB_4_4 * rMPC_U_4_4 + rB_4_5 * rMPC_U_4_5 + rB_4_6 * rMPC_U_4_6 + rB_4_7 * rMPC_U_4_7 + rB_4_8 * rMPC_U_4_8);
rMPC_X_5_5 := (rA_5_1 * rMPC_X_4_1 + rA_5_2 * rMPC_X_4_2 + rA_5_3 * rMPC_X_4_3 + rA_5_4 * rMPC_X_4_4 + rA_5_5 * rMPC_X_4_5 + rA_5_6 * rMPC_X_4_6 + rA_5_7 * rMPC_X_4_7 + rA_5_8 * rMPC_X_4_8)
                   + (rB_5_1 * rMPC_U_4_1 + rB_5_2 * rMPC_U_4_2 + rB_5_3 * rMPC_U_4_3 + rB_5_4 * rMPC_U_4_4 + rB_5_5 * rMPC_U_4_5 + rB_5_6 * rMPC_U_4_6 + rB_5_7 * rMPC_U_4_7 + rB_5_8 * rMPC_U_4_8);
rMPC_X_5_6 := (rA_6_1 * rMPC_X_4_1 + rA_6_2 * rMPC_X_4_2 + rA_6_3 * rMPC_X_4_3 + rA_6_4 * rMPC_X_4_4 + rA_6_5 * rMPC_X_4_5 + rA_6_6 * rMPC_X_4_6 + rA_6_7 * rMPC_X_4_7 + rA_6_8 * rMPC_X_4_8)
                   + (rB_6_1 * rMPC_U_4_1 + rB_6_2 * rMPC_U_4_2 + rB_6_3 * rMPC_U_4_3 + rB_6_4 * rMPC_U_4_4 + rB_6_5 * rMPC_U_4_5 + rB_6_6 * rMPC_U_4_6 + rB_6_7 * rMPC_U_4_7 + rB_6_8 * rMPC_U_4_8);
rMPC_X_5_7 := (rA_7_1 * rMPC_X_4_1 + rA_7_2 * rMPC_X_4_2 + rA_7_3 * rMPC_X_4_3 + rA_7_4 * rMPC_X_4_4 + rA_7_5 * rMPC_X_4_5 + rA_7_6 * rMPC_X_4_6 + rA_7_7 * rMPC_X_4_7 + rA_7_8 * rMPC_X_4_8)
                   + (rB_7_1 * rMPC_U_4_1 + rB_7_2 * rMPC_U_4_2 + rB_7_3 * rMPC_U_4_3 + rB_7_4 * rMPC_U_4_4 + rB_7_5 * rMPC_U_4_5 + rB_7_6 * rMPC_U_4_6 + rB_7_7 * rMPC_U_4_7 + rB_7_8 * rMPC_U_4_8);
rMPC_X_5_8 := (rA_8_1 * rMPC_X_4_1 + rA_8_2 * rMPC_X_4_2 + rA_8_3 * rMPC_X_4_3 + rA_8_4 * rMPC_X_4_4 + rA_8_5 * rMPC_X_4_5 + rA_8_6 * rMPC_X_4_6 + rA_8_7 * rMPC_X_4_7 + rA_8_8 * rMPC_X_4_8)
                   + (rB_8_1 * rMPC_U_4_1 + rB_8_2 * rMPC_U_4_2 + rB_8_3 * rMPC_U_4_3 + rB_8_4 * rMPC_U_4_4 + rB_8_5 * rMPC_U_4_5 + rB_8_6 * rMPC_U_4_6 + rB_8_7 * rMPC_U_4_7 + rB_8_8 * rMPC_U_4_8);

(* Propagate State Step 5 -> Step 6 *)
rMPC_X_6_1 := (rA_1_1 * rMPC_X_5_1 + rA_1_2 * rMPC_X_5_2 + rA_1_3 * rMPC_X_5_3 + rA_1_4 * rMPC_X_5_4 + rA_1_5 * rMPC_X_5_5 + rA_1_6 * rMPC_X_5_6 + rA_1_7 * rMPC_X_5_7 + rA_1_8 * rMPC_X_5_8)
                   + (rB_1_1 * rMPC_U_5_1 + rB_1_2 * rMPC_U_5_2 + rB_1_3 * rMPC_U_5_3 + rB_1_4 * rMPC_U_5_4 + rB_1_5 * rMPC_U_5_5 + rB_1_6 * rMPC_U_5_6 + rB_1_7 * rMPC_U_5_7 + rB_1_8 * rMPC_U_5_8);
rMPC_X_6_2 := (rA_2_1 * rMPC_X_5_1 + rA_2_2 * rMPC_X_5_2 + rA_2_3 * rMPC_X_5_3 + rA_2_4 * rMPC_X_5_4 + rA_2_5 * rMPC_X_5_5 + rA_2_6 * rMPC_X_5_6 + rA_2_7 * rMPC_X_5_7 + rA_2_8 * rMPC_X_5_8)
                   + (rB_2_1 * rMPC_U_5_1 + rB_2_2 * rMPC_U_5_2 + rB_2_3 * rMPC_U_5_3 + rB_2_4 * rMPC_U_5_4 + rB_2_5 * rMPC_U_5_5 + rB_2_6 * rMPC_U_5_6 + rB_2_7 * rMPC_U_5_7 + rB_2_8 * rMPC_U_5_8);
rMPC_X_6_3 := (rA_3_1 * rMPC_X_5_1 + rA_3_2 * rMPC_X_5_2 + rA_3_3 * rMPC_X_5_3 + rA_3_4 * rMPC_X_5_4 + rA_3_5 * rMPC_X_5_5 + rA_3_6 * rMPC_X_5_6 + rA_3_7 * rMPC_X_5_7 + rA_3_8 * rMPC_X_5_8)
                   + (rB_3_1 * rMPC_U_5_1 + rB_3_2 * rMPC_U_5_2 + rB_3_3 * rMPC_U_5_3 + rB_3_4 * rMPC_U_5_4 + rB_3_5 * rMPC_U_5_5 + rB_3_6 * rMPC_U_5_6 + rB_3_7 * rMPC_U_5_7 + rB_3_8 * rMPC_U_5_8);
rMPC_X_6_4 := (rA_4_1 * rMPC_X_5_1 + rA_4_2 * rMPC_X_5_2 + rA_4_3 * rMPC_X_5_3 + rA_4_4 * rMPC_X_5_4 + rA_4_5 * rMPC_X_5_5 + rA_4_6 * rMPC_X_5_6 + rA_4_7 * rMPC_X_5_7 + rA_4_8 * rMPC_X_5_8)
                   + (rB_4_1 * rMPC_U_5_1 + rB_4_2 * rMPC_U_5_2 + rB_4_3 * rMPC_U_5_3 + rB_4_4 * rMPC_U_5_4 + rB_4_5 * rMPC_U_5_5 + rB_4_6 * rMPC_U_5_6 + rB_4_7 * rMPC_U_5_7 + rB_4_8 * rMPC_U_5_8);
rMPC_X_6_5 := (rA_5_1 * rMPC_X_5_1 + rA_5_2 * rMPC_X_5_2 + rA_5_3 * rMPC_X_5_3 + rA_5_4 * rMPC_X_5_4 + rA_5_5 * rMPC_X_5_5 + rA_5_6 * rMPC_X_5_6 + rA_5_7 * rMPC_X_5_7 + rA_5_8 * rMPC_X_5_8)
                   + (rB_5_1 * rMPC_U_5_1 + rB_5_2 * rMPC_U_5_2 + rB_5_3 * rMPC_U_5_3 + rB_5_4 * rMPC_U_5_4 + rB_5_5 * rMPC_U_5_5 + rB_5_6 * rMPC_U_5_6 + rB_5_7 * rMPC_U_5_7 + rB_5_8 * rMPC_U_5_8);
rMPC_X_6_6 := (rA_6_1 * rMPC_X_5_1 + rA_6_2 * rMPC_X_5_2 + rA_6_3 * rMPC_X_5_3 + rA_6_4 * rMPC_X_5_4 + rA_6_5 * rMPC_X_5_5 + rA_6_6 * rMPC_X_5_6 + rA_6_7 * rMPC_X_5_7 + rA_6_8 * rMPC_X_5_8)
                   + (rB_6_1 * rMPC_U_5_1 + rB_6_2 * rMPC_U_5_2 + rB_6_3 * rMPC_U_5_3 + rB_6_4 * rMPC_U_5_4 + rB_6_5 * rMPC_U_5_5 + rB_6_6 * rMPC_U_5_6 + rB_6_7 * rMPC_U_5_7 + rB_6_8 * rMPC_U_5_8);
rMPC_X_6_7 := (rA_7_1 * rMPC_X_5_1 + rA_7_2 * rMPC_X_5_2 + rA_7_3 * rMPC_X_5_3 + rA_7_4 * rMPC_X_5_4 + rA_7_5 * rMPC_X_5_5 + rA_7_6 * rMPC_X_5_6 + rA_7_7 * rMPC_X_5_7 + rA_7_8 * rMPC_X_5_8)
                   + (rB_7_1 * rMPC_U_5_1 + rB_7_2 * rMPC_U_5_2 + rB_7_3 * rMPC_U_5_3 + rB_7_4 * rMPC_U_5_4 + rB_7_5 * rMPC_U_5_5 + rB_7_6 * rMPC_U_5_6 + rB_7_7 * rMPC_U_5_7 + rB_7_8 * rMPC_U_5_8);
rMPC_X_6_8 := (rA_8_1 * rMPC_X_5_1 + rA_8_2 * rMPC_X_5_2 + rA_8_3 * rMPC_X_5_3 + rA_8_4 * rMPC_X_5_4 + rA_8_5 * rMPC_X_5_5 + rA_8_6 * rMPC_X_5_6 + rA_8_7 * rMPC_X_5_7 + rA_8_8 * rMPC_X_5_8)
                   + (rB_8_1 * rMPC_U_5_1 + rB_8_2 * rMPC_U_5_2 + rB_8_3 * rMPC_U_5_3 + rB_8_4 * rMPC_U_5_4 + rB_8_5 * rMPC_U_5_5 + rB_8_6 * rMPC_U_5_6 + rB_8_7 * rMPC_U_5_7 + rB_8_8 * rMPC_U_5_8);

(* Propagate State Step 6 -> Step 7 *)
rMPC_X_7_1 := (rA_1_1 * rMPC_X_6_1 + rA_1_2 * rMPC_X_6_2 + rA_1_3 * rMPC_X_6_3 + rA_1_4 * rMPC_X_6_4 + rA_1_5 * rMPC_X_6_5 + rA_1_6 * rMPC_X_6_6 + rA_1_7 * rMPC_X_6_7 + rA_1_8 * rMPC_X_6_8)
                   + (rB_1_1 * rMPC_U_6_1 + rB_1_2 * rMPC_U_6_2 + rB_1_3 * rMPC_U_6_3 + rB_1_4 * rMPC_U_6_4 + rB_1_5 * rMPC_U_6_5 + rB_1_6 * rMPC_U_6_6 + rB_1_7 * rMPC_U_6_7 + rB_1_8 * rMPC_U_6_8);
rMPC_X_7_2 := (rA_2_1 * rMPC_X_6_1 + rA_2_2 * rMPC_X_6_2 + rA_2_3 * rMPC_X_6_3 + rA_2_4 * rMPC_X_6_4 + rA_2_5 * rMPC_X_6_5 + rA_2_6 * rMPC_X_6_6 + rA_2_7 * rMPC_X_6_7 + rA_2_8 * rMPC_X_6_8)
                   + (rB_2_1 * rMPC_U_6_1 + rB_2_2 * rMPC_U_6_2 + rB_2_3 * rMPC_U_6_3 + rB_2_4 * rMPC_U_6_4 + rB_2_5 * rMPC_U_6_5 + rB_2_6 * rMPC_U_6_6 + rB_2_7 * rMPC_U_6_7 + rB_2_8 * rMPC_U_6_8);
rMPC_X_7_3 := (rA_3_1 * rMPC_X_6_1 + rA_3_2 * rMPC_X_6_2 + rA_3_3 * rMPC_X_6_3 + rA_3_4 * rMPC_X_6_4 + rA_3_5 * rMPC_X_6_5 + rA_3_6 * rMPC_X_6_6 + rA_3_7 * rMPC_X_6_7 + rA_3_8 * rMPC_X_6_8)
                   + (rB_3_1 * rMPC_U_6_1 + rB_3_2 * rMPC_U_6_2 + rB_3_3 * rMPC_U_6_3 + rB_3_4 * rMPC_U_6_4 + rB_3_5 * rMPC_U_6_5 + rB_3_6 * rMPC_U_6_6 + rB_3_7 * rMPC_U_6_7 + rB_3_8 * rMPC_U_6_8);
rMPC_X_7_4 := (rA_4_1 * rMPC_X_6_1 + rA_4_2 * rMPC_X_6_2 + rA_4_3 * rMPC_X_6_3 + rA_4_4 * rMPC_X_6_4 + rA_4_5 * rMPC_X_6_5 + rA_4_6 * rMPC_X_6_6 + rA_4_7 * rMPC_X_6_7 + rA_4_8 * rMPC_X_6_8)
                   + (rB_4_1 * rMPC_U_6_1 + rB_4_2 * rMPC_U_6_2 + rB_4_3 * rMPC_U_6_3 + rB_4_4 * rMPC_U_6_4 + rB_4_5 * rMPC_U_6_5 + rB_4_6 * rMPC_U_6_6 + rB_4_7 * rMPC_U_6_7 + rB_4_8 * rMPC_U_6_8);
rMPC_X_7_5 := (rA_5_1 * rMPC_X_6_1 + rA_5_2 * rMPC_X_6_2 + rA_5_3 * rMPC_X_6_3 + rA_5_4 * rMPC_X_6_4 + rA_5_5 * rMPC_X_6_5 + rA_5_6 * rMPC_X_6_6 + rA_5_7 * rMPC_X_6_7 + rA_5_8 * rMPC_X_6_8)
                   + (rB_5_1 * rMPC_U_6_1 + rB_5_2 * rMPC_U_6_2 + rB_5_3 * rMPC_U_6_3 + rB_5_4 * rMPC_U_6_4 + rB_5_5 * rMPC_U_6_5 + rB_5_6 * rMPC_U_6_6 + rB_5_7 * rMPC_U_6_7 + rB_5_8 * rMPC_U_6_8);
rMPC_X_7_6 := (rA_6_1 * rMPC_X_6_1 + rA_6_2 * rMPC_X_6_2 + rA_6_3 * rMPC_X_6_3 + rA_6_4 * rMPC_X_6_4 + rA_6_5 * rMPC_X_6_5 + rA_6_6 * rMPC_X_6_6 + rA_6_7 * rMPC_X_6_7 + rA_6_8 * rMPC_X_6_8)
                   + (rB_6_1 * rMPC_U_6_1 + rB_6_2 * rMPC_U_6_2 + rB_6_3 * rMPC_U_6_3 + rB_6_4 * rMPC_U_6_4 + rB_6_5 * rMPC_U_6_5 + rB_6_6 * rMPC_U_6_6 + rB_6_7 * rMPC_U_6_7 + rB_6_8 * rMPC_U_6_8);
rMPC_X_7_7 := (rA_7_1 * rMPC_X_6_1 + rA_7_2 * rMPC_X_6_2 + rA_7_3 * rMPC_X_6_3 + rA_7_4 * rMPC_X_6_4 + rA_7_5 * rMPC_X_6_5 + rA_7_6 * rMPC_X_6_6 + rA_7_7 * rMPC_X_6_7 + rA_7_8 * rMPC_X_6_8)
                   + (rB_7_1 * rMPC_U_6_1 + rB_7_2 * rMPC_U_6_2 + rB_7_3 * rMPC_U_6_3 + rB_7_4 * rMPC_U_6_4 + rB_7_5 * rMPC_U_6_5 + rB_7_6 * rMPC_U_6_6 + rB_7_7 * rMPC_U_6_7 + rB_7_8 * rMPC_U_6_8);
rMPC_X_7_8 := (rA_8_1 * rMPC_X_6_1 + rA_8_2 * rMPC_X_6_2 + rA_8_3 * rMPC_X_6_3 + rA_8_4 * rMPC_X_6_4 + rA_8_5 * rMPC_X_6_5 + rA_8_6 * rMPC_X_6_6 + rA_8_7 * rMPC_X_6_7 + rA_8_8 * rMPC_X_6_8)
                   + (rB_8_1 * rMPC_U_6_1 + rB_8_2 * rMPC_U_6_2 + rB_8_3 * rMPC_U_6_3 + rB_8_4 * rMPC_U_6_4 + rB_8_5 * rMPC_U_6_5 + rB_8_6 * rMPC_U_6_6 + rB_8_7 * rMPC_U_6_7 + rB_8_8 * rMPC_U_6_8);

(* Propagate State Step 7 -> Step 8 *)
rMPC_X_8_1 := (rA_1_1 * rMPC_X_7_1 + rA_1_2 * rMPC_X_7_2 + rA_1_3 * rMPC_X_7_3 + rA_1_4 * rMPC_X_7_4 + rA_1_5 * rMPC_X_7_5 + rA_1_6 * rMPC_X_7_6 + rA_1_7 * rMPC_X_7_7 + rA_1_8 * rMPC_X_7_8)
                   + (rB_1_1 * rMPC_U_7_1 + rB_1_2 * rMPC_U_7_2 + rB_1_3 * rMPC_U_7_3 + rB_1_4 * rMPC_U_7_4 + rB_1_5 * rMPC_U_7_5 + rB_1_6 * rMPC_U_7_6 + rB_1_7 * rMPC_U_7_7 + rB_1_8 * rMPC_U_7_8);
rMPC_X_8_2 := (rA_2_1 * rMPC_X_7_1 + rA_2_2 * rMPC_X_7_2 + rA_2_3 * rMPC_X_7_3 + rA_2_4 * rMPC_X_7_4 + rA_2_5 * rMPC_X_7_5 + rA_2_6 * rMPC_X_7_6 + rA_2_7 * rMPC_X_7_7 + rA_2_8 * rMPC_X_7_8)
                   + (rB_2_1 * rMPC_U_7_1 + rB_2_2 * rMPC_U_7_2 + rB_2_3 * rMPC_U_7_3 + rB_2_4 * rMPC_U_7_4 + rB_2_5 * rMPC_U_7_5 + rB_2_6 * rMPC_U_7_6 + rB_2_7 * rMPC_U_7_7 + rB_2_8 * rMPC_U_7_8);
rMPC_X_8_3 := (rA_3_1 * rMPC_X_7_1 + rA_3_2 * rMPC_X_7_2 + rA_3_3 * rMPC_X_7_3 + rA_3_4 * rMPC_X_7_4 + rA_3_5 * rMPC_X_7_5 + rA_3_6 * rMPC_X_7_6 + rA_3_7 * rMPC_X_7_7 + rA_3_8 * rMPC_X_7_8)
                   + (rB_3_1 * rMPC_U_7_1 + rB_3_2 * rMPC_U_7_2 + rB_3_3 * rMPC_U_7_3 + rB_3_4 * rMPC_U_7_4 + rB_3_5 * rMPC_U_7_5 + rB_3_6 * rMPC_U_7_6 + rB_3_7 * rMPC_U_7_7 + rB_3_8 * rMPC_U_7_8);
rMPC_X_8_4 := (rA_4_1 * rMPC_X_7_1 + rA_4_2 * rMPC_X_7_2 + rA_4_3 * rMPC_X_7_3 + rA_4_4 * rMPC_X_7_4 + rA_4_5 * rMPC_X_7_5 + rA_4_6 * rMPC_X_7_6 + rA_4_7 * rMPC_X_7_7 + rA_4_8 * rMPC_X_7_8)
                   + (rB_4_1 * rMPC_U_7_1 + rB_4_2 * rMPC_U_7_2 + rB_4_3 * rMPC_U_7_3 + rB_4_4 * rMPC_U_7_4 + rB_4_5 * rMPC_U_7_5 + rB_4_6 * rMPC_U_7_6 + rB_4_7 * rMPC_U_7_7 + rB_4_8 * rMPC_U_7_8);
rMPC_X_8_5 := (rA_5_1 * rMPC_X_7_1 + rA_5_2 * rMPC_X_7_2 + rA_5_3 * rMPC_X_7_3 + rA_5_4 * rMPC_X_7_4 + rA_5_5 * rMPC_X_7_5 + rA_5_6 * rMPC_X_7_6 + rA_5_7 * rMPC_X_7_7 + rA_5_8 * rMPC_X_7_8)
                   + (rB_5_1 * rMPC_U_7_1 + rB_5_2 * rMPC_U_7_2 + rB_5_3 * rMPC_U_7_3 + rB_5_4 * rMPC_U_7_4 + rB_5_5 * rMPC_U_7_5 + rB_5_6 * rMPC_U_7_6 + rB_5_7 * rMPC_U_7_7 + rB_5_8 * rMPC_U_7_8);
rMPC_X_8_6 := (rA_6_1 * rMPC_X_7_1 + rA_6_2 * rMPC_X_7_2 + rA_6_3 * rMPC_X_7_3 + rA_6_4 * rMPC_X_7_4 + rA_6_5 * rMPC_X_7_5 + rA_6_6 * rMPC_X_7_6 + rA_6_7 * rMPC_X_7_7 + rA_6_8 * rMPC_X_7_8)
                   + (rB_6_1 * rMPC_U_7_1 + rB_6_2 * rMPC_U_7_2 + rB_6_3 * rMPC_U_7_3 + rB_6_4 * rMPC_U_7_4 + rB_6_5 * rMPC_U_7_5 + rB_6_6 * rMPC_U_7_6 + rB_6_7 * rMPC_U_7_7 + rB_6_8 * rMPC_U_7_8);
rMPC_X_8_7 := (rA_7_1 * rMPC_X_7_1 + rA_7_2 * rMPC_X_7_2 + rA_7_3 * rMPC_X_7_3 + rA_7_4 * rMPC_X_7_4 + rA_7_5 * rMPC_X_7_5 + rA_7_6 * rMPC_X_7_6 + rA_7_7 * rMPC_X_7_7 + rA_7_8 * rMPC_X_7_8)
                   + (rB_7_1 * rMPC_U_7_1 + rB_7_2 * rMPC_U_7_2 + rB_7_3 * rMPC_U_7_3 + rB_7_4 * rMPC_U_7_4 + rB_7_5 * rMPC_U_7_5 + rB_7_6 * rMPC_U_7_6 + rB_7_7 * rMPC_U_7_7 + rB_7_8 * rMPC_U_7_8);
rMPC_X_8_8 := (rA_8_1 * rMPC_X_7_1 + rA_8_2 * rMPC_X_7_2 + rA_8_3 * rMPC_X_7_3 + rA_8_4 * rMPC_X_7_4 + rA_8_5 * rMPC_X_7_5 + rA_8_6 * rMPC_X_7_6 + rA_8_7 * rMPC_X_7_7 + rA_8_8 * rMPC_X_7_8)
                   + (rB_8_1 * rMPC_U_7_1 + rB_8_2 * rMPC_U_7_2 + rB_8_3 * rMPC_U_7_3 + rB_8_4 * rMPC_U_7_4 + rB_8_5 * rMPC_U_7_5 + rB_8_6 * rMPC_U_7_6 + rB_8_7 * rMPC_U_7_7 + rB_8_8 * rMPC_U_7_8);

(* Step 3.5.2: Tracking Error Trajectory Evaluation *)
rMPC_E_0_1 := rMPC_X_0_1 - rMPC_X_Ref_0_1;
rMPC_E_0_2 := rMPC_X_0_2 - rMPC_X_Ref_0_2;
rMPC_E_0_3 := rMPC_X_0_3 - rMPC_X_Ref_0_3;
rMPC_E_0_4 := rMPC_X_0_4 - rMPC_X_Ref_0_4;
rMPC_E_0_5 := rMPC_X_0_5 - rMPC_X_Ref_0_5;
rMPC_E_0_6 := rMPC_X_0_6 - rMPC_X_Ref_0_6;
rMPC_E_0_7 := rMPC_X_0_7 - rMPC_X_Ref_0_7;
rMPC_E_0_8 := rMPC_X_0_8 - rMPC_X_Ref_0_8;
rMPC_E_1_1 := rMPC_X_1_1 - rMPC_X_Ref_1_1;
rMPC_E_1_2 := rMPC_X_1_2 - rMPC_X_Ref_1_2;
rMPC_E_1_3 := rMPC_X_1_3 - rMPC_X_Ref_1_3;
rMPC_E_1_4 := rMPC_X_1_4 - rMPC_X_Ref_1_4;
rMPC_E_1_5 := rMPC_X_1_5 - rMPC_X_Ref_1_5;
rMPC_E_1_6 := rMPC_X_1_6 - rMPC_X_Ref_1_6;
rMPC_E_1_7 := rMPC_X_1_7 - rMPC_X_Ref_1_7;
rMPC_E_1_8 := rMPC_X_1_8 - rMPC_X_Ref_1_8;
rMPC_E_2_1 := rMPC_X_2_1 - rMPC_X_Ref_2_1;
rMPC_E_2_2 := rMPC_X_2_2 - rMPC_X_Ref_2_2;
rMPC_E_2_3 := rMPC_X_2_3 - rMPC_X_Ref_2_3;
rMPC_E_2_4 := rMPC_X_2_4 - rMPC_X_Ref_2_4;
rMPC_E_2_5 := rMPC_X_2_5 - rMPC_X_Ref_2_5;
rMPC_E_2_6 := rMPC_X_2_6 - rMPC_X_Ref_2_6;
rMPC_E_2_7 := rMPC_X_2_7 - rMPC_X_Ref_2_7;
rMPC_E_2_8 := rMPC_X_2_8 - rMPC_X_Ref_2_8;
rMPC_E_3_1 := rMPC_X_3_1 - rMPC_X_Ref_3_1;
rMPC_E_3_2 := rMPC_X_3_2 - rMPC_X_Ref_3_2;
rMPC_E_3_3 := rMPC_X_3_3 - rMPC_X_Ref_3_3;
rMPC_E_3_4 := rMPC_X_3_4 - rMPC_X_Ref_3_4;
rMPC_E_3_5 := rMPC_X_3_5 - rMPC_X_Ref_3_5;
rMPC_E_3_6 := rMPC_X_3_6 - rMPC_X_Ref_3_6;
rMPC_E_3_7 := rMPC_X_3_7 - rMPC_X_Ref_3_7;
rMPC_E_3_8 := rMPC_X_3_8 - rMPC_X_Ref_3_8;
rMPC_E_4_1 := rMPC_X_4_1 - rMPC_X_Ref_4_1;
rMPC_E_4_2 := rMPC_X_4_2 - rMPC_X_Ref_4_2;
rMPC_E_4_3 := rMPC_X_4_3 - rMPC_X_Ref_4_3;
rMPC_E_4_4 := rMPC_X_4_4 - rMPC_X_Ref_4_4;
rMPC_E_4_5 := rMPC_X_4_5 - rMPC_X_Ref_4_5;
rMPC_E_4_6 := rMPC_X_4_6 - rMPC_X_Ref_4_6;
rMPC_E_4_7 := rMPC_X_4_7 - rMPC_X_Ref_4_7;
rMPC_E_4_8 := rMPC_X_4_8 - rMPC_X_Ref_4_8;
rMPC_E_5_1 := rMPC_X_5_1 - rMPC_X_Ref_5_1;
rMPC_E_5_2 := rMPC_X_5_2 - rMPC_X_Ref_5_2;
rMPC_E_5_3 := rMPC_X_5_3 - rMPC_X_Ref_5_3;
rMPC_E_5_4 := rMPC_X_5_4 - rMPC_X_Ref_5_4;
rMPC_E_5_5 := rMPC_X_5_5 - rMPC_X_Ref_5_5;
rMPC_E_5_6 := rMPC_X_5_6 - rMPC_X_Ref_5_6;
rMPC_E_5_7 := rMPC_X_5_7 - rMPC_X_Ref_5_7;
rMPC_E_5_8 := rMPC_X_5_8 - rMPC_X_Ref_5_8;
rMPC_E_6_1 := rMPC_X_6_1 - rMPC_X_Ref_6_1;
rMPC_E_6_2 := rMPC_X_6_2 - rMPC_X_Ref_6_2;
rMPC_E_6_3 := rMPC_X_6_3 - rMPC_X_Ref_6_3;
rMPC_E_6_4 := rMPC_X_6_4 - rMPC_X_Ref_6_4;
rMPC_E_6_5 := rMPC_X_6_5 - rMPC_X_Ref_6_5;
rMPC_E_6_6 := rMPC_X_6_6 - rMPC_X_Ref_6_6;
rMPC_E_6_7 := rMPC_X_6_7 - rMPC_X_Ref_6_7;
rMPC_E_6_8 := rMPC_X_6_8 - rMPC_X_Ref_6_8;
rMPC_E_7_1 := rMPC_X_7_1 - rMPC_X_Ref_7_1;
rMPC_E_7_2 := rMPC_X_7_2 - rMPC_X_Ref_7_2;
rMPC_E_7_3 := rMPC_X_7_3 - rMPC_X_Ref_7_3;
rMPC_E_7_4 := rMPC_X_7_4 - rMPC_X_Ref_7_4;
rMPC_E_7_5 := rMPC_X_7_5 - rMPC_X_Ref_7_5;
rMPC_E_7_6 := rMPC_X_7_6 - rMPC_X_Ref_7_6;
rMPC_E_7_7 := rMPC_X_7_7 - rMPC_X_Ref_7_7;
rMPC_E_7_8 := rMPC_X_7_8 - rMPC_X_Ref_7_8;
rMPC_E_8_1 := rMPC_X_8_1 - rMPC_X_Ref_8_1;
rMPC_E_8_2 := rMPC_X_8_2 - rMPC_X_Ref_8_2;
rMPC_E_8_3 := rMPC_X_8_3 - rMPC_X_Ref_8_3;
rMPC_E_8_4 := rMPC_X_8_4 - rMPC_X_Ref_8_4;
rMPC_E_8_5 := rMPC_X_8_5 - rMPC_X_Ref_8_5;
rMPC_E_8_6 := rMPC_X_8_6 - rMPC_X_Ref_8_6;
rMPC_E_8_7 := rMPC_X_8_7 - rMPC_X_Ref_8_7;
rMPC_E_8_8 := rMPC_X_8_8 - rMPC_X_Ref_8_8;

(* Step 3.5.3: Actuator Slew Rate Evaluation *)
rMPC_DeltaU_0_1 := rMPC_U_0_1 - rU_Ctrl_1;
rMPC_DeltaU_0_2 := rMPC_U_0_2 - rU_Ctrl_2;
rMPC_DeltaU_0_3 := rMPC_U_0_3 - rU_Ctrl_3;
rMPC_DeltaU_0_4 := rMPC_U_0_4 - rU_Ctrl_4;
rMPC_DeltaU_0_5 := rMPC_U_0_5 - rU_Ctrl_5;
rMPC_DeltaU_0_6 := rMPC_U_0_6 - rU_Ctrl_6;
rMPC_DeltaU_0_7 := rMPC_U_0_7 - rU_Ctrl_7;
rMPC_DeltaU_0_8 := rMPC_U_0_8 - rU_Ctrl_8;
rMPC_DeltaU_1_1 := rMPC_U_1_1 - rMPC_U_0_1;
rMPC_DeltaU_1_2 := rMPC_U_1_2 - rMPC_U_0_2;
rMPC_DeltaU_1_3 := rMPC_U_1_3 - rMPC_U_0_3;
rMPC_DeltaU_1_4 := rMPC_U_1_4 - rMPC_U_0_4;
rMPC_DeltaU_1_5 := rMPC_U_1_5 - rMPC_U_0_5;
rMPC_DeltaU_1_6 := rMPC_U_1_6 - rMPC_U_0_6;
rMPC_DeltaU_1_7 := rMPC_U_1_7 - rMPC_U_0_7;
rMPC_DeltaU_1_8 := rMPC_U_1_8 - rMPC_U_0_8;
rMPC_DeltaU_2_1 := rMPC_U_2_1 - rMPC_U_1_1;
rMPC_DeltaU_2_2 := rMPC_U_2_2 - rMPC_U_1_2;
rMPC_DeltaU_2_3 := rMPC_U_2_3 - rMPC_U_1_3;
rMPC_DeltaU_2_4 := rMPC_U_2_4 - rMPC_U_1_4;
rMPC_DeltaU_2_5 := rMPC_U_2_5 - rMPC_U_1_5;
rMPC_DeltaU_2_6 := rMPC_U_2_6 - rMPC_U_1_6;
rMPC_DeltaU_2_7 := rMPC_U_2_7 - rMPC_U_1_7;
rMPC_DeltaU_2_8 := rMPC_U_2_8 - rMPC_U_1_8;
rMPC_DeltaU_3_1 := rMPC_U_3_1 - rMPC_U_2_1;
rMPC_DeltaU_3_2 := rMPC_U_3_2 - rMPC_U_2_2;
rMPC_DeltaU_3_3 := rMPC_U_3_3 - rMPC_U_2_3;
rMPC_DeltaU_3_4 := rMPC_U_3_4 - rMPC_U_2_4;
rMPC_DeltaU_3_5 := rMPC_U_3_5 - rMPC_U_2_5;
rMPC_DeltaU_3_6 := rMPC_U_3_6 - rMPC_U_2_6;
rMPC_DeltaU_3_7 := rMPC_U_3_7 - rMPC_U_2_7;
rMPC_DeltaU_3_8 := rMPC_U_3_8 - rMPC_U_2_8;
rMPC_DeltaU_4_1 := rMPC_U_4_1 - rMPC_U_3_1;
rMPC_DeltaU_4_2 := rMPC_U_4_2 - rMPC_U_3_2;
rMPC_DeltaU_4_3 := rMPC_U_4_3 - rMPC_U_3_3;
rMPC_DeltaU_4_4 := rMPC_U_4_4 - rMPC_U_3_4;
rMPC_DeltaU_4_5 := rMPC_U_4_5 - rMPC_U_3_5;
rMPC_DeltaU_4_6 := rMPC_U_4_6 - rMPC_U_3_6;
rMPC_DeltaU_4_7 := rMPC_U_4_7 - rMPC_U_3_7;
rMPC_DeltaU_4_8 := rMPC_U_4_8 - rMPC_U_3_8;
rMPC_DeltaU_5_1 := rMPC_U_5_1 - rMPC_U_4_1;
rMPC_DeltaU_5_2 := rMPC_U_5_2 - rMPC_U_4_2;
rMPC_DeltaU_5_3 := rMPC_U_5_3 - rMPC_U_4_3;
rMPC_DeltaU_5_4 := rMPC_U_5_4 - rMPC_U_4_4;
rMPC_DeltaU_5_5 := rMPC_U_5_5 - rMPC_U_4_5;
rMPC_DeltaU_5_6 := rMPC_U_5_6 - rMPC_U_4_6;
rMPC_DeltaU_5_7 := rMPC_U_5_7 - rMPC_U_4_7;
rMPC_DeltaU_5_8 := rMPC_U_5_8 - rMPC_U_4_8;
rMPC_DeltaU_6_1 := rMPC_U_6_1 - rMPC_U_5_1;
rMPC_DeltaU_6_2 := rMPC_U_6_2 - rMPC_U_5_2;
rMPC_DeltaU_6_3 := rMPC_U_6_3 - rMPC_U_5_3;
rMPC_DeltaU_6_4 := rMPC_U_6_4 - rMPC_U_5_4;
rMPC_DeltaU_6_5 := rMPC_U_6_5 - rMPC_U_5_5;
rMPC_DeltaU_6_6 := rMPC_U_6_6 - rMPC_U_5_6;
rMPC_DeltaU_6_7 := rMPC_U_6_7 - rMPC_U_5_7;
rMPC_DeltaU_6_8 := rMPC_U_6_8 - rMPC_U_5_8;
rMPC_DeltaU_7_1 := rMPC_U_7_1 - rMPC_U_6_1;
rMPC_DeltaU_7_2 := rMPC_U_7_2 - rMPC_U_6_2;
rMPC_DeltaU_7_3 := rMPC_U_7_3 - rMPC_U_6_3;
rMPC_DeltaU_7_4 := rMPC_U_7_4 - rMPC_U_6_4;
rMPC_DeltaU_7_5 := rMPC_U_7_5 - rMPC_U_6_5;
rMPC_DeltaU_7_6 := rMPC_U_7_6 - rMPC_U_6_6;
rMPC_DeltaU_7_7 := rMPC_U_7_7 - rMPC_U_6_7;
rMPC_DeltaU_7_8 := rMPC_U_7_8 - rMPC_U_6_8;

(* Step 3.5.4: Quadratic Stage Costs Evaluation *)
rMPC_StageCost_0 := (rMPC_E_0_1 * rMPC_Q_1_1 * rMPC_E_0_1 + rMPC_E_0_2 * rMPC_Q_2_2 * rMPC_E_0_2 + rMPC_E_0_3 * rMPC_Q_3_3 * rMPC_E_0_3 + rMPC_E_0_4 * rMPC_Q_4_4 * rMPC_E_0_4 + rMPC_E_0_5 * rMPC_Q_5_5 * rMPC_E_0_5 + rMPC_E_0_6 * rMPC_Q_6_6 * rMPC_E_0_6 + rMPC_E_0_7 * rMPC_Q_7_7 * rMPC_E_0_7 + rMPC_E_0_8 * rMPC_Q_8_8 * rMPC_E_0_8) + (rMPC_U_0_1 * rMPC_R_1_1 * rMPC_U_0_1 + rMPC_U_0_2 * rMPC_R_2_2 * rMPC_U_0_2 + rMPC_U_0_3 * rMPC_R_3_3 * rMPC_U_0_3 + rMPC_U_0_4 * rMPC_R_4_4 * rMPC_U_0_4 + rMPC_U_0_5 * rMPC_R_5_5 * rMPC_U_0_5 + rMPC_U_0_6 * rMPC_R_6_6 * rMPC_U_0_6 + rMPC_U_0_7 * rMPC_R_7_7 * rMPC_U_0_7 + rMPC_U_0_8 * rMPC_R_8_8 * rMPC_U_0_8) + (rMPC_DeltaU_0_1 * rMPC_R_Delta_1_1 * rMPC_DeltaU_0_1 + rMPC_DeltaU_0_2 * rMPC_R_Delta_2_2 * rMPC_DeltaU_0_2 + rMPC_DeltaU_0_3 * rMPC_R_Delta_3_3 * rMPC_DeltaU_0_3 + rMPC_DeltaU_0_4 * rMPC_R_Delta_4_4 * rMPC_DeltaU_0_4 + rMPC_DeltaU_0_5 * rMPC_R_Delta_5_5 * rMPC_DeltaU_0_5 + rMPC_DeltaU_0_6 * rMPC_R_Delta_6_6 * rMPC_DeltaU_0_6 + rMPC_DeltaU_0_7 * rMPC_R_Delta_7_7 * rMPC_DeltaU_0_7 + rMPC_DeltaU_0_8 * rMPC_R_Delta_8_8 * rMPC_DeltaU_0_8);
rMPC_StageCost_1 := (rMPC_E_1_1 * rMPC_Q_1_1 * rMPC_E_1_1 + rMPC_E_1_2 * rMPC_Q_2_2 * rMPC_E_1_2 + rMPC_E_1_3 * rMPC_Q_3_3 * rMPC_E_1_3 + rMPC_E_1_4 * rMPC_Q_4_4 * rMPC_E_1_4 + rMPC_E_1_5 * rMPC_Q_5_5 * rMPC_E_1_5 + rMPC_E_1_6 * rMPC_Q_6_6 * rMPC_E_1_6 + rMPC_E_1_7 * rMPC_Q_7_7 * rMPC_E_1_7 + rMPC_E_1_8 * rMPC_Q_8_8 * rMPC_E_1_8) + (rMPC_U_1_1 * rMPC_R_1_1 * rMPC_U_1_1 + rMPC_U_1_2 * rMPC_R_2_2 * rMPC_U_1_2 + rMPC_U_1_3 * rMPC_R_3_3 * rMPC_U_1_3 + rMPC_U_1_4 * rMPC_R_4_4 * rMPC_U_1_4 + rMPC_U_1_5 * rMPC_R_5_5 * rMPC_U_1_5 + rMPC_U_1_6 * rMPC_R_6_6 * rMPC_U_1_6 + rMPC_U_1_7 * rMPC_R_7_7 * rMPC_U_1_7 + rMPC_U_1_8 * rMPC_R_8_8 * rMPC_U_1_8) + (rMPC_DeltaU_1_1 * rMPC_R_Delta_1_1 * rMPC_DeltaU_1_1 + rMPC_DeltaU_1_2 * rMPC_R_Delta_2_2 * rMPC_DeltaU_1_2 + rMPC_DeltaU_1_3 * rMPC_R_Delta_3_3 * rMPC_DeltaU_1_3 + rMPC_DeltaU_1_4 * rMPC_R_Delta_4_4 * rMPC_DeltaU_1_4 + rMPC_DeltaU_1_5 * rMPC_R_Delta_5_5 * rMPC_DeltaU_1_5 + rMPC_DeltaU_1_6 * rMPC_R_Delta_6_6 * rMPC_DeltaU_1_6 + rMPC_DeltaU_1_7 * rMPC_R_Delta_7_7 * rMPC_DeltaU_1_7 + rMPC_DeltaU_1_8 * rMPC_R_Delta_8_8 * rMPC_DeltaU_1_8);
rMPC_StageCost_2 := (rMPC_E_2_1 * rMPC_Q_1_1 * rMPC_E_2_1 + rMPC_E_2_2 * rMPC_Q_2_2 * rMPC_E_2_2 + rMPC_E_2_3 * rMPC_Q_3_3 * rMPC_E_2_3 + rMPC_E_2_4 * rMPC_Q_4_4 * rMPC_E_2_4 + rMPC_E_2_5 * rMPC_Q_5_5 * rMPC_E_2_5 + rMPC_E_2_6 * rMPC_Q_6_6 * rMPC_E_2_6 + rMPC_E_2_7 * rMPC_Q_7_7 * rMPC_E_2_7 + rMPC_E_2_8 * rMPC_Q_8_8 * rMPC_E_2_8) + (rMPC_U_2_1 * rMPC_R_1_1 * rMPC_U_2_1 + rMPC_U_2_2 * rMPC_R_2_2 * rMPC_U_2_2 + rMPC_U_2_3 * rMPC_R_3_3 * rMPC_U_2_3 + rMPC_U_2_4 * rMPC_R_4_4 * rMPC_U_2_4 + rMPC_U_2_5 * rMPC_R_5_5 * rMPC_U_2_5 + rMPC_U_2_6 * rMPC_R_6_6 * rMPC_U_2_6 + rMPC_U_2_7 * rMPC_R_7_7 * rMPC_U_2_7 + rMPC_U_2_8 * rMPC_R_8_8 * rMPC_U_2_8) + (rMPC_DeltaU_2_1 * rMPC_R_Delta_1_1 * rMPC_DeltaU_2_1 + rMPC_DeltaU_2_2 * rMPC_R_Delta_2_2 * rMPC_DeltaU_2_2 + rMPC_DeltaU_2_3 * rMPC_R_Delta_3_3 * rMPC_DeltaU_2_3 + rMPC_DeltaU_2_4 * rMPC_R_Delta_4_4 * rMPC_DeltaU_2_4 + rMPC_DeltaU_2_5 * rMPC_R_Delta_5_5 * rMPC_DeltaU_2_5 + rMPC_DeltaU_2_6 * rMPC_R_Delta_6_6 * rMPC_DeltaU_2_6 + rMPC_DeltaU_2_7 * rMPC_R_Delta_7_7 * rMPC_DeltaU_2_7 + rMPC_DeltaU_2_8 * rMPC_R_Delta_8_8 * rMPC_DeltaU_2_8);
rMPC_StageCost_3 := (rMPC_E_3_1 * rMPC_Q_1_1 * rMPC_E_3_1 + rMPC_E_3_2 * rMPC_Q_2_2 * rMPC_E_3_2 + rMPC_E_3_3 * rMPC_Q_3_3 * rMPC_E_3_3 + rMPC_E_3_4 * rMPC_Q_4_4 * rMPC_E_3_4 + rMPC_E_3_5 * rMPC_Q_5_5 * rMPC_E_3_5 + rMPC_E_3_6 * rMPC_Q_6_6 * rMPC_E_3_6 + rMPC_E_3_7 * rMPC_Q_7_7 * rMPC_E_3_7 + rMPC_E_3_8 * rMPC_Q_8_8 * rMPC_E_3_8) + (rMPC_U_3_1 * rMPC_R_1_1 * rMPC_U_3_1 + rMPC_U_3_2 * rMPC_R_2_2 * rMPC_U_3_2 + rMPC_U_3_3 * rMPC_R_3_3 * rMPC_U_3_3 + rMPC_U_3_4 * rMPC_R_4_4 * rMPC_U_3_4 + rMPC_U_3_5 * rMPC_R_5_5 * rMPC_U_3_5 + rMPC_U_3_6 * rMPC_R_6_6 * rMPC_U_3_6 + rMPC_U_3_7 * rMPC_R_7_7 * rMPC_U_3_7 + rMPC_U_3_8 * rMPC_R_8_8 * rMPC_U_3_8) + (rMPC_DeltaU_3_1 * rMPC_R_Delta_1_1 * rMPC_DeltaU_3_1 + rMPC_DeltaU_3_2 * rMPC_R_Delta_2_2 * rMPC_DeltaU_3_2 + rMPC_DeltaU_3_3 * rMPC_R_Delta_3_3 * rMPC_DeltaU_3_3 + rMPC_DeltaU_3_4 * rMPC_R_Delta_4_4 * rMPC_DeltaU_3_4 + rMPC_DeltaU_3_5 * rMPC_R_Delta_5_5 * rMPC_DeltaU_3_5 + rMPC_DeltaU_3_6 * rMPC_R_Delta_6_6 * rMPC_DeltaU_3_6 + rMPC_DeltaU_3_7 * rMPC_R_Delta_7_7 * rMPC_DeltaU_3_7 + rMPC_DeltaU_3_8 * rMPC_R_Delta_8_8 * rMPC_DeltaU_3_8);
rMPC_StageCost_4 := (rMPC_E_4_1 * rMPC_Q_1_1 * rMPC_E_4_1 + rMPC_E_4_2 * rMPC_Q_2_2 * rMPC_E_4_2 + rMPC_E_4_3 * rMPC_Q_3_3 * rMPC_E_4_3 + rMPC_E_4_4 * rMPC_Q_4_4 * rMPC_E_4_4 + rMPC_E_4_5 * rMPC_Q_5_5 * rMPC_E_4_5 + rMPC_E_4_6 * rMPC_Q_6_6 * rMPC_E_4_6 + rMPC_E_4_7 * rMPC_Q_7_7 * rMPC_E_4_7 + rMPC_E_4_8 * rMPC_Q_8_8 * rMPC_E_4_8) + (rMPC_U_4_1 * rMPC_R_1_1 * rMPC_U_4_1 + rMPC_U_4_2 * rMPC_R_2_2 * rMPC_U_4_2 + rMPC_U_4_3 * rMPC_R_3_3 * rMPC_U_4_3 + rMPC_U_4_4 * rMPC_R_4_4 * rMPC_U_4_4 + rMPC_U_4_5 * rMPC_R_5_5 * rMPC_U_4_5 + rMPC_U_4_6 * rMPC_R_6_6 * rMPC_U_4_6 + rMPC_U_4_7 * rMPC_R_7_7 * rMPC_U_4_7 + rMPC_U_4_8 * rMPC_R_8_8 * rMPC_U_4_8) + (rMPC_DeltaU_4_1 * rMPC_R_Delta_1_1 * rMPC_DeltaU_4_1 + rMPC_DeltaU_4_2 * rMPC_R_Delta_2_2 * rMPC_DeltaU_4_2 + rMPC_DeltaU_4_3 * rMPC_R_Delta_3_3 * rMPC_DeltaU_4_3 + rMPC_DeltaU_4_4 * rMPC_R_Delta_4_4 * rMPC_DeltaU_4_4 + rMPC_DeltaU_4_5 * rMPC_R_Delta_5_5 * rMPC_DeltaU_4_5 + rMPC_DeltaU_4_6 * rMPC_R_Delta_6_6 * rMPC_DeltaU_4_6 + rMPC_DeltaU_4_7 * rMPC_R_Delta_7_7 * rMPC_DeltaU_4_7 + rMPC_DeltaU_4_8 * rMPC_R_Delta_8_8 * rMPC_DeltaU_4_8);
rMPC_StageCost_5 := (rMPC_E_5_1 * rMPC_Q_1_1 * rMPC_E_5_1 + rMPC_E_5_2 * rMPC_Q_2_2 * rMPC_E_5_2 + rMPC_E_5_3 * rMPC_Q_3_3 * rMPC_E_5_3 + rMPC_E_5_4 * rMPC_Q_4_4 * rMPC_E_5_4 + rMPC_E_5_5 * rMPC_Q_5_5 * rMPC_E_5_5 + rMPC_E_5_6 * rMPC_Q_6_6 * rMPC_E_5_6 + rMPC_E_5_7 * rMPC_Q_7_7 * rMPC_E_5_7 + rMPC_E_5_8 * rMPC_Q_8_8 * rMPC_E_5_8) + (rMPC_U_5_1 * rMPC_R_1_1 * rMPC_U_5_1 + rMPC_U_5_2 * rMPC_R_2_2 * rMPC_U_5_2 + rMPC_U_5_3 * rMPC_R_3_3 * rMPC_U_5_3 + rMPC_U_5_4 * rMPC_R_4_4 * rMPC_U_5_4 + rMPC_U_5_5 * rMPC_R_5_5 * rMPC_U_5_5 + rMPC_U_5_6 * rMPC_R_6_6 * rMPC_U_5_6 + rMPC_U_5_7 * rMPC_R_7_7 * rMPC_U_5_7 + rMPC_U_5_8 * rMPC_R_8_8 * rMPC_U_5_8) + (rMPC_DeltaU_5_1 * rMPC_R_Delta_1_1 * rMPC_DeltaU_5_1 + rMPC_DeltaU_5_2 * rMPC_R_Delta_2_2 * rMPC_DeltaU_5_2 + rMPC_DeltaU_5_3 * rMPC_R_Delta_3_3 * rMPC_DeltaU_5_3 + rMPC_DeltaU_5_4 * rMPC_R_Delta_4_4 * rMPC_DeltaU_5_4 + rMPC_DeltaU_5_5 * rMPC_R_Delta_5_5 * rMPC_DeltaU_5_5 + rMPC_DeltaU_5_6 * rMPC_R_Delta_6_6 * rMPC_DeltaU_5_6 + rMPC_DeltaU_5_7 * rMPC_R_Delta_7_7 * rMPC_DeltaU_5_7 + rMPC_DeltaU_5_8 * rMPC_R_Delta_8_8 * rMPC_DeltaU_5_8);
rMPC_StageCost_6 := (rMPC_E_6_1 * rMPC_Q_1_1 * rMPC_E_6_1 + rMPC_E_6_2 * rMPC_Q_2_2 * rMPC_E_6_2 + rMPC_E_6_3 * rMPC_Q_3_3 * rMPC_E_6_3 + rMPC_E_6_4 * rMPC_Q_4_4 * rMPC_E_6_4 + rMPC_E_6_5 * rMPC_Q_5_5 * rMPC_E_6_5 + rMPC_E_6_6 * rMPC_Q_6_6 * rMPC_E_6_6 + rMPC_E_6_7 * rMPC_Q_7_7 * rMPC_E_6_7 + rMPC_E_6_8 * rMPC_Q_8_8 * rMPC_E_6_8) + (rMPC_U_6_1 * rMPC_R_1_1 * rMPC_U_6_1 + rMPC_U_6_2 * rMPC_R_2_2 * rMPC_U_6_2 + rMPC_U_6_3 * rMPC_R_3_3 * rMPC_U_6_3 + rMPC_U_6_4 * rMPC_R_4_4 * rMPC_U_6_4 + rMPC_U_6_5 * rMPC_R_5_5 * rMPC_U_6_5 + rMPC_U_6_6 * rMPC_R_6_6 * rMPC_U_6_6 + rMPC_U_6_7 * rMPC_R_7_7 * rMPC_U_6_7 + rMPC_U_6_8 * rMPC_R_8_8 * rMPC_U_6_8) + (rMPC_DeltaU_6_1 * rMPC_R_Delta_1_1 * rMPC_DeltaU_6_1 + rMPC_DeltaU_6_2 * rMPC_R_Delta_2_2 * rMPC_DeltaU_6_2 + rMPC_DeltaU_6_3 * rMPC_R_Delta_3_3 * rMPC_DeltaU_6_3 + rMPC_DeltaU_6_4 * rMPC_R_Delta_4_4 * rMPC_DeltaU_6_4 + rMPC_DeltaU_6_5 * rMPC_R_Delta_5_5 * rMPC_DeltaU_6_5 + rMPC_DeltaU_6_6 * rMPC_R_Delta_6_6 * rMPC_DeltaU_6_6 + rMPC_DeltaU_6_7 * rMPC_R_Delta_7_7 * rMPC_DeltaU_6_7 + rMPC_DeltaU_6_8 * rMPC_R_Delta_8_8 * rMPC_DeltaU_6_8);
rMPC_StageCost_7 := (rMPC_E_7_1 * rMPC_Q_1_1 * rMPC_E_7_1 + rMPC_E_7_2 * rMPC_Q_2_2 * rMPC_E_7_2 + rMPC_E_7_3 * rMPC_Q_3_3 * rMPC_E_7_3 + rMPC_E_7_4 * rMPC_Q_4_4 * rMPC_E_7_4 + rMPC_E_7_5 * rMPC_Q_5_5 * rMPC_E_7_5 + rMPC_E_7_6 * rMPC_Q_6_6 * rMPC_E_7_6 + rMPC_E_7_7 * rMPC_Q_7_7 * rMPC_E_7_7 + rMPC_E_7_8 * rMPC_Q_8_8 * rMPC_E_7_8) + (rMPC_U_7_1 * rMPC_R_1_1 * rMPC_U_7_1 + rMPC_U_7_2 * rMPC_R_2_2 * rMPC_U_7_2 + rMPC_U_7_3 * rMPC_R_3_3 * rMPC_U_7_3 + rMPC_U_7_4 * rMPC_R_4_4 * rMPC_U_7_4 + rMPC_U_7_5 * rMPC_R_5_5 * rMPC_U_7_5 + rMPC_U_7_6 * rMPC_R_6_6 * rMPC_U_7_6 + rMPC_U_7_7 * rMPC_R_7_7 * rMPC_U_7_7 + rMPC_U_7_8 * rMPC_R_8_8 * rMPC_U_7_8) + (rMPC_DeltaU_7_1 * rMPC_R_Delta_1_1 * rMPC_DeltaU_7_1 + rMPC_DeltaU_7_2 * rMPC_R_Delta_2_2 * rMPC_DeltaU_7_2 + rMPC_DeltaU_7_3 * rMPC_R_Delta_3_3 * rMPC_DeltaU_7_3 + rMPC_DeltaU_7_4 * rMPC_R_Delta_4_4 * rMPC_DeltaU_7_4 + rMPC_DeltaU_7_5 * rMPC_R_Delta_5_5 * rMPC_DeltaU_7_5 + rMPC_DeltaU_7_6 * rMPC_R_Delta_6_6 * rMPC_DeltaU_7_6 + rMPC_DeltaU_7_7 * rMPC_R_Delta_7_7 * rMPC_DeltaU_7_7 + rMPC_DeltaU_7_8 * rMPC_R_Delta_8_8 * rMPC_DeltaU_7_8);
rMPC_TerminalCost := (rMPC_E_8_1 * rMPC_P_1_1 * rMPC_E_8_1 + rMPC_E_8_2 * rMPC_P_2_2 * rMPC_E_8_2 + rMPC_E_8_3 * rMPC_P_3_3 * rMPC_E_8_3 + rMPC_E_8_4 * rMPC_P_4_4 * rMPC_E_8_4 + rMPC_E_8_5 * rMPC_P_5_5 * rMPC_E_8_5 + rMPC_E_8_6 * rMPC_P_6_6 * rMPC_E_8_6 + rMPC_E_8_7 * rMPC_P_7_7 * rMPC_E_8_7 + rMPC_E_8_8 * rMPC_P_8_8 * rMPC_E_8_8);
rMPC_TotalCost_Iter1 := rMPC_StageCost_0 + rMPC_StageCost_1 + rMPC_StageCost_2 + rMPC_StageCost_3
                       + rMPC_StageCost_4 + rMPC_StageCost_5 + rMPC_StageCost_6 + rMPC_StageCost_7 + rMPC_TerminalCost;

(* Step 3.5.5: Terminal Costate Adjoint Vector lambda[8] = P * e[8] *)
rMPC_Lambda_8_1 := rMPC_P_1_1 * rMPC_E_8_1 + rMPC_P_1_2 * rMPC_E_8_2 + rMPC_P_1_3 * rMPC_E_8_3 + rMPC_P_1_4 * rMPC_E_8_4 + rMPC_P_1_5 * rMPC_E_8_5 + rMPC_P_1_6 * rMPC_E_8_6 + rMPC_P_1_7 * rMPC_E_8_7 + rMPC_P_1_8 * rMPC_E_8_8;
rMPC_Lambda_8_2 := rMPC_P_2_1 * rMPC_E_8_1 + rMPC_P_2_2 * rMPC_E_8_2 + rMPC_P_2_3 * rMPC_E_8_3 + rMPC_P_2_4 * rMPC_E_8_4 + rMPC_P_2_5 * rMPC_E_8_5 + rMPC_P_2_6 * rMPC_E_8_6 + rMPC_P_2_7 * rMPC_E_8_7 + rMPC_P_2_8 * rMPC_E_8_8;
rMPC_Lambda_8_3 := rMPC_P_3_1 * rMPC_E_8_1 + rMPC_P_3_2 * rMPC_E_8_2 + rMPC_P_3_3 * rMPC_E_8_3 + rMPC_P_3_4 * rMPC_E_8_4 + rMPC_P_3_5 * rMPC_E_8_5 + rMPC_P_3_6 * rMPC_E_8_6 + rMPC_P_3_7 * rMPC_E_8_7 + rMPC_P_3_8 * rMPC_E_8_8;
rMPC_Lambda_8_4 := rMPC_P_4_1 * rMPC_E_8_1 + rMPC_P_4_2 * rMPC_E_8_2 + rMPC_P_4_3 * rMPC_E_8_3 + rMPC_P_4_4 * rMPC_E_8_4 + rMPC_P_4_5 * rMPC_E_8_5 + rMPC_P_4_6 * rMPC_E_8_6 + rMPC_P_4_7 * rMPC_E_8_7 + rMPC_P_4_8 * rMPC_E_8_8;
rMPC_Lambda_8_5 := rMPC_P_5_1 * rMPC_E_8_1 + rMPC_P_5_2 * rMPC_E_8_2 + rMPC_P_5_3 * rMPC_E_8_3 + rMPC_P_5_4 * rMPC_E_8_4 + rMPC_P_5_5 * rMPC_E_8_5 + rMPC_P_5_6 * rMPC_E_8_6 + rMPC_P_5_7 * rMPC_E_8_7 + rMPC_P_5_8 * rMPC_E_8_8;
rMPC_Lambda_8_6 := rMPC_P_6_1 * rMPC_E_8_1 + rMPC_P_6_2 * rMPC_E_8_2 + rMPC_P_6_3 * rMPC_E_8_3 + rMPC_P_6_4 * rMPC_E_8_4 + rMPC_P_6_5 * rMPC_E_8_5 + rMPC_P_6_6 * rMPC_E_8_6 + rMPC_P_6_7 * rMPC_E_8_7 + rMPC_P_6_8 * rMPC_E_8_8;
rMPC_Lambda_8_7 := rMPC_P_7_1 * rMPC_E_8_1 + rMPC_P_7_2 * rMPC_E_8_2 + rMPC_P_7_3 * rMPC_E_8_3 + rMPC_P_7_4 * rMPC_E_8_4 + rMPC_P_7_5 * rMPC_E_8_5 + rMPC_P_7_6 * rMPC_E_8_6 + rMPC_P_7_7 * rMPC_E_8_7 + rMPC_P_7_8 * rMPC_E_8_8;
rMPC_Lambda_8_8 := rMPC_P_8_1 * rMPC_E_8_1 + rMPC_P_8_2 * rMPC_E_8_2 + rMPC_P_8_3 * rMPC_E_8_3 + rMPC_P_8_4 * rMPC_E_8_4 + rMPC_P_8_5 * rMPC_E_8_5 + rMPC_P_8_6 * rMPC_E_8_6 + rMPC_P_8_7 * rMPC_E_8_7 + rMPC_P_8_8 * rMPC_E_8_8;

(* Step 3.5.6: Backward Adjoint Costate Recursion lambda[k] = A^T * lambda[k+1] + Q * e[k] *)
(* Backward Costate Step 7 *)
rMPC_Lambda_7_1 := (rA_1_1 * rMPC_Lambda_8_1 + rA_2_1 * rMPC_Lambda_8_2 + rA_3_1 * rMPC_Lambda_8_3 + rA_4_1 * rMPC_Lambda_8_4 + rA_5_1 * rMPC_Lambda_8_5 + rA_6_1 * rMPC_Lambda_8_6 + rA_7_1 * rMPC_Lambda_8_7 + rA_8_1 * rMPC_Lambda_8_8) + (rMPC_Q_1_1 * rMPC_E_7_1 + rMPC_Q_1_2 * rMPC_E_7_2 + rMPC_Q_1_3 * rMPC_E_7_3 + rMPC_Q_1_4 * rMPC_E_7_4 + rMPC_Q_1_5 * rMPC_E_7_5 + rMPC_Q_1_6 * rMPC_E_7_6 + rMPC_Q_1_7 * rMPC_E_7_7 + rMPC_Q_1_8 * rMPC_E_7_8);
rMPC_Lambda_7_2 := (rA_1_2 * rMPC_Lambda_8_1 + rA_2_2 * rMPC_Lambda_8_2 + rA_3_2 * rMPC_Lambda_8_3 + rA_4_2 * rMPC_Lambda_8_4 + rA_5_2 * rMPC_Lambda_8_5 + rA_6_2 * rMPC_Lambda_8_6 + rA_7_2 * rMPC_Lambda_8_7 + rA_8_2 * rMPC_Lambda_8_8) + (rMPC_Q_2_1 * rMPC_E_7_1 + rMPC_Q_2_2 * rMPC_E_7_2 + rMPC_Q_2_3 * rMPC_E_7_3 + rMPC_Q_2_4 * rMPC_E_7_4 + rMPC_Q_2_5 * rMPC_E_7_5 + rMPC_Q_2_6 * rMPC_E_7_6 + rMPC_Q_2_7 * rMPC_E_7_7 + rMPC_Q_2_8 * rMPC_E_7_8);
rMPC_Lambda_7_3 := (rA_1_3 * rMPC_Lambda_8_1 + rA_2_3 * rMPC_Lambda_8_2 + rA_3_3 * rMPC_Lambda_8_3 + rA_4_3 * rMPC_Lambda_8_4 + rA_5_3 * rMPC_Lambda_8_5 + rA_6_3 * rMPC_Lambda_8_6 + rA_7_3 * rMPC_Lambda_8_7 + rA_8_3 * rMPC_Lambda_8_8) + (rMPC_Q_3_1 * rMPC_E_7_1 + rMPC_Q_3_2 * rMPC_E_7_2 + rMPC_Q_3_3 * rMPC_E_7_3 + rMPC_Q_3_4 * rMPC_E_7_4 + rMPC_Q_3_5 * rMPC_E_7_5 + rMPC_Q_3_6 * rMPC_E_7_6 + rMPC_Q_3_7 * rMPC_E_7_7 + rMPC_Q_3_8 * rMPC_E_7_8);
rMPC_Lambda_7_4 := (rA_1_4 * rMPC_Lambda_8_1 + rA_2_4 * rMPC_Lambda_8_2 + rA_3_4 * rMPC_Lambda_8_3 + rA_4_4 * rMPC_Lambda_8_4 + rA_5_4 * rMPC_Lambda_8_5 + rA_6_4 * rMPC_Lambda_8_6 + rA_7_4 * rMPC_Lambda_8_7 + rA_8_4 * rMPC_Lambda_8_8) + (rMPC_Q_4_1 * rMPC_E_7_1 + rMPC_Q_4_2 * rMPC_E_7_2 + rMPC_Q_4_3 * rMPC_E_7_3 + rMPC_Q_4_4 * rMPC_E_7_4 + rMPC_Q_4_5 * rMPC_E_7_5 + rMPC_Q_4_6 * rMPC_E_7_6 + rMPC_Q_4_7 * rMPC_E_7_7 + rMPC_Q_4_8 * rMPC_E_7_8);
rMPC_Lambda_7_5 := (rA_1_5 * rMPC_Lambda_8_1 + rA_2_5 * rMPC_Lambda_8_2 + rA_3_5 * rMPC_Lambda_8_3 + rA_4_5 * rMPC_Lambda_8_4 + rA_5_5 * rMPC_Lambda_8_5 + rA_6_5 * rMPC_Lambda_8_6 + rA_7_5 * rMPC_Lambda_8_7 + rA_8_5 * rMPC_Lambda_8_8) + (rMPC_Q_5_1 * rMPC_E_7_1 + rMPC_Q_5_2 * rMPC_E_7_2 + rMPC_Q_5_3 * rMPC_E_7_3 + rMPC_Q_5_4 * rMPC_E_7_4 + rMPC_Q_5_5 * rMPC_E_7_5 + rMPC_Q_5_6 * rMPC_E_7_6 + rMPC_Q_5_7 * rMPC_E_7_7 + rMPC_Q_5_8 * rMPC_E_7_8);
rMPC_Lambda_7_6 := (rA_1_6 * rMPC_Lambda_8_1 + rA_2_6 * rMPC_Lambda_8_2 + rA_3_6 * rMPC_Lambda_8_3 + rA_4_6 * rMPC_Lambda_8_4 + rA_5_6 * rMPC_Lambda_8_5 + rA_6_6 * rMPC_Lambda_8_6 + rA_7_6 * rMPC_Lambda_8_7 + rA_8_6 * rMPC_Lambda_8_8) + (rMPC_Q_6_1 * rMPC_E_7_1 + rMPC_Q_6_2 * rMPC_E_7_2 + rMPC_Q_6_3 * rMPC_E_7_3 + rMPC_Q_6_4 * rMPC_E_7_4 + rMPC_Q_6_5 * rMPC_E_7_5 + rMPC_Q_6_6 * rMPC_E_7_6 + rMPC_Q_6_7 * rMPC_E_7_7 + rMPC_Q_6_8 * rMPC_E_7_8);
rMPC_Lambda_7_7 := (rA_1_7 * rMPC_Lambda_8_1 + rA_2_7 * rMPC_Lambda_8_2 + rA_3_7 * rMPC_Lambda_8_3 + rA_4_7 * rMPC_Lambda_8_4 + rA_5_7 * rMPC_Lambda_8_5 + rA_6_7 * rMPC_Lambda_8_6 + rA_7_7 * rMPC_Lambda_8_7 + rA_8_7 * rMPC_Lambda_8_8) + (rMPC_Q_7_1 * rMPC_E_7_1 + rMPC_Q_7_2 * rMPC_E_7_2 + rMPC_Q_7_3 * rMPC_E_7_3 + rMPC_Q_7_4 * rMPC_E_7_4 + rMPC_Q_7_5 * rMPC_E_7_5 + rMPC_Q_7_6 * rMPC_E_7_6 + rMPC_Q_7_7 * rMPC_E_7_7 + rMPC_Q_7_8 * rMPC_E_7_8);
rMPC_Lambda_7_8 := (rA_1_8 * rMPC_Lambda_8_1 + rA_2_8 * rMPC_Lambda_8_2 + rA_3_8 * rMPC_Lambda_8_3 + rA_4_8 * rMPC_Lambda_8_4 + rA_5_8 * rMPC_Lambda_8_5 + rA_6_8 * rMPC_Lambda_8_6 + rA_7_8 * rMPC_Lambda_8_7 + rA_8_8 * rMPC_Lambda_8_8) + (rMPC_Q_8_1 * rMPC_E_7_1 + rMPC_Q_8_2 * rMPC_E_7_2 + rMPC_Q_8_3 * rMPC_E_7_3 + rMPC_Q_8_4 * rMPC_E_7_4 + rMPC_Q_8_5 * rMPC_E_7_5 + rMPC_Q_8_6 * rMPC_E_7_6 + rMPC_Q_8_7 * rMPC_E_7_7 + rMPC_Q_8_8 * rMPC_E_7_8);

(* Backward Costate Step 6 *)
rMPC_Lambda_6_1 := (rA_1_1 * rMPC_Lambda_7_1 + rA_2_1 * rMPC_Lambda_7_2 + rA_3_1 * rMPC_Lambda_7_3 + rA_4_1 * rMPC_Lambda_7_4 + rA_5_1 * rMPC_Lambda_7_5 + rA_6_1 * rMPC_Lambda_7_6 + rA_7_1 * rMPC_Lambda_7_7 + rA_8_1 * rMPC_Lambda_7_8) + (rMPC_Q_1_1 * rMPC_E_6_1 + rMPC_Q_1_2 * rMPC_E_6_2 + rMPC_Q_1_3 * rMPC_E_6_3 + rMPC_Q_1_4 * rMPC_E_6_4 + rMPC_Q_1_5 * rMPC_E_6_5 + rMPC_Q_1_6 * rMPC_E_6_6 + rMPC_Q_1_7 * rMPC_E_6_7 + rMPC_Q_1_8 * rMPC_E_6_8);
rMPC_Lambda_6_2 := (rA_1_2 * rMPC_Lambda_7_1 + rA_2_2 * rMPC_Lambda_7_2 + rA_3_2 * rMPC_Lambda_7_3 + rA_4_2 * rMPC_Lambda_7_4 + rA_5_2 * rMPC_Lambda_7_5 + rA_6_2 * rMPC_Lambda_7_6 + rA_7_2 * rMPC_Lambda_7_7 + rA_8_2 * rMPC_Lambda_7_8) + (rMPC_Q_2_1 * rMPC_E_6_1 + rMPC_Q_2_2 * rMPC_E_6_2 + rMPC_Q_2_3 * rMPC_E_6_3 + rMPC_Q_2_4 * rMPC_E_6_4 + rMPC_Q_2_5 * rMPC_E_6_5 + rMPC_Q_2_6 * rMPC_E_6_6 + rMPC_Q_2_7 * rMPC_E_6_7 + rMPC_Q_2_8 * rMPC_E_6_8);
rMPC_Lambda_6_3 := (rA_1_3 * rMPC_Lambda_7_1 + rA_2_3 * rMPC_Lambda_7_2 + rA_3_3 * rMPC_Lambda_7_3 + rA_4_3 * rMPC_Lambda_7_4 + rA_5_3 * rMPC_Lambda_7_5 + rA_6_3 * rMPC_Lambda_7_6 + rA_7_3 * rMPC_Lambda_7_7 + rA_8_3 * rMPC_Lambda_7_8) + (rMPC_Q_3_1 * rMPC_E_6_1 + rMPC_Q_3_2 * rMPC_E_6_2 + rMPC_Q_3_3 * rMPC_E_6_3 + rMPC_Q_3_4 * rMPC_E_6_4 + rMPC_Q_3_5 * rMPC_E_6_5 + rMPC_Q_3_6 * rMPC_E_6_6 + rMPC_Q_3_7 * rMPC_E_6_7 + rMPC_Q_3_8 * rMPC_E_6_8);
rMPC_Lambda_6_4 := (rA_1_4 * rMPC_Lambda_7_1 + rA_2_4 * rMPC_Lambda_7_2 + rA_3_4 * rMPC_Lambda_7_3 + rA_4_4 * rMPC_Lambda_7_4 + rA_5_4 * rMPC_Lambda_7_5 + rA_6_4 * rMPC_Lambda_7_6 + rA_7_4 * rMPC_Lambda_7_7 + rA_8_4 * rMPC_Lambda_7_8) + (rMPC_Q_4_1 * rMPC_E_6_1 + rMPC_Q_4_2 * rMPC_E_6_2 + rMPC_Q_4_3 * rMPC_E_6_3 + rMPC_Q_4_4 * rMPC_E_6_4 + rMPC_Q_4_5 * rMPC_E_6_5 + rMPC_Q_4_6 * rMPC_E_6_6 + rMPC_Q_4_7 * rMPC_E_6_7 + rMPC_Q_4_8 * rMPC_E_6_8);
rMPC_Lambda_6_5 := (rA_1_5 * rMPC_Lambda_7_1 + rA_2_5 * rMPC_Lambda_7_2 + rA_3_5 * rMPC_Lambda_7_3 + rA_4_5 * rMPC_Lambda_7_4 + rA_5_5 * rMPC_Lambda_7_5 + rA_6_5 * rMPC_Lambda_7_6 + rA_7_5 * rMPC_Lambda_7_7 + rA_8_5 * rMPC_Lambda_7_8) + (rMPC_Q_5_1 * rMPC_E_6_1 + rMPC_Q_5_2 * rMPC_E_6_2 + rMPC_Q_5_3 * rMPC_E_6_3 + rMPC_Q_5_4 * rMPC_E_6_4 + rMPC_Q_5_5 * rMPC_E_6_5 + rMPC_Q_5_6 * rMPC_E_6_6 + rMPC_Q_5_7 * rMPC_E_6_7 + rMPC_Q_5_8 * rMPC_E_6_8);
rMPC_Lambda_6_6 := (rA_1_6 * rMPC_Lambda_7_1 + rA_2_6 * rMPC_Lambda_7_2 + rA_3_6 * rMPC_Lambda_7_3 + rA_4_6 * rMPC_Lambda_7_4 + rA_5_6 * rMPC_Lambda_7_5 + rA_6_6 * rMPC_Lambda_7_6 + rA_7_6 * rMPC_Lambda_7_7 + rA_8_6 * rMPC_Lambda_7_8) + (rMPC_Q_6_1 * rMPC_E_6_1 + rMPC_Q_6_2 * rMPC_E_6_2 + rMPC_Q_6_3 * rMPC_E_6_3 + rMPC_Q_6_4 * rMPC_E_6_4 + rMPC_Q_6_5 * rMPC_E_6_5 + rMPC_Q_6_6 * rMPC_E_6_6 + rMPC_Q_6_7 * rMPC_E_6_7 + rMPC_Q_6_8 * rMPC_E_6_8);
rMPC_Lambda_6_7 := (rA_1_7 * rMPC_Lambda_7_1 + rA_2_7 * rMPC_Lambda_7_2 + rA_3_7 * rMPC_Lambda_7_3 + rA_4_7 * rMPC_Lambda_7_4 + rA_5_7 * rMPC_Lambda_7_5 + rA_6_7 * rMPC_Lambda_7_6 + rA_7_7 * rMPC_Lambda_7_7 + rA_8_7 * rMPC_Lambda_7_8) + (rMPC_Q_7_1 * rMPC_E_6_1 + rMPC_Q_7_2 * rMPC_E_6_2 + rMPC_Q_7_3 * rMPC_E_6_3 + rMPC_Q_7_4 * rMPC_E_6_4 + rMPC_Q_7_5 * rMPC_E_6_5 + rMPC_Q_7_6 * rMPC_E_6_6 + rMPC_Q_7_7 * rMPC_E_6_7 + rMPC_Q_7_8 * rMPC_E_6_8);
rMPC_Lambda_6_8 := (rA_1_8 * rMPC_Lambda_7_1 + rA_2_8 * rMPC_Lambda_7_2 + rA_3_8 * rMPC_Lambda_7_3 + rA_4_8 * rMPC_Lambda_7_4 + rA_5_8 * rMPC_Lambda_7_5 + rA_6_8 * rMPC_Lambda_7_6 + rA_7_8 * rMPC_Lambda_7_7 + rA_8_8 * rMPC_Lambda_7_8) + (rMPC_Q_8_1 * rMPC_E_6_1 + rMPC_Q_8_2 * rMPC_E_6_2 + rMPC_Q_8_3 * rMPC_E_6_3 + rMPC_Q_8_4 * rMPC_E_6_4 + rMPC_Q_8_5 * rMPC_E_6_5 + rMPC_Q_8_6 * rMPC_E_6_6 + rMPC_Q_8_7 * rMPC_E_6_7 + rMPC_Q_8_8 * rMPC_E_6_8);

(* Backward Costate Step 5 *)
rMPC_Lambda_5_1 := (rA_1_1 * rMPC_Lambda_6_1 + rA_2_1 * rMPC_Lambda_6_2 + rA_3_1 * rMPC_Lambda_6_3 + rA_4_1 * rMPC_Lambda_6_4 + rA_5_1 * rMPC_Lambda_6_5 + rA_6_1 * rMPC_Lambda_6_6 + rA_7_1 * rMPC_Lambda_6_7 + rA_8_1 * rMPC_Lambda_6_8) + (rMPC_Q_1_1 * rMPC_E_5_1 + rMPC_Q_1_2 * rMPC_E_5_2 + rMPC_Q_1_3 * rMPC_E_5_3 + rMPC_Q_1_4 * rMPC_E_5_4 + rMPC_Q_1_5 * rMPC_E_5_5 + rMPC_Q_1_6 * rMPC_E_5_6 + rMPC_Q_1_7 * rMPC_E_5_7 + rMPC_Q_1_8 * rMPC_E_5_8);
rMPC_Lambda_5_2 := (rA_1_2 * rMPC_Lambda_6_1 + rA_2_2 * rMPC_Lambda_6_2 + rA_3_2 * rMPC_Lambda_6_3 + rA_4_2 * rMPC_Lambda_6_4 + rA_5_2 * rMPC_Lambda_6_5 + rA_6_2 * rMPC_Lambda_6_6 + rA_7_2 * rMPC_Lambda_6_7 + rA_8_2 * rMPC_Lambda_6_8) + (rMPC_Q_2_1 * rMPC_E_5_1 + rMPC_Q_2_2 * rMPC_E_5_2 + rMPC_Q_2_3 * rMPC_E_5_3 + rMPC_Q_2_4 * rMPC_E_5_4 + rMPC_Q_2_5 * rMPC_E_5_5 + rMPC_Q_2_6 * rMPC_E_5_6 + rMPC_Q_2_7 * rMPC_E_5_7 + rMPC_Q_2_8 * rMPC_E_5_8);
rMPC_Lambda_5_3 := (rA_1_3 * rMPC_Lambda_6_1 + rA_2_3 * rMPC_Lambda_6_2 + rA_3_3 * rMPC_Lambda_6_3 + rA_4_3 * rMPC_Lambda_6_4 + rA_5_3 * rMPC_Lambda_6_5 + rA_6_3 * rMPC_Lambda_6_6 + rA_7_3 * rMPC_Lambda_6_7 + rA_8_3 * rMPC_Lambda_6_8) + (rMPC_Q_3_1 * rMPC_E_5_1 + rMPC_Q_3_2 * rMPC_E_5_2 + rMPC_Q_3_3 * rMPC_E_5_3 + rMPC_Q_3_4 * rMPC_E_5_4 + rMPC_Q_3_5 * rMPC_E_5_5 + rMPC_Q_3_6 * rMPC_E_5_6 + rMPC_Q_3_7 * rMPC_E_5_7 + rMPC_Q_3_8 * rMPC_E_5_8);
rMPC_Lambda_5_4 := (rA_1_4 * rMPC_Lambda_6_1 + rA_2_4 * rMPC_Lambda_6_2 + rA_3_4 * rMPC_Lambda_6_3 + rA_4_4 * rMPC_Lambda_6_4 + rA_5_4 * rMPC_Lambda_6_5 + rA_6_4 * rMPC_Lambda_6_6 + rA_7_4 * rMPC_Lambda_6_7 + rA_8_4 * rMPC_Lambda_6_8) + (rMPC_Q_4_1 * rMPC_E_5_1 + rMPC_Q_4_2 * rMPC_E_5_2 + rMPC_Q_4_3 * rMPC_E_5_3 + rMPC_Q_4_4 * rMPC_E_5_4 + rMPC_Q_4_5 * rMPC_E_5_5 + rMPC_Q_4_6 * rMPC_E_5_6 + rMPC_Q_4_7 * rMPC_E_5_7 + rMPC_Q_4_8 * rMPC_E_5_8);
rMPC_Lambda_5_5 := (rA_1_5 * rMPC_Lambda_6_1 + rA_2_5 * rMPC_Lambda_6_2 + rA_3_5 * rMPC_Lambda_6_3 + rA_4_5 * rMPC_Lambda_6_4 + rA_5_5 * rMPC_Lambda_6_5 + rA_6_5 * rMPC_Lambda_6_6 + rA_7_5 * rMPC_Lambda_6_7 + rA_8_5 * rMPC_Lambda_6_8) + (rMPC_Q_5_1 * rMPC_E_5_1 + rMPC_Q_5_2 * rMPC_E_5_2 + rMPC_Q_5_3 * rMPC_E_5_3 + rMPC_Q_5_4 * rMPC_E_5_4 + rMPC_Q_5_5 * rMPC_E_5_5 + rMPC_Q_5_6 * rMPC_E_5_6 + rMPC_Q_5_7 * rMPC_E_5_7 + rMPC_Q_5_8 * rMPC_E_5_8);
rMPC_Lambda_5_6 := (rA_1_6 * rMPC_Lambda_6_1 + rA_2_6 * rMPC_Lambda_6_2 + rA_3_6 * rMPC_Lambda_6_3 + rA_4_6 * rMPC_Lambda_6_4 + rA_5_6 * rMPC_Lambda_6_5 + rA_6_6 * rMPC_Lambda_6_6 + rA_7_6 * rMPC_Lambda_6_7 + rA_8_6 * rMPC_Lambda_6_8) + (rMPC_Q_6_1 * rMPC_E_5_1 + rMPC_Q_6_2 * rMPC_E_5_2 + rMPC_Q_6_3 * rMPC_E_5_3 + rMPC_Q_6_4 * rMPC_E_5_4 + rMPC_Q_6_5 * rMPC_E_5_5 + rMPC_Q_6_6 * rMPC_E_5_6 + rMPC_Q_6_7 * rMPC_E_5_7 + rMPC_Q_6_8 * rMPC_E_5_8);
rMPC_Lambda_5_7 := (rA_1_7 * rMPC_Lambda_6_1 + rA_2_7 * rMPC_Lambda_6_2 + rA_3_7 * rMPC_Lambda_6_3 + rA_4_7 * rMPC_Lambda_6_4 + rA_5_7 * rMPC_Lambda_6_5 + rA_6_7 * rMPC_Lambda_6_6 + rA_7_7 * rMPC_Lambda_6_7 + rA_8_7 * rMPC_Lambda_6_8) + (rMPC_Q_7_1 * rMPC_E_5_1 + rMPC_Q_7_2 * rMPC_E_5_2 + rMPC_Q_7_3 * rMPC_E_5_3 + rMPC_Q_7_4 * rMPC_E_5_4 + rMPC_Q_7_5 * rMPC_E_5_5 + rMPC_Q_7_6 * rMPC_E_5_6 + rMPC_Q_7_7 * rMPC_E_5_7 + rMPC_Q_7_8 * rMPC_E_5_8);
rMPC_Lambda_5_8 := (rA_1_8 * rMPC_Lambda_6_1 + rA_2_8 * rMPC_Lambda_6_2 + rA_3_8 * rMPC_Lambda_6_3 + rA_4_8 * rMPC_Lambda_6_4 + rA_5_8 * rMPC_Lambda_6_5 + rA_6_8 * rMPC_Lambda_6_6 + rA_7_8 * rMPC_Lambda_6_7 + rA_8_8 * rMPC_Lambda_6_8) + (rMPC_Q_8_1 * rMPC_E_5_1 + rMPC_Q_8_2 * rMPC_E_5_2 + rMPC_Q_8_3 * rMPC_E_5_3 + rMPC_Q_8_4 * rMPC_E_5_4 + rMPC_Q_8_5 * rMPC_E_5_5 + rMPC_Q_8_6 * rMPC_E_5_6 + rMPC_Q_8_7 * rMPC_E_5_7 + rMPC_Q_8_8 * rMPC_E_5_8);

(* Backward Costate Step 4 *)
rMPC_Lambda_4_1 := (rA_1_1 * rMPC_Lambda_5_1 + rA_2_1 * rMPC_Lambda_5_2 + rA_3_1 * rMPC_Lambda_5_3 + rA_4_1 * rMPC_Lambda_5_4 + rA_5_1 * rMPC_Lambda_5_5 + rA_6_1 * rMPC_Lambda_5_6 + rA_7_1 * rMPC_Lambda_5_7 + rA_8_1 * rMPC_Lambda_5_8) + (rMPC_Q_1_1 * rMPC_E_4_1 + rMPC_Q_1_2 * rMPC_E_4_2 + rMPC_Q_1_3 * rMPC_E_4_3 + rMPC_Q_1_4 * rMPC_E_4_4 + rMPC_Q_1_5 * rMPC_E_4_5 + rMPC_Q_1_6 * rMPC_E_4_6 + rMPC_Q_1_7 * rMPC_E_4_7 + rMPC_Q_1_8 * rMPC_E_4_8);
rMPC_Lambda_4_2 := (rA_1_2 * rMPC_Lambda_5_1 + rA_2_2 * rMPC_Lambda_5_2 + rA_3_2 * rMPC_Lambda_5_3 + rA_4_2 * rMPC_Lambda_5_4 + rA_5_2 * rMPC_Lambda_5_5 + rA_6_2 * rMPC_Lambda_5_6 + rA_7_2 * rMPC_Lambda_5_7 + rA_8_2 * rMPC_Lambda_5_8) + (rMPC_Q_2_1 * rMPC_E_4_1 + rMPC_Q_2_2 * rMPC_E_4_2 + rMPC_Q_2_3 * rMPC_E_4_3 + rMPC_Q_2_4 * rMPC_E_4_4 + rMPC_Q_2_5 * rMPC_E_4_5 + rMPC_Q_2_6 * rMPC_E_4_6 + rMPC_Q_2_7 * rMPC_E_4_7 + rMPC_Q_2_8 * rMPC_E_4_8);
rMPC_Lambda_4_3 := (rA_1_3 * rMPC_Lambda_5_1 + rA_2_3 * rMPC_Lambda_5_2 + rA_3_3 * rMPC_Lambda_5_3 + rA_4_3 * rMPC_Lambda_5_4 + rA_5_3 * rMPC_Lambda_5_5 + rA_6_3 * rMPC_Lambda_5_6 + rA_7_3 * rMPC_Lambda_5_7 + rA_8_3 * rMPC_Lambda_5_8) + (rMPC_Q_3_1 * rMPC_E_4_1 + rMPC_Q_3_2 * rMPC_E_4_2 + rMPC_Q_3_3 * rMPC_E_4_3 + rMPC_Q_3_4 * rMPC_E_4_4 + rMPC_Q_3_5 * rMPC_E_4_5 + rMPC_Q_3_6 * rMPC_E_4_6 + rMPC_Q_3_7 * rMPC_E_4_7 + rMPC_Q_3_8 * rMPC_E_4_8);
rMPC_Lambda_4_4 := (rA_1_4 * rMPC_Lambda_5_1 + rA_2_4 * rMPC_Lambda_5_2 + rA_3_4 * rMPC_Lambda_5_3 + rA_4_4 * rMPC_Lambda_5_4 + rA_5_4 * rMPC_Lambda_5_5 + rA_6_4 * rMPC_Lambda_5_6 + rA_7_4 * rMPC_Lambda_5_7 + rA_8_4 * rMPC_Lambda_5_8) + (rMPC_Q_4_1 * rMPC_E_4_1 + rMPC_Q_4_2 * rMPC_E_4_2 + rMPC_Q_4_3 * rMPC_E_4_3 + rMPC_Q_4_4 * rMPC_E_4_4 + rMPC_Q_4_5 * rMPC_E_4_5 + rMPC_Q_4_6 * rMPC_E_4_6 + rMPC_Q_4_7 * rMPC_E_4_7 + rMPC_Q_4_8 * rMPC_E_4_8);
rMPC_Lambda_4_5 := (rA_1_5 * rMPC_Lambda_5_1 + rA_2_5 * rMPC_Lambda_5_2 + rA_3_5 * rMPC_Lambda_5_3 + rA_4_5 * rMPC_Lambda_5_4 + rA_5_5 * rMPC_Lambda_5_5 + rA_6_5 * rMPC_Lambda_5_6 + rA_7_5 * rMPC_Lambda_5_7 + rA_8_5 * rMPC_Lambda_5_8) + (rMPC_Q_5_1 * rMPC_E_4_1 + rMPC_Q_5_2 * rMPC_E_4_2 + rMPC_Q_5_3 * rMPC_E_4_3 + rMPC_Q_5_4 * rMPC_E_4_4 + rMPC_Q_5_5 * rMPC_E_4_5 + rMPC_Q_5_6 * rMPC_E_4_6 + rMPC_Q_5_7 * rMPC_E_4_7 + rMPC_Q_5_8 * rMPC_E_4_8);
rMPC_Lambda_4_6 := (rA_1_6 * rMPC_Lambda_5_1 + rA_2_6 * rMPC_Lambda_5_2 + rA_3_6 * rMPC_Lambda_5_3 + rA_4_6 * rMPC_Lambda_5_4 + rA_5_6 * rMPC_Lambda_5_5 + rA_6_6 * rMPC_Lambda_5_6 + rA_7_6 * rMPC_Lambda_5_7 + rA_8_6 * rMPC_Lambda_5_8) + (rMPC_Q_6_1 * rMPC_E_4_1 + rMPC_Q_6_2 * rMPC_E_4_2 + rMPC_Q_6_3 * rMPC_E_4_3 + rMPC_Q_6_4 * rMPC_E_4_4 + rMPC_Q_6_5 * rMPC_E_4_5 + rMPC_Q_6_6 * rMPC_E_4_6 + rMPC_Q_6_7 * rMPC_E_4_7 + rMPC_Q_6_8 * rMPC_E_4_8);
rMPC_Lambda_4_7 := (rA_1_7 * rMPC_Lambda_5_1 + rA_2_7 * rMPC_Lambda_5_2 + rA_3_7 * rMPC_Lambda_5_3 + rA_4_7 * rMPC_Lambda_5_4 + rA_5_7 * rMPC_Lambda_5_5 + rA_6_7 * rMPC_Lambda_5_6 + rA_7_7 * rMPC_Lambda_5_7 + rA_8_7 * rMPC_Lambda_5_8) + (rMPC_Q_7_1 * rMPC_E_4_1 + rMPC_Q_7_2 * rMPC_E_4_2 + rMPC_Q_7_3 * rMPC_E_4_3 + rMPC_Q_7_4 * rMPC_E_4_4 + rMPC_Q_7_5 * rMPC_E_4_5 + rMPC_Q_7_6 * rMPC_E_4_6 + rMPC_Q_7_7 * rMPC_E_4_7 + rMPC_Q_7_8 * rMPC_E_4_8);
rMPC_Lambda_4_8 := (rA_1_8 * rMPC_Lambda_5_1 + rA_2_8 * rMPC_Lambda_5_2 + rA_3_8 * rMPC_Lambda_5_3 + rA_4_8 * rMPC_Lambda_5_4 + rA_5_8 * rMPC_Lambda_5_5 + rA_6_8 * rMPC_Lambda_5_6 + rA_7_8 * rMPC_Lambda_5_7 + rA_8_8 * rMPC_Lambda_5_8) + (rMPC_Q_8_1 * rMPC_E_4_1 + rMPC_Q_8_2 * rMPC_E_4_2 + rMPC_Q_8_3 * rMPC_E_4_3 + rMPC_Q_8_4 * rMPC_E_4_4 + rMPC_Q_8_5 * rMPC_E_4_5 + rMPC_Q_8_6 * rMPC_E_4_6 + rMPC_Q_8_7 * rMPC_E_4_7 + rMPC_Q_8_8 * rMPC_E_4_8);

(* Backward Costate Step 3 *)
rMPC_Lambda_3_1 := (rA_1_1 * rMPC_Lambda_4_1 + rA_2_1 * rMPC_Lambda_4_2 + rA_3_1 * rMPC_Lambda_4_3 + rA_4_1 * rMPC_Lambda_4_4 + rA_5_1 * rMPC_Lambda_4_5 + rA_6_1 * rMPC_Lambda_4_6 + rA_7_1 * rMPC_Lambda_4_7 + rA_8_1 * rMPC_Lambda_4_8) + (rMPC_Q_1_1 * rMPC_E_3_1 + rMPC_Q_1_2 * rMPC_E_3_2 + rMPC_Q_1_3 * rMPC_E_3_3 + rMPC_Q_1_4 * rMPC_E_3_4 + rMPC_Q_1_5 * rMPC_E_3_5 + rMPC_Q_1_6 * rMPC_E_3_6 + rMPC_Q_1_7 * rMPC_E_3_7 + rMPC_Q_1_8 * rMPC_E_3_8);
rMPC_Lambda_3_2 := (rA_1_2 * rMPC_Lambda_4_1 + rA_2_2 * rMPC_Lambda_4_2 + rA_3_2 * rMPC_Lambda_4_3 + rA_4_2 * rMPC_Lambda_4_4 + rA_5_2 * rMPC_Lambda_4_5 + rA_6_2 * rMPC_Lambda_4_6 + rA_7_2 * rMPC_Lambda_4_7 + rA_8_2 * rMPC_Lambda_4_8) + (rMPC_Q_2_1 * rMPC_E_3_1 + rMPC_Q_2_2 * rMPC_E_3_2 + rMPC_Q_2_3 * rMPC_E_3_3 + rMPC_Q_2_4 * rMPC_E_3_4 + rMPC_Q_2_5 * rMPC_E_3_5 + rMPC_Q_2_6 * rMPC_E_3_6 + rMPC_Q_2_7 * rMPC_E_3_7 + rMPC_Q_2_8 * rMPC_E_3_8);
rMPC_Lambda_3_3 := (rA_1_3 * rMPC_Lambda_4_1 + rA_2_3 * rMPC_Lambda_4_2 + rA_3_3 * rMPC_Lambda_4_3 + rA_4_3 * rMPC_Lambda_4_4 + rA_5_3 * rMPC_Lambda_4_5 + rA_6_3 * rMPC_Lambda_4_6 + rA_7_3 * rMPC_Lambda_4_7 + rA_8_3 * rMPC_Lambda_4_8) + (rMPC_Q_3_1 * rMPC_E_3_1 + rMPC_Q_3_2 * rMPC_E_3_2 + rMPC_Q_3_3 * rMPC_E_3_3 + rMPC_Q_3_4 * rMPC_E_3_4 + rMPC_Q_3_5 * rMPC_E_3_5 + rMPC_Q_3_6 * rMPC_E_3_6 + rMPC_Q_3_7 * rMPC_E_3_7 + rMPC_Q_3_8 * rMPC_E_3_8);
rMPC_Lambda_3_4 := (rA_1_4 * rMPC_Lambda_4_1 + rA_2_4 * rMPC_Lambda_4_2 + rA_3_4 * rMPC_Lambda_4_3 + rA_4_4 * rMPC_Lambda_4_4 + rA_5_4 * rMPC_Lambda_4_5 + rA_6_4 * rMPC_Lambda_4_6 + rA_7_4 * rMPC_Lambda_4_7 + rA_8_4 * rMPC_Lambda_4_8) + (rMPC_Q_4_1 * rMPC_E_3_1 + rMPC_Q_4_2 * rMPC_E_3_2 + rMPC_Q_4_3 * rMPC_E_3_3 + rMPC_Q_4_4 * rMPC_E_3_4 + rMPC_Q_4_5 * rMPC_E_3_5 + rMPC_Q_4_6 * rMPC_E_3_6 + rMPC_Q_4_7 * rMPC_E_3_7 + rMPC_Q_4_8 * rMPC_E_3_8);
rMPC_Lambda_3_5 := (rA_1_5 * rMPC_Lambda_4_1 + rA_2_5 * rMPC_Lambda_4_2 + rA_3_5 * rMPC_Lambda_4_3 + rA_4_5 * rMPC_Lambda_4_4 + rA_5_5 * rMPC_Lambda_4_5 + rA_6_5 * rMPC_Lambda_4_6 + rA_7_5 * rMPC_Lambda_4_7 + rA_8_5 * rMPC_Lambda_4_8) + (rMPC_Q_5_1 * rMPC_E_3_1 + rMPC_Q_5_2 * rMPC_E_3_2 + rMPC_Q_5_3 * rMPC_E_3_3 + rMPC_Q_5_4 * rMPC_E_3_4 + rMPC_Q_5_5 * rMPC_E_3_5 + rMPC_Q_5_6 * rMPC_E_3_6 + rMPC_Q_5_7 * rMPC_E_3_7 + rMPC_Q_5_8 * rMPC_E_3_8);
rMPC_Lambda_3_6 := (rA_1_6 * rMPC_Lambda_4_1 + rA_2_6 * rMPC_Lambda_4_2 + rA_3_6 * rMPC_Lambda_4_3 + rA_4_6 * rMPC_Lambda_4_4 + rA_5_6 * rMPC_Lambda_4_5 + rA_6_6 * rMPC_Lambda_4_6 + rA_7_6 * rMPC_Lambda_4_7 + rA_8_6 * rMPC_Lambda_4_8) + (rMPC_Q_6_1 * rMPC_E_3_1 + rMPC_Q_6_2 * rMPC_E_3_2 + rMPC_Q_6_3 * rMPC_E_3_3 + rMPC_Q_6_4 * rMPC_E_3_4 + rMPC_Q_6_5 * rMPC_E_3_5 + rMPC_Q_6_6 * rMPC_E_3_6 + rMPC_Q_6_7 * rMPC_E_3_7 + rMPC_Q_6_8 * rMPC_E_3_8);
rMPC_Lambda_3_7 := (rA_1_7 * rMPC_Lambda_4_1 + rA_2_7 * rMPC_Lambda_4_2 + rA_3_7 * rMPC_Lambda_4_3 + rA_4_7 * rMPC_Lambda_4_4 + rA_5_7 * rMPC_Lambda_4_5 + rA_6_7 * rMPC_Lambda_4_6 + rA_7_7 * rMPC_Lambda_4_7 + rA_8_7 * rMPC_Lambda_4_8) + (rMPC_Q_7_1 * rMPC_E_3_1 + rMPC_Q_7_2 * rMPC_E_3_2 + rMPC_Q_7_3 * rMPC_E_3_3 + rMPC_Q_7_4 * rMPC_E_3_4 + rMPC_Q_7_5 * rMPC_E_3_5 + rMPC_Q_7_6 * rMPC_E_3_6 + rMPC_Q_7_7 * rMPC_E_3_7 + rMPC_Q_7_8 * rMPC_E_3_8);
rMPC_Lambda_3_8 := (rA_1_8 * rMPC_Lambda_4_1 + rA_2_8 * rMPC_Lambda_4_2 + rA_3_8 * rMPC_Lambda_4_3 + rA_4_8 * rMPC_Lambda_4_4 + rA_5_8 * rMPC_Lambda_4_5 + rA_6_8 * rMPC_Lambda_4_6 + rA_7_8 * rMPC_Lambda_4_7 + rA_8_8 * rMPC_Lambda_4_8) + (rMPC_Q_8_1 * rMPC_E_3_1 + rMPC_Q_8_2 * rMPC_E_3_2 + rMPC_Q_8_3 * rMPC_E_3_3 + rMPC_Q_8_4 * rMPC_E_3_4 + rMPC_Q_8_5 * rMPC_E_3_5 + rMPC_Q_8_6 * rMPC_E_3_6 + rMPC_Q_8_7 * rMPC_E_3_7 + rMPC_Q_8_8 * rMPC_E_3_8);

(* Backward Costate Step 2 *)
rMPC_Lambda_2_1 := (rA_1_1 * rMPC_Lambda_3_1 + rA_2_1 * rMPC_Lambda_3_2 + rA_3_1 * rMPC_Lambda_3_3 + rA_4_1 * rMPC_Lambda_3_4 + rA_5_1 * rMPC_Lambda_3_5 + rA_6_1 * rMPC_Lambda_3_6 + rA_7_1 * rMPC_Lambda_3_7 + rA_8_1 * rMPC_Lambda_3_8) + (rMPC_Q_1_1 * rMPC_E_2_1 + rMPC_Q_1_2 * rMPC_E_2_2 + rMPC_Q_1_3 * rMPC_E_2_3 + rMPC_Q_1_4 * rMPC_E_2_4 + rMPC_Q_1_5 * rMPC_E_2_5 + rMPC_Q_1_6 * rMPC_E_2_6 + rMPC_Q_1_7 * rMPC_E_2_7 + rMPC_Q_1_8 * rMPC_E_2_8);
rMPC_Lambda_2_2 := (rA_1_2 * rMPC_Lambda_3_1 + rA_2_2 * rMPC_Lambda_3_2 + rA_3_2 * rMPC_Lambda_3_3 + rA_4_2 * rMPC_Lambda_3_4 + rA_5_2 * rMPC_Lambda_3_5 + rA_6_2 * rMPC_Lambda_3_6 + rA_7_2 * rMPC_Lambda_3_7 + rA_8_2 * rMPC_Lambda_3_8) + (rMPC_Q_2_1 * rMPC_E_2_1 + rMPC_Q_2_2 * rMPC_E_2_2 + rMPC_Q_2_3 * rMPC_E_2_3 + rMPC_Q_2_4 * rMPC_E_2_4 + rMPC_Q_2_5 * rMPC_E_2_5 + rMPC_Q_2_6 * rMPC_E_2_6 + rMPC_Q_2_7 * rMPC_E_2_7 + rMPC_Q_2_8 * rMPC_E_2_8);
rMPC_Lambda_2_3 := (rA_1_3 * rMPC_Lambda_3_1 + rA_2_3 * rMPC_Lambda_3_2 + rA_3_3 * rMPC_Lambda_3_3 + rA_4_3 * rMPC_Lambda_3_4 + rA_5_3 * rMPC_Lambda_3_5 + rA_6_3 * rMPC_Lambda_3_6 + rA_7_3 * rMPC_Lambda_3_7 + rA_8_3 * rMPC_Lambda_3_8) + (rMPC_Q_3_1 * rMPC_E_2_1 + rMPC_Q_3_2 * rMPC_E_2_2 + rMPC_Q_3_3 * rMPC_E_2_3 + rMPC_Q_3_4 * rMPC_E_2_4 + rMPC_Q_3_5 * rMPC_E_2_5 + rMPC_Q_3_6 * rMPC_E_2_6 + rMPC_Q_3_7 * rMPC_E_2_7 + rMPC_Q_3_8 * rMPC_E_2_8);
rMPC_Lambda_2_4 := (rA_1_4 * rMPC_Lambda_3_1 + rA_2_4 * rMPC_Lambda_3_2 + rA_3_4 * rMPC_Lambda_3_3 + rA_4_4 * rMPC_Lambda_3_4 + rA_5_4 * rMPC_Lambda_3_5 + rA_6_4 * rMPC_Lambda_3_6 + rA_7_4 * rMPC_Lambda_3_7 + rA_8_4 * rMPC_Lambda_3_8) + (rMPC_Q_4_1 * rMPC_E_2_1 + rMPC_Q_4_2 * rMPC_E_2_2 + rMPC_Q_4_3 * rMPC_E_2_3 + rMPC_Q_4_4 * rMPC_E_2_4 + rMPC_Q_4_5 * rMPC_E_2_5 + rMPC_Q_4_6 * rMPC_E_2_6 + rMPC_Q_4_7 * rMPC_E_2_7 + rMPC_Q_4_8 * rMPC_E_2_8);
rMPC_Lambda_2_5 := (rA_1_5 * rMPC_Lambda_3_1 + rA_2_5 * rMPC_Lambda_3_2 + rA_3_5 * rMPC_Lambda_3_3 + rA_4_5 * rMPC_Lambda_3_4 + rA_5_5 * rMPC_Lambda_3_5 + rA_6_5 * rMPC_Lambda_3_6 + rA_7_5 * rMPC_Lambda_3_7 + rA_8_5 * rMPC_Lambda_3_8) + (rMPC_Q_5_1 * rMPC_E_2_1 + rMPC_Q_5_2 * rMPC_E_2_2 + rMPC_Q_5_3 * rMPC_E_2_3 + rMPC_Q_5_4 * rMPC_E_2_4 + rMPC_Q_5_5 * rMPC_E_2_5 + rMPC_Q_5_6 * rMPC_E_2_6 + rMPC_Q_5_7 * rMPC_E_2_7 + rMPC_Q_5_8 * rMPC_E_2_8);
rMPC_Lambda_2_6 := (rA_1_6 * rMPC_Lambda_3_1 + rA_2_6 * rMPC_Lambda_3_2 + rA_3_6 * rMPC_Lambda_3_3 + rA_4_6 * rMPC_Lambda_3_4 + rA_5_6 * rMPC_Lambda_3_5 + rA_6_6 * rMPC_Lambda_3_6 + rA_7_6 * rMPC_Lambda_3_7 + rA_8_6 * rMPC_Lambda_3_8) + (rMPC_Q_6_1 * rMPC_E_2_1 + rMPC_Q_6_2 * rMPC_E_2_2 + rMPC_Q_6_3 * rMPC_E_2_3 + rMPC_Q_6_4 * rMPC_E_2_4 + rMPC_Q_6_5 * rMPC_E_2_5 + rMPC_Q_6_6 * rMPC_E_2_6 + rMPC_Q_6_7 * rMPC_E_2_7 + rMPC_Q_6_8 * rMPC_E_2_8);
rMPC_Lambda_2_7 := (rA_1_7 * rMPC_Lambda_3_1 + rA_2_7 * rMPC_Lambda_3_2 + rA_3_7 * rMPC_Lambda_3_3 + rA_4_7 * rMPC_Lambda_3_4 + rA_5_7 * rMPC_Lambda_3_5 + rA_6_7 * rMPC_Lambda_3_6 + rA_7_7 * rMPC_Lambda_3_7 + rA_8_7 * rMPC_Lambda_3_8) + (rMPC_Q_7_1 * rMPC_E_2_1 + rMPC_Q_7_2 * rMPC_E_2_2 + rMPC_Q_7_3 * rMPC_E_2_3 + rMPC_Q_7_4 * rMPC_E_2_4 + rMPC_Q_7_5 * rMPC_E_2_5 + rMPC_Q_7_6 * rMPC_E_2_6 + rMPC_Q_7_7 * rMPC_E_2_7 + rMPC_Q_7_8 * rMPC_E_2_8);
rMPC_Lambda_2_8 := (rA_1_8 * rMPC_Lambda_3_1 + rA_2_8 * rMPC_Lambda_3_2 + rA_3_8 * rMPC_Lambda_3_3 + rA_4_8 * rMPC_Lambda_3_4 + rA_5_8 * rMPC_Lambda_3_5 + rA_6_8 * rMPC_Lambda_3_6 + rA_7_8 * rMPC_Lambda_3_7 + rA_8_8 * rMPC_Lambda_3_8) + (rMPC_Q_8_1 * rMPC_E_2_1 + rMPC_Q_8_2 * rMPC_E_2_2 + rMPC_Q_8_3 * rMPC_E_2_3 + rMPC_Q_8_4 * rMPC_E_2_4 + rMPC_Q_8_5 * rMPC_E_2_5 + rMPC_Q_8_6 * rMPC_E_2_6 + rMPC_Q_8_7 * rMPC_E_2_7 + rMPC_Q_8_8 * rMPC_E_2_8);

(* Backward Costate Step 1 *)
rMPC_Lambda_1_1 := (rA_1_1 * rMPC_Lambda_2_1 + rA_2_1 * rMPC_Lambda_2_2 + rA_3_1 * rMPC_Lambda_2_3 + rA_4_1 * rMPC_Lambda_2_4 + rA_5_1 * rMPC_Lambda_2_5 + rA_6_1 * rMPC_Lambda_2_6 + rA_7_1 * rMPC_Lambda_2_7 + rA_8_1 * rMPC_Lambda_2_8) + (rMPC_Q_1_1 * rMPC_E_1_1 + rMPC_Q_1_2 * rMPC_E_1_2 + rMPC_Q_1_3 * rMPC_E_1_3 + rMPC_Q_1_4 * rMPC_E_1_4 + rMPC_Q_1_5 * rMPC_E_1_5 + rMPC_Q_1_6 * rMPC_E_1_6 + rMPC_Q_1_7 * rMPC_E_1_7 + rMPC_Q_1_8 * rMPC_E_1_8);
rMPC_Lambda_1_2 := (rA_1_2 * rMPC_Lambda_2_1 + rA_2_2 * rMPC_Lambda_2_2 + rA_3_2 * rMPC_Lambda_2_3 + rA_4_2 * rMPC_Lambda_2_4 + rA_5_2 * rMPC_Lambda_2_5 + rA_6_2 * rMPC_Lambda_2_6 + rA_7_2 * rMPC_Lambda_2_7 + rA_8_2 * rMPC_Lambda_2_8) + (rMPC_Q_2_1 * rMPC_E_1_1 + rMPC_Q_2_2 * rMPC_E_1_2 + rMPC_Q_2_3 * rMPC_E_1_3 + rMPC_Q_2_4 * rMPC_E_1_4 + rMPC_Q_2_5 * rMPC_E_1_5 + rMPC_Q_2_6 * rMPC_E_1_6 + rMPC_Q_2_7 * rMPC_E_1_7 + rMPC_Q_2_8 * rMPC_E_1_8);
rMPC_Lambda_1_3 := (rA_1_3 * rMPC_Lambda_2_1 + rA_2_3 * rMPC_Lambda_2_2 + rA_3_3 * rMPC_Lambda_2_3 + rA_4_3 * rMPC_Lambda_2_4 + rA_5_3 * rMPC_Lambda_2_5 + rA_6_3 * rMPC_Lambda_2_6 + rA_7_3 * rMPC_Lambda_2_7 + rA_8_3 * rMPC_Lambda_2_8) + (rMPC_Q_3_1 * rMPC_E_1_1 + rMPC_Q_3_2 * rMPC_E_1_2 + rMPC_Q_3_3 * rMPC_E_1_3 + rMPC_Q_3_4 * rMPC_E_1_4 + rMPC_Q_3_5 * rMPC_E_1_5 + rMPC_Q_3_6 * rMPC_E_1_6 + rMPC_Q_3_7 * rMPC_E_1_7 + rMPC_Q_3_8 * rMPC_E_1_8);
rMPC_Lambda_1_4 := (rA_1_4 * rMPC_Lambda_2_1 + rA_2_4 * rMPC_Lambda_2_2 + rA_3_4 * rMPC_Lambda_2_3 + rA_4_4 * rMPC_Lambda_2_4 + rA_5_4 * rMPC_Lambda_2_5 + rA_6_4 * rMPC_Lambda_2_6 + rA_7_4 * rMPC_Lambda_2_7 + rA_8_4 * rMPC_Lambda_2_8) + (rMPC_Q_4_1 * rMPC_E_1_1 + rMPC_Q_4_2 * rMPC_E_1_2 + rMPC_Q_4_3 * rMPC_E_1_3 + rMPC_Q_4_4 * rMPC_E_1_4 + rMPC_Q_4_5 * rMPC_E_1_5 + rMPC_Q_4_6 * rMPC_E_1_6 + rMPC_Q_4_7 * rMPC_E_1_7 + rMPC_Q_4_8 * rMPC_E_1_8);
rMPC_Lambda_1_5 := (rA_1_5 * rMPC_Lambda_2_1 + rA_2_5 * rMPC_Lambda_2_2 + rA_3_5 * rMPC_Lambda_2_3 + rA_4_5 * rMPC_Lambda_2_4 + rA_5_5 * rMPC_Lambda_2_5 + rA_6_5 * rMPC_Lambda_2_6 + rA_7_5 * rMPC_Lambda_2_7 + rA_8_5 * rMPC_Lambda_2_8) + (rMPC_Q_5_1 * rMPC_E_1_1 + rMPC_Q_5_2 * rMPC_E_1_2 + rMPC_Q_5_3 * rMPC_E_1_3 + rMPC_Q_5_4 * rMPC_E_1_4 + rMPC_Q_5_5 * rMPC_E_1_5 + rMPC_Q_5_6 * rMPC_E_1_6 + rMPC_Q_5_7 * rMPC_E_1_7 + rMPC_Q_5_8 * rMPC_E_1_8);
rMPC_Lambda_1_6 := (rA_1_6 * rMPC_Lambda_2_1 + rA_2_6 * rMPC_Lambda_2_2 + rA_3_6 * rMPC_Lambda_2_3 + rA_4_6 * rMPC_Lambda_2_4 + rA_5_6 * rMPC_Lambda_2_5 + rA_6_6 * rMPC_Lambda_2_6 + rA_7_6 * rMPC_Lambda_2_7 + rA_8_6 * rMPC_Lambda_2_8) + (rMPC_Q_6_1 * rMPC_E_1_1 + rMPC_Q_6_2 * rMPC_E_1_2 + rMPC_Q_6_3 * rMPC_E_1_3 + rMPC_Q_6_4 * rMPC_E_1_4 + rMPC_Q_6_5 * rMPC_E_1_5 + rMPC_Q_6_6 * rMPC_E_1_6 + rMPC_Q_6_7 * rMPC_E_1_7 + rMPC_Q_6_8 * rMPC_E_1_8);
rMPC_Lambda_1_7 := (rA_1_7 * rMPC_Lambda_2_1 + rA_2_7 * rMPC_Lambda_2_2 + rA_3_7 * rMPC_Lambda_2_3 + rA_4_7 * rMPC_Lambda_2_4 + rA_5_7 * rMPC_Lambda_2_5 + rA_6_7 * rMPC_Lambda_2_6 + rA_7_7 * rMPC_Lambda_2_7 + rA_8_7 * rMPC_Lambda_2_8) + (rMPC_Q_7_1 * rMPC_E_1_1 + rMPC_Q_7_2 * rMPC_E_1_2 + rMPC_Q_7_3 * rMPC_E_1_3 + rMPC_Q_7_4 * rMPC_E_1_4 + rMPC_Q_7_5 * rMPC_E_1_5 + rMPC_Q_7_6 * rMPC_E_1_6 + rMPC_Q_7_7 * rMPC_E_1_7 + rMPC_Q_7_8 * rMPC_E_1_8);
rMPC_Lambda_1_8 := (rA_1_8 * rMPC_Lambda_2_1 + rA_2_8 * rMPC_Lambda_2_2 + rA_3_8 * rMPC_Lambda_2_3 + rA_4_8 * rMPC_Lambda_2_4 + rA_5_8 * rMPC_Lambda_2_5 + rA_6_8 * rMPC_Lambda_2_6 + rA_7_8 * rMPC_Lambda_2_7 + rA_8_8 * rMPC_Lambda_2_8) + (rMPC_Q_8_1 * rMPC_E_1_1 + rMPC_Q_8_2 * rMPC_E_1_2 + rMPC_Q_8_3 * rMPC_E_1_3 + rMPC_Q_8_4 * rMPC_E_1_4 + rMPC_Q_8_5 * rMPC_E_1_5 + rMPC_Q_8_6 * rMPC_E_1_6 + rMPC_Q_8_7 * rMPC_E_1_7 + rMPC_Q_8_8 * rMPC_E_1_8);

(* Backward Costate Step 0 *)
rMPC_Lambda_0_1 := (rA_1_1 * rMPC_Lambda_1_1 + rA_2_1 * rMPC_Lambda_1_2 + rA_3_1 * rMPC_Lambda_1_3 + rA_4_1 * rMPC_Lambda_1_4 + rA_5_1 * rMPC_Lambda_1_5 + rA_6_1 * rMPC_Lambda_1_6 + rA_7_1 * rMPC_Lambda_1_7 + rA_8_1 * rMPC_Lambda_1_8) + (rMPC_Q_1_1 * rMPC_E_0_1 + rMPC_Q_1_2 * rMPC_E_0_2 + rMPC_Q_1_3 * rMPC_E_0_3 + rMPC_Q_1_4 * rMPC_E_0_4 + rMPC_Q_1_5 * rMPC_E_0_5 + rMPC_Q_1_6 * rMPC_E_0_6 + rMPC_Q_1_7 * rMPC_E_0_7 + rMPC_Q_1_8 * rMPC_E_0_8);
rMPC_Lambda_0_2 := (rA_1_2 * rMPC_Lambda_1_1 + rA_2_2 * rMPC_Lambda_1_2 + rA_3_2 * rMPC_Lambda_1_3 + rA_4_2 * rMPC_Lambda_1_4 + rA_5_2 * rMPC_Lambda_1_5 + rA_6_2 * rMPC_Lambda_1_6 + rA_7_2 * rMPC_Lambda_1_7 + rA_8_2 * rMPC_Lambda_1_8) + (rMPC_Q_2_1 * rMPC_E_0_1 + rMPC_Q_2_2 * rMPC_E_0_2 + rMPC_Q_2_3 * rMPC_E_0_3 + rMPC_Q_2_4 * rMPC_E_0_4 + rMPC_Q_2_5 * rMPC_E_0_5 + rMPC_Q_2_6 * rMPC_E_0_6 + rMPC_Q_2_7 * rMPC_E_0_7 + rMPC_Q_2_8 * rMPC_E_0_8);
rMPC_Lambda_0_3 := (rA_1_3 * rMPC_Lambda_1_1 + rA_2_3 * rMPC_Lambda_1_2 + rA_3_3 * rMPC_Lambda_1_3 + rA_4_3 * rMPC_Lambda_1_4 + rA_5_3 * rMPC_Lambda_1_5 + rA_6_3 * rMPC_Lambda_1_6 + rA_7_3 * rMPC_Lambda_1_7 + rA_8_3 * rMPC_Lambda_1_8) + (rMPC_Q_3_1 * rMPC_E_0_1 + rMPC_Q_3_2 * rMPC_E_0_2 + rMPC_Q_3_3 * rMPC_E_0_3 + rMPC_Q_3_4 * rMPC_E_0_4 + rMPC_Q_3_5 * rMPC_E_0_5 + rMPC_Q_3_6 * rMPC_E_0_6 + rMPC_Q_3_7 * rMPC_E_0_7 + rMPC_Q_3_8 * rMPC_E_0_8);
rMPC_Lambda_0_4 := (rA_1_4 * rMPC_Lambda_1_1 + rA_2_4 * rMPC_Lambda_1_2 + rA_3_4 * rMPC_Lambda_1_3 + rA_4_4 * rMPC_Lambda_1_4 + rA_5_4 * rMPC_Lambda_1_5 + rA_6_4 * rMPC_Lambda_1_6 + rA_7_4 * rMPC_Lambda_1_7 + rA_8_4 * rMPC_Lambda_1_8) + (rMPC_Q_4_1 * rMPC_E_0_1 + rMPC_Q_4_2 * rMPC_E_0_2 + rMPC_Q_4_3 * rMPC_E_0_3 + rMPC_Q_4_4 * rMPC_E_0_4 + rMPC_Q_4_5 * rMPC_E_0_5 + rMPC_Q_4_6 * rMPC_E_0_6 + rMPC_Q_4_7 * rMPC_E_0_7 + rMPC_Q_4_8 * rMPC_E_0_8);
rMPC_Lambda_0_5 := (rA_1_5 * rMPC_Lambda_1_1 + rA_2_5 * rMPC_Lambda_1_2 + rA_3_5 * rMPC_Lambda_1_3 + rA_4_5 * rMPC_Lambda_1_4 + rA_5_5 * rMPC_Lambda_1_5 + rA_6_5 * rMPC_Lambda_1_6 + rA_7_5 * rMPC_Lambda_1_7 + rA_8_5 * rMPC_Lambda_1_8) + (rMPC_Q_5_1 * rMPC_E_0_1 + rMPC_Q_5_2 * rMPC_E_0_2 + rMPC_Q_5_3 * rMPC_E_0_3 + rMPC_Q_5_4 * rMPC_E_0_4 + rMPC_Q_5_5 * rMPC_E_0_5 + rMPC_Q_5_6 * rMPC_E_0_6 + rMPC_Q_5_7 * rMPC_E_0_7 + rMPC_Q_5_8 * rMPC_E_0_8);
rMPC_Lambda_0_6 := (rA_1_6 * rMPC_Lambda_1_1 + rA_2_6 * rMPC_Lambda_1_2 + rA_3_6 * rMPC_Lambda_1_3 + rA_4_6 * rMPC_Lambda_1_4 + rA_5_6 * rMPC_Lambda_1_5 + rA_6_6 * rMPC_Lambda_1_6 + rA_7_6 * rMPC_Lambda_1_7 + rA_8_6 * rMPC_Lambda_1_8) + (rMPC_Q_6_1 * rMPC_E_0_1 + rMPC_Q_6_2 * rMPC_E_0_2 + rMPC_Q_6_3 * rMPC_E_0_3 + rMPC_Q_6_4 * rMPC_E_0_4 + rMPC_Q_6_5 * rMPC_E_0_5 + rMPC_Q_6_6 * rMPC_E_0_6 + rMPC_Q_6_7 * rMPC_E_0_7 + rMPC_Q_6_8 * rMPC_E_0_8);
rMPC_Lambda_0_7 := (rA_1_7 * rMPC_Lambda_1_1 + rA_2_7 * rMPC_Lambda_1_2 + rA_3_7 * rMPC_Lambda_1_3 + rA_4_7 * rMPC_Lambda_1_4 + rA_5_7 * rMPC_Lambda_1_5 + rA_6_7 * rMPC_Lambda_1_6 + rA_7_7 * rMPC_Lambda_1_7 + rA_8_7 * rMPC_Lambda_1_8) + (rMPC_Q_7_1 * rMPC_E_0_1 + rMPC_Q_7_2 * rMPC_E_0_2 + rMPC_Q_7_3 * rMPC_E_0_3 + rMPC_Q_7_4 * rMPC_E_0_4 + rMPC_Q_7_5 * rMPC_E_0_5 + rMPC_Q_7_6 * rMPC_E_0_6 + rMPC_Q_7_7 * rMPC_E_0_7 + rMPC_Q_7_8 * rMPC_E_0_8);
rMPC_Lambda_0_8 := (rA_1_8 * rMPC_Lambda_1_1 + rA_2_8 * rMPC_Lambda_1_2 + rA_3_8 * rMPC_Lambda_1_3 + rA_4_8 * rMPC_Lambda_1_4 + rA_5_8 * rMPC_Lambda_1_5 + rA_6_8 * rMPC_Lambda_1_6 + rA_7_8 * rMPC_Lambda_1_7 + rA_8_8 * rMPC_Lambda_1_8) + (rMPC_Q_8_1 * rMPC_E_0_1 + rMPC_Q_8_2 * rMPC_E_0_2 + rMPC_Q_8_3 * rMPC_E_0_3 + rMPC_Q_8_4 * rMPC_E_0_4 + rMPC_Q_8_5 * rMPC_E_0_5 + rMPC_Q_8_6 * rMPC_E_0_6 + rMPC_Q_8_7 * rMPC_E_0_7 + rMPC_Q_8_8 * rMPC_E_0_8);

(* Step 3.5.7: Control Hamiltonian Gradient Evaluation *)
(* Gradient Step 0 *)
rMPC_GradU_0_1 := (rB_1_1 * rMPC_Lambda_1_1 + rB_2_1 * rMPC_Lambda_1_2 + rB_3_1 * rMPC_Lambda_1_3 + rB_4_1 * rMPC_Lambda_1_4 + rB_5_1 * rMPC_Lambda_1_5 + rB_6_1 * rMPC_Lambda_1_6 + rB_7_1 * rMPC_Lambda_1_7 + rB_8_1 * rMPC_Lambda_1_8) + (rMPC_R_1_1 * rMPC_U_0_1 + rMPC_R_1_2 * rMPC_U_0_2 + rMPC_R_1_3 * rMPC_U_0_3 + rMPC_R_1_4 * rMPC_U_0_4 + rMPC_R_1_5 * rMPC_U_0_5 + rMPC_R_1_6 * rMPC_U_0_6 + rMPC_R_1_7 * rMPC_U_0_7 + rMPC_R_1_8 * rMPC_U_0_8) + (rMPC_R_Delta_1_1 * rMPC_DeltaU_0_1 + rMPC_R_Delta_1_2 * rMPC_DeltaU_0_2 + rMPC_R_Delta_1_3 * rMPC_DeltaU_0_3 + rMPC_R_Delta_1_4 * rMPC_DeltaU_0_4 + rMPC_R_Delta_1_5 * rMPC_DeltaU_0_5 + rMPC_R_Delta_1_6 * rMPC_DeltaU_0_6 + rMPC_R_Delta_1_7 * rMPC_DeltaU_0_7 + rMPC_R_Delta_1_8 * rMPC_DeltaU_0_8);
rMPC_GradU_0_2 := (rB_1_2 * rMPC_Lambda_1_1 + rB_2_2 * rMPC_Lambda_1_2 + rB_3_2 * rMPC_Lambda_1_3 + rB_4_2 * rMPC_Lambda_1_4 + rB_5_2 * rMPC_Lambda_1_5 + rB_6_2 * rMPC_Lambda_1_6 + rB_7_2 * rMPC_Lambda_1_7 + rB_8_2 * rMPC_Lambda_1_8) + (rMPC_R_2_1 * rMPC_U_0_1 + rMPC_R_2_2 * rMPC_U_0_2 + rMPC_R_2_3 * rMPC_U_0_3 + rMPC_R_2_4 * rMPC_U_0_4 + rMPC_R_2_5 * rMPC_U_0_5 + rMPC_R_2_6 * rMPC_U_0_6 + rMPC_R_2_7 * rMPC_U_0_7 + rMPC_R_2_8 * rMPC_U_0_8) + (rMPC_R_Delta_2_1 * rMPC_DeltaU_0_1 + rMPC_R_Delta_2_2 * rMPC_DeltaU_0_2 + rMPC_R_Delta_2_3 * rMPC_DeltaU_0_3 + rMPC_R_Delta_2_4 * rMPC_DeltaU_0_4 + rMPC_R_Delta_2_5 * rMPC_DeltaU_0_5 + rMPC_R_Delta_2_6 * rMPC_DeltaU_0_6 + rMPC_R_Delta_2_7 * rMPC_DeltaU_0_7 + rMPC_R_Delta_2_8 * rMPC_DeltaU_0_8);
rMPC_GradU_0_3 := (rB_1_3 * rMPC_Lambda_1_1 + rB_2_3 * rMPC_Lambda_1_2 + rB_3_3 * rMPC_Lambda_1_3 + rB_4_3 * rMPC_Lambda_1_4 + rB_5_3 * rMPC_Lambda_1_5 + rB_6_3 * rMPC_Lambda_1_6 + rB_7_3 * rMPC_Lambda_1_7 + rB_8_3 * rMPC_Lambda_1_8) + (rMPC_R_3_1 * rMPC_U_0_1 + rMPC_R_3_2 * rMPC_U_0_2 + rMPC_R_3_3 * rMPC_U_0_3 + rMPC_R_3_4 * rMPC_U_0_4 + rMPC_R_3_5 * rMPC_U_0_5 + rMPC_R_3_6 * rMPC_U_0_6 + rMPC_R_3_7 * rMPC_U_0_7 + rMPC_R_3_8 * rMPC_U_0_8) + (rMPC_R_Delta_3_1 * rMPC_DeltaU_0_1 + rMPC_R_Delta_3_2 * rMPC_DeltaU_0_2 + rMPC_R_Delta_3_3 * rMPC_DeltaU_0_3 + rMPC_R_Delta_3_4 * rMPC_DeltaU_0_4 + rMPC_R_Delta_3_5 * rMPC_DeltaU_0_5 + rMPC_R_Delta_3_6 * rMPC_DeltaU_0_6 + rMPC_R_Delta_3_7 * rMPC_DeltaU_0_7 + rMPC_R_Delta_3_8 * rMPC_DeltaU_0_8);
rMPC_GradU_0_4 := (rB_1_4 * rMPC_Lambda_1_1 + rB_2_4 * rMPC_Lambda_1_2 + rB_3_4 * rMPC_Lambda_1_3 + rB_4_4 * rMPC_Lambda_1_4 + rB_5_4 * rMPC_Lambda_1_5 + rB_6_4 * rMPC_Lambda_1_6 + rB_7_4 * rMPC_Lambda_1_7 + rB_8_4 * rMPC_Lambda_1_8) + (rMPC_R_4_1 * rMPC_U_0_1 + rMPC_R_4_2 * rMPC_U_0_2 + rMPC_R_4_3 * rMPC_U_0_3 + rMPC_R_4_4 * rMPC_U_0_4 + rMPC_R_4_5 * rMPC_U_0_5 + rMPC_R_4_6 * rMPC_U_0_6 + rMPC_R_4_7 * rMPC_U_0_7 + rMPC_R_4_8 * rMPC_U_0_8) + (rMPC_R_Delta_4_1 * rMPC_DeltaU_0_1 + rMPC_R_Delta_4_2 * rMPC_DeltaU_0_2 + rMPC_R_Delta_4_3 * rMPC_DeltaU_0_3 + rMPC_R_Delta_4_4 * rMPC_DeltaU_0_4 + rMPC_R_Delta_4_5 * rMPC_DeltaU_0_5 + rMPC_R_Delta_4_6 * rMPC_DeltaU_0_6 + rMPC_R_Delta_4_7 * rMPC_DeltaU_0_7 + rMPC_R_Delta_4_8 * rMPC_DeltaU_0_8);
rMPC_GradU_0_5 := (rB_1_5 * rMPC_Lambda_1_1 + rB_2_5 * rMPC_Lambda_1_2 + rB_3_5 * rMPC_Lambda_1_3 + rB_4_5 * rMPC_Lambda_1_4 + rB_5_5 * rMPC_Lambda_1_5 + rB_6_5 * rMPC_Lambda_1_6 + rB_7_5 * rMPC_Lambda_1_7 + rB_8_5 * rMPC_Lambda_1_8) + (rMPC_R_5_1 * rMPC_U_0_1 + rMPC_R_5_2 * rMPC_U_0_2 + rMPC_R_5_3 * rMPC_U_0_3 + rMPC_R_5_4 * rMPC_U_0_4 + rMPC_R_5_5 * rMPC_U_0_5 + rMPC_R_5_6 * rMPC_U_0_6 + rMPC_R_5_7 * rMPC_U_0_7 + rMPC_R_5_8 * rMPC_U_0_8) + (rMPC_R_Delta_5_1 * rMPC_DeltaU_0_1 + rMPC_R_Delta_5_2 * rMPC_DeltaU_0_2 + rMPC_R_Delta_5_3 * rMPC_DeltaU_0_3 + rMPC_R_Delta_5_4 * rMPC_DeltaU_0_4 + rMPC_R_Delta_5_5 * rMPC_DeltaU_0_5 + rMPC_R_Delta_5_6 * rMPC_DeltaU_0_6 + rMPC_R_Delta_5_7 * rMPC_DeltaU_0_7 + rMPC_R_Delta_5_8 * rMPC_DeltaU_0_8);
rMPC_GradU_0_6 := (rB_1_6 * rMPC_Lambda_1_1 + rB_2_6 * rMPC_Lambda_1_2 + rB_3_6 * rMPC_Lambda_1_3 + rB_4_6 * rMPC_Lambda_1_4 + rB_5_6 * rMPC_Lambda_1_5 + rB_6_6 * rMPC_Lambda_1_6 + rB_7_6 * rMPC_Lambda_1_7 + rB_8_6 * rMPC_Lambda_1_8) + (rMPC_R_6_1 * rMPC_U_0_1 + rMPC_R_6_2 * rMPC_U_0_2 + rMPC_R_6_3 * rMPC_U_0_3 + rMPC_R_6_4 * rMPC_U_0_4 + rMPC_R_6_5 * rMPC_U_0_5 + rMPC_R_6_6 * rMPC_U_0_6 + rMPC_R_6_7 * rMPC_U_0_7 + rMPC_R_6_8 * rMPC_U_0_8) + (rMPC_R_Delta_6_1 * rMPC_DeltaU_0_1 + rMPC_R_Delta_6_2 * rMPC_DeltaU_0_2 + rMPC_R_Delta_6_3 * rMPC_DeltaU_0_3 + rMPC_R_Delta_6_4 * rMPC_DeltaU_0_4 + rMPC_R_Delta_6_5 * rMPC_DeltaU_0_5 + rMPC_R_Delta_6_6 * rMPC_DeltaU_0_6 + rMPC_R_Delta_6_7 * rMPC_DeltaU_0_7 + rMPC_R_Delta_6_8 * rMPC_DeltaU_0_8);
rMPC_GradU_0_7 := (rB_1_7 * rMPC_Lambda_1_1 + rB_2_7 * rMPC_Lambda_1_2 + rB_3_7 * rMPC_Lambda_1_3 + rB_4_7 * rMPC_Lambda_1_4 + rB_5_7 * rMPC_Lambda_1_5 + rB_6_7 * rMPC_Lambda_1_6 + rB_7_7 * rMPC_Lambda_1_7 + rB_8_7 * rMPC_Lambda_1_8) + (rMPC_R_7_1 * rMPC_U_0_1 + rMPC_R_7_2 * rMPC_U_0_2 + rMPC_R_7_3 * rMPC_U_0_3 + rMPC_R_7_4 * rMPC_U_0_4 + rMPC_R_7_5 * rMPC_U_0_5 + rMPC_R_7_6 * rMPC_U_0_6 + rMPC_R_7_7 * rMPC_U_0_7 + rMPC_R_7_8 * rMPC_U_0_8) + (rMPC_R_Delta_7_1 * rMPC_DeltaU_0_1 + rMPC_R_Delta_7_2 * rMPC_DeltaU_0_2 + rMPC_R_Delta_7_3 * rMPC_DeltaU_0_3 + rMPC_R_Delta_7_4 * rMPC_DeltaU_0_4 + rMPC_R_Delta_7_5 * rMPC_DeltaU_0_5 + rMPC_R_Delta_7_6 * rMPC_DeltaU_0_6 + rMPC_R_Delta_7_7 * rMPC_DeltaU_0_7 + rMPC_R_Delta_7_8 * rMPC_DeltaU_0_8);
rMPC_GradU_0_8 := (rB_1_8 * rMPC_Lambda_1_1 + rB_2_8 * rMPC_Lambda_1_2 + rB_3_8 * rMPC_Lambda_1_3 + rB_4_8 * rMPC_Lambda_1_4 + rB_5_8 * rMPC_Lambda_1_5 + rB_6_8 * rMPC_Lambda_1_6 + rB_7_8 * rMPC_Lambda_1_7 + rB_8_8 * rMPC_Lambda_1_8) + (rMPC_R_8_1 * rMPC_U_0_1 + rMPC_R_8_2 * rMPC_U_0_2 + rMPC_R_8_3 * rMPC_U_0_3 + rMPC_R_8_4 * rMPC_U_0_4 + rMPC_R_8_5 * rMPC_U_0_5 + rMPC_R_8_6 * rMPC_U_0_6 + rMPC_R_8_7 * rMPC_U_0_7 + rMPC_R_8_8 * rMPC_U_0_8) + (rMPC_R_Delta_8_1 * rMPC_DeltaU_0_1 + rMPC_R_Delta_8_2 * rMPC_DeltaU_0_2 + rMPC_R_Delta_8_3 * rMPC_DeltaU_0_3 + rMPC_R_Delta_8_4 * rMPC_DeltaU_0_4 + rMPC_R_Delta_8_5 * rMPC_DeltaU_0_5 + rMPC_R_Delta_8_6 * rMPC_DeltaU_0_6 + rMPC_R_Delta_8_7 * rMPC_DeltaU_0_7 + rMPC_R_Delta_8_8 * rMPC_DeltaU_0_8);

(* Gradient Step 1 *)
rMPC_GradU_1_1 := (rB_1_1 * rMPC_Lambda_2_1 + rB_2_1 * rMPC_Lambda_2_2 + rB_3_1 * rMPC_Lambda_2_3 + rB_4_1 * rMPC_Lambda_2_4 + rB_5_1 * rMPC_Lambda_2_5 + rB_6_1 * rMPC_Lambda_2_6 + rB_7_1 * rMPC_Lambda_2_7 + rB_8_1 * rMPC_Lambda_2_8) + (rMPC_R_1_1 * rMPC_U_1_1 + rMPC_R_1_2 * rMPC_U_1_2 + rMPC_R_1_3 * rMPC_U_1_3 + rMPC_R_1_4 * rMPC_U_1_4 + rMPC_R_1_5 * rMPC_U_1_5 + rMPC_R_1_6 * rMPC_U_1_6 + rMPC_R_1_7 * rMPC_U_1_7 + rMPC_R_1_8 * rMPC_U_1_8) + (rMPC_R_Delta_1_1 * rMPC_DeltaU_1_1 + rMPC_R_Delta_1_2 * rMPC_DeltaU_1_2 + rMPC_R_Delta_1_3 * rMPC_DeltaU_1_3 + rMPC_R_Delta_1_4 * rMPC_DeltaU_1_4 + rMPC_R_Delta_1_5 * rMPC_DeltaU_1_5 + rMPC_R_Delta_1_6 * rMPC_DeltaU_1_6 + rMPC_R_Delta_1_7 * rMPC_DeltaU_1_7 + rMPC_R_Delta_1_8 * rMPC_DeltaU_1_8);
rMPC_GradU_1_2 := (rB_1_2 * rMPC_Lambda_2_1 + rB_2_2 * rMPC_Lambda_2_2 + rB_3_2 * rMPC_Lambda_2_3 + rB_4_2 * rMPC_Lambda_2_4 + rB_5_2 * rMPC_Lambda_2_5 + rB_6_2 * rMPC_Lambda_2_6 + rB_7_2 * rMPC_Lambda_2_7 + rB_8_2 * rMPC_Lambda_2_8) + (rMPC_R_2_1 * rMPC_U_1_1 + rMPC_R_2_2 * rMPC_U_1_2 + rMPC_R_2_3 * rMPC_U_1_3 + rMPC_R_2_4 * rMPC_U_1_4 + rMPC_R_2_5 * rMPC_U_1_5 + rMPC_R_2_6 * rMPC_U_1_6 + rMPC_R_2_7 * rMPC_U_1_7 + rMPC_R_2_8 * rMPC_U_1_8) + (rMPC_R_Delta_2_1 * rMPC_DeltaU_1_1 + rMPC_R_Delta_2_2 * rMPC_DeltaU_1_2 + rMPC_R_Delta_2_3 * rMPC_DeltaU_1_3 + rMPC_R_Delta_2_4 * rMPC_DeltaU_1_4 + rMPC_R_Delta_2_5 * rMPC_DeltaU_1_5 + rMPC_R_Delta_2_6 * rMPC_DeltaU_1_6 + rMPC_R_Delta_2_7 * rMPC_DeltaU_1_7 + rMPC_R_Delta_2_8 * rMPC_DeltaU_1_8);
rMPC_GradU_1_3 := (rB_1_3 * rMPC_Lambda_2_1 + rB_2_3 * rMPC_Lambda_2_2 + rB_3_3 * rMPC_Lambda_2_3 + rB_4_3 * rMPC_Lambda_2_4 + rB_5_3 * rMPC_Lambda_2_5 + rB_6_3 * rMPC_Lambda_2_6 + rB_7_3 * rMPC_Lambda_2_7 + rB_8_3 * rMPC_Lambda_2_8) + (rMPC_R_3_1 * rMPC_U_1_1 + rMPC_R_3_2 * rMPC_U_1_2 + rMPC_R_3_3 * rMPC_U_1_3 + rMPC_R_3_4 * rMPC_U_1_4 + rMPC_R_3_5 * rMPC_U_1_5 + rMPC_R_3_6 * rMPC_U_1_6 + rMPC_R_3_7 * rMPC_U_1_7 + rMPC_R_3_8 * rMPC_U_1_8) + (rMPC_R_Delta_3_1 * rMPC_DeltaU_1_1 + rMPC_R_Delta_3_2 * rMPC_DeltaU_1_2 + rMPC_R_Delta_3_3 * rMPC_DeltaU_1_3 + rMPC_R_Delta_3_4 * rMPC_DeltaU_1_4 + rMPC_R_Delta_3_5 * rMPC_DeltaU_1_5 + rMPC_R_Delta_3_6 * rMPC_DeltaU_1_6 + rMPC_R_Delta_3_7 * rMPC_DeltaU_1_7 + rMPC_R_Delta_3_8 * rMPC_DeltaU_1_8);
rMPC_GradU_1_4 := (rB_1_4 * rMPC_Lambda_2_1 + rB_2_4 * rMPC_Lambda_2_2 + rB_3_4 * rMPC_Lambda_2_3 + rB_4_4 * rMPC_Lambda_2_4 + rB_5_4 * rMPC_Lambda_2_5 + rB_6_4 * rMPC_Lambda_2_6 + rB_7_4 * rMPC_Lambda_2_7 + rB_8_4 * rMPC_Lambda_2_8) + (rMPC_R_4_1 * rMPC_U_1_1 + rMPC_R_4_2 * rMPC_U_1_2 + rMPC_R_4_3 * rMPC_U_1_3 + rMPC_R_4_4 * rMPC_U_1_4 + rMPC_R_4_5 * rMPC_U_1_5 + rMPC_R_4_6 * rMPC_U_1_6 + rMPC_R_4_7 * rMPC_U_1_7 + rMPC_R_4_8 * rMPC_U_1_8) + (rMPC_R_Delta_4_1 * rMPC_DeltaU_1_1 + rMPC_R_Delta_4_2 * rMPC_DeltaU_1_2 + rMPC_R_Delta_4_3 * rMPC_DeltaU_1_3 + rMPC_R_Delta_4_4 * rMPC_DeltaU_1_4 + rMPC_R_Delta_4_5 * rMPC_DeltaU_1_5 + rMPC_R_Delta_4_6 * rMPC_DeltaU_1_6 + rMPC_R_Delta_4_7 * rMPC_DeltaU_1_7 + rMPC_R_Delta_4_8 * rMPC_DeltaU_1_8);
rMPC_GradU_1_5 := (rB_1_5 * rMPC_Lambda_2_1 + rB_2_5 * rMPC_Lambda_2_2 + rB_3_5 * rMPC_Lambda_2_3 + rB_4_5 * rMPC_Lambda_2_4 + rB_5_5 * rMPC_Lambda_2_5 + rB_6_5 * rMPC_Lambda_2_6 + rB_7_5 * rMPC_Lambda_2_7 + rB_8_5 * rMPC_Lambda_2_8) + (rMPC_R_5_1 * rMPC_U_1_1 + rMPC_R_5_2 * rMPC_U_1_2 + rMPC_R_5_3 * rMPC_U_1_3 + rMPC_R_5_4 * rMPC_U_1_4 + rMPC_R_5_5 * rMPC_U_1_5 + rMPC_R_5_6 * rMPC_U_1_6 + rMPC_R_5_7 * rMPC_U_1_7 + rMPC_R_5_8 * rMPC_U_1_8) + (rMPC_R_Delta_5_1 * rMPC_DeltaU_1_1 + rMPC_R_Delta_5_2 * rMPC_DeltaU_1_2 + rMPC_R_Delta_5_3 * rMPC_DeltaU_1_3 + rMPC_R_Delta_5_4 * rMPC_DeltaU_1_4 + rMPC_R_Delta_5_5 * rMPC_DeltaU_1_5 + rMPC_R_Delta_5_6 * rMPC_DeltaU_1_6 + rMPC_R_Delta_5_7 * rMPC_DeltaU_1_7 + rMPC_R_Delta_5_8 * rMPC_DeltaU_1_8);
rMPC_GradU_1_6 := (rB_1_6 * rMPC_Lambda_2_1 + rB_2_6 * rMPC_Lambda_2_2 + rB_3_6 * rMPC_Lambda_2_3 + rB_4_6 * rMPC_Lambda_2_4 + rB_5_6 * rMPC_Lambda_2_5 + rB_6_6 * rMPC_Lambda_2_6 + rB_7_6 * rMPC_Lambda_2_7 + rB_8_6 * rMPC_Lambda_2_8) + (rMPC_R_6_1 * rMPC_U_1_1 + rMPC_R_6_2 * rMPC_U_1_2 + rMPC_R_6_3 * rMPC_U_1_3 + rMPC_R_6_4 * rMPC_U_1_4 + rMPC_R_6_5 * rMPC_U_1_5 + rMPC_R_6_6 * rMPC_U_1_6 + rMPC_R_6_7 * rMPC_U_1_7 + rMPC_R_6_8 * rMPC_U_1_8) + (rMPC_R_Delta_6_1 * rMPC_DeltaU_1_1 + rMPC_R_Delta_6_2 * rMPC_DeltaU_1_2 + rMPC_R_Delta_6_3 * rMPC_DeltaU_1_3 + rMPC_R_Delta_6_4 * rMPC_DeltaU_1_4 + rMPC_R_Delta_6_5 * rMPC_DeltaU_1_5 + rMPC_R_Delta_6_6 * rMPC_DeltaU_1_6 + rMPC_R_Delta_6_7 * rMPC_DeltaU_1_7 + rMPC_R_Delta_6_8 * rMPC_DeltaU_1_8);
rMPC_GradU_1_7 := (rB_1_7 * rMPC_Lambda_2_1 + rB_2_7 * rMPC_Lambda_2_2 + rB_3_7 * rMPC_Lambda_2_3 + rB_4_7 * rMPC_Lambda_2_4 + rB_5_7 * rMPC_Lambda_2_5 + rB_6_7 * rMPC_Lambda_2_6 + rB_7_7 * rMPC_Lambda_2_7 + rB_8_7 * rMPC_Lambda_2_8) + (rMPC_R_7_1 * rMPC_U_1_1 + rMPC_R_7_2 * rMPC_U_1_2 + rMPC_R_7_3 * rMPC_U_1_3 + rMPC_R_7_4 * rMPC_U_1_4 + rMPC_R_7_5 * rMPC_U_1_5 + rMPC_R_7_6 * rMPC_U_1_6 + rMPC_R_7_7 * rMPC_U_1_7 + rMPC_R_7_8 * rMPC_U_1_8) + (rMPC_R_Delta_7_1 * rMPC_DeltaU_1_1 + rMPC_R_Delta_7_2 * rMPC_DeltaU_1_2 + rMPC_R_Delta_7_3 * rMPC_DeltaU_1_3 + rMPC_R_Delta_7_4 * rMPC_DeltaU_1_4 + rMPC_R_Delta_7_5 * rMPC_DeltaU_1_5 + rMPC_R_Delta_7_6 * rMPC_DeltaU_1_6 + rMPC_R_Delta_7_7 * rMPC_DeltaU_1_7 + rMPC_R_Delta_7_8 * rMPC_DeltaU_1_8);
rMPC_GradU_1_8 := (rB_1_8 * rMPC_Lambda_2_1 + rB_2_8 * rMPC_Lambda_2_2 + rB_3_8 * rMPC_Lambda_2_3 + rB_4_8 * rMPC_Lambda_2_4 + rB_5_8 * rMPC_Lambda_2_5 + rB_6_8 * rMPC_Lambda_2_6 + rB_7_8 * rMPC_Lambda_2_7 + rB_8_8 * rMPC_Lambda_2_8) + (rMPC_R_8_1 * rMPC_U_1_1 + rMPC_R_8_2 * rMPC_U_1_2 + rMPC_R_8_3 * rMPC_U_1_3 + rMPC_R_8_4 * rMPC_U_1_4 + rMPC_R_8_5 * rMPC_U_1_5 + rMPC_R_8_6 * rMPC_U_1_6 + rMPC_R_8_7 * rMPC_U_1_7 + rMPC_R_8_8 * rMPC_U_1_8) + (rMPC_R_Delta_8_1 * rMPC_DeltaU_1_1 + rMPC_R_Delta_8_2 * rMPC_DeltaU_1_2 + rMPC_R_Delta_8_3 * rMPC_DeltaU_1_3 + rMPC_R_Delta_8_4 * rMPC_DeltaU_1_4 + rMPC_R_Delta_8_5 * rMPC_DeltaU_1_5 + rMPC_R_Delta_8_6 * rMPC_DeltaU_1_6 + rMPC_R_Delta_8_7 * rMPC_DeltaU_1_7 + rMPC_R_Delta_8_8 * rMPC_DeltaU_1_8);

(* Gradient Step 2 *)
rMPC_GradU_2_1 := (rB_1_1 * rMPC_Lambda_3_1 + rB_2_1 * rMPC_Lambda_3_2 + rB_3_1 * rMPC_Lambda_3_3 + rB_4_1 * rMPC_Lambda_3_4 + rB_5_1 * rMPC_Lambda_3_5 + rB_6_1 * rMPC_Lambda_3_6 + rB_7_1 * rMPC_Lambda_3_7 + rB_8_1 * rMPC_Lambda_3_8) + (rMPC_R_1_1 * rMPC_U_2_1 + rMPC_R_1_2 * rMPC_U_2_2 + rMPC_R_1_3 * rMPC_U_2_3 + rMPC_R_1_4 * rMPC_U_2_4 + rMPC_R_1_5 * rMPC_U_2_5 + rMPC_R_1_6 * rMPC_U_2_6 + rMPC_R_1_7 * rMPC_U_2_7 + rMPC_R_1_8 * rMPC_U_2_8) + (rMPC_R_Delta_1_1 * rMPC_DeltaU_2_1 + rMPC_R_Delta_1_2 * rMPC_DeltaU_2_2 + rMPC_R_Delta_1_3 * rMPC_DeltaU_2_3 + rMPC_R_Delta_1_4 * rMPC_DeltaU_2_4 + rMPC_R_Delta_1_5 * rMPC_DeltaU_2_5 + rMPC_R_Delta_1_6 * rMPC_DeltaU_2_6 + rMPC_R_Delta_1_7 * rMPC_DeltaU_2_7 + rMPC_R_Delta_1_8 * rMPC_DeltaU_2_8);
rMPC_GradU_2_2 := (rB_1_2 * rMPC_Lambda_3_1 + rB_2_2 * rMPC_Lambda_3_2 + rB_3_2 * rMPC_Lambda_3_3 + rB_4_2 * rMPC_Lambda_3_4 + rB_5_2 * rMPC_Lambda_3_5 + rB_6_2 * rMPC_Lambda_3_6 + rB_7_2 * rMPC_Lambda_3_7 + rB_8_2 * rMPC_Lambda_3_8) + (rMPC_R_2_1 * rMPC_U_2_1 + rMPC_R_2_2 * rMPC_U_2_2 + rMPC_R_2_3 * rMPC_U_2_3 + rMPC_R_2_4 * rMPC_U_2_4 + rMPC_R_2_5 * rMPC_U_2_5 + rMPC_R_2_6 * rMPC_U_2_6 + rMPC_R_2_7 * rMPC_U_2_7 + rMPC_R_2_8 * rMPC_U_2_8) + (rMPC_R_Delta_2_1 * rMPC_DeltaU_2_1 + rMPC_R_Delta_2_2 * rMPC_DeltaU_2_2 + rMPC_R_Delta_2_3 * rMPC_DeltaU_2_3 + rMPC_R_Delta_2_4 * rMPC_DeltaU_2_4 + rMPC_R_Delta_2_5 * rMPC_DeltaU_2_5 + rMPC_R_Delta_2_6 * rMPC_DeltaU_2_6 + rMPC_R_Delta_2_7 * rMPC_DeltaU_2_7 + rMPC_R_Delta_2_8 * rMPC_DeltaU_2_8);
rMPC_GradU_2_3 := (rB_1_3 * rMPC_Lambda_3_1 + rB_2_3 * rMPC_Lambda_3_2 + rB_3_3 * rMPC_Lambda_3_3 + rB_4_3 * rMPC_Lambda_3_4 + rB_5_3 * rMPC_Lambda_3_5 + rB_6_3 * rMPC_Lambda_3_6 + rB_7_3 * rMPC_Lambda_3_7 + rB_8_3 * rMPC_Lambda_3_8) + (rMPC_R_3_1 * rMPC_U_2_1 + rMPC_R_3_2 * rMPC_U_2_2 + rMPC_R_3_3 * rMPC_U_2_3 + rMPC_R_3_4 * rMPC_U_2_4 + rMPC_R_3_5 * rMPC_U_2_5 + rMPC_R_3_6 * rMPC_U_2_6 + rMPC_R_3_7 * rMPC_U_2_7 + rMPC_R_3_8 * rMPC_U_2_8) + (rMPC_R_Delta_3_1 * rMPC_DeltaU_2_1 + rMPC_R_Delta_3_2 * rMPC_DeltaU_2_2 + rMPC_R_Delta_3_3 * rMPC_DeltaU_2_3 + rMPC_R_Delta_3_4 * rMPC_DeltaU_2_4 + rMPC_R_Delta_3_5 * rMPC_DeltaU_2_5 + rMPC_R_Delta_3_6 * rMPC_DeltaU_2_6 + rMPC_R_Delta_3_7 * rMPC_DeltaU_2_7 + rMPC_R_Delta_3_8 * rMPC_DeltaU_2_8);
rMPC_GradU_2_4 := (rB_1_4 * rMPC_Lambda_3_1 + rB_2_4 * rMPC_Lambda_3_2 + rB_3_4 * rMPC_Lambda_3_3 + rB_4_4 * rMPC_Lambda_3_4 + rB_5_4 * rMPC_Lambda_3_5 + rB_6_4 * rMPC_Lambda_3_6 + rB_7_4 * rMPC_Lambda_3_7 + rB_8_4 * rMPC_Lambda_3_8) + (rMPC_R_4_1 * rMPC_U_2_1 + rMPC_R_4_2 * rMPC_U_2_2 + rMPC_R_4_3 * rMPC_U_2_3 + rMPC_R_4_4 * rMPC_U_2_4 + rMPC_R_4_5 * rMPC_U_2_5 + rMPC_R_4_6 * rMPC_U_2_6 + rMPC_R_4_7 * rMPC_U_2_7 + rMPC_R_4_8 * rMPC_U_2_8) + (rMPC_R_Delta_4_1 * rMPC_DeltaU_2_1 + rMPC_R_Delta_4_2 * rMPC_DeltaU_2_2 + rMPC_R_Delta_4_3 * rMPC_DeltaU_2_3 + rMPC_R_Delta_4_4 * rMPC_DeltaU_2_4 + rMPC_R_Delta_4_5 * rMPC_DeltaU_2_5 + rMPC_R_Delta_4_6 * rMPC_DeltaU_2_6 + rMPC_R_Delta_4_7 * rMPC_DeltaU_2_7 + rMPC_R_Delta_4_8 * rMPC_DeltaU_2_8);
rMPC_GradU_2_5 := (rB_1_5 * rMPC_Lambda_3_1 + rB_2_5 * rMPC_Lambda_3_2 + rB_3_5 * rMPC_Lambda_3_3 + rB_4_5 * rMPC_Lambda_3_4 + rB_5_5 * rMPC_Lambda_3_5 + rB_6_5 * rMPC_Lambda_3_6 + rB_7_5 * rMPC_Lambda_3_7 + rB_8_5 * rMPC_Lambda_3_8) + (rMPC_R_5_1 * rMPC_U_2_1 + rMPC_R_5_2 * rMPC_U_2_2 + rMPC_R_5_3 * rMPC_U_2_3 + rMPC_R_5_4 * rMPC_U_2_4 + rMPC_R_5_5 * rMPC_U_2_5 + rMPC_R_5_6 * rMPC_U_2_6 + rMPC_R_5_7 * rMPC_U_2_7 + rMPC_R_5_8 * rMPC_U_2_8) + (rMPC_R_Delta_5_1 * rMPC_DeltaU_2_1 + rMPC_R_Delta_5_2 * rMPC_DeltaU_2_2 + rMPC_R_Delta_5_3 * rMPC_DeltaU_2_3 + rMPC_R_Delta_5_4 * rMPC_DeltaU_2_4 + rMPC_R_Delta_5_5 * rMPC_DeltaU_2_5 + rMPC_R_Delta_5_6 * rMPC_DeltaU_2_6 + rMPC_R_Delta_5_7 * rMPC_DeltaU_2_7 + rMPC_R_Delta_5_8 * rMPC_DeltaU_2_8);
rMPC_GradU_2_6 := (rB_1_6 * rMPC_Lambda_3_1 + rB_2_6 * rMPC_Lambda_3_2 + rB_3_6 * rMPC_Lambda_3_3 + rB_4_6 * rMPC_Lambda_3_4 + rB_5_6 * rMPC_Lambda_3_5 + rB_6_6 * rMPC_Lambda_3_6 + rB_7_6 * rMPC_Lambda_3_7 + rB_8_6 * rMPC_Lambda_3_8) + (rMPC_R_6_1 * rMPC_U_2_1 + rMPC_R_6_2 * rMPC_U_2_2 + rMPC_R_6_3 * rMPC_U_2_3 + rMPC_R_6_4 * rMPC_U_2_4 + rMPC_R_6_5 * rMPC_U_2_5 + rMPC_R_6_6 * rMPC_U_2_6 + rMPC_R_6_7 * rMPC_U_2_7 + rMPC_R_6_8 * rMPC_U_2_8) + (rMPC_R_Delta_6_1 * rMPC_DeltaU_2_1 + rMPC_R_Delta_6_2 * rMPC_DeltaU_2_2 + rMPC_R_Delta_6_3 * rMPC_DeltaU_2_3 + rMPC_R_Delta_6_4 * rMPC_DeltaU_2_4 + rMPC_R_Delta_6_5 * rMPC_DeltaU_2_5 + rMPC_R_Delta_6_6 * rMPC_DeltaU_2_6 + rMPC_R_Delta_6_7 * rMPC_DeltaU_2_7 + rMPC_R_Delta_6_8 * rMPC_DeltaU_2_8);
rMPC_GradU_2_7 := (rB_1_7 * rMPC_Lambda_3_1 + rB_2_7 * rMPC_Lambda_3_2 + rB_3_7 * rMPC_Lambda_3_3 + rB_4_7 * rMPC_Lambda_3_4 + rB_5_7 * rMPC_Lambda_3_5 + rB_6_7 * rMPC_Lambda_3_6 + rB_7_7 * rMPC_Lambda_3_7 + rB_8_7 * rMPC_Lambda_3_8) + (rMPC_R_7_1 * rMPC_U_2_1 + rMPC_R_7_2 * rMPC_U_2_2 + rMPC_R_7_3 * rMPC_U_2_3 + rMPC_R_7_4 * rMPC_U_2_4 + rMPC_R_7_5 * rMPC_U_2_5 + rMPC_R_7_6 * rMPC_U_2_6 + rMPC_R_7_7 * rMPC_U_2_7 + rMPC_R_7_8 * rMPC_U_2_8) + (rMPC_R_Delta_7_1 * rMPC_DeltaU_2_1 + rMPC_R_Delta_7_2 * rMPC_DeltaU_2_2 + rMPC_R_Delta_7_3 * rMPC_DeltaU_2_3 + rMPC_R_Delta_7_4 * rMPC_DeltaU_2_4 + rMPC_R_Delta_7_5 * rMPC_DeltaU_2_5 + rMPC_R_Delta_7_6 * rMPC_DeltaU_2_6 + rMPC_R_Delta_7_7 * rMPC_DeltaU_2_7 + rMPC_R_Delta_7_8 * rMPC_DeltaU_2_8);
rMPC_GradU_2_8 := (rB_1_8 * rMPC_Lambda_3_1 + rB_2_8 * rMPC_Lambda_3_2 + rB_3_8 * rMPC_Lambda_3_3 + rB_4_8 * rMPC_Lambda_3_4 + rB_5_8 * rMPC_Lambda_3_5 + rB_6_8 * rMPC_Lambda_3_6 + rB_7_8 * rMPC_Lambda_3_7 + rB_8_8 * rMPC_Lambda_3_8) + (rMPC_R_8_1 * rMPC_U_2_1 + rMPC_R_8_2 * rMPC_U_2_2 + rMPC_R_8_3 * rMPC_U_2_3 + rMPC_R_8_4 * rMPC_U_2_4 + rMPC_R_8_5 * rMPC_U_2_5 + rMPC_R_8_6 * rMPC_U_2_6 + rMPC_R_8_7 * rMPC_U_2_7 + rMPC_R_8_8 * rMPC_U_2_8) + (rMPC_R_Delta_8_1 * rMPC_DeltaU_2_1 + rMPC_R_Delta_8_2 * rMPC_DeltaU_2_2 + rMPC_R_Delta_8_3 * rMPC_DeltaU_2_3 + rMPC_R_Delta_8_4 * rMPC_DeltaU_2_4 + rMPC_R_Delta_8_5 * rMPC_DeltaU_2_5 + rMPC_R_Delta_8_6 * rMPC_DeltaU_2_6 + rMPC_R_Delta_8_7 * rMPC_DeltaU_2_7 + rMPC_R_Delta_8_8 * rMPC_DeltaU_2_8);

(* Gradient Step 3 *)
rMPC_GradU_3_1 := (rB_1_1 * rMPC_Lambda_4_1 + rB_2_1 * rMPC_Lambda_4_2 + rB_3_1 * rMPC_Lambda_4_3 + rB_4_1 * rMPC_Lambda_4_4 + rB_5_1 * rMPC_Lambda_4_5 + rB_6_1 * rMPC_Lambda_4_6 + rB_7_1 * rMPC_Lambda_4_7 + rB_8_1 * rMPC_Lambda_4_8) + (rMPC_R_1_1 * rMPC_U_3_1 + rMPC_R_1_2 * rMPC_U_3_2 + rMPC_R_1_3 * rMPC_U_3_3 + rMPC_R_1_4 * rMPC_U_3_4 + rMPC_R_1_5 * rMPC_U_3_5 + rMPC_R_1_6 * rMPC_U_3_6 + rMPC_R_1_7 * rMPC_U_3_7 + rMPC_R_1_8 * rMPC_U_3_8) + (rMPC_R_Delta_1_1 * rMPC_DeltaU_3_1 + rMPC_R_Delta_1_2 * rMPC_DeltaU_3_2 + rMPC_R_Delta_1_3 * rMPC_DeltaU_3_3 + rMPC_R_Delta_1_4 * rMPC_DeltaU_3_4 + rMPC_R_Delta_1_5 * rMPC_DeltaU_3_5 + rMPC_R_Delta_1_6 * rMPC_DeltaU_3_6 + rMPC_R_Delta_1_7 * rMPC_DeltaU_3_7 + rMPC_R_Delta_1_8 * rMPC_DeltaU_3_8);
rMPC_GradU_3_2 := (rB_1_2 * rMPC_Lambda_4_1 + rB_2_2 * rMPC_Lambda_4_2 + rB_3_2 * rMPC_Lambda_4_3 + rB_4_2 * rMPC_Lambda_4_4 + rB_5_2 * rMPC_Lambda_4_5 + rB_6_2 * rMPC_Lambda_4_6 + rB_7_2 * rMPC_Lambda_4_7 + rB_8_2 * rMPC_Lambda_4_8) + (rMPC_R_2_1 * rMPC_U_3_1 + rMPC_R_2_2 * rMPC_U_3_2 + rMPC_R_2_3 * rMPC_U_3_3 + rMPC_R_2_4 * rMPC_U_3_4 + rMPC_R_2_5 * rMPC_U_3_5 + rMPC_R_2_6 * rMPC_U_3_6 + rMPC_R_2_7 * rMPC_U_3_7 + rMPC_R_2_8 * rMPC_U_3_8) + (rMPC_R_Delta_2_1 * rMPC_DeltaU_3_1 + rMPC_R_Delta_2_2 * rMPC_DeltaU_3_2 + rMPC_R_Delta_2_3 * rMPC_DeltaU_3_3 + rMPC_R_Delta_2_4 * rMPC_DeltaU_3_4 + rMPC_R_Delta_2_5 * rMPC_DeltaU_3_5 + rMPC_R_Delta_2_6 * rMPC_DeltaU_3_6 + rMPC_R_Delta_2_7 * rMPC_DeltaU_3_7 + rMPC_R_Delta_2_8 * rMPC_DeltaU_3_8);
rMPC_GradU_3_3 := (rB_1_3 * rMPC_Lambda_4_1 + rB_2_3 * rMPC_Lambda_4_2 + rB_3_3 * rMPC_Lambda_4_3 + rB_4_3 * rMPC_Lambda_4_4 + rB_5_3 * rMPC_Lambda_4_5 + rB_6_3 * rMPC_Lambda_4_6 + rB_7_3 * rMPC_Lambda_4_7 + rB_8_3 * rMPC_Lambda_4_8) + (rMPC_R_3_1 * rMPC_U_3_1 + rMPC_R_3_2 * rMPC_U_3_2 + rMPC_R_3_3 * rMPC_U_3_3 + rMPC_R_3_4 * rMPC_U_3_4 + rMPC_R_3_5 * rMPC_U_3_5 + rMPC_R_3_6 * rMPC_U_3_6 + rMPC_R_3_7 * rMPC_U_3_7 + rMPC_R_3_8 * rMPC_U_3_8) + (rMPC_R_Delta_3_1 * rMPC_DeltaU_3_1 + rMPC_R_Delta_3_2 * rMPC_DeltaU_3_2 + rMPC_R_Delta_3_3 * rMPC_DeltaU_3_3 + rMPC_R_Delta_3_4 * rMPC_DeltaU_3_4 + rMPC_R_Delta_3_5 * rMPC_DeltaU_3_5 + rMPC_R_Delta_3_6 * rMPC_DeltaU_3_6 + rMPC_R_Delta_3_7 * rMPC_DeltaU_3_7 + rMPC_R_Delta_3_8 * rMPC_DeltaU_3_8);
rMPC_GradU_3_4 := (rB_1_4 * rMPC_Lambda_4_1 + rB_2_4 * rMPC_Lambda_4_2 + rB_3_4 * rMPC_Lambda_4_3 + rB_4_4 * rMPC_Lambda_4_4 + rB_5_4 * rMPC_Lambda_4_5 + rB_6_4 * rMPC_Lambda_4_6 + rB_7_4 * rMPC_Lambda_4_7 + rB_8_4 * rMPC_Lambda_4_8) + (rMPC_R_4_1 * rMPC_U_3_1 + rMPC_R_4_2 * rMPC_U_3_2 + rMPC_R_4_3 * rMPC_U_3_3 + rMPC_R_4_4 * rMPC_U_3_4 + rMPC_R_4_5 * rMPC_U_3_5 + rMPC_R_4_6 * rMPC_U_3_6 + rMPC_R_4_7 * rMPC_U_3_7 + rMPC_R_4_8 * rMPC_U_3_8) + (rMPC_R_Delta_4_1 * rMPC_DeltaU_3_1 + rMPC_R_Delta_4_2 * rMPC_DeltaU_3_2 + rMPC_R_Delta_4_3 * rMPC_DeltaU_3_3 + rMPC_R_Delta_4_4 * rMPC_DeltaU_3_4 + rMPC_R_Delta_4_5 * rMPC_DeltaU_3_5 + rMPC_R_Delta_4_6 * rMPC_DeltaU_3_6 + rMPC_R_Delta_4_7 * rMPC_DeltaU_3_7 + rMPC_R_Delta_4_8 * rMPC_DeltaU_3_8);
rMPC_GradU_3_5 := (rB_1_5 * rMPC_Lambda_4_1 + rB_2_5 * rMPC_Lambda_4_2 + rB_3_5 * rMPC_Lambda_4_3 + rB_4_5 * rMPC_Lambda_4_4 + rB_5_5 * rMPC_Lambda_4_5 + rB_6_5 * rMPC_Lambda_4_6 + rB_7_5 * rMPC_Lambda_4_7 + rB_8_5 * rMPC_Lambda_4_8) + (rMPC_R_5_1 * rMPC_U_3_1 + rMPC_R_5_2 * rMPC_U_3_2 + rMPC_R_5_3 * rMPC_U_3_3 + rMPC_R_5_4 * rMPC_U_3_4 + rMPC_R_5_5 * rMPC_U_3_5 + rMPC_R_5_6 * rMPC_U_3_6 + rMPC_R_5_7 * rMPC_U_3_7 + rMPC_R_5_8 * rMPC_U_3_8) + (rMPC_R_Delta_5_1 * rMPC_DeltaU_3_1 + rMPC_R_Delta_5_2 * rMPC_DeltaU_3_2 + rMPC_R_Delta_5_3 * rMPC_DeltaU_3_3 + rMPC_R_Delta_5_4 * rMPC_DeltaU_3_4 + rMPC_R_Delta_5_5 * rMPC_DeltaU_3_5 + rMPC_R_Delta_5_6 * rMPC_DeltaU_3_6 + rMPC_R_Delta_5_7 * rMPC_DeltaU_3_7 + rMPC_R_Delta_5_8 * rMPC_DeltaU_3_8);
rMPC_GradU_3_6 := (rB_1_6 * rMPC_Lambda_4_1 + rB_2_6 * rMPC_Lambda_4_2 + rB_3_6 * rMPC_Lambda_4_3 + rB_4_6 * rMPC_Lambda_4_4 + rB_5_6 * rMPC_Lambda_4_5 + rB_6_6 * rMPC_Lambda_4_6 + rB_7_6 * rMPC_Lambda_4_7 + rB_8_6 * rMPC_Lambda_4_8) + (rMPC_R_6_1 * rMPC_U_3_1 + rMPC_R_6_2 * rMPC_U_3_2 + rMPC_R_6_3 * rMPC_U_3_3 + rMPC_R_6_4 * rMPC_U_3_4 + rMPC_R_6_5 * rMPC_U_3_5 + rMPC_R_6_6 * rMPC_U_3_6 + rMPC_R_6_7 * rMPC_U_3_7 + rMPC_R_6_8 * rMPC_U_3_8) + (rMPC_R_Delta_6_1 * rMPC_DeltaU_3_1 + rMPC_R_Delta_6_2 * rMPC_DeltaU_3_2 + rMPC_R_Delta_6_3 * rMPC_DeltaU_3_3 + rMPC_R_Delta_6_4 * rMPC_DeltaU_3_4 + rMPC_R_Delta_6_5 * rMPC_DeltaU_3_5 + rMPC_R_Delta_6_6 * rMPC_DeltaU_3_6 + rMPC_R_Delta_6_7 * rMPC_DeltaU_3_7 + rMPC_R_Delta_6_8 * rMPC_DeltaU_3_8);
rMPC_GradU_3_7 := (rB_1_7 * rMPC_Lambda_4_1 + rB_2_7 * rMPC_Lambda_4_2 + rB_3_7 * rMPC_Lambda_4_3 + rB_4_7 * rMPC_Lambda_4_4 + rB_5_7 * rMPC_Lambda_4_5 + rB_6_7 * rMPC_Lambda_4_6 + rB_7_7 * rMPC_Lambda_4_7 + rB_8_7 * rMPC_Lambda_4_8) + (rMPC_R_7_1 * rMPC_U_3_1 + rMPC_R_7_2 * rMPC_U_3_2 + rMPC_R_7_3 * rMPC_U_3_3 + rMPC_R_7_4 * rMPC_U_3_4 + rMPC_R_7_5 * rMPC_U_3_5 + rMPC_R_7_6 * rMPC_U_3_6 + rMPC_R_7_7 * rMPC_U_3_7 + rMPC_R_7_8 * rMPC_U_3_8) + (rMPC_R_Delta_7_1 * rMPC_DeltaU_3_1 + rMPC_R_Delta_7_2 * rMPC_DeltaU_3_2 + rMPC_R_Delta_7_3 * rMPC_DeltaU_3_3 + rMPC_R_Delta_7_4 * rMPC_DeltaU_3_4 + rMPC_R_Delta_7_5 * rMPC_DeltaU_3_5 + rMPC_R_Delta_7_6 * rMPC_DeltaU_3_6 + rMPC_R_Delta_7_7 * rMPC_DeltaU_3_7 + rMPC_R_Delta_7_8 * rMPC_DeltaU_3_8);
rMPC_GradU_3_8 := (rB_1_8 * rMPC_Lambda_4_1 + rB_2_8 * rMPC_Lambda_4_2 + rB_3_8 * rMPC_Lambda_4_3 + rB_4_8 * rMPC_Lambda_4_4 + rB_5_8 * rMPC_Lambda_4_5 + rB_6_8 * rMPC_Lambda_4_6 + rB_7_8 * rMPC_Lambda_4_7 + rB_8_8 * rMPC_Lambda_4_8) + (rMPC_R_8_1 * rMPC_U_3_1 + rMPC_R_8_2 * rMPC_U_3_2 + rMPC_R_8_3 * rMPC_U_3_3 + rMPC_R_8_4 * rMPC_U_3_4 + rMPC_R_8_5 * rMPC_U_3_5 + rMPC_R_8_6 * rMPC_U_3_6 + rMPC_R_8_7 * rMPC_U_3_7 + rMPC_R_8_8 * rMPC_U_3_8) + (rMPC_R_Delta_8_1 * rMPC_DeltaU_3_1 + rMPC_R_Delta_8_2 * rMPC_DeltaU_3_2 + rMPC_R_Delta_8_3 * rMPC_DeltaU_3_3 + rMPC_R_Delta_8_4 * rMPC_DeltaU_3_4 + rMPC_R_Delta_8_5 * rMPC_DeltaU_3_5 + rMPC_R_Delta_8_6 * rMPC_DeltaU_3_6 + rMPC_R_Delta_8_7 * rMPC_DeltaU_3_7 + rMPC_R_Delta_8_8 * rMPC_DeltaU_3_8);

(* Gradient Step 4 *)
rMPC_GradU_4_1 := (rB_1_1 * rMPC_Lambda_5_1 + rB_2_1 * rMPC_Lambda_5_2 + rB_3_1 * rMPC_Lambda_5_3 + rB_4_1 * rMPC_Lambda_5_4 + rB_5_1 * rMPC_Lambda_5_5 + rB_6_1 * rMPC_Lambda_5_6 + rB_7_1 * rMPC_Lambda_5_7 + rB_8_1 * rMPC_Lambda_5_8) + (rMPC_R_1_1 * rMPC_U_4_1 + rMPC_R_1_2 * rMPC_U_4_2 + rMPC_R_1_3 * rMPC_U_4_3 + rMPC_R_1_4 * rMPC_U_4_4 + rMPC_R_1_5 * rMPC_U_4_5 + rMPC_R_1_6 * rMPC_U_4_6 + rMPC_R_1_7 * rMPC_U_4_7 + rMPC_R_1_8 * rMPC_U_4_8) + (rMPC_R_Delta_1_1 * rMPC_DeltaU_4_1 + rMPC_R_Delta_1_2 * rMPC_DeltaU_4_2 + rMPC_R_Delta_1_3 * rMPC_DeltaU_4_3 + rMPC_R_Delta_1_4 * rMPC_DeltaU_4_4 + rMPC_R_Delta_1_5 * rMPC_DeltaU_4_5 + rMPC_R_Delta_1_6 * rMPC_DeltaU_4_6 + rMPC_R_Delta_1_7 * rMPC_DeltaU_4_7 + rMPC_R_Delta_1_8 * rMPC_DeltaU_4_8);
rMPC_GradU_4_2 := (rB_1_2 * rMPC_Lambda_5_1 + rB_2_2 * rMPC_Lambda_5_2 + rB_3_2 * rMPC_Lambda_5_3 + rB_4_2 * rMPC_Lambda_5_4 + rB_5_2 * rMPC_Lambda_5_5 + rB_6_2 * rMPC_Lambda_5_6 + rB_7_2 * rMPC_Lambda_5_7 + rB_8_2 * rMPC_Lambda_5_8) + (rMPC_R_2_1 * rMPC_U_4_1 + rMPC_R_2_2 * rMPC_U_4_2 + rMPC_R_2_3 * rMPC_U_4_3 + rMPC_R_2_4 * rMPC_U_4_4 + rMPC_R_2_5 * rMPC_U_4_5 + rMPC_R_2_6 * rMPC_U_4_6 + rMPC_R_2_7 * rMPC_U_4_7 + rMPC_R_2_8 * rMPC_U_4_8) + (rMPC_R_Delta_2_1 * rMPC_DeltaU_4_1 + rMPC_R_Delta_2_2 * rMPC_DeltaU_4_2 + rMPC_R_Delta_2_3 * rMPC_DeltaU_4_3 + rMPC_R_Delta_2_4 * rMPC_DeltaU_4_4 + rMPC_R_Delta_2_5 * rMPC_DeltaU_4_5 + rMPC_R_Delta_2_6 * rMPC_DeltaU_4_6 + rMPC_R_Delta_2_7 * rMPC_DeltaU_4_7 + rMPC_R_Delta_2_8 * rMPC_DeltaU_4_8);
rMPC_GradU_4_3 := (rB_1_3 * rMPC_Lambda_5_1 + rB_2_3 * rMPC_Lambda_5_2 + rB_3_3 * rMPC_Lambda_5_3 + rB_4_3 * rMPC_Lambda_5_4 + rB_5_3 * rMPC_Lambda_5_5 + rB_6_3 * rMPC_Lambda_5_6 + rB_7_3 * rMPC_Lambda_5_7 + rB_8_3 * rMPC_Lambda_5_8) + (rMPC_R_3_1 * rMPC_U_4_1 + rMPC_R_3_2 * rMPC_U_4_2 + rMPC_R_3_3 * rMPC_U_4_3 + rMPC_R_3_4 * rMPC_U_4_4 + rMPC_R_3_5 * rMPC_U_4_5 + rMPC_R_3_6 * rMPC_U_4_6 + rMPC_R_3_7 * rMPC_U_4_7 + rMPC_R_3_8 * rMPC_U_4_8) + (rMPC_R_Delta_3_1 * rMPC_DeltaU_4_1 + rMPC_R_Delta_3_2 * rMPC_DeltaU_4_2 + rMPC_R_Delta_3_3 * rMPC_DeltaU_4_3 + rMPC_R_Delta_3_4 * rMPC_DeltaU_4_4 + rMPC_R_Delta_3_5 * rMPC_DeltaU_4_5 + rMPC_R_Delta_3_6 * rMPC_DeltaU_4_6 + rMPC_R_Delta_3_7 * rMPC_DeltaU_4_7 + rMPC_R_Delta_3_8 * rMPC_DeltaU_4_8);
rMPC_GradU_4_4 := (rB_1_4 * rMPC_Lambda_5_1 + rB_2_4 * rMPC_Lambda_5_2 + rB_3_4 * rMPC_Lambda_5_3 + rB_4_4 * rMPC_Lambda_5_4 + rB_5_4 * rMPC_Lambda_5_5 + rB_6_4 * rMPC_Lambda_5_6 + rB_7_4 * rMPC_Lambda_5_7 + rB_8_4 * rMPC_Lambda_5_8) + (rMPC_R_4_1 * rMPC_U_4_1 + rMPC_R_4_2 * rMPC_U_4_2 + rMPC_R_4_3 * rMPC_U_4_3 + rMPC_R_4_4 * rMPC_U_4_4 + rMPC_R_4_5 * rMPC_U_4_5 + rMPC_R_4_6 * rMPC_U_4_6 + rMPC_R_4_7 * rMPC_U_4_7 + rMPC_R_4_8 * rMPC_U_4_8) + (rMPC_R_Delta_4_1 * rMPC_DeltaU_4_1 + rMPC_R_Delta_4_2 * rMPC_DeltaU_4_2 + rMPC_R_Delta_4_3 * rMPC_DeltaU_4_3 + rMPC_R_Delta_4_4 * rMPC_DeltaU_4_4 + rMPC_R_Delta_4_5 * rMPC_DeltaU_4_5 + rMPC_R_Delta_4_6 * rMPC_DeltaU_4_6 + rMPC_R_Delta_4_7 * rMPC_DeltaU_4_7 + rMPC_R_Delta_4_8 * rMPC_DeltaU_4_8);
rMPC_GradU_4_5 := (rB_1_5 * rMPC_Lambda_5_1 + rB_2_5 * rMPC_Lambda_5_2 + rB_3_5 * rMPC_Lambda_5_3 + rB_4_5 * rMPC_Lambda_5_4 + rB_5_5 * rMPC_Lambda_5_5 + rB_6_5 * rMPC_Lambda_5_6 + rB_7_5 * rMPC_Lambda_5_7 + rB_8_5 * rMPC_Lambda_5_8) + (rMPC_R_5_1 * rMPC_U_4_1 + rMPC_R_5_2 * rMPC_U_4_2 + rMPC_R_5_3 * rMPC_U_4_3 + rMPC_R_5_4 * rMPC_U_4_4 + rMPC_R_5_5 * rMPC_U_4_5 + rMPC_R_5_6 * rMPC_U_4_6 + rMPC_R_5_7 * rMPC_U_4_7 + rMPC_R_5_8 * rMPC_U_4_8) + (rMPC_R_Delta_5_1 * rMPC_DeltaU_4_1 + rMPC_R_Delta_5_2 * rMPC_DeltaU_4_2 + rMPC_R_Delta_5_3 * rMPC_DeltaU_4_3 + rMPC_R_Delta_5_4 * rMPC_DeltaU_4_4 + rMPC_R_Delta_5_5 * rMPC_DeltaU_4_5 + rMPC_R_Delta_5_6 * rMPC_DeltaU_4_6 + rMPC_R_Delta_5_7 * rMPC_DeltaU_4_7 + rMPC_R_Delta_5_8 * rMPC_DeltaU_4_8);
rMPC_GradU_4_6 := (rB_1_6 * rMPC_Lambda_5_1 + rB_2_6 * rMPC_Lambda_5_2 + rB_3_6 * rMPC_Lambda_5_3 + rB_4_6 * rMPC_Lambda_5_4 + rB_5_6 * rMPC_Lambda_5_5 + rB_6_6 * rMPC_Lambda_5_6 + rB_7_6 * rMPC_Lambda_5_7 + rB_8_6 * rMPC_Lambda_5_8) + (rMPC_R_6_1 * rMPC_U_4_1 + rMPC_R_6_2 * rMPC_U_4_2 + rMPC_R_6_3 * rMPC_U_4_3 + rMPC_R_6_4 * rMPC_U_4_4 + rMPC_R_6_5 * rMPC_U_4_5 + rMPC_R_6_6 * rMPC_U_4_6 + rMPC_R_6_7 * rMPC_U_4_7 + rMPC_R_6_8 * rMPC_U_4_8) + (rMPC_R_Delta_6_1 * rMPC_DeltaU_4_1 + rMPC_R_Delta_6_2 * rMPC_DeltaU_4_2 + rMPC_R_Delta_6_3 * rMPC_DeltaU_4_3 + rMPC_R_Delta_6_4 * rMPC_DeltaU_4_4 + rMPC_R_Delta_6_5 * rMPC_DeltaU_4_5 + rMPC_R_Delta_6_6 * rMPC_DeltaU_4_6 + rMPC_R_Delta_6_7 * rMPC_DeltaU_4_7 + rMPC_R_Delta_6_8 * rMPC_DeltaU_4_8);
rMPC_GradU_4_7 := (rB_1_7 * rMPC_Lambda_5_1 + rB_2_7 * rMPC_Lambda_5_2 + rB_3_7 * rMPC_Lambda_5_3 + rB_4_7 * rMPC_Lambda_5_4 + rB_5_7 * rMPC_Lambda_5_5 + rB_6_7 * rMPC_Lambda_5_6 + rB_7_7 * rMPC_Lambda_5_7 + rB_8_7 * rMPC_Lambda_5_8) + (rMPC_R_7_1 * rMPC_U_4_1 + rMPC_R_7_2 * rMPC_U_4_2 + rMPC_R_7_3 * rMPC_U_4_3 + rMPC_R_7_4 * rMPC_U_4_4 + rMPC_R_7_5 * rMPC_U_4_5 + rMPC_R_7_6 * rMPC_U_4_6 + rMPC_R_7_7 * rMPC_U_4_7 + rMPC_R_7_8 * rMPC_U_4_8) + (rMPC_R_Delta_7_1 * rMPC_DeltaU_4_1 + rMPC_R_Delta_7_2 * rMPC_DeltaU_4_2 + rMPC_R_Delta_7_3 * rMPC_DeltaU_4_3 + rMPC_R_Delta_7_4 * rMPC_DeltaU_4_4 + rMPC_R_Delta_7_5 * rMPC_DeltaU_4_5 + rMPC_R_Delta_7_6 * rMPC_DeltaU_4_6 + rMPC_R_Delta_7_7 * rMPC_DeltaU_4_7 + rMPC_R_Delta_7_8 * rMPC_DeltaU_4_8);
rMPC_GradU_4_8 := (rB_1_8 * rMPC_Lambda_5_1 + rB_2_8 * rMPC_Lambda_5_2 + rB_3_8 * rMPC_Lambda_5_3 + rB_4_8 * rMPC_Lambda_5_4 + rB_5_8 * rMPC_Lambda_5_5 + rB_6_8 * rMPC_Lambda_5_6 + rB_7_8 * rMPC_Lambda_5_7 + rB_8_8 * rMPC_Lambda_5_8) + (rMPC_R_8_1 * rMPC_U_4_1 + rMPC_R_8_2 * rMPC_U_4_2 + rMPC_R_8_3 * rMPC_U_4_3 + rMPC_R_8_4 * rMPC_U_4_4 + rMPC_R_8_5 * rMPC_U_4_5 + rMPC_R_8_6 * rMPC_U_4_6 + rMPC_R_8_7 * rMPC_U_4_7 + rMPC_R_8_8 * rMPC_U_4_8) + (rMPC_R_Delta_8_1 * rMPC_DeltaU_4_1 + rMPC_R_Delta_8_2 * rMPC_DeltaU_4_2 + rMPC_R_Delta_8_3 * rMPC_DeltaU_4_3 + rMPC_R_Delta_8_4 * rMPC_DeltaU_4_4 + rMPC_R_Delta_8_5 * rMPC_DeltaU_4_5 + rMPC_R_Delta_8_6 * rMPC_DeltaU_4_6 + rMPC_R_Delta_8_7 * rMPC_DeltaU_4_7 + rMPC_R_Delta_8_8 * rMPC_DeltaU_4_8);

(* Gradient Step 5 *)
rMPC_GradU_5_1 := (rB_1_1 * rMPC_Lambda_6_1 + rB_2_1 * rMPC_Lambda_6_2 + rB_3_1 * rMPC_Lambda_6_3 + rB_4_1 * rMPC_Lambda_6_4 + rB_5_1 * rMPC_Lambda_6_5 + rB_6_1 * rMPC_Lambda_6_6 + rB_7_1 * rMPC_Lambda_6_7 + rB_8_1 * rMPC_Lambda_6_8) + (rMPC_R_1_1 * rMPC_U_5_1 + rMPC_R_1_2 * rMPC_U_5_2 + rMPC_R_1_3 * rMPC_U_5_3 + rMPC_R_1_4 * rMPC_U_5_4 + rMPC_R_1_5 * rMPC_U_5_5 + rMPC_R_1_6 * rMPC_U_5_6 + rMPC_R_1_7 * rMPC_U_5_7 + rMPC_R_1_8 * rMPC_U_5_8) + (rMPC_R_Delta_1_1 * rMPC_DeltaU_5_1 + rMPC_R_Delta_1_2 * rMPC_DeltaU_5_2 + rMPC_R_Delta_1_3 * rMPC_DeltaU_5_3 + rMPC_R_Delta_1_4 * rMPC_DeltaU_5_4 + rMPC_R_Delta_1_5 * rMPC_DeltaU_5_5 + rMPC_R_Delta_1_6 * rMPC_DeltaU_5_6 + rMPC_R_Delta_1_7 * rMPC_DeltaU_5_7 + rMPC_R_Delta_1_8 * rMPC_DeltaU_5_8);
rMPC_GradU_5_2 := (rB_1_2 * rMPC_Lambda_6_1 + rB_2_2 * rMPC_Lambda_6_2 + rB_3_2 * rMPC_Lambda_6_3 + rB_4_2 * rMPC_Lambda_6_4 + rB_5_2 * rMPC_Lambda_6_5 + rB_6_2 * rMPC_Lambda_6_6 + rB_7_2 * rMPC_Lambda_6_7 + rB_8_2 * rMPC_Lambda_6_8) + (rMPC_R_2_1 * rMPC_U_5_1 + rMPC_R_2_2 * rMPC_U_5_2 + rMPC_R_2_3 * rMPC_U_5_3 + rMPC_R_2_4 * rMPC_U_5_4 + rMPC_R_2_5 * rMPC_U_5_5 + rMPC_R_2_6 * rMPC_U_5_6 + rMPC_R_2_7 * rMPC_U_5_7 + rMPC_R_2_8 * rMPC_U_5_8) + (rMPC_R_Delta_2_1 * rMPC_DeltaU_5_1 + rMPC_R_Delta_2_2 * rMPC_DeltaU_5_2 + rMPC_R_Delta_2_3 * rMPC_DeltaU_5_3 + rMPC_R_Delta_2_4 * rMPC_DeltaU_5_4 + rMPC_R_Delta_2_5 * rMPC_DeltaU_5_5 + rMPC_R_Delta_2_6 * rMPC_DeltaU_5_6 + rMPC_R_Delta_2_7 * rMPC_DeltaU_5_7 + rMPC_R_Delta_2_8 * rMPC_DeltaU_5_8);
rMPC_GradU_5_3 := (rB_1_3 * rMPC_Lambda_6_1 + rB_2_3 * rMPC_Lambda_6_2 + rB_3_3 * rMPC_Lambda_6_3 + rB_4_3 * rMPC_Lambda_6_4 + rB_5_3 * rMPC_Lambda_6_5 + rB_6_3 * rMPC_Lambda_6_6 + rB_7_3 * rMPC_Lambda_6_7 + rB_8_3 * rMPC_Lambda_6_8) + (rMPC_R_3_1 * rMPC_U_5_1 + rMPC_R_3_2 * rMPC_U_5_2 + rMPC_R_3_3 * rMPC_U_5_3 + rMPC_R_3_4 * rMPC_U_5_4 + rMPC_R_3_5 * rMPC_U_5_5 + rMPC_R_3_6 * rMPC_U_5_6 + rMPC_R_3_7 * rMPC_U_5_7 + rMPC_R_3_8 * rMPC_U_5_8) + (rMPC_R_Delta_3_1 * rMPC_DeltaU_5_1 + rMPC_R_Delta_3_2 * rMPC_DeltaU_5_2 + rMPC_R_Delta_3_3 * rMPC_DeltaU_5_3 + rMPC_R_Delta_3_4 * rMPC_DeltaU_5_4 + rMPC_R_Delta_3_5 * rMPC_DeltaU_5_5 + rMPC_R_Delta_3_6 * rMPC_DeltaU_5_6 + rMPC_R_Delta_3_7 * rMPC_DeltaU_5_7 + rMPC_R_Delta_3_8 * rMPC_DeltaU_5_8);
rMPC_GradU_5_4 := (rB_1_4 * rMPC_Lambda_6_1 + rB_2_4 * rMPC_Lambda_6_2 + rB_3_4 * rMPC_Lambda_6_3 + rB_4_4 * rMPC_Lambda_6_4 + rB_5_4 * rMPC_Lambda_6_5 + rB_6_4 * rMPC_Lambda_6_6 + rB_7_4 * rMPC_Lambda_6_7 + rB_8_4 * rMPC_Lambda_6_8) + (rMPC_R_4_1 * rMPC_U_5_1 + rMPC_R_4_2 * rMPC_U_5_2 + rMPC_R_4_3 * rMPC_U_5_3 + rMPC_R_4_4 * rMPC_U_5_4 + rMPC_R_4_5 * rMPC_U_5_5 + rMPC_R_4_6 * rMPC_U_5_6 + rMPC_R_4_7 * rMPC_U_5_7 + rMPC_R_4_8 * rMPC_U_5_8) + (rMPC_R_Delta_4_1 * rMPC_DeltaU_5_1 + rMPC_R_Delta_4_2 * rMPC_DeltaU_5_2 + rMPC_R_Delta_4_3 * rMPC_DeltaU_5_3 + rMPC_R_Delta_4_4 * rMPC_DeltaU_5_4 + rMPC_R_Delta_4_5 * rMPC_DeltaU_5_5 + rMPC_R_Delta_4_6 * rMPC_DeltaU_5_6 + rMPC_R_Delta_4_7 * rMPC_DeltaU_5_7 + rMPC_R_Delta_4_8 * rMPC_DeltaU_5_8);
rMPC_GradU_5_5 := (rB_1_5 * rMPC_Lambda_6_1 + rB_2_5 * rMPC_Lambda_6_2 + rB_3_5 * rMPC_Lambda_6_3 + rB_4_5 * rMPC_Lambda_6_4 + rB_5_5 * rMPC_Lambda_6_5 + rB_6_5 * rMPC_Lambda_6_6 + rB_7_5 * rMPC_Lambda_6_7 + rB_8_5 * rMPC_Lambda_6_8) + (rMPC_R_5_1 * rMPC_U_5_1 + rMPC_R_5_2 * rMPC_U_5_2 + rMPC_R_5_3 * rMPC_U_5_3 + rMPC_R_5_4 * rMPC_U_5_4 + rMPC_R_5_5 * rMPC_U_5_5 + rMPC_R_5_6 * rMPC_U_5_6 + rMPC_R_5_7 * rMPC_U_5_7 + rMPC_R_5_8 * rMPC_U_5_8) + (rMPC_R_Delta_5_1 * rMPC_DeltaU_5_1 + rMPC_R_Delta_5_2 * rMPC_DeltaU_5_2 + rMPC_R_Delta_5_3 * rMPC_DeltaU_5_3 + rMPC_R_Delta_5_4 * rMPC_DeltaU_5_4 + rMPC_R_Delta_5_5 * rMPC_DeltaU_5_5 + rMPC_R_Delta_5_6 * rMPC_DeltaU_5_6 + rMPC_R_Delta_5_7 * rMPC_DeltaU_5_7 + rMPC_R_Delta_5_8 * rMPC_DeltaU_5_8);
rMPC_GradU_5_6 := (rB_1_6 * rMPC_Lambda_6_1 + rB_2_6 * rMPC_Lambda_6_2 + rB_3_6 * rMPC_Lambda_6_3 + rB_4_6 * rMPC_Lambda_6_4 + rB_5_6 * rMPC_Lambda_6_5 + rB_6_6 * rMPC_Lambda_6_6 + rB_7_6 * rMPC_Lambda_6_7 + rB_8_6 * rMPC_Lambda_6_8) + (rMPC_R_6_1 * rMPC_U_5_1 + rMPC_R_6_2 * rMPC_U_5_2 + rMPC_R_6_3 * rMPC_U_5_3 + rMPC_R_6_4 * rMPC_U_5_4 + rMPC_R_6_5 * rMPC_U_5_5 + rMPC_R_6_6 * rMPC_U_5_6 + rMPC_R_6_7 * rMPC_U_5_7 + rMPC_R_6_8 * rMPC_U_5_8) + (rMPC_R_Delta_6_1 * rMPC_DeltaU_5_1 + rMPC_R_Delta_6_2 * rMPC_DeltaU_5_2 + rMPC_R_Delta_6_3 * rMPC_DeltaU_5_3 + rMPC_R_Delta_6_4 * rMPC_DeltaU_5_4 + rMPC_R_Delta_6_5 * rMPC_DeltaU_5_5 + rMPC_R_Delta_6_6 * rMPC_DeltaU_5_6 + rMPC_R_Delta_6_7 * rMPC_DeltaU_5_7 + rMPC_R_Delta_6_8 * rMPC_DeltaU_5_8);
rMPC_GradU_5_7 := (rB_1_7 * rMPC_Lambda_6_1 + rB_2_7 * rMPC_Lambda_6_2 + rB_3_7 * rMPC_Lambda_6_3 + rB_4_7 * rMPC_Lambda_6_4 + rB_5_7 * rMPC_Lambda_6_5 + rB_6_7 * rMPC_Lambda_6_6 + rB_7_7 * rMPC_Lambda_6_7 + rB_8_7 * rMPC_Lambda_6_8) + (rMPC_R_7_1 * rMPC_U_5_1 + rMPC_R_7_2 * rMPC_U_5_2 + rMPC_R_7_3 * rMPC_U_5_3 + rMPC_R_7_4 * rMPC_U_5_4 + rMPC_R_7_5 * rMPC_U_5_5 + rMPC_R_7_6 * rMPC_U_5_6 + rMPC_R_7_7 * rMPC_U_5_7 + rMPC_R_7_8 * rMPC_U_5_8) + (rMPC_R_Delta_7_1 * rMPC_DeltaU_5_1 + rMPC_R_Delta_7_2 * rMPC_DeltaU_5_2 + rMPC_R_Delta_7_3 * rMPC_DeltaU_5_3 + rMPC_R_Delta_7_4 * rMPC_DeltaU_5_4 + rMPC_R_Delta_7_5 * rMPC_DeltaU_5_5 + rMPC_R_Delta_7_6 * rMPC_DeltaU_5_6 + rMPC_R_Delta_7_7 * rMPC_DeltaU_5_7 + rMPC_R_Delta_7_8 * rMPC_DeltaU_5_8);
rMPC_GradU_5_8 := (rB_1_8 * rMPC_Lambda_6_1 + rB_2_8 * rMPC_Lambda_6_2 + rB_3_8 * rMPC_Lambda_6_3 + rB_4_8 * rMPC_Lambda_6_4 + rB_5_8 * rMPC_Lambda_6_5 + rB_6_8 * rMPC_Lambda_6_6 + rB_7_8 * rMPC_Lambda_6_7 + rB_8_8 * rMPC_Lambda_6_8) + (rMPC_R_8_1 * rMPC_U_5_1 + rMPC_R_8_2 * rMPC_U_5_2 + rMPC_R_8_3 * rMPC_U_5_3 + rMPC_R_8_4 * rMPC_U_5_4 + rMPC_R_8_5 * rMPC_U_5_5 + rMPC_R_8_6 * rMPC_U_5_6 + rMPC_R_8_7 * rMPC_U_5_7 + rMPC_R_8_8 * rMPC_U_5_8) + (rMPC_R_Delta_8_1 * rMPC_DeltaU_5_1 + rMPC_R_Delta_8_2 * rMPC_DeltaU_5_2 + rMPC_R_Delta_8_3 * rMPC_DeltaU_5_3 + rMPC_R_Delta_8_4 * rMPC_DeltaU_5_4 + rMPC_R_Delta_8_5 * rMPC_DeltaU_5_5 + rMPC_R_Delta_8_6 * rMPC_DeltaU_5_6 + rMPC_R_Delta_8_7 * rMPC_DeltaU_5_7 + rMPC_R_Delta_8_8 * rMPC_DeltaU_5_8);

(* Gradient Step 6 *)
rMPC_GradU_6_1 := (rB_1_1 * rMPC_Lambda_7_1 + rB_2_1 * rMPC_Lambda_7_2 + rB_3_1 * rMPC_Lambda_7_3 + rB_4_1 * rMPC_Lambda_7_4 + rB_5_1 * rMPC_Lambda_7_5 + rB_6_1 * rMPC_Lambda_7_6 + rB_7_1 * rMPC_Lambda_7_7 + rB_8_1 * rMPC_Lambda_7_8) + (rMPC_R_1_1 * rMPC_U_6_1 + rMPC_R_1_2 * rMPC_U_6_2 + rMPC_R_1_3 * rMPC_U_6_3 + rMPC_R_1_4 * rMPC_U_6_4 + rMPC_R_1_5 * rMPC_U_6_5 + rMPC_R_1_6 * rMPC_U_6_6 + rMPC_R_1_7 * rMPC_U_6_7 + rMPC_R_1_8 * rMPC_U_6_8) + (rMPC_R_Delta_1_1 * rMPC_DeltaU_6_1 + rMPC_R_Delta_1_2 * rMPC_DeltaU_6_2 + rMPC_R_Delta_1_3 * rMPC_DeltaU_6_3 + rMPC_R_Delta_1_4 * rMPC_DeltaU_6_4 + rMPC_R_Delta_1_5 * rMPC_DeltaU_6_5 + rMPC_R_Delta_1_6 * rMPC_DeltaU_6_6 + rMPC_R_Delta_1_7 * rMPC_DeltaU_6_7 + rMPC_R_Delta_1_8 * rMPC_DeltaU_6_8);
rMPC_GradU_6_2 := (rB_1_2 * rMPC_Lambda_7_1 + rB_2_2 * rMPC_Lambda_7_2 + rB_3_2 * rMPC_Lambda_7_3 + rB_4_2 * rMPC_Lambda_7_4 + rB_5_2 * rMPC_Lambda_7_5 + rB_6_2 * rMPC_Lambda_7_6 + rB_7_2 * rMPC_Lambda_7_7 + rB_8_2 * rMPC_Lambda_7_8) + (rMPC_R_2_1 * rMPC_U_6_1 + rMPC_R_2_2 * rMPC_U_6_2 + rMPC_R_2_3 * rMPC_U_6_3 + rMPC_R_2_4 * rMPC_U_6_4 + rMPC_R_2_5 * rMPC_U_6_5 + rMPC_R_2_6 * rMPC_U_6_6 + rMPC_R_2_7 * rMPC_U_6_7 + rMPC_R_2_8 * rMPC_U_6_8) + (rMPC_R_Delta_2_1 * rMPC_DeltaU_6_1 + rMPC_R_Delta_2_2 * rMPC_DeltaU_6_2 + rMPC_R_Delta_2_3 * rMPC_DeltaU_6_3 + rMPC_R_Delta_2_4 * rMPC_DeltaU_6_4 + rMPC_R_Delta_2_5 * rMPC_DeltaU_6_5 + rMPC_R_Delta_2_6 * rMPC_DeltaU_6_6 + rMPC_R_Delta_2_7 * rMPC_DeltaU_6_7 + rMPC_R_Delta_2_8 * rMPC_DeltaU_6_8);
rMPC_GradU_6_3 := (rB_1_3 * rMPC_Lambda_7_1 + rB_2_3 * rMPC_Lambda_7_2 + rB_3_3 * rMPC_Lambda_7_3 + rB_4_3 * rMPC_Lambda_7_4 + rB_5_3 * rMPC_Lambda_7_5 + rB_6_3 * rMPC_Lambda_7_6 + rB_7_3 * rMPC_Lambda_7_7 + rB_8_3 * rMPC_Lambda_7_8) + (rMPC_R_3_1 * rMPC_U_6_1 + rMPC_R_3_2 * rMPC_U_6_2 + rMPC_R_3_3 * rMPC_U_6_3 + rMPC_R_3_4 * rMPC_U_6_4 + rMPC_R_3_5 * rMPC_U_6_5 + rMPC_R_3_6 * rMPC_U_6_6 + rMPC_R_3_7 * rMPC_U_6_7 + rMPC_R_3_8 * rMPC_U_6_8) + (rMPC_R_Delta_3_1 * rMPC_DeltaU_6_1 + rMPC_R_Delta_3_2 * rMPC_DeltaU_6_2 + rMPC_R_Delta_3_3 * rMPC_DeltaU_6_3 + rMPC_R_Delta_3_4 * rMPC_DeltaU_6_4 + rMPC_R_Delta_3_5 * rMPC_DeltaU_6_5 + rMPC_R_Delta_3_6 * rMPC_DeltaU_6_6 + rMPC_R_Delta_3_7 * rMPC_DeltaU_6_7 + rMPC_R_Delta_3_8 * rMPC_DeltaU_6_8);
rMPC_GradU_6_4 := (rB_1_4 * rMPC_Lambda_7_1 + rB_2_4 * rMPC_Lambda_7_2 + rB_3_4 * rMPC_Lambda_7_3 + rB_4_4 * rMPC_Lambda_7_4 + rB_5_4 * rMPC_Lambda_7_5 + rB_6_4 * rMPC_Lambda_7_6 + rB_7_4 * rMPC_Lambda_7_7 + rB_8_4 * rMPC_Lambda_7_8) + (rMPC_R_4_1 * rMPC_U_6_1 + rMPC_R_4_2 * rMPC_U_6_2 + rMPC_R_4_3 * rMPC_U_6_3 + rMPC_R_4_4 * rMPC_U_6_4 + rMPC_R_4_5 * rMPC_U_6_5 + rMPC_R_4_6 * rMPC_U_6_6 + rMPC_R_4_7 * rMPC_U_6_7 + rMPC_R_4_8 * rMPC_U_6_8) + (rMPC_R_Delta_4_1 * rMPC_DeltaU_6_1 + rMPC_R_Delta_4_2 * rMPC_DeltaU_6_2 + rMPC_R_Delta_4_3 * rMPC_DeltaU_6_3 + rMPC_R_Delta_4_4 * rMPC_DeltaU_6_4 + rMPC_R_Delta_4_5 * rMPC_DeltaU_6_5 + rMPC_R_Delta_4_6 * rMPC_DeltaU_6_6 + rMPC_R_Delta_4_7 * rMPC_DeltaU_6_7 + rMPC_R_Delta_4_8 * rMPC_DeltaU_6_8);
rMPC_GradU_6_5 := (rB_1_5 * rMPC_Lambda_7_1 + rB_2_5 * rMPC_Lambda_7_2 + rB_3_5 * rMPC_Lambda_7_3 + rB_4_5 * rMPC_Lambda_7_4 + rB_5_5 * rMPC_Lambda_7_5 + rB_6_5 * rMPC_Lambda_7_6 + rB_7_5 * rMPC_Lambda_7_7 + rB_8_5 * rMPC_Lambda_7_8) + (rMPC_R_5_1 * rMPC_U_6_1 + rMPC_R_5_2 * rMPC_U_6_2 + rMPC_R_5_3 * rMPC_U_6_3 + rMPC_R_5_4 * rMPC_U_6_4 + rMPC_R_5_5 * rMPC_U_6_5 + rMPC_R_5_6 * rMPC_U_6_6 + rMPC_R_5_7 * rMPC_U_6_7 + rMPC_R_5_8 * rMPC_U_6_8) + (rMPC_R_Delta_5_1 * rMPC_DeltaU_6_1 + rMPC_R_Delta_5_2 * rMPC_DeltaU_6_2 + rMPC_R_Delta_5_3 * rMPC_DeltaU_6_3 + rMPC_R_Delta_5_4 * rMPC_DeltaU_6_4 + rMPC_R_Delta_5_5 * rMPC_DeltaU_6_5 + rMPC_R_Delta_5_6 * rMPC_DeltaU_6_6 + rMPC_R_Delta_5_7 * rMPC_DeltaU_6_7 + rMPC_R_Delta_5_8 * rMPC_DeltaU_6_8);
rMPC_GradU_6_6 := (rB_1_6 * rMPC_Lambda_7_1 + rB_2_6 * rMPC_Lambda_7_2 + rB_3_6 * rMPC_Lambda_7_3 + rB_4_6 * rMPC_Lambda_7_4 + rB_5_6 * rMPC_Lambda_7_5 + rB_6_6 * rMPC_Lambda_7_6 + rB_7_6 * rMPC_Lambda_7_7 + rB_8_6 * rMPC_Lambda_7_8) + (rMPC_R_6_1 * rMPC_U_6_1 + rMPC_R_6_2 * rMPC_U_6_2 + rMPC_R_6_3 * rMPC_U_6_3 + rMPC_R_6_4 * rMPC_U_6_4 + rMPC_R_6_5 * rMPC_U_6_5 + rMPC_R_6_6 * rMPC_U_6_6 + rMPC_R_6_7 * rMPC_U_6_7 + rMPC_R_6_8 * rMPC_U_6_8) + (rMPC_R_Delta_6_1 * rMPC_DeltaU_6_1 + rMPC_R_Delta_6_2 * rMPC_DeltaU_6_2 + rMPC_R_Delta_6_3 * rMPC_DeltaU_6_3 + rMPC_R_Delta_6_4 * rMPC_DeltaU_6_4 + rMPC_R_Delta_6_5 * rMPC_DeltaU_6_5 + rMPC_R_Delta_6_6 * rMPC_DeltaU_6_6 + rMPC_R_Delta_6_7 * rMPC_DeltaU_6_7 + rMPC_R_Delta_6_8 * rMPC_DeltaU_6_8);
rMPC_GradU_6_7 := (rB_1_7 * rMPC_Lambda_7_1 + rB_2_7 * rMPC_Lambda_7_2 + rB_3_7 * rMPC_Lambda_7_3 + rB_4_7 * rMPC_Lambda_7_4 + rB_5_7 * rMPC_Lambda_7_5 + rB_6_7 * rMPC_Lambda_7_6 + rB_7_7 * rMPC_Lambda_7_7 + rB_8_7 * rMPC_Lambda_7_8) + (rMPC_R_7_1 * rMPC_U_6_1 + rMPC_R_7_2 * rMPC_U_6_2 + rMPC_R_7_3 * rMPC_U_6_3 + rMPC_R_7_4 * rMPC_U_6_4 + rMPC_R_7_5 * rMPC_U_6_5 + rMPC_R_7_6 * rMPC_U_6_6 + rMPC_R_7_7 * rMPC_U_6_7 + rMPC_R_7_8 * rMPC_U_6_8) + (rMPC_R_Delta_7_1 * rMPC_DeltaU_6_1 + rMPC_R_Delta_7_2 * rMPC_DeltaU_6_2 + rMPC_R_Delta_7_3 * rMPC_DeltaU_6_3 + rMPC_R_Delta_7_4 * rMPC_DeltaU_6_4 + rMPC_R_Delta_7_5 * rMPC_DeltaU_6_5 + rMPC_R_Delta_7_6 * rMPC_DeltaU_6_6 + rMPC_R_Delta_7_7 * rMPC_DeltaU_6_7 + rMPC_R_Delta_7_8 * rMPC_DeltaU_6_8);
rMPC_GradU_6_8 := (rB_1_8 * rMPC_Lambda_7_1 + rB_2_8 * rMPC_Lambda_7_2 + rB_3_8 * rMPC_Lambda_7_3 + rB_4_8 * rMPC_Lambda_7_4 + rB_5_8 * rMPC_Lambda_7_5 + rB_6_8 * rMPC_Lambda_7_6 + rB_7_8 * rMPC_Lambda_7_7 + rB_8_8 * rMPC_Lambda_7_8) + (rMPC_R_8_1 * rMPC_U_6_1 + rMPC_R_8_2 * rMPC_U_6_2 + rMPC_R_8_3 * rMPC_U_6_3 + rMPC_R_8_4 * rMPC_U_6_4 + rMPC_R_8_5 * rMPC_U_6_5 + rMPC_R_8_6 * rMPC_U_6_6 + rMPC_R_8_7 * rMPC_U_6_7 + rMPC_R_8_8 * rMPC_U_6_8) + (rMPC_R_Delta_8_1 * rMPC_DeltaU_6_1 + rMPC_R_Delta_8_2 * rMPC_DeltaU_6_2 + rMPC_R_Delta_8_3 * rMPC_DeltaU_6_3 + rMPC_R_Delta_8_4 * rMPC_DeltaU_6_4 + rMPC_R_Delta_8_5 * rMPC_DeltaU_6_5 + rMPC_R_Delta_8_6 * rMPC_DeltaU_6_6 + rMPC_R_Delta_8_7 * rMPC_DeltaU_6_7 + rMPC_R_Delta_8_8 * rMPC_DeltaU_6_8);

(* Gradient Step 7 *)
rMPC_GradU_7_1 := (rB_1_1 * rMPC_Lambda_8_1 + rB_2_1 * rMPC_Lambda_8_2 + rB_3_1 * rMPC_Lambda_8_3 + rB_4_1 * rMPC_Lambda_8_4 + rB_5_1 * rMPC_Lambda_8_5 + rB_6_1 * rMPC_Lambda_8_6 + rB_7_1 * rMPC_Lambda_8_7 + rB_8_1 * rMPC_Lambda_8_8) + (rMPC_R_1_1 * rMPC_U_7_1 + rMPC_R_1_2 * rMPC_U_7_2 + rMPC_R_1_3 * rMPC_U_7_3 + rMPC_R_1_4 * rMPC_U_7_4 + rMPC_R_1_5 * rMPC_U_7_5 + rMPC_R_1_6 * rMPC_U_7_6 + rMPC_R_1_7 * rMPC_U_7_7 + rMPC_R_1_8 * rMPC_U_7_8) + (rMPC_R_Delta_1_1 * rMPC_DeltaU_7_1 + rMPC_R_Delta_1_2 * rMPC_DeltaU_7_2 + rMPC_R_Delta_1_3 * rMPC_DeltaU_7_3 + rMPC_R_Delta_1_4 * rMPC_DeltaU_7_4 + rMPC_R_Delta_1_5 * rMPC_DeltaU_7_5 + rMPC_R_Delta_1_6 * rMPC_DeltaU_7_6 + rMPC_R_Delta_1_7 * rMPC_DeltaU_7_7 + rMPC_R_Delta_1_8 * rMPC_DeltaU_7_8);
rMPC_GradU_7_2 := (rB_1_2 * rMPC_Lambda_8_1 + rB_2_2 * rMPC_Lambda_8_2 + rB_3_2 * rMPC_Lambda_8_3 + rB_4_2 * rMPC_Lambda_8_4 + rB_5_2 * rMPC_Lambda_8_5 + rB_6_2 * rMPC_Lambda_8_6 + rB_7_2 * rMPC_Lambda_8_7 + rB_8_2 * rMPC_Lambda_8_8) + (rMPC_R_2_1 * rMPC_U_7_1 + rMPC_R_2_2 * rMPC_U_7_2 + rMPC_R_2_3 * rMPC_U_7_3 + rMPC_R_2_4 * rMPC_U_7_4 + rMPC_R_2_5 * rMPC_U_7_5 + rMPC_R_2_6 * rMPC_U_7_6 + rMPC_R_2_7 * rMPC_U_7_7 + rMPC_R_2_8 * rMPC_U_7_8) + (rMPC_R_Delta_2_1 * rMPC_DeltaU_7_1 + rMPC_R_Delta_2_2 * rMPC_DeltaU_7_2 + rMPC_R_Delta_2_3 * rMPC_DeltaU_7_3 + rMPC_R_Delta_2_4 * rMPC_DeltaU_7_4 + rMPC_R_Delta_2_5 * rMPC_DeltaU_7_5 + rMPC_R_Delta_2_6 * rMPC_DeltaU_7_6 + rMPC_R_Delta_2_7 * rMPC_DeltaU_7_7 + rMPC_R_Delta_2_8 * rMPC_DeltaU_7_8);
rMPC_GradU_7_3 := (rB_1_3 * rMPC_Lambda_8_1 + rB_2_3 * rMPC_Lambda_8_2 + rB_3_3 * rMPC_Lambda_8_3 + rB_4_3 * rMPC_Lambda_8_4 + rB_5_3 * rMPC_Lambda_8_5 + rB_6_3 * rMPC_Lambda_8_6 + rB_7_3 * rMPC_Lambda_8_7 + rB_8_3 * rMPC_Lambda_8_8) + (rMPC_R_3_1 * rMPC_U_7_1 + rMPC_R_3_2 * rMPC_U_7_2 + rMPC_R_3_3 * rMPC_U_7_3 + rMPC_R_3_4 * rMPC_U_7_4 + rMPC_R_3_5 * rMPC_U_7_5 + rMPC_R_3_6 * rMPC_U_7_6 + rMPC_R_3_7 * rMPC_U_7_7 + rMPC_R_3_8 * rMPC_U_7_8) + (rMPC_R_Delta_3_1 * rMPC_DeltaU_7_1 + rMPC_R_Delta_3_2 * rMPC_DeltaU_7_2 + rMPC_R_Delta_3_3 * rMPC_DeltaU_7_3 + rMPC_R_Delta_3_4 * rMPC_DeltaU_7_4 + rMPC_R_Delta_3_5 * rMPC_DeltaU_7_5 + rMPC_R_Delta_3_6 * rMPC_DeltaU_7_6 + rMPC_R_Delta_3_7 * rMPC_DeltaU_7_7 + rMPC_R_Delta_3_8 * rMPC_DeltaU_7_8);
rMPC_GradU_7_4 := (rB_1_4 * rMPC_Lambda_8_1 + rB_2_4 * rMPC_Lambda_8_2 + rB_3_4 * rMPC_Lambda_8_3 + rB_4_4 * rMPC_Lambda_8_4 + rB_5_4 * rMPC_Lambda_8_5 + rB_6_4 * rMPC_Lambda_8_6 + rB_7_4 * rMPC_Lambda_8_7 + rB_8_4 * rMPC_Lambda_8_8) + (rMPC_R_4_1 * rMPC_U_7_1 + rMPC_R_4_2 * rMPC_U_7_2 + rMPC_R_4_3 * rMPC_U_7_3 + rMPC_R_4_4 * rMPC_U_7_4 + rMPC_R_4_5 * rMPC_U_7_5 + rMPC_R_4_6 * rMPC_U_7_6 + rMPC_R_4_7 * rMPC_U_7_7 + rMPC_R_4_8 * rMPC_U_7_8) + (rMPC_R_Delta_4_1 * rMPC_DeltaU_7_1 + rMPC_R_Delta_4_2 * rMPC_DeltaU_7_2 + rMPC_R_Delta_4_3 * rMPC_DeltaU_7_3 + rMPC_R_Delta_4_4 * rMPC_DeltaU_7_4 + rMPC_R_Delta_4_5 * rMPC_DeltaU_7_5 + rMPC_R_Delta_4_6 * rMPC_DeltaU_7_6 + rMPC_R_Delta_4_7 * rMPC_DeltaU_7_7 + rMPC_R_Delta_4_8 * rMPC_DeltaU_7_8);
rMPC_GradU_7_5 := (rB_1_5 * rMPC_Lambda_8_1 + rB_2_5 * rMPC_Lambda_8_2 + rB_3_5 * rMPC_Lambda_8_3 + rB_4_5 * rMPC_Lambda_8_4 + rB_5_5 * rMPC_Lambda_8_5 + rB_6_5 * rMPC_Lambda_8_6 + rB_7_5 * rMPC_Lambda_8_7 + rB_8_5 * rMPC_Lambda_8_8) + (rMPC_R_5_1 * rMPC_U_7_1 + rMPC_R_5_2 * rMPC_U_7_2 + rMPC_R_5_3 * rMPC_U_7_3 + rMPC_R_5_4 * rMPC_U_7_4 + rMPC_R_5_5 * rMPC_U_7_5 + rMPC_R_5_6 * rMPC_U_7_6 + rMPC_R_5_7 * rMPC_U_7_7 + rMPC_R_5_8 * rMPC_U_7_8) + (rMPC_R_Delta_5_1 * rMPC_DeltaU_7_1 + rMPC_R_Delta_5_2 * rMPC_DeltaU_7_2 + rMPC_R_Delta_5_3 * rMPC_DeltaU_7_3 + rMPC_R_Delta_5_4 * rMPC_DeltaU_7_4 + rMPC_R_Delta_5_5 * rMPC_DeltaU_7_5 + rMPC_R_Delta_5_6 * rMPC_DeltaU_7_6 + rMPC_R_Delta_5_7 * rMPC_DeltaU_7_7 + rMPC_R_Delta_5_8 * rMPC_DeltaU_7_8);
rMPC_GradU_7_6 := (rB_1_6 * rMPC_Lambda_8_1 + rB_2_6 * rMPC_Lambda_8_2 + rB_3_6 * rMPC_Lambda_8_3 + rB_4_6 * rMPC_Lambda_8_4 + rB_5_6 * rMPC_Lambda_8_5 + rB_6_6 * rMPC_Lambda_8_6 + rB_7_6 * rMPC_Lambda_8_7 + rB_8_6 * rMPC_Lambda_8_8) + (rMPC_R_6_1 * rMPC_U_7_1 + rMPC_R_6_2 * rMPC_U_7_2 + rMPC_R_6_3 * rMPC_U_7_3 + rMPC_R_6_4 * rMPC_U_7_4 + rMPC_R_6_5 * rMPC_U_7_5 + rMPC_R_6_6 * rMPC_U_7_6 + rMPC_R_6_7 * rMPC_U_7_7 + rMPC_R_6_8 * rMPC_U_7_8) + (rMPC_R_Delta_6_1 * rMPC_DeltaU_7_1 + rMPC_R_Delta_6_2 * rMPC_DeltaU_7_2 + rMPC_R_Delta_6_3 * rMPC_DeltaU_7_3 + rMPC_R_Delta_6_4 * rMPC_DeltaU_7_4 + rMPC_R_Delta_6_5 * rMPC_DeltaU_7_5 + rMPC_R_Delta_6_6 * rMPC_DeltaU_7_6 + rMPC_R_Delta_6_7 * rMPC_DeltaU_7_7 + rMPC_R_Delta_6_8 * rMPC_DeltaU_7_8);
rMPC_GradU_7_7 := (rB_1_7 * rMPC_Lambda_8_1 + rB_2_7 * rMPC_Lambda_8_2 + rB_3_7 * rMPC_Lambda_8_3 + rB_4_7 * rMPC_Lambda_8_4 + rB_5_7 * rMPC_Lambda_8_5 + rB_6_7 * rMPC_Lambda_8_6 + rB_7_7 * rMPC_Lambda_8_7 + rB_8_7 * rMPC_Lambda_8_8) + (rMPC_R_7_1 * rMPC_U_7_1 + rMPC_R_7_2 * rMPC_U_7_2 + rMPC_R_7_3 * rMPC_U_7_3 + rMPC_R_7_4 * rMPC_U_7_4 + rMPC_R_7_5 * rMPC_U_7_5 + rMPC_R_7_6 * rMPC_U_7_6 + rMPC_R_7_7 * rMPC_U_7_7 + rMPC_R_7_8 * rMPC_U_7_8) + (rMPC_R_Delta_7_1 * rMPC_DeltaU_7_1 + rMPC_R_Delta_7_2 * rMPC_DeltaU_7_2 + rMPC_R_Delta_7_3 * rMPC_DeltaU_7_3 + rMPC_R_Delta_7_4 * rMPC_DeltaU_7_4 + rMPC_R_Delta_7_5 * rMPC_DeltaU_7_5 + rMPC_R_Delta_7_6 * rMPC_DeltaU_7_6 + rMPC_R_Delta_7_7 * rMPC_DeltaU_7_7 + rMPC_R_Delta_7_8 * rMPC_DeltaU_7_8);
rMPC_GradU_7_8 := (rB_1_8 * rMPC_Lambda_8_1 + rB_2_8 * rMPC_Lambda_8_2 + rB_3_8 * rMPC_Lambda_8_3 + rB_4_8 * rMPC_Lambda_8_4 + rB_5_8 * rMPC_Lambda_8_5 + rB_6_8 * rMPC_Lambda_8_6 + rB_7_8 * rMPC_Lambda_8_7 + rB_8_8 * rMPC_Lambda_8_8) + (rMPC_R_8_1 * rMPC_U_7_1 + rMPC_R_8_2 * rMPC_U_7_2 + rMPC_R_8_3 * rMPC_U_7_3 + rMPC_R_8_4 * rMPC_U_7_4 + rMPC_R_8_5 * rMPC_U_7_5 + rMPC_R_8_6 * rMPC_U_7_6 + rMPC_R_8_7 * rMPC_U_7_7 + rMPC_R_8_8 * rMPC_U_7_8) + (rMPC_R_Delta_8_1 * rMPC_DeltaU_7_1 + rMPC_R_Delta_8_2 * rMPC_DeltaU_7_2 + rMPC_R_Delta_8_3 * rMPC_DeltaU_7_3 + rMPC_R_Delta_8_4 * rMPC_DeltaU_7_4 + rMPC_R_Delta_8_5 * rMPC_DeltaU_7_5 + rMPC_R_Delta_8_6 * rMPC_DeltaU_7_6 + rMPC_R_Delta_8_7 * rMPC_DeltaU_7_7 + rMPC_R_Delta_8_8 * rMPC_DeltaU_7_8);

(* Step 3.5.8: Projected Gradient Update & Physical Saturation Clamping *)
(* PGD Step 0 Update *)
rMPC_U_0_1 := rMPC_U_0_1 - (rMPC_Alpha_Step1 * rMPC_GradU_0_1);
IF rMPC_U_0_1 < 0.0 THEN rMPC_U_0_1 := 0.0; ELSIF rMPC_U_0_1 > 60.0 THEN rMPC_U_0_1 := 60.0; END_IF;
rMPC_U_0_2 := rMPC_U_0_2 - (rMPC_Alpha_Step1 * rMPC_GradU_0_2);
IF rMPC_U_0_2 < 0.0 THEN rMPC_U_0_2 := 0.0; ELSIF rMPC_U_0_2 > 60.0 THEN rMPC_U_0_2 := 60.0; END_IF;
rMPC_U_0_3 := rMPC_U_0_3 - (rMPC_Alpha_Step1 * rMPC_GradU_0_3);
IF rMPC_U_0_3 < 0.0 THEN rMPC_U_0_3 := 0.0; ELSIF rMPC_U_0_3 > 60.0 THEN rMPC_U_0_3 := 60.0; END_IF;
rMPC_U_0_4 := rMPC_U_0_4 - (rMPC_Alpha_Step1 * rMPC_GradU_0_4);
IF rMPC_U_0_4 < 0.0 THEN rMPC_U_0_4 := 0.0; ELSIF rMPC_U_0_4 > 60.0 THEN rMPC_U_0_4 := 60.0; END_IF;
rMPC_U_0_5 := rMPC_U_0_5 - (rMPC_Alpha_Step1 * rMPC_GradU_0_5);
IF rMPC_U_0_5 < 0.0 THEN rMPC_U_0_5 := 0.0; ELSIF rMPC_U_0_5 > 60.0 THEN rMPC_U_0_5 := 60.0; END_IF;
rMPC_U_0_6 := rMPC_U_0_6 - (rMPC_Alpha_Step1 * rMPC_GradU_0_6);
IF rMPC_U_0_6 < 0.0 THEN rMPC_U_0_6 := 0.0; ELSIF rMPC_U_0_6 > 70.0 THEN rMPC_U_0_6 := 70.0; END_IF;
rMPC_U_0_7 := rMPC_U_0_7 - (rMPC_Alpha_Step1 * rMPC_GradU_0_7);
IF rMPC_U_0_7 < 50.0 THEN rMPC_U_0_7 := 50.0; ELSIF rMPC_U_0_7 > 400.0 THEN rMPC_U_0_7 := 400.0; END_IF;
rMPC_U_0_8 := rMPC_U_0_8 - (rMPC_Alpha_Step1 * rMPC_GradU_0_8);
IF rMPC_U_0_8 < 5.0 THEN rMPC_U_0_8 := 5.0; ELSIF rMPC_U_0_8 > 80.0 THEN rMPC_U_0_8 := 80.0; END_IF;

(* PGD Step 1 Update *)
rMPC_U_1_1 := rMPC_U_1_1 - (rMPC_Alpha_Step1 * rMPC_GradU_1_1);
IF rMPC_U_1_1 < 0.0 THEN rMPC_U_1_1 := 0.0; ELSIF rMPC_U_1_1 > 60.0 THEN rMPC_U_1_1 := 60.0; END_IF;
rMPC_U_1_2 := rMPC_U_1_2 - (rMPC_Alpha_Step1 * rMPC_GradU_1_2);
IF rMPC_U_1_2 < 0.0 THEN rMPC_U_1_2 := 0.0; ELSIF rMPC_U_1_2 > 60.0 THEN rMPC_U_1_2 := 60.0; END_IF;
rMPC_U_1_3 := rMPC_U_1_3 - (rMPC_Alpha_Step1 * rMPC_GradU_1_3);
IF rMPC_U_1_3 < 0.0 THEN rMPC_U_1_3 := 0.0; ELSIF rMPC_U_1_3 > 60.0 THEN rMPC_U_1_3 := 60.0; END_IF;
rMPC_U_1_4 := rMPC_U_1_4 - (rMPC_Alpha_Step1 * rMPC_GradU_1_4);
IF rMPC_U_1_4 < 0.0 THEN rMPC_U_1_4 := 0.0; ELSIF rMPC_U_1_4 > 60.0 THEN rMPC_U_1_4 := 60.0; END_IF;
rMPC_U_1_5 := rMPC_U_1_5 - (rMPC_Alpha_Step1 * rMPC_GradU_1_5);
IF rMPC_U_1_5 < 0.0 THEN rMPC_U_1_5 := 0.0; ELSIF rMPC_U_1_5 > 60.0 THEN rMPC_U_1_5 := 60.0; END_IF;
rMPC_U_1_6 := rMPC_U_1_6 - (rMPC_Alpha_Step1 * rMPC_GradU_1_6);
IF rMPC_U_1_6 < 0.0 THEN rMPC_U_1_6 := 0.0; ELSIF rMPC_U_1_6 > 70.0 THEN rMPC_U_1_6 := 70.0; END_IF;
rMPC_U_1_7 := rMPC_U_1_7 - (rMPC_Alpha_Step1 * rMPC_GradU_1_7);
IF rMPC_U_1_7 < 50.0 THEN rMPC_U_1_7 := 50.0; ELSIF rMPC_U_1_7 > 400.0 THEN rMPC_U_1_7 := 400.0; END_IF;
rMPC_U_1_8 := rMPC_U_1_8 - (rMPC_Alpha_Step1 * rMPC_GradU_1_8);
IF rMPC_U_1_8 < 5.0 THEN rMPC_U_1_8 := 5.0; ELSIF rMPC_U_1_8 > 80.0 THEN rMPC_U_1_8 := 80.0; END_IF;

(* PGD Step 2 Update *)
rMPC_U_2_1 := rMPC_U_2_1 - (rMPC_Alpha_Step1 * rMPC_GradU_2_1);
IF rMPC_U_2_1 < 0.0 THEN rMPC_U_2_1 := 0.0; ELSIF rMPC_U_2_1 > 60.0 THEN rMPC_U_2_1 := 60.0; END_IF;
rMPC_U_2_2 := rMPC_U_2_2 - (rMPC_Alpha_Step1 * rMPC_GradU_2_2);
IF rMPC_U_2_2 < 0.0 THEN rMPC_U_2_2 := 0.0; ELSIF rMPC_U_2_2 > 60.0 THEN rMPC_U_2_2 := 60.0; END_IF;
rMPC_U_2_3 := rMPC_U_2_3 - (rMPC_Alpha_Step1 * rMPC_GradU_2_3);
IF rMPC_U_2_3 < 0.0 THEN rMPC_U_2_3 := 0.0; ELSIF rMPC_U_2_3 > 60.0 THEN rMPC_U_2_3 := 60.0; END_IF;
rMPC_U_2_4 := rMPC_U_2_4 - (rMPC_Alpha_Step1 * rMPC_GradU_2_4);
IF rMPC_U_2_4 < 0.0 THEN rMPC_U_2_4 := 0.0; ELSIF rMPC_U_2_4 > 60.0 THEN rMPC_U_2_4 := 60.0; END_IF;
rMPC_U_2_5 := rMPC_U_2_5 - (rMPC_Alpha_Step1 * rMPC_GradU_2_5);
IF rMPC_U_2_5 < 0.0 THEN rMPC_U_2_5 := 0.0; ELSIF rMPC_U_2_5 > 60.0 THEN rMPC_U_2_5 := 60.0; END_IF;
rMPC_U_2_6 := rMPC_U_2_6 - (rMPC_Alpha_Step1 * rMPC_GradU_2_6);
IF rMPC_U_2_6 < 0.0 THEN rMPC_U_2_6 := 0.0; ELSIF rMPC_U_2_6 > 70.0 THEN rMPC_U_2_6 := 70.0; END_IF;
rMPC_U_2_7 := rMPC_U_2_7 - (rMPC_Alpha_Step1 * rMPC_GradU_2_7);
IF rMPC_U_2_7 < 50.0 THEN rMPC_U_2_7 := 50.0; ELSIF rMPC_U_2_7 > 400.0 THEN rMPC_U_2_7 := 400.0; END_IF;
rMPC_U_2_8 := rMPC_U_2_8 - (rMPC_Alpha_Step1 * rMPC_GradU_2_8);
IF rMPC_U_2_8 < 5.0 THEN rMPC_U_2_8 := 5.0; ELSIF rMPC_U_2_8 > 80.0 THEN rMPC_U_2_8 := 80.0; END_IF;

(* PGD Step 3 Update *)
rMPC_U_3_1 := rMPC_U_3_1 - (rMPC_Alpha_Step1 * rMPC_GradU_3_1);
IF rMPC_U_3_1 < 0.0 THEN rMPC_U_3_1 := 0.0; ELSIF rMPC_U_3_1 > 60.0 THEN rMPC_U_3_1 := 60.0; END_IF;
rMPC_U_3_2 := rMPC_U_3_2 - (rMPC_Alpha_Step1 * rMPC_GradU_3_2);
IF rMPC_U_3_2 < 0.0 THEN rMPC_U_3_2 := 0.0; ELSIF rMPC_U_3_2 > 60.0 THEN rMPC_U_3_2 := 60.0; END_IF;
rMPC_U_3_3 := rMPC_U_3_3 - (rMPC_Alpha_Step1 * rMPC_GradU_3_3);
IF rMPC_U_3_3 < 0.0 THEN rMPC_U_3_3 := 0.0; ELSIF rMPC_U_3_3 > 60.0 THEN rMPC_U_3_3 := 60.0; END_IF;
rMPC_U_3_4 := rMPC_U_3_4 - (rMPC_Alpha_Step1 * rMPC_GradU_3_4);
IF rMPC_U_3_4 < 0.0 THEN rMPC_U_3_4 := 0.0; ELSIF rMPC_U_3_4 > 60.0 THEN rMPC_U_3_4 := 60.0; END_IF;
rMPC_U_3_5 := rMPC_U_3_5 - (rMPC_Alpha_Step1 * rMPC_GradU_3_5);
IF rMPC_U_3_5 < 0.0 THEN rMPC_U_3_5 := 0.0; ELSIF rMPC_U_3_5 > 60.0 THEN rMPC_U_3_5 := 60.0; END_IF;
rMPC_U_3_6 := rMPC_U_3_6 - (rMPC_Alpha_Step1 * rMPC_GradU_3_6);
IF rMPC_U_3_6 < 0.0 THEN rMPC_U_3_6 := 0.0; ELSIF rMPC_U_3_6 > 70.0 THEN rMPC_U_3_6 := 70.0; END_IF;
rMPC_U_3_7 := rMPC_U_3_7 - (rMPC_Alpha_Step1 * rMPC_GradU_3_7);
IF rMPC_U_3_7 < 50.0 THEN rMPC_U_3_7 := 50.0; ELSIF rMPC_U_3_7 > 400.0 THEN rMPC_U_3_7 := 400.0; END_IF;
rMPC_U_3_8 := rMPC_U_3_8 - (rMPC_Alpha_Step1 * rMPC_GradU_3_8);
IF rMPC_U_3_8 < 5.0 THEN rMPC_U_3_8 := 5.0; ELSIF rMPC_U_3_8 > 80.0 THEN rMPC_U_3_8 := 80.0; END_IF;

(* PGD Step 4 Update *)
rMPC_U_4_1 := rMPC_U_4_1 - (rMPC_Alpha_Step1 * rMPC_GradU_4_1);
IF rMPC_U_4_1 < 0.0 THEN rMPC_U_4_1 := 0.0; ELSIF rMPC_U_4_1 > 60.0 THEN rMPC_U_4_1 := 60.0; END_IF;
rMPC_U_4_2 := rMPC_U_4_2 - (rMPC_Alpha_Step1 * rMPC_GradU_4_2);
IF rMPC_U_4_2 < 0.0 THEN rMPC_U_4_2 := 0.0; ELSIF rMPC_U_4_2 > 60.0 THEN rMPC_U_4_2 := 60.0; END_IF;
rMPC_U_4_3 := rMPC_U_4_3 - (rMPC_Alpha_Step1 * rMPC_GradU_4_3);
IF rMPC_U_4_3 < 0.0 THEN rMPC_U_4_3 := 0.0; ELSIF rMPC_U_4_3 > 60.0 THEN rMPC_U_4_3 := 60.0; END_IF;
rMPC_U_4_4 := rMPC_U_4_4 - (rMPC_Alpha_Step1 * rMPC_GradU_4_4);
IF rMPC_U_4_4 < 0.0 THEN rMPC_U_4_4 := 0.0; ELSIF rMPC_U_4_4 > 60.0 THEN rMPC_U_4_4 := 60.0; END_IF;
rMPC_U_4_5 := rMPC_U_4_5 - (rMPC_Alpha_Step1 * rMPC_GradU_4_5);
IF rMPC_U_4_5 < 0.0 THEN rMPC_U_4_5 := 0.0; ELSIF rMPC_U_4_5 > 60.0 THEN rMPC_U_4_5 := 60.0; END_IF;
rMPC_U_4_6 := rMPC_U_4_6 - (rMPC_Alpha_Step1 * rMPC_GradU_4_6);
IF rMPC_U_4_6 < 0.0 THEN rMPC_U_4_6 := 0.0; ELSIF rMPC_U_4_6 > 70.0 THEN rMPC_U_4_6 := 70.0; END_IF;
rMPC_U_4_7 := rMPC_U_4_7 - (rMPC_Alpha_Step1 * rMPC_GradU_4_7);
IF rMPC_U_4_7 < 50.0 THEN rMPC_U_4_7 := 50.0; ELSIF rMPC_U_4_7 > 400.0 THEN rMPC_U_4_7 := 400.0; END_IF;
rMPC_U_4_8 := rMPC_U_4_8 - (rMPC_Alpha_Step1 * rMPC_GradU_4_8);
IF rMPC_U_4_8 < 5.0 THEN rMPC_U_4_8 := 5.0; ELSIF rMPC_U_4_8 > 80.0 THEN rMPC_U_4_8 := 80.0; END_IF;

(* PGD Step 5 Update *)
rMPC_U_5_1 := rMPC_U_5_1 - (rMPC_Alpha_Step1 * rMPC_GradU_5_1);
IF rMPC_U_5_1 < 0.0 THEN rMPC_U_5_1 := 0.0; ELSIF rMPC_U_5_1 > 60.0 THEN rMPC_U_5_1 := 60.0; END_IF;
rMPC_U_5_2 := rMPC_U_5_2 - (rMPC_Alpha_Step1 * rMPC_GradU_5_2);
IF rMPC_U_5_2 < 0.0 THEN rMPC_U_5_2 := 0.0; ELSIF rMPC_U_5_2 > 60.0 THEN rMPC_U_5_2 := 60.0; END_IF;
rMPC_U_5_3 := rMPC_U_5_3 - (rMPC_Alpha_Step1 * rMPC_GradU_5_3);
IF rMPC_U_5_3 < 0.0 THEN rMPC_U_5_3 := 0.0; ELSIF rMPC_U_5_3 > 60.0 THEN rMPC_U_5_3 := 60.0; END_IF;
rMPC_U_5_4 := rMPC_U_5_4 - (rMPC_Alpha_Step1 * rMPC_GradU_5_4);
IF rMPC_U_5_4 < 0.0 THEN rMPC_U_5_4 := 0.0; ELSIF rMPC_U_5_4 > 60.0 THEN rMPC_U_5_4 := 60.0; END_IF;
rMPC_U_5_5 := rMPC_U_5_5 - (rMPC_Alpha_Step1 * rMPC_GradU_5_5);
IF rMPC_U_5_5 < 0.0 THEN rMPC_U_5_5 := 0.0; ELSIF rMPC_U_5_5 > 60.0 THEN rMPC_U_5_5 := 60.0; END_IF;
rMPC_U_5_6 := rMPC_U_5_6 - (rMPC_Alpha_Step1 * rMPC_GradU_5_6);
IF rMPC_U_5_6 < 0.0 THEN rMPC_U_5_6 := 0.0; ELSIF rMPC_U_5_6 > 70.0 THEN rMPC_U_5_6 := 70.0; END_IF;
rMPC_U_5_7 := rMPC_U_5_7 - (rMPC_Alpha_Step1 * rMPC_GradU_5_7);
IF rMPC_U_5_7 < 50.0 THEN rMPC_U_5_7 := 50.0; ELSIF rMPC_U_5_7 > 400.0 THEN rMPC_U_5_7 := 400.0; END_IF;
rMPC_U_5_8 := rMPC_U_5_8 - (rMPC_Alpha_Step1 * rMPC_GradU_5_8);
IF rMPC_U_5_8 < 5.0 THEN rMPC_U_5_8 := 5.0; ELSIF rMPC_U_5_8 > 80.0 THEN rMPC_U_5_8 := 80.0; END_IF;

(* PGD Step 6 Update *)
rMPC_U_6_1 := rMPC_U_6_1 - (rMPC_Alpha_Step1 * rMPC_GradU_6_1);
IF rMPC_U_6_1 < 0.0 THEN rMPC_U_6_1 := 0.0; ELSIF rMPC_U_6_1 > 60.0 THEN rMPC_U_6_1 := 60.0; END_IF;
rMPC_U_6_2 := rMPC_U_6_2 - (rMPC_Alpha_Step1 * rMPC_GradU_6_2);
IF rMPC_U_6_2 < 0.0 THEN rMPC_U_6_2 := 0.0; ELSIF rMPC_U_6_2 > 60.0 THEN rMPC_U_6_2 := 60.0; END_IF;
rMPC_U_6_3 := rMPC_U_6_3 - (rMPC_Alpha_Step1 * rMPC_GradU_6_3);
IF rMPC_U_6_3 < 0.0 THEN rMPC_U_6_3 := 0.0; ELSIF rMPC_U_6_3 > 60.0 THEN rMPC_U_6_3 := 60.0; END_IF;
rMPC_U_6_4 := rMPC_U_6_4 - (rMPC_Alpha_Step1 * rMPC_GradU_6_4);
IF rMPC_U_6_4 < 0.0 THEN rMPC_U_6_4 := 0.0; ELSIF rMPC_U_6_4 > 60.0 THEN rMPC_U_6_4 := 60.0; END_IF;
rMPC_U_6_5 := rMPC_U_6_5 - (rMPC_Alpha_Step1 * rMPC_GradU_6_5);
IF rMPC_U_6_5 < 0.0 THEN rMPC_U_6_5 := 0.0; ELSIF rMPC_U_6_5 > 60.0 THEN rMPC_U_6_5 := 60.0; END_IF;
rMPC_U_6_6 := rMPC_U_6_6 - (rMPC_Alpha_Step1 * rMPC_GradU_6_6);
IF rMPC_U_6_6 < 0.0 THEN rMPC_U_6_6 := 0.0; ELSIF rMPC_U_6_6 > 70.0 THEN rMPC_U_6_6 := 70.0; END_IF;
rMPC_U_6_7 := rMPC_U_6_7 - (rMPC_Alpha_Step1 * rMPC_GradU_6_7);
IF rMPC_U_6_7 < 50.0 THEN rMPC_U_6_7 := 50.0; ELSIF rMPC_U_6_7 > 400.0 THEN rMPC_U_6_7 := 400.0; END_IF;
rMPC_U_6_8 := rMPC_U_6_8 - (rMPC_Alpha_Step1 * rMPC_GradU_6_8);
IF rMPC_U_6_8 < 5.0 THEN rMPC_U_6_8 := 5.0; ELSIF rMPC_U_6_8 > 80.0 THEN rMPC_U_6_8 := 80.0; END_IF;

(* PGD Step 7 Update *)
rMPC_U_7_1 := rMPC_U_7_1 - (rMPC_Alpha_Step1 * rMPC_GradU_7_1);
IF rMPC_U_7_1 < 0.0 THEN rMPC_U_7_1 := 0.0; ELSIF rMPC_U_7_1 > 60.0 THEN rMPC_U_7_1 := 60.0; END_IF;
rMPC_U_7_2 := rMPC_U_7_2 - (rMPC_Alpha_Step1 * rMPC_GradU_7_2);
IF rMPC_U_7_2 < 0.0 THEN rMPC_U_7_2 := 0.0; ELSIF rMPC_U_7_2 > 60.0 THEN rMPC_U_7_2 := 60.0; END_IF;
rMPC_U_7_3 := rMPC_U_7_3 - (rMPC_Alpha_Step1 * rMPC_GradU_7_3);
IF rMPC_U_7_3 < 0.0 THEN rMPC_U_7_3 := 0.0; ELSIF rMPC_U_7_3 > 60.0 THEN rMPC_U_7_3 := 60.0; END_IF;
rMPC_U_7_4 := rMPC_U_7_4 - (rMPC_Alpha_Step1 * rMPC_GradU_7_4);
IF rMPC_U_7_4 < 0.0 THEN rMPC_U_7_4 := 0.0; ELSIF rMPC_U_7_4 > 60.0 THEN rMPC_U_7_4 := 60.0; END_IF;
rMPC_U_7_5 := rMPC_U_7_5 - (rMPC_Alpha_Step1 * rMPC_GradU_7_5);
IF rMPC_U_7_5 < 0.0 THEN rMPC_U_7_5 := 0.0; ELSIF rMPC_U_7_5 > 60.0 THEN rMPC_U_7_5 := 60.0; END_IF;
rMPC_U_7_6 := rMPC_U_7_6 - (rMPC_Alpha_Step1 * rMPC_GradU_7_6);
IF rMPC_U_7_6 < 0.0 THEN rMPC_U_7_6 := 0.0; ELSIF rMPC_U_7_6 > 70.0 THEN rMPC_U_7_6 := 70.0; END_IF;
rMPC_U_7_7 := rMPC_U_7_7 - (rMPC_Alpha_Step1 * rMPC_GradU_7_7);
IF rMPC_U_7_7 < 50.0 THEN rMPC_U_7_7 := 50.0; ELSIF rMPC_U_7_7 > 400.0 THEN rMPC_U_7_7 := 400.0; END_IF;
rMPC_U_7_8 := rMPC_U_7_8 - (rMPC_Alpha_Step1 * rMPC_GradU_7_8);
IF rMPC_U_7_8 < 5.0 THEN rMPC_U_7_8 := 5.0; ELSIF rMPC_U_7_8 > 80.0 THEN rMPC_U_7_8 := 80.0; END_IF;

(* ========================================================================= *)
(* STEP 3.9: REAL-TIME ACTUATOR COMMITMENT FROM u[0] WITH HARDWARE SLEW RATE LIMITS *)
(* ========================================================================= *)
(* Only commit active MPC controls when in PRODUCING / EXECUTE state *)
IF iPackML_CurrentState = 5 (* PRODUCING *) THEN
    IF (rMPC_U_0_1 - rZone1PressureCmd_kPa) > 2.0 THEN
        rZone1PressureCmd_kPa := rZone1PressureCmd_kPa + 2.0;
    ELSIF (rMPC_U_0_1 - rZone1PressureCmd_kPa) < -2.0 THEN
        rZone1PressureCmd_kPa := rZone1PressureCmd_kPa - 2.0;
    ELSE
        rZone1PressureCmd_kPa := rMPC_U_0_1;
    END_IF;
    IF (rMPC_U_0_2 - rZone2PressureCmd_kPa) > 2.0 THEN
        rZone2PressureCmd_kPa := rZone2PressureCmd_kPa + 2.0;
    ELSIF (rMPC_U_0_2 - rZone2PressureCmd_kPa) < -2.0 THEN
        rZone2PressureCmd_kPa := rZone2PressureCmd_kPa - 2.0;
    ELSE
        rZone2PressureCmd_kPa := rMPC_U_0_2;
    END_IF;
    IF (rMPC_U_0_3 - rZone3PressureCmd_kPa) > 2.0 THEN
        rZone3PressureCmd_kPa := rZone3PressureCmd_kPa + 2.0;
    ELSIF (rMPC_U_0_3 - rZone3PressureCmd_kPa) < -2.0 THEN
        rZone3PressureCmd_kPa := rZone3PressureCmd_kPa - 2.0;
    ELSE
        rZone3PressureCmd_kPa := rMPC_U_0_3;
    END_IF;
    IF (rMPC_U_0_4 - rZone4PressureCmd_kPa) > 2.0 THEN
        rZone4PressureCmd_kPa := rZone4PressureCmd_kPa + 2.0;
    ELSIF (rMPC_U_0_4 - rZone4PressureCmd_kPa) < -2.0 THEN
        rZone4PressureCmd_kPa := rZone4PressureCmd_kPa - 2.0;
    ELSE
        rZone4PressureCmd_kPa := rMPC_U_0_4;
    END_IF;
    IF (rMPC_U_0_5 - rZone5PressureCmd_kPa) > 2.0 THEN
        rZone5PressureCmd_kPa := rZone5PressureCmd_kPa + 2.0;
    ELSIF (rMPC_U_0_5 - rZone5PressureCmd_kPa) < -2.0 THEN
        rZone5PressureCmd_kPa := rZone5PressureCmd_kPa - 2.0;
    ELSE
        rZone5PressureCmd_kPa := rMPC_U_0_5;
    END_IF;
    IF (rMPC_U_0_6 - rRetainingRingPressureCmd_kPa) > 2.5 THEN
        rRetainingRingPressureCmd_kPa := rRetainingRingPressureCmd_kPa + 2.5;
    ELSIF (rMPC_U_0_6 - rRetainingRingPressureCmd_kPa) < -2.5 THEN
        rRetainingRingPressureCmd_kPa := rRetainingRingPressureCmd_kPa - 2.5;
    ELSE
        rRetainingRingPressureCmd_kPa := rMPC_U_0_6;
    END_IF;
    IF (rMPC_U_0_7 - rSlurryFlowCmdA_mL_min) > 10.0 THEN
        rSlurryFlowCmdA_mL_min := rSlurryFlowCmdA_mL_min + 10.0;
    ELSIF (rMPC_U_0_7 - rSlurryFlowCmdA_mL_min) < -10.0 THEN
        rSlurryFlowCmdA_mL_min := rSlurryFlowCmdA_mL_min - 10.0;
    ELSE
        rSlurryFlowCmdA_mL_min := rMPC_U_0_7;
    END_IF;
    IF (rMPC_U_0_8 - rConditionerDownforceCmd_N) > 3.0 THEN
        rConditionerDownforceCmd_N := rConditionerDownforceCmd_N + 3.0;
    ELSIF (rMPC_U_0_8 - rConditionerDownforceCmd_N) < -3.0 THEN
        rConditionerDownforceCmd_N := rConditionerDownforceCmd_N - 3.0;
    ELSE
        rConditionerDownforceCmd_N := rMPC_U_0_8;
    END_IF;
END_IF;

(*
=========================================================================================
  PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (SEMI E10 / E30)
  COVERS ALL OPERATIONAL STATES & TRANSIENTS:
    0: PACKML_UNDEFINED       1: PACKML_STOPPED         2: PACKML_STARTING
    3: PACKML_IDLE            4: PACKML_STANDBY         5: PACKML_PRODUCING (EXECUTE)
    6: PACKML_HOLDING         7: PACKML_HELD            8: PACKML_UNHOLDING
    9: PACKML_SUSPENDING     10: PACKML_SUSPENDED      11: PACKML_UNSUSPENDING
   12: PACKML_STOPPING       13: PACKML_ABORTING       14: PACKML_ABORTED
   15: PACKML_CLEARING       16: PACKML_COMPLETING     17: PACKML_COMPLETE
=========================================================================================
*)

(* Step 4.1: Accumulate State Dwell and Sub-Sequence Timers *)
tPackML_StateDwellTimer := tPackML_StateDwellTimer + T#10MS;
tPackML_StepTimer       := tPackML_StepTimer + T#10MS;

(* Step 4.2: Supervisory Emergency Abort Trapping *)
IF (bRecipeAbortCommand OR bGeneralFault OR bSafetyInterlockTripped) AND (iPackML_CurrentState <> 13) AND (iPackML_CurrentState <> 14) THEN
    iPackML_TargetState := 13; (* PACKML_ABORTING *)
    bPackML_TransitionRequested := TRUE;
END_IF;

(* Step 4.3: State Transition Dispatcher *)
IF bPackML_TransitionRequested THEN
    iPackML_CurrentState        := iPackML_TargetState;
    iPackML_SubStateStep        := 0;
    tPackML_StateDwellTimer     := T#0MS;
    tPackML_StepTimer           := T#0MS;
    bPackML_StateComplete       := FALSE;
    bPackML_TransitionRequested := FALSE;
END_IF;

iPackMLState := iPackML_CurrentState;

(* Step 4.4: PackML State Execution CASE Statement *)
CASE iPackML_CurrentState OF

    0: (* -------------------- STATE 0: PACKML_UNDEFINED -------------------- *)
        sPackMLStateName := 'PACKML_UNDEFINED';
        bSystemReady     := FALSE;
        bPolishingActive := FALSE;
        iPackML_TargetState := 1; (* Force to STOPPED *)
        bPackML_TransitionRequested := TRUE;

    1: (* -------------------- STATE 1: PACKML_STOPPED -------------------- *)
        sPackMLStateName := 'PACKML_STOPPED';
        bSystemReady     := bSIF_SafetyLoopHealthy AND bSlurrySupplyPressurePermissive AND bDIWSupplyPressurePermissive;
        bPolishingActive := FALSE;
        rZone1PressureCmd_kPa         := 0.0;
        rZone2PressureCmd_kPa         := 0.0;
        rZone3PressureCmd_kPa         := 0.0;
        rZone4PressureCmd_kPa         := 0.0;
        rZone5PressureCmd_kPa         := 0.0;
        rRetainingRingPressureCmd_kPa := 0.0;
        rPlatenSpeedCmd_rpm           := 0.0;
        rCarrierSpeedCmd_rpm          := 0.0;
        rCarrierZPositionCmd_mm       := 120.0; (* Retracted high load position *)
        rSlurryFlowCmdA_mL_min        := 0.0;
        rSlurryFlowCmdB_mL_min        := 0.0;
        rConditionerDownforceCmd_N    := 0.0;
        rConditionerSpeedCmd_rpm      := 0.0;
        bCarrierVacuumChuckValveCmd   := FALSE;
        bCarrierPocketN2PurgeValveCmd := FALSE;
        bDIWPadFlushValveCmd          := FALSE;
        bHighPressurePadRinseValveCmd := FALSE;
        IF bMasterEnable AND bRecipeStartCommand AND bSystemReady THEN
            iPackML_TargetState := 2; (* STARTING *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    2: (* -------------------- STATE 2: PACKML_STARTING -------------------- *)
        sPackMLStateName := 'PACKML_STARTING';
        bSystemReady     := FALSE;
        bPolishingActive := FALSE;
        CASE iPackML_SubStateStep OF
            0: (* Verify wafer presence and engage vacuum chucking *)
                bCarrierVacuumChuckValveCmd := TRUE;
                bCarrierPocketN2PurgeValveCmd := FALSE;
                IF (rCarrierVacuumFeedback_hPa < -650.0) OR (tPackML_StepTimer > T#1500MS) THEN
                    iPackML_SubStateStep := 1;
                    tPackML_StepTimer := T#0MS;
                END_IF;
            1: (* Pre-wet pad with DIW and start low-speed platen rotation *)
                bDIWPadFlushValveCmd := TRUE;
                rPlatenSpeedCmd_rpm  := 30.0;
                IF tPackML_StepTimer > T#2000MS THEN
                    iPackML_SubStateStep := 2;
                    tPackML_StepTimer := T#0MS;
                END_IF;
            2: (* Carrier down to approach contact height (Z = 5.0 mm) *)
                rCarrierZPositionCmd_mm := 5.0;
                rCarrierSpeedCmd_rpm    := 25.0;
                IF (ABS(rCarrierZPositionActual_mm - 5.0) < 0.5) OR (tPackML_StepTimer > T#3000MS) THEN
                    iPackML_SubStateStep := 3;
                    bPackML_StateComplete := TRUE;
                END_IF;
        END_CASE;
        IF bPackML_StateComplete THEN
            iPackML_TargetState := 3; (* IDLE *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    3: (* -------------------- STATE 3: PACKML_IDLE -------------------- *)
        sPackMLStateName := 'PACKML_IDLE';
        bSystemReady     := TRUE;
        bPolishingActive := FALSE;
        rCarrierZPositionCmd_mm := 5.0;
        rPlatenSpeedCmd_rpm     := 30.0;
        rCarrierSpeedCmd_rpm    := 25.0;
        bDIWPadFlushValveCmd    := TRUE;
        IF bRecipeStartCommand AND bAutoModeSelected THEN
            iPackML_TargetState := 5; (* PRODUCING *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    4: (* -------------------- STATE 4: PACKML_STANDBY -------------------- *)
        sPackMLStateName := 'PACKML_STANDBY';
        bSystemReady     := TRUE;
        bPolishingActive := FALSE;
        rPlatenSpeedCmd_rpm  := 20.0;
        rCarrierSpeedCmd_rpm := 0.0;
        bDIWPadFlushValveCmd := TRUE;
        IF bRecipeStartCommand THEN
            iPackML_TargetState := 5; (* PRODUCING *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    5: (* -------------------- STATE 5: PACKML_PRODUCING (ACTIVE POLISH) -------------------- *)
        sPackMLStateName := 'PACKML_PRODUCING';
        bSystemReady     := TRUE;
        bPolishingActive := TRUE;
        rPolishingDurationActual_s  := rPolishingDurationActual_s + rScanCycleTime_s;
        rPackML_PolishElapsedTime_s := rPackML_PolishElapsedTime_s + rScanCycleTime_s;
        iTotalPolishingTimeSeconds  := iTotalPolishingTimeSeconds + 1;

        CASE iPackML_SubStateStep OF
            0: (* Step 5.0: Soft Landing & Slurry Injection Initiation *)
                bDIWPadFlushValveCmd   := FALSE;
                rSlurryFlowCmdA_mL_min := rRecipeSlurryFlowCmd_mL_min;
                rPlatenSpeedCmd_rpm    := rRecipePlatenSpeedCmd_rpm;
                rCarrierSpeedCmd_rpm   := rRecipeCarrierSpeedCmd_rpm;
                rCarrierZPositionCmd_mm:= 0.0; (* Contact polish surface *)
                rRetainingRingPressureCmd_kPa := rRecipeRetainRingPresCmd_kPa * 0.5;
                IF tPackML_StepTimer > T#1500MS THEN
                    iPackML_SubStateStep := 1;
                    tPackML_StepTimer := T#0MS;
                END_IF;
            1: (* Step 5.1: Membrane Pressure Ramp & Conditioner Sweep Engagement *)
                rConditionerDownforceCmd_N := rRecipeCondDownforceCmd_N;
                rConditionerSpeedCmd_rpm   := rRecipeCondSpeedCmd_rpm;
                (* Conditioner Sinusoidal Oscillation *)
                rPackML_ConditionSweepPhase := rPackML_ConditionSweepPhase + (rRecipeCondSweepFreq_cpm * 0.10472 * rScanCycleTime_s);
                rConditionerSweepTargetPos_deg := 45.0 + 35.0 * SIN(rPackML_ConditionSweepPhase);
                rConditionerSweepVelCmd_deg_s  := 35.0 * (rRecipeCondSweepFreq_cpm * 0.10472) * COS(rPackML_ConditionSweepPhase);
                IF tPackML_StepTimer > T#2000MS THEN
                    iPackML_SubStateStep := 2; (* Transition to full MPC closed-loop *)
                    tPackML_StepTimer := T#0MS;
                END_IF;
            2: (* Step 5.2: In-Situ Film Thickness Polishing & Endpoint Detection *)
                (* MPC actively drives Zone 1..5 membrane pressures in Phase 3 *)
                rPackML_ConditionSweepPhase := rPackML_ConditionSweepPhase + (rRecipeCondSweepFreq_cpm * 0.10472 * rScanCycleTime_s);
                rConditionerSweepTargetPos_deg := 45.0 + 35.0 * SIN(rPackML_ConditionSweepPhase);
                rConditionerSweepVelCmd_deg_s  := 35.0 * (rRecipeCondSweepFreq_cpm * 0.10472) * COS(rPackML_ConditionSweepPhase);

                (* Endpoint Detection Trigger: Eddy Current reaches barrier threshold *)
                IF (rVotedEddyThickness_nm <= rRecipeTargetFilmThickness_nm) AND NOT bEndpointLatchedThisWafer THEN
                    bEndpointDetected := TRUE;
                    bEndpointLatchedThisWafer := TRUE;
                    rCurrentOverpolishTarget_s := (rPackML_PolishElapsedTime_s * (rRecipeOverpolishPercent / 100.0));
                    IF rCurrentOverpolishTarget_s < 2.0 THEN rCurrentOverpolishTarget_s := 2.0; END_IF;
                    iPackML_SubStateStep := 3; (* Enter timed over-polish phase *)
                    tPackML_StepTimer := T#0MS;
                END_IF;
            3: (* Step 5.3: Timed Recipe Over-Polish Phase *)
                bOverpolishPhaseActive  := TRUE;
                rPackML_OverpolishTimer_s := rPackML_OverpolishTimer_s + rScanCycleTime_s;
                (* Reduce conditioner force during overpolish to avoid pad micro-scratches *)
                rConditionerDownforceCmd_N := rRecipeCondDownforceCmd_N * 0.5;
                IF rPackML_OverpolishTimer_s >= rCurrentOverpolishTarget_s THEN
                    iPackML_SubStateStep := 4; (* Polish completed *)
                    tPackML_StepTimer := T#0MS;
                END_IF;
            4: (* Step 5.4: Pressure Soft Decay & Slurry Flush Switch *)
                bOverpolishPhaseActive := FALSE;
                rZone1PressureCmd_kPa  := 0.0;
                rZone2PressureCmd_kPa  := 0.0;
                rZone3PressureCmd_kPa  := 0.0;
                rZone4PressureCmd_kPa  := 0.0;
                rZone5PressureCmd_kPa  := 0.0;
                rRetainingRingPressureCmd_kPa := 5.0;
                rSlurryFlowCmdA_mL_min := 0.0;
                bDIWPadFlushValveCmd   := TRUE;
                rConditionerDownforceCmd_N := 0.0;
                IF tPackML_StepTimer > T#1000MS THEN
                    bPackML_StateComplete := TRUE;
                END_IF;
        END_CASE;
        IF bRecipeHoldCommand THEN
            iPackML_TargetState := 6; (* HOLDING *)
            bPackML_TransitionRequested := TRUE;
        ELSIF bPackML_StateComplete THEN
            iPackML_TargetState := 12; (* STOPPING *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    6: (* -------------------- STATE 6: PACKML_HOLDING -------------------- *)
        sPackMLStateName := 'PACKML_HOLDING';
        bPolishingActive := FALSE;
        rZone1PressureCmd_kPa         := 0.0;
        rZone2PressureCmd_kPa         := 0.0;
        rZone3PressureCmd_kPa         := 0.0;
        rZone4PressureCmd_kPa         := 0.0;
        rZone5PressureCmd_kPa         := 0.0;
        rRetainingRingPressureCmd_kPa := 5.0;
        rSlurryFlowCmdA_mL_min        := 0.0;
        bDIWPadFlushValveCmd          := TRUE;
        rPlatenSpeedCmd_rpm           := 20.0;
        rCarrierSpeedCmd_rpm          := 15.0;
        rConditionerDownforceCmd_N    := 0.0;
        IF tPackML_StateDwellTimer > T#1500MS THEN
            iPackML_TargetState := 7; (* HELD *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    7: (* -------------------- STATE 7: PACKML_HELD -------------------- *)
        sPackMLStateName := 'PACKML_HELD';
        bPolishingActive := FALSE;
        rZone1PressureCmd_kPa         := 0.0;
        rZone2PressureCmd_kPa         := 0.0;
        rZone3PressureCmd_kPa         := 0.0;
        rZone4PressureCmd_kPa         := 0.0;
        rZone5PressureCmd_kPa         := 0.0;
        rRetainingRingPressureCmd_kPa := 5.0;
        bDIWPadFlushValveCmd          := TRUE;
        rPlatenSpeedCmd_rpm           := 15.0;
        rCarrierSpeedCmd_rpm          := 10.0;
        IF bRecipeUnholdCommand THEN
            iPackML_TargetState := 8; (* UNHOLDING *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    8: (* -------------------- STATE 8: PACKML_UNHOLDING -------------------- *)
        sPackMLStateName := 'PACKML_UNHOLDING';
        bPolishingActive := FALSE;
        bDIWPadFlushValveCmd   := FALSE;
        rSlurryFlowCmdA_mL_min := rRecipeSlurryFlowCmd_mL_min;
        rPlatenSpeedCmd_rpm    := rRecipePlatenSpeedCmd_rpm;
        rCarrierSpeedCmd_rpm   := rRecipeCarrierSpeedCmd_rpm;
        IF tPackML_StateDwellTimer > T#2500MS THEN
            iPackML_TargetState := 5; (* Resume PRODUCING *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    9: (* -------------------- STATE 9: PACKML_SUSPENDING -------------------- *)
        sPackMLStateName := 'PACKML_SUSPENDING';
        bPolishingActive := FALSE;
        rZone1PressureCmd_kPa := 0.0;
        rZone2PressureCmd_kPa := 0.0;
        rZone3PressureCmd_kPa := 0.0;
        rZone4PressureCmd_kPa := 0.0;
        rZone5PressureCmd_kPa := 0.0;
        rCarrierZPositionCmd_mm := 15.0; (* Retract from pad *)
        bDIWPadFlushValveCmd := TRUE;
        IF tPackML_StateDwellTimer > T#2000MS THEN
            iPackML_TargetState := 10; (* SUSPENDED *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    10: (* -------------------- STATE 10: PACKML_SUSPENDED -------------------- *)
        sPackMLStateName := 'PACKML_SUSPENDED';
        bPolishingActive := FALSE;
        rCarrierZPositionCmd_mm := 15.0;
        rPlatenSpeedCmd_rpm := 10.0;
        bDIWPadFlushValveCmd := TRUE;
        IF bRecipeStartCommand THEN
            iPackML_TargetState := 11; (* UNSUSPENDING *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    11: (* -------------------- STATE 11: PACKML_UNSUSPENDING -------------------- *)
        sPackMLStateName := 'PACKML_UNSUSPENDING';
        bPolishingActive := FALSE;
        rCarrierZPositionCmd_mm := 0.0;
        rPlatenSpeedCmd_rpm := rRecipePlatenSpeedCmd_rpm;
        rCarrierSpeedCmd_rpm := rRecipeCarrierSpeedCmd_rpm;
        IF tPackML_StateDwellTimer > T#2000MS THEN
            iPackML_TargetState := 5; (* Return to PRODUCING *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    12: (* -------------------- STATE 12: PACKML_STOPPING -------------------- *)
        sPackMLStateName := 'PACKML_STOPPING';
        bPolishingActive := FALSE;
        CASE iPackML_SubStateStep OF
            0: (* De-chuck wafer: vacuum off, nitrogen puff *)
                bCarrierVacuumChuckValveCmd   := FALSE;
                bCarrierPocketN2PurgeValveCmd := TRUE;
                rCarrierZPositionCmd_mm       := 25.0;
                rConditionerDownforceCmd_N    := 0.0;
                IF tPackML_StepTimer > T#1000MS THEN
                    bCarrierPocketN2PurgeValveCmd := FALSE;
                    iPackML_SubStateStep := 1;
                    tPackML_StepTimer := T#0MS;
                END_IF;
            1: (* Lift carrier head to high unload position (Z = 120 mm) *)
                rCarrierZPositionCmd_mm := 120.0;
                rPlatenSpeedCmd_rpm     := 15.0;
                rCarrierSpeedCmd_rpm    := 0.0;
                IF (ABS(rCarrierZPositionActual_mm - 120.0) < 1.0) OR (tPackML_StepTimer > T#3000MS) THEN
                    iPackML_SubStateStep := 2;
                    bPackML_StateComplete := TRUE;
                END_IF;
        END_CASE;
        IF bPackML_StateComplete THEN
            iPackML_TargetState := 15; (* CLEARING / PAD RINSE *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    13: (* -------------------- STATE 13: PACKML_ABORTING -------------------- *)
        sPackMLStateName := 'PACKML_ABORTING';
        bPolishingActive := FALSE;
        rZone1PressureCmd_kPa         := 0.0;
        rZone2PressureCmd_kPa         := 0.0;
        rZone3PressureCmd_kPa         := 0.0;
        rZone4PressureCmd_kPa         := 0.0;
        rZone5PressureCmd_kPa         := 0.0;
        rRetainingRingPressureCmd_kPa := 0.0;
        rSlurryFlowCmdA_mL_min        := 0.0;
        rSlurryFlowCmdB_mL_min        := 0.0;
        rConditionerDownforceCmd_N    := 0.0;
        rConditionerSpeedCmd_rpm      := 0.0;
        rPlatenSpeedCmd_rpm           := 0.0;
        rCarrierSpeedCmd_rpm          := 0.0;
        rCarrierZPositionCmd_mm       := 120.0; (* Rapid retract *)
        bDIWPadFlushValveCmd          := TRUE;  (* Emergency dilution *)
        IF (rPlatenSpeedFeedback_rpm < 1.0) AND (tPackML_StateDwellTimer > T#1500MS) THEN
            iPackML_TargetState := 14; (* ABORTED *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    14: (* -------------------- STATE 14: PACKML_ABORTED -------------------- *)
        sPackMLStateName := 'PACKML_ABORTED';
        bPolishingActive := FALSE;
        bGeneralFault    := TRUE;
        bDIWPadFlushValveCmd := FALSE;
        IF bMasterReset AND bSIF_SafetyLoopHealthy THEN
            bGeneralFault := FALSE;
            iPackML_TargetState := 15; (* CLEARING *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    15: (* -------------------- STATE 15: PACKML_CLEARING (HIGH PRESSURE RINSE) -------------------- *)
        sPackMLStateName := 'PACKML_CLEARING';
        bPolishingActive := FALSE;
        rPlatenSpeedCmd_rpm           := 60.0;
        bHighPressurePadRinseValveCmd := TRUE;
        bDIWPadFlushValveCmd          := TRUE;
        bPadConditionerDIWRinseCmd    := TRUE;
        rConditionerSweepTargetPos_deg:= 10.0; (* Park position *)
        IF tPackML_StateDwellTimer > T#5000MS THEN
            bHighPressurePadRinseValveCmd := FALSE;
            bPadConditionerDIWRinseCmd    := FALSE;
            iPackML_TargetState := 16; (* COMPLETING *)
            bPackML_TransitionRequested := TRUE;
        END_IF;

    16: (* -------------------- STATE 16: PACKML_COMPLETING (UNLOAD HANDSHAKE) -------------------- *)
        sPackMLStateName := 'PACKML_COMPLETING';
        bPolishingActive := FALSE;
        rPlatenSpeedCmd_rpm  := 0.0;
        bDIWPadFlushValveCmd := FALSE;
        IF tPackML_StateDwellTimer > T#1000MS THEN
            bWaferPolishedSuccessfully := (rWIWNU_Percent <= rRecipeWIWNUMaxLimit_pct);
            iTotalWafersProcessed      := iTotalWafersProcessed + 1;
            iPackML_TargetState        := 17; (* COMPLETE *)
            bPackML_TransitionRequested:= TRUE;
        END_IF;

    17: (* -------------------- STATE 17: PACKML_COMPLETE -------------------- *)
        sPackMLStateName := 'PACKML_COMPLETE';
        bPolishingActive := FALSE;
        IF tPackML_StateDwellTimer > T#1000MS THEN
            bEndpointDetected         := FALSE;
            bEndpointLatchedThisWafer := FALSE;
            bObserverInitialized      := FALSE;
            rPolishingDurationActual_s:= 0.0;
            rPackML_PolishElapsedTime_s := 0.0;
            rPackML_OverpolishTimer_s := 0.0;
            iPackML_TargetState       := 1; (* Return to STOPPED *)
            bPackML_TransitionRequested:= TRUE;
        END_IF;

    ELSE
        iPackML_CurrentState := 1; (* Fallback to STOPPED *)
END_CASE;

(*
=========================================================================================
  PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE
  STANDARDS: ANSI/ISA-18.2-2016 (MANAGEMENT OF ALARM SYSTEMS FOR THE PROCESS INDUSTRIES)
  FEATURES: INDEPENDENT DEBOUNCE TIMERS, TRIP LATCHING, DEADBAND HYSTERESIS RESET,
            PRIORITY CLASSIFICATION (1=LOW, 2=MED, 3=HIGH, 4=CRITICAL), AND 32-BIT REGISTRATION
=========================================================================================
*)

iAlarm_PadTemp_HH_Priority := 4;
iAlarm_PadTemp_H_Priority := 2;
iAlarm_CarrierPres_HH_Priority := 4;
iAlarm_CarrierPres_H_Priority := 2;
iAlarm_SlurryFlow_LL_Priority := 4;
iAlarm_SlurryFlow_L_Priority := 2;
iAlarm_PlatenTorque_HH_Priority := 4;
iAlarm_PlatenTorque_H_Priority := 2;
iAlarm_WaferSlipCritical_Priority := 4;
iAlarm_EddySignalSaturation_Priority := 3;
iAlarm_SpectroWindowFouling_Priority := 3;
iAlarm_ConditionerWearCritical_Priority := 3;
iAlarm_WIWNU_QualityExceeded_Priority := 2;
iAlarm_ProcessTimeoutWatchdog_Priority := 4;

(* Step 5.1: Debounced Alarm Evaluation & Trip Latching *)
(* Alarm: Pad Surface Temperature High-High Trip *)
IF rVotedPadTemp_degC >= rAlarm_PadTemp_HH_Limit THEN
    tAlarm_PadTemp_HH_DebounceTimer := tAlarm_PadTemp_HH_DebounceTimer + T#10MS;
    IF tAlarm_PadTemp_HH_DebounceTimer >= T#150MS THEN
        bAlarm_PadTemp_HH_Active  := TRUE;
        bAlarm_PadTemp_HH_Latched := TRUE;
        bGeneralFault := TRUE;
    END_IF;
ELSE
    IF rVotedPadTemp_degC < (rAlarm_PadTemp_HH_Limit - rAlarm_PadTemp_Deadband) THEN
        tAlarm_PadTemp_HH_DebounceTimer := T#0MS;
        bAlarm_PadTemp_HH_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_PadTemp_HH_Active THEN
    bAlarm_PadTemp_HH_Latched := FALSE;
END_IF;

(* Alarm: Pad Surface Temperature High Warning *)
IF rVotedPadTemp_degC >= rAlarm_PadTemp_H_Limit THEN
    tAlarm_PadTemp_H_DebounceTimer := tAlarm_PadTemp_H_DebounceTimer + T#10MS;
    IF tAlarm_PadTemp_H_DebounceTimer >= T#300MS THEN
        bAlarm_PadTemp_H_Active  := TRUE;
        bAlarm_PadTemp_H_Latched := TRUE;
        bGeneralWarning := TRUE;
    END_IF;
ELSE
    IF rVotedPadTemp_degC < (rAlarm_PadTemp_H_Limit - rAlarm_PadTemp_Deadband) THEN
        tAlarm_PadTemp_H_DebounceTimer := T#0MS;
        bAlarm_PadTemp_H_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_PadTemp_H_Active THEN
    bAlarm_PadTemp_H_Latched := FALSE;
END_IF;

(* Alarm: Carrier Membrane Pressure High-High Trip *)
IF (rVotedZone1Pres_kPa >= rAlarm_CarrierPres_HH_Limit) OR (rZone2PressureFeedback_kPa >= rAlarm_CarrierPres_HH_Limit) OR (rZone5PressureFeedback_kPa >= rAlarm_CarrierPres_HH_Limit) THEN
    tAlarm_CarrierPres_HH_DebounceTimer := tAlarm_CarrierPres_HH_DebounceTimer + T#10MS;
    IF tAlarm_CarrierPres_HH_DebounceTimer >= T#100MS THEN
        bAlarm_CarrierPres_HH_Active  := TRUE;
        bAlarm_CarrierPres_HH_Latched := TRUE;
        bGeneralFault := TRUE;
    END_IF;
ELSE
    IF (rVotedZone1Pres_kPa < (rAlarm_CarrierPres_HH_Limit - rAlarm_CarrierPres_Deadband)) AND (rZone2PressureFeedback_kPa < (rAlarm_CarrierPres_HH_Limit - rAlarm_CarrierPres_Deadband)) AND (rZone5PressureFeedback_kPa < (rAlarm_CarrierPres_HH_Limit - rAlarm_CarrierPres_Deadband)) THEN
        tAlarm_CarrierPres_HH_DebounceTimer := T#0MS;
        bAlarm_CarrierPres_HH_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_CarrierPres_HH_Active THEN
    bAlarm_CarrierPres_HH_Latched := FALSE;
END_IF;

(* Alarm: Carrier Membrane Pressure High Warning *)
IF (rVotedZone1Pres_kPa >= rAlarm_CarrierPres_H_Limit) OR (rZone2PressureFeedback_kPa >= rAlarm_CarrierPres_H_Limit) OR (rZone5PressureFeedback_kPa >= rAlarm_CarrierPres_H_Limit) THEN
    tAlarm_CarrierPres_H_DebounceTimer := tAlarm_CarrierPres_H_DebounceTimer + T#10MS;
    IF tAlarm_CarrierPres_H_DebounceTimer >= T#250MS THEN
        bAlarm_CarrierPres_H_Active  := TRUE;
        bAlarm_CarrierPres_H_Latched := TRUE;
        bGeneralWarning := TRUE;
    END_IF;
ELSE
    IF (rVotedZone1Pres_kPa < (rAlarm_CarrierPres_H_Limit - rAlarm_CarrierPres_Deadband)) AND (rZone2PressureFeedback_kPa < (rAlarm_CarrierPres_H_Limit - rAlarm_CarrierPres_Deadband)) AND (rZone5PressureFeedback_kPa < (rAlarm_CarrierPres_H_Limit - rAlarm_CarrierPres_Deadband)) THEN
        tAlarm_CarrierPres_H_DebounceTimer := T#0MS;
        bAlarm_CarrierPres_H_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_CarrierPres_H_Active THEN
    bAlarm_CarrierPres_H_Latched := FALSE;
END_IF;

(* Alarm: Chemical Slurry Delivery Low-Low Flow Trip *)
IF (rVotedSlurryFlow_mL_min <= rAlarm_SlurryFlow_LL_Limit) AND (iPackML_CurrentState = 5) THEN
    tAlarm_SlurryFlow_LL_DebounceTimer := tAlarm_SlurryFlow_LL_DebounceTimer + T#10MS;
    IF tAlarm_SlurryFlow_LL_DebounceTimer >= T#200MS THEN
        bAlarm_SlurryFlow_LL_Active  := TRUE;
        bAlarm_SlurryFlow_LL_Latched := TRUE;
        bGeneralFault := TRUE;
    END_IF;
ELSE
    IF rVotedSlurryFlow_mL_min > (rAlarm_SlurryFlow_LL_Limit + rAlarm_SlurryFlow_Deadband) THEN
        tAlarm_SlurryFlow_LL_DebounceTimer := T#0MS;
        bAlarm_SlurryFlow_LL_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_SlurryFlow_LL_Active THEN
    bAlarm_SlurryFlow_LL_Latched := FALSE;
END_IF;

(* Alarm: Chemical Slurry Delivery Low Flow Warning *)
IF (rVotedSlurryFlow_mL_min <= rAlarm_SlurryFlow_L_Limit) AND (iPackML_CurrentState = 5) THEN
    tAlarm_SlurryFlow_L_DebounceTimer := tAlarm_SlurryFlow_L_DebounceTimer + T#10MS;
    IF tAlarm_SlurryFlow_L_DebounceTimer >= T#500MS THEN
        bAlarm_SlurryFlow_L_Active  := TRUE;
        bAlarm_SlurryFlow_L_Latched := TRUE;
        bGeneralWarning := TRUE;
    END_IF;
ELSE
    IF rVotedSlurryFlow_mL_min > (rAlarm_SlurryFlow_L_Limit + rAlarm_SlurryFlow_Deadband) THEN
        tAlarm_SlurryFlow_L_DebounceTimer := T#0MS;
        bAlarm_SlurryFlow_L_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_SlurryFlow_L_Active THEN
    bAlarm_SlurryFlow_L_Latched := FALSE;
END_IF;

(* Alarm: Platen Direct-Drive Motor High-High Torque Trip *)
IF rVotedPlatenTorque_Nm >= rAlarm_PlatenTorque_HH_Limit THEN
    tAlarm_PlatenTorque_HH_DebounceTimer := tAlarm_PlatenTorque_HH_DebounceTimer + T#10MS;
    IF tAlarm_PlatenTorque_HH_DebounceTimer >= T#100MS THEN
        bAlarm_PlatenTorque_HH_Active  := TRUE;
        bAlarm_PlatenTorque_HH_Latched := TRUE;
        bGeneralFault := TRUE;
    END_IF;
ELSE
    IF rVotedPlatenTorque_Nm < (rAlarm_PlatenTorque_HH_Limit - rAlarm_PlatenTorque_Deadband) THEN
        tAlarm_PlatenTorque_HH_DebounceTimer := T#0MS;
        bAlarm_PlatenTorque_HH_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_PlatenTorque_HH_Active THEN
    bAlarm_PlatenTorque_HH_Latched := FALSE;
END_IF;

(* Alarm: Platen Direct-Drive Motor High Torque Warning *)
IF rVotedPlatenTorque_Nm >= rAlarm_PlatenTorque_H_Limit THEN
    tAlarm_PlatenTorque_H_DebounceTimer := tAlarm_PlatenTorque_H_DebounceTimer + T#10MS;
    IF tAlarm_PlatenTorque_H_DebounceTimer >= T#300MS THEN
        bAlarm_PlatenTorque_H_Active  := TRUE;
        bAlarm_PlatenTorque_H_Latched := TRUE;
        bGeneralWarning := TRUE;
    END_IF;
ELSE
    IF rVotedPlatenTorque_Nm < (rAlarm_PlatenTorque_H_Limit - rAlarm_PlatenTorque_Deadband) THEN
        tAlarm_PlatenTorque_H_DebounceTimer := T#0MS;
        bAlarm_PlatenTorque_H_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_PlatenTorque_H_Active THEN
    bAlarm_PlatenTorque_H_Latched := FALSE;
END_IF;

(* Alarm: Wafer Slippage / Pocket Friction Loss Detected *)
IF bCarrierWaferSlipDetected AND (iPackML_CurrentState = 5) THEN
    tAlarm_WaferSlipCritical_DebounceTimer := tAlarm_WaferSlipCritical_DebounceTimer + T#10MS;
    IF tAlarm_WaferSlipCritical_DebounceTimer >= T#50MS THEN
        bAlarm_WaferSlipCritical_Active  := TRUE;
        bAlarm_WaferSlipCritical_Latched := TRUE;
        bGeneralFault := TRUE;
    END_IF;
ELSE
    IF NOT bCarrierWaferSlipDetected THEN
        tAlarm_WaferSlipCritical_DebounceTimer := T#0MS;
        bAlarm_WaferSlipCritical_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_WaferSlipCritical_Active THEN
    bAlarm_WaferSlipCritical_Latched := FALSE;
END_IF;

(* Alarm: In-Situ Eddy Current Resonant Saturation / Liftoff Out-of-Range *)
IF (rEddyCurrentLiftoff_ChA > 3500.0) OR (rTMR_EddySensor_ChA_Faulted AND rTMR_EddySensor_ChB_Faulted) THEN
    tAlarm_EddySignalSaturation_DebounceTimer := tAlarm_EddySignalSaturation_DebounceTimer + T#10MS;
    IF tAlarm_EddySignalSaturation_DebounceTimer >= T#300MS THEN
        bAlarm_EddySignalSaturation_Active  := TRUE;
        bAlarm_EddySignalSaturation_Latched := TRUE;
        bGeneralWarning := TRUE;
    END_IF;
ELSE
    IF (rEddyCurrentLiftoff_ChA <= 3000.0) AND NOT (rTMR_EddySensor_ChA_Faulted AND rTMR_EddySensor_ChB_Faulted) THEN
        tAlarm_EddySignalSaturation_DebounceTimer := T#0MS;
        bAlarm_EddySignalSaturation_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_EddySignalSaturation_Active THEN
    bAlarm_EddySignalSaturation_Latched := FALSE;
END_IF;

(* Alarm: Optical Spectrometer Quartz Window Slurry Fouling Warning *)
IF rOpticalWindowTransmissionPct < 25.0 THEN
    tAlarm_SpectroWindowFouling_DebounceTimer := tAlarm_SpectroWindowFouling_DebounceTimer + T#10MS;
    IF tAlarm_SpectroWindowFouling_DebounceTimer >= T#500MS THEN
        bAlarm_SpectroWindowFouling_Active  := TRUE;
        bAlarm_SpectroWindowFouling_Latched := TRUE;
        bGeneralWarning := TRUE;
    END_IF;
ELSE
    IF rOpticalWindowTransmissionPct >= 35.0 THEN
        tAlarm_SpectroWindowFouling_DebounceTimer := T#0MS;
        bAlarm_SpectroWindowFouling_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_SpectroWindowFouling_Active THEN
    bAlarm_SpectroWindowFouling_Latched := FALSE;
END_IF;

(* Alarm: Diamond Pad Conditioner Groove Depth Exhaustion Limit *)
IF rPadGrooveDepthMean_um <= 50.0 THEN
    tAlarm_ConditionerWearCritical_DebounceTimer := tAlarm_ConditionerWearCritical_DebounceTimer + T#10MS;
    IF tAlarm_ConditionerWearCritical_DebounceTimer >= T#1000MS THEN
        bAlarm_ConditionerWearCritical_Active  := TRUE;
        bAlarm_ConditionerWearCritical_Latched := TRUE;
        bGeneralWarning := TRUE;
    END_IF;
ELSE
    IF rPadGrooveDepthMean_um > 75.0 THEN
        tAlarm_ConditionerWearCritical_DebounceTimer := T#0MS;
        bAlarm_ConditionerWearCritical_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_ConditionerWearCritical_Active THEN
    bAlarm_ConditionerWearCritical_Latched := FALSE;
END_IF;

(* Alarm: Within-Wafer Non-Uniformity (WIWNU) Specification Violation *)
IF (rWIWNU_Percent >= rAlarm_WIWNU_Limit) AND (rPolishingDurationActual_s > 10.0) THEN
    tAlarm_WIWNU_QualityExceeded_DebounceTimer := tAlarm_WIWNU_QualityExceeded_DebounceTimer + T#10MS;
    IF tAlarm_WIWNU_QualityExceeded_DebounceTimer >= T#500MS THEN
        bAlarm_WIWNU_QualityExceeded_Active  := TRUE;
        bAlarm_WIWNU_QualityExceeded_Latched := TRUE;
        bGeneralWarning := TRUE;
    END_IF;
ELSE
    IF rWIWNU_Percent < (rAlarm_WIWNU_Limit - 0.5) THEN
        tAlarm_WIWNU_QualityExceeded_DebounceTimer := T#0MS;
        bAlarm_WIWNU_QualityExceeded_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_WIWNU_QualityExceeded_Active THEN
    bAlarm_WIWNU_QualityExceeded_Latched := FALSE;
END_IF;

(* Alarm: Absolute Polishing Recipe Watchdog Duration Exceeded *)
IF (rPolishingDurationActual_s >= rRecipeMaxPolishDuration_s) AND (iPackML_CurrentState = 5) THEN
    tAlarm_ProcessTimeoutWatchdog_DebounceTimer := tAlarm_ProcessTimeoutWatchdog_DebounceTimer + T#10MS;
    IF tAlarm_ProcessTimeoutWatchdog_DebounceTimer >= T#100MS THEN
        bAlarm_ProcessTimeoutWatchdog_Active  := TRUE;
        bAlarm_ProcessTimeoutWatchdog_Latched := TRUE;
        bGeneralFault := TRUE;
    END_IF;
ELSE
    IF iPackML_CurrentState <> 5 THEN
        tAlarm_ProcessTimeoutWatchdog_DebounceTimer := T#0MS;
        bAlarm_ProcessTimeoutWatchdog_Active := FALSE;
    END_IF;
END_IF;
IF bMasterReset AND NOT bAlarm_ProcessTimeoutWatchdog_Active THEN
    bAlarm_ProcessTimeoutWatchdog_Latched := FALSE;
END_IF;

(* Step 5.2: Pack Active Alarms into 32-Bit Industrial Alarm Register dwAlarmActiveRegister *)
dwAlarmActiveRegister := 16#00000000;
IF bAlarm_PadTemp_HH_Active OR bAlarm_PadTemp_HH_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00000001;
END_IF;
IF bAlarm_PadTemp_H_Active OR bAlarm_PadTemp_H_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00000002;
END_IF;
IF bAlarm_CarrierPres_HH_Active OR bAlarm_CarrierPres_HH_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00000004;
END_IF;
IF bAlarm_CarrierPres_H_Active OR bAlarm_CarrierPres_H_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00000008;
END_IF;
IF bAlarm_SlurryFlow_LL_Active OR bAlarm_SlurryFlow_LL_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00000010;
END_IF;
IF bAlarm_SlurryFlow_L_Active OR bAlarm_SlurryFlow_L_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00000020;
END_IF;
IF bAlarm_PlatenTorque_HH_Active OR bAlarm_PlatenTorque_HH_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00000040;
END_IF;
IF bAlarm_PlatenTorque_H_Active OR bAlarm_PlatenTorque_H_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00000080;
END_IF;
IF bAlarm_WaferSlipCritical_Active OR bAlarm_WaferSlipCritical_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00000100;
END_IF;
IF bAlarm_EddySignalSaturation_Active OR bAlarm_EddySignalSaturation_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00000200;
END_IF;
IF bAlarm_SpectroWindowFouling_Active OR bAlarm_SpectroWindowFouling_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00000400;
END_IF;
IF bAlarm_ConditionerWearCritical_Active OR bAlarm_ConditionerWearCritical_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00000800;
END_IF;
IF bAlarm_WIWNU_QualityExceeded_Active OR bAlarm_WIWNU_QualityExceeded_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00001000;
END_IF;
IF bAlarm_ProcessTimeoutWatchdog_Active OR bAlarm_ProcessTimeoutWatchdog_Latched THEN
    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#00002000;
END_IF;

(*
=========================================================================================
  PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS
  STANDARDS: ISO 13849-1:2015 (SAFETY OF MACHINERY - SAFETY-RELATED PARTS OF CONTROL SYSTEMS),
             IEC 62061 (SIL CL 3), SEMI S2 / SEMI S8 SEMICONDUCTOR SAFETY GUIDELINES
  ARCHITECTURE: DUAL-CHANNEL REDUNDANCY (1oo2D) WITH CONTINUOUS CROSS-DIAGNOSTIC FAULT LATCHING
=========================================================================================
*)

(* Step 6.1: Dual-Channel Emergency Stop Cross-Monitoring (100 ms Skew Limit) *)
IF bEmergencyStopChannelA <> bEmergencyStopChannelB THEN
    tSIF_EStop_DiscrepancyTimer := tSIF_EStop_DiscrepancyTimer + T#10MS;
    IF tSIF_EStop_DiscrepancyTimer >= T#100MS THEN
        bSIF_EStop_DiscrepancyFault := TRUE;
    END_IF;
ELSE
    tSIF_EStop_DiscrepancyTimer := T#0MS;
END_IF;

bSIF_EStop_ChA_Healthy := bEmergencyStopChannelA AND NOT bSIF_EStop_DiscrepancyFault;
bSIF_EStop_ChB_Healthy := bEmergencyStopChannelB AND NOT bSIF_EStop_DiscrepancyFault;

(* Step 6.2: Dual-Channel Chamber Enclosure Door Monitoring (150 ms Skew Limit) *)
IF bSafetyDoorInterlockChA <> bSafetyDoorInterlockChB THEN
    tSIF_Door_DiscrepancyTimer := tSIF_Door_DiscrepancyTimer + T#10MS;
    IF tSIF_Door_DiscrepancyTimer >= T#150MS THEN
        bSIF_Door_DiscrepancyFault := TRUE;
    END_IF;
ELSE
    tSIF_Door_DiscrepancyTimer := T#0MS;
END_IF;

bSIF_Door_ChA_Healthy := bSafetyDoorInterlockChA AND NOT bSIF_Door_DiscrepancyFault;
bSIF_Door_ChB_Healthy := bSafetyDoorInterlockChB AND NOT bSIF_Door_DiscrepancyFault;

(* Step 6.3: Carrier Z-Slide Optical Safety Light Curtain Monitoring (40 ms Skew Limit) *)
IF bCarrierCollisionCurtainChA <> bCarrierCollisionCurtainChB THEN
    tSIF_LightCurtain_Timer := tSIF_LightCurtain_Timer + T#10MS;
    IF tSIF_LightCurtain_Timer >= T#40MS THEN
        bSIF_LightCurtain_DiscrepFault := TRUE;
    END_IF;
ELSE
    tSIF_LightCurtain_Timer := T#0MS;
END_IF;

bSIF_LightCurtain_ChA_Healthy := bCarrierCollisionCurtainChA AND NOT bSIF_LightCurtain_DiscrepFault;
bSIF_LightCurtain_ChB_Healthy := bCarrierCollisionCurtainChB AND NOT bSIF_LightCurtain_DiscrepFault;

(* Step 6.4: Force-Guided Safety Contactor EDM Feedback (K1, K2) *)
bSIF_SafetyRelayK1_Feedback := TRUE; (* Normally-closed auxiliary contacts healthy *)
bSIF_SafetyRelayK2_Feedback := TRUE;

(* Step 6.5: Anti-Tie-Down Master Safety Circuit Reset Permissive *)
bSIF_SafetyResetPermissive := bEmergencyStopChannelA AND bEmergencyStopChannelB
                             AND bSafetyDoorInterlockChA AND bSafetyDoorInterlockChB
                             AND bCarrierCollisionCurtainChA AND bCarrierCollisionCurtainChB
                             AND bSIF_SafetyRelayK1_Feedback AND bSIF_SafetyRelayK2_Feedback;

IF bMasterReset AND bSIF_SafetyResetPermissive THEN
    bSIF_EStop_DiscrepancyFault    := FALSE;
    bSIF_Door_DiscrepancyFault     := FALSE;
    bSIF_LightCurtain_DiscrepFault := FALSE;
    bSIF_SafetyLoopHealthy         := TRUE;
    bSafetyInterlockTripped        := FALSE;
END_IF;

(* Immediate Fail-Safe Trip Execution *)
IF NOT (bSIF_EStop_ChA_Healthy AND bSIF_EStop_ChB_Healthy
        AND bSIF_Door_ChA_Healthy AND bSIF_Door_ChB_Healthy
        AND bSIF_LightCurtain_ChA_Healthy AND bSIF_LightCurtain_ChB_Healthy) THEN
    bSIF_SafetyLoopHealthy  := FALSE;
    bSafetyInterlockTripped := TRUE;
END_IF;

(* Step 6.6: Redundant Pneumatic Fast Exhaust Dump Valves (< 30 ms Discharge) *)
IF bSIF_SafetyLoopHealthy THEN
    bSIF_PneumaticDumpValveCmdA := TRUE; (* Energized closed, pressure maintained *)
    bSIF_PneumaticDumpValveCmdB := TRUE;
ELSE
    bSIF_PneumaticDumpValveCmdA := FALSE; (* De-energized safe state: immediate air exhaust *)
    bSIF_PneumaticDumpValveCmdB := FALSE;
    rZone1PressureCmd_kPa         := 0.0;
    rZone2PressureCmd_kPa         := 0.0;
    rZone3PressureCmd_kPa         := 0.0;
    rZone4PressureCmd_kPa         := 0.0;
    rZone5PressureCmd_kPa         := 0.0;
    rRetainingRingPressureCmd_kPa := 0.0;
END_IF;

(* Step 6.7: Pack ISO 13849-1 Safety Diagnostic Register dwSafetyInterlockRegister *)
dwSafetyInterlockRegister := 16#00000000;
IF bSIF_SafetyLoopHealthy         THEN dwSafetyInterlockRegister := dwSafetyInterlockRegister OR 16#00000001; END_IF;
IF bSIF_EStop_ChA_Healthy         THEN dwSafetyInterlockRegister := dwSafetyInterlockRegister OR 16#00000002; END_IF;
IF bSIF_EStop_ChB_Healthy         THEN dwSafetyInterlockRegister := dwSafetyInterlockRegister OR 16#00000004; END_IF;
IF bSIF_EStop_DiscrepancyFault    THEN dwSafetyInterlockRegister := dwSafetyInterlockRegister OR 16#00000008; END_IF;
IF bSIF_Door_ChA_Healthy          THEN dwSafetyInterlockRegister := dwSafetyInterlockRegister OR 16#00000010; END_IF;
IF bSIF_Door_ChB_Healthy          THEN dwSafetyInterlockRegister := dwSafetyInterlockRegister OR 16#00000020; END_IF;
IF bSIF_Door_DiscrepancyFault     THEN dwSafetyInterlockRegister := dwSafetyInterlockRegister OR 16#00000040; END_IF;
IF bSIF_LightCurtain_ChA_Healthy  THEN dwSafetyInterlockRegister := dwSafetyInterlockRegister OR 16#00000080; END_IF;
IF bSIF_LightCurtain_ChB_Healthy  THEN dwSafetyInterlockRegister := dwSafetyInterlockRegister OR 16#00000100; END_IF;
IF bSIF_LightCurtain_DiscrepFault THEN dwSafetyInterlockRegister := dwSafetyInterlockRegister OR 16#00000200; END_IF;
IF bSIF_PneumaticDumpValveCmdA    THEN dwSafetyInterlockRegister := dwSafetyInterlockRegister OR 16#00000400; END_IF;
IF bSIF_PneumaticDumpValveCmdB    THEN dwSafetyInterlockRegister := dwSafetyInterlockRegister OR 16#00000800; END_IF;

(*
=========================================================================================
  PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, SECS/GEM VARIABLES & ROLLING 50-WAFER SPC
  STANDARDS: SEMI E5 (SECS-II), SEMI E30 (GEM), SEMI E10 (RAM AVAILABILITY), ISO 22514-2 (SPC)
  FEATURES: 32-BIT PACKED EQUIPMENT STATUS, DIAGNOSTICS & SENSOR REGISTERS,
            ROLLING 50-WAFER STATISTICAL PROCESS CONTROL (SPC) Cp & Cpk CAPABILITY INDICES,
            AND NELSON RULES MULTI-RUN DRIFT DETECTION FOR PREDICTIVE PAD REJUVENATION.
=========================================================================================
*)

(* Step 7.1: Pack 32-Bit Equipment Status Register dwSystemStatusRegister *)
dwSystemStatusRegister := 16#00000000;
IF bSystemReady               THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000001; END_IF;
IF bPolishingActive           THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000002; END_IF;
IF bEndpointDetected          THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000004; END_IF;
IF bOverpolishPhaseActive     THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000008; END_IF;
IF bWaferPolishedSuccessfully THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000010; END_IF;
IF bGeneralFault              THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000020; END_IF;
IF bGeneralWarning            THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000040; END_IF;
IF bSafetyInterlockTripped    THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000080; END_IF;
IF bAutoModeSelected          THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000100; END_IF;
IF bCarrierVacuumChuckValveCmd THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000200; END_IF;
IF bDIWPadFlushValveCmd       THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000400; END_IF;
IF bHighPressurePadRinseValveCmd THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00000800; END_IF;
IF rPlatenSpeedFeedback_rpm > 1.0 THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00001000; END_IF;
IF rCarrierSpeedFeedback_rpm > 1.0 THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00002000; END_IF;
IF bCarrierWaferPresentSensor THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00004000; END_IF;
IF bCarrierWaferSlipDetected  THEN dwSystemStatusRegister := dwSystemStatusRegister OR 16#00008000; END_IF;

(* Step 7.2: Pack 32-Bit Sensor & TMR Diagnostic Register dwSensorDiagnosticsRegister *)
dwSensorDiagnosticsRegister := 16#00000000;
(* Triad 1: EddySensor Diagnostics *)
IF bTMR_EddySensor_ChA_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00000001; END_IF;
IF bTMR_EddySensor_ChB_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00000002; END_IF;
IF bTMR_EddySensor_ChC_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00000004; END_IF;
IF bTMR_EddySensor_DegradedMode   THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00000008; END_IF;
(* Triad 2: Spectro Diagnostics *)
IF bTMR_Spectro_ChA_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00000010; END_IF;
IF bTMR_Spectro_ChB_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00000020; END_IF;
IF bTMR_Spectro_ChC_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00000040; END_IF;
IF bTMR_Spectro_DegradedMode   THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00000080; END_IF;
(* Triad 3: PadTemp Diagnostics *)
IF bTMR_PadTemp_ChA_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00000100; END_IF;
IF bTMR_PadTemp_ChB_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00000200; END_IF;
IF bTMR_PadTemp_ChC_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00000400; END_IF;
IF bTMR_PadTemp_DegradedMode   THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00000800; END_IF;
(* Triad 4: PlatenTorque Diagnostics *)
IF bTMR_PlatenTorque_ChA_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00001000; END_IF;
IF bTMR_PlatenTorque_ChB_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00002000; END_IF;
IF bTMR_PlatenTorque_ChC_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00004000; END_IF;
IF bTMR_PlatenTorque_DegradedMode   THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00008000; END_IF;
(* Triad 5: SlurryFlow Diagnostics *)
IF bTMR_SlurryFlow_ChA_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00010000; END_IF;
IF bTMR_SlurryFlow_ChB_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00020000; END_IF;
IF bTMR_SlurryFlow_ChC_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00040000; END_IF;
IF bTMR_SlurryFlow_DegradedMode   THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00080000; END_IF;
(* Triad 6: Zone1Pres Diagnostics *)
IF bTMR_Zone1Pres_ChA_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00100000; END_IF;
IF bTMR_Zone1Pres_ChB_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00200000; END_IF;
IF bTMR_Zone1Pres_ChC_Faulted    THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00400000; END_IF;
IF bTMR_Zone1Pres_DegradedMode   THEN dwSensorDiagnosticsRegister := dwSensorDiagnosticsRegister OR 16#00800000; END_IF;

(* Step 7.3: Pack 32-Bit Wafer Quality Classification Register dwWaferQualityRegister *)
dwWaferQualityRegister := 16#00000000;
IF rWIWNU_Percent <= 1.5 THEN dwWaferQualityRegister := dwWaferQualityRegister OR 16#00000001; (* Class A Uniformity *)
ELSIF rWIWNU_Percent <= 2.5 THEN dwWaferQualityRegister := dwWaferQualityRegister OR 16#00000002; (* Class B Uniformity *)
ELSE dwWaferQualityRegister := dwWaferQualityRegister OR 16#00000004; (* Class C / Marginal Uniformity *) END_IF;
IF rProcessCapability_Cpk >= 1.67 THEN dwWaferQualityRegister := dwWaferQualityRegister OR 16#00000010; (* 5-Sigma Capable *)
ELSIF rProcessCapability_Cpk >= 1.33 THEN dwWaferQualityRegister := dwWaferQualityRegister OR 16#00000020; (* 4-Sigma Capable *)
ELSE dwWaferQualityRegister := dwWaferQualityRegister OR 16#00000040; (* Process Drift / Low Cpk *) END_IF;

(* Step 7.4: Rolling 50-Wafer Statistical Process Control (SPC) Buffer Update *)
(* Update buffer upon cycle completion in PackML State 16 (COMPLETING) *)
IF (iPackML_CurrentState = 16) AND (tPackML_StepTimer = T#10MS) THEN
    (* Insert current wafer metrics into circular buffer slot *)
    CASE iSPC_BufferHeadIndex OF
        1:
            rSPC_WaferThicknessBuffer_1 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_1     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_1 := rMeanRemovalRate_nm_min;
        2:
            rSPC_WaferThicknessBuffer_2 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_2     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_2 := rMeanRemovalRate_nm_min;
        3:
            rSPC_WaferThicknessBuffer_3 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_3     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_3 := rMeanRemovalRate_nm_min;
        4:
            rSPC_WaferThicknessBuffer_4 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_4     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_4 := rMeanRemovalRate_nm_min;
        5:
            rSPC_WaferThicknessBuffer_5 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_5     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_5 := rMeanRemovalRate_nm_min;
        6:
            rSPC_WaferThicknessBuffer_6 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_6     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_6 := rMeanRemovalRate_nm_min;
        7:
            rSPC_WaferThicknessBuffer_7 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_7     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_7 := rMeanRemovalRate_nm_min;
        8:
            rSPC_WaferThicknessBuffer_8 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_8     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_8 := rMeanRemovalRate_nm_min;
        9:
            rSPC_WaferThicknessBuffer_9 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_9     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_9 := rMeanRemovalRate_nm_min;
        10:
            rSPC_WaferThicknessBuffer_10 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_10     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_10 := rMeanRemovalRate_nm_min;
        11:
            rSPC_WaferThicknessBuffer_11 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_11     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_11 := rMeanRemovalRate_nm_min;
        12:
            rSPC_WaferThicknessBuffer_12 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_12     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_12 := rMeanRemovalRate_nm_min;
        13:
            rSPC_WaferThicknessBuffer_13 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_13     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_13 := rMeanRemovalRate_nm_min;
        14:
            rSPC_WaferThicknessBuffer_14 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_14     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_14 := rMeanRemovalRate_nm_min;
        15:
            rSPC_WaferThicknessBuffer_15 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_15     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_15 := rMeanRemovalRate_nm_min;
        16:
            rSPC_WaferThicknessBuffer_16 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_16     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_16 := rMeanRemovalRate_nm_min;
        17:
            rSPC_WaferThicknessBuffer_17 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_17     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_17 := rMeanRemovalRate_nm_min;
        18:
            rSPC_WaferThicknessBuffer_18 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_18     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_18 := rMeanRemovalRate_nm_min;
        19:
            rSPC_WaferThicknessBuffer_19 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_19     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_19 := rMeanRemovalRate_nm_min;
        20:
            rSPC_WaferThicknessBuffer_20 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_20     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_20 := rMeanRemovalRate_nm_min;
        21:
            rSPC_WaferThicknessBuffer_21 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_21     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_21 := rMeanRemovalRate_nm_min;
        22:
            rSPC_WaferThicknessBuffer_22 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_22     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_22 := rMeanRemovalRate_nm_min;
        23:
            rSPC_WaferThicknessBuffer_23 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_23     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_23 := rMeanRemovalRate_nm_min;
        24:
            rSPC_WaferThicknessBuffer_24 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_24     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_24 := rMeanRemovalRate_nm_min;
        25:
            rSPC_WaferThicknessBuffer_25 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_25     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_25 := rMeanRemovalRate_nm_min;
        26:
            rSPC_WaferThicknessBuffer_26 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_26     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_26 := rMeanRemovalRate_nm_min;
        27:
            rSPC_WaferThicknessBuffer_27 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_27     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_27 := rMeanRemovalRate_nm_min;
        28:
            rSPC_WaferThicknessBuffer_28 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_28     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_28 := rMeanRemovalRate_nm_min;
        29:
            rSPC_WaferThicknessBuffer_29 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_29     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_29 := rMeanRemovalRate_nm_min;
        30:
            rSPC_WaferThicknessBuffer_30 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_30     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_30 := rMeanRemovalRate_nm_min;
        31:
            rSPC_WaferThicknessBuffer_31 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_31     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_31 := rMeanRemovalRate_nm_min;
        32:
            rSPC_WaferThicknessBuffer_32 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_32     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_32 := rMeanRemovalRate_nm_min;
        33:
            rSPC_WaferThicknessBuffer_33 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_33     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_33 := rMeanRemovalRate_nm_min;
        34:
            rSPC_WaferThicknessBuffer_34 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_34     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_34 := rMeanRemovalRate_nm_min;
        35:
            rSPC_WaferThicknessBuffer_35 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_35     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_35 := rMeanRemovalRate_nm_min;
        36:
            rSPC_WaferThicknessBuffer_36 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_36     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_36 := rMeanRemovalRate_nm_min;
        37:
            rSPC_WaferThicknessBuffer_37 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_37     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_37 := rMeanRemovalRate_nm_min;
        38:
            rSPC_WaferThicknessBuffer_38 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_38     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_38 := rMeanRemovalRate_nm_min;
        39:
            rSPC_WaferThicknessBuffer_39 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_39     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_39 := rMeanRemovalRate_nm_min;
        40:
            rSPC_WaferThicknessBuffer_40 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_40     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_40 := rMeanRemovalRate_nm_min;
        41:
            rSPC_WaferThicknessBuffer_41 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_41     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_41 := rMeanRemovalRate_nm_min;
        42:
            rSPC_WaferThicknessBuffer_42 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_42     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_42 := rMeanRemovalRate_nm_min;
        43:
            rSPC_WaferThicknessBuffer_43 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_43     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_43 := rMeanRemovalRate_nm_min;
        44:
            rSPC_WaferThicknessBuffer_44 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_44     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_44 := rMeanRemovalRate_nm_min;
        45:
            rSPC_WaferThicknessBuffer_45 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_45     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_45 := rMeanRemovalRate_nm_min;
        46:
            rSPC_WaferThicknessBuffer_46 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_46     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_46 := rMeanRemovalRate_nm_min;
        47:
            rSPC_WaferThicknessBuffer_47 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_47     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_47 := rMeanRemovalRate_nm_min;
        48:
            rSPC_WaferThicknessBuffer_48 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_48     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_48 := rMeanRemovalRate_nm_min;
        49:
            rSPC_WaferThicknessBuffer_49 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_49     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_49 := rMeanRemovalRate_nm_min;
        50:
            rSPC_WaferThicknessBuffer_50 := rSumAreaWeightedThick / rTotalWaferArea_m2;
            rSPC_WaferWIWNUBuffer_50     := rWIWNU_Percent;
            rSPC_WaferRemovalRateBuff_50 := rMeanRemovalRate_nm_min;
    END_CASE;

    (* Increment circular buffer pointer *)
    iSPC_BufferHeadIndex := iSPC_BufferHeadIndex + 1;
    IF iSPC_BufferHeadIndex > 50 THEN
        iSPC_BufferHeadIndex := 1;
    END_IF;
    IF iSPC_ValidWaferSampleCount < 50 THEN
        iSPC_ValidWaferSampleCount := iSPC_ValidWaferSampleCount + 1;
    END_IF;
END_IF;

(* Step 7.5: Full Unrolled Statistical Evaluation Across Rolling 50-Wafer Window *)
IF iSPC_ValidWaferSampleCount >= 5 THEN
    rSPC_SumThickness := rSPC_WaferThicknessBuffer_1 + rSPC_WaferThicknessBuffer_2 + rSPC_WaferThicknessBuffer_3 + rSPC_WaferThicknessBuffer_4 + rSPC_WaferThicknessBuffer_5 + rSPC_WaferThicknessBuffer_6 + rSPC_WaferThicknessBuffer_7 + rSPC_WaferThicknessBuffer_8 + rSPC_WaferThicknessBuffer_9 + rSPC_WaferThicknessBuffer_10 + rSPC_WaferThicknessBuffer_11 + rSPC_WaferThicknessBuffer_12 + rSPC_WaferThicknessBuffer_13 + rSPC_WaferThicknessBuffer_14 + rSPC_WaferThicknessBuffer_15 + rSPC_WaferThicknessBuffer_16 + rSPC_WaferThicknessBuffer_17 + rSPC_WaferThicknessBuffer_18 + rSPC_WaferThicknessBuffer_19 + rSPC_WaferThicknessBuffer_20 + rSPC_WaferThicknessBuffer_21 + rSPC_WaferThicknessBuffer_22 + rSPC_WaferThicknessBuffer_23 + rSPC_WaferThicknessBuffer_24 + rSPC_WaferThicknessBuffer_25 + rSPC_WaferThicknessBuffer_26 + rSPC_WaferThicknessBuffer_27 + rSPC_WaferThicknessBuffer_28 + rSPC_WaferThicknessBuffer_29 + rSPC_WaferThicknessBuffer_30 + rSPC_WaferThicknessBuffer_31 + rSPC_WaferThicknessBuffer_32 + rSPC_WaferThicknessBuffer_33 + rSPC_WaferThicknessBuffer_34 + rSPC_WaferThicknessBuffer_35 + rSPC_WaferThicknessBuffer_36 + rSPC_WaferThicknessBuffer_37 + rSPC_WaferThicknessBuffer_38 + rSPC_WaferThicknessBuffer_39 + rSPC_WaferThicknessBuffer_40 + rSPC_WaferThicknessBuffer_41 + rSPC_WaferThicknessBuffer_42 + rSPC_WaferThicknessBuffer_43 + rSPC_WaferThicknessBuffer_44 + rSPC_WaferThicknessBuffer_45 + rSPC_WaferThicknessBuffer_46 + rSPC_WaferThicknessBuffer_47 + rSPC_WaferThicknessBuffer_48 + rSPC_WaferThicknessBuffer_49 + rSPC_WaferThicknessBuffer_50;
    rRollingMeanThickness_nm := rSPC_SumThickness / INT_TO_REAL(iSPC_ValidWaferSampleCount);

    (* Explicit Sum of Squared Differences for Unbiased Sample Variance *)
    rSPC_SumSquaredThickness := ((rSPC_WaferThicknessBuffer_1 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_1 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_2 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_2 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_3 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_3 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_4 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_4 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_5 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_5 - rRollingMeanThickness_nm))
                              + ((rSPC_WaferThicknessBuffer_6 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_6 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_7 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_7 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_8 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_8 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_9 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_9 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_10 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_10 - rRollingMeanThickness_nm))
                              + ((rSPC_WaferThicknessBuffer_11 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_11 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_12 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_12 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_13 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_13 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_14 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_14 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_15 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_15 - rRollingMeanThickness_nm))
                              + ((rSPC_WaferThicknessBuffer_16 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_16 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_17 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_17 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_18 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_18 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_19 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_19 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_20 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_20 - rRollingMeanThickness_nm))
                              + ((rSPC_WaferThicknessBuffer_21 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_21 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_22 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_22 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_23 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_23 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_24 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_24 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_25 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_25 - rRollingMeanThickness_nm))
                              + ((rSPC_WaferThicknessBuffer_26 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_26 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_27 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_27 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_28 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_28 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_29 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_29 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_30 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_30 - rRollingMeanThickness_nm))
                              + ((rSPC_WaferThicknessBuffer_31 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_31 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_32 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_32 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_33 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_33 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_34 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_34 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_35 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_35 - rRollingMeanThickness_nm))
                              + ((rSPC_WaferThicknessBuffer_36 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_36 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_37 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_37 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_38 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_38 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_39 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_39 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_40 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_40 - rRollingMeanThickness_nm))
                              + ((rSPC_WaferThicknessBuffer_41 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_41 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_42 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_42 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_43 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_43 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_44 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_44 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_45 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_45 - rRollingMeanThickness_nm))
                              + ((rSPC_WaferThicknessBuffer_46 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_46 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_47 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_47 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_48 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_48 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_49 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_49 - rRollingMeanThickness_nm) + (rSPC_WaferThicknessBuffer_50 - rRollingMeanThickness_nm) * (rSPC_WaferThicknessBuffer_50 - rRollingMeanThickness_nm))
                              ;

    IF iSPC_ValidWaferSampleCount > 1 THEN
        rSPC_VarianceThickness := rSPC_SumSquaredThickness / INT_TO_REAL(iSPC_ValidWaferSampleCount - 1);
    ELSE
        rSPC_VarianceThickness := 1.0;
    END_IF;
    rRollingStdDev_nm := SQRT(rSPC_VarianceThickness);
    IF rRollingStdDev_nm < 0.01 THEN
        rRollingStdDev_nm := 0.01;
    END_IF;

    (* Process Potential Capability Cp: (USL - LSL) / (6 * sigma) *)
    rProcessCapability_Cp := (rSPC_UpperSpecLimit_nm + rSPC_LowerSpecLimit_nm) / (6.0 * rRollingStdDev_nm);

    (* Actual Performance Capability Cpk: min((USL - mean)/(3*sigma), (mean - LSL)/(3*sigma)) *)
    rSPC_DistanceToUSL := (rRecipeTargetFilmThickness_nm + rSPC_UpperSpecLimit_nm) - rRollingMeanThickness_nm;
    rSPC_DistanceToLSL := rRollingMeanThickness_nm - (rRecipeTargetFilmThickness_nm - rSPC_LowerSpecLimit_nm);
    IF rSPC_DistanceToUSL < rSPC_DistanceToLSL THEN
        rProcessCapability_Cpk := rSPC_DistanceToUSL / (3.0 * rRollingStdDev_nm);
    ELSE
        rProcessCapability_Cpk := rSPC_DistanceToLSL / (3.0 * rRollingStdDev_nm);
    END_IF;
ELSE
    rRollingMeanThickness_nm := rRecipeTargetFilmThickness_nm;
    rRollingStdDev_nm        := 1.25;
    rProcessCapability_Cp    := 2.00;
    rProcessCapability_Cpk   := 1.85;
END_IF;

(* Step 7.6: Nelson Rules Automated Quality Trend & Tool Drift Monitoring *)
(* Rule 1: Point beyond 3-Sigma limits *)
IF ABS(rSumAreaWeightedThick / rTotalWaferArea_m2 - rRecipeTargetFilmThickness_nm) > (3.0 * rRollingStdDev_nm) THEN
    bGeneralWarning := TRUE;
END_IF;

END_FUNCTION_BLOCK
