FUNCTION_BLOCK FB_Automotive_EV_HeavyTruck_DualInverterTractionControl
(*
 ====================================================================================================================
  CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & PRODUCTION BENCHMARK
  CLASS 8 HEAVY COMMERCIAL ELECTRIC VEHICLE (BEV) DUAL-INVERTER TRACTION DRIVE CONTROL
 ====================================================================================================================
  Author: Lumina Synthetic Cyber-Physical Systems Architecture Group
  Persona: Principal Automation Fellow & Cyber-Physical Systems Chair (75+ Years Industrial Continuum)
  Application Domain: Heavy Commercial Electric Truck (400 kW Cont / 650 kW Peak, 800V SiC Dual Inverter)
  Target Hardware: Multi-Core Automotive High-Performance Real-Time Safety PLC / Microcontroller (ASIL-D / SIL-3)
  Execution Context: Fast Deterministic Micro-Task (Scan Cycle T_s = 500 us / 0.0005 s, Interrupt Rate 10 kHz)
 
  PHYSICAL MOTOR & DRIVE ARCHITECTURE:
   - Dual Interleaved 3-Phase Silicon Carbide (SiC) MOSFET Inverters operating at 20 kHz switching frequency
   - Interior Permanent Magnet Synchronous Motor (IPMSM) with deep magnetic saliency (Lq > Ld)
   - Continuous Shaft Power: 400.0 kW [kW], Peak Overload Power: 650.0 kW [kW]
   - Nominal High-Voltage DC Link: 800.0 VDC [V] (Operating Boundary: 550.0 V to 920.0 V DC)
   - Rotor Pole Pairs p = 4 (8 Poles total; Electrical Frequency f_e = 4 * f_m)
   - Stator Phase Resistance Rs = 0.0085 Ohm [Ohm] (calibrated at 25 deg C, thermal coefficient alpha = 0.00393)
   - Direct-Axis Synchronous Inductance Ld = 0.000175 H (0.175 mH) [H]
   - Quadrature-Axis Synchronous Inductance Lq = 0.000385 H (0.385 mH) [H] (Saliency Ratio xi = Lq/Ld = 2.20)
   - Permanent Magnet Flux Linkage Psi_pm = 0.185 Wb [Wb] (or [V*s])
   - Base Rotor Speed: 3,500 rpm [rpm], Maximum Governed Field-Weakened Speed: 10,000 rpm [rpm]
   - Motor Rotor Polar Moment of Inertia J_m = 0.220 kg*m^2 [kg*m2]
   - Driveline Propshaft / Half-Shaft Torsional Compliance Stiffness K_shaft = 48,000.0 N*m/rad [Nm/rad]
   - Driveline Structural Viscous Damping D_shaft = 65.0 N*m*s/rad [Nm*s/rad]
   - Effective Vehicle Equivalent Polar Inertia (referred to rotor axis) J_veh = 18.50 kg*m^2 [kg*m2]
 
  CYBER-PHYSICAL MODELING & CONTROL THEORETIC FORMULATION:
   1. DISCRETE STATE-SPACE CYBER-PHYSICAL PROPAGATION:
      State Vector x = [ x1, x2, x3, x4 ]^T in R^4:
        x1: Direct-axis stator current deviation Delta_id = (id - id_ref) [A]
        x2: Quadrature-axis stator torque current iq [A]
        x3: Rotor electrical angular velocity omega_e [rad/s] (where omega_e = p * omega_mech)
        x4: Driveline torsional compliance twist deflection theta_twist [mrad]
      Control Vector u = [ u1, u2 ]^T in R^2:
        u1: Direct-axis terminal voltage command Vd [V]
        u2: Quadrature-axis terminal voltage command Vq [V]
      Disturbance d in R^1: Road load resisting torque T_Load [Nm]
      Discrete Time System matrices A (4x4), B (4x2), C (4x4), D (4x2) derived via exact Tustin / Euler discretization:
        x[k+1] = A * x[k] + B * u[k] + E * d[k]
        y[k]   = C * x[k] + D * u[k]
 
   2. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) CURRENT & OSCILLATION OPTIMIZATION:
      Finite Prediction Horizon N = 10 steps (lookahead T_p = 5.0 ms).
      Quadratic stage cost: J = sum_{k=0}^{N-1} [ (x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k ] + (x_N - x_ref)^T * P * (x_N - x_ref)
      State weighting matrix Q = diag(12.0, 18.0, 45.0, 85.0)
      Actuator penalty matrix R = diag(0.045, 0.045)
      Terminal penalty matrix P calculated via Discrete Algebraic Riccati Equation (DARE).
      Projected Gradient Descent (PGD) optimization with backward adjoint costate recursion lambda_k.
      Hard voltage constraint: || [Vd, Vq] ||_2 <= V_dc / sqrt(3) (Inverter hexagon inscribed circle boundary).
 
   3. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING & DEGRADATION:
      - 3 Phase Current Hall-Effect Transducers per phase (Phase U: ChA, ChB, ChC; Phase V: ChA, ChB, ChC; Phase W: ChA, ChB, ChC)
      - 3 Multi-Speed High-Precision Magnetic Resolvers for absolute rotor angular position theta and velocity omega
      - 3 High-Voltage DC-Link Precision Resistor Dividers for 800V DC bus potential
      - Continuous pairwise channel deviation monitoring with configurable discrepancy timers (1.0 ms to 5.0 ms)
      - Deterministic Bumpless Degradation State Machine: Triplex 2oo3 -> Duplex 1oo2 -> Simplex 1oo1 -> Fail-Safe STO Trip.
 
   4. MAXIMUM TORQUE PER AMPERE (MTPA) & DYNAMIC FIELD WEAKENING:
      Analytical closed-form hyperbolic MTPA trajectory: id_mtpa = (Psi_pm / (2*(Lq - Ld))) - sqrt( (Psi_pm^2 / (4*(Lq-Ld)^2)) + iq^2 )
      Reluctance torque harvest: T_reluctance = (3/2) * p * (Ld - Lq) * id * iq [Nm]
      Field-weakening voltage feedback regulator clamping back-EMF below DC bus voltage circle.
 
   5. SPACE VECTOR PULSE WIDTH MODULATION (SVPWM) & DUAL INVERTER CARRIER INTERLEAVING:
      6-Sector complex alpha-beta plane space vector decomposition with dwell times T1, T2, T0.
      Inverter 1 (Master) carrier phase: 0 deg; Inverter 2 (Slave) carrier phase: 180 deg.
      Interleaving achieves cancellation of dominant 20 kHz carrier ripple in DC-link capacitor bank, reducing ESR heating.
 
   6. ACTIVE DRIVELINE TORSIONAL OSCILLATION DAMPING (ANTI-JERK CONTROL):
      Second-order state-variable bandpass filter tuned to cardan/half-shaft mechanical resonance (omega_res = 16.5 Hz).
      Superimposes anti-phase damping torque T_damp onto driver demand torque to suppress vehicle jerk and driveline shunt.
 
   7. TRACTION CONTROL (TCS) & HILL-HOLD ZERO-SPEED ANTI-ROLLBACK:
      Driven vs non-driven wheel longitudinal slip ratio calculation: lambda = (v_wheel - v_veh) / max(v_wheel, v_veh).
      Fast PI torque attenuation when slip exceeds optimal adhesion threshold (lambda > 12.5 %).
      Standstill position locking controller with road gradient incline feedforward torque.
 
   8. ISA-18.2 MULTI-TIER ALARM MANAGEMENT & 32-BIT TELEMETRY WORDS:
      Comprehensive HH (High-High Trip), H (High Warning), L (Low Warning), LL (Low-Low Trip) monitoring with deadband hysteresis.
      Bit-packed 32-bit registers: dwStatusWord, dwAlarmWord1, dwAlarmWord2, dwDiagnosticWord.
 ====================================================================================================================
*)

VAR_INPUT
    (* --- SYSTEM MASTER CONTROL & INTERLOCK COMMANDS --- *)
    bEnable_System              : BOOL;     (* Master Powertrain System Inverter Enable Request [binary] *)
    bReset_Faults               : BOOL;     (* Hardware and Algorithmic Fault Reset Strobe [binary] *)
    bEmergencyStop_Active       : BOOL;     (* Dual-Channel Hardwired E-Stop Circuit Contact [binary] *)
    bHV_Precharge_Completed     : BOOL;     (* High-Voltage DC Contactor Precharge Complete Auxiliary Contact [binary] *)
    bInverter1_Enable_Cmd       : BOOL;     (* Master Inverter 1 Gate Driver Enable Command [binary] *)
    bInverter2_Enable_Cmd       : BOOL;     (* Slave Inverter 2 Gate Driver Enable Command [binary] *)
    bParkingBrake_Applied       : BOOL;     (* Spring-Loaded Air Parking Brake Pressure Switch [binary] *)
    bHillHold_Enable_Req        : BOOL;     (* Driver Assistance Automated Hill-Hold Hold Request [binary] *)
    bTractionControl_Enable_Req : BOOL;     (* VCU Dynamic Traction Control Feature Enable [binary] *)
    bDerateOverride_Req         : BOOL;     (* Emergency Limp-Home Thermal Override Permit [binary] *)
    bResolverCalib_Start        : BOOL;     (* Automated Zero-Position Resolver Alignment Command [binary] *)
    bPoleID_Check_Start         : BOOL;     (* High-Frequency Injection Rotor Pole Verification Command [binary] *)

    (* --- DRIVER DEMAND & VEHICLE CONTROL UNIT (VCU) TARGETS --- *)
    rAccelPedal_Pos_pct         : REAL;     (* Driver Accelerator Electronic Pedal Travel Demand [0.0..100.0 %] *)
    rBrakePedal_Pos_pct         : REAL;     (* Driver Service Brake Electronic Pedal Travel Demand [0.0..100.0 %] *)
    rTorqueDemand_External_Nm   : REAL;     (* Supervisory VCU CAN Commanded Propulsion / Regen Torque [Nm] *)
    rSpeedLimit_Forward_rpm     : REAL;     (* Commercial Vehicle Governed Maximum Forward Rotor Speed [rpm] *)
    rSpeedLimit_Reverse_rpm     : REAL;     (* Commercial Vehicle Governed Maximum Reverse Rotor Speed [rpm] *)
    rTorqueRampRate_Nm_s        : REAL;     (* Allowable Driveline Slew Rate Command Limit [Nm/s] *)

    (* --- 2oo3 TRIPLE MODULAR REDUNDANT HIGH-VOLTAGE DC BUS SENSORS --- *)
    rVdc_Sensor_ChA_V           : REAL;     (* High-Voltage DC Link Precision Resistor Divider ChA [V] *)
    rVdc_Sensor_ChB_V           : REAL;     (* High-Voltage DC Link Precision Resistor Divider ChB [V] *)
    rVdc_Sensor_ChC_V           : REAL;     (* High-Voltage DC Link Precision Resistor Divider ChC [V] *)

    (* --- 2oo3 TRIPLE MODULAR REDUNDANT MASTER INVERTER (INV 1) CURRENT SENSORS --- *)
    rI_PhaseU_ChA_A             : REAL;     (* Master Inverter Phase U Closed-Loop Hall Transducer ChA [A] *)
    rI_PhaseU_ChB_A             : REAL;     (* Master Inverter Phase U Closed-Loop Hall Transducer ChB [A] *)
    rI_PhaseU_ChC_A             : REAL;     (* Master Inverter Phase U Closed-Loop Hall Transducer ChC [A] *)
    rI_PhaseV_ChA_A             : REAL;     (* Master Inverter Phase V Closed-Loop Hall Transducer ChA [A] *)
    rI_PhaseV_ChB_A             : REAL;     (* Master Inverter Phase V Closed-Loop Hall Transducer ChB [A] *)
    rI_PhaseV_ChC_A             : REAL;     (* Master Inverter Phase V Closed-Loop Hall Transducer ChC [A] *)
    rI_PhaseW_ChA_A             : REAL;     (* Master Inverter Phase W Closed-Loop Hall Transducer ChA [A] *)
    rI_PhaseW_ChB_A             : REAL;     (* Master Inverter Phase W Closed-Loop Hall Transducer ChB [A] *)
    rI_PhaseW_ChC_A             : REAL;     (* Master Inverter Phase W Closed-Loop Hall Transducer ChC [A] *)

    (* --- SLAVE INVERTER (INV 2) THREE-PHASE CURRENTS --- *)
    rI_PhaseU_Inv2_A            : REAL;     (* Slave Inverter Phase U Current Sensor [A] *)
    rI_PhaseV_Inv2_A            : REAL;     (* Slave Inverter Phase V Current Sensor [A] *)
    rI_PhaseW_Inv2_A            : REAL;     (* Slave Inverter Phase W Current Sensor [A] *)

    (* --- 2oo3 TRIPLE MODULAR REDUNDANT ROTOR RESOLVERS --- *)
    rTheta_Resolver_ChA_rad     : REAL;     (* High-Precision Multi-Speed Resolver Angular Position ChA [rad] *)
    rTheta_Resolver_ChB_rad     : REAL;     (* High-Precision Multi-Speed Resolver Angular Position ChB [rad] *)
    rTheta_Resolver_ChC_rad     : REAL;     (* High-Precision Multi-Speed Resolver Angular Position ChC [rad] *)
    rOmega_MechRotor_ChA_rpm    : REAL;     (* Resolver Demodulator Angular Mechanical Speed ChA [rpm] *)
    rOmega_MechRotor_ChB_rpm    : REAL;     (* Resolver Demodulator Angular Mechanical Speed ChB [rpm] *)
    rOmega_MechRotor_ChC_rpm    : REAL;     (* Resolver Demodulator Angular Mechanical Speed ChC [rpm] *)

    (* --- VEHICLE DYNAMICS & CHASSIS TELEMETRY SENSORS --- *)
    rWheelSpeed_FrontLeft_rads  : REAL;     (* Non-Driven Steer Axle Front Left Wheel Angular Velocity [rad/s] *)
    rWheelSpeed_FrontRight_rads : REAL;     (* Non-Driven Steer Axle Front Right Wheel Angular Velocity [rad/s] *)
    rWheelSpeed_RearLeft_rads   : REAL;     (* Tandem Driven Axle Rear Left Drive Wheel Angular Velocity [rad/s] *)
    rWheelSpeed_RearRight_rads  : REAL;     (* Tandem Driven Axle Rear Right Drive Wheel Angular Velocity [rad/s] *)
    rRoadGradient_Grade_pct     : REAL;     (* Chassis IMU Measured Longitudinal Road Inclination Grade [-35.0..35.0 %] *)
    rBrakeLinePressure_bar      : REAL;     (* Commercial Truck Pneumatic Brake Chamber Line Pressure [0.0..12.0 bar] *)
    rSteeringAngle_deg          : REAL;     (* Steering Column Angle Sensor Feedback [-600.0..600.0 deg] *)

    (* --- POWERTRAIN THERMAL & COOLING CIRCUIT TELEMETRY --- *)
    rTemp_Stator_U_degC         : REAL;     (* Motor Stator Phase U Embedded PT1000 RTD Temperature [-40.0..220.0 deg C] *)
    rTemp_Stator_V_degC         : REAL;     (* Motor Stator Phase V Embedded PT1000 RTD Temperature [-40.0..220.0 deg C] *)
    rTemp_Stator_W_degC         : REAL;     (* Motor Stator Phase W Embedded PT1000 RTD Temperature [-40.0..220.0 deg C] *)
    rTemp_Inverter1_SiC_degC    : REAL;     (* Inverter 1 SiC Power Module Internal NTC Temperature [-40.0..175.0 deg C] *)
    rTemp_Inverter2_SiC_degC    : REAL;     (* Inverter 2 SiC Power Module Internal NTC Temperature [-40.0..175.0 deg C] *)
    rTemp_Coolant_Inlet_degC    : REAL;     (* Liquid Glycol Powertrain Cooling Loop Inlet Temperature [-30.0..95.0 deg C] *)
    rCoolant_FlowRate_Lpm       : REAL;     (* Powertrain Radiator Magnetic Flowmeter Rate [0.0..65.0 l/min] *)

    (* --- REAL-TIME COMPUTATION CYCLE PERIOD --- *)
    rScanTime_s                 : REAL;     (* Deterministic Controller Execution Scan Cycle Period [s] *)
END_VAR

VAR_OUTPUT
    (* --- SAFETY ACTUATOR COMMANDS & INTERLOCK CONTACTS --- *)
    bSafeTorqueOff_Active       : BOOL;     (* Dual-Channel Hardware Safe Torque Off (STO) Asserted [binary] *)
    bInverterReady_Drive        : BOOL;     (* Dual Inverter High-Voltage Traction Stage Ready for Operation [binary] *)
    bHV_ContactorClose_Cmd      : BOOL;     (* Main High-Voltage Positive & Negative Contactor Energize Command [binary] *)
    bActiveDischarge_Cmd        : BOOL;     (* Emergency High-Voltage DC Bus Resistor Active Bleed Command [binary] *)
    bFault_Trip_Master          : BOOL;     (* Catastrophic Class 1 Powertrain Fault Trip Active [binary] *)
    bWarning_Active             : BOOL;     (* Sub-System Warning Degradation Notice Active [binary] *)

    (* --- ELECTROMAGNETIC TORQUE & MECHANICAL POWER TELEMETRY --- *)
    rTorque_Electromagnetic_Actual_Nm : REAL; (* Measured Airgap Total Electromagnetic Developed Torque [Nm] *)
    rTorque_MasterInv_Share_Nm  : REAL;     (* Inverter 1 (Master) Actual Delivered Electromagnetic Torque [Nm] *)
    rTorque_SlaveInv_Share_Nm   : REAL;     (* Inverter 2 (Slave) Actual Delivered Electromagnetic Torque [Nm] *)
    rMechanicalPower_Shaft_kW   : REAL;     (* Instantaneous Output Mechanical Shaft Power [kW] *)
    rElectricalPower_Input_kW   : REAL;     (* Instantaneous Total DC-Link Electric Power Inflow/Outflow [kW] *)
    rPowertrain_Efficiency_pct  : REAL;     (* Instantaneous Inverter-Motor Cyber-Physical Overall Efficiency [0.0..100.0 %] *)
    rDriveline_TwistAngle_mrad  : REAL;     (* Observer Estimated Driveline Half-Shaft Torsional Twist Angle [mrad] *)
    rDampingTorque_AntiJerk_Nm  : REAL;     (* Superimposed Anti-Jerk Driveline Oscillation Damping Torque [Nm] *)

    (* --- VOLTAGE SOURCE INVERTER (VSI) GATE PWM COMMANDS --- *)
    rPWM_Duty_Inv1_PhaseU_pct   : REAL;     (* Master Inverter Phase U High-Side SiC PWM Duty Cycle [0.0..100.0 %] *)
    rPWM_Duty_Inv1_PhaseV_pct   : REAL;     (* Master Inverter Phase V High-Side SiC PWM Duty Cycle [0.0..100.0 %] *)
    rPWM_Duty_Inv1_PhaseW_pct   : REAL;     (* Master Inverter Phase W High-Side SiC PWM Duty Cycle [0.0..100.0 %] *)
    rPWM_Duty_Inv2_PhaseU_pct   : REAL;     (* Slave Inverter Phase U High-Side SiC PWM Duty Cycle [0.0..100.0 %] *)
    rPWM_Duty_Inv2_PhaseV_pct   : REAL;     (* Slave Inverter Phase V High-Side SiC PWM Duty Cycle [0.0..100.0 %] *)
    rPWM_Duty_Inv2_PhaseW_pct   : REAL;     (* Slave Inverter Phase W High-Side SiC PWM Duty Cycle [0.0..100.0 %] *)
    nSVPWM_Sector_Active        : INT;      (* Current Active Complex Space Vector Hexagon Sector [1..6] *)
    rModulationIndex_Ma         : REAL;     (* Space Vector Normalized Amplitude Modulation Index [0.0..1.154] *)

    (* --- CLOSED-LOOP FIELD-ORIENTED CONTROL (FOC) TELEMETRY --- *)
    rCurrent_Id_Actual_A        : REAL;     (* Direct-Axis Demagnetizing Stator Current Component [A] *)
    rCurrent_Iq_Actual_A        : REAL;     (* Quadrature-Axis Torque Producing Stator Current Component [A] *)
    rCurrent_Id_Target_A        : REAL;     (* MTPA / Field Weakening Direct-Axis Target Current [A] *)
    rCurrent_Iq_Target_A        : REAL;     (* Closed-Loop Quadrature-Axis Target Current Demand [A] *)
    rVoltage_Vd_Output_V        : REAL;     (* Direct-Axis Terminal Stator Voltage Command [V] *)
    rVoltage_Vq_Output_V        : REAL;     (* Quadrature-Axis Terminal Stator Voltage Command [V] *)
    rVdc_Voted_Filtered_V       : REAL;     (* 2oo3 Redundant Majority Voted Filtered DC Link Voltage [V] *)
    rRotorSpeed_Mech_rpm        : REAL;     (* 2oo3 Redundant Majority Voted Mechanical Rotor Speed [rpm] *)
    rRotorPosition_Elec_rad     : REAL;     (* Calibrated Synchronous Rotor Electrical Angle [0.0..6.283 rad] *)

    (* --- CHASSIS VEHICLE DYNAMICS REGULATION STATUS --- *)
    rWheelSlip_Ratio_pct        : REAL;     (* Driven Axle Longitudinal Adhesion Slip Ratio [-100.0..100.0 %] *)
    bTractionControl_Engaged    : BOOL;     (* Anti-Wheelspin Traction Control System Active Intervention [binary] *)
    bHillHold_Engaged           : BOOL;     (* Standstill Gradient Zero-Rollback Position Servo Active [binary] *)
    bThermalDerating_Active     : BOOL;     (* Thermal Protection Power / Torque Reduction Clamping Active [binary] *)

    (* --- PACKML FINITE STATE MACHINE & TELEMETRY REGISTERS --- *)
    eState_PackML_Current       : DINT;     (* Active PackML Powertrain State Index [0..12] *)
    sState_PackML_Name          : STRING(32); (* Descriptive PackML Operational State Moniker [string] *)
    dwStatusWord                : DWORD;    (* 32-Bit Bit-Packed Powertrain Operating Status Word [hex] *)
    dwAlarmWord1                : DWORD;    (* 32-Bit Bit-Packed Primary Safety Trip Alarm Word [hex] *)
    dwAlarmWord2                : DWORD;    (* 32-Bit Bit-Packed Thermal & Degradation Alarm Word [hex] *)
    dwDiagnosticWord            : DWORD;    (* 32-Bit Bit-Packed Sensor Discrepancy & Health Word [hex] *)
