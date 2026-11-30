import sys, os, uuid, json

# Part 1: Header, VAR_INPUT, VAR_OUTPUT
PART_1_HEADER_IO = """FUNCTION_BLOCK FB_Automotive_EV_HairpinStator_LaserStrippingWelding
(*
========================================================================================================================
LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - SYNTHETIC DATASET V7 MAX-PERSONA
COMMERCIAL AUTOMOTIVE & COMMERCIAL VEHICLES DIVISION - ELECTRIC POWERTRAIN MANUFACTURING
EV TRACTION MOTOR HAIRPIN STATOR MULTI-AXIS LASER STRIPPING & 3D VISION WELD JOINT FUSION
========================================================================================================================
SYSTEM SPECIFICATION:
  - Application Domain: High-Volume 800V Silicon-Carbide (SiC) Electric Vehicle Traction Motor Manufacturing Cell.
  - Workpiece Architecture: 48-Slot, 8-Layer Rectangular Oxygen-Free High-Conductivity (OFHC) Copper Hairpin Stator
    comprising 384 individual hairpin conductors forming 192 radial crown weld joint pairs per complete stator assembly.
  - Subsystem 1 (Kinematic Direct-Drive Indexing): High-torque direct-drive rotary indexing table (8-axis servo
    synchronization) equipped with a 26-bit optical absolute angle encoder delivering sub-arcsecond positioning repeatability
    for rapid slot-to-slot radial step advancement (360.0 deg / 48 slots = 7.5 deg circular pitch).
  - Subsystem 2 (Dynamic Optical Beam Delivery & Laser Sources):
      * Coaxial Hybrid Laser Fusion Head combining:
          1) 1,000 [W] Blue Diode Laser (450 [nm] center wavelength). Physics: Solid-state copper exhibits >65% optical
             absorption at 450 [nm] compared to <5% at 1064 [nm] at ambient temperature (20.0 [deg C]), establishing a
             stable, spatter-free liquid conduction melt pool without explosive keyhole boiling or copper ejection.
          2) 2,000 [W] Single-Mode Near-Infrared (NIR) Fiber Laser (1070 [nm] center wavelength, M2 < 1.1) delivering
             deep keyhole penetration fusion into the molten copper pool created by the blue diode laser.
      * High-Speed 3-Axis Galvo Scanner (X, Y scan mirrors with dynamic optical voice-coil Z-focus shifter) capable of
        high-frequency circular and figure-8 beam oscillation wobbling (wobble frequency 200.0 to 1,000.0 [Hz],
        wobble amplitude 0.20 to 1.50 [mm]) to bridge pin-to-pin joint gaps and homogenize the weld pool.
  - Subsystem 3 (Laser Insulation Enamel Ablation):
      * Pulsed nanosecond galvo rastering ablating high-temperature polyimide-amide / PEEK dielectric insulation coating
        (50.0 to 90.0 [um] layer thickness) from rectangular copper hairpin tips (3.20 [mm] x 1.80 [mm] cross-section)
        without thermal ablation damage or micro-pitting of the copper base metal.
  - Subsystem 4 (In-Process Metrology & Multi-Sensor TMR Architecture):
      * 2oo3 Triple Modular Redundancy (TMR) Coaxial Melt Pool Pyrometry: Dual-wavelength high-speed optical pyrometers
        (Channels 1 & 2) and high-speed InGaAs thermal machine vision camera (Channel 3) monitoring peak pool temperature
        (liquidus 1,085.0 [deg C], boiling threshold 2,562.0 [deg C]) with millisecond discrepancy accumulation timers.
      * 2oo3 TMR 3D Vision Profilometry: Coaxial chromatic confocal displacement sensor, laser triangulation sensor, and
        telecentric vision measuring joint gap clearance (delta G < 40.0 [um]) and radial crown height mismatch before welding.
      * In-Process Quality Assurance: Four-wire Kelvin contact micro-ohmmeter inspecting DC electrical resistance
        (R_joint <= 1.80 [uOhm]) post-weld to ensure zero inter-strand conduction loss and maximum motor phase efficiency.
========================================================================================================================
MATHEMATICAL FOUNDATIONS & CONTROL ARCHITECTURE:
  - 4x4 Discrete State-Space Dynamic Model:
      x[k+1] = A_d * x[k] + B_d * u[k] + L_obs * (y_meas[k] - C_d * x[k])
      y_est[k] = C_d * x[k] + D_d * u[k]
      where state vector x[k] in R^4 represents:
        x_1 = Direct-drive stator indexing table angular tracking error [mrad]
        x_2 = Galvo optical beam dynamic focal depth positioning deviation [um]
        x_3 = Molten copper weld puddle central core temperature [deg C]
        x_4 = Weld fusion nugget penetration depth [um]
      and control input vector u[k] in R^4 represents:
        u_1 = Blue diode laser pre-heating / conduction power command [W]
        u_2 = NIR fiber laser deep penetration welding power command [W]
        u_3 = Galvo dynamic Z-focus voice-coil linear velocity command [um/s]
        u_4 = Indexing table servo torque / angular acceleration command [mrad/s^2]
  - Receding-Horizon Model Predictive Control (MPC) with Projected Gradient Descent (PGD):
      Cost Function J = Sum_{j=1..Np} [ (x[k+j] - x_ref)^T * Q * (x[k+j] - x_ref) ]
                      + Sum_{j=0..Nc-1} [ Delta_u[k+j]^T * R * Delta_u[k+j] ]
                      + (x[k+Np] - x_ref)^T * P * (x[k+Np] - x_ref)
      Prediction horizon Np = 5, Control horizon Nc = 3.
      Subject to hard actuator box limits and slew rate constraints:
        0.0 [W] <= P_blue <= 1,000.0 [W], |dP_blue/dt| <= 50.0 [W/ms]
        0.0 [W] <= P_IR <= 2,200.0 [W],   |dP_IR/dt| <= 100.0 [W/ms]
        -300.0 [um] <= Delta_Z <= 300.0 [um], |d(Delta_Z)/dt| <= 25.0 [um/ms]
  - 2oo3 Triple Modular Redundant (TMR) Sensor Voting:
      Two independent TMR voting engines with hardware discrepancy accumulation timers:
        Engine A: Coaxial melt pool temperature (Pyrometer 1, Pyrometer 2, InGaAs Thermal Vision)
        Engine B: Pre-weld hairpin pin-to-pin joint gap (Triangulation, Confocal, Telecentric)
      Dynamic degradation: 3oo3 healthy -> 2oo3 voted median -> 1oo2 degraded mean -> 1oo1 fallback -> fail-safe hold.
  - ISA-18.2 Multi-Tiered Alarm Matrix:
      Four severity tiers (HH, H, L, LL) with deadband hysteresis:
        Melt Pool Temperature: HH = 2,150.0 [deg C], H = 1,950.0 [deg C], L = 1,250.0 [deg C], LL = 1,080.0 [deg C], deadband = 50.0 [deg C]
        Hairpin Joint Gap:     HH = 120.0 [um], H = 80.0 [um], deadband = 5.0 [um] (0.005 [mm])
        Joint Resistance:      HH = 3.50 [uOhm], H = 2.20 [uOhm], deadband = 0.10 [uOhm]
  - PackML 12-Stage Deterministic Production Finite State Machine (FSM):
      Sequences through: 0-Standby, 1-Stator Clamp, 2-Vision Pinpoint, 3-Galvo Focus Calibrate, 4-Laser Enamel Strip,
      5-Residual Blowoff, 6-Hairpin Twist Crown Form, 7-Pre-Weld Gap Check, 8-Hybrid Laser Pulse, 9-Melt Pool Freeze,
      10-Post-Weld Resistance Check, 11-Stator Index, 12-Cycle Complete, 13-Fault Hold, 14-Emergency Safe Hold.
========================================================================================================================
*)
VAR_INPUT
    (* Master Execution Commands & Safety Interlocks *)
    bEnable : BOOL; (* Master execution enable command for cyber-physical stator welding block [boolean] *)
    bReset : BOOL; (* Master system fault reset and latched alarm clearance request [boolean] *)
    bCycleStart : BOOL; (* Automatic stator welding cycle initiation command [boolean] *)
    bCycleStop : BOOL; (* Controlled cycle stop request at end of current hairpin weld pair [boolean] *)
    bEmergencyStop : BOOL; (* Hardware safety circuit emergency stop active interlock [boolean] *)
    bManualStepAck : BOOL; (* Semi-automatic step progression acknowledge trigger [boolean] *)
    bPurgeGasOverride : BOOL; (* Manual coaxial inert shielding gas purge valve override [boolean] *)

    (* Process Recipe & Quality Threshold Configuration *)
    nTotalStatorPinPairs : UINT; (* Total hairpin weld pairs in complete stator ring configuration [-] *)
    rStatorOuterDiameter_mm : REAL; (* Stator core outer lamination package diameter [mm] *)
    rStatorStackHeight_mm : REAL; (* Stator magnetic lamination active iron core stack length [mm] *)
    rWeldGapLimit_Max_um : REAL; (* Pre-weld maximum allowable copper pin joint clearance gap [um] *)
    rWeldResistanceLimit_Max_uOhm : REAL; (* Post-weld maximum acceptable Kelvin four-wire DC resistance [uOhm] *)
    rLaserBluePowerNominal_W : REAL; (* Blue diode 450nm pre-heat laser nominal power setpoint [W] *)
    rLaserIRPowerNominal_W : REAL; (* NIR fiber 1070nm keyhole penetration laser nominal power setpoint [W] *)
    rLaserWobbleRadius_mm : REAL; (* Galvo circular beam oscillation wobble trajectory radius [mm] *)
    rLaserWobbleFrequency_Hz : REAL; (* Galvo beam oscillation wobble frequency [Hz] *)
    rWeldPulseDuration_ms : REAL; (* Total active laser emission duration window per weld joint [ms] *)

    (* Kinematic Drive & Optical Scanner Telemetry *)
    rIndexerActualAngle_deg : REAL; (* Stator direct-drive rotary indexing table angular encoder position [deg] *)
    rIndexerActualSpeed_rpm : REAL; (* Direct-drive rotary indexing table angular velocity [rpm] *)
    rIndexerMotorTorque_Nm : REAL; (* Indexing table direct-drive servo motor electromagnetic torque [Nm] *)
    rGalvoX_Actual_mm : REAL; (* Laser optical galvo scanner mirror X actual position feedback [mm] *)
    rGalvoY_Actual_mm : REAL; (* Laser optical galvo scanner mirror Y actual position feedback [mm] *)
    rGalvoZ_Actual_mm : REAL; (* Dynamic optical Z-focus voice-coil displacement feedback [mm] *)

    (* 2oo3 Triple Modular Redundancy (TMR) Melt Pool Pyrometry & Thermal Vision Channels *)
    rPyroMeltPoolTemp_CH1_DegC : REAL; (* Coaxial dual-color high-speed optical pyrometer channel 1 [deg C] *)
    rPyroMeltPoolTemp_CH2_DegC : REAL; (* Coaxial dual-color high-speed optical pyrometer channel 2 [deg C] *)
    rThermalCamMeltTemp_CH3_DegC : REAL; (* Coaxial InGaAs high-speed thermal machine vision camera channel 3 [deg C] *)

    (* 2oo3 Triple Modular Redundancy (TMR) 3D Vision Profilometry Hairpin Gap Channels *)
    rVisionPinGap_CH1_um : REAL; (* High-resolution 3D laser sheet triangulation displacement sensor channel 1 [um] *)
    rVisionPinGap_CH2_um : REAL; (* Coaxial chromatic confocal optical displacement sensor channel 2 [um] *)
    rVisionPinGap_CH3_um : REAL; (* Telecentric high-magnification optical edge-detection camera channel 3 [um] *)

    (* 3D Vision Centroid Metrology & Hairpin Pinpoint Telemetry *)
    rVisionCrownCentroidX_mm : REAL; (* 3D machine vision measured hairpin joint center coordinate X [mm] *)
    rVisionCrownCentroidY_mm : REAL; (* 3D machine vision measured hairpin joint center coordinate Y [mm] *)
    rVisionCrownHeightZ_mm : REAL; (* 3D machine vision measured hairpin copper tip axial top height [mm] *)

    (* Auxiliary Utilities & Mechanical Tooling Telemetry *)
    rShieldGasFlowRate_Lpm : REAL; (* Coaxial nitrogen/argon shielding gas delivery volumetric flow rate [l/min] *)
    rShieldGasPressure_bar : REAL; (* Coaxial shielding gas delivery manifold supply pressure [bar] *)
    rExhaustAirFlow_m3h : REAL; (* Insulation enamel laser ablation fume extraction duct volumetric airflow [m3/h] *)
    rLaserChillerWaterTemp_DegC : REAL; (* Laser source and optics deionized cooling water supply temperature [deg C] *)
    rKelvinProbeActualResistance_uOhm : REAL; (* In-line four-wire Kelvin micro-ohmmeter contact DC resistance [uOhm] *)
    rStatorClampingPressure_bar : REAL; (* Pneumatic/hydraulic stator outer core clamping cylinder pressure [bar] *)
    rCrownTwistToolForce_kN : REAL; (* Servo crown twisting and pin compression tooling radial clamp force [kN] *)
END_VAR
VAR_OUTPUT
    (* Primary System Status & Execution Flags *)
    bSystemReady : BOOL; (* Master system interlocks satisfied, laser sources ready, table referenced [boolean] *)
    bCycleActive : BOOL; (* Stator hairpin processing cycle currently in active execution [boolean] *)
    bCycleComplete : BOOL; (* Full stator 192-pair welding cycle successfully completed [boolean] *)
    bSystemFault : BOOL; (* Master unrecoverable system fault active requiring operator reset [boolean] *)
    bEmergencyStopActive : BOOL; (* Safety circuit emergency stop active status [boolean] *)
    nActiveFSMState : INT; (* PackML active production state numerical enumeration index [-] *)
    sActiveFSMStateName : STRING[32]; (* PackML active production state descriptive text string [string] *)
    nCurrentWeldPairIndex : UINT; (* Currently active hairpin pin pair numerical sequence index [-] *)
    nTotalWeldsAccepted : UINT; (* Total hairpin weld joints passing all post-weld quality criteria [-] *)
    nTotalWeldsRejected : UINT; (* Total hairpin weld joints failing optical gap or Kelvin resistance [-] *)

    (* Real-Time Laser Actuation & Power Commands *)
    rLaserBluePowerCmd_W : REAL; (* Coaxial blue diode laser instantaneous emission power command [W] *)
    rLaserIRPowerCmd_W : REAL; (* Coaxial NIR fiber laser instantaneous emission power command [W] *)
    bLaserEmissionEnableCmd : BOOL; (* Hardware laser emission enable modulation signal [boolean] *)
    bLaserSafetyShutterOpenCmd : BOOL; (* Beam delivery optical safety shutter open command [boolean] *)

    (* Kinematic Motion & Optical Scanner Guidance *)
    rGalvoX_TargetPos_mm : REAL; (* Laser galvo optical scanner mirror X target position command [mm] *)
    rGalvoY_TargetPos_mm : REAL; (* Laser galvo optical scanner mirror Y target position command [mm] *)
    rGalvoZ_FocusOffset_mm : REAL; (* Dynamic optical Z-focus shifter voice-coil target position command [mm] *)
    rIndexerTargetAngle_deg : REAL; (* Stator direct-drive rotary indexing table target absolute angle [deg] *)
    bIndexerIndexTriggerCmd : BOOL; (* Rotary indexing table slot step initiation pulse trigger [boolean] *)

    (* Tooling Actuators & Pneumatic Solenoids *)
    bStatorClampActuateCmd : BOOL; (* Stator outer core pneumatic/hydraulic clamping cylinder actuate command [boolean] *)
    bCrownTwistActuateCmd : BOOL; (* Hairpin crown radial twisting and pin compression tool engage command [boolean] *)
    bKelvinProbeEngageCmd : BOOL; (* Four-wire Kelvin resistance measurement contact probe cylinder advance [boolean] *)
    bShieldGasSolenoidCmd : BOOL; (* Coaxial nitrogen/argon shielding gas delivery valve solenoid command [boolean] *)
    bExhaustFanStartCmd : BOOL; (* Laser ablation soot and fume extraction exhaust blower run command [boolean] *)
    bBlowoffNozzleSolenoidCmd : BOOL; (* Debris blow-off high-velocity nitrogen knife solenoid command [boolean] *)

    (* Cyber-Physical Observer Metrology & Voted Telemetry *)
    rVotedMeltPoolTemp_DegC : REAL; (* 2oo3 TMR voted instantaneous copper melt pool core temperature [deg C] *)
    rVotedHairpinGap_um : REAL; (* 2oo3 TMR voted pre-weld pin-to-pin joint interface clearance gap [um] *)
    rEstimatedMeltDepth_mm : REAL; (* State-space observer estimated copper weld nugget fusion depth [mm] *)
    rEstimatedCrownWeldHeight_mm : REAL; (* State-space observer estimated solid crown weld bead height [mm] *)
    rLastJointResistance_uOhm : REAL; (* Four-wire Kelvin measured DC resistance of most recent completed weld [uOhm] *)
    rCurrentCycleTime_s : REAL; (* Total elapsed cycle time for current complete stator processing [s] *)
    rAverageJointWeldTime_ms : REAL; (* Mean processing cycle duration per individual hairpin weld pair [ms] *)

    (* Bit-Packed Diagnostics & Alarm Status Words *)
    dwISAAlarmStatusWord : DWORD; (* ISA-18.2 32-bit bit-packed multi-tiered alarm status word [dword] *)
    dwSystemStatusWord : DWORD; (* 32-bit bit-packed system operational, interlock, and sensor health word [dword] *)
    bAlarmSummaryTrip : BOOL; (* Master summary alarm trip active boolean flag [boolean] *)
    bTMRMeltPoolDegraded : BOOL; (* Coaxial pyrometry 2oo3 TMR voting running in degraded sensor mode [boolean] *)
    bTMRVisionGapDegraded : BOOL; (* 3D vision profilometry 2oo3 TMR voting running in degraded sensor mode [boolean] *)
END_VAR
"""

print("Part 1 defined, length:", len(PART_1_HEADER_IO))
