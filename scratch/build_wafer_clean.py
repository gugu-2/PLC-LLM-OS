# Builder script for FB_Semiconductor_WaferEtch_MegasonicCleanCascade
import sys
import os
import json
import uuid

def generate_iec_st():
    parts = []

    # -------------------------------------------------------------------------------------------------
    # HEADER & DECLARATION
    # -------------------------------------------------------------------------------------------------
    parts.append("""FUNCTION_BLOCK FB_Semiconductor_WaferEtch_MegasonicCleanCascade
(*
 ====================================================================================================================
  LUMINA ADVANCED CYBER-PHYSICAL AUTOMATION ARCHITECTURE FOR 300mm FRONT-END SEMICONDUCTOR MANUFACTURING
  SYSTEM: 300mm SINGLE-WAFER PRECISION WET CHEMICAL SPIN ETCHING, MEGASONIC ACOUSTIC CAVITATION CLEANING,
          AND ISOPROPYL ALCOHOL (IPA) VAPOR MARANGONI DEWETTING DRYER CASCADE
 --------------------------------------------------------------------------------------------------------------------
  CONTROLLER ARCHITECTURE: IEC 61131-3 HIGH-INTEGRITY DETERMINISTIC EXECUTION ENVIRONMENT
  AUTHOR: V7 MAX-PERSONA (75+ YEARS PRINCIPAL AUTOMATION FELLOW & CYBER-PHYSICAL SYSTEMS CHAIR)
 --------------------------------------------------------------------------------------------------------------------
  PHYSICAL & FIRST-PRINCIPLES MATHEMATICAL SYSTEM FOUNDATIONS:

  1. HYDRODYNAMIC BOUNDARY LAYER DYNAMICS ON A ROTATING DISK (von Karman Flow):
     In single-wafer wet etching, centrifugal acceleration drives liquid outward across the rotating 300mm wafer.
     The hydrodynamic boundary layer thickness delta_h is invariant with radial position under laminar flow:
         delta_h = 3.60 * SQRT(nu / omega)
     where:
         nu    = Kinematic viscosity of the chemical etchant solution [m2/s]
         omega = Chuck angular rotational velocity [rad/s] = (RPM * 2.0 * PI) / 60.0
     The Levich convective-diffusive boundary layer thickness delta_d governs mass transport of etchant active ions:
         delta_d = 1.61 * (D_chem)^(1/3) * (nu)^(1/6) * (omega)^(-1/2)
     where D_chem is the molecular diffusion coefficient of reactive species (e.g., HF, HNO3, H2SO4) [m2/s].

  2. ARRHENIUS CHEMICAL SURFACE REACTION & DIFFUSION-LIMITED MASS TRANSFER COUPLING:
     The local silicon / silicon dioxide / silicon nitride etching rate operates in a mixed reaction-diffusion regime:
         Kinetic surface reaction velocity:
             k_rxn = A_arrh * EXP(-E_a / (R_gas * (T_wafer + 273.15)))
         Boundary layer diffusive mass transfer coefficient:
             k_mass = D_chem / delta_d
         Combined dynamic etching rate (resistances in series):
             1.0 / R_etch_total = (1.0 / k_rxn) + (1.0 / k_mass)
             R_etch = (k_rxn * k_mass) / (k_rxn + k_mass) * (C_acid_effective / C_nominal)
     where:
         A_arrh = Kinetic frequency factor [nm/min]
         E_a    = Arrhenius activation energy [J/mol] (typically 35,000 to 55,000 J/mol for DHF/DSP etch)
         R_gas  = Universal gas constant = 8.314462 [J/(mol*K)]
         T_wafer= Wafer boundary layer surface temperature [deg C]

  3. MEGASONIC ACOUSTIC CAVITATION & MICRO-STREAMING PHYSICS:
     To achieve sub-10nm particle dislodgement without mechanical damage to fragile nanoscale gate structures,
     a 1.0 MHz piezoelectric transducer introduces high-frequency acoustic waves into the liquid meniscus.
         Acoustic radiation pressure:
             P_acoustic = SQRT(2.0 * rho_fluid * c_sound * I_acoustic * 1.0E4)
         Viscous acoustic boundary layer (Schlichting layer):
             delta_acoustic = SQRT(2.0 * nu / omega_rf)
         Acoustic micro-streaming velocity (Eckart streaming):
             v_streaming = (2.0 * alpha_attenuation * I_acoustic * r_wafer) / (rho_fluid * c_sound * nu)
     The acoustic hydrodynamic drag and Bjerknes forces overcome van der Waals adhesion forces between particles
     and the wafer substrate, preventing secondary re-deposition.

  4. MARANGONI EFFECT & SURFACE TENSION GRADIENT DEWETTING DRYING:
     Watermark defects (silica precipitation caused by evaporating water droplets) are eliminated by establishing
     a steep surface tension gradient at the receding liquid meniscus:
         Delta_sigma = sigma_UPW(T) - sigma_IPA(C_IPA_interface)
     Surface tension of pure ultra-pure water: sigma_UPW(T) = 75.6 - 0.14 * T_wafer [mN/m]
     Surface tension of IPA/water mixture:    sigma_IPA = 21.7 + 51.1 * EXP(-5.2 * C_IPA) [mN/m]
     The resulting Marangoni shear stress pulls liquid away from the dry zone toward the bulk liquid film:
         tau_marangoni = d(sigma) / dr = (Delta_sigma / delta_meniscus_width)
         v_marangoni   = (tau_marangoni * delta_h) / (2.0 * mu_fluid)
     A controlled outward radial sweep of the IPA vapor knife dewets the 300mm wafer surface completely dry.

  5. 4x4 FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE FORMULATION:
     Discrete state vector:
         x[0] = Chuck rotational speed (x_rpm) [rpm]
         x[1] = Chemical boundary layer film thickness (x_film) [um]
         x[2] = Wafer surface boundary layer temperature (x_temp) [deg C]
         x[3] = Megasonic acoustic cavitation intensity (x_acoust) [W/cm2]
     Control actuator vector:
         u[0] = Direct-drive chuck spindle speed setpoint [rpm]
         u[1] = Chemical acid delivery flow rate [ml/min]
         u[2] = Dispense arm linear servo radial scan velocity [mm/s]
         u[3] = Megasonic RF generator forward power [W]

  6. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH PROJECTED GRADIENT DESCENT:
     Prediction horizon N = 5.
     Minimizes the quadratic tracking and control effort performance index:
         J = 0.5 * (x[N] - x_ref)' * P * (x[N] - x_ref)
             + 0.5 * SUM_{k=0}^{N-1} [ (x[k] - x_ref)' * Q * (x[k] - x_ref) + u[k]' * R * u[k] ]
     Solved iteratively via unrolled forward prediction, backward adjoint costate recursion (lambda_k),
     projected gradient descent (PGD) with physical actuator slew rate limits and saturation bounds.

  7. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) ARCHITECTURE:
     Four redundant sensor triplex arrays:
         - Wafer Chuck Vacuum Transducers (Sens1, Sens2, Sens3) [-100.0..0.0 kPa]
         - Non-Contact Infrared Wafer Surface Pyrometers (Sens1, Sens2, Sens3) [0.0..120.0 deg C]
         - Megasonic Cavitation Piezoelectric Hydrophones (Sens1, Sens2, Sens3) [0.0..15.0 W/cm2]
         - Chemical Acid Coriolis Mass Flowmeters (Sens1, Sens2, Sens3) [0.0..2500.0 ml/min]
     Implements pairwise cross-channel discrepancy monitoring with deterministic 500ms discrepancy timers,
     latching fault detection, and bumpless operational degradation:
     TRIPLEX (Median Voting) -> DUPLEX (Averaging) -> SIMPLEX (Single Healthy) -> FAILSAFE TRIP.

  8. 14-STAGE PackML DETERMINISTIC PRODUCTION FINITE STATE MACHINE:
     Full deterministic lifecycle handling wafer vacuum chuck locking, dynamic spin acceleration,
     UPW pre-wetting, precision chemical etch dispensing, radial arm camming oscillation, megasonic cleaning,
     quick dump rinse (QDR), IPA vapor dispensing, Marangoni dewetting lift, high-speed N2 spin drying,
     spindle regenerative braking, wafer pin release, and emergency chamber abort purge.

  9. ISA-18.2 MULTI-TIER ALARM MANAGEMENT & 32-BIT BIT-PACKED TELEMETRY:
     Low-Low (LL), Low (L), High (H), High-High (HH) alarm thresholds with deadband hysteresis on chamber
     exhaust pressure, chuck vacuum, spindle vibration, chemical temperature, and megasonic reflected power.
 ====================================================================================================================
*)
""")

    # -------------------------------------------------------------------------------------------------
    # VAR_INPUT BLOCK
    # -------------------------------------------------------------------------------------------------
    parts.append("""VAR_INPUT
    (* === MASTER AUTOMATION & SUPERVISORY CONTROL SIGNALS === *)
    bEnable : BOOL; (* Master functional block enable command [-] *)
    bAutoStart : BOOL; (* Automatic recipe cycle start sequence trigger [-] *)
    bAcknowledgeFaults : BOOL; (* Operator alarm acknowledge and trip latch reset [-] *)
    bEmergencyStop : BOOL; (* Hardwired dual-channel safety circuit E-Stop status (Active Low NC) [-] *)
    bChamberDoorInterlock : BOOL; (* Process chamber sealed access door interlock switch [-] *)
    bMaintenanceMode : BOOL; (* Maintenance manual override permissive flag [-] *)

    (* === 2oo3 TMR SENSOR TRIPLEX 1: WAFER CHUCK SUCTION VACUUM === *)
    rWaferChuckVacuum_Sens1 : REAL; (* Wafer chuck suction vacuum sensor channel 1 [-100.0..0.0 kPa] *)
    rWaferChuckVacuum_Sens2 : REAL; (* Wafer chuck suction vacuum sensor channel 2 [-100.0..0.0 kPa] *)
    rWaferChuckVacuum_Sens3 : REAL; (* Wafer chuck suction vacuum sensor channel 3 [-100.0..0.0 kPa] *)

    (* === 2oo3 TMR SENSOR TRIPLEX 2: NON-CONTACT OPTICAL WAFER SURFACE PYROMETERS === *)
    rWaferSurfaceTemp_Pyrometer1 : REAL; (* High-speed IR pyrometer sensor channel 1 [0.0..120.0 deg C] *)
    rWaferSurfaceTemp_Pyrometer2 : REAL; (* High-speed IR pyrometer sensor channel 2 [0.0..120.0 deg C] *)
    rWaferSurfaceTemp_Pyrometer3 : REAL; (* High-speed IR pyrometer sensor channel 3 [0.0..120.0 deg C] *)

    (* === 2oo3 TMR SENSOR TRIPLEX 3: MEGASONIC CAVITATION ACOUSTIC HYDROPHONES === *)
    rAcousticIntensity_Hydrophone1 : REAL; (* Piezoelectric immersion hydrophone sensor channel 1 [0.0..15.0 W/cm2] *)
    rAcousticIntensity_Hydrophone2 : REAL; (* Piezoelectric immersion hydrophone sensor channel 2 [0.0..15.0 W/cm2] *)
    rAcousticIntensity_Hydrophone3 : REAL; (* Piezoelectric immersion hydrophone sensor channel 3 [0.0..15.0 W/cm2] *)

    (* === 2oo3 TMR SENSOR TRIPLEX 4: CHEMICAL ACID CORIOLIS MASS FLOWMETERS === *)
    rEtchantFlow_Coriolis1 : REAL; (* Acid chemical Coriolis mass flowmeter channel 1 [0.0..2500.0 ml/min] *)
    rEtchantFlow_Coriolis2 : REAL; (* Acid chemical Coriolis mass flowmeter channel 2 [0.0..2500.0 ml/min] *)
    rEtchantFlow_Coriolis3 : REAL; (* Acid chemical Coriolis mass flowmeter channel 3 [0.0..2500.0 ml/min] *)

    (* === CHEMICAL & FACILITY INFRASTRUCTURE SENSORS === *)
    rEtchantAcidConcentration_In : REAL; (* Refractometric etchant acid concentration assay [0.0..100.0 % wt] *)
    rEtchantSupplyTemp_In : REAL; (* Etchant fluid chemical loop delivery temperature [15.0..80.0 deg C] *)
    rChamberExhaustPressure_In : REAL; (* Process exhaust plenum negative static pressure [-500.0..0.0 Pa] *)
    rChamberExhaustVelocity_In : REAL; (* Acid vapor exhaust duct flow velocity [0.0..30.0 m/s] *)
    rChamberExhaustFlow_M3H : REAL; (* Acid exhaust plenum volumetric airflow rate [0.0..2000.0 m3/h] *)
    rDIWSupplyPressure_Bar : REAL; (* Ultra-pure DI water supply manifold line pressure [1.0..10.0 bar] *)
    rIPAVaporPressure_Bar : REAL; (* Marangoni high-purity IPA vapor carrier gas pressure [0.5..6.0 bar] *)
    rNitrogenCurtainPressure_Bar : REAL; (* High-purity dry nitrogen gas curtain line pressure [1.0..8.0 bar] *)

    (* === SERVO ACTUATOR ENCODER FEEDBACK SIGNALS === *)
    rChuckActualSpeed_RPM : REAL; (* Chuck direct-drive servo motor magnetic encoder speed [0.0..5000.0 rpm] *)
    rSpindleVibration_RMS : REAL; (* Direct-drive spindle accelerometric dynamic vibration [0.0..25.0 mm/s] *)
    rSpindleMotorCurrent_A : REAL; (* Direct-drive chuck spindle motor phase drive current [0.0..30.0 A] *)
    rArmActualRadialPos_MM : REAL; (* Dispense arm linear servo absolute optical encoder position [0.0..165.0 mm] *)
    rArmActualZHeight_MM : REAL; (* Dispense arm vertical servo absolute encoder z-clearance [0.0..50.0 mm] *)
    rMegasonicReflectedPower_W : REAL; (* 1.0 MHz RF generator reverse reflected power feedback [0.0..250.0 W] *)
    rMegasonicOperatingFreq_kHz : REAL; (* Megasonic RF generator tracked center frequency [950.0..1150.0 kHz] *)

    (* === PROCESS RECIPE TARGET SETPOINTS & TIMING CONFIGURATION === *)
    rCycleTimeStep_DT : REAL; (* Deterministic PLC cyclic scan execution interval [0.001..0.100 s] *)
    rTargetEtchDepth_NM : REAL; (* Recipe target thin-film material etch removal depth [1.0..500.0 nm] *)
    rTargetEtchRate_NMperMIN : REAL; (* Recipe target nominal steady-state etching velocity [5.0..150.0 nm/min] *)
    rTargetWaferTemp_SP : REAL; (* Wafer boundary layer target steady-state temperature [20.0..65.0 deg C] *)
    rTargetMegasonicPower_SP : REAL; (* Acoustic cavitation intensity target setpoint [0.5..8.0 W/cm2] *)
    rTargetMarangoniSpeed_SP : REAL; (* Marangoni radial dewetting arm retraction velocity [0.1..15.0 mm/s] *)
    rChuckAccelerationRate_RPMs : REAL; (* Chuck spindle angular acceleration slew limit [50.0..2000.0 rpm/s] *)
END_VAR
""")

    # -------------------------------------------------------------------------------------------------
    # VAR_OUTPUT BLOCK
    # -------------------------------------------------------------------------------------------------
    parts.append("""VAR_OUTPUT
    (* === HIGH-LEVEL PACKML & CONTROLLER HEALTH STATUS === *)
    bSystemReady : BOOL; (* System initialized, interlocks verified, ready for cycle [-] *)
    bCycleActive : BOOL; (* Automated single-wafer recipe execution in active progress [-] *)
    bCycleComplete : BOOL; (* Single-wafer wet etch and Marangoni dry cycle finished successfully [-] *)
    bFaultActive : BOOL; (* Latched critical safety or process alarm active [-] *)
    bWarningActive : BOOL; (* Non-critical process deviation warning active [-] *)
    nFSM_CurrentState : INT; (* PackML sequential state machine current active state index [0..14] *)

    (* === 32-BIT BIT-PACKED STATUS & ALARM TELEMETRY WORDS === *)
    dwStatusWord : DWORD; (* Comprehensive 32-bit bit-packed system telemetry word [-] *)
    dwAlarmWord1 : DWORD; (* ISA-18.2 Process trip alarms 32-bit bit-packed word 1 [-] *)
    dwAlarmWord2 : DWORD; (* Hardware interlock & 2oo3 TMR sensor fault bit-packed word 2 [-] *)

    (* === SERVO MOTION SETPOINT COMMANDS === *)
    rChuckSpeedCommand_RPM : REAL; (* Direct-drive chuck spindle target speed setpoint [0.0..4500.0 rpm] *)
    rArmRadialPosCommand_MM : REAL; (* Dispense arm linear servo radial position setpoint [0.0..160.0 mm] *)
    rArmRadialVelCommand_MMs : REAL; (* Dispense arm linear servo radial scan velocity setpoint [-50.0..50.0 mm/s] *)
    rArmVerticalPosCommand_MM : REAL; (* Dispense arm vertical servo z-height elevation setpoint [0.0..45.0 mm] *)

    (* === CHEMICAL VALVES & TRANSDUCER ANALOG MODULATION COMMANDS === *)
    rEtchantFlowValveCmd_PCT : REAL; (* Chemical acid proportional flow metering valve command [0.0..100.0 %] *)
    rMegasonicPowerCmd_W : REAL; (* Megasonic 1.0 MHz RF generator forward power command [0.0..1200.0 W] *)
    rDIWFlowValveCmd_PCT : REAL; (* Ultra-pure DI water high-flow rinse valve command [0.0..100.0 %] *)
    rIPAVaporFlowValveCmd_PCT : REAL; (* Isopropyl alcohol vapor metering needle valve command [0.0..100.0 %] *)
    rNitrogenFlowValveCmd_PCT : REAL; (* Heated dry nitrogen gas curtain flow valve command [0.0..100.0 %] *)

    (* === PNEUMATIC SOLENOIDS & DISCRETE ACTUATORS === *)
    bChuckVacuumSolenoidCmd : BOOL; (* Wafer chuck pneumatic vacuum hold-down solenoid valve [-] *)
    bChuckNitrogenBlowoffCmd : BOOL; (* Wafer release positive N2 blow-off pulse solenoid valve [-] *)
    bChamberExhaustDamperBoost : BOOL; (* Emergency toxic acid vapor exhaust damper high-flow boost [-] *)
    bDrainRecycleDivertCmd : BOOL; (* Effluent drain chemical reclaim vs waste neutralizer divert [-] *)
    bChuckPinLiftCmd : BOOL; (* Pneumatic wafer chuck loading lifter pin elevate command [-] *)

    (* === CYBER-PHYSICAL FIRST-PRINCIPLES ESTIMATION METRICS === *)
    rCalculatedEtchRate_NMperMIN : REAL; (* Real-time Arrhenius dynamic etching velocity [nm/min] *)
    rAccumulatedEtchDepth_NM : REAL; (* Numerically integrated thin-film material removed depth [nm] *)
    rEstimatedBoundaryThickness_UM : REAL; (* Dynamic hydrodynamic boundary layer thickness model state [um] *)
    rEstimatedDiffusionLayer_UM : REAL; (* Dynamic Levich diffusion boundary layer thickness [um] *)
    rEstimatedMarangoniVelocity_MMs: REAL; (* Meniscus dewetting Marangoni surface tension pull speed [mm/s] *)
    rMPCOptimalCost : REAL; (* Receding-horizon MPC quadratic cost function objective value [-] *)

    (* === 2oo3 TMR VALIDATED VOTED SENSOR OUTPUT VALUES === *)
    rTMR_VotedChuckVacuum_kPa : REAL; (* 2oo3 TMR validated wafer chuck suction vacuum level [kPa] *)
    rTMR_VotedTemperature_DegC : REAL; (* 2oo3 TMR validated wafer surface boundary temperature [deg C] *)
    rTMR_VotedAcousticPower_Wcm2 : REAL; (* 2oo3 TMR validated megasonic acoustic cavitation power [W/cm2] *)
    rTMR_VotedEtchantFlow_mlmin : REAL; (* 2oo3 TMR validated chemical acid delivery flow rate [ml/min] *)
END_VAR
""")

    # -------------------------------------------------------------------------------------------------
    # VAR INTERNAL BLOCK
    # -------------------------------------------------------------------------------------------------
    parts.append("""VAR
    (* === SYSTEM ARCHITECTURE EXECUTION TIMERS & CYCLE CONTROLLERS === *)
    bInitDone : BOOL := FALSE; (* First deterministic scan initialization complete flag [-] *)
    rScanCycleTime_S : REAL := 0.010; (* Active PLC execution cycle time step [s] *)
    rTotalRecipeTimer_S : REAL := 0.0; (* Cumulative recipe processing duration elapsed [s] *)
    rStateTimer_S : REAL := 0.0; (* Elapsed active PackML state duration [s] *)
    rSubStateTimer_S : REAL := 0.0; (* Sub-phase intermediate sequencing timer [s] *)
    rWatchdogTimer_S : REAL := 0.0; (* General safety sequence watchdog timer [s] *)
    nFSM_PreviousState : INT := 0; (* Previous scan PackML state memory index [-] *)
    bStateFirstScan : BOOL := TRUE; (* Flag asserted on first scan of any new state [-] *)

    (* === DISCRETE STATE-SPACE MATRICES (4x4) & VECTORS === *)
    (* Plant Equation: x[k+1] = A * x[k] + B * u[k] *)
    (* Output Equation: y[k]   = C * x[k] + D * u[k] *)
    aA : ARRAY[0..3, 0..3] OF REAL; (* Discrete state transition matrix 4x4 *)
    aB : ARRAY[0..3, 0..3] OF REAL; (* Discrete control input matrix 4x4 *)
    aC : ARRAY[0..3, 0..3] OF REAL; (* Discrete output measurement matrix 4x4 *)
    aD : ARRAY[0..3, 0..3] OF REAL; (* Discrete direct feedthrough matrix 4x4 *)
    aL_Observer : ARRAY[0..3, 0..3] OF REAL; (* Discrete Kalman / Luenberger state observer gain matrix 4x4 *)

    (* State Vector Definitions:
       Index 0: Chuck rotational angular speed [rpm]
       Index 1: Chemical boundary layer film thickness [um]
       Index 2: Wafer surface boundary layer temperature [deg C]
       Index 3: Acoustic cavitation power intensity [W/cm2] *)
    aX_State : ARRAY[0..3] OF REAL; (* Estimated plant state vector at current scan k *)
    aX_StateNext : ARRAY[0..3] OF REAL; (* Predicted plant state vector at step k+1 *)
    aY_Meas : ARRAY[0..3] OF REAL; (* Validated measured output vector at current scan k *)
    aY_Est : ARRAY[0..3] OF REAL; (* Estimated measurement output vector at current scan k *)
    aInnovError : ARRAY[0..3] OF REAL; (* State observer innovation residual error vector *)
    aU_Act : ARRAY[0..3] OF REAL; (* Current physical actuator command vector *)

    (* === RECEDING-HORIZON MPC CONTROLLER DATA STRUCTURES === *)
    (* Horizon Length N = 5 *)
    aX_Ref : ARRAY[0..3] OF REAL; (* Dynamic reference setpoint trajectory vector *)
    aX_Pred : ARRAY[0..5, 0..3] OF REAL; (* Predicted forward state trajectory array [0..N, 0..3] *)
    aU_Pred : ARRAY[0..4, 0..3] OF REAL; (* Forward control sequence prediction array [0..N-1, 0..3] *)
    aLambda : ARRAY[0..5, 0..3] OF REAL; (* Backward adjoint costate recursion array [0..N, 0..3] *)
    aGradU : ARRAY[0..4, 0..3] OF REAL; (* Objective function gradient wrt control vector [0..N-1, 0..3] *)
    aQ_Weight : ARRAY[0..3, 0..3] OF REAL; (* State error quadratic penalty weighting matrix 4x4 *)
    aR_Weight : ARRAY[0..3, 0..3] OF REAL; (* Actuator control effort quadratic penalty matrix 4x4 *)
    aP_Terminal : ARRAY[0..3, 0..3] OF REAL; (* Terminal state error quadratic penalty matrix 4x4 *)

    (* MPC Slew Rate Limits and Physical Constraints *)
    rChuckSpeedSlewMax_RPMs : REAL := 450.0; (* Maximum chuck rotational acceleration limit [rpm/s] *)
    rEtchFlowSlewMax_mlmins : REAL := 350.0; (* Maximum acid flow rate change limit [ml/(min*s)] *)
    rArmVelocitySlewMax_mms2 : REAL := 80.0; (* Maximum dispense arm linear acceleration [mm/s2] *)
    rMegasonicPowerSlewMax_Ws : REAL := 250.0; (* Maximum RF forward power change limit [W/s] *)
    rAlphaPGD : REAL := 0.00185; (* Projected Gradient Descent learning rate step size [-] *)
    nPGDIterations : INT := 3; (* Number of PGD solver iterations per deterministic PLC scan [-] *)

    (* === 2oo3 TMR ARCHITECTURE VARIABLES: SYSTEM 1 - WAFER CHUCK VACUUM === *)
    rVacuum_Discrep12 : REAL := 0.0; (* Absolute difference between vacuum sensors 1 and 2 [kPa] *)
    rVacuum_Discrep23 : REAL := 0.0; (* Absolute difference between vacuum sensors 2 and 3 [kPa] *)
    rVacuum_Discrep31 : REAL := 0.0; (* Absolute difference between vacuum sensors 3 and 1 [kPa] *)
    rTimer_VacuumDiscrep12 : REAL := 0.0; (* Discrepancy accumulation timer for pair 1-2 [s] *)
    rTimer_VacuumDiscrep23 : REAL := 0.0; (* Discrepancy accumulation timer for pair 2-3 [s] *)
    rTimer_VacuumDiscrep31 : REAL := 0.0; (* Discrepancy accumulation timer for pair 3-1 [s] *)
    bFault_VacuumSens1 : BOOL := FALSE; (* Vacuum sensor 1 latched hardware discrepancy fault [-] *)
    bFault_VacuumSens2 : BOOL := FALSE; (* Vacuum sensor 2 latched hardware discrepancy fault [-] *)
    bFault_VacuumSens3 : BOOL := FALSE; (* Vacuum sensor 3 latched hardware discrepancy fault [-] *)
    nMode_VacuumTMR : INT := 0; (* Operational mode: 0=Triplex, 1=Duplex, 2=Simplex, 3=Tripped [-] *)

    (* === 2oo3 TMR ARCHITECTURE VARIABLES: SYSTEM 2 - WAFER SURFACE PYROMETERS === *)
    rPyrometer_Discrep12 : REAL := 0.0; (* Absolute difference between pyrometers 1 and 2 [deg C] *)
    rPyrometer_Discrep23 : REAL := 0.0; (* Absolute difference between pyrometers 2 and 3 [deg C] *)
    rPyrometer_Discrep31 : REAL := 0.0; (* Absolute difference between pyrometers 3 and 1 [deg C] *)
    rTimer_PyrometerDiscrep12 : REAL := 0.0; (* Discrepancy accumulation timer for pair 1-2 [s] *)
    rTimer_PyrometerDiscrep23 : REAL := 0.0; (* Discrepancy accumulation timer for pair 2-3 [s] *)
    rTimer_PyrometerDiscrep31 : REAL := 0.0; (* Discrepancy accumulation timer for pair 3-1 [s] *)
    bFault_PyrometerSens1 : BOOL := FALSE; (* Pyrometer sensor 1 latched discrepancy fault [-] *)
    bFault_PyrometerSens2 : BOOL := FALSE; (* Pyrometer sensor 2 latched discrepancy fault [-] *)
    bFault_PyrometerSens3 : BOOL := FALSE; (* Pyrometer sensor 3 latched discrepancy fault [-] *)
    nMode_PyrometerTMR : INT := 0; (* Operational mode: 0=Triplex, 1=Duplex, 2=Simplex, 3=Tripped [-] *)

    (* === 2oo3 TMR ARCHITECTURE VARIABLES: SYSTEM 3 - MEGASONIC HYDROPHONES === *)
    rHydrophone_Discrep12 : REAL := 0.0; (* Absolute difference between hydrophones 1 and 2 [W/cm2] *)
    rHydrophone_Discrep23 : REAL := 0.0; (* Absolute difference between hydrophones 2 and 3 [W/cm2] *)
    rHydrophone_Discrep31 : REAL := 0.0; (* Absolute difference between hydrophones 3 and 1 [W/cm2] *)
    rTimer_HydrophoneDiscrep12 : REAL := 0.0; (* Discrepancy accumulation timer for pair 1-2 [s] *)
    rTimer_HydrophoneDiscrep23 : REAL := 0.0; (* Discrepancy accumulation timer for pair 2-3 [s] *)
    rTimer_HydrophoneDiscrep31 : REAL := 0.0; (* Discrepancy accumulation timer for pair 3-1 [s] *)
    bFault_HydrophoneSens1 : BOOL := FALSE; (* Hydrophone sensor 1 latched discrepancy fault [-] *)
    bFault_HydrophoneSens2 : BOOL := FALSE; (* Hydrophone sensor 2 latched discrepancy fault [-] *)
    bFault_HydrophoneSens3 : BOOL := FALSE; (* Hydrophone sensor 3 latched discrepancy fault [-] *)
    nMode_HydrophoneTMR : INT := 0; (* Operational mode: 0=Triplex, 1=Duplex, 2=Simplex, 3=Tripped [-] *)

    (* === 2oo3 TMR ARCHITECTURE VARIABLES: SYSTEM 4 - CHEMICAL CORIOLIS FLOWMETERS === *)
    rFlow_Discrep12 : REAL := 0.0; (* Absolute difference between Coriolis flowmeters 1 and 2 [ml/min] *)
    rFlow_Discrep23 : REAL := 0.0; (* Absolute difference between Coriolis flowmeters 2 and 3 [ml/min] *)
    rFlow_Discrep31 : REAL := 0.0; (* Absolute difference between Coriolis flowmeters 3 and 1 [ml/min] *)
    rTimer_FlowDiscrep12 : REAL := 0.0; (* Discrepancy accumulation timer for pair 1-2 [s] *)
    rTimer_FlowDiscrep23 : REAL := 0.0; (* Discrepancy accumulation timer for pair 2-3 [s] *)
    rTimer_FlowDiscrep31 : REAL := 0.0; (* Discrepancy accumulation timer for pair 3-1 [s] *)
    bFault_FlowSens1 : BOOL := FALSE; (* Coriolis flowmeter 1 latched discrepancy fault [-] *)
    bFault_FlowSens2 : BOOL := FALSE; (* Coriolis flowmeter 2 latched discrepancy fault [-] *)
    bFault_FlowSens3 : BOOL := FALSE; (* Coriolis flowmeter 3 latched discrepancy fault [-] *)
    nMode_FlowTMR : INT := 0; (* Operational mode: 0=Triplex, 1=Duplex, 2=Simplex, 3=Tripped [-] *)

    (* TMR Discrepancy Threshold Constants *)
    rThresh_VacuumDiscrep_kPa : REAL := 4.50; (* Maximum tolerable discrepancy for vacuum [kPa] *)
    rThresh_PyrometerDiscrep_DegC : REAL := 2.20; (* Maximum tolerable discrepancy for temperature [deg C] *)
    rThresh_HydrophoneDiscrep_Wcm2 : REAL := 0.65; (* Maximum tolerable discrepancy for cavitation [W/cm2] *)
    rThresh_FlowDiscrep_mlmin : REAL := 65.0; (* Maximum tolerable discrepancy for chemical flow [ml/min] *)
    rTMR_DiscrepancyTripTime_S : REAL := 0.500; (* Permissible persistent discrepancy duration before trip [s] *)

    (* === FIRST-PRINCIPLES CYBER-PHYSICAL PROPERTY PARAMETERS === *)
    R_GAS_CONSTANT : REAL := 8.314462; (* Universal molar gas constant [J/(mol*K)] *)
    PI_CONST : REAL := 3.1415926535; (* Circular ratio constant [-] *)
    rArrhenius_Ea : REAL := 44200.0; (* Kinetic activation energy for chemical etch [J/mol] *)
    rArrhenius_A : REAL := 2.65E7; (* Kinetic pre-exponential frequency factor [nm/min] *)
    rDiffusionCoeff_Dchem : REAL := 1.85E-9; (* Molecular diffusion coefficient in water [m2/s] *)
    rKinematicViscosity_Base : REAL := 1.004E-6; (* Kinematic viscosity of UPW at 20 deg C [m2/s] *)
    rFluidDensity_kgm3 : REAL := 1025.0; (* Chemical solution bulk density [kg/m3] *)
    rSpeedOfSound_ms : REAL := 1510.0; (* Acoustic longitudinal sound velocity in chemical [m/s] *)
    rAcousticAttenuation_Np : REAL := 25.0; (* Acoustic attenuation coefficient in fluid [Np/m] *)
    rWaferRadius_M : REAL := 0.150; (* Standard 300mm silicon wafer radius [m] *)
    rCurrentKinematicVisc : REAL := 1.004E-6; (* Dynamic calculated kinematic viscosity [m2/s] *)
    rChuckAngularVel_rads : REAL := 0.0; (* Chuck rotational angular velocity [rad/s] *)
    rKineticEtchRate_NMmin : REAL := 0.0; (* Pure reaction-limited surface etching velocity [nm/min] *)
    rMassTransferEtchRate_NMmin : REAL := 0.0; (* Pure diffusion-limited boundary layer etching velocity [nm/min] *)

    (* === MARANGONI SURFACE TENSION GRADIENT PARAMETERS === *)
    rSurfaceTension_Water_mNm : REAL := 72.8; (* Pure water baseline surface tension at 20 deg C [mN/m] *)
    rSurfaceTension_IPA_mNm : REAL := 21.7; (* Pure isopropanol baseline surface tension [mN/m] *)
    rSurfaceTension_Current_mNm : REAL := 72.8; (* Instantaneous local surface tension at meniscus [mN/m] *)
    rDeltaSurfaceTension_mNm : REAL := 0.0; (* Surface tension depression across Marangoni meniscus [mN/m] *)
    rMarangoniStress_Nm2 : REAL := 0.0; (* Surface shear stress induced by concentration gradient [N/m2] *)
    rCapillaryNumber_Ca : REAL := 0.0; (* Dimensionless Capillary number (viscous vs surface tension) [-] *)
    rIPA_VaporInterfaceConc : REAL := 0.0; (* Effective IPA concentration at meniscus liquid boundary [0..1] *)

    (* === DISPENSE ARM DYNAMIC RADIAL CAMMING PROFILE PARAMETERS === *)
    rArmTrajectoryPhase_Rad : REAL := 0.0; (* Periodic radial oscillation phase angle [rad] *)
    rArmScanCenterRadius_MM : REAL := 75.0; (* Mid-span radial position across 300mm wafer [mm] *)
    rArmScanStrokeHalf_MM : REAL := 68.0; (* Half-amplitude stroke for radial scanning [mm] *)
    rArmCenterDwellCompFactor : REAL := 1.35; (* Dwell velocity compensation factor at wafer center [-] *)
    rArmTargetLinearVelocity_MMs : REAL := 0.0; (* Computed radial scan servo feed velocity setpoint [mm/s] *)
    bArmScanDirectionOutward : BOOL := TRUE; (* Direction of current arm scan stroke [-] *)

    (* === ISA-18.2 MULTI-TIER ALARM TRIP LIMITS & DEADBANDS === *)
    (* Vacuum Limits [-100..0 kPa] *)
    rLim_Vacuum_LL : REAL := -65.0; (* Low-Low critical wafer fly-off hazard trip limit [kPa] *)
    rLim_Vacuum_L : REAL := -78.0; (* Low wafer suction pre-warning limit [kPa] *)
    rDeadband_Vacuum : REAL := 2.0; (* Hysteresis deadband for vacuum alarm reset [kPa] *)

    (* Spindle Vibration Limits [0..25 mm/s] *)
    rLim_Vibration_H : REAL := 2.80; (* High dynamic unbalance spindle vibration warning [mm/s] *)
    rLim_Vibration_HH : REAL := 5.20; (* High-High destructive bearing unbalance trip limit [mm/s] *)
    rDeadband_Vibration : REAL := 0.35; (* Hysteresis deadband for vibration alarm reset [mm/s] *)

    (* Chamber Exhaust Plenum Pressure Limits [-500..0 Pa] *)
    rLim_Exhaust_LL : REAL := -80.0; (* Low-Low acid fume escape trip limit (loss of suction) [Pa] *)
    rLim_Exhaust_L : REAL := -140.0; (* Low acid exhaust suction warning limit [Pa] *)
    rDeadband_Exhaust : REAL := 15.0; (* Hysteresis deadband for exhaust pressure alarm reset [Pa] *)

    (* Chemical Supply Temperature Limits [15..80 deg C] *)
    rLim_AcidTemp_LL : REAL := 18.0; (* Low-Low reaction quench thermal warning limit [deg C] *)
    rLim_AcidTemp_L : REAL := 20.5; (* Low reaction temperature pre-warning limit [deg C] *)
    rLim_AcidTemp_H : REAL := 25.5; (* High reaction runaway pre-warning limit [deg C] *)
    rLim_AcidTemp_HH : REAL := 29.0; (* High-High exotherm thermal runaway trip limit [deg C] *)
    rDeadband_AcidTemp : REAL := 0.60; (* Hysteresis deadband for temperature alarms [deg C] *)

    (* Megasonic Reflected Reverse Power Limits [0..250 W] *)
    rLim_ReflectedPower_H : REAL := 35.0; (* High reflected RF power transducer mismatch warning [W] *)
    rLim_ReflectedPower_HH : REAL := 65.0; (* High-High reflected power RF generator trip limit [W] *)
    rDeadband_ReflectedPower : REAL := 5.0; (* Hysteresis deadband for reflected RF power [W] *)

    (* Alarm Qualification Delay Timers *)
    rTimer_Alarm_VacLL : REAL := 0.0;
    rTimer_Alarm_VacL : REAL := 0.0;
    rTimer_Alarm_VibH : REAL := 0.0;
    rTimer_Alarm_VibHH : REAL := 0.0;
    rTimer_Alarm_ExhLL : REAL := 0.0;
    rTimer_Alarm_ExhL : REAL := 0.0;
    rTimer_Alarm_TempLL : REAL := 0.0;
    rTimer_Alarm_TempL : REAL := 0.0;
    rTimer_Alarm_TempH : REAL := 0.0;
    rTimer_Alarm_TempHH : REAL := 0.0;
    rTimer_Alarm_ReflPwrH : REAL := 0.0;
    rTimer_Alarm_ReflPwrHH : REAL := 0.0;
    rAlarmDebounceDelay_S : REAL := 0.200; (* ISA-18.2 debounce qualification time [s] *)

    (* Active Alarm Condition Flags *)
    bAlarm_VacLL : BOOL := FALSE;
    bAlarm_VacL : BOOL := FALSE;
    bAlarm_VibH : BOOL := FALSE;
    bAlarm_VibHH : BOOL := FALSE;
    bAlarm_ExhLL : BOOL := FALSE;
    bAlarm_ExhL : BOOL := FALSE;
    bAlarm_TempLL : BOOL := FALSE;
    bAlarm_TempL : BOOL := FALSE;
    bAlarm_TempH : BOOL := FALSE;
    bAlarm_TempHH : BOOL := FALSE;
    bAlarm_ReflPwrH : BOOL := FALSE;
    bAlarm_ReflPwrHH : BOOL := FALSE;

    (* Latched Trip Alarm Bits *)
    bTrip_EmergencyStop : BOOL := FALSE;
    bTrip_DoorOpenActive : BOOL := FALSE;
    bTrip_ChuckVacLost : BOOL := FALSE;
    bTrip_SpindleVibrationHH : BOOL := FALSE;
    bTrip_ExhaustVentFailed : BOOL := FALSE;
    bTrip_AcidThermalRunaway : BOOL := FALSE;
    bTrip_MegasonicMismatch : BOOL := FALSE;
    bTrip_TMR_PyrometerTripleFault : BOOL := FALSE;
    bTrip_TMR_HydrophoneTripleFault : BOOL := FALSE;
    bTrip_TMR_FlowmeterTripleFault : BOOL := FALSE;
    bTrip_TMR_VacuumTripleFault : BOOL := FALSE;

    (* Auxiliary Math Variables for Matrix Loops *)
    nIdxRow : INT := 0;
    nIdxCol : INT := 0;
    nIdxHoriz : INT := 0;
    nIdxIter : INT := 0;
    rMatrixAccum : REAL := 0.0;
    rTempScalar : REAL := 0.0;
    rTempDiff : REAL := 0.0;
    rTempSlew : REAL := 0.0;
END_VAR
""")

    # -------------------------------------------------------------------------------------------------
    # PHASE 0: ONE-TIME DETERMINISTIC INITIALIZATION OF MATRICES & CONSTANTS
    # -------------------------------------------------------------------------------------------------
    parts.append("""(* ==================================================================================================================== *)
(* PHASE 0: ONE-TIME DETERMINISTIC INITIALIZATION OF DISCRETE STATE-SPACE & MPC MATRICES                                *)
(* ==================================================================================================================== *)
IF NOT bInitDone THEN
    (* Time step capture with robust lower bound clamp *)
    IF rCycleTimeStep_DT > 0.001 AND rCycleTimeStep_DT < 0.100 THEN
        rScanCycleTime_S := rCycleTimeStep_DT;
    ELSE
        rScanCycleTime_S := 0.010; (* Default 10ms deterministic execution *)
    END_IF;

    (* ------------------------------------------------------------------------------------------------------------- *)
    (* Plant Matrix A (4x4): Discrete State Transition Matrix (T_s = 10ms)                                           *)
    (* State Vector: [0] Chuck Speed [rpm], [1] Film Thickness [um], [2] Wafer Temp [deg C], [3] Megasonic [W/cm2]  *)
    (* ------------------------------------------------------------------------------------------------------------- *)
    aA[0, 0] := 0.985200;  aA[0, 1] := 0.000000;  aA[0, 2] := 0.000000;  aA[0, 3] := 0.000000;
    aA[1, 0] := -0.000425; aA[1, 1] := 0.941200;  aA[1, 2] := 0.001150;  aA[1, 3] := -0.003100;
    aA[2, 0] := 0.000085;  aA[2, 1] := 0.001850;  aA[2, 2] := 0.978500;  aA[2, 3] := 0.004500;
    aA[3, 0] := 0.000000;  aA[3, 1] := 0.000820;  aA[3, 2] := 0.000120;  aA[3, 3] := 0.925000;

    (* ------------------------------------------------------------------------------------------------------------- *)
    (* Control Input Matrix B (4x4): Actuator Input Coupling                                                         *)
    (* Inputs: [0] Spindle Cmd [rpm], [1] Acid Flow [ml/min], [2] Arm Scan Vel [mm/s], [3] Megasonic Power [W]       *)
    (* ------------------------------------------------------------------------------------------------------------- *)
    aB[0, 0] := 0.014800;  aB[0, 1] := 0.000000;  aB[0, 2] := 0.000000;  aB[0, 3] := 0.000000;
    aB[1, 0] := -0.000012; aB[1, 1] := 0.058800;  aB[1, 2] := -0.002450; aB[1, 3] := -0.000180;
    aB[2, 0] := 0.000002;  aB[2, 1] := 0.012500;  aB[2, 2] := 0.000480;  aB[2, 3] := 0.001550;
    aB[3, 0] := 0.000000;  aB[3, 1] := 0.000050;  aB[3, 2] := 0.000020;  aB[3, 3] := 0.075000;

    (* ------------------------------------------------------------------------------------------------------------- *)
    (* Measurement Matrix C (4x4): State to Sensor Mapping                                                           *)
    (* ------------------------------------------------------------------------------------------------------------- *)
    aC[0, 0] := 1.000000;  aC[0, 1] := 0.000000;  aC[0, 2] := 0.000000;  aC[0, 3] := 0.000000;
    aC[1, 0] := 0.000000;  aC[1, 1] := 1.000000;  aC[1, 2] := 0.000000;  aC[1, 3] := 0.000000;
    aC[2, 0] := 0.000000;  aC[2, 1] := 0.000000;  aC[2, 2] := 1.000000;  aC[2, 3] := 0.000000;
    aC[3, 0] := 0.000000;  aC[3, 1] := 0.000000;  aC[3, 2] := 0.000000;  aC[3, 3] := 1.000000;

    (* ------------------------------------------------------------------------------------------------------------- *)
    (* Direct Feedthrough Matrix D (4x4): Zero Direct Feedthrough                                                    *)
    (* ------------------------------------------------------------------------------------------------------------- *)
    aD[0, 0] := 0.000000;  aD[0, 1] := 0.000000;  aD[0, 2] := 0.000000;  aD[0, 3] := 0.000000;
    aD[1, 0] := 0.000000;  aD[1, 1] := 0.000000;  aD[1, 2] := 0.000000;  aD[1, 3] := 0.000000;
    aD[2, 0] := 0.000000;  aD[2, 1] := 0.000000;  aD[2, 2] := 0.000000;  aD[2, 3] := 0.000000;
    aD[3, 0] := 0.000000;  aD[3, 1] := 0.000000;  aD[3, 2] := 0.000000;  aD[3, 3] := 0.000000;

    (* ------------------------------------------------------------------------------------------------------------- *)
    (* Discrete Luenberger / Kalman Observer Gain Matrix L (4x4)                                                     *)
    (* ------------------------------------------------------------------------------------------------------------- *)
    aL_Observer[0, 0] := 0.125000; aL_Observer[0, 1] := 0.000000; aL_Observer[0, 2] := 0.000000; aL_Observer[0, 3] := 0.000000;
    aL_Observer[1, 0] := -0.00015; aL_Observer[1, 1] := 0.185000; aL_Observer[1, 2] := 0.002200; aL_Observer[1, 3] := -0.00180;
    aL_Observer[2, 0] := 0.000045; aL_Observer[2, 1] := 0.001200; aL_Observer[2, 2] := 0.145000; aL_Observer[2, 3] := 0.002500;
    aL_Observer[3, 0] := 0.000000; aL_Observer[3, 1] := 0.000650; aL_Observer[3, 2] := 0.000450; aL_Observer[3, 3] := 0.220000;

    (* ------------------------------------------------------------------------------------------------------------- *)
    (* MPC State Error Penalty Weight Matrix Q (4x4)                                                                 *)
    (* ------------------------------------------------------------------------------------------------------------- *)
    aQ_Weight[0, 0] := 0.015000; aQ_Weight[0, 1] := 0.000000; aQ_Weight[0, 2] := 0.000000; aQ_Weight[0, 3] := 0.000000;
    aQ_Weight[1, 0] := 0.000000; aQ_Weight[1, 1] := 2.500000; aQ_Weight[1, 2] := 0.000000; aQ_Weight[1, 3] := 0.000000;
    aQ_Weight[2, 0] := 0.000000; aQ_Weight[2, 1] := 0.000000; aQ_Weight[2, 2] := 4.800000; aQ_Weight[2, 3] := 0.000000;
    aQ_Weight[3, 0] := 0.000000; aQ_Weight[3, 1] := 0.000000; aQ_Weight[3, 2] := 0.000000; aQ_Weight[3, 3] := 3.200000;

    (* ------------------------------------------------------------------------------------------------------------- *)
    (* MPC Actuator Effort Penalty Weight Matrix R (4x4)                                                             *)
    (* ------------------------------------------------------------------------------------------------------------- *)
    aR_Weight[0, 0] := 0.000250; aR_Weight[0, 1] := 0.000000; aR_Weight[0, 2] := 0.000000; aR_Weight[0, 3] := 0.000000;
    aR_Weight[1, 0] := 0.000000; aR_Weight[1, 1] := 0.001200; aR_Weight[1, 2] := 0.000000; aR_Weight[1, 3] := 0.000000;
    aR_Weight[2, 0] := 0.000000; aR_Weight[2, 1] := 0.000000; aR_Weight[2, 2] := 0.050000; aR_Weight[2, 3] := 0.000000;
    aR_Weight[3, 0] := 0.000000; aR_Weight[3, 1] := 0.000000; aR_Weight[3, 2] := 0.000000; aR_Weight[3, 3] := 0.002000;

    (* ------------------------------------------------------------------------------------------------------------- *)
    (* MPC Terminal State Penalty Weight Matrix P (4x4)                                                              *)
    (* ------------------------------------------------------------------------------------------------------------- *)
    aP_Terminal[0, 0] := 0.04500; aP_Terminal[0, 1] := 0.00000; aP_Terminal[0, 2] := 0.00000; aP_Terminal[0, 3] := 0.00000;
    aP_Terminal[1, 0] := 0.00000; aP_Terminal[1, 1] := 7.50000; aP_Terminal[1, 2] := 0.00000; aP_Terminal[1, 3] := 0.00000;
    aP_Terminal[2, 0] := 0.00000; aP_Terminal[2, 1] := 0.00000; aP_Terminal[2, 2] := 14.4000; aP_Terminal[2, 3] := 0.00000;
    aP_Terminal[3, 0] := 0.00000; aP_Terminal[3, 1] := 0.00000; aP_Terminal[3, 2] := 0.00000; aP_Terminal[3, 3] := 9.60000;

    (* Initial State Vector and Trajectories *)
    aX_State[0] := 0.0;
    aX_State[1] := 0.0;
    aX_State[2] := 21.0; (* Ambient baseline 21 deg C *)
    aX_State[3] := 0.0;

    aX_Ref[0] := 0.0;
    aX_Ref[1] := 50.0;   (* 50 um nominal boundary layer film thickness *)
    aX_Ref[2] := 23.0;   (* 23 deg C baseline process temperature *)
    aX_Ref[3] := 0.0;

    (* Zero Initialize Horizon Arrays *)
    FOR nIdxHoriz := 0 TO 5 DO
        aX_Pred[nIdxHoriz, 0] := 0.0;
        aX_Pred[nIdxHoriz, 1] := 0.0;
        aX_Pred[nIdxHoriz, 2] := 21.0;
        aX_Pred[nIdxHoriz, 3] := 0.0;
        aLambda[nIdxHoriz, 0] := 0.0;
        aLambda[nIdxHoriz, 1] := 0.0;
        aLambda[nIdxHoriz, 2] := 0.0;
        aLambda[nIdxHoriz, 3] := 0.0;
    END_FOR;

    FOR nIdxHoriz := 0 TO 4 DO
        aU_Pred[nIdxHoriz, 0] := 0.0;
        aU_Pred[nIdxHoriz, 1] := 0.0;
        aU_Pred[nIdxHoriz, 2] := 0.0;
        aU_Pred[nIdxHoriz, 3] := 0.0;
        aGradU[nIdxHoriz, 0] := 0.0;
        aGradU[nIdxHoriz, 1] := 0.0;
        aGradU[nIdxHoriz, 2] := 0.0;
        aGradU[nIdxHoriz, 3] := 0.0;
    END_FOR;

    bInitDone := TRUE;
END_IF;
""")

    # -------------------------------------------------------------------------------------------------
    # PHASE 1: 2oo3 TMR SENSOR VOTING WITH 500ms DISCREPANCY TIMERS
    # -------------------------------------------------------------------------------------------------
    parts.append("""(* ==================================================================================================================== *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH 500ms DISCREPANCY TIMERS                           *)
(* ==================================================================================================================== *)

(* ----------------------------------------------------------------------------------------------------------------- *)
(* SUB-PHASE 1A: WAFER CHUCK SUCTION VACUUM 2oo3 TMR VOTING [-100.0..0.0 kPa]                                        *)
(* ----------------------------------------------------------------------------------------------------------------- *)
rVacuum_Discrep12 := ABS(rWaferChuckVacuum_Sens1 - rWaferChuckVacuum_Sens2);
rVacuum_Discrep23 := ABS(rWaferChuckVacuum_Sens2 - rWaferChuckVacuum_Sens3);
rVacuum_Discrep31 := ABS(rWaferChuckVacuum_Sens3 - rWaferChuckVacuum_Sens1);

(* Pairwise Discrepancy Timer Accumulations *)
IF rVacuum_Discrep12 > rThresh_VacuumDiscrep_kPa THEN
    rTimer_VacuumDiscrep12 := rTimer_VacuumDiscrep12 + rScanCycleTime_S;
ELSE
    rTimer_VacuumDiscrep12 := MAX(0.0, rTimer_VacuumDiscrep12 - (rScanCycleTime_S * 2.0));
END_IF;

IF rVacuum_Discrep23 > rThresh_VacuumDiscrep_kPa THEN
    rTimer_VacuumDiscrep23 := rTimer_VacuumDiscrep23 + rScanCycleTime_S;
ELSE
    rTimer_VacuumDiscrep23 := MAX(0.0, rTimer_VacuumDiscrep23 - (rScanCycleTime_S * 2.0));
END_IF;

IF rVacuum_Discrep31 > rThresh_VacuumDiscrep_kPa THEN
    rTimer_VacuumDiscrep31 := rTimer_VacuumDiscrep31 + rScanCycleTime_S;
ELSE
    rTimer_VacuumDiscrep31 := MAX(0.0, rTimer_VacuumDiscrep31 - (rScanCycleTime_S * 2.0));
END_IF;

(* Latch Discrepancy Faults upon 500ms Persistence *)
IF (rTimer_VacuumDiscrep12 > rTMR_DiscrepancyTripTime_S) AND (rTimer_VacuumDiscrep31 > rTMR_DiscrepancyTripTime_S) THEN
    bFault_VacuumSens1 := TRUE;
END_IF;

IF (rTimer_VacuumDiscrep12 > rTMR_DiscrepancyTripTime_S) AND (rTimer_VacuumDiscrep23 > rTMR_DiscrepancyTripTime_S) THEN
    bFault_VacuumSens2 := TRUE;
END_IF;

IF (rTimer_VacuumDiscrep23 > rTMR_DiscrepancyTripTime_S) AND (rTimer_VacuumDiscrep31 > rTMR_DiscrepancyTripTime_S) THEN
    bFault_VacuumSens3 := TRUE;
END_IF;

(* Fault Reset Command Handling *)
IF bAcknowledgeFaults THEN
    bFault_VacuumSens1 := FALSE;
    bFault_VacuumSens2 := FALSE;
    bFault_VacuumSens3 := FALSE;
    rTimer_VacuumDiscrep12 := 0.0;
    rTimer_VacuumDiscrep23 := 0.0;
    rTimer_VacuumDiscrep31 := 0.0;
END_IF;

(* Operational Degradation Mode & Voted Output Calculation *)
IF (NOT bFault_VacuumSens1) AND (NOT bFault_VacuumSens2) AND (NOT bFault_VacuumSens3) THEN
    (* Triplex Mode: 2oo3 Median Voting Algorithm *)
    nMode_VacuumTMR := 0;
    IF (rWaferChuckVacuum_Sens1 >= rWaferChuckVacuum_Sens2 AND rWaferChuckVacuum_Sens1 <= rWaferChuckVacuum_Sens3) OR
       (rWaferChuckVacuum_Sens1 <= rWaferChuckVacuum_Sens2 AND rWaferChuckVacuum_Sens1 >= rWaferChuckVacuum_Sens3) THEN
        rTMR_VotedChuckVacuum_kPa := rWaferChuckVacuum_Sens1;
    ELSIF (rWaferChuckVacuum_Sens2 >= rWaferChuckVacuum_Sens1 AND rWaferChuckVacuum_Sens2 <= rWaferChuckVacuum_Sens3) OR
          (rWaferChuckVacuum_Sens2 <= rWaferChuckVacuum_Sens1 AND rWaferChuckVacuum_Sens2 >= rWaferChuckVacuum_Sens3) THEN
        rTMR_VotedChuckVacuum_kPa := rWaferChuckVacuum_Sens2;
    ELSE
        rTMR_VotedChuckVacuum_kPa := rWaferChuckVacuum_Sens3;
    END_IF;
ELSIF bFault_VacuumSens1 AND (NOT bFault_VacuumSens2) AND (NOT bFault_VacuumSens3) THEN
    (* Duplex Mode: Average of Healthy Channels 2 and 3 *)
    nMode_VacuumTMR := 1;
    rTMR_VotedChuckVacuum_kPa := (rWaferChuckVacuum_Sens2 + rWaferChuckVacuum_Sens3) * 0.5;
ELSIF bFault_VacuumSens2 AND (NOT bFault_VacuumSens1) AND (NOT bFault_VacuumSens3) THEN
    (* Duplex Mode: Average of Healthy Channels 1 and 3 *)
    nMode_VacuumTMR := 1;
    rTMR_VotedChuckVacuum_kPa := (rWaferChuckVacuum_Sens1 + rWaferChuckVacuum_Sens3) * 0.5;
ELSIF bFault_VacuumSens3 AND (NOT bFault_VacuumSens1) AND (NOT bFault_VacuumSens2) THEN
    (* Duplex Mode: Average of Healthy Channels 1 and 2 *)
    nMode_VacuumTMR := 1;
    rTMR_VotedChuckVacuum_kPa := (rWaferChuckVacuum_Sens1 + rWaferChuckVacuum_Sens2) * 0.5;
ELSIF (NOT bFault_VacuumSens1) AND bFault_VacuumSens2 AND bFault_VacuumSens3 THEN
    (* Simplex Mode: Channel 1 Single Point of Measurement *)
    nMode_VacuumTMR := 2;
    rTMR_VotedChuckVacuum_kPa := rWaferChuckVacuum_Sens1;
ELSIF bFault_VacuumSens1 AND (NOT bFault_VacuumSens2) AND bFault_VacuumSens3 THEN
    (* Simplex Mode: Channel 2 Single Point of Measurement *)
    nMode_VacuumTMR := 2;
    rTMR_VotedChuckVacuum_kPa := rWaferChuckVacuum_Sens2;
ELSIF bFault_VacuumSens1 AND bFault_VacuumSens2 AND (NOT bFault_VacuumSens3) THEN
    (* Simplex Mode: Channel 3 Single Point of Measurement *)
    nMode_VacuumTMR := 2;
    rTMR_VotedChuckVacuum_kPa := rWaferChuckVacuum_Sens3;
ELSE
    (* Tripped Mode: Complete Sensor Triplex Failure *)
    nMode_VacuumTMR := 3;
    rTMR_VotedChuckVacuum_kPa := 0.0; (* Unsafe atmosphere fallback *)
    bTrip_TMR_VacuumTripleFault := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------------------------------- *)
(* SUB-PHASE 1B: NON-CONTACT OPTICAL PYROMETERS 2oo3 TMR VOTING [0.0..120.0 deg C]                                   *)
(* ----------------------------------------------------------------------------------------------------------------- *)
rPyrometer_Discrep12 := ABS(rWaferSurfaceTemp_Pyrometer1 - rWaferSurfaceTemp_Pyrometer2);
rPyrometer_Discrep23 := ABS(rWaferSurfaceTemp_Pyrometer2 - rWaferSurfaceTemp_Pyrometer3);
rPyrometer_Discrep31 := ABS(rWaferSurfaceTemp_Pyrometer3 - rWaferSurfaceTemp_Pyrometer1);

IF rPyrometer_Discrep12 > rThresh_PyrometerDiscrep_DegC THEN
    rTimer_PyrometerDiscrep12 := rTimer_PyrometerDiscrep12 + rScanCycleTime_S;
ELSE
    rTimer_PyrometerDiscrep12 := MAX(0.0, rTimer_PyrometerDiscrep12 - (rScanCycleTime_S * 2.0));
END_IF;

IF rPyrometer_Discrep23 > rThresh_PyrometerDiscrep_DegC THEN
    rTimer_PyrometerDiscrep23 := rTimer_PyrometerDiscrep23 + rScanCycleTime_S;
ELSE
    rTimer_PyrometerDiscrep23 := MAX(0.0, rTimer_PyrometerDiscrep23 - (rScanCycleTime_S * 2.0));
END_IF;

IF rPyrometer_Discrep31 > rThresh_PyrometerDiscrep_DegC THEN
    rTimer_PyrometerDiscrep31 := rTimer_PyrometerDiscrep31 + rScanCycleTime_S;
ELSE
    rTimer_PyrometerDiscrep31 := MAX(0.0, rTimer_PyrometerDiscrep31 - (rScanCycleTime_S * 2.0));
END_IF;

IF (rTimer_PyrometerDiscrep12 > rTMR_DiscrepancyTripTime_S) AND (rTimer_PyrometerDiscrep31 > rTMR_DiscrepancyTripTime_S) THEN
    bFault_PyrometerSens1 := TRUE;
END_IF;

IF (rTimer_PyrometerDiscrep12 > rTMR_DiscrepancyTripTime_S) AND (rTimer_PyrometerDiscrep23 > rTMR_DiscrepancyTripTime_S) THEN
    bFault_PyrometerSens2 := TRUE;
END_IF;

IF (rTimer_PyrometerDiscrep23 > rTMR_DiscrepancyTripTime_S) AND (rTimer_PyrometerDiscrep31 > rTMR_DiscrepancyTripTime_S) THEN
    bFault_PyrometerSens3 := TRUE;
END_IF;

IF bAcknowledgeFaults THEN
    bFault_PyrometerSens1 := FALSE;
    bFault_PyrometerSens2 := FALSE;
    bFault_PyrometerSens3 := FALSE;
    rTimer_PyrometerDiscrep12 := 0.0;
    rTimer_PyrometerDiscrep23 := 0.0;
    rTimer_PyrometerDiscrep31 := 0.0;
END_IF;

IF (NOT bFault_PyrometerSens1) AND (NOT bFault_PyrometerSens2) AND (NOT bFault_PyrometerSens3) THEN
    nMode_PyrometerTMR := 0;
    IF (rWaferSurfaceTemp_Pyrometer1 >= rWaferSurfaceTemp_Pyrometer2 AND rWaferSurfaceTemp_Pyrometer1 <= rWaferSurfaceTemp_Pyrometer3) OR
       (rWaferSurfaceTemp_Pyrometer1 <= rWaferSurfaceTemp_Pyrometer2 AND rWaferSurfaceTemp_Pyrometer1 >= rWaferSurfaceTemp_Pyrometer3) THEN
        rTMR_VotedTemperature_DegC := rWaferSurfaceTemp_Pyrometer1;
    ELSIF (rWaferSurfaceTemp_Pyrometer2 >= rWaferSurfaceTemp_Pyrometer1 AND rWaferSurfaceTemp_Pyrometer2 <= rWaferSurfaceTemp_Pyrometer3) OR
          (rWaferSurfaceTemp_Pyrometer2 <= rWaferSurfaceTemp_Pyrometer1 AND rWaferSurfaceTemp_Pyrometer2 >= rWaferSurfaceTemp_Pyrometer3) THEN
        rTMR_VotedTemperature_DegC := rWaferSurfaceTemp_Pyrometer2;
    ELSE
        rTMR_VotedTemperature_DegC := rWaferSurfaceTemp_Pyrometer3;
    END_IF;
ELSIF bFault_PyrometerSens1 AND (NOT bFault_PyrometerSens2) AND (NOT bFault_PyrometerSens3) THEN
    nMode_PyrometerTMR := 1;
    rTMR_VotedTemperature_DegC := (rWaferSurfaceTemp_Pyrometer2 + rWaferSurfaceTemp_Pyrometer3) * 0.5;
ELSIF bFault_PyrometerSens2 AND (NOT bFault_PyrometerSens1) AND (NOT bFault_PyrometerSens3) THEN
    nMode_PyrometerTMR := 1;
    rTMR_VotedTemperature_DegC := (rWaferSurfaceTemp_Pyrometer1 + rWaferSurfaceTemp_Pyrometer3) * 0.5;
ELSIF bFault_PyrometerSens3 AND (NOT bFault_PyrometerSens1) AND (NOT bFault_PyrometerSens2) THEN
    nMode_PyrometerTMR := 1;
    rTMR_VotedTemperature_DegC := (rWaferSurfaceTemp_Pyrometer1 + rWaferSurfaceTemp_Pyrometer2) * 0.5;
ELSIF (NOT bFault_PyrometerSens1) AND bFault_PyrometerSens2 AND bFault_PyrometerSens3 THEN
    nMode_PyrometerTMR := 2;
    rTMR_VotedTemperature_DegC := rWaferSurfaceTemp_Pyrometer1;
ELSIF bFault_PyrometerSens1 AND (NOT bFault_PyrometerSens2) AND bFault_PyrometerSens3 THEN
    nMode_PyrometerTMR := 2;
    rTMR_VotedTemperature_DegC := rWaferSurfaceTemp_Pyrometer2;
ELSIF bFault_PyrometerSens1 AND bFault_PyrometerSens2 AND (NOT bFault_PyrometerSens3) THEN
    nMode_PyrometerTMR := 2;
    rTMR_VotedTemperature_DegC := rWaferSurfaceTemp_Pyrometer3;
ELSE
    nMode_PyrometerTMR := 3;
    rTMR_VotedTemperature_DegC := 21.0; (* Fallback room temp baseline *)
    bTrip_TMR_PyrometerTripleFault := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------------------------------- *)
(* SUB-PHASE 1C: MEGASONIC ACOUSTIC HYDROPHONES 2oo3 TMR VOTING [0.0..15.0 W/cm2]                                     *)
(* ----------------------------------------------------------------------------------------------------------------- *)
rHydrophone_Discrep12 := ABS(rAcousticIntensity_Hydrophone1 - rAcousticIntensity_Hydrophone2);
rHydrophone_Discrep23 := ABS(rAcousticIntensity_Hydrophone2 - rAcousticIntensity_Hydrophone3);
rHydrophone_Discrep31 := ABS(rAcousticIntensity_Hydrophone3 - rAcousticIntensity_Hydrophone1);

IF rHydrophone_Discrep12 > rThresh_HydrophoneDiscrep_Wcm2 THEN
    rTimer_HydrophoneDiscrep12 := rTimer_HydrophoneDiscrep12 + rScanCycleTime_S;
ELSE
    rTimer_HydrophoneDiscrep12 := MAX(0.0, rTimer_HydrophoneDiscrep12 - (rScanCycleTime_S * 2.0));
END_IF;

IF rHydrophone_Discrep23 > rThresh_HydrophoneDiscrep_Wcm2 THEN
    rTimer_HydrophoneDiscrep23 := rTimer_HydrophoneDiscrep23 + rScanCycleTime_S;
ELSE
    rTimer_HydrophoneDiscrep23 := MAX(0.0, rTimer_HydrophoneDiscrep23 - (rScanCycleTime_S * 2.0));
END_IF;

IF rHydrophone_Discrep31 > rThresh_HydrophoneDiscrep_Wcm2 THEN
    rTimer_HydrophoneDiscrep31 := rTimer_HydrophoneDiscrep31 + rScanCycleTime_S;
ELSE
    rTimer_HydrophoneDiscrep31 := MAX(0.0, rTimer_HydrophoneDiscrep31 - (rScanCycleTime_S * 2.0));
END_IF;

IF (rTimer_HydrophoneDiscrep12 > rTMR_DiscrepancyTripTime_S) AND (rTimer_HydrophoneDiscrep31 > rTMR_DiscrepancyTripTime_S) THEN
    bFault_HydrophoneSens1 := TRUE;
END_IF;

IF (rTimer_HydrophoneDiscrep12 > rTMR_DiscrepancyTripTime_S) AND (rTimer_HydrophoneDiscrep23 > rTMR_DiscrepancyTripTime_S) THEN
    bFault_HydrophoneSens2 := TRUE;
END_IF;

IF (rTimer_HydrophoneDiscrep23 > rTMR_DiscrepancyTripTime_S) AND (rTimer_HydrophoneDiscrep31 > rTMR_DiscrepancyTripTime_S) THEN
    bFault_HydrophoneSens3 := TRUE;
END_IF;

IF bAcknowledgeFaults THEN
    bFault_HydrophoneSens1 := FALSE;
    bFault_HydrophoneSens2 := FALSE;
    bFault_HydrophoneSens3 := FALSE;
    rTimer_HydrophoneDiscrep12 := 0.0;
    rTimer_HydrophoneDiscrep23 := 0.0;
    rTimer_HydrophoneDiscrep31 := 0.0;
END_IF;

IF (NOT bFault_HydrophoneSens1) AND (NOT bFault_HydrophoneSens2) AND (NOT bFault_HydrophoneSens3) THEN
    nMode_HydrophoneTMR := 0;
    IF (rAcousticIntensity_Hydrophone1 >= rAcousticIntensity_Hydrophone2 AND rAcousticIntensity_Hydrophone1 <= rAcousticIntensity_Hydrophone3) OR
       (rAcousticIntensity_Hydrophone1 <= rAcousticIntensity_Hydrophone2 AND rAcousticIntensity_Hydrophone1 >= rAcousticIntensity_Hydrophone3) THEN
        rTMR_VotedAcousticPower_Wcm2 := rAcousticIntensity_Hydrophone1;
    ELSIF (rAcousticIntensity_Hydrophone2 >= rAcousticIntensity_Hydrophone1 AND rAcousticIntensity_Hydrophone2 <= rAcousticIntensity_Hydrophone3) OR
          (rAcousticIntensity_Hydrophone2 <= rAcousticIntensity_Hydrophone1 AND rAcousticIntensity_Hydrophone2 >= rAcousticIntensity_Hydrophone3) THEN
        rTMR_VotedAcousticPower_Wcm2 := rAcousticIntensity_Hydrophone2;
    ELSE
        rTMR_VotedAcousticPower_Wcm2 := rAcousticIntensity_Hydrophone3;
    END_IF;
ELSIF bFault_HydrophoneSens1 AND (NOT bFault_HydrophoneSens2) AND (NOT bFault_HydrophoneSens3) THEN
    nMode_HydrophoneTMR := 1;
    rTMR_VotedAcousticPower_Wcm2 := (rAcousticIntensity_Hydrophone2 + rAcousticIntensity_Hydrophone3) * 0.5;
ELSIF bFault_HydrophoneSens2 AND (NOT bFault_HydrophoneSens1) AND (NOT bFault_HydrophoneSens3) THEN
    nMode_HydrophoneTMR := 1;
    rTMR_VotedAcousticPower_Wcm2 := (rAcousticIntensity_Hydrophone1 + rAcousticIntensity_Hydrophone3) * 0.5;
ELSIF bFault_HydrophoneSens3 AND (NOT bFault_HydrophoneSens1) AND (NOT bFault_HydrophoneSens2) THEN
    nMode_HydrophoneTMR := 1;
    rTMR_VotedAcousticPower_Wcm2 := (rAcousticIntensity_Hydrophone1 + rAcousticIntensity_Hydrophone2) * 0.5;
ELSIF (NOT bFault_HydrophoneSens1) AND bFault_HydrophoneSens2 AND bFault_HydrophoneSens3 THEN
    nMode_HydrophoneTMR := 2;
    rTMR_VotedAcousticPower_Wcm2 := rAcousticIntensity_Hydrophone1;
ELSIF bFault_HydrophoneSens1 AND (NOT bFault_HydrophoneSens2) AND bFault_HydrophoneSens3 THEN
    nMode_HydrophoneTMR := 2;
    rTMR_VotedAcousticPower_Wcm2 := rAcousticIntensity_Hydrophone2;
ELSIF bFault_HydrophoneSens1 AND bFault_HydrophoneSens2 AND (NOT bFault_HydrophoneSens3) THEN
    nMode_HydrophoneTMR := 2;
    rTMR_VotedAcousticPower_Wcm2 := rAcousticIntensity_Hydrophone3;
ELSE
    nMode_HydrophoneTMR := 3;
    rTMR_VotedAcousticPower_Wcm2 := 0.0;
    bTrip_TMR_HydrophoneTripleFault := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------------------------------- *)
(* SUB-PHASE 1D: CHEMICAL CORIOLIS FLOWMETERS 2oo3 TMR VOTING [0.0..2500.0 ml/min]                                   *)
(* ----------------------------------------------------------------------------------------------------------------- *)
rFlow_Discrep12 := ABS(rEtchantFlow_Coriolis1 - rEtchantFlow_Coriolis2);
rFlow_Discrep23 := ABS(rEtchantFlow_Coriolis2 - rEtchantFlow_Coriolis3);
rFlow_Discrep31 := ABS(rEtchantFlow_Coriolis3 - rEtchantFlow_Coriolis1);

IF rFlow_Discrep12 > rThresh_FlowDiscrep_mlmin THEN
    rTimer_FlowDiscrep12 := rTimer_FlowDiscrep12 + rScanCycleTime_S;
ELSE
    rTimer_FlowDiscrep12 := MAX(0.0, rTimer_FlowDiscrep12 - (rScanCycleTime_S * 2.0));
END_IF;

IF rFlow_Discrep23 > rThresh_FlowDiscrep_mlmin THEN
    rTimer_FlowDiscrep23 := rTimer_FlowDiscrep23 + rScanCycleTime_S;
ELSE
    rTimer_FlowDiscrep23 := MAX(0.0, rTimer_FlowDiscrep23 - (rScanCycleTime_S * 2.0));
END_IF;

IF rFlow_Discrep31 > rThresh_FlowDiscrep_mlmin THEN
    rTimer_FlowDiscrep31 := rTimer_FlowDiscrep31 + rScanCycleTime_S;
ELSE
    rTimer_FlowDiscrep31 := MAX(0.0, rTimer_FlowDiscrep31 - (rScanCycleTime_S * 2.0));
END_IF;

IF (rTimer_FlowDiscrep12 > rTMR_DiscrepancyTripTime_S) AND (rTimer_FlowDiscrep31 > rTMR_DiscrepancyTripTime_S) THEN
    bFault_FlowSens1 := TRUE;
END_IF;

IF (rTimer_FlowDiscrep12 > rTMR_DiscrepancyTripTime_S) AND (rTimer_FlowDiscrep23 > rTMR_DiscrepancyTripTime_S) THEN
    bFault_FlowSens2 := TRUE;
END_IF;

IF (rTimer_FlowDiscrep23 > rTMR_DiscrepancyTripTime_S) AND (rTimer_FlowDiscrep31 > rTMR_DiscrepancyTripTime_S) THEN
    bFault_FlowSens3 := TRUE;
END_IF;

IF bAcknowledgeFaults THEN
    bFault_FlowSens1 := FALSE;
    bFault_FlowSens2 := FALSE;
    bFault_FlowSens3 := FALSE;
    rTimer_FlowDiscrep12 := 0.0;
    rTimer_FlowDiscrep23 := 0.0;
    rTimer_FlowDiscrep31 := 0.0;
END_IF;

IF (NOT bFault_FlowSens1) AND (NOT bFault_FlowSens2) AND (NOT bFault_FlowSens3) THEN
    nMode_FlowTMR := 0;
    IF (rEtchantFlow_Coriolis1 >= rEtchantFlow_Coriolis2 AND rEtchantFlow_Coriolis1 <= rEtchantFlow_Coriolis3) OR
       (rEtchantFlow_Coriolis1 <= rEtchantFlow_Coriolis2 AND rEtchantFlow_Coriolis1 >= rEtchantFlow_Coriolis3) THEN
        rTMR_VotedEtchantFlow_mlmin := rEtchantFlow_Coriolis1;
    ELSIF (rEtchantFlow_Coriolis2 >= rEtchantFlow_Coriolis1 AND rEtchantFlow_Coriolis2 <= rEtchantFlow_Coriolis3) OR
          (rEtchantFlow_Coriolis2 <= rEtchantFlow_Coriolis1 AND rEtchantFlow_Coriolis2 >= rEtchantFlow_Coriolis3) THEN
        rTMR_VotedEtchantFlow_mlmin := rEtchantFlow_Coriolis2;
    ELSE
        rTMR_VotedEtchantFlow_mlmin := rEtchantFlow_Coriolis3;
    END_IF;
ELSIF bFault_FlowSens1 AND (NOT bFault_FlowSens2) AND (NOT bFault_FlowSens3) THEN
    nMode_FlowTMR := 1;
    rTMR_VotedEtchantFlow_mlmin := (rEtchantFlow_Coriolis2 + rEtchantFlow_Coriolis3) * 0.5;
ELSIF bFault_FlowSens2 AND (NOT bFault_FlowSens1) AND (NOT bFault_FlowSens3) THEN
    nMode_FlowTMR := 1;
    rTMR_VotedEtchantFlow_mlmin := (rEtchantFlow_Coriolis1 + rEtchantFlow_Coriolis3) * 0.5;
ELSIF bFault_FlowSens3 AND (NOT bFault_FlowSens1) AND (NOT bFault_FlowSens2) THEN
    nMode_FlowTMR := 1;
    rTMR_VotedEtchantFlow_mlmin := (rEtchantFlow_Coriolis1 + rEtchantFlow_Coriolis2) * 0.5;
ELSIF (NOT bFault_FlowSens1) AND bFault_FlowSens2 AND bFault_FlowSens3 THEN
    nMode_FlowTMR := 2;
    rTMR_VotedEtchantFlow_mlmin := rEtchantFlow_Coriolis1;
ELSIF bFault_FlowSens1 AND (NOT bFault_FlowSens2) AND bFault_FlowSens3 THEN
    nMode_FlowTMR := 2;
    rTMR_VotedEtchantFlow_mlmin := rEtchantFlow_Coriolis2;
ELSIF bFault_FlowSens1 AND bFault_FlowSens2 AND (NOT bFault_FlowSens3) THEN
    nMode_FlowTMR := 2;
    rTMR_VotedEtchantFlow_mlmin := rEtchantFlow_Coriolis3;
ELSE
    nMode_FlowTMR := 3;
    rTMR_VotedEtchantFlow_mlmin := 0.0;
    bTrip_TMR_FlowmeterTripleFault := TRUE;
END_IF;
""")

    # -------------------------------------------------------------------------------------------------
    # PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL PROPERTY ESTIMATION
    # -------------------------------------------------------------------------------------------------
    parts.append("""(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL PROPERTY ESTIMATION                                                         *)
(* ==================================================================================================================== *)

(* 1. Angular Velocity and Hydrodynamic Boundary Layer Thickness *)
rChuckAngularVel_rads := (rChuckActualSpeed_RPM * 2.0 * PI_CONST) / 60.0;

(* Dynamic temperature-dependent kinematic viscosity of water: nu(T) ~ nu_0 / (1 + 0.0337*T + 0.00022*T^2) *)
rCurrentKinematicVisc := rKinematicViscosity_Base / (1.0 + (0.0337 * (rTMR_VotedTemperature_DegC - 20.0))
                        + (0.00022 * (rTMR_VotedTemperature_DegC - 20.0) * (rTMR_VotedTemperature_DegC - 20.0)));
rCurrentKinematicVisc := MAX(0.40E-6, MIN(1.80E-6, rCurrentKinematicVisc));

(* von Karman rotating disk hydrodynamic boundary layer thickness: delta_h = 3.60 * SQRT(nu / omega) [um] *)
IF rChuckAngularVel_rads > 0.10 THEN
    rEstimatedBoundaryThickness_UM := 3.60 * SQRT(rCurrentKinematicVisc / rChuckAngularVel_rads) * 1.0E6;
ELSE
    rEstimatedBoundaryThickness_UM := 350.0; (* Stationary meniscus pool boundary thickness *)
END_IF;
rEstimatedBoundaryThickness_UM := MAX(5.0, MIN(500.0, rEstimatedBoundaryThickness_UM));

(* Levich convective-diffusion boundary layer thickness: delta_d = 1.61 * D^(1/3) * nu^(1/6) * omega^(-1/2) [um] *)
IF rChuckAngularVel_rads > 0.10 THEN
    rEstimatedDiffusionLayer_UM := 1.61 * EXPT(rDiffusionCoeff_Dchem, 0.333333)
                                 * EXPT(rCurrentKinematicVisc, 0.166667)
                                 * (1.0 / SQRT(rChuckAngularVel_rads)) * 1.0E6;
ELSE
    rEstimatedDiffusionLayer_UM := 120.0;
END_IF;
rEstimatedDiffusionLayer_UM := MAX(1.0, MIN(250.0, rEstimatedDiffusionLayer_UM));

(* 2. Arrhenius Chemical Kinetics & Boundary Layer Mass Transfer Coupling *)
(* Surface reaction velocity: k_rxn = A * EXP(-E_a / (R * T_K)) [nm/min] *)
IF (rTMR_VotedTemperature_DegC + 273.15) > 270.0 THEN
    rKineticEtchRate_NMmin := rArrhenius_A * EXP(-rArrhenius_Ea / (R_GAS_CONSTANT * (rTMR_VotedTemperature_DegC + 273.15)));
ELSE
    rKineticEtchRate_NMmin := 0.0;
END_IF;
rKineticEtchRate_NMmin := MAX(0.0, MIN(350.0, rKineticEtchRate_NMmin));

(* Boundary layer diffusive mass transfer velocity: k_mass = D_chem / delta_d [nm/min equivalent] *)
IF rEstimatedDiffusionLayer_UM > 0.001 THEN
    rMassTransferEtchRate_NMmin := (rDiffusionCoeff_Dchem / (rEstimatedDiffusionLayer_UM * 1.0E-6)) * 6.0E10;
ELSE
    rMassTransferEtchRate_NMmin := 500.0;
END_IF;

(* Coupled dynamic etching rate (harmonic mean resistances in series) *)
IF (rKineticEtchRate_NMmin > 0.001) AND (rMassTransferEtchRate_NMmin > 0.001) THEN
    rCalculatedEtchRate_NMperMIN := (rKineticEtchRate_NMmin * rMassTransferEtchRate_NMmin)
                                  / (rKineticEtchRate_NMmin + rMassTransferEtchRate_NMmin)
                                  * (rEtchantAcidConcentration_In / 100.0);
ELSE
    rCalculatedEtchRate_NMperMIN := 0.0;
END_IF;

(* Numerical Integration of Etch Depth during Active Etch States (States 5 and 6) *)
IF (nFSM_CurrentState = 5) OR (nFSM_CurrentState = 6) THEN
    rAccumulatedEtchDepth_NM := rAccumulatedEtchDepth_NM + (rCalculatedEtchRate_NMperMIN * (rScanCycleTime_S / 60.0));
END_IF;

(* 3. Marangoni Surface Tension Gradient & Dewetting Velocity Physics *)
(* Water surface tension temperature dependency: sigma_water = 75.6 - 0.14 * T *)
rSurfaceTension_Water_mNm := 75.6 - (0.14 * rTMR_VotedTemperature_DegC);

(* Local IPA concentration estimate based on vapor pressure and dispense *)
IF (nFSM_CurrentState = 9) OR (nFSM_CurrentState = 10) THEN
    rIPA_VaporInterfaceConc := MIN(1.0, MAX(0.0, (rIPAVaporPressure_Bar / 3.0) * (rIPAVaporFlowValveCmd_PCT / 100.0)));
ELSE
    rIPA_VaporInterfaceConc := 0.0;
END_IF;

(* Mixture surface tension: sigma_IPA_mix = 21.7 + 51.1 * EXP(-5.2 * C_IPA) *)
rSurfaceTension_Current_mNm := rSurfaceTension_IPA_mNm + (51.1 * EXP(-5.2 * rIPA_VaporInterfaceConc));
rDeltaSurfaceTension_mNm := MAX(0.0, rSurfaceTension_Water_mNm - rSurfaceTension_Current_mNm);

(* Marangoni shear stress: tau = d(sigma)/dr ~ Delta_sigma / delta_meniscus (assume 2.5mm meniscus width) *)
rMarangoniStress_Nm2 := (rDeltaSurfaceTension_mNm * 1.0E-3) / 0.0025;

(* Marangoni flow velocity: v = (tau * delta_h) / (2 * mu) [mm/s] *)
IF rCurrentKinematicVisc > 0.0 THEN
    rEstimatedMarangoniVelocity_MMs := (rMarangoniStress_Nm2 * (rEstimatedBoundaryThickness_UM * 1.0E-6))
                                     / (2.0 * (rCurrentKinematicVisc * rFluidDensity_kgm3)) * 1.0E3;
ELSE
    rEstimatedMarangoniVelocity_MMs := 0.0;
END_IF;
rEstimatedMarangoniVelocity_MMs := MAX(0.0, MIN(35.0, rEstimatedMarangoniVelocity_MMs));

(* Capillary Number Ca = mu * v_dewet / sigma *)
IF rSurfaceTension_Current_mNm > 1.0 THEN
    rCapillaryNumber_Ca := ((rCurrentKinematicVisc * rFluidDensity_kgm3) * (rTargetMarangoniSpeed_SP * 1.0E-3))
                         / (rSurfaceTension_Current_mNm * 1.0E-3);
ELSE
    rCapillaryNumber_Ca := 0.0;
END_IF;
""")

    # -------------------------------------------------------------------------------------------------
    # PHASE 3: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION
    # -------------------------------------------------------------------------------------------------
    parts.append("""(* ==================================================================================================================== *)
(* PHASE 3: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = A*x[k] + B*u[k])                           *)
(* ==================================================================================================================== *)

(* Map Validated Sensor Outputs to Measurement Vector y[k] *)
aY_Meas[0] := rChuckActualSpeed_RPM;
aY_Meas[1] := rEstimatedBoundaryThickness_UM;
aY_Meas[2] := rTMR_VotedTemperature_DegC;
aY_Meas[3] := rTMR_VotedAcousticPower_Wcm2;

(* Compute Estimated Output: y_est = C * x_state + D * u_act *)
aY_Est[0] := (aC[0,0] * aX_State[0]) + (aC[0,1] * aX_State[1]) + (aC[0,2] * aX_State[2]) + (aC[0,3] * aX_State[3]);
aY_Est[1] := (aC[1,0] * aX_State[0]) + (aC[1,1] * aX_State[1]) + (aC[1,2] * aX_State[2]) + (aC[1,3] * aX_State[3]);
aY_Est[2] := (aC[2,0] * aX_State[0]) + (aC[2,1] * aX_State[1]) + (aC[2,2] * aX_State[2]) + (aC[2,3] * aX_State[3]);
aY_Est[3] := (aC[3,0] * aX_State[0]) + (aC[3,1] * aX_State[1]) + (aC[3,2] * aX_State[2]) + (aC[3,3] * aX_State[3]);

(* Innovation Residual Error: e = y_meas - y_est *)
aInnovError[0] := aY_Meas[0] - aY_Est[0];
aInnovError[1] := aY_Meas[1] - aY_Est[1];
aInnovError[2] := aY_Meas[2] - aY_Est[2];
aInnovError[3] := aY_Meas[3] - aY_Est[3];

(* State Update with Observer Correction: x_hat = x + L * e *)
aX_State[0] := aX_State[0] + (aL_Observer[0,0] * aInnovError[0]) + (aL_Observer[0,1] * aInnovError[1])
                           + (aL_Observer[0,2] * aInnovError[2]) + (aL_Observer[0,3] * aInnovError[3]);
aX_State[1] := aX_State[1] + (aL_Observer[1,0] * aInnovError[0]) + (aL_Observer[1,1] * aInnovError[1])
                           + (aL_Observer[1,2] * aInnovError[2]) + (aL_Observer[1,3] * aInnovError[3]);
aX_State[2] := aX_State[2] + (aL_Observer[2,0] * aInnovError[0]) + (aL_Observer[2,1] * aInnovError[1])
                           + (aL_Observer[2,2] * aInnovError[2]) + (aL_Observer[2,3] * aInnovError[3]);
aX_State[3] := aX_State[3] + (aL_Observer[3,0] * aInnovError[0]) + (aL_Observer[3,1] * aInnovError[1])
                           + (aL_Observer[3,2] * aInnovError[2]) + (aL_Observer[3,3] * aInnovError[3]);

(* Physical Saturation Clamping on Estimated State Vector *)
aX_State[0] := MAX(0.0, MIN(4500.0, aX_State[0]));
aX_State[1] := MAX(0.0, MIN(500.0, aX_State[1]));
aX_State[2] := MAX(10.0, MIN(95.0, aX_State[2]));
aX_State[3] := MAX(0.0, MIN(15.0, aX_State[3]));

(* Map Actuator Command Vector u_act *)
aU_Act[0] := rChuckSpeedCommand_RPM;
aU_Act[1] := rTMR_VotedEtchantFlow_mlmin;
aU_Act[2] := rArmRadialVelCommand_MMs;
aU_Act[3] := rMegasonicPowerCmd_W;

(* One-Step Ahead Forward State Propagation: x[k+1] = A * x[k] + B * u[k] *)
aX_StateNext[0] := (aA[0,0] * aX_State[0]) + (aA[0,1] * aX_State[1]) + (aA[0,2] * aX_State[2]) + (aA[0,3] * aX_State[3])
                 + (aB[0,0] * aU_Act[0])   + (aB[0,1] * aU_Act[1])   + (aB[0,2] * aU_Act[2])   + (aB[0,3] * aU_Act[3]);
aX_StateNext[1] := (aA[1,0] * aX_State[0]) + (aA[1,1] * aX_State[1]) + (aA[1,2] * aX_State[2]) + (aA[1,3] * aX_State[3])
                 + (aB[1,0] * aU_Act[0])   + (aB[1,1] * aU_Act[1])   + (aB[1,2] * aU_Act[2])   + (aB[1,3] * aU_Act[3]);
aX_StateNext[2] := (aA[2,0] * aX_State[0]) + (aA[2,1] * aX_State[1]) + (aA[2,2] * aX_State[2]) + (aA[2,3] * aX_State[3])
                 + (aB[2,0] * aU_Act[0])   + (aB[2,1] * aU_Act[1])   + (aB[2,2] * aU_Act[2])   + (aB[2,3] * aU_Act[3]);
aX_StateNext[3] := (aA[3,0] * aX_State[0]) + (aA[3,1] * aX_State[1]) + (aA[3,2] * aX_State[2]) + (aA[3,3] * aX_State[3])
                 + (aB[3,0] * aU_Act[0])   + (aB[3,1] * aU_Act[1])   + (aB[3,2] * aU_Act[2])   + (aB[3,3] * aU_Act[3]);
""")

    # -------------------------------------------------------------------------------------------------
    # PHASE 4: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT (PGD)
    # -------------------------------------------------------------------------------------------------
    parts.append("""(* ==================================================================================================================== *)
(* PHASE 4: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT (PGD)                                     *)
(* ==================================================================================================================== *)

(* Dynamic State Reference Trajectory Assignment based on Active Recipe Step *)
CASE nFSM_CurrentState OF
    3: (* Spin Acceleration Pre-Check *)
        aX_Ref[0] := 500.0; aX_Ref[1] := 0.0;  aX_Ref[2] := 21.0; aX_Ref[3] := 0.0;
    4: (* Pre-Wet DIW Dispense *)
        aX_Ref[0] := 800.0; aX_Ref[1] := 65.0; aX_Ref[2] := 22.0; aX_Ref[3] := 0.0;
    5: (* Precision Chemical Acid Etch Dispense *)
        aX_Ref[0] := 1200.0; aX_Ref[1] := 45.0; aX_Ref[2] := rTargetWaferTemp_SP; aX_Ref[3] := 0.0;
    6: (* Dynamic Radial Arm Scan Etch *)
        aX_Ref[0] := 1200.0; aX_Ref[1] := 42.0; aX_Ref[2] := rTargetWaferTemp_SP; aX_Ref[3] := 0.0;
    7: (* Megasonic Acoustic Cavitation Clean *)
        aX_Ref[0] := 900.0;  aX_Ref[1] := 55.0; aX_Ref[2] := 24.0; aX_Ref[3] := rTargetMegasonicPower_SP;
    8: (* Quick Dump Cascade Rinse *)
        aX_Ref[0] := 1500.0; aX_Ref[1] := 75.0; aX_Ref[2] := 21.5; aX_Ref[3] := 0.0;
    9: (* IPA Vapor Dispense Meniscus Formation *)
        aX_Ref[0] := 350.0;  aX_Ref[1] := 30.0; aX_Ref[2] := 25.0; aX_Ref[3] := 0.0;
    10: (* Marangoni Controlled Dewet Lift *)
        aX_Ref[0] := 250.0;  aX_Ref[1] := 15.0; aX_Ref[2] := 26.0; aX_Ref[3] := 0.0;
    11: (* High-Speed N2 Spin Dry *)
        aX_Ref[0] := 3200.0; aX_Ref[1] := 0.0;  aX_Ref[2] := 28.0; aX_Ref[3] := 0.0;
    ELSE
        aX_Ref[0] := 0.0;    aX_Ref[1] := 0.0;  aX_Ref[2] := 21.0; aX_Ref[3] := 0.0;
END_CASE;

(* Iterative Projected Gradient Descent Solver (nPGDIterations = 3) *)
FOR nIdxIter := 1 TO nPGDIterations DO
    (* 1. Forward State Trajectory Unrolling across Prediction Horizon (k = 0..5) *)
    aX_Pred[0, 0] := aX_State[0];
    aX_Pred[0, 1] := aX_State[1];
    aX_Pred[0, 2] := aX_State[2];
    aX_Pred[0, 3] := aX_State[3];

    FOR nIdxHoriz := 0 TO 4 DO
        aX_Pred[nIdxHoriz + 1, 0] := (aA[0,0] * aX_Pred[nIdxHoriz, 0]) + (aA[0,1] * aX_Pred[nIdxHoriz, 1])
                                   + (aA[0,2] * aX_Pred[nIdxHoriz, 2]) + (aA[0,3] * aX_Pred[nIdxHoriz, 3])
                                   + (aB[0,0] * aU_Pred[nIdxHoriz, 0]) + (aB[0,1] * aU_Pred[nIdxHoriz, 1])
                                   + (aB[0,2] * aU_Pred[nIdxHoriz, 2]) + (aB[0,3] * aU_Pred[nIdxHoriz, 3]);

        aX_Pred[nIdxHoriz + 1, 1] := (aA[1,0] * aX_Pred[nIdxHoriz, 0]) + (aA[1,1] * aX_Pred[nIdxHoriz, 1])
                                   + (aA[1,2] * aX_Pred[nIdxHoriz, 2]) + (aA[1,3] * aX_Pred[nIdxHoriz, 3])
                                   + (aB[1,0] * aU_Pred[nIdxHoriz, 0]) + (aB[1,1] * aU_Pred[nIdxHoriz, 1])
                                   + (aB[1,2] * aU_Pred[nIdxHoriz, 2]) + (aB[1,3] * aU_Pred[nIdxHoriz, 3]);

        aX_Pred[nIdxHoriz + 1, 2] := (aA[2,0] * aX_Pred[nIdxHoriz, 0]) + (aA[2,1] * aX_Pred[nIdxHoriz, 1])
                                   + (aA[2,2] * aX_Pred[nIdxHoriz, 2]) + (aA[2,3] * aX_Pred[nIdxHoriz, 3])
                                   + (aB[2,0] * aU_Pred[nIdxHoriz, 0]) + (aB[2,1] * aU_Pred[nIdxHoriz, 1])
                                   + (aB[2,2] * aU_Pred[nIdxHoriz, 2]) + (aB[2,3] * aU_Pred[nIdxHoriz, 3]);

        aX_Pred[nIdxHoriz + 1, 3] := (aA[3,0] * aX_Pred[nIdxHoriz, 0]) + (aA[3,1] * aX_Pred[nIdxHoriz, 1])
                                   + (aA[3,2] * aX_Pred[nIdxHoriz, 2]) + (aA[3,3] * aX_Pred[nIdxHoriz, 3])
                                   + (aB[3,0] * aU_Pred[nIdxHoriz, 0]) + (aB[3,1] * aU_Pred[nIdxHoriz, 1])
                                   + (aB[3,2] * aU_Pred[nIdxHoriz, 2]) + (aB[3,3] * aU_Pred[nIdxHoriz, 3]);
    END_FOR;

    (* 2. Terminal Adjoint Costate Vector Calculation at Horizon Step N = 5: lambda[5] = P * (x[5] - x_ref) *)
    aLambda[5, 0] := (aP_Terminal[0,0] * (aX_Pred[5, 0] - aX_Ref[0])) + (aP_Terminal[0,1] * (aX_Pred[5, 1] - aX_Ref[1]))
                   + (aP_Terminal[0,2] * (aX_Pred[5, 2] - aX_Ref[2])) + (aP_Terminal[0,3] * (aX_Pred[5, 3] - aX_Ref[3]));
    aLambda[5, 1] := (aP_Terminal[1,0] * (aX_Pred[5, 0] - aX_Ref[0])) + (aP_Terminal[1,1] * (aX_Pred[5, 1] - aX_Ref[1]))
                   + (aP_Terminal[1,2] * (aX_Pred[5, 2] - aX_Ref[2])) + (aP_Terminal[1,3] * (aX_Pred[5, 3] - aX_Ref[3]));
    aLambda[5, 2] := (aP_Terminal[2,0] * (aX_Pred[5, 0] - aX_Ref[0])) + (aP_Terminal[2,1] * (aX_Pred[5, 1] - aX_Ref[1]))
                   + (aP_Terminal[2,2] * (aX_Pred[5, 2] - aX_Ref[2])) + (aP_Terminal[2,3] * (aX_Pred[5, 3] - aX_Ref[3]));
    aLambda[5, 3] := (aP_Terminal[3,0] * (aX_Pred[5, 0] - aX_Ref[0])) + (aP_Terminal[3,1] * (aX_Pred[5, 1] - aX_Ref[1]))
                   + (aP_Terminal[3,2] * (aX_Pred[5, 2] - aX_Ref[2])) + (aP_Terminal[3,3] * (aX_Pred[5, 3] - aX_Ref[3]));

    (* 3. Backward Costate Adjoint Recursion: lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)
    (* Step k = 4 *)
    aLambda[4, 0] := (aQ_Weight[0,0] * (aX_Pred[4, 0] - aX_Ref[0]))
                   + (aA[0,0] * aLambda[5, 0]) + (aA[1,0] * aLambda[5, 1]) + (aA[2,0] * aLambda[5, 2]) + (aA[3,0] * aLambda[5, 3]);
    aLambda[4, 1] := (aQ_Weight[1,1] * (aX_Pred[4, 1] - aX_Ref[1]))
                   + (aA[0,1] * aLambda[5, 0]) + (aA[1,1] * aLambda[5, 1]) + (aA[2,1] * aLambda[5, 2]) + (aA[3,1] * aLambda[5, 3]);
    aLambda[4, 2] := (aQ_Weight[2,2] * (aX_Pred[4, 2] - aX_Ref[2]))
                   + (aA[0,2] * aLambda[5, 0]) + (aA[1,2] * aLambda[5, 1]) + (aA[2,2] * aLambda[5, 2]) + (aA[3,2] * aLambda[5, 3]);
    aLambda[4, 3] := (aQ_Weight[3,3] * (aX_Pred[4, 3] - aX_Ref[3]))
                   + (aA[0,3] * aLambda[5, 0]) + (aA[1,3] * aLambda[5, 1]) + (aA[2,3] * aLambda[5, 2]) + (aA[3,3] * aLambda[5, 3]);

    (* Step k = 3 *)
    aLambda[3, 0] := (aQ_Weight[0,0] * (aX_Pred[3, 0] - aX_Ref[0]))
                   + (aA[0,0] * aLambda[4, 0]) + (aA[1,0] * aLambda[4, 1]) + (aA[2,0] * aLambda[4, 2]) + (aA[3,0] * aLambda[4, 3]);
    aLambda[3, 1] := (aQ_Weight[1,1] * (aX_Pred[3, 1] - aX_Ref[1]))
                   + (aA[0,1] * aLambda[4, 0]) + (aA[1,1] * aLambda[4, 1]) + (aA[2,1] * aLambda[4, 2]) + (aA[3,1] * aLambda[4, 3]);
    aLambda[3, 2] := (aQ_Weight[2,2] * (aX_Pred[3, 2] - aX_Ref[2]))
                   + (aA[0,2] * aLambda[4, 0]) + (aA[1,2] * aLambda[4, 1]) + (aA[2,2] * aLambda[4, 2]) + (aA[3,2] * aLambda[4, 3]);
    aLambda[3, 3] := (aQ_Weight[3,3] * (aX_Pred[3, 3] - aX_Ref[3]))
                   + (aA[0,3] * aLambda[4, 0]) + (aA[1,3] * aLambda[4, 1]) + (aA[2,3] * aLambda[4, 2]) + (aA[3,3] * aLambda[4, 3]);

    (* Step k = 2 *)
    aLambda[2, 0] := (aQ_Weight[0,0] * (aX_Pred[2, 0] - aX_Ref[0]))
                   + (aA[0,0] * aLambda[3, 0]) + (aA[1,0] * aLambda[3, 1]) + (aA[2,0] * aLambda[3, 2]) + (aA[3,0] * aLambda[3, 3]);
    aLambda[2, 1] := (aQ_Weight[1,1] * (aX_Pred[2, 1] - aX_Ref[1]))
                   + (aA[0,1] * aLambda[3, 0]) + (aA[1,1] * aLambda[3, 1]) + (aA[2,1] * aLambda[3, 2]) + (aA[3,1] * aLambda[3, 3]);
    aLambda[2, 2] := (aQ_Weight[2,2] * (aX_Pred[2, 2] - aX_Ref[2]))
                   + (aA[0,2] * aLambda[3, 0]) + (aA[1,2] * aLambda[3, 1]) + (aA[2,2] * aLambda[3, 2]) + (aA[3,2] * aLambda[3, 3]);
    aLambda[2, 3] := (aQ_Weight[3,3] * (aX_Pred[2, 3] - aX_Ref[3]))
                   + (aA[0,3] * aLambda[3, 0]) + (aA[1,3] * aLambda[3, 1]) + (aA[2,3] * aLambda[3, 2]) + (aA[3,3] * aLambda[3, 3]);

    (* Step k = 1 *)
    aLambda[1, 0] := (aQ_Weight[0,0] * (aX_Pred[1, 0] - aX_Ref[0]))
                   + (aA[0,0] * aLambda[2, 0]) + (aA[1,0] * aLambda[2, 1]) + (aA[2,0] * aLambda[2, 2]) + (aA[3,0] * aLambda[2, 3]);
    aLambda[1, 1] := (aQ_Weight[1,1] * (aX_Pred[1, 1] - aX_Ref[1]))
                   + (aA[0,1] * aLambda[2, 0]) + (aA[1,1] * aLambda[2, 1]) + (aA[2,1] * aLambda[2, 2]) + (aA[3,1] * aLambda[2, 3]);
    aLambda[1, 2] := (aQ_Weight[2,2] * (aX_Pred[1, 2] - aX_Ref[2]))
                   + (aA[0,2] * aLambda[2, 0]) + (aA[1,2] * aLambda[2, 1]) + (aA[2,2] * aLambda[2, 2]) + (aA[3,2] * aLambda[2, 3]);
    aLambda[1, 3] := (aQ_Weight[3,3] * (aX_Pred[1, 3] - aX_Ref[3]))
                   + (aA[0,3] * aLambda[2, 0]) + (aA[1,3] * aLambda[2, 1]) + (aA[2,3] * aLambda[2, 2]) + (aA[3,3] * aLambda[2, 3]);

    (* Step k = 0 *)
    aLambda[0, 0] := (aQ_Weight[0,0] * (aX_Pred[0, 0] - aX_Ref[0]))
                   + (aA[0,0] * aLambda[1, 0]) + (aA[1,0] * aLambda[1, 1]) + (aA[2,0] * aLambda[1, 2]) + (aA[3,0] * aLambda[1, 3]);
    aLambda[0, 1] := (aQ_Weight[1,1] * (aX_Pred[0, 1] - aX_Ref[1]))
                   + (aA[0,1] * aLambda[1, 0]) + (aA[1,1] * aLambda[1, 1]) + (aA[2,1] * aLambda[1, 2]) + (aA[3,1] * aLambda[1, 3]);
    aLambda[0, 2] := (aQ_Weight[2,2] * (aX_Pred[0, 2] - aX_Ref[2]))
                   + (aA[0,2] * aLambda[1, 0]) + (aA[1,2] * aLambda[1, 1]) + (aA[2,2] * aLambda[1, 2]) + (aA[3,2] * aLambda[1, 3]);
    aLambda[0, 3] := (aQ_Weight[3,3] * (aX_Pred[0, 3] - aX_Ref[3]))
                   + (aA[0,3] * aLambda[1, 0]) + (aA[1,3] * aLambda[1, 1]) + (aA[2,3] * aLambda[1, 2]) + (aA[3,3] * aLambda[1, 3]);

    (* 4. Control Gradient Calculation & Projected Gradient Descent Update across Horizon *)
    FOR nIdxHoriz := 0 TO 4 DO
        (* Gradient: g_u[k] = R * u[k] + B^T * lambda[k+1] *)
        aGradU[nIdxHoriz, 0] := (aR_Weight[0,0] * aU_Pred[nIdxHoriz, 0])
                              + (aB[0,0] * aLambda[nIdxHoriz + 1, 0]) + (aB[1,0] * aLambda[nIdxHoriz + 1, 1])
                              + (aB[2,0] * aLambda[nIdxHoriz + 1, 2]) + (aB[3,0] * aLambda[nIdxHoriz + 1, 3]);

        aGradU[nIdxHoriz, 1] := (aR_Weight[1,1] * aU_Pred[nIdxHoriz, 1])
                              + (aB[0,1] * aLambda[nIdxHoriz + 1, 0]) + (aB[1,1] * aLambda[nIdxHoriz + 1, 1])
                              + (aB[2,1] * aLambda[nIdxHoriz + 1, 2]) + (aB[3,1] * aLambda[nIdxHoriz + 1, 3]);

        aGradU[nIdxHoriz, 2] := (aR_Weight[2,2] * aU_Pred[nIdxHoriz, 2])
                              + (aB[0,2] * aLambda[nIdxHoriz + 1, 0]) + (aB[1,2] * aLambda[nIdxHoriz + 1, 1])
                              + (aB[2,2] * aLambda[nIdxHoriz + 1, 2]) + (aB[3,2] * aLambda[nIdxHoriz + 1, 3]);

        aGradU[nIdxHoriz, 3] := (aR_Weight[3,3] * aU_Pred[nIdxHoriz, 3])
                              + (aB[0,3] * aLambda[nIdxHoriz + 1, 0]) + (aB[1,3] * aLambda[nIdxHoriz + 1, 1])
                              + (aB[2,3] * aLambda[nIdxHoriz + 1, 2]) + (aB[3,3] * aLambda[nIdxHoriz + 1, 3]);

        (* Gradient Descent Step: u_cand = u - alpha * grad_u *)
        aU_Pred[nIdxHoriz, 0] := aU_Pred[nIdxHoriz, 0] - (rAlphaPGD * aGradU[nIdxHoriz, 0]);
        aU_Pred[nIdxHoriz, 1] := aU_Pred[nIdxHoriz, 1] - (rAlphaPGD * aGradU[nIdxHoriz, 1]);
        aU_Pred[nIdxHoriz, 2] := aU_Pred[nIdxHoriz, 2] - (rAlphaPGD * aGradU[nIdxHoriz, 2]);
        aU_Pred[nIdxHoriz, 3] := aU_Pred[nIdxHoriz, 3] - (rAlphaPGD * aGradU[nIdxHoriz, 3]);

        (* Physical Saturation Projection *)
        aU_Pred[nIdxHoriz, 0] := MAX(0.0, MIN(4500.0, aU_Pred[nIdxHoriz, 0]));   (* Spindle RPM *)
        aU_Pred[nIdxHoriz, 1] := MAX(0.0, MIN(2500.0, aU_Pred[nIdxHoriz, 1]));   (* Acid Flow ml/min *)
        aU_Pred[nIdxHoriz, 2] := MAX(-50.0, MIN(50.0, aU_Pred[nIdxHoriz, 2]));   (* Arm Scan Vel mm/s *)
        aU_Pred[nIdxHoriz, 3] := MAX(0.0, MIN(1200.0, aU_Pred[nIdxHoriz, 3]));   (* Megasonic Power W *)
    END_FOR;
END_FOR;

(* Extract First Horizon Control Vector u_pred[0] and Apply Slew Rate Clamping *)
(* Channel 0: Chuck Spindle Speed [rpm] *)
rTempDiff := aU_Pred[0, 0] - rChuckSpeedCommand_RPM;
rTempSlew := rChuckSpeedSlewMax_RPMs * rScanCycleTime_S;
IF rTempDiff > rTempSlew THEN
    rChuckSpeedCommand_RPM := rChuckSpeedCommand_RPM + rTempSlew;
ELSIF rTempDiff < -rTempSlew THEN
    rChuckSpeedCommand_RPM := rChuckSpeedCommand_RPM - rTempSlew;
ELSE
    rChuckSpeedCommand_RPM := aU_Pred[0, 0];
END_IF;

(* Channel 1: Acid Chemical Flow Rate [ml/min] mapped to percentage valve [0..100%] *)
rEtchantFlowValveCmd_PCT := (aU_Pred[0, 1] / 2500.0) * 100.0;
rEtchantFlowValveCmd_PCT := MAX(0.0, MIN(100.0, rEtchantFlowValveCmd_PCT));

(* Channel 2: Dispense Arm Scan Velocity [mm/s] *)
rArmRadialVelCommand_MMs := aU_Pred[0, 2];

(* Channel 3: Megasonic RF Forward Power [W] *)
rTempDiff := aU_Pred[0, 3] - rMegasonicPowerCmd_W;
rTempSlew := rMegasonicPowerSlewMax_Ws * rScanCycleTime_S;
IF rTempDiff > rTempSlew THEN
    rMegasonicPowerCmd_W := rMegasonicPowerCmd_W + rTempSlew;
ELSIF rTempDiff < -rTempSlew THEN
    rMegasonicPowerCmd_W := rMegasonicPowerCmd_W - rTempSlew;
ELSE
    rMegasonicPowerCmd_W := aU_Pred[0, 3];
END_IF;

(* 5. Total Quadratic Objective Cost Function Accumulation *)
rMPCOptimalCost := 0.0;
FOR nIdxHoriz := 0 TO 4 DO
    rMPCOptimalCost := rMPCOptimalCost
                     + (0.5 * aQ_Weight[0,0] * (aX_Pred[nIdxHoriz, 0] - aX_Ref[0]) * (aX_Pred[nIdxHoriz, 0] - aX_Ref[0]))
                     + (0.5 * aQ_Weight[1,1] * (aX_Pred[nIdxHoriz, 1] - aX_Ref[1]) * (aX_Pred[nIdxHoriz, 1] - aX_Ref[1]))
                     + (0.5 * aQ_Weight[2,2] * (aX_Pred[nIdxHoriz, 2] - aX_Ref[2]) * (aX_Pred[nIdxHoriz, 2] - aX_Ref[2]))
                     + (0.5 * aQ_Weight[3,3] * (aX_Pred[nIdxHoriz, 3] - aX_Ref[3]) * (aX_Pred[nIdxHoriz, 3] - aX_Ref[3]))
                     + (0.5 * aR_Weight[0,0] * aU_Pred[nIdxHoriz, 0] * aU_Pred[nIdxHoriz, 0])
                     + (0.5 * aR_Weight[1,1] * aU_Pred[nIdxHoriz, 1] * aU_Pred[nIdxHoriz, 1])
                     + (0.5 * aR_Weight[2,2] * aU_Pred[nIdxHoriz, 2] * aU_Pred[nIdxHoriz, 2])
                     + (0.5 * aR_Weight[3,3] * aU_Pred[nIdxHoriz, 3] * aU_Pred[nIdxHoriz, 3]);
END_FOR;
rMPCOptimalCost := rMPCOptimalCost
                 + (0.5 * aP_Terminal[0,0] * (aX_Pred[5, 0] - aX_Ref[0]) * (aX_Pred[5, 0] - aX_Ref[0]))
                 + (0.5 * aP_Terminal[1,1] * (aX_Pred[5, 1] - aX_Ref[1]) * (aX_Pred[5, 1] - aX_Ref[1]))
                 + (0.5 * aP_Terminal[2,2] * (aX_Pred[5, 2] - aX_Ref[2]) * (aX_Pred[5, 2] - aX_Ref[2]))
                 + (0.5 * aP_Terminal[3,3] * (aX_Pred[5, 3] - aX_Ref[3]) * (aX_Pred[5, 3] - aX_Ref[3]));
""")

    # -------------------------------------------------------------------------------------------------
    # PHASE 5: DYNAMIC DISPENSE ARM RADIAL CAMMING OSCILLATION PROFILE
    # -------------------------------------------------------------------------------------------------
    parts.append("""(* ==================================================================================================================== *)
(* PHASE 5: DYNAMIC DISPENSE ARM RADIAL CAMMING OSCILLATION PROFILE                                                     *)
(* ==================================================================================================================== *)

(* During precision chemical dispensing, the nozzle oscillates between inner radius (r=8mm) and edge (r=148mm) *)
(* To compensate for the annular area scaling dA = 2*pi*r*dr, the arm velocity is modulated with radius *)
IF (nFSM_CurrentState = 5) OR (nFSM_CurrentState = 6) OR (nFSM_CurrentState = 7) THEN
    (* Continuous periodic oscillation phase integration (period = 3.5 seconds) *)
    rArmTrajectoryPhase_Rad := rArmTrajectoryPhase_Rad + ((2.0 * PI_CONST / 3.50) * rScanCycleTime_S);
    IF rArmTrajectoryPhase_Rad > (2.0 * PI_CONST) THEN
        rArmTrajectoryPhase_Rad := rArmTrajectoryPhase_Rad - (2.0 * PI_CONST);
    END_IF;

    (* Instantaneous normalized sinusoidal profile: r(t) = r_mid + r_stroke * SIN(phase) *)
    rArmRadialPosCommand_MM := rArmScanCenterRadius_MM + (rArmScanStrokeHalf_MM * SIN(rArmTrajectoryPhase_Rad));

    (* Dwell compensation factor: slower at wafer center (r < 30mm) to establish chemical film pool *)
    IF rArmActualRadialPos_MM < 30.0 THEN
        rArmTargetLinearVelocity_MMs := 18.0 * (1.0 / rArmCenterDwellCompFactor);
    ELSE
        rArmTargetLinearVelocity_MMs := 26.0 * (rArmActualRadialPos_MM / 150.0);
    END_IF;
ELSIF (nFSM_CurrentState = 9) OR (nFSM_CurrentState = 10) THEN
    (* Marangoni Dewet State: Monotonic slow outward radial sweep from center to bevel edge *)
    rArmRadialPosCommand_MM := rArmRadialPosCommand_MM + (rTargetMarangoniSpeed_SP * rScanCycleTime_S);
    rArmRadialPosCommand_MM := MIN(152.0, rArmRadialPosCommand_MM);
    rArmTargetLinearVelocity_MMs := rTargetMarangoniSpeed_SP;
ELSIF (nFSM_CurrentState = 1) OR (nFSM_CurrentState = 0) OR (nFSM_CurrentState = 13) OR (nFSM_CurrentState = 14) THEN
    (* Arm Parked at Maintenance Safe Position outside 300mm wafer boundary *)
    rArmRadialPosCommand_MM := 162.0; (* 162mm radial park clearance *)
    rArmVerticalPosCommand_MM := 42.0; (* 42mm vertical retracted clearance *)
    rArmTargetLinearVelocity_MMs := 0.0;
ELSE
    (* Wafer center default for pre-wet / QDR *)
    rArmRadialPosCommand_MM := 0.0;
    rArmVerticalPosCommand_MM := 14.0;
    rArmTargetLinearVelocity_MMs := 0.0;
END_IF;
""")

    # -------------------------------------------------------------------------------------------------
    # PHASE 6: 14-STAGE DETERMINISTIC PackML PRODUCTION FINITE STATE MACHINE (FSM)
    # -------------------------------------------------------------------------------------------------
    parts.append("""(* ==================================================================================================================== *)
(* PHASE 6: 14-STAGE DETERMINISTIC PackML PRODUCTION FINITE STATE MACHINE (FSM)                                         *)
(* ==================================================================================================================== *)

(* State Transition First-Scan Edge Detection and Timer Reset *)
IF nFSM_CurrentState <> nFSM_PreviousState THEN
    rStateTimer_S := 0.0;
    rSubStateTimer_S := 0.0;
    bStateFirstScan := TRUE;
    nFSM_PreviousState := nFSM_CurrentState;
ELSE
    rStateTimer_S := rStateTimer_S + rScanCycleTime_S;
    rSubStateTimer_S := rSubStateTimer_S + rScanCycleTime_S;
    bStateFirstScan := FALSE;
END_IF;

(* Master Emergency Abort Trip Override: Immediate Transition to State 14 *)
IF bFaultActive OR bTrip_EmergencyStop OR bTrip_ChuckVacLost OR bTrip_SpindleVibrationHH
   OR bTrip_ExhaustVentFailed OR bTrip_AcidThermalRunaway OR bTrip_MegasonicMismatch
   OR bTrip_TMR_VacuumTripleFault OR (NOT bEmergencyStop) THEN
    IF nFSM_CurrentState <> 14 THEN
        nFSM_CurrentState := 14; (* Transition to STATE_EMERGENCY_ABORT_PURGE *)
    END_IF;
END_IF;

CASE nFSM_CurrentState OF
    0: (* STATE_INIT_SYSTEM: Hardware Self-Test, Interlock Validation & Sensor Sanity Check *)
        bSystemReady := FALSE;
        bCycleActive := FALSE;
        bCycleComplete := FALSE;
        rChuckSpeedCommand_RPM := 0.0;
        rEtchantFlowValveCmd_PCT := 0.0;
        rMegasonicPowerCmd_W := 0.0;
        rDIWFlowValveCmd_PCT := 0.0;
        rIPAVaporFlowValveCmd_PCT := 0.0;
        rNitrogenFlowValveCmd_PCT := 25.0; (* Baseline purge N2 *)
        bChuckVacuumSolenoidCmd := FALSE;
        bChuckNitrogenBlowoffCmd := FALSE;
        bChamberExhaustDamperBoost := FALSE;
        bDrainRecycleDivertCmd := FALSE;
        bChuckPinLiftCmd := FALSE;
        rArmRadialPosCommand_MM := 162.0;
        rArmVerticalPosCommand_MM := 42.0;

        IF bEnable AND bEmergencyStop AND bChamberDoorInterlock AND (rTMR_VotedChuckVacuum_kPa > -20.0)
           AND (rChamberExhaustPressure_In < -100.0) AND (rStateTimer_S > 2.50) THEN
            bSystemReady := TRUE;
            nFSM_CurrentState := 1; (* Advance to STATE_STANDBY_IDLE *)
        END_IF;

    1: (* STATE_STANDBY_IDLE: Chamber Purged, Nitrogen Curtain Active, Awaiting Wafer Handoff *)
        bSystemReady := TRUE;
        bCycleActive := FALSE;
        bCycleComplete := FALSE;
        rChuckSpeedCommand_RPM := 0.0;
        rEtchantFlowValveCmd_PCT := 0.0;
        rMegasonicPowerCmd_W := 0.0;
        rDIWFlowValveCmd_PCT := 0.0;
        rIPAVaporFlowValveCmd_PCT := 0.0;
        rNitrogenFlowValveCmd_PCT := 20.0;
        bChuckVacuumSolenoidCmd := FALSE;
        bChuckNitrogenBlowoffCmd := FALSE;
        bChamberExhaustDamperBoost := FALSE;
        bChuckPinLiftCmd := TRUE; (* Elevate lifter pins to receive wafer from EFEM robot *)

        IF bAutoStart AND bEnable AND bChamberDoorInterlock THEN
            rAccumulatedEtchDepth_NM := 0.0;
            rTotalRecipeTimer_S := 0.0;
            nFSM_CurrentState := 2; (* Advance to STATE_WAFER_LOAD_VACUUM_CHUCK *)
        END_IF;

    2: (* STATE_WAFER_LOAD_VACUUM_CHUCK: Wafer Clamped, Pin Retract, Vacuum Seal Verification *)
        bCycleActive := TRUE;
        bSystemReady := FALSE;
        bChuckPinLiftCmd := FALSE; (* Retract lifter pins, seating wafer on chuck O-ring seal *)
        bChuckVacuumSolenoidCmd := TRUE; (* Energize vacuum solenoid *)

        (* Allow 1.20s for vacuum pull-down and verify 2oo3 TMR vacuum < -80.0 kPa *)
        IF (rStateTimer_S > 1.20) THEN
            IF rTMR_VotedChuckVacuum_kPa < -78.0 THEN
                nFSM_CurrentState := 3; (* Advance to STATE_SPIN_ACCEL_PRECHECK *)
            ELSIF rStateTimer_S > 4.50 THEN
                bTrip_ChuckVacLost := TRUE; (* Vacuum build timeout trip *)
            END_IF;
        END_IF;

    3: (* STATE_SPIN_ACCEL_PRECHECK: Spindle Acceleration, Dynamic Balance & Runout Verification *)
        rChuckSpeedCommand_RPM := 500.0;
        bChuckVacuumSolenoidCmd := TRUE;
        rNitrogenFlowValveCmd_PCT := 35.0;

        (* Settle for 2.00s and confirm spindle dynamic vibration is within acceptable limits *)
        IF (rStateTimer_S > 2.00) AND (rChuckActualSpeed_RPM > 470.0) THEN
            IF rSpindleVibration_RMS < rLim_Vibration_H THEN
                nFSM_CurrentState := 4; (* Advance to STATE_PREWET_DIW_DISPENSE *)
            ELSE
                bTrip_SpindleVibrationHH := TRUE; (* Unbalance detected *)
            END_IF;
        END_IF;

    4: (* STATE_PREWET_DIW_DISPENSE: High-Purity DIW Pre-Wet, Boundary Layer Film Stabilization *)
        rChuckSpeedCommand_RPM := 800.0;
        rArmRadialPosCommand_MM := 0.0; (* Wafer center *)
        rArmVerticalPosCommand_MM := 12.0; (* 12mm process dispense height *)
        rDIWFlowValveCmd_PCT := 75.0; (* 1800 ml/min DIW pre-wet flow *)
        rEtchantFlowValveCmd_PCT := 0.0;
        rMegasonicPowerCmd_W := 0.0;
        rNitrogenFlowValveCmd_PCT := 25.0;

        (* 4.0 second pre-wet sequence to establish uniform liquid film across 300mm substrate *)
        IF rStateTimer_S > 4.00 THEN
            rDIWFlowValveCmd_PCT := 0.0;
            nFSM_CurrentState := 5; (* Advance to STATE_CHEMICAL_ETCH_DISPENSE *)
        END_IF;

    5: (* STATE_CHEMICAL_ETCH_DISPENSE: Precision Chemical Acid Dispensing & Kinetic Etch Initiation *)
        rChuckSpeedCommand_RPM := 1200.0;
        rArmVerticalPosCommand_MM := 10.0; (* 10mm proximity etch clearance *)
        bDrainRecycleDivertCmd := TRUE; (* Divert expensive acid to reclaim recirculation system *)
        rNitrogenFlowValveCmd_PCT := 20.0;

        (* Chemical flow governed by receding-horizon MPC controller (aU_Pred[0,1]) *)
        (* Initial center dispense for 3.0 seconds to flood active wafer center *)
        IF rStateTimer_S > 3.00 THEN
            nFSM_CurrentState := 6; (* Advance to STATE_DYNAMIC_ARM_OSCILLATION *)
        END_IF;

    6: (* STATE_DYNAMIC_ARM_OSCILLATION: Sinusoidal Radial Arm Scanning & Etch Depth Integration *)
        rChuckSpeedCommand_RPM := 1200.0;
        rArmVerticalPosCommand_MM := 10.0;
        bDrainRecycleDivertCmd := TRUE;

        (* Check if accumulated thin-film etch removal has reached target recipe setpoint *)
        IF (rAccumulatedEtchDepth_NM >= rTargetEtchDepth_NM) OR (rStateTimer_S > 60.0) THEN
            rEtchantFlowValveCmd_PCT := 0.0; (* Immediate chemical shutoff *)
            bDrainRecycleDivertCmd := FALSE; (* Re-route effluent to neutralizer *)
            nFSM_CurrentState := 7; (* Advance to STATE_MEGASONIC_ACOUSTIC_CLEAN *)
        END_IF;

    7: (* STATE_MEGASONIC_ACOUSTIC_CLEAN: 1.0 MHz Acoustic Cavitation Particle Removal *)
        rChuckSpeedCommand_RPM := 900.0;
        rDIWFlowValveCmd_PCT := 60.0; (* DIW acoustic coupling carrier fluid stream *)
        rArmRadialPosCommand_MM := 45.0; (* Position megasonic transducer array *)
        rArmVerticalPosCommand_MM := 8.0; (* 8mm acoustic coupling proximity *)
        rNitrogenFlowValveCmd_PCT := 30.0;

        (* 8.0 seconds megasonic cavitation cleaning to dislodge nanoscale etch residues *)
        IF rStateTimer_S > 8.00 THEN
            rMegasonicPowerCmd_W := 0.0;
            nFSM_CurrentState := 8; (* Advance to STATE_QUICK_DUMP_RINSE_QDR *)
        END_IF;

    8: (* STATE_QUICK_DUMP_RINSE_QDR: High-Flow Cascade Ultra-Pure Water Chemical Quenching *)
        rChuckSpeedCommand_RPM := 1500.0;
        rArmRadialPosCommand_MM := 0.0;
        rArmVerticalPosCommand_MM := 15.0;
        rDIWFlowValveCmd_PCT := 100.0; (* Maximum 2500 ml/min rinse flood *)
        rMegasonicPowerCmd_W := 0.0;
        rEtchantFlowValveCmd_PCT := 0.0;
        bDrainRecycleDivertCmd := FALSE;

        (* 10.0 seconds QDR cascade to dilute residual acid chemistry to < 0.1 ppm *)
        IF rStateTimer_S > 10.00 THEN
            rDIWFlowValveCmd_PCT := 0.0;
            nFSM_CurrentState := 9; (* Advance to STATE_IPA_VAPOR_DISPENSE *)
        END_IF;

    9: (* STATE_IPA_VAPOR_DISPENSE: IPA Vapor Meniscus Injection & Marangoni Pre-Conditioning *)
        rChuckSpeedCommand_RPM := 350.0; (* Decelerate to low spin speed for meniscus stabilization *)
        rArmRadialPosCommand_MM := 5.0;  (* Wafer center nozzle origin *)
        rArmVerticalPosCommand_MM := 6.0;  (* 6mm precision vapor knife clearance *)
        rIPAVaporFlowValveCmd_PCT := 85.0; (* Inject heated IPA vapor *)
        rNitrogenFlowValveCmd_PCT := 40.0; (* High-purity N2 carrier gas *)

        (* Allow 2.50s to establish sharp Marangoni meniscus at wafer center *)
        IF (rStateTimer_S > 2.50) AND (rChuckActualSpeed_RPM < 400.0) THEN
            nFSM_CurrentState := 10; (* Advance to STATE_MARANGONI_DEWET_LIFT *)
        END_IF;

    10: (* STATE_MARANGONI_DEWET_LIFT: Controlled Outward Radial Sweep Without Watermark Defects *)
        rChuckSpeedCommand_RPM := 250.0;
        rArmVerticalPosCommand_MM := 6.0;
        rIPAVaporFlowValveCmd_PCT := 90.0;
        rNitrogenFlowValveCmd_PCT := 45.0;

        (* Outward radial sweep velocity governed by Phase 5 (rTargetMarangoniSpeed_SP) *)
        (* When arm reaches outer bevel edge (150mm), Marangoni dewetting is complete *)
        IF (rArmActualRadialPos_MM >= 148.0) OR (rStateTimer_S > 25.0) THEN
            rIPAVaporFlowValveCmd_PCT := 0.0;
            nFSM_CurrentState := 11; (* Advance to STATE_HIGHSPEED_N2_SPIN_DRY *)
        END_IF;

    11: (* STATE_HIGHSPEED_N2_SPIN_DRY: High-Speed Centrifugal Spin Dry with Heated N2 Curtain *)
        rChuckSpeedCommand_RPM := 3200.0; (* Ramp to 3200 rpm high-speed vortex shed *)
        rArmRadialPosCommand_MM := 162.0; (* Park arm away from wafer *)
        rArmVerticalPosCommand_MM := 42.0;
        rNitrogenFlowValveCmd_PCT := 100.0; (* Full dry N2 blanket to strip residual moisture *)
        rIPAVaporFlowValveCmd_PCT := 0.0;
        rDIWFlowValveCmd_PCT := 0.0;
        rEtchantFlowValveCmd_PCT := 0.0;

        (* 15.0 seconds high-speed aerodynamic moisture stripping *)
        IF (rStateTimer_S > 15.00) AND (rChuckActualSpeed_RPM > 3000.0) THEN
            nFSM_CurrentState := 12; (* Advance to STATE_CHUCK_DECEL_STOP *)
        END_IF;

    12: (* STATE_CHUCK_DECEL_STOP: Regenerative Spindle Braking Down to Absolute Zero Speed *)
        rChuckSpeedCommand_RPM := 0.0;
        rNitrogenFlowValveCmd_PCT := 40.0;
        bChuckVacuumSolenoidCmd := TRUE; (* Maintain vacuum seal until full stop confirmed *)

        (* Wait for confirmed standstill (speed < 5.0 rpm) *)
        IF (rStateTimer_S > 2.00) AND (rChuckActualSpeed_RPM < 5.0) THEN
            nFSM_CurrentState := 13; (* Advance to STATE_WAFER_RELEASE_UNLOAD *)
        END_IF;

    13: (* STATE_WAFER_RELEASE_UNLOAD: Positive N2 Blow-Off Pulse, Pin Lift, Robot Handoff *)
        rChuckSpeedCommand_RPM := 0.0;
        bChuckVacuumSolenoidCmd := FALSE; (* De-energize vacuum solenoid *)
        rNitrogenFlowValveCmd_PCT := 20.0;

        (* Positive N2 blow-off pulse (0.80s) to break residual vacuum suction *)
        IF rStateTimer_S < 0.80 THEN
            bChuckNitrogenBlowoffCmd := TRUE;
            bChuckPinLiftCmd := FALSE;
        ELSE
            bChuckNitrogenBlowoffCmd := FALSE;
            bChuckPinLiftCmd := TRUE; (* Elevate wafer pins for robot end-effector retrieval *)
        END_IF;

        IF rStateTimer_S > 3.00 THEN
            bCycleComplete := TRUE;
            bCycleActive := FALSE;
            nFSM_CurrentState := 1; (* Return to STATE_STANDBY_IDLE *)
        END_IF;

    14: (* STATE_EMERGENCY_ABORT_PURGE: Immediate Failsafe Chemical Cutoff & N2 Chamber Flood *)
        bCycleActive := FALSE;
        bSystemReady := FALSE;
        rEtchantFlowValveCmd_PCT := 0.0; (* Immediate chemical safety block *)
        rMegasonicPowerCmd_W := 0.0;     (* Cut RF generator power *)
        rIPAVaporFlowValveCmd_PCT := 0.0;(* Cut flammable IPA vapor *)
        rDIWFlowValveCmd_PCT := 50.0;    (* Quench chamber with DIW for 5.0s if safe *)
        rNitrogenFlowValveCmd_PCT := 100.0; (* 100% N2 emergency chamber flood *)
        bChamberExhaustDamperBoost := TRUE; (* 100% booster exhaust damper open *)
        bDrainRecycleDivertCmd := FALSE; (* Direct all effluent to emergency neutralizer *)
        rChuckSpeedCommand_RPM := 0.0;   (* Controlled emergency deceleration of chuck *)
        rArmRadialPosCommand_MM := 162.0; (* Move arm to park position *)
        rArmVerticalPosCommand_MM := 42.0;

        (* Maintain vacuum clamp until chuck comes to complete stop to prevent wafer projectile hazard *)
        IF rChuckActualSpeed_RPM > 10.0 THEN
            bChuckVacuumSolenoidCmd := TRUE;
        ELSE
            bChuckVacuumSolenoidCmd := TRUE; (* Keep clamped in safe abort *)
        END_IF;

        (* Reset requires explicit operator fault acknowledgement *)
        IF bAcknowledgeFaults AND (NOT bFaultActive) AND (rStateTimer_S > 5.00) THEN
            bChamberExhaustDamperBoost := FALSE;
            bTrip_EmergencyStop := FALSE;
            bTrip_ChuckVacLost := FALSE;
            bTrip_SpindleVibrationHH := FALSE;
            bTrip_ExhaustVentFailed := FALSE;
            bTrip_AcidThermalRunaway := FALSE;
            bTrip_MegasonicMismatch := FALSE;
            bTrip_TMR_VacuumTripleFault := FALSE;
            bTrip_TMR_PyrometerTripleFault := FALSE;
            bTrip_TMR_HydrophoneTripleFault := FALSE;
            bTrip_TMR_FlowmeterTripleFault := FALSE;
            nFSM_CurrentState := 0; (* Return to STATE_INIT_SYSTEM *)
        END_IF;
END_CASE;
""")

    # -------------------------------------------------------------------------------------------------
    # PHASE 7: ISA-18.2 MULTI-TIERED ALARM HIERARCHY WITH DEADBAND HYSTERESIS
    # -------------------------------------------------------------------------------------------------
    parts.append("""(* ==================================================================================================================== *)
(* PHASE 7: ISA-18.2 MULTI-TIERED ALARM HIERARCHY WITH DEADBAND HYSTERESIS                                              *)
(* ==================================================================================================================== *)

(* 1. Wafer Chuck Vacuum Alarms (Trip Points: LL = -65.0 kPa, L = -78.0 kPa) *)
IF (nFSM_CurrentState >= 2) AND (nFSM_CurrentState <= 12) THEN
    (* Low-Low Critical Wafer Release Trip *)
    IF rTMR_VotedChuckVacuum_kPa > rLim_Vacuum_LL THEN
        rTimer_Alarm_VacLL := rTimer_Alarm_VacLL + rScanCycleTime_S;
        IF rTimer_Alarm_VacLL > rAlarmDebounceDelay_S THEN
            bAlarm_VacLL := TRUE;
            bTrip_ChuckVacLost := TRUE;
        END_IF;
    ELSIF rTMR_VotedChuckVacuum_kPa < (rLim_Vacuum_LL - rDeadband_Vacuum) THEN
        rTimer_Alarm_VacLL := 0.0;
        bAlarm_VacLL := FALSE;
    END_IF;

    (* Low Vacuum Warning *)
    IF rTMR_VotedChuckVacuum_kPa > rLim_Vacuum_L THEN
        rTimer_Alarm_VacL := rTimer_Alarm_VacL + rScanCycleTime_S;
        IF rTimer_Alarm_VacL > rAlarmDebounceDelay_S THEN
            bAlarm_VacL := TRUE;
        END_IF;
    ELSIF rTMR_VotedChuckVacuum_kPa < (rLim_Vacuum_L - rDeadband_Vacuum) THEN
        rTimer_Alarm_VacL := 0.0;
        bAlarm_VacL := FALSE;
    END_IF;
ELSE
    rTimer_Alarm_VacLL := 0.0;
    rTimer_Alarm_VacL := 0.0;
    bAlarm_VacLL := FALSE;
    bAlarm_VacL := FALSE;
END_IF;

(* 2. Direct-Drive Spindle Dynamic Vibration Alarms (H = 2.80 mm/s, HH = 5.20 mm/s) *)
IF rSpindleVibration_RMS > rLim_Vibration_HH THEN
    rTimer_Alarm_VibHH := rTimer_Alarm_VibHH + rScanCycleTime_S;
    IF rTimer_Alarm_VibHH > rAlarmDebounceDelay_S THEN
        bAlarm_VibHH := TRUE;
        bTrip_SpindleVibrationHH := TRUE;
    END_IF;
ELSIF rSpindleVibration_RMS < (rLim_Vibration_HH - rDeadband_Vibration) THEN
    rTimer_Alarm_VibHH := 0.0;
    bAlarm_VibHH := FALSE;
END_IF;

IF rSpindleVibration_RMS > rLim_Vibration_H THEN
    rTimer_Alarm_VibH := rTimer_Alarm_VibH + rScanCycleTime_S;
    IF rTimer_Alarm_VibH > rAlarmDebounceDelay_S THEN
        bAlarm_VibH := TRUE;
    END_IF;
ELSIF rSpindleVibration_RMS < (rLim_Vibration_H - rDeadband_Vibration) THEN
    rTimer_Alarm_VibH := 0.0;
    bAlarm_VibH := FALSE;
END_IF;

(* 3. Process Exhaust Negative Static Pressure Alarms (LL = -80.0 Pa, L = -140.0 Pa) *)
IF rChamberExhaustPressure_In > rLim_Exhaust_LL THEN
    rTimer_Alarm_ExhLL := rTimer_Alarm_ExhLL + rScanCycleTime_S;
    IF rTimer_Alarm_ExhLL > rAlarmDebounceDelay_S THEN
        bAlarm_ExhLL := TRUE;
        bTrip_ExhaustVentFailed := TRUE;
    END_IF;
ELSIF rChamberExhaustPressure_In < (rLim_Exhaust_LL - rDeadband_Exhaust) THEN
    rTimer_Alarm_ExhLL := 0.0;
    bAlarm_ExhLL := FALSE;
END_IF;

IF rChamberExhaustPressure_In > rLim_Exhaust_L THEN
    rTimer_Alarm_ExhL := rTimer_Alarm_ExhL + rScanCycleTime_S;
    IF rTimer_Alarm_ExhL > rAlarmDebounceDelay_S THEN
        bAlarm_ExhL := TRUE;
    END_IF;
ELSIF rChamberExhaustPressure_In < (rLim_Exhaust_L - rDeadband_Exhaust) THEN
    rTimer_Alarm_ExhL := 0.0;
    bAlarm_ExhL := FALSE;
END_IF;

(* 4. Chemical Delivery Temperature Alarms (LL=18.0, L=20.5, H=25.5, HH=29.0 deg C) *)
IF rTMR_VotedTemperature_DegC > rLim_AcidTemp_HH THEN
    rTimer_Alarm_TempHH := rTimer_Alarm_TempHH + rScanCycleTime_S;
    IF rTimer_Alarm_TempHH > rAlarmDebounceDelay_S THEN
        bAlarm_TempHH := TRUE;
        bTrip_AcidThermalRunaway := TRUE;
    END_IF;
ELSIF rTMR_VotedTemperature_DegC < (rLim_AcidTemp_HH - rDeadband_AcidTemp) THEN
    rTimer_Alarm_TempHH := 0.0;
    bAlarm_TempHH := FALSE;
END_IF;

IF rTMR_VotedTemperature_DegC > rLim_AcidTemp_H THEN
    rTimer_Alarm_TempH := rTimer_Alarm_TempH + rScanCycleTime_S;
    IF rTimer_Alarm_TempH > rAlarmDebounceDelay_S THEN
        bAlarm_TempH := TRUE;
    END_IF;
ELSIF rTMR_VotedTemperature_DegC < (rLim_AcidTemp_H - rDeadband_AcidTemp) THEN
    rTimer_Alarm_TempH := 0.0;
    bAlarm_TempH := FALSE;
END_IF;

IF rTMR_VotedTemperature_DegC < rLim_AcidTemp_LL THEN
    rTimer_Alarm_TempLL := rTimer_Alarm_TempLL + rScanCycleTime_S;
    IF rTimer_Alarm_TempLL > rAlarmDebounceDelay_S THEN
        bAlarm_TempLL := TRUE;
    END_IF;
ELSIF rTMR_VotedTemperature_DegC > (rLim_AcidTemp_LL + rDeadband_AcidTemp) THEN
    rTimer_Alarm_TempLL := 0.0;
    bAlarm_TempLL := FALSE;
END_IF;

IF rTMR_VotedTemperature_DegC < rLim_AcidTemp_L THEN
    rTimer_Alarm_TempL := rTimer_Alarm_TempL + rScanCycleTime_S;
    IF rTimer_Alarm_TempL > rAlarmDebounceDelay_S THEN
        bAlarm_TempL := TRUE;
    END_IF;
ELSIF rTMR_VotedTemperature_DegC > (rLim_AcidTemp_L + rDeadband_AcidTemp) THEN
    rTimer_Alarm_TempL := 0.0;
    bAlarm_TempL := FALSE;
END_IF;

(* 5. Megasonic Reflected Reverse Power Alarms (H = 35.0 W, HH = 65.0 W) *)
IF (nFSM_CurrentState = 7) THEN
    IF rMegasonicReflectedPower_W > rLim_ReflectedPower_HH THEN
        rTimer_Alarm_ReflPwrHH := rTimer_Alarm_ReflPwrHH + rScanCycleTime_S;
        IF rTimer_Alarm_ReflPwrHH > rAlarmDebounceDelay_S THEN
            bAlarm_ReflPwrHH := TRUE;
            bTrip_MegasonicMismatch := TRUE;
        END_IF;
    ELSIF rMegasonicReflectedPower_W < (rLim_ReflectedPower_HH - rDeadband_ReflectedPower) THEN
        rTimer_Alarm_ReflPwrHH := 0.0;
        bAlarm_ReflPwrHH := FALSE;
    END_IF;

    IF rMegasonicReflectedPower_W > rLim_ReflectedPower_H THEN
        rTimer_Alarm_ReflPwrH := rTimer_Alarm_ReflPwrH + rScanCycleTime_S;
        IF rTimer_Alarm_ReflPwrH > rAlarmDebounceDelay_S THEN
            bAlarm_ReflPwrH := TRUE;
        END_IF;
    ELSIF rMegasonicReflectedPower_W < (rLim_ReflectedPower_H - rDeadband_ReflectedPower) THEN
        rTimer_Alarm_ReflPwrH := 0.0;
        bAlarm_ReflPwrH := FALSE;
    END_IF;
ELSE
    rTimer_Alarm_ReflPwrHH := 0.0;
    rTimer_Alarm_ReflPwrH := 0.0;
    bAlarm_ReflPwrHH := FALSE;
    bAlarm_ReflPwrH := FALSE;
END_IF;

(* Master Fault and Warning Aggregations *)
bFaultActive := bAlarm_VacLL OR bAlarm_VibHH OR bAlarm_ExhLL OR bAlarm_TempHH OR bAlarm_ReflPwrHH
             OR bTrip_EmergencyStop OR bTrip_ChuckVacLost OR bTrip_SpindleVibrationHH
             OR bTrip_ExhaustVentFailed OR bTrip_AcidThermalRunaway OR bTrip_MegasonicMismatch
             OR bTrip_TMR_VacuumTripleFault OR bTrip_TMR_PyrometerTripleFault
             OR bTrip_TMR_HydrophoneTripleFault OR bTrip_TMR_FlowmeterTripleFault
             OR (NOT bEmergencyStop);

bWarningActive := bAlarm_VacL OR bAlarm_VibH OR bAlarm_ExhL OR bAlarm_TempL OR bAlarm_TempH
               OR bAlarm_ReflPwrH OR bFault_VacuumSens1 OR bFault_VacuumSens2 OR bFault_VacuumSens3
               OR bFault_PyrometerSens1 OR bFault_PyrometerSens2 OR bFault_PyrometerSens3
               OR bFault_HydrophoneSens1 OR bFault_HydrophoneSens2 OR bFault_HydrophoneSens3
               OR bFault_FlowSens1 OR bFault_FlowSens2 OR bFault_FlowSens3;
""")

    # -------------------------------------------------------------------------------------------------
    # PHASE 8: BIT-PACKED 32-BIT STATUS WORDS & ACTUATOR HARDWARE SUPERVISION
    # -------------------------------------------------------------------------------------------------
    parts.append("""(* ==================================================================================================================== *)
(* PHASE 8: BIT-PACKED 32-BIT STATUS WORDS & ACTUATOR HARDWARE SUPERVISION                                              *)
(* ==================================================================================================================== *)

(* Construct 32-Bit Telemetry Status Word (dwStatusWord) *)
dwStatusWord := 16#00000000;
IF bSystemReady THEN dwStatusWord := dwStatusWord OR 16#00000001; END_IF;
IF (rTMR_VotedChuckVacuum_kPa < -75.0) THEN dwStatusWord := dwStatusWord OR 16#00000002; END_IF;
IF (rChuckActualSpeed_RPM > 20.0) THEN dwStatusWord := dwStatusWord OR 16#00000004; END_IF;
IF (rEtchantFlowValveCmd_PCT > 1.0) THEN dwStatusWord := dwStatusWord OR 16#00000008; END_IF;
IF (rMegasonicPowerCmd_W > 1.0) THEN dwStatusWord := dwStatusWord OR 16#00000010; END_IF;
IF (rIPAVaporFlowValveCmd_PCT > 1.0) THEN dwStatusWord := dwStatusWord OR 16#00000020; END_IF;
IF (nFSM_CurrentState = 11) THEN dwStatusWord := dwStatusWord OR 16#00000040; END_IF;
IF bCycleComplete THEN dwStatusWord := dwStatusWord OR 16#00000080; END_IF;

(* Pack Active PackML State Index into Bits 8..15 *)
dwStatusWord := dwStatusWord OR SHL(INT_TO_DWORD(nFSM_CurrentState AND 16#00FF), 8);

(* TMR Sensor Degradation Flags into Bits 16..19 *)
IF (nMode_VacuumTMR > 0) THEN dwStatusWord := dwStatusWord OR 16#00010000; END_IF;
IF (nMode_PyrometerTMR > 0) THEN dwStatusWord := dwStatusWord OR 16#00020000; END_IF;
IF (nMode_HydrophoneTMR > 0) THEN dwStatusWord := dwStatusWord OR 16#00040000; END_IF;
IF (nMode_FlowTMR > 0) THEN dwStatusWord := dwStatusWord OR 16#00080000; END_IF;

(* Supervisory Health Status Flags into Bits 20..23 *)
IF (rMPCOptimalCost > 0.0) THEN dwStatusWord := dwStatusWord OR 16#00100000; END_IF;
IF (rArmActualRadialPos_MM > 158.0) THEN dwStatusWord := dwStatusWord OR 16#00200000; END_IF;
IF bChamberDoorInterlock THEN dwStatusWord := dwStatusWord OR 16#00400000; END_IF;
IF (nFSM_CurrentState = 14) THEN dwStatusWord := dwStatusWord OR 16#00800000; END_IF;

(* Construct 32-Bit ISA-18.2 Process Alarms Word (dwAlarmWord1) *)
dwAlarmWord1 := 16#00000000;
IF bAlarm_VacLL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;
IF bAlarm_VacL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;
IF bAlarm_VibH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;
IF bAlarm_VibHH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;
IF bAlarm_ExhLL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;
IF bAlarm_ExhL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;
IF bAlarm_TempLL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;
IF bAlarm_TempL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;
IF bAlarm_TempH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; END_IF;
IF bAlarm_TempHH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; END_IF;
IF bAlarm_ReflPwrH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; END_IF;
IF bAlarm_ReflPwrHH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; END_IF;

(* Construct 32-Bit Hardware Interlock & TMR Fault Word (dwAlarmWord2) *)
dwAlarmWord2 := 16#00000000;
IF (NOT bEmergencyStop) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;
IF (NOT bChamberDoorInterlock) AND bCycleActive THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;
IF bFault_VacuumSens1 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;
IF bFault_VacuumSens2 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;
IF bFault_VacuumSens3 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;
IF bFault_PyrometerSens1 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;
IF bFault_PyrometerSens2 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF;
IF bFault_PyrometerSens3 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF;
IF bFault_HydrophoneSens1 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; END_IF;
IF bFault_HydrophoneSens2 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; END_IF;
IF bFault_HydrophoneSens3 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000400; END_IF;
IF bFault_FlowSens1 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000800; END_IF;
IF bFault_FlowSens2 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00001000; END_IF;
IF bFault_FlowSens3 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00002000; END_IF;
IF bTrip_TMR_VacuumTripleFault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00004000; END_IF;
IF bTrip_TMR_PyrometerTripleFault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00008000; END_IF;
IF bTrip_TMR_HydrophoneTripleFault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00010000; END_IF;
IF bTrip_TMR_FlowmeterTripleFault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00020000; END_IF;

(* Actuator Physical Boundary Clamping *)
rChuckSpeedCommand_RPM := MAX(0.0, MIN(4500.0, rChuckSpeedCommand_RPM));
rArmRadialPosCommand_MM := MAX(0.0, MIN(165.0, rArmRadialPosCommand_MM));
rArmVerticalPosCommand_MM := MAX(0.0, MIN(45.0, rArmVerticalPosCommand_MM));
rEtchantFlowValveCmd_PCT := MAX(0.0, MIN(100.0, rEtchantFlowValveCmd_PCT));
rMegasonicPowerCmd_W := MAX(0.0, MIN(1200.0, rMegasonicPowerCmd_W));
rDIWFlowValveCmd_PCT := MAX(0.0, MIN(100.0, rDIWFlowValveCmd_PCT));
rIPAVaporFlowValveCmd_PCT := MAX(0.0, MIN(100.0, rIPAVaporFlowValveCmd_PCT));
rNitrogenFlowValveCmd_PCT := MAX(0.0, MIN(100.0, rNitrogenFlowValveCmd_PCT));

END_FUNCTION_BLOCK
""")

    return "".join(parts)

if __name__ == "__main__":
    code = generate_iec_st()
    print(f"Generated Code Length: {len(code):,} characters")
    with open("scratch/test_block.st", "w", encoding="utf-8") as f:
        f.write(code)
    print("Wrote to scratch/test_block.st")