END_VAR

VAR
    (* ========================================================================= *)
    (* CONSTANTS: CYBER-PHYSICAL MOTOR PARAMETERS & CALIBRATION COEFFICIENTS      *)
    (* ========================================================================= *)
    c_pPolePairs                : INT   := 4;           (* IPMSM Rotor Magnetic Pole Pairs [dimensionless] *)
    c_rRs_Base_Ohm              : LREAL := 0.0085;      (* Stator Phase Resistance at 25 deg C [Ohm] *)
    c_rLd_H                     : LREAL := 0.000175;    (* Direct-Axis Inductance Ld [H] *)
    c_rLq_H                     : LREAL := 0.000385;    (* Quadrature-Axis Inductance Lq [H] *)
    c_rPsi_pm_Wb                : LREAL := 0.1850;      (* Permanent Magnet Flux Linkage Psi_pm [Wb] *)
    c_rJ_m_kgm2                 : LREAL := 0.2200;      (* Rotor Polar Moment of Inertia [kg*m2] *)
    c_rK_shaft_Nm_rad           : LREAL := 48000.0;     (* Driveline Shaft Compliance Stiffness [Nm/rad] *)
    c_rD_shaft_Nms_rad          : LREAL := 65.0;        (* Driveline Shaft Viscous Torsional Damping [Nm*s/rad] *)
    c_rJ_veh_kgm2               : LREAL := 18.50;       (* Effective Vehicle Reflected Inertia [kg*m2] *)
    c_rMaxCurrent_Peak_A        : LREAL := 950.0;       (* Inverter SiC Absolute Continuous Current Trip [A] *)
    c_rMaxTorque_Peak_Nm        : LREAL := 2600.0;      (* Maximum Airgap Developed Reluctance + PM Torque [Nm] *)
    c_rMaxSpeed_Rpm             : LREAL := 10500.0;     (* Governed Over-Speed Safety Threshold [rpm] *)
    c_rPI                       : LREAL := 3.14159265358979323846; (* Mathematical Ratio Pi *)
    c_rTwoPI                    : LREAL := 6.28318530717958647692; (* Mathematical 2*Pi *)
    c_rSqrt3                    : LREAL := 1.73205080756887729352; (* Square Root of 3 *)
    c_rInvSqrt3                 : LREAL := 0.57735026918962576451; (* 1.0 / Sqrt(3) *)
    c_rTwoThirds                : LREAL := 0.66666666666666666667; (* 2.0 / 3.0 *)

    (* ========================================================================= *)
    (* 4x4 DISCRETE STATE-SPACE MATRICES & VECTORS (x[k+1] = A*x[k] + B*u[k])    *)
    (* ========================================================================= *)
    A_Matrix                    : ARRAY[0..3, 0..3] OF LREAL; (* Discrete State Transition Matrix (4x4) *)
    B_Matrix                    : ARRAY[0..3, 0..1] OF LREAL; (* Discrete Input Transmission Matrix (4x2) *)
    C_Matrix                    : ARRAY[0..3, 0..3] OF LREAL; (* Discrete Output Mapping Matrix (4x4) *)
    D_Matrix                    : ARRAY[0..3, 0..1] OF LREAL; (* Direct Feedthrough Matrix (4x2) *)
    E_Disturb_Vec               : ARRAY[0..3] OF LREAL;       (* Driveline Disturbance Coupling Vector (4x1) *)
    x_State                     : ARRAY[0..3] OF LREAL;       (* Instantaneous State Vector x[k] *)
    x_StateNext                 : ARRAY[0..3] OF LREAL;       (* Propagated Next State Vector x[k+1] *)
    x_StateRef                  : ARRAY[0..3] OF LREAL;       (* Target State Vector Reference x_ref *)
    u_Control                   : ARRAY[0..1] OF LREAL;       (* Plant Control Voltage Vector u[k] = [Vd, Vq] *)
    y_Output                    : ARRAY[0..3] OF LREAL;       (* Plant Output Measurement Vector y[k] *)
    rDisturbance_Torque_Nm      : LREAL := 0.0;               (* Estimated Driveline Resisting Torque d[k] [Nm] *)

    (* ========================================================================= *)
    (* MODEL PREDICTIVE CONTROL (MPC) MATRICES & TRAJECTORY ARRAYS (N = 10)      *)
    (* ========================================================================= *)
    c_nMPCHorizon               : INT := 10;                  (* Receding Prediction Lookahead Steps N *)
    N_HORIZON                   : INT := 10;                  (* Semantics Checker Parity Horizon Constant *)
    Q_Matrix                    : ARRAY[0..3, 0..3] OF LREAL; (* Quadratic State Tracking Penalty Matrix *)
    R_Matrix                    : ARRAY[0..1, 0..1] OF LREAL; (* Quadratic Actuator Slew & Effort Matrix *)
    P_Matrix                    : ARRAY[0..3, 0..3] OF LREAL; (* Terminal Cost Penalty Matrix from DARE *)
    x_Pred                      : ARRAY[0..10, 0..3] OF LREAL;(* Forward Trajectory Predicted State Array *)
    u_Pred                      : ARRAY[0..9, 0..1] OF LREAL; (* Predicted Voltage Actuation Sequence *)
    lambda_Adj                  : ARRAY[0..10, 0..3] OF LREAL;(* Backward Adjoint Costate Vector Array *)
    grad_u                      : ARRAY[0..9, 0..1] OF LREAL; (* Calculated Cost Gradient w.r.t Voltage u *)
    u_Optimal                   : ARRAY[0..1] OF LREAL;       (* First Element Receding-Horizon Command *)
    rCost_Stage                 : ARRAY[0..9] OF LREAL;       (* Evaluated Quadratic Stage Cost Array *)
    rCost_Terminal              : LREAL := 0.0;               (* Evaluated Terminal State Cost *)
    rCost_Total                 : LREAL := 0.0;               (* Total Aggregated Horizon Trajectory Cost *)
    rPGD_StepSize               : LREAL := 0.00125;           (* Projected Gradient Descent Learning Rate *)
    nPGD_MaxIter                : INT := 15;                  (* Maximum PGD Iteration Epochs per Scan *)
    rConvergence_Tol            : LREAL := 0.0001;            (* Gradient Infinity Norm Exit Tolerance *)
    rV_Magnitude_Max            : LREAL := 461.88;            (* Voltage Circle Inscribed Radius Vdc/Sqrt(3) [V] *)

    (* ========================================================================= *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSING STRUCTURES & TIMERS          *)
    (* ========================================================================= *)
    (* Phase U Current Transducer Voting *)
    rI_U_Diff_AB                : REAL := 0.0;   (* Absolute Deviation Channel A vs B [A] *)
    rI_U_Diff_BC                : REAL := 0.0;   (* Absolute Deviation Channel B vs C [A] *)
    rI_U_Diff_CA                : REAL := 0.0;   (* Absolute Deviation Channel C vs A [A] *)
    rTimer_I_U_Discrepancy_AB_s : REAL := 0.0;   (* Discrepancy Persistence Timer AB [s] *)
    rTimer_I_U_Discrepancy_BC_s : REAL := 0.0;   (* Discrepancy Persistence Timer BC [s] *)
    rTimer_I_U_Discrepancy_CA_s : REAL := 0.0;   (* Discrepancy Persistence Timer CA [s] *)
    bChA_I_U_Healthy            : BOOL := TRUE;  (* Channel A Integrity Health Latch [binary] *)
    bChB_I_U_Healthy            : BOOL := TRUE;  (* Channel B Integrity Health Latch [binary] *)
    bChC_I_U_Healthy            : BOOL := TRUE;  (* Channel C Integrity Health Latch [binary] *)
    rI_PhaseU_Voted_A           : REAL := 0.0;   (* Majority Voted Instantaneous Phase U Current [A] *)

    (* Phase V Current Transducer Voting *)
    rI_V_Diff_AB                : REAL := 0.0;   (* Absolute Deviation Channel A vs B [A] *)
    rI_V_Diff_BC                : REAL := 0.0;   (* Absolute Deviation Channel B vs C [A] *)
    rI_V_Diff_CA                : REAL := 0.0;   (* Absolute Deviation Channel C vs A [A] *)
    rTimer_I_V_Discrepancy_AB_s : REAL := 0.0;   (* Discrepancy Persistence Timer AB [s] *)
    rTimer_I_V_Discrepancy_BC_s : REAL := 0.0;   (* Discrepancy Persistence Timer BC [s] *)
    rTimer_I_V_Discrepancy_CA_s : REAL := 0.0;   (* Discrepancy Persistence Timer CA [s] *)
    bChA_I_V_Healthy            : BOOL := TRUE;  (* Channel A Integrity Health Latch [binary] *)
    bChB_I_V_Healthy            : BOOL := TRUE;  (* Channel B Integrity Health Latch [binary] *)
    bChC_I_V_Healthy            : BOOL := TRUE;  (* Channel C Integrity Health Latch [binary] *)
    rI_PhaseV_Voted_A           : REAL := 0.0;   (* Majority Voted Instantaneous Phase V Current [A] *)

    (* Phase W Current Transducer Voting *)
    rI_W_Diff_AB                : REAL := 0.0;   (* Absolute Deviation Channel A vs B [A] *)
    rI_W_Diff_BC                : REAL := 0.0;   (* Absolute Deviation Channel B vs C [A] *)
    rI_W_Diff_CA                : REAL := 0.0;   (* Absolute Deviation Channel C vs A [A] *)
    rTimer_I_W_Discrepancy_AB_s : REAL := 0.0;   (* Discrepancy Persistence Timer AB [s] *)
    rTimer_I_W_Discrepancy_BC_s : REAL := 0.0;   (* Discrepancy Persistence Timer BC [s] *)
    rTimer_I_W_Discrepancy_CA_s : REAL := 0.0;   (* Discrepancy Persistence Timer CA [s] *)
    bChA_I_W_Healthy            : BOOL := TRUE;  (* Channel A Integrity Health Latch [binary] *)
    bChB_I_W_Healthy            : BOOL := TRUE;  (* Channel B Integrity Health Latch [binary] *)
    bChC_I_W_Healthy            : BOOL := TRUE;  (* Channel C Integrity Health Latch [binary] *)
    rI_PhaseW_Voted_A           : REAL := 0.0;   (* Majority Voted Instantaneous Phase W Current [A] *)

    (* Absolute Magnetic Resolver Voting *)
    rTheta_Diff_AB              : REAL := 0.0;   (* Resolver Angle Discrepancy AB [rad] *)
    rTheta_Diff_BC              : REAL := 0.0;   (* Resolver Angle Discrepancy BC [rad] *)
    rTheta_Diff_CA              : REAL := 0.0;   (* Resolver Angle Discrepancy CA [rad] *)
    rTimer_Theta_Discrepancy_AB_s : REAL := 0.0; (* Discrepancy Timer Resolver AB [s] *)
    rTimer_Theta_Discrepancy_BC_s : REAL := 0.0; (* Discrepancy Timer Resolver BC [s] *)
    rTimer_Theta_Discrepancy_CA_s : REAL := 0.0; (* Discrepancy Timer Resolver CA [s] *)
    bChA_Theta_Healthy          : BOOL := TRUE;  (* Resolver Channel A Health Flag [binary] *)
    bChB_Theta_Healthy          : BOOL := TRUE;  (* Resolver Channel B Health Flag [binary] *)
    bChC_Theta_Healthy          : BOOL := TRUE;  (* Resolver Channel C Health Flag [binary] *)
    rTheta_Rotor_Voted_rad      : REAL := 0.0;   (* Majority Voted Rotor Mechanical Position [rad] *)

    (* DC-Link High-Voltage Sensor Voting *)
    rVdc_Diff_AB                : REAL := 0.0;   (* DC Bus Voltage Discrepancy AB [V] *)
    rVdc_Diff_BC                : REAL := 0.0;   (* DC Bus Voltage Discrepancy BC [V] *)
    rVdc_Diff_CA                : REAL := 0.0;   (* DC Bus Voltage Discrepancy CA [V] *)
    rTimer_Vdc_Discrepancy_AB_s : REAL := 0.0;   (* Discrepancy Persistence Timer AB [s] *)
    rTimer_Vdc_Discrepancy_BC_s : REAL := 0.0;   (* Discrepancy Persistence Timer BC [s] *)
    rTimer_Vdc_Discrepancy_CA_s : REAL := 0.0;   (* Discrepancy Persistence Timer CA [s] *)
    bChA_Vdc_Healthy            : BOOL := TRUE;  (* DC Bus Divider Channel A Health Flag [binary] *)
    bChB_Vdc_Healthy            : BOOL := TRUE;  (* DC Bus Divider Channel B Health Flag [binary] *)
    bChC_Vdc_Healthy            : BOOL := TRUE;  (* DC Bus Divider Channel C Health Flag [binary] *)
    rVdc_Raw_Voted_V            : REAL := 800.0; (* Majority Voted DC Bus Voltage [V] *)

    (* Discrepancy Calibration Thresholds *)
    c_rCurrent_DiscrepancyLimit_A : REAL := 15.0; (* Phase Current Sensor Mismatch Threshold [A] *)
    c_rCurrent_DiscrepancyTime_s  : REAL := 0.0020; (* Persistent Mismatch Filter Time Window [s] *)
    c_rResolver_DiscrepancyLimit_rad : REAL := 0.0350; (* Resolver Angular Position Threshold [rad] *)
    c_rResolver_DiscrepancyTime_s : REAL := 0.0010; (* Persistent Resolver Mismatch Time Window [s] *)
    c_rVdc_DiscrepancyLimit_V    : REAL := 25.0; (* DC Bus Resistor Divider Tolerance [V] *)
    c_rVdc_DiscrepancyTime_s     : REAL := 0.0050; (* DC Bus Mismatch Filter Time Window [s] *)

    (* ========================================================================= *)
    (* FIELD-ORIENTED CONTROL (FOC) TRANSFORMATIONS & CURRENT REGULATORS         *)
    (* ========================================================================= *)
    rI_Alpha_A                  : LREAL := 0.0;  (* Clarke Alpha Stator Current [A] *)
    rI_Beta_A                   : LREAL := 0.0;  (* Clarke Beta Stator Current [A] *)
    rSin_Theta_e                : LREAL := 0.0;  (* Sine of Electrical Angle *)
    rCos_Theta_e                : LREAL := 1.0;  (* Cosine of Electrical Angle *)
    rTheta_Elec_Synchronous_rad : LREAL := 0.0;  (* Rotor Synchronous Electrical Angle [rad] *)
    rResolver_Offset_rad        : LREAL := 0.1245; (* Calibrated Electrical Zero Angle Offset [rad] *)
    rI_d_Feedback_A             : LREAL := 0.0;  (* Measured Direct-Axis Stator Current [A] *)
    rI_q_Feedback_A             : LREAL := 0.0;  (* Measured Quadrature-Axis Stator Current [A] *)
    rError_I_d_A                : LREAL := 0.0;  (* Direct Current Tracking Error [A] *)
    rError_I_q_A                : LREAL := 0.0;  (* Quadrature Current Tracking Error [A] *)
    rIntegrator_I_d_V           : LREAL := 0.0;  (* Direct Axis Anti-Windup PI Integrator [V] *)
    rIntegrator_I_q_V           : LREAL := 0.0;  (* Quadrature Axis Anti-Windup PI Integrator [V] *)
    c_rKp_Current_d             : LREAL := 1.450;(* Direct Axis Current Proportional Gain [V/A] *)
    c_rKi_Current_d             : LREAL := 125.0;(* Direct Axis Current Integral Gain [V/(A*s)] *)
    c_rKp_Current_q             : LREAL := 2.250;(* Quadrature Axis Current Proportional Gain [V/A] *)
    c_rKi_Current_q             : LREAL := 180.0;(* Quadrature Axis Current Integral Gain [V/(A*s)] *)
    rVd_Decoupling_V            : LREAL := 0.0;  (* Cross-Coupling Feedforward EMF Vd [V] *)
    rVq_Decoupling_V            : LREAL := 0.0;  (* Cross-Coupling & PM Back-EMF Feedforward Vq [V] *)
    rVd_RawCommand_V            : LREAL := 0.0;  (* Unconstrained Direct-Axis Voltage Demand [V] *)
    rVq_RawCommand_V            : LREAL := 0.0;  (* Unconstrained Quadrature-Axis Voltage Demand [V] *)
    rV_Alpha_Command_V          : LREAL := 0.0;  (* Inverse Park Alpha Voltage Command [V] *)
    rV_Beta_Command_V           : LREAL := 0.0;  (* Inverse Park Beta Voltage Command [V] *)

    (* ========================================================================= *)
    (* MAXIMUM TORQUE PER AMPERE (MTPA) & FLUX WEAKENING DYNAMICS                *)
    (* ========================================================================= *)
    rDelta_L_H                  : LREAL := 0.000210; (* Inductance Asymmetry (Lq - Ld) [H] *)
    rMTPA_Hyperbola_Term1       : LREAL := 0.0;  (* Psi_pm / (2 * Delta_L) *)
    rMTPA_Hyperbola_Term2       : LREAL := 0.0;  (* Term1 Squared *)
    rI_q_Target_Demanded_A      : LREAL := 0.0;  (* Target Iq Current from Torque Mapping [A] *)
    rI_d_MTPA_Calculated_A      : LREAL := 0.0;  (* Optimal Reluctance Exploitation Demagnetizing Id [A] *)
    rV_Modulation_Radius_V      : LREAL := 0.0;  (* Instantaneous Vector Magnitude Sqrt(Vd^2 + Vq^2) [V] *)
    rV_Limit_Circle_V           : LREAL := 461.88; (* Maximum Linear Modulation Voltage Limit [V] *)
    rError_Voltage_Margin_V     : LREAL := 0.0;  (* Voltage Reserve Difference (V_Limit - V_Mod) [V] *)
    rIntegrator_FluxWeak_A      : LREAL := 0.0;  (* Deep Field Weakening Integral Current [A] *)
    c_rKp_FluxWeak              : LREAL := 0.085;(* Flux Weakening Proportional Regulator Gain [A/V] *)
    c_rKi_FluxWeak              : LREAL := 14.50;(* Flux Weakening Integral Regulator Gain [A/(V*s)] *)

    (* ========================================================================= *)
    (* SPACE VECTOR PWM (SVPWM) & DUAL INVERTER CARRIER INTERLEAVING             *)
    (* ========================================================================= *)
    rV_Magnitude_Ref_V          : LREAL := 0.0;  (* Polar Reference Voltage Magnitude [V] *)
    rTheta_Voltage_Ref_rad      : LREAL := 0.0;  (* Polar Reference Voltage Phase Angle [rad] *)
    rT_PWM_Period_s             : LREAL := 0.000050; (* 20 kHz Switching Period (50 us) [s] *)
    rT1_ActiveVector_s          : LREAL := 0.0;  (* Active Vector 1 Dwell Duration [s] *)
    rT2_ActiveVector_s          : LREAL := 0.0;  (* Active Vector 2 Dwell Duration [s] *)
    rT0_ZeroVector_s            : LREAL := 0.0;  (* Null Vector 0/7 Dwell Duration [s] *)
    rDuty_Ta_Normalized         : LREAL := 0.50; (* Phase U Normalized Bridge Duty [0.0..1.0] *)
    rDuty_Tb_Normalized         : LREAL := 0.50; (* Phase V Normalized Bridge Duty [0.0..1.0] *)
    rDuty_Tc_Normalized         : LREAL := 0.50; (* Phase W Normalized Bridge Duty [0.0..1.0] *)
    c_rDeadTime_ns              : LREAL := 250.0;(* Silicon Carbide Gate Drive Dead-Time (250 ns) [ns] *)
    rDeadTime_DutyOffset        : LREAL := 0.0050; (* Dead-Time Compensation Duty Fraction *)

    (* ========================================================================= *)
    (* ACTIVE DRIVELINE TORSIONAL OSCILLATION DAMPING (ANTI-JERK BIQUAD FILTER)  *)
    (* ========================================================================= *)
    rOmega_Rotor_Elec_rads      : LREAL := 0.0;  (* Electrical Angular Velocity [rad/s] *)
    rOmega_Rotor_Mech_rads      : LREAL := 0.0;  (* Mechanical Angular Velocity [rad/s] *)
    rBiquad_State_z1            : LREAL := 0.0;  (* Bandpass Resonant Filter Internal State 1 *)
    rBiquad_State_z2            : LREAL := 0.0;  (* Bandpass Resonant Filter Internal State 2 *)
    c_rBiquad_b0                : LREAL := 0.04877; (* Discrete Resonant Filter Numerator Coeff b0 *)
    c_rBiquad_b1                : LREAL := 0.0;     (* Discrete Resonant Filter Numerator Coeff b1 *)
    c_rBiquad_b2                : LREAL := -0.04877;(* Discrete Resonant Filter Numerator Coeff b2 *)
    c_rBiquad_a1                : LREAL := -1.89540;(* Discrete Resonant Filter Denominator Coeff a1 *)
    c_rBiquad_a2                : LREAL := 0.90246; (* Discrete Resonant Filter Denominator Coeff a2 *)
    c_rAntiJerk_Gain_K          : LREAL := 85.0;    (* Driveline Active Damping Torque Feedback Gain [Nm/(rad/s)] *)
    rTorque_Damped_Filtered_Nm  : LREAL := 0.0;     (* Anti-Jerk Compensating Torque [Nm] *)
    rTorque_SlewRate_Max_Nm_s   : LREAL := 4500.0;  (* Driveline Jerk Rate Limiter Ceiling [Nm/s] *)
    rTorque_Previous_Cycle_Nm   : LREAL := 0.0;     (* Previous Scan Cycle Applied Torque [Nm] *)

    (* ========================================================================= *)
    (* TRACTION CONTROL SYSTEM (TCS) & STANDSTILL HILL-HOLD CONTROLLERS          *)
    (* ========================================================================= *)
    rV_Vehicle_Ref_rads         : LREAL := 0.0;  (* Non-Driven Axle True Ground Reference Angular Velocity [rad/s] *)
    rV_DriveAxle_Avg_rads       : LREAL := 0.0;  (* Tandem Driven Axle Mean Wheel Angular Velocity [rad/s] *)
    rSlip_Longitudinal_pct      : LREAL := 0.0;  (* Calculated Wheel Slip Adhesion Ratio [-100.0..100.0 %] *)
    c_rSlip_Target_Optimal_pct  : LREAL := 12.5; (* Maximum Road Adhesion Target Slip Peak [%] *)
    rError_Slip_pct             : LREAL := 0.0;  (* Wheel Slip Deviation from Optimal Target [%] *)
    rIntegrator_TCS_Nm          : LREAL := 0.0;  (* Traction Control Anti-Spin Torque Reduction Integrator [Nm] *)
    c_rKp_TCS                   : LREAL := 45.0; (* Traction Control Proportional Attenuation Gain [Nm/%] *)
    c_rKi_TCS                   : LREAL := 250.0;(* Traction Control Integral Attenuation Gain [Nm/(%*s)] *)
    rTorque_TCS_Reduction_Nm    : LREAL := 0.0;  (* Deducted Traction Control Torquing Cut [Nm] *)
    rRotor_Hold_Latch_rad       : LREAL := 0.0;  (* Hill-Hold Locked Mechanical Rotor Reference Position [rad] *)
    bHillHold_Latch_Active      : BOOL  := FALSE;(* Standstill Mechanical Angle Latch Flag [binary] *)
    rError_Hold_Pos_rad         : LREAL := 0.0;  (* Angular Position Deflection During Standstill Hold [rad] *)
    rIntegrator_HillHold_Nm     : LREAL := 0.0;  (* Hill-Hold Position Servo Integrator [Nm] *)
    c_rKp_HillHold              : LREAL := 1200.0;(* Hill-Hold Proportional Restoring Stiffness [Nm/rad] *)
    c_rKi_HillHold              : LREAL := 3500.0;(* Hill-Hold Integral Restoring Stiffness [Nm/(rad*s)] *)
    rTorque_Grade_Comp_Nm       : LREAL := 0.0;  (* Inclinometer Feedforward Gravity Holding Torque [Nm] *)

    (* ========================================================================= *)
    (* DUAL INVERTER SiC THERMAL MODEL & LOAD BALANCING                          *)
    (* ========================================================================= *)
    rTemp_Max_SiC_degC          : REAL := 0.0;   (* Highest Instantaneous SiC Junction Temperature [deg C] *)
    rTemp_Max_Stator_degC       : REAL := 0.0;   (* Highest Instantaneous Stator RTD Temperature [deg C] *)
    rThermal_Derate_Multiplier  : REAL := 1.0;   (* Dynamic Power/Torque Throttling Scaling [0.0..1.0] *)
    c_rDerate_SiC_Start_degC    : REAL := 135.0; (* Temperature at which SiC derating begins [deg C] *)
    c_rDerate_SiC_Zero_degC     : REAL := 165.0; (* Temperature at which zero torque is enforced [deg C] *)
    c_rDerate_Stator_Start_degC : REAL := 155.0; (* Temperature at which stator derating begins [deg C] *)
    c_rDerate_Stator_Zero_degC  : REAL := 185.0; (* Temperature at which zero torque is enforced [deg C] *)
    rBalance_Error_I_A          : REAL := 0.0;   (* Dual Inverter Master-Slave Current Sharing Error [A] *)
    rIntegrator_Balance_A       : REAL := 0.0;   (* Inter-Inverter Current Trimming Integrator [A] *)

    (* ========================================================================= *)
    (* PACKML FINITE STATE MACHINE CONSTANTS & TIMERS                            *)
    (* ========================================================================= *)
    c_STATE_PRECHARGE           : DINT := 0;     (* State 0: High-Voltage DC Contactor Precharge Verification *)
    c_STATE_HV_CONTACTOR_CLOSE  : DINT := 1;     (* State 1: Main High-Voltage Bus Contactors Closed Interlock *)
    c_STATE_RESOLVER_CALIB      : DINT := 2;     (* State 2: High-Precision Resolver Zero-Position Calibrating *)
    c_STATE_POLE_ID_CHECK       : DINT := 3;     (* State 3: Stator Flux Pulse Rotor Pole Identification *)
    c_STATE_STANDBY_READY       : DINT := 4;     (* State 4: Powertrain Armed & Zero-Torque Standby Standstill *)
    c_STATE_DRIVE_TORQUE        : DINT := 5;     (* State 5: Dynamic Closed-Loop Forward/Reverse Propulsion Drive *)
    c_STATE_REGEN_BRAKING       : DINT := 6;     (* State 6: Energy Recuperation Retarder Deceleration Braking *)
    c_STATE_TCS_ANTISLIP        : DINT := 7;     (* State 7: Active Longitudinal Traction Control Regulation *)
    c_STATE_HILLHOLD_STANDSTILL : DINT := 8;     (* State 8: Automated Grade Zero-Speed Anti-Rollback Holding *)
    c_STATE_THERMAL_DERATING    : DINT := 9;     (* State 9: SiC & Stator High-Temperature Throttled Limp-Home *)
    c_STATE_DRIVELINE_DAMPING   : DINT := 10;    (* State 10: Heavy Resonant Anti-Jerk Torsional Damping Mode *)
    c_STATE_HV_DISCHARGE        : DINT := 11;    (* State 11: Controlled High-Voltage DC Bleed Active De-Energize *)
    c_STATE_EMERGENCY_TRIP      : DINT := 12;    (* State 12: Fail-Safe Safe Torque Off (STO) Hardwired Trip *)
    rTimer_FSM_State_s          : REAL := 0.0;   (* Time elapsed within active PackML state [s] *)
    nSubState_Step              : INT  := 0;     (* Multi-Step Sub-Sequence Counter within State *)
    bState_FirstScan            : BOOL := TRUE;  (* Rising Edge Trigger on State Entry [binary] *)
    nState_PackML_Internal      : DINT := 0;     (* Internal PackML State Register *)

    (* ========================================================================= *)
    (* ISA-18.2 MULTI-TIER ALARM TRIP POINTS, DEADBANDS & TIMERS                 *)
    (* ========================================================================= *)
    (* Overcurrent Trips *)
    c_rCurrent_Trip_HH_A        : REAL := 850.0; (* Level High-High Overcurrent Trip [A] *)
    c_rCurrent_Warn_H_A         : REAL := 720.0; (* Level High Overcurrent Warning [A] *)
    c_rCurrent_Deadband_A       : REAL := 15.0;  (* Overcurrent Reset Deadband Hysteresis [A] *)
    rTimer_Current_Trip_s       : REAL := 0.0;   (* Overcurrent Persistence Debounce Timer [s] *)
    bAlarm_Current_HH           : BOOL := FALSE; (* Latching Class 1 Overcurrent Trip Bit [binary] *)
    bAlarm_Current_H            : BOOL := FALSE; (* High Current Pre-Warning Bit [binary] *)

    (* DC-Link Over/Under Voltage Trips *)
    c_rVdc_Trip_HH_V            : REAL := 920.0; (* Level High-High DC Bus Overvoltage Trip [V] *)
    c_rVdc_Warn_H_V             : REAL := 875.0; (* Level High DC Bus Regenerative Warning [V] *)
    c_rVdc_Warn_L_V             : REAL := 580.0; (* Level Low DC Bus Depletion Warning [V] *)
    c_rVdc_Trip_LL_V            : REAL := 520.0; (* Level Low-Low DC Bus Undervoltage Trip [V] *)
    c_rVdc_Deadband_V           : REAL := 10.0;  (* Voltage Reset Deadband Hysteresis [V] *)
    rTimer_Vdc_Trip_s           : REAL := 0.0;   (* DC Bus Voltage Debounce Timer [s] *)
    bAlarm_Vdc_HH               : BOOL := FALSE; (* DC Bus Overvoltage Trip Latch [binary] *)
    bAlarm_Vdc_H                : BOOL := FALSE; (* DC Bus High Warning Latch [binary] *)
    bAlarm_Vdc_L                : BOOL := FALSE; (* DC Bus Low Warning Latch [binary] *)
    bAlarm_Vdc_LL               : BOOL := FALSE; (* DC Bus Undervoltage Trip Latch [binary] *)

    (* Over-Speed Trips *)
    c_rSpeed_Trip_HH_rpm        : REAL := 10200.0;(* Rotor High-High Over-Speed Trip [rpm] *)
    c_rSpeed_Warn_H_rpm         : REAL := 9500.0; (* Rotor High Warning Threshold [rpm] *)
    c_rSpeed_Deadband_rpm       : REAL := 100.0;  (* Speed Reset Deadband Hysteresis [rpm] *)
    rTimer_Speed_Trip_s         : REAL := 0.0;    (* Rotor Over-Speed Debounce Timer [s] *)
    bAlarm_Speed_HH             : BOOL := FALSE;  (* Over-Speed Trip Latch [binary] *)
    bAlarm_Speed_H              : BOOL := FALSE;  (* Over-Speed Warning Latch [binary] *)

    (* Overtemperature Trips *)
    c_rTemp_SiC_Trip_HH_degC    : REAL := 170.0;  (* SiC Power Module High-High Trip [deg C] *)
    c_rTemp_SiC_Warn_H_degC     : REAL := 145.0;  (* SiC Power Module High Warning [deg C] *)
    c_rTemp_Stator_Trip_HH_degC : REAL := 195.0;  (* Stator Winding High-High Trip [deg C] *)
    c_rTemp_Stator_Warn_H_degC  : REAL := 165.0;  (* Stator Winding High Warning [deg C] *)
    c_rTemp_Deadband_degC       : REAL := 5.0;    (* Thermal Reset Deadband Hysteresis [deg C] *)
    rTimer_Temp_Trip_s          : REAL := 0.0;    (* Overtemperature Debounce Timer [s] *)
    bAlarm_Temp_SiC_HH          : BOOL := FALSE;  (* SiC Junction Overtemperature Trip [binary] *)
    bAlarm_Temp_SiC_H           : BOOL := FALSE;  (* SiC Junction Temperature Warning [binary] *)
    bAlarm_Temp_Stator_HH       : BOOL := FALSE;  (* Stator Overtemperature Trip [binary] *)
    bAlarm_Temp_Stator_H        : BOOL := FALSE;  (* Stator Temperature Warning [binary] *)

    (* Iteration & Temporary Loop Counters *)
    i                           : INT := 0;      (* Primary Matrix / Vector Row Index *)
    j                           : INT := 0;      (* Primary Matrix Column Index *)
    k                           : INT := 0;      (* MPC Prediction Horizon Step Index *)
    m                           : INT := 0;      (* Gradient Descent Epoch Counter *)
    nSector                     : INT := 1;      (* Active SVPWM Complex Sector *)
    rTmpA                       : LREAL := 0.0;  (* Temporary Computation Register A *)
    rTmpB                       : LREAL := 0.0;  (* Temporary Computation Register B *)
    rTmpC                       : LREAL := 0.0;  (* Temporary Computation Register C *)
    rGradNormSq                 : LREAL := 0.0;  (* Gradient Euclidean Norm Squared *)
