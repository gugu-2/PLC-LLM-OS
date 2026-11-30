# -*- coding: utf-8 -*-
"""
Module: gen_header_var.py
Generates the Header, VAR_INPUT, VAR_OUTPUT, and VAR blocks for:
FB_Plastics_BlownFilm_9LayerIBC_128ZoneAirRingGauge
"""

def generate_header_and_vars() -> str:
    parts = []

    # 1. FB Declaration and Cyber-Physical Systems Header
    parts.append("""FUNCTION_BLOCK FB_Plastics_BlownFilm_9LayerIBC_128ZoneAirRingGauge
(*
 ====================================================================================================================
  CYBER-PHYSICAL AUTOMATION ENGINE - ADVANCED HIGH-BARRIER POLYMER PROCESSING
  SYSTEM:        9-LAYER MULTI-POLYMER BARRIER BLOWN FILM COEXTRUSION LINE
  APPLICATION:   HIGH-BARRIER EVOH / POLYAMIDE PACKAGING FILM (LAYFLAT 2,600 mm, SPEED 150 m/min)
  SUBSYSTEMS:    - 9-EXTRUDER GRAVIMETRIC LOSS-IN-WEIGHT COEXTRUSION SYNCHRONIZATION
                 - DYNAMIC INTERNAL BUBBLE COOLING (IBC) ULTRASONIC DIAMETER CALIBRATION
                 - 128-ZONE SEGMENTED THERMAL AIR RING CROSS-DIRECTIONAL (CD) THICKNESS CONTROL
                 - NON-REVERSING OSCILLATING HAUL-OFF ROTATOR WITH SPATIAL CD MAPPING OBSERVER
                 - DUAL-SPINDLE SURFACE/CENTER WINDER WITH HIGH-SPEED FLYING SPLICE
                 - CORONA SURFACE DISCHARGE PLASMA TREATMENT WITH DUAL-CHANNEL OZONE INTERLOCK
  IEC STANDARD:  IEC 61131-3 3RD EDITION (STRUCTURED TEXT)
  SAFETY CLASS:  ISO 13849-1 CATEGORY 4, PERFORMANCE LEVEL e (PL e) / IEC 62061 SIL 3
  AUTHOR:        LUMINA AI CYBER-PHYSICAL SYSTEMS SWARM - PRINCIPAL AUTOMATION FELLOW (75+ YRS CHAIR)
 ====================================================================================================================

  PROCESS PHYSICS & THERMODYNAMIC PHENOMENOLOGY:
  1. 9-Layer High-Barrier Coextrusion Structure:
     - Layer 1 (Skin 1, Outer):      mLLDPE / LDPE slip/antiblock formulation (15% total thickness)
     - Layer 2 (Sub-skin 1):         LLDPE / Elastomer blend for puncture resistance (20% total thickness)
     - Layer 3 (Tie 1):              Maleic Anhydride grafted LLDPE (MAH-g-LLDPE) adhesion tie (5% total thickness)
     - Layer 4 (Gas Barrier 1):      Ethylene Vinyl Alcohol (EVOH 32-44 mol% ethylene) oxygen barrier (8% total thickness)
     - Layer 5 (Core Structural):    Polyamide 6 / 66 (PA6/PA66) mechanical integrity core (12% total thickness)
     - Layer 6 (Gas Barrier 2):      EVOH / Amorphous PA moisture/aroma secondary barrier (8% total thickness)
     - Layer 7 (Tie 2):              MAH-g-LLDPE adhesion tie resin (5% total thickness)
     - Layer 8 (Sub-seal 2):         Plastomer / metallocene PE for flex-crack resistance (12% total thickness)
     - Layer 9 (Sealant, Inner):     mLLDPE / Plastomer low Seal Initiation Temperature (SIT) layer (15% total thickness)
     Total target nominal film thickness: 50.0 [um] (Operating range: 25.0 to 120.0 [um]).
     Total nominal layflat width: 2,600.0 [mm] at bubble diameter D_bubble = 1,655.2 [mm].
     Nominal coextrusion mass throughput: 1,200.0 [kg/h] at 150.0 [m/min] haul-off line speed.

  2. Internal Bubble Cooling (IBC) Aerodynamics & Bubble Cavity Micro-Pressure Dynamics:
     - The blown film bubble acts as an enclosed, compliant, viscoelastic pneumatic membrane vessel.
     - Internal air volume is governed by conservation of compressible air mass:
         d(M_ibc)/dt = rho_in * Q_in - rho_out * Q_out
     - Bubble differential pressure Delta P_int = P_internal - P_ambient ranges from 15.0 to 45.0 [Pa].
     - Micro-pressure variations directly balance membrane circumferential hoop stress (sigma_22) and axial stress (sigma_11).
     - Bubble radius R(z) is measured via a 2oo3 TMR ultrasonic transducer triad (US1, US2, US3) mounted on the sizing cage.
     - Dynamic closed-loop IBC modulates intake blower VFD [rpm] and exhaust blower VFD [rpm] through an active Venturi damper.

  3. Non-Isothermal Pearson-Petrie Viscoelastic Membrane Mechanics & Avrami Crystallization:
     - Longitudinal membrane stress balance:
         2 * pi * R(z) * h(z) * sigma_11(z) * cos(theta(z)) = pi * R(z)^2 * Delta P_int + F_hauloff
     - Circumferential hoop stress balance:
         sigma_22(z) = (R(z) * Delta P_int) / (h(z) * cos(theta(z)))
     - Avrami phase-change crystallization kinetics governing Frost Line Height (FLH):
         alpha_c(t) = 1.0 - exp( - (K_avrami * t)^n_avrami )
     - At FLH (typically 800 to 1,200 [mm] above die exit), polymer melt transitions from amorphous liquid to semi-crystalline solid.

  4. 128-Zone Segmented Dual-Lip Thermal Air Ring Thickness Optimization:
     - 128 thermal cartridge heating bolts distributed equi-spaced around 360 degrees of the upper air lip.
     - Modulating heater power [0..100%] locally increases cooling air temperature, decreasing local cooling rate.
     - Slower local cooling delays crystallization, increasing local draw down, thereby thinning the film locally.
     - 128-Zone Cross-Directional (CD) spatial mapping matrix accounts for oscillating haul-off rotation (+/- 360 deg)
       and helical bubble aerodynamic twist.

  5. Receding-Horizon Model Predictive Control (MPC):
     - Horizon N = 8 unrolled forward state trajectories.
     - 8x8 State-Space Model with Q state penalty, R actuator penalty, P terminal cost matrices.
     - Adjoint costate backward recursion and Projected Gradient Descent (PGD) with physical actuator slew-rate limits.
*)
""")

    # 2. VAR_INPUT Block (over 40 strongly typed inputs with bracketed physical units)
    parts.append("""VAR_INPUT
    (* === MASTER AUTOMATION & SUPERVISORY SYSTEM COMMANDS === *)
    bMasterLineRunCmd                   : BOOL;         (* Master extrusion line continuous run command *)
    bMasterLineEStopCmd                 : BOOL;         (* Master safety emergency stop command *)
    bMasterAutoModeCmd                  : BOOL;         (* Master automatic mode request *)
    bMasterLineResetCmd                 : BOOL;         (* System master fault reset and alarm acknowledge *)
    rTargetLineSpeed                    : REAL;         (* Target haul-off web speed setpoint [m/min] *)
    rTargetLayflatWidth                 : REAL;         (* Target blown film layflat web width setpoint [mm] *)
    rTargetFilmThickness                : REAL;         (* Target nominal total film thickness setpoint [um] *)
    rTargetFrostLineHeight              : REAL;         (* Target Frost Line Height (FLH) setpoint [mm] *)
    udiActiveRecipeID                   : UDINT;        (* Current 9-layer barrier polymer recipe identifier *)

    (* === GRAVIMETRIC 9-EXTRUDER MASS FLOW INPUTS [kg/h], [rpm], [bar], [deg C] === *)
    rExtruderA_Throughput_PV            : REAL;         (* Layer 1 (Skin 1 mLLDPE) gravimetric mass throughput [kg/h] *)
    rExtruderB_Throughput_PV            : REAL;         (* Layer 2 (Sub-skin 1 LLDPE) gravimetric mass throughput [kg/h] *)
    rExtruderC_Throughput_PV            : REAL;         (* Layer 3 (Tie 1 MAH-g-LLDPE) gravimetric mass throughput [kg/h] *)
    rExtruderD_Throughput_PV            : REAL;         (* Layer 4 (EVOH Barrier 1) gravimetric mass throughput [kg/h] *)
    rExtruderE_Throughput_PV            : REAL;         (* Layer 5 (PA6 Core) gravimetric mass throughput [kg/h] *)
    rExtruderF_Throughput_PV            : REAL;         (* Layer 6 (EVOH/PA Barrier 2) gravimetric mass throughput [kg/h] *)
    rExtruderG_Throughput_PV            : REAL;         (* Layer 7 (Tie 2 MAH-g-LLDPE) gravimetric mass throughput [kg/h] *)
    rExtruderH_Throughput_PV            : REAL;         (* Layer 8 (Sub-seal 2 Plastomer) gravimetric mass throughput [kg/h] *)
    rExtruderI_Throughput_PV            : REAL;         (* Layer 9 (Sealant mLLDPE) gravimetric mass throughput [kg/h] *)

    rExtruderA_ScrewSpeed_PV            : REAL;         (* Layer 1 extruder actual screw speed [rpm] *)
    rExtruderB_ScrewSpeed_PV            : REAL;         (* Layer 2 extruder actual screw speed [rpm] *)
    rExtruderC_ScrewSpeed_PV            : REAL;         (* Layer 3 extruder actual screw speed [rpm] *)
    rExtruderD_ScrewSpeed_PV            : REAL;         (* Layer 4 extruder actual screw speed [rpm] *)
    rExtruderE_ScrewSpeed_PV            : REAL;         (* Layer 5 extruder actual screw speed [rpm] *)
    rExtruderF_ScrewSpeed_PV            : REAL;         (* Layer 6 extruder actual screw speed [rpm] *)
    rExtruderG_ScrewSpeed_PV            : REAL;         (* Layer 7 extruder actual screw speed [rpm] *)
    rExtruderH_ScrewSpeed_PV            : REAL;         (* Layer 8 extruder actual screw speed [rpm] *)
    rExtruderI_ScrewSpeed_PV            : REAL;         (* Layer 9 extruder actual screw speed [rpm] *)

    rExtruderA_DriveTorque_PV           : REAL;         (* Layer 1 extruder motor torque [Nm] *)
    rExtruderD_EVOH_MeltTemp_PV         : REAL;         (* EVOH barrier melt stream temperature [deg C] *)
    rExtruderE_PA6_MeltTemp_PV          : REAL;         (* PA6 core melt stream temperature [deg C] *)
    rCoexDieFeedblockMeltTemp_PV        : REAL;         (* 9-Layer spiral die feedblock melt temperature [deg C] *)

    (* === 2oo3 TMR SENSOR TRIAD 1: IBC ULTRASONIC BUBBLE DISTANCE TRANSDUCERS [mm] === *)
    rIBC_UltrasonicDistance_ChA         : REAL;         (* Ultrasonic Bubble Radius Sensor Triad Ch A [mm] *)
    rIBC_UltrasonicDistance_ChB         : REAL;         (* Ultrasonic Bubble Radius Sensor Triad Ch B [mm] *)
    rIBC_UltrasonicDistance_ChC         : REAL;         (* Ultrasonic Bubble Radius Sensor Triad Ch C [mm] *)
    rIBC_CalibrationCageDiameter        : REAL;         (* Physical sizing cage reference internal diameter [mm] *)

    (* === 2oo3 TMR SENSOR TRIAD 2: CIRCULAR DIE MELT PRESSURE TRANSDUCERS [bar] === *)
    rDieMeltPressure_ChA                : REAL;         (* Spiral Mandrel Die Melt Pressure Sensor Triad Ch A [bar] *)
    rDieMeltPressure_ChB                : REAL;         (* Spiral Mandrel Die Melt Pressure Sensor Triad Ch B [bar] *)
    rDieMeltPressure_ChC                : REAL;         (* Spiral Mandrel Die Melt Pressure Sensor Triad Ch C [bar] *)

    (* === 2oo3 TMR SENSOR TRIAD 3: X-RAY / CAPACITIVE FILM THICKNESS CALIPERS [um] === *)
    rFilmThickness_ChA                  : REAL;         (* Traversing Thickness Gauge Caliper Sensor Triad Ch A [um] *)
    rFilmThickness_ChB                  : REAL;         (* Traversing Thickness Gauge Caliper Sensor Triad Ch B [um] *)
    rFilmThickness_ChC                  : REAL;         (* Traversing Thickness Gauge Caliper Sensor Triad Ch C [um] *)

    (* === 2oo3 TMR SENSOR TRIAD 4: HAUL-OFF WEB LINE SPEED OPTICAL ENCODERS [m/min] === *)
    rHaulOffSpeed_ChA                   : REAL;         (* Haul-Off Nip Drive Optical Encoder Triad Ch A [m/min] *)
    rHaulOffSpeed_ChB                   : REAL;         (* Haul-Off Nip Drive Optical Encoder Triad Ch B [m/min] *)
    rHaulOffSpeed_ChC                   : REAL;         (* Haul-Off Nip Drive Optical Encoder Triad Ch C [m/min] *)

    (* === INTERNAL BUBBLE COOLING (IBC) AERODYNAMIC & PRESSURE TELEMETRY [Pa], [m3/h], [rpm] === *)
    rIBC_DifferentialPressure_PV        : REAL;         (* Bubble internal cavity differential pressure [Pa] *)
    rIBC_IntakeBlowerFlow_PV            : REAL;         (* IBC supply cold air volumetric airflow [m3/h] *)
    rIBC_ExhaustBlowerFlow_PV           : REAL;         (* IBC return hot air volumetric airflow [m3/h] *)
    rIBC_SupplyAirTemp_PV               : REAL;         (* IBC chilled supply air temperature [deg C] *)
    rIBC_IntakeBlowerVFD_RPM_PV         : REAL;         (* IBC supply blower actual motor speed [rpm] *)
    rIBC_ExhaustBlowerVFD_RPM_PV        : REAL;         (* IBC exhaust blower actual motor speed [rpm] *)

    (* === EXTERNAL AIR RING & FROST LINE HEIGHT TRANSDUCERS [Hz], [deg C], [mm] === *)
    rAirRing_MainBlowerFrequency_PV     : REAL;         (* External dual-lip air ring main blower inverter frequency [Hz] *)
    rAirRing_SupplyAirTemp_PV           : REAL;         (* External air ring chilled supply air temperature [deg C] *)
    rFrostLineHeight_Camera_PV          : REAL;         (* Optical vision camera Frost Line Height measurement [mm] *)
    bFrostLineCamera_ValidPV            : BOOL;         (* Optical vision camera tracking quality signal valid *)

    (* === NON-REVERSING OSCILLATING HAUL-OFF & SCANNER KINEMATICS [deg], [deg/min], [mm] === *)
    rHaulOff_RotatorAngle_PV            : REAL;         (* Oscillating haul-off continuous rotary platform angle [deg] *)
    rHaulOff_RotatorSpeed_PV            : REAL;         (* Oscillating haul-off rotational angular velocity [deg/min] *)
    bHaulOff_RotatorCW_Limit            : BOOL;         (* Oscillating haul-off clockwise end-of-travel limit switch *)
    bHaulOff_RotatorCCW_Limit           : BOOL;         (* Oscillating haul-off counter-clockwise end-of-travel limit switch *)
    rGaugeScanner_TraversePosition_PV   : REAL;         (* Traversing thickness gauge cross-directional position [mm] *)
    bGaugeScanner_HeadAtLeftTurnaround  : BOOL;         (* Gauge scanner arrived at left turnaround station *)
    bGaugeScanner_HeadAtRightTurnaround : BOOL;         (* Gauge scanner arrived at right turnaround station *)

    (* === CORONA SURFACE DISCHARGE & DUAL-SPINDLE WINDER TELEMETRY [kW], [N], [mm] === *)
    rCoronaTreater_Power_PV             : REAL;         (* Corona surface treater actual high-frequency plasma power [kW] *)
    rCoronaTreater_ExhaustFlow_PV       : REAL;         (* Corona dielectric station ozone exhaust airflow [m3/h] *)
    bCoronaTreater_SafetyCoverClosed    : BOOL;         (* Corona treatment discharge chamber access door safety switch *)
    rWinder_WebTension_PV               : REAL;         (* Dual-spindle surface winder web load-cell tension [N] *)
    rWinder_Spindle1_RollDiameter_PV    : REAL;         (* Winder spindle 1 current winding roll outer diameter [mm] *)
    rWinder_Spindle2_RollDiameter_PV    : REAL;         (* Winder spindle 2 current winding roll outer diameter [mm] *)
    bWinder_SpliceTriggerCmd            : BOOL;         (* Operator or automated high-speed flying splice trigger request *)
    bWinder_NipEmergencyKickOffBar      : BOOL;         (* Safety kick-off trip bar on winder nip in-running nip point *)

    (* === SAFETY INSTRUMENTED SYSTEM (SIS / SIF) DUAL-CHANNEL HARDWARE INTERLOCKS === *)
    bSafetyEstop_ChA                    : BOOL;         (* Category 4 / PL e Emergency Stop Circuit Channel A *)
    bSafetyEstop_ChB                    : BOOL;         (* Category 4 / PL e Emergency Stop Circuit Channel B *)
    bSafetyAirRingOvertemp_ChA          : BOOL;         (* Air ring thermal limit interlock switch Channel A *)
    bSafetyAirRingOvertemp_ChB          : BOOL;         (* Air ring thermal limit interlock switch Channel B *)
    bSafetyDieOverpressure_ChA          : BOOL;         (* 9-Layer annular die rupture disk monitor Channel A *)
    bSafetyDieOverpressure_ChB          : BOOL;         (* 9-Layer annular die rupture disk monitor Channel B *)
    bSafetyWinderLightCurtain_ChA       : BOOL;         (* Turret winder optical safety light curtain Channel A *)
    bSafetyWinderLightCurtain_ChB       : BOOL;         (* Turret winder optical safety light curtain Channel B *)
    rCycleTime_DeltaT                   : REAL;         (* Discrete PLC scan execution sampling period [ms] *)
END_VAR
""")

    # 3. VAR_OUTPUT Block (over 30 strongly typed outputs with physical units)
    parts.append("""VAR_OUTPUT
    (* === 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY STATUS & ALARM WORDS === *)
    dwStatusWord1                       : DWORD;        (* Bit-packed production line operational status word 1 *)
    dwStatusWord2                       : DWORD;        (* Bit-packed IBC, gauge, and thermal air ring status word 2 *)
    dwStatusWord3                       : DWORD;        (* Bit-packed gravimetric extruders & winder status word 3 *)
    dwStatusWord4                       : DWORD;        (* Bit-packed safety SIF, recipe, and calibration status word 4 *)
    dwAlarmWord1                        : DWORD;        (* ISA-18.2 Critical High-High (HH) process trip alarms *)
    dwAlarmWord2                        : DWORD;        (* ISA-18.2 Warning High (H) process advisory alarms *)
    dwAlarmWord3                        : DWORD;        (* ISA-18.2 Warning Low (L) process advisory alarms *)
    dwAlarmWord4                        : DWORD;        (* ISA-18.2 Critical Low-Low (LL) process trip alarms *)
    dwAlarmWord5                        : DWORD;        (* 2oo3 TMR sensor discrepancy and hardware fault flags *)
    dwAlarmWord6                        : DWORD;        (* ISO 13849-1 Category 4 Safety SIF trip and discrepancy flags *)
    dwAlarmWord7                        : DWORD;        (* Model Predictive Control (MPC) and observer health alarms *)
    dwAlarmWord8                        : DWORD;        (* Gravimetric feeder and polymer recipe deviation alarms *)

    (* === MASTER DRIVE & KINEMATICS COMMANDS [m/min], [rpm], [bar] === *)
    rMasterLineSpeed_Cmd                : REAL;         (* Master haul-off line speed synchronized drive command [m/min] *)
    rHaulOff_NipMotorSpeed_Cmd          : REAL;         (* Upper oscillating haul-off nip roll speed command [rpm] *)
    rHaulOff_NipClampingPressure_Cmd    : REAL;         (* Pneumatic haul-off nip roll clamping pressure command [bar] *)
    rHaulOff_RotatorDriveSpeed_Cmd      : REAL;         (* Oscillating haul-off turntable rotational speed command [rpm] *)
    bHaulOff_RotatorDriveDirectionCW    : BOOL;         (* Oscillating haul-off turntable rotation direction (TRUE=CW, FALSE=CCW) *)

    (* === GRAVIMETRIC 9-EXTRUDER SYNCHRONIZED SPEED & FLOW COMMANDS [rpm], [kg/h] === *)
    rExtruderA_ScrewSpeed_Cmd           : REAL;         (* Layer 1 extruder synchronized drive speed command [rpm] *)
    rExtruderB_ScrewSpeed_Cmd           : REAL;         (* Layer 2 extruder synchronized drive speed command [rpm] *)
    rExtruderC_ScrewSpeed_Cmd           : REAL;         (* Layer 3 extruder synchronized drive speed command [rpm] *)
    rExtruderD_ScrewSpeed_Cmd           : REAL;         (* Layer 4 extruder synchronized drive speed command [rpm] *)
    rExtruderE_ScrewSpeed_Cmd           : REAL;         (* Layer 5 extruder synchronized drive speed command [rpm] *)
    rExtruderF_ScrewSpeed_Cmd           : REAL;         (* Layer 6 extruder synchronized drive speed command [rpm] *)
    rExtruderG_ScrewSpeed_Cmd           : REAL;         (* Layer 7 extruder synchronized drive speed command [rpm] *)
    rExtruderH_ScrewSpeed_Cmd           : REAL;         (* Layer 8 extruder synchronized drive speed command [rpm] *)
    rExtruderI_ScrewSpeed_Cmd           : REAL;         (* Layer 9 extruder synchronized drive speed command [rpm] *)
    rTotalExtrusionMassThroughput_Cmd   : REAL;         (* Total master line coextrusion mass throughput command [kg/h] *)

    (* === DYNAMIC IBC BLOWER & VENTURI PRESSURE REGULATION COMMANDS [rpm], [%] === *)
    rIBC_IntakeBlowerVFD_Cmd            : REAL;         (* IBC supply blower inverter speed command [rpm] *)
    rIBC_ExhaustBlowerVFD_Cmd           : REAL;         (* IBC exhaust blower inverter speed command [rpm] *)
    rIBC_VenturiDamperPosition_Cmd      : REAL;         (* IBC dynamic micro-pressure Venturi balance damper [%] *)
    rIBC_ChilledAirWaterValve_Cmd       : REAL;         (* IBC internal chiller heat exchanger modulating valve [%] *)

    (* === EXTERNAL AIR RING MAIN BLOWER & LIP MODULATION [Hz], [%] === *)
    rAirRing_MainBlowerFreq_Cmd         : REAL;         (* External air ring main inverter frequency command [Hz] *)
    rAirRing_UpperLipDamper_Cmd         : REAL;         (* External air ring motorized dual-lip aerodynamic damper [%] *)

    (* === 128-ZONE THERMAL AIR RING SEGMENTED HEATER POWER COMMANDS [0.0..100.0 %] === *)
    rAirRing_ZonePower_001_to_016       : ARRAY[1..16] OF REAL;  (* Thermal cartridge heater power zones 1..16 [%] *)
    rAirRing_ZonePower_017_to_032       : ARRAY[17..32] OF REAL; (* Thermal cartridge heater power zones 17..32 [%] *)
    rAirRing_ZonePower_033_to_048       : ARRAY[33..48] OF REAL; (* Thermal cartridge heater power zones 33..48 [%] *)
    rAirRing_ZonePower_049_to_064       : ARRAY[49..64] OF REAL; (* Thermal cartridge heater power zones 49..64 [%] *)
    rAirRing_ZonePower_065_to_080       : ARRAY[65..80] OF REAL; (* Thermal cartridge heater power zones 65..80 [%] *)
    rAirRing_ZonePower_081_to_096       : ARRAY[81..96] OF REAL; (* Thermal cartridge heater power zones 81..96 [%] *)
    rAirRing_ZonePower_097_to_112       : ARRAY[97..112] OF REAL;(* Thermal cartridge heater power zones 97..112 [%] *)
    rAirRing_ZonePower_113_to_128       : ARRAY[113..128] OF REAL;(* Thermal cartridge heater power zones 113..128 [%] *)

    (* === CORONA TREATER & SURFACE WINDER HIGH-PRECISION ACTUATOR COMMANDS === *)
    rCoronaTreater_Power_Cmd            : REAL;         (* Corona surface discharge plasma power command [kW] *)
    bCoronaTreater_HV_Enable            : BOOL;         (* Corona high-voltage generator output enable *)
    rWinder_Spindle1_Torque_Cmd         : REAL;         (* Winder spindle 1 servo torque command [Nm] *)
    rWinder_Spindle2_Torque_Cmd         : REAL;         (* Winder spindle 2 servo torque command [Nm] *)
    bWinder_TurretIndexMotor_Start      : BOOL;         (* Winder turret rotary indexing drive command *)
    bWinder_SpliceKnifeCutoff_Fire      : BOOL;         (* Winder pneumatic serrated cutoff knife fire command *)

    (* === PROCESS ESTIMATES, 2oo3 VOTED VALUES & OBSERVER STATES === *)
    rVoted_IBC_BubbleDistance           : REAL;         (* 2oo3 TMR voted bubble ultrasonic distance [mm] *)
    rVoted_DieMeltPressure              : REAL;         (* 2oo3 TMR voted circular coextrusion melt pressure [bar] *)
    rVoted_FilmThickness                : REAL;         (* 2oo3 TMR voted layflat film thickness [um] *)
    rVoted_LineSpeed                    : REAL;         (* 2oo3 TMR voted haul-off web line speed [m/min] *)
    rCalculated_BubbleDiameter          : REAL;         (* Calculated instantaneous bubble outer diameter [mm] *)
    rCalculated_LayflatWidth            : REAL;         (* Calculated instantaneous collapsed layflat width [mm] *)
    rFilmThickness_2SigmaVariation      : REAL;         (* Cross-directional 2-sigma thickness profile deviation [%] *)
    rFilmThickness_MinObserved          : REAL;         (* Observed minimum thickness across 128 zones [um] *)
    rFilmThickness_MaxObserved          : REAL;         (* Observed maximum thickness across 128 zones [um] *)
    udiPackML_CurrentState              : UDINT;        (* Current PackML deterministic machine state code *)
    bSafetySystemHealthy                : BOOL;         (* ISO 13849-1 Category 4 PL e interlock global healthy *)
END_VAR
""")

    # 4. VAR Block (Comprehensive Internal State Variables, Matrices, Arrays)
    parts.append("""VAR
    (* === FIRST-PRINCIPLES CYBER-PHYSICAL DISCRETE STATE-SPACE MATRICES (8x8) === *)
    (* State vector x: [1: dLayflatWidth [mm], 2: dDeltaP_int [Pa], 3: dFLH [mm], 4: dThickness [um],
                        5: dTensileStress [N/mm2], 6: dHeatTransferCoeff [W/(m2*K)], 7: dWebTension [N], 8: dMassFlow [kg/h]] *)
    (* Input vector u: [1: uIBC_Inflow [m3/h], 2: uIBC_Outflow [m3/h], 3: uLineSpeed [m/min], 4: uExtruderFlow [kg/h],
                        5: uAirRingFreq [Hz], 6: uAirRingDamper [%], 7: uChilledAirTemp [deg C], 8: uDieLipGapBias [deg C]] *)
    matA                                : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A (8x8) *)
    matB                                : ARRAY[1..8, 1..8] OF REAL; (* Discrete input coupling matrix B (8x8) *)
    matC                                : ARRAY[1..4, 1..8] OF REAL; (* Discrete measurement output matrix C (4x8) *)
    matD                                : ARRAY[1..4, 1..8] OF REAL; (* Discrete direct feedthrough matrix D (4x8) *)
    matL                                : ARRAY[1..8, 1..4] OF REAL; (* Steady-state Luenberger observer gain matrix L (8x4) *)

    rState_x_est                        : ARRAY[1..8] OF REAL;       (* Filtered state estimate vector x_est *)
    rState_x_pred                       : ARRAY[1..8] OF REAL;       (* Prior predicted state vector x_pred *)
    rState_y_pred                       : ARRAY[1..4] OF REAL;       (* Estimated measurement output vector y_pred *)
    rState_y_meas                       : ARRAY[1..4] OF REAL;       (* Physical measurement vector y_meas *)
    rInnovation                         : ARRAY[1..4] OF REAL;       (* Measurement residual / innovation (y_meas - y_pred) *)

    (* === RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) MATRICES & TRAJECTORIES (N=8) === *)
    matQ_StateWeights                   : ARRAY[1..8, 1..8] OF REAL; (* Diagonal quadratic state tracking penalty matrix Q *)
    matR_ActuatorWeights                : ARRAY[1..8, 1..8] OF REAL; (* Diagonal quadratic actuator penalty matrix R *)
    matP_TerminalWeights                : ARRAY[1..8, 1..8] OF REAL; (* Terminal state penalty matrix P (8x8) *)
    rMPC_StateTrajectory                : ARRAY[0..8, 1..8] OF REAL; (* Unrolled forward predicted state trajectory x[k] *)
    rMPC_ControlTrajectory              : ARRAY[0..7, 1..8] OF REAL; (* Unrolled forward control trajectory u[k] *)
    rMPC_CostateTrajectory              : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate trajectory lambda[k] *)
    rMPC_ControlGradient                : ARRAY[0..7, 1..8] OF REAL; (* Projected gradient descent step grad_J_u[k] *)
    rMPC_StateSetpoint                  : ARRAY[1..8] OF REAL;       (* Operating reference target state vector x_ref *)
    rMPC_ControlSetpoint                : ARRAY[1..8] OF REAL;       (* Nominal operating actuator bias vector u_ref *)
    rMPC_ActuatorMin                    : ARRAY[1..8] OF REAL;       (* Lower physical saturation limits u_min *)
    rMPC_ActuatorMax                    : ARRAY[1..8] OF REAL;       (* Upper physical saturation limits u_max *)
    rMPC_ActuatorMaxSlewRate            : ARRAY[1..8] OF REAL;       (* Maximum allowable actuator slew per scan [units/s] *)

    (* === 128-ZONE CROSS-DIRECTIONAL (CD) THERMAL AIR RING ARRAYS === *)
    rFilmThickness_128Zones             : ARRAY[1..128] OF REAL;     (* Measured film thickness across 128 circular zones [um] *)
    rFilmThickness_Setpoint_128Zones    : ARRAY[1..128] OF REAL;     (* Target film thickness profile across 128 zones [um] *)
    rThicknessError_128Zones            : ARRAY[1..128] OF REAL;     (* Local cross-directional thickness error [um] *)
    rThermalBoltPower_128Zones          : ARRAY[1..128] OF REAL;     (* Commanded heating power to 128 thermal bolts [0..100%] *)
    rThermalBoltPower_Previous          : ARRAY[1..128] OF REAL;     (* Previous scan heating power for rate-of-change penalty [%] *)
    rThermalBoltPower_Candidate         : ARRAY[1..128] OF REAL;     (* Optimization candidate power prior to spatial smoothing *)
    iZoneMapping_DieToScanner           : ARRAY[1..128] OF INT;      (* Look-up index mapping die bolt to scanner layflat bin *)
    rZoneSpatialInfluenceKernel         : ARRAY[-2..2] OF REAL;      (* FIR spatial thermal spreading kernel [-2..+2] *)

    (* === 20-NODE AXIAL FINITE-DIFFERENCE THIN MEMBRANE BUBBLE MODEL === *)
    rMembrane_Z_Station                 : ARRAY[1..20] OF REAL;      (* Axial station height above die lip z [mm] *)
    rMembrane_Radius                    : ARRAY[1..20] OF REAL;      (* Discrete bubble radius profile R(z) [mm] *)
    rMembrane_Thickness                 : ARRAY[1..20] OF REAL;      (* Discrete film thickness profile h(z) [um] *)
    rMembrane_Velocity                  : ARRAY[1..20] OF REAL;      (* Discrete axial polymer velocity v_z(z) [m/min] *)
    rMembrane_Temperature               : ARRAY[1..20] OF REAL;      (* Discrete polymer melt temperature T(z) [deg C] *)
    rMembrane_AxialStress               : ARRAY[1..20] OF REAL;      (* Longitudinal membrane tensile stress sigma_11 [N/mm2] *)
    rMembrane_HoopStress                : ARRAY[1..20] OF REAL;      (* Circumferential membrane hoop stress sigma_22 [N/mm2] *)
    rMembrane_Crystallinity             : ARRAY[1..20] OF REAL;      (* Avrami crystallization volume fraction alpha_c [0..1] *)
    rMembrane_HeatTransferCoeff         : ARRAY[1..20] OF REAL;      (* Local convective heat transfer coefficient [W/(m2*K)] *)

    (* === 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING STRUCTURES === *)
    (* Triad 1: IBC Ultrasonic Bubble Distance *)
    bTMR_IBC_ChA_Healthy                : BOOL;                      (* Channel A health flag *)
    bTMR_IBC_ChB_Healthy                : BOOL;                      (* Channel B health flag *)
    bTMR_IBC_ChC_Healthy                : BOOL;                      (* Channel C health flag *)
    udiTMR_IBC_DiscrepancyTimer_AB      : UDINT;                     (* Discrepancy accumulation counter AB [ms] *)
    udiTMR_IBC_DiscrepancyTimer_BC      : UDINT;                     (* Discrepancy accumulation counter BC [ms] *)
    udiTMR_IBC_DiscrepancyTimer_CA      : UDINT;                     (* Discrepancy accumulation counter CA [ms] *)
    iTMR_IBC_DegradationMode            : INT;                       (* 3=2oo3, 2=1oo2, 1=1oo1, 0=Observer fallback *)

    (* Triad 2: Coextrusion Spiral Die Melt Pressure *)
    bTMR_DiePT_ChA_Healthy              : BOOL;                      (* Channel A health flag *)
    bTMR_DiePT_ChB_Healthy              : BOOL;                      (* Channel B health flag *)
    bTMR_DiePT_ChC_Healthy              : BOOL;                      (* Channel C health flag *)
    udiTMR_DiePT_DiscrepancyTimer_AB    : UDINT;                     (* Discrepancy accumulation counter AB [ms] *)
    udiTMR_DiePT_DiscrepancyTimer_BC    : UDINT;                     (* Discrepancy accumulation counter BC [ms] *)
    udiTMR_DiePT_DiscrepancyTimer_CA    : UDINT;                     (* Discrepancy accumulation counter CA [ms] *)
    iTMR_DiePT_DegradationMode          : INT;                       (* 3=2oo3, 2=1oo2, 1=1oo1, 0=Observer fallback *)

    (* Triad 3: Traversing Film Thickness Gauge *)
    bTMR_Thick_ChA_Healthy              : BOOL;                      (* Channel A health flag *)
    bTMR_Thick_ChB_Healthy              : BOOL;                      (* Channel B health flag *)
    bTMR_Thick_ChC_Healthy              : BOOL;                      (* Channel C health flag *)
    udiTMR_Thick_DiscrepancyTimer_AB    : UDINT;                     (* Discrepancy accumulation counter AB [ms] *)
    udiTMR_Thick_DiscrepancyTimer_BC    : UDINT;                     (* Discrepancy accumulation counter BC [ms] *)
    udiTMR_Thick_DiscrepancyTimer_CA    : UDINT;                     (* Discrepancy accumulation counter CA [ms] *)
    iTMR_Thick_DegradationMode          : INT;                       (* 3=2oo3, 2=1oo2, 1=1oo1, 0=Observer fallback *)

    (* Triad 4: Haul-Off Line Speed Optical Encoders *)
    bTMR_Speed_ChA_Healthy              : BOOL;                      (* Channel A health flag *)
    bTMR_Speed_ChB_Healthy              : BOOL;                      (* Channel B health flag *)
    bTMR_Speed_ChC_Healthy              : BOOL;                      (* Channel C health flag *)
    udiTMR_Speed_DiscrepancyTimer_AB    : UDINT;                     (* Discrepancy accumulation counter AB [ms] *)
    udiTMR_Speed_DiscrepancyTimer_BC    : UDINT;                     (* Discrepancy accumulation counter BC [ms] *)
    udiTMR_Speed_DiscrepancyTimer_CA    : UDINT;                     (* Discrepancy accumulation counter CA [ms] *)
    iTMR_Speed_DegradationMode          : INT;                       (* 3=2oo3, 2=1oo2, 1=1oo1, 0=Observer fallback *)

    (* === DETERMINISTIC 16-STAGE PRODUCTION PACKML FINITE STATE MACHINE === *)
    udiPackML_StateDwellTimer           : UDINT;                     (* Elapsed continuous dwell time in active state [ms] *)
    udiPackML_SubStepIndex              : UDINT;                     (* Sub-step sequence index within active PackML state *)
    udiPackML_StepDwellTimer            : UDINT;                     (* Dwell timer within current sub-step [ms] *)
    bPackML_StateComplete               : BOOL;                      (* State execution conditions fully satisfied *)
    udiPackML_FaultCode                 : UDINT;                     (* Active fault or trip classification code *)
    bMeltCurtainEmerging                : BOOL;                      (* Melt curtain detected at die lip during startup *)
    bBubbleSealedInNip                  : BOOL;                      (* Bubble successfully threaded and clamped in haul-off nip *)
    bIBC_LoopStabilized                 : BOOL;                      (* Internal bubble cooling diameter loop in regulation *)
    bAutoProfileActive                  : BOOL;                      (* 128-Zone automatic thickness profile regulation active *)
    bFlyingSpliceInSequence             : BOOL;                      (* Flying splice turret changeover active *)
    udiSplicePhaseTimer                 : UDINT;                     (* Splice sequence micro-step timer [ms] *)

    (* === ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM TRIP REGISTERS & HYSTERESIS === *)
    (* Process Variable 1: Spiral Die Melt Pressure [bar] *)
    bAlarm_DiePress_HH                  : BOOL;                      (* High-High Trip (HH > 450.0 bar) *)
    bAlarm_DiePress_H                   : BOOL;                      (* High Warning (H > 380.0 bar) *)
    bAlarm_DiePress_L                   : BOOL;                      (* Low Warning (L < 120.0 bar) *)
    bAlarm_DiePress_LL                  : BOOL;                      (* Low-Low Trip (LL < 80.0 bar) *)
    udiAlarmTimer_DiePress_HH           : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_DiePress_H            : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_DiePress_L            : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_DiePress_LL           : UDINT;                     (* On-delay persistence debounce timer [ms] *)

    (* Process Variable 2: Layflat Width Deviation [mm] *)
    bAlarm_Layflat_HH                   : BOOL;                      (* High-High Trip (HH > 2630.0 mm) *)
    bAlarm_Layflat_H                    : BOOL;                      (* High Warning (H > 2610.0 mm) *)
    bAlarm_Layflat_L                    : BOOL;                      (* Low Warning (L < 2590.0 mm) *)
    bAlarm_Layflat_LL                   : BOOL;                      (* Low-Low Trip (LL < 2570.0 mm) *)
    udiAlarmTimer_Layflat_HH            : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_Layflat_H             : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_Layflat_L             : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_Layflat_LL            : UDINT;                     (* On-delay persistence debounce timer [ms] *)

    (* Process Variable 3: Film Thickness Deviation [um] *)
    bAlarm_Thickness_HH                 : BOOL;                      (* High-High Trip (HH > 65.0 um) *)
    bAlarm_Thickness_H                  : BOOL;                      (* High Warning (H > 58.0 um) *)
    bAlarm_Thickness_L                  : BOOL;                      (* Low Warning (L < 42.0 um) *)
    bAlarm_Thickness_LL                 : BOOL;                      (* Low-Low Trip (LL < 35.0 um) *)
    udiAlarmTimer_Thickness_HH          : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_Thickness_H           : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_Thickness_L           : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_Thickness_LL          : UDINT;                     (* On-delay persistence debounce timer [ms] *)

    (* Process Variable 4: 2-Sigma Profile Variation [%] *)
    bAlarm_2Sigma_HH                    : BOOL;                      (* High-High Trip (HH > 5.5 %) *)
    bAlarm_2Sigma_H                     : BOOL;                      (* High Warning (H > 3.8 %) *)
    udiAlarmTimer_2Sigma_HH             : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_2Sigma_H              : UDINT;                     (* On-delay persistence debounce timer [ms] *)

    (* Process Variable 5: Extruder Screw Drive Torque [Nm] *)
    bAlarm_ScrewTorque_HH               : BOOL;                      (* High-High Trip (HH > 1500.0 Nm) *)
    bAlarm_ScrewTorque_H                : BOOL;                      (* High Warning (H > 1250.0 Nm) *)
    udiAlarmTimer_ScrewTorque_HH        : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_ScrewTorque_H         : UDINT;                     (* On-delay persistence debounce timer [ms] *)

    (* Process Variable 6: IBC Differential Pressure [Pa] *)
    bAlarm_IBC_DiffP_HH                 : BOOL;                      (* High-High Trip (HH > 70.0 Pa) *)
    bAlarm_IBC_DiffP_H                  : BOOL;                      (* High Warning (H > 50.0 Pa) *)
    bAlarm_IBC_DiffP_L                  : BOOL;                      (* Low Warning (L < 12.0 Pa) *)
    bAlarm_IBC_DiffP_LL                 : BOOL;                      (* Low-Low Trip (LL < 6.0 Pa) *)
    udiAlarmTimer_IBC_DiffP_HH          : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_IBC_DiffP_H           : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_IBC_DiffP_L           : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_IBC_DiffP_LL          : UDINT;                     (* On-delay persistence debounce timer [ms] *)

    (* Process Variable 7: Frost Line Height [mm] *)
    bAlarm_FLH_HH                       : BOOL;                      (* High-High Trip (HH > 1500.0 mm) *)
    bAlarm_FLH_H                        : BOOL;                      (* High Warning (H > 1250.0 mm) *)
    bAlarm_FLH_L                        : BOOL;                      (* Low Warning (L < 650.0 mm) *)
    bAlarm_FLH_LL                       : BOOL;                      (* Low-Low Trip (LL < 450.0 mm) *)
    udiAlarmTimer_FLH_HH                : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_FLH_H                 : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_FLH_L                 : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_FLH_LL                : UDINT;                     (* On-delay persistence debounce timer [ms] *)

    (* Process Variable 8: Corona Treater Ozone Exhaust [m3/h] *)
    bAlarm_OzoneExhaust_LL              : BOOL;                      (* Low-Low Trip (LL < 350.0 m3/h) *)
    bAlarm_OzoneExhaust_L               : BOOL;                      (* Low Warning (L < 450.0 m3/h) *)
    udiAlarmTimer_Ozone_LL              : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_Ozone_L               : UDINT;                     (* On-delay persistence debounce timer [ms] *)

    (* Process Variable 9: Winder Web Tension Deviation [N] *)
    bAlarm_WinderTension_HH             : BOOL;                      (* High-High Trip (HH > 350.0 N) *)
    bAlarm_WinderTension_H              : BOOL;                      (* High Warning (H > 280.0 N) *)
    bAlarm_WinderTension_L              : BOOL;                      (* Low Warning (L < 120.0 N) *)
    bAlarm_WinderTension_LL             : BOOL;                      (* Low-Low Trip (LL < 80.0 N) *)
    udiAlarmTimer_WinderTension_HH      : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_WinderTension_H       : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_WinderTension_L       : UDINT;                     (* On-delay persistence debounce timer [ms] *)
    udiAlarmTimer_WinderTension_LL      : UDINT;                     (* On-delay persistence debounce timer [ms] *)

    (* === ISO 13849-1 CATEGORY 4 PL e SAFETY SYSTEM INTERNALS === *)
    bSIF_EstopTripped                   : BOOL;                      (* Dual-channel E-stop safety trip state *)
    bSIF_AirRingTripped                 : BOOL;                      (* Air ring overtemp safety trip state *)
    bSIF_DieOverpressTripped            : BOOL;                      (* Die rupture disk safety trip state *)
    bSIF_WinderSafetyTripped            : BOOL;                      (* Winder light curtain / kick-off safety trip *)
    udiSafetyDiscrepancy_Estop          : UDINT;                     (* Dual-channel discrepancy timer [ms] *)
    udiSafetyDiscrepancy_AirRing        : UDINT;                     (* Dual-channel discrepancy timer [ms] *)
    udiSafetyDiscrepancy_Die            : UDINT;                     (* Dual-channel discrepancy timer [ms] *)
    udiSafetyDiscrepancy_Winder         : UDINT;                     (* Dual-channel discrepancy timer [ms] *)

    (* === SCRATCH WORKING REGISTERS & ITERATORS === *)
    iLoopIndex                          : INT;                       (* General primary index iterator *)
    jLoopIndex                          : INT;                       (* General secondary index iterator *)
    kLoopIndex                          : INT;                       (* Horizon / node index iterator *)
    mLoopIndex                          : INT;                       (* Actuator index iterator *)
    rTempSum                            : REAL;                      (* Floating-point accumulator register *)
    rTempDiff                           : REAL;                      (* Floating-point differential register *)
    rTempProduct                        : REAL;                      (* Floating-point multiplier register *)
    rThicknessVariance                  : REAL;                      (* Cross-directional thickness spatial variance *)
    rThicknessMean                      : REAL;                      (* Cross-directional thickness spatial average *)
    rTotalAirRingPower                  : REAL;                      (* Summed power consumption of 128 thermal bolts [kW] *)
    bFirstScanInitialized               : BOOL;                      (* First scan execution memory initialization flag *)
END_VAR
""")

    return "\n".join(parts)

if __name__ == "__main__":
    text = generate_header_and_vars()
    print("Header & VAR block length:", len(text))
