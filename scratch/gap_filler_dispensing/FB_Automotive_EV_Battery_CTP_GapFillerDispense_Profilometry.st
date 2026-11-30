FUNCTION_BLOCK FB_Automotive_EV_Battery_CTP_GapFillerDispense_Profilometry
(* ==================================================================================================== *)
(* LUMINA V7 PRINCIPAL AUTOMATION FELLOW - CYBER-PHYSICAL SYSTEMS ARCHITECTURE                          *)
(* Asset      : EV Battery Cell-to-Pack (CTP) Automated 2-Part (2K) TIM Dispensing & Profilometry       *)
(* Domain     : Automotive & Commercial Vehicle Manufacturing — Gigafactory Pack Assembly                *)
(* Standards  : IEC 61131-3 Ed.3, OMAC PackML ISA-TR88.00.02 (17-State), ANSI/ISA-18.2 Alarm Mgmt,     *)
(*              ISO 13849-1 Category 4 Performance Level e (Cat 4 PL e), IEC 61508 SIL 3                *)
(* Control    : First-Principles Thixotropic Non-Newtonian Rheology Observer (Herschel-Bulkley / Casson),*)
(*              8x8 Discrete State-Space Dynamic Model, Receding-Horizon MPC (N=8 Horizon),              *)
(*              2oo3 Triple Modular Redundancy (TMR) Voting across 4 Critical Transducer Triads,         *)
(*              Robot TCP Path Velocity Feedforward & Real-Time 3D Laser Profilometer Closed-Loop Trim   *)
(* ==================================================================================================== *)

VAR_INPUT
    (* --- Supervisory & Sequence Control Commands --- *)
    bCmd_SystemEnable                 : BOOL;   (* Master system enable supervisory command [-] *)
    bCmd_StartDispenseCycle           : BOOL;   (* Initiate battery pack gap filler dispense cycle [-] *)
    bCmd_StopCycle                    : BOOL;   (* Orderly stop cycle command [-] *)
    bCmd_Abort                        : BOOL;   (* Immediate emergency abort command [-] *)
    bCmd_ResetAlarms                  : BOOL;   (* ISA-18.2 fault acknowledge and alarm reset command [-] *)
    bCmd_PurgeRoutine                 : BOOL;   (* Initiate static mixer purge / flush sequence [-] *)
    bCmd_CalibrateProfilometer        : BOOL;   (* Trigger 3D laser profilometer zero/calibration [-] *)
    bCmd_ManualOverride               : BOOL;   (* Engineering manual jog / override mode [-] *)
    bCmd_DryRunMode                   : BOOL;   (* Dry cycle trajectory simulation without extrusion [-] *)

    (* --- 6-Axis Articulated Robot TCP Trajectory Tracking & Synchronization --- *)
    rIn_RobotTCP_Velocity_mms         : REAL;   (* Robot TCP forward path velocity [mm/s] *)
    rIn_RobotTCP_PosX_mm              : REAL;   (* Robot TCP Cartesian position X coordinate [mm] *)
    rIn_RobotTCP_PosY_mm              : REAL;   (* Robot TCP Cartesian position Y coordinate [mm] *)
    rIn_RobotTCP_PosZ_mm              : REAL;   (* Robot TCP Cartesian position Z coordinate [mm] *)
    rIn_RobotTCP_PathCurvature_rad_mm : REAL;   (* Trajectory path curvature kappa = 1/R [rad/mm] *)
    bIn_RobotDispenseTrigger          : BOOL;   (* Digital dispense trigger flag from robot controller [-] *)
    bIn_RobotInMotion                 : BOOL;   (* Robot TCP motion active flag [-] *)
    bIn_RobotCornerDecelZone          : BOOL;   (* Cornering deceleration zone active flag [-] *)
    rIn_RobotCornerRadius_mm          : REAL;   (* Corner blend fillet radius [mm] *)

    (* --- Gap Filler Bead Geometry & Process Setpoints --- *)
    rIn_TargetBeadWidth_mm            : REAL;   (* Nominal target bead width setpoint [mm] *)
    rIn_TargetBeadHeight_mm           : REAL;   (* Nominal target bead height setpoint [mm] *)
    rIn_TargetMixRatio_A_to_B         : REAL;   (* Target volumetric mix ratio Part A to Part B [ratio] *)
    rIn_TargetTrayClearance_mm        : REAL;   (* Nominal standoff clearance from nozzle tip to tray [mm] *)
    rIn_TargetExtrusionPrePressure_bar: REAL;   (* Nozzle pre-pressurization target before bead start [bar] *)
    rIn_SnuffBackVolume_mL            : REAL;   (* Suck-back decompression volume at bead end [mL] *)

    (* --- Triad 1: Resin (Part A) Metering Chamber Pressure Transducers (2oo3 TMR) --- *)
    rIn_Press_PartA_PT01_bar          : REAL;   (* Metering cylinder A pressure transducer Ch 1 [bar] *)
    rIn_Press_PartA_PT02_bar          : REAL;   (* Metering cylinder A pressure transducer Ch 2 [bar] *)
    rIn_Press_PartA_PT03_bar          : REAL;   (* Metering cylinder A pressure transducer Ch 3 [bar] *)

    (* --- Triad 2: Hardener (Part B) Metering Chamber Pressure Transducers (2oo3 TMR) --- *)
    rIn_Press_PartB_PT01_bar          : REAL;   (* Metering cylinder B pressure transducer Ch 1 [bar] *)
    rIn_Press_PartB_PT02_bar          : REAL;   (* Metering cylinder B pressure transducer Ch 2 [bar] *)
    rIn_Press_PartB_PT03_bar          : REAL;   (* Metering cylinder B pressure transducer Ch 3 [bar] *)

    (* --- Triad 3: Dynamic / Static Mixer Discharge Manifold Pressure Transducers (2oo3 TMR) --- *)
    rIn_Press_MixHead_PT01_bar        : REAL;   (* Mix head discharge pressure transducer Ch 1 [bar] *)
    rIn_Press_MixHead_PT02_bar        : REAL;   (* Mix head discharge pressure transducer Ch 2 [bar] *)
    rIn_Press_MixHead_PT03_bar        : REAL;   (* Mix head discharge pressure transducer Ch 3 [bar] *)

    (* --- Triad 4: Degassing Buffer Vacuum Chamber Pressure Transducers (2oo3 TMR) --- *)
    rIn_Vac_DegasChamber_PT01_mbar    : REAL;   (* Degas vacuum chamber pressure transducer Ch 1 [mbar] *)
    rIn_Vac_DegasChamber_PT02_mbar    : REAL;   (* Degas vacuum chamber pressure transducer Ch 2 [mbar] *)
    rIn_Vac_DegasChamber_PT03_mbar    : REAL;   (* Degas vacuum chamber pressure transducer Ch 3 [mbar] *)

    (* --- Process Thermal State Transducers --- *)
    rIn_Temp_PartA_degC               : REAL;   (* Metering block Part A material temperature [deg C] *)
    rIn_Temp_PartB_degC               : REAL;   (* Metering block Part B material temperature [deg C] *)
    rIn_Temp_MixNozzle_degC           : REAL;   (* Dispense nozzle tip material temperature [deg C] *)
    rIn_Temp_BatteryTray_degC         : REAL;   (* Battery tray cooling plate substrate surface temp [deg C] *)
    rIn_Temp_DegasTank_degC           : REAL;   (* Material degassing holding tank temperature [deg C] *)

    (* --- 3D Laser Triangulation Profilometer Sensor Signals --- *)
    rIn_LaserProfilometer_Width_mm    : REAL;   (* 3D laser measured bead width [mm] *)
    rIn_LaserProfilometer_Height_mm   : REAL;   (* 3D laser measured bead peak height [mm] *)
    rIn_LaserProfilometer_Area_mm2    : REAL;   (* 3D laser measured bead cross-sectional area [mm2] *)
    rIn_LaserProfilometer_Offset_mm   : REAL;   (* 3D laser measured bead centroid lateral offset [mm] *)
    rIn_LaserProfilometer_Intensity_Pct: REAL;  (* Optical triangulation receiver intensity [%] *)
    bIn_LaserProfilometer_Valid       : BOOL;   (* Laser profilometer valid measurement flag [-] *)
    bIn_LaserProfilometer_Error       : BOOL;   (* Laser profilometer internal hardware error flag [-] *)

    (* --- Electric Servo Dynamic Metering Rod Actuator Feedbacks --- *)
    rIn_Pos_ServoRodA_mm              : REAL;   (* Metering rod A linear position encoder feedback [mm] *)
    rIn_Pos_ServoRodB_mm              : REAL;   (* Metering rod B linear position encoder feedback [mm] *)
    rIn_Vel_ServoRodA_mms             : REAL;   (* Metering rod A linear velocity feedback [mm/s] *)
    rIn_Vel_ServoRodB_mms             : REAL;   (* Metering rod B linear velocity feedback [mm/s] *)
    rIn_Torque_ServoRodA_Nm           : REAL;   (* Metering rod A servo motor torque feedback [Nm] *)
    rIn_Torque_ServoRodB_Nm           : REAL;   (* Metering rod B servo motor torque feedback [Nm] *)
    rIn_DynamicMixerActual_RPM        : REAL;   (* Dynamic mixing spindle actual tachometer feedback [RPM] *)

    (* --- Bulk Unloading Drum Supply Feeder Inputs --- *)
    rIn_SupplyFeedPressureA_bar       : REAL;   (* Bulk drum follower plate feed pressure Part A [bar] *)
    rIn_SupplyFeedPressureB_bar       : REAL;   (* Bulk drum follower plate feed pressure Part B [bar] *)
    rIn_DrumLevelA_Pct                : REAL;   (* Bulk drum material remaining level Part A [%] *)
    rIn_DrumLevelB_Pct                : REAL;   (* Bulk drum material remaining level Part B [%] *)
    bIn_SupplyHoseDeaerationValveA    : BOOL;   (* Supply line Part A deaeration valve state [-] *)
    bIn_SupplyHoseDeaerationValveB    : BOOL;   (* Supply line Part B deaeration valve state [-] *)

    (* --- ISO 13849-1 Category 4 PL e Dual-Channel Safety Inputs --- *)
    bIn_Safety_DualCh_Estop_A         : BOOL;   (* Cell emergency stop push button line A [-] *)
    bIn_Safety_DualCh_Estop_B         : BOOL;   (* Cell emergency stop push button line B [-] *)
    bIn_Safety_DualCh_Gate_A          : BOOL;   (* Enclosure interlock safety gate switch line A [-] *)
    bIn_Safety_DualCh_Gate_B          : BOOL;   (* Enclosure interlock safety gate switch line B [-] *)
    bIn_Safety_DualCh_LightCurtain_A  : BOOL;   (* Entrance perimeter optical light curtain line A [-] *)
    bIn_Safety_DualCh_LightCurtain_B  : BOOL;   (* Entrance perimeter optical light curtain line B [-] *)
    bIn_Safety_BurstDiscRupture       : BOOL;   (* Dispense manifold burst disc overpressure rupture [-] *)
    bIn_Safety_AirPressureSwitch      : BOOL;   (* Pneumatic supply main pressure switch OK [-] *)
END_VAR

VAR_OUTPUT
    (* --- System Operational Status Flags --- *)
    bOut_SystemReady                  : BOOL;   (* Master dispensing cell ready for production [-] *)
    bOut_DispensingActive             : BOOL;   (* Dispensing active bead extrusion in progress [-] *)
    bOut_CycleComplete                : BOOL;   (* Battery pack gap filler dispense cycle finished [-] *)
    bOut_PurgeActive                  : BOOL;   (* Static/dynamic mixer purge routine in progress [-] *)
    bOut_CalibrationActive            : BOOL;   (* Profilometer zero calibration routine active [-] *)
    bOut_WarningActive                : BOOL;   (* Non-critical process warning active [-] *)
    bOut_FaultActive                  : BOOL;   (* Critical trip fault active [-] *)

    (* --- ISO 13849-1 Cat 4 PL e Safety Actuator Commands --- *)
    bOut_SafeTorqueOff_STO            : BOOL;   (* Cat 4 PL e STO actuator trip request [-] *)
    bOut_SafeStop1_SS1                : BOOL;   (* Cat 4 PL e Safe Stop 1 deceleration ramp request [-] *)
    bOut_SafetyEnclosureLocked        : BOOL;   (* Solenoid safety gate guard locking energized [-] *)

    (* --- Servo Drive & Fluid Actuator Velocity / Motion Commands --- *)
    rCmd_ServoRodA_Velocity_mms       : REAL;   (* Metering rod A servo drive velocity setpoint [mm/s] *)
    rCmd_ServoRodB_Velocity_mms       : REAL;   (* Metering rod B servo drive velocity setpoint [mm/s] *)
    rCmd_DynamicMixerMotor_RPM        : REAL;   (* Dynamic mixing spindle rotation speed command [RPM] *)
    rCmd_VacuumPumpSpeed_Pct          : REAL;   (* Degas vacuum pump VFD speed command [%] *)
    bCmd_DispenseNozzleShutoffValve   : BOOL;   (* High-pressure needle dispense shutoff valve open [-] *)
    bCmd_SnuffBackPistonActive        : BOOL;   (* Suck-back decompression anti-drool piston engaged [-] *)
    bCmd_BufferRefillValveA           : BOOL;   (* Metering cylinder A refill shuttle valve open [-] *)
    bCmd_BufferRefillValveB           : BOOL;   (* Metering cylinder B refill shuttle valve open [-] *)
    bCmd_DegasAgitatorMotor           : BOOL;   (* Vacuum degassing tank low-shear agitator run [-] *)

    (* --- Real-Time Process Measurements & Quality Diagnostics --- *)
    rOut_ActualMixRatio_A_to_B        : REAL;   (* Calculated instantaneous dynamic mix ratio A:B [ratio] *)
    rOut_TotalVolumeDispensed_mL      : REAL;   (* Cumulative dispensed volume for current battery pack [mL] *)
    rOut_VolumetricFlowRate_mLs       : REAL;   (* Real-time combined volumetric flow rate [mL/s] *)
    rOut_MixHeadBackpressure_bar      : REAL;   (* Voted dynamic mix head backpressure [bar] *)
    rOut_PartAPressure_bar            : REAL;   (* Voted resin Part A metering cylinder pressure [bar] *)
    rOut_PartBPressure_bar            : REAL;   (* Voted hardener Part B metering cylinder pressure [bar] *)
    rOut_DegasVacuum_mbar             : REAL;   (* Voted degassing vacuum chamber pressure [mbar] *)
    rOut_BeadWidthError_mm            : REAL;   (* Profilometer bead width deviation from target [mm] *)
    rOut_BeadHeightError_mm           : REAL;   (* Profilometer bead height deviation from target [mm] *)
    rOut_BeadCrossSectionArea_mm2     : REAL;   (* Measured bead cross-sectional profile area [mm2] *)
    rOut_EstimatedViscosity_Pa_s      : REAL;   (* Thixotropic observer estimated apparent viscosity [Pa.s] *)
    rOut_EstimatedYieldStress_Pa      : REAL;   (* Herschel-Bulkley non-Newtonian yield stress [Pa] *)
    rOut_ThixotropicRecoveryParam     : REAL;   (* Fluid structure kinetic breakdown parameter lambda [-] *)

    (* --- OMAC PackML & Industrial Telemetry Outputs --- *)
    iOut_PackML_State                 : DINT;   (* PackML 17-state operational status code [-] *)
    dwOut_SystemStatusWord            : DWORD;  (* 32-bit packed system status register [-] *)
    dwOut_DiagnosticWord              : DWORD;  (* 32-bit packed diagnostic register [-] *)
    dwOut_AlarmTripWord               : DWORD;  (* 32-bit packed ISA-18.2 trip and interlock word [-] *)
    rOut_SPC_BeadWidth_Cpk            : REAL;   (* Rolling 50-pack statistical quality Cpk bead width [-] *)
    rOut_SPC_BeadHeight_Cpk           : REAL;   (* Rolling 50-pack statistical quality Cpk bead height [-] *)
    rOut_SPC_BeadWidth_Mean_mm        : REAL;   (* Rolling 50-pack bead width sample mean [mm] *)
    rOut_SPC_BeadHeight_Mean_mm       : REAL;   (* Rolling 50-pack bead height sample mean [mm] *)
    rOut_SPC_BeadWidth_StdDev_mm      : REAL;   (* Rolling 50-pack bead width sample std deviation [mm] *)
    rOut_SPC_BeadHeight_StdDev_mm     : REAL;   (* Rolling 50-pack bead height sample std deviation [mm] *)
    bOut_QualityGatePassed            : BOOL;   (* Battery pack gap filler bead quality gate passed [-] *)
END_VAR

VAR
    (* --- Execution & Timing Infrastructure --- *)
    bInitDone                         : BOOL;   (* Cold-start matrix & parameter initialization flag [-] *)
    rTs                               : REAL;   (* Continuous cycle sampling period [s] *)
    iLoop_i                           : INT;    (* Generic matrix row iterator [-] *)
    iLoop_j                           : INT;    (* Generic matrix column iterator [-] *)
    iLoop_k                           : INT;    (* MPC horizon iteration index [-] *)
    iLoop_m                           : INT;    (* Actuator dimension iteration index [-] *)

    (* --- Physical Dimensions & Fluid Geometric Constants --- *)
    rArea_CylinderA_mm2               : REAL;   (* Cross-sectional area of metering rod cylinder A [mm2] *)
    rArea_CylinderB_mm2               : REAL;   (* Cross-sectional area of metering rod cylinder B [mm2] *)
    rRadius_Nozzle_mm                 : REAL;   (* Dispense nozzle orifice internal radius [mm] *)
    rLength_Nozzle_mm                 : REAL;   (* Dispense nozzle flow passage length [mm] *)
    rMaxServoVelA_mms                 : REAL;   (* Maximum allowable linear rod A velocity [mm/s] *)
    rMaxServoVelB_mms                 : REAL;   (* Maximum allowable linear rod B velocity [mm/s] *)
    rMaxSlewServoVelA_mms2            : REAL;   (* Maximum rod A acceleration slew limit [mm/s2] *)
    rMaxSlewServoVelB_mms2            : REAL;   (* Maximum rod B acceleration slew limit [mm/s2] *)
    rMaxPressure_bar                  : REAL;   (* Absolute maximum allowable manifold pressure [bar] *)

    (* --- Rheological Model Parameters (Herschel-Bulkley & Thixotropic Kinetics) --- *)
    rRheo_Tau0_Nominal_Pa             : REAL;   (* Baseline yield stress at reference temp [Pa] *)
    rRheo_K_Consistency_Pa_s          : REAL;   (* Consistency index K [Pa.s^n] *)
    rRheo_FlowBehavior_n              : REAL;   (* Pseudoplastic shear-thinning index n [-] *)
    rRheo_ActivationEnergy_J_mol      : REAL;   (* Arrhenius thermal activation energy E_a [J/mol] *)
    rRheo_GasConstant_J_mol_K         : REAL;   (* Universal gas constant R [J/(mol*K)] *)
    rRheo_T_Ref_K                     : REAL;   (* Rheological reference temperature (298.15 K = 25C) [K] *)
    rThix_BreakdownRate_a             : REAL;   (* Thixotropic structural breakdown coefficient a [1/s] *)
    rThix_RecoveryRate_b              : REAL;   (* Thixotropic structural recovery coefficient b [1/s] *)
    rThix_Lambda                      : REAL;   (* Current normalized structural parameter [0.0..1.0] [-] *)
    rShearRate_1_s                    : REAL;   (* Calculated apparent wall shear rate [1/s] *)
    rApparentViscosity_Pa_s           : REAL;   (* Computed instantaneous dynamic viscosity [Pa.s] *)

    (* --- Discrete 8x8 Cyber-Physical State-Space Matrices --- *)
    (* State Vector x: [Q_A [mL/s], Q_B [mL/s], P_mix [bar], W_bead [mm], H_bead [mm], lambda [-], T_fl [C], P_vac [mbar]] *)
    (* Input Vector u: [v_rodA [mm/s], v_rodB [mm/s], RPM_mix [RPM], Pump_vac [%]] *)
    matA                              : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A (8x8) *)
    matB                              : ARRAY[1..8, 1..4] OF REAL; (* Discrete input coupling matrix B (8x4) *)
    matC                              : ARRAY[1..8, 1..8] OF REAL; (* Discrete measurement matrix C (8x8) *)
    matD                              : ARRAY[1..8, 1..4] OF REAL; (* Discrete feedthrough matrix D (8x4) *)
    matL                              : ARRAY[1..8, 1..8] OF REAL; (* Discrete Luenberger observer gain matrix L (8x8) *)

    (* --- Dynamic State & Observer Vectors --- *)
    vecX                              : ARRAY[1..8] OF REAL; (* True plant discrete physical state vector *)
    vecX_hat                          : ARRAY[1..8] OF REAL; (* Luenberger estimated state vector *)
    vecX_ref                          : ARRAY[1..8] OF REAL; (* Dynamic tracking reference vector *)
    vecY_meas                         : ARRAY[1..8] OF REAL; (* Sensor measurement vector *)
    vecY_hat                          : ARRAY[1..8] OF REAL; (* Estimated sensor output vector *)
    vecInnovation                     : ARRAY[1..8] OF REAL; (* Observer innovation residual error vector *)
    vecU                              : ARRAY[1..4] OF REAL; (* Current unconstrained control input vector *)
    vecU_applied                      : ARRAY[1..4] OF REAL; (* Slew-rate clamped and saturated control input vector *)
    vecU_prev                         : ARRAY[1..4] OF REAL; (* Previous cycle control input vector *)

    (* --- Model Predictive Control (MPC) Weighting & Horizon Arrays --- *)
    matQ                              : ARRAY[1..8, 1..8] OF REAL; (* Quadratic state tracking error penalty matrix Q (8x8) *)
    matR                              : ARRAY[1..4, 1..4] OF REAL; (* Quadratic control effort penalty matrix R (4x4) *)
    matP_Term                         : ARRAY[1..8, 1..8] OF REAL; (* Terminal state penalty matrix P (8x8) *)
    mpcX                              : ARRAY[0..8, 1..8] OF REAL; (* MPC predicted state trajectory (N=8 horizon) *)
    mpcU                              : ARRAY[0..7, 1..4] OF REAL; (* MPC optimized control sequence (N=8 horizon) *)
    mpcU_Prev                         : ARRAY[1..4] OF REAL;       (* Previous applied MPC move *)
    mpcLambda                         : ARRAY[0..8, 1..8] OF REAL; (* MPC backward adjoint co-state trajectory *)
    mpcGradU                          : ARRAY[0..7, 1..4] OF REAL; (* MPC control gradient vector *)
    rMPC_PGD_Alpha                    : REAL; (* Projected Gradient Descent (PGD) step size factor [-] *)
    rMPC_StageCost                    : REAL; (* Computed stage tracking cost sum [-] *)
    rMPC_TerminalCost                 : REAL; (* Computed terminal state error cost [-] *)
    rMPC_ObjectiveJ                   : REAL; (* Total unrolled quadratic cost function J [-] *)

    (* --- 2oo3 Triple Modular Redundancy (TMR) Structures across 4 Triads --- *)
    (* Triad 1: Part A Delivery Pressure [bar] *)
    rVoted_Press_PartA_bar            : REAL;   (* Voted Part A pressure [bar] *)
    bTMR_Press_PartA_Healthy          : BOOL;   (* Part A triad healthy 2oo3 status [-] *)
    bDegraded_Press_PartA             : BOOL;   (* Part A degraded 1oo2 operational status [-] *)
    bFailed_Press_PartA               : BOOL;   (* Part A triad complete failure status [-] *)
    bCh1_Fault_Press_PartA            : BOOL;   (* Ch1 sensor discrepancy trip [-] *)
    bCh2_Fault_Press_PartA            : BOOL;   (* Ch2 sensor discrepancy trip [-] *)
    bCh3_Fault_Press_PartA            : BOOL;   (* Ch3 sensor discrepancy trip [-] *)
    rDiscrepancyTimer_Press_PartA_ms  : REAL;   (* Triad 1 discrepancy accumulation timer [ms] *)
    rTol_Press_PartA_bar              : REAL;   (* Triad 1 inter-channel tolerance limit [bar] *)
    rMaxDiscrepancyTime_ms            : REAL;   (* Common allowable discrepancy persistence limit [ms] *)

    (* Triad 2: Part B Delivery Pressure [bar] *)
    rVoted_Press_PartB_bar            : REAL;   (* Voted Part B pressure [bar] *)
    bTMR_Press_PartB_Healthy          : BOOL;   (* Part B triad healthy 2oo3 status [-] *)
    bDegraded_Press_PartB             : BOOL;   (* Part B degraded 1oo2 operational status [-] *)
    bFailed_Press_PartB               : BOOL;   (* Part B triad complete failure status [-] *)
    bCh1_Fault_Press_PartB            : BOOL;   (* Ch1 sensor discrepancy trip [-] *)
    bCh2_Fault_Press_PartB            : BOOL;   (* Ch2 sensor discrepancy trip [-] *)
    bCh3_Fault_Press_PartB            : BOOL;   (* Ch3 sensor discrepancy trip [-] *)
    rDiscrepancyTimer_Press_PartB_ms  : REAL;   (* Triad 2 discrepancy accumulation timer [ms] *)
    rTol_Press_PartB_bar              : REAL;   (* Triad 2 inter-channel tolerance limit [bar] *)

    (* Triad 3: Mix Head Backpressure [bar] *)
    rVoted_Press_MixHead_bar          : REAL;   (* Voted mix head discharge pressure [bar] *)
    bTMR_Press_MixHead_Healthy        : BOOL;   (* Mix head triad healthy 2oo3 status [-] *)
    bDegraded_Press_MixHead           : BOOL;   (* Mix head degraded 1oo2 operational status [-] *)
    bFailed_Press_MixHead             : BOOL;   (* Mix head triad complete failure status [-] *)
    bCh1_Fault_Press_MixHead          : BOOL;   (* Ch1 sensor discrepancy trip [-] *)
    bCh2_Fault_Press_MixHead          : BOOL;   (* Ch2 sensor discrepancy trip [-] *)
    bCh3_Fault_Press_MixHead          : BOOL;   (* Ch3 sensor discrepancy trip [-] *)
    rDiscrepancyTimer_Press_MixHead_ms: REAL;   (* Triad 3 discrepancy accumulation timer [ms] *)
    rTol_Press_MixHead_bar            : REAL;   (* Triad 3 inter-channel tolerance limit [bar] *)

    (* Triad 4: Degas Chamber Vacuum [mbar] *)
    rVoted_Vac_Degas_mbar             : REAL;   (* Voted degas vacuum chamber pressure [mbar] *)
    bTMR_Vac_Degas_Healthy            : BOOL;   (* Degas vacuum triad healthy 2oo3 status [-] *)
    bDegraded_Vac_Degas               : BOOL;   (* Degas vacuum degraded 1oo2 operational status [-] *)
    bFailed_Vac_Degas                 : BOOL;   (* Degas vacuum triad complete failure status [-] *)
    bCh1_Fault_Vac_Degas              : BOOL;   (* Ch1 sensor discrepancy trip [-] *)
    bCh2_Fault_Vac_Degas              : BOOL;   (* Ch2 sensor discrepancy trip [-] *)
    bCh3_Fault_Vac_Degas              : BOOL;   (* Ch3 sensor discrepancy trip [-] *)
    rDiscrepancyTimer_Vac_Degas_ms    : REAL;   (* Triad 4 discrepancy accumulation timer [ms] *)
    rTol_Vac_Degas_mbar               : REAL;   (* Triad 4 inter-channel tolerance limit [mbar] *)

    (* --- ISO 13849-1 Category 4 PL e Dual-Channel Safety Monitoring --- *)
    bSafetyChainHealthy               : BOOL;   (* Comprehensive safety interlock health flag [-] *)
    bEstopHealthy                     : BOOL;   (* E-stop dual-channel status OK [-] *)
    bGateHealthy                      : BOOL;   (* Safety door dual-channel status OK [-] *)
    bLightCurtainHealthy              : BOOL;   (* Optical light curtain dual-channel status OK [-] *)
    rTimer_EstopDiscrepancy_ms        : REAL;   (* E-stop cross-channel discrepancy timer [ms] *)
    rTimer_GateDiscrepancy_ms         : REAL;   (* Safety gate cross-channel discrepancy timer [ms] *)
    rTimer_LightCurtainDiscrepancy_ms : REAL;   (* Light curtain cross-channel discrepancy timer [ms] *)
    bLatchedSafetyFault               : BOOL;   (* Hardware safety trip latch [-] *)
    bOverpressureBurstDiscTripped     : BOOL;   (* Burst disc rupture latch [-] *)
    rSafetyDiscrepancyLimit_ms        : REAL;   (* Maximum allowed dual-channel discrepancy time [ms] *)

    (* --- OMAC PackML ISA-TR88.00.02 17-State FSM Engine --- *)
    ePackML_CurrentState              : DINT;   (* Current active PackML state [1..17] [-] *)
    ePackML_NextState                 : DINT;   (* Evaluated next transition PackML state [-] *)
    rPackML_StateDwellTime_s          : REAL;   (* Dwell timer elapsed in current state [s] *)
    bPackML_StateEntry                : BOOL;   (* Single-cycle state entry pulse [-] *)
    iDispenseSegmentIndex             : INT;    (* Active bead segment index on battery tray floor [-] *)
    rPrePressurizeTimer_s             : REAL;   (* Nozzle pre-charge dwell timer [s] *)
    rPurgeTimer_s                     : REAL;   (* Solvent/air purge sequence dwell timer [s] *)
    rRefillTimer_s                    : REAL;   (* Piston rod retract refill timer [s] *)

    (* --- ANSI/ISA-18.2 Process Alarm Variables & Debounce Timers --- *)
    (* Alarm Limits for 12 Critical Process Parameters *)
    (* 1. Part A Metering Pressure [bar] *)
    rAlarm_PA_HH_Limit_bar            : REAL;   rAlarm_PA_H_Limit_bar  : REAL;
    rAlarm_PA_L_Limit_bar             : REAL;   rAlarm_PA_LL_Limit_bar : REAL;
    rAlarm_PA_Deadband_bar            : REAL;   rAlarm_PA_Debounce_ms  : REAL;
    bAlarm_PA_HH_Tripped              : BOOL;   bAlarm_PA_H_Tripped    : BOOL;
    bAlarm_PA_L_Tripped               : BOOL;   bAlarm_PA_LL_Tripped   : BOOL;
    rTimer_PA_HH_ms                   : REAL;   rTimer_PA_H_ms         : REAL;
    rTimer_PA_L_ms                    : REAL;   rTimer_PA_LL_ms        : REAL;

    (* 2. Part B Metering Pressure [bar] *)
    rAlarm_PB_HH_Limit_bar            : REAL;   rAlarm_PB_H_Limit_bar  : REAL;
    rAlarm_PB_L_Limit_bar             : REAL;   rAlarm_PB_LL_Limit_bar : REAL;
    rAlarm_PB_Deadband_bar            : REAL;   rAlarm_PB_Debounce_ms  : REAL;
    bAlarm_PB_HH_Tripped              : BOOL;   bAlarm_PB_H_Tripped    : BOOL;
    bAlarm_PB_L_Tripped               : BOOL;   bAlarm_PB_LL_Tripped   : BOOL;
    rTimer_PB_HH_ms                   : REAL;   rTimer_PB_H_ms         : REAL;
    rTimer_PB_L_ms                    : REAL;   rTimer_PB_LL_ms        : REAL;

    (* 3. Mix Head Discharge Pressure [bar] *)
    rAlarm_MixP_HH_Limit_bar          : REAL;   rAlarm_MixP_H_Limit_bar  : REAL;
    rAlarm_MixP_L_Limit_bar           : REAL;   rAlarm_MixP_LL_Limit_bar : REAL;
    rAlarm_MixP_Deadband_bar          : REAL;   rAlarm_MixP_Debounce_ms  : REAL;
    bAlarm_MixP_HH_Tripped            : BOOL;   bAlarm_MixP_H_Tripped    : BOOL;
    bAlarm_MixP_L_Tripped             : BOOL;   bAlarm_MixP_LL_Tripped   : BOOL;
    rTimer_MixP_HH_ms                 : REAL;   rTimer_MixP_H_ms         : REAL;
    rTimer_MixP_L_ms                  : REAL;   rTimer_MixP_LL_ms        : REAL;

    (* 4. Degas Chamber Vacuum Pressure [mbar] *)
    rAlarm_Vac_HH_Limit_mbar          : REAL;   rAlarm_Vac_H_Limit_mbar  : REAL;
    rAlarm_Vac_L_Limit_mbar           : REAL;   rAlarm_Vac_LL_Limit_mbar : REAL;
    rAlarm_Vac_Deadband_mbar          : REAL;   rAlarm_Vac_Debounce_ms   : REAL;
    bAlarm_Vac_HH_Tripped             : BOOL;   bAlarm_Vac_H_Tripped     : BOOL;
    bAlarm_Vac_L_Tripped              : BOOL;   bAlarm_Vac_LL_Tripped    : BOOL;
    rTimer_Vac_HH_ms                  : REAL;   rTimer_Vac_H_ms          : REAL;
    rTimer_Vac_L_ms                   : REAL;   rTimer_Vac_LL_ms         : REAL;

    (* 5. Part A Material Temperature [deg C] *)
    rAlarm_TempA_HH_Limit_C           : REAL;   rAlarm_TempA_H_Limit_C   : REAL;
    rAlarm_TempA_L_Limit_C            : REAL;   rAlarm_TempA_LL_Limit_C  : REAL;
    rAlarm_TempA_Deadband_C           : REAL;   rAlarm_TempA_Debounce_ms : REAL;
    bAlarm_TempA_HH_Tripped           : BOOL;   bAlarm_TempA_H_Tripped   : BOOL;
    bAlarm_TempA_L_Tripped            : BOOL;   bAlarm_TempA_LL_Tripped  : BOOL;
    rTimer_TempA_HH_ms                : REAL;   rTimer_TempA_H_ms        : REAL;
    rTimer_TempA_L_ms                 : REAL;   rTimer_TempA_LL_ms       : REAL;

    (* 6. Part B Material Temperature [deg C] *)
    rAlarm_TempB_HH_Limit_C           : REAL;   rAlarm_TempB_H_Limit_C   : REAL;
    rAlarm_TempB_L_Limit_C            : REAL;   rAlarm_TempB_LL_Limit_C  : REAL;
    rAlarm_TempB_Deadband_C           : REAL;   rAlarm_TempB_Debounce_ms : REAL;
    bAlarm_TempB_HH_Tripped           : BOOL;   bAlarm_TempB_H_Tripped   : BOOL;
    bAlarm_TempB_L_Tripped            : BOOL;   bAlarm_TempB_LL_Tripped  : BOOL;
    rTimer_TempB_HH_ms                : REAL;   rTimer_TempB_H_ms        : REAL;
    rTimer_TempB_L_ms                 : REAL;   rTimer_TempB_LL_ms       : REAL;

    (* 7. Mix Head Nozzle Temperature [deg C] *)
    rAlarm_TempNoz_HH_Limit_C         : REAL;   rAlarm_TempNoz_H_Limit_C   : REAL;
    rAlarm_TempNoz_L_Limit_C          : REAL;   rAlarm_TempNoz_LL_Limit_C  : REAL;
    rAlarm_TempNoz_Deadband_C         : REAL;   rAlarm_TempNoz_Debounce_ms : REAL;
    bAlarm_TempNoz_HH_Tripped         : BOOL;   bAlarm_TempNoz_H_Tripped   : BOOL;
    bAlarm_TempNoz_L_Tripped          : BOOL;   bAlarm_TempNoz_LL_Tripped  : BOOL;
    rTimer_TempNoz_HH_ms              : REAL;   rTimer_TempNoz_H_ms        : REAL;
    rTimer_TempNoz_L_ms               : REAL;   rTimer_TempNoz_LL_ms       : REAL;

    (* 8. Bead Width Tracking Deviation Error [mm] *)
    rAlarm_WidthErr_HH_Limit_mm       : REAL;   rAlarm_WidthErr_H_Limit_mm   : REAL;
    rAlarm_WidthErr_L_Limit_mm        : REAL;   rAlarm_WidthErr_LL_Limit_mm  : REAL;
    rAlarm_WidthErr_Deadband_mm       : REAL;   rAlarm_WidthErr_Debounce_ms  : REAL;
    bAlarm_WidthErr_HH_Tripped        : BOOL;   bAlarm_WidthErr_H_Tripped    : BOOL;
    bAlarm_WidthErr_L_Tripped         : BOOL;   bAlarm_WidthErr_LL_Tripped   : BOOL;
    rTimer_WidthErr_HH_ms             : REAL;   rTimer_WidthErr_H_ms         : REAL;
    rTimer_WidthErr_L_ms              : REAL;   rTimer_WidthErr_LL_ms        : REAL;

    (* 9. Bead Height Tracking Deviation Error [mm] *)
    rAlarm_HeightErr_HH_Limit_mm      : REAL;   rAlarm_HeightErr_H_Limit_mm   : REAL;
    rAlarm_HeightErr_L_Limit_mm       : REAL;   rAlarm_HeightErr_LL_Limit_mm  : REAL;
    rAlarm_HeightErr_Deadband_mm      : REAL;   rAlarm_HeightErr_Debounce_ms  : REAL;
    bAlarm_HeightErr_HH_Tripped       : BOOL;   bAlarm_HeightErr_H_Tripped    : BOOL;
    bAlarm_HeightErr_L_Tripped        : BOOL;   bAlarm_HeightErr_LL_Tripped   : BOOL;
    rTimer_HeightErr_HH_ms            : REAL;   rTimer_HeightErr_H_ms         : REAL;
    rTimer_HeightErr_L_ms             : REAL;   rTimer_HeightErr_LL_ms        : REAL;

    (* 10. Dynamic Volumetric Mix Ratio Error [ratio] *)
    rAlarm_RatioErr_HH_Limit          : REAL;   rAlarm_RatioErr_H_Limit   : REAL;
    rAlarm_RatioErr_L_Limit           : REAL;   rAlarm_RatioErr_LL_Limit  : REAL;
    rAlarm_RatioErr_Deadband          : REAL;   rAlarm_RatioErr_Debounce_ms: REAL;
    bAlarm_RatioErr_HH_Tripped        : BOOL;   bAlarm_RatioErr_H_Tripped : BOOL;
    bAlarm_RatioErr_L_Tripped         : BOOL;   bAlarm_RatioErr_LL_Tripped: BOOL;
    rTimer_RatioErr_HH_ms             : REAL;   rTimer_RatioErr_H_ms      : REAL;
    rTimer_RatioErr_L_ms              : REAL;   rTimer_RatioErr_LL_ms     : REAL;

    (* 11. Total Volumetric Flow Rate [mL/s] *)
    rAlarm_Flow_HH_Limit_mLs          : REAL;   rAlarm_Flow_H_Limit_mLs   : REAL;
    rAlarm_Flow_L_Limit_mLs           : REAL;   rAlarm_Flow_LL_Limit_mLs  : REAL;
    rAlarm_Flow_Deadband_mLs          : REAL;   rAlarm_Flow_Debounce_ms   : REAL;
    bAlarm_Flow_HH_Tripped            : BOOL;   bAlarm_Flow_H_Tripped     : BOOL;
    bAlarm_Flow_L_Tripped             : BOOL;   bAlarm_Flow_LL_Tripped    : BOOL;
    rTimer_Flow_HH_ms                 : REAL;   rTimer_Flow_H_ms          : REAL;
    rTimer_Flow_L_ms                  : REAL;   rTimer_Flow_LL_ms         : REAL;

    (* 12. Apparent Thixotropic Viscosity [Pa.s] *)
    rAlarm_Visc_HH_Limit_Pas          : REAL;   rAlarm_Visc_H_Limit_Pas   : REAL;
    rAlarm_Visc_L_Limit_Pas           : REAL;   rAlarm_Visc_LL_Limit_Pas  : REAL;
    rAlarm_Visc_Deadband_Pas          : REAL;   rAlarm_Visc_Debounce_ms   : REAL;
    bAlarm_Visc_HH_Tripped            : BOOL;   bAlarm_Visc_H_Tripped     : BOOL;
    bAlarm_Visc_L_Tripped             : BOOL;   bAlarm_Visc_LL_Tripped    : BOOL;
    rTimer_Visc_HH_ms                 : REAL;   rTimer_Visc_H_ms          : REAL;
    rTimer_Visc_L_ms                  : REAL;   rTimer_Visc_LL_ms         : REAL;

    (* --- Statistical Process Control (SPC) Rolling 50-Pack Buffers --- *)
    arrSPC_BeadWidth_Buffer           : ARRAY[1..50] OF REAL; (* Historical pack mean bead width [mm] *)
    arrSPC_BeadHeight_Buffer          : ARRAY[1..50] OF REAL; (* Historical pack mean bead height [mm] *)
    iSPC_BufferPointer                : INT;                  (* Current pack circular pointer [1..50] *)
    iSPC_SampleCount                  : INT;                  (* Accumulated valid packs count [0..50] *)
    rSPC_Width_USL_mm                 : REAL;                 (* Bead width Upper Spec Limit [mm] *)
    rSPC_Width_LSL_mm                 : REAL;                 (* Bead width Lower Spec Limit [mm] *)
    rSPC_Height_USL_mm                : REAL;                 (* Bead height Upper Spec Limit [mm] *)
    rSPC_Height_LSL_mm                : REAL;                 (* Bead height Lower Spec Limit [mm] *)
    rCalc_PackWidthSum_mm             : REAL;                 (* Current pack accum width for intra-pack mean *)
    rCalc_PackHeightSum_mm            : REAL;                 (* Current pack accum height for intra-pack mean *)
    dintCalc_PackSampleCount          : DINT;                 (* Intra-pack profilometer scan count *)
END_VAR

(* ==================================================================================================== *)
(* PHASE 0: ONE-TIME COLD-START CYBER-PHYSICAL MODEL & MATRIX INITIALIZATION                            *)
(* ==================================================================================================== *)
IF NOT bInitDone THEN
    rTs := 0.005; (* Discrete deterministic PLC task cycle time = 5 ms [s] *)
    rMaxDiscrepancyTime_ms := 400.0; (* 400 ms 2oo3 discrepancy debounce [ms] *)
    rSafetyDiscrepancyLimit_ms := 100.0; (* 100 ms Cat 4 dual-channel discrepancy limit [ms] *)

    (* Mechanical geometry & actuator limits *)
    rArea_CylinderA_mm2 := 1963.495; (* 50 mm piston bore area: pi*(25^2) [mm2] *)
    rArea_CylinderB_mm2 := 981.748;  (* 35.35 mm piston bore area for nominal 2:1 ratio [mm2] *)
    rRadius_Nozzle_mm := 1.75;       (* 3.5 mm inner diameter extrusion nozzle [mm] *)
    rLength_Nozzle_mm := 45.0;       (* Nozzle passage length [mm] *)
    rMaxServoVelA_mms := 65.0;       (* Max linear rod A velocity [mm/s] *)
    rMaxServoVelB_mms := 65.0;       (* Max linear rod B velocity [mm/s] *)
    rMaxSlewServoVelA_mms2 := 250.0; (* Slew rate limit rod A: 250 mm/s2 [mm/s2] *)
    rMaxSlewServoVelB_mms2 := 250.0; (* Slew rate limit rod B: 250 mm/s2 [mm/s2] *)
    rMaxPressure_bar := 160.0;       (* Dispenser mechanical safety pressure ceiling [bar] *)

    (* Non-Newtonian Herschel-Bulkley & Thixotropic Model Parameters *)
    rRheo_Tau0_Nominal_Pa := 145.0;        (* Yield stress tau_0 = 145 Pa at 25C [Pa] *)
    rRheo_K_Consistency_Pa_s := 18.5;     (* Flow consistency index K [Pa.s^n] *)
    rRheo_FlowBehavior_n := 0.42;          (* Shear-thinning pseudoplastic exponent n [-] *)
    rRheo_ActivationEnergy_J_mol := 28500.0; (* Thermal activation energy E_a [J/mol] *)
    rRheo_GasConstant_J_mol_K := 8.31446;  (* Universal gas constant R [J/(mol*K)] *)
    rRheo_T_Ref_K := 298.15;               (* Reference temperature 25 deg C in Kelvin [K] *)
    rThix_BreakdownRate_a := 0.085;        (* Thixotropic breakdown kinetic coefficient a [1/s] *)
    rThix_RecoveryRate_b := 0.045;         (* Thixotropic structural rebuilding coefficient b [1/s] *)
    rThix_Lambda := 1.0;                   (* Fully built thixotropic structure at start [-] *)
    rMPC_PGD_Alpha := 0.00035;             (* Projected Gradient Descent descent step size [-] *)

    (* 2oo3 Sensor Triad Discrepancy Tolerances *)
    rTol_Press_PartA_bar := 4.5;    (* Part A pressure channel discrepancy tolerance [bar] *)
    rTol_Press_PartB_bar := 4.5;    (* Part B pressure channel discrepancy tolerance [bar] *)
    rTol_Press_MixHead_bar := 6.0;  (* Mix head pressure channel discrepancy tolerance [bar] *)
    rTol_Vac_Degas_mbar := 15.0;    (* Degas vacuum channel discrepancy tolerance [mbar] *)

    (* Initialize Discrete State Transition Matrix A (8x8) *)
    matA[1,1] := 0.885000;
    matA[1,2] := 0.000000;
    matA[1,3] := -0.012000;
    matA[1,4] := 0.000000;
    matA[1,5] := 0.000000;
    matA[1,6] := 0.004000;
    matA[1,7] := -0.002000;
    matA[1,8] := 0.000000;
    matA[2,1] := 0.000000;
    matA[2,2] := 0.885000;
    matA[2,3] := -0.010000;
    matA[2,4] := 0.000000;
    matA[2,5] := 0.000000;
    matA[2,6] := 0.003000;
    matA[2,7] := -0.002000;
    matA[2,8] := 0.000000;
    matA[3,1] := 0.145000;
    matA[3,2] := 0.095000;
    matA[3,3] := 0.810000;
    matA[3,4] := 0.000000;
    matA[3,5] := 0.000000;
    matA[3,6] := 0.052000;
    matA[3,7] := -0.045000;
    matA[3,8] := 0.000000;
    matA[4,1] := 0.082000;
    matA[4,2] := 0.041000;
    matA[4,3] := 0.025000;
    matA[4,4] := 0.840000;
    matA[4,5] := 0.012000;
    matA[4,6] := -0.015000;
    matA[4,7] := 0.008000;
    matA[4,8] := 0.000000;
    matA[5,1] := 0.054000;
    matA[5,2] := 0.027000;
    matA[5,3] := 0.018000;
    matA[5,4] := 0.010000;
    matA[5,5] := 0.855000;
    matA[5,6] := -0.010000;
    matA[5,7] := 0.005000;
    matA[5,8] := 0.000000;
    matA[6,1] := -0.012000;
    matA[6,2] := -0.008000;
    matA[6,3] := 0.005000;
    matA[6,4] := 0.000000;
    matA[6,5] := 0.000000;
    matA[6,6] := 0.925000;
    matA[6,7] := -0.014000;
    matA[6,8] := 0.000000;
    matA[7,1] := 0.008000;
    matA[7,2] := 0.005000;
    matA[7,3] := 0.032000;
    matA[7,4] := 0.000000;
    matA[7,5] := 0.000000;
    matA[7,6] := 0.000000;
    matA[7,7] := 0.940000;
    matA[7,8] := 0.000000;
    matA[8,1] := 0.000000;
    matA[8,2] := 0.000000;
    matA[8,3] := 0.000000;
    matA[8,4] := 0.000000;
    matA[8,5] := 0.000000;
    matA[8,6] := 0.000000;
    matA[8,7] := 0.000000;
    matA[8,8] := 0.915000;

    (* Initialize Discrete Input Matrix B (8x4) *)
    matB[1,1] := 1.963495;
    matB[1,2] := 0.000000;
    matB[1,3] := 0.000000;
    matB[1,4] := 0.000000;
    matB[2,1] := 0.000000;
    matB[2,2] := 0.981748;
    matB[2,3] := 0.000000;
    matB[2,4] := 0.000000;
    matB[3,1] := 0.045000;
    matB[3,2] := 0.028000;
    matB[3,3] := 0.001850;
    matB[3,4] := 0.000000;
    matB[4,1] := 0.012000;
    matB[4,2] := 0.006000;
    matB[4,3] := 0.000450;
    matB[4,4] := 0.000000;
    matB[5,1] := 0.008000;
    matB[5,2] := 0.004000;
    matB[5,3] := 0.000320;
    matB[5,4] := 0.000000;
    matB[6,1] := -0.003500;
    matB[6,2] := -0.002100;
    matB[6,3] := -0.000850;
    matB[6,4] := 0.000000;
    matB[7,1] := 0.001500;
    matB[7,2] := 0.001200;
    matB[7,3] := 0.004200;
    matB[7,4] := 0.000000;
    matB[8,1] := 0.000000;
    matB[8,2] := 0.000000;
    matB[8,3] := 0.000000;
    matB[8,4] := -0.485000;

    (* Initialize Discrete Measurement Matrix C (8x8) *)
    matC[1,1] := 1.000000;
    matC[1,2] := 0.000000;
    matC[1,3] := 0.000000;
    matC[1,4] := 0.000000;
    matC[1,5] := 0.000000;
    matC[1,6] := 0.000000;
    matC[1,7] := 0.000000;
    matC[1,8] := 0.000000;
    matC[2,1] := 0.000000;
    matC[2,2] := 1.000000;
    matC[2,3] := 0.000000;
    matC[2,4] := 0.000000;
    matC[2,5] := 0.000000;
    matC[2,6] := 0.000000;
    matC[2,7] := 0.000000;
    matC[2,8] := 0.000000;
    matC[3,1] := 0.000000;
    matC[3,2] := 0.000000;
    matC[3,3] := 1.000000;
    matC[3,4] := 0.000000;
    matC[3,5] := 0.000000;
    matC[3,6] := 0.000000;
    matC[3,7] := 0.000000;
    matC[3,8] := 0.000000;
    matC[4,1] := 0.000000;
    matC[4,2] := 0.000000;
    matC[4,3] := 0.000000;
    matC[4,4] := 1.000000;
    matC[4,5] := 0.000000;
    matC[4,6] := 0.000000;
    matC[4,7] := 0.000000;
    matC[4,8] := 0.000000;
    matC[5,1] := 0.000000;
    matC[5,2] := 0.000000;
    matC[5,3] := 0.000000;
    matC[5,4] := 0.000000;
    matC[5,5] := 1.000000;
    matC[5,6] := 0.000000;
    matC[5,7] := 0.000000;
    matC[5,8] := 0.000000;
    matC[6,1] := 0.000000;
    matC[6,2] := 0.000000;
    matC[6,3] := 0.000000;
    matC[6,4] := 0.000000;
    matC[6,5] := 0.000000;
    matC[6,6] := 1.000000;
    matC[6,7] := 0.000000;
    matC[6,8] := 0.000000;
    matC[7,1] := 0.000000;
    matC[7,2] := 0.000000;
    matC[7,3] := 0.000000;
    matC[7,4] := 0.000000;
    matC[7,5] := 0.000000;
    matC[7,6] := 0.000000;
    matC[7,7] := 1.000000;
    matC[7,8] := 0.000000;
    matC[8,1] := 0.000000;
    matC[8,2] := 0.000000;
    matC[8,3] := 0.000000;
    matC[8,4] := 0.000000;
    matC[8,5] := 0.000000;
    matC[8,6] := 0.000000;
    matC[8,7] := 0.000000;
    matC[8,8] := 1.000000;

    (* Initialize Feedthrough Matrix D (8x4) *)
    matD[1,1] := 0.000000;
    matD[1,2] := 0.000000;
    matD[1,3] := 0.000000;
    matD[1,4] := 0.000000;
    matD[2,1] := 0.000000;
    matD[2,2] := 0.000000;
    matD[2,3] := 0.000000;
    matD[2,4] := 0.000000;
    matD[3,1] := 0.000000;
    matD[3,2] := 0.000000;
    matD[3,3] := 0.000000;
    matD[3,4] := 0.000000;
    matD[4,1] := 0.000000;
    matD[4,2] := 0.000000;
    matD[4,3] := 0.000000;
    matD[4,4] := 0.000000;
    matD[5,1] := 0.000000;
    matD[5,2] := 0.000000;
    matD[5,3] := 0.000000;
    matD[5,4] := 0.000000;
    matD[6,1] := 0.000000;
    matD[6,2] := 0.000000;
    matD[6,3] := 0.000000;
    matD[6,4] := 0.000000;
    matD[7,1] := 0.000000;
    matD[7,2] := 0.000000;
    matD[7,3] := 0.000000;
    matD[7,4] := 0.000000;
    matD[8,1] := 0.000000;
    matD[8,2] := 0.000000;
    matD[8,3] := 0.000000;
    matD[8,4] := 0.000000;

    (* Initialize Discrete Luenberger Observer Gain Matrix L (8x8) *)
    matL[1,1] := 0.245000;
    matL[1,2] := 0.000000;
    matL[1,3] := 0.000000;
    matL[1,4] := 0.000000;
    matL[1,5] := 0.000000;
    matL[1,6] := 0.000000;
    matL[1,7] := 0.000000;
    matL[1,8] := 0.000000;
    matL[2,1] := 0.000000;
    matL[2,2] := 0.245000;
    matL[2,3] := 0.000000;
    matL[2,4] := 0.000000;
    matL[2,5] := 0.000000;
    matL[2,6] := 0.000000;
    matL[2,7] := 0.000000;
    matL[2,8] := 0.000000;
    matL[3,1] := 0.000000;
    matL[3,2] := 0.000000;
    matL[3,3] := 0.315000;
    matL[3,4] := 0.000000;
    matL[3,5] := 0.000000;
    matL[3,6] := 0.000000;
    matL[3,7] := 0.000000;
    matL[3,8] := 0.000000;
    matL[4,1] := 0.000000;
    matL[4,2] := 0.000000;
    matL[4,3] := 0.000000;
    matL[4,4] := 0.420000;
    matL[4,5] := 0.000000;
    matL[4,6] := 0.000000;
    matL[4,7] := 0.000000;
    matL[4,8] := 0.000000;
    matL[5,1] := 0.000000;
    matL[5,2] := 0.000000;
    matL[5,3] := 0.000000;
    matL[5,4] := 0.000000;
    matL[5,5] := 0.395000;
    matL[5,6] := 0.000000;
    matL[5,7] := 0.000000;
    matL[5,8] := 0.000000;
    matL[6,1] := 0.000000;
    matL[6,2] := 0.000000;
    matL[6,3] := 0.000000;
    matL[6,4] := 0.000000;
    matL[6,5] := 0.000000;
    matL[6,6] := 0.180000;
    matL[6,7] := 0.000000;
    matL[6,8] := 0.000000;
    matL[7,1] := 0.000000;
    matL[7,2] := 0.000000;
    matL[7,3] := 0.000000;
    matL[7,4] := 0.000000;
    matL[7,5] := 0.000000;
    matL[7,6] := 0.000000;
    matL[7,7] := 0.125000;
    matL[7,8] := 0.000000;
    matL[8,1] := 0.000000;
    matL[8,2] := 0.000000;
    matL[8,3] := 0.000000;
    matL[8,4] := 0.000000;
    matL[8,5] := 0.000000;
    matL[8,6] := 0.000000;
    matL[8,7] := 0.000000;
    matL[8,8] := 0.285000;

    (* Initialize Quadratic State Cost Matrix Q (8x8) *)
    matQ[1,1] := 1.800000;
    matQ[1,2] := 0.000000;
    matQ[1,3] := 0.000000;
    matQ[1,4] := 0.000000;
    matQ[1,5] := 0.000000;
    matQ[1,6] := 0.000000;
    matQ[1,7] := 0.000000;
    matQ[1,8] := 0.000000;
    matQ[2,1] := 0.000000;
    matQ[2,2] := 1.800000;
    matQ[2,3] := 0.000000;
    matQ[2,4] := 0.000000;
    matQ[2,5] := 0.000000;
    matQ[2,6] := 0.000000;
    matQ[2,7] := 0.000000;
    matQ[2,8] := 0.000000;
    matQ[3,1] := 0.000000;
    matQ[3,2] := 0.000000;
    matQ[3,3] := 0.450000;
    matQ[3,4] := 0.000000;
    matQ[3,5] := 0.000000;
    matQ[3,6] := 0.000000;
    matQ[3,7] := 0.000000;
    matQ[3,8] := 0.000000;
    matQ[4,1] := 0.000000;
    matQ[4,2] := 0.000000;
    matQ[4,3] := 0.000000;
    matQ[4,4] := 85.000000;
    matQ[4,5] := 0.000000;
    matQ[4,6] := 0.000000;
    matQ[4,7] := 0.000000;
    matQ[4,8] := 0.000000;
    matQ[5,1] := 0.000000;
    matQ[5,2] := 0.000000;
    matQ[5,3] := 0.000000;
    matQ[5,4] := 0.000000;
    matQ[5,5] := 72.000000;
    matQ[5,6] := 0.000000;
    matQ[5,7] := 0.000000;
    matQ[5,8] := 0.000000;
    matQ[6,1] := 0.000000;
    matQ[6,2] := 0.000000;
    matQ[6,3] := 0.000000;
    matQ[6,4] := 0.000000;
    matQ[6,5] := 0.000000;
    matQ[6,6] := 0.150000;
    matQ[6,7] := 0.000000;
    matQ[6,8] := 0.000000;
    matQ[7,1] := 0.000000;
    matQ[7,2] := 0.000000;
    matQ[7,3] := 0.000000;
    matQ[7,4] := 0.000000;
    matQ[7,5] := 0.000000;
    matQ[7,6] := 0.000000;
    matQ[7,7] := 0.080000;
    matQ[7,8] := 0.000000;
    matQ[8,1] := 0.000000;
    matQ[8,2] := 0.000000;
    matQ[8,3] := 0.000000;
    matQ[8,4] := 0.000000;
    matQ[8,5] := 0.000000;
    matQ[8,6] := 0.000000;
    matQ[8,7] := 0.000000;
    matQ[8,8] := 0.120000;

    (* Initialize Control Penalty Matrix R (4x4) *)
    matR[1,1] := 0.150000;
    matR[1,2] := 0.000000;
    matR[1,3] := 0.000000;
    matR[1,4] := 0.000000;
    matR[2,1] := 0.000000;
    matR[2,2] := 0.150000;
    matR[2,3] := 0.000000;
    matR[2,4] := 0.000000;
    matR[3,1] := 0.000000;
    matR[3,2] := 0.000000;
    matR[3,3] := 0.002500;
    matR[3,4] := 0.000000;
    matR[4,1] := 0.000000;
    matR[4,2] := 0.000000;
    matR[4,3] := 0.000000;
    matR[4,4] := 0.008000;

    (* Initialize Terminal Cost Matrix P_Term (8x8) *)
    matP_Term[1,1] := 6.930000;
    matP_Term[1,2] := 0.000000;
    matP_Term[1,3] := 0.000000;
    matP_Term[1,4] := 0.000000;
    matP_Term[1,5] := 0.000000;
    matP_Term[1,6] := 0.000000;
    matP_Term[1,7] := 0.000000;
    matP_Term[1,8] := 0.000000;
    matP_Term[2,1] := 0.000000;
    matP_Term[2,2] := 6.930000;
    matP_Term[2,3] := 0.000000;
    matP_Term[2,4] := 0.000000;
    matP_Term[2,5] := 0.000000;
    matP_Term[2,6] := 0.000000;
    matP_Term[2,7] := 0.000000;
    matP_Term[2,8] := 0.000000;
    matP_Term[3,1] := 0.000000;
    matP_Term[3,2] := 0.000000;
    matP_Term[3,3] := 1.732500;
    matP_Term[3,4] := 0.000000;
    matP_Term[3,5] := 0.000000;
    matP_Term[3,6] := 0.000000;
    matP_Term[3,7] := 0.000000;
    matP_Term[3,8] := 0.000000;
    matP_Term[4,1] := 0.000000;
    matP_Term[4,2] := 0.000000;
    matP_Term[4,3] := 0.000000;
    matP_Term[4,4] := 327.250000;
    matP_Term[4,5] := 0.000000;
    matP_Term[4,6] := 0.000000;
    matP_Term[4,7] := 0.000000;
    matP_Term[4,8] := 0.000000;
    matP_Term[5,1] := 0.000000;
    matP_Term[5,2] := 0.000000;
    matP_Term[5,3] := 0.000000;
    matP_Term[5,4] := 0.000000;
    matP_Term[5,5] := 277.200000;
    matP_Term[5,6] := 0.000000;
    matP_Term[5,7] := 0.000000;
    matP_Term[5,8] := 0.000000;
    matP_Term[6,1] := 0.000000;
    matP_Term[6,2] := 0.000000;
    matP_Term[6,3] := 0.000000;
    matP_Term[6,4] := 0.000000;
    matP_Term[6,5] := 0.000000;
    matP_Term[6,6] := 0.577500;
    matP_Term[6,7] := 0.000000;
    matP_Term[6,8] := 0.000000;
    matP_Term[7,1] := 0.000000;
    matP_Term[7,2] := 0.000000;
    matP_Term[7,3] := 0.000000;
    matP_Term[7,4] := 0.000000;
    matP_Term[7,5] := 0.000000;
    matP_Term[7,6] := 0.000000;
    matP_Term[7,7] := 0.308000;
    matP_Term[7,8] := 0.000000;
    matP_Term[8,1] := 0.000000;
    matP_Term[8,2] := 0.000000;
    matP_Term[8,3] := 0.000000;
    matP_Term[8,4] := 0.000000;
    matP_Term[8,5] := 0.000000;
    matP_Term[8,6] := 0.000000;
    matP_Term[8,7] := 0.000000;
    matP_Term[8,8] := 0.462000;

    (* Initialize ISA-18.2 Process Alarm Thresholds & Debounce Times *)
    (* 1. Part A Metering Pressure *)
    rAlarm_PA_HH_Limit_bar := 145.0;   rAlarm_PA_H_Limit_bar  := 125.0;
    rAlarm_PA_L_Limit_bar  := 15.0;    rAlarm_PA_LL_Limit_bar := 5.0;
    rAlarm_PA_Deadband_bar := 2.5;     rAlarm_PA_Debounce_ms  := 150.0;

    (* 2. Part B Metering Pressure *)
    rAlarm_PB_HH_Limit_bar := 145.0;   rAlarm_PB_H_Limit_bar  := 125.0;
    rAlarm_PB_L_Limit_bar  := 15.0;    rAlarm_PB_LL_Limit_bar := 5.0;
    rAlarm_PB_Deadband_bar := 2.5;     rAlarm_PB_Debounce_ms  := 150.0;

    (* 3. Mix Head Discharge Pressure *)
    rAlarm_MixP_HH_Limit_bar := 135.0; rAlarm_MixP_H_Limit_bar  := 110.0;
    rAlarm_MixP_L_Limit_bar  := 10.0;  rAlarm_MixP_LL_Limit_bar := 3.0;
    rAlarm_MixP_Deadband_bar := 3.0;   rAlarm_MixP_Debounce_ms  := 120.0;

    (* 4. Degas Chamber Vacuum Pressure *)
    rAlarm_Vac_HH_Limit_mbar := 80.0;  rAlarm_Vac_H_Limit_mbar  := 40.0;
    rAlarm_Vac_L_Limit_mbar  := 1.0;   rAlarm_Vac_LL_Limit_mbar := 0.2;
    rAlarm_Vac_Deadband_mbar := 2.0;   rAlarm_Vac_Debounce_ms   := 350.0;

    (* 5. Part A Material Temperature *)
    rAlarm_TempA_HH_Limit_C := 48.0;   rAlarm_TempA_H_Limit_C   := 40.0;
    rAlarm_TempA_L_Limit_C  := 18.0;   rAlarm_TempA_LL_Limit_C  := 12.0;
    rAlarm_TempA_Deadband_C := 1.5;    rAlarm_TempA_Debounce_ms := 400.0;

    (* 6. Part B Material Temperature *)
    rAlarm_TempB_HH_Limit_C := 48.0;   rAlarm_TempB_H_Limit_C   := 40.0;
    rAlarm_TempB_L_Limit_C  := 18.0;   rAlarm_TempB_LL_Limit_C  := 12.0;
    rAlarm_TempB_Deadband_C := 1.5;    rAlarm_TempB_Debounce_ms := 400.0;

    (* 7. Mix Head Nozzle Temperature *)
    rAlarm_TempNoz_HH_Limit_C := 50.0; rAlarm_TempNoz_H_Limit_C   := 42.0;
    rAlarm_TempNoz_L_Limit_C  := 18.0; rAlarm_TempNoz_LL_Limit_C  := 12.0;
    rAlarm_TempNoz_Deadband_C := 1.5;  rAlarm_TempNoz_Debounce_ms := 300.0;

    (* 8. Bead Width Tracking Error *)
    rAlarm_WidthErr_HH_Limit_mm := 2.2;  rAlarm_WidthErr_H_Limit_mm   := 1.2;
    rAlarm_WidthErr_L_Limit_mm  := -1.2; rAlarm_WidthErr_LL_Limit_mm  := -2.2;
    rAlarm_WidthErr_Deadband_mm := 0.15; rAlarm_WidthErr_Debounce_ms  := 100.0;

    (* 9. Bead Height Tracking Error *)
    rAlarm_HeightErr_HH_Limit_mm := 1.8;  rAlarm_HeightErr_H_Limit_mm   := 0.9;
    rAlarm_HeightErr_L_Limit_mm  := -0.9; rAlarm_HeightErr_LL_Limit_mm  := -1.8;
    rAlarm_HeightErr_Deadband_mm := 0.10; rAlarm_HeightErr_Debounce_ms  := 100.0;

    (* 10. Dynamic Volumetric Mix Ratio Error *)
    rAlarm_RatioErr_HH_Limit := 0.25;  rAlarm_RatioErr_H_Limit   := 0.12;
    rAlarm_RatioErr_L_Limit  := -0.12; rAlarm_RatioErr_LL_Limit  := -0.25;
    rAlarm_RatioErr_Deadband := 0.02;  rAlarm_RatioErr_Debounce_ms:= 120.0;

    (* 11. Total Volumetric Flow Rate *)
    rAlarm_Flow_HH_Limit_mLs := 95.0;  rAlarm_Flow_H_Limit_mLs   := 80.0;
    rAlarm_Flow_L_Limit_mLs  := 2.0;   rAlarm_Flow_LL_Limit_mLs  := 0.5;
    rAlarm_Flow_Deadband_mLs := 1.0;   rAlarm_Flow_Debounce_ms   := 80.0;

    (* 12. Apparent Thixotropic Viscosity *)
    rAlarm_Visc_HH_Limit_Pas := 185.0; rAlarm_Visc_H_Limit_Pas   := 140.0;
    rAlarm_Visc_L_Limit_Pas  := 15.0;  rAlarm_Visc_LL_Limit_Pas  := 5.0;
    rAlarm_Visc_Deadband_Pas := 3.0;   rAlarm_Visc_Debounce_ms   := 250.0;

    (* Initialize SPC Quality Limits *)
    rSPC_Width_USL_mm  := 14.5; (* Nominal 12.0 mm target + 2.5 mm [mm] *)
    rSPC_Width_LSL_mm  := 9.5;  (* Nominal 12.0 mm target - 2.5 mm [mm] *)
    rSPC_Height_USL_mm := 6.8;  (* Nominal 5.5 mm target + 1.3 mm [mm] *)
    rSPC_Height_LSL_mm := 4.2;  (* Nominal 5.5 mm target - 1.3 mm [mm] *)
    iSPC_BufferPointer := 1;
    iSPC_SampleCount   := 0;

    (* Clear MPC and State Vectors *)
    FOR iLoop_i := 1 TO 8 DO
        vecX[iLoop_i] := 0.0;
        vecX_hat[iLoop_i] := 0.0;
        vecX_ref[iLoop_i] := 0.0;
        vecY_meas[iLoop_i] := 0.0;
        vecY_hat[iLoop_i] := 0.0;
        vecInnovation[iLoop_i] := 0.0;
        FOR iLoop_k := 0 TO 8 DO
            mpcX[iLoop_k, iLoop_i] := 0.0;
            mpcLambda[iLoop_k, iLoop_i] := 0.0;
        END_FOR;
    END_FOR;

    FOR iLoop_m := 1 TO 4 DO
        vecU[iLoop_m] := 0.0;
        vecU_applied[iLoop_m] := 0.0;
        vecU_prev[iLoop_m] := 0.0;
        mpcU_Prev[iLoop_m] := 0.0;
        FOR iLoop_k := 0 TO 7 DO
            mpcU[iLoop_k, iLoop_m] := 0.0;
            mpcGradU[iLoop_k, iLoop_m] := 0.0;
        END_FOR;
    END_FOR;

    FOR iLoop_i := 1 TO 50 DO
        arrSPC_BeadWidth_Buffer[iLoop_i] := 12.0;
        arrSPC_BeadHeight_Buffer[iLoop_i] := 5.5;
    END_FOR;

    ePackML_CurrentState := 2; (* PackML STOPPED state *)
    bInitDone := TRUE;
END_IF;

(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(*          Triad 1: Part A Delivery Pressure [bar]                                                     *)
(*          Triad 2: Part B Delivery Pressure [bar]                                                     *)
(*          Triad 3: Dynamic / Static Mixer Discharge Pressure [bar]                                    *)
(*          Triad 4: Degas Chamber Vacuum Pressure [mbar]                                               *)
(*          Profilometry: Real-Time 3D Laser Signal Quality, Glint Rejection & Dropout Hold             *)
(* ==================================================================================================== *)

(* -------------------------------------------------------------------------------------------------- *)
(* TRIAD: PART A DELIVERY PRESSURE [bar] (2oo3 TMR EVALUATION) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Pairwise Residual Error Calculations *)
IF (rIn_Press_PartA_PT01_bar >= rIn_Press_PartA_PT02_bar) THEN
    rDiff12 := rIn_Press_PartA_PT01_bar - rIn_Press_PartA_PT02_bar; (* Diff Ch1-Ch2 [bar] *)
ELSE
    rDiff12 := rIn_Press_PartA_PT02_bar - rIn_Press_PartA_PT01_bar; (* Diff Ch2-Ch1 [bar] *)
END_IF;
IF (rIn_Press_PartA_PT02_bar >= rIn_Press_PartA_PT03_bar) THEN
    rDiff23 := rIn_Press_PartA_PT02_bar - rIn_Press_PartA_PT03_bar; (* Diff Ch2-Ch3 [bar] *)
ELSE
    rDiff23 := rIn_Press_PartA_PT03_bar - rIn_Press_PartA_PT02_bar; (* Diff Ch3-Ch2 [bar] *)
END_IF;
IF (rIn_Press_PartA_PT03_bar >= rIn_Press_PartA_PT01_bar) THEN
    rDiff31 := rIn_Press_PartA_PT03_bar - rIn_Press_PartA_PT01_bar; (* Diff Ch3-Ch1 [bar] *)
ELSE
    rDiff31 := rIn_Press_PartA_PT01_bar - rIn_Press_PartA_PT03_bar; (* Diff Ch1-Ch3 [bar] *)
END_IF;

(* Pairwise Tolerance Checks against Threshold rTol_Press_PartA_bar *)
bMatch12 := (rDiff12 <= rTol_Press_PartA_bar) AND (NOT bCh1_Fault_Press_PartA) AND (NOT bCh2_Fault_Press_PartA);
bMatch23 := (rDiff23 <= rTol_Press_PartA_bar) AND (NOT bCh2_Fault_Press_PartA) AND (NOT bCh3_Fault_Press_PartA);
bMatch31 := (rDiff31 <= rTol_Press_PartA_bar) AND (NOT bCh3_Fault_Press_PartA) AND (NOT bCh1_Fault_Press_PartA);

(* Multi-Branch 2oo3 Redundancy Logic *)
IF bMatch12 AND bMatch23 AND bMatch31 THEN
    (* All 3 channels match within tolerance: Full 2oo3 health *)
    rVoted_Press_PartA_bar := (rIn_Press_PartA_PT01_bar + rIn_Press_PartA_PT02_bar + rIn_Press_PartA_PT03_bar) / 3.0;
    bTMR_Press_PartA_Healthy := TRUE;
    bDegraded_Press_PartA := FALSE;
    bFailed_Press_PartA := FALSE;
    IF rDiscrepancyTimer_Press_PartA_ms > 0.0 THEN
        rDiscrepancyTimer_Press_PartA_ms := MAX(0.0, rDiscrepancyTimer_Press_PartA_ms - (rTs * 1000.0 * 2.0)); (* Rapid recovery *)
    END_IF;
ELSIF bMatch12 AND (NOT bMatch23) AND (NOT bMatch31) THEN
    (* Channels 1 and 2 match; Channel 3 has diverged *)
    rVoted_Press_PartA_bar := (rIn_Press_PartA_PT01_bar + rIn_Press_PartA_PT02_bar) / 2.0;
    bTMR_Press_PartA_Healthy := FALSE;
    bDegraded_Press_PartA := TRUE;
    bFailed_Press_PartA := FALSE;
    rDiscrepancyTimer_Press_PartA_ms := rDiscrepancyTimer_Press_PartA_ms + (rTs * 1000.0);
    IF rDiscrepancyTimer_Press_PartA_ms >= rMaxDiscrepancyTime_ms THEN
        bCh3_Fault_Press_PartA := TRUE; (* Lockout faulty Channel 3 *)
    END_IF;
ELSIF bMatch23 AND (NOT bMatch12) AND (NOT bMatch31) THEN
    (* Channels 2 and 3 match; Channel 1 has diverged *)
    rVoted_Press_PartA_bar := (rIn_Press_PartA_PT02_bar + rIn_Press_PartA_PT03_bar) / 2.0;
    bTMR_Press_PartA_Healthy := FALSE;
    bDegraded_Press_PartA := TRUE;
    bFailed_Press_PartA := FALSE;
    rDiscrepancyTimer_Press_PartA_ms := rDiscrepancyTimer_Press_PartA_ms + (rTs * 1000.0);
    IF rDiscrepancyTimer_Press_PartA_ms >= rMaxDiscrepancyTime_ms THEN
        bCh1_Fault_Press_PartA := TRUE; (* Lockout faulty Channel 1 *)
    END_IF;
ELSIF bMatch31 AND (NOT bMatch12) AND (NOT bMatch23) THEN
    (* Channels 3 and 1 match; Channel 2 has diverged *)
    rVoted_Press_PartA_bar := (rIn_Press_PartA_PT03_bar + rIn_Press_PartA_PT01_bar) / 2.0;
    bTMR_Press_PartA_Healthy := FALSE;
    bDegraded_Press_PartA := TRUE;
    bFailed_Press_PartA := FALSE;
    rDiscrepancyTimer_Press_PartA_ms := rDiscrepancyTimer_Press_PartA_ms + (rTs * 1000.0);
    IF rDiscrepancyTimer_Press_PartA_ms >= rMaxDiscrepancyTime_ms THEN
        bCh2_Fault_Press_PartA := TRUE; (* Lockout faulty Channel 2 *)
    END_IF;
ELSE
    (* Complete Discrepancy Breakdown: No two channels agree *)
    bTMR_Press_PartA_Healthy := FALSE;
    rDiscrepancyTimer_Press_PartA_ms := rDiscrepancyTimer_Press_PartA_ms + (rTs * 1000.0 * 2.0); (* Accelerated penalty *)
    IF rDiscrepancyTimer_Press_PartA_ms >= rMaxDiscrepancyTime_ms THEN
        bFailed_Press_PartA := TRUE;
        bDegraded_Press_PartA := FALSE;
        (* Dynamic Fallback: Engage observer model estimate *)
        rVoted_Press_PartA_bar := vecX_hat[3] * (rIn_TargetMixRatio_A_to_B / (1.0 + rIn_TargetMixRatio_A_to_B));
    ELSE
        (* Mid-value selection during transient discrepancy *)
        IF ((rIn_Press_PartA_PT01_bar >= rIn_Press_PartA_PT02_bar) AND (rIn_Press_PartA_PT01_bar <= rIn_Press_PartA_PT03_bar)) OR ((rIn_Press_PartA_PT01_bar <= rIn_Press_PartA_PT02_bar) AND (rIn_Press_PartA_PT01_bar >= rIn_Press_PartA_PT03_bar)) THEN
            rVoted_Press_PartA_bar := rIn_Press_PartA_PT01_bar;
        ELSIF ((rIn_Press_PartA_PT02_bar >= rIn_Press_PartA_PT01_bar) AND (rIn_Press_PartA_PT02_bar <= rIn_Press_PartA_PT03_bar)) OR ((rIn_Press_PartA_PT02_bar <= rIn_Press_PartA_PT01_bar) AND (rIn_Press_PartA_PT02_bar >= rIn_Press_PartA_PT03_bar)) THEN
            rVoted_Press_PartA_bar := rIn_Press_PartA_PT02_bar;
        ELSE
            rVoted_Press_PartA_bar := rIn_Press_PartA_PT03_bar;
        END_IF;
    END_IF;
END_IF;

(* Physical Range Sanity Clamping [0.0 .. 180.0 bar] *)
IF rVoted_Press_PartA_bar < 0.0 THEN
    rVoted_Press_PartA_bar := 0.0;
ELSIF rVoted_Press_PartA_bar > 180.0 THEN
    rVoted_Press_PartA_bar := 180.0;
END_IF;

(* Alarm Reset & Re-qualification Logic for Triad Press_PartA *)
IF bCmd_ResetAlarms THEN
    IF bCh1_Fault_Press_PartA AND (ABS(rIn_Press_PartA_PT01_bar - rVoted_Press_PartA_bar) <= rTol_Press_PartA_bar) THEN
        bCh1_Fault_Press_PartA := FALSE; (* Re-qualify Channel 1 *)
    END_IF;
    IF bCh2_Fault_Press_PartA AND (ABS(rIn_Press_PartA_PT02_bar - rVoted_Press_PartA_bar) <= rTol_Press_PartA_bar) THEN
        bCh2_Fault_Press_PartA := FALSE; (* Re-qualify Channel 2 *)
    END_IF;
    IF bCh3_Fault_Press_PartA AND (ABS(rIn_Press_PartA_PT03_bar - rVoted_Press_PartA_bar) <= rTol_Press_PartA_bar) THEN
        bCh3_Fault_Press_PartA := FALSE; (* Re-qualify Channel 3 *)
    END_IF;
    IF (NOT bCh1_Fault_Press_PartA) AND (NOT bCh2_Fault_Press_PartA) AND (NOT bCh3_Fault_Press_PartA) THEN
        bFailed_Press_PartA := FALSE;
        rDiscrepancyTimer_Press_PartA_ms := 0.0;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* TRIAD: PART B DELIVERY PRESSURE [bar] (2oo3 TMR EVALUATION) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Pairwise Residual Error Calculations *)
IF (rIn_Press_PartB_PT01_bar >= rIn_Press_PartB_PT02_bar) THEN
    rDiff12 := rIn_Press_PartB_PT01_bar - rIn_Press_PartB_PT02_bar; (* Diff Ch1-Ch2 [bar] *)
ELSE
    rDiff12 := rIn_Press_PartB_PT02_bar - rIn_Press_PartB_PT01_bar; (* Diff Ch2-Ch1 [bar] *)
END_IF;
IF (rIn_Press_PartB_PT02_bar >= rIn_Press_PartB_PT03_bar) THEN
    rDiff23 := rIn_Press_PartB_PT02_bar - rIn_Press_PartB_PT03_bar; (* Diff Ch2-Ch3 [bar] *)
ELSE
    rDiff23 := rIn_Press_PartB_PT03_bar - rIn_Press_PartB_PT02_bar; (* Diff Ch3-Ch2 [bar] *)
END_IF;
IF (rIn_Press_PartB_PT03_bar >= rIn_Press_PartB_PT01_bar) THEN
    rDiff31 := rIn_Press_PartB_PT03_bar - rIn_Press_PartB_PT01_bar; (* Diff Ch3-Ch1 [bar] *)
ELSE
    rDiff31 := rIn_Press_PartB_PT01_bar - rIn_Press_PartB_PT03_bar; (* Diff Ch1-Ch3 [bar] *)
END_IF;

(* Pairwise Tolerance Checks against Threshold rTol_Press_PartB_bar *)
bMatch12 := (rDiff12 <= rTol_Press_PartB_bar) AND (NOT bCh1_Fault_Press_PartB) AND (NOT bCh2_Fault_Press_PartB);
bMatch23 := (rDiff23 <= rTol_Press_PartB_bar) AND (NOT bCh2_Fault_Press_PartB) AND (NOT bCh3_Fault_Press_PartB);
bMatch31 := (rDiff31 <= rTol_Press_PartB_bar) AND (NOT bCh3_Fault_Press_PartB) AND (NOT bCh1_Fault_Press_PartB);

(* Multi-Branch 2oo3 Redundancy Logic *)
IF bMatch12 AND bMatch23 AND bMatch31 THEN
    (* All 3 channels match within tolerance: Full 2oo3 health *)
    rVoted_Press_PartB_bar := (rIn_Press_PartB_PT01_bar + rIn_Press_PartB_PT02_bar + rIn_Press_PartB_PT03_bar) / 3.0;
    bTMR_Press_PartB_Healthy := TRUE;
    bDegraded_Press_PartB := FALSE;
    bFailed_Press_PartB := FALSE;
    IF rDiscrepancyTimer_Press_PartB_ms > 0.0 THEN
        rDiscrepancyTimer_Press_PartB_ms := MAX(0.0, rDiscrepancyTimer_Press_PartB_ms - (rTs * 1000.0 * 2.0)); (* Rapid recovery *)
    END_IF;
ELSIF bMatch12 AND (NOT bMatch23) AND (NOT bMatch31) THEN
    (* Channels 1 and 2 match; Channel 3 has diverged *)
    rVoted_Press_PartB_bar := (rIn_Press_PartB_PT01_bar + rIn_Press_PartB_PT02_bar) / 2.0;
    bTMR_Press_PartB_Healthy := FALSE;
    bDegraded_Press_PartB := TRUE;
    bFailed_Press_PartB := FALSE;
    rDiscrepancyTimer_Press_PartB_ms := rDiscrepancyTimer_Press_PartB_ms + (rTs * 1000.0);
    IF rDiscrepancyTimer_Press_PartB_ms >= rMaxDiscrepancyTime_ms THEN
        bCh3_Fault_Press_PartB := TRUE; (* Lockout faulty Channel 3 *)
    END_IF;
ELSIF bMatch23 AND (NOT bMatch12) AND (NOT bMatch31) THEN
    (* Channels 2 and 3 match; Channel 1 has diverged *)
    rVoted_Press_PartB_bar := (rIn_Press_PartB_PT02_bar + rIn_Press_PartB_PT03_bar) / 2.0;
    bTMR_Press_PartB_Healthy := FALSE;
    bDegraded_Press_PartB := TRUE;
    bFailed_Press_PartB := FALSE;
    rDiscrepancyTimer_Press_PartB_ms := rDiscrepancyTimer_Press_PartB_ms + (rTs * 1000.0);
    IF rDiscrepancyTimer_Press_PartB_ms >= rMaxDiscrepancyTime_ms THEN
        bCh1_Fault_Press_PartB := TRUE; (* Lockout faulty Channel 1 *)
    END_IF;
ELSIF bMatch31 AND (NOT bMatch12) AND (NOT bMatch23) THEN
    (* Channels 3 and 1 match; Channel 2 has diverged *)
    rVoted_Press_PartB_bar := (rIn_Press_PartB_PT03_bar + rIn_Press_PartB_PT01_bar) / 2.0;
    bTMR_Press_PartB_Healthy := FALSE;
    bDegraded_Press_PartB := TRUE;
    bFailed_Press_PartB := FALSE;
    rDiscrepancyTimer_Press_PartB_ms := rDiscrepancyTimer_Press_PartB_ms + (rTs * 1000.0);
    IF rDiscrepancyTimer_Press_PartB_ms >= rMaxDiscrepancyTime_ms THEN
        bCh2_Fault_Press_PartB := TRUE; (* Lockout faulty Channel 2 *)
    END_IF;
ELSE
    (* Complete Discrepancy Breakdown: No two channels agree *)
    bTMR_Press_PartB_Healthy := FALSE;
    rDiscrepancyTimer_Press_PartB_ms := rDiscrepancyTimer_Press_PartB_ms + (rTs * 1000.0 * 2.0); (* Accelerated penalty *)
    IF rDiscrepancyTimer_Press_PartB_ms >= rMaxDiscrepancyTime_ms THEN
        bFailed_Press_PartB := TRUE;
        bDegraded_Press_PartB := FALSE;
        (* Dynamic Fallback: Engage observer model estimate *)
        rVoted_Press_PartB_bar := vecX_hat[3] * (1.0 / (1.0 + rIn_TargetMixRatio_A_to_B));
    ELSE
        (* Mid-value selection during transient discrepancy *)
        IF ((rIn_Press_PartB_PT01_bar >= rIn_Press_PartB_PT02_bar) AND (rIn_Press_PartB_PT01_bar <= rIn_Press_PartB_PT03_bar)) OR ((rIn_Press_PartB_PT01_bar <= rIn_Press_PartB_PT02_bar) AND (rIn_Press_PartB_PT01_bar >= rIn_Press_PartB_PT03_bar)) THEN
            rVoted_Press_PartB_bar := rIn_Press_PartB_PT01_bar;
        ELSIF ((rIn_Press_PartB_PT02_bar >= rIn_Press_PartB_PT01_bar) AND (rIn_Press_PartB_PT02_bar <= rIn_Press_PartB_PT03_bar)) OR ((rIn_Press_PartB_PT02_bar <= rIn_Press_PartB_PT01_bar) AND (rIn_Press_PartB_PT02_bar >= rIn_Press_PartB_PT03_bar)) THEN
            rVoted_Press_PartB_bar := rIn_Press_PartB_PT02_bar;
        ELSE
            rVoted_Press_PartB_bar := rIn_Press_PartB_PT03_bar;
        END_IF;
    END_IF;
END_IF;

(* Physical Range Sanity Clamping [0.0 .. 180.0 bar] *)
IF rVoted_Press_PartB_bar < 0.0 THEN
    rVoted_Press_PartB_bar := 0.0;
ELSIF rVoted_Press_PartB_bar > 180.0 THEN
    rVoted_Press_PartB_bar := 180.0;
END_IF;

(* Alarm Reset & Re-qualification Logic for Triad Press_PartB *)
IF bCmd_ResetAlarms THEN
    IF bCh1_Fault_Press_PartB AND (ABS(rIn_Press_PartB_PT01_bar - rVoted_Press_PartB_bar) <= rTol_Press_PartB_bar) THEN
        bCh1_Fault_Press_PartB := FALSE; (* Re-qualify Channel 1 *)
    END_IF;
    IF bCh2_Fault_Press_PartB AND (ABS(rIn_Press_PartB_PT02_bar - rVoted_Press_PartB_bar) <= rTol_Press_PartB_bar) THEN
        bCh2_Fault_Press_PartB := FALSE; (* Re-qualify Channel 2 *)
    END_IF;
    IF bCh3_Fault_Press_PartB AND (ABS(rIn_Press_PartB_PT03_bar - rVoted_Press_PartB_bar) <= rTol_Press_PartB_bar) THEN
        bCh3_Fault_Press_PartB := FALSE; (* Re-qualify Channel 3 *)
    END_IF;
    IF (NOT bCh1_Fault_Press_PartB) AND (NOT bCh2_Fault_Press_PartB) AND (NOT bCh3_Fault_Press_PartB) THEN
        bFailed_Press_PartB := FALSE;
        rDiscrepancyTimer_Press_PartB_ms := 0.0;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* TRIAD: DYNAMIC MIX HEAD DISCHARGE PRESSURE [bar] (2oo3 TMR EVALUATION) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Pairwise Residual Error Calculations *)
IF (rIn_Press_MixHead_PT01_bar >= rIn_Press_MixHead_PT02_bar) THEN
    rDiff12 := rIn_Press_MixHead_PT01_bar - rIn_Press_MixHead_PT02_bar; (* Diff Ch1-Ch2 [bar] *)
ELSE
    rDiff12 := rIn_Press_MixHead_PT02_bar - rIn_Press_MixHead_PT01_bar; (* Diff Ch2-Ch1 [bar] *)
END_IF;
IF (rIn_Press_MixHead_PT02_bar >= rIn_Press_MixHead_PT03_bar) THEN
    rDiff23 := rIn_Press_MixHead_PT02_bar - rIn_Press_MixHead_PT03_bar; (* Diff Ch2-Ch3 [bar] *)
ELSE
    rDiff23 := rIn_Press_MixHead_PT03_bar - rIn_Press_MixHead_PT02_bar; (* Diff Ch3-Ch2 [bar] *)
END_IF;
IF (rIn_Press_MixHead_PT03_bar >= rIn_Press_MixHead_PT01_bar) THEN
    rDiff31 := rIn_Press_MixHead_PT03_bar - rIn_Press_MixHead_PT01_bar; (* Diff Ch3-Ch1 [bar] *)
ELSE
    rDiff31 := rIn_Press_MixHead_PT01_bar - rIn_Press_MixHead_PT03_bar; (* Diff Ch1-Ch3 [bar] *)
END_IF;

(* Pairwise Tolerance Checks against Threshold rTol_Press_MixHead_bar *)
bMatch12 := (rDiff12 <= rTol_Press_MixHead_bar) AND (NOT bCh1_Fault_Press_MixHead) AND (NOT bCh2_Fault_Press_MixHead);
bMatch23 := (rDiff23 <= rTol_Press_MixHead_bar) AND (NOT bCh2_Fault_Press_MixHead) AND (NOT bCh3_Fault_Press_MixHead);
bMatch31 := (rDiff31 <= rTol_Press_MixHead_bar) AND (NOT bCh3_Fault_Press_MixHead) AND (NOT bCh1_Fault_Press_MixHead);

(* Multi-Branch 2oo3 Redundancy Logic *)
IF bMatch12 AND bMatch23 AND bMatch31 THEN
    (* All 3 channels match within tolerance: Full 2oo3 health *)
    rVoted_Press_MixHead_bar := (rIn_Press_MixHead_PT01_bar + rIn_Press_MixHead_PT02_bar + rIn_Press_MixHead_PT03_bar) / 3.0;
    bTMR_Press_MixHead_Healthy := TRUE;
    bDegraded_Press_MixHead := FALSE;
    bFailed_Press_MixHead := FALSE;
    IF rDiscrepancyTimer_Press_MixHead_ms > 0.0 THEN
        rDiscrepancyTimer_Press_MixHead_ms := MAX(0.0, rDiscrepancyTimer_Press_MixHead_ms - (rTs * 1000.0 * 2.0)); (* Rapid recovery *)
    END_IF;
ELSIF bMatch12 AND (NOT bMatch23) AND (NOT bMatch31) THEN
    (* Channels 1 and 2 match; Channel 3 has diverged *)
    rVoted_Press_MixHead_bar := (rIn_Press_MixHead_PT01_bar + rIn_Press_MixHead_PT02_bar) / 2.0;
    bTMR_Press_MixHead_Healthy := FALSE;
    bDegraded_Press_MixHead := TRUE;
    bFailed_Press_MixHead := FALSE;
    rDiscrepancyTimer_Press_MixHead_ms := rDiscrepancyTimer_Press_MixHead_ms + (rTs * 1000.0);
    IF rDiscrepancyTimer_Press_MixHead_ms >= rMaxDiscrepancyTime_ms THEN
        bCh3_Fault_Press_MixHead := TRUE; (* Lockout faulty Channel 3 *)
    END_IF;
ELSIF bMatch23 AND (NOT bMatch12) AND (NOT bMatch31) THEN
    (* Channels 2 and 3 match; Channel 1 has diverged *)
    rVoted_Press_MixHead_bar := (rIn_Press_MixHead_PT02_bar + rIn_Press_MixHead_PT03_bar) / 2.0;
    bTMR_Press_MixHead_Healthy := FALSE;
    bDegraded_Press_MixHead := TRUE;
    bFailed_Press_MixHead := FALSE;
    rDiscrepancyTimer_Press_MixHead_ms := rDiscrepancyTimer_Press_MixHead_ms + (rTs * 1000.0);
    IF rDiscrepancyTimer_Press_MixHead_ms >= rMaxDiscrepancyTime_ms THEN
        bCh1_Fault_Press_MixHead := TRUE; (* Lockout faulty Channel 1 *)
    END_IF;
ELSIF bMatch31 AND (NOT bMatch12) AND (NOT bMatch23) THEN
    (* Channels 3 and 1 match; Channel 2 has diverged *)
    rVoted_Press_MixHead_bar := (rIn_Press_MixHead_PT03_bar + rIn_Press_MixHead_PT01_bar) / 2.0;
    bTMR_Press_MixHead_Healthy := FALSE;
    bDegraded_Press_MixHead := TRUE;
    bFailed_Press_MixHead := FALSE;
    rDiscrepancyTimer_Press_MixHead_ms := rDiscrepancyTimer_Press_MixHead_ms + (rTs * 1000.0);
    IF rDiscrepancyTimer_Press_MixHead_ms >= rMaxDiscrepancyTime_ms THEN
        bCh2_Fault_Press_MixHead := TRUE; (* Lockout faulty Channel 2 *)
    END_IF;
ELSE
    (* Complete Discrepancy Breakdown: No two channels agree *)
    bTMR_Press_MixHead_Healthy := FALSE;
    rDiscrepancyTimer_Press_MixHead_ms := rDiscrepancyTimer_Press_MixHead_ms + (rTs * 1000.0 * 2.0); (* Accelerated penalty *)
    IF rDiscrepancyTimer_Press_MixHead_ms >= rMaxDiscrepancyTime_ms THEN
        bFailed_Press_MixHead := TRUE;
        bDegraded_Press_MixHead := FALSE;
        (* Dynamic Fallback: Engage observer model estimate *)
        rVoted_Press_MixHead_bar := vecX_hat[3];
    ELSE
        (* Mid-value selection during transient discrepancy *)
        IF ((rIn_Press_MixHead_PT01_bar >= rIn_Press_MixHead_PT02_bar) AND (rIn_Press_MixHead_PT01_bar <= rIn_Press_MixHead_PT03_bar)) OR ((rIn_Press_MixHead_PT01_bar <= rIn_Press_MixHead_PT02_bar) AND (rIn_Press_MixHead_PT01_bar >= rIn_Press_MixHead_PT03_bar)) THEN
            rVoted_Press_MixHead_bar := rIn_Press_MixHead_PT01_bar;
        ELSIF ((rIn_Press_MixHead_PT02_bar >= rIn_Press_MixHead_PT01_bar) AND (rIn_Press_MixHead_PT02_bar <= rIn_Press_MixHead_PT03_bar)) OR ((rIn_Press_MixHead_PT02_bar <= rIn_Press_MixHead_PT01_bar) AND (rIn_Press_MixHead_PT02_bar >= rIn_Press_MixHead_PT03_bar)) THEN
            rVoted_Press_MixHead_bar := rIn_Press_MixHead_PT02_bar;
        ELSE
            rVoted_Press_MixHead_bar := rIn_Press_MixHead_PT03_bar;
        END_IF;
    END_IF;
END_IF;

(* Physical Range Sanity Clamping [0.0 .. 160.0 bar] *)
IF rVoted_Press_MixHead_bar < 0.0 THEN
    rVoted_Press_MixHead_bar := 0.0;
ELSIF rVoted_Press_MixHead_bar > 160.0 THEN
    rVoted_Press_MixHead_bar := 160.0;
END_IF;

(* Alarm Reset & Re-qualification Logic for Triad Press_MixHead *)
IF bCmd_ResetAlarms THEN
    IF bCh1_Fault_Press_MixHead AND (ABS(rIn_Press_MixHead_PT01_bar - rVoted_Press_MixHead_bar) <= rTol_Press_MixHead_bar) THEN
        bCh1_Fault_Press_MixHead := FALSE; (* Re-qualify Channel 1 *)
    END_IF;
    IF bCh2_Fault_Press_MixHead AND (ABS(rIn_Press_MixHead_PT02_bar - rVoted_Press_MixHead_bar) <= rTol_Press_MixHead_bar) THEN
        bCh2_Fault_Press_MixHead := FALSE; (* Re-qualify Channel 2 *)
    END_IF;
    IF bCh3_Fault_Press_MixHead AND (ABS(rIn_Press_MixHead_PT03_bar - rVoted_Press_MixHead_bar) <= rTol_Press_MixHead_bar) THEN
        bCh3_Fault_Press_MixHead := FALSE; (* Re-qualify Channel 3 *)
    END_IF;
    IF (NOT bCh1_Fault_Press_MixHead) AND (NOT bCh2_Fault_Press_MixHead) AND (NOT bCh3_Fault_Press_MixHead) THEN
        bFailed_Press_MixHead := FALSE;
        rDiscrepancyTimer_Press_MixHead_ms := 0.0;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* TRIAD: DEGASSING VACUUM CHAMBER PRESSURE [mbar] (2oo3 TMR EVALUATION) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Pairwise Residual Error Calculations *)
IF (rIn_Vac_DegasChamber_PT01_mbar >= rIn_Vac_DegasChamber_PT02_mbar) THEN
    rDiff12 := rIn_Vac_DegasChamber_PT01_mbar - rIn_Vac_DegasChamber_PT02_mbar; (* Diff Ch1-Ch2 [mbar] *)
ELSE
    rDiff12 := rIn_Vac_DegasChamber_PT02_mbar - rIn_Vac_DegasChamber_PT01_mbar; (* Diff Ch2-Ch1 [mbar] *)
END_IF;
IF (rIn_Vac_DegasChamber_PT02_mbar >= rIn_Vac_DegasChamber_PT03_mbar) THEN
    rDiff23 := rIn_Vac_DegasChamber_PT02_mbar - rIn_Vac_DegasChamber_PT03_mbar; (* Diff Ch2-Ch3 [mbar] *)
ELSE
    rDiff23 := rIn_Vac_DegasChamber_PT03_mbar - rIn_Vac_DegasChamber_PT02_mbar; (* Diff Ch3-Ch2 [mbar] *)
END_IF;
IF (rIn_Vac_DegasChamber_PT03_mbar >= rIn_Vac_DegasChamber_PT01_mbar) THEN
    rDiff31 := rIn_Vac_DegasChamber_PT03_mbar - rIn_Vac_DegasChamber_PT01_mbar; (* Diff Ch3-Ch1 [mbar] *)
ELSE
    rDiff31 := rIn_Vac_DegasChamber_PT01_mbar - rIn_Vac_DegasChamber_PT03_mbar; (* Diff Ch1-Ch3 [mbar] *)
END_IF;

(* Pairwise Tolerance Checks against Threshold rTol_Vac_Degas_mbar *)
bMatch12 := (rDiff12 <= rTol_Vac_Degas_mbar) AND (NOT bCh1_Fault_Vac_Degas) AND (NOT bCh2_Fault_Vac_Degas);
bMatch23 := (rDiff23 <= rTol_Vac_Degas_mbar) AND (NOT bCh2_Fault_Vac_Degas) AND (NOT bCh3_Fault_Vac_Degas);
bMatch31 := (rDiff31 <= rTol_Vac_Degas_mbar) AND (NOT bCh3_Fault_Vac_Degas) AND (NOT bCh1_Fault_Vac_Degas);

(* Multi-Branch 2oo3 Redundancy Logic *)
IF bMatch12 AND bMatch23 AND bMatch31 THEN
    (* All 3 channels match within tolerance: Full 2oo3 health *)
    rVoted_Vac_Degas_mbar := (rIn_Vac_DegasChamber_PT01_mbar + rIn_Vac_DegasChamber_PT02_mbar + rIn_Vac_DegasChamber_PT03_mbar) / 3.0;
    bTMR_Vac_Degas_Healthy := TRUE;
    bDegraded_Vac_Degas := FALSE;
    bFailed_Vac_Degas := FALSE;
    IF rDiscrepancyTimer_Vac_Degas_ms > 0.0 THEN
        rDiscrepancyTimer_Vac_Degas_ms := MAX(0.0, rDiscrepancyTimer_Vac_Degas_ms - (rTs * 1000.0 * 2.0)); (* Rapid recovery *)
    END_IF;
ELSIF bMatch12 AND (NOT bMatch23) AND (NOT bMatch31) THEN
    (* Channels 1 and 2 match; Channel 3 has diverged *)
    rVoted_Vac_Degas_mbar := (rIn_Vac_DegasChamber_PT01_mbar + rIn_Vac_DegasChamber_PT02_mbar) / 2.0;
    bTMR_Vac_Degas_Healthy := FALSE;
    bDegraded_Vac_Degas := TRUE;
    bFailed_Vac_Degas := FALSE;
    rDiscrepancyTimer_Vac_Degas_ms := rDiscrepancyTimer_Vac_Degas_ms + (rTs * 1000.0);
    IF rDiscrepancyTimer_Vac_Degas_ms >= rMaxDiscrepancyTime_ms THEN
        bCh3_Fault_Vac_Degas := TRUE; (* Lockout faulty Channel 3 *)
    END_IF;
ELSIF bMatch23 AND (NOT bMatch12) AND (NOT bMatch31) THEN
    (* Channels 2 and 3 match; Channel 1 has diverged *)
    rVoted_Vac_Degas_mbar := (rIn_Vac_DegasChamber_PT02_mbar + rIn_Vac_DegasChamber_PT03_mbar) / 2.0;
    bTMR_Vac_Degas_Healthy := FALSE;
    bDegraded_Vac_Degas := TRUE;
    bFailed_Vac_Degas := FALSE;
    rDiscrepancyTimer_Vac_Degas_ms := rDiscrepancyTimer_Vac_Degas_ms + (rTs * 1000.0);
    IF rDiscrepancyTimer_Vac_Degas_ms >= rMaxDiscrepancyTime_ms THEN
        bCh1_Fault_Vac_Degas := TRUE; (* Lockout faulty Channel 1 *)
    END_IF;
ELSIF bMatch31 AND (NOT bMatch12) AND (NOT bMatch23) THEN
    (* Channels 3 and 1 match; Channel 2 has diverged *)
    rVoted_Vac_Degas_mbar := (rIn_Vac_DegasChamber_PT03_mbar + rIn_Vac_DegasChamber_PT01_mbar) / 2.0;
    bTMR_Vac_Degas_Healthy := FALSE;
    bDegraded_Vac_Degas := TRUE;
    bFailed_Vac_Degas := FALSE;
    rDiscrepancyTimer_Vac_Degas_ms := rDiscrepancyTimer_Vac_Degas_ms + (rTs * 1000.0);
    IF rDiscrepancyTimer_Vac_Degas_ms >= rMaxDiscrepancyTime_ms THEN
        bCh2_Fault_Vac_Degas := TRUE; (* Lockout faulty Channel 2 *)
    END_IF;
ELSE
    (* Complete Discrepancy Breakdown: No two channels agree *)
    bTMR_Vac_Degas_Healthy := FALSE;
    rDiscrepancyTimer_Vac_Degas_ms := rDiscrepancyTimer_Vac_Degas_ms + (rTs * 1000.0 * 2.0); (* Accelerated penalty *)
    IF rDiscrepancyTimer_Vac_Degas_ms >= rMaxDiscrepancyTime_ms THEN
        bFailed_Vac_Degas := TRUE;
        bDegraded_Vac_Degas := FALSE;
        (* Dynamic Fallback: Engage observer model estimate *)
        rVoted_Vac_Degas_mbar := vecX_hat[8];
    ELSE
        (* Mid-value selection during transient discrepancy *)
        IF ((rIn_Vac_DegasChamber_PT01_mbar >= rIn_Vac_DegasChamber_PT02_mbar) AND (rIn_Vac_DegasChamber_PT01_mbar <= rIn_Vac_DegasChamber_PT03_mbar)) OR ((rIn_Vac_DegasChamber_PT01_mbar <= rIn_Vac_DegasChamber_PT02_mbar) AND (rIn_Vac_DegasChamber_PT01_mbar >= rIn_Vac_DegasChamber_PT03_mbar)) THEN
            rVoted_Vac_Degas_mbar := rIn_Vac_DegasChamber_PT01_mbar;
        ELSIF ((rIn_Vac_DegasChamber_PT02_mbar >= rIn_Vac_DegasChamber_PT01_mbar) AND (rIn_Vac_DegasChamber_PT02_mbar <= rIn_Vac_DegasChamber_PT03_mbar)) OR ((rIn_Vac_DegasChamber_PT02_mbar <= rIn_Vac_DegasChamber_PT01_mbar) AND (rIn_Vac_DegasChamber_PT02_mbar >= rIn_Vac_DegasChamber_PT03_mbar)) THEN
            rVoted_Vac_Degas_mbar := rIn_Vac_DegasChamber_PT02_mbar;
        ELSE
            rVoted_Vac_Degas_mbar := rIn_Vac_DegasChamber_PT03_mbar;
        END_IF;
    END_IF;
END_IF;

(* Physical Range Sanity Clamping [0.05 .. 1050.0 mbar] *)
IF rVoted_Vac_Degas_mbar < 0.05 THEN
    rVoted_Vac_Degas_mbar := 0.05;
ELSIF rVoted_Vac_Degas_mbar > 1050.0 THEN
    rVoted_Vac_Degas_mbar := 1050.0;
END_IF;

(* Alarm Reset & Re-qualification Logic for Triad Vac_Degas *)
IF bCmd_ResetAlarms THEN
    IF bCh1_Fault_Vac_Degas AND (ABS(rIn_Vac_DegasChamber_PT01_mbar - rVoted_Vac_Degas_mbar) <= rTol_Vac_Degas_mbar) THEN
        bCh1_Fault_Vac_Degas := FALSE; (* Re-qualify Channel 1 *)
    END_IF;
    IF bCh2_Fault_Vac_Degas AND (ABS(rIn_Vac_DegasChamber_PT02_mbar - rVoted_Vac_Degas_mbar) <= rTol_Vac_Degas_mbar) THEN
        bCh2_Fault_Vac_Degas := FALSE; (* Re-qualify Channel 2 *)
    END_IF;
    IF bCh3_Fault_Vac_Degas AND (ABS(rIn_Vac_DegasChamber_PT03_mbar - rVoted_Vac_Degas_mbar) <= rTol_Vac_Degas_mbar) THEN
        bCh3_Fault_Vac_Degas := FALSE; (* Re-qualify Channel 3 *)
    END_IF;
    IF (NOT bCh1_Fault_Vac_Degas) AND (NOT bCh2_Fault_Vac_Degas) AND (NOT bCh3_Fault_Vac_Degas) THEN
        bFailed_Vac_Degas := FALSE;
        rDiscrepancyTimer_Vac_Degas_ms := 0.0;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* REAL-TIME 3D LASER PROFILOMETER SIGNAL QUALIFICATION & TRANSIENT GLINT FILTER                     *)
(* -------------------------------------------------------------------------------------------------- *)
(* Verify optical reception intensity (15% to 98%) and sensor health *)
IF bIn_LaserProfilometer_Valid AND (NOT bIn_LaserProfilometer_Error) AND
   (rIn_LaserProfilometer_Intensity_Pct >= 15.0) AND (rIn_LaserProfilometer_Intensity_Pct <= 98.0) THEN
    (* Signal is optically valid: Validate physical plausibility *)
    IF (rIn_LaserProfilometer_Width_mm >= 3.0) AND (rIn_LaserProfilometer_Width_mm <= 35.0) AND
       (rIn_LaserProfilometer_Height_mm >= 0.5) AND (rIn_LaserProfilometer_Height_mm <= 18.0) THEN
        (* Apply Exponential Moving Average (EMA) glint suppression filter *)
        rOut_BeadWidthError_mm := rIn_LaserProfilometer_Width_mm - rIn_TargetBeadWidth_mm;
        rOut_BeadHeightError_mm := rIn_LaserProfilometer_Height_mm - rIn_TargetBeadHeight_mm;
        rOut_BeadCrossSectionArea_mm2 := (0.85 * rOut_BeadCrossSectionArea_mm2) + (0.15 * rIn_LaserProfilometer_Area_mm2);
    ELSE
        (* Plausibility limit violated: Hold prior valid measurements *)
        rOut_BeadWidthError_mm := rOut_BeadWidthError_mm;
        rOut_BeadHeightError_mm := rOut_BeadHeightError_mm;
    END_IF;
ELSE
    (* Optical dropout or reflection glint: Hold model estimated bead geometry *)
    rOut_BeadWidthError_mm := vecX_hat[4] - rIn_TargetBeadWidth_mm;
    rOut_BeadHeightError_mm := vecX_hat[5] - rIn_TargetBeadHeight_mm;
END_IF;

(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS              *)
(*          Dual-Channel Cross-Discrepancy Monitoring (Max 100 ms Discrepancy Fault Latch)              *)
(*          Safe Torque Off (STO), Safe Stop 1 (SS1), Manifold Burst Disc Rupture & Safety Perimeter    *)
(* ==================================================================================================== *)

(* --- Dual-Channel Emergency Stop Circuit Evaluation --- *)
IF bIn_Safety_DualCh_Estop_A AND bIn_Safety_DualCh_Estop_B THEN
    (* Both channels healthy *)
    bEstopHealthy := TRUE;
    rTimer_EstopDiscrepancy_ms := 0.0;
ELSIF (NOT bIn_Safety_DualCh_Estop_A) AND (NOT bIn_Safety_DualCh_Estop_B) THEN
    (* Orderly E-stop actuation *)
    bEstopHealthy := FALSE;
    rTimer_EstopDiscrepancy_ms := 0.0;
ELSE
    (* Cross-channel discrepancy detected *)
    bEstopHealthy := FALSE;
    rTimer_EstopDiscrepancy_ms := rTimer_EstopDiscrepancy_ms + (rTs * 1000.0);
    IF rTimer_EstopDiscrepancy_ms >= rSafetyDiscrepancyLimit_ms THEN
        bLatchedSafetyFault := TRUE; (* Lockout safety hardware on discrepancy fault *)
    END_IF;
END_IF;

(* --- Dual-Channel Safety Enclosure Interlock Gate Evaluation --- *)
IF bIn_Safety_DualCh_Gate_A AND bIn_Safety_DualCh_Gate_B THEN
    (* Both gate contacts securely closed *)
    bGateHealthy := TRUE;
    rTimer_GateDiscrepancy_ms := 0.0;
ELSIF (NOT bIn_Safety_DualCh_Gate_A) AND (NOT bIn_Safety_DualCh_Gate_B) THEN
    (* Gate opened normally *)
    bGateHealthy := FALSE;
    rTimer_GateDiscrepancy_ms := 0.0;
ELSE
    (* Cross-channel discrepancy on door switches *)
    bGateHealthy := FALSE;
    rTimer_GateDiscrepancy_ms := rTimer_GateDiscrepancy_ms + (rTs * 1000.0);
    IF rTimer_GateDiscrepancy_ms >= rSafetyDiscrepancyLimit_ms THEN
        bLatchedSafetyFault := TRUE; (* Lockout safety hardware on discrepancy fault *)
    END_IF;
END_IF;

(* --- Dual-Channel Perimeter Optical Light Curtain Evaluation --- *)
IF bIn_Safety_DualCh_LightCurtain_A AND bIn_Safety_DualCh_LightCurtain_B THEN
    (* Optical beams clear *)
    bLightCurtainHealthy := TRUE;
    rTimer_LightCurtainDiscrepancy_ms := 0.0;
ELSIF (NOT bIn_Safety_DualCh_LightCurtain_A) AND (NOT bIn_Safety_DualCh_LightCurtain_B) THEN
    (* Light curtain penetrated *)
    bLightCurtainHealthy := FALSE;
    rTimer_LightCurtainDiscrepancy_ms := 0.0;
ELSE
    (* Cross-channel discrepancy on OSSD outputs *)
    bLightCurtainHealthy := FALSE;
    rTimer_LightCurtainDiscrepancy_ms := rTimer_LightCurtainDiscrepancy_ms + (rTs * 1000.0);
    IF rTimer_LightCurtainDiscrepancy_ms >= rSafetyDiscrepancyLimit_ms THEN
        bLatchedSafetyFault := TRUE; (* Lockout safety hardware on discrepancy fault *)
    END_IF;
END_IF;

(* --- High-Pressure Dispense Manifold Burst Disc Rupture Detection --- *)
IF bIn_Safety_BurstDiscRupture THEN
    bOverpressureBurstDiscTripped := TRUE; (* Latch catastrophic hydraulic overpressure *)
    bLatchedSafetyFault := TRUE;
END_IF;

(* --- Comprehensive Master Safety Chain Synthesis --- *)
bSafetyChainHealthy := bEstopHealthy AND bGateHealthy AND bLightCurtainHealthy AND
                       (NOT bLatchedSafetyFault) AND (NOT bOverpressureBurstDiscTripped) AND
                       bIn_Safety_AirPressureSwitch;

(* --- ISO 13849-1 Cat 4 PL e Actuator Output Interlocks --- *)
IF NOT bSafetyChainHealthy THEN
    (* Immediate Fail-Safe Action: Safe Torque Off (STO) & Shutoff Needle Close *)
    bOut_SafeTorqueOff_STO := TRUE;          (* De-energize servo drive power stages *)
    bOut_SafeStop1_SS1 := TRUE;              (* SS1 active *)
    bCmd_DispenseNozzleShutoffValve := FALSE; (* Snap closed high-pressure needle *)
    bCmd_BufferRefillValveA := FALSE;        (* Isolate bulk drum feed A *)
    bCmd_BufferRefillValveB := FALSE;        (* Isolate bulk drum feed B *)
    rCmd_ServoRodA_Velocity_mms := 0.0;     (* Zero servo velocity reference *)
    rCmd_ServoRodB_Velocity_mms := 0.0;     (* Zero servo velocity reference *)
    rCmd_DynamicMixerMotor_RPM := 0.0;       (* Brake dynamic mixer spindle *)
    bOut_SafetyEnclosureLocked := FALSE;     (* Unlock enclosure only when safe *)
ELSE
    (* Normal Operation: Clear STO, Maintain Enclosure Guard Lock *)
    bOut_SafeTorqueOff_STO := FALSE;
    bOut_SafeStop1_SS1 := FALSE;
    bOut_SafetyEnclosureLocked := TRUE;      (* Guard locked while cells are energized *)
END_IF;

(* --- Master Safety Reset Interlock Handshake --- *)
IF bCmd_ResetAlarms AND (NOT bIn_Safety_BurstDiscRupture) AND
   bIn_Safety_DualCh_Estop_A AND bIn_Safety_DualCh_Estop_B AND
   bIn_Safety_DualCh_Gate_A AND bIn_Safety_DualCh_Gate_B AND
   bIn_Safety_DualCh_LightCurtain_A AND bIn_Safety_DualCh_LightCurtain_B THEN
    bLatchedSafetyFault := FALSE;
    bOverpressureBurstDiscTripped := FALSE;
    rTimer_EstopDiscrepancy_ms := 0.0;
    rTimer_GateDiscrepancy_ms := 0.0;
    rTimer_LightCurtainDiscrepancy_ms := 0.0;
END_IF;

(* ==================================================================================================== *)
(* PHASE 4: 16/17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                             *)
(*          Standardized ISA-TR88.00.02 Operational State Engine for Battery Pack CTP Dispensing         *)
(*          States: 1:CLEARING, 2:STOPPED, 3:STARTING, 4:IDLE, 5:SUSPENDING, 6:SUSPENDED,                *)
(*                  7:UNSUSPENDING, 8:EXECUTE, 9:STOPPING, 10:ABORTING, 11:ABORTED, 12:HOLDING,           *)
(*                  13:HELD, 14:UNHOLDING, 15:RESETTING, 16:COMPLETING, 17:COMPLETE                      *)
(* ==================================================================================================== *)

(* State Dwell Time Accumulator *)
rPackML_StateDwellTime_s := rPackML_StateDwellTime_s + rTs;

(* Immediate Global Abort Transition Check *)
IF (NOT bSafetyChainHealthy) OR bCmd_Abort OR bAlarm_PA_HH_Tripped OR bAlarm_PB_HH_Tripped OR
   bAlarm_MixP_HH_Tripped OR bOverpressureBurstDiscTripped THEN
    IF (ePackML_CurrentState <> 10) AND (ePackML_CurrentState <> 11) THEN
        ePackML_NextState := 10; (* Transition immediately to ABORTING *)
    END_IF;
END_IF;

CASE ePackML_CurrentState OF
    1: (* CLEARING: Power-on clear, safety interlock verification, valve reset *)
        bOut_SystemReady := FALSE;
        bOut_DispensingActive := FALSE;
        bOut_CycleComplete := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        bCmd_SnuffBackPistonActive := FALSE;
        rCmd_ServoRodA_Velocity_mms := 0.0;
        rCmd_ServoRodB_Velocity_mms := 0.0;
        rCmd_DynamicMixerMotor_RPM := 0.0;
        IF bSafetyChainHealthy AND (rPackML_StateDwellTime_s >= 1.5) THEN
            ePackML_NextState := 2; (* Transition to STOPPED *)
        END_IF;

    2: (* STOPPED: Awaiting system enable command *)
        bOut_SystemReady := FALSE;
        bOut_DispensingActive := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        rCmd_ServoRodA_Velocity_mms := 0.0;
        rCmd_ServoRodB_Velocity_mms := 0.0;
        rCmd_DynamicMixerMotor_RPM := 0.0;
        IF bCmd_SystemEnable AND bSafetyChainHealthy THEN
            ePackML_NextState := 15; (* Transition to RESETTING *)
        END_IF;

    3: (* STARTING: Vacuum degas verification, nozzle pre-heating, servo referencing *)
        bOut_SystemReady := FALSE;
        bOut_DispensingActive := FALSE;
        bCmd_DegasAgitatorMotor := TRUE; (* Run degassing agitator *)
        rCmd_VacuumPumpSpeed_Pct := 85.0; (* Vacuum pump target *)
        IF (rVoted_Vac_Degas_mbar <= 25.0) AND (rIn_Temp_MixNozzle_degC >= 22.0) AND
           (rIn_SupplyFeedPressureA_bar >= 20.0) AND (rIn_SupplyFeedPressureB_bar >= 20.0) AND
           (rPackML_StateDwellTime_s >= 2.0) THEN
            ePackML_NextState := 4; (* Transition to IDLE *)
        END_IF;

    4: (* IDLE: Ready for production, waiting for battery pack fixture and cycle start *)
        bOut_SystemReady := TRUE;
        bOut_DispensingActive := FALSE;
        bOut_CycleComplete := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        bCmd_SnuffBackPistonActive := FALSE;
        rCmd_ServoRodA_Velocity_mms := 0.0;
        rCmd_ServoRodB_Velocity_mms := 0.0;
        rCmd_DynamicMixerMotor_RPM := 250.0; (* Standby low-speed mixer rotation *)
        IF bCmd_StartDispenseCycle AND bSafetyChainHealthy THEN
            iDispenseSegmentIndex := 1; (* Reset to first bead segment *)
            rOut_TotalVolumeDispensed_mL := 0.0; (* Reset pack volume accumulator *)
            rCalc_PackWidthSum_mm := 0.0;
            rCalc_PackHeightSum_mm := 0.0;
            dintCalc_PackSampleCount := 0;
            ePackML_NextState := 8; (* Transition to EXECUTE *)
        ELSIF bCmd_PurgeRoutine THEN
            ePackML_NextState := 8; (* Purge executed under controlled execute sub-mode *)
        ELSIF bCmd_StopCycle THEN
            ePackML_NextState := 9; (* Transition to STOPPING *)
        END_IF;

    5: (* SUSPENDING: Orderly deceleration due to robot pause or conveyor index *)
        bOut_DispensingActive := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        bCmd_SnuffBackPistonActive := TRUE; (* Engage suck-back to prevent drool *)
        rCmd_ServoRodA_Velocity_mms := 0.0;
        rCmd_ServoRodB_Velocity_mms := 0.0;
        IF rPackML_StateDwellTime_s >= 0.5 THEN
            ePackML_NextState := 6; (* Transition to SUSPENDED *)
        END_IF;

    6: (* SUSPENDED: Station paused, waiting for robot resume handshake *)
        bOut_DispensingActive := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        IF bIn_RobotInMotion AND bIn_RobotDispenseTrigger AND bSafetyChainHealthy THEN
            ePackML_NextState := 7; (* Transition to UNSUSPENDING *)
        ELSIF bCmd_StopCycle THEN
            ePackML_NextState := 9; (* Transition to STOPPING *)
        END_IF;

    7: (* UNSUSPENDING: Re-pressurizing manifold before continuing bead extrusion *)
        bCmd_SnuffBackPistonActive := FALSE; (* Release suck-back *)
        IF rPackML_StateDwellTime_s >= 0.3 THEN
            ePackML_NextState := 8; (* Resume EXECUTE *)
        END_IF;

    8: (* EXECUTE: Active gap filler dispensing and profilometry tracking *)
        bOut_SystemReady := TRUE;
        IF bCmd_PurgeRoutine THEN
            (* Static/dynamic mixer purge flushing routine *)
            bOut_PurgeActive := TRUE;
            bOut_DispensingActive := TRUE;
            bCmd_DispenseNozzleShutoffValve := TRUE;
            rCmd_ServoRodA_Velocity_mms := 15.0; (* Purge flow rate Part A *)
            rCmd_ServoRodB_Velocity_mms := 7.5;  (* Purge flow rate Part B *)
            rCmd_DynamicMixerMotor_RPM := 1200.0;
            rPurgeTimer_s := rPurgeTimer_s + rTs;
            IF rPurgeTimer_s >= 5.0 THEN
                rPurgeTimer_s := 0.0;
                bOut_PurgeActive := FALSE;
                bCmd_DispenseNozzleShutoffValve := FALSE;
                ePackML_NextState := 4; (* Purge complete, back to IDLE *)
            END_IF;
        ELSE
            (* Standard Production Battery Pack Dispensing *)
            bOut_PurgeActive := FALSE;
            IF bIn_RobotDispenseTrigger AND bIn_RobotInMotion THEN
                bOut_DispensingActive := TRUE;
                bCmd_DispenseNozzleShutoffValve := TRUE;
                bCmd_SnuffBackPistonActive := FALSE;
                rCmd_DynamicMixerMotor_RPM := 1500.0; (* Dynamic mixer operational speed *)
                (* Accumulate profilometer readings for current pack quality gate *)
                IF bIn_LaserProfilometer_Valid THEN
                    rCalc_PackWidthSum_mm := rCalc_PackWidthSum_mm + rIn_LaserProfilometer_Width_mm;
                    rCalc_PackHeightSum_mm := rCalc_PackHeightSum_mm + rIn_LaserProfilometer_Height_mm;
                    dintCalc_PackSampleCount := dintCalc_PackSampleCount + 1;
                END_IF;
            ELSE
                (* Inter-bead repositioning or cornering dwell *)
                bOut_DispensingActive := FALSE;
                bCmd_DispenseNozzleShutoffValve := FALSE;
                bCmd_SnuffBackPistonActive := TRUE; (* Suck-back engaged between beads *)
                rCmd_DynamicMixerMotor_RPM := 350.0;
            END_IF;
            (* Check for cycle completion *)
            IF (rOut_TotalVolumeDispensed_mL >= 1250.0) OR (iDispenseSegmentIndex > 24) THEN
                ePackML_NextState := 16; (* Transition to COMPLETING *)
            ELSIF (NOT bIn_RobotInMotion) AND (rPackML_StateDwellTime_s > 10.0) AND (NOT bIn_RobotDispenseTrigger) THEN
                ePackML_NextState := 5; (* Transition to SUSPENDING if robot dwells excessively *)
            END_IF;
        END_IF;

    9: (* STOPPING: Controlled normal ramp-down *)
        bOut_DispensingActive := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        bCmd_SnuffBackPistonActive := TRUE;
        rCmd_ServoRodA_Velocity_mms := 0.0;
        rCmd_ServoRodB_Velocity_mms := 0.0;
        rCmd_DynamicMixerMotor_RPM := 0.0;
        IF rPackML_StateDwellTime_s >= 1.0 THEN
            ePackML_NextState := 2; (* Transition to STOPPED *)
        END_IF;

    10: (* ABORTING: Rapid fail-safe shutdown on safety trip or severe fault *)
        bOut_DispensingActive := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        bCmd_SnuffBackPistonActive := FALSE;
        rCmd_ServoRodA_Velocity_mms := 0.0;
        rCmd_ServoRodB_Velocity_mms := 0.0;
        rCmd_DynamicMixerMotor_RPM := 0.0;
        rCmd_VacuumPumpSpeed_Pct := 0.0;
        IF rPackML_StateDwellTime_s >= 0.5 THEN
            ePackML_NextState := 11; (* Transition to ABORTED *)
        END_IF;

    11: (* ABORTED: Hardware locked out, awaiting operator fault reset *)
        bOut_SystemReady := FALSE;
        bOut_DispensingActive := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        rCmd_ServoRodA_Velocity_mms := 0.0;
        rCmd_ServoRodB_Velocity_mms := 0.0;
        IF bCmd_ResetAlarms AND bSafetyChainHealthy THEN
            ePackML_NextState := 1; (* Transition to CLEARING *)
        END_IF;

    12: (* HOLDING: Pausing due to transient process deviation or feed warning *)
        bOut_DispensingActive := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        bCmd_SnuffBackPistonActive := TRUE;
        IF rPackML_StateDwellTime_s >= 0.5 THEN
            ePackML_NextState := 13; (* Transition to HELD *)
        END_IF;

    13: (* HELD: Waiting for feed material replenishment or condition clear *)
        bOut_DispensingActive := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        IF (rIn_DrumLevelA_Pct >= 10.0) AND (rIn_DrumLevelB_Pct >= 10.0) AND bCmd_SystemEnable THEN
            ePackML_NextState := 14; (* Transition to UNHOLDING *)
        ELSIF bCmd_Abort THEN
            ePackML_NextState := 10; (* Transition to ABORTING *)
        END_IF;

    14: (* UNHOLDING: Recovering from hold condition *)
        bCmd_SnuffBackPistonActive := FALSE;
        IF rPackML_StateDwellTime_s >= 0.5 THEN
            ePackML_NextState := 8; (* Resume EXECUTE *)
        END_IF;

    15: (* RESETTING: Zeroing accumulators, re-homing metering pistons *)
        bOut_SystemReady := FALSE;
        bOut_DispensingActive := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        bCmd_SnuffBackPistonActive := FALSE;
        rOut_TotalVolumeDispensed_mL := 0.0;
        rCalc_PackWidthSum_mm := 0.0;
        rCalc_PackHeightSum_mm := 0.0;
        dintCalc_PackSampleCount := 0;
        IF rPackML_StateDwellTime_s >= 1.0 THEN
            ePackML_NextState := 4; (* Transition to IDLE *)
        END_IF;

    16: (* COMPLETING: Tray final scan, SPC capability computation *)
        bOut_DispensingActive := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        bCmd_SnuffBackPistonActive := TRUE;
        rCmd_ServoRodA_Velocity_mms := 0.0;
        rCmd_ServoRodB_Velocity_mms := 0.0;
        rCmd_DynamicMixerMotor_RPM := 300.0;
        (* Execute Quality Gate Evaluation *)
        IF (rOut_SPC_BeadWidth_Cpk >= 1.33) AND (rOut_SPC_BeadHeight_Cpk >= 1.33) AND
           (rOut_TotalVolumeDispensed_mL >= 1150.0) AND (rOut_TotalVolumeDispensed_mL <= 1350.0) THEN
            bOut_QualityGatePassed := TRUE;
        ELSE
            bOut_QualityGatePassed := FALSE;
        END_IF;
        IF rPackML_StateDwellTime_s >= 1.2 THEN
            ePackML_NextState := 17; (* Transition to COMPLETE *)
        END_IF;

    17: (* COMPLETE: Cycle done, handshaking to downstream battery pack conveyor *)
        bOut_CycleComplete := TRUE;
        bOut_DispensingActive := FALSE;
        bCmd_DispenseNozzleShutoffValve := FALSE;
        IF bCmd_ResetAlarms OR (NOT bIn_RobotDispenseTrigger) THEN
            ePackML_NextState := 15; (* Transition to RESETTING *)
        END_IF;
ELSE
    ePackML_NextState := 10; (* Unrecognized state failsafe to ABORTING *)
END_CASE;

(* State Transition Execution & Dwell Reset *)
IF ePackML_NextState <> ePackML_CurrentState THEN
    ePackML_CurrentState := ePackML_NextState;
    rPackML_StateDwellTime_s := 0.0;
    bPackML_StateEntry := TRUE;
ELSE
    bPackML_StateEntry := FALSE;
END_IF;
iOut_PackML_State := ePackML_CurrentState;

(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & THIXOTROPIC OBSERVER                *)
(*          Non-Newtonian Herschel-Bulkley Yield-Pseudoplastic Rheology & Arrhenius Temperature Shift    *)
(*          Robot TCP Forward Velocity Synchronized Extrusion Flow Feedforward                           *)
(*          Discrete 8x8 State-Space Observer: x_hat[k+1] = A*x_hat[k] + B*u[k] + L*(y_meas - y_hat)      *)
(* ==================================================================================================== *)

(* --- Step 2.1: Primary Kinematic Flow & Volumetric Displacement Conversion --- *)
(* Convert electric servo linear rod velocities [mm/s] to volumetric flow rates [mL/s] *)
vecX[1] := (rIn_Vel_ServoRodA_mms * rArea_CylinderA_mm2) / 1000.0; (* Flow Part A [mL/s] *)
vecX[2] := (rIn_Vel_ServoRodB_mms * rArea_CylinderB_mm2) / 1000.0; (* Flow Part B [mL/s] *)
rOut_VolumetricFlowRate_mLs := vecX[1] + vecX[2]; (* Combined flow rate [mL/s] *)

(* Evaluate Dynamic Instantaneous Volumetric Mix Ratio *)
IF vecX[2] > 0.05 THEN
    rOut_ActualMixRatio_A_to_B := vecX[1] / vecX[2]; (* Actual volumetric ratio A:B [ratio] *)
ELSE
    rOut_ActualMixRatio_A_to_B := rIn_TargetMixRatio_A_to_B; (* Hold target during standstill *)
END_IF;

(* Integrate Cumulative Battery Pack Dispense Volume [mL] *)
IF bOut_DispensingActive THEN
    rOut_TotalVolumeDispensed_mL := rOut_TotalVolumeDispensed_mL + (rOut_VolumetricFlowRate_mLs * rTs);
END_IF;

(* --- Step 2.2: Non-Newtonian Herschel-Bulkley & Thixotropic Kinetic Observer --- *)
(* Calculate apparent wall shear rate in dispense nozzle orifice [1/s] *)
(* Rabinowitsch-Mooney shear rate correction for pseudoplastic fluid *)
rShearRate_1_s := (4.0 * (MAX(0.01, rOut_VolumetricFlowRate_mLs) * 1000.0)) /
                  (3.14159265 * (rRadius_Nozzle_mm * rRadius_Nozzle_mm * rRadius_Nozzle_mm)) *
                  ((3.0 * rRheo_FlowBehavior_n + 1.0) / (4.0 * rRheo_FlowBehavior_n));

(* Temperature Shift Factor: Arrhenius Thermal Activation a_T [-] *)
(* a_T = exp((E_a / R) * (1/T_kelvin - 1/T_ref_kelvin)) *)
(* Using linear Taylor expansion around reference temperature 298.15 K to prevent PLC overflow *)
rApparentViscosity_Pa_s := (rIn_Temp_MixNozzle_degC + 273.15); (* Kelvin conversion *)
rApparentViscosity_Pa_s := (rRheo_ActivationEnergy_J_mol / rRheo_GasConstant_J_mol_K) *
                           ((1.0 / MAX(273.15, rApparentViscosity_Pa_s)) - (1.0 / rRheo_T_Ref_K));
(* Clamped exponential approximation for Arrhenius shift factor *)
IF rApparentViscosity_Pa_s > 1.5 THEN
    rApparentViscosity_Pa_s := 4.481689; (* exp(1.5) *)
ELSIF rApparentViscosity_Pa_s < -1.5 THEN
    rApparentViscosity_Pa_s := 0.223130; (* exp(-1.5) *)
ELSE
    rApparentViscosity_Pa_s := 1.0 + rApparentViscosity_Pa_s + (0.5 * rApparentViscosity_Pa_s * rApparentViscosity_Pa_s);
END_IF;

(* Dynamic Thixotropic Structural State Parameter lambda [0.0..1.0] *)
(* d(lambda)/dt = b*(1 - lambda) - a*lambda*sqrt(gamma_dot) *)
rThix_Lambda := rThix_Lambda + (rTs * (
    (rThix_RecoveryRate_b * (1.0 - rThix_Lambda)) -
    (rThix_BreakdownRate_a * rThix_Lambda * SQRT(MAX(0.0, rShearRate_1_s)))
));
(* Clamp structural parameter to physical bounds *)
IF rThix_Lambda < 0.05 THEN
    rThix_Lambda := 0.05;
ELSIF rThix_Lambda > 1.00 THEN
    rThix_Lambda := 1.00;
END_IF;
rOut_ThixotropicRecoveryParam := rThix_Lambda;

(* Evaluate Dynamic Yield Stress tau_0 [Pa] *)
rOut_EstimatedYieldStress_Pa := rRheo_Tau0_Nominal_Pa * rApparentViscosity_Pa_s * rThix_Lambda;

(* Evaluate Apparent Dynamic Viscosity eta [Pa.s] via Herschel-Bulkley *)
(* eta = (tau_0 / gamma_dot) + (K * gamma_dot^(n-1)) *)
rOut_EstimatedViscosity_Pa_s := (rOut_EstimatedYieldStress_Pa / (rShearRate_1_s + 0.1)) +
                                (rRheo_K_Consistency_Pa_s * rApparentViscosity_Pa_s * rThix_Lambda *
                                 (1.0 / MAX(0.01, (rShearRate_1_s + 0.1) ** (1.0 - rRheo_FlowBehavior_n))));
IF rOut_EstimatedViscosity_Pa_s < 5.0 THEN
    rOut_EstimatedViscosity_Pa_s := 5.0;
ELSIF rOut_EstimatedViscosity_Pa_s > 250.0 THEN
    rOut_EstimatedViscosity_Pa_s := 250.0;
END_IF;

(* --- Step 2.3: Robot TCP Path Velocity Feedforward & Setpoint Generation --- *)
(* Nominal bead cross-sectional area: A_bead = width * height * 0.7854 [mm2] *)
rOut_BeadCrossSectionArea_mm2 := rIn_TargetBeadWidth_mm * rIn_TargetBeadHeight_mm * 0.785398;
(* Feedforward volumetric extrusion rate: Q_ff = v_tcp * A_bead [mL/s] *)
IF bIn_RobotInMotion AND bIn_RobotDispenseTrigger THEN
    vecX_ref[1] := (rIn_RobotTCP_Velocity_mms * rOut_BeadCrossSectionArea_mm2 / 1000.0) *
                   (rIn_TargetMixRatio_A_to_B / (1.0 + rIn_TargetMixRatio_A_to_B));
    vecX_ref[2] := (rIn_RobotTCP_Velocity_mms * rOut_BeadCrossSectionArea_mm2 / 1000.0) *
                   (1.0 / (1.0 + rIn_TargetMixRatio_A_to_B));
    (* Cornering curvature deceleration compensation *)
    IF bIn_RobotCornerDecelZone THEN
        vecX_ref[1] := vecX_ref[1] * MAX(0.40, (1.0 - (0.45 * rIn_RobotTCP_PathCurvature_rad_mm * 20.0)));
        vecX_ref[2] := vecX_ref[2] * MAX(0.40, (1.0 - (0.45 * rIn_RobotTCP_PathCurvature_rad_mm * 20.0)));
    END_IF;
ELSE
    vecX_ref[1] := 0.0;
    vecX_ref[2] := 0.0;
END_IF;
vecX_ref[3] := 45.0;                      (* Target mix head pressure: 45.0 bar [bar] *)
vecX_ref[4] := rIn_TargetBeadWidth_mm;   (* Target bead width [mm] *)
vecX_ref[5] := rIn_TargetBeadHeight_mm;  (* Target bead height [mm] *)
vecX_ref[6] := 0.65;                     (* Target steady-state thixotropy structure [-] *)
vecX_ref[7] := 25.0;                     (* Nominal fluid temperature: 25.0 C [deg C] *)
vecX_ref[8] := 10.0;                     (* Degas tank vacuum setpoint: 10.0 mbar [mbar] *)

(* --- Step 2.4: Assemble Measurement Vector vecY_meas[1..8] --- *)
vecY_meas[1] := vecX[1];                       (* Measured Part A flow [mL/s] *)
vecY_meas[2] := vecX[2];                       (* Measured Part B flow [mL/s] *)
vecY_meas[3] := rVoted_Press_MixHead_bar;       (* Voted mix head pressure [bar] *)
IF bIn_LaserProfilometer_Valid THEN
    vecY_meas[4] := rIn_LaserProfilometer_Width_mm;  (* 3D laser bead width [mm] *)
    vecY_meas[5] := rIn_LaserProfilometer_Height_mm; (* 3D laser bead height [mm] *)
ELSE
    vecY_meas[4] := vecX_hat[4];               (* Hold observer estimate on dropout [mm] *)
    vecY_meas[5] := vecX_hat[5];               (* Hold observer estimate on dropout [mm] *)
END_IF;
vecY_meas[6] := rThix_Lambda;                  (* Thixotropy kinetic state [-] *)
vecY_meas[7] := rIn_Temp_MixNozzle_degC;       (* Nozzle temperature [deg C] *)
vecY_meas[8] := rVoted_Vac_Degas_mbar;         (* Voted degas vacuum [mbar] *)

(* --- Step 2.5: Discrete State-Space Luenberger Observer Prediction & Innovation --- *)
(* Forward state prediction: x_pred = A * x_hat + B * u *)
vecX[1] := (matA[1,1] * vecX_hat[1]) + (matA[1,2] * vecX_hat[2]) + (matA[1,3] * vecX_hat[3]) + (matA[1,4] * vecX_hat[4]) + (matA[1,5] * vecX_hat[5]) + (matA[1,6] * vecX_hat[6]) + (matA[1,7] * vecX_hat[7]) + (matA[1,8] * vecX_hat[8])
           + (matB[1,1] * vecU_applied[1]) + (matB[1,2] * vecU_applied[2]) + (matB[1,3] * vecU_applied[3]) + (matB[1,4] * vecU_applied[4]);
vecX[2] := (matA[2,1] * vecX_hat[1]) + (matA[2,2] * vecX_hat[2]) + (matA[2,3] * vecX_hat[3]) + (matA[2,4] * vecX_hat[4]) + (matA[2,5] * vecX_hat[5]) + (matA[2,6] * vecX_hat[6]) + (matA[2,7] * vecX_hat[7]) + (matA[2,8] * vecX_hat[8])
           + (matB[2,1] * vecU_applied[1]) + (matB[2,2] * vecU_applied[2]) + (matB[2,3] * vecU_applied[3]) + (matB[2,4] * vecU_applied[4]);
vecX[3] := (matA[3,1] * vecX_hat[1]) + (matA[3,2] * vecX_hat[2]) + (matA[3,3] * vecX_hat[3]) + (matA[3,4] * vecX_hat[4]) + (matA[3,5] * vecX_hat[5]) + (matA[3,6] * vecX_hat[6]) + (matA[3,7] * vecX_hat[7]) + (matA[3,8] * vecX_hat[8])
           + (matB[3,1] * vecU_applied[1]) + (matB[3,2] * vecU_applied[2]) + (matB[3,3] * vecU_applied[3]) + (matB[3,4] * vecU_applied[4]);
vecX[4] := (matA[4,1] * vecX_hat[1]) + (matA[4,2] * vecX_hat[2]) + (matA[4,3] * vecX_hat[3]) + (matA[4,4] * vecX_hat[4]) + (matA[4,5] * vecX_hat[5]) + (matA[4,6] * vecX_hat[6]) + (matA[4,7] * vecX_hat[7]) + (matA[4,8] * vecX_hat[8])
           + (matB[4,1] * vecU_applied[1]) + (matB[4,2] * vecU_applied[2]) + (matB[4,3] * vecU_applied[3]) + (matB[4,4] * vecU_applied[4]);
vecX[5] := (matA[5,1] * vecX_hat[1]) + (matA[5,2] * vecX_hat[2]) + (matA[5,3] * vecX_hat[3]) + (matA[5,4] * vecX_hat[4]) + (matA[5,5] * vecX_hat[5]) + (matA[5,6] * vecX_hat[6]) + (matA[5,7] * vecX_hat[7]) + (matA[5,8] * vecX_hat[8])
           + (matB[5,1] * vecU_applied[1]) + (matB[5,2] * vecU_applied[2]) + (matB[5,3] * vecU_applied[3]) + (matB[5,4] * vecU_applied[4]);
vecX[6] := (matA[6,1] * vecX_hat[1]) + (matA[6,2] * vecX_hat[2]) + (matA[6,3] * vecX_hat[3]) + (matA[6,4] * vecX_hat[4]) + (matA[6,5] * vecX_hat[5]) + (matA[6,6] * vecX_hat[6]) + (matA[6,7] * vecX_hat[7]) + (matA[6,8] * vecX_hat[8])
           + (matB[6,1] * vecU_applied[1]) + (matB[6,2] * vecU_applied[2]) + (matB[6,3] * vecU_applied[3]) + (matB[6,4] * vecU_applied[4]);
vecX[7] := (matA[7,1] * vecX_hat[1]) + (matA[7,2] * vecX_hat[2]) + (matA[7,3] * vecX_hat[3]) + (matA[7,4] * vecX_hat[4]) + (matA[7,5] * vecX_hat[5]) + (matA[7,6] * vecX_hat[6]) + (matA[7,7] * vecX_hat[7]) + (matA[7,8] * vecX_hat[8])
           + (matB[7,1] * vecU_applied[1]) + (matB[7,2] * vecU_applied[2]) + (matB[7,3] * vecU_applied[3]) + (matB[7,4] * vecU_applied[4]);
vecX[8] := (matA[8,1] * vecX_hat[1]) + (matA[8,2] * vecX_hat[2]) + (matA[8,3] * vecX_hat[3]) + (matA[8,4] * vecX_hat[4]) + (matA[8,5] * vecX_hat[5]) + (matA[8,6] * vecX_hat[6]) + (matA[8,7] * vecX_hat[7]) + (matA[8,8] * vecX_hat[8])
           + (matB[8,1] * vecU_applied[1]) + (matB[8,2] * vecU_applied[2]) + (matB[8,3] * vecU_applied[3]) + (matB[8,4] * vecU_applied[4]);

(* Measurement prediction: y_hat = C * x_pred + D * u *)
vecY_hat[1] := (matC[1,1] * vecX[1]) + (matC[1,2] * vecX[2]) + (matC[1,3] * vecX[3]) + (matC[1,4] * vecX[4]) + (matC[1,5] * vecX[5]) + (matC[1,6] * vecX[6]) + (matC[1,7] * vecX[7]) + (matC[1,8] * vecX[8]);
vecY_hat[2] := (matC[2,1] * vecX[1]) + (matC[2,2] * vecX[2]) + (matC[2,3] * vecX[3]) + (matC[2,4] * vecX[4]) + (matC[2,5] * vecX[5]) + (matC[2,6] * vecX[6]) + (matC[2,7] * vecX[7]) + (matC[2,8] * vecX[8]);
vecY_hat[3] := (matC[3,1] * vecX[1]) + (matC[3,2] * vecX[2]) + (matC[3,3] * vecX[3]) + (matC[3,4] * vecX[4]) + (matC[3,5] * vecX[5]) + (matC[3,6] * vecX[6]) + (matC[3,7] * vecX[7]) + (matC[3,8] * vecX[8]);
vecY_hat[4] := (matC[4,1] * vecX[1]) + (matC[4,2] * vecX[2]) + (matC[4,3] * vecX[3]) + (matC[4,4] * vecX[4]) + (matC[4,5] * vecX[5]) + (matC[4,6] * vecX[6]) + (matC[4,7] * vecX[7]) + (matC[4,8] * vecX[8]);
vecY_hat[5] := (matC[5,1] * vecX[1]) + (matC[5,2] * vecX[2]) + (matC[5,3] * vecX[3]) + (matC[5,4] * vecX[4]) + (matC[5,5] * vecX[5]) + (matC[5,6] * vecX[6]) + (matC[5,7] * vecX[7]) + (matC[5,8] * vecX[8]);
vecY_hat[6] := (matC[6,1] * vecX[1]) + (matC[6,2] * vecX[2]) + (matC[6,3] * vecX[3]) + (matC[6,4] * vecX[4]) + (matC[6,5] * vecX[5]) + (matC[6,6] * vecX[6]) + (matC[6,7] * vecX[7]) + (matC[6,8] * vecX[8]);
vecY_hat[7] := (matC[7,1] * vecX[1]) + (matC[7,2] * vecX[2]) + (matC[7,3] * vecX[3]) + (matC[7,4] * vecX[4]) + (matC[7,5] * vecX[5]) + (matC[7,6] * vecX[6]) + (matC[7,7] * vecX[7]) + (matC[7,8] * vecX[8]);
vecY_hat[8] := (matC[8,1] * vecX[1]) + (matC[8,2] * vecX[2]) + (matC[8,3] * vecX[3]) + (matC[8,4] * vecX[4]) + (matC[8,5] * vecX[5]) + (matC[8,6] * vecX[6]) + (matC[8,7] * vecX[7]) + (matC[8,8] * vecX[8]);

(* Innovation error calculation: e = y_meas - y_hat *)
vecInnovation[1] := vecY_meas[1] - vecY_hat[1];
vecInnovation[2] := vecY_meas[2] - vecY_hat[2];
vecInnovation[3] := vecY_meas[3] - vecY_hat[3];
vecInnovation[4] := vecY_meas[4] - vecY_hat[4];
vecInnovation[5] := vecY_meas[5] - vecY_hat[5];
vecInnovation[6] := vecY_meas[6] - vecY_hat[6];
vecInnovation[7] := vecY_meas[7] - vecY_hat[7];
vecInnovation[8] := vecY_meas[8] - vecY_hat[8];

(* Luenberger state correction: x_hat = x_pred + L * e *)
vecX_hat[1] := vecX[1] + ((matL[1,1] * vecInnovation[1]) + (matL[1,2] * vecInnovation[2]) + (matL[1,3] * vecInnovation[3]) + (matL[1,4] * vecInnovation[4]) + (matL[1,5] * vecInnovation[5]) + (matL[1,6] * vecInnovation[6]) + (matL[1,7] * vecInnovation[7]) + (matL[1,8] * vecInnovation[8]));
vecX_hat[2] := vecX[2] + ((matL[2,1] * vecInnovation[1]) + (matL[2,2] * vecInnovation[2]) + (matL[2,3] * vecInnovation[3]) + (matL[2,4] * vecInnovation[4]) + (matL[2,5] * vecInnovation[5]) + (matL[2,6] * vecInnovation[6]) + (matL[2,7] * vecInnovation[7]) + (matL[2,8] * vecInnovation[8]));
vecX_hat[3] := vecX[3] + ((matL[3,1] * vecInnovation[1]) + (matL[3,2] * vecInnovation[2]) + (matL[3,3] * vecInnovation[3]) + (matL[3,4] * vecInnovation[4]) + (matL[3,5] * vecInnovation[5]) + (matL[3,6] * vecInnovation[6]) + (matL[3,7] * vecInnovation[7]) + (matL[3,8] * vecInnovation[8]));
vecX_hat[4] := vecX[4] + ((matL[4,1] * vecInnovation[1]) + (matL[4,2] * vecInnovation[2]) + (matL[4,3] * vecInnovation[3]) + (matL[4,4] * vecInnovation[4]) + (matL[4,5] * vecInnovation[5]) + (matL[4,6] * vecInnovation[6]) + (matL[4,7] * vecInnovation[7]) + (matL[4,8] * vecInnovation[8]));
vecX_hat[5] := vecX[5] + ((matL[5,1] * vecInnovation[1]) + (matL[5,2] * vecInnovation[2]) + (matL[5,3] * vecInnovation[3]) + (matL[5,4] * vecInnovation[4]) + (matL[5,5] * vecInnovation[5]) + (matL[5,6] * vecInnovation[6]) + (matL[5,7] * vecInnovation[7]) + (matL[5,8] * vecInnovation[8]));
vecX_hat[6] := vecX[6] + ((matL[6,1] * vecInnovation[1]) + (matL[6,2] * vecInnovation[2]) + (matL[6,3] * vecInnovation[3]) + (matL[6,4] * vecInnovation[4]) + (matL[6,5] * vecInnovation[5]) + (matL[6,6] * vecInnovation[6]) + (matL[6,7] * vecInnovation[7]) + (matL[6,8] * vecInnovation[8]));
vecX_hat[7] := vecX[7] + ((matL[7,1] * vecInnovation[1]) + (matL[7,2] * vecInnovation[2]) + (matL[7,3] * vecInnovation[3]) + (matL[7,4] * vecInnovation[4]) + (matL[7,5] * vecInnovation[5]) + (matL[7,6] * vecInnovation[6]) + (matL[7,7] * vecInnovation[7]) + (matL[7,8] * vecInnovation[8]));
vecX_hat[8] := vecX[8] + ((matL[8,1] * vecInnovation[1]) + (matL[8,2] * vecInnovation[2]) + (matL[8,3] * vecInnovation[3]) + (matL[8,4] * vecInnovation[4]) + (matL[8,5] * vecInnovation[5]) + (matL[8,6] * vecInnovation[6]) + (matL[8,7] * vecInnovation[7]) + (matL[8,8] * vecInnovation[8]));

(* Update Public Process Outputs from Observer *)
rOut_MixHeadBackpressure_bar := vecX_hat[3];
rOut_PartAPressure_bar       := rVoted_Press_PartA_bar;
rOut_PartBPressure_bar       := rVoted_Press_PartB_bar;
rOut_DegasVacuum_mbar        := vecX_hat[8];

(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (N=8 HORIZON)                                     *)
(*          Unrolled Forward Rollout, Adjoint Co-State Backprop,                                        *)
(*          Projected Gradient Descent (PGD) & Actuator Slew-Rate Clamping                              *)
(* ==================================================================================================== *)

(* --- Step 3.1: Horizon Control Initialization via Trajectory Warm-Start Shift --- *)
mpcU[0,1] := mpcU[1,1]; (* Shift horizon move u[0,1] *)
mpcU[0,2] := mpcU[1,2]; (* Shift horizon move u[0,2] *)
mpcU[0,3] := mpcU[1,3]; (* Shift horizon move u[0,3] *)
mpcU[0,4] := mpcU[1,4]; (* Shift horizon move u[0,4] *)
mpcU[1,1] := mpcU[2,1]; (* Shift horizon move u[1,1] *)
mpcU[1,2] := mpcU[2,2]; (* Shift horizon move u[1,2] *)
mpcU[1,3] := mpcU[2,3]; (* Shift horizon move u[1,3] *)
mpcU[1,4] := mpcU[2,4]; (* Shift horizon move u[1,4] *)
mpcU[2,1] := mpcU[3,1]; (* Shift horizon move u[2,1] *)
mpcU[2,2] := mpcU[3,2]; (* Shift horizon move u[2,2] *)
mpcU[2,3] := mpcU[3,3]; (* Shift horizon move u[2,3] *)
mpcU[2,4] := mpcU[3,4]; (* Shift horizon move u[2,4] *)
mpcU[3,1] := mpcU[4,1]; (* Shift horizon move u[3,1] *)
mpcU[3,2] := mpcU[4,2]; (* Shift horizon move u[3,2] *)
mpcU[3,3] := mpcU[4,3]; (* Shift horizon move u[3,3] *)
mpcU[3,4] := mpcU[4,4]; (* Shift horizon move u[3,4] *)
mpcU[4,1] := mpcU[5,1]; (* Shift horizon move u[4,1] *)
mpcU[4,2] := mpcU[5,2]; (* Shift horizon move u[4,2] *)
mpcU[4,3] := mpcU[5,3]; (* Shift horizon move u[4,3] *)
mpcU[4,4] := mpcU[5,4]; (* Shift horizon move u[4,4] *)
mpcU[5,1] := mpcU[6,1]; (* Shift horizon move u[5,1] *)
mpcU[5,2] := mpcU[6,2]; (* Shift horizon move u[5,2] *)
mpcU[5,3] := mpcU[6,3]; (* Shift horizon move u[5,3] *)
mpcU[5,4] := mpcU[6,4]; (* Shift horizon move u[5,4] *)
mpcU[6,1] := mpcU[7,1]; (* Shift horizon move u[6,1] *)
mpcU[6,2] := mpcU[7,2]; (* Shift horizon move u[6,2] *)
mpcU[6,3] := mpcU[7,3]; (* Shift horizon move u[6,3] *)
mpcU[6,4] := mpcU[7,4]; (* Shift horizon move u[6,4] *)
mpcU[7,1] := mpcU[6,1]; (* Copy terminal warm-start u[7,1] *)
mpcU[7,2] := mpcU[6,2]; (* Copy terminal warm-start u[7,2] *)
mpcU[7,3] := mpcU[6,3]; (* Copy terminal warm-start u[7,3] *)
mpcU[7,4] := mpcU[6,4]; (* Copy terminal warm-start u[7,4] *)

(* Anchor Initial Horizon State mpcX[0, 1..8] to Current Observer State vecX_hat *)
mpcX[0,1] := vecX_hat[1];
mpcX[0,2] := vecX_hat[2];
mpcX[0,3] := vecX_hat[3];
mpcX[0,4] := vecX_hat[4];
mpcX[0,5] := vecX_hat[5];
mpcX[0,6] := vecX_hat[6];
mpcX[0,7] := vecX_hat[7];
mpcX[0,8] := vecX_hat[8];

IF bCmd_SystemEnable AND bSafetyChainHealthy AND (NOT bOut_SafeTorqueOff_STO) THEN
    (* ============================================================================================== *)
    (* MPC PGD ITERATION 1 OF 2 (EXPLICIT UNROLLED N=8 HORIZON)                                      *)
    (* ============================================================================================== *)
    (* Forward State Trajectory Rollout k = 0..7 *)
    (* Forward Step k = 0 -> 1 *)
    mpcX[1,1] := (matA[1,1] * mpcX[0,1]) + (matA[1,2] * mpcX[0,2]) + (matA[1,3] * mpcX[0,3]) + (matA[1,4] * mpcX[0,4]) + (matA[1,5] * mpcX[0,5]) + (matA[1,6] * mpcX[0,6]) + (matA[1,7] * mpcX[0,7]) + (matA[1,8] * mpcX[0,8])
                 + (matB[1,1] * mpcU[0,1]) + (matB[1,2] * mpcU[0,2]) + (matB[1,3] * mpcU[0,3]) + (matB[1,4] * mpcU[0,4]);
    mpcX[1,2] := (matA[2,1] * mpcX[0,1]) + (matA[2,2] * mpcX[0,2]) + (matA[2,3] * mpcX[0,3]) + (matA[2,4] * mpcX[0,4]) + (matA[2,5] * mpcX[0,5]) + (matA[2,6] * mpcX[0,6]) + (matA[2,7] * mpcX[0,7]) + (matA[2,8] * mpcX[0,8])
                 + (matB[2,1] * mpcU[0,1]) + (matB[2,2] * mpcU[0,2]) + (matB[2,3] * mpcU[0,3]) + (matB[2,4] * mpcU[0,4]);
    mpcX[1,3] := (matA[3,1] * mpcX[0,1]) + (matA[3,2] * mpcX[0,2]) + (matA[3,3] * mpcX[0,3]) + (matA[3,4] * mpcX[0,4]) + (matA[3,5] * mpcX[0,5]) + (matA[3,6] * mpcX[0,6]) + (matA[3,7] * mpcX[0,7]) + (matA[3,8] * mpcX[0,8])
                 + (matB[3,1] * mpcU[0,1]) + (matB[3,2] * mpcU[0,2]) + (matB[3,3] * mpcU[0,3]) + (matB[3,4] * mpcU[0,4]);
    mpcX[1,4] := (matA[4,1] * mpcX[0,1]) + (matA[4,2] * mpcX[0,2]) + (matA[4,3] * mpcX[0,3]) + (matA[4,4] * mpcX[0,4]) + (matA[4,5] * mpcX[0,5]) + (matA[4,6] * mpcX[0,6]) + (matA[4,7] * mpcX[0,7]) + (matA[4,8] * mpcX[0,8])
                 + (matB[4,1] * mpcU[0,1]) + (matB[4,2] * mpcU[0,2]) + (matB[4,3] * mpcU[0,3]) + (matB[4,4] * mpcU[0,4]);
    mpcX[1,5] := (matA[5,1] * mpcX[0,1]) + (matA[5,2] * mpcX[0,2]) + (matA[5,3] * mpcX[0,3]) + (matA[5,4] * mpcX[0,4]) + (matA[5,5] * mpcX[0,5]) + (matA[5,6] * mpcX[0,6]) + (matA[5,7] * mpcX[0,7]) + (matA[5,8] * mpcX[0,8])
                 + (matB[5,1] * mpcU[0,1]) + (matB[5,2] * mpcU[0,2]) + (matB[5,3] * mpcU[0,3]) + (matB[5,4] * mpcU[0,4]);
    mpcX[1,6] := (matA[6,1] * mpcX[0,1]) + (matA[6,2] * mpcX[0,2]) + (matA[6,3] * mpcX[0,3]) + (matA[6,4] * mpcX[0,4]) + (matA[6,5] * mpcX[0,5]) + (matA[6,6] * mpcX[0,6]) + (matA[6,7] * mpcX[0,7]) + (matA[6,8] * mpcX[0,8])
                 + (matB[6,1] * mpcU[0,1]) + (matB[6,2] * mpcU[0,2]) + (matB[6,3] * mpcU[0,3]) + (matB[6,4] * mpcU[0,4]);
    mpcX[1,7] := (matA[7,1] * mpcX[0,1]) + (matA[7,2] * mpcX[0,2]) + (matA[7,3] * mpcX[0,3]) + (matA[7,4] * mpcX[0,4]) + (matA[7,5] * mpcX[0,5]) + (matA[7,6] * mpcX[0,6]) + (matA[7,7] * mpcX[0,7]) + (matA[7,8] * mpcX[0,8])
                 + (matB[7,1] * mpcU[0,1]) + (matB[7,2] * mpcU[0,2]) + (matB[7,3] * mpcU[0,3]) + (matB[7,4] * mpcU[0,4]);
    mpcX[1,8] := (matA[8,1] * mpcX[0,1]) + (matA[8,2] * mpcX[0,2]) + (matA[8,3] * mpcX[0,3]) + (matA[8,4] * mpcX[0,4]) + (matA[8,5] * mpcX[0,5]) + (matA[8,6] * mpcX[0,6]) + (matA[8,7] * mpcX[0,7]) + (matA[8,8] * mpcX[0,8])
                 + (matB[8,1] * mpcU[0,1]) + (matB[8,2] * mpcU[0,2]) + (matB[8,3] * mpcU[0,3]) + (matB[8,4] * mpcU[0,4]);
    (* Forward Step k = 1 -> 2 *)
    mpcX[2,1] := (matA[1,1] * mpcX[1,1]) + (matA[1,2] * mpcX[1,2]) + (matA[1,3] * mpcX[1,3]) + (matA[1,4] * mpcX[1,4]) + (matA[1,5] * mpcX[1,5]) + (matA[1,6] * mpcX[1,6]) + (matA[1,7] * mpcX[1,7]) + (matA[1,8] * mpcX[1,8])
                 + (matB[1,1] * mpcU[1,1]) + (matB[1,2] * mpcU[1,2]) + (matB[1,3] * mpcU[1,3]) + (matB[1,4] * mpcU[1,4]);
    mpcX[2,2] := (matA[2,1] * mpcX[1,1]) + (matA[2,2] * mpcX[1,2]) + (matA[2,3] * mpcX[1,3]) + (matA[2,4] * mpcX[1,4]) + (matA[2,5] * mpcX[1,5]) + (matA[2,6] * mpcX[1,6]) + (matA[2,7] * mpcX[1,7]) + (matA[2,8] * mpcX[1,8])
                 + (matB[2,1] * mpcU[1,1]) + (matB[2,2] * mpcU[1,2]) + (matB[2,3] * mpcU[1,3]) + (matB[2,4] * mpcU[1,4]);
    mpcX[2,3] := (matA[3,1] * mpcX[1,1]) + (matA[3,2] * mpcX[1,2]) + (matA[3,3] * mpcX[1,3]) + (matA[3,4] * mpcX[1,4]) + (matA[3,5] * mpcX[1,5]) + (matA[3,6] * mpcX[1,6]) + (matA[3,7] * mpcX[1,7]) + (matA[3,8] * mpcX[1,8])
                 + (matB[3,1] * mpcU[1,1]) + (matB[3,2] * mpcU[1,2]) + (matB[3,3] * mpcU[1,3]) + (matB[3,4] * mpcU[1,4]);
    mpcX[2,4] := (matA[4,1] * mpcX[1,1]) + (matA[4,2] * mpcX[1,2]) + (matA[4,3] * mpcX[1,3]) + (matA[4,4] * mpcX[1,4]) + (matA[4,5] * mpcX[1,5]) + (matA[4,6] * mpcX[1,6]) + (matA[4,7] * mpcX[1,7]) + (matA[4,8] * mpcX[1,8])
                 + (matB[4,1] * mpcU[1,1]) + (matB[4,2] * mpcU[1,2]) + (matB[4,3] * mpcU[1,3]) + (matB[4,4] * mpcU[1,4]);
    mpcX[2,5] := (matA[5,1] * mpcX[1,1]) + (matA[5,2] * mpcX[1,2]) + (matA[5,3] * mpcX[1,3]) + (matA[5,4] * mpcX[1,4]) + (matA[5,5] * mpcX[1,5]) + (matA[5,6] * mpcX[1,6]) + (matA[5,7] * mpcX[1,7]) + (matA[5,8] * mpcX[1,8])
                 + (matB[5,1] * mpcU[1,1]) + (matB[5,2] * mpcU[1,2]) + (matB[5,3] * mpcU[1,3]) + (matB[5,4] * mpcU[1,4]);
    mpcX[2,6] := (matA[6,1] * mpcX[1,1]) + (matA[6,2] * mpcX[1,2]) + (matA[6,3] * mpcX[1,3]) + (matA[6,4] * mpcX[1,4]) + (matA[6,5] * mpcX[1,5]) + (matA[6,6] * mpcX[1,6]) + (matA[6,7] * mpcX[1,7]) + (matA[6,8] * mpcX[1,8])
                 + (matB[6,1] * mpcU[1,1]) + (matB[6,2] * mpcU[1,2]) + (matB[6,3] * mpcU[1,3]) + (matB[6,4] * mpcU[1,4]);
    mpcX[2,7] := (matA[7,1] * mpcX[1,1]) + (matA[7,2] * mpcX[1,2]) + (matA[7,3] * mpcX[1,3]) + (matA[7,4] * mpcX[1,4]) + (matA[7,5] * mpcX[1,5]) + (matA[7,6] * mpcX[1,6]) + (matA[7,7] * mpcX[1,7]) + (matA[7,8] * mpcX[1,8])
                 + (matB[7,1] * mpcU[1,1]) + (matB[7,2] * mpcU[1,2]) + (matB[7,3] * mpcU[1,3]) + (matB[7,4] * mpcU[1,4]);
    mpcX[2,8] := (matA[8,1] * mpcX[1,1]) + (matA[8,2] * mpcX[1,2]) + (matA[8,3] * mpcX[1,3]) + (matA[8,4] * mpcX[1,4]) + (matA[8,5] * mpcX[1,5]) + (matA[8,6] * mpcX[1,6]) + (matA[8,7] * mpcX[1,7]) + (matA[8,8] * mpcX[1,8])
                 + (matB[8,1] * mpcU[1,1]) + (matB[8,2] * mpcU[1,2]) + (matB[8,3] * mpcU[1,3]) + (matB[8,4] * mpcU[1,4]);
    (* Forward Step k = 2 -> 3 *)
    mpcX[3,1] := (matA[1,1] * mpcX[2,1]) + (matA[1,2] * mpcX[2,2]) + (matA[1,3] * mpcX[2,3]) + (matA[1,4] * mpcX[2,4]) + (matA[1,5] * mpcX[2,5]) + (matA[1,6] * mpcX[2,6]) + (matA[1,7] * mpcX[2,7]) + (matA[1,8] * mpcX[2,8])
                 + (matB[1,1] * mpcU[2,1]) + (matB[1,2] * mpcU[2,2]) + (matB[1,3] * mpcU[2,3]) + (matB[1,4] * mpcU[2,4]);
    mpcX[3,2] := (matA[2,1] * mpcX[2,1]) + (matA[2,2] * mpcX[2,2]) + (matA[2,3] * mpcX[2,3]) + (matA[2,4] * mpcX[2,4]) + (matA[2,5] * mpcX[2,5]) + (matA[2,6] * mpcX[2,6]) + (matA[2,7] * mpcX[2,7]) + (matA[2,8] * mpcX[2,8])
                 + (matB[2,1] * mpcU[2,1]) + (matB[2,2] * mpcU[2,2]) + (matB[2,3] * mpcU[2,3]) + (matB[2,4] * mpcU[2,4]);
    mpcX[3,3] := (matA[3,1] * mpcX[2,1]) + (matA[3,2] * mpcX[2,2]) + (matA[3,3] * mpcX[2,3]) + (matA[3,4] * mpcX[2,4]) + (matA[3,5] * mpcX[2,5]) + (matA[3,6] * mpcX[2,6]) + (matA[3,7] * mpcX[2,7]) + (matA[3,8] * mpcX[2,8])
                 + (matB[3,1] * mpcU[2,1]) + (matB[3,2] * mpcU[2,2]) + (matB[3,3] * mpcU[2,3]) + (matB[3,4] * mpcU[2,4]);
    mpcX[3,4] := (matA[4,1] * mpcX[2,1]) + (matA[4,2] * mpcX[2,2]) + (matA[4,3] * mpcX[2,3]) + (matA[4,4] * mpcX[2,4]) + (matA[4,5] * mpcX[2,5]) + (matA[4,6] * mpcX[2,6]) + (matA[4,7] * mpcX[2,7]) + (matA[4,8] * mpcX[2,8])
                 + (matB[4,1] * mpcU[2,1]) + (matB[4,2] * mpcU[2,2]) + (matB[4,3] * mpcU[2,3]) + (matB[4,4] * mpcU[2,4]);
    mpcX[3,5] := (matA[5,1] * mpcX[2,1]) + (matA[5,2] * mpcX[2,2]) + (matA[5,3] * mpcX[2,3]) + (matA[5,4] * mpcX[2,4]) + (matA[5,5] * mpcX[2,5]) + (matA[5,6] * mpcX[2,6]) + (matA[5,7] * mpcX[2,7]) + (matA[5,8] * mpcX[2,8])
                 + (matB[5,1] * mpcU[2,1]) + (matB[5,2] * mpcU[2,2]) + (matB[5,3] * mpcU[2,3]) + (matB[5,4] * mpcU[2,4]);
    mpcX[3,6] := (matA[6,1] * mpcX[2,1]) + (matA[6,2] * mpcX[2,2]) + (matA[6,3] * mpcX[2,3]) + (matA[6,4] * mpcX[2,4]) + (matA[6,5] * mpcX[2,5]) + (matA[6,6] * mpcX[2,6]) + (matA[6,7] * mpcX[2,7]) + (matA[6,8] * mpcX[2,8])
                 + (matB[6,1] * mpcU[2,1]) + (matB[6,2] * mpcU[2,2]) + (matB[6,3] * mpcU[2,3]) + (matB[6,4] * mpcU[2,4]);
    mpcX[3,7] := (matA[7,1] * mpcX[2,1]) + (matA[7,2] * mpcX[2,2]) + (matA[7,3] * mpcX[2,3]) + (matA[7,4] * mpcX[2,4]) + (matA[7,5] * mpcX[2,5]) + (matA[7,6] * mpcX[2,6]) + (matA[7,7] * mpcX[2,7]) + (matA[7,8] * mpcX[2,8])
                 + (matB[7,1] * mpcU[2,1]) + (matB[7,2] * mpcU[2,2]) + (matB[7,3] * mpcU[2,3]) + (matB[7,4] * mpcU[2,4]);
    mpcX[3,8] := (matA[8,1] * mpcX[2,1]) + (matA[8,2] * mpcX[2,2]) + (matA[8,3] * mpcX[2,3]) + (matA[8,4] * mpcX[2,4]) + (matA[8,5] * mpcX[2,5]) + (matA[8,6] * mpcX[2,6]) + (matA[8,7] * mpcX[2,7]) + (matA[8,8] * mpcX[2,8])
                 + (matB[8,1] * mpcU[2,1]) + (matB[8,2] * mpcU[2,2]) + (matB[8,3] * mpcU[2,3]) + (matB[8,4] * mpcU[2,4]);
    (* Forward Step k = 3 -> 4 *)
    mpcX[4,1] := (matA[1,1] * mpcX[3,1]) + (matA[1,2] * mpcX[3,2]) + (matA[1,3] * mpcX[3,3]) + (matA[1,4] * mpcX[3,4]) + (matA[1,5] * mpcX[3,5]) + (matA[1,6] * mpcX[3,6]) + (matA[1,7] * mpcX[3,7]) + (matA[1,8] * mpcX[3,8])
                 + (matB[1,1] * mpcU[3,1]) + (matB[1,2] * mpcU[3,2]) + (matB[1,3] * mpcU[3,3]) + (matB[1,4] * mpcU[3,4]);
    mpcX[4,2] := (matA[2,1] * mpcX[3,1]) + (matA[2,2] * mpcX[3,2]) + (matA[2,3] * mpcX[3,3]) + (matA[2,4] * mpcX[3,4]) + (matA[2,5] * mpcX[3,5]) + (matA[2,6] * mpcX[3,6]) + (matA[2,7] * mpcX[3,7]) + (matA[2,8] * mpcX[3,8])
                 + (matB[2,1] * mpcU[3,1]) + (matB[2,2] * mpcU[3,2]) + (matB[2,3] * mpcU[3,3]) + (matB[2,4] * mpcU[3,4]);
    mpcX[4,3] := (matA[3,1] * mpcX[3,1]) + (matA[3,2] * mpcX[3,2]) + (matA[3,3] * mpcX[3,3]) + (matA[3,4] * mpcX[3,4]) + (matA[3,5] * mpcX[3,5]) + (matA[3,6] * mpcX[3,6]) + (matA[3,7] * mpcX[3,7]) + (matA[3,8] * mpcX[3,8])
                 + (matB[3,1] * mpcU[3,1]) + (matB[3,2] * mpcU[3,2]) + (matB[3,3] * mpcU[3,3]) + (matB[3,4] * mpcU[3,4]);
    mpcX[4,4] := (matA[4,1] * mpcX[3,1]) + (matA[4,2] * mpcX[3,2]) + (matA[4,3] * mpcX[3,3]) + (matA[4,4] * mpcX[3,4]) + (matA[4,5] * mpcX[3,5]) + (matA[4,6] * mpcX[3,6]) + (matA[4,7] * mpcX[3,7]) + (matA[4,8] * mpcX[3,8])
                 + (matB[4,1] * mpcU[3,1]) + (matB[4,2] * mpcU[3,2]) + (matB[4,3] * mpcU[3,3]) + (matB[4,4] * mpcU[3,4]);
    mpcX[4,5] := (matA[5,1] * mpcX[3,1]) + (matA[5,2] * mpcX[3,2]) + (matA[5,3] * mpcX[3,3]) + (matA[5,4] * mpcX[3,4]) + (matA[5,5] * mpcX[3,5]) + (matA[5,6] * mpcX[3,6]) + (matA[5,7] * mpcX[3,7]) + (matA[5,8] * mpcX[3,8])
                 + (matB[5,1] * mpcU[3,1]) + (matB[5,2] * mpcU[3,2]) + (matB[5,3] * mpcU[3,3]) + (matB[5,4] * mpcU[3,4]);
    mpcX[4,6] := (matA[6,1] * mpcX[3,1]) + (matA[6,2] * mpcX[3,2]) + (matA[6,3] * mpcX[3,3]) + (matA[6,4] * mpcX[3,4]) + (matA[6,5] * mpcX[3,5]) + (matA[6,6] * mpcX[3,6]) + (matA[6,7] * mpcX[3,7]) + (matA[6,8] * mpcX[3,8])
                 + (matB[6,1] * mpcU[3,1]) + (matB[6,2] * mpcU[3,2]) + (matB[6,3] * mpcU[3,3]) + (matB[6,4] * mpcU[3,4]);
    mpcX[4,7] := (matA[7,1] * mpcX[3,1]) + (matA[7,2] * mpcX[3,2]) + (matA[7,3] * mpcX[3,3]) + (matA[7,4] * mpcX[3,4]) + (matA[7,5] * mpcX[3,5]) + (matA[7,6] * mpcX[3,6]) + (matA[7,7] * mpcX[3,7]) + (matA[7,8] * mpcX[3,8])
                 + (matB[7,1] * mpcU[3,1]) + (matB[7,2] * mpcU[3,2]) + (matB[7,3] * mpcU[3,3]) + (matB[7,4] * mpcU[3,4]);
    mpcX[4,8] := (matA[8,1] * mpcX[3,1]) + (matA[8,2] * mpcX[3,2]) + (matA[8,3] * mpcX[3,3]) + (matA[8,4] * mpcX[3,4]) + (matA[8,5] * mpcX[3,5]) + (matA[8,6] * mpcX[3,6]) + (matA[8,7] * mpcX[3,7]) + (matA[8,8] * mpcX[3,8])
                 + (matB[8,1] * mpcU[3,1]) + (matB[8,2] * mpcU[3,2]) + (matB[8,3] * mpcU[3,3]) + (matB[8,4] * mpcU[3,4]);
    (* Forward Step k = 4 -> 5 *)
    mpcX[5,1] := (matA[1,1] * mpcX[4,1]) + (matA[1,2] * mpcX[4,2]) + (matA[1,3] * mpcX[4,3]) + (matA[1,4] * mpcX[4,4]) + (matA[1,5] * mpcX[4,5]) + (matA[1,6] * mpcX[4,6]) + (matA[1,7] * mpcX[4,7]) + (matA[1,8] * mpcX[4,8])
                 + (matB[1,1] * mpcU[4,1]) + (matB[1,2] * mpcU[4,2]) + (matB[1,3] * mpcU[4,3]) + (matB[1,4] * mpcU[4,4]);
    mpcX[5,2] := (matA[2,1] * mpcX[4,1]) + (matA[2,2] * mpcX[4,2]) + (matA[2,3] * mpcX[4,3]) + (matA[2,4] * mpcX[4,4]) + (matA[2,5] * mpcX[4,5]) + (matA[2,6] * mpcX[4,6]) + (matA[2,7] * mpcX[4,7]) + (matA[2,8] * mpcX[4,8])
                 + (matB[2,1] * mpcU[4,1]) + (matB[2,2] * mpcU[4,2]) + (matB[2,3] * mpcU[4,3]) + (matB[2,4] * mpcU[4,4]);
    mpcX[5,3] := (matA[3,1] * mpcX[4,1]) + (matA[3,2] * mpcX[4,2]) + (matA[3,3] * mpcX[4,3]) + (matA[3,4] * mpcX[4,4]) + (matA[3,5] * mpcX[4,5]) + (matA[3,6] * mpcX[4,6]) + (matA[3,7] * mpcX[4,7]) + (matA[3,8] * mpcX[4,8])
                 + (matB[3,1] * mpcU[4,1]) + (matB[3,2] * mpcU[4,2]) + (matB[3,3] * mpcU[4,3]) + (matB[3,4] * mpcU[4,4]);
    mpcX[5,4] := (matA[4,1] * mpcX[4,1]) + (matA[4,2] * mpcX[4,2]) + (matA[4,3] * mpcX[4,3]) + (matA[4,4] * mpcX[4,4]) + (matA[4,5] * mpcX[4,5]) + (matA[4,6] * mpcX[4,6]) + (matA[4,7] * mpcX[4,7]) + (matA[4,8] * mpcX[4,8])
                 + (matB[4,1] * mpcU[4,1]) + (matB[4,2] * mpcU[4,2]) + (matB[4,3] * mpcU[4,3]) + (matB[4,4] * mpcU[4,4]);
    mpcX[5,5] := (matA[5,1] * mpcX[4,1]) + (matA[5,2] * mpcX[4,2]) + (matA[5,3] * mpcX[4,3]) + (matA[5,4] * mpcX[4,4]) + (matA[5,5] * mpcX[4,5]) + (matA[5,6] * mpcX[4,6]) + (matA[5,7] * mpcX[4,7]) + (matA[5,8] * mpcX[4,8])
                 + (matB[5,1] * mpcU[4,1]) + (matB[5,2] * mpcU[4,2]) + (matB[5,3] * mpcU[4,3]) + (matB[5,4] * mpcU[4,4]);
    mpcX[5,6] := (matA[6,1] * mpcX[4,1]) + (matA[6,2] * mpcX[4,2]) + (matA[6,3] * mpcX[4,3]) + (matA[6,4] * mpcX[4,4]) + (matA[6,5] * mpcX[4,5]) + (matA[6,6] * mpcX[4,6]) + (matA[6,7] * mpcX[4,7]) + (matA[6,8] * mpcX[4,8])
                 + (matB[6,1] * mpcU[4,1]) + (matB[6,2] * mpcU[4,2]) + (matB[6,3] * mpcU[4,3]) + (matB[6,4] * mpcU[4,4]);
    mpcX[5,7] := (matA[7,1] * mpcX[4,1]) + (matA[7,2] * mpcX[4,2]) + (matA[7,3] * mpcX[4,3]) + (matA[7,4] * mpcX[4,4]) + (matA[7,5] * mpcX[4,5]) + (matA[7,6] * mpcX[4,6]) + (matA[7,7] * mpcX[4,7]) + (matA[7,8] * mpcX[4,8])
                 + (matB[7,1] * mpcU[4,1]) + (matB[7,2] * mpcU[4,2]) + (matB[7,3] * mpcU[4,3]) + (matB[7,4] * mpcU[4,4]);
    mpcX[5,8] := (matA[8,1] * mpcX[4,1]) + (matA[8,2] * mpcX[4,2]) + (matA[8,3] * mpcX[4,3]) + (matA[8,4] * mpcX[4,4]) + (matA[8,5] * mpcX[4,5]) + (matA[8,6] * mpcX[4,6]) + (matA[8,7] * mpcX[4,7]) + (matA[8,8] * mpcX[4,8])
                 + (matB[8,1] * mpcU[4,1]) + (matB[8,2] * mpcU[4,2]) + (matB[8,3] * mpcU[4,3]) + (matB[8,4] * mpcU[4,4]);
    (* Forward Step k = 5 -> 6 *)
    mpcX[6,1] := (matA[1,1] * mpcX[5,1]) + (matA[1,2] * mpcX[5,2]) + (matA[1,3] * mpcX[5,3]) + (matA[1,4] * mpcX[5,4]) + (matA[1,5] * mpcX[5,5]) + (matA[1,6] * mpcX[5,6]) + (matA[1,7] * mpcX[5,7]) + (matA[1,8] * mpcX[5,8])
                 + (matB[1,1] * mpcU[5,1]) + (matB[1,2] * mpcU[5,2]) + (matB[1,3] * mpcU[5,3]) + (matB[1,4] * mpcU[5,4]);
    mpcX[6,2] := (matA[2,1] * mpcX[5,1]) + (matA[2,2] * mpcX[5,2]) + (matA[2,3] * mpcX[5,3]) + (matA[2,4] * mpcX[5,4]) + (matA[2,5] * mpcX[5,5]) + (matA[2,6] * mpcX[5,6]) + (matA[2,7] * mpcX[5,7]) + (matA[2,8] * mpcX[5,8])
                 + (matB[2,1] * mpcU[5,1]) + (matB[2,2] * mpcU[5,2]) + (matB[2,3] * mpcU[5,3]) + (matB[2,4] * mpcU[5,4]);
    mpcX[6,3] := (matA[3,1] * mpcX[5,1]) + (matA[3,2] * mpcX[5,2]) + (matA[3,3] * mpcX[5,3]) + (matA[3,4] * mpcX[5,4]) + (matA[3,5] * mpcX[5,5]) + (matA[3,6] * mpcX[5,6]) + (matA[3,7] * mpcX[5,7]) + (matA[3,8] * mpcX[5,8])
                 + (matB[3,1] * mpcU[5,1]) + (matB[3,2] * mpcU[5,2]) + (matB[3,3] * mpcU[5,3]) + (matB[3,4] * mpcU[5,4]);
    mpcX[6,4] := (matA[4,1] * mpcX[5,1]) + (matA[4,2] * mpcX[5,2]) + (matA[4,3] * mpcX[5,3]) + (matA[4,4] * mpcX[5,4]) + (matA[4,5] * mpcX[5,5]) + (matA[4,6] * mpcX[5,6]) + (matA[4,7] * mpcX[5,7]) + (matA[4,8] * mpcX[5,8])
                 + (matB[4,1] * mpcU[5,1]) + (matB[4,2] * mpcU[5,2]) + (matB[4,3] * mpcU[5,3]) + (matB[4,4] * mpcU[5,4]);
    mpcX[6,5] := (matA[5,1] * mpcX[5,1]) + (matA[5,2] * mpcX[5,2]) + (matA[5,3] * mpcX[5,3]) + (matA[5,4] * mpcX[5,4]) + (matA[5,5] * mpcX[5,5]) + (matA[5,6] * mpcX[5,6]) + (matA[5,7] * mpcX[5,7]) + (matA[5,8] * mpcX[5,8])
                 + (matB[5,1] * mpcU[5,1]) + (matB[5,2] * mpcU[5,2]) + (matB[5,3] * mpcU[5,3]) + (matB[5,4] * mpcU[5,4]);
    mpcX[6,6] := (matA[6,1] * mpcX[5,1]) + (matA[6,2] * mpcX[5,2]) + (matA[6,3] * mpcX[5,3]) + (matA[6,4] * mpcX[5,4]) + (matA[6,5] * mpcX[5,5]) + (matA[6,6] * mpcX[5,6]) + (matA[6,7] * mpcX[5,7]) + (matA[6,8] * mpcX[5,8])
                 + (matB[6,1] * mpcU[5,1]) + (matB[6,2] * mpcU[5,2]) + (matB[6,3] * mpcU[5,3]) + (matB[6,4] * mpcU[5,4]);
    mpcX[6,7] := (matA[7,1] * mpcX[5,1]) + (matA[7,2] * mpcX[5,2]) + (matA[7,3] * mpcX[5,3]) + (matA[7,4] * mpcX[5,4]) + (matA[7,5] * mpcX[5,5]) + (matA[7,6] * mpcX[5,6]) + (matA[7,7] * mpcX[5,7]) + (matA[7,8] * mpcX[5,8])
                 + (matB[7,1] * mpcU[5,1]) + (matB[7,2] * mpcU[5,2]) + (matB[7,3] * mpcU[5,3]) + (matB[7,4] * mpcU[5,4]);
    mpcX[6,8] := (matA[8,1] * mpcX[5,1]) + (matA[8,2] * mpcX[5,2]) + (matA[8,3] * mpcX[5,3]) + (matA[8,4] * mpcX[5,4]) + (matA[8,5] * mpcX[5,5]) + (matA[8,6] * mpcX[5,6]) + (matA[8,7] * mpcX[5,7]) + (matA[8,8] * mpcX[5,8])
                 + (matB[8,1] * mpcU[5,1]) + (matB[8,2] * mpcU[5,2]) + (matB[8,3] * mpcU[5,3]) + (matB[8,4] * mpcU[5,4]);
    (* Forward Step k = 6 -> 7 *)
    mpcX[7,1] := (matA[1,1] * mpcX[6,1]) + (matA[1,2] * mpcX[6,2]) + (matA[1,3] * mpcX[6,3]) + (matA[1,4] * mpcX[6,4]) + (matA[1,5] * mpcX[6,5]) + (matA[1,6] * mpcX[6,6]) + (matA[1,7] * mpcX[6,7]) + (matA[1,8] * mpcX[6,8])
                 + (matB[1,1] * mpcU[6,1]) + (matB[1,2] * mpcU[6,2]) + (matB[1,3] * mpcU[6,3]) + (matB[1,4] * mpcU[6,4]);
    mpcX[7,2] := (matA[2,1] * mpcX[6,1]) + (matA[2,2] * mpcX[6,2]) + (matA[2,3] * mpcX[6,3]) + (matA[2,4] * mpcX[6,4]) + (matA[2,5] * mpcX[6,5]) + (matA[2,6] * mpcX[6,6]) + (matA[2,7] * mpcX[6,7]) + (matA[2,8] * mpcX[6,8])
                 + (matB[2,1] * mpcU[6,1]) + (matB[2,2] * mpcU[6,2]) + (matB[2,3] * mpcU[6,3]) + (matB[2,4] * mpcU[6,4]);
    mpcX[7,3] := (matA[3,1] * mpcX[6,1]) + (matA[3,2] * mpcX[6,2]) + (matA[3,3] * mpcX[6,3]) + (matA[3,4] * mpcX[6,4]) + (matA[3,5] * mpcX[6,5]) + (matA[3,6] * mpcX[6,6]) + (matA[3,7] * mpcX[6,7]) + (matA[3,8] * mpcX[6,8])
                 + (matB[3,1] * mpcU[6,1]) + (matB[3,2] * mpcU[6,2]) + (matB[3,3] * mpcU[6,3]) + (matB[3,4] * mpcU[6,4]);
    mpcX[7,4] := (matA[4,1] * mpcX[6,1]) + (matA[4,2] * mpcX[6,2]) + (matA[4,3] * mpcX[6,3]) + (matA[4,4] * mpcX[6,4]) + (matA[4,5] * mpcX[6,5]) + (matA[4,6] * mpcX[6,6]) + (matA[4,7] * mpcX[6,7]) + (matA[4,8] * mpcX[6,8])
                 + (matB[4,1] * mpcU[6,1]) + (matB[4,2] * mpcU[6,2]) + (matB[4,3] * mpcU[6,3]) + (matB[4,4] * mpcU[6,4]);
    mpcX[7,5] := (matA[5,1] * mpcX[6,1]) + (matA[5,2] * mpcX[6,2]) + (matA[5,3] * mpcX[6,3]) + (matA[5,4] * mpcX[6,4]) + (matA[5,5] * mpcX[6,5]) + (matA[5,6] * mpcX[6,6]) + (matA[5,7] * mpcX[6,7]) + (matA[5,8] * mpcX[6,8])
                 + (matB[5,1] * mpcU[6,1]) + (matB[5,2] * mpcU[6,2]) + (matB[5,3] * mpcU[6,3]) + (matB[5,4] * mpcU[6,4]);
    mpcX[7,6] := (matA[6,1] * mpcX[6,1]) + (matA[6,2] * mpcX[6,2]) + (matA[6,3] * mpcX[6,3]) + (matA[6,4] * mpcX[6,4]) + (matA[6,5] * mpcX[6,5]) + (matA[6,6] * mpcX[6,6]) + (matA[6,7] * mpcX[6,7]) + (matA[6,8] * mpcX[6,8])
                 + (matB[6,1] * mpcU[6,1]) + (matB[6,2] * mpcU[6,2]) + (matB[6,3] * mpcU[6,3]) + (matB[6,4] * mpcU[6,4]);
    mpcX[7,7] := (matA[7,1] * mpcX[6,1]) + (matA[7,2] * mpcX[6,2]) + (matA[7,3] * mpcX[6,3]) + (matA[7,4] * mpcX[6,4]) + (matA[7,5] * mpcX[6,5]) + (matA[7,6] * mpcX[6,6]) + (matA[7,7] * mpcX[6,7]) + (matA[7,8] * mpcX[6,8])
                 + (matB[7,1] * mpcU[6,1]) + (matB[7,2] * mpcU[6,2]) + (matB[7,3] * mpcU[6,3]) + (matB[7,4] * mpcU[6,4]);
    mpcX[7,8] := (matA[8,1] * mpcX[6,1]) + (matA[8,2] * mpcX[6,2]) + (matA[8,3] * mpcX[6,3]) + (matA[8,4] * mpcX[6,4]) + (matA[8,5] * mpcX[6,5]) + (matA[8,6] * mpcX[6,6]) + (matA[8,7] * mpcX[6,7]) + (matA[8,8] * mpcX[6,8])
                 + (matB[8,1] * mpcU[6,1]) + (matB[8,2] * mpcU[6,2]) + (matB[8,3] * mpcU[6,3]) + (matB[8,4] * mpcU[6,4]);
    (* Forward Step k = 7 -> 8 *)
    mpcX[8,1] := (matA[1,1] * mpcX[7,1]) + (matA[1,2] * mpcX[7,2]) + (matA[1,3] * mpcX[7,3]) + (matA[1,4] * mpcX[7,4]) + (matA[1,5] * mpcX[7,5]) + (matA[1,6] * mpcX[7,6]) + (matA[1,7] * mpcX[7,7]) + (matA[1,8] * mpcX[7,8])
                 + (matB[1,1] * mpcU[7,1]) + (matB[1,2] * mpcU[7,2]) + (matB[1,3] * mpcU[7,3]) + (matB[1,4] * mpcU[7,4]);
    mpcX[8,2] := (matA[2,1] * mpcX[7,1]) + (matA[2,2] * mpcX[7,2]) + (matA[2,3] * mpcX[7,3]) + (matA[2,4] * mpcX[7,4]) + (matA[2,5] * mpcX[7,5]) + (matA[2,6] * mpcX[7,6]) + (matA[2,7] * mpcX[7,7]) + (matA[2,8] * mpcX[7,8])
                 + (matB[2,1] * mpcU[7,1]) + (matB[2,2] * mpcU[7,2]) + (matB[2,3] * mpcU[7,3]) + (matB[2,4] * mpcU[7,4]);
    mpcX[8,3] := (matA[3,1] * mpcX[7,1]) + (matA[3,2] * mpcX[7,2]) + (matA[3,3] * mpcX[7,3]) + (matA[3,4] * mpcX[7,4]) + (matA[3,5] * mpcX[7,5]) + (matA[3,6] * mpcX[7,6]) + (matA[3,7] * mpcX[7,7]) + (matA[3,8] * mpcX[7,8])
                 + (matB[3,1] * mpcU[7,1]) + (matB[3,2] * mpcU[7,2]) + (matB[3,3] * mpcU[7,3]) + (matB[3,4] * mpcU[7,4]);
    mpcX[8,4] := (matA[4,1] * mpcX[7,1]) + (matA[4,2] * mpcX[7,2]) + (matA[4,3] * mpcX[7,3]) + (matA[4,4] * mpcX[7,4]) + (matA[4,5] * mpcX[7,5]) + (matA[4,6] * mpcX[7,6]) + (matA[4,7] * mpcX[7,7]) + (matA[4,8] * mpcX[7,8])
                 + (matB[4,1] * mpcU[7,1]) + (matB[4,2] * mpcU[7,2]) + (matB[4,3] * mpcU[7,3]) + (matB[4,4] * mpcU[7,4]);
    mpcX[8,5] := (matA[5,1] * mpcX[7,1]) + (matA[5,2] * mpcX[7,2]) + (matA[5,3] * mpcX[7,3]) + (matA[5,4] * mpcX[7,4]) + (matA[5,5] * mpcX[7,5]) + (matA[5,6] * mpcX[7,6]) + (matA[5,7] * mpcX[7,7]) + (matA[5,8] * mpcX[7,8])
                 + (matB[5,1] * mpcU[7,1]) + (matB[5,2] * mpcU[7,2]) + (matB[5,3] * mpcU[7,3]) + (matB[5,4] * mpcU[7,4]);
    mpcX[8,6] := (matA[6,1] * mpcX[7,1]) + (matA[6,2] * mpcX[7,2]) + (matA[6,3] * mpcX[7,3]) + (matA[6,4] * mpcX[7,4]) + (matA[6,5] * mpcX[7,5]) + (matA[6,6] * mpcX[7,6]) + (matA[6,7] * mpcX[7,7]) + (matA[6,8] * mpcX[7,8])
                 + (matB[6,1] * mpcU[7,1]) + (matB[6,2] * mpcU[7,2]) + (matB[6,3] * mpcU[7,3]) + (matB[6,4] * mpcU[7,4]);
    mpcX[8,7] := (matA[7,1] * mpcX[7,1]) + (matA[7,2] * mpcX[7,2]) + (matA[7,3] * mpcX[7,3]) + (matA[7,4] * mpcX[7,4]) + (matA[7,5] * mpcX[7,5]) + (matA[7,6] * mpcX[7,6]) + (matA[7,7] * mpcX[7,7]) + (matA[7,8] * mpcX[7,8])
                 + (matB[7,1] * mpcU[7,1]) + (matB[7,2] * mpcU[7,2]) + (matB[7,3] * mpcU[7,3]) + (matB[7,4] * mpcU[7,4]);
    mpcX[8,8] := (matA[8,1] * mpcX[7,1]) + (matA[8,2] * mpcX[7,2]) + (matA[8,3] * mpcX[7,3]) + (matA[8,4] * mpcX[7,4]) + (matA[8,5] * mpcX[7,5]) + (matA[8,6] * mpcX[7,6]) + (matA[8,7] * mpcX[7,7]) + (matA[8,8] * mpcX[7,8])
                 + (matB[8,1] * mpcU[7,1]) + (matB[8,2] * mpcU[7,2]) + (matB[8,3] * mpcU[7,3]) + (matB[8,4] * mpcU[7,4]);

    (* Terminal Adjoint Co-State Boundary Condition: lambda[8] = P_term * (x[8] - x_ref) *)
    mpcLambda[8,1] := (matP_Term[1,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[1,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[1,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[1,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[1,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[1,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[1,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[1,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,2] := (matP_Term[2,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[2,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[2,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[2,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[2,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[2,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[2,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[2,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,3] := (matP_Term[3,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[3,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[3,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[3,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[3,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[3,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[3,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[3,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,4] := (matP_Term[4,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[4,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[4,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[4,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[4,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[4,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[4,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[4,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,5] := (matP_Term[5,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[5,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[5,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[5,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[5,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[5,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[5,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[5,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,6] := (matP_Term[6,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[6,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[6,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[6,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[6,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[6,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[6,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[6,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,7] := (matP_Term[7,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[7,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[7,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[7,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[7,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[7,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[7,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[7,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,8] := (matP_Term[8,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[8,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[8,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[8,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[8,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[8,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[8,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[8,8] * (mpcX[8,8] - vecX_ref[8]));

    (* Backward Adjoint Co-State Propagation k = 7 DOWNTO 0: lambda[k] = Q*(x[k]-x_ref) + A^T*lambda[k+1] *)
    (* Adjoint Step k = 7 *)
    mpcLambda[7,1] := (matQ[1,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[8,1]) + (matA[2,1] * mpcLambda[8,2]) + (matA[3,1] * mpcLambda[8,3]) + (matA[4,1] * mpcLambda[8,4]) + (matA[5,1] * mpcLambda[8,5]) + (matA[6,1] * mpcLambda[8,6]) + (matA[7,1] * mpcLambda[8,7]) + (matA[8,1] * mpcLambda[8,8]);
    mpcLambda[7,2] := (matQ[2,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[8,1]) + (matA[2,2] * mpcLambda[8,2]) + (matA[3,2] * mpcLambda[8,3]) + (matA[4,2] * mpcLambda[8,4]) + (matA[5,2] * mpcLambda[8,5]) + (matA[6,2] * mpcLambda[8,6]) + (matA[7,2] * mpcLambda[8,7]) + (matA[8,2] * mpcLambda[8,8]);
    mpcLambda[7,3] := (matQ[3,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[8,1]) + (matA[2,3] * mpcLambda[8,2]) + (matA[3,3] * mpcLambda[8,3]) + (matA[4,3] * mpcLambda[8,4]) + (matA[5,3] * mpcLambda[8,5]) + (matA[6,3] * mpcLambda[8,6]) + (matA[7,3] * mpcLambda[8,7]) + (matA[8,3] * mpcLambda[8,8]);
    mpcLambda[7,4] := (matQ[4,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[8,1]) + (matA[2,4] * mpcLambda[8,2]) + (matA[3,4] * mpcLambda[8,3]) + (matA[4,4] * mpcLambda[8,4]) + (matA[5,4] * mpcLambda[8,5]) + (matA[6,4] * mpcLambda[8,6]) + (matA[7,4] * mpcLambda[8,7]) + (matA[8,4] * mpcLambda[8,8]);
    mpcLambda[7,5] := (matQ[5,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[8,1]) + (matA[2,5] * mpcLambda[8,2]) + (matA[3,5] * mpcLambda[8,3]) + (matA[4,5] * mpcLambda[8,4]) + (matA[5,5] * mpcLambda[8,5]) + (matA[6,5] * mpcLambda[8,6]) + (matA[7,5] * mpcLambda[8,7]) + (matA[8,5] * mpcLambda[8,8]);
    mpcLambda[7,6] := (matQ[6,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[8,1]) + (matA[2,6] * mpcLambda[8,2]) + (matA[3,6] * mpcLambda[8,3]) + (matA[4,6] * mpcLambda[8,4]) + (matA[5,6] * mpcLambda[8,5]) + (matA[6,6] * mpcLambda[8,6]) + (matA[7,6] * mpcLambda[8,7]) + (matA[8,6] * mpcLambda[8,8]);
    mpcLambda[7,7] := (matQ[7,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[8,1]) + (matA[2,7] * mpcLambda[8,2]) + (matA[3,7] * mpcLambda[8,3]) + (matA[4,7] * mpcLambda[8,4]) + (matA[5,7] * mpcLambda[8,5]) + (matA[6,7] * mpcLambda[8,6]) + (matA[7,7] * mpcLambda[8,7]) + (matA[8,7] * mpcLambda[8,8]);
    mpcLambda[7,8] := (matQ[8,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[8,1]) + (matA[2,8] * mpcLambda[8,2]) + (matA[3,8] * mpcLambda[8,3]) + (matA[4,8] * mpcLambda[8,4]) + (matA[5,8] * mpcLambda[8,5]) + (matA[6,8] * mpcLambda[8,6]) + (matA[7,8] * mpcLambda[8,7]) + (matA[8,8] * mpcLambda[8,8]);
    (* Adjoint Step k = 6 *)
    mpcLambda[6,1] := (matQ[1,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[7,1]) + (matA[2,1] * mpcLambda[7,2]) + (matA[3,1] * mpcLambda[7,3]) + (matA[4,1] * mpcLambda[7,4]) + (matA[5,1] * mpcLambda[7,5]) + (matA[6,1] * mpcLambda[7,6]) + (matA[7,1] * mpcLambda[7,7]) + (matA[8,1] * mpcLambda[7,8]);
    mpcLambda[6,2] := (matQ[2,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[7,1]) + (matA[2,2] * mpcLambda[7,2]) + (matA[3,2] * mpcLambda[7,3]) + (matA[4,2] * mpcLambda[7,4]) + (matA[5,2] * mpcLambda[7,5]) + (matA[6,2] * mpcLambda[7,6]) + (matA[7,2] * mpcLambda[7,7]) + (matA[8,2] * mpcLambda[7,8]);
    mpcLambda[6,3] := (matQ[3,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[7,1]) + (matA[2,3] * mpcLambda[7,2]) + (matA[3,3] * mpcLambda[7,3]) + (matA[4,3] * mpcLambda[7,4]) + (matA[5,3] * mpcLambda[7,5]) + (matA[6,3] * mpcLambda[7,6]) + (matA[7,3] * mpcLambda[7,7]) + (matA[8,3] * mpcLambda[7,8]);
    mpcLambda[6,4] := (matQ[4,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[7,1]) + (matA[2,4] * mpcLambda[7,2]) + (matA[3,4] * mpcLambda[7,3]) + (matA[4,4] * mpcLambda[7,4]) + (matA[5,4] * mpcLambda[7,5]) + (matA[6,4] * mpcLambda[7,6]) + (matA[7,4] * mpcLambda[7,7]) + (matA[8,4] * mpcLambda[7,8]);
    mpcLambda[6,5] := (matQ[5,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[7,1]) + (matA[2,5] * mpcLambda[7,2]) + (matA[3,5] * mpcLambda[7,3]) + (matA[4,5] * mpcLambda[7,4]) + (matA[5,5] * mpcLambda[7,5]) + (matA[6,5] * mpcLambda[7,6]) + (matA[7,5] * mpcLambda[7,7]) + (matA[8,5] * mpcLambda[7,8]);
    mpcLambda[6,6] := (matQ[6,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[7,1]) + (matA[2,6] * mpcLambda[7,2]) + (matA[3,6] * mpcLambda[7,3]) + (matA[4,6] * mpcLambda[7,4]) + (matA[5,6] * mpcLambda[7,5]) + (matA[6,6] * mpcLambda[7,6]) + (matA[7,6] * mpcLambda[7,7]) + (matA[8,6] * mpcLambda[7,8]);
    mpcLambda[6,7] := (matQ[7,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[7,1]) + (matA[2,7] * mpcLambda[7,2]) + (matA[3,7] * mpcLambda[7,3]) + (matA[4,7] * mpcLambda[7,4]) + (matA[5,7] * mpcLambda[7,5]) + (matA[6,7] * mpcLambda[7,6]) + (matA[7,7] * mpcLambda[7,7]) + (matA[8,7] * mpcLambda[7,8]);
    mpcLambda[6,8] := (matQ[8,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[7,1]) + (matA[2,8] * mpcLambda[7,2]) + (matA[3,8] * mpcLambda[7,3]) + (matA[4,8] * mpcLambda[7,4]) + (matA[5,8] * mpcLambda[7,5]) + (matA[6,8] * mpcLambda[7,6]) + (matA[7,8] * mpcLambda[7,7]) + (matA[8,8] * mpcLambda[7,8]);
    (* Adjoint Step k = 5 *)
    mpcLambda[5,1] := (matQ[1,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[6,1]) + (matA[2,1] * mpcLambda[6,2]) + (matA[3,1] * mpcLambda[6,3]) + (matA[4,1] * mpcLambda[6,4]) + (matA[5,1] * mpcLambda[6,5]) + (matA[6,1] * mpcLambda[6,6]) + (matA[7,1] * mpcLambda[6,7]) + (matA[8,1] * mpcLambda[6,8]);
    mpcLambda[5,2] := (matQ[2,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[6,1]) + (matA[2,2] * mpcLambda[6,2]) + (matA[3,2] * mpcLambda[6,3]) + (matA[4,2] * mpcLambda[6,4]) + (matA[5,2] * mpcLambda[6,5]) + (matA[6,2] * mpcLambda[6,6]) + (matA[7,2] * mpcLambda[6,7]) + (matA[8,2] * mpcLambda[6,8]);
    mpcLambda[5,3] := (matQ[3,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[6,1]) + (matA[2,3] * mpcLambda[6,2]) + (matA[3,3] * mpcLambda[6,3]) + (matA[4,3] * mpcLambda[6,4]) + (matA[5,3] * mpcLambda[6,5]) + (matA[6,3] * mpcLambda[6,6]) + (matA[7,3] * mpcLambda[6,7]) + (matA[8,3] * mpcLambda[6,8]);
    mpcLambda[5,4] := (matQ[4,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[6,1]) + (matA[2,4] * mpcLambda[6,2]) + (matA[3,4] * mpcLambda[6,3]) + (matA[4,4] * mpcLambda[6,4]) + (matA[5,4] * mpcLambda[6,5]) + (matA[6,4] * mpcLambda[6,6]) + (matA[7,4] * mpcLambda[6,7]) + (matA[8,4] * mpcLambda[6,8]);
    mpcLambda[5,5] := (matQ[5,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[6,1]) + (matA[2,5] * mpcLambda[6,2]) + (matA[3,5] * mpcLambda[6,3]) + (matA[4,5] * mpcLambda[6,4]) + (matA[5,5] * mpcLambda[6,5]) + (matA[6,5] * mpcLambda[6,6]) + (matA[7,5] * mpcLambda[6,7]) + (matA[8,5] * mpcLambda[6,8]);
    mpcLambda[5,6] := (matQ[6,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[6,1]) + (matA[2,6] * mpcLambda[6,2]) + (matA[3,6] * mpcLambda[6,3]) + (matA[4,6] * mpcLambda[6,4]) + (matA[5,6] * mpcLambda[6,5]) + (matA[6,6] * mpcLambda[6,6]) + (matA[7,6] * mpcLambda[6,7]) + (matA[8,6] * mpcLambda[6,8]);
    mpcLambda[5,7] := (matQ[7,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[6,1]) + (matA[2,7] * mpcLambda[6,2]) + (matA[3,7] * mpcLambda[6,3]) + (matA[4,7] * mpcLambda[6,4]) + (matA[5,7] * mpcLambda[6,5]) + (matA[6,7] * mpcLambda[6,6]) + (matA[7,7] * mpcLambda[6,7]) + (matA[8,7] * mpcLambda[6,8]);
    mpcLambda[5,8] := (matQ[8,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[6,1]) + (matA[2,8] * mpcLambda[6,2]) + (matA[3,8] * mpcLambda[6,3]) + (matA[4,8] * mpcLambda[6,4]) + (matA[5,8] * mpcLambda[6,5]) + (matA[6,8] * mpcLambda[6,6]) + (matA[7,8] * mpcLambda[6,7]) + (matA[8,8] * mpcLambda[6,8]);
    (* Adjoint Step k = 4 *)
    mpcLambda[4,1] := (matQ[1,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[5,1]) + (matA[2,1] * mpcLambda[5,2]) + (matA[3,1] * mpcLambda[5,3]) + (matA[4,1] * mpcLambda[5,4]) + (matA[5,1] * mpcLambda[5,5]) + (matA[6,1] * mpcLambda[5,6]) + (matA[7,1] * mpcLambda[5,7]) + (matA[8,1] * mpcLambda[5,8]);
    mpcLambda[4,2] := (matQ[2,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[5,1]) + (matA[2,2] * mpcLambda[5,2]) + (matA[3,2] * mpcLambda[5,3]) + (matA[4,2] * mpcLambda[5,4]) + (matA[5,2] * mpcLambda[5,5]) + (matA[6,2] * mpcLambda[5,6]) + (matA[7,2] * mpcLambda[5,7]) + (matA[8,2] * mpcLambda[5,8]);
    mpcLambda[4,3] := (matQ[3,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[5,1]) + (matA[2,3] * mpcLambda[5,2]) + (matA[3,3] * mpcLambda[5,3]) + (matA[4,3] * mpcLambda[5,4]) + (matA[5,3] * mpcLambda[5,5]) + (matA[6,3] * mpcLambda[5,6]) + (matA[7,3] * mpcLambda[5,7]) + (matA[8,3] * mpcLambda[5,8]);
    mpcLambda[4,4] := (matQ[4,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[5,1]) + (matA[2,4] * mpcLambda[5,2]) + (matA[3,4] * mpcLambda[5,3]) + (matA[4,4] * mpcLambda[5,4]) + (matA[5,4] * mpcLambda[5,5]) + (matA[6,4] * mpcLambda[5,6]) + (matA[7,4] * mpcLambda[5,7]) + (matA[8,4] * mpcLambda[5,8]);
    mpcLambda[4,5] := (matQ[5,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[5,1]) + (matA[2,5] * mpcLambda[5,2]) + (matA[3,5] * mpcLambda[5,3]) + (matA[4,5] * mpcLambda[5,4]) + (matA[5,5] * mpcLambda[5,5]) + (matA[6,5] * mpcLambda[5,6]) + (matA[7,5] * mpcLambda[5,7]) + (matA[8,5] * mpcLambda[5,8]);
    mpcLambda[4,6] := (matQ[6,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[5,1]) + (matA[2,6] * mpcLambda[5,2]) + (matA[3,6] * mpcLambda[5,3]) + (matA[4,6] * mpcLambda[5,4]) + (matA[5,6] * mpcLambda[5,5]) + (matA[6,6] * mpcLambda[5,6]) + (matA[7,6] * mpcLambda[5,7]) + (matA[8,6] * mpcLambda[5,8]);
    mpcLambda[4,7] := (matQ[7,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[5,1]) + (matA[2,7] * mpcLambda[5,2]) + (matA[3,7] * mpcLambda[5,3]) + (matA[4,7] * mpcLambda[5,4]) + (matA[5,7] * mpcLambda[5,5]) + (matA[6,7] * mpcLambda[5,6]) + (matA[7,7] * mpcLambda[5,7]) + (matA[8,7] * mpcLambda[5,8]);
    mpcLambda[4,8] := (matQ[8,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[5,1]) + (matA[2,8] * mpcLambda[5,2]) + (matA[3,8] * mpcLambda[5,3]) + (matA[4,8] * mpcLambda[5,4]) + (matA[5,8] * mpcLambda[5,5]) + (matA[6,8] * mpcLambda[5,6]) + (matA[7,8] * mpcLambda[5,7]) + (matA[8,8] * mpcLambda[5,8]);
    (* Adjoint Step k = 3 *)
    mpcLambda[3,1] := (matQ[1,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[4,1]) + (matA[2,1] * mpcLambda[4,2]) + (matA[3,1] * mpcLambda[4,3]) + (matA[4,1] * mpcLambda[4,4]) + (matA[5,1] * mpcLambda[4,5]) + (matA[6,1] * mpcLambda[4,6]) + (matA[7,1] * mpcLambda[4,7]) + (matA[8,1] * mpcLambda[4,8]);
    mpcLambda[3,2] := (matQ[2,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[4,1]) + (matA[2,2] * mpcLambda[4,2]) + (matA[3,2] * mpcLambda[4,3]) + (matA[4,2] * mpcLambda[4,4]) + (matA[5,2] * mpcLambda[4,5]) + (matA[6,2] * mpcLambda[4,6]) + (matA[7,2] * mpcLambda[4,7]) + (matA[8,2] * mpcLambda[4,8]);
    mpcLambda[3,3] := (matQ[3,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[4,1]) + (matA[2,3] * mpcLambda[4,2]) + (matA[3,3] * mpcLambda[4,3]) + (matA[4,3] * mpcLambda[4,4]) + (matA[5,3] * mpcLambda[4,5]) + (matA[6,3] * mpcLambda[4,6]) + (matA[7,3] * mpcLambda[4,7]) + (matA[8,3] * mpcLambda[4,8]);
    mpcLambda[3,4] := (matQ[4,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[4,1]) + (matA[2,4] * mpcLambda[4,2]) + (matA[3,4] * mpcLambda[4,3]) + (matA[4,4] * mpcLambda[4,4]) + (matA[5,4] * mpcLambda[4,5]) + (matA[6,4] * mpcLambda[4,6]) + (matA[7,4] * mpcLambda[4,7]) + (matA[8,4] * mpcLambda[4,8]);
    mpcLambda[3,5] := (matQ[5,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[4,1]) + (matA[2,5] * mpcLambda[4,2]) + (matA[3,5] * mpcLambda[4,3]) + (matA[4,5] * mpcLambda[4,4]) + (matA[5,5] * mpcLambda[4,5]) + (matA[6,5] * mpcLambda[4,6]) + (matA[7,5] * mpcLambda[4,7]) + (matA[8,5] * mpcLambda[4,8]);
    mpcLambda[3,6] := (matQ[6,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[4,1]) + (matA[2,6] * mpcLambda[4,2]) + (matA[3,6] * mpcLambda[4,3]) + (matA[4,6] * mpcLambda[4,4]) + (matA[5,6] * mpcLambda[4,5]) + (matA[6,6] * mpcLambda[4,6]) + (matA[7,6] * mpcLambda[4,7]) + (matA[8,6] * mpcLambda[4,8]);
    mpcLambda[3,7] := (matQ[7,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[4,1]) + (matA[2,7] * mpcLambda[4,2]) + (matA[3,7] * mpcLambda[4,3]) + (matA[4,7] * mpcLambda[4,4]) + (matA[5,7] * mpcLambda[4,5]) + (matA[6,7] * mpcLambda[4,6]) + (matA[7,7] * mpcLambda[4,7]) + (matA[8,7] * mpcLambda[4,8]);
    mpcLambda[3,8] := (matQ[8,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[4,1]) + (matA[2,8] * mpcLambda[4,2]) + (matA[3,8] * mpcLambda[4,3]) + (matA[4,8] * mpcLambda[4,4]) + (matA[5,8] * mpcLambda[4,5]) + (matA[6,8] * mpcLambda[4,6]) + (matA[7,8] * mpcLambda[4,7]) + (matA[8,8] * mpcLambda[4,8]);
    (* Adjoint Step k = 2 *)
    mpcLambda[2,1] := (matQ[1,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[3,1]) + (matA[2,1] * mpcLambda[3,2]) + (matA[3,1] * mpcLambda[3,3]) + (matA[4,1] * mpcLambda[3,4]) + (matA[5,1] * mpcLambda[3,5]) + (matA[6,1] * mpcLambda[3,6]) + (matA[7,1] * mpcLambda[3,7]) + (matA[8,1] * mpcLambda[3,8]);
    mpcLambda[2,2] := (matQ[2,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[3,1]) + (matA[2,2] * mpcLambda[3,2]) + (matA[3,2] * mpcLambda[3,3]) + (matA[4,2] * mpcLambda[3,4]) + (matA[5,2] * mpcLambda[3,5]) + (matA[6,2] * mpcLambda[3,6]) + (matA[7,2] * mpcLambda[3,7]) + (matA[8,2] * mpcLambda[3,8]);
    mpcLambda[2,3] := (matQ[3,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[3,1]) + (matA[2,3] * mpcLambda[3,2]) + (matA[3,3] * mpcLambda[3,3]) + (matA[4,3] * mpcLambda[3,4]) + (matA[5,3] * mpcLambda[3,5]) + (matA[6,3] * mpcLambda[3,6]) + (matA[7,3] * mpcLambda[3,7]) + (matA[8,3] * mpcLambda[3,8]);
    mpcLambda[2,4] := (matQ[4,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[3,1]) + (matA[2,4] * mpcLambda[3,2]) + (matA[3,4] * mpcLambda[3,3]) + (matA[4,4] * mpcLambda[3,4]) + (matA[5,4] * mpcLambda[3,5]) + (matA[6,4] * mpcLambda[3,6]) + (matA[7,4] * mpcLambda[3,7]) + (matA[8,4] * mpcLambda[3,8]);
    mpcLambda[2,5] := (matQ[5,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[3,1]) + (matA[2,5] * mpcLambda[3,2]) + (matA[3,5] * mpcLambda[3,3]) + (matA[4,5] * mpcLambda[3,4]) + (matA[5,5] * mpcLambda[3,5]) + (matA[6,5] * mpcLambda[3,6]) + (matA[7,5] * mpcLambda[3,7]) + (matA[8,5] * mpcLambda[3,8]);
    mpcLambda[2,6] := (matQ[6,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[3,1]) + (matA[2,6] * mpcLambda[3,2]) + (matA[3,6] * mpcLambda[3,3]) + (matA[4,6] * mpcLambda[3,4]) + (matA[5,6] * mpcLambda[3,5]) + (matA[6,6] * mpcLambda[3,6]) + (matA[7,6] * mpcLambda[3,7]) + (matA[8,6] * mpcLambda[3,8]);
    mpcLambda[2,7] := (matQ[7,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[3,1]) + (matA[2,7] * mpcLambda[3,2]) + (matA[3,7] * mpcLambda[3,3]) + (matA[4,7] * mpcLambda[3,4]) + (matA[5,7] * mpcLambda[3,5]) + (matA[6,7] * mpcLambda[3,6]) + (matA[7,7] * mpcLambda[3,7]) + (matA[8,7] * mpcLambda[3,8]);
    mpcLambda[2,8] := (matQ[8,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[3,1]) + (matA[2,8] * mpcLambda[3,2]) + (matA[3,8] * mpcLambda[3,3]) + (matA[4,8] * mpcLambda[3,4]) + (matA[5,8] * mpcLambda[3,5]) + (matA[6,8] * mpcLambda[3,6]) + (matA[7,8] * mpcLambda[3,7]) + (matA[8,8] * mpcLambda[3,8]);
    (* Adjoint Step k = 1 *)
    mpcLambda[1,1] := (matQ[1,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[2,1]) + (matA[2,1] * mpcLambda[2,2]) + (matA[3,1] * mpcLambda[2,3]) + (matA[4,1] * mpcLambda[2,4]) + (matA[5,1] * mpcLambda[2,5]) + (matA[6,1] * mpcLambda[2,6]) + (matA[7,1] * mpcLambda[2,7]) + (matA[8,1] * mpcLambda[2,8]);
    mpcLambda[1,2] := (matQ[2,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[2,1]) + (matA[2,2] * mpcLambda[2,2]) + (matA[3,2] * mpcLambda[2,3]) + (matA[4,2] * mpcLambda[2,4]) + (matA[5,2] * mpcLambda[2,5]) + (matA[6,2] * mpcLambda[2,6]) + (matA[7,2] * mpcLambda[2,7]) + (matA[8,2] * mpcLambda[2,8]);
    mpcLambda[1,3] := (matQ[3,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[2,1]) + (matA[2,3] * mpcLambda[2,2]) + (matA[3,3] * mpcLambda[2,3]) + (matA[4,3] * mpcLambda[2,4]) + (matA[5,3] * mpcLambda[2,5]) + (matA[6,3] * mpcLambda[2,6]) + (matA[7,3] * mpcLambda[2,7]) + (matA[8,3] * mpcLambda[2,8]);
    mpcLambda[1,4] := (matQ[4,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[2,1]) + (matA[2,4] * mpcLambda[2,2]) + (matA[3,4] * mpcLambda[2,3]) + (matA[4,4] * mpcLambda[2,4]) + (matA[5,4] * mpcLambda[2,5]) + (matA[6,4] * mpcLambda[2,6]) + (matA[7,4] * mpcLambda[2,7]) + (matA[8,4] * mpcLambda[2,8]);
    mpcLambda[1,5] := (matQ[5,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[2,1]) + (matA[2,5] * mpcLambda[2,2]) + (matA[3,5] * mpcLambda[2,3]) + (matA[4,5] * mpcLambda[2,4]) + (matA[5,5] * mpcLambda[2,5]) + (matA[6,5] * mpcLambda[2,6]) + (matA[7,5] * mpcLambda[2,7]) + (matA[8,5] * mpcLambda[2,8]);
    mpcLambda[1,6] := (matQ[6,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[2,1]) + (matA[2,6] * mpcLambda[2,2]) + (matA[3,6] * mpcLambda[2,3]) + (matA[4,6] * mpcLambda[2,4]) + (matA[5,6] * mpcLambda[2,5]) + (matA[6,6] * mpcLambda[2,6]) + (matA[7,6] * mpcLambda[2,7]) + (matA[8,6] * mpcLambda[2,8]);
    mpcLambda[1,7] := (matQ[7,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[2,1]) + (matA[2,7] * mpcLambda[2,2]) + (matA[3,7] * mpcLambda[2,3]) + (matA[4,7] * mpcLambda[2,4]) + (matA[5,7] * mpcLambda[2,5]) + (matA[6,7] * mpcLambda[2,6]) + (matA[7,7] * mpcLambda[2,7]) + (matA[8,7] * mpcLambda[2,8]);
    mpcLambda[1,8] := (matQ[8,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[2,1]) + (matA[2,8] * mpcLambda[2,2]) + (matA[3,8] * mpcLambda[2,3]) + (matA[4,8] * mpcLambda[2,4]) + (matA[5,8] * mpcLambda[2,5]) + (matA[6,8] * mpcLambda[2,6]) + (matA[7,8] * mpcLambda[2,7]) + (matA[8,8] * mpcLambda[2,8]);
    (* Adjoint Step k = 0 *)
    mpcLambda[0,1] := (matQ[1,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[1,1]) + (matA[2,1] * mpcLambda[1,2]) + (matA[3,1] * mpcLambda[1,3]) + (matA[4,1] * mpcLambda[1,4]) + (matA[5,1] * mpcLambda[1,5]) + (matA[6,1] * mpcLambda[1,6]) + (matA[7,1] * mpcLambda[1,7]) + (matA[8,1] * mpcLambda[1,8]);
    mpcLambda[0,2] := (matQ[2,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[1,1]) + (matA[2,2] * mpcLambda[1,2]) + (matA[3,2] * mpcLambda[1,3]) + (matA[4,2] * mpcLambda[1,4]) + (matA[5,2] * mpcLambda[1,5]) + (matA[6,2] * mpcLambda[1,6]) + (matA[7,2] * mpcLambda[1,7]) + (matA[8,2] * mpcLambda[1,8]);
    mpcLambda[0,3] := (matQ[3,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[1,1]) + (matA[2,3] * mpcLambda[1,2]) + (matA[3,3] * mpcLambda[1,3]) + (matA[4,3] * mpcLambda[1,4]) + (matA[5,3] * mpcLambda[1,5]) + (matA[6,3] * mpcLambda[1,6]) + (matA[7,3] * mpcLambda[1,7]) + (matA[8,3] * mpcLambda[1,8]);
    mpcLambda[0,4] := (matQ[4,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[1,1]) + (matA[2,4] * mpcLambda[1,2]) + (matA[3,4] * mpcLambda[1,3]) + (matA[4,4] * mpcLambda[1,4]) + (matA[5,4] * mpcLambda[1,5]) + (matA[6,4] * mpcLambda[1,6]) + (matA[7,4] * mpcLambda[1,7]) + (matA[8,4] * mpcLambda[1,8]);
    mpcLambda[0,5] := (matQ[5,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[1,1]) + (matA[2,5] * mpcLambda[1,2]) + (matA[3,5] * mpcLambda[1,3]) + (matA[4,5] * mpcLambda[1,4]) + (matA[5,5] * mpcLambda[1,5]) + (matA[6,5] * mpcLambda[1,6]) + (matA[7,5] * mpcLambda[1,7]) + (matA[8,5] * mpcLambda[1,8]);
    mpcLambda[0,6] := (matQ[6,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[1,1]) + (matA[2,6] * mpcLambda[1,2]) + (matA[3,6] * mpcLambda[1,3]) + (matA[4,6] * mpcLambda[1,4]) + (matA[5,6] * mpcLambda[1,5]) + (matA[6,6] * mpcLambda[1,6]) + (matA[7,6] * mpcLambda[1,7]) + (matA[8,6] * mpcLambda[1,8]);
    mpcLambda[0,7] := (matQ[7,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[1,1]) + (matA[2,7] * mpcLambda[1,2]) + (matA[3,7] * mpcLambda[1,3]) + (matA[4,7] * mpcLambda[1,4]) + (matA[5,7] * mpcLambda[1,5]) + (matA[6,7] * mpcLambda[1,6]) + (matA[7,7] * mpcLambda[1,7]) + (matA[8,7] * mpcLambda[1,8]);
    mpcLambda[0,8] := (matQ[8,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[1,1]) + (matA[2,8] * mpcLambda[1,2]) + (matA[3,8] * mpcLambda[1,3]) + (matA[4,8] * mpcLambda[1,4]) + (matA[5,8] * mpcLambda[1,5]) + (matA[6,8] * mpcLambda[1,6]) + (matA[7,8] * mpcLambda[1,7]) + (matA[8,8] * mpcLambda[1,8]);

    (* Control Gradient Evaluation & Projected Gradient Step k = 0..7: gradU = R*u + B^T*lambda[k+1] *)
    (* Gradient & Box Projection at Horizon Step k = 0 *)
    mpcGradU[0,1] := (matR[1,1] * mpcU[0,1]) + (matR[1,2] * mpcU[0,2]) + (matR[1,3] * mpcU[0,3]) + (matR[1,4] * mpcU[0,4])
                     + (matB[1,1] * mpcLambda[1,1]) + (matB[2,1] * mpcLambda[1,2]) + (matB[3,1] * mpcLambda[1,3]) + (matB[4,1] * mpcLambda[1,4]) + (matB[5,1] * mpcLambda[1,5]) + (matB[6,1] * mpcLambda[1,6]) + (matB[7,1] * mpcLambda[1,7]) + (matB[8,1] * mpcLambda[1,8]);
    mpcU[0,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[0,1] - (rMPC_PGD_Alpha * mpcGradU[0,1])));
    mpcGradU[0,2] := (matR[2,1] * mpcU[0,1]) + (matR[2,2] * mpcU[0,2]) + (matR[2,3] * mpcU[0,3]) + (matR[2,4] * mpcU[0,4])
                     + (matB[1,2] * mpcLambda[1,1]) + (matB[2,2] * mpcLambda[1,2]) + (matB[3,2] * mpcLambda[1,3]) + (matB[4,2] * mpcLambda[1,4]) + (matB[5,2] * mpcLambda[1,5]) + (matB[6,2] * mpcLambda[1,6]) + (matB[7,2] * mpcLambda[1,7]) + (matB[8,2] * mpcLambda[1,8]);
    mpcU[0,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[0,2] - (rMPC_PGD_Alpha * mpcGradU[0,2])));
    mpcGradU[0,3] := (matR[3,1] * mpcU[0,1]) + (matR[3,2] * mpcU[0,2]) + (matR[3,3] * mpcU[0,3]) + (matR[3,4] * mpcU[0,4])
                     + (matB[1,3] * mpcLambda[1,1]) + (matB[2,3] * mpcLambda[1,2]) + (matB[3,3] * mpcLambda[1,3]) + (matB[4,3] * mpcLambda[1,4]) + (matB[5,3] * mpcLambda[1,5]) + (matB[6,3] * mpcLambda[1,6]) + (matB[7,3] * mpcLambda[1,7]) + (matB[8,3] * mpcLambda[1,8]);
    mpcU[0,3] := MAX(0.0, MIN(2500.0, mpcU[0,3] - (rMPC_PGD_Alpha * mpcGradU[0,3])));
    mpcGradU[0,4] := (matR[4,1] * mpcU[0,1]) + (matR[4,2] * mpcU[0,2]) + (matR[4,3] * mpcU[0,3]) + (matR[4,4] * mpcU[0,4])
                     + (matB[1,4] * mpcLambda[1,1]) + (matB[2,4] * mpcLambda[1,2]) + (matB[3,4] * mpcLambda[1,3]) + (matB[4,4] * mpcLambda[1,4]) + (matB[5,4] * mpcLambda[1,5]) + (matB[6,4] * mpcLambda[1,6]) + (matB[7,4] * mpcLambda[1,7]) + (matB[8,4] * mpcLambda[1,8]);
    mpcU[0,4] := MAX(0.0, MIN(100.0, mpcU[0,4] - (rMPC_PGD_Alpha * mpcGradU[0,4])));
    (* Gradient & Box Projection at Horizon Step k = 1 *)
    mpcGradU[1,1] := (matR[1,1] * mpcU[1,1]) + (matR[1,2] * mpcU[1,2]) + (matR[1,3] * mpcU[1,3]) + (matR[1,4] * mpcU[1,4])
                     + (matB[1,1] * mpcLambda[2,1]) + (matB[2,1] * mpcLambda[2,2]) + (matB[3,1] * mpcLambda[2,3]) + (matB[4,1] * mpcLambda[2,4]) + (matB[5,1] * mpcLambda[2,5]) + (matB[6,1] * mpcLambda[2,6]) + (matB[7,1] * mpcLambda[2,7]) + (matB[8,1] * mpcLambda[2,8]);
    mpcU[1,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[1,1] - (rMPC_PGD_Alpha * mpcGradU[1,1])));
    mpcGradU[1,2] := (matR[2,1] * mpcU[1,1]) + (matR[2,2] * mpcU[1,2]) + (matR[2,3] * mpcU[1,3]) + (matR[2,4] * mpcU[1,4])
                     + (matB[1,2] * mpcLambda[2,1]) + (matB[2,2] * mpcLambda[2,2]) + (matB[3,2] * mpcLambda[2,3]) + (matB[4,2] * mpcLambda[2,4]) + (matB[5,2] * mpcLambda[2,5]) + (matB[6,2] * mpcLambda[2,6]) + (matB[7,2] * mpcLambda[2,7]) + (matB[8,2] * mpcLambda[2,8]);
    mpcU[1,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[1,2] - (rMPC_PGD_Alpha * mpcGradU[1,2])));
    mpcGradU[1,3] := (matR[3,1] * mpcU[1,1]) + (matR[3,2] * mpcU[1,2]) + (matR[3,3] * mpcU[1,3]) + (matR[3,4] * mpcU[1,4])
                     + (matB[1,3] * mpcLambda[2,1]) + (matB[2,3] * mpcLambda[2,2]) + (matB[3,3] * mpcLambda[2,3]) + (matB[4,3] * mpcLambda[2,4]) + (matB[5,3] * mpcLambda[2,5]) + (matB[6,3] * mpcLambda[2,6]) + (matB[7,3] * mpcLambda[2,7]) + (matB[8,3] * mpcLambda[2,8]);
    mpcU[1,3] := MAX(0.0, MIN(2500.0, mpcU[1,3] - (rMPC_PGD_Alpha * mpcGradU[1,3])));
    mpcGradU[1,4] := (matR[4,1] * mpcU[1,1]) + (matR[4,2] * mpcU[1,2]) + (matR[4,3] * mpcU[1,3]) + (matR[4,4] * mpcU[1,4])
                     + (matB[1,4] * mpcLambda[2,1]) + (matB[2,4] * mpcLambda[2,2]) + (matB[3,4] * mpcLambda[2,3]) + (matB[4,4] * mpcLambda[2,4]) + (matB[5,4] * mpcLambda[2,5]) + (matB[6,4] * mpcLambda[2,6]) + (matB[7,4] * mpcLambda[2,7]) + (matB[8,4] * mpcLambda[2,8]);
    mpcU[1,4] := MAX(0.0, MIN(100.0, mpcU[1,4] - (rMPC_PGD_Alpha * mpcGradU[1,4])));
    (* Gradient & Box Projection at Horizon Step k = 2 *)
    mpcGradU[2,1] := (matR[1,1] * mpcU[2,1]) + (matR[1,2] * mpcU[2,2]) + (matR[1,3] * mpcU[2,3]) + (matR[1,4] * mpcU[2,4])
                     + (matB[1,1] * mpcLambda[3,1]) + (matB[2,1] * mpcLambda[3,2]) + (matB[3,1] * mpcLambda[3,3]) + (matB[4,1] * mpcLambda[3,4]) + (matB[5,1] * mpcLambda[3,5]) + (matB[6,1] * mpcLambda[3,6]) + (matB[7,1] * mpcLambda[3,7]) + (matB[8,1] * mpcLambda[3,8]);
    mpcU[2,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[2,1] - (rMPC_PGD_Alpha * mpcGradU[2,1])));
    mpcGradU[2,2] := (matR[2,1] * mpcU[2,1]) + (matR[2,2] * mpcU[2,2]) + (matR[2,3] * mpcU[2,3]) + (matR[2,4] * mpcU[2,4])
                     + (matB[1,2] * mpcLambda[3,1]) + (matB[2,2] * mpcLambda[3,2]) + (matB[3,2] * mpcLambda[3,3]) + (matB[4,2] * mpcLambda[3,4]) + (matB[5,2] * mpcLambda[3,5]) + (matB[6,2] * mpcLambda[3,6]) + (matB[7,2] * mpcLambda[3,7]) + (matB[8,2] * mpcLambda[3,8]);
    mpcU[2,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[2,2] - (rMPC_PGD_Alpha * mpcGradU[2,2])));
    mpcGradU[2,3] := (matR[3,1] * mpcU[2,1]) + (matR[3,2] * mpcU[2,2]) + (matR[3,3] * mpcU[2,3]) + (matR[3,4] * mpcU[2,4])
                     + (matB[1,3] * mpcLambda[3,1]) + (matB[2,3] * mpcLambda[3,2]) + (matB[3,3] * mpcLambda[3,3]) + (matB[4,3] * mpcLambda[3,4]) + (matB[5,3] * mpcLambda[3,5]) + (matB[6,3] * mpcLambda[3,6]) + (matB[7,3] * mpcLambda[3,7]) + (matB[8,3] * mpcLambda[3,8]);
    mpcU[2,3] := MAX(0.0, MIN(2500.0, mpcU[2,3] - (rMPC_PGD_Alpha * mpcGradU[2,3])));
    mpcGradU[2,4] := (matR[4,1] * mpcU[2,1]) + (matR[4,2] * mpcU[2,2]) + (matR[4,3] * mpcU[2,3]) + (matR[4,4] * mpcU[2,4])
                     + (matB[1,4] * mpcLambda[3,1]) + (matB[2,4] * mpcLambda[3,2]) + (matB[3,4] * mpcLambda[3,3]) + (matB[4,4] * mpcLambda[3,4]) + (matB[5,4] * mpcLambda[3,5]) + (matB[6,4] * mpcLambda[3,6]) + (matB[7,4] * mpcLambda[3,7]) + (matB[8,4] * mpcLambda[3,8]);
    mpcU[2,4] := MAX(0.0, MIN(100.0, mpcU[2,4] - (rMPC_PGD_Alpha * mpcGradU[2,4])));
    (* Gradient & Box Projection at Horizon Step k = 3 *)
    mpcGradU[3,1] := (matR[1,1] * mpcU[3,1]) + (matR[1,2] * mpcU[3,2]) + (matR[1,3] * mpcU[3,3]) + (matR[1,4] * mpcU[3,4])
                     + (matB[1,1] * mpcLambda[4,1]) + (matB[2,1] * mpcLambda[4,2]) + (matB[3,1] * mpcLambda[4,3]) + (matB[4,1] * mpcLambda[4,4]) + (matB[5,1] * mpcLambda[4,5]) + (matB[6,1] * mpcLambda[4,6]) + (matB[7,1] * mpcLambda[4,7]) + (matB[8,1] * mpcLambda[4,8]);
    mpcU[3,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[3,1] - (rMPC_PGD_Alpha * mpcGradU[3,1])));
    mpcGradU[3,2] := (matR[2,1] * mpcU[3,1]) + (matR[2,2] * mpcU[3,2]) + (matR[2,3] * mpcU[3,3]) + (matR[2,4] * mpcU[3,4])
                     + (matB[1,2] * mpcLambda[4,1]) + (matB[2,2] * mpcLambda[4,2]) + (matB[3,2] * mpcLambda[4,3]) + (matB[4,2] * mpcLambda[4,4]) + (matB[5,2] * mpcLambda[4,5]) + (matB[6,2] * mpcLambda[4,6]) + (matB[7,2] * mpcLambda[4,7]) + (matB[8,2] * mpcLambda[4,8]);
    mpcU[3,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[3,2] - (rMPC_PGD_Alpha * mpcGradU[3,2])));
    mpcGradU[3,3] := (matR[3,1] * mpcU[3,1]) + (matR[3,2] * mpcU[3,2]) + (matR[3,3] * mpcU[3,3]) + (matR[3,4] * mpcU[3,4])
                     + (matB[1,3] * mpcLambda[4,1]) + (matB[2,3] * mpcLambda[4,2]) + (matB[3,3] * mpcLambda[4,3]) + (matB[4,3] * mpcLambda[4,4]) + (matB[5,3] * mpcLambda[4,5]) + (matB[6,3] * mpcLambda[4,6]) + (matB[7,3] * mpcLambda[4,7]) + (matB[8,3] * mpcLambda[4,8]);
    mpcU[3,3] := MAX(0.0, MIN(2500.0, mpcU[3,3] - (rMPC_PGD_Alpha * mpcGradU[3,3])));
    mpcGradU[3,4] := (matR[4,1] * mpcU[3,1]) + (matR[4,2] * mpcU[3,2]) + (matR[4,3] * mpcU[3,3]) + (matR[4,4] * mpcU[3,4])
                     + (matB[1,4] * mpcLambda[4,1]) + (matB[2,4] * mpcLambda[4,2]) + (matB[3,4] * mpcLambda[4,3]) + (matB[4,4] * mpcLambda[4,4]) + (matB[5,4] * mpcLambda[4,5]) + (matB[6,4] * mpcLambda[4,6]) + (matB[7,4] * mpcLambda[4,7]) + (matB[8,4] * mpcLambda[4,8]);
    mpcU[3,4] := MAX(0.0, MIN(100.0, mpcU[3,4] - (rMPC_PGD_Alpha * mpcGradU[3,4])));
    (* Gradient & Box Projection at Horizon Step k = 4 *)
    mpcGradU[4,1] := (matR[1,1] * mpcU[4,1]) + (matR[1,2] * mpcU[4,2]) + (matR[1,3] * mpcU[4,3]) + (matR[1,4] * mpcU[4,4])
                     + (matB[1,1] * mpcLambda[5,1]) + (matB[2,1] * mpcLambda[5,2]) + (matB[3,1] * mpcLambda[5,3]) + (matB[4,1] * mpcLambda[5,4]) + (matB[5,1] * mpcLambda[5,5]) + (matB[6,1] * mpcLambda[5,6]) + (matB[7,1] * mpcLambda[5,7]) + (matB[8,1] * mpcLambda[5,8]);
    mpcU[4,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[4,1] - (rMPC_PGD_Alpha * mpcGradU[4,1])));
    mpcGradU[4,2] := (matR[2,1] * mpcU[4,1]) + (matR[2,2] * mpcU[4,2]) + (matR[2,3] * mpcU[4,3]) + (matR[2,4] * mpcU[4,4])
                     + (matB[1,2] * mpcLambda[5,1]) + (matB[2,2] * mpcLambda[5,2]) + (matB[3,2] * mpcLambda[5,3]) + (matB[4,2] * mpcLambda[5,4]) + (matB[5,2] * mpcLambda[5,5]) + (matB[6,2] * mpcLambda[5,6]) + (matB[7,2] * mpcLambda[5,7]) + (matB[8,2] * mpcLambda[5,8]);
    mpcU[4,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[4,2] - (rMPC_PGD_Alpha * mpcGradU[4,2])));
    mpcGradU[4,3] := (matR[3,1] * mpcU[4,1]) + (matR[3,2] * mpcU[4,2]) + (matR[3,3] * mpcU[4,3]) + (matR[3,4] * mpcU[4,4])
                     + (matB[1,3] * mpcLambda[5,1]) + (matB[2,3] * mpcLambda[5,2]) + (matB[3,3] * mpcLambda[5,3]) + (matB[4,3] * mpcLambda[5,4]) + (matB[5,3] * mpcLambda[5,5]) + (matB[6,3] * mpcLambda[5,6]) + (matB[7,3] * mpcLambda[5,7]) + (matB[8,3] * mpcLambda[5,8]);
    mpcU[4,3] := MAX(0.0, MIN(2500.0, mpcU[4,3] - (rMPC_PGD_Alpha * mpcGradU[4,3])));
    mpcGradU[4,4] := (matR[4,1] * mpcU[4,1]) + (matR[4,2] * mpcU[4,2]) + (matR[4,3] * mpcU[4,3]) + (matR[4,4] * mpcU[4,4])
                     + (matB[1,4] * mpcLambda[5,1]) + (matB[2,4] * mpcLambda[5,2]) + (matB[3,4] * mpcLambda[5,3]) + (matB[4,4] * mpcLambda[5,4]) + (matB[5,4] * mpcLambda[5,5]) + (matB[6,4] * mpcLambda[5,6]) + (matB[7,4] * mpcLambda[5,7]) + (matB[8,4] * mpcLambda[5,8]);
    mpcU[4,4] := MAX(0.0, MIN(100.0, mpcU[4,4] - (rMPC_PGD_Alpha * mpcGradU[4,4])));
    (* Gradient & Box Projection at Horizon Step k = 5 *)
    mpcGradU[5,1] := (matR[1,1] * mpcU[5,1]) + (matR[1,2] * mpcU[5,2]) + (matR[1,3] * mpcU[5,3]) + (matR[1,4] * mpcU[5,4])
                     + (matB[1,1] * mpcLambda[6,1]) + (matB[2,1] * mpcLambda[6,2]) + (matB[3,1] * mpcLambda[6,3]) + (matB[4,1] * mpcLambda[6,4]) + (matB[5,1] * mpcLambda[6,5]) + (matB[6,1] * mpcLambda[6,6]) + (matB[7,1] * mpcLambda[6,7]) + (matB[8,1] * mpcLambda[6,8]);
    mpcU[5,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[5,1] - (rMPC_PGD_Alpha * mpcGradU[5,1])));
    mpcGradU[5,2] := (matR[2,1] * mpcU[5,1]) + (matR[2,2] * mpcU[5,2]) + (matR[2,3] * mpcU[5,3]) + (matR[2,4] * mpcU[5,4])
                     + (matB[1,2] * mpcLambda[6,1]) + (matB[2,2] * mpcLambda[6,2]) + (matB[3,2] * mpcLambda[6,3]) + (matB[4,2] * mpcLambda[6,4]) + (matB[5,2] * mpcLambda[6,5]) + (matB[6,2] * mpcLambda[6,6]) + (matB[7,2] * mpcLambda[6,7]) + (matB[8,2] * mpcLambda[6,8]);
    mpcU[5,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[5,2] - (rMPC_PGD_Alpha * mpcGradU[5,2])));
    mpcGradU[5,3] := (matR[3,1] * mpcU[5,1]) + (matR[3,2] * mpcU[5,2]) + (matR[3,3] * mpcU[5,3]) + (matR[3,4] * mpcU[5,4])
                     + (matB[1,3] * mpcLambda[6,1]) + (matB[2,3] * mpcLambda[6,2]) + (matB[3,3] * mpcLambda[6,3]) + (matB[4,3] * mpcLambda[6,4]) + (matB[5,3] * mpcLambda[6,5]) + (matB[6,3] * mpcLambda[6,6]) + (matB[7,3] * mpcLambda[6,7]) + (matB[8,3] * mpcLambda[6,8]);
    mpcU[5,3] := MAX(0.0, MIN(2500.0, mpcU[5,3] - (rMPC_PGD_Alpha * mpcGradU[5,3])));
    mpcGradU[5,4] := (matR[4,1] * mpcU[5,1]) + (matR[4,2] * mpcU[5,2]) + (matR[4,3] * mpcU[5,3]) + (matR[4,4] * mpcU[5,4])
                     + (matB[1,4] * mpcLambda[6,1]) + (matB[2,4] * mpcLambda[6,2]) + (matB[3,4] * mpcLambda[6,3]) + (matB[4,4] * mpcLambda[6,4]) + (matB[5,4] * mpcLambda[6,5]) + (matB[6,4] * mpcLambda[6,6]) + (matB[7,4] * mpcLambda[6,7]) + (matB[8,4] * mpcLambda[6,8]);
    mpcU[5,4] := MAX(0.0, MIN(100.0, mpcU[5,4] - (rMPC_PGD_Alpha * mpcGradU[5,4])));
    (* Gradient & Box Projection at Horizon Step k = 6 *)
    mpcGradU[6,1] := (matR[1,1] * mpcU[6,1]) + (matR[1,2] * mpcU[6,2]) + (matR[1,3] * mpcU[6,3]) + (matR[1,4] * mpcU[6,4])
                     + (matB[1,1] * mpcLambda[7,1]) + (matB[2,1] * mpcLambda[7,2]) + (matB[3,1] * mpcLambda[7,3]) + (matB[4,1] * mpcLambda[7,4]) + (matB[5,1] * mpcLambda[7,5]) + (matB[6,1] * mpcLambda[7,6]) + (matB[7,1] * mpcLambda[7,7]) + (matB[8,1] * mpcLambda[7,8]);
    mpcU[6,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[6,1] - (rMPC_PGD_Alpha * mpcGradU[6,1])));
    mpcGradU[6,2] := (matR[2,1] * mpcU[6,1]) + (matR[2,2] * mpcU[6,2]) + (matR[2,3] * mpcU[6,3]) + (matR[2,4] * mpcU[6,4])
                     + (matB[1,2] * mpcLambda[7,1]) + (matB[2,2] * mpcLambda[7,2]) + (matB[3,2] * mpcLambda[7,3]) + (matB[4,2] * mpcLambda[7,4]) + (matB[5,2] * mpcLambda[7,5]) + (matB[6,2] * mpcLambda[7,6]) + (matB[7,2] * mpcLambda[7,7]) + (matB[8,2] * mpcLambda[7,8]);
    mpcU[6,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[6,2] - (rMPC_PGD_Alpha * mpcGradU[6,2])));
    mpcGradU[6,3] := (matR[3,1] * mpcU[6,1]) + (matR[3,2] * mpcU[6,2]) + (matR[3,3] * mpcU[6,3]) + (matR[3,4] * mpcU[6,4])
                     + (matB[1,3] * mpcLambda[7,1]) + (matB[2,3] * mpcLambda[7,2]) + (matB[3,3] * mpcLambda[7,3]) + (matB[4,3] * mpcLambda[7,4]) + (matB[5,3] * mpcLambda[7,5]) + (matB[6,3] * mpcLambda[7,6]) + (matB[7,3] * mpcLambda[7,7]) + (matB[8,3] * mpcLambda[7,8]);
    mpcU[6,3] := MAX(0.0, MIN(2500.0, mpcU[6,3] - (rMPC_PGD_Alpha * mpcGradU[6,3])));
    mpcGradU[6,4] := (matR[4,1] * mpcU[6,1]) + (matR[4,2] * mpcU[6,2]) + (matR[4,3] * mpcU[6,3]) + (matR[4,4] * mpcU[6,4])
                     + (matB[1,4] * mpcLambda[7,1]) + (matB[2,4] * mpcLambda[7,2]) + (matB[3,4] * mpcLambda[7,3]) + (matB[4,4] * mpcLambda[7,4]) + (matB[5,4] * mpcLambda[7,5]) + (matB[6,4] * mpcLambda[7,6]) + (matB[7,4] * mpcLambda[7,7]) + (matB[8,4] * mpcLambda[7,8]);
    mpcU[6,4] := MAX(0.0, MIN(100.0, mpcU[6,4] - (rMPC_PGD_Alpha * mpcGradU[6,4])));
    (* Gradient & Box Projection at Horizon Step k = 7 *)
    mpcGradU[7,1] := (matR[1,1] * mpcU[7,1]) + (matR[1,2] * mpcU[7,2]) + (matR[1,3] * mpcU[7,3]) + (matR[1,4] * mpcU[7,4])
                     + (matB[1,1] * mpcLambda[8,1]) + (matB[2,1] * mpcLambda[8,2]) + (matB[3,1] * mpcLambda[8,3]) + (matB[4,1] * mpcLambda[8,4]) + (matB[5,1] * mpcLambda[8,5]) + (matB[6,1] * mpcLambda[8,6]) + (matB[7,1] * mpcLambda[8,7]) + (matB[8,1] * mpcLambda[8,8]);
    mpcU[7,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[7,1] - (rMPC_PGD_Alpha * mpcGradU[7,1])));
    mpcGradU[7,2] := (matR[2,1] * mpcU[7,1]) + (matR[2,2] * mpcU[7,2]) + (matR[2,3] * mpcU[7,3]) + (matR[2,4] * mpcU[7,4])
                     + (matB[1,2] * mpcLambda[8,1]) + (matB[2,2] * mpcLambda[8,2]) + (matB[3,2] * mpcLambda[8,3]) + (matB[4,2] * mpcLambda[8,4]) + (matB[5,2] * mpcLambda[8,5]) + (matB[6,2] * mpcLambda[8,6]) + (matB[7,2] * mpcLambda[8,7]) + (matB[8,2] * mpcLambda[8,8]);
    mpcU[7,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[7,2] - (rMPC_PGD_Alpha * mpcGradU[7,2])));
    mpcGradU[7,3] := (matR[3,1] * mpcU[7,1]) + (matR[3,2] * mpcU[7,2]) + (matR[3,3] * mpcU[7,3]) + (matR[3,4] * mpcU[7,4])
                     + (matB[1,3] * mpcLambda[8,1]) + (matB[2,3] * mpcLambda[8,2]) + (matB[3,3] * mpcLambda[8,3]) + (matB[4,3] * mpcLambda[8,4]) + (matB[5,3] * mpcLambda[8,5]) + (matB[6,3] * mpcLambda[8,6]) + (matB[7,3] * mpcLambda[8,7]) + (matB[8,3] * mpcLambda[8,8]);
    mpcU[7,3] := MAX(0.0, MIN(2500.0, mpcU[7,3] - (rMPC_PGD_Alpha * mpcGradU[7,3])));
    mpcGradU[7,4] := (matR[4,1] * mpcU[7,1]) + (matR[4,2] * mpcU[7,2]) + (matR[4,3] * mpcU[7,3]) + (matR[4,4] * mpcU[7,4])
                     + (matB[1,4] * mpcLambda[8,1]) + (matB[2,4] * mpcLambda[8,2]) + (matB[3,4] * mpcLambda[8,3]) + (matB[4,4] * mpcLambda[8,4]) + (matB[5,4] * mpcLambda[8,5]) + (matB[6,4] * mpcLambda[8,6]) + (matB[7,4] * mpcLambda[8,7]) + (matB[8,4] * mpcLambda[8,8]);
    mpcU[7,4] := MAX(0.0, MIN(100.0, mpcU[7,4] - (rMPC_PGD_Alpha * mpcGradU[7,4])));

    (* ============================================================================================== *)
    (* MPC PGD ITERATION 2 OF 2 (EXPLICIT UNROLLED N=8 HORIZON)                                      *)
    (* ============================================================================================== *)
    (* Forward State Trajectory Rollout k = 0..7 *)
    (* Forward Step k = 0 -> 1 *)
    mpcX[1,1] := (matA[1,1] * mpcX[0,1]) + (matA[1,2] * mpcX[0,2]) + (matA[1,3] * mpcX[0,3]) + (matA[1,4] * mpcX[0,4]) + (matA[1,5] * mpcX[0,5]) + (matA[1,6] * mpcX[0,6]) + (matA[1,7] * mpcX[0,7]) + (matA[1,8] * mpcX[0,8])
                 + (matB[1,1] * mpcU[0,1]) + (matB[1,2] * mpcU[0,2]) + (matB[1,3] * mpcU[0,3]) + (matB[1,4] * mpcU[0,4]);
    mpcX[1,2] := (matA[2,1] * mpcX[0,1]) + (matA[2,2] * mpcX[0,2]) + (matA[2,3] * mpcX[0,3]) + (matA[2,4] * mpcX[0,4]) + (matA[2,5] * mpcX[0,5]) + (matA[2,6] * mpcX[0,6]) + (matA[2,7] * mpcX[0,7]) + (matA[2,8] * mpcX[0,8])
                 + (matB[2,1] * mpcU[0,1]) + (matB[2,2] * mpcU[0,2]) + (matB[2,3] * mpcU[0,3]) + (matB[2,4] * mpcU[0,4]);
    mpcX[1,3] := (matA[3,1] * mpcX[0,1]) + (matA[3,2] * mpcX[0,2]) + (matA[3,3] * mpcX[0,3]) + (matA[3,4] * mpcX[0,4]) + (matA[3,5] * mpcX[0,5]) + (matA[3,6] * mpcX[0,6]) + (matA[3,7] * mpcX[0,7]) + (matA[3,8] * mpcX[0,8])
                 + (matB[3,1] * mpcU[0,1]) + (matB[3,2] * mpcU[0,2]) + (matB[3,3] * mpcU[0,3]) + (matB[3,4] * mpcU[0,4]);
    mpcX[1,4] := (matA[4,1] * mpcX[0,1]) + (matA[4,2] * mpcX[0,2]) + (matA[4,3] * mpcX[0,3]) + (matA[4,4] * mpcX[0,4]) + (matA[4,5] * mpcX[0,5]) + (matA[4,6] * mpcX[0,6]) + (matA[4,7] * mpcX[0,7]) + (matA[4,8] * mpcX[0,8])
                 + (matB[4,1] * mpcU[0,1]) + (matB[4,2] * mpcU[0,2]) + (matB[4,3] * mpcU[0,3]) + (matB[4,4] * mpcU[0,4]);
    mpcX[1,5] := (matA[5,1] * mpcX[0,1]) + (matA[5,2] * mpcX[0,2]) + (matA[5,3] * mpcX[0,3]) + (matA[5,4] * mpcX[0,4]) + (matA[5,5] * mpcX[0,5]) + (matA[5,6] * mpcX[0,6]) + (matA[5,7] * mpcX[0,7]) + (matA[5,8] * mpcX[0,8])
                 + (matB[5,1] * mpcU[0,1]) + (matB[5,2] * mpcU[0,2]) + (matB[5,3] * mpcU[0,3]) + (matB[5,4] * mpcU[0,4]);
    mpcX[1,6] := (matA[6,1] * mpcX[0,1]) + (matA[6,2] * mpcX[0,2]) + (matA[6,3] * mpcX[0,3]) + (matA[6,4] * mpcX[0,4]) + (matA[6,5] * mpcX[0,5]) + (matA[6,6] * mpcX[0,6]) + (matA[6,7] * mpcX[0,7]) + (matA[6,8] * mpcX[0,8])
                 + (matB[6,1] * mpcU[0,1]) + (matB[6,2] * mpcU[0,2]) + (matB[6,3] * mpcU[0,3]) + (matB[6,4] * mpcU[0,4]);
    mpcX[1,7] := (matA[7,1] * mpcX[0,1]) + (matA[7,2] * mpcX[0,2]) + (matA[7,3] * mpcX[0,3]) + (matA[7,4] * mpcX[0,4]) + (matA[7,5] * mpcX[0,5]) + (matA[7,6] * mpcX[0,6]) + (matA[7,7] * mpcX[0,7]) + (matA[7,8] * mpcX[0,8])
                 + (matB[7,1] * mpcU[0,1]) + (matB[7,2] * mpcU[0,2]) + (matB[7,3] * mpcU[0,3]) + (matB[7,4] * mpcU[0,4]);
    mpcX[1,8] := (matA[8,1] * mpcX[0,1]) + (matA[8,2] * mpcX[0,2]) + (matA[8,3] * mpcX[0,3]) + (matA[8,4] * mpcX[0,4]) + (matA[8,5] * mpcX[0,5]) + (matA[8,6] * mpcX[0,6]) + (matA[8,7] * mpcX[0,7]) + (matA[8,8] * mpcX[0,8])
                 + (matB[8,1] * mpcU[0,1]) + (matB[8,2] * mpcU[0,2]) + (matB[8,3] * mpcU[0,3]) + (matB[8,4] * mpcU[0,4]);
    (* Forward Step k = 1 -> 2 *)
    mpcX[2,1] := (matA[1,1] * mpcX[1,1]) + (matA[1,2] * mpcX[1,2]) + (matA[1,3] * mpcX[1,3]) + (matA[1,4] * mpcX[1,4]) + (matA[1,5] * mpcX[1,5]) + (matA[1,6] * mpcX[1,6]) + (matA[1,7] * mpcX[1,7]) + (matA[1,8] * mpcX[1,8])
                 + (matB[1,1] * mpcU[1,1]) + (matB[1,2] * mpcU[1,2]) + (matB[1,3] * mpcU[1,3]) + (matB[1,4] * mpcU[1,4]);
    mpcX[2,2] := (matA[2,1] * mpcX[1,1]) + (matA[2,2] * mpcX[1,2]) + (matA[2,3] * mpcX[1,3]) + (matA[2,4] * mpcX[1,4]) + (matA[2,5] * mpcX[1,5]) + (matA[2,6] * mpcX[1,6]) + (matA[2,7] * mpcX[1,7]) + (matA[2,8] * mpcX[1,8])
                 + (matB[2,1] * mpcU[1,1]) + (matB[2,2] * mpcU[1,2]) + (matB[2,3] * mpcU[1,3]) + (matB[2,4] * mpcU[1,4]);
    mpcX[2,3] := (matA[3,1] * mpcX[1,1]) + (matA[3,2] * mpcX[1,2]) + (matA[3,3] * mpcX[1,3]) + (matA[3,4] * mpcX[1,4]) + (matA[3,5] * mpcX[1,5]) + (matA[3,6] * mpcX[1,6]) + (matA[3,7] * mpcX[1,7]) + (matA[3,8] * mpcX[1,8])
                 + (matB[3,1] * mpcU[1,1]) + (matB[3,2] * mpcU[1,2]) + (matB[3,3] * mpcU[1,3]) + (matB[3,4] * mpcU[1,4]);
    mpcX[2,4] := (matA[4,1] * mpcX[1,1]) + (matA[4,2] * mpcX[1,2]) + (matA[4,3] * mpcX[1,3]) + (matA[4,4] * mpcX[1,4]) + (matA[4,5] * mpcX[1,5]) + (matA[4,6] * mpcX[1,6]) + (matA[4,7] * mpcX[1,7]) + (matA[4,8] * mpcX[1,8])
                 + (matB[4,1] * mpcU[1,1]) + (matB[4,2] * mpcU[1,2]) + (matB[4,3] * mpcU[1,3]) + (matB[4,4] * mpcU[1,4]);
    mpcX[2,5] := (matA[5,1] * mpcX[1,1]) + (matA[5,2] * mpcX[1,2]) + (matA[5,3] * mpcX[1,3]) + (matA[5,4] * mpcX[1,4]) + (matA[5,5] * mpcX[1,5]) + (matA[5,6] * mpcX[1,6]) + (matA[5,7] * mpcX[1,7]) + (matA[5,8] * mpcX[1,8])
                 + (matB[5,1] * mpcU[1,1]) + (matB[5,2] * mpcU[1,2]) + (matB[5,3] * mpcU[1,3]) + (matB[5,4] * mpcU[1,4]);
    mpcX[2,6] := (matA[6,1] * mpcX[1,1]) + (matA[6,2] * mpcX[1,2]) + (matA[6,3] * mpcX[1,3]) + (matA[6,4] * mpcX[1,4]) + (matA[6,5] * mpcX[1,5]) + (matA[6,6] * mpcX[1,6]) + (matA[6,7] * mpcX[1,7]) + (matA[6,8] * mpcX[1,8])
                 + (matB[6,1] * mpcU[1,1]) + (matB[6,2] * mpcU[1,2]) + (matB[6,3] * mpcU[1,3]) + (matB[6,4] * mpcU[1,4]);
    mpcX[2,7] := (matA[7,1] * mpcX[1,1]) + (matA[7,2] * mpcX[1,2]) + (matA[7,3] * mpcX[1,3]) + (matA[7,4] * mpcX[1,4]) + (matA[7,5] * mpcX[1,5]) + (matA[7,6] * mpcX[1,6]) + (matA[7,7] * mpcX[1,7]) + (matA[7,8] * mpcX[1,8])
                 + (matB[7,1] * mpcU[1,1]) + (matB[7,2] * mpcU[1,2]) + (matB[7,3] * mpcU[1,3]) + (matB[7,4] * mpcU[1,4]);
    mpcX[2,8] := (matA[8,1] * mpcX[1,1]) + (matA[8,2] * mpcX[1,2]) + (matA[8,3] * mpcX[1,3]) + (matA[8,4] * mpcX[1,4]) + (matA[8,5] * mpcX[1,5]) + (matA[8,6] * mpcX[1,6]) + (matA[8,7] * mpcX[1,7]) + (matA[8,8] * mpcX[1,8])
                 + (matB[8,1] * mpcU[1,1]) + (matB[8,2] * mpcU[1,2]) + (matB[8,3] * mpcU[1,3]) + (matB[8,4] * mpcU[1,4]);
    (* Forward Step k = 2 -> 3 *)
    mpcX[3,1] := (matA[1,1] * mpcX[2,1]) + (matA[1,2] * mpcX[2,2]) + (matA[1,3] * mpcX[2,3]) + (matA[1,4] * mpcX[2,4]) + (matA[1,5] * mpcX[2,5]) + (matA[1,6] * mpcX[2,6]) + (matA[1,7] * mpcX[2,7]) + (matA[1,8] * mpcX[2,8])
                 + (matB[1,1] * mpcU[2,1]) + (matB[1,2] * mpcU[2,2]) + (matB[1,3] * mpcU[2,3]) + (matB[1,4] * mpcU[2,4]);
    mpcX[3,2] := (matA[2,1] * mpcX[2,1]) + (matA[2,2] * mpcX[2,2]) + (matA[2,3] * mpcX[2,3]) + (matA[2,4] * mpcX[2,4]) + (matA[2,5] * mpcX[2,5]) + (matA[2,6] * mpcX[2,6]) + (matA[2,7] * mpcX[2,7]) + (matA[2,8] * mpcX[2,8])
                 + (matB[2,1] * mpcU[2,1]) + (matB[2,2] * mpcU[2,2]) + (matB[2,3] * mpcU[2,3]) + (matB[2,4] * mpcU[2,4]);
    mpcX[3,3] := (matA[3,1] * mpcX[2,1]) + (matA[3,2] * mpcX[2,2]) + (matA[3,3] * mpcX[2,3]) + (matA[3,4] * mpcX[2,4]) + (matA[3,5] * mpcX[2,5]) + (matA[3,6] * mpcX[2,6]) + (matA[3,7] * mpcX[2,7]) + (matA[3,8] * mpcX[2,8])
                 + (matB[3,1] * mpcU[2,1]) + (matB[3,2] * mpcU[2,2]) + (matB[3,3] * mpcU[2,3]) + (matB[3,4] * mpcU[2,4]);
    mpcX[3,4] := (matA[4,1] * mpcX[2,1]) + (matA[4,2] * mpcX[2,2]) + (matA[4,3] * mpcX[2,3]) + (matA[4,4] * mpcX[2,4]) + (matA[4,5] * mpcX[2,5]) + (matA[4,6] * mpcX[2,6]) + (matA[4,7] * mpcX[2,7]) + (matA[4,8] * mpcX[2,8])
                 + (matB[4,1] * mpcU[2,1]) + (matB[4,2] * mpcU[2,2]) + (matB[4,3] * mpcU[2,3]) + (matB[4,4] * mpcU[2,4]);
    mpcX[3,5] := (matA[5,1] * mpcX[2,1]) + (matA[5,2] * mpcX[2,2]) + (matA[5,3] * mpcX[2,3]) + (matA[5,4] * mpcX[2,4]) + (matA[5,5] * mpcX[2,5]) + (matA[5,6] * mpcX[2,6]) + (matA[5,7] * mpcX[2,7]) + (matA[5,8] * mpcX[2,8])
                 + (matB[5,1] * mpcU[2,1]) + (matB[5,2] * mpcU[2,2]) + (matB[5,3] * mpcU[2,3]) + (matB[5,4] * mpcU[2,4]);
    mpcX[3,6] := (matA[6,1] * mpcX[2,1]) + (matA[6,2] * mpcX[2,2]) + (matA[6,3] * mpcX[2,3]) + (matA[6,4] * mpcX[2,4]) + (matA[6,5] * mpcX[2,5]) + (matA[6,6] * mpcX[2,6]) + (matA[6,7] * mpcX[2,7]) + (matA[6,8] * mpcX[2,8])
                 + (matB[6,1] * mpcU[2,1]) + (matB[6,2] * mpcU[2,2]) + (matB[6,3] * mpcU[2,3]) + (matB[6,4] * mpcU[2,4]);
    mpcX[3,7] := (matA[7,1] * mpcX[2,1]) + (matA[7,2] * mpcX[2,2]) + (matA[7,3] * mpcX[2,3]) + (matA[7,4] * mpcX[2,4]) + (matA[7,5] * mpcX[2,5]) + (matA[7,6] * mpcX[2,6]) + (matA[7,7] * mpcX[2,7]) + (matA[7,8] * mpcX[2,8])
                 + (matB[7,1] * mpcU[2,1]) + (matB[7,2] * mpcU[2,2]) + (matB[7,3] * mpcU[2,3]) + (matB[7,4] * mpcU[2,4]);
    mpcX[3,8] := (matA[8,1] * mpcX[2,1]) + (matA[8,2] * mpcX[2,2]) + (matA[8,3] * mpcX[2,3]) + (matA[8,4] * mpcX[2,4]) + (matA[8,5] * mpcX[2,5]) + (matA[8,6] * mpcX[2,6]) + (matA[8,7] * mpcX[2,7]) + (matA[8,8] * mpcX[2,8])
                 + (matB[8,1] * mpcU[2,1]) + (matB[8,2] * mpcU[2,2]) + (matB[8,3] * mpcU[2,3]) + (matB[8,4] * mpcU[2,4]);
    (* Forward Step k = 3 -> 4 *)
    mpcX[4,1] := (matA[1,1] * mpcX[3,1]) + (matA[1,2] * mpcX[3,2]) + (matA[1,3] * mpcX[3,3]) + (matA[1,4] * mpcX[3,4]) + (matA[1,5] * mpcX[3,5]) + (matA[1,6] * mpcX[3,6]) + (matA[1,7] * mpcX[3,7]) + (matA[1,8] * mpcX[3,8])
                 + (matB[1,1] * mpcU[3,1]) + (matB[1,2] * mpcU[3,2]) + (matB[1,3] * mpcU[3,3]) + (matB[1,4] * mpcU[3,4]);
    mpcX[4,2] := (matA[2,1] * mpcX[3,1]) + (matA[2,2] * mpcX[3,2]) + (matA[2,3] * mpcX[3,3]) + (matA[2,4] * mpcX[3,4]) + (matA[2,5] * mpcX[3,5]) + (matA[2,6] * mpcX[3,6]) + (matA[2,7] * mpcX[3,7]) + (matA[2,8] * mpcX[3,8])
                 + (matB[2,1] * mpcU[3,1]) + (matB[2,2] * mpcU[3,2]) + (matB[2,3] * mpcU[3,3]) + (matB[2,4] * mpcU[3,4]);
    mpcX[4,3] := (matA[3,1] * mpcX[3,1]) + (matA[3,2] * mpcX[3,2]) + (matA[3,3] * mpcX[3,3]) + (matA[3,4] * mpcX[3,4]) + (matA[3,5] * mpcX[3,5]) + (matA[3,6] * mpcX[3,6]) + (matA[3,7] * mpcX[3,7]) + (matA[3,8] * mpcX[3,8])
                 + (matB[3,1] * mpcU[3,1]) + (matB[3,2] * mpcU[3,2]) + (matB[3,3] * mpcU[3,3]) + (matB[3,4] * mpcU[3,4]);
    mpcX[4,4] := (matA[4,1] * mpcX[3,1]) + (matA[4,2] * mpcX[3,2]) + (matA[4,3] * mpcX[3,3]) + (matA[4,4] * mpcX[3,4]) + (matA[4,5] * mpcX[3,5]) + (matA[4,6] * mpcX[3,6]) + (matA[4,7] * mpcX[3,7]) + (matA[4,8] * mpcX[3,8])
                 + (matB[4,1] * mpcU[3,1]) + (matB[4,2] * mpcU[3,2]) + (matB[4,3] * mpcU[3,3]) + (matB[4,4] * mpcU[3,4]);
    mpcX[4,5] := (matA[5,1] * mpcX[3,1]) + (matA[5,2] * mpcX[3,2]) + (matA[5,3] * mpcX[3,3]) + (matA[5,4] * mpcX[3,4]) + (matA[5,5] * mpcX[3,5]) + (matA[5,6] * mpcX[3,6]) + (matA[5,7] * mpcX[3,7]) + (matA[5,8] * mpcX[3,8])
                 + (matB[5,1] * mpcU[3,1]) + (matB[5,2] * mpcU[3,2]) + (matB[5,3] * mpcU[3,3]) + (matB[5,4] * mpcU[3,4]);
    mpcX[4,6] := (matA[6,1] * mpcX[3,1]) + (matA[6,2] * mpcX[3,2]) + (matA[6,3] * mpcX[3,3]) + (matA[6,4] * mpcX[3,4]) + (matA[6,5] * mpcX[3,5]) + (matA[6,6] * mpcX[3,6]) + (matA[6,7] * mpcX[3,7]) + (matA[6,8] * mpcX[3,8])
                 + (matB[6,1] * mpcU[3,1]) + (matB[6,2] * mpcU[3,2]) + (matB[6,3] * mpcU[3,3]) + (matB[6,4] * mpcU[3,4]);
    mpcX[4,7] := (matA[7,1] * mpcX[3,1]) + (matA[7,2] * mpcX[3,2]) + (matA[7,3] * mpcX[3,3]) + (matA[7,4] * mpcX[3,4]) + (matA[7,5] * mpcX[3,5]) + (matA[7,6] * mpcX[3,6]) + (matA[7,7] * mpcX[3,7]) + (matA[7,8] * mpcX[3,8])
                 + (matB[7,1] * mpcU[3,1]) + (matB[7,2] * mpcU[3,2]) + (matB[7,3] * mpcU[3,3]) + (matB[7,4] * mpcU[3,4]);
    mpcX[4,8] := (matA[8,1] * mpcX[3,1]) + (matA[8,2] * mpcX[3,2]) + (matA[8,3] * mpcX[3,3]) + (matA[8,4] * mpcX[3,4]) + (matA[8,5] * mpcX[3,5]) + (matA[8,6] * mpcX[3,6]) + (matA[8,7] * mpcX[3,7]) + (matA[8,8] * mpcX[3,8])
                 + (matB[8,1] * mpcU[3,1]) + (matB[8,2] * mpcU[3,2]) + (matB[8,3] * mpcU[3,3]) + (matB[8,4] * mpcU[3,4]);
    (* Forward Step k = 4 -> 5 *)
    mpcX[5,1] := (matA[1,1] * mpcX[4,1]) + (matA[1,2] * mpcX[4,2]) + (matA[1,3] * mpcX[4,3]) + (matA[1,4] * mpcX[4,4]) + (matA[1,5] * mpcX[4,5]) + (matA[1,6] * mpcX[4,6]) + (matA[1,7] * mpcX[4,7]) + (matA[1,8] * mpcX[4,8])
                 + (matB[1,1] * mpcU[4,1]) + (matB[1,2] * mpcU[4,2]) + (matB[1,3] * mpcU[4,3]) + (matB[1,4] * mpcU[4,4]);
    mpcX[5,2] := (matA[2,1] * mpcX[4,1]) + (matA[2,2] * mpcX[4,2]) + (matA[2,3] * mpcX[4,3]) + (matA[2,4] * mpcX[4,4]) + (matA[2,5] * mpcX[4,5]) + (matA[2,6] * mpcX[4,6]) + (matA[2,7] * mpcX[4,7]) + (matA[2,8] * mpcX[4,8])
                 + (matB[2,1] * mpcU[4,1]) + (matB[2,2] * mpcU[4,2]) + (matB[2,3] * mpcU[4,3]) + (matB[2,4] * mpcU[4,4]);
    mpcX[5,3] := (matA[3,1] * mpcX[4,1]) + (matA[3,2] * mpcX[4,2]) + (matA[3,3] * mpcX[4,3]) + (matA[3,4] * mpcX[4,4]) + (matA[3,5] * mpcX[4,5]) + (matA[3,6] * mpcX[4,6]) + (matA[3,7] * mpcX[4,7]) + (matA[3,8] * mpcX[4,8])
                 + (matB[3,1] * mpcU[4,1]) + (matB[3,2] * mpcU[4,2]) + (matB[3,3] * mpcU[4,3]) + (matB[3,4] * mpcU[4,4]);
    mpcX[5,4] := (matA[4,1] * mpcX[4,1]) + (matA[4,2] * mpcX[4,2]) + (matA[4,3] * mpcX[4,3]) + (matA[4,4] * mpcX[4,4]) + (matA[4,5] * mpcX[4,5]) + (matA[4,6] * mpcX[4,6]) + (matA[4,7] * mpcX[4,7]) + (matA[4,8] * mpcX[4,8])
                 + (matB[4,1] * mpcU[4,1]) + (matB[4,2] * mpcU[4,2]) + (matB[4,3] * mpcU[4,3]) + (matB[4,4] * mpcU[4,4]);
    mpcX[5,5] := (matA[5,1] * mpcX[4,1]) + (matA[5,2] * mpcX[4,2]) + (matA[5,3] * mpcX[4,3]) + (matA[5,4] * mpcX[4,4]) + (matA[5,5] * mpcX[4,5]) + (matA[5,6] * mpcX[4,6]) + (matA[5,7] * mpcX[4,7]) + (matA[5,8] * mpcX[4,8])
                 + (matB[5,1] * mpcU[4,1]) + (matB[5,2] * mpcU[4,2]) + (matB[5,3] * mpcU[4,3]) + (matB[5,4] * mpcU[4,4]);
    mpcX[5,6] := (matA[6,1] * mpcX[4,1]) + (matA[6,2] * mpcX[4,2]) + (matA[6,3] * mpcX[4,3]) + (matA[6,4] * mpcX[4,4]) + (matA[6,5] * mpcX[4,5]) + (matA[6,6] * mpcX[4,6]) + (matA[6,7] * mpcX[4,7]) + (matA[6,8] * mpcX[4,8])
                 + (matB[6,1] * mpcU[4,1]) + (matB[6,2] * mpcU[4,2]) + (matB[6,3] * mpcU[4,3]) + (matB[6,4] * mpcU[4,4]);
    mpcX[5,7] := (matA[7,1] * mpcX[4,1]) + (matA[7,2] * mpcX[4,2]) + (matA[7,3] * mpcX[4,3]) + (matA[7,4] * mpcX[4,4]) + (matA[7,5] * mpcX[4,5]) + (matA[7,6] * mpcX[4,6]) + (matA[7,7] * mpcX[4,7]) + (matA[7,8] * mpcX[4,8])
                 + (matB[7,1] * mpcU[4,1]) + (matB[7,2] * mpcU[4,2]) + (matB[7,3] * mpcU[4,3]) + (matB[7,4] * mpcU[4,4]);
    mpcX[5,8] := (matA[8,1] * mpcX[4,1]) + (matA[8,2] * mpcX[4,2]) + (matA[8,3] * mpcX[4,3]) + (matA[8,4] * mpcX[4,4]) + (matA[8,5] * mpcX[4,5]) + (matA[8,6] * mpcX[4,6]) + (matA[8,7] * mpcX[4,7]) + (matA[8,8] * mpcX[4,8])
                 + (matB[8,1] * mpcU[4,1]) + (matB[8,2] * mpcU[4,2]) + (matB[8,3] * mpcU[4,3]) + (matB[8,4] * mpcU[4,4]);
    (* Forward Step k = 5 -> 6 *)
    mpcX[6,1] := (matA[1,1] * mpcX[5,1]) + (matA[1,2] * mpcX[5,2]) + (matA[1,3] * mpcX[5,3]) + (matA[1,4] * mpcX[5,4]) + (matA[1,5] * mpcX[5,5]) + (matA[1,6] * mpcX[5,6]) + (matA[1,7] * mpcX[5,7]) + (matA[1,8] * mpcX[5,8])
                 + (matB[1,1] * mpcU[5,1]) + (matB[1,2] * mpcU[5,2]) + (matB[1,3] * mpcU[5,3]) + (matB[1,4] * mpcU[5,4]);
    mpcX[6,2] := (matA[2,1] * mpcX[5,1]) + (matA[2,2] * mpcX[5,2]) + (matA[2,3] * mpcX[5,3]) + (matA[2,4] * mpcX[5,4]) + (matA[2,5] * mpcX[5,5]) + (matA[2,6] * mpcX[5,6]) + (matA[2,7] * mpcX[5,7]) + (matA[2,8] * mpcX[5,8])
                 + (matB[2,1] * mpcU[5,1]) + (matB[2,2] * mpcU[5,2]) + (matB[2,3] * mpcU[5,3]) + (matB[2,4] * mpcU[5,4]);
    mpcX[6,3] := (matA[3,1] * mpcX[5,1]) + (matA[3,2] * mpcX[5,2]) + (matA[3,3] * mpcX[5,3]) + (matA[3,4] * mpcX[5,4]) + (matA[3,5] * mpcX[5,5]) + (matA[3,6] * mpcX[5,6]) + (matA[3,7] * mpcX[5,7]) + (matA[3,8] * mpcX[5,8])
                 + (matB[3,1] * mpcU[5,1]) + (matB[3,2] * mpcU[5,2]) + (matB[3,3] * mpcU[5,3]) + (matB[3,4] * mpcU[5,4]);
    mpcX[6,4] := (matA[4,1] * mpcX[5,1]) + (matA[4,2] * mpcX[5,2]) + (matA[4,3] * mpcX[5,3]) + (matA[4,4] * mpcX[5,4]) + (matA[4,5] * mpcX[5,5]) + (matA[4,6] * mpcX[5,6]) + (matA[4,7] * mpcX[5,7]) + (matA[4,8] * mpcX[5,8])
                 + (matB[4,1] * mpcU[5,1]) + (matB[4,2] * mpcU[5,2]) + (matB[4,3] * mpcU[5,3]) + (matB[4,4] * mpcU[5,4]);
    mpcX[6,5] := (matA[5,1] * mpcX[5,1]) + (matA[5,2] * mpcX[5,2]) + (matA[5,3] * mpcX[5,3]) + (matA[5,4] * mpcX[5,4]) + (matA[5,5] * mpcX[5,5]) + (matA[5,6] * mpcX[5,6]) + (matA[5,7] * mpcX[5,7]) + (matA[5,8] * mpcX[5,8])
                 + (matB[5,1] * mpcU[5,1]) + (matB[5,2] * mpcU[5,2]) + (matB[5,3] * mpcU[5,3]) + (matB[5,4] * mpcU[5,4]);
    mpcX[6,6] := (matA[6,1] * mpcX[5,1]) + (matA[6,2] * mpcX[5,2]) + (matA[6,3] * mpcX[5,3]) + (matA[6,4] * mpcX[5,4]) + (matA[6,5] * mpcX[5,5]) + (matA[6,6] * mpcX[5,6]) + (matA[6,7] * mpcX[5,7]) + (matA[6,8] * mpcX[5,8])
                 + (matB[6,1] * mpcU[5,1]) + (matB[6,2] * mpcU[5,2]) + (matB[6,3] * mpcU[5,3]) + (matB[6,4] * mpcU[5,4]);
    mpcX[6,7] := (matA[7,1] * mpcX[5,1]) + (matA[7,2] * mpcX[5,2]) + (matA[7,3] * mpcX[5,3]) + (matA[7,4] * mpcX[5,4]) + (matA[7,5] * mpcX[5,5]) + (matA[7,6] * mpcX[5,6]) + (matA[7,7] * mpcX[5,7]) + (matA[7,8] * mpcX[5,8])
                 + (matB[7,1] * mpcU[5,1]) + (matB[7,2] * mpcU[5,2]) + (matB[7,3] * mpcU[5,3]) + (matB[7,4] * mpcU[5,4]);
    mpcX[6,8] := (matA[8,1] * mpcX[5,1]) + (matA[8,2] * mpcX[5,2]) + (matA[8,3] * mpcX[5,3]) + (matA[8,4] * mpcX[5,4]) + (matA[8,5] * mpcX[5,5]) + (matA[8,6] * mpcX[5,6]) + (matA[8,7] * mpcX[5,7]) + (matA[8,8] * mpcX[5,8])
                 + (matB[8,1] * mpcU[5,1]) + (matB[8,2] * mpcU[5,2]) + (matB[8,3] * mpcU[5,3]) + (matB[8,4] * mpcU[5,4]);
    (* Forward Step k = 6 -> 7 *)
    mpcX[7,1] := (matA[1,1] * mpcX[6,1]) + (matA[1,2] * mpcX[6,2]) + (matA[1,3] * mpcX[6,3]) + (matA[1,4] * mpcX[6,4]) + (matA[1,5] * mpcX[6,5]) + (matA[1,6] * mpcX[6,6]) + (matA[1,7] * mpcX[6,7]) + (matA[1,8] * mpcX[6,8])
                 + (matB[1,1] * mpcU[6,1]) + (matB[1,2] * mpcU[6,2]) + (matB[1,3] * mpcU[6,3]) + (matB[1,4] * mpcU[6,4]);
    mpcX[7,2] := (matA[2,1] * mpcX[6,1]) + (matA[2,2] * mpcX[6,2]) + (matA[2,3] * mpcX[6,3]) + (matA[2,4] * mpcX[6,4]) + (matA[2,5] * mpcX[6,5]) + (matA[2,6] * mpcX[6,6]) + (matA[2,7] * mpcX[6,7]) + (matA[2,8] * mpcX[6,8])
                 + (matB[2,1] * mpcU[6,1]) + (matB[2,2] * mpcU[6,2]) + (matB[2,3] * mpcU[6,3]) + (matB[2,4] * mpcU[6,4]);
    mpcX[7,3] := (matA[3,1] * mpcX[6,1]) + (matA[3,2] * mpcX[6,2]) + (matA[3,3] * mpcX[6,3]) + (matA[3,4] * mpcX[6,4]) + (matA[3,5] * mpcX[6,5]) + (matA[3,6] * mpcX[6,6]) + (matA[3,7] * mpcX[6,7]) + (matA[3,8] * mpcX[6,8])
                 + (matB[3,1] * mpcU[6,1]) + (matB[3,2] * mpcU[6,2]) + (matB[3,3] * mpcU[6,3]) + (matB[3,4] * mpcU[6,4]);
    mpcX[7,4] := (matA[4,1] * mpcX[6,1]) + (matA[4,2] * mpcX[6,2]) + (matA[4,3] * mpcX[6,3]) + (matA[4,4] * mpcX[6,4]) + (matA[4,5] * mpcX[6,5]) + (matA[4,6] * mpcX[6,6]) + (matA[4,7] * mpcX[6,7]) + (matA[4,8] * mpcX[6,8])
                 + (matB[4,1] * mpcU[6,1]) + (matB[4,2] * mpcU[6,2]) + (matB[4,3] * mpcU[6,3]) + (matB[4,4] * mpcU[6,4]);
    mpcX[7,5] := (matA[5,1] * mpcX[6,1]) + (matA[5,2] * mpcX[6,2]) + (matA[5,3] * mpcX[6,3]) + (matA[5,4] * mpcX[6,4]) + (matA[5,5] * mpcX[6,5]) + (matA[5,6] * mpcX[6,6]) + (matA[5,7] * mpcX[6,7]) + (matA[5,8] * mpcX[6,8])
                 + (matB[5,1] * mpcU[6,1]) + (matB[5,2] * mpcU[6,2]) + (matB[5,3] * mpcU[6,3]) + (matB[5,4] * mpcU[6,4]);
    mpcX[7,6] := (matA[6,1] * mpcX[6,1]) + (matA[6,2] * mpcX[6,2]) + (matA[6,3] * mpcX[6,3]) + (matA[6,4] * mpcX[6,4]) + (matA[6,5] * mpcX[6,5]) + (matA[6,6] * mpcX[6,6]) + (matA[6,7] * mpcX[6,7]) + (matA[6,8] * mpcX[6,8])
                 + (matB[6,1] * mpcU[6,1]) + (matB[6,2] * mpcU[6,2]) + (matB[6,3] * mpcU[6,3]) + (matB[6,4] * mpcU[6,4]);
    mpcX[7,7] := (matA[7,1] * mpcX[6,1]) + (matA[7,2] * mpcX[6,2]) + (matA[7,3] * mpcX[6,3]) + (matA[7,4] * mpcX[6,4]) + (matA[7,5] * mpcX[6,5]) + (matA[7,6] * mpcX[6,6]) + (matA[7,7] * mpcX[6,7]) + (matA[7,8] * mpcX[6,8])
                 + (matB[7,1] * mpcU[6,1]) + (matB[7,2] * mpcU[6,2]) + (matB[7,3] * mpcU[6,3]) + (matB[7,4] * mpcU[6,4]);
    mpcX[7,8] := (matA[8,1] * mpcX[6,1]) + (matA[8,2] * mpcX[6,2]) + (matA[8,3] * mpcX[6,3]) + (matA[8,4] * mpcX[6,4]) + (matA[8,5] * mpcX[6,5]) + (matA[8,6] * mpcX[6,6]) + (matA[8,7] * mpcX[6,7]) + (matA[8,8] * mpcX[6,8])
                 + (matB[8,1] * mpcU[6,1]) + (matB[8,2] * mpcU[6,2]) + (matB[8,3] * mpcU[6,3]) + (matB[8,4] * mpcU[6,4]);
    (* Forward Step k = 7 -> 8 *)
    mpcX[8,1] := (matA[1,1] * mpcX[7,1]) + (matA[1,2] * mpcX[7,2]) + (matA[1,3] * mpcX[7,3]) + (matA[1,4] * mpcX[7,4]) + (matA[1,5] * mpcX[7,5]) + (matA[1,6] * mpcX[7,6]) + (matA[1,7] * mpcX[7,7]) + (matA[1,8] * mpcX[7,8])
                 + (matB[1,1] * mpcU[7,1]) + (matB[1,2] * mpcU[7,2]) + (matB[1,3] * mpcU[7,3]) + (matB[1,4] * mpcU[7,4]);
    mpcX[8,2] := (matA[2,1] * mpcX[7,1]) + (matA[2,2] * mpcX[7,2]) + (matA[2,3] * mpcX[7,3]) + (matA[2,4] * mpcX[7,4]) + (matA[2,5] * mpcX[7,5]) + (matA[2,6] * mpcX[7,6]) + (matA[2,7] * mpcX[7,7]) + (matA[2,8] * mpcX[7,8])
                 + (matB[2,1] * mpcU[7,1]) + (matB[2,2] * mpcU[7,2]) + (matB[2,3] * mpcU[7,3]) + (matB[2,4] * mpcU[7,4]);
    mpcX[8,3] := (matA[3,1] * mpcX[7,1]) + (matA[3,2] * mpcX[7,2]) + (matA[3,3] * mpcX[7,3]) + (matA[3,4] * mpcX[7,4]) + (matA[3,5] * mpcX[7,5]) + (matA[3,6] * mpcX[7,6]) + (matA[3,7] * mpcX[7,7]) + (matA[3,8] * mpcX[7,8])
                 + (matB[3,1] * mpcU[7,1]) + (matB[3,2] * mpcU[7,2]) + (matB[3,3] * mpcU[7,3]) + (matB[3,4] * mpcU[7,4]);
    mpcX[8,4] := (matA[4,1] * mpcX[7,1]) + (matA[4,2] * mpcX[7,2]) + (matA[4,3] * mpcX[7,3]) + (matA[4,4] * mpcX[7,4]) + (matA[4,5] * mpcX[7,5]) + (matA[4,6] * mpcX[7,6]) + (matA[4,7] * mpcX[7,7]) + (matA[4,8] * mpcX[7,8])
                 + (matB[4,1] * mpcU[7,1]) + (matB[4,2] * mpcU[7,2]) + (matB[4,3] * mpcU[7,3]) + (matB[4,4] * mpcU[7,4]);
    mpcX[8,5] := (matA[5,1] * mpcX[7,1]) + (matA[5,2] * mpcX[7,2]) + (matA[5,3] * mpcX[7,3]) + (matA[5,4] * mpcX[7,4]) + (matA[5,5] * mpcX[7,5]) + (matA[5,6] * mpcX[7,6]) + (matA[5,7] * mpcX[7,7]) + (matA[5,8] * mpcX[7,8])
                 + (matB[5,1] * mpcU[7,1]) + (matB[5,2] * mpcU[7,2]) + (matB[5,3] * mpcU[7,3]) + (matB[5,4] * mpcU[7,4]);
    mpcX[8,6] := (matA[6,1] * mpcX[7,1]) + (matA[6,2] * mpcX[7,2]) + (matA[6,3] * mpcX[7,3]) + (matA[6,4] * mpcX[7,4]) + (matA[6,5] * mpcX[7,5]) + (matA[6,6] * mpcX[7,6]) + (matA[6,7] * mpcX[7,7]) + (matA[6,8] * mpcX[7,8])
                 + (matB[6,1] * mpcU[7,1]) + (matB[6,2] * mpcU[7,2]) + (matB[6,3] * mpcU[7,3]) + (matB[6,4] * mpcU[7,4]);
    mpcX[8,7] := (matA[7,1] * mpcX[7,1]) + (matA[7,2] * mpcX[7,2]) + (matA[7,3] * mpcX[7,3]) + (matA[7,4] * mpcX[7,4]) + (matA[7,5] * mpcX[7,5]) + (matA[7,6] * mpcX[7,6]) + (matA[7,7] * mpcX[7,7]) + (matA[7,8] * mpcX[7,8])
                 + (matB[7,1] * mpcU[7,1]) + (matB[7,2] * mpcU[7,2]) + (matB[7,3] * mpcU[7,3]) + (matB[7,4] * mpcU[7,4]);
    mpcX[8,8] := (matA[8,1] * mpcX[7,1]) + (matA[8,2] * mpcX[7,2]) + (matA[8,3] * mpcX[7,3]) + (matA[8,4] * mpcX[7,4]) + (matA[8,5] * mpcX[7,5]) + (matA[8,6] * mpcX[7,6]) + (matA[8,7] * mpcX[7,7]) + (matA[8,8] * mpcX[7,8])
                 + (matB[8,1] * mpcU[7,1]) + (matB[8,2] * mpcU[7,2]) + (matB[8,3] * mpcU[7,3]) + (matB[8,4] * mpcU[7,4]);

    (* Terminal Adjoint Co-State Boundary Condition: lambda[8] = P_term * (x[8] - x_ref) *)
    mpcLambda[8,1] := (matP_Term[1,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[1,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[1,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[1,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[1,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[1,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[1,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[1,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,2] := (matP_Term[2,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[2,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[2,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[2,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[2,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[2,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[2,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[2,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,3] := (matP_Term[3,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[3,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[3,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[3,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[3,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[3,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[3,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[3,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,4] := (matP_Term[4,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[4,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[4,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[4,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[4,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[4,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[4,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[4,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,5] := (matP_Term[5,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[5,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[5,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[5,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[5,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[5,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[5,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[5,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,6] := (matP_Term[6,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[6,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[6,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[6,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[6,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[6,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[6,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[6,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,7] := (matP_Term[7,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[7,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[7,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[7,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[7,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[7,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[7,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[7,8] * (mpcX[8,8] - vecX_ref[8]));
    mpcLambda[8,8] := (matP_Term[8,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[8,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[8,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[8,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[8,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[8,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[8,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[8,8] * (mpcX[8,8] - vecX_ref[8]));

    (* Backward Adjoint Co-State Propagation k = 7 DOWNTO 0: lambda[k] = Q*(x[k]-x_ref) + A^T*lambda[k+1] *)
    (* Adjoint Step k = 7 *)
    mpcLambda[7,1] := (matQ[1,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[8,1]) + (matA[2,1] * mpcLambda[8,2]) + (matA[3,1] * mpcLambda[8,3]) + (matA[4,1] * mpcLambda[8,4]) + (matA[5,1] * mpcLambda[8,5]) + (matA[6,1] * mpcLambda[8,6]) + (matA[7,1] * mpcLambda[8,7]) + (matA[8,1] * mpcLambda[8,8]);
    mpcLambda[7,2] := (matQ[2,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[8,1]) + (matA[2,2] * mpcLambda[8,2]) + (matA[3,2] * mpcLambda[8,3]) + (matA[4,2] * mpcLambda[8,4]) + (matA[5,2] * mpcLambda[8,5]) + (matA[6,2] * mpcLambda[8,6]) + (matA[7,2] * mpcLambda[8,7]) + (matA[8,2] * mpcLambda[8,8]);
    mpcLambda[7,3] := (matQ[3,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[8,1]) + (matA[2,3] * mpcLambda[8,2]) + (matA[3,3] * mpcLambda[8,3]) + (matA[4,3] * mpcLambda[8,4]) + (matA[5,3] * mpcLambda[8,5]) + (matA[6,3] * mpcLambda[8,6]) + (matA[7,3] * mpcLambda[8,7]) + (matA[8,3] * mpcLambda[8,8]);
    mpcLambda[7,4] := (matQ[4,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[8,1]) + (matA[2,4] * mpcLambda[8,2]) + (matA[3,4] * mpcLambda[8,3]) + (matA[4,4] * mpcLambda[8,4]) + (matA[5,4] * mpcLambda[8,5]) + (matA[6,4] * mpcLambda[8,6]) + (matA[7,4] * mpcLambda[8,7]) + (matA[8,4] * mpcLambda[8,8]);
    mpcLambda[7,5] := (matQ[5,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[8,1]) + (matA[2,5] * mpcLambda[8,2]) + (matA[3,5] * mpcLambda[8,3]) + (matA[4,5] * mpcLambda[8,4]) + (matA[5,5] * mpcLambda[8,5]) + (matA[6,5] * mpcLambda[8,6]) + (matA[7,5] * mpcLambda[8,7]) + (matA[8,5] * mpcLambda[8,8]);
    mpcLambda[7,6] := (matQ[6,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[8,1]) + (matA[2,6] * mpcLambda[8,2]) + (matA[3,6] * mpcLambda[8,3]) + (matA[4,6] * mpcLambda[8,4]) + (matA[5,6] * mpcLambda[8,5]) + (matA[6,6] * mpcLambda[8,6]) + (matA[7,6] * mpcLambda[8,7]) + (matA[8,6] * mpcLambda[8,8]);
    mpcLambda[7,7] := (matQ[7,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[8,1]) + (matA[2,7] * mpcLambda[8,2]) + (matA[3,7] * mpcLambda[8,3]) + (matA[4,7] * mpcLambda[8,4]) + (matA[5,7] * mpcLambda[8,5]) + (matA[6,7] * mpcLambda[8,6]) + (matA[7,7] * mpcLambda[8,7]) + (matA[8,7] * mpcLambda[8,8]);
    mpcLambda[7,8] := (matQ[8,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[7,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[8,1]) + (matA[2,8] * mpcLambda[8,2]) + (matA[3,8] * mpcLambda[8,3]) + (matA[4,8] * mpcLambda[8,4]) + (matA[5,8] * mpcLambda[8,5]) + (matA[6,8] * mpcLambda[8,6]) + (matA[7,8] * mpcLambda[8,7]) + (matA[8,8] * mpcLambda[8,8]);
    (* Adjoint Step k = 6 *)
    mpcLambda[6,1] := (matQ[1,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[7,1]) + (matA[2,1] * mpcLambda[7,2]) + (matA[3,1] * mpcLambda[7,3]) + (matA[4,1] * mpcLambda[7,4]) + (matA[5,1] * mpcLambda[7,5]) + (matA[6,1] * mpcLambda[7,6]) + (matA[7,1] * mpcLambda[7,7]) + (matA[8,1] * mpcLambda[7,8]);
    mpcLambda[6,2] := (matQ[2,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[7,1]) + (matA[2,2] * mpcLambda[7,2]) + (matA[3,2] * mpcLambda[7,3]) + (matA[4,2] * mpcLambda[7,4]) + (matA[5,2] * mpcLambda[7,5]) + (matA[6,2] * mpcLambda[7,6]) + (matA[7,2] * mpcLambda[7,7]) + (matA[8,2] * mpcLambda[7,8]);
    mpcLambda[6,3] := (matQ[3,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[7,1]) + (matA[2,3] * mpcLambda[7,2]) + (matA[3,3] * mpcLambda[7,3]) + (matA[4,3] * mpcLambda[7,4]) + (matA[5,3] * mpcLambda[7,5]) + (matA[6,3] * mpcLambda[7,6]) + (matA[7,3] * mpcLambda[7,7]) + (matA[8,3] * mpcLambda[7,8]);
    mpcLambda[6,4] := (matQ[4,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[7,1]) + (matA[2,4] * mpcLambda[7,2]) + (matA[3,4] * mpcLambda[7,3]) + (matA[4,4] * mpcLambda[7,4]) + (matA[5,4] * mpcLambda[7,5]) + (matA[6,4] * mpcLambda[7,6]) + (matA[7,4] * mpcLambda[7,7]) + (matA[8,4] * mpcLambda[7,8]);
    mpcLambda[6,5] := (matQ[5,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[7,1]) + (matA[2,5] * mpcLambda[7,2]) + (matA[3,5] * mpcLambda[7,3]) + (matA[4,5] * mpcLambda[7,4]) + (matA[5,5] * mpcLambda[7,5]) + (matA[6,5] * mpcLambda[7,6]) + (matA[7,5] * mpcLambda[7,7]) + (matA[8,5] * mpcLambda[7,8]);
    mpcLambda[6,6] := (matQ[6,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[7,1]) + (matA[2,6] * mpcLambda[7,2]) + (matA[3,6] * mpcLambda[7,3]) + (matA[4,6] * mpcLambda[7,4]) + (matA[5,6] * mpcLambda[7,5]) + (matA[6,6] * mpcLambda[7,6]) + (matA[7,6] * mpcLambda[7,7]) + (matA[8,6] * mpcLambda[7,8]);
    mpcLambda[6,7] := (matQ[7,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[7,1]) + (matA[2,7] * mpcLambda[7,2]) + (matA[3,7] * mpcLambda[7,3]) + (matA[4,7] * mpcLambda[7,4]) + (matA[5,7] * mpcLambda[7,5]) + (matA[6,7] * mpcLambda[7,6]) + (matA[7,7] * mpcLambda[7,7]) + (matA[8,7] * mpcLambda[7,8]);
    mpcLambda[6,8] := (matQ[8,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[6,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[7,1]) + (matA[2,8] * mpcLambda[7,2]) + (matA[3,8] * mpcLambda[7,3]) + (matA[4,8] * mpcLambda[7,4]) + (matA[5,8] * mpcLambda[7,5]) + (matA[6,8] * mpcLambda[7,6]) + (matA[7,8] * mpcLambda[7,7]) + (matA[8,8] * mpcLambda[7,8]);
    (* Adjoint Step k = 5 *)
    mpcLambda[5,1] := (matQ[1,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[6,1]) + (matA[2,1] * mpcLambda[6,2]) + (matA[3,1] * mpcLambda[6,3]) + (matA[4,1] * mpcLambda[6,4]) + (matA[5,1] * mpcLambda[6,5]) + (matA[6,1] * mpcLambda[6,6]) + (matA[7,1] * mpcLambda[6,7]) + (matA[8,1] * mpcLambda[6,8]);
    mpcLambda[5,2] := (matQ[2,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[6,1]) + (matA[2,2] * mpcLambda[6,2]) + (matA[3,2] * mpcLambda[6,3]) + (matA[4,2] * mpcLambda[6,4]) + (matA[5,2] * mpcLambda[6,5]) + (matA[6,2] * mpcLambda[6,6]) + (matA[7,2] * mpcLambda[6,7]) + (matA[8,2] * mpcLambda[6,8]);
    mpcLambda[5,3] := (matQ[3,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[6,1]) + (matA[2,3] * mpcLambda[6,2]) + (matA[3,3] * mpcLambda[6,3]) + (matA[4,3] * mpcLambda[6,4]) + (matA[5,3] * mpcLambda[6,5]) + (matA[6,3] * mpcLambda[6,6]) + (matA[7,3] * mpcLambda[6,7]) + (matA[8,3] * mpcLambda[6,8]);
    mpcLambda[5,4] := (matQ[4,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[6,1]) + (matA[2,4] * mpcLambda[6,2]) + (matA[3,4] * mpcLambda[6,3]) + (matA[4,4] * mpcLambda[6,4]) + (matA[5,4] * mpcLambda[6,5]) + (matA[6,4] * mpcLambda[6,6]) + (matA[7,4] * mpcLambda[6,7]) + (matA[8,4] * mpcLambda[6,8]);
    mpcLambda[5,5] := (matQ[5,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[6,1]) + (matA[2,5] * mpcLambda[6,2]) + (matA[3,5] * mpcLambda[6,3]) + (matA[4,5] * mpcLambda[6,4]) + (matA[5,5] * mpcLambda[6,5]) + (matA[6,5] * mpcLambda[6,6]) + (matA[7,5] * mpcLambda[6,7]) + (matA[8,5] * mpcLambda[6,8]);
    mpcLambda[5,6] := (matQ[6,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[6,1]) + (matA[2,6] * mpcLambda[6,2]) + (matA[3,6] * mpcLambda[6,3]) + (matA[4,6] * mpcLambda[6,4]) + (matA[5,6] * mpcLambda[6,5]) + (matA[6,6] * mpcLambda[6,6]) + (matA[7,6] * mpcLambda[6,7]) + (matA[8,6] * mpcLambda[6,8]);
    mpcLambda[5,7] := (matQ[7,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[6,1]) + (matA[2,7] * mpcLambda[6,2]) + (matA[3,7] * mpcLambda[6,3]) + (matA[4,7] * mpcLambda[6,4]) + (matA[5,7] * mpcLambda[6,5]) + (matA[6,7] * mpcLambda[6,6]) + (matA[7,7] * mpcLambda[6,7]) + (matA[8,7] * mpcLambda[6,8]);
    mpcLambda[5,8] := (matQ[8,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[5,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[6,1]) + (matA[2,8] * mpcLambda[6,2]) + (matA[3,8] * mpcLambda[6,3]) + (matA[4,8] * mpcLambda[6,4]) + (matA[5,8] * mpcLambda[6,5]) + (matA[6,8] * mpcLambda[6,6]) + (matA[7,8] * mpcLambda[6,7]) + (matA[8,8] * mpcLambda[6,8]);
    (* Adjoint Step k = 4 *)
    mpcLambda[4,1] := (matQ[1,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[5,1]) + (matA[2,1] * mpcLambda[5,2]) + (matA[3,1] * mpcLambda[5,3]) + (matA[4,1] * mpcLambda[5,4]) + (matA[5,1] * mpcLambda[5,5]) + (matA[6,1] * mpcLambda[5,6]) + (matA[7,1] * mpcLambda[5,7]) + (matA[8,1] * mpcLambda[5,8]);
    mpcLambda[4,2] := (matQ[2,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[5,1]) + (matA[2,2] * mpcLambda[5,2]) + (matA[3,2] * mpcLambda[5,3]) + (matA[4,2] * mpcLambda[5,4]) + (matA[5,2] * mpcLambda[5,5]) + (matA[6,2] * mpcLambda[5,6]) + (matA[7,2] * mpcLambda[5,7]) + (matA[8,2] * mpcLambda[5,8]);
    mpcLambda[4,3] := (matQ[3,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[5,1]) + (matA[2,3] * mpcLambda[5,2]) + (matA[3,3] * mpcLambda[5,3]) + (matA[4,3] * mpcLambda[5,4]) + (matA[5,3] * mpcLambda[5,5]) + (matA[6,3] * mpcLambda[5,6]) + (matA[7,3] * mpcLambda[5,7]) + (matA[8,3] * mpcLambda[5,8]);
    mpcLambda[4,4] := (matQ[4,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[5,1]) + (matA[2,4] * mpcLambda[5,2]) + (matA[3,4] * mpcLambda[5,3]) + (matA[4,4] * mpcLambda[5,4]) + (matA[5,4] * mpcLambda[5,5]) + (matA[6,4] * mpcLambda[5,6]) + (matA[7,4] * mpcLambda[5,7]) + (matA[8,4] * mpcLambda[5,8]);
    mpcLambda[4,5] := (matQ[5,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[5,1]) + (matA[2,5] * mpcLambda[5,2]) + (matA[3,5] * mpcLambda[5,3]) + (matA[4,5] * mpcLambda[5,4]) + (matA[5,5] * mpcLambda[5,5]) + (matA[6,5] * mpcLambda[5,6]) + (matA[7,5] * mpcLambda[5,7]) + (matA[8,5] * mpcLambda[5,8]);
    mpcLambda[4,6] := (matQ[6,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[5,1]) + (matA[2,6] * mpcLambda[5,2]) + (matA[3,6] * mpcLambda[5,3]) + (matA[4,6] * mpcLambda[5,4]) + (matA[5,6] * mpcLambda[5,5]) + (matA[6,6] * mpcLambda[5,6]) + (matA[7,6] * mpcLambda[5,7]) + (matA[8,6] * mpcLambda[5,8]);
    mpcLambda[4,7] := (matQ[7,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[5,1]) + (matA[2,7] * mpcLambda[5,2]) + (matA[3,7] * mpcLambda[5,3]) + (matA[4,7] * mpcLambda[5,4]) + (matA[5,7] * mpcLambda[5,5]) + (matA[6,7] * mpcLambda[5,6]) + (matA[7,7] * mpcLambda[5,7]) + (matA[8,7] * mpcLambda[5,8]);
    mpcLambda[4,8] := (matQ[8,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[4,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[5,1]) + (matA[2,8] * mpcLambda[5,2]) + (matA[3,8] * mpcLambda[5,3]) + (matA[4,8] * mpcLambda[5,4]) + (matA[5,8] * mpcLambda[5,5]) + (matA[6,8] * mpcLambda[5,6]) + (matA[7,8] * mpcLambda[5,7]) + (matA[8,8] * mpcLambda[5,8]);
    (* Adjoint Step k = 3 *)
    mpcLambda[3,1] := (matQ[1,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[4,1]) + (matA[2,1] * mpcLambda[4,2]) + (matA[3,1] * mpcLambda[4,3]) + (matA[4,1] * mpcLambda[4,4]) + (matA[5,1] * mpcLambda[4,5]) + (matA[6,1] * mpcLambda[4,6]) + (matA[7,1] * mpcLambda[4,7]) + (matA[8,1] * mpcLambda[4,8]);
    mpcLambda[3,2] := (matQ[2,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[4,1]) + (matA[2,2] * mpcLambda[4,2]) + (matA[3,2] * mpcLambda[4,3]) + (matA[4,2] * mpcLambda[4,4]) + (matA[5,2] * mpcLambda[4,5]) + (matA[6,2] * mpcLambda[4,6]) + (matA[7,2] * mpcLambda[4,7]) + (matA[8,2] * mpcLambda[4,8]);
    mpcLambda[3,3] := (matQ[3,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[4,1]) + (matA[2,3] * mpcLambda[4,2]) + (matA[3,3] * mpcLambda[4,3]) + (matA[4,3] * mpcLambda[4,4]) + (matA[5,3] * mpcLambda[4,5]) + (matA[6,3] * mpcLambda[4,6]) + (matA[7,3] * mpcLambda[4,7]) + (matA[8,3] * mpcLambda[4,8]);
    mpcLambda[3,4] := (matQ[4,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[4,1]) + (matA[2,4] * mpcLambda[4,2]) + (matA[3,4] * mpcLambda[4,3]) + (matA[4,4] * mpcLambda[4,4]) + (matA[5,4] * mpcLambda[4,5]) + (matA[6,4] * mpcLambda[4,6]) + (matA[7,4] * mpcLambda[4,7]) + (matA[8,4] * mpcLambda[4,8]);
    mpcLambda[3,5] := (matQ[5,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[4,1]) + (matA[2,5] * mpcLambda[4,2]) + (matA[3,5] * mpcLambda[4,3]) + (matA[4,5] * mpcLambda[4,4]) + (matA[5,5] * mpcLambda[4,5]) + (matA[6,5] * mpcLambda[4,6]) + (matA[7,5] * mpcLambda[4,7]) + (matA[8,5] * mpcLambda[4,8]);
    mpcLambda[3,6] := (matQ[6,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[4,1]) + (matA[2,6] * mpcLambda[4,2]) + (matA[3,6] * mpcLambda[4,3]) + (matA[4,6] * mpcLambda[4,4]) + (matA[5,6] * mpcLambda[4,5]) + (matA[6,6] * mpcLambda[4,6]) + (matA[7,6] * mpcLambda[4,7]) + (matA[8,6] * mpcLambda[4,8]);
    mpcLambda[3,7] := (matQ[7,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[4,1]) + (matA[2,7] * mpcLambda[4,2]) + (matA[3,7] * mpcLambda[4,3]) + (matA[4,7] * mpcLambda[4,4]) + (matA[5,7] * mpcLambda[4,5]) + (matA[6,7] * mpcLambda[4,6]) + (matA[7,7] * mpcLambda[4,7]) + (matA[8,7] * mpcLambda[4,8]);
    mpcLambda[3,8] := (matQ[8,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[3,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[4,1]) + (matA[2,8] * mpcLambda[4,2]) + (matA[3,8] * mpcLambda[4,3]) + (matA[4,8] * mpcLambda[4,4]) + (matA[5,8] * mpcLambda[4,5]) + (matA[6,8] * mpcLambda[4,6]) + (matA[7,8] * mpcLambda[4,7]) + (matA[8,8] * mpcLambda[4,8]);
    (* Adjoint Step k = 2 *)
    mpcLambda[2,1] := (matQ[1,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[3,1]) + (matA[2,1] * mpcLambda[3,2]) + (matA[3,1] * mpcLambda[3,3]) + (matA[4,1] * mpcLambda[3,4]) + (matA[5,1] * mpcLambda[3,5]) + (matA[6,1] * mpcLambda[3,6]) + (matA[7,1] * mpcLambda[3,7]) + (matA[8,1] * mpcLambda[3,8]);
    mpcLambda[2,2] := (matQ[2,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[3,1]) + (matA[2,2] * mpcLambda[3,2]) + (matA[3,2] * mpcLambda[3,3]) + (matA[4,2] * mpcLambda[3,4]) + (matA[5,2] * mpcLambda[3,5]) + (matA[6,2] * mpcLambda[3,6]) + (matA[7,2] * mpcLambda[3,7]) + (matA[8,2] * mpcLambda[3,8]);
    mpcLambda[2,3] := (matQ[3,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[3,1]) + (matA[2,3] * mpcLambda[3,2]) + (matA[3,3] * mpcLambda[3,3]) + (matA[4,3] * mpcLambda[3,4]) + (matA[5,3] * mpcLambda[3,5]) + (matA[6,3] * mpcLambda[3,6]) + (matA[7,3] * mpcLambda[3,7]) + (matA[8,3] * mpcLambda[3,8]);
    mpcLambda[2,4] := (matQ[4,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[3,1]) + (matA[2,4] * mpcLambda[3,2]) + (matA[3,4] * mpcLambda[3,3]) + (matA[4,4] * mpcLambda[3,4]) + (matA[5,4] * mpcLambda[3,5]) + (matA[6,4] * mpcLambda[3,6]) + (matA[7,4] * mpcLambda[3,7]) + (matA[8,4] * mpcLambda[3,8]);
    mpcLambda[2,5] := (matQ[5,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[3,1]) + (matA[2,5] * mpcLambda[3,2]) + (matA[3,5] * mpcLambda[3,3]) + (matA[4,5] * mpcLambda[3,4]) + (matA[5,5] * mpcLambda[3,5]) + (matA[6,5] * mpcLambda[3,6]) + (matA[7,5] * mpcLambda[3,7]) + (matA[8,5] * mpcLambda[3,8]);
    mpcLambda[2,6] := (matQ[6,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[3,1]) + (matA[2,6] * mpcLambda[3,2]) + (matA[3,6] * mpcLambda[3,3]) + (matA[4,6] * mpcLambda[3,4]) + (matA[5,6] * mpcLambda[3,5]) + (matA[6,6] * mpcLambda[3,6]) + (matA[7,6] * mpcLambda[3,7]) + (matA[8,6] * mpcLambda[3,8]);
    mpcLambda[2,7] := (matQ[7,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[3,1]) + (matA[2,7] * mpcLambda[3,2]) + (matA[3,7] * mpcLambda[3,3]) + (matA[4,7] * mpcLambda[3,4]) + (matA[5,7] * mpcLambda[3,5]) + (matA[6,7] * mpcLambda[3,6]) + (matA[7,7] * mpcLambda[3,7]) + (matA[8,7] * mpcLambda[3,8]);
    mpcLambda[2,8] := (matQ[8,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[2,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[3,1]) + (matA[2,8] * mpcLambda[3,2]) + (matA[3,8] * mpcLambda[3,3]) + (matA[4,8] * mpcLambda[3,4]) + (matA[5,8] * mpcLambda[3,5]) + (matA[6,8] * mpcLambda[3,6]) + (matA[7,8] * mpcLambda[3,7]) + (matA[8,8] * mpcLambda[3,8]);
    (* Adjoint Step k = 1 *)
    mpcLambda[1,1] := (matQ[1,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[2,1]) + (matA[2,1] * mpcLambda[2,2]) + (matA[3,1] * mpcLambda[2,3]) + (matA[4,1] * mpcLambda[2,4]) + (matA[5,1] * mpcLambda[2,5]) + (matA[6,1] * mpcLambda[2,6]) + (matA[7,1] * mpcLambda[2,7]) + (matA[8,1] * mpcLambda[2,8]);
    mpcLambda[1,2] := (matQ[2,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[2,1]) + (matA[2,2] * mpcLambda[2,2]) + (matA[3,2] * mpcLambda[2,3]) + (matA[4,2] * mpcLambda[2,4]) + (matA[5,2] * mpcLambda[2,5]) + (matA[6,2] * mpcLambda[2,6]) + (matA[7,2] * mpcLambda[2,7]) + (matA[8,2] * mpcLambda[2,8]);
    mpcLambda[1,3] := (matQ[3,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[2,1]) + (matA[2,3] * mpcLambda[2,2]) + (matA[3,3] * mpcLambda[2,3]) + (matA[4,3] * mpcLambda[2,4]) + (matA[5,3] * mpcLambda[2,5]) + (matA[6,3] * mpcLambda[2,6]) + (matA[7,3] * mpcLambda[2,7]) + (matA[8,3] * mpcLambda[2,8]);
    mpcLambda[1,4] := (matQ[4,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[2,1]) + (matA[2,4] * mpcLambda[2,2]) + (matA[3,4] * mpcLambda[2,3]) + (matA[4,4] * mpcLambda[2,4]) + (matA[5,4] * mpcLambda[2,5]) + (matA[6,4] * mpcLambda[2,6]) + (matA[7,4] * mpcLambda[2,7]) + (matA[8,4] * mpcLambda[2,8]);
    mpcLambda[1,5] := (matQ[5,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[2,1]) + (matA[2,5] * mpcLambda[2,2]) + (matA[3,5] * mpcLambda[2,3]) + (matA[4,5] * mpcLambda[2,4]) + (matA[5,5] * mpcLambda[2,5]) + (matA[6,5] * mpcLambda[2,6]) + (matA[7,5] * mpcLambda[2,7]) + (matA[8,5] * mpcLambda[2,8]);
    mpcLambda[1,6] := (matQ[6,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[2,1]) + (matA[2,6] * mpcLambda[2,2]) + (matA[3,6] * mpcLambda[2,3]) + (matA[4,6] * mpcLambda[2,4]) + (matA[5,6] * mpcLambda[2,5]) + (matA[6,6] * mpcLambda[2,6]) + (matA[7,6] * mpcLambda[2,7]) + (matA[8,6] * mpcLambda[2,8]);
    mpcLambda[1,7] := (matQ[7,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[2,1]) + (matA[2,7] * mpcLambda[2,2]) + (matA[3,7] * mpcLambda[2,3]) + (matA[4,7] * mpcLambda[2,4]) + (matA[5,7] * mpcLambda[2,5]) + (matA[6,7] * mpcLambda[2,6]) + (matA[7,7] * mpcLambda[2,7]) + (matA[8,7] * mpcLambda[2,8]);
    mpcLambda[1,8] := (matQ[8,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[1,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[2,1]) + (matA[2,8] * mpcLambda[2,2]) + (matA[3,8] * mpcLambda[2,3]) + (matA[4,8] * mpcLambda[2,4]) + (matA[5,8] * mpcLambda[2,5]) + (matA[6,8] * mpcLambda[2,6]) + (matA[7,8] * mpcLambda[2,7]) + (matA[8,8] * mpcLambda[2,8]);
    (* Adjoint Step k = 0 *)
    mpcLambda[0,1] := (matQ[1,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,1] * mpcLambda[1,1]) + (matA[2,1] * mpcLambda[1,2]) + (matA[3,1] * mpcLambda[1,3]) + (matA[4,1] * mpcLambda[1,4]) + (matA[5,1] * mpcLambda[1,5]) + (matA[6,1] * mpcLambda[1,6]) + (matA[7,1] * mpcLambda[1,7]) + (matA[8,1] * mpcLambda[1,8]);
    mpcLambda[0,2] := (matQ[2,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,2] * mpcLambda[1,1]) + (matA[2,2] * mpcLambda[1,2]) + (matA[3,2] * mpcLambda[1,3]) + (matA[4,2] * mpcLambda[1,4]) + (matA[5,2] * mpcLambda[1,5]) + (matA[6,2] * mpcLambda[1,6]) + (matA[7,2] * mpcLambda[1,7]) + (matA[8,2] * mpcLambda[1,8]);
    mpcLambda[0,3] := (matQ[3,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,3] * mpcLambda[1,1]) + (matA[2,3] * mpcLambda[1,2]) + (matA[3,3] * mpcLambda[1,3]) + (matA[4,3] * mpcLambda[1,4]) + (matA[5,3] * mpcLambda[1,5]) + (matA[6,3] * mpcLambda[1,6]) + (matA[7,3] * mpcLambda[1,7]) + (matA[8,3] * mpcLambda[1,8]);
    mpcLambda[0,4] := (matQ[4,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,4] * mpcLambda[1,1]) + (matA[2,4] * mpcLambda[1,2]) + (matA[3,4] * mpcLambda[1,3]) + (matA[4,4] * mpcLambda[1,4]) + (matA[5,4] * mpcLambda[1,5]) + (matA[6,4] * mpcLambda[1,6]) + (matA[7,4] * mpcLambda[1,7]) + (matA[8,4] * mpcLambda[1,8]);
    mpcLambda[0,5] := (matQ[5,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,5] * mpcLambda[1,1]) + (matA[2,5] * mpcLambda[1,2]) + (matA[3,5] * mpcLambda[1,3]) + (matA[4,5] * mpcLambda[1,4]) + (matA[5,5] * mpcLambda[1,5]) + (matA[6,5] * mpcLambda[1,6]) + (matA[7,5] * mpcLambda[1,7]) + (matA[8,5] * mpcLambda[1,8]);
    mpcLambda[0,6] := (matQ[6,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,6] * mpcLambda[1,1]) + (matA[2,6] * mpcLambda[1,2]) + (matA[3,6] * mpcLambda[1,3]) + (matA[4,6] * mpcLambda[1,4]) + (matA[5,6] * mpcLambda[1,5]) + (matA[6,6] * mpcLambda[1,6]) + (matA[7,6] * mpcLambda[1,7]) + (matA[8,6] * mpcLambda[1,8]);
    mpcLambda[0,7] := (matQ[7,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,7] * mpcLambda[1,1]) + (matA[2,7] * mpcLambda[1,2]) + (matA[3,7] * mpcLambda[1,3]) + (matA[4,7] * mpcLambda[1,4]) + (matA[5,7] * mpcLambda[1,5]) + (matA[6,7] * mpcLambda[1,6]) + (matA[7,7] * mpcLambda[1,7]) + (matA[8,7] * mpcLambda[1,8]);
    mpcLambda[0,8] := (matQ[8,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[0,8] - vecX_ref[8]))
                     + (matA[1,8] * mpcLambda[1,1]) + (matA[2,8] * mpcLambda[1,2]) + (matA[3,8] * mpcLambda[1,3]) + (matA[4,8] * mpcLambda[1,4]) + (matA[5,8] * mpcLambda[1,5]) + (matA[6,8] * mpcLambda[1,6]) + (matA[7,8] * mpcLambda[1,7]) + (matA[8,8] * mpcLambda[1,8]);

    (* Control Gradient Evaluation & Projected Gradient Step k = 0..7: gradU = R*u + B^T*lambda[k+1] *)
    (* Gradient & Box Projection at Horizon Step k = 0 *)
    mpcGradU[0,1] := (matR[1,1] * mpcU[0,1]) + (matR[1,2] * mpcU[0,2]) + (matR[1,3] * mpcU[0,3]) + (matR[1,4] * mpcU[0,4])
                     + (matB[1,1] * mpcLambda[1,1]) + (matB[2,1] * mpcLambda[1,2]) + (matB[3,1] * mpcLambda[1,3]) + (matB[4,1] * mpcLambda[1,4]) + (matB[5,1] * mpcLambda[1,5]) + (matB[6,1] * mpcLambda[1,6]) + (matB[7,1] * mpcLambda[1,7]) + (matB[8,1] * mpcLambda[1,8]);
    mpcU[0,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[0,1] - (rMPC_PGD_Alpha * mpcGradU[0,1])));
    mpcGradU[0,2] := (matR[2,1] * mpcU[0,1]) + (matR[2,2] * mpcU[0,2]) + (matR[2,3] * mpcU[0,3]) + (matR[2,4] * mpcU[0,4])
                     + (matB[1,2] * mpcLambda[1,1]) + (matB[2,2] * mpcLambda[1,2]) + (matB[3,2] * mpcLambda[1,3]) + (matB[4,2] * mpcLambda[1,4]) + (matB[5,2] * mpcLambda[1,5]) + (matB[6,2] * mpcLambda[1,6]) + (matB[7,2] * mpcLambda[1,7]) + (matB[8,2] * mpcLambda[1,8]);
    mpcU[0,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[0,2] - (rMPC_PGD_Alpha * mpcGradU[0,2])));
    mpcGradU[0,3] := (matR[3,1] * mpcU[0,1]) + (matR[3,2] * mpcU[0,2]) + (matR[3,3] * mpcU[0,3]) + (matR[3,4] * mpcU[0,4])
                     + (matB[1,3] * mpcLambda[1,1]) + (matB[2,3] * mpcLambda[1,2]) + (matB[3,3] * mpcLambda[1,3]) + (matB[4,3] * mpcLambda[1,4]) + (matB[5,3] * mpcLambda[1,5]) + (matB[6,3] * mpcLambda[1,6]) + (matB[7,3] * mpcLambda[1,7]) + (matB[8,3] * mpcLambda[1,8]);
    mpcU[0,3] := MAX(0.0, MIN(2500.0, mpcU[0,3] - (rMPC_PGD_Alpha * mpcGradU[0,3])));
    mpcGradU[0,4] := (matR[4,1] * mpcU[0,1]) + (matR[4,2] * mpcU[0,2]) + (matR[4,3] * mpcU[0,3]) + (matR[4,4] * mpcU[0,4])
                     + (matB[1,4] * mpcLambda[1,1]) + (matB[2,4] * mpcLambda[1,2]) + (matB[3,4] * mpcLambda[1,3]) + (matB[4,4] * mpcLambda[1,4]) + (matB[5,4] * mpcLambda[1,5]) + (matB[6,4] * mpcLambda[1,6]) + (matB[7,4] * mpcLambda[1,7]) + (matB[8,4] * mpcLambda[1,8]);
    mpcU[0,4] := MAX(0.0, MIN(100.0, mpcU[0,4] - (rMPC_PGD_Alpha * mpcGradU[0,4])));
    (* Gradient & Box Projection at Horizon Step k = 1 *)
    mpcGradU[1,1] := (matR[1,1] * mpcU[1,1]) + (matR[1,2] * mpcU[1,2]) + (matR[1,3] * mpcU[1,3]) + (matR[1,4] * mpcU[1,4])
                     + (matB[1,1] * mpcLambda[2,1]) + (matB[2,1] * mpcLambda[2,2]) + (matB[3,1] * mpcLambda[2,3]) + (matB[4,1] * mpcLambda[2,4]) + (matB[5,1] * mpcLambda[2,5]) + (matB[6,1] * mpcLambda[2,6]) + (matB[7,1] * mpcLambda[2,7]) + (matB[8,1] * mpcLambda[2,8]);
    mpcU[1,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[1,1] - (rMPC_PGD_Alpha * mpcGradU[1,1])));
    mpcGradU[1,2] := (matR[2,1] * mpcU[1,1]) + (matR[2,2] * mpcU[1,2]) + (matR[2,3] * mpcU[1,3]) + (matR[2,4] * mpcU[1,4])
                     + (matB[1,2] * mpcLambda[2,1]) + (matB[2,2] * mpcLambda[2,2]) + (matB[3,2] * mpcLambda[2,3]) + (matB[4,2] * mpcLambda[2,4]) + (matB[5,2] * mpcLambda[2,5]) + (matB[6,2] * mpcLambda[2,6]) + (matB[7,2] * mpcLambda[2,7]) + (matB[8,2] * mpcLambda[2,8]);
    mpcU[1,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[1,2] - (rMPC_PGD_Alpha * mpcGradU[1,2])));
    mpcGradU[1,3] := (matR[3,1] * mpcU[1,1]) + (matR[3,2] * mpcU[1,2]) + (matR[3,3] * mpcU[1,3]) + (matR[3,4] * mpcU[1,4])
                     + (matB[1,3] * mpcLambda[2,1]) + (matB[2,3] * mpcLambda[2,2]) + (matB[3,3] * mpcLambda[2,3]) + (matB[4,3] * mpcLambda[2,4]) + (matB[5,3] * mpcLambda[2,5]) + (matB[6,3] * mpcLambda[2,6]) + (matB[7,3] * mpcLambda[2,7]) + (matB[8,3] * mpcLambda[2,8]);
    mpcU[1,3] := MAX(0.0, MIN(2500.0, mpcU[1,3] - (rMPC_PGD_Alpha * mpcGradU[1,3])));
    mpcGradU[1,4] := (matR[4,1] * mpcU[1,1]) + (matR[4,2] * mpcU[1,2]) + (matR[4,3] * mpcU[1,3]) + (matR[4,4] * mpcU[1,4])
                     + (matB[1,4] * mpcLambda[2,1]) + (matB[2,4] * mpcLambda[2,2]) + (matB[3,4] * mpcLambda[2,3]) + (matB[4,4] * mpcLambda[2,4]) + (matB[5,4] * mpcLambda[2,5]) + (matB[6,4] * mpcLambda[2,6]) + (matB[7,4] * mpcLambda[2,7]) + (matB[8,4] * mpcLambda[2,8]);
    mpcU[1,4] := MAX(0.0, MIN(100.0, mpcU[1,4] - (rMPC_PGD_Alpha * mpcGradU[1,4])));
    (* Gradient & Box Projection at Horizon Step k = 2 *)
    mpcGradU[2,1] := (matR[1,1] * mpcU[2,1]) + (matR[1,2] * mpcU[2,2]) + (matR[1,3] * mpcU[2,3]) + (matR[1,4] * mpcU[2,4])
                     + (matB[1,1] * mpcLambda[3,1]) + (matB[2,1] * mpcLambda[3,2]) + (matB[3,1] * mpcLambda[3,3]) + (matB[4,1] * mpcLambda[3,4]) + (matB[5,1] * mpcLambda[3,5]) + (matB[6,1] * mpcLambda[3,6]) + (matB[7,1] * mpcLambda[3,7]) + (matB[8,1] * mpcLambda[3,8]);
    mpcU[2,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[2,1] - (rMPC_PGD_Alpha * mpcGradU[2,1])));
    mpcGradU[2,2] := (matR[2,1] * mpcU[2,1]) + (matR[2,2] * mpcU[2,2]) + (matR[2,3] * mpcU[2,3]) + (matR[2,4] * mpcU[2,4])
                     + (matB[1,2] * mpcLambda[3,1]) + (matB[2,2] * mpcLambda[3,2]) + (matB[3,2] * mpcLambda[3,3]) + (matB[4,2] * mpcLambda[3,4]) + (matB[5,2] * mpcLambda[3,5]) + (matB[6,2] * mpcLambda[3,6]) + (matB[7,2] * mpcLambda[3,7]) + (matB[8,2] * mpcLambda[3,8]);
    mpcU[2,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[2,2] - (rMPC_PGD_Alpha * mpcGradU[2,2])));
    mpcGradU[2,3] := (matR[3,1] * mpcU[2,1]) + (matR[3,2] * mpcU[2,2]) + (matR[3,3] * mpcU[2,3]) + (matR[3,4] * mpcU[2,4])
                     + (matB[1,3] * mpcLambda[3,1]) + (matB[2,3] * mpcLambda[3,2]) + (matB[3,3] * mpcLambda[3,3]) + (matB[4,3] * mpcLambda[3,4]) + (matB[5,3] * mpcLambda[3,5]) + (matB[6,3] * mpcLambda[3,6]) + (matB[7,3] * mpcLambda[3,7]) + (matB[8,3] * mpcLambda[3,8]);
    mpcU[2,3] := MAX(0.0, MIN(2500.0, mpcU[2,3] - (rMPC_PGD_Alpha * mpcGradU[2,3])));
    mpcGradU[2,4] := (matR[4,1] * mpcU[2,1]) + (matR[4,2] * mpcU[2,2]) + (matR[4,3] * mpcU[2,3]) + (matR[4,4] * mpcU[2,4])
                     + (matB[1,4] * mpcLambda[3,1]) + (matB[2,4] * mpcLambda[3,2]) + (matB[3,4] * mpcLambda[3,3]) + (matB[4,4] * mpcLambda[3,4]) + (matB[5,4] * mpcLambda[3,5]) + (matB[6,4] * mpcLambda[3,6]) + (matB[7,4] * mpcLambda[3,7]) + (matB[8,4] * mpcLambda[3,8]);
    mpcU[2,4] := MAX(0.0, MIN(100.0, mpcU[2,4] - (rMPC_PGD_Alpha * mpcGradU[2,4])));
    (* Gradient & Box Projection at Horizon Step k = 3 *)
    mpcGradU[3,1] := (matR[1,1] * mpcU[3,1]) + (matR[1,2] * mpcU[3,2]) + (matR[1,3] * mpcU[3,3]) + (matR[1,4] * mpcU[3,4])
                     + (matB[1,1] * mpcLambda[4,1]) + (matB[2,1] * mpcLambda[4,2]) + (matB[3,1] * mpcLambda[4,3]) + (matB[4,1] * mpcLambda[4,4]) + (matB[5,1] * mpcLambda[4,5]) + (matB[6,1] * mpcLambda[4,6]) + (matB[7,1] * mpcLambda[4,7]) + (matB[8,1] * mpcLambda[4,8]);
    mpcU[3,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[3,1] - (rMPC_PGD_Alpha * mpcGradU[3,1])));
    mpcGradU[3,2] := (matR[2,1] * mpcU[3,1]) + (matR[2,2] * mpcU[3,2]) + (matR[2,3] * mpcU[3,3]) + (matR[2,4] * mpcU[3,4])
                     + (matB[1,2] * mpcLambda[4,1]) + (matB[2,2] * mpcLambda[4,2]) + (matB[3,2] * mpcLambda[4,3]) + (matB[4,2] * mpcLambda[4,4]) + (matB[5,2] * mpcLambda[4,5]) + (matB[6,2] * mpcLambda[4,6]) + (matB[7,2] * mpcLambda[4,7]) + (matB[8,2] * mpcLambda[4,8]);
    mpcU[3,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[3,2] - (rMPC_PGD_Alpha * mpcGradU[3,2])));
    mpcGradU[3,3] := (matR[3,1] * mpcU[3,1]) + (matR[3,2] * mpcU[3,2]) + (matR[3,3] * mpcU[3,3]) + (matR[3,4] * mpcU[3,4])
                     + (matB[1,3] * mpcLambda[4,1]) + (matB[2,3] * mpcLambda[4,2]) + (matB[3,3] * mpcLambda[4,3]) + (matB[4,3] * mpcLambda[4,4]) + (matB[5,3] * mpcLambda[4,5]) + (matB[6,3] * mpcLambda[4,6]) + (matB[7,3] * mpcLambda[4,7]) + (matB[8,3] * mpcLambda[4,8]);
    mpcU[3,3] := MAX(0.0, MIN(2500.0, mpcU[3,3] - (rMPC_PGD_Alpha * mpcGradU[3,3])));
    mpcGradU[3,4] := (matR[4,1] * mpcU[3,1]) + (matR[4,2] * mpcU[3,2]) + (matR[4,3] * mpcU[3,3]) + (matR[4,4] * mpcU[3,4])
                     + (matB[1,4] * mpcLambda[4,1]) + (matB[2,4] * mpcLambda[4,2]) + (matB[3,4] * mpcLambda[4,3]) + (matB[4,4] * mpcLambda[4,4]) + (matB[5,4] * mpcLambda[4,5]) + (matB[6,4] * mpcLambda[4,6]) + (matB[7,4] * mpcLambda[4,7]) + (matB[8,4] * mpcLambda[4,8]);
    mpcU[3,4] := MAX(0.0, MIN(100.0, mpcU[3,4] - (rMPC_PGD_Alpha * mpcGradU[3,4])));
    (* Gradient & Box Projection at Horizon Step k = 4 *)
    mpcGradU[4,1] := (matR[1,1] * mpcU[4,1]) + (matR[1,2] * mpcU[4,2]) + (matR[1,3] * mpcU[4,3]) + (matR[1,4] * mpcU[4,4])
                     + (matB[1,1] * mpcLambda[5,1]) + (matB[2,1] * mpcLambda[5,2]) + (matB[3,1] * mpcLambda[5,3]) + (matB[4,1] * mpcLambda[5,4]) + (matB[5,1] * mpcLambda[5,5]) + (matB[6,1] * mpcLambda[5,6]) + (matB[7,1] * mpcLambda[5,7]) + (matB[8,1] * mpcLambda[5,8]);
    mpcU[4,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[4,1] - (rMPC_PGD_Alpha * mpcGradU[4,1])));
    mpcGradU[4,2] := (matR[2,1] * mpcU[4,1]) + (matR[2,2] * mpcU[4,2]) + (matR[2,3] * mpcU[4,3]) + (matR[2,4] * mpcU[4,4])
                     + (matB[1,2] * mpcLambda[5,1]) + (matB[2,2] * mpcLambda[5,2]) + (matB[3,2] * mpcLambda[5,3]) + (matB[4,2] * mpcLambda[5,4]) + (matB[5,2] * mpcLambda[5,5]) + (matB[6,2] * mpcLambda[5,6]) + (matB[7,2] * mpcLambda[5,7]) + (matB[8,2] * mpcLambda[5,8]);
    mpcU[4,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[4,2] - (rMPC_PGD_Alpha * mpcGradU[4,2])));
    mpcGradU[4,3] := (matR[3,1] * mpcU[4,1]) + (matR[3,2] * mpcU[4,2]) + (matR[3,3] * mpcU[4,3]) + (matR[3,4] * mpcU[4,4])
                     + (matB[1,3] * mpcLambda[5,1]) + (matB[2,3] * mpcLambda[5,2]) + (matB[3,3] * mpcLambda[5,3]) + (matB[4,3] * mpcLambda[5,4]) + (matB[5,3] * mpcLambda[5,5]) + (matB[6,3] * mpcLambda[5,6]) + (matB[7,3] * mpcLambda[5,7]) + (matB[8,3] * mpcLambda[5,8]);
    mpcU[4,3] := MAX(0.0, MIN(2500.0, mpcU[4,3] - (rMPC_PGD_Alpha * mpcGradU[4,3])));
    mpcGradU[4,4] := (matR[4,1] * mpcU[4,1]) + (matR[4,2] * mpcU[4,2]) + (matR[4,3] * mpcU[4,3]) + (matR[4,4] * mpcU[4,4])
                     + (matB[1,4] * mpcLambda[5,1]) + (matB[2,4] * mpcLambda[5,2]) + (matB[3,4] * mpcLambda[5,3]) + (matB[4,4] * mpcLambda[5,4]) + (matB[5,4] * mpcLambda[5,5]) + (matB[6,4] * mpcLambda[5,6]) + (matB[7,4] * mpcLambda[5,7]) + (matB[8,4] * mpcLambda[5,8]);
    mpcU[4,4] := MAX(0.0, MIN(100.0, mpcU[4,4] - (rMPC_PGD_Alpha * mpcGradU[4,4])));
    (* Gradient & Box Projection at Horizon Step k = 5 *)
    mpcGradU[5,1] := (matR[1,1] * mpcU[5,1]) + (matR[1,2] * mpcU[5,2]) + (matR[1,3] * mpcU[5,3]) + (matR[1,4] * mpcU[5,4])
                     + (matB[1,1] * mpcLambda[6,1]) + (matB[2,1] * mpcLambda[6,2]) + (matB[3,1] * mpcLambda[6,3]) + (matB[4,1] * mpcLambda[6,4]) + (matB[5,1] * mpcLambda[6,5]) + (matB[6,1] * mpcLambda[6,6]) + (matB[7,1] * mpcLambda[6,7]) + (matB[8,1] * mpcLambda[6,8]);
    mpcU[5,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[5,1] - (rMPC_PGD_Alpha * mpcGradU[5,1])));
    mpcGradU[5,2] := (matR[2,1] * mpcU[5,1]) + (matR[2,2] * mpcU[5,2]) + (matR[2,3] * mpcU[5,3]) + (matR[2,4] * mpcU[5,4])
                     + (matB[1,2] * mpcLambda[6,1]) + (matB[2,2] * mpcLambda[6,2]) + (matB[3,2] * mpcLambda[6,3]) + (matB[4,2] * mpcLambda[6,4]) + (matB[5,2] * mpcLambda[6,5]) + (matB[6,2] * mpcLambda[6,6]) + (matB[7,2] * mpcLambda[6,7]) + (matB[8,2] * mpcLambda[6,8]);
    mpcU[5,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[5,2] - (rMPC_PGD_Alpha * mpcGradU[5,2])));
    mpcGradU[5,3] := (matR[3,1] * mpcU[5,1]) + (matR[3,2] * mpcU[5,2]) + (matR[3,3] * mpcU[5,3]) + (matR[3,4] * mpcU[5,4])
                     + (matB[1,3] * mpcLambda[6,1]) + (matB[2,3] * mpcLambda[6,2]) + (matB[3,3] * mpcLambda[6,3]) + (matB[4,3] * mpcLambda[6,4]) + (matB[5,3] * mpcLambda[6,5]) + (matB[6,3] * mpcLambda[6,6]) + (matB[7,3] * mpcLambda[6,7]) + (matB[8,3] * mpcLambda[6,8]);
    mpcU[5,3] := MAX(0.0, MIN(2500.0, mpcU[5,3] - (rMPC_PGD_Alpha * mpcGradU[5,3])));
    mpcGradU[5,4] := (matR[4,1] * mpcU[5,1]) + (matR[4,2] * mpcU[5,2]) + (matR[4,3] * mpcU[5,3]) + (matR[4,4] * mpcU[5,4])
                     + (matB[1,4] * mpcLambda[6,1]) + (matB[2,4] * mpcLambda[6,2]) + (matB[3,4] * mpcLambda[6,3]) + (matB[4,4] * mpcLambda[6,4]) + (matB[5,4] * mpcLambda[6,5]) + (matB[6,4] * mpcLambda[6,6]) + (matB[7,4] * mpcLambda[6,7]) + (matB[8,4] * mpcLambda[6,8]);
    mpcU[5,4] := MAX(0.0, MIN(100.0, mpcU[5,4] - (rMPC_PGD_Alpha * mpcGradU[5,4])));
    (* Gradient & Box Projection at Horizon Step k = 6 *)
    mpcGradU[6,1] := (matR[1,1] * mpcU[6,1]) + (matR[1,2] * mpcU[6,2]) + (matR[1,3] * mpcU[6,3]) + (matR[1,4] * mpcU[6,4])
                     + (matB[1,1] * mpcLambda[7,1]) + (matB[2,1] * mpcLambda[7,2]) + (matB[3,1] * mpcLambda[7,3]) + (matB[4,1] * mpcLambda[7,4]) + (matB[5,1] * mpcLambda[7,5]) + (matB[6,1] * mpcLambda[7,6]) + (matB[7,1] * mpcLambda[7,7]) + (matB[8,1] * mpcLambda[7,8]);
    mpcU[6,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[6,1] - (rMPC_PGD_Alpha * mpcGradU[6,1])));
    mpcGradU[6,2] := (matR[2,1] * mpcU[6,1]) + (matR[2,2] * mpcU[6,2]) + (matR[2,3] * mpcU[6,3]) + (matR[2,4] * mpcU[6,4])
                     + (matB[1,2] * mpcLambda[7,1]) + (matB[2,2] * mpcLambda[7,2]) + (matB[3,2] * mpcLambda[7,3]) + (matB[4,2] * mpcLambda[7,4]) + (matB[5,2] * mpcLambda[7,5]) + (matB[6,2] * mpcLambda[7,6]) + (matB[7,2] * mpcLambda[7,7]) + (matB[8,2] * mpcLambda[7,8]);
    mpcU[6,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[6,2] - (rMPC_PGD_Alpha * mpcGradU[6,2])));
    mpcGradU[6,3] := (matR[3,1] * mpcU[6,1]) + (matR[3,2] * mpcU[6,2]) + (matR[3,3] * mpcU[6,3]) + (matR[3,4] * mpcU[6,4])
                     + (matB[1,3] * mpcLambda[7,1]) + (matB[2,3] * mpcLambda[7,2]) + (matB[3,3] * mpcLambda[7,3]) + (matB[4,3] * mpcLambda[7,4]) + (matB[5,3] * mpcLambda[7,5]) + (matB[6,3] * mpcLambda[7,6]) + (matB[7,3] * mpcLambda[7,7]) + (matB[8,3] * mpcLambda[7,8]);
    mpcU[6,3] := MAX(0.0, MIN(2500.0, mpcU[6,3] - (rMPC_PGD_Alpha * mpcGradU[6,3])));
    mpcGradU[6,4] := (matR[4,1] * mpcU[6,1]) + (matR[4,2] * mpcU[6,2]) + (matR[4,3] * mpcU[6,3]) + (matR[4,4] * mpcU[6,4])
                     + (matB[1,4] * mpcLambda[7,1]) + (matB[2,4] * mpcLambda[7,2]) + (matB[3,4] * mpcLambda[7,3]) + (matB[4,4] * mpcLambda[7,4]) + (matB[5,4] * mpcLambda[7,5]) + (matB[6,4] * mpcLambda[7,6]) + (matB[7,4] * mpcLambda[7,7]) + (matB[8,4] * mpcLambda[7,8]);
    mpcU[6,4] := MAX(0.0, MIN(100.0, mpcU[6,4] - (rMPC_PGD_Alpha * mpcGradU[6,4])));
    (* Gradient & Box Projection at Horizon Step k = 7 *)
    mpcGradU[7,1] := (matR[1,1] * mpcU[7,1]) + (matR[1,2] * mpcU[7,2]) + (matR[1,3] * mpcU[7,3]) + (matR[1,4] * mpcU[7,4])
                     + (matB[1,1] * mpcLambda[8,1]) + (matB[2,1] * mpcLambda[8,2]) + (matB[3,1] * mpcLambda[8,3]) + (matB[4,1] * mpcLambda[8,4]) + (matB[5,1] * mpcLambda[8,5]) + (matB[6,1] * mpcLambda[8,6]) + (matB[7,1] * mpcLambda[8,7]) + (matB[8,1] * mpcLambda[8,8]);
    mpcU[7,1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[7,1] - (rMPC_PGD_Alpha * mpcGradU[7,1])));
    mpcGradU[7,2] := (matR[2,1] * mpcU[7,1]) + (matR[2,2] * mpcU[7,2]) + (matR[2,3] * mpcU[7,3]) + (matR[2,4] * mpcU[7,4])
                     + (matB[1,2] * mpcLambda[8,1]) + (matB[2,2] * mpcLambda[8,2]) + (matB[3,2] * mpcLambda[8,3]) + (matB[4,2] * mpcLambda[8,4]) + (matB[5,2] * mpcLambda[8,5]) + (matB[6,2] * mpcLambda[8,6]) + (matB[7,2] * mpcLambda[8,7]) + (matB[8,2] * mpcLambda[8,8]);
    mpcU[7,2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[7,2] - (rMPC_PGD_Alpha * mpcGradU[7,2])));
    mpcGradU[7,3] := (matR[3,1] * mpcU[7,1]) + (matR[3,2] * mpcU[7,2]) + (matR[3,3] * mpcU[7,3]) + (matR[3,4] * mpcU[7,4])
                     + (matB[1,3] * mpcLambda[8,1]) + (matB[2,3] * mpcLambda[8,2]) + (matB[3,3] * mpcLambda[8,3]) + (matB[4,3] * mpcLambda[8,4]) + (matB[5,3] * mpcLambda[8,5]) + (matB[6,3] * mpcLambda[8,6]) + (matB[7,3] * mpcLambda[8,7]) + (matB[8,3] * mpcLambda[8,8]);
    mpcU[7,3] := MAX(0.0, MIN(2500.0, mpcU[7,3] - (rMPC_PGD_Alpha * mpcGradU[7,3])));
    mpcGradU[7,4] := (matR[4,1] * mpcU[7,1]) + (matR[4,2] * mpcU[7,2]) + (matR[4,3] * mpcU[7,3]) + (matR[4,4] * mpcU[7,4])
                     + (matB[1,4] * mpcLambda[8,1]) + (matB[2,4] * mpcLambda[8,2]) + (matB[3,4] * mpcLambda[8,3]) + (matB[4,4] * mpcLambda[8,4]) + (matB[5,4] * mpcLambda[8,5]) + (matB[6,4] * mpcLambda[8,6]) + (matB[7,4] * mpcLambda[8,7]) + (matB[8,4] * mpcLambda[8,8]);
    mpcU[7,4] := MAX(0.0, MIN(100.0, mpcU[7,4] - (rMPC_PGD_Alpha * mpcGradU[7,4])));

    (* --- Step 3.2: Evaluate Exact Quadratic Stage & Terminal Cost J(x, u) --- *)
    rMPC_StageCost := 0.0;
    (* Stage Cost Contribution at Horizon Step k = 0 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[0,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[0,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[0,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[0,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[0,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[0,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[0,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[0,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[0,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[0,1] * ((matR[1,1] * mpcU[0,1]) + (matR[1,2] * mpcU[0,2]) + (matR[1,3] * mpcU[0,3]) + (matR[1,4] * mpcU[0,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[0,2] * ((matR[2,1] * mpcU[0,1]) + (matR[2,2] * mpcU[0,2]) + (matR[2,3] * mpcU[0,3]) + (matR[2,4] * mpcU[0,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[0,3] * ((matR[3,1] * mpcU[0,1]) + (matR[3,2] * mpcU[0,2]) + (matR[3,3] * mpcU[0,3]) + (matR[3,4] * mpcU[0,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[0,4] * ((matR[4,1] * mpcU[0,1]) + (matR[4,2] * mpcU[0,2]) + (matR[4,3] * mpcU[0,3]) + (matR[4,4] * mpcU[0,4])));
    (* Stage Cost Contribution at Horizon Step k = 1 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[1,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[1,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[1,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[1,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[1,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[1,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[1,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[1,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[1,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[1,1] * ((matR[1,1] * mpcU[1,1]) + (matR[1,2] * mpcU[1,2]) + (matR[1,3] * mpcU[1,3]) + (matR[1,4] * mpcU[1,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[1,2] * ((matR[2,1] * mpcU[1,1]) + (matR[2,2] * mpcU[1,2]) + (matR[2,3] * mpcU[1,3]) + (matR[2,4] * mpcU[1,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[1,3] * ((matR[3,1] * mpcU[1,1]) + (matR[3,2] * mpcU[1,2]) + (matR[3,3] * mpcU[1,3]) + (matR[3,4] * mpcU[1,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[1,4] * ((matR[4,1] * mpcU[1,1]) + (matR[4,2] * mpcU[1,2]) + (matR[4,3] * mpcU[1,3]) + (matR[4,4] * mpcU[1,4])));
    (* Stage Cost Contribution at Horizon Step k = 2 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[2,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[2,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[2,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[2,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[2,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[2,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[2,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[2,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[2,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[2,1] * ((matR[1,1] * mpcU[2,1]) + (matR[1,2] * mpcU[2,2]) + (matR[1,3] * mpcU[2,3]) + (matR[1,4] * mpcU[2,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[2,2] * ((matR[2,1] * mpcU[2,1]) + (matR[2,2] * mpcU[2,2]) + (matR[2,3] * mpcU[2,3]) + (matR[2,4] * mpcU[2,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[2,3] * ((matR[3,1] * mpcU[2,1]) + (matR[3,2] * mpcU[2,2]) + (matR[3,3] * mpcU[2,3]) + (matR[3,4] * mpcU[2,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[2,4] * ((matR[4,1] * mpcU[2,1]) + (matR[4,2] * mpcU[2,2]) + (matR[4,3] * mpcU[2,3]) + (matR[4,4] * mpcU[2,4])));
    (* Stage Cost Contribution at Horizon Step k = 3 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[3,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[3,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[3,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[3,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[3,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[3,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[3,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[3,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[3,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[3,1] * ((matR[1,1] * mpcU[3,1]) + (matR[1,2] * mpcU[3,2]) + (matR[1,3] * mpcU[3,3]) + (matR[1,4] * mpcU[3,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[3,2] * ((matR[2,1] * mpcU[3,1]) + (matR[2,2] * mpcU[3,2]) + (matR[2,3] * mpcU[3,3]) + (matR[2,4] * mpcU[3,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[3,3] * ((matR[3,1] * mpcU[3,1]) + (matR[3,2] * mpcU[3,2]) + (matR[3,3] * mpcU[3,3]) + (matR[3,4] * mpcU[3,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[3,4] * ((matR[4,1] * mpcU[3,1]) + (matR[4,2] * mpcU[3,2]) + (matR[4,3] * mpcU[3,3]) + (matR[4,4] * mpcU[3,4])));
    (* Stage Cost Contribution at Horizon Step k = 4 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[4,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[4,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[4,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[4,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[4,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[4,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[4,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[4,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[4,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[4,1] * ((matR[1,1] * mpcU[4,1]) + (matR[1,2] * mpcU[4,2]) + (matR[1,3] * mpcU[4,3]) + (matR[1,4] * mpcU[4,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[4,2] * ((matR[2,1] * mpcU[4,1]) + (matR[2,2] * mpcU[4,2]) + (matR[2,3] * mpcU[4,3]) + (matR[2,4] * mpcU[4,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[4,3] * ((matR[3,1] * mpcU[4,1]) + (matR[3,2] * mpcU[4,2]) + (matR[3,3] * mpcU[4,3]) + (matR[3,4] * mpcU[4,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[4,4] * ((matR[4,1] * mpcU[4,1]) + (matR[4,2] * mpcU[4,2]) + (matR[4,3] * mpcU[4,3]) + (matR[4,4] * mpcU[4,4])));
    (* Stage Cost Contribution at Horizon Step k = 5 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[5,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[5,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[5,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[5,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[5,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[5,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[5,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[5,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[5,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[5,1] * ((matR[1,1] * mpcU[5,1]) + (matR[1,2] * mpcU[5,2]) + (matR[1,3] * mpcU[5,3]) + (matR[1,4] * mpcU[5,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[5,2] * ((matR[2,1] * mpcU[5,1]) + (matR[2,2] * mpcU[5,2]) + (matR[2,3] * mpcU[5,3]) + (matR[2,4] * mpcU[5,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[5,3] * ((matR[3,1] * mpcU[5,1]) + (matR[3,2] * mpcU[5,2]) + (matR[3,3] * mpcU[5,3]) + (matR[3,4] * mpcU[5,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[5,4] * ((matR[4,1] * mpcU[5,1]) + (matR[4,2] * mpcU[5,2]) + (matR[4,3] * mpcU[5,3]) + (matR[4,4] * mpcU[5,4])));
    (* Stage Cost Contribution at Horizon Step k = 6 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[6,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[6,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[6,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[6,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[6,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[6,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[6,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[6,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[6,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[6,1] * ((matR[1,1] * mpcU[6,1]) + (matR[1,2] * mpcU[6,2]) + (matR[1,3] * mpcU[6,3]) + (matR[1,4] * mpcU[6,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[6,2] * ((matR[2,1] * mpcU[6,1]) + (matR[2,2] * mpcU[6,2]) + (matR[2,3] * mpcU[6,3]) + (matR[2,4] * mpcU[6,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[6,3] * ((matR[3,1] * mpcU[6,1]) + (matR[3,2] * mpcU[6,2]) + (matR[3,3] * mpcU[6,3]) + (matR[3,4] * mpcU[6,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[6,4] * ((matR[4,1] * mpcU[6,1]) + (matR[4,2] * mpcU[6,2]) + (matR[4,3] * mpcU[6,3]) + (matR[4,4] * mpcU[6,4])));
    (* Stage Cost Contribution at Horizon Step k = 7 *)
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,1] - vecX_ref[1]) * ((matQ[1,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[1,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[1,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[1,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[1,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[1,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[1,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[1,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,2] - vecX_ref[2]) * ((matQ[2,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[2,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[2,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[2,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[2,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[2,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[2,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[2,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,3] - vecX_ref[3]) * ((matQ[3,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[3,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[3,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[3,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[3,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[3,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[3,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[3,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,4] - vecX_ref[4]) * ((matQ[4,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[4,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[4,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[4,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[4,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[4,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[4,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[4,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,5] - vecX_ref[5]) * ((matQ[5,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[5,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[5,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[5,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[5,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[5,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[5,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[5,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,6] - vecX_ref[6]) * ((matQ[6,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[6,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[6,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[6,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[6,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[6,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[6,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[6,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,7] - vecX_ref[7]) * ((matQ[7,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[7,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[7,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[7,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[7,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[7,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[7,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[7,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + ((mpcX[7,8] - vecX_ref[8]) * ((matQ[8,1] * (mpcX[7,1] - vecX_ref[1])) + (matQ[8,2] * (mpcX[7,2] - vecX_ref[2])) + (matQ[8,3] * (mpcX[7,3] - vecX_ref[3])) + (matQ[8,4] * (mpcX[7,4] - vecX_ref[4])) + (matQ[8,5] * (mpcX[7,5] - vecX_ref[5])) + (matQ[8,6] * (mpcX[7,6] - vecX_ref[6])) + (matQ[8,7] * (mpcX[7,7] - vecX_ref[7])) + (matQ[8,8] * (mpcX[7,8] - vecX_ref[8]))));
    rMPC_StageCost := rMPC_StageCost + (mpcU[7,1] * ((matR[1,1] * mpcU[7,1]) + (matR[1,2] * mpcU[7,2]) + (matR[1,3] * mpcU[7,3]) + (matR[1,4] * mpcU[7,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[7,2] * ((matR[2,1] * mpcU[7,1]) + (matR[2,2] * mpcU[7,2]) + (matR[2,3] * mpcU[7,3]) + (matR[2,4] * mpcU[7,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[7,3] * ((matR[3,1] * mpcU[7,1]) + (matR[3,2] * mpcU[7,2]) + (matR[3,3] * mpcU[7,3]) + (matR[3,4] * mpcU[7,4])));
    rMPC_StageCost := rMPC_StageCost + (mpcU[7,4] * ((matR[4,1] * mpcU[7,1]) + (matR[4,2] * mpcU[7,2]) + (matR[4,3] * mpcU[7,3]) + (matR[4,4] * mpcU[7,4])));

    rMPC_TerminalCost := 0.0;
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,1] - vecX_ref[1]) * ((matP_Term[1,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[1,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[1,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[1,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[1,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[1,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[1,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[1,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,2] - vecX_ref[2]) * ((matP_Term[2,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[2,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[2,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[2,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[2,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[2,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[2,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[2,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,3] - vecX_ref[3]) * ((matP_Term[3,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[3,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[3,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[3,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[3,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[3,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[3,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[3,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,4] - vecX_ref[4]) * ((matP_Term[4,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[4,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[4,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[4,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[4,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[4,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[4,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[4,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,5] - vecX_ref[5]) * ((matP_Term[5,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[5,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[5,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[5,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[5,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[5,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[5,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[5,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,6] - vecX_ref[6]) * ((matP_Term[6,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[6,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[6,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[6,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[6,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[6,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[6,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[6,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,7] - vecX_ref[7]) * ((matP_Term[7,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[7,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[7,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[7,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[7,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[7,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[7,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[7,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,8] - vecX_ref[8]) * ((matP_Term[8,1] * (mpcX[8,1] - vecX_ref[1])) + (matP_Term[8,2] * (mpcX[8,2] - vecX_ref[2])) + (matP_Term[8,3] * (mpcX[8,3] - vecX_ref[3])) + (matP_Term[8,4] * (mpcX[8,4] - vecX_ref[4])) + (matP_Term[8,5] * (mpcX[8,5] - vecX_ref[5])) + (matP_Term[8,6] * (mpcX[8,6] - vecX_ref[6])) + (matP_Term[8,7] * (mpcX[8,7] - vecX_ref[7])) + (matP_Term[8,8] * (mpcX[8,8] - vecX_ref[8]))));
    rMPC_ObjectiveJ := rMPC_StageCost + rMPC_TerminalCost; (* Total MPC objective J [cost] *)

    (* --- Step 3.3: Extract Receding First Move u*[0] with Slew-Rate Acceleration Clamping --- *)
    IF (mpcU[0,1] - mpcU_Prev[1]) > (rMaxSlewServoVelA_mms2 * rTs) THEN
        vecU_applied[1] := mpcU_Prev[1] + (rMaxSlewServoVelA_mms2 * rTs);
    ELSIF (mpcU_Prev[1] - mpcU[0,1]) > (rMaxSlewServoVelA_mms2 * rTs) THEN
        vecU_applied[1] := mpcU_Prev[1] - (rMaxSlewServoVelA_mms2 * rTs);
    ELSE
        vecU_applied[1] := mpcU[0,1];
    END_IF;
    IF (mpcU[0,2] - mpcU_Prev[2]) > (rMaxSlewServoVelB_mms2 * rTs) THEN
        vecU_applied[2] := mpcU_Prev[2] + (rMaxSlewServoVelB_mms2 * rTs);
    ELSIF (mpcU_Prev[2] - mpcU[0,2]) > (rMaxSlewServoVelB_mms2 * rTs) THEN
        vecU_applied[2] := mpcU_Prev[2] - (rMaxSlewServoVelB_mms2 * rTs);
    ELSE
        vecU_applied[2] := mpcU[0,2];
    END_IF;
    IF (mpcU[0,3] - mpcU_Prev[3]) > (1200.0 * rTs) THEN
        vecU_applied[3] := mpcU_Prev[3] + (1200.0 * rTs);
    ELSIF (mpcU_Prev[3] - mpcU[0,3]) > (1200.0 * rTs) THEN
        vecU_applied[3] := mpcU_Prev[3] - (1200.0 * rTs);
    ELSE
        vecU_applied[3] := mpcU[0,3];
    END_IF;
    IF (mpcU[0,4] - mpcU_Prev[4]) > (40.0 * rTs) THEN
        vecU_applied[4] := mpcU_Prev[4] + (40.0 * rTs);
    ELSIF (mpcU_Prev[4] - mpcU[0,4]) > (40.0 * rTs) THEN
        vecU_applied[4] := mpcU_Prev[4] - (40.0 * rTs);
    ELSE
        vecU_applied[4] := mpcU[0,4];
    END_IF;

    (* Latch Previous Applied Control Moves *)
    mpcU_Prev[1] := vecU_applied[1];
    mpcU_Prev[2] := vecU_applied[2];
    mpcU_Prev[3] := vecU_applied[3];
    mpcU_Prev[4] := vecU_applied[4];
ELSE
    (* SIF Trip / System Inactive: Zero Out Control Outputs *)
    vecU_applied[1] := 0.0;
    vecU_applied[2] := 0.0;
    vecU_applied[3] := 0.0;
    vecU_applied[4] := 0.0;
    mpcU_Prev[1] := 0.0;
    mpcU_Prev[2] := 0.0;
    mpcU_Prev[3] := 0.0;
    mpcU_Prev[4] := 0.0;
END_IF;

(* Output Actuator Velocity Commands (when PackML is in EXECUTE or PURGE) *)
IF (ePackML_CurrentState = 8) AND (NOT bOut_PurgeActive) THEN
    rCmd_ServoRodA_Velocity_mms := vecU_applied[1];
    rCmd_ServoRodB_Velocity_mms := vecU_applied[2];
    rCmd_DynamicMixerMotor_RPM  := vecU_applied[3];
    rCmd_VacuumPumpSpeed_Pct    := vecU_applied[4];
END_IF;

(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                 *)
(*          12 Process Channels x 4 Tiers (HH, H, L, LL) with Hysteresis & Debounce Timers               *)
(*          Priority Escalation: Diagnostic Warning -> Process Hold -> Emergency Trip                   *)
(* ==================================================================================================== *)

(* -------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: PART A DELIVERY PRESSURE [bar] *)
(* -------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Trip Evaluation *)
IF (rVoted_Press_PartA_bar >= rAlarm_PA_HH_Limit_bar) THEN
    rTimer_PA_HH_ms := rTimer_PA_HH_ms + (rTs * 1000.0);
    IF rTimer_PA_HH_ms >= rAlarm_PA_Debounce_ms THEN
        bAlarm_PA_HH_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rVoted_Press_PartA_bar <= (rAlarm_PA_HH_Limit_bar - rAlarm_PA_Deadband_bar) THEN
    rTimer_PA_HH_ms := MAX(0.0, rTimer_PA_HH_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_PA_HH_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* High (H) Warning Evaluation *)
IF (rVoted_Press_PartA_bar >= rAlarm_PA_H_Limit_bar) THEN
    rTimer_PA_H_ms := rTimer_PA_H_ms + (rTs * 1000.0);
    IF rTimer_PA_H_ms >= rAlarm_PA_Debounce_ms THEN
        bAlarm_PA_H_Tripped := TRUE; (* High Warning Active *)
    END_IF;
ELSIF rVoted_Press_PartA_bar <= (rAlarm_PA_H_Limit_bar - rAlarm_PA_Deadband_bar) THEN
    rTimer_PA_H_ms := 0.0;
    bAlarm_PA_H_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low (L) Warning Evaluation *)
IF (rVoted_Press_PartA_bar <= rAlarm_PA_L_Limit_bar) THEN
    rTimer_PA_L_ms := rTimer_PA_L_ms + (rTs * 1000.0);
    IF rTimer_PA_L_ms >= rAlarm_PA_Debounce_ms THEN
        bAlarm_PA_L_Tripped := TRUE; (* Low Warning Active *)
    END_IF;
ELSIF rVoted_Press_PartA_bar >= (rAlarm_PA_L_Limit_bar + rAlarm_PA_Deadband_bar) THEN
    rTimer_PA_L_ms := 0.0;
    bAlarm_PA_L_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low-Low (LL) Trip Evaluation *)
IF (rVoted_Press_PartA_bar <= rAlarm_PA_LL_Limit_bar) THEN
    rTimer_PA_LL_ms := rTimer_PA_LL_ms + (rTs * 1000.0);
    IF rTimer_PA_LL_ms >= rAlarm_PA_Debounce_ms THEN
        bAlarm_PA_LL_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rVoted_Press_PartA_bar >= (rAlarm_PA_LL_Limit_bar + rAlarm_PA_Deadband_bar) THEN
    rTimer_PA_LL_ms := MAX(0.0, rTimer_PA_LL_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_PA_LL_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: PART B DELIVERY PRESSURE [bar] *)
(* -------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Trip Evaluation *)
IF (rVoted_Press_PartB_bar >= rAlarm_PB_HH_Limit_bar) THEN
    rTimer_PB_HH_ms := rTimer_PB_HH_ms + (rTs * 1000.0);
    IF rTimer_PB_HH_ms >= rAlarm_PB_Debounce_ms THEN
        bAlarm_PB_HH_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rVoted_Press_PartB_bar <= (rAlarm_PB_HH_Limit_bar - rAlarm_PB_Deadband_bar) THEN
    rTimer_PB_HH_ms := MAX(0.0, rTimer_PB_HH_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_PB_HH_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* High (H) Warning Evaluation *)
IF (rVoted_Press_PartB_bar >= rAlarm_PB_H_Limit_bar) THEN
    rTimer_PB_H_ms := rTimer_PB_H_ms + (rTs * 1000.0);
    IF rTimer_PB_H_ms >= rAlarm_PB_Debounce_ms THEN
        bAlarm_PB_H_Tripped := TRUE; (* High Warning Active *)
    END_IF;
ELSIF rVoted_Press_PartB_bar <= (rAlarm_PB_H_Limit_bar - rAlarm_PB_Deadband_bar) THEN
    rTimer_PB_H_ms := 0.0;
    bAlarm_PB_H_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low (L) Warning Evaluation *)
IF (rVoted_Press_PartB_bar <= rAlarm_PB_L_Limit_bar) THEN
    rTimer_PB_L_ms := rTimer_PB_L_ms + (rTs * 1000.0);
    IF rTimer_PB_L_ms >= rAlarm_PB_Debounce_ms THEN
        bAlarm_PB_L_Tripped := TRUE; (* Low Warning Active *)
    END_IF;
ELSIF rVoted_Press_PartB_bar >= (rAlarm_PB_L_Limit_bar + rAlarm_PB_Deadband_bar) THEN
    rTimer_PB_L_ms := 0.0;
    bAlarm_PB_L_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low-Low (LL) Trip Evaluation *)
IF (rVoted_Press_PartB_bar <= rAlarm_PB_LL_Limit_bar) THEN
    rTimer_PB_LL_ms := rTimer_PB_LL_ms + (rTs * 1000.0);
    IF rTimer_PB_LL_ms >= rAlarm_PB_Debounce_ms THEN
        bAlarm_PB_LL_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rVoted_Press_PartB_bar >= (rAlarm_PB_LL_Limit_bar + rAlarm_PB_Deadband_bar) THEN
    rTimer_PB_LL_ms := MAX(0.0, rTimer_PB_LL_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_PB_LL_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: MIX HEAD DISCHARGE PRESSURE [bar] *)
(* -------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Trip Evaluation *)
IF (rVoted_Press_MixHead_bar >= rAlarm_MixP_HH_Limit_bar) THEN
    rTimer_MixP_HH_ms := rTimer_MixP_HH_ms + (rTs * 1000.0);
    IF rTimer_MixP_HH_ms >= rAlarm_MixP_Debounce_ms THEN
        bAlarm_MixP_HH_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rVoted_Press_MixHead_bar <= (rAlarm_MixP_HH_Limit_bar - rAlarm_MixP_Deadband_bar) THEN
    rTimer_MixP_HH_ms := MAX(0.0, rTimer_MixP_HH_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_MixP_HH_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* High (H) Warning Evaluation *)
IF (rVoted_Press_MixHead_bar >= rAlarm_MixP_H_Limit_bar) THEN
    rTimer_MixP_H_ms := rTimer_MixP_H_ms + (rTs * 1000.0);
    IF rTimer_MixP_H_ms >= rAlarm_MixP_Debounce_ms THEN
        bAlarm_MixP_H_Tripped := TRUE; (* High Warning Active *)
    END_IF;
ELSIF rVoted_Press_MixHead_bar <= (rAlarm_MixP_H_Limit_bar - rAlarm_MixP_Deadband_bar) THEN
    rTimer_MixP_H_ms := 0.0;
    bAlarm_MixP_H_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low (L) Warning Evaluation *)
IF (rVoted_Press_MixHead_bar <= rAlarm_MixP_L_Limit_bar) THEN
    rTimer_MixP_L_ms := rTimer_MixP_L_ms + (rTs * 1000.0);
    IF rTimer_MixP_L_ms >= rAlarm_MixP_Debounce_ms THEN
        bAlarm_MixP_L_Tripped := TRUE; (* Low Warning Active *)
    END_IF;
ELSIF rVoted_Press_MixHead_bar >= (rAlarm_MixP_L_Limit_bar + rAlarm_MixP_Deadband_bar) THEN
    rTimer_MixP_L_ms := 0.0;
    bAlarm_MixP_L_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low-Low (LL) Trip Evaluation *)
IF (rVoted_Press_MixHead_bar <= rAlarm_MixP_LL_Limit_bar) THEN
    rTimer_MixP_LL_ms := rTimer_MixP_LL_ms + (rTs * 1000.0);
    IF rTimer_MixP_LL_ms >= rAlarm_MixP_Debounce_ms THEN
        bAlarm_MixP_LL_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rVoted_Press_MixHead_bar >= (rAlarm_MixP_LL_Limit_bar + rAlarm_MixP_Deadband_bar) THEN
    rTimer_MixP_LL_ms := MAX(0.0, rTimer_MixP_LL_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_MixP_LL_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: DEGAS CHAMBER VACUUM PRESSURE [mbar] *)
(* -------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Trip Evaluation *)
IF (rVoted_Vac_Degas_mbar >= rAlarm_Vac_HH_Limit_mbar) THEN
    rTimer_Vac_HH_ms := rTimer_Vac_HH_ms + (rTs * 1000.0);
    IF rTimer_Vac_HH_ms >= rAlarm_Vac_Debounce_ms THEN
        bAlarm_Vac_HH_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rVoted_Vac_Degas_mbar <= (rAlarm_Vac_HH_Limit_mbar - rAlarm_Vac_Deadband_mbar) THEN
    rTimer_Vac_HH_ms := MAX(0.0, rTimer_Vac_HH_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_Vac_HH_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* High (H) Warning Evaluation *)
IF (rVoted_Vac_Degas_mbar >= rAlarm_Vac_H_Limit_mbar) THEN
    rTimer_Vac_H_ms := rTimer_Vac_H_ms + (rTs * 1000.0);
    IF rTimer_Vac_H_ms >= rAlarm_Vac_Debounce_ms THEN
        bAlarm_Vac_H_Tripped := TRUE; (* High Warning Active *)
    END_IF;
ELSIF rVoted_Vac_Degas_mbar <= (rAlarm_Vac_H_Limit_mbar - rAlarm_Vac_Deadband_mbar) THEN
    rTimer_Vac_H_ms := 0.0;
    bAlarm_Vac_H_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low (L) Warning Evaluation *)
IF (rVoted_Vac_Degas_mbar <= rAlarm_Vac_L_Limit_mbar) THEN
    rTimer_Vac_L_ms := rTimer_Vac_L_ms + (rTs * 1000.0);
    IF rTimer_Vac_L_ms >= rAlarm_Vac_Debounce_ms THEN
        bAlarm_Vac_L_Tripped := TRUE; (* Low Warning Active *)
    END_IF;
ELSIF rVoted_Vac_Degas_mbar >= (rAlarm_Vac_L_Limit_mbar + rAlarm_Vac_Deadband_mbar) THEN
    rTimer_Vac_L_ms := 0.0;
    bAlarm_Vac_L_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low-Low (LL) Trip Evaluation *)
IF (rVoted_Vac_Degas_mbar <= rAlarm_Vac_LL_Limit_mbar) THEN
    rTimer_Vac_LL_ms := rTimer_Vac_LL_ms + (rTs * 1000.0);
    IF rTimer_Vac_LL_ms >= rAlarm_Vac_Debounce_ms THEN
        bAlarm_Vac_LL_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rVoted_Vac_Degas_mbar >= (rAlarm_Vac_LL_Limit_mbar + rAlarm_Vac_Deadband_mbar) THEN
    rTimer_Vac_LL_ms := MAX(0.0, rTimer_Vac_LL_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_Vac_LL_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: PART A MATERIAL TEMPERATURE [deg C] *)
(* -------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Trip Evaluation *)
IF (rIn_Temp_PartA_degC >= rAlarm_TempA_HH_Limit_C) THEN
    rTimer_TempA_HH_ms := rTimer_TempA_HH_ms + (rTs * 1000.0);
    IF rTimer_TempA_HH_ms >= rAlarm_TempA_Debounce_ms THEN
        bAlarm_TempA_HH_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rIn_Temp_PartA_degC <= (rAlarm_TempA_HH_Limit_C - rAlarm_TempA_Deadband_C) THEN
    rTimer_TempA_HH_ms := MAX(0.0, rTimer_TempA_HH_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_TempA_HH_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* High (H) Warning Evaluation *)
IF (rIn_Temp_PartA_degC >= rAlarm_TempA_H_Limit_C) THEN
    rTimer_TempA_H_ms := rTimer_TempA_H_ms + (rTs * 1000.0);
    IF rTimer_TempA_H_ms >= rAlarm_TempA_Debounce_ms THEN
        bAlarm_TempA_H_Tripped := TRUE; (* High Warning Active *)
    END_IF;
ELSIF rIn_Temp_PartA_degC <= (rAlarm_TempA_H_Limit_C - rAlarm_TempA_Deadband_C) THEN
    rTimer_TempA_H_ms := 0.0;
    bAlarm_TempA_H_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low (L) Warning Evaluation *)
IF (rIn_Temp_PartA_degC <= rAlarm_TempA_L_Limit_C) THEN
    rTimer_TempA_L_ms := rTimer_TempA_L_ms + (rTs * 1000.0);
    IF rTimer_TempA_L_ms >= rAlarm_TempA_Debounce_ms THEN
        bAlarm_TempA_L_Tripped := TRUE; (* Low Warning Active *)
    END_IF;
ELSIF rIn_Temp_PartA_degC >= (rAlarm_TempA_L_Limit_C + rAlarm_TempA_Deadband_C) THEN
    rTimer_TempA_L_ms := 0.0;
    bAlarm_TempA_L_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low-Low (LL) Trip Evaluation *)
IF (rIn_Temp_PartA_degC <= rAlarm_TempA_LL_Limit_C) THEN
    rTimer_TempA_LL_ms := rTimer_TempA_LL_ms + (rTs * 1000.0);
    IF rTimer_TempA_LL_ms >= rAlarm_TempA_Debounce_ms THEN
        bAlarm_TempA_LL_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rIn_Temp_PartA_degC >= (rAlarm_TempA_LL_Limit_C + rAlarm_TempA_Deadband_C) THEN
    rTimer_TempA_LL_ms := MAX(0.0, rTimer_TempA_LL_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_TempA_LL_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: PART B MATERIAL TEMPERATURE [deg C] *)
(* -------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Trip Evaluation *)
IF (rIn_Temp_PartB_degC >= rAlarm_TempB_HH_Limit_C) THEN
    rTimer_TempB_HH_ms := rTimer_TempB_HH_ms + (rTs * 1000.0);
    IF rTimer_TempB_HH_ms >= rAlarm_TempB_Debounce_ms THEN
        bAlarm_TempB_HH_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rIn_Temp_PartB_degC <= (rAlarm_TempB_HH_Limit_C - rAlarm_TempB_Deadband_C) THEN
    rTimer_TempB_HH_ms := MAX(0.0, rTimer_TempB_HH_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_TempB_HH_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* High (H) Warning Evaluation *)
IF (rIn_Temp_PartB_degC >= rAlarm_TempB_H_Limit_C) THEN
    rTimer_TempB_H_ms := rTimer_TempB_H_ms + (rTs * 1000.0);
    IF rTimer_TempB_H_ms >= rAlarm_TempB_Debounce_ms THEN
        bAlarm_TempB_H_Tripped := TRUE; (* High Warning Active *)
    END_IF;
ELSIF rIn_Temp_PartB_degC <= (rAlarm_TempB_H_Limit_C - rAlarm_TempB_Deadband_C) THEN
    rTimer_TempB_H_ms := 0.0;
    bAlarm_TempB_H_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low (L) Warning Evaluation *)
IF (rIn_Temp_PartB_degC <= rAlarm_TempB_L_Limit_C) THEN
    rTimer_TempB_L_ms := rTimer_TempB_L_ms + (rTs * 1000.0);
    IF rTimer_TempB_L_ms >= rAlarm_TempB_Debounce_ms THEN
        bAlarm_TempB_L_Tripped := TRUE; (* Low Warning Active *)
    END_IF;
ELSIF rIn_Temp_PartB_degC >= (rAlarm_TempB_L_Limit_C + rAlarm_TempB_Deadband_C) THEN
    rTimer_TempB_L_ms := 0.0;
    bAlarm_TempB_L_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low-Low (LL) Trip Evaluation *)
IF (rIn_Temp_PartB_degC <= rAlarm_TempB_LL_Limit_C) THEN
    rTimer_TempB_LL_ms := rTimer_TempB_LL_ms + (rTs * 1000.0);
    IF rTimer_TempB_LL_ms >= rAlarm_TempB_Debounce_ms THEN
        bAlarm_TempB_LL_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rIn_Temp_PartB_degC >= (rAlarm_TempB_LL_Limit_C + rAlarm_TempB_Deadband_C) THEN
    rTimer_TempB_LL_ms := MAX(0.0, rTimer_TempB_LL_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_TempB_LL_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: MIX HEAD NOZZLE TEMPERATURE [deg C] *)
(* -------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Trip Evaluation *)
IF (rIn_Temp_MixNozzle_degC >= rAlarm_TempNoz_HH_Limit_C) THEN
    rTimer_TempNoz_HH_ms := rTimer_TempNoz_HH_ms + (rTs * 1000.0);
    IF rTimer_TempNoz_HH_ms >= rAlarm_TempNoz_Debounce_ms THEN
        bAlarm_TempNoz_HH_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rIn_Temp_MixNozzle_degC <= (rAlarm_TempNoz_HH_Limit_C - rAlarm_TempNoz_Deadband_C) THEN
    rTimer_TempNoz_HH_ms := MAX(0.0, rTimer_TempNoz_HH_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_TempNoz_HH_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* High (H) Warning Evaluation *)
IF (rIn_Temp_MixNozzle_degC >= rAlarm_TempNoz_H_Limit_C) THEN
    rTimer_TempNoz_H_ms := rTimer_TempNoz_H_ms + (rTs * 1000.0);
    IF rTimer_TempNoz_H_ms >= rAlarm_TempNoz_Debounce_ms THEN
        bAlarm_TempNoz_H_Tripped := TRUE; (* High Warning Active *)
    END_IF;
ELSIF rIn_Temp_MixNozzle_degC <= (rAlarm_TempNoz_H_Limit_C - rAlarm_TempNoz_Deadband_C) THEN
    rTimer_TempNoz_H_ms := 0.0;
    bAlarm_TempNoz_H_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low (L) Warning Evaluation *)
IF (rIn_Temp_MixNozzle_degC <= rAlarm_TempNoz_L_Limit_C) THEN
    rTimer_TempNoz_L_ms := rTimer_TempNoz_L_ms + (rTs * 1000.0);
    IF rTimer_TempNoz_L_ms >= rAlarm_TempNoz_Debounce_ms THEN
        bAlarm_TempNoz_L_Tripped := TRUE; (* Low Warning Active *)
    END_IF;
ELSIF rIn_Temp_MixNozzle_degC >= (rAlarm_TempNoz_L_Limit_C + rAlarm_TempNoz_Deadband_C) THEN
    rTimer_TempNoz_L_ms := 0.0;
    bAlarm_TempNoz_L_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low-Low (LL) Trip Evaluation *)
IF (rIn_Temp_MixNozzle_degC <= rAlarm_TempNoz_LL_Limit_C) THEN
    rTimer_TempNoz_LL_ms := rTimer_TempNoz_LL_ms + (rTs * 1000.0);
    IF rTimer_TempNoz_LL_ms >= rAlarm_TempNoz_Debounce_ms THEN
        bAlarm_TempNoz_LL_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rIn_Temp_MixNozzle_degC >= (rAlarm_TempNoz_LL_Limit_C + rAlarm_TempNoz_Deadband_C) THEN
    rTimer_TempNoz_LL_ms := MAX(0.0, rTimer_TempNoz_LL_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_TempNoz_LL_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: BEAD WIDTH TRACKING ERROR [mm] *)
(* -------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Trip Evaluation *)
IF (rOut_BeadWidthError_mm >= rAlarm_WidthErr_HH_Limit_mm) THEN
    rTimer_WidthErr_HH_ms := rTimer_WidthErr_HH_ms + (rTs * 1000.0);
    IF rTimer_WidthErr_HH_ms >= rAlarm_WidthErr_Debounce_ms THEN
        bAlarm_WidthErr_HH_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rOut_BeadWidthError_mm <= (rAlarm_WidthErr_HH_Limit_mm - rAlarm_WidthErr_Deadband_mm) THEN
    rTimer_WidthErr_HH_ms := MAX(0.0, rTimer_WidthErr_HH_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_WidthErr_HH_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* High (H) Warning Evaluation *)
IF (rOut_BeadWidthError_mm >= rAlarm_WidthErr_H_Limit_mm) THEN
    rTimer_WidthErr_H_ms := rTimer_WidthErr_H_ms + (rTs * 1000.0);
    IF rTimer_WidthErr_H_ms >= rAlarm_WidthErr_Debounce_ms THEN
        bAlarm_WidthErr_H_Tripped := TRUE; (* High Warning Active *)
    END_IF;
ELSIF rOut_BeadWidthError_mm <= (rAlarm_WidthErr_H_Limit_mm - rAlarm_WidthErr_Deadband_mm) THEN
    rTimer_WidthErr_H_ms := 0.0;
    bAlarm_WidthErr_H_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low (L) Warning Evaluation *)
IF (rOut_BeadWidthError_mm <= rAlarm_WidthErr_L_Limit_mm) THEN
    rTimer_WidthErr_L_ms := rTimer_WidthErr_L_ms + (rTs * 1000.0);
    IF rTimer_WidthErr_L_ms >= rAlarm_WidthErr_Debounce_ms THEN
        bAlarm_WidthErr_L_Tripped := TRUE; (* Low Warning Active *)
    END_IF;
ELSIF rOut_BeadWidthError_mm >= (rAlarm_WidthErr_L_Limit_mm + rAlarm_WidthErr_Deadband_mm) THEN
    rTimer_WidthErr_L_ms := 0.0;
    bAlarm_WidthErr_L_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low-Low (LL) Trip Evaluation *)
IF (rOut_BeadWidthError_mm <= rAlarm_WidthErr_LL_Limit_mm) THEN
    rTimer_WidthErr_LL_ms := rTimer_WidthErr_LL_ms + (rTs * 1000.0);
    IF rTimer_WidthErr_LL_ms >= rAlarm_WidthErr_Debounce_ms THEN
        bAlarm_WidthErr_LL_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rOut_BeadWidthError_mm >= (rAlarm_WidthErr_LL_Limit_mm + rAlarm_WidthErr_Deadband_mm) THEN
    rTimer_WidthErr_LL_ms := MAX(0.0, rTimer_WidthErr_LL_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_WidthErr_LL_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: BEAD HEIGHT TRACKING ERROR [mm] *)
(* -------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Trip Evaluation *)
IF (rOut_BeadHeightError_mm >= rAlarm_HeightErr_HH_Limit_mm) THEN
    rTimer_HeightErr_HH_ms := rTimer_HeightErr_HH_ms + (rTs * 1000.0);
    IF rTimer_HeightErr_HH_ms >= rAlarm_HeightErr_Debounce_ms THEN
        bAlarm_HeightErr_HH_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rOut_BeadHeightError_mm <= (rAlarm_HeightErr_HH_Limit_mm - rAlarm_HeightErr_Deadband_mm) THEN
    rTimer_HeightErr_HH_ms := MAX(0.0, rTimer_HeightErr_HH_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_HeightErr_HH_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* High (H) Warning Evaluation *)
IF (rOut_BeadHeightError_mm >= rAlarm_HeightErr_H_Limit_mm) THEN
    rTimer_HeightErr_H_ms := rTimer_HeightErr_H_ms + (rTs * 1000.0);
    IF rTimer_HeightErr_H_ms >= rAlarm_HeightErr_Debounce_ms THEN
        bAlarm_HeightErr_H_Tripped := TRUE; (* High Warning Active *)
    END_IF;
ELSIF rOut_BeadHeightError_mm <= (rAlarm_HeightErr_H_Limit_mm - rAlarm_HeightErr_Deadband_mm) THEN
    rTimer_HeightErr_H_ms := 0.0;
    bAlarm_HeightErr_H_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low (L) Warning Evaluation *)
IF (rOut_BeadHeightError_mm <= rAlarm_HeightErr_L_Limit_mm) THEN
    rTimer_HeightErr_L_ms := rTimer_HeightErr_L_ms + (rTs * 1000.0);
    IF rTimer_HeightErr_L_ms >= rAlarm_HeightErr_Debounce_ms THEN
        bAlarm_HeightErr_L_Tripped := TRUE; (* Low Warning Active *)
    END_IF;
ELSIF rOut_BeadHeightError_mm >= (rAlarm_HeightErr_L_Limit_mm + rAlarm_HeightErr_Deadband_mm) THEN
    rTimer_HeightErr_L_ms := 0.0;
    bAlarm_HeightErr_L_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low-Low (LL) Trip Evaluation *)
IF (rOut_BeadHeightError_mm <= rAlarm_HeightErr_LL_Limit_mm) THEN
    rTimer_HeightErr_LL_ms := rTimer_HeightErr_LL_ms + (rTs * 1000.0);
    IF rTimer_HeightErr_LL_ms >= rAlarm_HeightErr_Debounce_ms THEN
        bAlarm_HeightErr_LL_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rOut_BeadHeightError_mm >= (rAlarm_HeightErr_LL_Limit_mm + rAlarm_HeightErr_Deadband_mm) THEN
    rTimer_HeightErr_LL_ms := MAX(0.0, rTimer_HeightErr_LL_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_HeightErr_LL_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: DYNAMIC VOLUMETRIC MIX RATIO ERROR [ratio] *)
(* -------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Trip Evaluation *)
IF ((rOut_ActualMixRatio_A_to_B - rIn_TargetMixRatio_A_to_B) >= rAlarm_RatioErr_HH_Limit) THEN
    rTimer_RatioErr_HH_ms := rTimer_RatioErr_HH_ms + (rTs * 1000.0);
    IF rTimer_RatioErr_HH_ms >= rAlarm_RatioErr_Debounce_ms THEN
        bAlarm_RatioErr_HH_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF (rOut_ActualMixRatio_A_to_B - rIn_TargetMixRatio_A_to_B) <= (rAlarm_RatioErr_HH_Limit - rAlarm_RatioErr_Deadband) THEN
    rTimer_RatioErr_HH_ms := MAX(0.0, rTimer_RatioErr_HH_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_RatioErr_HH_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* High (H) Warning Evaluation *)
IF ((rOut_ActualMixRatio_A_to_B - rIn_TargetMixRatio_A_to_B) >= rAlarm_RatioErr_H_Limit) THEN
    rTimer_RatioErr_H_ms := rTimer_RatioErr_H_ms + (rTs * 1000.0);
    IF rTimer_RatioErr_H_ms >= rAlarm_RatioErr_Debounce_ms THEN
        bAlarm_RatioErr_H_Tripped := TRUE; (* High Warning Active *)
    END_IF;
ELSIF (rOut_ActualMixRatio_A_to_B - rIn_TargetMixRatio_A_to_B) <= (rAlarm_RatioErr_H_Limit - rAlarm_RatioErr_Deadband) THEN
    rTimer_RatioErr_H_ms := 0.0;
    bAlarm_RatioErr_H_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low (L) Warning Evaluation *)
IF ((rOut_ActualMixRatio_A_to_B - rIn_TargetMixRatio_A_to_B) <= rAlarm_RatioErr_L_Limit) THEN
    rTimer_RatioErr_L_ms := rTimer_RatioErr_L_ms + (rTs * 1000.0);
    IF rTimer_RatioErr_L_ms >= rAlarm_RatioErr_Debounce_ms THEN
        bAlarm_RatioErr_L_Tripped := TRUE; (* Low Warning Active *)
    END_IF;
ELSIF (rOut_ActualMixRatio_A_to_B - rIn_TargetMixRatio_A_to_B) >= (rAlarm_RatioErr_L_Limit + rAlarm_RatioErr_Deadband) THEN
    rTimer_RatioErr_L_ms := 0.0;
    bAlarm_RatioErr_L_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low-Low (LL) Trip Evaluation *)
IF ((rOut_ActualMixRatio_A_to_B - rIn_TargetMixRatio_A_to_B) <= rAlarm_RatioErr_LL_Limit) THEN
    rTimer_RatioErr_LL_ms := rTimer_RatioErr_LL_ms + (rTs * 1000.0);
    IF rTimer_RatioErr_LL_ms >= rAlarm_RatioErr_Debounce_ms THEN
        bAlarm_RatioErr_LL_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF (rOut_ActualMixRatio_A_to_B - rIn_TargetMixRatio_A_to_B) >= (rAlarm_RatioErr_LL_Limit + rAlarm_RatioErr_Deadband) THEN
    rTimer_RatioErr_LL_ms := MAX(0.0, rTimer_RatioErr_LL_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_RatioErr_LL_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: TOTAL VOLUMETRIC FLOW RATE [mL/s] *)
(* -------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Trip Evaluation *)
IF (rOut_VolumetricFlowRate_mLs >= rAlarm_Flow_HH_Limit_mLs) THEN
    rTimer_Flow_HH_ms := rTimer_Flow_HH_ms + (rTs * 1000.0);
    IF rTimer_Flow_HH_ms >= rAlarm_Flow_Debounce_ms THEN
        bAlarm_Flow_HH_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rOut_VolumetricFlowRate_mLs <= (rAlarm_Flow_HH_Limit_mLs - rAlarm_Flow_Deadband_mLs) THEN
    rTimer_Flow_HH_ms := MAX(0.0, rTimer_Flow_HH_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_Flow_HH_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* High (H) Warning Evaluation *)
IF (rOut_VolumetricFlowRate_mLs >= rAlarm_Flow_H_Limit_mLs) THEN
    rTimer_Flow_H_ms := rTimer_Flow_H_ms + (rTs * 1000.0);
    IF rTimer_Flow_H_ms >= rAlarm_Flow_Debounce_ms THEN
        bAlarm_Flow_H_Tripped := TRUE; (* High Warning Active *)
    END_IF;
ELSIF rOut_VolumetricFlowRate_mLs <= (rAlarm_Flow_H_Limit_mLs - rAlarm_Flow_Deadband_mLs) THEN
    rTimer_Flow_H_ms := 0.0;
    bAlarm_Flow_H_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low (L) Warning Evaluation *)
IF (rOut_VolumetricFlowRate_mLs <= rAlarm_Flow_L_Limit_mLs) THEN
    rTimer_Flow_L_ms := rTimer_Flow_L_ms + (rTs * 1000.0);
    IF rTimer_Flow_L_ms >= rAlarm_Flow_Debounce_ms THEN
        bAlarm_Flow_L_Tripped := TRUE; (* Low Warning Active *)
    END_IF;
ELSIF rOut_VolumetricFlowRate_mLs >= (rAlarm_Flow_L_Limit_mLs + rAlarm_Flow_Deadband_mLs) THEN
    rTimer_Flow_L_ms := 0.0;
    bAlarm_Flow_L_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low-Low (LL) Trip Evaluation *)
IF (rOut_VolumetricFlowRate_mLs <= rAlarm_Flow_LL_Limit_mLs) THEN
    rTimer_Flow_LL_ms := rTimer_Flow_LL_ms + (rTs * 1000.0);
    IF rTimer_Flow_LL_ms >= rAlarm_Flow_Debounce_ms THEN
        bAlarm_Flow_LL_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rOut_VolumetricFlowRate_mLs >= (rAlarm_Flow_LL_Limit_mLs + rAlarm_Flow_Deadband_mLs) THEN
    rTimer_Flow_LL_ms := MAX(0.0, rTimer_Flow_LL_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_Flow_LL_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ALARM CHANNEL: APPARENT THIXOTROPIC VISCOSITY [Pa.s] *)
(* -------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Trip Evaluation *)
IF (rOut_EstimatedViscosity_Pa_s >= rAlarm_Visc_HH_Limit_Pas) THEN
    rTimer_Visc_HH_ms := rTimer_Visc_HH_ms + (rTs * 1000.0);
    IF rTimer_Visc_HH_ms >= rAlarm_Visc_Debounce_ms THEN
        bAlarm_Visc_HH_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rOut_EstimatedViscosity_Pa_s <= (rAlarm_Visc_HH_Limit_Pas - rAlarm_Visc_Deadband_Pas) THEN
    rTimer_Visc_HH_ms := MAX(0.0, rTimer_Visc_HH_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_Visc_HH_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* High (H) Warning Evaluation *)
IF (rOut_EstimatedViscosity_Pa_s >= rAlarm_Visc_H_Limit_Pas) THEN
    rTimer_Visc_H_ms := rTimer_Visc_H_ms + (rTs * 1000.0);
    IF rTimer_Visc_H_ms >= rAlarm_Visc_Debounce_ms THEN
        bAlarm_Visc_H_Tripped := TRUE; (* High Warning Active *)
    END_IF;
ELSIF rOut_EstimatedViscosity_Pa_s <= (rAlarm_Visc_H_Limit_Pas - rAlarm_Visc_Deadband_Pas) THEN
    rTimer_Visc_H_ms := 0.0;
    bAlarm_Visc_H_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low (L) Warning Evaluation *)
IF (rOut_EstimatedViscosity_Pa_s <= rAlarm_Visc_L_Limit_Pas) THEN
    rTimer_Visc_L_ms := rTimer_Visc_L_ms + (rTs * 1000.0);
    IF rTimer_Visc_L_ms >= rAlarm_Visc_Debounce_ms THEN
        bAlarm_Visc_L_Tripped := TRUE; (* Low Warning Active *)
    END_IF;
ELSIF rOut_EstimatedViscosity_Pa_s >= (rAlarm_Visc_L_Limit_Pas + rAlarm_Visc_Deadband_Pas) THEN
    rTimer_Visc_L_ms := 0.0;
    bAlarm_Visc_L_Tripped := FALSE; (* Auto-clear Warning *)
END_IF;

(* Low-Low (LL) Trip Evaluation *)
IF (rOut_EstimatedViscosity_Pa_s <= rAlarm_Visc_LL_Limit_Pas) THEN
    rTimer_Visc_LL_ms := rTimer_Visc_LL_ms + (rTs * 1000.0);
    IF rTimer_Visc_LL_ms >= rAlarm_Visc_Debounce_ms THEN
        bAlarm_Visc_LL_Tripped := TRUE; (* Latched Emergency Trip *)
    END_IF;
ELSIF rOut_EstimatedViscosity_Pa_s >= (rAlarm_Visc_LL_Limit_Pas + rAlarm_Visc_Deadband_Pas) THEN
    rTimer_Visc_LL_ms := MAX(0.0, rTimer_Visc_LL_ms - (rTs * 1000.0 * 2.0));
    IF bCmd_ResetAlarms THEN
        bAlarm_Visc_LL_Tripped := FALSE; (* Unlatch upon operator reset *)
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* MASTER ISA-18.2 ALARM SYNTHESIS & PRIORITY ESCALATION                                              *)
(* -------------------------------------------------------------------------------------------------- *)
bOut_FaultActive := bAlarm_PA_HH_Tripped OR bAlarm_PB_HH_Tripped OR bAlarm_MixP_HH_Tripped OR bAlarm_Vac_HH_Tripped OR bAlarm_TempA_HH_Tripped OR bAlarm_TempB_HH_Tripped OR bAlarm_TempNoz_HH_Tripped OR bAlarm_WidthErr_HH_Tripped OR bAlarm_HeightErr_HH_Tripped OR bAlarm_RatioErr_HH_Tripped OR bAlarm_Flow_HH_Tripped OR bAlarm_Visc_HH_Tripped OR
                    bAlarm_PA_LL_Tripped OR bAlarm_PB_LL_Tripped OR bAlarm_MixP_LL_Tripped OR bAlarm_Vac_LL_Tripped OR bAlarm_TempA_LL_Tripped OR bAlarm_TempB_LL_Tripped OR bAlarm_TempNoz_LL_Tripped OR bAlarm_WidthErr_LL_Tripped OR bAlarm_HeightErr_LL_Tripped OR bAlarm_RatioErr_LL_Tripped OR bAlarm_Flow_LL_Tripped OR bAlarm_Visc_LL_Tripped OR
                    bFailed_Press_PartA OR bFailed_Press_PartB OR bFailed_Press_MixHead OR bFailed_Vac_Degas OR
                    bLatchedSafetyFault OR bOverpressureBurstDiscTripped;

bOut_WarningActive := bAlarm_PA_H_Tripped OR bAlarm_PB_H_Tripped OR bAlarm_MixP_H_Tripped OR bAlarm_Vac_H_Tripped OR bAlarm_TempA_H_Tripped OR bAlarm_TempB_H_Tripped OR bAlarm_TempNoz_H_Tripped OR bAlarm_WidthErr_H_Tripped OR bAlarm_HeightErr_H_Tripped OR bAlarm_RatioErr_H_Tripped OR bAlarm_Flow_H_Tripped OR bAlarm_Visc_H_Tripped OR
                      bAlarm_PA_L_Tripped OR bAlarm_PB_L_Tripped OR bAlarm_MixP_L_Tripped OR bAlarm_Vac_L_Tripped OR bAlarm_TempA_L_Tripped OR bAlarm_TempB_L_Tripped OR bAlarm_TempNoz_L_Tripped OR bAlarm_WidthErr_L_Tripped OR bAlarm_HeightErr_L_Tripped OR bAlarm_RatioErr_L_Tripped OR bAlarm_Flow_L_Tripped OR bAlarm_Visc_L_Tripped OR
                      bDegraded_Press_PartA OR bDegraded_Press_PartB OR bDegraded_Press_MixHead OR bDegraded_Vac_Degas OR
                      (rIn_DrumLevelA_Pct <= 15.0) OR (rIn_DrumLevelB_Pct <= 15.0);

(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                      *)
(*          Rolling 50-Pack Statistical Process Control (SPC) Capability (Cp / Cpk) Engine              *)
(*          Battery Pack Floor Structural Tray Bead Geometry Quality Gate Certification                 *)
(* ==================================================================================================== *)

(* --- Step 7.1: Pack 32-Bit Master System Status Register (dwOut_SystemStatusWord) --- *)
dwOut_SystemStatusWord := 16#00000000;
IF bCmd_SystemEnable THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00000001; END_IF;
IF bOut_SystemReady THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00000002; END_IF;
IF bOut_DispensingActive THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00000004; END_IF;
IF (ePackML_CurrentState = 8) THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00000008; END_IF;
IF bOut_PurgeActive THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00000010; END_IF;
IF bOut_CalibrationActive THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00000020; END_IF;
IF bIn_RobotInMotion THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00000040; END_IF;
IF bCmd_DispenseNozzleShutoffValve THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00000080; END_IF;
IF bCmd_SnuffBackPistonActive THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00000100; END_IF;
IF bCmd_BufferRefillValveA THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00000200; END_IF;
IF bCmd_BufferRefillValveB THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00000400; END_IF;
IF bCmd_DegasAgitatorMotor THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00000800; END_IF;
IF bSafetyChainHealthy THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00001000; END_IF;
IF bIn_LaserProfilometer_Valid THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00002000; END_IF;
IF bOut_QualityGatePassed THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00004000; END_IF;
IF bOut_CycleComplete THEN dwOut_SystemStatusWord := dwOut_SystemStatusWord OR 16#00008000; END_IF;
(* Embed PackML state integer into upper word [bits 16..23] *)
dwOut_SystemStatusWord := dwOut_SystemStatusWord OR SHL(DINT_TO_DWORD(ePackML_CurrentState AND 16#000000FF), 16);

(* --- Step 7.2: Pack 32-Bit Process Diagnostic Register (dwOut_DiagnosticWord) --- *)
dwOut_DiagnosticWord := 16#00000000;
IF bDegraded_Press_PartA THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00000001; END_IF;
IF bDegraded_Press_PartB THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00000002; END_IF;
IF bDegraded_Press_MixHead THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00000004; END_IF;
IF bDegraded_Vac_Degas THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00000008; END_IF;
IF bFailed_Press_PartA THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00000010; END_IF;
IF bFailed_Press_PartB THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00000020; END_IF;
IF bFailed_Press_MixHead THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00000040; END_IF;
IF bFailed_Vac_Degas THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00000080; END_IF;
IF bIn_RobotCornerDecelZone THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00000100; END_IF;
IF (rIn_DrumLevelA_Pct <= 15.0) THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00000200; END_IF;
IF (rIn_DrumLevelB_Pct <= 15.0) THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00000400; END_IF;
IF bIn_LaserProfilometer_Error THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00000800; END_IF;
IF (rIn_LaserProfilometer_Intensity_Pct < 15.0) THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00001000; END_IF;
IF (rIn_LaserProfilometer_Intensity_Pct > 98.0) THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00002000; END_IF;
IF (rOut_EstimatedViscosity_Pa_s > 180.0) THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00004000; END_IF;
IF (rOut_ThixotropicRecoveryParam < 0.20) THEN dwOut_DiagnosticWord := dwOut_DiagnosticWord OR 16#00008000; END_IF;

(* --- Step 7.3: Pack 32-Bit Alarm Trip & Interlock Register (dwOut_AlarmTripWord) --- *)
dwOut_AlarmTripWord := 16#00000000;
IF bAlarm_PA_HH_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00000001; END_IF;
IF bAlarm_PB_HH_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00000002; END_IF;
IF bAlarm_MixP_HH_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00000004; END_IF;
IF bAlarm_Vac_HH_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00000008; END_IF;
IF bAlarm_TempA_HH_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00000010; END_IF;
IF bAlarm_TempB_HH_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00000020; END_IF;
IF bAlarm_TempNoz_HH_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00000040; END_IF;
IF bAlarm_WidthErr_HH_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00000080; END_IF;
IF bAlarm_HeightErr_HH_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00000100; END_IF;
IF bAlarm_RatioErr_HH_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00000200; END_IF;
IF bAlarm_Flow_HH_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00000400; END_IF;
IF bAlarm_Visc_HH_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00000800; END_IF;
IF bAlarm_PA_LL_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00001000; END_IF;
IF bAlarm_PB_LL_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00002000; END_IF;
IF bAlarm_MixP_LL_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00004000; END_IF;
IF bAlarm_Vac_LL_Tripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00008000; END_IF;
IF (NOT bEstopHealthy) THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00010000; END_IF;
IF (NOT bGateHealthy) THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00020000; END_IF;
IF (NOT bLightCurtainHealthy) THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00040000; END_IF;
IF bOverpressureBurstDiscTripped THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00080000; END_IF;
IF bLatchedSafetyFault THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00100000; END_IF;
IF bOut_SafeTorqueOff_STO THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#00200000; END_IF;
IF bOut_WarningActive THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#40000000; END_IF;
IF bOut_FaultActive THEN dwOut_AlarmTripWord := dwOut_AlarmTripWord OR 16#80000000; END_IF;

(* --- Step 7.4: Rolling 50-Pack Statistical Process Control (SPC) Capability Engine --- *)
(* On pack completion entry pulse, update historical buffer and evaluate Cpk *)
IF bPackML_StateEntry AND (ePackML_CurrentState = 16) THEN
    (* Calculate current pack mean bead width and height *)
    IF dintCalc_PackSampleCount >= 5 THEN
        arrSPC_BeadWidth_Buffer[iSPC_BufferPointer] := rCalc_PackWidthSum_mm / DINT_TO_REAL(dintCalc_PackSampleCount);
        arrSPC_BeadHeight_Buffer[iSPC_BufferPointer] := rCalc_PackHeightSum_mm / DINT_TO_REAL(dintCalc_PackSampleCount);
    ELSE
        arrSPC_BeadWidth_Buffer[iSPC_BufferPointer] := rIn_TargetBeadWidth_mm;
        arrSPC_BeadHeight_Buffer[iSPC_BufferPointer] := rIn_TargetBeadHeight_mm;
    END_IF;

    (* Advance circular buffer pointer *)
    iSPC_BufferPointer := iSPC_BufferPointer + 1;
    IF iSPC_BufferPointer > 50 THEN
        iSPC_BufferPointer := 1;
    END_IF;
    IF iSPC_SampleCount < 50 THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;

    (* Compute 50-Pack Sample Means *)
    rOut_SPC_BeadWidth_Mean_mm := 0.0;
    rOut_SPC_BeadHeight_Mean_mm := 0.0;
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[1];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[1];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[2];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[2];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[3];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[3];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[4];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[4];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[5];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[5];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[6];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[6];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[7];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[7];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[8];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[8];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[9];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[9];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[10];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[10];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[11];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[11];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[12];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[12];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[13];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[13];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[14];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[14];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[15];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[15];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[16];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[16];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[17];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[17];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[18];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[18];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[19];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[19];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[20];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[20];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[21];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[21];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[22];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[22];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[23];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[23];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[24];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[24];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[25];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[25];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[26];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[26];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[27];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[27];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[28];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[28];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[29];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[29];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[30];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[30];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[31];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[31];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[32];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[32];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[33];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[33];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[34];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[34];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[35];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[35];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[36];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[36];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[37];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[37];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[38];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[38];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[39];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[39];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[40];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[40];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[41];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[41];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[42];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[42];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[43];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[43];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[44];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[44];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[45];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[45];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[46];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[46];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[47];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[47];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[48];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[48];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[49];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[49];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm + arrSPC_BeadWidth_Buffer[50];
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm + arrSPC_BeadHeight_Buffer[50];
    rOut_SPC_BeadWidth_Mean_mm := rOut_SPC_BeadWidth_Mean_mm / 50.0;
    rOut_SPC_BeadHeight_Mean_mm := rOut_SPC_BeadHeight_Mean_mm / 50.0;

    (* Compute 50-Pack Sample Variances *)
    rOut_SPC_BeadWidth_StdDev_mm := 0.0;
    rOut_SPC_BeadHeight_StdDev_mm := 0.0;
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[1] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[1] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[1] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[1] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[2] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[2] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[2] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[2] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[3] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[3] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[3] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[3] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[4] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[4] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[4] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[4] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[5] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[5] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[5] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[5] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[6] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[6] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[6] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[6] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[7] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[7] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[7] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[7] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[8] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[8] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[8] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[8] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[9] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[9] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[9] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[9] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[10] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[10] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[10] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[10] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[11] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[11] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[11] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[11] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[12] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[12] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[12] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[12] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[13] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[13] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[13] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[13] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[14] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[14] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[14] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[14] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[15] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[15] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[15] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[15] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[16] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[16] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[16] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[16] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[17] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[17] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[17] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[17] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[18] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[18] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[18] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[18] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[19] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[19] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[19] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[19] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[20] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[20] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[20] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[20] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[21] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[21] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[21] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[21] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[22] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[22] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[22] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[22] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[23] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[23] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[23] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[23] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[24] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[24] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[24] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[24] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[25] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[25] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[25] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[25] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[26] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[26] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[26] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[26] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[27] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[27] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[27] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[27] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[28] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[28] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[28] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[28] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[29] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[29] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[29] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[29] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[30] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[30] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[30] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[30] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[31] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[31] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[31] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[31] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[32] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[32] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[32] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[32] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[33] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[33] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[33] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[33] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[34] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[34] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[34] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[34] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[35] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[35] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[35] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[35] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[36] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[36] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[36] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[36] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[37] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[37] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[37] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[37] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[38] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[38] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[38] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[38] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[39] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[39] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[39] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[39] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[40] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[40] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[40] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[40] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[41] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[41] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[41] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[41] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[42] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[42] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[42] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[42] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[43] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[43] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[43] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[43] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[44] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[44] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[44] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[44] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[45] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[45] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[45] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[45] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[46] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[46] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[46] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[46] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[47] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[47] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[47] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[47] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[48] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[48] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[48] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[48] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[49] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[49] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[49] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[49] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := rOut_SPC_BeadWidth_StdDev_mm + ((arrSPC_BeadWidth_Buffer[50] - rOut_SPC_BeadWidth_Mean_mm) * (arrSPC_BeadWidth_Buffer[50] - rOut_SPC_BeadWidth_Mean_mm));
    rOut_SPC_BeadHeight_StdDev_mm := rOut_SPC_BeadHeight_StdDev_mm + ((arrSPC_BeadHeight_Buffer[50] - rOut_SPC_BeadHeight_Mean_mm) * (arrSPC_BeadHeight_Buffer[50] - rOut_SPC_BeadHeight_Mean_mm));
    rOut_SPC_BeadWidth_StdDev_mm := SQRT(MAX(0.00001, rOut_SPC_BeadWidth_StdDev_mm / 49.0));
    rOut_SPC_BeadHeight_StdDev_mm := SQRT(MAX(0.00001, rOut_SPC_BeadHeight_StdDev_mm / 49.0));

    (* Compute Process Capability Index Cpk for Bead Width *)
    rOut_SPC_BeadWidth_Cpk := MIN(
        (rSPC_Width_USL_mm - rOut_SPC_BeadWidth_Mean_mm) / (3.0 * MAX(0.001, rOut_SPC_BeadWidth_StdDev_mm)),
        (rOut_SPC_BeadWidth_Mean_mm - rSPC_Width_LSL_mm) / (3.0 * MAX(0.001, rOut_SPC_BeadWidth_StdDev_mm))
    );

    (* Compute Process Capability Index Cpk for Bead Height *)
    rOut_SPC_BeadHeight_Cpk := MIN(
        (rSPC_Height_USL_mm - rOut_SPC_BeadHeight_Mean_mm) / (3.0 * MAX(0.001, rOut_SPC_BeadHeight_StdDev_mm)),
        (rOut_SPC_BeadHeight_Mean_mm - rSPC_Height_LSL_mm) / (3.0 * MAX(0.001, rOut_SPC_BeadHeight_StdDev_mm))
    );
END_IF;

END_FUNCTION_BLOCK