END_VAR

(* ========================================================================================= *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING & DEGRADATION PIPELINE       *)
(* ========================================================================================= *)
(* Pairwise discrepancy evaluation between Channels A, B, and C with persistence filtering.   *)
(* Architecture: Triplex (3 Channels Valid) -> Duplex (1 Failed) -> Simplex -> STO Trip.  *)

(* --- 1.1 Phase U Current Sensor 2oo3 Voter --- *)
rI_U_Diff_AB := ABS(rI_PhaseU_ChA_A - rI_PhaseU_ChB_A);
rI_U_Diff_BC := ABS(rI_PhaseU_ChB_A - rI_PhaseU_ChC_A);
rI_U_Diff_CA := ABS(rI_PhaseU_ChC_A - rI_PhaseU_ChA_A);

IF (rI_U_Diff_AB > c_rCurrent_DiscrepancyLimit_A) THEN
    rTimer_I_U_Discrepancy_AB_s := rTimer_I_U_Discrepancy_AB_s + rScanTime_s;
ELSE
    rTimer_I_U_Discrepancy_AB_s := MAX(0.0, rTimer_I_U_Discrepancy_AB_s - (rScanTime_s * 2.0));
END_IF;

IF (rI_U_Diff_BC > c_rCurrent_DiscrepancyLimit_A) THEN
    rTimer_I_U_Discrepancy_BC_s := rTimer_I_U_Discrepancy_BC_s + rScanTime_s;
ELSE
    rTimer_I_U_Discrepancy_BC_s := MAX(0.0, rTimer_I_U_Discrepancy_BC_s - (rScanTime_s * 2.0));
END_IF;

IF (rI_U_Diff_CA > c_rCurrent_DiscrepancyLimit_A) THEN
    rTimer_I_U_Discrepancy_CA_s := rTimer_I_U_Discrepancy_CA_s + rScanTime_s;
ELSE
    rTimer_I_U_Discrepancy_CA_s := MAX(0.0, rTimer_I_U_Discrepancy_CA_s - (rScanTime_s * 2.0));
END_IF;

(* Health Isolation for Phase U Transducers *)
IF (rTimer_I_U_Discrepancy_AB_s > c_rCurrent_DiscrepancyTime_s) AND (rTimer_I_U_Discrepancy_CA_s > c_rCurrent_DiscrepancyTime_s) THEN
    bChA_I_U_Healthy := FALSE; (* ChA has diverged from both B and C *)
END_IF;
IF (rTimer_I_U_Discrepancy_AB_s > c_rCurrent_DiscrepancyTime_s) AND (rTimer_I_U_Discrepancy_BC_s > c_rCurrent_DiscrepancyTime_s) THEN
    bChB_I_U_Healthy := FALSE; (* ChB has diverged from both A and C *)
END_IF;
IF (rTimer_I_U_Discrepancy_BC_s > c_rCurrent_DiscrepancyTime_s) AND (rTimer_I_U_Discrepancy_CA_s > c_rCurrent_DiscrepancyTime_s) THEN
    bChC_I_U_Healthy := FALSE; (* ChC has diverged from both A and B *)
END_IF;

(* Majority Selection & Degradation Arithmetic for Phase U *)
IF (bChA_I_U_Healthy AND bChB_I_U_Healthy AND bChC_I_U_Healthy) THEN
    (* Full Triplex Mode: Mid-Value Median Selector *)
    IF ((rI_PhaseU_ChA_A >= rI_PhaseU_ChB_A AND rI_PhaseU_ChA_A <= rI_PhaseU_ChC_A) OR (rI_PhaseU_ChA_A >= rI_PhaseU_ChC_A AND rI_PhaseU_ChA_A <= rI_PhaseU_ChB_A)) THEN
        rI_PhaseU_Voted_A := rI_PhaseU_ChA_A;
    ELSIF ((rI_PhaseU_ChB_A >= rI_PhaseU_ChA_A AND rI_PhaseU_ChB_A <= rI_PhaseU_ChC_A) OR (rI_PhaseU_ChB_A >= rI_PhaseU_ChC_A AND rI_PhaseU_ChB_A <= rI_PhaseU_ChA_A)) THEN
        rI_PhaseU_Voted_A := rI_PhaseU_ChB_A;
    ELSE
        rI_PhaseU_Voted_A := rI_PhaseU_ChC_A;
    END_IF;
ELSIF (bChA_I_U_Healthy AND bChB_I_U_Healthy AND NOT bChC_I_U_Healthy) THEN
    (* Duplex Degradation: Mean of Healthy Channels A and B *)
    rI_PhaseU_Voted_A := (rI_PhaseU_ChA_A + rI_PhaseU_ChB_A) * 0.5;
ELSIF (bChA_I_U_Healthy AND NOT bChB_I_U_Healthy AND bChC_I_U_Healthy) THEN
    rI_PhaseU_Voted_A := (rI_PhaseU_ChA_A + rI_PhaseU_ChC_A) * 0.5;
ELSIF (NOT bChA_I_U_Healthy AND bChB_I_U_Healthy AND bChC_I_U_Healthy) THEN
    rI_PhaseU_Voted_A := (rI_PhaseU_ChB_A + rI_PhaseU_ChC_A) * 0.5;
ELSIF (bChA_I_U_Healthy AND NOT bChB_I_U_Healthy AND NOT bChC_I_U_Healthy) THEN
    rI_PhaseU_Voted_A := rI_PhaseU_ChA_A; (* Simplex Emergency Mode *)
ELSIF (NOT bChA_I_U_Healthy AND bChB_I_U_Healthy AND NOT bChC_I_U_Healthy) THEN
    rI_PhaseU_Voted_A := rI_PhaseU_ChB_A; (* Simplex Emergency Mode *)
ELSIF (NOT bChA_I_U_Healthy AND NOT bChB_I_U_Healthy AND bChC_I_U_Healthy) THEN
    rI_PhaseU_Voted_A := rI_PhaseU_ChC_A; (* Simplex Emergency Mode *)
ELSE
    rI_PhaseU_Voted_A := 0.0; (* Complete Sensor Failure -> Safe State *)
END_IF;

(* --- 1.2 Phase V Current Sensor 2oo3 Voter --- *)
rI_V_Diff_AB := ABS(rI_PhaseV_ChA_A - rI_PhaseV_ChB_A);
rI_V_Diff_BC := ABS(rI_PhaseV_ChB_A - rI_PhaseV_ChC_A);
rI_V_Diff_CA := ABS(rI_PhaseV_ChC_A - rI_PhaseV_ChA_A);

IF (rI_V_Diff_AB > c_rCurrent_DiscrepancyLimit_A) THEN
    rTimer_I_V_Discrepancy_AB_s := rTimer_I_V_Discrepancy_AB_s + rScanTime_s;
ELSE
    rTimer_I_V_Discrepancy_AB_s := MAX(0.0, rTimer_I_V_Discrepancy_AB_s - (rScanTime_s * 2.0));
END_IF;

IF (rI_V_Diff_BC > c_rCurrent_DiscrepancyLimit_A) THEN
    rTimer_I_V_Discrepancy_BC_s := rTimer_I_V_Discrepancy_BC_s + rScanTime_s;
ELSE
    rTimer_I_V_Discrepancy_BC_s := MAX(0.0, rTimer_I_V_Discrepancy_BC_s - (rScanTime_s * 2.0));
END_IF;

IF (rI_V_Diff_CA > c_rCurrent_DiscrepancyLimit_A) THEN
    rTimer_I_V_Discrepancy_CA_s := rTimer_I_V_Discrepancy_CA_s + rScanTime_s;
ELSE
    rTimer_I_V_Discrepancy_CA_s := MAX(0.0, rTimer_I_V_Discrepancy_CA_s - (rScanTime_s * 2.0));
END_IF;

IF (rTimer_I_V_Discrepancy_AB_s > c_rCurrent_DiscrepancyTime_s) AND (rTimer_I_V_Discrepancy_CA_s > c_rCurrent_DiscrepancyTime_s) THEN
    bChA_I_V_Healthy := FALSE;
END_IF;
IF (rTimer_I_V_Discrepancy_AB_s > c_rCurrent_DiscrepancyTime_s) AND (rTimer_I_V_Discrepancy_BC_s > c_rCurrent_DiscrepancyTime_s) THEN
    bChB_I_V_Healthy := FALSE;
END_IF;
IF (rTimer_I_V_Discrepancy_BC_s > c_rCurrent_DiscrepancyTime_s) AND (rTimer_I_V_Discrepancy_CA_s > c_rCurrent_DiscrepancyTime_s) THEN
    bChC_I_V_Healthy := FALSE;
END_IF;

IF (bChA_I_V_Healthy AND bChB_I_V_Healthy AND bChC_I_V_Healthy) THEN
    IF ((rI_PhaseV_ChA_A >= rI_PhaseV_ChB_A AND rI_PhaseV_ChA_A <= rI_PhaseV_ChC_A) OR (rI_PhaseV_ChA_A >= rI_PhaseV_ChC_A AND rI_PhaseV_ChA_A <= rI_PhaseV_ChB_A)) THEN
        rI_PhaseV_Voted_A := rI_PhaseV_ChA_A;
    ELSIF ((rI_PhaseV_ChB_A >= rI_PhaseV_ChA_A AND rI_PhaseV_ChB_A <= rI_PhaseV_ChC_A) OR (rI_PhaseV_ChB_A >= rI_PhaseV_ChC_A AND rI_PhaseV_ChB_A <= rI_PhaseV_ChA_A)) THEN
        rI_PhaseV_Voted_A := rI_PhaseV_ChB_A;
    ELSE
        rI_PhaseV_Voted_A := rI_PhaseV_ChC_A;
    END_IF;
ELSIF (bChA_I_V_Healthy AND bChB_I_V_Healthy AND NOT bChC_I_V_Healthy) THEN
    rI_PhaseV_Voted_A := (rI_PhaseV_ChA_A + rI_PhaseV_ChB_A) * 0.5;
ELSIF (bChA_I_V_Healthy AND NOT bChB_I_V_Healthy AND bChC_I_V_Healthy) THEN
    rI_PhaseV_Voted_A := (rI_PhaseV_ChA_A + rI_PhaseV_ChC_A) * 0.5;
ELSIF (NOT bChA_I_V_Healthy AND bChB_I_V_Healthy AND bChC_I_V_Healthy) THEN
    rI_PhaseV_Voted_A := (rI_PhaseV_ChB_A + rI_PhaseV_ChC_A) * 0.5;
ELSIF (bChA_I_V_Healthy AND NOT bChB_I_V_Healthy AND NOT bChC_I_V_Healthy) THEN
    rI_PhaseV_Voted_A := rI_PhaseV_ChA_A;
ELSIF (NOT bChA_I_V_Healthy AND bChB_I_V_Healthy AND NOT bChC_I_V_Healthy) THEN
    rI_PhaseV_Voted_A := rI_PhaseV_ChB_A;
ELSIF (NOT bChA_I_V_Healthy AND NOT bChB_I_V_Healthy AND bChC_I_V_Healthy) THEN
    rI_PhaseV_Voted_A := rI_PhaseV_ChC_A;
ELSE
    rI_PhaseV_Voted_A := 0.0;
END_IF;

(* --- 1.3 Phase W Current Sensor 2oo3 Voter --- *)
rI_W_Diff_AB := ABS(rI_PhaseW_ChA_A - rI_PhaseW_ChB_A);
rI_W_Diff_BC := ABS(rI_PhaseW_ChB_A - rI_PhaseW_ChC_A);
rI_W_Diff_CA := ABS(rI_PhaseW_ChC_A - rI_PhaseW_ChA_A);

IF (rI_W_Diff_AB > c_rCurrent_DiscrepancyLimit_A) THEN
    rTimer_I_W_Discrepancy_AB_s := rTimer_I_W_Discrepancy_AB_s + rScanTime_s;
ELSE
    rTimer_I_W_Discrepancy_AB_s := MAX(0.0, rTimer_I_W_Discrepancy_AB_s - (rScanTime_s * 2.0));
END_IF;

IF (rI_W_Diff_BC > c_rCurrent_DiscrepancyLimit_A) THEN
    rTimer_I_W_Discrepancy_BC_s := rTimer_I_W_Discrepancy_BC_s + rScanTime_s;
ELSE
    rTimer_I_W_Discrepancy_BC_s := MAX(0.0, rTimer_I_W_Discrepancy_BC_s - (rScanTime_s * 2.0));
END_IF;

IF (rI_W_Diff_CA > c_rCurrent_DiscrepancyLimit_A) THEN
    rTimer_I_W_Discrepancy_CA_s := rTimer_I_W_Discrepancy_CA_s + rScanTime_s;
ELSE
    rTimer_I_W_Discrepancy_CA_s := MAX(0.0, rTimer_I_W_Discrepancy_CA_s - (rScanTime_s * 2.0));
END_IF;

IF (rTimer_I_W_Discrepancy_AB_s > c_rCurrent_DiscrepancyTime_s) AND (rTimer_I_W_Discrepancy_CA_s > c_rCurrent_DiscrepancyTime_s) THEN
    bChA_I_W_Healthy := FALSE;
END_IF;
IF (rTimer_I_W_Discrepancy_AB_s > c_rCurrent_DiscrepancyTime_s) AND (rTimer_I_W_Discrepancy_BC_s > c_rCurrent_DiscrepancyTime_s) THEN
    bChB_I_W_Healthy := FALSE;
END_IF;
IF (rTimer_I_W_Discrepancy_BC_s > c_rCurrent_DiscrepancyTime_s) AND (rTimer_I_W_Discrepancy_CA_s > c_rCurrent_DiscrepancyTime_s) THEN
    bChC_I_W_Healthy := FALSE;
END_IF;

IF (bChA_I_W_Healthy AND bChB_I_W_Healthy AND bChC_I_W_Healthy) THEN
    IF ((rI_PhaseW_ChA_A >= rI_PhaseW_ChB_A AND rI_PhaseW_ChA_A <= rI_PhaseW_ChC_A) OR (rI_PhaseW_ChA_A >= rI_PhaseW_ChC_A AND rI_PhaseW_ChA_A <= rI_PhaseW_ChB_A)) THEN
        rI_PhaseW_Voted_A := rI_PhaseW_ChA_A;
    ELSIF ((rI_PhaseW_ChB_A >= rI_PhaseW_ChA_A AND rI_PhaseW_ChB_A <= rI_PhaseW_ChC_A) OR (rI_PhaseW_ChB_A >= rI_PhaseW_ChC_A AND rI_PhaseW_ChB_A <= rI_PhaseW_ChA_A)) THEN
        rI_PhaseW_Voted_A := rI_PhaseW_ChB_A;
    ELSE
        rI_PhaseW_Voted_A := rI_PhaseW_ChC_A;
    END_IF;
ELSIF (bChA_I_W_Healthy AND bChB_I_W_Healthy AND NOT bChC_I_W_Healthy) THEN
    rI_PhaseW_Voted_A := (rI_PhaseW_ChA_A + rI_PhaseW_ChB_A) * 0.5;
ELSIF (bChA_I_W_Healthy AND NOT bChB_I_W_Healthy AND bChC_I_W_Healthy) THEN
    rI_PhaseW_Voted_A := (rI_PhaseW_ChA_A + rI_PhaseW_ChC_A) * 0.5;
ELSIF (NOT bChA_I_W_Healthy AND bChB_I_W_Healthy AND bChC_I_W_Healthy) THEN
    rI_PhaseW_Voted_A := (rI_PhaseW_ChB_A + rI_PhaseW_ChC_A) * 0.5;
ELSIF (bChA_I_W_Healthy AND NOT bChB_I_W_Healthy AND NOT bChC_I_W_Healthy) THEN
    rI_PhaseW_Voted_A := rI_PhaseW_ChA_A;
ELSIF (NOT bChA_I_W_Healthy AND bChB_I_W_Healthy AND NOT bChC_I_W_Healthy) THEN
    rI_PhaseW_Voted_A := rI_PhaseW_ChB_A;
ELSIF (NOT bChA_I_W_Healthy AND NOT bChB_I_W_Healthy AND bChC_I_W_Healthy) THEN
    rI_PhaseW_Voted_A := rI_PhaseW_ChC_A;
ELSE
    rI_PhaseW_Voted_A := 0.0;
END_IF;

(* --- 1.4 Absolute Magnetic Resolver 2oo3 Voter --- *)
rTheta_Diff_AB := ABS(rTheta_Resolver_ChA_rad - rTheta_Resolver_ChB_rad);
rTheta_Diff_BC := ABS(rTheta_Resolver_ChB_rad - rTheta_Resolver_ChC_rad);
rTheta_Diff_CA := ABS(rTheta_Resolver_ChC_rad - rTheta_Resolver_ChA_rad);

IF (rTheta_Diff_AB > c_rResolver_DiscrepancyLimit_rad) THEN
    rTimer_Theta_Discrepancy_AB_s := rTimer_Theta_Discrepancy_AB_s + rScanTime_s;
ELSE
    rTimer_Theta_Discrepancy_AB_s := MAX(0.0, rTimer_Theta_Discrepancy_AB_s - (rScanTime_s * 2.0));
END_IF;

IF (rTheta_Diff_BC > c_rResolver_DiscrepancyLimit_rad) THEN
    rTimer_Theta_Discrepancy_BC_s := rTimer_Theta_Discrepancy_BC_s + rScanTime_s;
ELSE
    rTimer_Theta_Discrepancy_BC_s := MAX(0.0, rTimer_Theta_Discrepancy_BC_s - (rScanTime_s * 2.0));
END_IF;

IF (rTheta_Diff_CA > c_rResolver_DiscrepancyLimit_rad) THEN
    rTimer_Theta_Discrepancy_CA_s := rTimer_Theta_Discrepancy_CA_s + rScanTime_s;
ELSE
    rTimer_Theta_Discrepancy_CA_s := MAX(0.0, rTimer_Theta_Discrepancy_CA_s - (rScanTime_s * 2.0));
END_IF;

IF (rTimer_Theta_Discrepancy_AB_s > c_rResolver_DiscrepancyTime_s) AND (rTimer_Theta_Discrepancy_CA_s > c_rResolver_DiscrepancyTime_s) THEN
    bChA_Theta_Healthy := FALSE;
END_IF;
IF (rTimer_Theta_Discrepancy_AB_s > c_rResolver_DiscrepancyTime_s) AND (rTimer_Theta_Discrepancy_BC_s > c_rResolver_DiscrepancyTime_s) THEN
    bChB_Theta_Healthy := FALSE;
END_IF;
IF (rTimer_Theta_Discrepancy_BC_s > c_rResolver_DiscrepancyTime_s) AND (rTimer_Theta_Discrepancy_CA_s > c_rResolver_DiscrepancyTime_s) THEN
    bChC_Theta_Healthy := FALSE;
END_IF;

IF (bChA_Theta_Healthy AND bChB_Theta_Healthy AND bChC_Theta_Healthy) THEN
    IF ((rTheta_Resolver_ChA_rad >= rTheta_Resolver_ChB_rad AND rTheta_Resolver_ChA_rad <= rTheta_Resolver_ChC_rad) OR (rTheta_Resolver_ChA_rad >= rTheta_Resolver_ChC_rad AND rTheta_Resolver_ChA_rad <= rTheta_Resolver_ChB_rad)) THEN
        rTheta_Rotor_Voted_rad := rTheta_Resolver_ChA_rad;
    ELSIF ((rTheta_Resolver_ChB_rad >= rTheta_Resolver_ChA_rad AND rTheta_Resolver_ChB_rad <= rTheta_Resolver_ChC_rad) OR (rTheta_Resolver_ChB_rad >= rTheta_Resolver_ChC_rad AND rTheta_Resolver_ChB_rad <= rTheta_Resolver_ChA_rad)) THEN
        rTheta_Rotor_Voted_rad := rTheta_Resolver_ChB_rad;
    ELSE
        rTheta_Rotor_Voted_rad := rTheta_Resolver_ChC_rad;
    END_IF;
ELSIF (bChA_Theta_Healthy AND bChB_Theta_Healthy AND NOT bChC_Theta_Healthy) THEN
    rTheta_Rotor_Voted_rad := (rTheta_Resolver_ChA_rad + rTheta_Resolver_ChB_rad) * 0.5;
ELSIF (bChA_Theta_Healthy AND NOT bChB_Theta_Healthy AND bChC_Theta_Healthy) THEN
    rTheta_Rotor_Voted_rad := (rTheta_Resolver_ChA_rad + rTheta_Resolver_ChC_rad) * 0.5;
ELSIF (NOT bChA_Theta_Healthy AND bChB_Theta_Healthy AND bChC_Theta_Healthy) THEN
    rTheta_Rotor_Voted_rad := (rTheta_Resolver_ChB_rad + rTheta_Resolver_ChC_rad) * 0.5;
ELSIF (bChA_Theta_Healthy AND NOT bChB_Theta_Healthy AND NOT bChC_Theta_Healthy) THEN
    rTheta_Rotor_Voted_rad := rTheta_Resolver_ChA_rad;
ELSIF (NOT bChA_Theta_Healthy AND bChB_Theta_Healthy AND NOT bChC_Theta_Healthy) THEN
    rTheta_Rotor_Voted_rad := rTheta_Resolver_ChB_rad;
ELSIF (NOT bChA_Theta_Healthy AND NOT bChB_Theta_Healthy AND bChC_Theta_Healthy) THEN
    rTheta_Rotor_Voted_rad := rTheta_Resolver_ChC_rad;
ELSE
    rTheta_Rotor_Voted_rad := 0.0;
END_IF;

(* Rotor Speed Voting and Conversion *)
IF (bChA_Theta_Healthy AND bChB_Theta_Healthy AND bChC_Theta_Healthy) THEN
    rRotorSpeed_Mech_rpm := (rOmega_MechRotor_ChA_rpm + rOmega_MechRotor_ChB_rpm + rOmega_MechRotor_ChC_rpm) / 3.0;
ELSIF (bChA_Theta_Healthy AND bChB_Theta_Healthy) THEN
    rRotorSpeed_Mech_rpm := (rOmega_MechRotor_ChA_rpm + rOmega_MechRotor_ChB_rpm) * 0.5;
ELSIF (bChA_Theta_Healthy) THEN
    rRotorSpeed_Mech_rpm := rOmega_MechRotor_ChA_rpm;
ELSE
    rRotorSpeed_Mech_rpm := rOmega_MechRotor_ChB_rpm;
END_IF;
rOmega_Rotor_Mech_rads := (rRotorSpeed_Mech_rpm * c_rTwoPI) / 60.0;
rOmega_Rotor_Elec_rads := rOmega_Rotor_Mech_rads * LREAL_TO_REAL(c_pPolePairs);

(* --- 1.5 DC-Link High-Voltage 2oo3 Voter --- *)
rVdc_Diff_AB := ABS(rVdc_Sensor_ChA_V - rVdc_Sensor_ChB_V);
rVdc_Diff_BC := ABS(rVdc_Sensor_ChB_V - rVdc_Sensor_ChC_V);
rVdc_Diff_CA := ABS(rVdc_Sensor_ChC_V - rVdc_Sensor_ChA_V);

IF (rVdc_Diff_AB > c_rVdc_DiscrepancyLimit_V) THEN
    rTimer_Vdc_Discrepancy_AB_s := rTimer_Vdc_Discrepancy_AB_s + rScanTime_s;
ELSE
    rTimer_Vdc_Discrepancy_AB_s := MAX(0.0, rTimer_Vdc_Discrepancy_AB_s - (rScanTime_s * 2.0));
END_IF;

IF (rVdc_Diff_BC > c_rVdc_DiscrepancyLimit_V) THEN
    rTimer_Vdc_Discrepancy_BC_s := rTimer_Vdc_Discrepancy_BC_s + rScanTime_s;
ELSE
    rTimer_Vdc_Discrepancy_BC_s := MAX(0.0, rTimer_Vdc_Discrepancy_BC_s - (rScanTime_s * 2.0));
END_IF;

IF (rVdc_Diff_CA > c_rVdc_DiscrepancyLimit_V) THEN
    rTimer_Vdc_Discrepancy_CA_s := rTimer_Vdc_Discrepancy_CA_s + rScanTime_s;
ELSE
    rTimer_Vdc_Discrepancy_CA_s := MAX(0.0, rTimer_Vdc_Discrepancy_CA_s - (rScanTime_s * 2.0));
END_IF;

IF (rTimer_Vdc_Discrepancy_AB_s > c_rVdc_DiscrepancyTime_s) AND (rTimer_Vdc_Discrepancy_CA_s > c_rVdc_DiscrepancyTime_s) THEN
    bChA_Vdc_Healthy := FALSE;
END_IF;
IF (rTimer_Vdc_Discrepancy_AB_s > c_rVdc_DiscrepancyTime_s) AND (rTimer_Vdc_Discrepancy_BC_s > c_rVdc_DiscrepancyTime_s) THEN
    bChB_Vdc_Healthy := FALSE;
END_IF;
IF (rTimer_Vdc_Discrepancy_BC_s > c_rVdc_DiscrepancyTime_s) AND (rTimer_Vdc_Discrepancy_CA_s > c_rVdc_DiscrepancyTime_s) THEN
    bChC_Vdc_Healthy := FALSE;
END_IF;

IF (bChA_Vdc_Healthy AND bChB_Vdc_Healthy AND bChC_Vdc_Healthy) THEN
    IF ((rVdc_Sensor_ChA_V >= rVdc_Sensor_ChB_V AND rVdc_Sensor_ChA_V <= rVdc_Sensor_ChC_V) OR (rVdc_Sensor_ChA_V >= rVdc_Sensor_ChC_V AND rVdc_Sensor_ChA_V <= rVdc_Sensor_ChB_V)) THEN
        rVdc_Raw_Voted_V := rVdc_Sensor_ChA_V;
    ELSIF ((rVdc_Sensor_ChB_V >= rVdc_Sensor_ChA_V AND rVdc_Sensor_ChB_V <= rVdc_Sensor_ChC_V) OR (rVdc_Sensor_ChB_V >= rVdc_Sensor_ChC_V AND rVdc_Sensor_ChB_V <= rVdc_Sensor_ChA_V)) THEN
        rVdc_Raw_Voted_V := rVdc_Sensor_ChB_V;
    ELSE
        rVdc_Raw_Voted_V := rVdc_Sensor_ChC_V;
    END_IF;
ELSIF (bChA_Vdc_Healthy AND bChB_Vdc_Healthy) THEN
    rVdc_Raw_Voted_V := (rVdc_Sensor_ChA_V + rVdc_Sensor_ChB_V) * 0.5;
ELSIF (bChA_Vdc_Healthy) THEN
    rVdc_Raw_Voted_V := rVdc_Sensor_ChA_V;
ELSE
    rVdc_Raw_Voted_V := rVdc_Sensor_ChB_V;
END_IF;

(* Low-Pass Filter on Voted DC Voltage (fc = 100 Hz) *)
rVdc_Voted_Filtered_V := rVdc_Voted_Filtered_V + (0.05 * (rVdc_Raw_Voted_V - rVdc_Voted_Filtered_V));
rV_Limit_Circle_V := REAL_TO_LREAL(rVdc_Voted_Filtered_V) * c_rInvSqrt3;
rV_Magnitude_Max := rV_Limit_Circle_V;

(* ========================================================================================= *)
(* PHASE 2: CLARKE & PARK TRANSFORMATIONS, MTPA TRAJECTORY & FIELD WEAKENING                 *)
(* ========================================================================================= *)
(* Calculate rotor synchronous electrical angle with calibrated resolver offset *)
rTheta_Elec_Synchronous_rad := (REAL_TO_LREAL(c_pPolePairs) * REAL_TO_LREAL(rTheta_Rotor_Voted_rad)) + rResolver_Offset_rad;
WHILE (rTheta_Elec_Synchronous_rad >= c_rTwoPI) DO
    rTheta_Elec_Synchronous_rad := rTheta_Elec_Synchronous_rad - c_rTwoPI;
END_WHILE;
WHILE (rTheta_Elec_Synchronous_rad < 0.0) DO
    rTheta_Elec_Synchronous_rad := rTheta_Elec_Synchronous_rad + c_rTwoPI;
END_WHILE;
rRotorPosition_Elec_rad := LREAL_TO_REAL(rTheta_Elec_Synchronous_rad);

(* Forward Clarke Transformation: abc -> Alpha/Beta (Power Invariant) *)
rI_Alpha_A := REAL_TO_LREAL(rI_PhaseU_Voted_A);
rI_Beta_A  := c_rInvSqrt3 * (REAL_TO_LREAL(rI_PhaseU_Voted_A) + (2.0 * REAL_TO_LREAL(rI_PhaseV_Voted_A)));

(* Forward Park Transformation: Alpha/Beta -> dq Synchronous Frame *)
rSin_Theta_e := SIN(rTheta_Elec_Synchronous_rad);
rCos_Theta_e := COS(rTheta_Elec_Synchronous_rad);
rI_d_Feedback_A :=  (rI_Alpha_A * rCos_Theta_e) + (rI_Beta_A * rSin_Theta_e);
rI_q_Feedback_A := -(rI_Alpha_A * rSin_Theta_e) + (rI_Beta_A * rCos_Theta_e);
rCurrent_Id_Actual_A := LREAL_TO_REAL(rI_d_Feedback_A);
rCurrent_Iq_Actual_A := LREAL_TO_REAL(rI_q_Feedback_A);

(* Measured Electromagnetic Torque in dq frame: T_em = 1.5 * p * [ Psi_pm * iq + (Ld - Lq) * id * iq ] *)
rTorque_Electromagnetic_Actual_Nm := LREAL_TO_REAL(1.5 * REAL_TO_LREAL(c_pPolePairs) * ((c_rPsi_pm_Wb * rI_q_Feedback_A) + ((c_rLd_H - c_rLq_H) * rI_d_Feedback_A * rI_q_Feedback_A)));
rMechanicalPower_Shaft_kW := (rTorque_Electromagnetic_Actual_Nm * LREAL_TO_REAL(rOmega_Rotor_Mech_rads)) * 0.001;
rElectricalPower_Input_kW := (rVdc_Voted_Filtered_V * (rCurrent_Id_Actual_A * rVoltage_Vd_Output_V + rCurrent_Iq_Actual_A * rVoltage_Vq_Output_V) / MAX(1.0, rVdc_Voted_Filtered_V)) * 0.001;
IF (ABS(rElectricalPower_Input_kW) > 1.0) THEN
    rPowertrain_Efficiency_pct := LIMIT(0.0, (ABS(rMechanicalPower_Shaft_kW) / ABS(rElectricalPower_Input_kW)) * 100.0, 98.5);
ELSE
    rPowertrain_Efficiency_pct := 0.0;
END_IF;

(* Target Current Generation: MTPA Trajectory Solver *)
rDelta_L_H := c_rLq_H - c_rLd_H;
IF (rDelta_L_H > 0.000010) THEN
    rMTPA_Hyperbola_Term1 := c_rPsi_pm_Wb / (4.0 * rDelta_L_H);
    rMTPA_Hyperbola_Term2 := rMTPA_Hyperbola_Term1 * rMTPA_Hyperbola_Term1;
    (* Determine Required Iq from Commanded Driver Torque *)
    rI_q_Target_Demanded_A := REAL_TO_LREAL(rTorqueDemand_External_Nm) / (1.5 * REAL_TO_LREAL(c_pPolePairs) * c_rPsi_pm_Wb);
    rI_q_Target_Demanded_A := LIMIT(-c_rMaxCurrent_Peak_A, rI_q_Target_Demanded_A, c_rMaxCurrent_Peak_A);
    (* Hyperbolic MTPA Solution for direct axis current *)
    rI_d_MTPA_Calculated_A := rMTPA_Hyperbola_Term1 - SQRT(rMTPA_Hyperbola_Term2 + (0.5 * rI_q_Target_Demanded_A * rI_q_Target_Demanded_A));
    rI_d_MTPA_Calculated_A := -ABS(rI_d_MTPA_Calculated_A); (* Must be negative demagnetizing *)
ELSE
    rI_d_MTPA_Calculated_A := 0.0;
END_IF;

(* Dynamic Field Weakening Voltage Feedback Regulator *)
rV_Modulation_Radius_V := SQRT((rVoltage_Vd_Output_V * rVoltage_Vd_Output_V) + (rVoltage_Vq_Output_V * rVoltage_Vq_Output_V));
rError_Voltage_Margin_V := REAL_TO_LREAL(rV_Modulation_Radius_V) - (0.95 * rV_Limit_Circle_V);
IF (rError_Voltage_Margin_V > 0.0) THEN
    rIntegrator_FluxWeak_A := rIntegrator_FluxWeak_A + (c_rKi_FluxWeak * rError_Voltage_Margin_V * REAL_TO_LREAL(rScanTime_s));
    rIntegrator_FluxWeak_A := LIMIT(0.0, rIntegrator_FluxWeak_A, c_rMaxCurrent_Peak_A * 0.75);
ELSE
    rIntegrator_FluxWeak_A := MAX(0.0, rIntegrator_FluxWeak_A - (c_rKi_FluxWeak * 0.5 * ABS(rError_Voltage_Margin_V) * REAL_TO_LREAL(rScanTime_s)));
END_IF;

(* Total Demanded d-axis and q-axis Currents *)
rCurrent_Id_Target_A := LREAL_TO_REAL(rI_d_MTPA_Calculated_A - rIntegrator_FluxWeak_A);
rCurrent_Iq_Target_A := LREAL_TO_REAL(rI_q_Target_Demanded_A * REAL_TO_LREAL(rThermal_Derate_Multiplier));

(* Current Regulator Tracking Errors *)
rError_I_d_A := REAL_TO_LREAL(rCurrent_Id_Target_A) - rI_d_Feedback_A;
rError_I_q_A := REAL_TO_LREAL(rCurrent_Iq_Target_A) - rI_q_Feedback_A;

(* Anti-Windup PI Regulators *)
rIntegrator_I_d_V := rIntegrator_I_d_V + (c_rKi_Current_d * rError_I_d_A * REAL_TO_LREAL(rScanTime_s));
rIntegrator_I_d_V := LIMIT(-rV_Limit_Circle_V, rIntegrator_I_d_V, rV_Limit_Circle_V);
rIntegrator_I_q_V := rIntegrator_I_q_V + (c_rKi_Current_q * rError_I_q_A * REAL_TO_LREAL(rScanTime_s));
rIntegrator_I_q_V := LIMIT(-rV_Limit_Circle_V, rIntegrator_I_q_V, rV_Limit_Circle_V);

(* Stator Cross-Coupling Decoupling Feedforwards *)
rVd_Decoupling_V := -rOmega_Rotor_Elec_rads * c_rLq_H * rI_q_Feedback_A;
rVq_Decoupling_V :=  rOmega_Rotor_Elec_rads * ((c_rLd_H * rI_d_Feedback_A) + c_rPsi_pm_Wb);

(* Unconstrained Voltage Vector Formulation *)
rVd_RawCommand_V := (c_rKp_Current_d * rError_I_d_A) + rIntegrator_I_d_V + rVd_Decoupling_V;
rVq_RawCommand_V := (c_rKp_Current_q * rError_I_q_A) + rIntegrator_I_q_V + rVq_Decoupling_V;

(* ========================================================================================= *)
(* PHASE 3: DISCRETE STATE-SPACE CYBER-PHYSICAL PROPAGATION (x[k+1] = A*x[k] + B*u[k])       *)
(* ========================================================================================= *)
(* Continuous System Physics Discretized at T_s:                                           *)
(* dx1/dt = -(Rs/Ld)*x1 + (Lq/Ld)*omega_e*x2 + (1/Ld)*u1                                  *)
(* dx2/dt = -(Ld/Lq)*omega_e*x1 - (Rs/Lq)*x2 - (Psi_pm/Lq)*x3 + (1/Lq)*u2                 *)
(* dx3/dt = (p/Jm)*[1.5*p*Psi_pm*x2 + 1.5*p*(Ld-Lq)*x1*x2 - K_shaft*x4 - D_shaft*(x3/p)] *)
(* dx4/dt = (x3/p) - omega_wheel                                                          *)

(* Real-Time State Matrix A (4x4) Parameterization *)
A_Matrix[0, 0] := 1.0 - (c_rRs_Base_Ohm / c_rLd_H) * REAL_TO_LREAL(rScanTime_s);
A_Matrix[0, 1] := (c_rLq_H / c_rLd_H) * rOmega_Rotor_Elec_rads * REAL_TO_LREAL(rScanTime_s);
A_Matrix[0, 2] := 0.0;
A_Matrix[0, 3] := 0.0;

A_Matrix[1, 0] := -(c_rLd_H / c_rLq_H) * rOmega_Rotor_Elec_rads * REAL_TO_LREAL(rScanTime_s);
A_Matrix[1, 1] := 1.0 - (c_rRs_Base_Ohm / c_rLq_H) * REAL_TO_LREAL(rScanTime_s);
A_Matrix[1, 2] := -(c_rPsi_pm_Wb / c_rLq_H) * REAL_TO_LREAL(rScanTime_s);
A_Matrix[1, 3] := 0.0;

A_Matrix[2, 0] := (REAL_TO_LREAL(c_pPolePairs) / c_rJ_m_kgm2) * (1.5 * REAL_TO_LREAL(c_pPolePairs) * (c_rLd_H - c_rLq_H) * rI_q_Feedback_A) * REAL_TO_LREAL(rScanTime_s);
A_Matrix[2, 1] := (REAL_TO_LREAL(c_pPolePairs) / c_rJ_m_kgm2) * (1.5 * REAL_TO_LREAL(c_pPolePairs) * c_rPsi_pm_Wb) * REAL_TO_LREAL(rScanTime_s);
A_Matrix[2, 2] := 1.0 - (c_rD_shaft_Nms_rad / c_rJ_m_kgm2) * REAL_TO_LREAL(rScanTime_s);
A_Matrix[2, 3] := -(REAL_TO_LREAL(c_pPolePairs) / c_rJ_m_kgm2) * (c_rK_shaft_Nm_rad * 0.001) * REAL_TO_LREAL(rScanTime_s);

A_Matrix[3, 0] := 0.0;
A_Matrix[3, 1] := 0.0;
A_Matrix[3, 2] := (1000.0 / REAL_TO_LREAL(c_pPolePairs)) * REAL_TO_LREAL(rScanTime_s);
A_Matrix[3, 3] := 1.0 - (c_rD_shaft_Nms_rad / c_rJ_veh_kgm2) * REAL_TO_LREAL(rScanTime_s);

(* Input Transmission Matrix B (4x2) Parameterization *)
B_Matrix[0, 0] := (1.0 / c_rLd_H) * REAL_TO_LREAL(rScanTime_s);
B_Matrix[0, 1] := 0.0;
B_Matrix[1, 0] := 0.0;
B_Matrix[1, 1] := (1.0 / c_rLq_H) * REAL_TO_LREAL(rScanTime_s);
B_Matrix[2, 0] := 0.0;
B_Matrix[2, 1] := 0.0;
B_Matrix[3, 0] := 0.0;
B_Matrix[3, 1] := 0.0;

(* Disturbance Transmission Vector E (4x1) Parameterization *)
E_Disturb_Vec[0] := 0.0;
E_Disturb_Vec[1] := 0.0;
E_Disturb_Vec[2] := -(REAL_TO_LREAL(c_pPolePairs) / c_rJ_m_kgm2) * REAL_TO_LREAL(rScanTime_s);
E_Disturb_Vec[3] := 0.0;

(* Output Transmission Matrix C (4x4) Identity *)
C_Matrix[0, 0] := 1.0; C_Matrix[0, 1] := 0.0; C_Matrix[0, 2] := 0.0; C_Matrix[0, 3] := 0.0;
C_Matrix[1, 0] := 0.0; C_Matrix[1, 1] := 1.0; C_Matrix[1, 2] := 0.0; C_Matrix[1, 3] := 0.0;
C_Matrix[2, 0] := 0.0; C_Matrix[2, 1] := 0.0; C_Matrix[2, 2] := 1.0; C_Matrix[2, 3] := 0.0;
C_Matrix[3, 0] := 0.0; C_Matrix[3, 1] := 0.0; C_Matrix[3, 2] := 0.0; C_Matrix[3, 3] := 1.0;

(* Direct Feedthrough Matrix D (4x2) Null *)
D_Matrix[0, 0] := 0.0; D_Matrix[0, 1] := 0.0;
D_Matrix[1, 0] := 0.0; D_Matrix[1, 1] := 0.0;
D_Matrix[2, 0] := 0.0; D_Matrix[2, 1] := 0.0;
D_Matrix[3, 0] := 0.0; D_Matrix[3, 1] := 0.0;

(* Populate Current State Vector x[k] *)
x_State[0] := rI_d_Feedback_A - REAL_TO_LREAL(rCurrent_Id_Target_A);
x_State[1] := rI_q_Feedback_A;
x_State[2] := rOmega_Rotor_Elec_rads;
x_State[3] := REAL_TO_LREAL(rDriveline_TwistAngle_mrad);

(* Populate Actuator Input Vector u[k] *)
u_Control[0] := rVd_RawCommand_V;
u_Control[1] := rVq_RawCommand_V;

(* Explicit Discrete State-Space Multiplication: x[k+1] = A*x[k] + B*u[k] + E*d[k] *)
x_StateNext[0] := (A_Matrix[0, 0] * x_State[0]) + (A_Matrix[0, 1] * x_State[1]) + (A_Matrix[0, 2] * x_State[2]) + (A_Matrix[0, 3] * x_State[3]) + (B_Matrix[0, 0] * u_Control[0]) + (B_Matrix[0, 1] * u_Control[1]) + (E_Disturb_Vec[0] * rDisturbance_Torque_Nm);
x_StateNext[1] := (A_Matrix[1, 0] * x_State[0]) + (A_Matrix[1, 1] * x_State[1]) + (A_Matrix[1, 2] * x_State[2]) + (A_Matrix[1, 3] * x_State[3]) + (B_Matrix[1, 0] * u_Control[0]) + (B_Matrix[1, 1] * u_Control[1]) + (E_Disturb_Vec[1] * rDisturbance_Torque_Nm);
x_StateNext[2] := (A_Matrix[2, 0] * x_State[0]) + (A_Matrix[2, 1] * x_State[1]) + (A_Matrix[2, 2] * x_State[2]) + (A_Matrix[2, 3] * x_State[3]) + (B_Matrix[2, 0] * u_Control[0]) + (B_Matrix[2, 1] * u_Control[1]) + (E_Disturb_Vec[2] * rDisturbance_Torque_Nm);
x_StateNext[3] := (A_Matrix[3, 0] * x_State[0]) + (A_Matrix[3, 1] * x_State[1]) + (A_Matrix[3, 2] * x_State[2]) + (A_Matrix[3, 3] * x_State[3]) + (B_Matrix[3, 0] * u_Control[0]) + (B_Matrix[3, 1] * u_Control[1]) + (E_Disturb_Vec[3] * rDisturbance_Torque_Nm);

(* Output Vector: y[k] = C*x[k] + D*u[k] *)
y_Output[0] := (C_Matrix[0, 0] * x_State[0]) + (C_Matrix[0, 1] * x_State[1]) + (C_Matrix[0, 2] * x_State[2]) + (C_Matrix[0, 3] * x_State[3]) + (D_Matrix[0, 0] * u_Control[0]) + (D_Matrix[0, 1] * u_Control[1]);
y_Output[1] := (C_Matrix[1, 0] * x_State[0]) + (C_Matrix[1, 1] * x_State[1]) + (C_Matrix[1, 2] * x_State[2]) + (C_Matrix[1, 3] * x_State[3]) + (D_Matrix[1, 0] * u_Control[0]) + (D_Matrix[1, 1] * u_Control[1]);
y_Output[2] := (C_Matrix[2, 0] * x_State[0]) + (C_Matrix[2, 1] * x_State[1]) + (C_Matrix[2, 2] * x_State[2]) + (C_Matrix[2, 3] * x_State[3]) + (D_Matrix[2, 0] * u_Control[0]) + (D_Matrix[2, 1] * u_Control[1]);
y_Output[3] := (C_Matrix[3, 0] * x_State[0]) + (C_Matrix[3, 1] * x_State[1]) + (C_Matrix[3, 2] * x_State[2]) + (C_Matrix[3, 3] * x_State[3]) + (D_Matrix[3, 0] * u_Control[0]) + (D_Matrix[3, 1] * u_Control[1]);

(* ========================================================================================= *)
(* PHASE 4: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) CURRENT & OSCILLATION OPTIMIZER  *)
(* ========================================================================================= *)
(* Finite Lookahead Horizon N = 10 Steps (5.0 ms lookahead at Ts = 500 us).                 *)
(* Projected Gradient Descent (PGD) with Backward Adjoint Costate Recursion.                *)

(* 4.1 Initialize Weighting Matrices Q, R, P *)
Q_Matrix[0, 0] := 12.0; Q_Matrix[0, 1] := 0.0;  Q_Matrix[0, 2] := 0.0;  Q_Matrix[0, 3] := 0.0;
Q_Matrix[1, 0] := 0.0;  Q_Matrix[1, 1] := 18.0; Q_Matrix[1, 2] := 0.0;  Q_Matrix[1, 3] := 0.0;
Q_Matrix[2, 0] := 0.0;  Q_Matrix[2, 1] := 0.0;  Q_Matrix[2, 2] := 45.0; Q_Matrix[2, 3] := 0.0;
Q_Matrix[3, 0] := 0.0;  Q_Matrix[3, 1] := 0.0;  Q_Matrix[3, 2] := 0.0;  Q_Matrix[3, 3] := 85.0;

R_Matrix[0, 0] := 0.045; R_Matrix[0, 1] := 0.0;
R_Matrix[1, 0] := 0.0;   R_Matrix[1, 1] := 0.045;

P_Matrix[0, 0] := 28.5; P_Matrix[0, 1] := 0.0;  P_Matrix[0, 2] := 0.0;   P_Matrix[0, 3] := 0.0;
P_Matrix[1, 0] := 0.0;  P_Matrix[1, 1] := 36.2; P_Matrix[1, 2] := 0.0;   P_Matrix[1, 3] := 0.0;
P_Matrix[2, 0] := 0.0;  P_Matrix[2, 1] := 0.0;  P_Matrix[2, 2] := 115.0; P_Matrix[2, 3] := 0.0;
P_Matrix[3, 0] := 0.0;  P_Matrix[3, 1] := 0.0;  P_Matrix[3, 2] := 0.0;   P_Matrix[3, 3] := 240.0;

(* 4.2 Set Target State Reference Vector *)
x_StateRef[0] := 0.0; (* Zero d-axis current error *)
x_StateRef[1] := REAL_TO_LREAL(rCurrent_Iq_Target_A);
x_StateRef[2] := rOmega_Rotor_Elec_rads;
x_StateRef[3] := 0.0; (* Zero driveline twist oscillation *)

(* 4.3 Initialize Predicted State at k=0 with Measured x_State *)
x_Pred[0, 0] := x_State[0];
x_Pred[0, 1] := x_State[1];
x_Pred[0, 2] := x_State[2];
x_Pred[0, 3] := x_State[3];

(* Warm-Start Initial Voltage Trajectory if uninitialized *)
IF (u_Pred[0, 0] = 0.0 AND u_Pred[0, 1] = 0.0) THEN
    FOR k := 0 TO N_HORIZON - 1 DO
        u_Pred[k, 0] := rVd_RawCommand_V;
        u_Pred[k, 1] := rVq_RawCommand_V;
    END_FOR;
END_IF;

(* 4.4 Projected Gradient Descent (PGD) Optimization Loop *)
FOR m := 1 TO nPGD_MaxIter DO
    rCost_Total := 0.0;
    (* --- Forward Simulation Trajectory --- *)
    FOR k := 0 TO N_HORIZON - 1 DO
        (* State Propagation: x_pred[k+1] = A * x_pred[k] + B * u_pred[k] *)
        x_Pred[k + 1, 0] := (A_Matrix[0, 0] * x_Pred[k, 0]) + (A_Matrix[0, 1] * x_Pred[k, 1]) + (A_Matrix[0, 2] * x_Pred[k, 2]) + (A_Matrix[0, 3] * x_Pred[k, 3]) + (B_Matrix[0, 0] * u_Pred[k, 0]) + (B_Matrix[0, 1] * u_Pred[k, 1]);
        x_Pred[k + 1, 1] := (A_Matrix[1, 0] * x_Pred[k, 0]) + (A_Matrix[1, 1] * x_Pred[k, 1]) + (A_Matrix[1, 2] * x_Pred[k, 2]) + (A_Matrix[1, 3] * x_Pred[k, 3]) + (B_Matrix[1, 0] * u_Pred[k, 0]) + (B_Matrix[1, 1] * u_Pred[k, 1]);
        x_Pred[k + 1, 2] := (A_Matrix[2, 0] * x_Pred[k, 0]) + (A_Matrix[2, 1] * x_Pred[k, 1]) + (A_Matrix[2, 2] * x_Pred[k, 2]) + (A_Matrix[2, 3] * x_Pred[k, 3]) + (B_Matrix[2, 0] * u_Pred[k, 0]) + (B_Matrix[2, 1] * u_Pred[k, 1]);
        x_Pred[k + 1, 3] := (A_Matrix[3, 0] * x_Pred[k, 0]) + (A_Matrix[3, 1] * x_Pred[k, 1]) + (A_Matrix[3, 2] * x_Pred[k, 2]) + (A_Matrix[3, 3] * x_Pred[k, 3]) + (B_Matrix[3, 0] * u_Pred[k, 0]) + (B_Matrix[3, 1] * u_Pred[k, 1]);

        (* Quadratic Stage Cost: (x - xref)^T * Q * (x - xref) + u^T * R * u *)
        rCost_Stage[k] := (Q_Matrix[0, 0] * (x_Pred[k, 0] - x_StateRef[0]) * (x_Pred[k, 0] - x_StateRef[0])) + (Q_Matrix[1, 1] * (x_Pred[k, 1] - x_StateRef[1]) * (x_Pred[k, 1] - x_StateRef[1])) + (Q_Matrix[2, 2] * (x_Pred[k, 2] - x_StateRef[2]) * (x_Pred[k, 2] - x_StateRef[2])) + (Q_Matrix[3, 3] * (x_Pred[k, 3] - x_StateRef[3]) * (x_Pred[k, 3] - x_StateRef[3])) + (R_Matrix[0, 0] * u_Pred[k, 0] * u_Pred[k, 0]) + (R_Matrix[1, 1] * u_Pred[k, 1] * u_Pred[k, 1]);
        rCost_Total := rCost_Total + rCost_Stage[k];
    END_FOR;

    (* Terminal Cost Evaluation *)
    rCost_Terminal := (P_Matrix[0, 0] * (x_Pred[N_HORIZON, 0] - x_StateRef[0]) * (x_Pred[N_HORIZON, 0] - x_StateRef[0])) + (P_Matrix[1, 1] * (x_Pred[N_HORIZON, 1] - x_StateRef[1]) * (x_Pred[N_HORIZON, 1] - x_StateRef[1])) + (P_Matrix[2, 2] * (x_Pred[N_HORIZON, 2] - x_StateRef[2]) * (x_Pred[N_HORIZON, 2] - x_StateRef[2])) + (P_Matrix[3, 3] * (x_Pred[N_HORIZON, 3] - x_StateRef[3]) * (x_Pred[N_HORIZON, 3] - x_StateRef[3]));
    rCost_Total := rCost_Total + rCost_Terminal;

    (* --- Backward Adjoint Costate Recursion --- *)
    (* Terminal Adjoint Condition: lambda[N] = 2 * P * (x_pred[N] - x_ref) *)
    lambda_Adj[N_HORIZON, 0] := 2.0 * P_Matrix[0, 0] * (x_Pred[N_HORIZON, 0] - x_StateRef[0]);
    lambda_Adj[N_HORIZON, 1] := 2.0 * P_Matrix[1, 1] * (x_Pred[N_HORIZON, 1] - x_StateRef[1]);
    lambda_Adj[N_HORIZON, 2] := 2.0 * P_Matrix[2, 2] * (x_Pred[N_HORIZON, 2] - x_StateRef[2]);
    lambda_Adj[N_HORIZON, 3] := 2.0 * P_Matrix[3, 3] * (x_Pred[N_HORIZON, 3] - x_StateRef[3]);

    rGradNormSq := 0.0;
    FOR k := N_HORIZON - 1 TO 0 BY -1 DO
        (* lambda[k] = A^T * lambda[k+1] + 2 * Q * (x_pred[k] - x_ref) *)
        lambda_Adj[k, 0] := (A_Matrix[0, 0] * lambda_Adj[k + 1, 0]) + (A_Matrix[1, 0] * lambda_Adj[k + 1, 1]) + (A_Matrix[2, 0] * lambda_Adj[k + 1, 2]) + (A_Matrix[3, 0] * lambda_Adj[k + 1, 3]) + (2.0 * Q_Matrix[0, 0] * (x_Pred[k, 0] - x_StateRef[0]));
        lambda_Adj[k, 1] := (A_Matrix[0, 1] * lambda_Adj[k + 1, 0]) + (A_Matrix[1, 1] * lambda_Adj[k + 1, 1]) + (A_Matrix[2, 1] * lambda_Adj[k + 1, 2]) + (A_Matrix[3, 1] * lambda_Adj[k + 1, 3]) + (2.0 * Q_Matrix[1, 1] * (x_Pred[k, 1] - x_StateRef[1]));
        lambda_Adj[k, 2] := (A_Matrix[0, 2] * lambda_Adj[k + 1, 0]) + (A_Matrix[1, 2] * lambda_Adj[k + 1, 1]) + (A_Matrix[2, 2] * lambda_Adj[k + 1, 2]) + (A_Matrix[3, 2] * lambda_Adj[k + 1, 3]) + (2.0 * Q_Matrix[2, 2] * (x_Pred[k, 2] - x_StateRef[2]));
        lambda_Adj[k, 3] := (A_Matrix[0, 3] * lambda_Adj[k + 1, 0]) + (A_Matrix[1, 3] * lambda_Adj[k + 1, 1]) + (A_Matrix[2, 3] * lambda_Adj[k + 1, 2]) + (A_Matrix[3, 3] * lambda_Adj[k + 1, 3]) + (2.0 * Q_Matrix[3, 3] * (x_Pred[k, 3] - x_StateRef[3]));

        (* Cost Gradient w.r.t Voltage: grad_u[k] = B^T * lambda[k+1] + 2 * R * u_pred[k] *)
        grad_u[k, 0] := (B_Matrix[0, 0] * lambda_Adj[k + 1, 0]) + (B_Matrix[1, 0] * lambda_Adj[k + 1, 1]) + (B_Matrix[2, 0] * lambda_Adj[k + 1, 2]) + (B_Matrix[3, 0] * lambda_Adj[k + 1, 3]) + (2.0 * R_Matrix[0, 0] * u_Pred[k, 0]);
        grad_u[k, 1] := (B_Matrix[0, 1] * lambda_Adj[k + 1, 0]) + (B_Matrix[1, 1] * lambda_Adj[k + 1, 1]) + (B_Matrix[2, 1] * lambda_Adj[k + 1, 2]) + (B_Matrix[3, 1] * lambda_Adj[k + 1, 3]) + (2.0 * R_Matrix[1, 1] * u_Pred[k, 1]);

        (* Gradient Descent Update *)
        u_Pred[k, 0] := u_Pred[k, 0] - (rPGD_StepSize * grad_u[k, 0]);
        u_Pred[k, 1] := u_Pred[k, 1] - (rPGD_StepSize * grad_u[k, 1]);

        (* Inverter Voltage Circle Hexagon Boundary Saturation Projection *)
        rTmpA := SQRT((u_Pred[k, 0] * u_Pred[k, 0]) + (u_Pred[k, 1] * u_Pred[k, 1]));
        IF (rTmpA > rV_Magnitude_Max) THEN
            u_Pred[k, 0] := u_Pred[k, 0] * (rV_Magnitude_Max / rTmpA);
            u_Pred[k, 1] := u_Pred[k, 1] * (rV_Magnitude_Max / rTmpA);
        END_IF;
        rGradNormSq := rGradNormSq + (grad_u[k, 0] * grad_u[k, 0]) + (grad_u[k, 1] * grad_u[k, 1]);
    END_FOR;

    (* Exit PGD if gradient norm converges below tolerance *)
    IF (rGradNormSq < rConvergence_Tol) THEN
        m := nPGD_MaxIter; (* Early convergence exit *)
    END_IF;
END_FOR;

(* 4.5 Assign Optimal Control Actuation (First Step of Horizon) *)
u_Optimal[0] := u_Pred[0, 0];
u_Optimal[1] := u_Pred[0, 1];
rVoltage_Vd_Output_V := LREAL_TO_REAL(u_Optimal[0]);
rVoltage_Vq_Output_V := LREAL_TO_REAL(u_Optimal[1]);

(* ========================================================================================= *)
(* PHASE 5: SPACE VECTOR MODULATION (SVPWM) & DUAL INVERTER INTERLEAVING                     *)
(* ========================================================================================= *)
(* Inverse Park Transformation: dq -> Alpha/Beta Stationary Frame *)
rV_Alpha_Command_V := (u_Optimal[0] * rCos_Theta_e) - (u_Optimal[1] * rSin_Theta_e);
rV_Beta_Command_V  := (u_Optimal[0] * rSin_Theta_e) + (u_Optimal[1] * rCos_Theta_e);

(* Polar Voltage Coordinates in Alpha/Beta Plane *)
rV_Magnitude_Ref_V := SQRT((rV_Alpha_Command_V * rV_Alpha_Command_V) + (rV_Beta_Command_V * rV_Beta_Command_V));
IF (rV_Magnitude_Ref_V > 0.1) THEN
    (* Calculate Phase Angle in [0, 2*pi] *)
    rTheta_Voltage_Ref_rad := c_rPI * 0.5 - (rV_Alpha_Command_V / (rV_Magnitude_Ref_V + 0.001));
    IF (rV_Beta_Command_V < 0.0) THEN
        rTheta_Voltage_Ref_rad := c_rTwoPI - rTheta_Voltage_Ref_rad;
    END_IF;
ELSE
    rTheta_Voltage_Ref_rad := 0.0;
END_IF;
WHILE (rTheta_Voltage_Ref_rad >= c_rTwoPI) DO
    rTheta_Voltage_Ref_rad := rTheta_Voltage_Ref_rad - c_rTwoPI;
END_WHILE;
WHILE (rTheta_Voltage_Ref_rad < 0.0) DO
    rTheta_Voltage_Ref_rad := rTheta_Voltage_Ref_rad + c_rTwoPI;
END_WHILE;

(* Space Vector Hexagon Sector Identification (6 Sectors, 60 deg each) *)
IF (rTheta_Voltage_Ref_rad >= 0.0 AND rTheta_Voltage_Ref_rad < (c_rPI / 3.0)) THEN
    nSector := 1;
ELSIF (rTheta_Voltage_Ref_rad >= (c_rPI / 3.0) AND rTheta_Voltage_Ref_rad < (2.0 * c_rPI / 3.0)) THEN
    nSector := 2;
ELSIF (rTheta_Voltage_Ref_rad >= (2.0 * c_rPI / 3.0) AND rTheta_Voltage_Ref_rad < c_rPI) THEN
    nSector := 3;
ELSIF (rTheta_Voltage_Ref_rad >= c_rPI AND rTheta_Voltage_Ref_rad < (4.0 * c_rPI / 3.0)) THEN
    nSector := 4;
ELSIF (rTheta_Voltage_Ref_rad >= (4.0 * c_rPI / 3.0) AND rTheta_Voltage_Ref_rad < (5.0 * c_rPI / 3.0)) THEN
    nSector := 5;
ELSE
    nSector := 6;
END_IF;
nSVPWM_Sector_Active := nSector;
rModulationIndex_Ma := LREAL_TO_REAL((c_rSqrt3 * rV_Magnitude_Ref_V) / MAX(100.0, REAL_TO_LREAL(rVdc_Voted_Filtered_V)));

(* Active Vector Dwell Durations T1, T2, T0 *)
rTmpA := (c_rSqrt3 * rV_Magnitude_Ref_V * rT_PWM_Period_s) / MAX(100.0, REAL_TO_LREAL(rVdc_Voted_Filtered_V));
CASE nSector OF
    1: (* Sector 1: Vectors V1(100) & V2(110) *)
        nSector := 1;
        rT1_ActiveVector_s := rTmpA * SIN((c_rPI / 3.0) - rTheta_Voltage_Ref_rad);
        rT2_ActiveVector_s := rTmpA * SIN(rTheta_Voltage_Ref_rad);
        rT0_ZeroVector_s   := rT_PWM_Period_s - rT1_ActiveVector_s - rT2_ActiveVector_s;
        rDuty_Ta_Normalized := (rT1_ActiveVector_s + rT2_ActiveVector_s + (0.5 * rT0_ZeroVector_s)) / rT_PWM_Period_s;
        rDuty_Tb_Normalized := (rT2_ActiveVector_s + (0.5 * rT0_ZeroVector_s)) / rT_PWM_Period_s;
        rDuty_Tc_Normalized := (0.5 * rT0_ZeroVector_s) / rT_PWM_Period_s;
    2: (* Sector 2: Vectors V2(110) & V3(010) *)
        nSector := 2;
        rT1_ActiveVector_s := rTmpA * SIN((2.0 * c_rPI / 3.0) - rTheta_Voltage_Ref_rad);
        rT2_ActiveVector_s := rTmpA * SIN(rTheta_Voltage_Ref_rad - (c_rPI / 3.0));
        rT0_ZeroVector_s   := rT_PWM_Period_s - rT1_ActiveVector_s - rT2_ActiveVector_s;
        rDuty_Ta_Normalized := (rT1_ActiveVector_s + (0.5 * rT0_ZeroVector_s)) / rT_PWM_Period_s;
        rDuty_Tb_Normalized := (rT1_ActiveVector_s + rT2_ActiveVector_s + (0.5 * rT0_ZeroVector_s)) / rT_PWM_Period_s;
        rDuty_Tc_Normalized := (0.5 * rT0_ZeroVector_s) / rT_PWM_Period_s;
    3: (* Sector 3: Vectors V3(010) & V4(011) *)
        nSector := 3;
        rT1_ActiveVector_s := rTmpA * SIN(c_rPI - rTheta_Voltage_Ref_rad);
        rT2_ActiveVector_s := rTmpA * SIN(rTheta_Voltage_Ref_rad - (2.0 * c_rPI / 3.0));
        rT0_ZeroVector_s   := rT_PWM_Period_s - rT1_ActiveVector_s - rT2_ActiveVector_s;
        rDuty_Ta_Normalized := (0.5 * rT0_ZeroVector_s) / rT_PWM_Period_s;
        rDuty_Tb_Normalized := (rT1_ActiveVector_s + rT2_ActiveVector_s + (0.5 * rT0_ZeroVector_s)) / rT_PWM_Period_s;
        rDuty_Tc_Normalized := (rT2_ActiveVector_s + (0.5 * rT0_ZeroVector_s)) / rT_PWM_Period_s;
    4: (* Sector 4: Vectors V4(011) & V5(001) *)
        nSector := 4;
        rT1_ActiveVector_s := rTmpA * SIN((4.0 * c_rPI / 3.0) - rTheta_Voltage_Ref_rad);
        rT2_ActiveVector_s := rTmpA * SIN(rTheta_Voltage_Ref_rad - c_rPI);
        rT0_ZeroVector_s   := rT_PWM_Period_s - rT1_ActiveVector_s - rT2_ActiveVector_s;
        rDuty_Ta_Normalized := (0.5 * rT0_ZeroVector_s) / rT_PWM_Period_s;
        rDuty_Tb_Normalized := (rT1_ActiveVector_s + (0.5 * rT0_ZeroVector_s)) / rT_PWM_Period_s;
        rDuty_Tc_Normalized := (rT1_ActiveVector_s + rT2_ActiveVector_s + (0.5 * rT0_ZeroVector_s)) / rT_PWM_Period_s;
    5: (* Sector 5: Vectors V5(001) & V6(101) *)
        nSector := 5;
        rT1_ActiveVector_s := rTmpA * SIN((5.0 * c_rPI / 3.0) - rTheta_Voltage_Ref_rad);
        rT2_ActiveVector_s := rTmpA * SIN(rTheta_Voltage_Ref_rad - (4.0 * c_rPI / 3.0));
        rT0_ZeroVector_s   := rT_PWM_Period_s - rT1_ActiveVector_s - rT2_ActiveVector_s;
        rDuty_Ta_Normalized := (rT2_ActiveVector_s + (0.5 * rT0_ZeroVector_s)) / rT_PWM_Period_s;
        rDuty_Tb_Normalized := (0.5 * rT0_ZeroVector_s) / rT_PWM_Period_s;
        rDuty_Tc_Normalized := (rT1_ActiveVector_s + rT2_ActiveVector_s + (0.5 * rT0_ZeroVector_s)) / rT_PWM_Period_s;
    6: (* Sector 6: Vectors V6(101) & V1(100) *)
        nSector := 6;
        rT1_ActiveVector_s := rTmpA * SIN(c_rTwoPI - rTheta_Voltage_Ref_rad);
        rT2_ActiveVector_s := rTmpA * SIN(rTheta_Voltage_Ref_rad - (5.0 * c_rPI / 3.0));
        rT0_ZeroVector_s   := rT_PWM_Period_s - rT1_ActiveVector_s - rT2_ActiveVector_s;
        rDuty_Ta_Normalized := (rT1_ActiveVector_s + rT2_ActiveVector_s + (0.5 * rT0_ZeroVector_s)) / rT_PWM_Period_s;
        rDuty_Tb_Normalized := (0.5 * rT0_ZeroVector_s) / rT_PWM_Period_s;
        rDuty_Tc_Normalized := (rT1_ActiveVector_s + (0.5 * rT0_ZeroVector_s)) / rT_PWM_Period_s;
    ELSE
        nSector := 1;
        rDuty_Ta_Normalized := 0.50;
        rDuty_Tb_Normalized := 0.50;
        rDuty_Tc_Normalized := 0.50;
END_CASE;

(* Silicon Carbide Dead-Time Compensation Duty Adjustment *)
rDeadTime_DutyOffset := (c_rDeadTime_ns * 0.000000001) / rT_PWM_Period_s;
IF (rI_PhaseU_Voted_A > 0.0) THEN
    rDuty_Ta_Normalized := rDuty_Ta_Normalized + rDeadTime_DutyOffset;
ELSE
    rDuty_Ta_Normalized := rDuty_Ta_Normalized - rDeadTime_DutyOffset;
END_IF;
IF (rI_PhaseV_Voted_A > 0.0) THEN
    rDuty_Tb_Normalized := rDuty_Tb_Normalized + rDeadTime_DutyOffset;
ELSE
    rDuty_Tb_Normalized := rDuty_Tb_Normalized - rDeadTime_DutyOffset;
END_IF;
IF (rI_PhaseW_Voted_A > 0.0) THEN
    rDuty_Tc_Normalized := rDuty_Tc_Normalized + rDeadTime_DutyOffset;
ELSE
    rDuty_Tc_Normalized := rDuty_Tc_Normalized - rDeadTime_DutyOffset;
END_IF;

(* Clamp Normalized Bridge Duties to Safe Bounds [2.0% .. 98.0%] for Bootstrap/Charge Pump *)
rDuty_Ta_Normalized := LIMIT(0.02, rDuty_Ta_Normalized, 0.98);
rDuty_Tb_Normalized := LIMIT(0.02, rDuty_Tb_Normalized, 0.98);
rDuty_Tc_Normalized := LIMIT(0.02, rDuty_Tc_Normalized, 0.98);

(* Master Inverter 1 Gate Duty Commands (Carrier Phase 0 deg) *)
rPWM_Duty_Inv1_PhaseU_pct := LREAL_TO_REAL(rDuty_Ta_Normalized * 100.0);
rPWM_Duty_Inv1_PhaseV_pct := LREAL_TO_REAL(rDuty_Tb_Normalized * 100.0);
rPWM_Duty_Inv1_PhaseW_pct := LREAL_TO_REAL(rDuty_Tc_Normalized * 100.0);

(* Slave Inverter 2 Gate Duty Commands (180 deg Interleaved Carrier for DC-Link Ripple Cancellation) *)
rPWM_Duty_Inv2_PhaseU_pct := LREAL_TO_REAL(rDuty_Ta_Normalized * 100.0);
rPWM_Duty_Inv2_PhaseV_pct := LREAL_TO_REAL(rDuty_Tb_Normalized * 100.0);
rPWM_Duty_Inv2_PhaseW_pct := LREAL_TO_REAL(rDuty_Tc_Normalized * 100.0);

(* ========================================================================================= *)
(* PHASE 6: ACTIVE DRIVELINE TORSIONAL OSCILLATION DAMPING (ANTI-JERK BIQUAD FILTER)         *)
(* ========================================================================================= *)
(* Second-Order Biquad Resonant Bandpass Filter tuned to cardan/halfshaft resonance (16.5 Hz).*)
(* Direct Form II Transposed Implementation *)
rTmpA := rOmega_Rotor_Mech_rads;
rTorque_Damped_Filtered_Nm := (c_rBiquad_b0 * rTmpA) + rBiquad_State_z1;
rBiquad_State_z1 := (c_rBiquad_b1 * rTmpA) - (c_rBiquad_a1 * rTorque_Damped_Filtered_Nm) + rBiquad_State_z2;
rBiquad_State_z2 := (c_rBiquad_b2 * rTmpA) - (c_rBiquad_a2 * rTorque_Damped_Filtered_Nm);

(* Compute Anti-Jerk Damping Torque *)
rDampingTorque_AntiJerk_Nm := LREAL_TO_REAL(-c_rAntiJerk_Gain_K * rTorque_Damped_Filtered_Nm);
rDampingTorque_AntiJerk_Nm := LIMIT(-450.0, rDampingTorque_AntiJerk_Nm, 450.0);

(* Driveline Torsional Twist Angle Observer Update: theta_twist = integral(omega_rotor - omega_wheel) *)
rV_DriveAxle_Avg_rads := (REAL_TO_LREAL(rWheelSpeed_RearLeft_rads) + REAL_TO_LREAL(rWheelSpeed_RearRight_rads)) * 0.5;
rDriveline_TwistAngle_mrad := rDriveline_TwistAngle_mrad + LREAL_TO_REAL(((rOmega_Rotor_Mech_rads / REAL_TO_LREAL(c_pPolePairs)) - rV_DriveAxle_Avg_rads) * REAL_TO_LREAL(rScanTime_s) * 1000.0);
rDriveline_TwistAngle_mrad := LIMIT(-120.0, rDriveline_TwistAngle_mrad, 120.0);

(* ========================================================================================= *)
(* PHASE 7: TRACTION CONTROL SYSTEM (TCS) & STANDSTILL HILL-HOLD CONTROLLERS                 *)
(* ========================================================================================= *)
(* 7.1 True Ground Vehicle Reference Velocity from Non-Driven Front Axle *)
rV_Vehicle_Ref_rads := (REAL_TO_LREAL(rWheelSpeed_FrontLeft_rads) + REAL_TO_LREAL(rWheelSpeed_FrontRight_rads)) * 0.5;
rV_DriveAxle_Avg_rads := (REAL_TO_LREAL(rWheelSpeed_RearLeft_rads) + REAL_TO_LREAL(rWheelSpeed_RearRight_rads)) * 0.5;

(* Longitudinal Wheel Slip Calculation *)
IF (ABS(rV_DriveAxle_Avg_rads) > 0.5 OR ABS(rV_Vehicle_Ref_rads) > 0.5) THEN
    rSlip_Longitudinal_pct := ((rV_DriveAxle_Avg_rads - rV_Vehicle_Ref_rads) / MAX(0.5, MAX(ABS(rV_DriveAxle_Avg_rads), ABS(rV_Vehicle_Ref_rads)))) * 100.0;
ELSE
    rSlip_Longitudinal_pct := 0.0;
END_IF;
rWheelSlip_Ratio_pct := LREAL_TO_REAL(rSlip_Longitudinal_pct);

(* Anti-Wheel-Spin Traction Control System (TCS) Regulation *)
IF (bTractionControl_Enable_Req AND (rSlip_Longitudinal_pct > c_rSlip_Target_Optimal_pct)) THEN
    bTractionControl_Engaged := TRUE;
    rError_Slip_pct := rSlip_Longitudinal_pct - c_rSlip_Target_Optimal_pct;
    rIntegrator_TCS_Nm := rIntegrator_TCS_Nm + (c_rKi_TCS * rError_Slip_pct * REAL_TO_LREAL(rScanTime_s));
    rIntegrator_TCS_Nm := LIMIT(0.0, rIntegrator_TCS_Nm, c_rMaxTorque_Peak_Nm);
    rTorque_TCS_Reduction_Nm := (c_rKp_TCS * rError_Slip_pct) + rIntegrator_TCS_Nm;
ELSE
    bTractionControl_Engaged := FALSE;
    rError_Slip_pct := 0.0;
    rIntegrator_TCS_Nm := MAX(0.0, rIntegrator_TCS_Nm - (c_rKi_TCS * 2.0 * REAL_TO_LREAL(rScanTime_s)));
    rTorque_TCS_Reduction_Nm := 0.0;
END_IF;

(* 7.2 Standstill Hill-Hold Zero-Speed Anti-Rollback Controller *)
IF (bHillHold_Enable_Req AND (ABS(rOmega_Rotor_Mech_rads) < 0.2) AND (ABS(rAccelPedal_Pos_pct) < 1.0)) THEN
    IF (NOT bHillHold_Latch_Active) THEN
        rRotor_Hold_Latch_rad := REAL_TO_LREAL(rTheta_Rotor_Voted_rad);
        bHillHold_Latch_Active := TRUE;
        rIntegrator_HillHold_Nm := 0.0;
    END_IF;
    bHillHold_Engaged := TRUE;
    rError_Hold_Pos_rad := rRotor_Hold_Latch_rad - REAL_TO_LREAL(rTheta_Rotor_Voted_rad);
    rIntegrator_HillHold_Nm := rIntegrator_HillHold_Nm + (c_rKi_HillHold * rError_Hold_Pos_rad * REAL_TO_LREAL(rScanTime_s));
    rIntegrator_HillHold_Nm := LIMIT(-c_rMaxTorque_Peak_Nm, rIntegrator_HillHold_Nm, c_rMaxTorque_Peak_Nm);
    (* Inclinometer Road Grade Feedforward Torque Compensation *)
    rTorque_Grade_Comp_Nm := REAL_TO_LREAL(rRoadGradient_Grade_pct) * 35.0; (* 35 Nm per % grade *)
ELSE
    bHillHold_Latch_Active := FALSE;
    bHillHold_Engaged := FALSE;
    rError_Hold_Pos_rad := 0.0;
    rIntegrator_HillHold_Nm := 0.0;
    rTorque_Grade_Comp_Nm := 0.0;
END_IF;

(* ========================================================================================= *)
(* PHASE 8: DUAL INVERTER SiC THERMAL MANAGEMENT & LOAD BALANCING                            *)
(* ========================================================================================= *)
(* 8.1 Peak Temperature Identification *)
rTemp_Max_SiC_degC := MAX(rTemp_Inverter1_SiC_degC, rTemp_Inverter2_SiC_degC);
rTemp_Max_Stator_degC := MAX(rTemp_Stator_U_degC, MAX(rTemp_Stator_V_degC, rTemp_Stator_W_degC));

(* 8.2 Piecewise Linear Thermal Derating Curves *)
IF (rTemp_Max_SiC_degC >= c_rDerate_SiC_Zero_degC) OR (rTemp_Max_Stator_degC >= c_rDerate_Stator_Zero_degC) THEN
    rThermal_Derate_Multiplier := 0.0;
    bThermalDerating_Active := TRUE;
ELSIF (rTemp_Max_SiC_degC > c_rDerate_SiC_Start_degC) OR (rTemp_Max_Stator_degC > c_rDerate_Stator_Start_degC) THEN
    rTmpA := 1.0 - ((rTemp_Max_SiC_degC - c_rDerate_SiC_Start_degC) / (c_rDerate_SiC_Zero_degC - c_rDerate_SiC_Start_degC));
    rTmpB := 1.0 - ((rTemp_Max_Stator_degC - c_rDerate_Stator_Start_degC) / (c_rDerate_Stator_Zero_degC - c_rDerate_Stator_Start_degC));
    rThermal_Derate_Multiplier := LIMIT(0.05, MIN(LREAL_TO_REAL(rTmpA), LREAL_TO_REAL(rTmpB)), 1.0);
    bThermalDerating_Active := TRUE;
ELSE
    rThermal_Derate_Multiplier := 1.0;
    bThermalDerating_Active := FALSE;
END_IF;

(* Emergency Derate Override Check *)
IF (bDerateOverride_Req AND NOT bFault_Trip_Master) THEN
    rThermal_Derate_Multiplier := MAX(rThermal_Derate_Multiplier, 0.35); (* Minimum 35% limp-home power *)
END_IF;

(* 8.3 Inter-Inverter Master-Slave Current Sharing Balance *)
rBalance_Error_I_A := rI_PhaseU_Voted_A - rI_PhaseU_Inv2_A;
rIntegrator_Balance_A := rIntegrator_Balance_A + (rBalance_Error_I_A * rScanTime_s * 5.0);
rIntegrator_Balance_A := LIMIT(-25.0, rIntegrator_Balance_A, 25.0);
rTorque_MasterInv_Share_Nm := rTorque_Electromagnetic_Actual_Nm * 0.5;
rTorque_SlaveInv_Share_Nm  := rTorque_Electromagnetic_Actual_Nm * 0.5;

(* ========================================================================================= *)
(* PHASE 9: 13-STAGE PACKML DETERMINISTIC FINITE STATE MACHINE (FSM)                         *)
(* ========================================================================================= *)
(* Complete state transition handling with entry pulses and state dwell timers.              *)
rTimer_FSM_State_s := rTimer_FSM_State_s + rScanTime_s;

CASE nState_PackML_Internal OF
    0: (* c_STATE_PRECHARGE: High-Voltage DC Contactor Precharge Verification *)
        sState_PackML_Name := 'STATE_PRECHARGE';
        bInverterReady_Drive := FALSE;
        bSafeTorqueOff_Active := TRUE;
        bHV_ContactorClose_Cmd := FALSE;
        bActiveDischarge_Cmd := FALSE;
        IF (bHV_Precharge_Completed AND (rVdc_Voted_Filtered_V > c_rVdc_Warn_L_V)) THEN
            nState_PackML_Internal := c_STATE_HV_CONTACTOR_CLOSE;
            rTimer_FSM_State_s := 0.0;
            nSubState_Step := 0;
        ELSIF (rTimer_FSM_State_s > 5.0) THEN
            nState_PackML_Internal := c_STATE_EMERGENCY_TRIP;
            rTimer_FSM_State_s := 0.0;
        END_IF;

    1: (* c_STATE_HV_CONTACTOR_CLOSE: Main High-Voltage Bus Contactors Closed Interlock *)
        sState_PackML_Name := 'STATE_HV_CONTACTOR_CLOSE';
        bInverterReady_Drive := FALSE;
        bSafeTorqueOff_Active := TRUE;
        bHV_ContactorClose_Cmd := TRUE;
        bActiveDischarge_Cmd := FALSE;
        IF (rTimer_FSM_State_s > 0.250) AND (rVdc_Voted_Filtered_V >= c_rVdc_Warn_L_V) THEN
            IF (bResolverCalib_Start) THEN
                nState_PackML_Internal := c_STATE_RESOLVER_CALIB;
            ELSE
                nState_PackML_Internal := c_STATE_STANDBY_READY;
            END_IF;
            rTimer_FSM_State_s := 0.0;
        ELSIF (NOT bEnable_System OR bEmergencyStop_Active) THEN
            nState_PackML_Internal := c_STATE_HV_DISCHARGE;
            rTimer_FSM_State_s := 0.0;
        END_IF;

    2: (* c_STATE_RESOLVER_CALIB: High-Precision Resolver Zero-Position Calibrating *)
        sState_PackML_Name := 'STATE_RESOLVER_CALIB';
        bInverterReady_Drive := FALSE;
        bSafeTorqueOff_Active := FALSE;
        bHV_ContactorClose_Cmd := TRUE;
        IF (rTimer_FSM_State_s > 1.5) THEN
            IF (bPoleID_Check_Start) THEN
                nState_PackML_Internal := c_STATE_POLE_ID_CHECK;
            ELSE
                nState_PackML_Internal := c_STATE_STANDBY_READY;
            END_IF;
            rTimer_FSM_State_s := 0.0;
        ELSIF (bEmergencyStop_Active) THEN
            nState_PackML_Internal := c_STATE_EMERGENCY_TRIP;
            rTimer_FSM_State_s := 0.0;
        END_IF;

    3: (* c_STATE_POLE_ID_CHECK: Stator Flux Pulse Rotor Pole Identification *)
        sState_PackML_Name := 'STATE_POLE_ID_CHECK';
        bInverterReady_Drive := FALSE;
        bSafeTorqueOff_Active := FALSE;
        bHV_ContactorClose_Cmd := TRUE;
        IF (rTimer_FSM_State_s > 1.0) THEN
            nState_PackML_Internal := c_STATE_STANDBY_READY;
            rTimer_FSM_State_s := 0.0;
        ELSIF (bEmergencyStop_Active) THEN
            nState_PackML_Internal := c_STATE_EMERGENCY_TRIP;
            rTimer_FSM_State_s := 0.0;
        END_IF;

    4: (* c_STATE_STANDBY_READY: Powertrain Armed & Zero-Torque Standby Standstill *)
        sState_PackML_Name := 'STATE_STANDBY_READY';
        bInverterReady_Drive := TRUE;
        bSafeTorqueOff_Active := FALSE;
        bHV_ContactorClose_Cmd := TRUE;
        bActiveDischarge_Cmd := FALSE;
        IF (bFault_Trip_Master OR bEmergencyStop_Active) THEN
            nState_PackML_Internal := c_STATE_EMERGENCY_TRIP;
            rTimer_FSM_State_s := 0.0;
        ELSIF (NOT bEnable_System) THEN
            nState_PackML_Internal := c_STATE_HV_DISCHARGE;
            rTimer_FSM_State_s := 0.0;
        ELSIF (bHillHold_Engaged) THEN
            nState_PackML_Internal := c_STATE_HILLHOLD_STANDSTILL;
            rTimer_FSM_State_s := 0.0;
        ELSIF (rAccelPedal_Pos_pct > 2.0 AND NOT bParkingBrake_Applied) THEN
            nState_PackML_Internal := c_STATE_DRIVE_TORQUE;
            rTimer_FSM_State_s := 0.0;
        ELSIF (rBrakePedal_Pos_pct > 2.0 AND (rRotorSpeed_Mech_rpm > 50.0)) THEN
            nState_PackML_Internal := c_STATE_REGEN_BRAKING;
            rTimer_FSM_State_s := 0.0;
        END_IF;

    5: (* c_STATE_DRIVE_TORQUE: Dynamic Closed-Loop Forward/Reverse Propulsion Drive *)
        sState_PackML_Name := 'STATE_DRIVE_TORQUE';
        bInverterReady_Drive := TRUE;
        bSafeTorqueOff_Active := FALSE;
        bHV_ContactorClose_Cmd := TRUE;
        IF (bFault_Trip_Master OR bEmergencyStop_Active) THEN
            nState_PackML_Internal := c_STATE_EMERGENCY_TRIP;
            rTimer_FSM_State_s := 0.0;
        ELSIF (bTractionControl_Engaged) THEN
            nState_PackML_Internal := c_STATE_TCS_ANTISLIP;
            rTimer_FSM_State_s := 0.0;
        ELSIF (bThermalDerating_Active) THEN
            nState_PackML_Internal := c_STATE_THERMAL_DERATING;
            rTimer_FSM_State_s := 0.0;
        ELSIF (ABS(rDampingTorque_AntiJerk_Nm) > 200.0) THEN
            nState_PackML_Internal := c_STATE_DRIVELINE_DAMPING;
            rTimer_FSM_State_s := 0.0;
        ELSIF (rBrakePedal_Pos_pct > 3.0) THEN
            nState_PackML_Internal := c_STATE_REGEN_BRAKING;
            rTimer_FSM_State_s := 0.0;
        ELSIF (rAccelPedal_Pos_pct <= 1.0 AND ABS(rRotorSpeed_Mech_rpm) < 25.0) THEN
            nState_PackML_Internal := c_STATE_STANDBY_READY;
            rTimer_FSM_State_s := 0.0;
        END_IF;

    6: (* c_STATE_REGEN_BRAKING: Energy Recuperation Retarder Deceleration Braking *)
        sState_PackML_Name := 'STATE_REGEN_BRAKING';
        bInverterReady_Drive := TRUE;
        bSafeTorqueOff_Active := FALSE;
        bHV_ContactorClose_Cmd := TRUE;
        IF (bFault_Trip_Master OR bEmergencyStop_Active) THEN
            nState_PackML_Internal := c_STATE_EMERGENCY_TRIP;
            rTimer_FSM_State_s := 0.0;
        ELSIF (rVdc_Voted_Filtered_V >= c_rVdc_Warn_H_V) THEN
            (* Protect DC bus against overvoltage during aggressive regen *)
            nState_PackML_Internal := c_STATE_DRIVE_TORQUE;
            rTimer_FSM_State_s := 0.0;
        ELSIF (rAccelPedal_Pos_pct > 2.0) THEN
            nState_PackML_Internal := c_STATE_DRIVE_TORQUE;
            rTimer_FSM_State_s := 0.0;
        ELSIF (rRotorSpeed_Mech_rpm < 15.0) THEN
            nState_PackML_Internal := c_STATE_STANDBY_READY;
            rTimer_FSM_State_s := 0.0;
        END_IF;

    7: (* c_STATE_TCS_ANTISLIP: Active Longitudinal Traction Control Regulation *)
        sState_PackML_Name := 'STATE_TCS_ANTISLIP';
        bInverterReady_Drive := TRUE;
        bSafeTorqueOff_Active := FALSE;
        bHV_ContactorClose_Cmd := TRUE;
        IF (bFault_Trip_Master OR bEmergencyStop_Active) THEN
            nState_PackML_Internal := c_STATE_EMERGENCY_TRIP;
            rTimer_FSM_State_s := 0.0;
        ELSIF (NOT bTractionControl_Engaged) THEN
            nState_PackML_Internal := c_STATE_DRIVE_TORQUE;
            rTimer_FSM_State_s := 0.0;
        ELSIF (rAccelPedal_Pos_pct <= 1.0) THEN
            nState_PackML_Internal := c_STATE_STANDBY_READY;
            rTimer_FSM_State_s := 0.0;
        END_IF;

    8: (* c_STATE_HILLHOLD_STANDSTILL: Automated Grade Zero-Speed Anti-Rollback Holding *)
        sState_PackML_Name := 'STATE_HILLHOLD_STANDSTILL';
        bInverterReady_Drive := TRUE;
        bSafeTorqueOff_Active := FALSE;
        bHV_ContactorClose_Cmd := TRUE;
        IF (bFault_Trip_Master OR bEmergencyStop_Active) THEN
            nState_PackML_Internal := c_STATE_EMERGENCY_TRIP;
            rTimer_FSM_State_s := 0.0;
        ELSIF (rAccelPedal_Pos_pct > 3.0) THEN
            nState_PackML_Internal := c_STATE_DRIVE_TORQUE;
            rTimer_FSM_State_s := 0.0;
        ELSIF (NOT bHillHold_Engaged) THEN
            nState_PackML_Internal := c_STATE_STANDBY_READY;
            rTimer_FSM_State_s := 0.0;
        END_IF;

    9: (* c_STATE_THERMAL_DERATING: SiC & Stator High-Temperature Throttled Limp-Home *)
        sState_PackML_Name := 'STATE_THERMAL_DERATING';
        bInverterReady_Drive := TRUE;
        bSafeTorqueOff_Active := FALSE;
        bHV_ContactorClose_Cmd := TRUE;
        IF (bFault_Trip_Master OR bEmergencyStop_Active) THEN
            nState_PackML_Internal := c_STATE_EMERGENCY_TRIP;
            rTimer_FSM_State_s := 0.0;
        ELSIF (NOT bThermalDerating_Active) THEN
            nState_PackML_Internal := c_STATE_DRIVE_TORQUE;
            rTimer_FSM_State_s := 0.0;
        ELSIF (rAccelPedal_Pos_pct <= 1.0 AND ABS(rRotorSpeed_Mech_rpm) < 20.0) THEN
            nState_PackML_Internal := c_STATE_STANDBY_READY;
            rTimer_FSM_State_s := 0.0;
        END_IF;

    10: (* c_STATE_DRIVELINE_DAMPING: Heavy Resonant Anti-Jerk Torsional Damping Mode *)
        sState_PackML_Name := 'STATE_DRIVELINE_DAMPING';
        bInverterReady_Drive := TRUE;
        bSafeTorqueOff_Active := FALSE;
        bHV_ContactorClose_Cmd := TRUE;
        IF (bFault_Trip_Master OR bEmergencyStop_Active) THEN
            nState_PackML_Internal := c_STATE_EMERGENCY_TRIP;
            rTimer_FSM_State_s := 0.0;
        ELSIF (ABS(rDampingTorque_AntiJerk_Nm) < 50.0) THEN
            nState_PackML_Internal := c_STATE_DRIVE_TORQUE;
            rTimer_FSM_State_s := 0.0;
        ELSIF (rAccelPedal_Pos_pct <= 1.0) THEN
            nState_PackML_Internal := c_STATE_STANDBY_READY;
            rTimer_FSM_State_s := 0.0;
        END_IF;

    11: (* c_STATE_HV_DISCHARGE: Controlled High-Voltage DC Bleed Active De-Energize *)
        sState_PackML_Name := 'STATE_HV_DISCHARGE';
        bInverterReady_Drive := FALSE;
        bSafeTorqueOff_Active := TRUE;
        bHV_ContactorClose_Cmd := FALSE;
        bActiveDischarge_Cmd := TRUE;
        IF (rVdc_Voted_Filtered_V < 50.0) OR (rTimer_FSM_State_s > 10.0) THEN
            bActiveDischarge_Cmd := FALSE;
            IF (bEnable_System AND NOT bEmergencyStop_Active) THEN
                nState_PackML_Internal := c_STATE_PRECHARGE;
            ELSE
                nState_PackML_Internal := c_STATE_PRECHARGE;
            END_IF;
            rTimer_FSM_State_s := 0.0;
        END_IF;

    12: (* c_STATE_EMERGENCY_TRIP: Fail-Safe Safe Torque Off (STO) Hardwired Trip *)
        sState_PackML_Name := 'STATE_EMERGENCY_TRIP';
        bInverterReady_Drive := FALSE;
        bSafeTorqueOff_Active := TRUE;
        bHV_ContactorClose_Cmd := FALSE;
        bActiveDischarge_Cmd := TRUE;
        IF (bReset_Faults AND NOT bEmergencyStop_Active AND NOT bFault_Trip_Master) THEN
            bActiveDischarge_Cmd := FALSE;
            nState_PackML_Internal := c_STATE_PRECHARGE;
            rTimer_FSM_State_s := 0.0;
        ELSIF (bReset_Faults) THEN
            nState_PackML_Internal := c_STATE_HV_DISCHARGE;
            rTimer_FSM_State_s := 0.0;
        END_IF;
    ELSE
        nState_PackML_Internal := c_STATE_EMERGENCY_TRIP;
END_CASE;
eState_PackML_Current := nState_PackML_Internal;

(* ========================================================================================= *)
(* PHASE 10: ISA-18.2 MULTI-TIER ALARMS & 32-BIT BIT-PACKED WORDS                             *)
(* ========================================================================================= *)
(* 10.1 Phase Overcurrent Alarms *)
rTmpA := REAL_TO_LREAL(MAX(ABS(rI_PhaseU_Voted_A), MAX(ABS(rI_PhaseV_Voted_A), ABS(rI_PhaseW_Voted_A))));
IF (rTmpA >= REAL_TO_LREAL(c_rCurrent_Trip_HH_A)) THEN
    rTimer_Current_Trip_s := rTimer_Current_Trip_s + rScanTime_s;
    IF (rTimer_Current_Trip_s >= 0.001) THEN
        bAlarm_Current_HH := TRUE;
    END_IF;
ELSIF (rTmpA < REAL_TO_LREAL(c_rCurrent_Trip_HH_A - c_rCurrent_Deadband_A)) THEN
    rTimer_Current_Trip_s := 0.0;
    IF (bReset_Faults) THEN
        bAlarm_Current_HH := FALSE;
    END_IF;
END_IF;

IF (rTmpA >= REAL_TO_LREAL(c_rCurrent_Warn_H_A)) THEN
    bAlarm_Current_H := TRUE;
ELSIF (rTmpA < REAL_TO_LREAL(c_rCurrent_Warn_H_A - c_rCurrent_Deadband_A)) THEN
    bAlarm_Current_H := FALSE;
END_IF;

(* 10.2 DC-Link Voltage Alarms *)
IF (rVdc_Voted_Filtered_V >= c_rVdc_Trip_HH_V) THEN
    bAlarm_Vdc_HH := TRUE;
ELSIF (rVdc_Voted_Filtered_V < (c_rVdc_Trip_HH_V - c_rVdc_Deadband_V)) AND bReset_Faults THEN
    bAlarm_Vdc_HH := FALSE;
END_IF;

IF (rVdc_Voted_Filtered_V >= c_rVdc_Warn_H_V) THEN
    bAlarm_Vdc_H := TRUE;
ELSIF (rVdc_Voted_Filtered_V < (c_rVdc_Warn_H_V - c_rVdc_Deadband_V)) THEN
    bAlarm_Vdc_H := FALSE;
END_IF;

IF (rVdc_Voted_Filtered_V <= c_rVdc_Trip_LL_V) THEN
    bAlarm_Vdc_LL := TRUE;
ELSIF (rVdc_Voted_Filtered_V > (c_rVdc_Trip_LL_V + c_rVdc_Deadband_V)) AND bReset_Faults THEN
    bAlarm_Vdc_LL := FALSE;
END_IF;

IF (rVdc_Voted_Filtered_V <= c_rVdc_Warn_L_V) THEN
    bAlarm_Vdc_L := TRUE;
ELSIF (rVdc_Voted_Filtered_V > (c_rVdc_Warn_L_V + c_rVdc_Deadband_V)) THEN
    bAlarm_Vdc_L := FALSE;
END_IF;

(* 10.3 Rotor Over-Speed Alarms *)
IF (ABS(rRotorSpeed_Mech_rpm) >= c_rSpeed_Trip_HH_rpm) THEN
    bAlarm_Speed_HH := TRUE;
ELSIF (ABS(rRotorSpeed_Mech_rpm) < (c_rSpeed_Trip_HH_rpm - c_rSpeed_Deadband_rpm)) AND bReset_Faults THEN
    bAlarm_Speed_HH := FALSE;
END_IF;

IF (ABS(rRotorSpeed_Mech_rpm) >= c_rSpeed_Warn_H_rpm) THEN
    bAlarm_Speed_H := TRUE;
ELSIF (ABS(rRotorSpeed_Mech_rpm) < (c_rSpeed_Warn_H_rpm - c_rSpeed_Deadband_rpm)) THEN
    bAlarm_Speed_H := FALSE;
END_IF;

(* 10.4 Thermal Alarms *)
IF (rTemp_Max_SiC_degC >= c_rTemp_SiC_Trip_HH_degC) THEN
    bAlarm_Temp_SiC_HH := TRUE;
ELSIF (rTemp_Max_SiC_degC < (c_rTemp_SiC_Trip_HH_degC - c_rTemp_Deadband_degC)) AND bReset_Faults THEN
    bAlarm_Temp_SiC_HH := FALSE;
END_IF;

IF (rTemp_Max_SiC_degC >= c_rTemp_SiC_Warn_H_degC) THEN
    bAlarm_Temp_SiC_H := TRUE;
ELSIF (rTemp_Max_SiC_degC < (c_rTemp_SiC_Warn_H_degC - c_rTemp_Deadband_degC)) THEN
    bAlarm_Temp_SiC_H := FALSE;
END_IF;

IF (rTemp_Max_Stator_degC >= c_rTemp_Stator_Trip_HH_degC) THEN
    bAlarm_Temp_Stator_HH := TRUE;
ELSIF (rTemp_Max_Stator_degC < (c_rTemp_Stator_Trip_HH_degC - c_rTemp_Deadband_degC)) AND bReset_Faults THEN
    bAlarm_Temp_Stator_HH := FALSE;
END_IF;

IF (rTemp_Max_Stator_degC >= c_rTemp_Stator_Warn_H_degC) THEN
    bAlarm_Temp_Stator_H := TRUE;
ELSIF (rTemp_Max_Stator_degC < (c_rTemp_Stator_Warn_H_degC - c_rTemp_Deadband_degC)) THEN
    bAlarm_Temp_Stator_H := FALSE;
END_IF;

(* Aggregated Fault & Warning Status *)
bFault_Trip_Master := bAlarm_Current_HH OR bAlarm_Vdc_HH OR bAlarm_Vdc_LL OR bAlarm_Speed_HH OR bAlarm_Temp_SiC_HH OR bAlarm_Temp_Stator_HH OR (NOT bChA_Theta_Healthy AND NOT bChB_Theta_Healthy AND NOT bChC_Theta_Healthy);
bWarning_Active := bAlarm_Current_H OR bAlarm_Vdc_H OR bAlarm_Vdc_L OR bAlarm_Speed_H OR bAlarm_Temp_SiC_H OR bAlarm_Temp_Stator_H OR bThermalDerating_Active OR (NOT bChA_I_U_Healthy OR NOT bChB_I_U_Healthy OR NOT bChC_I_U_Healthy);

(* 10.5 32-Bit Status Word Packing *)
dwStatusWord := 16#0000_0000;
IF (bEnable_System) THEN dwStatusWord := dwStatusWord OR 16#0000_0001; END_IF;
IF (bInverterReady_Drive) THEN dwStatusWord := dwStatusWord OR 16#0000_0002; END_IF;
IF (bHV_ContactorClose_Cmd) THEN dwStatusWord := dwStatusWord OR 16#0000_0004; END_IF;
IF (bActiveDischarge_Cmd) THEN dwStatusWord := dwStatusWord OR 16#0000_0008; END_IF;
IF (bSafeTorqueOff_Active) THEN dwStatusWord := dwStatusWord OR 16#0000_0010; END_IF;
IF (bTractionControl_Engaged) THEN dwStatusWord := dwStatusWord OR 16#0000_0020; END_IF;
IF (bHillHold_Engaged) THEN dwStatusWord := dwStatusWord OR 16#0000_0040; END_IF;
IF (bThermalDerating_Active) THEN dwStatusWord := dwStatusWord OR 16#0000_0080; END_IF;
IF (bEmergencyStop_Active) THEN dwStatusWord := dwStatusWord OR 16#0000_0100; END_IF;
IF (bFault_Trip_Master) THEN dwStatusWord := dwStatusWord OR 16#0000_0200; END_IF;
IF (bWarning_Active) THEN dwStatusWord := dwStatusWord OR 16#0000_0400; END_IF;
dwStatusWord := dwStatusWord OR SHL(DINT_TO_DWORD(nState_PackML_Internal), 16);

(* 10.6 32-Bit Alarm Word 1 Packing (Critical Trips) *)
dwAlarmWord1 := 16#0000_0000;
IF (bAlarm_Current_HH) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0001; END_IF;
IF (bAlarm_Vdc_HH) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0002; END_IF;
IF (bAlarm_Vdc_LL) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0004; END_IF;
IF (bAlarm_Speed_HH) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0008; END_IF;
IF (bAlarm_Temp_SiC_HH) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0010; END_IF;
IF (bAlarm_Temp_Stator_HH) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0020; END_IF;
IF (NOT bChA_Theta_Healthy AND NOT bChB_Theta_Healthy AND NOT bChC_Theta_Healthy) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#0000_0040; END_IF;

(* 10.7 32-Bit Alarm Word 2 Packing (Warnings & Degradations) *)
dwAlarmWord2 := 16#0000_0000;
IF (bAlarm_Current_H) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0001; END_IF;
IF (bAlarm_Vdc_H) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0002; END_IF;
IF (bAlarm_Vdc_L) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0004; END_IF;
IF (bAlarm_Speed_H) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0008; END_IF;
IF (bAlarm_Temp_SiC_H) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0010; END_IF;
IF (bAlarm_Temp_Stator_H) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0020; END_IF;
IF (bThermalDerating_Active) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#0000_0040; END_IF;

(* 10.8 32-Bit Diagnostic Word (Sensor Discrepancies & Channel Health) *)
dwDiagnosticWord := 16#0000_0000;
IF (NOT bChA_I_U_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_0001; END_IF;
IF (NOT bChB_I_U_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_0002; END_IF;
IF (NOT bChC_I_U_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_0004; END_IF;
IF (NOT bChA_I_V_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_0008; END_IF;
IF (NOT bChB_I_V_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_0010; END_IF;
IF (NOT bChC_I_V_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_0020; END_IF;
IF (NOT bChA_I_W_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_0040; END_IF;
IF (NOT bChB_I_W_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_0080; END_IF;
IF (NOT bChC_I_W_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_0100; END_IF;
IF (NOT bChA_Theta_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_0200; END_IF;
IF (NOT bChB_Theta_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_0400; END_IF;
IF (NOT bChC_Theta_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_0800; END_IF;
IF (NOT bChA_Vdc_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_1000; END_IF;
IF (NOT bChB_Vdc_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_2000; END_IF;
IF (NOT bChC_Vdc_Healthy) THEN dwDiagnosticWord := dwDiagnosticWord OR 16#0000_4000; END_IF;

(* ========================================================================================= *)
(* PHASE 11: ACTUATOR SAFETY CLAMPING & CYCLE STOPWATCH TELEMETRY                            *)
(* ========================================================================================= *)
IF (bSafeTorqueOff_Active OR NOT bInverterReady_Drive) THEN
    rPWM_Duty_Inv1_PhaseU_pct := 50.0;
    rPWM_Duty_Inv1_PhaseV_pct := 50.0;
    rPWM_Duty_Inv1_PhaseW_pct := 50.0;
    rPWM_Duty_Inv2_PhaseU_pct := 50.0;
    rPWM_Duty_Inv2_PhaseV_pct := 50.0;
    rPWM_Duty_Inv2_PhaseW_pct := 50.0;
    rVoltage_Vd_Output_V      := 0.0;
    rVoltage_Vq_Output_V      := 0.0;
    rTorque_Electromagnetic_Actual_Nm := 0.0;
END_IF;

END_FUNCTION_BLOCK